# Build history (PourSocialScore)

Purpose: what each build changed and why, its PR, the tests run and the in-game checks, newest first; and every approved combined build (baseline E1 / E9). Written by `tools/bump_version.sh` through `tools/build_history.py` at every build ([`DEC-00341`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/reference-framework/00_Decisions.md#dec-00341)); never imported at session start.

## Contents
- [What this file is and why](#what-this-file-is-and-why)
- [How it is written](#how-it-is-written)
- [Combined builds](#combined-builds)
- [Builds](#builds)
- [Older history](#older-history)

## What this file is and why
| File | For | Holds |
| --- | --- | --- |
| 2027-01-01 | 3.9.1.171, branch claude/olympus-o2b-single-rule | entries 3.9.1.165 to 3.9.1.167 moved word for word to `reference/14_build-history-3.9.1.165-to-3.9.1.167.md` (size cap) |
| `history.txt` | Players (ships in the zip) | Patch notes, one plain-words section per build |
| `versions.json` | The release workflow | Each version and its PR |
| **This file** | The author and every session | Per build: what changed and why, the PR, tests run, what the simulation cannot show, in-game checks; the approved combined builds |
| `06_STATUS_AND_NEXT.md` | Every session (imported) | The current build, what is next, what waits on the author |

Why: the record of each build belongs beside the code, but not in the files every session loads at start. `06_STATUS_AND_NEXT.md` grew to 67,759 bytes (about 15k tokens a session) before [PR #240](https://github.com/racetracks/PourSocialScore/pull/240) moved its history out; this file keeps it from growing back. Read it, after the code map, before changing behaviour, fixing a bug or checking a regression in an area (`CLAUDE.md`, Read when the task touches the topic).

## How it is written
1. `sh tools/bump_version.sh build "Title"` (and `release`, `line`) moves the current build entry of 06 "Now" here unchanged, then writes a stub for the new build in both files.
2. The PR fills this file's entry: what changed and why (files, functions), tests run with counts, what the simulation cannot show, in-game checks. 06 keeps one line.
3. `sh tools/bump_version.sh pr <number>` writes the PR into both.
4. `sh tools/check_rules.sh` runs `python3 tools/build_history.py check`: it fails when 06 "Now" holds more than one build entry, or when a version in `versions.json` from 3.8.0.119 on has no entry here.

## Combined builds
The approvals behind the E1 / E9 Overrides row of `02_RULES.md` section 12, moved here word for word from that table at 3.8.0.120. A new combined build adds its row here, with the author's OK, before it ships.

| Baseline rule | PSS instead |
| --- | --- |
| E1 / E9 One step per PR and per session | The retirement of `PourSocialScore_Communities_Olympus` (lists back in `PourSocialScore_Communities`), 3.9.1.174, added to PR #298 (3.9.1.173, Olympus sync O4) as its own build and commit, proven by `check_olympus_split`, `check_olympus_sync` and `check_communities_shipped`. The author, 2027-01-01, mid-session: "when you are done, i need you to migrate the data and the logic back into the communities addon ... plan to decom the olympus addon before the PR is raised" (scratch `temp/2027/01/01/07-48-00-Fri-olympus-o4-sync/prompts/02.md`). |
| E1 / E9 One step per PR and per session | The warehouse stages L1 (shared item layer) and W2 (persisted bags) in one build, 3.7.0.107, each proven by its own check phases. The author, 2026-10-14, [`DEC-00231`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/warehouse-helper/00_Decisions.md#dec-00231) a |
| E1 / E9 One step per PR and per session | Several stages or issues in one PR and one build, each proven by its own check phases; that delivery only: the rest of the core uplift (S3, P1 to P6, W1 to W4) as 3.4.1.52 (per-stage notes `reference/combined-3.4.1.52/`); graphics settings stages 1 to 3 as 3.5.0.57; the addon manager's five stages as 3.6.0.64; issues #171 and #172 as 3.6.0.66; #175, #176, #177 as 3.6.0.68; #175, #176, #177, #180 and #181 (Enabled components) as 3.6.0.69; #189 and #183 as 3.6.0.75 (the author, 2026-10-10: resolve all in one attempt); #189 (`STP-00018`), #192 (`STP-00020`) and the #179 rework as 3.6.0.84 (built on a branch as 3.6.0.80 to .82; the author, 2026-10-10: "do `TST-00008`, `TST-00009`", then "pr it"); #201 and #203 as 3.6.0.87 (the author, 2026-10-10: "#201 with #203", `DEC-00075` b) ; #202 (3.6.0.88), the removal of CPU from the addon manager and the Dark tab label fade as 3.6.0.89, and the removal of all memory usage from the addon manager as 3.6.0.90 (the author, 2026-10-10: asked in the same session); the Addon Manager restructure (interface-helper, [`STP-00072`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/interface-helper/07_Roadmap.md#stp-00072) to [`STP-00077`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/interface-helper/07_Roadmap.md#stp-00077), issue #211) in one build as 3.6.0.91 ([`DEC-00088`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/interface-helper/04_High_Level_Design.md#dec-00088) c, the author, 2026-10-10); the service bus stage S1 ([`STP-00093`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00093), [`STP-00138`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00138), [`STP-00140`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00140)) in one build as 3.7.0.98 ([PR #216](https://github.com/racetracks/PourSocialScore/pull/216); the live plan builds them together; the author, 2026-10-11, the implementation roadmap S1); PSS Drop Cheapest Thing, stages 1 to 6 of [`IMP-00009`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/money-helper/07_Roadmap.md#imp-00009) (3.6.0.92 and 3.6.1.93; the author, 2026-10-10: "attempt to complete all of the implementation plan in one attempt"); the service bus stage S2 ([`STP-00094`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00094), [`STP-00139`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00139), [`STP-00147`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00147) and the S1 follow-ups [`STP-00143`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00143) to [`STP-00146`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/07_Roadmap.md#stp-00146)) in one build as 3.7.0.100 (the live plan builds them together; the author, 2026-10-11: [`DEC-00210`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/04_High_Level_Design.md#dec-00210) a, [`DEC-00203`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/service-bus-helper/00_Decisions.md#dec-00203) a, and the instruction to initiate S2 from the [project roadmap](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/10/11/10-13-00-Sun-awesome-allen-mxrrg4/project-roadmap-2/README.md)) |
| E1 / E9 One step per PR and per session | All of phase 2 of the Warehousing and Journaling roadmap (packages `STP-p00` to `STP-p19`: the item layer, the warehouse, money, search, import, the gateway and Syndicator shim, the interface) in one build, 3.7.0.106 (its in-game test fixes are 3.7.0.107 and 3.7.0.108, the same PR), each package proven by its own check phases and its own commit ([`DEC-00263`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/code-map/00_Decisions.md)). The author, 2026-10-16 |
| E1 / E9 One step per PR and per session | Phase A of the Spyglass, Journal and Bags roadmap ([`STP-00232`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_02_Phase_A_Spyglass_Engine.md#stp-00232) to [`STP-00252`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_02_Phase_A_Spyglass_Engine.md#stp-00252), [`STP-00285`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_02_Phase_A_Spyglass_Engine.md#stp-00285) to [`STP-00287`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_02_Phase_A_Spyglass_Engine.md#stp-00287)) in one build, 3.8.0.116, each component proven by its own check phases (`ix_phases.sh`) and its own commit. The author, 2026-10-17: one PR and one pre-release per phase ([`DEC-00320`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/00_Decisions.md#dec-00320) b) |
| E1 / E9 One step per PR and per session | Phase B of the Spyglass, Journal and Bags roadmap ([`STP-00253`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_03_Phase_B_Spyglass_Console.md#stp-00253) to [`STP-00258`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_03_Phase_B_Spyglass_Console.md#stp-00258), [`STP-00288`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_03_Phase_B_Spyglass_Console.md#stp-00288), [`STP-00292`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/12_User_Guides/12_03_Phase_B_Spyglass_Console.md#stp-00292)) in one build, 3.8.0.125, each component proven by its own check phases (`console_phases.sh`) and its own commit. The author, 2026-10-17: one PR and one pre-release per phase ([`DEC-00320`](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/documents/features/search-helper/00_Decisions.md#dec-00320) b) |
| E1 / E9 One step per PR and per session | The Macro Helper Priest set, 3.8.0.146, added to the Shaman set's PR #270 (3.8.0.145) as its own build and commit, each proven by its own `check_macro.lua` phase. The author, 2026-11-10, this session (scratch `temp/2026/11/10/09-04-54-Tue-tender-knuth-moxuz4/prompts/02.md`): "Same PR #270" |
| E1 / E9 One step per PR and per session | The Shaman Stormstrike macro, 3.8.0.147, added to PR #270 (3.8.0.145, 3.8.0.146) as its own build and commit. The author, 2026-11-10, this session (scratch `temp/2026/11/10/09-04-54-Tue-tender-knuth-moxuz4/prompts/03.md`): "Same PR #270" |
| E1 / E9 One step per PR and per session | The red real-saves job ([issue #268](https://github.com/racetracks/PourSocialScore/issues/268)) in one build, 3.8.0.150: cards 1, 2, 3 and 5, each proven by its own check. The author, 2026-11-10, approved the cards for one build (scratch [prompt 05](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/11/10/14-52-09-Tue-great-sagan-6nl0he/prompts/05.md)) |
| E1 / E9 One step per PR and per session | The nil realm name at load fix (PSS failed to start after a Forever client patch) folded into build 3.9.0.162. The author, 2026-11-21: "can you merge the changes into that build" |
| E1 / E9 One step per PR and per session | The 3.9.0.164 save cleanup and the Addon Manager default, 3.9.1.167, added to PR #292 (3.9.1.165, 3.9.1.166) as their own build and commit, proven by `check_communities_shipped` on a 3.9.0.164 save and `components_phases.sh`. The author, 2026-12-31 ([prompt 08](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/08.md)): "yes", with the defaults ask |
| E1 / E9 One step per PR and per session | The Forever surname fix, 3.9.1.166, added to PR #292 (3.9.1.165) as its own build and commit, proven by `check_realm_never.lua`. The author, 2026-12-31 ([prompt 05](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/05.md), [prompt 06](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/06.md)): "include in this build, you can increment it to 166" |
| E1 / E9 One step per PR and per session | 3.9.0.163 released on PR #291 with 3.9.0.162, pre-release old-save test waived. The author, 2026-11-21: "pr this and call it a full release"; "I don't need to test because I have a radical direction change proposal coming. pr it call it a release" (`TASK.md:8-9`, release session) |

## Builds
<!-- builds: newest first; tools/build_history.py roll writes here -->

### 3.9.1.177 - Forever: names are no longer listed with your character's surname as their realm

- Branch: `claude/forever-surname-realm`; [PR #301](https://github.com/racetracks/PourSocialScore/pull/301).
- What changed and why: the author, 2027-01-01, screenshots on Forever (character "Woke News"): every name added shows "-News" (Players list, Olympus members). Cause: `M.PSS_ReadIdentity` (`PourSocialScore/PSS_Globals.lua`) falls back to `select(2, UnitFullName("player"))` when the realm APIs give ""; on a client with surnames that value is the character's surname, which then became `V.serverName` and was added by `M.addServer` to every realm-less name. Fix: the fallback is used only when `UnitName("player")` gives no second value (a realm client). Entries already stored as "First Last-<surname>" do not block a sender shown without that realm (probe on the harness); their repair is a save change, asked of the author.
- Docs updated: 06, this entry, `history.txt`.
- Tests run: new `check_surname_realm.lua` (in `check_rules.sh`; stub `PSS_SURNAME`) fails 5 checks on `origin/main` and passes; rules check passed; `validate_all.sh` with real saves: 2,583 PASS, 102 FAIL, all the known ones of `origin/main` since 3.9.1.175 (`check_managed_real` and `check_names` on old saves, fixed by the next Olympus build; `jrn` `jrnoffbytes`).
- Not shown by the simulation: how the Forever client writes a chat author's realm for another player.
- In-game checks: on Forever, on a character with a surname: `/pss add <First Last>` lists it without "-<your surname>"; the Guilds tab shows Olympus members without it; `/dump PourSocialScore_NS.V.serverName` prints nil (or a real realm).

### 3.9.1.176 (from 06 Now)

**3.9.1.176, Managed Communities: Asmongold lists updated, 21,821 players (branch `main`, PR #300):** Olympus sync: the Asmongold lists (Managed Communities) now hold 21,821 players from 53 Olympus guilds on Forever, read from the Blizzard API on 2027-01-01; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.176 - Managed Communities: Asmongold lists updated, 21,821 players

- Branch: `main`; [PR #300](https://github.com/racetracks/PourSocialScore/pull/300).
- What changed and why: the Asmongold lists (Managed Communities) now hold 21,821 players from 53 Olympus guilds on Forever, read from the Blizzard API on 2027-01-01; per ruleset `{"PVE": 20667, "PVP": 1041, "RPPVP": 113}`; `PourSocialScore_Communities/PSS_Olympus_Members.lua` 896,878 bytes, 921.16 KB resident when loaded (measured). Made by the Olympus sync ([run](https://github.com/racetracks/PourSocialScore/actions/runs/53117144760)).
- Docs updated: none (generated data; `tools/olympus/snapshot.json` is the guard's last snapshot from this build).
- Tests run: in the sync run: `guard.py`, `tools/check_rules.sh`, `check_secrets.lua`, `validate_all.sh` (packed lists and Olympus checks), no API secret in any output; then `rules.yml` on the PR.
- Not shown by the simulation: real chat from listed players on Forever.
- In-game checks: O5 on Forever (rule on: a listed name is filtered whatever realm suffix chat shows; rule off: the member addon is not loaded).

### 3.9.1.175 (from 06 Now)

**3.9.1.175, Managed Communities: Asmongold lists updated, 21,806 players (branch `main`, PR #299):** Olympus sync: the Asmongold lists (Managed Communities) now hold 21,806 players from 53 Olympus guilds on Forever, read from the Blizzard API on 2027-01-01; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.175 - Managed Communities: Asmongold lists updated, 21,806 players

- Branch: `main`; [PR #299](https://github.com/racetracks/PourSocialScore/pull/299).
- What changed and why: the Asmongold lists (Managed Communities) now hold 21,806 players from 53 Olympus guilds on Forever, read from the Blizzard API on 2027-01-01; per ruleset `{"PVE": 20659, "PVP": 1034, "RPPVP": 113}`; `PourSocialScore_Communities/PSS_Olympus_Members.lua` 896,308 bytes, 920.62 KB resident when loaded (measured). Made by the Olympus sync ([run](https://github.com/racetracks/PourSocialScore/actions/runs/53117144760)).
- Docs updated: none (generated data; `tools/olympus/snapshot.json` is the guard's last snapshot from this build).
- Tests run: in the sync run: `guard.py`, `tools/check_rules.sh`, `check_secrets.lua`, `validate_all.sh` (packed lists and Olympus checks), no API secret in any output; then `rules.yml` on the PR.
- Not shown by the simulation: real chat from listed players on Forever.
- In-game checks: O5 on Forever (rule on: a listed name is filtered whatever realm suffix chat shows; rule off: the member addon is not loaded).

### 3.9.1.174 (from 06 Now)

**3.9.1.174, Managed Communities: the Asmongold lists are back in PourSocialScore_Communities; PourSocialScore_Communities_Olympus retired (branch `claude/olympus-o4-sync`, PR #298):** member lists and logic in `PourSocialScore_Communities` again, folder retired (the author, 2027-01-01), so the sync's data PR fills `PourSocialScore_Communities/PSS_Olympus_Members.lua`; with 3.9.1.173 (weekly workflow) in the same PR; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.174 - Managed Communities: the Asmongold lists are back in PourSocialScore_Communities; PourSocialScore_Communities_Olympus retired

- Branch: `claude/olympus-o4-sync`; [PR #298](https://github.com/racetracks/PourSocialScore/pull/298).
- What changed and why: the author, 2027-01-01 (this session, scratch `temp/2027/01/01/07-48-00-Fri-olympus-o4-sync/prompts/02.md`): "migrate the data and the logic back into the communities addon. dont include it in the the olympus addon anymore. plan to decom the olympus addon before the PR is raised". `PSS_Olympus_Members.lua` moved to `PourSocialScore_Communities/` (TOC list `tools/toc/manifest.txt`); `PourSocialScore_Communities_Olympus/` removed with its manifest entry (`tools/packaging/addons.json`, `check_manifest.py` CORE); the group descriptor drops `addon` (`PourSocialScore/PSS_Communities.lua`; the loader `ensureManagedData`, `PourSocialScore/PSS_GuildIgnoreList.lua:943`, needs no change: a group without `addon` is loaded with `PourSocialScore_Communities`); builder `DATA_OUT` and fixtures regenerated (`tools/PSS_BuildManaged.lua`); `olympus-sync.yml` writes the new path, and a push of the build branch is now a dry run (no data PR before the decom is on `main`). Rule P6: six frozen names (`docs/pss/02_RULES.md`). No save change.
- Docs updated: `docs/pss/02_RULES.md` P6, `01_HANDOVER.md` managed lists, `07_HARNESS.md#changelog`, `tools/olympus/README.md`, `readme.txt`, 06, this entry.
- Tests run: rules check passed; `validate_all.sh` with the real saves and the scratch gate: 2,639 PASS, 6 FAIL, 0 SKIP (the same pre-existing `jrn` `jrnoffbytes` on five pre-3.5 saves as on `origin/main`); `check_communities_shipped` on the sync's filled list fails 10 checks without `fixtures/managed-olympus-empty.lua` and passes with it; `tui_compare.sh`: only the AddOns tab differs, as intended ("24 addons, 19 on" for "25 addons, 20 on", one row fewer); the sync dry run on GitHub (see the PR).
- Not shown by the simulation: an old `AddOns\PourSocialScore_Communities_Olympus` folder left on disk by 3.9.1.168 to 3.9.1.173 (nothing loads it; the player deletes it).
- In-game checks: on Forever, delete `AddOns\PourSocialScore_Communities_Olympus`; with the Asmongold rule off, `PourSocialScore_Communities` is not loaded; turn it on: it loads, no Lua error, the Guilds tab lists OLYMPUS (no members until the data PR). The data build's CHK-00277 and CHK-00278 follow (O5).

### 3.9.1.173 (from 06 Now)

**3.9.1.173, Olympus sync O4: weekly workflow (branch `claude/olympus-o4-sync`, PR #298):** `.github/workflows/olympus-sync.yml` (Mondays and by hand) fetches, guards, builds, checks and opens a data PR from `olympus-sync/<date>`; no player change; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.173 - Olympus sync O4: weekly workflow

- Branch: `claude/olympus-o4-sync`; [PR #298](https://github.com/racetracks/PourSocialScore/pull/298).
- What changed and why: plan O4 (scratch `temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#44-the-action`). New `.github/workflows/olympus-sync.yml`: Mondays and by hand, fetch, guard, build, sizes, next build, checks, PR from `olympus-sync/<date>`; no change, no PR (steps: `tools/olympus/README.md#workflow`). `tools/olympus/record_build.py` fills the sync build's history, 06 and 14 stubs; `tools/build_history.py archive` moves the oldest 14 entries out past 30,000 bytes; `tools/versions.py` `next` honours `PSS_AFTER_BUILD` (a sync build skips open PRs' builds); `rules.yml` gains `workflow_dispatch` with a `pr` input (a PR opened with the workflow token starts no CI). No addon code change.
- Docs updated: `tools/olympus/README.md#workflow`, 06, this entry; scratch plan stage table (O4 row).
- Tests run: rules check passed; `validate_all.sh` with the real saves from scratch and the scratch gate: 2,639 PASS, 6 FAIL, 0 SKIP (the 6 are `jrn` `jrnoffbytes` on five pre-3.5 real saves, the same 5 on `origin/main`); `tui_compare.sh`: window identical to `origin/main` (169 steps); the sync pipeline offline on the recorded replies (fetch, guard, build, sizes, `bump_version.sh` with `PSS_AFTER_BUILD`, `record_build.py`, `build_history.py archive`, rules check).
- Not shown by the simulation: the live API run and the PR steps run only on GitHub (the first live run: the push of this branch).
- In-game checks: none for this build (no player change); the data build's checks CHK-00277 and CHK-00278 (O5) are in its PR.

## Older history
- 3.9.1.172 to 3.9.1.172: [`reference/14_build-history-3.9.1.172-to-3.9.1.172.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.1.172-to-3.9.1.172.md)
- 3.9.1.170 to 3.9.1.171: [`reference/14_build-history-3.9.1.170-to-3.9.1.171.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.1.170-to-3.9.1.171.md)
- 3.9.1.168 to 3.9.1.169: [`reference/14_build-history-3.9.1.168-to-3.9.1.169.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.1.168-to-3.9.1.169.md)
- 3.9.1.165 to 3.9.1.167: [`reference/14_build-history-3.9.1.165-to-3.9.1.167.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.1.165-to-3.9.1.167.md)
- 3.9.0.161 to 3.9.0.163: [`reference/14_build-history-3.9.0.161-to-3.9.0.163.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.0.161-to-3.9.0.163.md)
- 3.9.0.158 to 3.9.0.159: [`reference/14_build-history-3.9.0.158-to-3.9.0.159.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.0.158-to-3.9.0.159.md)
- 3.9.0.154 to 3.9.0.157: [`reference/14_build-history-3.9.0.154-to-3.9.0.157.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.9.0.154-to-3.9.0.157.md)
- 3.8.0.150 to 3.8.0.153: [`reference/14_build-history-3.8.0.150-to-3.8.0.153.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.150-to-3.8.0.153.md)
- 3.8.0.145 to 3.8.0.149: [`reference/14_build-history-3.8.0.145-to-3.8.0.149.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.145-to-3.8.0.149.md)
- 3.8.0.142 to 3.8.0.144: [`reference/14_build-history-3.8.0.142-to-3.8.0.144.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.142-to-3.8.0.144.md)
- 3.8.0.138 to 3.8.0.141: [`reference/14_build-history-3.8.0.138-to-3.8.0.141.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.138-to-3.8.0.141.md)
- 3.8.0.133 to 3.8.0.137: [`reference/14_build-history-3.8.0.133-to-3.8.0.137.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.133-to-3.8.0.137.md)
- 3.8.0.130 to 3.8.0.132: [`reference/14_build-history-3.8.0.130-to-3.8.0.132.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.130-to-3.8.0.132.md)
- 3.8.0.125 to 3.8.0.129: [`reference/14_build-history-3.8.0.125-to-3.8.0.129.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.125-to-3.8.0.129.md)
- 3.8.0.119 to 3.8.0.124: [`reference/14_build-history-3.8.0.119-to-3.8.0.124.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/14_build-history-3.8.0.119-to-3.8.0.124.md)
- 3.6.0.69 to 3.8.0.118: [`reference/06_status-history-3.6.0.69-to-3.8.0.118.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/06_status-history-3.6.0.69-to-3.8.0.118.md)
- To 3.4.1.30: [`reference/06_status-history-to-3.4.1.30.md`](https://github.com/racetracks/PourSocialScore/blob/main/docs/pss/reference/06_status-history-to-3.4.1.30.md); the combined 3.4.1.52 notes: `reference/combined-3.4.1.52/`
- Every build: `history.txt` and `versions.json`

## Changelog
| Date | Reference | Change |
| --- | --- | --- |
| 2027-01-01 | 3.9.1.177, branch claude/forever-surname-realm | entries 3.9.1.172 to 3.9.1.172 moved word for word to `reference/14_build-history-3.9.1.172-to-3.9.1.172.md` (size cap) |
| 2027-01-01 | 3.9.1.174, branch claude/olympus-o4-sync | entries 3.9.1.170 to 3.9.1.171 moved word for word to `reference/14_build-history-3.9.1.170-to-3.9.1.171.md` (size cap) |
| 2027-01-01 | 3.9.1.173, branch claude/olympus-o4-sync | entries 3.9.1.168 to 3.9.1.169 moved word for word to `reference/14_build-history-3.9.1.168-to-3.9.1.169.md` (size cap) |
| 2026-12-31 | 3.9.1.169, branch claude/olympus-o3-tooling | entries 3.9.0.161 to 3.9.0.163 moved word for word to `reference/14_build-history-3.9.0.161-to-3.9.0.163.md` (size cap) |
| 2026-12-31 | 3.9.1.167, branch claude/busy-euler-jjork2 | entries 3.9.0.158 to 3.9.0.159 moved word for word to `reference/14_build-history-3.9.0.158-to-3.9.0.159.md` (size cap) |
| 2026-12-31 | 3.9.1.165, branch claude/busy-euler-jjork2 | entries 3.9.0.154 to 3.9.0.157 moved word for word to `reference/14_build-history-3.9.0.154-to-3.9.0.157.md` (size cap) |
| 2026-11-13 | this file | entries 3.8.0.145 to 3.8.0.149 moved word for word to `reference/14_build-history-3.8.0.145-to-3.8.0.149.md` (size cap after merging PR #277 into 3.9.0.154) |
| 2026-10-20 | REF-15-00-00-Tue-pensive-davinci-osy66a-A11 | entries 3.8.0.119 to 3.8.0.124 moved word for word to `reference/14_build-history-3.8.0.119-to-3.8.0.124.md` (size cap) |
| 2026-10-29 | REF-00-27-50-Thu-ccr-0503e1ee-d9m6t2-A09 | entries 3.8.0.133 to 3.8.0.137 moved word for word to `reference/14_build-history-3.8.0.133-to-3.8.0.137.md` (size cap) |
| 2026-11-10 | 3.8.0.149, branch claude/great-pascal-ja1q5e | entries 3.8.0.138 to 3.8.0.141 moved word for word to `reference/14_build-history-3.8.0.138-to-3.8.0.141.md` (size cap) |
| 2026-11-11 | 3.8.0.152, branch claude/festive-wozniak-3uoj74 | entries 3.8.0.142 to 3.8.0.144 moved word for word to `reference/14_build-history-3.8.0.142-to-3.8.0.144.md` (size cap) |
