# Plan d'Intégration Futur (NON Appliqué — Étape par Étape & Fichier par Fichier)

> **Statut :** Plan préparatoire prêt à exécuter après validation de Victoria. **Aucune modification n'a encore été appliquée au jeu (`src/`, `assets/`, `blender/`, `Jardin1212`).**  
> **Source des paramètres :** [VFX_PARAMETRES_COMPLETS.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_PARAMETRES_COMPLETS.json) & [VFX_TABLE_LUAU_PRETE.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_TABLE_LUAU_PRETE.luau).

---

## Étape 1 — Upload des 34 Textures Finales vers Roblox Open Cloud (`rbxassetid://`)

1. **Dossier source :** `docs/preparation_vfx_beau/textures/finales/` (`13` flipbooks `4×4`, `5` trails/beams, `12` sprites unitaires + variantes `#FFFFFF`, `4` icônes badges).
2. **Optionnel post-quota :** si désiré après reset quota Nano Banana 3, re-roller `SP_FrutigerAero_2x2_v2` (prompt `#000000` archivé dans [NANO_BANANA_3_PROMPTS.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/prompts/NANO_BANANA_3_PROMPTS.json)) — non bloquant car la récupération Straight RGBA actuelle affiche déjà `magenta_halo_pixels == 0` sur les 34 PNG finaux.
3. **Upload & Vérification :** uploader chaque PNG via Open Cloud `Assets API` (créateur `1707725392`) en conservant la correspondance exacte `texture_id -> rbxassetid://...`.
4. **Rappel `FB_JuiceOverdrive_4x4.png` :** grille `4×4` `1024×1024` avec `15` frames actives (`0..14`) et `empty_frames = [15]` en fin de `OneShot` (comportement attendu et propre).

---

## Étape 2 — Mise à Jour des Modules Partagés (`src/shared/`)

### 2.1 `src/shared/VFXAssets.luau`
- **Flipbooks (`VFXAssets.Flipbooks`) :**
  - Remplacer `MuzzlePop` → `FB_MuzzleStar_4x4`, `CartoonImpact` → `FB_PeaPop_4x4`, `CartoonFireBlast` → `FB_CartoonFireBlast_4x4`, `IceShatter` → `FB_IceCristalShatter_4x4`, `AcidSplash` → `FB_AcidToxicBubble_4x4`, `GlitchPixel` → `FB_MagnetGlitchArc_4x4`, `ShockRing` → `FB_ShockRingCartoon_4x4`.
  - Ajouter `HealLeafCross` (`FB_HealLeafCross_4x4`), `PopcornBurst` (`FB_PopcornBurst_4x4`), `SonicPulseRing` (`FB_SonicPulseRing_4x4`), `JuiceOverdrive` (`FB_JuiceOverdrive_4x4`), `FrutigerBubbles` (`FB_FrutigerBubbles_4x4`) et `FrutigerBubblesWhite` (`FB_FrutigerBubbles_White_4x4` — **obligatoire pour tout émetteur tintable**).
