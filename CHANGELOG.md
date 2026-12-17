[Français](CHANGELOG.fr.md)

# Changelog — [WAFL] DarkLegacy Hotfix

All notable changes to this mod are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versions are calver `YYYY.MM.Iterator` (the Iterator is only in `VERSION` and the uid suffix; `mod_info.lua` keeps `version = 2026.12`). Before 2026-12-07 the mod used `vN` (v6 = 2026.12.1). Unvalidated archives carry `-SNAPSHOT.yyyymmdd+SHA`.

Temporary fixes for Dark Legacy until DarkSide's own fixes. Folder `WAFL_DarkLegacyHotfix/`, uid = fixed prefix `8fc481b4-be0f-wafl-9d13-1d7313035d` + version suffix. Loaded after the whole WAFL chain, DarkLegacy, LegacyACU and DarkLegacyUnits (DLU uid = `DLU-fG8T6jW-m8DBe9b-DarkLegacyU` + N, without "v").

## [Unreleased]

## [2026.12.3]

Not tested in game.

### Fixed
- Diagnostic extension (same version, new snapshot): `coroutine.yield` is observed (no correction) and every invalid-wait site is counted and logged with 3 caller levels (`a:l < b:l < c:l`) at the 1st, 10th, 100th... call, because the engine traceback is empty and the first snapshot caught only ~17 % of the invalid yields (game 28282606: 11 sites, 17 420 warnings left).
- Invalid waits from M28 (DarkLegacyAI): the engine logged `Invalid args to yield(); expected tick count` about once per second per M28 AI (20 000+ warnings per game; every logged character keeps engine memory). `WaitTicks` and `WaitSeconds` are wrapped in the sim hook: nil, non-numeric or sub-tick values become 1 tick, fractions are rounded. Each distinct call site is logged once (`[WAFL Hotfix] attente invalide corrigee : ... appel=file:line`, max 40) to name the culprit.

## [2026.12.2] - 2026-12-10

Same mod code as 2026.12.1; not tested in game.

### Changed
- Version label aligned with the `2026.12.2` tag: `VERSION` = 2026.12.2, uid suffix `v2026-12-2`, `version = 2026.12` unchanged.
- Load order: Evolving Unit Cap and EvolvingCap DLAI Compat removed from the `after` list (merged into Supply Network v23 and SupplyNetwork DLAI Compat v22); comments of the two merged mods aligned with the pack.

### Added
- MIT licence and credits to DarkSide and upstream authors.
- CI check that every `.lua` of the mod loads under Lua 5.0 (the FA engine version) with `tools/check_lua50.sh`.

## [2026.12.1] - 2026-12-06

Former v6 (`WAFL_DarkLegacyHotfix_v6-SNAPSHOT.20261206+6d60fb3.zip`); not tested in game.

### Added
- Slow SMD/ADM fix: the DLU hook `system/Blueprints.lua` forces `Economy.BuildRate = 50` on every DEFENSE unit. The original BuildRate of DEFENSE + (SILO or ANTIMISSILE) is read before the ModBlueprints chain, then restored if it is 50. Turrets (no SILO) unchanged. Log: `[WAFL Hotfix] BuildRate silos DEFENSE restaure (SMD/ADM) : N -> id=taux ...` (expected N > 0). To check in game: SMD missile build time ~4 min.
- Limit: a legitimate BuildRate = 50 placed on a silo after DLU would be overridden (unlikely).

### Changed
- Automatic restart only if the unit is Building/Repairing, not Reclaiming (v5 wrongly restarted reclaiming engineers).

### Removed
- Engineering posts fix (`STATIONASSISTPOD`): DLU v27 handles it. DLU keeps the tag only on xrb0104/0204/0304, ssb0104/0204/0304, sab0104, xab0104, krb0205/0305, on purpose; our fix would have put it back everywhere.

### Notes
- Kept: LegacyACU Recovery button fix, restart of frozen constructions, construction diagnostics. `WAFL_LegacyACUFix` must no longer be enabled separately.
- game_28215468: no construction stall felt.
- Compatibility checked 2026-12-07 (code reading, not tested in game): DarkLegacy v117 (uid covered by the 1..600 loop; Lobby Patch hook still needed, `SetArmyUnitCap 1000000`; I18n tables do not cite the removed units); Research Mode v101 (only README, mod_info and `researches.lua` change; `control.lua` identical to v100; INFINITEMEX/ECO/INFRA are no longer researches, opened with T3; none of our mods references them); DarkLegacy Units v27 (uid covered by the 1..300 loop; `defaultOrdersTable` untouched; Blueprints.lua l.58 still forces BuildRate = 50 on DEFENSE, hence the SMD fix). DLAI: no recent update.

