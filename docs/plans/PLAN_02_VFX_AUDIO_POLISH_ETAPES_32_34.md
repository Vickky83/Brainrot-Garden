# Sous-Plan 02 — VFX, Correctifs Boucle A, Polish Sensoriel & Audio 3D (Étapes 32 à 34)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Statut :** ✅ **100 % Terminé — Étapes `32` ✅ (`v152`) • `33A` ✅ (`v161`) • `33B` ✅ (`v167`) • `34` ✅ (`v172`) • Test Comparatif VFX & Juice A vs B Niveau 4 ✅ (`v176`)** → **🎯 Prochaine : Jalon Bêta 1 (Playtest 5 Inconnus)** → `PLAN_05` (`4 / 4`)  
> **Prérequis :** Sous-Plan 01 ✅ (`v75`) + Campagne Rework 3D `30/30` ✅ (`v140`) + Étape `32` ✅ (`v152`) + Étape `33A` ✅ (`v161`) + Étape `33B` ✅ (`v167`) + Étape `34` ✅ (`v172`)

---

## 🎨 Spécification Officielle — Pipeline VFX « Brainrot Garden »

Cette règle s'applique à **tous les effets visuels du jeu** (tirs, impacts élémentaires, explosions, météo, récoltes, greffe ADN, Boss) :

1. **Création des Assets VFX dans Blender 5.3 (`/swarm` avec `.agents/skills/blender-stylized-npr` & `blender-core`) :**
   - **Flipbooks PNG (`RGBA`, fond transparent, blanc pur `#FFFFFF` tintable en Luau) :** grille `4×4` / `8×8` en `512×512` ou `1024×1024`.
   - **Meshes VFX 3D low-poly (`< 300` tris par mesh, Vertex Colors) :** anneaux d'onde de choc, dômes d'explosion, socles de catégories, hélice ADN.
2. **Moteur VFX 100 % Client (`src/client/modules/VFXManager.luau`) :**
   - `ParticleEmitter` sur `Attachment` (`OneShot`/`Loop`, `FlipbookBlendFrames = true`), `Beam`, `Trail`, **`MaterialVariant`** (`BG_BrainrotCore`, `BG_FrutigerAero`, `BG_Cyberpunk`, `BG_Cristal`) pour remplacer la limite des 31 `Highlight` (`<= 5` max, mesuré `0–1`).
   - `VFXManager.luau` est le **seul** module qui lance les VFX 3D du monde ; `VisualFXController.luau` reste dédié aux feedbacks 2D/écran.
3. **Budget Performance 20 Joueurs & Mobile :**
   - **Triple protection réseau :** `UnreliableRemoteEvent` + filtrage serveur `<= 95` st + micro-batch `0.06 s` (`< 2 Ko/s` par joueur).
   - **Distance Culling client unifié** + réglage **Qualité VFX (`Élevé / Léger`)** exposé au joueur dans `SettingsUI` (`Étape 34`) + nettoyage `Trove`/`Debris`.

---

## 📊 Vue d'Ensemble du Sous-Plan 02 (Réaligné Post-Audit)

