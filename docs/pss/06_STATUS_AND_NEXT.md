# Status and next step (release 3.9.0.163, build 3.9.1.174)

Purpose: current status and next step of PSS · owner coordinator · status current, updated every PR · related docs/pss/14_BUILD_HISTORY.md, docs/pss/01_HANDOVER.md

Kept short and current: every PR updates it (baseline 02 E10). The addon as it works is in `01_HANDOVER.md`; the last plan, closed at 3.4.1.53, is `10_CORE_UPLIFT.md`. What each build changed and why: `docs/pss/14_BUILD_HISTORY.md` (written at every build, not loaded at start). Earlier builds: `history.txt`, `versions.json` and the build records on scratch (`16_02_Build_Ledger.md` (`scratch:documents/features/addon-helper/16_Registries/16_02_Build_Ledger.md`)). History: `reference/06_status-history-3.6.0.69-to-3.8.0.118.md`, `reference/06_status-history-to-3.4.1.30.md` and `reference/combined-3.4.1.52/`.

## Now
- **3.9.1.174, Managed Communities: the Asmongold lists are back in PourSocialScore_Communities; PourSocialScore_Communities_Olympus retired (branch `claude/olympus-o4-sync`, PR #298):** member lists and logic in `PourSocialScore_Communities` again, folder retired (the author, 2027-01-01), so the sync's data PR fills `PourSocialScore_Communities/PSS_Olympus_Members.lua`; with 3.9.1.173 (weekly workflow) in the same PR; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).
- **CI fix in PR #292 (from PR #293, the author's OK, 2026-12-31):** the real-save cache follows scratch again and the real-save checks follow the author's newer saves; the text-search gate is 7 ms (`docs/pss/07_HARNESS.md#changelog`).
- **Harness fix, no build (from PR #267, merged into PR #269):** `tools/harness/build_saves.sh` puts a client folder's later saves under their client again (`docs/pss/07_HARNESS.md#changelog`); issue #268 (old saves fail real-saves) stays open.
- **Last code build: 3.8.0.118, Spyglass phase A with its fixes 3.8.0.117 and 3.8.0.118 (PR #238, merged; the author's re-test passed 2026-10-18).** What each build did: the status history (`docs/pss/reference/06_status-history-3.6.0.69-to-3.8.0.118.md`), `history.txt` and `versions.json`.
- **Next: the search speed fix is merged as 3.8.0.153 (PR #277; its CI text-search gate on `tbc/3.8.0.143` stays red, a follow-up build only if the author asks); the paused Spyglass builds follow, Journal after; the Forever re-run build goes first after 2026-11-04.** Plan: [spyglass-journal plan](https://github.com/racetracks/Pour-Social-Score_Scratch/blob/main/temp/2026/10/22/14-41-37-Thu-stoic-gates-r93b6b/projects/spyglass-journal/specs/plan.md#3-build-plan).
- **Planned, not built: quoted wildcards match like Splunk** (`owner="f:*"` returns 0 rows today; quotes make `*` literal; same on 3.8.0.134). The author, 2026-10-22: make it match Splunk, plan it in the next session; a quoted value without `*` still matches exactly.
- Next for managed communities: O5: after PR #298 (3.9.1.173 and 3.9.1.174) merges, run Olympus sync by hand (Actions); the author merges its data PR and runs CHK-00277 and CHK-00278 on Forever (TestKit string: this session's temp root on scratch, `temp/2027/01/01/07-48-00-Fri-olympus-o4-sync/`); plan scratch `temp/2026/12/31/12-05-00-Thu-magical-euler-owjibc/olympus-sync/README.md#5-build-plan`; workflow in `tools/olympus/README.md#workflow`. Then the combined Journal and Warehouse removal (scratch `.next/NEXT.md` of 2026-12-23), once the author answers its decisions.
- The macros are drip-fed from umbrella issue #159 (one build per ask, the next free build).

## Waiting on the author
- 3.9.1.173 and 3.9.1.174: PR #298, review and merge; in-game check for 3.9.1.174 in the build history (`docs/pss/14_BUILD_HISTORY.md`); then the manual sync run and its data PR (O5).
- 3.9.1.172: PR #297 merged; in-game checks CHK-00275 and CHK-00276 passed (the author, 2027-01-01).
- 3.9.1.171: PR #296 merged; in-game checks passed (the author, 2027-01-01).
- 3.9.1.169 and 3.9.1.170: PR #295 merged (the author, 2027-01-01).
- 3.9.1.168: PR #294 merged (the author, 2026-12-31).
- 3.9.1.165 to 3.9.1.167: the in-game checks in PR #292, then review and merge it.
- 3.9.0.163: PR #291 merged (the full release).
- 3.9.0.162: in-game check on Forever that PSS loads and its lists are filled (realm-late fix); CHK-00264 on Forever only (string `tools/testkit/fixtures/example.txt`, run `3.9.0.162-1`; TBC string deferred, issue #287); UX item TK-UX-09; then review and merge the PR (after 3.9.0.161).
- 3.9.0.161: in-game checks CHK-00263 and CHK-00265 on Forever only (TBC deferred, issue #287); UX items TK-UX-06, TK-UX-07, TK-UX-08, TK-UX-10, TK-UX-11, TK-UX-12, TK-UX-14; then review and merge the PR.
- 3.9.0.160: in-game check CHK-00265 on Forever and TBC with `tools/testkit/fixtures/example.txt`; UX items TK-UX-02 to TK-UX-05, TK-UX-13, TK-UX-17; then review and merge the PR (after 3.9.0.159).
- 3.9.0.159: in-game checks CHK-00260, CHK-00261, CHK-00262 passed (the author, 2026-11-16); card DEC-00501 (new saved option `devMode`) accepted (the author, 2026-11-16); review and merge the PR.
- 3.9.0.158: PR #284 merged (the author's OK, 2026-11-15).
- 3.9.0.155: accepted, PR #279 merged (the author, 2026-11-15); follow-up fix build in issue #281.
- 3.7.0.113 to 3.9.0.154: every PR merged (checked 2026-11-15); all checks with no recorded result waived, superseded by the accepted 3.9.0.155 (the author, 2026-11-15, "waive old checks"); the list before this change is in git history of this file.
- #231: the undo check skips the planted 3.4.1.50 save.
- On request before or with S3: move the superseded drafts to history, the decisions lint and contents writer, the planned-builds registry (`DEC-00234` to `DEC-00236`).
- Drop Cheapest Thing stage 7; macros from #159 when ready.

## Known breaches
None (02 section 12).

## Open issues
On GitHub: https://github.com/racetracks/PourSocialScore/issues (context for each: scratch `docs/latest/issues/` and `docs/latest/setup/`).

## Parked
- Pack the in-play chat filter log (offered, not started).
- Dashboard / overview page (paused, branch `claude/project-thread-pa7y7o`).
