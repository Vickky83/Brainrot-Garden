# Suivi Expansion Pré-V1.0 — Brainrot Garden (`Jardin1212`)

> **Dernière mise à jour :** 17/12/2026  
> **Référence Place :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`) — **Sauvegardé `version 206`, Non publié (`R5`)**  
> **Charte sensorielle active :** [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (`JuiceConfig.DEFAULT_MODE = "B"`, Niveau 4 « Abusé contrôlé », `JuiceSwitcherUI` masqué par défaut hors mode dev)  
> **Plan Directeur :** [PLAN_06_BOUCLE_MONETISATION_COMPETITION.md](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md) & [PLAN_05_EXPANSION_PLANTES_ZOMBIES_BOUCLE.md](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_05_EXPANSION_PLANTES_ZOMBIES_BOUCLE.md)
> *(Note : la synchro Google Drive n'a pas été exécutée automatiquement dans ce run et reste disponible via `gdrive` si souhaité.)*

---

## 1. Vue d'Ensemble des Jalons (`M0` – `M5`)

| Jalon | Intitulé | Statut | Preuves / Notes |
| :-: | :--- | :---: | :--- |
| **M0** | Réconciliation Pré-M0 + Phase 1 Mini-polish Boucle A (`10 ter`) + Masquage `JuiceSwitcherUI` | ✅ **Fait (`v179`)** | `selene src/` (`0` err/warn), `stylua --check src/` (`0`), `EconomySimulator` (`0` échec), Playtest PC & `800×360` PASS, sauvegardé `v179` (`GATE_M0.md`, captures `docs/previews/expansion_v1/m0_phase1/`). |
| **M1** | Pilote Complet (`MentheChill`, `ZombieInfirmier`, `Paniquille`) | ✅ **Fait (`v184`)** | Modèles 3D + 6 organes, armature 17 os, animations Slerp/Armature, cross-grafts BBox `0.00`, audio & portraits Open Cloud (`GATE_M1.md`, `manifest_pilote.json`). |
| **M2** | Architecture Générique (`PlantAbilities` / `ZombieAbilities`), Coup de Jus `4 s`, `8` Synergies & Lot 1 (`PLAN_05`) | ✅ **Fait (`v190`)** | Inclut `AloeDocteur`, `PimentTurbo`, `TrefleStonks`, `BambouSniper`, `ZombieCatapulte`, `ZombieParkour`, `PitiePousse`, `RonflHerbe` (`manifest_lot1.json`, `GATE_M2.md`). |
| **M3** | Lots 2 & 3 — Roster Complet (`21` Plantes / `25` Zombies / `10` Herbes Évoluées) | ✅ **Fait (`v200`)** | 29 nouveaux personnages intégrés (Blender + Studio + Shared + Server + Client), `ZombieTitanChantier`, `CramponPousse ×2`, fragments/caps `PLAN_10`, `57/57` scripts & `EconomySimulator` (`0` échec), sauvegardé `v200` (`GATE_M3.md`, `manifest_lot2.json`, `manifest_lot3.json`). |
| **M4** | UI Mobile-First `800×360`, Récolte Hors-Ligne Armée Réelle, `GameOverUI` Contre conseillé, Équilibrage & Hooks Sans Paywall | ✅ **Fait (`v204`)** | `ShopUI` 21P + filtres/tri + `DragonfruitOmega` Rebirth 1, `CodexUI` virtualisé + Vue Explosée 3D + Herbier 10H + 8 Synergies, `MachineUI` Synergies Avant→Après + `-50 %` Bon ADN + `OpenWithCounter`, `RetentionUI` armée réelle (`savedPlotArmy`), `HudLayoutController` Hotbar 21P `800×360`, `EconomySimulator` (`0` échec), sauvegardé `v204` (`GATE_M4.md`). |
| **M5** | Preuves Finales, Vidéo Chapitrée, Checklists 56 & Rapport en 20 Points + Gates 1 & 2 | ✅ **Fait (`v206`)** | Vidéo récap chapitrée [BrainrotGarden_Expansion_Recap_Final.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/BrainrotGarden_Expansion_Recap_Final.mp4) (`04:41`, `1280×720`, `30 fps`, `86 704 076` o) + [INDEX_TIMECODES.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/INDEX_TIMECODES.md) + [CHECKLISTS_CHARTE_JUICE_56.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/CHECKLISTS_CHARTE_JUICE_56.md) (`56/56` + `4` alias) + [RAPPORT_FINAL_EXPANSION_PRE_V1.md](file:///c:/Users/steve/Desktop/Roblox/docs/RAPPORT_FINAL_EXPANSION_PRE_V1.md). Gate 1 (`GATE_RESULT.md` PASS `v206`, `57/57` parité, stress20 `3.793 ms`, réseau `124.4 B/s`) + Gate 2 (`Shard A` PASS, `Shard B` CLEAN PASS, `Challenger` PASS avec 3 notes mineures non bloquantes). |
| **🎯 Bêta 1** | **Playtest 5 Inconnus (Phase 1 Boucle A)** | ⏳ **Restant (Humain)** | Prérequis humain avant verrouillage définitif de la boucle ([PLAYTEST_5_INCONNUS_GUIDE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYTEST_5_INCONNUS_GUIDE.md)). |
| **🎯 Bêta 2** | **Playtest Humain Phase 2 (Boucle B 21/25/10 + Coup de Jus 4 s)** | ⏳ **Restant (Humain)** | Prérequis humain avant passage vers V1.0A / Duel `3 min` V1.0B. |
| **Pub.** | **Publication Publique Roblox (`Jardin1212`)** | ⏸️ **Bloqué (R5 / Humain)** | `version 206` volontairement **non publiée** (décision créateur après playtests humains & V1.0). |

---

## 2. Détail par Statut

### ✅ Fait
- **Socle Technique Phases 1–7 (`v176/v177`) :** Boucle A (`6` plantes, `10` zombies, `4` herbes, Labo 3D 6 organes, Boss, Double Météo, Steal a Seed, Audio 3D `AudioManager`, VFX Blender 5.3 + Charte Juice Niveau 4 Mode `"B"` actif par défaut).
- **Audit de référence (`INVENTAIRE_COMPLET_REFERENCES.md`) :** `4 611` fichiers vérifiés (`0` corrompu, `0` copie déguisée) — `15/15` nouvelles plantes complètes, `15` nouveaux zombies (`101/258` PNG), `10` nouvelles herbes (`63/193` PNG).
- **M0 — Gate PASS (`version 179` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Preuves Gate M0 :** [GATE_M0.md](file:///C:/Users/steve/.gemini/antigravity/scratch/teamwork/2ea48e0e-acaf-4083-a380-d19758574706/.agents/teamwork/orchestrator_1/GATE_M0.md) & captures Avant/Après/Annotées dans [docs/previews/expansion_v1/m0_phase1/](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/m0_phase1/).
  - **Serveur & Shared (`src/shared/`, `src/server/`) :**
    - `GameConfig.luau` : `GetWaveOrganPartsReward(1)` garantit **`+1 ⚙️`** dès la Vague 1 (même hors tutoriel) ; `GetWaveDefinition(1)` resserre `spawnInterval` à **`2.40 s`** (`math.max(0.85, 2.40 - (wave - 1) * 0.11)`).
    - `EconomySimulator.luau` : `RunAll()` PASS (`0` échec, `w1 == 1`).
    - `WorldBuilder.luau` & `GardenServer.luau` : `RemoteEvent` `MovePlant`, `RATE_LIMITS.MovePlant = 0.25`, exposition dans `GameStateUpdate` (`waveActive`, `freeMovesRemaining`, `seedCooldowns`).
    - `CombatEngine.luau` : `animatePlantGrow` à **`0.80 s`**, cooldown placement serveur par graine (`PLANT_COOLDOWN_SEC = 0.80`), `CombatEngine.MovePlantOnPlot` (`1` déplacement gratuit entre vagues préservant `hp`, `dna`, `organs`, `localUpgrades`, `cost`, `fertilizerCharges`, `wateredUntil`, `PlantStatusGui`, `GrowDone = true`, `minY = 0`, `VisualFX` `"PlantMoved"` `<= 95` st), et `projPart:SetAttribute("Species", profile.sourceSpecies or plant.plantId)` pour les hybrides armés.
    - `GeneticsService.luau` : recyclage de graine custom (`Recycle`) crédite **`+1 ⚙️`** en plus du remboursement BrainCash (`♻️ Graine recyclée : +%d $ & +1 ⚙️ !`).
  - **Client & Réconciliation Studio (`src/client/`) :**
    - `VFXManager.luau` : garde `state.timerThread ~= coroutine.running()` synchronisée entre disque et Studio.
    - `JuiceSwitcherUI.luau` & `GardenClient.client.luau` : Mode B Niveau 4 actif par défaut, panneau masqué par défaut même en Studio (verrou strict `RunService:IsStudio() == true and ReplicatedStorage:GetAttribute("DevToolsEnabled") == true`, touche `F8` inerte hors mode dev).
    - `HudLayoutController.luau` : `MiniCompass` 1 ligne auto-masquée sous Tuto/Modale/Boss/Bannière/Toast (PC & `800×360` sans chevauchement), pastille `LaboBadge` sur `MachineButton` dès `organParts >= 1`, affichage cooldown Hotbar et pilule inter-vagues `Déplacer (1 gratuit)`.
    - `PlotInteraction.luau` : flux 2-étapes `MovePlant` (source → case libre) sans conflit avec Inspecter/Pelle/Arrosoir/Engrais.
    - `MachineUI.luau` : libellé explicite `+X $ & +1 ⚙️` sur `RecycleSeedBtn`.
    - `PlantAnimationController.luau` : rafraîchissement immédiat du cache `worldPos` après `MovePlant`.
    - `LeaderboardUI.luau` : correction des 8 warnings `selene` (`0` erreur et `0` warning sur l'ensemble de `selene src/`).
  - **Checks CLI & Playtests M0 :** `selene src/` (`0` err, `0` warn), `stylua --check src/` (`0`), `EconomySimulator.RunAll()` (`0` échec), Playtest Studio Desktop & Mobile `800×360` (`0` erreur Luau de gameplay), sauvegarde Studio `Jardin1212` **`version 179`**.
- **M1 — Pilote Complet PASS (`version 184` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Preuves Gate M1 :** [GATE_M1.md](file:///C:/Users/steve/.gemini/antigravity/scratch/teamwork/2ea48e0e-acaf-4083-a380-d19758574706/.agents/teamwork/orchestrator_1/GATE_M1.md) & manifeste [manifest_pilote.json](file:///c:/Users/steve/Desktop/Roblox/blender/assets/expansion_v1/pilote/manifest_pilote.json).
  - **Blender 5.3 & Open Cloud :** `MentheChill` (`6` organes `PlantParts`, portrait `rbxassetid://91202913576003`, SFX `rbxassetid://109909070520493`), `ZombieInfirmier` (armature `17` os, `5` sous-meshes + `Equip_MedicalPack`, portrait `rbxassetid://118268909353560`, SFX `rbxassetid://108172050370484`), `Paniquille` (herbe criarde, portrait `rbxassetid://87363435651887`, SFX `rbxassetid://103262218811001`).
  - **Shared / Serveur / Client Luau :**
    - `PlantAssembler.luau` : `SPECIES_PROFILES` extensibles + correctif cross-graft `Head`/`Hat` (`0.00` flottement sur `MentheChill × PistoSigma`, `PistoSigma × MentheChill`, `MentheChill × TournesolSkibidi` et lunettes MLG intactes).
    - `CombatEngine.luau` & `WeedFarmService.luau` : ralentissement `Gel` (`MentheChill`, respect `immuneSlow`), soin `ZombieInfirmier` (`ZHealCast` + `CombatVFXBatch` `"ZAB"` `<= 95` st), capture `Paniquille` (`HoldDuration = 0.28 s`, `+0.5 s` grâce combo).
    - `PlantAnimationController.luau`, `ZombieAnimationController.luau` & `VFXManager.luau` : Slerp 60 FPS, `ZHealCast`, respect strict Charte Juice Mode B Niveau 4 (`0` ShockRing sur tir normal, `0` Highlight, budgets `Élevé`/`Léger`).
