# Build history 3.9.0.154 to 3.9.0.157

Purpose: builds moved out of `docs/pss/14_BUILD_HISTORY.md` (32 KB cap) - owner coordinator - status archived - related docs/pss/14_BUILD_HISTORY.md

### 3.9.0.157 (from 06 Now)

**3.9.0.157, Glob migration (branch `claude/elegant-goodall-pd96ub`, PR #283):** glob migration: the build tools take the addon folder list from the manifest (`folders.py`); dry-run proof 0 differ; no player change; details in `docs/pss/14_BUILD_HISTORY.md`.

### 3.9.0.157 - Glob migration

- Branch: `claude/elegant-goodall-pd96ub`; PR: [#283](https://github.com/racetracks/PourSocialScore/pull/283).
- What changed and why: the build tools (`host_build.sh`, `check_rules.sh`, `check_layers.lua`, `versions.py`, `release.yml`) take the addon folder list from `folders.py` instead of a `PourSocialScore*` glob; dry-run proof 0 differ. No player change.
- Docs updated: `docs/pss/05_RELEASE.md`, `docs/pss/06_STATUS_AND_NEXT.md`, scratch code map `06_Architecture.md` and `00_Changelog.md`.
- Tests run: `check_rules.sh` and `validate_all.sh` (see the PR).
- Not shown by the simulation: nothing; no game behaviour changes.
- In-game checks: none.

### 3.9.0.156 (from 06 Now)

**3.9.0.156, Packaging manifest and guards (branch `claude/dreamy-cray-7yfryn`, PR #282):** addon folder manifest, folder script, guards; no player change; details in `docs/pss/14_BUILD_HISTORY.md`.

### 3.9.0.156 - Packaging manifest and guards

- Branch: `claude/dreamy-cray-7yfryn`; [PR #282](https://github.com/racetracks/PourSocialScore/pull/282).
- What changed and why: one manifest (`tools/packaging/addons.json`), a folder script (`folders.py`) and guards G1 to G6, G8, G10 (`check_manifest.py`) in the rules check; new folders start `PSS_` (P6). No player change.
- Docs updated: `docs/pss/05_RELEASE.md` (Packaging manifest), `docs/pss/02_RULES.md` (P6 row), `docs/pss/06_STATUS_AND_NEXT.md`, scratch code map `06_Architecture.md` and `00_Changelog.md`.
- Tests run: `check_rules.sh` and `validate_all.sh` (see the PR).
- Not shown by the simulation: nothing; no game behaviour changes.
- In-game checks: none.

### 3.9.0.155 (from 06 Now)

**3.9.0.155, Journal monitors (branch `claude/wonderful-cannon-zwshli`, PR #279):** Journal monitors: vendor and repair, basic monitors, auction houses (hooks and adapters in the build history), fuzz and gold fixes; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.0.155 - Journal monitors

- Branch: `claude/wonderful-cannon-zwshli`; [PR #279](https://github.com/racetracks/PourSocialScore/pull/279).
- Rows: J2G3: seal rule and visible gold, 11 gold phases; J2D1a, J2D1b: Dark tick tests then fix in `PSS_Skin.lua`, `PSS_Kit.lua`; J2RB: real-save check `jrnoffbytes`; J2IL: warehouse auctions without item link (`whauc`); J2O2: string-table warm-up in `ix_measure.lua`; J2W: trigger rows, manifest order; J2S: stubs `wh_stub.lua`; J2X: fixture events `jrn_day.lua`; J2A: `PSS_JrnMon1.lua` vendor and repair; J2B: `PSS_JrnMonBasic.lua` basic monitors; J2C: `PSS_JrnAh.lua` auction houses; J2XF, J2CF: fuzz starts the rows and takes the baseline first; J2CR: auction house phases and mutants; J2BC: COD mail copper.
- Hooks installed (post-hooks, `DEC-00411`): `C_Container.UseContainerItem`, `BuyMerchantItem`, `BuybackItem`, `C_Container.ContainerRefundItemPurchase`, `RepairAllItems`, `SendMail`, `TakeInboxMoney`, `TakeInboxItem`, `AutoLootMailItem`, `TakeTaxiNode`, `BuyTrainerService` and the auction post calls the client has. Adapters: Retail modern (version detection only); Forever modern; TBC legacy.
- Tests: `jrn_phases.sh` all areas incl. `mon1`, `monbasic`, `ah`, `fuzz` PASS retail, forever, tbc; mutants 42/42 killed; `validate_all.sh` 1735 checks, 0 failed; real saves `jrnoffbytes` 21 PASS, 0 FAIL.
- In-game (Client, Looks): CHK-00151, CHK-00153 Forever (once more with both restriction consoles), any; CHK-00152 Forever, any; CHK-00252 Forever, MCD; plus step 6: check `C_Container.GetContainerItemPurchase*` (unverified API); step 7: check `GetMerchantItemInfo` price and quantity (unverified API); step 8: check the loot money slot quantity read as copper (unverified API); step 9: check `GetTrainerServiceCost` (unverified API); step 10: check `QUEST_LOOT_RECEIVED` arriving before `QUEST_TURNED_IN` (unverified API).
- Docs updated: `docs/pss/14_BUILD_HISTORY.md`, `docs/pss/06_STATUS_AND_NEXT.md`, `history.txt`, `versions.json`, TOCs.

### 3.9.0.155 (from 06 Now)

**3.9.0.155, Journal monitors (branch `claude/wonderful-cannon-zwshli`, [PR #279](https://github.com/racetracks/PourSocialScore/pull/279)):** what changed, in one line; the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`).

### 3.9.0.155 - Journal monitors

- Branch: `claude/wonderful-cannon-zwshli`; [PR #279](https://github.com/racetracks/PourSocialScore/pull/279).
- What changed and why: (written in the PR)
- Docs updated: (written in the PR)
- Tests run: (written in the PR)
- Not shown by the simulation: (written in the PR)
- In-game checks: (written in the PR)

### 3.9.0.154 (from 06 Now)

**3.9.0.154, Journal data (branch `claude/zealous-brown-c4kxdk`, PR #278):** Journal data: capabilities, Journal option, journal index and warehouse history (rows J1H to J1W); the details are in the build history (`docs/pss/14_BUILD_HISTORY.md`); known issue: the ix budgetfiles gate charges Lua's string-table doubling to whichever file crosses it (A10 REPORT, open issue).

### 3.9.0.154 - Journal data

- Branch: `claude/zealous-brown-c4kxdk`; [PR #278](https://github.com/racetracks/PourSocialScore/pull/278).
- Rows: J1H: harness `jrn_phases.sh`, `check_jrn.lua`; J1F: fixture `jrn_day.lua`, 23 lines; J1T: two new libraries `PSS_JrnIx.lua`, `PSS_WhHist.lua`, Options rows, Schema; J1C: capabilities in `PSS_Flavour.lua`; J1D: `M.PSS_OptCapOn`, `M.PSS_OptSetBool`, refusal and hidden rows; J1I: journal index `PSS_JrnIx.lua`; J1W: warehouse history `PSS_WhHist.lua`, `PSS_WhStore.lua`, `PSS_Money.lua`, `PSS_Seg.lua`.
- Tests: `jrn_phases.sh` PASS retail, forever, tbc for areas caps, opts, index, whh (real: Retail SKIP); mutants caps 6/6, opts 3/3, index 3/3, whh 3/3.
- In-game (Client, Looks): CHK-00210 Forever, TBC, MCD; CHK-00211 Forever, TBC, any; CHK-00154 Forever, TBC, any; CHK-00250 Forever, TBC, any (confirmation only; Retail: load and version detection only); CHK-00251 dropped (DEC-00456).
- J1X1 (Q1, D19): the 4 Retail-only caps and options `jrnMonitorCrafting`, `jrnMonitorTradingPost`, `jrnMonitorTokens`, `jrnMonitorMissions` dropped (flv memory gate 2 KB).
- J1X2 to J1X5 (Q2 to Q4, D22, D23): check expectations changed: components label `Journal`, ixlist 25, options count only cap-on rows, lazyWorld removes the real `jrn` and `whh` before planting (`tools/harness/check_ix.lua:2067`).
- The whh trigger rows `whh.net`, `whh.logout` register once in `M.PSS_WhStartMore` with the Journal on (`PourSocialScore_Libraries/PSS_WhHist.lua`).
- J1X6: `PSS_DataDictCheck` (PourSocialScore_Libraries/PSS_IxCatalog.lua:100-108) makes no per-field key string; PSS_IxCfg.lua 80.78 to 16.78 KB (string-table doubling, REPORT.md)
- Known issue: the ix budgetfiles gate charges Lua's string-table doubling to whichever file crosses it (A10 REPORT, open issue).
- Docs updated: `docs/pss/02_RULES.md` (section 3 Warehouse bullet, section 10.3 journal monitors bullet), `docs/pss/14_BUILD_HISTORY.md`, `docs/pss/06_STATUS_AND_NEXT.md`, `history.txt`, `versions.json`, TOCs.; `history.txt`; scratch `16_02_Data_Dictionary.md`