- **Traînées (`VFXAssets.Trails`) :**
  - Mettre à jour `CleanStreak` (`TR_CleanStreak`).
  - Ajouter **`BeamTexture`** (`TR_BeamTexture` — corrige l'existant `nil`), **`AcidTrail`** (`TR_AcidTrail`), **`GelTrail`** (`TR_GelTrail`), **`SonicRibbon`** (`TR_SonicRibbon`).
- **Sprites (`VFXAssets.Sprites` — nouvelle table) :**
  - `ShardDiamond`, `ShockStarburst`, `ChompBiteArc`, `HealingLeaf`, `FrutigerBubblePrism`, `FrutigerBubbleWhite`, `WaterDropletClean`, `WaterDropletWhite`, `PrismaticGlint`, `PrismaticGlintWhite`, `CrystalFacetPrism`, `CrystalFacetWhite`.
- **Icônes (`VFXAssets.Icons` — nouvelle table) :**
  - `CritStarBadge`, `ShieldBreak`, `ScreamBurst`, `CashSpark`.
- **Préchargement (`GetAllAssetIds()`) :** inclure `VFXAssets.Sprites` et `VFXAssets.Icons` pour que `ContentProvider:PreloadAsync` précharge les badges sans cadre vide au premier Crit/Cri.

### 2.2 `src/shared/VFXConfig.luau`
- Importer/intégrer les tables de [VFX_TABLE_LUAU_PRETE.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_TABLE_LUAU_PRETE.luau) :
  - Unifier **`SPECIES_VFX_PROFILES`** (résout les `8+` divergences historiques avec `VFXManager.SPECIES_VFX_STYLES`, notamment `BambouSniper`, `OignonPleureur`, `DioneeCroqueuse`, `MaisPopcorn`, `AnanasBass`, `LotusCristal`, `DragonfruitOmega`, `PimentTurbo`).
  - Synchroniser `WEED_VFX` (`10/10` herbes avec `burstTextureKey` et `trailTextureKey` dédiés, suppression des `8` fallbacks `SparkleBubble`).
  - Exposer `CATEGORY_MATERIAL_PROFILES` confirmant `Roughness = 0.72..0.92` et **`Metalness = 0`** (vérifier également dans Studio les propriétés des 4 assets `MaterialVariant` dans `MaterialService`, surtout `BG_Cyberpunk` sur `Enum.Material.Metal` et `BG_FrutigerAero` sur `Enum.Material.Plastic`).

### 2.3 `src/shared/JuiceConfig.luau`
- Vérifier que `DEFAULT_MODE = "B"` reste verrouillé et aligner `GetEffectiveProfile("B", "Leger")` : `particleCountMult = 0.48`, `particleSizeMult = 0.90` (`0.945`), `bossShakeMult = 0`, `allowBigExplosionShake = false`, `bossVignettePeakAlpha <= 0.14` (`Transparency >= 0.86`), `maxConcurrentVFX = 120 / 60`, `maxFloatingBillboards = 28 / 14`, `hudBadgePulseScale <= 1.26`.

### 2.4 `src/shared/AudioConfig.luau`
- Conserver `Plant_Fertilize` comme son actif immédiat de `F09` (`Coup de Jus`).
- **`[RECOMMANDATION FUTURE NON APPLIQUÉE]` :** Lors de l'intégration Audio/VFX, créer et enregistrer **`Juice_Activate`** dans `AudioConfig.Sounds` (bus `3D`, `Plot60`, priorité `3`, `fallbackKey = "Plant_Fertilize"`) pour offrir une signature sonore unique à l'activation du survoltage `4.0 s`.
- Vérifier `Weather_SolarOverdrive` déjà prêt dans `AudioConfig.FutureEvents` (`fallbackKey = "Weather_Alert"`).

---

## Étape 3 — Mise à Jour des Modules Clients (`src/client/modules/`)

### 3.1 `src/client/modules/VFXManager.luau`
1. **Suppression de la dérive :** supprimer `SPECIES_VFX_STYLES` local (l.153–226) et router 100 % sur `VFXConfig.SPECIES_VFX_PROFILES` / `ResolveImpactStyle`.
2. **Plafond strict sans `+8` :** dans `tryAcquireBudget`, plafonner strictement à `120` (`Eleve`) / `60` (`Leger`).
3. **`F01` Tir normal :** câbler `FB_MuzzleStar_4x4`, `SP_ShardDiamond` (`VelocityParallel`, cône `22°`), `TR_CleanStreak`, `SP_ShockStarburst` et `FB_PeaPop_4x4` sur `PlayMuzzleFlash` (l.1995) et `PlayImpact` (l.869) — conserver **`0 ShockRing`** sur `"H"`.
4. **`F02` (14 sous-cas) :**
   - Câbler `TR_BeamTexture` sur `InfirmierHealBeam` (l.2508), `AloeHealBeam` (l.2733), `BambouSniperLine` (l.2813), `OrchideeMagnetArc` (l.2931, double sinusoïde `±1.4`, `TextureSpeed = -4.0`) et `SynergyPrismBeam` (l.3510).
   - Isoler strictement **`Toxique`** (`FB_AcidToxicBubble_4x4` + `TR_AcidTrail` + anneau anti-soin, `Transparency >= 0.45`) de **`BioToxique`** (`FB_HealLeafCross_4x4` soin uniquement).
   - Séparer **`OignonPleureur`** (`#E4AEF5` + `5` larmes `SP_WaterDroplet_Clean`) d'`AnanasBass` (triple arc `TR_SonicRibbon`).
   - Implémenter `LotusCristal` (anneau hexagonal `7.5 st` + `3` `SP_PrismaticGlint` lévitants + `+20%`), `PimentTurbo` (`4` anneaux cardinaux `N/S/E/O` + `+25%`), `MaisPopcorn` (rythme 4 tirs `1.25×` + `3` étoiles stun) et **`DioneeCroqueuse`** (**`SP_ChompBiteArc` `emitCount = 1` strict horizontal `+X`** avec squash fermeture `0.14 s`).
5. **`F03` & `F04` Impacts / Morts :**
   - Appliquer `SP_ShardDiamond` sur `ImpactSparks` (l.869), `ShieldSparks` (l.2039), `ChefClangSparks` (l.3143) ; `SP_CrystalFacet_White` (`8/4`) sur bris `"S"` ; `SP_PrismaticGlint` sur `ZombieMiroir` (l.3327) ; volutes `>= 0.56` sur `ZombieFumee` (l.3355). Conserver `0 Highlight` et flash `SurfaceAppearance.Color` `0.075 s` (`Destroying` protégé).
   - Mettre à jour `playZombieDeathFX` (l.2109–2228), `BarilToxSplash` (l.3154) et `GigognePop` (l.3358) : `FB_ShockRingCartoon_4x4`, `IC_CashSpark` + `SP_PrismaticGlint` sur `ZombieTresor`, `FB_PopcornBurst_4x4` + vecteurs G/D sur `Gigogne`.
6. **`F05` Boss & Titan :**
   - Enrichir `playBossArrival3D` (l.1208) avec `BossArrivalBeam` (`TR_BeamTexture`, `0.42 s`), `playBossShockwaveAndStun` avec `BossShockBeam`, `playLot23ZombieAbilityVFX` (`SlamDrill` gravats `SP_ShardDiamond`) et écouter `ZAnticipate` pour afficher `TitanWarningZone` (`2` cases, `Transparency 0.68..0.82`, nettoyage `Trove` si mort pendant `1.0 s`).
7. **`F06` Herbes Criardes :**
   - Ajouter `WeedHoldProgressRing` + palier `50 %` (`0.375 s`) sur `CramponPousse` dans `PromptButtonHoldBegan`, avec restauration garantie `0.0000 st` sur `stopActiveWeedHold(true)` + `AncestryChanged`.
   - Dans `playWeedScreamFX`, ajouter la traînée de vrille (`Eleve` uniquement), le flip couronne `360°` de `Crown_Royal` à `u = 0.45` pour `TruffeRoi`, et le burst par espèce.
8. **`F07` Orbes & LootCapsule :**
   - Dans `launchOrbFlightToPlayer` (l.1320–1390), ajouter mini-anneau décollage (`Eleve`), double anneau gyroscopique cyan + `TR_BeamTexture` sur `⚙️` (`Organ`), et `TR_CleanStreak` or sur `BrainCash`.
   - Dans `playWorldEvent("LootCapsule")` (l.4600–4666), calibrer `LootCapsuleBeam` à **`Width0 = 1.90 -> Width1 = 0.65`, `H = 22 st`, `Transparency 0.28 -> 0.85 -> 1.0`** avec `TR_BeamTexture` et `SP_PrismaticGlint`.
9. **`F09` Coup de Jus (`4.0 s`) :**
   - Dans `playJuiceBoostAuraFX` (l.3422–3476), implémenter les 4 phases B_v2 (`FB_ShockRingCartoon_4x4`, `2` anneaux orbitaux `VFXMesh_ShockRing` `±18°` [`1` en `Léger`] **liés via `Trove` à `plantModel.Destroying`**, `FB_JuiceOverdrive_4x4` lissé `<= 45/s` `Eleve` / `<= 22/s` `Leger`, contraction `0.25 s` à `3.75 s` + micro-flash `0.14 s` à `4.00 s`, **`0 Highlight`** strict).
   - Dans `attachProjectileTrail` (l.887), si `IsJuiceBoosted == true`, basculer sur `TR_SonicRibbon` (`WidthScale 1.25 -> 0`).
10. **`F10` LabFusion & Catégories :**
    - Dans `playLabFusionFX` (l.3861), remplacer `SparkleBubble` par `SP_PrismaticGlint`, `TR_BeamTexture` (`Eleve` seul) et `FB_JuiceOverdrive_4x4` (recette secrète).

### 3.2 `src/client/modules/VisualFXController.luau`
1. **Popups PNG sans emoji :** dans `createPopBillboard` / `SpawnDamageNumber` (l.890–903, l.1308), remplacer `"💥"` / `"🛡️"` / `"🪙"` par `ImageLabel` (`IC_CritStarBadge`, `IC_ShieldBreak`, `IC_CashSpark`, `IC_ScreamBurst`) et **plafonner `UIScale` des popups monde prioritaires à `<= 1.25×`** (correctif V2 `(a)`).
2. **Fusion `WeedScream` (`F06`) :** sous `handleVisualFX("WeedScream")` (l.1233–1280), regrouper en **`<= 2` billboards par arrachage** (`IC_ScreamBurst` + pill gains/combo).
3. **`playOrbHudBurst` (`F07`) :** remplacer les losanges `Frame` bruts (l.215–303) par `IC_CashSpark` (`20×20 px`) + `3` `SP_PrismaticGlint`, tout en gardant `isOwner == true` strict, `UIScale` en cache et anti-double-pulse `0.24 s` **`<= 1.26×`** dans `HudLayoutController.luau` (l.2344–2407).

### 3.3 `src/client/modules/OrganViewportPreview.luau` (`F08`)
- Vérifier **`0 ParticleEmitter`** dans `PreviewWorld` / `ViewportFrame`.
- Dans `spawnSocketRing3D` (l.792) et `spawnDnaRingFlash` (l.946), privilégier `VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ShockRing)` (`VFXMesh_ShockRing` évidé).
- Dans `spawn3DBurstShards` (l.823), utiliser `VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ImpactBurst)` (`12` éclats en `Eleve`, `6` en `Leger`).
- Dans `setBridgesVisible(true)` (l.1425, l.1554), ajouter le pulse de soudure ADN double-ton `#27D7FF -> #FFD856 -> tige` (`0.26 s`) via `sequenceTrove`.

### 3.4 `src/client/modules/WeatherVisuals.luau` (`F10`)
- Remplacer `particleEmitter.Texture = ""` (l.509) par la table complète des `10` météos (`WEATHER_SPECS`).
- Ajouter l'ancre haute de bulles Frutiger Aero glossy translucides dans la bande visible **`Y = 6..18`** (`Y = +12.5`, jamais `+20`), en utilisant `FB_FrutigerBubbles_White_4x4` pour toute bulle tintable.
- Appliquer **`overlapScale = 0.65` (`Eleve`) / `0.55` (`Leger`)** avant le clamp combiné strict **`<= 34/s` (`Eleve`) / `<= 15/s` (`Leger`)**, couper `catEm.Enabled = false` en `Léger`, et verrouiller `ExposureCompensation <= +0.18` (`0` en `Léger`) sur `OrageCyberpunk`.

---

## Étape 4 — Vérifications & Ajustements Serveur (`src/server/`)

1. **`src/server/ZombieAbilities.luau` :**
   - S'assurer que `ZAnticipate` (l.467–473) émet bien l'événement réseau pour le télégraphe sol `TitanWarningZone` (`1.0 s`), et ne pas émettre de second `"X"` redondant lors de la mort `ZombieBarilTox` (l.1005–1016) une fois `BarilToxSplash` unifié côté client.
2. **`src/server/PlantAbilities.luau` & `src/server/CombatEngine.luau` :**
   - Conserver strictement le budget réseau `CombatVFXBatch` (`UnreliableRemoteEvent`, `ANIM_PROXIMITY_STUDS = 95`, `ANIM_BATCH_WINDOW = 0.06 s`, `< 2 Ko/s` sur 20 parcelles) et le déclenchement `"JB"` (`4.0 s`) sans modifier aucune statistique de gameplay.
3. **`src/server/WeedFarmService.luau` & `src/server/WeatherEventService.luau` :**
   - Vérifier la cohérence des attributs `HoldDuration` (`GameConfig.WEED_TYPES`, notamment `CramponPousse = 0.75 s`, `TruffeRoi = 0.85 s`) et `LocalWeatherId` / `GlobalWeatherId` (`6` locales + `4` globales) — aucune refonte serveur requise.

---

## Étape 5 — Checklist de Validation Studio (`Jardin1212` `800×360` & Stress 20 Joueurs)

- [ ] `selene` (`0` erreur) et `stylua --check` (`0` diff) sur tout `src/`.
- [ ] Playtest Studio `Jardin1212` (`800×360` émulé) en **`Eleve`** et **`Leger`** : `0` carré blanc (`Texture == ""`), `0` erreur Lua dans `Output`, `0 ParticleEmitter` dans le `ViewportFrame` du Labo.
- [ ] Vérifier visuellement via `screen_capture` :
  - `F01` : `0 ShockRing` sur `"H"`, aiguilles `SP_ShardDiamond` nettes ;
  - `F02` : `14/14` sous-cas lisibles (`Dionee` `1` mâchoire horizontale, `Toxique` sans brouillard, `Lotus` hexagone `+20%`, `Piment` `4` anneaux `N/S/E/O`) ;
  - `F03`/`F04` : `0 Highlight`, popups `<= 1.25×` sans emoji, `BarilTox` sans double explosion ;
  - `F05` : télégraphe Titan `2` cases bien visible, vignette `>= 0.76/0.86`, `0` shake en `Leger` ;
  - `F06` : `<= 2` billboards/herbe, palier `50 %` `CramponPousse`, flip couronne `45 %` `TruffeRoi`, annulation `0.0000 st` ;
  - `F07` : `LootCapsule` fin sans cacher les zombies, pulse HUD `<= 1.26×` uniquement pour `isOwner == true` ;
  - `F09` : `2` anneaux orbitaux `±18°`, `TR_SonicRibbon` projectiles, fin propre `4.22 s`, `0` anneau orphelin si plante déracinée (`Destroying`) ;
  - `F10` : bulles Frutiger Aero translucides `Y=6..18`, sol mat-velouté (`Metalness = 0`, `Roughness 0.72..0.92`), clamp `<= 34/15`.
- [ ] **Stress test 20 parcelles (`stress20`) :** `>= 59 FPS` client, `< 2 Ko/s` sur `CombatVFXBatch`, `ActiveVFX == 0` `< 5 s` après fin de vague.
- [ ] **Sauvegarde finale :** `save_place` sur `Jardin1212` uniquement après validation complète.
