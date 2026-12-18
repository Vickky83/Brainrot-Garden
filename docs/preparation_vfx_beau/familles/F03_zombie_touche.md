# F03 — Zombie touché (`"H"`, `"Crit"`, `"S"`, `ChefMetal` Clang, `Miroir` Reflect, `Fumee` Dodge)

> **Statut M2 :** Concurrence complète **Agent A** vs **Agent B** (Critique zone par zone, Juge Beauté/Fun et Auditeur Technique `800×360` — arbitrage Coordinateur en attente).  
> **Règles Charte critiques :** **`0 Highlight`** sur impacts, **`0` lerp vers `(1,1,1)`** (`SurfaceAppearance.Color:Lerp(tint, 0.62)` pendant `0.075 s`), **`0` `ShockRing` sur `"H"`**, flinch additif `Bone.Transform` (`0.18 s`, `effectiveAlpha >= 0.72`), popups bornés à `28` (`Élevé`) / `14` (`Léger`).

---

## 1. Diagnostic des écarts actuels (`copies_travail/`)
1. **Emojis texte dans les popups dégâts (`VisualFXController.luau` l.890–903 & `VFXManager.luau` l.3692) :**
   - `Crit` utilise `"💥 %d!"`, `X` `"💥 %d"`, `S` `"🛡️ %d"`, et `Shield` utilise `"💥 Bouclier brisé !"` / `"🛡️ Bloqué !"`. Ces emojis dépendent de la police OS et perdent en netteté à `800×360`.
   - **Correction :** remplacement par des badges PNG cartoon haute lisibilité `IC_CritStarBadge.png` et `IC_ShieldBreak.png` placés dans un `ImageLabel` dédié à côté du `TextLabel` avec `UIScale` bounce.
2. **Particules sans texture (`VFXManager.luau` l.869 `ImpactSparks`, l.2039 `ShieldSparks`, l.3143 `ChefClangSparks`) :**
   - `ShieldSparks` (bouclier bloqué), `ChefClangSparks` (marmite métal) et `ImpactSparks` n'ont **pas** de `Texture` assignée (carrés blancs Roblox !).
3. **`ZombieFumee` (`Smoke` l.3355) & `ZombieMiroir` (`Reflect` l.3327) :**
   - `FumeeNinjaPuff` utilise `SparkleBubble` au lieu d'un flipbook translucide doux, et `MiroirDiscoGlints` utilise `IceShatter` au lieu de `SP_PrismaticGlint` + `SP_CrystalFacet_Prism`.

---

## 2. Références Garden Warfare exploitées (Zéro copie)
| Référence | Observation visuelle | Principe transposé dans Brainrot Garden (Niv. 4) |
| :--- | :--- | :--- |
| **`gw1-05`** *(687×320)* | Chiffre de dégâts blanc net cerclé d'une étoile d'impact au point précis du coup sur le Boss. | Pop numérique contrasté + `UIScale` (`0.45 → 1.25 → 1.0`) + badge `IC_CritStarBadge` sur Crit. |
| **`gw2-02`** *(1020×572)* | Arc directionnel lumineux devant une cible qui pare/dévie l'impact, puis éclats nets. | Arc de déviation / bouclier cyan `#50D7FF` + `SP_ShardDiamond` sur `"S"` bloqué et `IC_ShieldBreak` sur bris. |
| **`gw2-x1`** *(1024×576)* | Éclats facettés nets qui jaillissent sans voiler la silhouette du zombie touché. | `FB_IceCristalShatter_4x4` + `SP_CrystalFacet_White` sur bris de bouclier `"S"` (`0` brouillard). |
| **`bfn-04`** *(1280×720)* | Arcs directionnels et flash local sur le corps à l'impact, immédiatement suivis d'un sursaut de posture. | Flash `SurfaceAppearance.Color` `0.075 s` + flinch additif `Bone.Transform` (`Pelvis`/`Spine`/`Head`/`Hat`). |

---

## 3. Candidate A — Agent A (« Fidèle amélioré »)

