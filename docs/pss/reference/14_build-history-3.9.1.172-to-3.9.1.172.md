# Build history 3.9.1.172 to 3.9.1.172

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

### 3.9.1.172 (from 06 Now)

**3.9.1.172, Managed Communities: the Asmongold member addon is now PourSocialScore_Communities_Olympus (branch `claude/olympus-o3-tooling`, PR #297):** folder renamed from `PSS_Communities_Olympus` (the author's OK, rule P6 updated); TestKit string `tools/testkit/fixtures/3.9.1.172.txt`; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.1.172 - Managed Communities: the Asmongold member addon is now PourSocialScore_Communities_Olympus

- Branch: `claude/olympus-o3-tooling`; [PR #297](https://github.com/racetracks/PourSocialScore/pull/297) (after PR #296, 3.9.1.171).
- What changed and why: the author, 2027-01-01, asked for the folder name `PourSocialScore_Communities_Olympus` and OK'd the rule change: folder and TOCs renamed (`git mv`); the name replaced in the descriptor `PourSocialScore/PSS_Communities.lua`, `PourSocialScore/PSS_GuildIgnoreList.lua`, the builder, the harness checks and fixtures, `tools/toc/manifest.txt`, `tools/packaging/addons.json`, `readme.txt`; `tools/packaging/check_manifest.py` lists it with the frozen names (02 P6); `tools/bump_version.sh` covers it through `PourSocialScore*` (no `PSS_Communities_*` line). The addon manager counts the folder as PSS's own (`isPSS`, `PourSocialScore_Libraries/PSS_AddonsQuery.lua:169`): addon profiles leave it out, like the other `PourSocialScore*` folders; `tools/harness/check_addons.lua` expects one addon fewer (14 to 13, 7 to 6). No save change: no save names the folder. An earlier test build's `PSS_Communities_Olympus` folder stays unused until deleted by hand.
- Docs updated: `docs/pss/02_RULES.md` (P6), `docs/pss/01_HANDOVER.md`, `docs/pss/06_STATUS_AND_NEXT.md`, `docs/pss/07_HARNESS.md`, `tools/olympus/README.md`, `readme.txt`, this entry.
- Tests run: rules check, `tools/olympus/test_olympus.sh`, `addons_phases.sh`, full validation with the real saves; TestKit string `tools/testkit/fixtures/3.9.1.172.txt` (run `3.9.1.172-1`).
- Not shown by the simulation: the client's AddOns list and on-demand load of the renamed folder.
- In-game checks: CHK-00275 and CHK-00276 (TestKit string).
