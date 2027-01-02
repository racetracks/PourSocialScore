#!/bin/sh
. "$(dirname "$0")/flavours.sh"
# SavedVariables upgrade test for 2.0.1, 2.0.8, 2.0.17, 2.0.18, 2.0.19,
# 2.0.22, 2.0.35, 2.0.36, 2.0.37, 2.0.38, 2.0.39, 2.0.40, 2.0.41, 2.0.42, 2.0.43 and 2.0.44, and removals (run from the
# repo root, needs lua5.1 and git).
#   sh tools/harness/validate_all.sh
# PSS_REAL_SAVES=<dir> also loads every real save (*.lua) found under that
# directory (they are not kept in the repository).
# 2.0.18 and later: that version's code (from git) writes the save.
# 2.0.17, 2.0.8, 2.0.1: their code is not in git, so the 2.0.18 save is
# rewritten into their shape (tools/harness/downgrade.lua).
# PSS_REAL_ONLY=1 (with PSS_REAL_SAVES) runs only the statements that read
# real saves; every other section prints "SKIP real-only: <section>"
here=$(dirname "$0")
real_only=; [ "$PSS_REAL_ONLY" = 1 ] && real_only=1
if [ -n "$real_only" ] && [ -z "$PSS_REAL_SAVES" ]; then echo "real-only needs PSS_REAL_SAVES"; exit 2; fi
# The whole output is always kept in a log (PSS_VALIDATION_LOG, default
# $TMPDIR/pss-validate-last.log; tools/host_tests.sh --log uses it); the exit
# status is the run's own
if [ -z "$PSS_VALIDATION_TEE" ]; then
	log=${PSS_VALIDATION_LOG:-${TMPDIR:-/tmp}/pss-validate-last.log}
	rcfile=$(mktemp)
	echo "log: $log"
	{ PSS_VALIDATION_TEE=1 sh "$0" "$@"; echo $? > "$rcfile"; } 2>&1 | tee "$log"
	rc=$(cat "$rcfile"); rm -f "$rcfile"
	awk -v rc="$rc" 'BEGIN { cur = "(setup)"; seen[cur] = 1; n = 1; ord[1] = cur }
		/^== / { cur = substr($0, 4); if (!(cur in seen)) { seen[cur] = 1; ord[++n] = cur } }
		/^PASS/ { p[cur]++; P++ }
		/^FAIL/ || /^lua5\.1: / || /^lua: / { f[cur]++; F++ }
		/^SKIP real-only: / { K++; next }
		/^SKIP/ { k[cur]++; K++ }
		/^-- [0-9]+s, total [0-9]+s: / { i = index($0, ": "); nm = substr($0, i + 2); s[nm] += $2 + 0; tot = $4 + 0 }
		END {
			# a non-zero exit with no FAIL line (a crash) still counts as a FAIL
			if (rc + 0 != 0 && F == 0) { f[cur]++; F++ }
			print "SUMMARY section | PASS | FAIL | SKIP | seconds"
			for (i = 1; i <= n; i++) { c = ord[i]; printf "| %s | %d | %d | %d | %s |\n", c, p[c], f[c], k[c], (c in s) ? s[c] : "--" }
			printf "| total | %d | %d | %d | %s |\n", P, F, K, tot
		}' "$log" | tee -a "$log"
	echo "log: $log"
	exit "$rc"
fi
work=${TMPDIR:-/tmp}/pss-validate
rm -rf "$work"; mkdir -p "$work"
t0=1790000000
fail=0
# a check that could not run is listed and fails the run unless PSS_ALLOW_SKIP=1
# (a NOTE and exit 0 once hid a skipped comparison)
skipped=""
# the upgrade checks rebuild old versions from git history: a shallow clone
# (a Claude Code session) lacks it and the split checks then fail
if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = "true" ] && ! git cat-file -e 767c49c 2>/dev/null; then
	echo "NOTE: shallow clone without the 2.0 history; run: git fetch --depth=2000 origin main"
fi
command -v lua5.1 > /dev/null || { echo "FAIL setup: lua5.1 not found (apt-get install -y lua5.1)"; exit 1; }
if [ -z "$PSS_SCRATCH" ] && [ -e ../Pour-Social-Score_Scratch/.git ]; then
	PSS_SCRATCH=$(cd ../Pour-Social-Score_Scratch && pwd); export PSS_SCRATCH
	echo "NOTE: PSS_SCRATCH=$PSS_SCRATCH (scratch checkout beside the repo)"
fi
run_t=$(date +%s); sec_name=""
section_end() {
	now=$(date +%s)
	[ -n "$sec_name" ] && echo "-- $((now - sec_t))s, total $((now - run_t))s: $sec_name"
	rm -f "$work/.section"; sec_name=""
}
# the sections that read real saves (speed spec 7.1.1); with PSS_REAL_ONLY=1
# any other section returns 1 and its body does not run
real_section() {
	case "$1" in
	"Spyglass engine (ix_phases.sh)"|"Spyglass console (console_phases.sh)"|warehouse|split|"list records"|"sparse saves"*|"upgrade report"|"real save "*|"same saves as "*) return 0 ;;
	esac
	return 1
}
# true when the synthetic (not real-save) statements run
full() { [ -z "$real_only" ]; }
section() {
	now=$(date +%s)
	[ -n "$sec_name" ] && echo "-- $((now - sec_t))s, total $((now - run_t))s: $sec_name"
	if [ -n "$real_only" ] && ! real_section "$1"; then
		rm -f "$work/.section"; sec_name=""
		echo "SKIP real-only: $1"
		return 1
	fi
	sec_name=$1; sec_t=$now
	echo "$now $1" > "$work/.section"
	echo "== $1"
}
PSS_SECTION_TIMEOUT=${PSS_SECTION_TIMEOUT:-300}
if [ "$PSS_SECTION_TIMEOUT" != 0 ]; then
	sh "$here/validate_watchdog.sh" $$ "$work" "$PSS_SECTION_TIMEOUT" &
	wd=$!; trap 'kill $wd 2>/dev/null' EXIT
fi

