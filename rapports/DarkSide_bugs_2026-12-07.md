# Bug reports for DarkSide / Отчёты об ошибках для DarkSide
From: Wafèlmolt — 2026-12-07 — checked against DarkLegacy v117, DarkLegacy Units v27, Research Mode v101.
Format per bug: one-line RU summary · problem + preferred fix in RU · problem + preferred fix in EN.

---
## 1. SMD / ADM: BuildRate forced to 50 (DLU)
**RU (кратко):** DLU принудительно ставит BuildRate = 50 всем юнитам с категорией DEFENSE, из-за чего противоракеты строят ракету ~86 минут вместо ~4.

**RU:** `DarkLegacyUnits/hook/lua/system/Blueprints.lua` (строка ~58, v27): `if HasCat(bp,'DEFENSE') then bp.Economy.BuildRate = 50 end` применяется ко всем DEFENSE. Хранилища-антиракеты SMD (DEFENSE+SILO) падают с 1080 до 50, ADM (T1/T2 Strategic Escalation) тоже (13 юнитов затронуто, оригинал: 1080/540/720). Предпочтительное решение: ограничить правило только турелями с улучшениями (например, пропускать юниты с категориями SILO / ANTIMISSILE или с исходным BuildRate > 50).

**EN:** `DarkLegacyUnits/hook/lua/system/Blueprints.lua` (line ~58, v27) sets `bp.Economy.BuildRate = 50` on every DEFENSE unit. SMD silos (DEFENSE+SILO) drop from 1080 to 50, so a missile takes ~86 min instead of ~4; Strategic Escalation ADMs are hit too (13 units; originals 1080/540/720). Preferred fix: restrict the rule to upgradeable turrets only (e.g. skip units with SILO / ANTIMISSILE categories, or whose original BuildRate is above 50). Workaround shipped in our WAFL_DarkLegacyHotfix v6 (restores the original BuildRate; confirmed at load in game_28232936).

---
## 2. Cybran Talon `sra0402` has no BUILTBY category
**RU (кратко):** Talon (sra0402, Cybran T2) невозможно построить: у блюпринта нет категорий BUILTBY*, но Research Mode всё равно предлагает его исследование.

**RU:** `DarkLegacyUnits/Extra/Air/units/SRA0401/SRA0402_unit.bp` (идентичен в v26 и v27) содержит только `CYBRAN MOBILE POD AIR HIGHALTAIR TECH2 BOMBER ANTIAIR …`, без `BUILTBY*`. Строит его только Simurbh (`sra0401`, `BuildableCategory = { 'sra0402' }`). Игрок тратит 120 РП на исследование юнита, который нельзя построить на заводе. Предпочтительное решение: добавить `BUILTBYTIER2FACTORY` (и `BUILTBYTIER3FACTORY`) в Categories sra0402, если он должен строиться на авиазаводе T2; иначе исключить его из исследований Research Mode.

**EN:** `DarkLegacyUnits/Extra/Air/units/SRA0401/SRA0402_unit.bp` (identical in v26 and v27) has only `CYBRAN MOBILE POD AIR HIGHALTAIR TECH2 BOMBER ANTIAIR …` and no `BUILTBY*` category. Only the Simurbh (`sra0401`, `BuildableCategory = { 'sra0402' }`) can produce it, yet Research Mode offers it for 120 RP, so players pay for a unit no factory can build. Preferred fix: add `BUILTBYTIER2FACTORY` (and `BUILTBYTIER3FACTORY`) to the sra0402 categories if it is meant to come from a T2 air factory; otherwise exclude it from Research Mode.

---
## 3. Gauss Cannon on `brmt1at` — OnCreate error
**RU (кратко):** Оружие «Gauss Cannon» (Label «Rocket») юнита brmt1at выдаёт ошибку OnCreate: время залпа не меньше периода стрельбы.

**RU:** В `Mayhem/units/BRMT1AT/BRMT1AT_unit.bp` у оружия Label = 'Rocket' `RateOfFire = 2` (период 0,5 с), `MuzzleSalvoSize = 2`, `MuzzleSalvoDelay = 0.25`: две ракеты по 0,25 с занимают весь период. В game_28232936 — 26 ошибок «The total time to fire muzzles is longer than the RateOfFire allows, aborting weapon setup» (`defaultprojectileweapon.lua(126)`), оружие не создаётся. Предпочтительное решение: уменьшить `MuzzleSalvoDelay` (например, до 0.2) или `RateOfFire`, чтобы время залпа было строго меньше 1/RateOfFire (вероятная причина; проверьте также модификаторы RM).