| Étape | Chantier | Livrable clé | Statut |
| :--- | :--- | :--- | :---: |
| **Étape 32** | 4 Catégories Esthétiques V1.0 (`MaterialVariant`) & `VFXManager` | 8 Flipbooks + 3 Traînées + 4 `VFXMesh_*` + 4 `MaterialVariant` + `VFXManager.luau`, `Highlight <= 1` | ✅ **FAIT (`v152`)** |
| **Étape 33A** | **Correctifs Boucle A, Greffe 6 Organes & Effet 3D Vue Explosée Labo** | Vrai cumul 6 organes `ComputeStats` + preview `Avant → Après`, vue explosée & séquence de greffe Labo, nerf Boss V5 / lissage V3, `GameOverUI` pédagogique, `WeedZone`/Boutique | ✅ **FAIT (`v161`)** |
| **Étape 33B** | **Récolte Douce, Orbes Aimantés, Fixes Mobile `800×360` & Polish Tweens UI** | Tournesol non bloquant (`1.5 s`), orbes/`⚙️` aimantés (`26` st), `Beam` Capsules, barre PV (`112×42`), fixes HUD mobile `800×360`, confirmation `ParcelTier`, tweens UI, hygiène `Mesh_PorchMachine`/`SpinDNA`/culling/`stylua` | ✅ **FAIT (`v167`)** |
| **Étape 34** | **Audio API 3D Complète & Menu Paramètres `⚙️` (`SettingsUI`)** | `AudioConfig.luau` (10 catégories, 67 IDs vérifiés) + `AudioManager.luau` (`AudioPlayer`/`Wire`/`AudioEmitter` isolés `> 60` st, 24+8 voix) + `SettingsUI.luau` (`VFXManager.SetQuality`, mobile `800×360`, persistance `ProfileStore`) + `CATALOGUE_SONS_FUTURS` | ✅ **FAIT (`v172`)** |

---

