# Build history 3.9.0.158 to 3.9.0.159

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

### 3.9.0.159 (from 06 Now)

**3.9.0.159, PSS TestKit shell and R158 fixes (branch `claude/inspiring-brown-p46z1p`, PR #285):** PSS TestKit shell (kit window `/pss test`, package TK.1), developer filter (`devMode`, off by default) and the R158 deferred fixes; no change for players; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.0.159 - PSS TestKit shell and R158 fixes

- Branch: `claude/inspiring-brown-p46z1p`; [PR #285](https://github.com/racetracks/PourSocialScore/pull/285).
- What changed and why: the developer filter (`/pss` developer folders hidden unless `devMode`, K159a and K159b); the new package folder `PSS_TestKit/` (TOCs, `PSS_TK_Bus.lua`, `PSS_TK_Window.lua`, `PSS_TK_Text.lua`, manifest entry, K159c and K159d) with version line TK.1 in `PSS_TestKit/history.txt` and `versions.json` `packages`; `tools/harness/check_testkit.lua` (K159e); R158 deferred fixes (K159r). Card DEC-00501 (new saved option `devMode`).
- Docs updated: `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/07_HARNESS.md`, scratch code map `06_Architecture.md` and `00_Changelog.md`, scratch `05_Detailed_Design.md` (addon-helper).
- Tests run: `sh tools/check_rules.sh`, `sh tools/harness/validate_all.sh`, `lua5.1 tools/harness/check_testkit.lua` (see the PR).
- Not shown by the simulation: the kit window's look and the AddOns list filter in the real client.
- In-game checks: CHK-00260, CHK-00261, CHK-00262 (Forever and TBC; Retail CHK-00260 and CHK-00261); UX items TK-UX-01, TK-UX-15.

### 3.9.0.158 (from 06 Now)

**3.9.0.158, Reusable release workflow (branch `claude/ecstatic-davinci-xf8l4x`, PR #284):** reusable release workflow; core dry run `push dry-run ok`, notes identical; no player change; R158 deferred fixes (session CONTEXT.md D11) go to 3.9.0.159 (the author, yes); details in `docs/pss/14_BUILD_HISTORY.md`.

### 3.9.0.158 - Reusable release workflow

- Branch: `claude/ecstatic-davinci-xf8l4x`; [PR #284](https://github.com/racetracks/PourSocialScore/pull/284).
- What changed and why: releases are built by one shared workflow, `.github/workflows/package-release.yml:1` (jobs resolve, build, mirror), called by `.github/workflows/release.yml:21`; notes by `tools/packaging/notes.sh:1`; `dry_run` input; guard G7 in `tools/packaging/check_manifest.py:2`. Core dry run `push dry-run ok`, notes identical. No player change.
- Docs updated: `docs/pss/05_RELEASE.md`, `docs/pss/06_STATUS_AND_NEXT.md`, scratch code map `06_Architecture.md` and `00_Changelog.md`.
- Deferred: R158 fixes (session CONTEXT.md D11) go to 3.9.0.159.
- Tests run: `check_rules.sh` and `validate_all.sh` (see the PR).
- Not shown by the simulation: nothing; no game behaviour changes.
- In-game checks: (written in the PR)