### Description
Préserve exactement l'architecture `flashZombieNearPos` (`0.075 s`, `alpha = 0.62`, `0 Highlight`), le flinch additif `ZombieAnimationController` (`0.18 s`) et les couleurs officielles `IMPACT_TINT_COLORS`, tout en supprimant les carrés blancs (`SP_ShardDiamond` sur `ImpactSparks`, `ShieldSparks`, `ChefClangSparks`) et en remplaçant les emojis des popups par `IC_CritStarBadge` et `IC_ShieldBreak`.

### Chronologie par phase (secondes)
1. **Anticipation (`0.000 s`) :** Réaction immédiate à la réception du paquet `"H"` / `"Crit"` / `"S"` / `"ZAB"` (`0` latence).
2. **Libération & Impact (`0.000 → 0.180 s`) :**
   - `t = 0.000 s` : `SurfaceAppearance.Color:Lerp(tintColor, 0.62)` (`Normal`: `255,105,90`, `Crit`: `255,215,85`, `Shield`: `95,225,255`, jamais `(1,1,1)`).
   - `t = 0.000 s` : Flinch additif `Bone.Transform` (`Pelvis` `+0.16p`, `-0.24fx`, `+0.26uy` ; `Spine` `+0.20p` ; `Head/Hat` `+0.28p`, `effectiveAlpha >= 0.72`).
   - `t = 0.000 s` : `CoreFlash` (`0.16–0.18 s`), `FB_PeaPop_4x4` (`H`) ou `FB_MagnetGlitchArc_4x4` (`Crit`) ou `FB_IceCristalShatter_4x4` (`S` brisé), `SP_ShardDiamond` (`4–6` éclats), **`ShockRing` uniquement sur `"Crit"` et `"S"`** (jamais sur `"H"`).
   - `t = 0.000 s` : `SpawnDamageNumber` (`UIScale` `0.45 → 1.25 → 1.0`, badge PNG `IC_CritStarBadge` / `IC_ShieldBreak`, plafonné `28`/`14`).
   - `t = 0.075 s` : Restauration exacte des `SurfaceAppearance.Color` d'origine via `restoreZombieFlashColors`.
3. **Retour au calme (`0.180 → 0.360 s`) :** Flinch décroît exponentiellement (`math.exp(-elapsed * 14)`) à `0` à `0.18 s` ; particules détruites à `0.36 s` (`0.65–0.85 s` pour le billboard).

### Couleurs, sons & paramètres Roblox (Candidate A)
- **Couleurs :**
  - `Normal ("H")` : Tint `#FF695A` (`rgb(255,105,90)`).
  - `Crit` : Tint `#FFD755` (`rgb(255,215,85)`), Popup Brainrot `#FF5FEB` (`rgb(255,95,235)`) ou Or `#FFD848` (`rgb(255,216,72)`).
  - `Shield ("S")` : Tint `#5FE1FF` (`rgb(95,225,255)`), Bris `#91EEFF` (`rgb(145,238,255)`).
  - `Clang (ChefMetal)` : Étincelles `#FFFFFF` → `#A5D7FF` (`rgb(165,215,255)`).
  - `Reflect (Miroir)` : Reflets `#A4F4FF` (`rgb(164,244,255)`) → `#FF82EB` (`rgb(255,130,235)`).
  - `Smoke (Fumee)` : Voile translucide `#A896D2` (`rgb(168,150,210)`), `Transparency >= 0.48`.
- **Sons exacts `AudioConfig.luau` :** `Impact_Hit`, `Impact_Crit`, `Impact_ShieldBlock`, `Zombie_ChefMetalClang`, `Zombie_MiroirSparkle`, `Zombie_FumeePoof`.
- **Paramètres Roblox précis :**
  - `Highlight` : **`0` (strictement interdit)**.
  - `BillboardGui` : `AlwaysOnTop = true`, `MaxDistance = 90`, `UIScale` (`TweenInfo(0.11, Back, Out)` vers `1.25` puis `TweenInfo(0.13, Quad, Out)` vers `1.0`).
  - `SurfaceAppearance.Color` : `orig:Lerp(tintColor, 0.62)`, timer `task.delay(0.075, restoreZombieFlashColors)` protégé par `token` + `Trove`.