## [v5] - 2026-12-03

`WAFL_DarkLegacyHotfix_v5-SNAPSHOT.20261203+4670389.zip`; to test in game.

### Added
- Automatic restart of stuck constructions: queue read with `GetCommandQueue`, `IssueClearCommands`, `IssueRepair` on the unfinished unit, then the rest of the queue via `UnitQueueDataToCommand` (FAF `lua/sim/commands/shared.lua`). Orientation of queued buildings is lost (not exposed), orders without callback are lost and counted. Log: `[WAFL Hotfix] RELANCE unite=... file=N reprise=true redonnes=N perdus=N (...)`.

### Fixed
- Recovery button confirmed fixed in game_28212625 (6 polluted entries restored: Production→tcd/recovery, Special→hunker, Generic→stt/emp, Shield→shield-dome, Intel→radar, Stealth→stealth-field).

### Notes
- Stuck constructions: 2 waves of ~20 url0208 right after the `land_hp` research finished (levels 13 and 16); pause=false, vet=0, stocks full, normal BP, consumption 0/0. Lead: max HP change of an active builder (HP research or veterancy). Pause/resume does not restart it.
- Validated in game 2026-12-03: engineering posts back to automatic assist.

## [v4] - 2026-12-02

`WAFL_DarkLegacyHotfix_v4-SNAPSHOT.20261202+f124b58.zip`; to test in game.

### Added
- Button fix merged (UI hook `orders.lua`): snapshot of `defaultOrdersTable`, restore before each `SetAvailableOrders`, WARN `[WAFL Hotfix] boutons : entree X modifiee : ...` the first time an entry was altered (identifies the culprit).

### Changed
- Construction diagnostic: human players only; vet read via `GetStat` when `VetLevel` is nil.

### Notes
- game_28211118 (v3): blueprints clean (8 tcd overrides, all LegacyACU, distinct tables). The diagnostic saturated at 0:45 with paused AI engineers (M28); no human case captured.
- Correction of the v3 analysis: FAF hooks are concatenated to the original file, so `defaultOrdersTable` is visible.
- `WAFL_LegacyACUFix` must no longer be enabled separately.

## [v3] - 2026-12-02

`WAFL_DarkLegacyHotfix_v3-SNAPSHOT.20261202+68eef62.zip`; to test in game.

### Added
- Diagnostic at blueprint load: `[WAFL Hotfix] overrides Recovery (tcd) : N -> id:ordre:aide@table` (expected: 4 ACU G*L0001 + 4 G*A1000 only).

### Notes
- "Recovery Option" button (LegacyACU tcd icon) seen on a T2 extractor and a station selected alone. The UI hook of `WAFL_LegacyACUFix` was not merged yet: `defaultOrdersTable` was believed local in FAF `orders.lua` (corrected in v4).

## [v2] - 2026-12-02

`WAFL_DarkLegacyHotfix_v2-SNAPSHOT.20261202+34fd431.zip`; to test in game.

### Added
- Read-only diagnostic (`simInit.lua` hook) for constructions that stop by themselves: engineers/ACU/SACU (not factories), animation active, bar frozen, consumption 0; a Stop + new order restarts it; seems to coincide with a veteran level-up. Log lines: `[WAFL Hotfix] BLOQUE ...` (BP, consumption, buffs, vet, state, target), `VET a->b pendant la construction`, `REPARTI`. Capped at 300 lines.

### Notes
- `AddVetLevel` (FAF, Veterancy Unlimited, DLU copy) touches neither BuildRate nor consumption; RM applies nothing to units under construction. Cause not found.

## [v1] - 2026-12-02

`WAFL_DarkLegacyHotfix_v1-SNAPSHOT.20261202+2ad8cc6.zip`; to test in game.

### Added
- Engineering posts without automatic assist: DLU "v32" (11-26) removes `STATIONASSISTPOD` from all structures (the AssistCommander order blocked upgrades of GW producers). The ModBlueprints hook records the structures that have the tag before DLU, then gives it back after DLU to those that have ENGINEERSTATION and produce nothing (no mass nor energy, no extractor/fabricator/generator). Log: `[WAFL Hotfix] STATIONASSISTPOD rendu a N postes ...` (game_28209120: ~15 posts, ueb1401, ueb1402 and seb1313 left without the tag).
- Risk: if the upgrade block also hit real posts (Hive T1→T2→T3, Recycler, Iya), it comes back. Reported to lilDarkSidelil (#патчи-darklegacyunits); remove when DLU fixes it (done in 2026.12.1).

[Unreleased]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/compare/2026.12.2...HEAD
[2026.12.2]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/compare/2026.12.1...2026.12.2
[2026.12.1]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/releases/tag/2026.12.1
