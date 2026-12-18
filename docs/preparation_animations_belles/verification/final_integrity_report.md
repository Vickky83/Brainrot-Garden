# Rapport Final d'Intégrité SHA-256 & Inventaire Exhaustif (`M3`)

> **Portée :** Preuve objective de non-modification du dépôt principal *Brainrot Garden* (`C:\Users\steve\Desktop\Roblox`) lors de la préparation isolée `docs/preparation_animations_belles/`.  
> **Note environnement (`git` absent) :** Comme `git` n'est pas installé sur le poste et qu'aucun dossier `.git` n'existe (`Test-Path .git == False`), la preuve repose sur le contrôle cryptographique SHA-256 complet contre la baseline générée en Jalon M0 (`verification/baseline_hashes.csv`, `19 157` fichiers).  
> **Roblox Studio (`Jardin1212`) :** **0** appel `save_place`, **0** publication, **0** modification de la place `placeId: 134785016459221`.

---

## 1. Résultat du Contrôle d'Intégrité SHA-256 (`check_integrity.ps1`)

### Commande exécutée
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\verification\check_integrity.ps1"
```

### Résumé exact de la sortie
```text
=== ATTESTATION D'INTÉGRITÉ SHA-256 (ISOLATION BRAINROT GARDEN) ===
Horodatage UTC   : 2026-12-18T01:07:46Z
Racine contrôlée : C:\Users\steve\Desktop\Roblox
Dossier exclu    : C:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles
Fichiers baseline: 19157
Fichiers actuels : 19600
Added=443, Removed=0, Modified=0
```

### Interprétation & Ventilation des `Added` (Preuve d'Isolation Totale)
- **`Modified = 0`** sur l'ensemble des `19 157` fichiers de la baseline (`src/`, `blender/`, `archive/`, `assets/`, `docs/`, racine).
- **`Removed = 0`** sur l'ensemble des `19 157` fichiers de la baseline.
- **`Added = 443`** (dont la totalité réside exclusivement dans les **3 dossiers frères de préparation isolée** qui tournaient en parallèle pendant la session nocturne — `0` fichier ajouté ailleurs) :
  - `docs\preparation_sons_beaux\` (`114` fichiers — *dossier isolé Audio*)
  - `docs\preparation_ui_belle\` (`182` fichiers — *dossier isolé UI*)
  - `docs\preparation_vfx_beau\` (`147` fichiers — *dossier isolé VFX*)
- **Contre-contrôle PowerShell hors dossiers de préparation isolés :**
  - `src/` : **0** ajouté, **0** modifié, **0** supprimé.
  - `blender/` : **0** ajouté, **0** modifié, **0** supprimé.
  - `archive/` : **0** ajouté, **0** modifié, **0** supprimé.
  - `assets/` : **0** ajouté, **0** modifié, **0** supprimé.
  - Racine (`SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `GEMINI.md`, `default.project.json`, `selene.toml`, `stylua.toml`, `rokit.toml`) : **0** ajouté, **0** modifié, **0** supprimé.
  - `docs/` hors les 4 dossiers `preparation_*` : **0** ajouté, **0** modifié, **0** supprimé (`OUTSIDE_ISOLATED_PREP_COUNT = 0`).

---

## 2. Inventaire Exact des Fichiers Principaux Lus (`165` Fichiers)

### 2.1 Scripts `src/` Lus et Copiés en Lecture Seule (`17` fichiers)
1. `src/client/modules/PlantAnimationController.luau` (`61 474` octets)
2. `src/client/modules/ZombieAnimationController.luau` (`28 540` octets)
3. `src/client/modules/OrganViewportPreview.luau` (`57 737` octets)
4. `src/client/modules/VFXManager.luau` (`199 437` octets)
5. `src/shared/PlantAnimationClips.luau` (`589 312` octets)
6. `src/shared/ZombieAnimationClips.luau` (`66 443` octets)
7. `src/shared/PlantAssembler.luau` (`47 542` octets)
8. `src/shared/AssetRegistry.luau` (`26 906` octets)
9. `src/shared/JuiceConfig.luau` (`8 190` octets)
10. `src/shared/VFXConfig.luau` (`17 642` octets)
11. `src/shared/GameConfig.luau` (`89 913` octets)
12. `src/shared/AudioConfig.luau` (`67 390` octets)
13. `src/server/CombatEngine.luau` (`161 799` octets)
14. `src/server/PlantAbilities.luau` (`37 426` octets)
15. `src/server/ZombieAbilities.luau` (`37 537` octets)
16. `src/server/WeedFarmService.luau` (`18 534` octets)
17. `src/server/BossService.luau` (`16 541` octets)