### Métadonnées Textures (Candidate A)
```json
[
  {
    "texture_key": "SP_ShardDiamond",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png",
    "existing_vfxassets_ref": "Remplace carré blanc sur ImpactSparks, ShieldSparks, ChefClangSparks",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": "4..6", "size": "0.26->0", "lifetime": "0.16..0.28", "lightEmission": 0.85 },
    "leger_settings": { "emitCount": "2..3", "size": "0.23->0", "lifetime": "0.14..0.24", "lightEmission": 0.85 }
  },
  {
    "texture_key": "IC_CritStarBadge",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_CritStarBadge.png",
    "existing_vfxassets_ref": "Remplace emoji texte 💥 dans SpawnDamageNumber (l.890)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, contour sombre cartoon",
    "eleve_settings": { "uiSizePx": "22x22", "maxPool": 28 },
    "leger_settings": { "uiSizePx": "18x18", "maxPool": 14 }
  },
  {
    "texture_key": "IC_ShieldBreak",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_ShieldBreak.png",
    "existing_vfxassets_ref": "Remplace emoji texte 🛡️/💥 dans SpawnDamageNumber & ShieldBlock",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, contour sombre cartoon",
    "eleve_settings": { "uiSizePx": "22x22", "maxPool": 28 },
    "leger_settings": { "uiSizePx": "18x18", "maxPool": 14 }
  }
]
```

---

## 4. Candidate B — Agent B (« Plus spectaculaire / stylisé mais lisible »)

### Description
Différencie immédiatement au premier coup d'œil les **6 types d'impact** sans augmenter le nombre de particules ni cacher les zombies :
1. **`"H"` (Normal) :** `SP_ShockStarburst` compact + `FB_PeaPop_4x4` + `3` `SP_ShardDiamond` orientés en cône inverse (`-X`), `0` `ShockRing`, flash `SurfaceAppearance.Color` `#FF695A` `0.075 s`.
2. **`"Crit"` :** `VFXMesh_ImpactBurst` or/magenta + `FB_MagnetGlitchArc_4x4` (`3` part.) + `SP_ShockStarburst` + `FB_ShockRingCartoon_4x4` sol (`0.30 s`) + popup chiffre avec **`IC_CritStarBadge` tournant de `-12° → 0°`** au bounce `UIScale` (`1.32×` pic).
3. **`"S"` (Bouclier bloqué vs brisé) :**
   - *Bloqué :* Arc de choc frontal vertical (`FB_ShockRingCartoon_4x4` incliné face `-X` devant le bouclier, `0.18 s`, cyan `#50D7FF`) + `4` étincelles `SP_ShardDiamond` ricochant sur le bouclier + badge `IC_ShieldBreak`.
   - *Brisé (`broken == true`) :* Explosion facettée `FB_IceCristalShatter_4x4` (`3` part.) + `8` éclats `SP_CrystalFacet_White` projetés en éventail + `FB_ShockRingCartoon_4x4` au sol (`4.8 st`) + popup `IC_ShieldBreak` + `"BRISÉ !"`.
4. **Réactions Spéciales (`ChefMetal`, `Miroir`, `Fumee`) :**
   - `ChefMetal` (`Clang`) : mini flash blanc-acier sur la marmite + `4` étincelles `SP_ShardDiamond` jaunes/acier (`0.18 s`).
   - `Miroir` (`Reflect`) : miroir prismatique `SP_PrismaticGlint` (`2` éclats étoilés `#A4F4FF` / `#FF82EB`) + rebond visuel court vers l'avant.
   - `Fumee` (`Smoke` esquive) : `3` volutes très translucides `FB_AcidToxicBubble_4x4` teintées lavande-gris (`Transparency 0.56 -> 1`, `0.26 s`, `0` opacité bloquante) + flinch latéral esquive.