**EN:** In `Mayhem/units/BRMT1AT/BRMT1AT_unit.bp` the weapon with Label = 'Rocket' has `RateOfFire = 2` (0.5 s period), `MuzzleSalvoSize = 2`, `MuzzleSalvoDelay = 0.25`, so the two-muzzle salvo fills the whole period. game_28232936 logged 26 × "The total time to fire muzzles is longer than the RateOfFire allows, aborting weapon setup" (`defaultprojectileweapon.lua(126)`), and the weapon is not created. Preferred fix: lower `MuzzleSalvoDelay` (e.g. 0.2) or `RateOfFire` so the salvo time is strictly below 1/RateOfFire (likely cause; please also check Research Mode rate-of-fire modifiers).

---
## 4. Missing mesh for `TIFMissileCruise09`
**RU (кратко):** У снаряда TIFMissileCruise09 (Packs/XW) нет меша — движок сыплет тысячи ошибок.

**RU:** `DarkLegacyUnits/Packs/XW/projectiles/TIFMissileCruise09/` содержит только `TIFMissileCruise09_proj.bp`, файла меша нет (≈3 000 ошибок за партию; снаряд используется `uel0305xw`). Предпочтительное решение: добавить файл меша или направить `Mesh` блюпринта на существующий `/projectiles/tifmissilecruise01/tifmissilecruise01_mesh`.

**EN:** `DarkLegacyUnits/Packs/XW/projectiles/TIFMissileCruise09/` holds only `TIFMissileCruise09_proj.bp`; the mesh file is absent (≈3,000 errors per game; the projectile is used by `uel0305xw`). Preferred fix: ship the mesh file, or point the blueprint's `Mesh` at the existing `/projectiles/tifmissilecruise01/tifmissilecruise01_mesh`. Workaround in our WAFL_Perf (redirect at load).

---
## 5. `WRL0207` — OnShieldEnabled: table.insert on nil
**RU (кратко):** В WRL0207_script.lua OnShieldEnabled вызывает table.insert для неинициализированной self.ShieldEffectsBag.

**RU:** `DarkLegacy/units/WRL0207/WRL0207_script.lua` (идентичен в v116 и v117), строка 38: `table.insert(self.ShieldEffectsBag, ...)` падает с «bad argument #1 to `insert' (table expected, got nil)» — 12 раз в game_28233233 (0:27:37 → 0:48:45), когда щит включается до того, как `ShieldEffectsBag` создан (строка 22). Предпочтительное решение: в начале цикла (или в OnShieldEnabled) добавить `self.ShieldEffectsBag = self.ShieldEffectsBag or {}`.

**EN:** `DarkLegacy/units/WRL0207/WRL0207_script.lua` (identical in v116 and v117), line 38: `table.insert(self.ShieldEffectsBag, ...)` fails with "bad argument #1 to `insert' (table expected, got nil)" — 12 times in game_28233233 (0:27:37 → 0:48:45) when the shield turns on before `ShieldEffectsBag` is created (line 22). Preferred fix: add `self.ShieldEffectsBag = self.ShieldEffectsBag or {}` at the start of OnShieldEnabled (before the loop).

---
## 6. LegacyACU v21 — Cybran ACU `GRL0001` spawns missing drone `GRA0001`
**RU (кратко):** Командир GRL0001 (LegacyACU, Кибран) создаёт дрона GRA0001, но такого блюпринта в моде нет.

**RU:** `LegacyACU/units/GRL0001/GRL0001_script.lua`, функция `SpawnDrone` (строки 760 и 771): `CreateUnit('GRA0001', …)`. В LegacyACU v21 нет блюпринта `GRA0001` (есть GAA0001, GEA0002/3/4, GSA0002, GRA0399, GRA1000), поэтому в game_28235146 (0:24:56) — 2 ошибки «Unknown unit kind: GRA0001», дрон не появляется. Предпочтительное решение: добавить блюпринт `GRA0001` (по образцу GAA0001/GSA0002) или заменить id в скрипте на существующий.

**EN:** `LegacyACU/units/GRL0001/GRL0001_script.lua`, `SpawnDrone` (lines 760 and 771) calls `CreateUnit('GRA0001', …)`. LegacyACU v21 ships no `GRA0001` blueprint (it has GAA0001, GEA0002/3/4, GSA0002, GRA0399, GRA1000), so game_28235146 (0:24:56) logged 2 × "Unknown unit kind: GRA0001" and the Cybran ACU's drone never appears. Preferred fix: add the `GRA0001` blueprint (modelled on GAA0001/GSA0002) or point the script at an existing id.
