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

### 3.9.1.167 (from 06 Now)

**3.9.1.167, Managed Communities cleanup for 3.9.0.164 saves; Addon Manager on by default (branch `claude/busy-euler-jjork2`, PR #292, with 3.9.1.165 and 3.9.1.166):** upgrade step 14 runs step 12's removal again for saves the 3.9.0.164 test build left at step 12; `useAddons` defaults to on. 3.9.1.166 (Forever "First Last" keeps its space; step 13) and 3.9.1.165 (Managed Communities: OLYMPUS only, empty; step 12) ride in the same PR. The details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.167 - Managed Communities cleanup for 3.9.0.164 saves; Addon Manager on by default

- Branch: `claude/busy-euler-jjork2`; [PR #292](https://github.com/racetracks/PourSocialScore/pull/292), with 3.9.1.165 and 3.9.1.166 (combined builds row above).
- What changed and why: the author, 2026-12-31 ([prompt 07](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/07.md), [prompt 08](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/08.md)): the old guilds were still listed after 3.9.1.166. The 3.9.0.164 test zip had its own upgrade step 12 (members only), so the author's save was at step 12 and skipped the removal.
  - Upgrade step 14 (`PourSocialScore/PSS_Upgrade.lua`): `M.PSS_RetireManagedGuilds` once more; on a save step 12 already cleaned it finds nothing and prints nothing.
  - `useAddons` defaults to on (`PourSocialScore/PSS_Options.lua`); `useLogging` was on already; the Spyglass has no component switch.
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/01_HANDOVER.md`, `docs/pss/07_HARNESS.md`, `readme.txt`, `history.txt`, this entry.
- Tests run: `check_communities_shipped` on the planted save at 3.9.0.164's step 12 (fails 3 on 3.9.1.166, passes; run by `validate_all.sh`); `components_phases.sh` with the new default (all pass); validate_all 2589 pass: the same failures as main apart from the real-save `names` count, and the Warehouse real-save compare once `same_norm.lua` reads `useAddons = true` as the default (25 of 25 the same); check_rules clean.
- Not shown by the simulation: the author's own 3.9.0.164 save (not on scratch).
- In-game checks: in PR #292 (the old guilds gone after the update; the AddOns tab there on a fresh profile).

### 3.9.1.166 (from 06 Now)

**3.9.1.166, Forever: names with a surname keep their space while the realm is unknown (branch `claude/busy-euler-jjork2`, PR #292, with 3.9.1.165):** a "First Last" name keeps its space while the realm is unknown (`M.PSS_ProperPlayer`), the realm is read again when a name needs it, realm-less names get the realm at an update and upgrade step 13 lists them. 3.9.1.165 (Managed Communities: OLYMPUS only, empty, guild list in `PourSocialScore_Communities`, upgrade step 12) rides in the same PR. The details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.166 - Forever: names with a surname keep their space while the realm is unknown

- Branch: `claude/busy-euler-jjork2`; [PR #292](https://github.com/racetracks/PourSocialScore/pull/292), with 3.9.1.165 (combined builds row above).
- What changed and why: the author, 2026-12-31 ([prompt 05](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/05.md), [prompt 06](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/06.md)): blocking someone gave "firstnamelastname"; include the fix in this build. Cause: the 3.9.0.163 known issue, the realm unknown after login on the patched Forever client, so `M.addServer` adds no realm and `M.Proper` drops the spaces of a name with no "-".
  - `M.Proper(name, "name")` keeps single spaces in a name with no realm; `M.PSS_ProperPlayer` (`PourSocialScore/PSS_Globals.lua`) replaces every `M.Proper(M.addServer(...))` of a player name (core and Libraries).
  - `M.addServer` reads the realm again while it is unknown; `M.PSS_ReadIdentity` also tries `GetNormalizedRealmName` and `UnitFullName("player")`.
  - `M.PSS_TidyPlayerData` (upgrade step 1, at every update): a listed name with no realm gets the realm once it is known, its record moved to the key chat matches (before, the tidy removed that record).
  - Upgrade step 13 (Forever only, no change of its own): the report lists the names saved without a realm (`UPG_NO_REALM`), to add again if they had a surname.
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/07_HARNESS.md`, `history.txt`, this entry.
- Tests run: `check_realm_never.lua` (`PSS_REALM_LATE=never`, Forever): 5 fails on 3.9.1.165, passes; a planted save with "Bobsmith" gets "Bobsmith-Classicbetapvp" with its record and the report line; validate_all branch 2588 pass / 24 fail, main 2565 / 21: the same set apart from the Warehouse `TST-p147` slice timing and the real-save `names` count (and the step count in `check_communities_shipped`, fixed after the run); check_rules clean.
- Not shown by the simulation: when the Forever client gives the realm name, and through which API.
- In-game checks: in PR #292 (Forever: /pss add First Last and a right-click block keep the space).

### 3.9.1.165 (from 06 Now)

**3.9.1.165, Managed Communities: Olympus only, guild list in the Communities addon (branch `claude/busy-euler-jjork2`, PR #292):** the shipped managed list is one guild, OLYMPUS, with no members; the guild list moved from the core into `PourSocialScore_Communities` (the core keeps the group descriptor only); upgrade step 12 removes the other 118 shipped guild rules and every stored member of a managed rule; nothing captures into managed rules. Replaces the unpushed 3.9.0.164 (its zip is on scratch; its code was never in this repo). The details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.165 - Managed Communities: Olympus only, guild list in the Communities addon

- Branch: `claude/busy-euler-jjork2`; [PR #292](https://github.com/racetracks/PourSocialScore/pull/292).
- What changed and why: the author, 2026-12-31 ([prompt 03](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/03.md), answers 1 to 4 recommended in [prompt 04](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/11-43-07-Thu-busy-euler-jjork2/prompts/04.md)): OLYMPUS is the only shipped managed guild, with no members, to be filled later; the managed members and the logic that can move go into `PourSocialScore_Communities`.
  - Data: `PourSocialScore_Communities/PSS_GuildIgnore_Managed.lua` holds one guild, OLYMPUS, no members (written by `tools/PSS_BuildManaged.lua --reindex`); `PourSocialScore/PSS_Communities.lua` is the group descriptor only (no guild list; 33.94 KB to 1.83 KB resident, measured with `loadfile` and `collectgarbage`).
  - Logic moved to `PourSocialScore_Communities/PSS_CommunityLogic.lua`: the guild list is added to the core's descriptors as the addon loads; `P.EnsureRules` (was core `ensureManagedRules`, now run each time the lists load); `P.Retire` (new). Core `PourSocialScore/PSS_GuildIgnoreList.lua` keeps thin wrappers (`M.PSS_EnsureManagedRules`, new `M.PSS_RetireManagedGuilds`) and asks the lists before saying a managed rule is shipped.
  - Upgrade step 12 (`PourSocialScore/PSS_Upgrade.lua`): when the save has a managed rule, the lists load once; managed rules no longer shipped go through `M.PSS_RemoveGuild` (all their saved data), the shipped one keeps its settings but loses its stored members and marks; a rule of an unknown group is kept. Report lines `UPG_managed_retired`, `UPG_managed_members`.
  - No capture into managed rules (from 3.9.0.164): `M.PSS_UpdateGuildMember` returns nil for them, units seen store nothing, a guild invite naming a managed guild is decided on a record that is not saved.
  - Guilds tab (`PourSocialScore_Libraries/PSS_GuildQuery.lua`): a shipped group shows with no guilds until its rules first appear.
  - Version line 3.9.1 (a fix after the full release 3.9.0.163, baseline F4); build 165 because 3.9.0.164 took build 164 (its zip is on scratch; its code was never pushed).
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/01_HANDOVER.md`, `docs/pss/07_HARNESS.md`, `readme.txt`, `history.txt`, this entry; scratch code map (`documents/code-map/`: generated 14 to 16, and the managed rows of 04 and 09).
- Tests run: `check_communities_shipped` (fails 6 on main, passes), `check_managed_real` on every real save, the Communities checks with the 3.9.0.163 fixture; validate_all branch 2588 pass / 23 fail, main 2565 / 21, the same set apart from the Spyglass `segcost` timing and the real-save `names` count (both fail on main too); check_rules clean; tui_compare: fewer Guilds rows only (PR #292).
- Not shown by the simulation: the real AddOns load order and LoadAddOn timing at the upgrade login; the guild invite window closing; chat and combat lockdown timing.
- In-game checks: the list in PR #292 (upgrade report line, OLYMPUS only and empty, invite declined, nothing captured, own rules unchanged).

### 3.9.0.163 (from 06 Now)

**3.9.0.163, Forever patch fixes, Spyglass and TestKit (branch `claude/amazing-bardeen-uhjhue`, PR #291):** the full release of everything since 3.7.0.114 on PR #291 (notes: top section of `history.txt`; pre-release old-save test waived by the author, 2026-11-21); the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.0.163 - Forever patch fixes, Spyglass and TestKit

- Branch: `claude/amazing-bardeen-uhjhue`; [PR #291](https://github.com/racetracks/PourSocialScore/pull/291).
- What changed and why: full release of everything since 3.7.0.114 (summary in `history.txt`, top section), on PR #291 with 3.9.0.162; no code change, version, history and docs only.
- Docs updated: `**/*.toc`; `versions.json`; `history.txt`; `docs/pss/14_BUILD_HISTORY.md`; `docs/pss/06_STATUS_AND_NEXT.md`; `docs/pss/15_ROUTES.md`; `docs/pss/13_CHANGES_IN_TRAIN.md`; `docs/pss/01_HANDOVER.md`; `docs/pss/05_RELEASE.md`.
- Tests run: `sh tools/check_rules.sh`, `python3 tools/versions.py prs 3.9.0.163`; the pre-release old-save test is waived by the author.
- Not shown by the simulation: nothing new (no code change).
- In-game checks: none (waived by the author, 2026-11-21).

### 3.9.0.162 (from 06 Now)

**3.9.0.162, PSS TestKit objective tracker (branch `claude/amazing-bardeen-uhjhue`, PR #291):** PSS TestKit objective tracker (K162a to K162e): `PSS_TestKit/PSS_TK_Track.lua`, service `testkit.track`, the pop-out window; no change for players; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`). Also fixed: PSS failed to start after a Forever client patch (realm name late at load).

### 3.9.0.162 - PSS TestKit objective tracker

- Branch: `claude/amazing-bardeen-uhjhue`; [PR #291](https://github.com/racetracks/PourSocialScore/pull/291).
- What changed and why: the objective tracker `PSS_TestKit/PSS_TK_Track.lua` (K162a), service `testkit.track`, the objective pop-out window (K162e), `T.DEV` moved to `PSS_TestKit/PSS_TK_Text.lua:45`, harness tests TK-UT-10 and TK-UT-11 (K162b), a Forever-only example string with the TBC string deferred and the reload proof ut14c and ut14d (K162c); `check_testkit.lua` now 20 tests. Pack spec correction: the D15 services (`core.version`, `core.upgradeReport`, `core.messages`, `ui.state`) live in `PourSocialScore_Libraries/PSS_Commands.lua:181` to `:202`, not in the bus core file (8 KB memory gate).
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, scratch code map (addon-helper) `06_Architecture.md` and `00_Changelog.md` (rows for the tracker, `testkit.track`, the pop-out, `T.DEV`), scratch pack specs `api-core-integration.md` and `build-161.md` (commands file named, Changelog rows), scratch `documents/features/service-bus-helper/` `09_Current_Features.md`, `14_Code_Reference.md`, `00_Changelog.md` (`testkit.track` row).
- Tests run: `sh tools/check_rules.sh`, `sh tools/harness/validate_all.sh` (FAIL set equal to origin/main's, issue #288), `lua5.1 tools/harness/check_testkit.lua`.
- Not shown by the simulation: the tracker, the pop-out and the string import in the real client.
- Also fixed: PSS failed to start after a Forever client patch (the realm name is nil or empty at file load): `M.PSS_ReadIdentity` (`PourSocialScore/PSS_Globals.lua`) reads it again at ADDON_LOADED and PLAYER_ENTERING_WORLD; harness `tools/harness/check_realm_late.lua`, stub `PSS_REALM_LATE`.
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `history.txt`, this file (combined builds row).
- In-game checks: CHK-00264 on Forever only (TBC deferred, issue #287); UX item TK-UX-09; CHK-00265 note-and-number /reload step.

### 3.9.0.161 (from 06 Now)

**3.9.0.161, PSS TestKit runner (branch `claude/build-3-9-0-161-52m6y3`, PR #289):** PSS TestKit runner (K161a to K161h); no change for players; `devMode` moved to `PSS_TestKitDB`, the core save is never written by the kit; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.0.161 - PSS TestKit runner

- Branch: `claude/build-3-9-0-161-52m6y3`; [PR #289](https://github.com/racetracks/PourSocialScore/pull/289).
- What changed and why: the kit runner `PSS_TestKit/PSS_TK_Run.lua` and allow list `PSS_TK_Allow.lua` (K161a to K161d), the four D15 core services in `PourSocialScore_Libraries/PSS_Commands.lua`, `M.PSS_MSGS`, `M.PSS_WindowState`, `M.PSS_TK_DEV`; `devMode` moved from the core option row to `PSS_TestKitDB` (core save never written by the kit; an old saved `devMode` is left untouched); the `selftest` fixture and `check_testkit.lua` now 17 tests.
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, scratch code map `06_Architecture.md` and `00_Changelog.md` (rows for the four D15 services, `M.PSS_MSGS`, `M.PSS_WindowState`, `M.PSS_TK_DEV`), scratch `documents/features/service-bus-helper/` (four services).
- Fix (PR #289, before merge): test strings: self-test checks its own run id, example id 3.9.0.161-1, TK-UT-30 imports over a non-empty run list (CHK-00263, CHK-00265 string faults).
- Tests run: `sh tools/check_rules.sh`, `sh tools/harness/validate_all.sh` (FAIL set equal to origin/main's, issue #288), `lua5.1 tools/harness/check_testkit.lua`.
- Not shown by the simulation: the runner and the developer-mode checkbox in the real client; string import on Forever.
- In-game checks: CHK-00263 and CHK-00265 on Forever only (TBC deferred, issue #287); UX items TK-UX-06, 07, 08, 10, 11, 12, 14.

Builds from 3.9.0.160 down: `reference/14_build-history-to-3.9.0.160.md` and the files under Older history.

## Older history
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
| 2026-12-31 | 3.9.1.167, branch claude/busy-euler-jjork2 | entries 3.9.0.158 to 3.9.0.159 moved word for word to `reference/14_build-history-3.9.0.158-to-3.9.0.159.md` (size cap) |
| 2026-12-31 | 3.9.1.165, branch claude/busy-euler-jjork2 | entries 3.9.0.154 to 3.9.0.157 moved word for word to `reference/14_build-history-3.9.0.154-to-3.9.0.157.md` (size cap) |
| 2026-11-13 | this file | entries 3.8.0.145 to 3.8.0.149 moved word for word to `reference/14_build-history-3.8.0.145-to-3.8.0.149.md` (size cap after merging PR #277 into 3.9.0.154) |
| 2026-10-20 | REF-15-00-00-Tue-pensive-davinci-osy66a-A11 | entries 3.8.0.119 to 3.8.0.124 moved word for word to `reference/14_build-history-3.8.0.119-to-3.8.0.124.md` (size cap) |
| 2026-10-29 | REF-00-27-50-Thu-ccr-0503e1ee-d9m6t2-A09 | entries 3.8.0.133 to 3.8.0.137 moved word for word to `reference/14_build-history-3.8.0.133-to-3.8.0.137.md` (size cap) |
| 2026-11-10 | 3.8.0.149, branch claude/great-pascal-ja1q5e | entries 3.8.0.138 to 3.8.0.141 moved word for word to `reference/14_build-history-3.8.0.138-to-3.8.0.141.md` (size cap) |
| 2026-11-11 | 3.8.0.152, branch claude/festive-wozniak-3uoj74 | entries 3.8.0.142 to 3.8.0.144 moved word for word to `reference/14_build-history-3.8.0.142-to-3.8.0.144.md` (size cap) |
