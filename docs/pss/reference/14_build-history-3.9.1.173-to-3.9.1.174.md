# Build history 3.9.1.173 to 3.9.1.174

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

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
