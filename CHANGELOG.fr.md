# Changelog — [WAFL] DarkLegacy Hotfix

Historique repris du suivi interne. Depuis le 07/12/2026 : calver `AAAA.MM.Iterateur` (2026.12.1 = ex-v6) ; `mod_info.lua` aligné : uid `…v2026-12-1`, `version = 2026.12`. Archives non validées : `-SNAPSHOT.aaaammjj+SHA`.

Correctifs temporaires pour Dark Legacy, en attendant les corrections de DarkSide. Dossier `WAFL_DarkLegacyHotfix/`, uid = préfixe fixe `8fc481b4-be0f-wafl-9d13-1d7313035d` + `vN`. Chargé après toute la chaîne WAFL, DarkLegacy, LegacyACU et **DarkLegacyUnits** (uid DLU = `DLU-fG8T6jW-m8DBe9b-DarkLegacyU` + N, sans « v », ligne dédiée dans wafl_order.py).

## v1 (02/12/2026, WAFL_DarkLegacyHotfix_v1-SNAPSHOT.20261202+2ad8cc6.zip, à tester en jeu)
- Postes d'ingénierie sans assistance automatique : DLU « v32 » (26/11) retire STATIONASSISTPOD de toutes les structures (ordre AssistCommander qui bloquait l'amélioration des producteurs GW). Le hook de ModBlueprints note les structures qui ont le tag avant DLU, puis le rend après DLU à celles qui ont ENGINEERSTATION et ne produisent rien (ni masse ni énergie, ni extracteur/fabricateur/générateur).
- Log attendu : `[WAFL Hotfix] STATIONASSISTPOD rendu a N postes ...` (d'après game_28209120 : ~15 postes, ueb1401 et ueb1402 et seb1313 laissés sans le tag).
- Risque : si le blocage d'amélioration touchait aussi les vrais postes (Hive T1→T2→T3, Recycler, Iya), il revient. À vérifier en jeu.
- Signalé à lilDarkSidelil (#патчи-darklegacyunits). Retirer le correctif quand DLU le corrige.

## v2 (02/12/2026, WAFL_DarkLegacyHotfix_v2-SNAPSHOT.20261202+34fd431.zip, à tester en jeu)
- Ajout d'un diagnostic en lecture seule (hook simInit.lua) pour les constructions qui s'arrêtent seules : ingénieurs/ACU/SACU (pas les usines), animation active, barre figée, conso à 0, un Stop + nouvel ordre relance, semble coïncider avec un passage de vétéran. Lecture du code : AddVetLevel (FAF, Veterancy Unlimited, copie DLU) ne touche ni BuildRate ni conso ; RM n'applique rien aux unités en construction. Cause non trouvée.
- Lignes de log : `[WAFL Hotfix] BLOQUE ...` (BP, conso, buffs, vét, état, cible), `VET a->b pendant la construction`, `REPARTI`. Plafond 300 lignes.

## v3 (02/12/2026, WAFL_DarkLegacyHotfix_v3-SNAPSHOT.20261202+68eef62.zip, à tester en jeu)
- Bouton « Recovery Option » (icône tcd de LegacyACU) vu sur un extracteur T2 et une station sélectionnés seuls. Le hook UI de WAFL_LegacyACUFix n'a PAS été fusionné : defaultOrdersTable est locale dans FAF orders.lua (invisible depuis un hook) et SetAvailableOrders en refait une copie à chaque sélection. Piste : un blueprint qui porte l'override (table partagée ?). Ajout d'un diagnostic au chargement des blueprints : ligne `[WAFL Hotfix] overrides Recovery (tcd) : N -> id:ordre:aide@table` (attendu : 4 ACU G*L0001 + 4 G*A1000 seulement).

## v4 (02/12/2026, WAFL_DarkLegacyHotfix_v4-SNAPSHOT.20261202+f124b58.zip, à tester en jeu)
- Partie game_28211118 (v3) : les blueprints sont propres (8 overrides tcd, tous LegacyACU, tables distinctes). Le diagnostic constructions a saturé à 0:45 avec des ingénieurs IA en pause (M28) ; aucun cas humain capturé.
- Correction de mon analyse v3 : les hooks FAF sont concaténés au fichier d'origine (le hook DLAI de orders.lua utilise standardOrdersTable/currentSelection, locales de l'original), donc defaultOrdersTable est visible.
- Fusion du correctif boutons (hook UI orders.lua) : photo de defaultOrdersTable, restauration avant chaque SetAvailableOrders, WARN « [WAFL Hotfix] boutons : entree X modifiee : ... » la 1re fois qu'une entrée a été altérée (identifie le coupable).
- Diagnostic constructions : joueurs humains seulement ; vet lu via GetStat si VetLevel est nil.
- WAFL_LegacyACUFix ne doit plus être activé séparément.

## Validé en jeu
- 03/12/2026 : postes d'ingénierie de nouveau en assistance automatique (Wafèlmolt). Bouton Recovery et constructions bloquées : en attente de retour.

## v5 (03/12/2026, WAFL_DarkLegacyHotfix_v5-SNAPSHOT.20261203+4670389.zip, à tester en jeu)
- game_28212625 (v4) : bouton Recovery corrigé (6 entrées polluées restaurées : Production→tcd/recovery, Special→hunker, Generic→stt/emp, Shield→shield-dome, Intel→radar, Stealth→stealth-field). Constructions bloquées : 2 vagues de ~20 url0208 juste après la fin de la recherche land_hp (niv. 13 et 16) ; pause=false, vet=0, stocks pleins, BP normal, conso 0/0. Piste : changement de PV max d'un constructeur actif (recherche PV ou vétérance). Pause/reprise ne relance pas (constat de Wafèlmolt).
- Relance automatique : file lue par GetCommandQueue, IssueClearCommands, IssueRepair sur l'unité inachevée, puis le reste de la file via UnitQueueDataToCommand (FAF, lua/sim/commands/shared.lua). Orientation des bâtiments en file perdue (non exposée), ordres sans callback perdus et comptés. Log : `[WAFL Hotfix] RELANCE unite=... file=N reprise=true redonnes=N perdus=N (...)`.

## 06/12/2026 — état
- game_28215468 : aucun blocage de construction ressenti (Wafèlmolt).
- DarkLegacy Units v27 corrige les postes d'ingénierie (STATIONASSISTPOD) en amont → à retirer en v6.
- v6 préparée (hors dossier, non publiée) : relance seulement si Building/Repairing (v5 relançait à tort des ingénieurs en Reclaiming) + retrait du correctif postes. Garde : bouton Recovery, relance des constructions figées.
- Sorties amont 06/12 : DL v117, DLU v27, RM v101, GW v15, SE v43, AreaMexBuild v10. Compat de nos hooks (Lobby Patch, Pacing, traduction, Station) à vérifier à réception de darklegacy_v117.zip.
- Fil principal du thème Dark Legacy ouvert le 06/12 (remplace « Dark Legacy Follow up ») ; chaque chantier aura son propre fil.
- À la réception de RM v101 : envoyer au fil « Recherche : Pacing et Station » le diff de modules/sim/control.lua v100→v101 (IncomeThread, S.players, S.army[..].rp/rpIncome/rpRate/netRate/drainRate/levels['spec_rpinc'], OPT.incomePct, Guard, IsRes, q.paidRp/q.stalled).

## 07/12/2026 — compat DL v117 (archive DarkLegacy_117.tar.gz, DL seul : pas de RM, DLAI ni DLU dedans)
- uid DL = v54uFUp-fG8T6jW-m8DBe9b-TH1boFU11v117 : couvert par la boucle 1..600 de wafl_order.py.
- Lobby Patch : hook DL simInit toujours là (SetArmyUnitCap 1000000) → toujours nécessaire.
- I18n : AreaReclaim.lua exporte toujours InitHotkey / dl_areareclaim. Aucune de nos tables ne cite les unités supprimées (sab/seb/ssb4102, fab/feb/frb/fsb4401, u?b1404, wsb1401, ssb4401, xsl0110). moddesc DL : liste à 13 mods, à jour sauf mention de « DarkLegacy » lui-même (cosmétique).
- Reste à vérifier : RM v101 (control.lua), DLU v27, DLAI.

## 07/12/2026 — compat RM v101 (RM_101.tar.gz vs v100 du pack bbc7014b)
- Seuls changent : README, mod_info (v101), data/researches.lua (+ fichiers ajoutés : docs, icons, textures, tools, XEA0001 modèle). Tout le reste, dont modules/sim/control.lua, abilities, apply, acuai, loc.lua, unitnames.lua, est IDENTIQUE à v100.
- researches.lua : les unités INFINITEMEX/INFINITEECO/INFINITEINFRA (échelles T4-T9 DLU) ne sont plus des recherches, ouvertes avec le palier T3. Aucun de nos mods ne référence ces catégories.
- Conséquence : Pacing v6 (IncomeThread), Lobby Patch (hooks researches.lua + control.lua), I18n (loc.lua), Cap/Supply (unitnames.lua) : aucun changement requis. Traduction : l'ancienne liste de recherches T4-T9 peut disparaître du panneau FR/EN (clés orphelines inoffensives).

## 07/12/2026 — compat DLU v27 (DLU_27.zip, lecture du code, pas testé en jeu)
- A2 confirmé : STATIONASSISTPOD gardé SEULEMENT sur xrb0104/0204/0304, ssb0104/0204/0304, sab0104, xab0104, krb0205/0305. Retiré partout ailleurs, volontairement (upgrades Infra, tourelles de récupération, drone pad, générateurs). Notre partie « postes » est donc obsolète ET risquée (elle remettrait le tag à toute structure ENGINEERSTATION non productrice, contre le choix de DLU) → à RETIRER en v6.
- uid DLU27 couvert par la boucle 1..300 de wafl_order.py.
- Notre bouton Recovery / relance : DLU v27 ne touche pas defaultOrdersTable (pollution venait de LegacyACU) → inchangé.
- SMD lents : Blueprints.lua l.58 force TOUJOURS BuildRate=50 sur toute unité DEFENSE (non corrigé en v27, à confirmer en jeu : SE ou autre hook peut surcharger après). Candidat pour un correctif Hotfix v6 (à valider avec Wafèlmolt).
- DLAI : pas de MAJ récente sur le vault FAF (Wafèlmolt 07/12) → rien à vérifier.

## v6 (06/12/2026, WAFL_DarkLegacyHotfix_v6-SNAPSHOT.20261206+6d60fb3.zip, à tester en jeu)
- Relance auto seulement si Building/Repairing et pas Reclaiming (v5 relançait à tort des ingénieurs d'AzKite en récupération).
- Correctif postes d'ingénierie RETIRÉ (DLU v27 le gère).
- Garde : bouton Recovery LegacyACU, diagnostic constructions.
- Nouveau : SMD/ADM lents. DLU hook system/Blueprints.lua force Economy.BuildRate=50 sur toute DEFENSE. On lit le BuildRate d'origine des DEFENSE+(SILO|ANTIMISSILE) avant la chaîne ModBlueprints, puis on le restaure après s'il vaut 50. Tourelles (sans SILO) inchangées. Log : `[WAFL Hotfix] BuildRate silos DEFENSE restaure (SMD/ADM) : N -> id=taux ...` (attendu N>0). Non testé en jeu : vérifier le temps de construction d'un missile SMD (~4 min attendu).
- Limite : si un mod place après DLU un BuildRate=50 légitime sur un silo, il est annulé (peu probable).

## Non publié
- CI : vérifie que tous les `.lua` du mod se chargent sous Lua 5.0 (version du moteur de FA, compilée depuis lua/lua tag v5.0) avec `tools/check_lua50.sh`.