### Chronologie par phase (secondes)
1. **Impact (`0.000 → 0.075 s`) :** Flash `SurfaceAppearance.Color` (`0.075 s`, `0.62` alpha, jamais `(1,1,1)`), `SP_ShockStarburst` (`0.11 s`), flinch `Bone.Transform` (`effectiveAlpha >= 0.72`), popup `UIScale` + badge PNG.
2. **Dissipation (`0.075 → 0.280 s`) :** Éclats `SP_ShardDiamond` / `SP_CrystalFacet_White` freinés (`Drag = 4.5`), restauration couleur zombie à `0.075 s` exacte, fin flinch `Bone.Transform` à `0.18 s`.
3. **Retour au calme (`0.280 → 0.420 s`) :** `0` particule active à `0.38 s`, `Billboard` nettoyé à `0.65–0.85 s`, `0 Highlight`.

### Couleurs, sons & paramètres Roblox (Candidate B)
- **Couleurs :** Identiques à A + accent `Miroir` `#A4F4FF`/`#FF82EB` et `ChefMetal` `#FFFFFF`/`#FFDC78`.
- **Sons exacts `AudioConfig.luau` :** `Impact_Hit`, `Impact_Crit`, `Impact_ShieldBlock`, `Zombie_ChefMetalClang`, `Zombie_MiroirSparkle`, `Zombie_FumeePoof`.
- **Paramètres Roblox précis :**
  - `ShieldDeflectEmitter` (`ParticleEmitter`, bloqué) : `LockedToPart = false`, `Size = 0.9->1.4`, `Lifetime = 0.14..0.18`, `LightEmission = 0.88`, `FB_ShockRingCartoon_4x4`.
  - `ShieldShatterShards` (`ParticleEmitter`, brisé) : `SP_CrystalFacet_White`, `Speed = 7..13`, `SpreadAngle = 115`, `Drag = 4.0`, `RotSpeed = -180..180`, `Size = 0.36->0`.
  - `BillboardGui` Popup : `Frame` transparent contenant `ImageLabel` (`IC_CritStarBadge` ou `IC_ShieldBreak`, `22×22 px`) + `TextLabel` (`GothamBlack`, `TextStrokeTransparency = 0.15`), `UIScale` (`0.45 -> 1.32 -> 1.0`).
  - `Highlight` : **`0`**.

### Métadonnées Textures (Candidate B)
```json
[
  {
    "texture_key": "SP_ShardDiamond",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png",
    "existing_vfxassets_ref": "ImpactSparks / ShieldSparks / ChefClangSparks",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": "3..5", "size": "0.28->0", "lifetime": "0.14..0.28", "lightEmission": 0.88 },
    "leger_settings": { "emitCount": "2", "size": "0.25->0", "lifetime": "0.12..0.24", "lightEmission": 0.88 }
  },
  {
    "texture_key": "SP_CrystalFacet_White",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_CrystalFacet_White.png",
    "existing_vfxassets_ref": "Éclats bris bouclier S (broken=true)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 8, "size": "0.36->0", "lifetime": "0.18..0.34", "lightEmission": 0.85 },
    "leger_settings": { "emitCount": 4, "size": "0.32->0", "lifetime": "0.16..0.30", "lightEmission": 0.85 }
  },
  {
    "texture_key": "SP_PrismaticGlint",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
    "existing_vfxassets_ref": "Reflet ZombieMiroir",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, irisé",
    "eleve_settings": { "emitCount": 3, "size": "0.55->0", "lifetime": "0.16..0.26", "lightEmission": 0.92 },
    "leger_settings": { "emitCount": 1, "size": "0.49->0", "lifetime": "0.14..0.22", "lightEmission": 0.92 }
  },
  {
    "texture_key": "IC_CritStarBadge",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_CritStarBadge.png",
    "existing_vfxassets_ref": "Remplace 💥 dans SpawnDamageNumber",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, contour sombre cartoon",
    "eleve_settings": { "uiSizePx": "22x22", "maxPool": 28 },
    "leger_settings": { "uiSizePx": "18x18", "maxPool": 14 }
  },
  {
    "texture_key": "IC_ShieldBreak",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_ShieldBreak.png",
    "existing_vfxassets_ref": "Remplace 🛡️ dans SpawnDamageNumber & ShieldBlock",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, contour sombre cartoon",
    "eleve_settings": { "uiSizePx": "22x22", "maxPool": 28 },
    "leger_settings": { "uiSizePx": "18x18", "maxPool": 14 }
  }
]
```

