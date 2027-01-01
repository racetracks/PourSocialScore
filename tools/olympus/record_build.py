#!/usr/bin/env python3
# Olympus sync build record (O4): after `sh tools/bump_version.sh build`,
# fills the stubs it wrote (history.txt bullet, docs/pss/06_STATUS_AND_NEXT.md
# "Now" line, docs/pss/14_BUILD_HISTORY.md entry) from the snapshot and the
# measured sizes, so the sync's PR passes the rules check with no hand edit.
#
#   python3 tools/olympus/record_build.py <snapshot> <file bytes> <resident KB> <run url>
#
# Exit 0 filled, 1 usage or a stub not found. Used by .github/workflows/olympus-sync.yml.
import datetime, json, sys


def sub(path, old, new):
	with open(path) as f:
		s = f.read()
	if old not in s:
		print("FAIL record_build: %s has no %r" % (path, old), file=sys.stderr)
		sys.exit(1)
	with open(path, "w") as f:
		f.write(s.replace(old, new, 1))


def main(argv):
	if len(argv) != 4:
		print("usage: record_build.py <snapshot> <file bytes> <resident KB> <run url>", file=sys.stderr)
		return 1
	snap = json.load(open(argv[0]))
	nb, kb, run = int(argv[1]), argv[2], argv[3]
	# players: unique names, as the builder counts them (a player in two guilds once)
	n = "{:,}".format(len({m for x in snap["guilds"] for m in x["members"]}))
	g = len(snap["guilds"])
	day = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")
	what = "the Asmongold lists (Managed Communities) now hold %s players from %d Olympus guilds on Forever, read from the Blizzard API on %s" % (n, g, day)
	sizes = "`PourSocialScore_Communities_Olympus/PSS_Olympus_Members.lua` %s bytes, %s KB resident when loaded (measured)" % ("{:,}".format(nb), kb)
	sub("history.txt", "- What changed, in plain words.", "- " + what[0].upper() + what[1:] + ".")
	sub("docs/pss/06_STATUS_AND_NEXT.md", "what changed, in one line;", "Olympus sync: %s;" % what)
	h = "docs/pss/14_BUILD_HISTORY.md"
	sub(h, "- What changed and why: (written in the PR)", "- What changed and why: %s; per ruleset `%s`; %s. Made by the Olympus sync ([run](%s))." % (what, json.dumps(snap["rulesets"]), sizes, run))
	sub(h, "- Docs updated: (written in the PR)", "- Docs updated: none (generated data; `tools/olympus/snapshot.json` is the guard's last snapshot from this build).")
	sub(h, "- Tests run: (written in the PR)", "- Tests run: in the sync run: `guard.py`, `tools/check_rules.sh`, `check_secrets.lua`, `validate_all.sh` (packed lists and Olympus checks), no API secret in any output; then `rules.yml` on the PR.")
	sub(h, "- Not shown by the simulation: (written in the PR)", "- Not shown by the simulation: real chat from listed players on Forever.")
	sub(h, "- In-game checks: (written in the PR)", "- In-game checks: O5 on Forever (rule on: a listed name is filtered whatever realm suffix chat shows; rule off: the member addon is not loaded).")
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