### 2.2 Documentation & Configuration Racine (`8` fichiers)
1. `SESSION_HANDOFF.md` (`64 345` octets — également copié dans `copies_ref/docs/`)
2. `PLAN_50_ETAPES_BRAINROT_GARDEN.md`
3. `GEMINI.md`
4. `docs/CHARTE_JUICE_VFX_ANIMATIONS.md` (`22 371` octets — également copié dans `copies_ref/docs/`)
5. `docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md`
6. `default.project.json`
7. `selene.toml`
8. `stylua.toml`

### 2.3 Références Garden Warfare (`42` fichiers)
- `PvZ-Garden-Warfare-references-animations-Brainrot-Garden/animations/NOTES-REFERENCES.md` (`2 627` octets)
- `PvZ-Garden-Warfare-references-animations-Brainrot-Garden/animations/SOURCES.md` (`14 791` octets)
- **`40` images inspectées visuellement :** `gw1/` (`11` images), `gw2/` (`15` images), `bfn/` (`14` images) — toutes cataloguées dans [00_INDEX_REFERENCES_GW.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/docs/00_INDEX_REFERENCES_GW.md).

### 2.4 Scripts & Modèles Blender / Archive (`98` fichiers)
- **Scripts Blender (`2`) :** `blender/scripts/animate_pilot_7_rework.py` (`34 946` octets), `blender/scripts/animate_zombies_v1.py` (`22 303` octets).
- **Scènes `.blend` (`9`) :** les `7` `*_final.blend` sous `archive/v6_production_kits/pilot/*/` (`RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique`) + `blender/assets/quality_pass/weeds/Paniquille/Paniquille_master.blend` + `blender/assets/quality_pass/zombies/ZombieBoss/ZombieBoss_Baked.blend`.
- **Textures & Tiles (`87`) :** `42` textures PBR dans `blender/assets/rework_v228/pilot/*/textures/`, `17` tiles dans `archive/v6_production_kits/pilot/*/nano_banana_tiles/`, `24` textures dans `blender/assets/quality_pass/weeds/Paniquille/textures/`, et `4` textures dans `blender/assets/quality_pass/zombies/ZombieBoss/textures/`.

---

## 3. Copies Créées dans `copies_ref/` (`120` Fichiers, `55 049 096` Octets)

- **119 copies exactes** vérifiées octet-pour-octet par SHA-256 (`0` discordance, `0` texture manquante sur les `9/9` scènes `.blend` ouvertes en Blender 5.3.1 headless) :
  - `copies_ref/src/` : **17** scripts Luau (`1 502 362` octets)
  - `copies_ref/docs/` : **4** documents (`104 134` octets)
  - `copies_ref/blender_scripts/` : **2** scripts Python (`57 249` octets)
  - `copies_ref/rigs/` : **9** fichiers `.blend` + **87** textures/tiles (`53 372 346` octets)
- **+ 1 manifeste :** `copies_ref/MANIFEST_COPIES.md` (`13 005` octets) contenant les **119** lignes de correspondance exacte Source ↔ Copie ↔ Taille ↔ SHA-256.

---

## 4. Inventaire Complet des Fichiers Isolés Produits (`254` Fichiers sous `docs/preparation_animations_belles/`)

