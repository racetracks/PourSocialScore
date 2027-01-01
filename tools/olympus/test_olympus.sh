#!/bin/sh
# Olympus sync offline tests (build O3): no network. From the repo root:
#   sh tools/olympus/test_olympus.sh
# 1 fetch.py --replay on the recorded replies (tests/replies) = tests/expected-snapshot.json
# 2 guard.py: pass, a drop over 30%, a ruleset at 0, an empty first run
# 3 PSS_BuildManaged.lua --json = tests/expected-members.lua, and the
#   descriptor = PourSocialScore/PSS_Communities.lua (one rule, ruleset boxes)
# 4 the built file, plus the realm-matched fixture group, in the harness
#   (Forever): check_olympus_sync.lua
# Prints PASS olympus tools or FAIL lines; exit 1 on a failure.
here=$(cd "$(dirname "$0")" && pwd)
t="$here/tests"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0
no() { echo "FAIL olympus tools: $1"; fail=1; }

python3 "$here/fetch.py" --seeds "$t/seeds.json" --replay "$t/replies" --out "$work/snap.json" > "$work/fetch.txt" 2>&1 || no "fetch.py --replay exited $?"
cmp -s "$work/snap.json" "$t/expected-snapshot.json" || no "1 snapshot differs from tests/expected-snapshot.json"
grep -q "NOTE skipped olympus-royal-guard" "$work/fetch.txt" && no "1 ruleset 15 (Roleplay PvP) guild skipped"
grep -q "NOTE skipped olympus-renamed: name" "$work/fetch.txt" || no "1 renamed guild not skipped"
python3 "$here/fetch.py" --seeds "$t/seeds.json" --out "$work/live.json" > /dev/null 2>&1
[ $? -eq 2 ] && [ ! -f "$work/live.json" ] || no "1 a live run without secrets did not fail with nothing written"

python3 "$here/guard.py" "$work/snap.json" "$t/expected-snapshot.json" > /dev/null || no "2 guard stopped an unchanged snapshot"
python3 - "$work" <<'PY'
import json, sys
w = sys.argv[1]
s = json.load(open(w + "/snap.json"))
drop = json.loads(json.dumps(s))
for g in drop["guilds"]:
	g["members"] = g["members"][:1]
json.dump(drop, open(w + "/drop.json", "w"))
zero = json.loads(json.dumps(s))
zero["guilds"] = [g for g in zero["guilds"] if g["rs"] != "RPPVP"]
json.dump(zero, open(w + "/zero.json", "w"))
json.dump(dict(s, guilds=[]), open(w + "/empty.json", "w"))
PY
python3 "$here/guard.py" "$work/drop.json" "$work/snap.json" > "$work/g.txt"; [ $? -eq 3 ] && grep -q "below the last" "$work/g.txt" || no "2 guard passed a drop over 30%"
python3 "$here/guard.py" "$work/zero.json" "$work/snap.json" > "$work/g.txt"; [ $? -eq 3 ] && grep -q "RPPVP fell from 2 to 0" "$work/g.txt" || no "2 guard passed a ruleset at 0"
python3 "$here/guard.py" "$work/empty.json" /dev/null > /dev/null 2>&1; [ $? -eq 1 ] || no "2 guard read an unreadable last snapshot"
cd "$here/../.." || exit 1
python3 - "$work" <<'PY'
import sys
sys.path.insert(0, "tools/olympus")
import guard, json
s = json.load(open(sys.argv[1] + "/empty.json"))
assert guard.check(s, None)[2], "empty first run not stopped"
assert not guard.check(json.load(open(sys.argv[1] + "/snap.json")), None)[2], "first run stopped"
PY
[ $? -eq 0 ] || no "2 guard first run"

lua5.1 tools/PSS_BuildManaged.lua --json "$work/snap.json" "$work/members.lua" "$work/manifest.lua" 2> "$work/build.txt" || no "3 builder --json failed: $(cat "$work/build.txt")"
cmp -s "$work/members.lua" "$t/expected-members.lua" || no "3 members file differs from tests/expected-members.lua"
cmp -s "$work/manifest.lua" PourSocialScore/PSS_Communities.lua || no "3 descriptor differs from PourSocialScore/PSS_Communities.lua"
grep -q "1 duplicates dropped" "$work/build.txt" || no "3 the member in two guilds was not dropped once"
printf '{"v": 2, "guilds": [{"name": "X", "rs": "PVP", "members": ["A-B"]}]}' > "$work/bad.json"
lua5.1 tools/PSS_BuildManaged.lua --json "$work/bad.json" "$work/b1.lua" "$work/b2.lua" 2> /dev/null && no "3 builder took a member with a realm"
printf '{"v": 2, "guilds": [{"name": "X", "rs": "HC", "members": ["A B"]}]}' > "$work/bad.json"
lua5.1 tools/PSS_BuildManaged.lua --json "$work/bad.json" "$work/b1.lua" "$work/b2.lua" 2> /dev/null && no "3 builder took a guild in a ruleset with no API ruleset (HC)"

# the built Olympus group (anyRealm) plus the realm-matched fixture group
{ cat "$work/members.lua"; sed -n '/^addon.MANAGED_DATA\["fixture"\]/,$p' tools/harness/fixtures/managed-groups.lua; } > "$work/both.lua"
out=$(PSS_FLAVOUR=forever PSS_MANAGED_DATA="$work/both.lua" PSS_MANAGED_MANIFEST=tools/harness/fixtures/managed-groups-manifest.lua lua5.1 tools/harness/run.lua . - - tools/harness/check_olympus_sync.lua 2>&1 | grep -v '^|cff')
echo "$out" | grep "^FAIL"
echo "$out" | grep -q "^PASS olympus sync" || no "4 harness check_olympus_sync.lua"

[ $fail -eq 0 ] && echo "PASS olympus tools"
exit $fail
