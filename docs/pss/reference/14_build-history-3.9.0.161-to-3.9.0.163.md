# Build history 3.9.0.161 to 3.9.0.163

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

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