- **M2 — Architecture Générique, Coup de Jus `4 s`, `8` Synergies & Lot 1 (`version 190` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Preuves Gate M2 :** `GATE_M2.md` & manifeste [manifest_lot1.json](file:///c:/Users/steve/Desktop/Roblox/blender/assets/expansion_v1/lot1/manifest_lot1.json).
  - **Shared / Serveur / Client & Studio :** `PlantAbilities.luau`, `ZombieAbilities.luau`, Coup de Jus `4 s` (`TriggerJuiceBoost` + `juiceGauge`), 8 synergies déterministes (`ORGAN_SYNERGIES` avec garde-fou `>= 2` espèces), + Lot 1 complet (`AloeDocteur`, `PimentTurbo`, `TrefleStonks`, `BambouSniper`, `ZombieCatapulte`, `ZombieParkour`, `PitiePousse`, `RonflHerbe`), sauvegardé `v190`.
- **M3 — Lots 2 & 3 — Roster Complet `21 / 25 / 10` (`version 200` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Preuves Gate M3 :** [GATE_M3.md](file:///C:/Users/steve/.gemini/antigravity/scratch/teamwork/2ea48e0e-acaf-4083-a380-d19758574706/.agents/teamwork/orchestrator_1/GATE_M3.md), [manifest_lot2.json](file:///c:/Users/steve/Desktop/Roblox/blender/assets/expansion_v1/lot2/manifest_lot2.json) & [manifest_lot3.json](file:///c:/Users/steve/Desktop/Roblox/blender/assets/expansion_v1/lot3/manifest_lot3.json).
  - **Shared / Serveur / Client & Studio :**
    - `GameConfig.luau`, `GeneticsSystem.luau`, `PlantAssembler.luau`, `AssetRegistry.luau`, `PlantAnimationClips.luau`, `ZombieAnimationClips.luau`, `VFXConfig.luau`, `AudioConfig.luau`, `UIThemeAssets.luau` : intégration complète des **29** nouveaux personnages (`21` plantes, `25` zombies, `10` herbes évoluées, `WEED_LEGACY_ALIASES`, `12` accessoires `Equip_*`, portraits `512×512` & SFX Open Cloud).
    - `PlantAbilities.luau`, `ZombieAbilities.luau`, `CombatEngine.luau`, `BossService.luau`, `QuestService.luau`, `WeedFarmService.luau`, `ProfileStore.luau`, `GeneticsService.luau`, `GardenServer.luau` : capacités complètes Lot 2–3 (`ZombieTitanChantier` Mini-Boss V8/V12/V16+, `ZombieRuche` cap `6` drones/parcelle, `ZombieGigogne` scission `< 35 %`), `CramponPousse ×2` et caps `PLAN_10` (`4,8 st`).
    - Client (`VFXManager`, `VisualFXController`, `PlantAnimationController`, `ZombieAnimationController`, `AudioManager`), parité `57/57` scripts Studio, `EconomySimulator.RunAll()` PASS (`0` échec), sauvegardé **`version 200`**.

- **M4 — UI Mobile-First `800×360`, Récolte Hors-Ligne Armée Réelle, `GameOverUI` Contre, Équilibrage E5 & Hooks Sans Paywall ✅ (`version 204` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Preuves Gate M4 :** `GATE_M4.md` & captures Avant/Après/Annotées dans [docs/previews/expansion_v1/m4_ui_balance/](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/m4_ui_balance/).
  - **Serveur & Shared (`src/shared/`, `src/server/`) :**
    - `ProfileStore.luau` : persistance `savedPlotArmy` (cap `45` entrées compactes `{ p, s, o, r, e, c, u }`), `UpdatePlotArmySnapshot`, `BuildOfflineArmySummary`, et structures génériques `0`-paywall (`cosmeticInventory`, `equippedCosmetics`, `comfortSettings`, `seasonPassProgress`, `giftFlags` — `0` Robux, `0` statistique combat).
    - `GameConfig.luau` : `ComputeOfflineHarvest` avec 5e argument optionnel `armyEntries` rétrocompatible 4-args (`armySummary = { totalPlants, hybridCount, bonusMult, headlineText }`), `OFFLINE_RARITY_BONUS.Brainrot = 0.40`, `COSMETIC_SLOTS`, `ZOMBIE_COUNTER_ADVICE` (tous les `25` zombies) + `GetZombieCounterAdvice`, quêtes & succès Coup de Jus / Synergies / Titan, palier Rebirth jusqu'à Vague 25.
    - `CombatEngine.luau` & `GardenServer.luau` : `BuildPlotArmySnapshot`, snapshots automatiques (`PlantSeed`, `UprootPlant`, `MovePlant`, `UpgradePlacedPlant`, fin de vague, `Rebirth`, `PlayerRemoving` & `BindToClose`), `defeatInfo.counterSpec` sur chaque défaite, progression quêtes `JuiceBoost` / `SynergyGraft`.
    - `QuestService.luau` : exposition `retention.offlineHarvest.armySummary` et succès `unlockedPlantsCount` / `juiceBoostsUsed` / `synergiesDeployed`.
  - **Client & Économie (`src/client/`, `src/shared/`) :**
    - `ShopUI.luau` : onglet `Permanent` `21/21` plantes, filtres (rôle/élément/rareté/catégorie), recherche live, tri Prix, verrouillage `DragonfruitOmega` Rebirth 1.
    - `CodexUI.luau` & `OrganViewportPreview.luau` : `21` plantes + `25` zombies + Herbier `10` herbes + `8` synergies, virtualisation scroll (`8` enfants actifs), Vue Explosée 3D intégrée (`DetailExplodeBtn`), pool multi-panneaux.
    - `MachineUI.luau` : aperçu `Synergies` Avant→Après + `SynergyBadgePill`, badge `-50 %` Bon ADN, `OpenWithCounter` ciblé depuis `GameOverUI`, blocage duplication `HybridizeSeeds` même espèce, confirmation 2 étapes recyclage.
    - `GameOverUI.luau` & `RetentionUI.luau` : carte `CounterCard` (« Contre conseillé ») + bouton `🧬 Greffer le contre au Labo`, carte `OfflineArmyCard` affichant l'armée réelle (`totalPlants`, `hybridCount`, `bonusMult`, `headlineText`).
    - `HudLayoutController.luau`, `WavePreviewUI.luau`, `UISkinHelper.luau`, `GardenClient.client.luau` : Hotbar horizontale `21` plantes + outils épinglés sans chevauchement `800×360`, `WavePreviewUI` Vague 8 Mini-Boss + `25` zombies dynamiques, bascule `USE_SKIN_ASSETS = true / false` vérifiée, `JuiceSwitcherUI` masqué par défaut hors dev.
    - `EconomySimulator.luau` : `AuditExpansionV1RosterAndSystems()` intégré à `RunAll()` (`21` plantes, `25` zombies `0` mutation, `10` herbes moy. `8,50 $`, `8` synergies `0` sur plante pure, Coup de Jus `4 s`, Récolte Hors-Ligne armée réelle, courbe V1–V20+ -> `0` échec).
- **M5 — Preuves Finales, Vidéo Chapitrée, Checklists 56, Gate 1 & Gate 2 PASS (`version 206` sauvegardée dans Roblox Studio `Jardin1212`, non publiée) :**
  - **Réparations Gate 2 vérifiées en Studio (`GATE_RESULT.md` PASS `v206`) :** routage audio `AudioManager.PlayPlantShoot` sur organe `Limbs` armé (`MAJOR-1`), garde `refPos` client dans `VFXManager` (`MAJOR-2`), impact au sol projectiles en cloche (`PlantAbilities.OnProjectileHit`), labels français `BuildNextWavePreview` (`isMiniBossWave`), responsive `800×360` `RetentionUI`/`QuestsUI`/`BossUI`/`StealSeedUI`/`selectHotbarSlot`, qualité `Leger` dans `WeatherVisuals` + `RefreshWeedPill`.
  - **Checks finaux (`v206`) :** `selene src/` (`0` erreur, `0` warning), `stylua --check src/` (`0` écart), `lune` `EconomySimulator.RunAll()` (`0` échec), parité disque ↔ Studio **`57/57`** (`0` diff, `0` erreur compilation), `Assets` Studio complets (`Plants=21`, `PlantParts=6×23`, `Zombies=25`, `Weeds=14`), stress 20 parcelles (`3.793 ms` avg / `5.074 ms` p95 / `7.176 ms` max), réseau visuel `UnreliableRemoteEvent` mesuré à `124.4 B/s` (`<< 2 048 B/s`), `0` erreur Luau gameplay en console.
  - **Livrables M5 produits :**
    - Vidéo chapitrée `04:41` (`1280×720`, `30 fps`, `8 430` frames, `86 704 076` octets) : [BrainrotGarden_Expansion_Recap_Final.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/BrainrotGarden_Expansion_Recap_Final.mp4)
    - Index exact des timecodes : [INDEX_TIMECODES.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/INDEX_TIMECODES.md)
    - Checklists complètes Charte Juice Niv. 4 (`56/56` + `4` alias) : [CHECKLISTS_CHARTE_JUICE_56.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/CHECKLISTS_CHARTE_JUICE_56.md)
    - Rapport final en 20 points : [RAPPORT_FINAL_EXPANSION_PRE_V1.md](file:///c:/Users/steve/Desktop/Roblox/docs/RAPPORT_FINAL_EXPANSION_PRE_V1.md)

### 🟡 En cours
- *Aucun chantier technique pré-V1.0 en cours* — la base pré-V1.0 (`21` plantes, `25` zombies + `6` mutations, `10` herbes évoluées + `4` alias, `8` synergies, Coup de Jus `4 s`, UI mobile `800×360`) est **100 % terminée et vérifiée à `version 206` (non publiée)**.

### ⏳ Restant (Avant V1.0A / V1.0B)
- **Playtests humains externes** (Jalon Bêta 1 & Jalon Bêta 2) pour valider le ressenti FTUE 60 s, les synergies et le Coup de Jus `4 s` en situation réelle avant de verrouiller définitivement la boucle.
- **3 micro-durcissements non bloquants signalés par Gate 2 Challenger** (optionnels avant V1.0A) : `Zombie_TitanChantierSlam.attenuationCurve = "Boss80"` (actuellement `"Plot80"` → repli `"Plot60"`), alignement nom flipbook `"ShockwaveRing"` → `"ShockRing"` dans `VFXConfig.luau`, et plafond `MAX_ANIM_BATCH_PER_PLOT` / garde `GameConfig.PLANTS[plantId]` sur `savedPlotArmy`.
- **Chantiers V1.0A / V1.0B (`PLAN_04` / `PLAN_06`) :** Manette (`41`), Entraide/Prêt (`42–43`), Noyau V1.0A (`44A`), Duel `3 min` V1.0B (`44B`), Monétisation `45` (100 % achats directs `PolicyService`), Publication V1.0 (`50`).

### ⏸️ Bloqué / En Attente Humaine (Prérequis Verrouillage Boucle)
- **🎯 Playtest 5 Inconnus (Jalon Bêta 1 — Phase 1 Boucle A) :** **En attente d'exécution humaine** suite à la validation technique `M0–M5` (`v206`) — test avec `5` joueurs externes sur la boucle de 60 s à V5 avant verrouillage définitif de la Boucle A ([PLAYTEST_5_INCONNUS_GUIDE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYTEST_5_INCONNUS_GUIDE.md)).
- **🎯 Playtest Humain Phase 2 (Jalon Bêta 2 — Boucle B Complète 21/25/10) :** **En attente d'exécution humaine** avant le passage à la Boucle C (`V1.0A` / Duel `3 min` `V1.0B`).
- **🚀 Publication Roblox (`Jardin1212`) :** **Bloquée par règle R5** — à déclencher manuellement par le créateur après validation humaine et préparation lancement (`PLAN_04`).
