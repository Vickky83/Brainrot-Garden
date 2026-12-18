# Sous-Plan 03 — Usine 3D Blender `/swarm` : Zombies Riggés, Mauvaises Herbes, Map & Hub (Étapes 35 à 40)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Statut :** ✅ **QUASI-TERMINÉ (`5.5 / 6` étapes ✅ + Campagne Rework 3D `30 / 30` terminée en `v140` — Seul le bonus `Étape 39B` Biome *Frutiger Aero* reste à faire !)**  
> **Rapport détaillé des 30 modèles, IDs Open Cloud, captures Avant/Après & GIFs :** [REWORK_3D_MASTER_REPORT.md](file:///c:/Users/steve/Desktop/Roblox/docs/REWORK_3D_MASTER_REPORT.md)
> **Méthode `/swarm` Blender 5.3 :** Parallélisation *à l'intérieur* de chaque étape (ex. 1 worker par zombie à l'Étape 35) selon le pipeline validé sur les 6 plantes v4 (style **Mix Anguleux / Lisse + Satin-Vinyle « Fusion A : Vinyl Chaos Pop »**, scripts modulaires Python, bake Cycles PBR `512×512`, `qa_check(profile="roblox")`, échelle `1 / 0.28` = `3.5714x`, socle `minY = 0`, suppression `PackageLink`, réparation `SurfaceAppearance` si besoin).

---

## 📊 Vue d'ensemble du Sous-Plan 03

| Étape | Chantier Blender 5.3 `/swarm` | Orientation / Budget | Livrable clé | Statut |
| :--- | :--- | :--- | :--- | :--- |
| **Étape 35** | Zombies Basique, Cône & Sprinter riggés (*Fusion A — Vinyl Chaos Pop*) | Face **`-X`**, Armature `17` os + PBR `512×512` | `ReplicatedStorage.Assets.Zombies` (`v78` → rework `v98–v102`) + 5 sous-meshes V1.1 | ✅ **FAIT** (`v102`) |
| **Étape 36** | Méga-Zombie Boss (*Roi Couronné Fusion A*), 7 Variantes & 6 Accessoires 3D Mutants | Face **`-X`**, Armature `17` os + PBR `512×512` | 10/10 Zombies (`v104–v116`) + 6 accessoires 3D `MutationAccessories` (`v140`, `0` spam `Highlight`) | ✅ **FAIT** (`v140`) |
| **Étape 37** | Animations Marche, Saut, Morsure, Impact, Mort & BossStomp des Zombies | Keyframes Blender → `ZombieAnimationClips.luau` | Slerp 60 FPS (`ZombieAnimationController.luau`) : `ZWalk`, `ZBite`, `ZJump`, `ZHit`, `ZDeath`, `ZBossStomp` | ✅ **FAIT** (`v116`) |
| **Étape 38** | Les 4 Mauvaises Herbes Hurlantes PBR (`1` draw call chacune) | PBR `512×512` + `gap = 0.0000` | `HerbeHurlante`, `RonceBrainrot`, `MandragoreDoree`, `TruffeSkibidi` (`16/16` live) | ✅ **FAIT** (`v125`) |
| **Étape 39** | Kit Parcelles Classique (`64` parts/parcelle ✅) + Biome *Frutiger Aero* (`⏳`) | **`64` parts / parcelle** (`< 120` ✅) | `PlotHouse`, `PorchMachine`, `PlotFenceStrip`, `PlotGraveyard` ✅ (`v135–v137`) • Biome *Frutiger Aero* `⏳` | 🟡 **39A ✅ / 39B ⏳** |
| **Étape 40** | Hub Central Brainrot — 5 Bâtiments Blender 3D + 6 Props 3D Gameplay | Alignement `0.000°`, `1` draw call | `GeneticsMachine` (`SpinDNA`), `SeedShop`, `StealArena`, `HubLeaderboard`, `WeedZone` + 6 Props (`v126–v138`) | ✅ **FAIT** (`v138`) |

---

