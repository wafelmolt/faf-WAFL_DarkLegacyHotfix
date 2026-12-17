[English](CHANGELOG.md)

# Changelog — [WAFL] DarkLegacy Hotfix

Toutes les modifications notables de ce mod sont consignées ici.
Le format suit [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).
Les versions sont en calver `AAAA.MM.Itérateur` (l'itérateur n'est que dans `VERSION` et le suffixe d'uid ; `mod_info.lua` garde `version = 2026.12`). Avant le 07/12/2026 le mod utilisait `vN` (v6 = 2026.12.1). Les archives non validées portent `-SNAPSHOT.aaaammjj+SHA`.

Correctifs temporaires pour Dark Legacy en attendant ceux de DarkSide. Dossier `WAFL_DarkLegacyHotfix/`, uid = préfixe fixe `8fc481b4-be0f-wafl-9d13-1d7313035d` + suffixe de version. Chargé après toute la chaîne WAFL, DarkLegacy, LegacyACU et DarkLegacyUnits (uid DLU = `DLU-fG8T6jW-m8DBe9b-DarkLegacyU` + N, sans « v »).

## [Non publié]

## [2026.12.3]

Non testé en jeu.

### Corrigé
- Extension de diagnostic (même version, nouveau snapshot) : `coroutine.yield` est observé (sans correction) et chaque site d'attente invalide est compté et logué avec 3 niveaux d'appelants (`a:l < b:l < c:l`) au 1er, 10e, 100e… appel, car la trace du moteur est vide et le premier snapshot n'a capté qu'environ 17 % des yield invalides (partie 28282606 : 11 sites, 17 420 avertissements restants).
- Attentes invalides des IA M28 (DarkLegacyAI) : le moteur logue `Invalid args to yield(); expected tick count` environ une fois par seconde et par IA M28 (plus de 20 000 avertissements par partie ; chaque caractère logué garde de la mémoire moteur). `WaitTicks` et `WaitSeconds` sont enveloppées dans le hook sim : nil, non numérique ou moins d'un tick devient 1 tick, une fraction est arrondie. Chaque site d'appel distinct est logué une fois (`[WAFL Hotfix] attente invalide corrigee : ... appel=fichier:ligne`, max 40) pour nommer le responsable.

## [2026.12.2] - 2026-12-10

Même code de mod que 2026.12.1 ; non testé en jeu.

### Modifié
- Numéro aligné sur le tag `2026.12.2` : `VERSION` = 2026.12.2, suffixe d'uid `v2026-12-2`, `version = 2026.12` inchangé.
- Ordre de chargement : Evolving Unit Cap et EvolvingCap DLAI Compat retirés de la liste `after` (fusionnés dans Supply Network v23 et SupplyNetwork DLAI Compat v22) ; commentaires des deux mods fusionnés alignés sur le pack.

### Ajouté
- Licence MIT et crédits à DarkSide et aux auteurs amont.
- Vérification en CI que chaque `.lua` du mod se charge sous Lua 5.0 (version du moteur FA) avec `tools/check_lua50.sh`.

## [2026.12.1] - 2026-12-06

Ex-v6 (`WAFL_DarkLegacyHotfix_v6-SNAPSHOT.20261206+6d60fb3.zip`) ; non testé en jeu.

### Ajouté
- Correctif des SMD/ADM lents : le hook DLU `system/Blueprints.lua` force `Economy.BuildRate = 50` sur toute unité DEFENSE. Le BuildRate d'origine des DEFENSE + (SILO ou ANTIMISSILE) est lu avant la chaîne ModBlueprints, puis restauré s'il vaut 50. Tourelles (sans SILO) inchangées. Log : `[WAFL Hotfix] BuildRate silos DEFENSE restaure (SMD/ADM) : N -> id=taux ...` (N > 0 attendu). À vérifier en jeu : construction d'un missile de SMD ~4 min.
- Limite : un BuildRate = 50 légitime posé sur un silo après DLU serait écrasé (improbable).

### Modifié
- Relance automatique seulement si l'unité est en Building/Repairing, pas en Reclaiming (la v5 relançait à tort les ingénieurs en récupération).

### Supprimé
- Correctif des postes d'ingénierie (`STATIONASSISTPOD`) : DLU v27 s'en charge. DLU ne garde l'étiquette que sur xrb0104/0204/0304, ssb0104/0204/0304, sab0104, xab0104, krb0205/0305, volontairement ; notre correctif l'aurait remise partout.

### Notes
- Conservés : correctif du bouton Recovery de LegacyACU, relance des constructions figées, diagnostics de construction. `WAFL_LegacyACUFix` ne doit plus être activé seul.
- game_28215468 : aucun blocage de construction ressenti.
- Compatibilité vérifiée le 07/12/2026 (lecture de code, non testé en jeu) : DarkLegacy v117 (uid couvert par la boucle 1..600 ; hook du Lobby Patch toujours nécessaire, `SetArmyUnitCap 1000000` ; les tables I18n ne citent pas les unités retirées) ; Research Mode v101 (seuls README, mod_info et `researches.lua` changent ; `control.lua` identique à la v100 ; INFINITEMEX/ECO/INFRA ne sont plus des recherches, ouvertes avec le T3 ; aucun de nos mods n'y fait référence) ; DarkLegacy Units v27 (uid couvert par la boucle 1..300 ; `defaultOrdersTable` intacte ; Blueprints.lua l.58 force toujours BuildRate = 50 sur DEFENSE, d'où le correctif SMD). DLAI : pas de mise à jour récente.

## [v5] - 2026-12-03

`WAFL_DarkLegacyHotfix_v5-SNAPSHOT.20261203+4670389.zip` ; à tester en jeu.

### Ajouté
- Relance automatique des constructions figées : file lue par `GetCommandQueue`, `IssueClearCommands`, `IssueRepair` sur l'unité inachevée, puis reste de la file via `UnitQueueDataToCommand` (FAF `lua/sim/commands/shared.lua`). L'orientation des bâtiments en file est perdue (non exposée), les ordres sans callback sont perdus et comptés. Log : `[WAFL Hotfix] RELANCE unite=... file=N reprise=true redonnes=N perdus=N (...)`.

### Corrigé
- Bouton Recovery corrigé et confirmé dans game_28212625 (6 entrées polluées restaurées : Production→tcd/recovery, Special→hunker, Generic→stt/emp, Shield→shield-dome, Intel→radar, Stealth→stealth-field).

### Notes
- Constructions figées : 2 vagues d'environ 20 url0208 juste après la fin de la recherche `land_hp` (niveaux 13 et 16) ; pause=false, vet=0, stocks pleins, BP normal, consommation 0/0. Piste : changement de PV max d'un constructeur actif (recherche de PV ou vétérance). Pause/reprise ne relance pas.
- Validé en jeu le 03/12/2026 : postes d'ingénierie revenus en assistance automatique.

## [v4] - 2026-12-02

`WAFL_DarkLegacyHotfix_v4-SNAPSHOT.20261202+f124b58.zip` ; à tester en jeu.

### Ajouté
- Correctif des boutons fusionné (hook UI `orders.lua`) : copie de `defaultOrdersTable`, restauration avant chaque `SetAvailableOrders`, WARN `[WAFL Hotfix] boutons : entree X modifiee : ...` la première fois qu'une entrée est altérée (identifie le coupable).

### Modifié
- Diagnostic de construction : joueurs humains seulement ; vet lu par `GetStat` quand `VetLevel` est nil.

### Notes
- game_28211118 (v3) : blueprints propres (8 overrides tcd, tous LegacyACU, tables distinctes). Le diagnostic a saturé à 0:45 avec des ingénieurs IA (M28) en pause ; aucun cas humain capturé.
- Correction de l'analyse v3 : les hooks FAF sont concaténés au fichier d'origine, donc `defaultOrdersTable` est visible.
- `WAFL_LegacyACUFix` ne doit plus être activé seul.

## [v3] - 2026-12-02

`WAFL_DarkLegacyHotfix_v3-SNAPSHOT.20261202+68eef62.zip` ; à tester en jeu.

### Ajouté
- Diagnostic au chargement des blueprints : `[WAFL Hotfix] overrides Recovery (tcd) : N -> id:ordre:aide@table` (attendu : 4 ACU G*L0001 + 4 G*A1000 seulement).

### Notes
- Bouton « Recovery Option » (icône tcd de LegacyACU) vu sur un extracteur T2 et une station sélectionnée seule. Le hook UI de `WAFL_LegacyACUFix` n'était pas encore fusionné : `defaultOrdersTable` était crue locale à `orders.lua` de FAF (corrigé en v4).

## [v2] - 2026-12-02

`WAFL_DarkLegacyHotfix_v2-SNAPSHOT.20261202+34fd431.zip` ; à tester en jeu.

### Ajouté
- Diagnostic en lecture seule (hook `simInit.lua`) des constructions qui s'arrêtent seules : ingénieurs/ACU/SACU (pas les usines), animation active, barre figée, consommation 0 ; un Stop + nouvel ordre relance ; semble coïncider avec un passage de niveau de vétérance. Lignes de log : `[WAFL Hotfix] BLOQUE ...` (BP, consommation, buffs, vet, état, cible), `VET a->b pendant la construction`, `REPARTI`. Plafonné à 300 lignes.

### Notes
- `AddVetLevel` (FAF, Veterancy Unlimited, copie DLU) ne touche ni BuildRate ni la consommation ; RM n'applique rien aux unités en construction. Cause non trouvée.

## [v1] - 2026-12-02

`WAFL_DarkLegacyHotfix_v1-SNAPSHOT.20261202+2ad8cc6.zip` ; à tester en jeu.

### Ajouté
- Postes d'ingénierie sans assistance automatique : DLU « v32 » (26/11) retire `STATIONASSISTPOD` de toutes les structures (l'ordre AssistCommander bloquait les améliorations des producteurs GW). Le hook ModBlueprints note les structures qui ont l'étiquette avant DLU, puis la rend après DLU à celles qui ont ENGINEERSTATION et ne produisent rien (ni masse ni énergie, ni extracteur/fabricateur/générateur). Log : `[WAFL Hotfix] STATIONASSISTPOD rendu a N postes ...` (game_28209120 : ~15 postes, ueb1401, ueb1402 et seb1313 laissés sans l'étiquette).
- Risque : si le blocage des améliorations touchait aussi de vrais postes (Hive T1→T2→T3, Recycler, Iya), il revient. Signalé à lilDarkSidelil (#патчи-darklegacyunits) ; à retirer quand DLU corrige (fait en 2026.12.1).

[Non publié]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/compare/2026.12.2...HEAD
[2026.12.2]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/compare/2026.12.1...2026.12.2
[2026.12.1]: https://github.com/wafelmolt/faf-WAFL_DarkLegacyHotfix/releases/tag/2026.12.1
