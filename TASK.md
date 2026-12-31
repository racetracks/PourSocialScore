# Task: Olympus sync build O2, the split addon
Purpose: task for this build session · owner coordinator · status ready · related [plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan), [O1 result](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/O1-probe.md#forever-works-without-realms-2026-12-31-prompt-07)

## Goal
Build O2 of the plan, one step, one PR on the addon repo based on `main`, next free build number:
1. New addon `PSS_Communities_Olympus/` (LoadOnDemand, `Dependencies: PourSocialScore_Communities`, flavour TOCs as the Communities addon has, entry in `tools/toc/manifest.txt`, a `PSS_` folder per `docs/pss/02_RULES.md` section 2). The (empty) OLYMPUS member data moves there from `PourSocialScore_Communities/PSS_GuildIgnore_Managed.lua`.
2. Loader: the Communities logic and then the group's `addon` load only when the parent or a sub-rule is on; nothing loads while all are off.
3. Manifest (`PourSocialScore/PSS_Communities.lua`): parent rule `ManagedCommunity=Asmongold`, four sub-rules `ManagedCommunity=Asmongold/NA-PVP-Alliance`, `NA-PVE-Alliance`, `NA-PVP-Horde`, `NA-PVE-Horde` (sub-rule = guild ruleset PvP or Normal plus faction); field `addon = "PSS_Communities_Olympus"`; turning on the parent turns on all four.
4. Upgrade step (next free number): renames the rule and moves the player's on/off choice to the parent and sub-rules. Validated on all real saves, counters identical.
5. General test fixture (several groups, a parent plus sub-rules) used by the community checks and `check_packed.lua`, written by a new builder flag `tools/PSS_BuildManaged.lua --fixture`; general enough that O3 (builder `--json` reading a snapshot) reuses it. Replaces managed-communities build B (skipped: `docs/pss/06_STATUS_AND_NEXT.md` line 14).

## Answers
- Plan decisions 1 to 10: all a (the author, 2026-12-31); decision 9 (save change) is the author's OK. Build B skipped, its fixture built here (coordinating session, 2026-12-31).
- A save layout question the plan does not answer: ask the author with a card, build on the recommendation.
- Not in scope: `fetch.py`, `guard.py`, seeds, builder `--json`, the sync workflow (O3, O4); the probe code on branch `claude/magical-euler-owjibc` stays there.

## Acceptance
- `tools/harness/validate_all.sh`: no new FAIL against `main`; the new checks pass (nothing loads with all rules off; parent on turns on four sub-rules; upgrade step on every real save with identical counters).
- `check_rules` clean; docs updated per baseline (build history, status, handover, history.txt, versions.json).
- Deliverables: PR link, test zip on scratch, in-game checks, next-session handoff (`CLAUDE.md#every-session`).