## Étape 35 — `/swarm` Blender A1 : Zombies Basique, Cône & Sprinter Riggés avec Os (Armature) — ✅ FAIT (`v78`)
- **Direction Artistique Verrouillée :** **Fusion A « Vinyl Chaos Pop »** ([fusion_A_vinyl_chaos_pop.png](file:///c:/Users/steve/Desktop/Roblox/docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png)) sélectionnée après génération de 10 propositions + 3 fusions avancées (`/swarm`).
- **Checklists & Preuves vérifiées :**
  - [x] **Sculpt, Armature `17` os (`Root` `0` poids + `16` deform bones) & Bake Cycles PBR `512×512` (`10/10` gates `qa_check(profile="roblox")` PASS sur les 3 modèles, `0` z-fighting, `0` face UV nulle, `0` sommet sans poids, `<= 4` influences) :**
    - **`ZombieBasique`** (`84745926972971`) — `9 284` tris • `4.333` studs • Lunettes pixel MLG, blazer marron ouvert, chemise blanche + cravate rouge, baskets cyan/blanches.
    - **`ZombieCone`** (`103657568151696`) — `9 564` tris • `5.529` studs • Cône orange rayures néon cyan/magenta, œil plissé, perfecto cuir noir zip chrome, bottes noires.
    - **`ZombieSprinter`** (`129529076236341`) — `10 036` tris • `4.580` studs • Cheveux en pics, survêtement rouge/chevrons blancs, ressorts chrome aux chevilles, semelles néon cyan.
  - [x] **Hook 3D V1.1 Bio-Lab :** 5 sous-meshes séparables propres (`Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs`) conservés dans les `.blend` et en Studio.
  - [x] **Calibration Studio, Patchs Luau (`selene` = `0/0`) & Playtest Live :** `3.5714x`, face **`-X`**, `minY = 0.000`, `PackageLink` supprimés, `SurfaceAppearance` réparés (bug `EmissiveMaskContent` / `429`), `AnimationController` + `Animator` prêts pour l'Étape 37 ; `WorldBuilder.luau` préserve désormais les zombies Blender au démarrage et `AssetRegistry.NormalizeModel` gère `IsArmatureRigged` ; playtest Vague 1 (`5` zombies simultanés sur `Plot_1`, `minY = 1.000`, `0` erreur Lua) + captures + vidéo MP4 archivées dans [docs/previews/step35_zombies_3d/](file:///c:/Users/steve/Desktop/Roblox/docs/previews/step35_zombies_3d/) ; registre IDs : [roblox_asset_ids_zombies_step35.json](file:///c:/Users/steve/Desktop/Roblox/blender/assets/zombies_v1/export/roblox_asset_ids_zombies_step35.json) ; `Jardin1212` sauvegardé **`version 78`**.

## Étape 36 — `/swarm` Blender A2 : Méga-Zombie Boss (*Roi Couronné Fusion A*), 7 Variantes & 6 Accessoires 3D Mutants — ✅ FAIT (`v104–v116`, `v140`)
- [x] **10/10 Zombies & Boss Fusion A 17 os** calibrés, allégés (`4 232–6 224` tris) et validés live : `ZombieBasique` (`96989046807990`), `ZombieCone` (`126681390574993`), `ZombieSprinter` (`92295981937497`), `ZombieBoss` (`80725282962386`), `ZombieConeTriple` (`139232262042565`), `ZombieBouclier` (`86169949860177` + `FrontShield` cassable), `ZombieVRGlitch` (`77134619120684`), `ZombieInvoqueur` (`128213910484407`), `ZombieTresor` (`110155757364164`), `ZombieMini` (`74016613606407`).
- [x] **6 Accessoires 3D de Mutations (`ReplicatedStorage.Assets.MutationAccessories`)** soudés par `WeldConstraint` dans `AssetRegistry.ApplyZombieMutationVisuals` (`0` spam `Highlight` / `0` sphère Neon) : `Carapace` (`91802895531609`), `SurchargeBrainrot` (`119548650625797`), `Regenerant` (`72053489195358`), `Ignifuge` (`115326178787388`), `Antigivre` (`95353878058974`), `Sauteur` (`109703322036461`).
- [x] **Hook 3D V1.1 Bio-Lab :** 5 sous-meshes séparables propres conservés sur les 10 zombies & Boss.

## Étape 37 — Animations de Marche, Saut, Morsure, Impact, Mort & BossStomp des Zombies — ✅ FAIT (`v116`)
- [x] Clips Blender exportés dans `src/shared/ZombieAnimationClips.luau` et joués en Slerp 60 FPS sur les `16` os déformables par `src/client/modules/ZombieAnimationController.luau` (`ZWalk`, `ZBite`, `ZJump`, `ZHit`, `ZDeath`, `ZBossStomp` déclenché sur l'onde de choc du Boss, culling `> 95` st).

## Étape 38 — `/swarm` Blender A3 : Les 4 Mauvaises Herbes Hurlantes PBR — ✅ FAIT (`v119–v125`)
- [x] 4 modèles PBR `512×512` (`1` draw call chacun, `10/10` QA PASS) dans `ReplicatedStorage.Assets.Weeds` : `HerbeHurlante` (`119543689906014`), `RonceBrainrot` (`97539198308311`), `MandragoreDoree` (`128435385306868`), `TruffeSkibidi` (`90609608474428`).
- [x] Fix ancrage sol dans `WeedFarmService.luau` (`gap = 0.0000` sur `16/16` herbes live en `WeedZone`).

## Étape 39 — `/swarm` Blender B : Map Parcelles (`64` parts ✅) & Biome *Frutiger Aero* (`⏳`)
- [x] **39A — Kit architectural modulaire Classique (`v135–v137`) :** `PlotHouse` (`122849467293304`), `PorchMachine` (`139159279289929`), `PlotFenceStrip` (`136872843357675`, 2 clones = `62 → 2` MeshParts), `PlotGraveyard` (`95903258395127`, `28 → 1` MeshPart). Budget parcelle abaissé de `170` à **`64` parts statiques/parcelle (-62.4 %)** !
- [ ] **39B — Biome *Frutiger Aero* (à faire après Bêta Jouable) :** variante serre verre/eau, tuiles aqua + sélecteur de Biome devant la maison.

## Étape 40 — `/swarm` Blender C : Hub Central Brainrot & 6 Props 3D Gameplay — ✅ FAIT (`v126–v138`)
- [x] **5 Bâtiments Hub Blender (`ReplicatedStorage.Assets.Structures`) :** `GeneticsMachine` (`85108146897290`, hélice `SpinDNA` 60 FPS), `SeedShop` (`122330088444795`), `StealArena` (`75715535933227`), `HubLeaderboard` (`118844779123086` + fix orientation `SurfaceGui` face `+Z`), `WeedZone` (`84329874608922`, arche pergola Sud + brouette/tonneau).
- [x] **Bonus — 6 Props 3D Gameplay (`ReplicatedStorage.Assets.Props`, `v138`) :** `SunOrbTemplate` (`124976896378133`), `Projectile_Pea` (`117112147448954`), `Projectile_DeagleBullet` (`72059107049923`), `Projectile_AcidGlob` (`139206035530774`), `Projectile_Dynamite` (`72287858056167`), `StealArenaCapsule` (`99848169644276`) câblés dans `CombatEngine.luau` & `StealSeedService.luau`.
