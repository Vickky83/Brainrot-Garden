# Inventaire d'Isolation R1, Preuve SHA-256 & Procédure de Suppression

> **Principe R1 :** 100 % des recherches, copies, assets Nano Banana 3, maquettes HTML/PNG, audits et plans préparatoires sont confinés dans `c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle\`.  
> **Aucune écriture hors périmètre** • **Aucune action Roblox Studio (`Jardin1212` intact en `v242`, non sauvegardé, non publié).**

---

## 1. Liste Exacte des Fichiers Principaux & Références Lus (Lecture Seule)

### 1.1 Scripts & Fichiers Projet surveillés par `baseline_sha256.txt` (`61` fichiers)
- **Client (`27` fichiers) :**
  - `src/client/GardenClient.client.luau`
  - `src/client/modules/` (`26` modules) : `AudioManager.luau`, `BossUI.luau`, `CodexUI.luau`, `GameOverUI.luau`, `HudLayoutController.luau`, `JuiceSwitcherUI.luau`, `LeaderboardUI.luau`, `MachineUI.luau`, `OrganViewportPreview.luau`, `PlantAnimationController.luau`, `PlantInspectUI.luau`, `PlotDistanceCuller.luau`, `PlotInteraction.luau`, `QuestsUI.luau`, `RetentionUI.luau`, `SettingsUI.luau`, `ShopUI.luau`, `StealSeedUI.luau`, `TutorialController.luau`, `UIHelpers.luau`, `UISkinHelper.luau`, `VFXManager.luau`, `VisualFXController.luau`, `WavePreviewUI.luau`, `WeatherVisuals.luau`, `ZombieAnimationController.luau`.
- **Serveur (`17` fichiers) :**
  - `src/server/` : `BossService.luau`, `CombatEngine.luau`, `GardenServer.luau`, `GeneticsService.luau`, `LeaderboardService.luau`, `LootCapsuleService.luau`, `PlantAbilities.luau`, `PlaytestTelemetryService.luau`, `PlotManager.luau`, `ProfileStore.luau`, `QuestService.luau`, `StealSeedService.luau`, `WeatherEventService.luau`, `WeedFarmService.luau`, `WorldBuilder.luau`, `ZombieAbilities.luau`, `ZombieMutationEngine.luau`.
- **Partagé (`13` fichiers) :**
  - `src/shared/` : `AssetRegistry.luau`, `AudioConfig.luau`, `EconomySimulator.luau`, `GameConfig.luau`, `GeneticsSystem.luau`, `JuiceConfig.luau`, `PlantAnimationClips.luau`, `PlantAssembler.luau`, `Trove.luau`, `UIThemeAssets.luau`, `VFXAssets.luau`, `VFXConfig.luau`, `ZombieAnimationClips.luau`.
- **Racine & Documentation Maîtresse (`4` fichiers + charte) :**
  - `default.project.json`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `GEMINI.md`
  - `docs/CHARTE_JUICE_VFX_ANIMATIONS.md` (lue en référence obligatoire)

### 1.2 Références Visuelles & Sources 3D/2D Lues (Lecture Seule)
1. **`PvZ-Garden-Warfare-references-ui-Brainrot-Garden\ui\` (`36` images + `3` `.md`) :**
   - **`gw1/` (`12` images) :** `01-hud-vague-equipe.webp`, `02-hud-combat.jpg`, `03-hud-score-capacites.jpg`, `04-hud-objectif.jpg`, `05-hud-vie-arme.jpg`, `06-selection-personnage.jpg`, `07-boutique-packs.jpg`, `08-boutique-pack-selection.jpg`, `09-boutique-cartes.jpg`, `10-menu-principal.jpg`, `11-menu-modes.webp`, `12-menu-matchmaking.jpg`.
   - **`gw2/` (`12` images) :** `01-hud-combat.jpg`, `02-hud-objectif.webp`, `03-hud-vague.jpg`, `04-hud-capacites.jpg`, `05-hud-equipe.webp`, `06-boutique-stickers.jpg`, `07-boutique-packs.webp`, `08-recompense-sticker.webp`, `09-personnalisation.jpg`, `10-personnalisation-carte.jpg`, `11-personnalisation-details.jpg`, `12-menu-options-hub.webp`.
   - **`bfn/` (`12` images) :** `01-carte.jpg`, `02-hud-combat.webp`, `03-hud-capacites.jpg`, `04-hud-objectifs.png`, `05-reward-o-tron.webp`, `06-hud-niveau.jpg`, `07-selection-personnage-plante.jpg`, `08-selection-personnage-citron.jpg`, `09-selection-personnage-zombie.webp`, `10-selection-personnage-sportif.jpg`, `11-selection-personnage-chomper.jpg`, `12-boutique-legendaire.jpg`.
   - Documentation dossier : `NOTES-REFERENCES.md`, `PROMPT-ANTIGRAVITY.md`, `SOURCES.md`.
2. **`docs\preparation_10_herbes_criardes\` (`77` fichiers) :** catalogue `CATALOGUE_PIECES_10_HERBES.md` + vues sources de `01_Paniquille`, `02_PitiePousse`, `10_TruffeRoi`, etc. (utilisées pour les 3 portraits herbes fallback).
3. **`archive\v6_production_kits\` (`507` fichiers) :** kits Blender/textures des plantes (`BananeGlissade`, `DragonfruitOmega`, `RafflesiaToxique`, etc.) utilisés pour rendre proprement les 3 portraits plantes fallback via Blender 5.3.
4. **`docs\previews\quality_pass_v206\` :** consulté en lecture seule (`BananeGlissade_3q.png`, `RafflesiaToxique_3q.png`, `DragonfruitOmega_3q.png`, puis remplacés par rendus Blender `film_transparent = True` depuis nos copies `copies_reference\fallback_sources\`).

---

## 2. Copies Créées dans `copies_reference/` (`52` fichiers)

Toutes les analyses Luau et rendus fallback ont travaillé exclusivement sur ces copies isolées :
- **`copies_reference\assets_existants\` (`2` fichiers) :** `manifest.json`, `manifest_gw2.json`.
- **`copies_reference\src\client\` (`27` fichiers) :** `GardenClient.client.luau` + les `26` modules de `modules/` (`AudioManager.luau`, `BossUI.luau`, `CodexUI.luau`, `GameOverUI.luau`, `HudLayoutController.luau`, `JuiceSwitcherUI.luau`, `LeaderboardUI.luau`, `MachineUI.luau`, `OrganViewportPreview.luau`, `PlantAnimationController.luau`, `PlantInspectUI.luau`, `PlotDistanceCuller.luau`, `PlotInteraction.luau`, `QuestsUI.luau`, `RetentionUI.luau`, `SettingsUI.luau`, `ShopUI.luau`, `StealSeedUI.luau`, `TutorialController.luau`, `UIHelpers.luau`, `UISkinHelper.luau`, `VFXManager.luau`, `VisualFXController.luau`, `WavePreviewUI.luau`, `WeatherVisuals.luau`, `ZombieAnimationController.luau`).
- **`copies_reference\src\shared\` (`7` fichiers) :** `AudioConfig.luau`, `GameConfig.luau`, `GeneticsSystem.luau`, `JuiceConfig.luau`, `UIThemeAssets.luau`, `VFXAssets.luau`, `VFXConfig.luau`.
- **`copies_reference\fallback_sources\` (`16` fichiers) :** `BananeGlissade.png`, `BananeGlissade_final.blend`, `DragonfruitOmega.png`, `DragonfruitOmega_final.blend`, `Paniquille.png`, `PitiePousse.png`, `RafflesiaToxique.png`, `RafflesiaToxique_final.blend`, `TruffeRoi.png`, `tex_banane/` (`albedo_cartoon.png`, `normal_map.png`, `roughness_map.png`), `tex_dragon/` (`albedo_cartoon.png`, `metallic_map.png`, `normal_map.png`, `roughness_map.png`).

---

## 3. Inventaire Complet Compté sur Disque (`327` fichiers isolés)

Total vérifié dans `c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle\` : **`327` fichiers**.

| Sous-dossier / Fichier | Nombre de fichiers | Détail du contenu |
| :--- | :---: | :--- |
| **`00_README_RESUME_EXECUTIF.md`** | **1** | Résumé exécutif complet pour Victoria |
| **`INVENTAIRE_ISOLATION_ET_SUPPRESSION.md`** | **1** | Ce document (inventaire, SHA-256, suppression) |
| **`baseline_sha256.txt`** | **1** | `61` empreintes SHA-256 de référence pré-mission |
| **`references_gw_analyse/`** | **1** | `ANALYSE_36_REFERENCES_GW.md` (`36/36` références GW1/GW2/BFN) |
| **`design_system/`** | **2** | `DESIGN_SYSTEM.md` + `tokens.json` |
| **`copies_reference/`** | **52** | `34` `.luau` + `2` `.json` + `16` `fallback_sources/` |
| **`assets_nano_banana_3/`** | **118** | `MANIFEST_ASSETS_NB3.md` (`1`) + scripts (`2`) + `prompts/` (`2`) + `sources_raw/` (`14`) + `rejetes/` (`9`) + `finaux/` (`90` = `83` PNG assets + `6` contact sheets + `assets_manifest.json`) |
| **`ecrans/`** | **149** | `TECH_AUDIT_800x360.md` (`1`) + `SYNTHESE_SELECTIONS.md` (`1`) + `10` dossiers écrans (`147` fichiers : `01..05, 07..10` × `15` fichiers dont `DOSSIER_ECRAN.md`, `EVALUATION.md`, `6` fichiers dans `maquettes/`, `7` dans `rejetes/` ; `06_game_over` × `12` fichiers dont `4` dans `rejetes/`) |
| **`plan_integration/`** | **2** | `PLAN_INTEGRATION_FICHIER_PAR_FICHIER.md` + `RISQUES_ET_POINTS_VICTORIA.md` |
| **TOTAL SUR DISQUE** | **`327`** | **100 % confiné dans `docs/preparation_ui_belle/`** |

---

## 4. Preuve d'Intégrité SHA-256 & Zéro Action Studio

Contrôle exécuté en PowerShell (`Get-FileHash -Algorithm SHA256`) sur la totalité des `61` lignes de [baseline_sha256.txt](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/baseline_sha256.txt) après génération finale de tous les livrables M6 :
- **Empreintes vérifiées :** **`61 / 61` concordantes (`FAIL: 0`) — 100 % intacts octet pour octet.**
- **Actions Roblox Studio (`Jardin1212`, `placeId: 134785016459221`) :**
  - `open_place` / `save_place` / `multi_edit` / `execute_luau` / `upload_image` : **0 appel exécuté**.
  - Version en Studio préservée intacte : **`v242`** *(non publiée)*.

---

## 5. Procédure de Suppression Propre (1 Commande PowerShell)

Si Victoria souhaite annuler cette préparation ou tout nettoyer d'un coup, tout étant 100 % isolé dans un seul dossier, exécuter cette **unique commande PowerShell** :

```powershell
Remove-Item -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle" -Recurse -Force
```

*(Vérification optionnelle post-suppression : `Test-Path "c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle"` doit retourner `False`.)*
