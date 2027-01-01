# Build history 3.9.1.165 to 3.9.1.167

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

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