---

## 5. Évaluation Multi-Agents (F03)

### 5.1 Critique Zone par Zone
| Zone | Candidate A (`/10`) | Candidate B (`/10`) | Analyse détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Corps Zombie** | `8.5/10` | **`9.4/10`** | Le flash `SurfaceAppearance.Color` `0.075 s` (`0 Highlight`) + flinch `Bone.Transform` est excellent dans A & B ; B ajoute une réaction visuelle propre par archétype (`Miroir` prisme, `Bouclier` arc frontal, `ChefMetal` étincelles marmite). |
| **(b) Éclats d'impact** | `8.2/10` | **`9.3/10`** | Suppression totale des carrés blancs ; `SP_CrystalFacet_White` rend le bris du bouclier bien plus satisfaisant (`gw2-x1`). |
| **(c) Sol / Anneau** | `9.0/10` | **`9.3/10`** | `0 ShockRing` sur `"H"`, anneau cyan réservé à `"S"` et or/magenta à `"Crit"`. |
| **(d) Popups / HUD** | `8.5/10` | **`9.2/10`** | Le duo `IC_CritStarBadge` / `IC_ShieldBreak` + `TextLabel` est nettement plus lisible sur `800×360` que des emojis OS, tout en gardant le pool `28/14`. |
| **(e) Arrière-plan / Ambiance** | `8.8/10` | **`9.0/10`** | `ZombieFumee` reste très translucide (`>= 0.56`), zéro occlusion des lignes. |
| **Total moyen** | **8.6/10** | **9.24/10** | Avantage contraste à B (arbitrage Coordinateur en attente). |

### 5.2 Juge Beauté / Fun & Auditeur Technique
- **Juge Beauté/Fun :** **A (`PASS`)** / **B (`PASS`)** — *« L'arc de bouclier + éclats facettés + badges cartoon sans emoji donnent un feedback d'impact tactile de niveau GW2, et la cible reste 100 % lisible. »*
- **Auditeur Technique (`800×360` & Réseau) :**
  - `Highlight` : `0` sur F03 (`0` impact).
  - Billboards : `<= 28` (`Élevé`) / `<= 14` (`Léger`), les `"H"` normaux sont abandonnés en premier si le pool est plein (l.877).
  - Couleurs `SurfaceAppearance.Color` : jamais de lerp vers `(1,1,1)`, cache restauré par `task.delay(0.075)` + `Destroying` via `zombieTrove`.
  - Réseau : `CombatVFXBatch` `<= 95 st`, batch `0.06 s`, `< 0.2 Ko/s`.
  - *Risque :* `IC_CritStarBadge` / `IC_ShieldBreak` dans `BillboardGui` doivent être préchargés au démarrage (`ContentProvider:PreloadAsync`) pour éviter un cadre vide sur le premier Crit. **Mitigation :** inclure `VFXAssets.Icons` dans `VFXAssets.GetAllAssetIds()`.

### 5.3 Synthèse & Plan d'Intégration Futur (NON appliqué — arbitrage en attente)
- **Statut arbitrage Coordinateur :** **En attente de décision (A vs B)**.
- **Plan d'intégration futur (non appliqué) :**
  1. `src/shared/VFXAssets.luau` : ajouter `Icons = { CritStarBadge, ShieldBreak }` et `Sprites = { ShardDiamond, CrystalFacet_White, PrismaticGlint, ShockStarburst }` dans `GetAllAssetIds()`.
  2. `src/client/modules/VisualFXController.luau` : remplacer emojis `"💥"` / `"🛡️"` (l.890–903) par `ImageLabel` + `TextLabel` côte-à-côte dans `createPopBillboard`.
  3. `src/client/modules/VFXManager.luau` : appliquer `SP_ShardDiamond`, `SP_CrystalFacet_White`, `SP_PrismaticGlint` et l'arc frontal sur `playShieldBlockOrShatter` (l.2009), `playLot23ZombieAbilityVFX` (`Clang`, `Reflect`, `Smoke`).