if section "old builds"; then
for pair in 2.0.18:d885cd0 2.0.19:4b7066c 2.0.22:2837de0 2.0.35:9646596 2.0.36:9bfba2e 2.0.37:710d180 2.0.38:d331f82 2.0.39:24d234c 2.0.40:34092f7 2.0.41:35742b2 2.0.42:8a8a8fd 2.0.43:41444f3 2.0.44:767c49c; do
	v=${pair%%:*}; c=${pair#*:}
	mkdir -p "$work/src-$v"
	git archive "$c" | tar -x -C "$work/src-$v"
	PSS_TIME=$t0 PSS_EXPECT="$work/expect-$v.lua" \
		lua5.1 "$here/run.lua" "$work/src-$v" - "$work/sv-$v.lua" "$here/make_data.lua" | grep '^made data' || fail=1
done
for v in 2.0.17 2.0.8 2.0.1; do
	lua5.1 "$here/downgrade.lua" "$work/sv-2.0.18.lua" "$work/sv-$v.lua" "$v" > /dev/null || fail=1
	cp "$work/expect-2.0.18.lua" "$work/expect-$v.lua"
done
fi

if section "upgrades"; then
for v in 2.0.1 2.0.8 2.0.17 2.0.18 2.0.19 2.0.22 2.0.35 2.0.36 2.0.37 2.0.38 2.0.39 2.0.40 2.0.41 2.0.42 2.0.43 2.0.44; do
	out=$(sh "$here/validate.sh" "$v" "$work/sv-$v.lua" "$work/expect-$v.lua" 2>&1)
	echo "$out"
	echo "$out" | grep -q "PASS phase 3" || fail=1
	# the same save with more history than the log holds (per-person keep)
	lua5.1 "$here/overflow.lua" "$work/sv-$v.lua" "$work/sv-$v-overflow.lua" \
		"$work/expect-$v.lua" "$work/expect-$v-overflow.lua" > /dev/null || fail=1
	out=$(PSS_OVERFLOW=1 sh "$here/validate.sh" "$v+overflow" "$work/sv-$v-overflow.lua" "$work/expect-$v-overflow.lua" 2>&1)
	echo "$out"
	echo "$out" | grep -q "PASS phase 5" || fail=1
	echo "$out" | grep -q "FAIL" && fail=1
done
fi

# removals (2.0.43): a player taken off any list leaves nothing saved, and a
# built-in list member stays blocked there with a note. Run on the save each
# version's upgrade wrote (validate.sh phase 3).
for v in 2.0.1 2.0.8 2.0.17 2.0.18 2.0.19 2.0.22 2.0.35 2.0.36 2.0.37 2.0.38 2.0.39 2.0.40 2.0.41 2.0.42 2.0.43 2.0.44; do
	section "$v removals" || continue
	src=${TMPDIR:-/tmp}/pss-validate-$v/after-login2.lua
	for ph in forget1 forget2; do
		out=$(PSS_PHASE=$ph PSS_MANAGED_DATA="$here/fixtures/managed-3.9.0.163.lua" lua5.1 "$here/run.lua" . "$src" "$work/forget-$v-$ph.lua" "$here/check_forget.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS $ph" || fail=1
		src=$work/forget-$v-$ph.lua
	done
done

# guild rule blocks (2.0.39): counted once, linked to the rule, no combat
# discovery. Saves written by each version's own code (2.0.18 and later).
for v in 2.0.18 2.0.19 2.0.22 2.0.35 2.0.36 2.0.37 2.0.38 2.0.39 2.0.40 2.0.41 2.0.42 2.0.43 2.0.44; do
	section "$v guild rule" || continue
	PSS_TIME=$t0 PSS_EXPECT="$work/expect-gr-$v.lua" \
		lua5.1 "$here/run.lua" "$work/src-$v" - "$work/sv-gr-$v.lua" "$here/make_guildrule.lua" | grep '^made' || fail=1
	tm=$(lua5.1 -e "print(dofile('$work/expect-gr-$v.lua').time)")
	out=$(PSS_TIME=$((tm + 3600)) PSS_EXPECT="$work/expect-gr-$v.lua" PSS_MANAGED_DATA="$here/fixtures/managed-3.9.0.163.lua" \
		lua5.1 "$here/run.lua" . "$work/sv-gr-$v.lua" "$work/sv-gr-$v-after.lua" "$here/check_guildrule.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS guild rule" || fail=1
	# the saved rule keeps no statistics of its own
	lua5.1 -e "dofile('$work/sv-gr-$v-after.lua'); assert(PSS_CountsDB.builtinStats.PSSG0001 == nil, 'rule stats saved'); assert(PSS_CountsDB.guildRuleCountsV1 == true)" || fail=1
done

# group and whisper alerts (2.0.44), on a fresh save
if section "alerts"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_alerts.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS alerts" || fail=1
fi

# the ignore auto-reply echo (issue 183): hidden only while the option is off
if section "ignore reply echo"; then
for fl in $FLAVOURS; do
	out=$(PSS_FLAVOUR=$fl lua5.1 "$here/run.lua" . - - "$here/check_ignorereply.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS ignorereply" || fail=1
done
fi

# the PSS window (3.4.0) and the back end on demand: PourSocialScore_GUI and
# _Libraries load only when needed; /pss gui, Friends / Social and the Addon
# Compartment open it (3.4.0.23, D1; the window's folder from 3.4.0.25, D2)
if section "new window on demand"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_tui.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS tui" || fail=1
fi

# the selected tab's art per flavour (3.8.0.141, TST-00984)
if section "tab art per flavour"; then
for fl in $FLAVOURS; do
	out=$(PSS_FLAVOUR=$fl lua5.1 "$here/run.lua" . - - "$here/check_tabs.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS tabs" || fail=1
done
fi

# graphics settings (3.5.0, /pss gfx, Camelot): the logic, the history, keep
# and revert, Retail and a client without the console API; the popup, the
# keep prompt after a /reload (the apply run writes a save with a change
# waiting, each login run answers it another way) and the History view.
# The saves they write join the schema check below.
if section "graphics settings"; then
for ph in logic history keep; do
	out=$(PSS_PHASE=$ph PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - "$work/gfx-$ph.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS gfx $ph" || fail=1
done
out=$(PSS_PHASE=retail lua5.1 "$here/run.lua" . - "$work/gfx-retail.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS gfx retail" || fail=1
out=$(PSS_GFX_NOAPI=1 PSS_PHASE=noapi PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - - "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS gfx noapi" || fail=1
out=$(PSS_GFX_OLDAPI=1 PSS_PHASE=noapi PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - - "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS gfx noapi" || fail=1
for ph in popup history_ui; do
	out=$(PSS_PHASE=$ph PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - "$work/gfx-$ph.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS gfx $ph" || fail=1
done
out=$(PSS_PHASE=apply PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - "$work/gfx-apply.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS gfx apply" || fail=1
for run in keep timeout escape revert; do
	out=$(PSS_GFX_RUN=$run PSS_GFX_SET=graphicsQuality=2 PSS_RELOAD=1 PSS_PHASE=reload PSS_CAMELOT=1 lua5.1 "$here/run.lua" . "$work/gfx-apply.lua" "$work/gfx-reload-$run.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | sed "s/^PASS gfx reload/PASS gfx reload ($run)/"
	echo "$out" | grep -q "PASS gfx reload" || fail=1
done
# a login after the prompt was answered: nothing waits, neither part loads
out=$(PSS_GFX_RUN=none PSS_GFX_SET=graphicsQuality=2 PSS_RELOAD=1 PSS_PHASE=reload PSS_CAMELOT=1 lua5.1 "$here/run.lua" . "$work/gfx-reload-keep.lua" "$work/gfx-reload-none.lua" "$here/check_gfx.lua" 2>&1 | grep -v '^|cff')
echo "$out" | sed "s/^PASS gfx reload/PASS gfx reload (none)/"
echo "$out" | grep -q "PASS gfx reload" || fail=1
fi

# macro helper (3.5.0, /pss macro, Camelot): the shipped data, create and
# update by name per store (account or character per macro, set, default
# or the command word), the class gate, preview, room, combat, no API,
# Retail, login, and the memory budget (resident, garbage, nothing kept)
if section "macro helper"; then
for ph in data global wrongclass dynicon combat list login memory; do
	out=$(PSS_PHASE=$ph PSS_CAMELOT=1 lua5.1 "$here/run.lua" . - "$work/macro-$ph.lua" "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS macro $ph" || fail=1
done
for ph in class stores; do
	out=$(PSS_PHASE=$ph PSS_CAMELOT=1 PSS_CLASS=WARRIOR lua5.1 "$here/run.lua" . - "$work/macro-$ph.lua" "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS macro $ph" || fail=1
done
out=$(PSS_PHASE=priest PSS_CAMELOT=1 PSS_CLASS=PRIEST lua5.1 "$here/run.lua" . - "$work/macro-priest.lua" "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS macro priest" || fail=1
out=$(PSS_PHASE=shaman PSS_CAMELOT=1 PSS_CLASS=SHAMAN lua5.1 "$here/run.lua" . - "$work/macro-shaman.lua" "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS macro shaman" || fail=1
out=$(PSS_PHASE=existing PSS_CAMELOT=1 PSS_MACRO_SEED="a:Trinket 1=/say hi;a:Other=/dance;c:Trinket 2=/say char" lua5.1 "$here/run.lua" . - - "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS macro existing" || fail=1
for max in 1,18 2,18; do
	out=$(PSS_PHASE=full PSS_CAMELOT=1 PSS_MACRO_MAX=$max PSS_MACRO_SEED="a:Keep=/x" lua5.1 "$here/run.lua" . - - "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | sed "s/^PASS macro full/PASS macro full ($max)/"
	echo "$out" | grep -q "PASS macro full" || fail=1
done
out=$(PSS_PHASE=dynicon PSS_CAMELOT=1 PSS_MACRO_DYNICON=1 lua5.1 "$here/run.lua" . - - "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out" | sed "s/^PASS macro dynicon/PASS macro dynicon (dynamic icon)/"
echo "$out" | grep -q "PASS macro dynicon" || fail=1
out=$(PSS_PHASE=noapi PSS_CAMELOT=1 PSS_MACRO_NOAPI=1 lua5.1 "$here/run.lua" . - - "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS macro noapi" || fail=1
out=$(PSS_PHASE=retail lua5.1 "$here/run.lua" . - "$work/macro-retail.lua" "$here/check_macro.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS macro retail" || fail=1
fi

# /pss version (TST-00995): the rows of check_version.lua on each flavour
if section "pss version"; then
for flv in $FLAVOURS; do
	out=$(PSS_FLAVOUR=$flv lua5.1 "$here/run.lua" . - - "$here/check_version.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS version $flv" || fail=1
done
fi

# addon manager (3.6.0, /pss acp, /acp and the AddOns tab): every phase of
# check_addons.lua on Retail and on Camelot (addons_phases.sh)
if section "addon manager"; then
sh "$here/addons_phases.sh" "$work" || fail=1
fi

# Enabled components (issue 181): defaults, the Options section, each
# component off and on, a simulated reload (components_phases.sh)
if section "enabled components"; then
sh "$here/components_phases.sh" "$work" || fail=1
fi

# The chat filter's registration (W-8): a refused add, another addon's rebuild, a faulted start-up
# stage, the client's list in both shapes (filterreg_phases.sh)
if section "chat filter registration"; then
sh "$here/filterreg_phases.sh" "$work/filterreg" || fail=1
fi

# PSS Drop Cheapest Thing (money-helper): scan, filters, act, command, button,
# round trips, the log, the merchant button, off = zero cost (dtt_phases.sh)
if section "drop cheapest thing"; then
sh "$here/dtt_phases.sh" || fail=1
fi

# the service bus and its gates (service-bus-helper): record sets, calls,
# isolation, budgets, the GUI boundary, the scratch design-proof gate when
# PSS_SCRATCH names a scratch checkout (bus_phases.sh)
if section "service bus"; then
sh "$here/bus_phases.sh" || fail=1
fi

# the Spyglass engine (search-helper phase A): check_ix.lua on Retail and Camelot, the real-save phases on
# every save when PSS_REAL_SAVES is set (ix_phases.sh)
section "Spyglass engine (ix_phases.sh)"
sh "$here/ix_phases.sh" || fail=1
sh "$here/jrn_phases.sh" || fail=1

section "Spyglass console (console_phases.sh)"
sh "$here/console_phases.sh" || fail=1

# the warehouse (warehouse-helper, one build 3.7.0.106): every phase of
# check_wh.lua on Retail and Camelot (wh_phases.sh)
section "warehouse"
full && { sh "$here/wh_phases.sh" || fail=1; }
# more of it: 200 random worlds, every service failing (also at the login of each real save), the 34
# mutants (each must fail a check), and the real saves with the Warehouse on and off again
full && { PSS_MODEL_SEEDS=${PSS_MODEL_SEEDS:-200} sh "$here/wh_phases.sh" model || fail=1; }
sh "$here/wh_faults.sh" ${PSS_REAL_SAVES:+"$PSS_REAL_SAVES"} || fail=1
full && { sh "$here/wh_mutants.sh" || fail=1; }
[ -n "$PSS_REAL_SAVES" ] && { sh "$here/wh_realsaves.sh" "${PSS_SAME_AS:-origin/main}" "$PSS_REAL_SAVES" || fail=1; }

# the new window's Libraries maths (3.4.0-dev005): pane numbers equal the
# core's counts, slices, back / forward, throttle
if section "new window maths"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_viewquery.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS viewquery" || fail=1
fi

# the new window's Player Ignore List tab (3.4.0-dev007)
if section "new window Players tab"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_players.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS players" || fail=1
fi

# the new window's right-click menus (3.4.0.21)
if section "new window right-click menus"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_menus.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS menus" || fail=1
fi

# the new window's Guild Ignore List tab, part 1 (3.4.0-dev008)
if section "new window Guilds tab"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_guilds.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS guilds" || fail=1
fi

# the view functions moved out of the window's drawing files (W2)
if section "view functions"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_viewfns.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS viewfns" || fail=1
fi

# the new window's Chat Filters tab (3.4.0-dev010)
if section "new window Chat Filters tab"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_filters.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS filters" || fail=1
fi

# the new window's Events tab (3.4.0-dev011)
if section "new window Events tab"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_events.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS events" || fail=1
fi

# the new window's Options and Import/Export tabs (3.4.0-dev012)
if section "new window Options and Import/Export tabs"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_options.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL|^lua5\.1: "
echo "$out" | grep -q "PASS options" || fail=1
fi

# window tidy W2: logic of the Events, Options and Chat Filters tabs in Libraries
if section "window tidy W2 (Events, Options, Filters)"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_w2b.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS w2b" || fail=1
fi

# secret values: chat, unit and hook values checked, never kept (3.4.0.14)
if section "secret values"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_secrets.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "PASS secrets" || fail=1
fi

# names (core uplift N1, 3.4.1.32): M.PSS_NormName joins every name; keys
# unchanged, the Camelot surname rule, secrets
if section "names"; then
for fl in $FLAVOURS; do
	out=$(PSS_FLAVOUR=$fl lua5.1 "$here/run.lua" . - - "$here/check_names.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -E "names:|PASS|FAIL"
	echo "$out" | grep -q "PASS names" || fail=1
done
fi

# Blizzard's ignore list (core uplift B1, 3.4.1.35): PSS is authoritative.
# Flow on a fresh save: the per-player tick, a Blizzard ignore moving into
# PSS and off Blizzard's list, removal both ways, a full list. Then a
# 3.4.1.34-style save (global option on) through upgrade step 8 and the
# login sync, with Blizzard's list there at once and arriving late.
if section "blizzard ignore"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_blizzard.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "blizzard|PASS|FAIL"
echo "$out" | grep -q "PASS blizzard" || fail=1
PSS_PHASE=make lua5.1 "$here/run.lua" . - "$work/bz-make.lua" "$here/check_blizzard.lua" | grep -q "PASS blizzard make" || fail=1
for late in "" 1; do
	out=$(PSS_PHASE=login PSS_BLIZZ_IGNORES="Alpha;Stranger" PSS_BLIZZ_LATE=$late lua5.1 "$here/run.lua" . "$work/bz-make.lua" - "$here/check_blizzard.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -E "blizzard|PASS|FAIL"
	echo "$out" | grep -q "PASS blizzard login" || fail=1
done
fi

# one window (3.4.0.25, D2): upgrade step 7 prunes euiIntegration (held in
# PSS_OptionsDB, no longer an option) and the old window's sizes, column
# widths and places, keeps the window's own; a PourSocialScore_EllesmereUI
# folder left on disk is named once, at the first login after the upgrade
if section "cutover"; then
lua5.1 "$here/run.lua" . - "$work/co-0.lua" > /dev/null 2>&1
cat >> "$work/co-0.lua" <<'SV'
PourSocialScoreDB.upgrade.step = 6
PSS_OptionsDB.euiIntegration = true
PSS_OptionsDB.windowSizes = { main = { 900, 600 }, guildDetail = { 400, 300 } }
PSS_OptionsDB.columnWidths = { players = { 120, 80 } }
PSS_OptionsDB.windowPoints = { PSS = { "CENTER", "CENTER", 0, 0 }, PSSGuildDetail = { "LEFT", "LEFT", 5, 5 },
	PSS_Window = { "TOPLEFT", "TOPLEFT", 300, -200 }, PSS_WindowTab = "guilds" }
SV
mkdir -p "$work/old/PourSocialScore_EllesmereUI"
printf '## Interface: 120007\n## LoadOnDemand: 1\n' > "$work/old/PourSocialScore_EllesmereUI/PourSocialScore_EllesmereUI.toc"
co1=$(PSS_EXTRA_ADDONS="$work/old/PourSocialScore_EllesmereUI" PSS_PHASE=1 lua5.1 "$here/run.lua" . "$work/co-0.lua" "$work/co-1.lua" "$here/check_cutover.lua" 2>&1)
co2=$(PSS_EXTRA_ADDONS="$work/old/PourSocialScore_EllesmereUI" PSS_PHASE=2 lua5.1 "$here/run.lua" . "$work/co-1.lua" "$work/co-2.lua" "$here/check_cutover.lua" 2>&1)
printf "%s\n%s\n" "$co1" "$co2" | grep -E "PASS|FAIL"
note="safe to delete from Interface"
if echo "$co1" | grep -q "PASS cutover 1" && echo "$co2" | grep -q "PASS cutover 2" &&
	[ "$(echo "$co1" | grep -c "$note.*PourSocialScore_EllesmereUI")" = 1 ] && ! echo "$co2" | grep -q "$note"; then
	echo "PASS cutover (old folder named once)"
else
	echo "$co1"; echo "$co2"; echo "FAIL cutover"; fail=1
fi
# no folder left: no note
co3=$(lua5.1 "$here/run.lua" . "$work/co-0.lua" - 2>&1)
echo "$co3" | grep -q "$note" && { echo "FAIL cutover: the note without an old folder"; fail=1; }
fi

# shipped guild lists on demand (3.0): PourSocialScore_Communities loads
# only when the rule is on or members are needed. 3.9.0.165 ships OLYMPUS
# with no members, so the member logic runs on the 3.9.0.163 list
# (PSS_MANAGED_DATA, run.lua) and the shipped list has its own check.
# The one Asmongold rule and its ruleset boxes (3.9.1.171) run on the two-group fixture
# (fixtures/managed-groups.lua and its manifest), and its upgrade on the
# fixtures/olympus_*_sv.lua saves.
managed_fixture="$here/fixtures/managed-3.9.0.163.lua"
if section "Communities on demand"; then
out=$(PSS_MANAGED_DATA="$managed_fixture" lua5.1 "$here/run.lua" . - - "$here/check_communities.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS communities" || fail=1
out=$(PSS_MANAGED_DATA="$managed_fixture" lua5.1 "$here/run.lua" . - - "$here/check_communities_seen.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS communities seen" || fail=1
out=$(PSS_MANAGED_DATA="$managed_fixture" lua5.1 "$here/run.lua" . - - "$here/check_seam.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS seam" || fail=1
out=$(PSS_MANAGED_DATA="$here/fixtures/managed-olympus-empty.lua" lua5.1 "$here/run.lua" . "$here/fixtures/managed_retire_sv.lua" - "$here/check_communities_shipped.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS communities shipped" || fail=1
out=$(PSS_MANAGED_DATA="$here/fixtures/managed-groups.lua" PSS_MANAGED_MANIFEST="$here/fixtures/managed-groups-manifest.lua" lua5.1 "$here/run.lua" . - - "$here/check_olympus_split.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS olympus split" || fail=1
# the rule's ruleset boxes on the Chat Filters tab, all three looks (3.9.1.171)
out=$(PSS_MANAGED_DATA="$here/../olympus/tests/expected-members.lua" lua5.1 "$here/run.lua" . - - "$here/check_olympus_window.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS olympus window" || fail=1
# the Olympus sync tools (O3): fetch.py on the recorded API replies, guard.py,
# the builder's --json and the built file in game (Forever); no network
out=$(sh "$here/../olympus/test_olympus.sh" 2>&1)
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS olympus tools" || fail=1
# step 16 (3.9.1.171): one rule, ruleset boxes, the own-rule cleanup; each
# save logged in twice (the second login changes and reports nothing)
for c in on off fmt1 s15all s15one s15none s15sub clean; do
	md=; [ "$c" = clean ] && md="PSS_MANAGED_DATA=$here/../olympus/tests/expected-members.lua"
	out=$(env $md PSS_OLY_CASE=$c lua5.1 "$here/run.lua" . "$here/fixtures/olympus_${c}_sv.lua" "$work/oly-$c.lua" "$here/check_olympus_upgrade.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -E "PASS|FAIL"
	echo "$out" | grep -q "^PASS olympus upgrade $c" || fail=1
	out=$(env $md PSS_OLY_CASE=$c PSS_OLY_AGAIN=1 lua5.1 "$here/run.lua" . "$work/oly-$c.lua" - "$here/check_olympus_upgrade.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -E "PASS|FAIL"
	echo "$out" | grep -q "^PASS olympus upgrade $c again" || fail=1
done
# the same save left at step 12 by the 3.9.0.164 test build: step 14 removes the guilds (3.9.1.167)
sed 's/step = 11, version = "3.9.0.163"/step = 12, version = "3.9.0.164"/' "$here/fixtures/managed_retire_sv.lua" > "$work/managed-164.lua"
out=$(PSS_MANAGED_DATA="$here/fixtures/managed-olympus-empty.lua" lua5.1 "$here/run.lua" . "$work/managed-164.lua" - "$here/check_communities_shipped.lua" 2>&1 | grep -v '^|cff')
echo "$out" | sed 's/^PASS communities shipped$/PASS communities shipped (a 3.9.0.164 save)/'
echo "$out" | grep -q "PASS communities shipped" || fail=1
fi

# step 17 (3.9.1.178): Forever names saved "First Last-<own surname>" are
# repaired with identical counters; a second login changes nothing; a
# character without a surname changes nothing
if section "surname repair"; then
sr="env PSS_FLAVOUR=forever PSS_REALM_LATE=never"
out=$($sr PSS_SURNAME=News lua5.1 "$here/run.lua" . "$here/fixtures/surname_realm_sv.lua" "$work/sr-1.lua" "$here/check_surname_repair.lua" 2>&1)
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS surname repair repair" || fail=1
echo "$out" | grep -q "4 name(s) saved with your surname as their realm repaired" && echo "$out" | grep -q "2 member name(s) saved with your surname as their realm repaired" || { echo "FAIL surname repair: no report line"; fail=1; }
out=$($sr PSS_SURNAME=News PSS_SR_CASE=again lua5.1 "$here/run.lua" . "$work/sr-1.lua" - "$here/check_surname_repair.lua" 2>&1)
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS surname repair again" || fail=1
echo "$out" | grep -q "surname as their realm" && { echo "FAIL surname repair: the second login reported a repair"; fail=1; }
out=$($sr PSS_SR_CASE=nosur lua5.1 "$here/run.lua" . "$here/fixtures/surname_realm_sv.lua" - "$here/check_surname_repair.lua" 2>&1)
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "^PASS surname repair nosur" || fail=1
fi

# packed lists (3.0 Step 5.1): the same members as the unpacked dev16 list
if section "packed lists"; then
git show ba5483a:PourSocialScore_Communities/PSS_GuildIgnore_Managed.lua > "$work/managed-dev16.lua"
out=$(PSS_MANAGED_DATA="$managed_fixture" PSS_OLD_MANAGED="$work/managed-dev16.lua" lua5.1 "$here/run.lua" . - - "$here/check_packed.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "PASS packed" || fail=1
fi

# saved data split (3.0): the Options tables, key routing, undo and reset,
# on a fresh save and an upgraded 2.0.44 save
if section "saved data"; then
for sv in - "$work/sv-2.0.44.lua"; do
	out=$(lua5.1 "$here/run.lua" . "$sv" - "$here/check_saveddata.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -q "PASS saved data" && echo "PASS saved data ($sv)" || { echo "$out"; echo "FAIL saved data on $sv"; fail=1; }
done
fi

# split (3.0 Steps 4.2 to 4.5): a 2.0 save keeps every count after its data
# moves to PourSocialScore_Options and PourSocialScore_Logging (dev12 build vs
# this one), each move prints one line (2.0.1 to 2.0.17 saves have no shared
# block log to move), and the next login moves nothing
# the checks about saved data (split, upgrades, forward, same saves) run as a
# fresh install: the Enabled components at their defaults, so no option the
# harness adds changes a count or a saved byte (issue 181; run.lua PSS_COMPONENTS)
export PSS_COMPONENTS=none
section "split"
rm -rf "$work/src-prev"; mkdir -p "$work/src-prev"
git archive c5c8296 | tar -x -C "$work/src-prev"
git show 3cf8ed6:PourSocialScore_Communities/PSS_GuildIgnore_Managed.lua > "$work/managed-pre-n3.lua"
# the built-ins this tree adds over the previous one count as filters (3.9.1.168)
newb=$(grep -c 'id = "PSSG' PourSocialScore/PSS_Communities.lua)
oldb=$(cat "$work/src-prev/PourSocialScore/PSS_Communities.lua" 2>/dev/null | grep -c 'id = "PSSG')
newb=$((newb - oldb))
# (and the text built-ins it adds, 3.9.1.179: Filter Mages, Filter Warlock Summons)
newt=$(grep -c '^filterDefID.*"PSS0' PourSocialScore/PSS_ChatFilters.lua)
oldt=$(grep -c '^filterDefID.*"PSS0' "$work/src-prev/PourSocialScore/PSS_ChatFilters.lua" 2>/dev/null)
newb=$((newb + newt - oldt))
splitsaves=; full && splitsaves="$work/sv-2.0.1.lua $work/sv-2.0.40.lua $work/sv-2.0.44.lua $work/sv-gr-2.0.44.lua"
# (2.0-layout saves only: a 3.x save already has PSS_OptionsDB, and the
# old build cannot read it)
[ -n "$PSS_REAL_SAVES" ] && splitsaves="$splitsaves $(find -L "$PSS_REAL_SAVES/" -name 'PourSocialScore.lua' -exec grep -L '^PSS_OptionsDB = ' {} +)"
# (3.9.1.165: the shipped guild rules, their members and the members' counts
# (and their notes) are gone by design, upgrade step 12; only the player's own guild rules are
# compared here, and check_real.lua checks their members on the real saves)
ownonly() { awk -F= '$1 == "N guildRulesShipped" { s = $2; next } $1 == "N guildRules" { r = $2; next }
	$1 == "N membersShown" || $1 == "N membersStored" || $1 == "N memberNotes" || $1 ~ /^N memberCounts/ { next } { print }
	END { print "N ownGuildRules=" r - s }'; }
for sv in $splitsaves; do
	# (optionsSet: dev12 saved every option; since 3.0.0-dev16 only changed
	# ones are saved, and optionsChanged is the count compared. leftMarks:
	# counted since 3.0.0-dev18, which drops marks the shipped list no longer
	# needs; membersShown is the count compared)
	# (log and keep sizes change at 3.2: people's lines leave the log, their
	# world chat is no longer kept; stats24h: the hourly blockStats table
	# the old build reports is pruned from 3.3.0-dev002)
	# (membersShown: the 3.4.1.37 rebuild (N3) dropped 196 surname-as-realm
	# names the old build still ships; a stored member under one of those
	# names now counts on its own, surname_stored.lua)
	drop=$((196 - $(lua5.1 "$here/surname_stored.lua" "$work/managed-pre-n3.lua" "$sv")))
	lua5.1 "$here/run.lua" "$work/src-prev" "$sv" - "$here/dump_counts.lua" 2>&1 | grep '^N ' | grep -v "^N optionsSet=\|^N kept\|^N logLines\|^N stats24h" |
		awk -F= -v drop=$drop -v newb=$newb '$1 == "N membersShown" { print $1 "=" $2 - drop; next } $1 == "N filters" { print $1 "=" $2 + newb; next } { print }' | ownonly > "$work/split-a.txt"
	lua5.1 "$here/run.lua" . "$sv" "$work/split-1.lua" "$here/dump_counts.lua" > "$work/split-b.txt" 2>&1
	lua5.1 "$here/run.lua" . "$work/split-1.lua" - "$here/dump_counts.lua" > "$work/split-c.txt" 2>&1
	# step 15 turns on the sub-rules of a save with the parent rule on (decision 9)
	subon=$(sed -n 's/.*[^0-9]\([0-9][0-9]*\) sub-rule(s) turned on with their community rule.*/\1/p' "$work/split-b.txt")
	awk -F= -v subon=${subon:-0} '$1 == "N filtersBuiltinOn" { print $1 "=" $2 + subon; next } { print }' "$work/split-a.txt" > "$work/split-a2.txt"
	mv "$work/split-a2.txt" "$work/split-a.txt"
	if [ -s "$work/split-a.txt" ] && grep '^N ' "$work/split-b.txt" | grep -v '^N leftMarks=\|^N kept\|^N logLines' | ownonly | diff "$work/split-a.txt" - > /dev/null &&
		grep '^N ' "$work/split-c.txt" | grep -v '^N leftMarks=\|^N kept\|^N logLines' | ownonly | diff "$work/split-a.txt" - > /dev/null &&
		[ "$(grep -c 'Saved data moved to PourSocialScore_Options' "$work/split-b.txt")" = 1 ] &&
		[ "$(grep -c 'Saved data moved to PourSocialScore_Logging' "$work/split-b.txt")" -le 1 ] && ! grep -q 'Saved data moved' "$work/split-c.txt"; then
		echo "PASS split ($sv)"
	else
		grep '^N ' "$work/split-b.txt" | grep -v '^N leftMarks=\|^N kept\|^N logLines' | ownonly | diff "$work/split-a.txt" -
		echo "FAIL split on $sv"; fail=1
	fi
done

# the saved log (3.2.0-dev007): one group per owner, every line comes back
unset PSS_COMPONENTS
if section "saved log"; then
PSS_NOTE="$work/savedlog.txt" PSS_PHASE=1 lua5.1 "$here/run.lua" . - "$work/savedlog.lua" "$here/check_savedlog.lua" 2>&1 | grep -E "PASS|FAIL|saved log:" > "$work/savedlog-1.txt"
PSS_NOTE="$work/savedlog.txt" PSS_PHASE=2 lua5.1 "$here/run.lua" . "$work/savedlog.lua" - "$here/check_savedlog.lua" 2>&1 | grep -E "PASS|FAIL|was:|now:" >> "$work/savedlog-1.txt"
cat "$work/savedlog-1.txt"
grep -q "PASS saved log 1" "$work/savedlog-1.txt" && grep -q "PASS saved log 2" "$work/savedlog-1.txt" || fail=1
fi

# PourSocialScore_Logging on demand (3.0 Step 4.4): not loaded at a normal
# login, lines wait in the outbox over a logout, opening the history or 200
# waiting lines load it
if section "on demand"; then
for sv in - "$work/sv-2.0.44.lua"; do
	lua5.1 "$here/run.lua" . "$sv" "$work/od-0.lua" > /dev/null 2>&1
	src=$work/od-0.lua
	for ph in 1 2 3; do
		[ $ph = 3 ] && src=$work/od-1.lua
		out=$(PSS_PHASE=$ph lua5.1 "$here/run.lua" . "$src" "$work/od-$ph.lua" "$here/check_ondemand.lua" 2>&1 | grep -v '^|cff')
		echo "$out" | grep -q "PASS on demand $ph" && echo "PASS on demand $ph ($sv)" || { echo "$out"; echo "FAIL on demand $ph on $sv"; fail=1; }
		src=$work/od-$ph.lua
	done
done
fi

# memory cleanup and the Logging quiet load without timers (3.4.1.52)
if section "gc"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_gc.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS gc" || fail=1
fi

# capture events only while they can be used (P3, 3.4.1.52)
if section "capture"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_capture.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS capture" || fail=1
fi

# purge by owner (core uplift S1, 3.4.1.49): a removal never loads Logging;
# the owner is marked and their saved lines go when it loads, a person
# listed again keeps only their new lines, full marks load it at once
if section "purge"; then
lua5.1 "$here/run.lua" . - "$work/pg-0.lua" > /dev/null 2>&1
src=$work/pg-0.lua
for ph in 1 2 3 4; do
	[ $ph = 4 ] && src=$work/pg-1.lua
	out=$(PSS_PHASE=$ph lua5.1 "$here/run.lua" . "$src" "$work/pg-$ph.lua" "$here/check_purge.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -q "PASS purge $ph" && echo "PASS purge $ph" || { echo "$out"; echo "FAIL purge $ph"; fail=1; }
	src=$work/pg-$ph.lua
done
fi

# member field accessors (core uplift S2, 3.4.1.50): a record without the
# fields S3 stops saving reads the same through M.PSS_Member*; counts
# without total; the member count never reads the saved memberCount
if section "accessors"; then
lua5.1 "$here/run.lua" . - "$work/ac-0.lua" > /dev/null 2>&1
out=$(lua5.1 "$here/run.lua" . "$work/ac-0.lua" "$work/ac-1.lua" "$here/check_accessors.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -q "PASS accessors" && echo "PASS accessors" || { echo "$out"; echo "FAIL accessors"; fail=1; }
fi

# Player Ignore List records (core uplift S2b, 3.4.1.51): every save the
# harness uses (a new one, the planted 3.4.1.50 save with four listed players
# in the old layout, the 2.0 test saves, every real save) moves to one record
# per entry on one login with the same counters; a second login changes
# nothing and keeps unknown fields; entries added and removed in the middle
# never drift; removing a player still clears their record and history
section "list records"
lrsaves=
if full; then
	lua5.1 "$here/check_listrecords.lua" --plant "$work/lr-plant.lua" > /dev/null || fail=1
	lrsaves="- $work/lr-plant.lua $work/sv-2.0.1.lua $work/sv-2.0.40.lua $work/sv-2.0.44.lua $work/sv-gr-2.0.44.lua"
fi
[ -n "$PSS_REAL_SAVES" ] && lrsaves="$lrsaves $(find -L "$PSS_REAL_SAVES/" -name 'PourSocialScore.lua')"
lrfail=0
for sv in $lrsaves; do
	for ph in login again drift; do
		case $ph in
			login) from=$sv; to="$work/lr-1.lua"; raw=$sv ;;
			again) from="$work/lr-1.lua"; to="$work/lr-2.lua"; raw="$work/lr-1.lua" ;;
			drift) from=$sv; to=-; raw=$sv ;;
		esac
		out=$(PSS_PHASE=$ph PSS_SV_IN="$raw" lua5.1 "$here/run.lua" . "$from" "$to" "$here/check_listrecords.lua" 2>&1 | grep -v '^|cff')
		echo "$out" | grep -q "PASS list records $ph" || { echo "$out"; echo "FAIL list records $ph ($sv)"; lrfail=1; }
	done
	lua5.1 tools/check_schema.lua --saves "$work/lr-1.lua" "$work/lr-2.lua" || lrfail=1
	# the unstripped undo guarantee (A13): login 2 differs from login 1 only by the undo slot, login 3 equals login 2
	# (not the planted 3.4.1.50 save: its second login repairs a name's case on main too)
	if [ "$sv" != "$work/lr-plant.lua" ]; then
		lua5.1 "$here/run.lua" . "$work/lr-2.lua" "$work/lr-3.lua" > /dev/null 2>&1
		lua5.1 "$here/undo_check.lua" 1-to-2 "$work/lr-1.lua" "$work/lr-2.lua" > /dev/null || { echo "FAIL undo 1-to-2 ($sv)"; lrfail=1; }
		lua5.1 "$here/undo_check.lua" same "$work/lr-2.lua" "$work/lr-3.lua" > /dev/null || { echo "FAIL undo same ($sv)"; lrfail=1; }
	fi
done
[ $lrfail -eq 0 ] && echo "PASS list records ($(echo $lrsaves | wc -w) saves)" || { echo "FAIL list records"; fail=1; }

# Sparse records and the SavedVariables performance cleanup (core uplift S3,
# 3.4.1.52, upgrade step 10): a 3.4.1.51 save with a rule over the 1500 cap,
# every kind of member record, players, custom chat filters with no id and
# history under their texts migrates in one login (cap, sparse records,
# switches, ids and their history), the next login changes nothing, the
# saved file is sparse; the Camelot name repair on a Camelot stub (and not on
# Retail); then every save the harness has (a new one, the 2.0 test saves,
# every real save) shows the same through the accessors as the previous
# build, in the migrating login and when the sparse file is read back, and
# the previous build and 3.4.0.29 read it without an error
if section "sparse records"; then
lua5.1 "$here/run.lua" . - "$work/sp-base.lua" > /dev/null 2>&1
lua5.1 "$here/check_sparse.lua" --plant "$work/sp-base.lua" "$work/sp-plant.lua" > /dev/null || fail=1
lua5.1 "$here/check_sparse.lua" --plant "$work/sp-base.lua" "$work/sp-plant-unique.lua" unique > /dev/null || fail=1
lua5.1 "$here/run.lua" . "$work/sp-plant.lua" "$work/sp-1.lua" > "$work/sp-1.out" 2>&1
for ph in login again; do
	if [ $ph = login ]; then from="$work/sp-plant.lua"; else from="$work/sp-1.lua"; fi
	out=$(PSS_PHASE=$ph PSS_LOGIN_OUT="$work/sp-1.out" lua5.1 "$here/run.lua" . "$from" - "$here/check_sparse.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -E "PASS|FAIL"
	echo "$out" | grep -q "PASS sparse $ph" || fail=1
done
lua5.1 "$here/run.lua" . "$work/sp-1.lua" "$work/sp-2.lua" > "$work/sp-2.out" 2>&1
lua5.1 "$here/run.lua" . "$work/sp-2.lua" "$work/sp-3.lua" > "$work/sp-3.out" 2>&1
lua5.1 "$here/undo_check.lua" 1-to-2 "$work/sp-1.lua" "$work/sp-2.lua" || fail=1
lua5.1 "$here/undo_check.lua" same "$work/sp-2.lua" "$work/sp-3.lua" || fail=1
lua5.1 "$here/strip_undo.lua" "$work/sp-1.lua" "$work/sp-1s.lua"; lua5.1 "$here/strip_undo.lua" "$work/sp-2.lua" "$work/sp-2s.lua"
cmp -s "$work/sp-1s.lua" "$work/sp-2s.lua" && ! grep -q "Upgrading your saved data" "$work/sp-2.out" || { echo "FAIL sparse: a second login changed the save or reported"; fail=1; }
lua5.1 "$here/check_sparse.lua" --after "$work/sp-1.lua" ids || fail=1
lua5.1 tools/check_schema.lua --saves "$work/sp-1.lua" "$work/sp-2.lua" || fail=1
# Camelot (the shipped names come from the 3.9.0.163 member list, 3.9.1.165)
export PSS_MANAGED_DATA="$managed_fixture"
PSS_CAMELOT=1 PSS_PHASE=names PSS_NOTE="$work/cam-names.txt" lua5.1 "$here/run.lua" . - - "$here/check_sparse.lua" > /dev/null 2>&1
lua5.1 "$here/check_sparse.lua" --plant-camelot "$work/sp-base.lua" "$work/cam-names.txt" "$work/cam-plant.lua" > /dev/null || fail=1
ship=$(head -1 "$work/cam-names.txt")
PSS_CAMELOT=1 lua5.1 "$here/run.lua" . "$work/cam-plant.lua" "$work/cam-1.lua" > "$work/cam-1.out" 2>&1
out=$(PSS_SHIPPED="$ship" PSS_FIRST=1 PSS_LOGIN_OUT="$work/cam-1.out" PSS_CAMELOT=1 PSS_PHASE=camelot lua5.1 "$here/run.lua" . "$work/cam-plant.lua" - "$here/check_sparse.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "PASS sparse camelot" || fail=1
PSS_CAMELOT=1 lua5.1 "$here/run.lua" . "$work/cam-1.lua" "$work/cam-2.lua" > /dev/null 2>&1
PSS_CAMELOT=1 lua5.1 "$here/run.lua" . "$work/cam-2.lua" "$work/cam-3.lua" > /dev/null 2>&1
lua5.1 "$here/undo_check.lua" 1-to-2 "$work/cam-1.lua" "$work/cam-2.lua" || fail=1
lua5.1 "$here/undo_check.lua" same "$work/cam-2.lua" "$work/cam-3.lua" || fail=1
lua5.1 "$here/strip_undo.lua" "$work/cam-1.lua" "$work/cam-1s.lua"; lua5.1 "$here/strip_undo.lua" "$work/cam-2.lua" "$work/cam-2s.lua"
cmp -s "$work/cam-1s.lua" "$work/cam-2s.lua" || { echo "FAIL camelot: a second login changed the save"; fail=1; }
out=$(PSS_SHIPPED="$ship" PSS_CAMELOT=1 PSS_PHASE=camelot lua5.1 "$here/run.lua" . "$work/cam-1.lua" - "$here/check_sparse.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -q "PASS sparse camelot" || { echo "$out"; echo "FAIL camelot: the repaired save"; fail=1; }
out=$(PSS_PHASE=camelot lua5.1 "$here/run.lua" . "$work/cam-plant.lua" - "$here/check_sparse.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -q "PASS sparse camelot" || { echo "$out"; echo "FAIL camelot: a Retail save was repaired"; fail=1; }
unset PSS_MANAGED_DATA
fi
# every save: the same through the accessors as another build (core uplift S3).
# Opt-in (PSS_SPARSE_AS=<git ref>, for a change to the saved layout): it asserts
# that nothing the addon shows changed, which a feature stage legitimately breaks.
sparse_ref=${PSS_SPARSE_AS:-}
if [ -z "$sparse_ref" ]; then
	section "sparse saves: not requested (PSS_SPARSE_AS=<ref> compares every save with that build)"
elif git rev-parse --verify -q "$sparse_ref" > /dev/null; then
	section "sparse saves as $sparse_ref"
	sparsesaves=; full && sparsesaves="- $work/sp-plant-unique.lua $work/cam-plant.lua"
	[ -n "$PSS_REAL_SAVES" ] && sparsesaves="$sparsesaves $(find -L "$PSS_REAL_SAVES/" -name 'PourSocialScore.lua' | sort)"
	full && for sv in "$work"/sv-*.lua; do
		case "$sv" in *-after.lua) ;; *) sparsesaves="$sparsesaves $sv" ;; esac
	done
	out=$(TMPDIR="$work" sh "$here/sparse_saves.sh" "$sparse_ref" $sparsesaves 2>&1)
	echo "$out" | grep -E "^PASS|^FAIL"
	echo "$out" | grep -q "^PASS sparse saves" || { echo "$out" | grep -v '^same' | head -20; fail=1; }
else
	echo "SKIPPED: sparse saves: $sparse_ref is not known here (git fetch origin main:refs/remotes/origin/main)"
	skipped="$skipped sparse-saves"
fi

# recent counts (3.2): session and last-24-hour counts per owner without
# Logging; a login or /reload starts a new session (3.2.0-dev006), which
# is not saved at logout
if section "recent counts"; then
lua5.1 "$here/run.lua" . - "$work/rc-0.lua" > /dev/null 2>&1
rcT=$(lua5.1 -e "print(1790000000 + 24 * 3600 + 10 * 60 + 150 * 600)")
src=$work/rc-0.lua
for ph in 1 2 3; do
	env=""
	[ $ph = 2 ] && env="PSS_RELOAD=1"
	[ $ph != 1 ] && env="$env PSS_TIME=$rcT"
	out=$(env $env PSS_PHASE=$ph lua5.1 "$here/run.lua" . "$src" "$work/rc-$ph.lua" "$here/check_recent.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -q "PASS recent $ph" && echo "PASS recent $ph" || { echo "$out"; echo "FAIL recent $ph"; fail=1; }
	if grep -q '\["session' "$work/rc-$ph.lua"; then echo "FAIL recent $ph: the session was saved"; fail=1; fi
	src=$work/rc-$ph.lua
done
fi

# saved data stays bounded (3.2): 30 days of blocks, rules added and removed
if section "growth"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_growth.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -q "PASS growth" && echo "$out" | grep "^growth:" && echo "PASS growth" || { echo "$out"; echo "FAIL growth"; fail=1; }
fi

# the right-click menu (B2): a PSS header, Block Player and Block Guild
if section "unit menu"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_unitmenu.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS unitmenu" || fail=1
fi

# core uplift F1 (3.4.1.42): expiry, option hooks, talent tag, Replace keeps
# the shipped rules, listener errors, the group warning, /pss list
if section "fixes"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_fixes.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS fixes" || fail=1
fi

# your own guild (3.2): a guild rule never blocks it, a player entry does
if section "own guild"; then
out=$(lua5.1 "$here/run.lua" . - - "$here/check_ownguild.lua" 2>&1 | grep -v '^|cff')
echo "$out"
echo "$out" | grep -q "PASS own guild" || fail=1
fi

# upgrade record (3.0): a 2.0 save gets step 1 once with one chat line, the
# next login prints nothing; a fresh save is stamped without a message
export PSS_COMPONENTS=none
if section "upgrade record"; then
echo 'print("steps=" .. M.PSS_UPGRADE_STEPS)' > "$work/steps.lua"
steps=$(lua5.1 "$here/run.lua" . - - "$work/steps.lua" 2>&1 | sed -n 's/^steps=//p')
o1=$(lua5.1 "$here/run.lua" . "$work/sv-gr-2.0.44.lua" "$work/up-1.lua" 2>&1)
o2=$(lua5.1 "$here/run.lua" . "$work/up-1.lua" "$work/up-2.lua" 2>&1)
o3=$(lua5.1 "$here/run.lua" . - "$work/up-3.lua" 2>&1)
if echo "$o1" | grep -q "Saved data upgraded to .* (step $steps)" && ! echo "$o2$o3" | grep -q "Saved data upgraded" &&
	lua5.1 -e "for _, f in ipairs({ '$work/up-1.lua', '$work/up-2.lua', '$work/up-3.lua' }) do
		PourSocialScoreDB = nil; dofile(f); local u = PourSocialScoreDB.upgrade
		assert(type(u) == 'table' and u.step == $steps and type(u.version) == 'string' and type(u.at) == 'number', f)
	end"; then
	echo "PASS upgrade record (step $steps)"
else
	echo "FAIL upgrade record"; fail=1
fi
fi

# upgrade step registry (core uplift U1, 3.4.1.45): its shape, the version
# order, counts per feature only on a login that reports, retired keys gone
if section "upgrade steps"; then
for sv in - "$work/sv-gr-2.0.44.lua"; do
	out=$(lua5.1 "$here/run.lua" . "$sv" - "$here/check_upgrade_steps.lua" 2>&1 | grep -v '^|cff')
	echo "$out"
	echo "$out" | grep -q "PASS upgrade steps" || fail=1
done
fi

# the upgrade report (core uplift U2, 3.4.1.46): 10 cases on a new save, then
# each first login's output (the 2.0.44 test save and every real save) has
# the report's shape and the save checks clean
section "upgrade report"
reportsaves=; full && reportsaves="- $work/sv-gr-2.0.44.lua"
[ -n "$PSS_REAL_SAVES" ] && reportsaves="$reportsaves $(find -L "$PSS_REAL_SAVES/" -name 'PourSocialScore.lua')"
for sv in $reportsaves; do
	login=""
	same=""
	# a save this version wrote: its first login prints no report (case 3)
	[ "$sv" != "-" ] && grep -q "\"version\"\] = \"$(sed -n 's/^## Version: //p' PourSocialScore/PourSocialScore.toc | tr -d '\r')\"" "$sv" && same=1
	if [ "$sv" != "-" ]; then
		lua5.1 "$here/run.lua" . "$sv" "$work/ur-1.lua" > "$work/ur-1.out" 2>&1
		login="$work/ur-1.out"
	else
		lua5.1 "$here/run.lua" . - "$work/ur-1.lua" > /dev/null 2>&1
	fi
	out=$(PSS_LOGIN_SAME="$same" PSS_LOGIN_OUT="$login" lua5.1 "$here/run.lua" . "$work/ur-1.lua" - "$here/check_upgrade_report.lua" 2>&1 | grep -v '^|cff')
	echo "$out ($sv)"
	echo "$out" | grep -q "PASS upgrade report" || fail=1
done

# forward compatibility (core uplift U3, 3.4.1.47): a save from a newer
# version, then from an older one, keeps every field, rule and line it does
# not know; what this version cannot use is reported, not applied and
# exported; the 3.4.0.29 release imports the format 2 export; a newer block
# log and recent counts come back unchanged
if section "forward compatibility"; then
for ver in 3.4.1.99 3.4.1.46; do
	out=$(PSS_PHASE=plant PSS_FW_VERSION=$ver lua5.1 "$here/run.lua" . - "$work/fw-0.lua" "$here/check_forward.lua" 2>&1 | grep -v '^|cff')
	lua5.1 "$here/run.lua" . "$work/fw-0.lua" "$work/fw-1.lua" > "$work/fw-1.out" 2>&1
	out="$out
$(PSS_PHASE=check PSS_LOGIN_OUT="$work/fw-1.out" PSS_FW_EXPORT="$work/fw-export.txt" lua5.1 "$here/run.lua" . "$work/fw-1.lua" "$work/fw-2-$ver.lua" "$here/check_forward.lua" 2>&1 | grep -v '^|cff')
$(lua5.1 "$here/check_forward.lua" "$work/fw-2-$ver.lua" 2>&1)"
	echo "$out" | grep -E "PASS|FAIL"
	for p in plant check after; do echo "$out" | grep -q "PASS forward $p" || { echo "FAIL forward $p ($ver): no PASS line"; echo "$out" | grep -E "^lua5\.1: " | head -3; fail=1; }; done
done
rm -rf "$work/src-3.4.0.29"; mkdir -p "$work/src-3.4.0.29"
git archive 149625b | tar -x -C "$work/src-3.4.0.29"
out=$(PSS_PHASE=oldimport PSS_FW_EXPORT="$work/fw-export.txt" lua5.1 "$here/run.lua" "$work/src-3.4.0.29" - - "$here/check_forward.lua" 2>&1 | grep -v '^|cff')
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "PASS forward oldimport" || fail=1
lua5.1 "$here/run.lua" . - "$work/nl-0.lua" > /dev/null 2>&1
cat >> "$work/nl-0.lua" <<'SV'
PSS_LoggingDB = PSS_LoggingDB or {}
PSS_LoggingDB.blockLog = { v = 3, newerGroup = { "x" } }
PSS_LoggingDB.blockKeep = { newerKeep = 1 }
PourSocialScoreDB.recent = { v = 3, newerSlots = { 1 } }
SV
out=$(PSS_PHASE=newerlog lua5.1 "$here/run.lua" . "$work/nl-0.lua" "$work/nl-1.lua" "$here/check_forward.lua" 2>&1 | grep -v '^|cff'
	lua5.1 "$here/check_forward.lua" log "$work/nl-1.lua" 2>&1)
echo "$out" | grep -E "PASS|FAIL"
echo "$out" | grep -q "PASS forward newerlog" && echo "$out" | grep -q "PASS forward afterlog" || fail=1
fi

# /pss check (3.0): no problems on a fresh save and on every upgraded 2.0.44
# test save; planted faults are reported
if section "saved data check"; then
for sv in - "$work/sv-2.0.44.lua" "$work/sv-2.0.44-overflow.lua" "$work/sv-gr-2.0.44.lua"; do
	out=$(lua5.1 "$here/run.lua" . "$sv" - "$here/check_validate.lua" 2>&1 | grep -v '^|cff')
	echo "$out" | grep -q "PASS validate" || { echo "$out"; echo "FAIL validate on $sv"; fail=1; }
done
[ $fail -eq 0 ] && echo "PASS saved data check"
fi

# multi-addon harness (3.0): child addons, LoadOnDemand, several saved tables
if section "multi-addon harness"; then
sh "$here/check_multi.sh" || fail=1
fi

# real saves: load, log in twice, keep every rule, player and member, and
# the window's tabs on each (their numbers equal the core's counts)
if [ -n "$PSS_REAL_SAVES" ]; then
	for sv in $(find -L "$PSS_REAL_SAVES/" -name 'PourSocialScore.lua'); do
		section "real save $sv"
		save_key "$sv"; flv=$sk_c
		case "$flv" in retail|forever|tbc|era|mists) ;; *) flv= ;; esac
		fe=; [ -n "$flv" ] && fe="env PSS_FLAVOUR=$flv"
		$fe lua5.1 "$here/run.lua" . "$sv" "$work/real-1.lua" "$here/check_real.lua" | grep -v '^|cff' || fail=1
		$fe lua5.1 "$here/run.lua" . "$work/real-1.lua" "$work/real-2.lua" "$here/check_real.lua" | grep -v '^|cff' || fail=1
		$fe lua5.1 "$here/check_real.lua" "$sv" "$work/real-2.lua" || fail=1
		out=$(lua5.1 "$here/check_managed_real.lua" "$sv" "$work/real-2.lua"); echo "$out"; echo "$out" | grep -q '^PASS' || fail=1
		out=$(lua5.1 "$here/check_olympus_real.lua" "$sv" "$work/real-2.lua"); echo "$out"; echo "$out" | grep -q '^PASS' || fail=1
		$fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_validate.lua" | grep -v '^|cff' || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$sv" - "$here/check_names.lua" 2>&1 | grep -v '^|cff')
		echo "$out" | grep -E "names:|PASS|FAIL"
		echo "$out" | grep -q "PASS names" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$sv" - "$here/check_surname_real.lua" 2>&1 | grep -v '^|cff')
		echo "$out" | grep -E "PASS|FAIL"
		echo "$out" | grep -q "PASS surname real" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_viewquery.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS viewquery" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_players.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS players" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_menus.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS menus" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_guilds.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS guilds" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_filters.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS filters" || fail=1
		out=$($fe env PSS_COMPONENTS=addons,gfx lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_events.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS events" || fail=1
		out=$($fe env PSS_COMPONENTS=addons,gfx lua5.1 "$here/run.lua" . "$work/real-2.lua" - "$here/check_options.lua" 2>&1 | grep -v '^|cff')
		echo "$out" | grep -E "PASS|FAIL"
		echo "$out" | grep -q "PASS options" || fail=1
		out=$($fe lua5.1 "$here/run.lua" . "$sv" - "$here/check_upgrade_steps.lua" 2>&1 | grep -v '^|cff')
		echo "$out"
		echo "$out" | grep -q "PASS upgrade steps" || fail=1
		$fe lua5.1 tools/check_schema.lua --saves "$work/real-1.lua" "$work/real-2.lua" || fail=1
	done
fi

# the schema map (core uplift U3): every field of every save this run wrote
# is in PourSocialScore/PSS_Schema.lua (fields a check planted start with
# "newer")
if section "schema"; then
lua5.1 tools/check_schema.lua --saves $(ls "$work"/*.lua | grep -v '/steps\.lua$') || fail=1
fi

# saves byte-identical with another ref (PSS_SAME_AS=origin/main, for a
# stage that must not change the saved data; same_saves.sh)
if [ -n "$PSS_SAME_AS" ] && ! git rev-parse --verify -q "$PSS_SAME_AS" > /dev/null; then
	echo "SKIPPED: same saves: $PSS_SAME_AS is not known here (git fetch origin main:refs/remotes/origin/main)"
	skipped="$skipped same-saves"
elif [ -n "$PSS_SAME_AS" ]; then
	section "same saves as $PSS_SAME_AS"
	out=$(TMPDIR=${TMPDIR:-/tmp} sh "$here/same_saves.sh" "$PSS_SAME_AS" 2>&1)
	echo "$out" | grep -v '^same:'
	echo "$out" | grep -q "^PASS same saves" || fail=1
fi

section_end
[ -e "$work/.timedout" ] && fail=1
if [ -n "$skipped" ] && [ "$PSS_ALLOW_SKIP" != 1 ]; then
	echo "Upgrade checks INCOMPLETE: skipped$skipped (set PSS_ALLOW_SKIP=1 to accept)"
	fail=1
fi
[ $fail -eq 0 ] && echo "All upgrade checks passed" || echo "Upgrade checks FAILED"
exit $fail
