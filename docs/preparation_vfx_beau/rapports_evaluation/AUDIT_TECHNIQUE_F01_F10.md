# Audit Technique — Mobile `800×360`, Budgets, Réseau & Intégration (`F01`–`F10`)

> **Auditeur :** Agent Technique (Mobile `800×360` / `ScreenGui 705×280`, Budgets, Réseau & Intégration)  
> **Mode d'intégrité :** Lecture seule stricte sur `src/`, `copies_travail/`, `familles/`, `prototypes/` et `textures/` — rapport écrit exclusivement dans `docs/preparation_vfx_beau/rapports_evaluation/`.  
> **Cible de référence :** [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (Niveau 4 — Profil `"B"`) et [SPEC.md](file:///C:/Users/steve/.gemini/antigravity/scratch/teamwork/5b9327c1-ccef-46ee-b155-00177b11abc4/.agents/teamwork/orchestrator_1/SPEC.md).

---

## 1. Synthèse des Verdicts & Vérifications CLI

### 1.1 Outils CLI & Intégrité des Livrables
| Vérification | Cible | Résultat empirique | Verdict |
| :--- | :--- | :--- | :---: |
| **`selene`** | `docs/preparation_vfx_beau/prototypes` | `0 errors`, `0 warnings`, `0 parse errors` (`exit 0`) | ✅ **PASS** |
| **`stylua --check`** | `docs/preparation_vfx_beau/prototypes` | `0` diff de formatage (`exit 0`) | ✅ **PASS** |
| **Parsing JSON + Chemins Textures** | `familles/F01_*.json` .. `F10_*.json` | `10/10` JSON valides ; `92/92` références `path` / `white_variant` existent sur disque et dans `TEXTURES_MANIFEST.json` | ✅ **PASS** |
| **Manifeste Textures (`34` PNG)** | `textures/TEXTURES_MANIFEST.json` | `34/34` fichiers présents sur disque ; notes mineures : `FB_JuiceOverdrive_4x4` (`empty_frames: [15]`), `FB_FrutigerBubbles_4x4` (`magenta_halo_pixels: 57`, variante `_White = 0`), `SP_PrismaticGlint` (`magenta_halo_pixels: 1`) | 🟡 **CONDITIONAL** |
| **Clés Audio `familles/*.json`** | `copies_travail/src/shared/AudioConfig.luau` | `56/56` clés audio uniques citées existent dans `AudioConfig.Sounds` (`113` clés définies) ; `Juice_Activate` et `Weather_SolarOverdrive` bien isolées en recommandation future | ✅ **PASS** |
| **Prototypes `prototypes/*.luau`** | `F01_05_*` & `F06_10_*` | Conformes `--!strict` / `Trove`, mais plusieurs divergences chemins textures / audio / plafond `+8` détectées (voir §3) | 🟡 **CONDITIONAL** |

### 1.2 Tableau Récapitulatif des Verdicts par Famille (`F01`–`F10`)

| Famille | Spécification (`familles/`) | Prototype (`prototypes/`) | Verdict Technique Global | Motif principal |
| :--- | :---: | :---: | :---: | :--- |
| **`F01` — Tir normal** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B conformes (`0 ShockRing` sur `"H"`, `0` shake) ; `emitBurst` du proto n'assigne pas `.Texture`. |
| **`F02` — Tir spécial (14 sous-cas)** | 🟡 `CONDITIONAL` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec B (`B_v2` Toxique/Rafflesia) `PASS` 14/14 ; `F02` JSON omet `texture_meta` sur 13/14 cas de `candidate_a` ; proto L163 `+8` sur `maxConcurrentVFX` (`128`/`68`). |
| **`F03` — Zombie touché** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B conformes (`0 Highlight`, flash `0.075 s` sans lerp `(1,1,1)`) ; proto L163 `+8` sur `Crit`/`S` brisé. |
| **`F04` — Zombie mort** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B conformes (`shrink-pop 0.18 s`, `0 Highlight`) ; proto L163 `+8` sur `isPriority=true`. |
| **`F05` — Boss & Mini-Boss** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B conformes (shake `0` en `Léger`, vignette `>=0.76/0.86`) ; proto L163 `+8` sur `isPriority=true`. |
| **`F06` — Herbe criarde (10 herbes)** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B conformes (`0.0000 st` strict, `2` billboards en B) ; `F06_10_WorldVFXProto` a `10` clés audio fictives, `2` chemins textures invalides, `HoldDuration` divergents et pas de culling `90 st`. |
| **`F07` — Récompenses** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec A/B_v2 conformes (`<= 1.26×` HUD, `isOwner==true`, `<= 5 Highlight`) ; proto a `2` chemins textures inexistants (`TR_EnergyRibbon`, `FB_CoinBurst_4x4`). |
| **`F08` — Labo 3D** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | **`0 ParticleEmitter` dans `ViewportFrame`** vérifié ; proto L114 référence `FB_ShockRing_4x4.png` inexistant pour `LabFusion` monde. |
| **`F09` — Coup de Jus `4.0 s`** | ✅ `PASS` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | Spec `0 Highlight` + `Plant_Fertilize` + `[RECOMMANDATION FUTURE NON APPLIQUÉE]` `Juice_Activate` ; proto omet les 2 anneaux orbitaux `±18°`, utilise `FB_ShockRing_4x4.png` inexistant, et `FB_JuiceOverdrive_4x4` a `empty_frames=[15]`. |
| **`F10` — Météo & Frutiger Aero** | 🟡 `CONDITIONAL` | 🟡 `CONDITIONAL` | 🟡 **`CONDITIONAL`** | `0` texture vide `""` sur 10 météos ; `F10_.md` & proto citent `SP_PeaCore_White` inexistant ; proto garde `catEm` actif en `Léger` (`allowAmbientCategoryParticles=false` violé). |

---

## 2. Vérification des Contraintes Mobiles `800×360`, Moteur & Réseau

### 2.1 Budgets Mobiles `800×360` (`ScreenGui 705×280`)
1. **`MAX_CONCURRENT_VFX <= 120` (`Élevé`) / `<= 60` (`Léger`) :**
   - Tous les fichiers `familles/F01_*.json`..`F10_*.json` respectent strictement `120 / 60`.
   - **Écart prototype reproductible (`F01_05_CombatVFXProto.luau` L162–166) :** `tryAcquireVFXSlot(true)` écrit `if not isPriority or #activeAnchors >= (budget.maxConcurrentVFX + 8)`, ce qui autorise **`128` ancres en `Élevé` et `68` en `Léger`** (alors que `VFXManager.luau` L378–381 bloque strictement à `120 / 60` et ne donne du mou que sur le *rate-limiter* `maxEffectsPerSec + 18`).
   - **Écart prototype (`F06_10_WorldVFXProto.luau` & `F06_10_LabAndWeatherProto.luau`) :** aucun compteur global `activeAnchors` ni garde `CULL_DISTANCE_STUDS = 90` dans les prototypes M3.
2. **`MAX_ACTIVE_BILLBOARDS <= 28` (`Élevé`) / `<= 14` (`Léger`) :**
   - `F01_05_CombatVFXProto.luau` L274–284 implémente le plafond `28 / 14` avec éviction FIFO sur priorité (`Crit`, `Brisé`, `Trésor`, `Boss`).
   - `F06` Agent B fusionne les popups d'herbe en **`2` billboards** au lieu de `3–4` (réduit de `50 %` la saturation du plafond `14` sur `800×360`).
3. **`Highlight` global `<= 5` (`0` sur impacts et `0` sur `F09`) :**
   - Vérifié à **`0`** sur `F01`, `F02` (14 sous-cas), `F03`, `F04`, `F05`, `F06`, `F08`, `F09` (`0` strict), `F10`.
   - `F07` (`F06_10_WorldVFXProto.luau` L232 & L710) borne strictement les capsules rares à `activeHighlightCount < 5` et `0` sur les orbes/faisceaux.
4. **Mode `Léger` (`particleCountMult = 0.48`, `particleSizeMult = 0.90`, `0` camera shake, ambiant/sprint coupés) :**
   - Vérifié exact dans `F01_05_VFXProfiles.luau` L73–81 (`0.48`, `0.945 = 1.05 × 0.90`, `allowCameraShake = false`, `allowAmbientTicks = false`) et dans `F05` (`0` shake Boss/Titan, vignette `>= 0.86`) et `F02` Feu (`0` shake `BombaBrainrot`).
   - **Écart `F10` (`F06_10_LabAndWeatherProto.luau` L718) :** l'émetteur de catégorie `catEm` reste actif à `Rate * 0.5` en mode `Léger`, en contradiction avec `VFXConfig.QUALITY_PRESETS.Leger.allowAmbientCategoryParticles = false` et la Charte §4.
5. **Zéro fumée opaque `0.00`, zéro flash `(1,1,1)`, pulse HUD `<= 1.26×`, zéro occultation UI/zombies/terrain :**
   - Les cycles `VETO → _v2` ont éliminé tous les risques d'occultation (`F02` Toxique/Rafflesia `B_v2`, `F07` `B_v2` pulse `1.24× <= 1.26×` & faisceau `Width0 = 1.90->0.70`, `F09` `B_v2` anneaux évidés `±18°` sans dôme & pulse `1.12×`, `F10` `B_v2` exclusion verticale `Y=1.2..6.5`).
   - `F03` (`F01_05_CombatVFXProto.luau` L347–360) applique `SurfaceAppearance.Color:Lerp(tint, 0.62)` pendant `0.075 s` sans jamais cibler `(1,1,1)`.

### 2.2 Contraintes Moteur, Réseau & Retour au Calme `<= 5 s`
1. **Réseau `< 2 Ko/s` sur 20 parcelles :**
   - Vérifié dans `copies_travail/src/server/CombatEngine.luau` (`ANIM_PROXIMITY_STUDS = 95`, `ANIM_BATCH_WINDOW = 0.06`, `UnreliableRemoteEvent` `CombatVFXBatch`, `MAX_VFX_BATCH_PER_PLOT`), `GardenClient.client.luau` L211 et `VFXManager.luau` L4849. Aucune famille `F01`–`F10` n'ajoute de paquet client→serveur ou de `RemoteEvent` fiable.
2. **`0 ParticleEmitter` dans `ViewportFrame` (`F08`) :**
   - Vérifié dans `F08_labo_3d.json`, `OrganViewportPreview.luau` L786 et `F06_10_LabAndWeatherProto.luau` L153–157 (purge défensive + géométrie 3D pure `WorldModel`). Les particules `F08` n'existent que sur `LabFusion` dans `Workspace`.
3. **`0 Model:ScaleTo()` à 60 FPS sur plantes `Motor6D` :**
   - Vérifié : `0` appel `ScaleTo()` sur plantes `Motor6D` dans `F01`–`F10` (`Motor6D.C0` / `Bone.Transform` additifs uniquement). L'unique `ScaleTo()` du dossier `prototypes/` (`F06_10_WorldVFXProto.luau` L487) concerne exclusivement le clone client d'une **mauvaise herbe** arrachée (`0.38 s`), conforme à la Charte §3.2.
4. **Retour au calme strict `<= 5 s` :**
   - Toutes les familles retournent à `0` actif entre **`0.28 s`** (`F02` BambouSniper) et **`4.45 s`** (`F09` Coup de Jus `4.0 s` + extinction). Restauration exacte du pivot d'herbe à `0.0000 st` en cas d'annulation (`F06_10_WorldVFXProto.luau` L392), restauration `SurfaceAppearance.Color` à `0.075 s`, et restauration `Lighting.ExposureCompensation` via `trove:Add` dans `F10`.
5. **Exactitude des clés `AudioConfig.luau` :**
   - Les `56` clés des 10 fiches `.json` sont toutes présentes dans `AudioConfig.Sounds` (`113` entrées).
   - `F09` emploie `Plant_Fertilize` et marque `Juice_Activate` en `[RECOMMANDATION FUTURE NON APPLIQUÉE]`.
   - `F10` emploie `Weather_Alert` / `Amb_*` et note `Weather_SolarOverdrive` (déjà déclaré dans `AudioConfig.FutureEvents`).
   - **Anomalie prototype à corriger :** `F06_10_WorldVFXProto.luau` L128–229 (`WEED_PROFILES`) référence `10` clés inexistantes (`Weed_Scream`, `Weed_CryScream`, ..., `Weed_KingScream`) au lieu des vraies clés `Weed_PaniquilleScream`..`Weed_TruffeRoiScream` présentes dans `AudioConfig.luau` et `F06_herbe_criarde.json`.

---

## 3. Audit Détaillé des 14 Sous-Cas `F02` (Candidates A vs B)

| # | Sous-cas `F02` | Candidate A (Statut & Note) | Candidate B (Statut & Note) | Shake `Élevé` / `Léger` | Retour calme |
| :-: | :--- | :--- | :--- | :---: | :---: |
| 1 | **`Feu`** (`BombaBrainrot`) | `PASS` (meta présente) | `PASS` (`B` retenue) | `0.28` / `0` | `0.40 s` |
| 2 | **`Gel`** (`MentheChill`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`TR_GelTrail` + `SP_CrystalFacet_White`) | `0` / `0` | `0.34 s` |
| 3 | **`Acide`** (`ChampiAcide`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`TR_AcidTrail` + flaque `0.56->1`) | `0` / `0` | `0.42 s` |
| 4 | **`Toxique`** (`BioToxique`/`Rafflesia`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`B_v2` post-VETO, `0` brouillard) | `0` / `0` | `0.38 s` |
| 5 | **`Aimant`** (`OrchideeAimant`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`TR_BeamTexture` aspiration `-4.0`) | `0` / `0` | `0.34 s` |
| 6 | **`Cristal`** (`AimantCristal`/`Lotus`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`SP_PrismaticGlint` + `SP_CrystalFacet_Prism`) | `0` / `0` | `0.35 s` |
| 7 | **`Sonic`** (`AnanasBass`/`Oignon`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`TR_SonicRibbon` + `FB_SonicPulseRing_4x4`) | `0` / `0` | `0.40 s` |
| 8 | **`Popcorn`** (`AoE:PopcornStun`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`FB_PopcornBurst_4x4` + `r=4.5 st`) | `0` / `0` | `0.36 s` |
| 9 | **`Rafflesia`** (`RafflesiaToxique`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`B_v2` post-VETO, cône `28°` translucide) | `0` / `0` | `0.38 s` |
| 10 | **`Lotus`** (`LotusCristal`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`Transparency 0.58->1`, `0` occultation) | `0` / `0` | `0.45 s` |
| 11 | **`Piment`** (`PimentTurbo`) | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (aura cardinale fine `0.64->1`) | `0` / `0` | `0.36 s` |
| 12 | **`BambouSniper`** | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (`TR_BeamTexture` `0.16->0.01`, `pierce=2`) | `0` / `0` | `0.28 s` |
| 13 | **`MaisPopcorn`** | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (tir 4 `FB_PopcornBurst_4x4` + stun `1.5 s`) | `0` / `0` | `0.36 s` |
| 14 | **`DioneeCroqueuse`** | `CONDITIONAL` (`texture_meta` absente du JSON A) | `PASS` (double `SP_ChompBiteArc` + `SP_ShardDiamond`) | `0` / `0` | `0.34 s` |

---

## 4. Risques d'Intégration Concrets pour Victoria (`src/` & Studio)

1. **Dérive `VFXConfig.luau` vs `VFXManager.luau` (`F01`–`F05`) :**
   - `VFXManager.luau` L153–226 duplique un tableau local `SPECIES_VFX_STYLES` qui contredit `VFXConfig.SPECIES_VFX_PROFILES` L176–282 (couleurs et flipbooks divergents sur `AnanasBass`, `BambouSniper`, `CitrouilleBunker`, `DioneeCroqueuse`, `DragonfruitOmega`, `LotusCristal`, `MaisPopcorn`, `OignonPleureur`, etc.) et prend le pas dans `resolveElementStyle()` L237 quand `element == "Neutre"`. **Action requise :** supprimer `SPECIES_VFX_STYLES` et lire uniquement `VFXConfig`.
2. **Clés manquantes dans `VFXAssets.luau` & `Beam.Texture = nil` (`F02`, `F05`, `F07`, `F08`, `F09`, `F10`) :**
   - Ajouter `TR_BeamTexture`, `TR_AcidTrail`, `TR_GelTrail`, `TR_SonicRibbon` dans `VFXAssets.Trails` (corrige `nil` sur `InfirmierHealBeam` L2508 & `SynergyPrismBeam` L3510, et texture absente sur `AloeHealBeam` L2733, `BambouSniperLine` L2813, `OrchideeMagnetArc` L2931, `AspiCashVacuumArc` L3231, `ParkourVaultArc` L2680).
   - Ajouter les nouveaux flipbooks (`HealLeafCross`, `PopcornBurst`, `SonicPulseRing`, `MagnetGlitchArc`, `JuiceOverdrive`, `FrutigerBubbles`, `FrutigerBubblesWhite`) + tables `VFXAssets.Sprites` et `VFXAssets.Icons`, et étendre `VFXAssets.GetAllAssetIds()` pour que `ContentProvider:PreloadAsync` les précharge.
3. **Clé audio future `Juice_Activate` (`F09`) :**
   - `AudioConfig.Sounds` ne contient pas `Juice_Activate` ; `VFXManager.luau` L3430 se replie sur `Plant_Fertilize`. Ajouter l'asset OGG + l'entrée `Juice_Activate` dans `AudioConfig.Sounds` ou conserver explicitement le repli `Plant_Fertilize`.
   - Dans `playJuiceBoostAuraFX` (`VFXManager.luau` L3422–3476), attacher les 2 anneaux orbitaux `VFXMesh_ShockRing` à un `Trove` lié à `plantModel.Destroying` afin d'éviter tout résidu si une plante est arrachée avant `4.0 s`.
4. **Fallback `MaterialVariant` `Plastic` vs `Glass` (`F10`) :**
   - `VFXConfig.CATEGORIES.FrutigerAero` (L440–446) utilise `baseMaterial = Enum.Material.Plastic` (et non `Glass`) pour maintenir la rugosité mat-veloutée `0.72–0.92` et éviter le coût GPU/distorsion de `Glass` sur mobile `800×360`. Dans `MaterialService`, la `MaterialVariant` `BG_FrutigerAero` doit impérativement avoir `BaseMaterial = Enum.Material.Plastic` (si elle est configurée en `Glass` dans Studio, Roblox n'appliquera pas la `MaterialVariant` sur des pièces `Plastic`).
   - En mode `Léger`, couper `catEm` (`allowAmbientCategoryParticles = false`) plutôt que de le laisser tourner à `0.5×` comme dans `F06_10_LabAndWeatherProto.luau` L718.
5. **Correction des chemins et clés dans les prototypes M2/M3 avant réutilisation :**
   - Corriger dans `F06_10_WorldVFXProto.luau` & `F06_10_LabAndWeatherProto.luau` (et `F10_meteo_frutiger_aero.md`) les chemins inexistants (`FB_ShockRing_4x4.png` → `FB_ShockRingCartoon_4x4.png`, supprimer/remplacer `TR_EnergyRibbon.png`, `FB_CoinBurst_4x4.png`, `SP_PeaCore_White.png`), corriger les `10` clés `Weed_*Scream` dans `F06_10_WorldVFXProto.luau`, et retirer le `+ 8` sur `maxConcurrentVFX` dans `F01_05_CombatVFXProto.luau` L163.
6. **Note texture `FB_JuiceOverdrive_4x4.png` (`F09`) & `FB_FrutigerBubbles_4x4.png` (`F10`) :**
   - `FB_JuiceOverdrive_4x4.png` possède une frame vide (`empty_frames: [15]`, soit un flash blanc/noir absent sur le dernier `1/16` de cycle `OneShot`) ; `FB_FrutigerBubbles_4x4.png` conserve `57` pixels de halo magenta résiduel (utiliser `FB_FrutigerBubbles_White_4x4.png` si un halo apparaît sur fond clair, ou repasser un despill).
