# [WAFL] DarkLegacy Hotfix

Correctifs temporaires pour Dark Legacy (DarkSide), en attendant les corrections officielles.
Mod `WAFL_DarkLegacyHotfix`, signé Wafèlmolt. Version courante : fichier `VERSION` en calver `AAAA.MM.Iterateur` (`2026.12.1`, non validée en jeu). `mod_info.lua` est aligné : uid = préfixe fixe + `v2026-12-1`, `version = 2026.12` (nombre exigé par FAF : AAAA.MM ; l'itérateur n'est que dans l'uid et VERSION).
Historique : `CHANGELOG.md`.

## Contenu
- `mod/WAFL_DarkLegacyHotfix/` : le mod, à copier dans `mods/`.
- `rapports/` : rapports de bugs pour DarkSide (problème + solution privilégiée en russe et en anglais, résumé d'une phrase en russe).

## Correctifs actifs (v6)
- Bouton Recovery de LegacyACU retiré des autres unités (`defaultOrdersTable` UI polluée, restaurée avant chaque sélection).
- Constructions qui s'arrêtent seules (changement de PV max du constructeur) : relance automatique, seulement si l'unité construit ou répare (pas en récupération). Diagnostic dans le log.
- Anti-missiles (SMD/ADM) : vitesse de construction d'origine restaurée (DLU force `BuildRate = 50` sur toute unité DEFENSE).

## Ordre de chargement
Le bloc `before`/`after` de `mod_info.lua` est généré par `WAFL_Pack/tools/wafl_order.py` : ne pas l'éditer à la main.
Le Hotfix est le dernier de la chaîne : aucun autre mod ne cite son uid. `wafl_order.py` gère ce mod en CalVer. Le Hotfix se charge après toute la chaîne WAFL, DarkLegacy, LegacyACU et DarkLegacyUnits.

## Archives
La CI (`.github/workflows/package.yml`) produit `WAFL_DarkLegacyHotfix_<VERSION>-SNAPSHOT.aaaammjj+SHA` sur branches et PR,
`WAFL_DarkLegacyHotfix_<VERSION>` sur un tag (`2026.12.1`, sans `v`).
Tant qu'une version n'est pas validée en jeu, on ne l'incrémente pas : nouvelle SNAPSHOT du même numéro.

## License
MIT, see `LICENSE`. Copyright (c) 2026 Wafèlmolt. This repository ships hooks only: to our knowledge no DarkLegacyUnits file is copied. Any code copied from DarkLegacyUnits (GPL-3.0) would stay under GPL-3.0.

## Credits
- **Dark Legacy** and **Research Mode**: by lllDarkSidelll (DarkSide), original author; used with their permission, with attribution.
- **DarkLegacyUnits (DLU)**: DarkSide's compilation of third-party unit packs (GPL-3.0).
