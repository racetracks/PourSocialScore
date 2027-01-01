# Build history 3.9.1.168 to 3.9.1.169

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

### 3.9.1.169 (from 06 Now)

**3.9.1.169, Olympus sync tools: fetch, safety stop and builder for the Asmongold lists (no player change) (branch `claude/olympus-o3-tooling`, PR #295):** Olympus sync O3: `tools/olympus/` fetch, guard, seeds and the builder's `--json`, tested offline on recorded API replies; no addon change; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.169 - Olympus sync tools: fetch, safety stop and builder for the Asmongold lists (no player change)

- Branch: `claude/olympus-o3-tooling`; [PR #295](https://github.com/racetracks/PourSocialScore/pull/295).
- What changed and why: Olympus sync build O3 ([plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan)): `tools/olympus/fetch.py` (Blizzard API, Forever US, guild and roster by slug; sub-rule from ruleset and faction), `tools/olympus/guard.py` (plan decision 8), `tools/olympus/seeds.json` (119 names plus OLYMPUS I to C, rulesets with their in-game realm), `PSS_BuildManaged.lua --json` (`tools/PSS_BuildManaged.lua:434-566`); member key "First Last-<realm of the ruleset>", decided from the saves (`tools/olympus/README.md#member-key`). Fix: `tools/bump_version.sh` now also bumps the `PSS_Communities_*` TOCs (3.9.1.168's bump left `PSS_Communities_Olympus` behind, which `check_toc.sh` failed). No addon code changes; the shipped list stays empty until O4.
- Docs updated: `tools/olympus/README.md` (new), `docs/pss/07_HARNESS.md` (Olympus sync tools, changelog), `docs/pss/06_STATUS_AND_NEXT.md`, this entry (and entries 3.9.0.161 to 3.9.0.163 moved to `docs/pss/reference/14_build-history-3.9.0.161-to-3.9.0.163.md`).
- Tests run: `tools/olympus/test_olympus.sh` (recorded replies, guard stops, builder output = expected file, built file in the Forever harness: `tools/harness/check_olympus_sync.lua`), added to `tools/harness/validate_all.sh`; rules check; full validation with the real saves against main.
- Not shown by the simulation: the game's lower case of non-ASCII capitals in chat names (the stub lowers A to Z only).
- In-game checks: none for this build (no addon change); the list checks come with O4's data PR.

### 3.9.1.168 (from 06 Now)

**3.9.1.168, Managed Communities: Asmongold rule with four sub-rules (NA PvP and PvE, Alliance and Horde); its member list is its own addon, loaded only when the rule is on (branch `claude/olympus-o2-split`, PR #294):** Managed Communities: Asmongold rule with four sub-rules (NA PvP and PvE, Alliance and Horde); its member list is its own addon, loaded only when the rule is on; upgrade step 15 turns the sub-rules on where the rule was on; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.168 - Managed Communities: Asmongold rule with four sub-rules (NA PvP and PvE, Alliance and Horde); its member list is its own addon, loaded only when the rule is on

- Branch: `claude/olympus-o2-split`; [PR #294](https://github.com/racetracks/PourSocialScore/pull/294).
- What changed and why: Managed Communities: Asmongold rule with four sub-rules (NA PvP and PvE, Alliance and Horde); its member list is its own addon, loaded only when the rule is on.
  - Rule `ManagedCommunity=Asmongold` with sub-rules NA-PVP-Alliance, NA-PVE-Alliance, NA-PVP-Horde, NA-PVE-Horde; members in `PSS_Communities_Olympus` (load on demand); one shipped guild, OLYMPUS, with no members ([plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#4-design)).
  - Save change: upgrade step 15 (`PourSocialScore/PSS_Upgrade.lua`) turns the four sub-rules on where the rule was on; the author's OK is plan decision 9.
  - Builder `tools/PSS_BuildManaged.lua`: group spec with `addon` and `subs`, `--fixture`.
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/01_HANDOVER.md`, `docs/pss/07_HARNESS.md`, `readme.txt`, `history.txt`, this entry.
- Tests run: in the PR.
- Not shown by the simulation: the real `LoadAddOn` timing; the drawing of the five Chat Filters rows.
- In-game checks: in the PR: both community addons not loaded with every Asmongold rule off; the parent turns all four sub-rules on and loads them; the parent goes off with the last sub-rule; the upgrade report shows "4 sub-rule(s) turned on with their community rule" on a save that had the rule on.

Builds from 3.9.1.167 down: `reference/14_build-history-3.9.1.165-to-3.9.1.167.md`, `reference/14_build-history-3.9.0.161-to-3.9.0.163.md`, `reference/14_build-history-to-3.9.0.160.md` and the files under Older history.
