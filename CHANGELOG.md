[Français](CHANGELOG.fr.md)

# Changelog — [WAFL] DarkLegacy Hotfix

History carried over from internal tracking. Since 2026-12-07: calver `YYYY.MM.Iterator` (2026.12.1 = former v6); `mod_info.lua` aligned: uid `…v2026-12-1`, `version = 2026.12`. Unvalidated archives: `-SNAPSHOT.yyyymmdd+SHA`.

Temporary fixes for Dark Legacy until DarkSide's own fixes. Folder `WAFL_DarkLegacyHotfix/`, uid = fixed prefix `8fc481b4-be0f-wafl-9d13-1d7313035d` + `vN`. Loaded after the whole WAFL chain, DarkLegacy, LegacyACU and **DarkLegacyUnits** (DLU uid = `DLU-fG8T6jW-m8DBe9b-DarkLegacyU` + N, without "v", dedicated line in wafl_order.py).

## v1 (2026-12-02, WAFL_DarkLegacyHotfix_v1-SNAPSHOT.20261202+2ad8cc6.zip, to test in game)
- Engineering posts without automatic assist: DLU "v32" (11-26) removes STATIONASSISTPOD from all structures (the AssistCommander order blocked upgrades of GW producers). The ModBlueprints hook records the structures that have the tag before DLU, then gives it back after DLU to those that have ENGINEERSTATION and produce nothing (no mass nor energy, no extractor/fabricator/generator).
- Expected log: `[WAFL Hotfix] STATIONASSISTPOD rendu a N postes ...` (from game_28209120: ~15 posts, ueb1401, ueb1402 and seb1313 left without the tag).
- Risk: if the upgrade block also hit real posts (Hive T1→T2→T3, Recycler, Iya), it comes back. To check in game.
- Reported to lilDarkSidelil (#патчи-darklegacyunits). Remove the fix when DLU fixes it.

## v2 (2026-12-02, WAFL_DarkLegacyHotfix_v2-SNAPSHOT.20261202+34fd431.zip, to test in game)
- Added a read-only diagnostic (simInit.lua hook) for constructions that stop by themselves: engineers/ACU/SACU (not factories), animation active, bar frozen, consumption 0, a Stop + new order restarts it, seems to coincide with a veteran level-up. Code reading: AddVetLevel (FAF, Veterancy Unlimited, DLU copy) touches neither BuildRate nor consumption; RM applies nothing to units under construction. Cause not found.
- Log lines: `[WAFL Hotfix] BLOQUE ...` (BP, consumption, buffs, vet, state, target), `VET a->b pendant la construction`, `REPARTI`. Capped at 300 lines.

## v3 (2026-12-02, WAFL_DarkLegacyHotfix_v3-SNAPSHOT.20261202+68eef62.zip, to test in game)
- "Recovery Option" button (LegacyACU tcd icon) seen on a T2 extractor and a station selected alone. The UI hook of WAFL_LegacyACUFix was NOT merged: defaultOrdersTable is local in FAF orders.lua (invisible from a hook) and SetAvailableOrders makes a fresh copy at every selection. Lead: a blueprint carrying the override (shared table?). Added a diagnostic at blueprint load: line `[WAFL Hotfix] overrides Recovery (tcd) : N -> id:ordre:aide@table` (expected: 4 ACU G*L0001 + 4 G*A1000 only).

## v4 (2026-12-02, WAFL_DarkLegacyHotfix_v4-SNAPSHOT.20261202+f124b58.zip, to test in game)
- Game game_28211118 (v3): the blueprints are clean (8 tcd overrides, all LegacyACU, distinct tables). The construction diagnostic saturated at 0:45 with paused AI engineers (M28); no human case captured.
- Correction of my v3 analysis: FAF hooks are concatenated to the original file (the DLAI orders.lua hook uses standardOrdersTable/currentSelection, locals of the original), so defaultOrdersTable is visible.
- Merge of the button fix (UI hook orders.lua): snapshot of defaultOrdersTable, restore before each SetAvailableOrders, WARN "[WAFL Hotfix] boutons : entree X modifiee : ..." the first time an entry was altered (identifies the culprit).
- Construction diagnostic: human players only; vet read via GetStat when VetLevel is nil.
- WAFL_LegacyACUFix must no longer be enabled separately.

## Validated in game
- 2026-12-03: engineering posts back to automatic assist (Wafèlmolt). Recovery button and stuck constructions: awaiting feedback.

## v5 (2026-12-03, WAFL_DarkLegacyHotfix_v5-SNAPSHOT.20261203+4670389.zip, to test in game)
- game_28212625 (v4): Recovery button fixed (6 polluted entries restored: Production→tcd/recovery, Special→hunker, Generic→stt/emp, Shield→shield-dome, Intel→radar, Stealth→stealth-field). Stuck constructions: 2 waves of ~20 url0208 right after the land_hp research finished (levels 13 and 16); pause=false, vet=0, stocks full, normal BP, consumption 0/0. Lead: max HP change of an active builder (HP research or veterancy). Pause/resume does not restart it (observation by Wafèlmolt).
- Automatic restart: queue read with GetCommandQueue, IssueClearCommands, IssueRepair on the unfinished unit, then the rest of the queue via UnitQueueDataToCommand (FAF, lua/sim/commands/shared.lua). Orientation of queued buildings lost (not exposed), orders without callback lost and counted. Log: `[WAFL Hotfix] RELANCE unite=... file=N reprise=true redonnes=N perdus=N (...)`.

## 2026-12-06 — status
- game_28215468: no construction stall felt (Wafèlmolt).
- DarkLegacy Units v27 fixes engineering posts (STATIONASSISTPOD) upstream → to remove in v6.
- v6 prepared (outside the folder, unpublished): restart only if Building/Repairing (v5 wrongly restarted Reclaiming engineers) + removal of the posts fix. Kept: Recovery button, restart of frozen constructions.
- Upstream releases 12-06: DL v117, DLU v27, RM v101, GW v15, SE v43, AreaMexBuild v10. Compat of our hooks (Lobby Patch, Pacing, translation, Station) to check once darklegacy_v117.zip is received.
- Main thread of the Dark Legacy theme opened 12-06 (replaces "Dark Legacy Follow up"); each workstream gets its own thread.
- On receipt of RM v101: send the "Research: Pacing and Station" thread the diff of modules/sim/control.lua v100→v101 (IncomeThread, S.players, S.army[..].rp/rpIncome/rpRate/netRate/drainRate/levels['spec_rpinc'], OPT.incomePct, Guard, IsRes, q.paidRp/q.stalled).

## 2026-12-07 — compat DL v117 (archive DarkLegacy_117.tar.gz, DL only: no RM, DLAI or DLU inside)
- DL uid = v54uFUp-fG8T6jW-m8DBe9b-TH1boFU11v117: covered by the 1..600 loop of wafl_order.py.
- Lobby Patch: the DL simInit hook is still there (SetArmyUnitCap 1000000) → still needed.
- I18n: AreaReclaim.lua still exports InitHotkey / dl_areareclaim. None of our tables cites the removed units (sab/seb/ssb4102, fab/feb/frb/fsb4401, u?b1404, wsb1401, ssb4401, xsl0110). DL moddesc: 13-mod list, up to date except the mention of "DarkLegacy" itself (cosmetic).
- Still to check: RM v101 (control.lua), DLU v27, DLAI.

## 2026-12-07 — compat RM v101 (RM_101.tar.gz vs v100 of pack bbc7014b)
- Only these change: README, mod_info (v101), data/researches.lua (+ added files: docs, icons, textures, tools, XEA0001 model). Everything else, including modules/sim/control.lua, abilities, apply, acuai, loc.lua, unitnames.lua, is IDENTICAL to v100.
- researches.lua: the INFINITEMEX/INFINITEECO/INFINITEINFRA units (DLU T4-T9 ladders) are no longer researches, opened with the T3 tier. None of our mods references these categories.
- Consequence: Pacing v6 (IncomeThread), Lobby Patch (hooks researches.lua + control.lua), I18n (loc.lua), Cap/Supply (unitnames.lua): no change required. Translation: the old T4-T9 research list may disappear from the FR/EN panel (orphan keys are harmless).

## 2026-12-07 — compat DLU v27 (DLU_27.zip, code reading, not tested in game)
- A2 confirmed: STATIONASSISTPOD kept ONLY on xrb0104/0204/0304, ssb0104/0204/0304, sab0104, xab0104, krb0205/0305. Removed everywhere else, on purpose (Infra upgrades, reclaim turrets, drone pad, generators). Our "posts" part is therefore obsolete AND risky (it would put the tag back on every non-producing ENGINEERSTATION structure, against DLU's choice) → to REMOVE in v6.
- DLU27 uid covered by the 1..300 loop of wafl_order.py.
- Our Recovery button / restart: DLU v27 does not touch defaultOrdersTable (the pollution came from LegacyACU) → unchanged.
- Slow SMDs: Blueprints.lua l.58 still ALWAYS forces BuildRate=50 on every DEFENSE unit (not fixed in v27, to confirm in game: SE or another hook may override afterwards). Candidate for a Hotfix v6 fix (to validate with Wafèlmolt).
- DLAI: no recent update on the FAF vault (Wafèlmolt 12-07) → nothing to check.

## v6 (2026-12-06, WAFL_DarkLegacyHotfix_v6-SNAPSHOT.20261206+6d60fb3.zip, to test in game)
- Automatic restart only if Building/Repairing and not Reclaiming (v5 wrongly restarted AzKite's reclaiming engineers).
- Engineering posts fix REMOVED (DLU v27 handles it).
- Kept: LegacyACU Recovery button, construction diagnostics.
- New: slow SMD/ADM. The DLU hook system/Blueprints.lua forces Economy.BuildRate=50 on every DEFENSE. We read the original BuildRate of DEFENSE+(SILO|ANTIMISSILE) before the ModBlueprints chain, then restore it afterwards if it is 50. Turrets (no SILO) unchanged. Log: `[WAFL Hotfix] BuildRate silos DEFENSE restaure (SMD/ADM) : N -> id=taux ...` (expected N>0). Not tested in game: check the build time of an SMD missile (~4 min expected).
- Limit: if a mod places a legitimate BuildRate=50 on a silo after DLU, it is overridden (unlikely).

## Unreleased
- CI: checks that every `.lua` of the mod loads under Lua 5.0 (the FA engine version, compiled from lua/lua tag v5.0) with `tools/check_lua50.sh`.