### 4.1 Répartition Chiffrée par Dossier
| Dossier sous `docs/preparation_animations_belles/` | Nb Fichiers | Taille (octets) | Rôle |
| :--- | :---: | ---: | :--- |
| `(racine)` | **1** | `49 064` | `REVIEW_MATINALE_VICTORIA.md` (livrable matinal 10 sections) |
| `concurrence/` | **10** | `270 187` | Fiches concurrence `01`..`09` + synthèse vetos/rejets `10` |
| `copies_ref/` | **120** | `55 049 096` | `119` copies exactes en lecture seule + `MANIFEST_COPIES.md` |
| `docs/` | **1** | `28 548` | `00_INDEX_REFERENCES_GW.md` (analyse des 40 images GW) |
| `integration/` | **1** | `24 576` | `PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md` (non appliqué) |
| `prototypes_luau/` | **7** | `191 947` | `6` modules Luau `--!strict` + `tests/run_all.luau` (`263/263` OK) |
| `storyboards/` | **110** | `20 736 799` | Index, `2` scripts, `11` planches finales, `3` rejets, `78` rendus `_renders/`, `12` fichiers prompts NB3 (`11` + `manifest`), `3` prompts rejetés |
| `verification/` | **4** | `4 231 287` | `baseline_hashes.csv`, `check_integrity.ps1`, `luau_test_report.md`, `final_integrity_report.md` |
| **TOTAL** | **254** | **`80 581 504`** | **100 % isolé dans `docs/preparation_animations_belles/`** |

### 4.2 Liste Détaillée des `134` Livrables Générés (Hors `copies_ref/`)
- **Racine (`1`) :** `REVIEW_MATINALE_VICTORIA.md`
- **Documentation GW (`1`) :** `docs\00_INDEX_REFERENCES_GW.md`
- **Concurrence (`10`) :** `concurrence\01_RafflesiaToxique.md`, `02_PimentTurbo.md`, `03_BambouSniper.md`, `04_DioneeCroqueuse.md`, `05_MaisPopcorn.md`, `06_LotusCristal.md`, `07_ZombieBasique.md`, `08_HerbesCriardes_6Etats.md`, `09_MomentsSpeciaux_7Scenes.md`, `10_Synthese_Rejets_et_Vetos.md`
- **Intégration (`1`) :** `integration\PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md`
- **Prototypes Luau (`7`) :** `prototypes_luau\PlantAnimProfilesV2.luau`, `PlantAdditiveStatesV2.luau`, `ZombieAnimClipsV2.luau`, `WeedScreamAnimV2.luau`, `LabSpecialMomentsV2.luau`, `FrutigerAeroAnimMod.luau`, `tests\run_all.luau`
- **Storyboards (`110`) :**
  - `storyboards\00_INDEX_STORYBOARDS_ET_MAPPING.md`
  - `storyboards\scripts\render_storyboard_poses.py`, `compose_storyboard_sheets.ps1`
  - `storyboards\planches_finales\SB_01_RafflesiaToxique.png` à `SB_11_FrutigerAero_Variantes.png` (`11` fichiers)
  - `storyboards\versions_rejetees\REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png`, `REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png`, `REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png` (`3` fichiers)
  - `storyboards\_renders\SB_01..SB_11\p1..p6.png` (`66` fichiers) + `REJET_01..REJET_03\p1..p4.png` (`12` fichiers) = `78` fichiers
  - `storyboards\prompts_nano_banana_3\prompts_manifest.json` + `SB_01..SB_11.md` (`12` fichiers)
  - `storyboards\prompts_rejetes\REJET_PROMPT_01_Copie_PvZ_Directe.md`, `REJET_PROMPT_02_Surcharge_VFX_Illisible_Mobile.md`, `REJET_PROMPT_03_Poses_Statiques_Statue.md` (`3` fichiers)
- **Vérification (`4`) :** `verification\baseline_hashes.csv`, `verification\check_integrity.ps1`, `verification\luau_test_report.md`, `verification\final_integrity_report.md`

---

## 5. Procédure & Commande de Suppression Propre

### Commande PowerShell en 1 ligne
```powershell
Remove-Item -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles" -Recurse -Force
```

### Procédure complète de vérification post-suppression
1. Exécuter la commande ci-dessus depuis n'importe quel terminal PowerShell.
2. Vérifier que le dossier a bien disparu :
   ```powershell
   Test-Path -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"
   # Doit retourner : False
   ```
3. Aucune autre action n'est requise : `src/`, `blender/`, `archive/`, `assets/`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `default.project.json` et la place Studio `Jardin1212` n'ont jamais été modifiés.