## Étape 32 — 4 Catégories Esthétiques V1.0 (`MaterialVariant`), VFX Élémentaires & `VFXManager` ✅ (`version 152`)
- **Checklists techniques :**
  - [x] Blender 5.3 ([generate_vfx_textures.py](file:///c:/Users/steve/Desktop/Roblox/blender/assets/vfx_v1/build/generate_vfx_textures.py) & [build_vfx_meshes.py](file:///c:/Users/steve/Desktop/Roblox/blender/assets/vfx_v1/build/build_vfx_meshes.py)) : 8 flipbooks `4×4` `512×512` `#FFFFFF`, 3 traînées `256×256`, 12 maps PBR `512×512`, 4 meshes `< 250` tris ([manifest_vfx.json](file:///c:/Users/steve/Desktop/Roblox/assets/vfx_v1/manifest_vfx.json)) + [VFXAssets.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/VFXAssets.luau) + [VFXConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/VFXConfig.luau) + `ReplicatedStorage.Assets.VFX`.
  - [x] [AssetRegistry.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AssetRegistry.luau) & `MaterialService` : 4 **`MaterialVariant`** (`BG_BrainrotCore`, `BG_FrutigerAero`, `BG_Cyberpunk`, `BG_Cristal`) sur `_CategorySocle`, suppression `_GeneHighlight` / `_GeneAuraOrb` / `_MutationHighlight`.
  - [x] [VFXManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VFXManager.luau) (`Trove` + `Debris`, culling `> 90` st, mode `Eleve`/`Leger`, flashs 0 paquet réseau via `PlantAnimationController`, Paliers 1–6).
- **Validation (`v152`) :** `0–1` `Highlight`, `GetActiveVFXCount() == 0`, 20 parcelles `2.65 ms` Heartbeat / `59.89 FPS` / `0.158 KB/s`, Galaxy A06 & iPhone 17 Pro `59.97–60.01 FPS`, `0` erreur console gameplay.

---

## Étape 33A — Correctifs Boucle A, Greffe 6 Organes & Effet 3D Vue Explosée Labo ✅ (`version 161`)
- **Objectif :** Réparer le cœur du gameplay et la promesse centrale *« Fabrique ta plante monstre pièce par pièce et elle se bat pour toi »*, puis lever les murs d'équilibrage V3/V5 et la défaite punitive avant le Playtest 5 inconnus.
- **Checklists techniques :**
  - **A. Vraie Greffe 6 Organes & Aperçu `Avant → Après` (Critique) :**
    - [x] `GeneticsSystem.luau` (`ComputeStats` + `PreviewGeneUpgrade` + `GraftOrganInPlace` + `CombatEngine.luau` + `GeneticsService.luau` + `BossService.luau` + `LootCapsuleService.luau` + `StealSeedService.luau`) : lecture et cumul réel des **6 organes** de `seed.organs` (`Base` rendement/soleil, `Stem` PV, `Core` dégâts + passif, `Limbs` cadence + multi-tirs, `Head` élément, `Hat` trait spécial + bonus diversité multi-espèces). Vérifié en combat réel sur `Plot_1` (`57.4 DPS`, `385 PV`, `19 $/10 s`, `Acide`, `Epines`).
    - [x] `MachineUI.luau` + `UIHelpers.luau` : `DonorPopoverPanel` et `GraftPreviewBar` affichent le comparatif numérique **`Avant → Après`** (`⚔️ 25→26 (+1) • ❤️ 100→385 (+285) • ⏱️ 1.45s`) et le rôle avant `GREFFER / FUSER`.
  - **B. Effet 3D « Plante en Découpe / Vue Explosée » dans le Labo (`OrganViewportPreview.luau` / `MachineUI.luau`) :**
    - [x] Bouton `🧩 Éclater` : écarte la plante en **6 organes séparés lisibles** avec `6/6` pilules `ExplodedLabel_*` (`Hat: Trait`, `Head: Élément`, `Core: Dégâts`, `Limbs: Cadence`, `Stem: PV`, `Base: Soleil`) 100 % cadrées dans le `ViewportFrame` (`TournesolSkibidi` et `PistoSigma` vérifiés sans chevauchement ni coupe, y compris pendant l'aperçu candidat `GraftPreviewBar`).
    - [x] **Séquence de greffe animée (`PlayGraftSequence`, client `TweenService`, 0 surcharge réseau) :** sortie de l'ancien organe, arrivée du nouveau, réassemblage 6 organes, flash ADN `LabFusion` et resynchronisation `ExplodeToggleBtn` (`"🧩 Éclater"`).
    - [x] **Naissance d'une hybride (`PlayHybridBirthSequence`):** bascule auto vers l'onglet `Graft`, rassemblement animé des 6 pièces lors d'une `HybridizeSeeds` en `Fusion ???`.
  - **C. Courbe de Combat V1–V5, `GameOverUI` & Économie Boucle A (Critique) :**
    - [x] `GameConfig.luau` + `ZombieMutationEngine.luau` + `CombatEngine.luau` + `EconomySimulator.luau` : Vague 3 lissée (`8` zombies max `1` mutation), `ZombieBoss` `760 PV` base (`1260 PV` en V5 tri-muté `Carapace + Régénérant + SurchargeBrainrot`), regen Boss plafonnée à `10 PV/s` (`18 PV/s` autres) et `EconomySimulator.RunAll()` étendu aux mutations V3/V5.
    - [x] **`[NEW]` `src/client/modules/GameOverUI.luau`** + `GardenClient.luau` + `GardenServer.luau` + `CombatEngine.luau` + `VisualFXController.luau` : modale GW2 pédagogique (`💀 DÉFAITE — VAGUE X`, zombie fautif, badges mutations, `counterTip`, résumé pelouse, remboursement `50 %` des plantes détruites, plancher garanti `>= 75 BrainCash`), bouton **`🔄 Réessayer cette vague`** (`RetryWave` conservant/soignant les plantes survivantes) et bouton **`🧬 Aller au Labo`**.
    - [x] `GameConfig.luau` + `WeedFarmService.luau` + `GardenServer.luau` + `VisualFXController.luau` : récompenses `WeedZone` recalibrées (`moyenne 8.52 $`, combo plafonné `×1.5`) + drop `⚙️ Organes` (`+1/+2 ⚙️`, pitié garantie `WEED_ORGAN_PITY_PULLS = 6`, feedback cyan `+X ⚙️`) + rééquilibrage Boutique (`Pack Organes 95 $`, `Élite 680 $`, `Mythique 1350 $`).
- **Validation (Gate 33A — `v161` non publiée) :** `17/17` scripts synchronisés Studio, `EconomySimulator.RunAll()` `ok = true` (`0` échec ; `Moyenne Mauvaise Herbe: 8.52 $`, `ZombieConeTriple V3 TTK = 11.4s/9.9s`, `ZombieBoss V5 TTK = 30.4s vs trajet 32.3s`), multi-greffe 6 organes testée live, `ZombieBoss` V5 tri-muté battu en combat réel, `GameOverUI` + `RetryWave` (`+80 $` / plantes conservées) + `Aller au Labo` vérifiés, `WeedZone` (`10` pulls = `+113 $` & `+3 ⚙️`), `ShopUI` (`95/240/680/1350 $`), vue explosée & séquences Labo capturées (`Step33A_*.png/.mp4`), `selene` `0` erreur / `0` warning sur les `17` fichiers, `stylua --check` OK (`exit 0`), `0` erreur console gameplay, sauvegardé **`version 161`**.

---

## Étape 33B — Récolte Douce, Orbes Aimantés, Fixes Mobile `800×360` & Polish Tweens UI ✅ (`version 167`)
- **Objectif :** Supprimer les frictions de ramassage, corriger tous les chevauchements HUD sur petit smartphone (`800×360`), polir les animations d'interface et nettoyer les petits bugs techniques repérés par l'audit.
- **Checklists techniques :**
  - **A. Récolte Douce, Orbes Aimantés & Lisibilité Combat (R1) :**
    - [x] **Tournesol collecte douce (`CombatEngine.luau`) :** fenêtre de grâce `SOFT_HARVEST_GRACE_SEC = 1.5 s` (`HarvestReady = true`) suivie de l'auto-éjection `softHarvestPlant` d'un `BrainCashOrb` sans bloquer le cycle suivant.
    - [x] **Aimantation magnétique fluide 60 FPS (`CombatEngine.luau`, `VFXManager.luau`) :** orbes `BrainCash` (`ORB_MAGNET_RADIUS = 26` st) et orbes cyan `⚙️` (`SpawnOrganOrbFlight` à l'arrachage) volant en courbe douce avec `VFXAssets.Flipbooks.SparkleBubble` & `Trails.AcidDrip` (`Step33B_Orbs_Magnet.mp4`).
    - [x] Faisceau lumineux vertical `Beam` (`Width0 = 2.30`, `Width1 = 0.85`) sur **Capsule Graine Rare** (`LootCapsule`), mini-barre de PV discrète sur `PlantStatusGui` (`112×42`, `PlantHpRatio`, `HpBarBg.Visible = true` quand blessée) et lueur dorée sur plantes prêtes (`Highlight = 1 <= 5`).
  - **B. Fixes HUD Mobile (`800×360` / `HUD=705×280`) & Polish `TweenService` (R2) :**
    - [x] `Samsung Galaxy A06` (`800×360`) sans aucun chevauchement (`WeatherHudContainer`, `LeftNavColumn`, `BossBarFrame` + `TextTruncate`, `TutorialBanner`, `StealHudBanner`, `WaveBanner`, `ToastContainer`, `WavePreviewCard`, `Hotbar`, `PlantInspectCard`, `ShopUI`, et `MachineUI` 6 slots radiaux `34×34` espacés de `7.6 px` + onglet `Fusion ???`).
    - [x] Modale de confirmation + annulation avant achat d'une case verrouillée (`ParcelTier` dans `PlotInteraction.luau` : `Annuler` préserve `Cash`/`Unlocked=false`, `Confirmer` débite et débloque).
    - [x] Polish `TweenService` sur `MachineUI` (rebond `GREFFER / FUSER`, flash de greffe réussie), badges HUD et transitions modales propres.
  - **C. `WeedZone` & Hygiène Technique Audit (R3 & R4) :**
    - [x] `WeedZone` sans bloc ni cadre jaune parasite (`CenterDash` exclu sous `WeedZone`/`WelcomePlaza`, sanitation `WorldBuilder`/`WeedFarmService`, captures avant/après `Step33B_WeedZone_Before.jpg` / `Step33B_WeedZone_After.jpg`, `16/16` herbes, `+5..+10 $` & `+1 ⚙️` `MandragoreDoree` intacts).
    - [x] `VFXManager.luau` (`Mesh_PorchMachine` + purge `hookedInstances` & `watchZombieModel` dans `Trove`), tag `SpinDNA` dans `WorldBuilder.luau`, culling unifié `90/95` st via `VFXConfig`, doublons serveur `WateredDroplets`/`FertilizerHalo` supprimés (`CombatEngine.luau`), `GardenClient.client.luau` mappé dans `default.project.json`, formatage `stylua` global.
- **Validation (Gate 1 & Gate 2 `PASS` — `v167` non publiée) :** `50/50` scripts synchronisés & `loadstring` `50/50` PASS, `stylua --check src/` `exit 0`, `selene src/` `0` erreur / `0` parse error, `EconomySimulator.RunAll()` `ok = true`, Vague 1 complète sans erreur console gameplay (`Step33B_Orbs_Magnet.mp4`, `Step33B_LootCapsule_Beam.jpg`, `Step33B_Plant_HpBar.jpg`, `Step33B_Mobile_800x360_*.jpg`), sauvegardé **`version 167`**.

---

## Étape 34 — Audio API 3D Complète & Menu Paramètres `⚙️` (`SettingsUI`) ✅ (`version 172`)
- **Objectif :** Sortir le jeu du silence complet, spatialiser le son entre les 20 parcelles sans cacophonie, préparer le catalogue extensible (15 plantes / 15 zombies / 10 herbes) et exposer les volumes + Qualité VFX (`Élevé / Léger`) au joueur.
- **Checklists techniques :**
  - [x] **Configuration Audio 10 Catégories & Assets Vérifiés ([AudioConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AudioConfig.luau), `AssetRegistry.luau`, [CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/docs/CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md)) :** `67/67` IDs libres/synthétisés `.ogg` & Creator Store vérifiés (`IsReady == true`, `TimeLength > 0`, zéro copyright), `10` catégories (`tir`, `impact`, `capacite_speciale`, `cri`, `degats`, `mort`, `apparition`, `arrachage`, `recompense`, `ambiance`), `Plot60` à `0.0` dès `58` st, pré-enregistrement des `15` futures plantes, `15` futurs zombies et `10` futures herbes criardes.
  - [x] **Moteur Audio API Moderne ([AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/AudioManager.luau)) :** `0` `Sound`/`SoundGroup` legacy — `AudioPlayer` (`.Asset`) + `Wire` + `AudioEmitter` (`Custom` + `SetDistanceAttenuation`) + `AudioDeviceOutput`, garde `pcall` `DefaultListenerLocation`, `24` voix 3D + `8` voix 2D + `2` lecteurs musique en crossfade (`Music_GardenChill` auto-reprise `15 s`/`Heartbeat`), `2` couches d'ambiance 3D (`Hub`, `Plot`, `WeedZone`, `Graveyard`, `StealArena`, `Rain`, `Storm`), priorités `1..4`, randomisation hauteur/volume, combo pitch orbes, culling dur `> 62` st (`Plot60`), routage client à propriétaire unique (`PlantAnimationController`, `ZombieAnimationController` `ZBossStomp`, `VFXManager` `CombatVFXBatch` + `"P"`/`"W"`, `VisualFXController`, `OrganViewportPreview`, `BossUI`, `WeatherVisuals`, UI).
  - [x] **Persistance & Paramètres (`ProfileStore.luau`, `WorldBuilder.luau`, `GardenServer.luau`, [SettingsUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/SettingsUI.luau), `HudLayoutController.luau`, `GardenClient.client.luau`) :** `ProfileStore.settings` (`musicVolume`, `sfxVolume`, `uiVolume`, `muted`, `vfxQuality`, `lowPerfPromptDismissed`), `UpdateSettings` validé (`isFiniteNumber`, liste blanche, `0.15 s` rate-limit), menu GW2 Moderne `800×360` sans chevauchement (`MenuDrawer` `ScrollingFrame`, cibles `>= 44 px`, `0` fond `#FFFFFF`, débranchable `USE_SKIN_ASSETS`), bascule `VFXManager.SetQuality`, détection mobile faible gardant `"Élevé"` par défaut avec bannière + indicateur `!`.
- **Validation (Gate 1 & Gate 2 `PASS` — `v172` non publiée) :** `53/53` scripts synchronisés & `loadstring` `53/53` PASS, `stylua --check src/` `exit 0`, `selene src/` `0` erreur / `0` parse error, `lune` offline `823/823` PASS + sondes Challenger PASS, Playtest Studio (`Music_GardenChill` actif dès le boot, vague + combat + `Plot60` `> 62` st isolé, stress 20 parcelles `3.336 ms` / `maxActive3D = 11 <= 24`, Tournesol/Orbes, `WeedZone` 4 herbes, Labo complet, 5 sons spéciaux Boss V5, Boutique/Capsule, Desktop + `800×360` + `Skin: OFF` dans `docs/previews/step34_audio_settings/`), `0` erreur console gameplay, sauvegardé **`version 172`** → **Prêt pour 🎯 Jalon Bêta 1 (Playtest 5 Inconnus)** !

---

## Annexe — Validation Comparative VFX & Animations (« Juice ») A vs B (Niveau 4) ✅ (`version 176`)
- **Objectif :** Comparer en jeu **Version A** (propre), **Version B** (**Niveau 4 : « Abusé contrôlé »**, cible officielle) et **N5** (aperçu Niveau 5 *« Chaos total »*) sur les **8 moments clés** × **12 dimensions** sans modifier les 30 modèles 3D ni l'équilibrage.
- **Implémentation (`0` trafic réseau client→serveur supplémentaire, `< 0.1 Ko/s` `CombatVFXBatch`, `0–1` `Highlight <= 5`) :**
  - `[NEW]` [JuiceConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/JuiceConfig.luau) (profils `"A"`, `"B"`, `"L5"` + composition `GetEffectiveProfile` avec `Élevé`/`Léger`) & `[NEW]` [JuiceSwitcherUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/JuiceSwitcherUI.luau) (pilule GW2 `A / B ★ / N5` + touche `F8`, `0` collision Desktop & Mobile `800×360` y compris Labo et Paramètres ouverts).
  - Extensions sur `CombatEngine.luau` (dégâts `d` sur `"H"`/`"Crit"`/`"X"`), `VFXConfig.luau`, `VFXManager.luau`, `PlantAnimationController.luau`, `ZombieAnimationController.luau`, `VisualFXController.luau`, `OrganViewportPreview.luau`, `MachineUI.luau`, `HudLayoutController.luau`, `AudioManager.luau` et `GardenClient.client.luau`.
- **Métriques & Preuves (`v176` non publiée) :**
  - **Mobile `800×360` (`ScreenGui 705×280`) :** **`60.0 FPS`** (`16.66 ms` avg / `19.18 ms` p95) en `Élevé` et **`59.9 FPS`** (`16.66 ms` avg / `18.95 ms` p95, `0` shake) en `Léger`.
  - **Stress 20 Parcelles (`134` plantes, `76` zombies) :** `60.0 FPS` client, **`3.158 ms` avg / `4.315 ms` p95** Heartbeat serveur, `GetActiveVFXCount() == 0` 5 s après combat.
  - **Preuves visuelles (`23` captures) :** [docs/vfx_juice_test/](file:///c:/Users/steve/Desktop/Roblox/docs/vfx_juice_test/).
  - **Charte officielle gravée (lecture obligatoire avant tout futur modèle, animation, VFX et son) :** [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md).
