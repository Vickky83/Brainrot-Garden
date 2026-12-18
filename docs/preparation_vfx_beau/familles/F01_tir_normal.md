# F01 — Tir normal de plante (`CombatVFXBatch: "H"` + `PlayMuzzleFlash` + `Trail`)

> **Statut M2 :** Concurrence complète **Agent A** vs **Agent B** (Critique zone par zone, Juge Beauté/Fun et Auditeur Technique `800×360` — arbitrage Coordinateur en attente).  
> **Cible Charte :** Profil **`"B"` (Niveau 4 : Abusé Contrôlé)** — `0` `ShockRing` sur tir simple `"H"`, `0` secousse caméra, `0 Highlight`, retour au calme `< 0.5 s`.  
> **Espèces couvertes :** `PistoSigma` (`Muzzle_Core`), `CactusTungTung` (alternance `Muzzle_L` / `Muzzle_R`), `TournesolSkibidi` (`Orb_Top`), `NoixGigaChad` (flex/épines, `Plant_TankFlex`), ainsi que les projectiles simples des futures plantes sans effet AoE spécial.

---

## 1. Diagnostic des écarts actuels (`copies_travail/`)
1. **Dérive `VFXConfig.luau` vs `VFXManager.luau` :** `VFXManager.luau` (l.153–226) duplique un tableau local `SPECIES_VFX_STYLES` qui diverge de `VFXConfig.SPECIES_VFX_PROFILES` sur 8 espèces (couleurs et flipbooks). Pour `F01`, `MUZZLE_SOCKETS` utilise `CleanStreak` / `AcidDrip` / `EnergyRibbon`, mais les textures `VFXAssets.Flipbooks.MuzzlePop` et `CartoonImpact` sont remplacées dans notre nouvelle usine par `FB_MuzzleStar_4x4` et `FB_PeaPop_4x4` (plus lisibles à `18–32 px` sur mobile `800×360`).
2. **Enveloppe de recul & suivi `Hat` :** Déjà saine dans `PlantAnimationController.luau` (`plantAnticipationSec = 0.055`, `recDur = 0.34`, `hatTr = tr - 0.035`, `lockHeadToCore = true`, `0` `ScaleTo`), à coupler proprement avec le flash de bouche `PlayMuzzleFlash` synchronisé sur le socket exact (`Muzzle_Core`, `Muzzle_L`, `Muzzle_R`, `Orb_Top`).
3. **Traînée `TR_CleanStreak` :** Actuellement `WidthScale` est linéaire `1 -> 0` sans cœur blanc brillant fuselé ni distinction nette de calibre entre `Pea` (`PistoSigma`), `DeagleBullet` (`CactusTungTung` alternance L/R) et `SunOrb` (`TournesolSkibidi`).

---

## 2. Références Garden Warfare exploitées (Zéro copie)
| Référence (`PvZ-Garden-Warfare-references-vfx-Brainrot-Garden/vfx/`) | Observation visuelle | Principe transposé dans Brainrot Garden (Niv. 4) |
| :--- | :--- | :--- |
| **`gw1-02`** *(1280×720)* | Cône de bouche vif et bref devant le canon, puis éclats verts localisés sur la cible. | Flash de bouche 3-lames bref (`0.11–0.15 s`) collé au socket exact + cœur blanc-teinté. |
| **`gw1-03`** *(830×467)* | Projectile lumineux à traînée droite ultra-fuselée traversant l'écran sans brouillard. | `Trail` court (`0.14–0.18 s`) avec texture `TR_CleanStreak` sans couture, `WidthScale` effilé. |
| **`gw1-04`** *(600×338)* | Lisibilité instantanée de la trajectoire en combat dense grâce au contraste cœur clair / bord saturé. | Cœur `#FFFFFF` / pastel clair sur bordure couleur espèce (`#5AFF50` Pisto, `#FFD73C` Cactus). |
| **`gw1-06`** *(1024×573)* | Tirs normaux compacts qui laissent toute la visibilité aux explosions spéciales à l'arrière-plan. | Hiérarchie stricte : tir normal = `0 ShockRing`, `0` shake, taille `<= 1.35 st`. |
| **`gw2-02`** *(1020×572)* | Double flux de bouche alterné (gauche/droite) avec étincelles directionnelles nettes. | Alternance `Muzzle_L` / `Muzzle_R` sur `CactusTungTung` avec contre-torsion `Stem`/`Limbs`. |
| **`bfn-01`** *(1754×970)* | Halo de bouche propre + traits de vitesse radiaux fins autour du canon. | `FB_MuzzleStar_4x4` + 3–4 micro-aiguilles `SP_ShardDiamond` orientées selon la vitesse. |

---

## 3. Candidate A — Agent A (« Fidèle amélioré »)

### Description
Sublime le tir normal actuel du profil `"B"` (`JuiceConfig`) tout en corrigeant la cohérence `VFXConfig` et en adoptant les nouvelles textures `FB_MuzzleStar_4x4`, `FB_PeaPop_4x4` et `TR_CleanStreak`. Conserve une signature sobre et nerveuse : 1 core flash sphérique rapide, 1 émission `FB_MuzzleStar_4x4`, 1 `Trail` `TR_CleanStreak`, et à l'impact `"H"` un petit burst `FB_PeaPop_4x4` sans anneau au sol.

### Chronologie par phase (secondes)
1. **Anticipation (`0.000 → 0.055 s`) :** `PlantAnimationController` tasse `Base`/`Stem`/`Core` via `Motor6D.C0` (`plantAnticipationSec = 0.055`, `plantSquashIntensity = 1.00`) ; aucun VFX émis pendant l'anticipation pour préserver la netteté.
2. **Libération (`0.055 → 0.215 s`) :**
   - `t = 0.055 s` : Claquement `Motor6D.C0` (`recDur = 0.34 s`, `Hat` déphasé `+0.035 s`), son `AudioConfig` (`Shoot_Pea` ou `Shoot_DoubleSnap` avec jitter `±0.08`).
   - `PlayMuzzleFlash` sur socket exact (`Muzzle_Core`, `Muzzle_L`/`Muzzle_R` alternés, ou `Orb_Top`) : `CoreFlash` `0.11 s` + `FB_MuzzleStar_4x4` (`1` particule) + `3` micro-étincelles.
   - Traînée `Trail` `TR_CleanStreak` active pendant le vol (`Lifetime = 0.16 s`, `0.14 s` pour `DeagleBullet`).
3. **Impact (`t_hit → t_hit + 0.26 s`) :**
   - `CoreFlash` (`0.16 s`, `0.42 → 1.40 st`), `FB_PeaPop_4x4` (`2` particules `Élevé` / `1` `Léger`), `3` étincelles radiales (`Élevé`) / `2` (`Léger`), **`0` `ShockRing`**, **`0` `Highlight`**, flash `SurfaceAppearance.Color` `0.075 s` (`F03`), chiffre dégâts `UIScale` (`SpawnDamageNumber`).
4. **Retour au calme (`t_hit + 0.26 → t_hit + 0.40 s`) :**
   - `Motor6D.C0` revient à `baseC0 * Idle` à `t = 0.395 s` (`0.055 + 0.34`), `Debris` purge ancres à `0.38 s`, `GetActiveVFXCount()` retombe à `0`.

### Couleurs, sons & paramètres Roblox (Candidate A)
- **Couleurs :**
  - `PistoSigma` (`Neutre`) : Cœur `#FFFFFF` (`rgb(255,255,255)`) → Primaire `#5AFF50` (`rgb(90,255,80)`).
  - `CactusTungTung` (`DeagleBullet`) : Cœur `#FFF5C8` (`rgb(255,245,200)`) → Primaire `#FFD73C` (`rgb(255,215,60)`).
  - `TournesolSkibidi` (`SunOrb`) : Cœur `#FFF8B4` (`rgb(255,248,180)`) → Primaire `#FFD741` (`rgb(255,215,65)`).
  - `NoixGigaChad` (`TankFlex`) : Cœur `#FFE5C4` (`rgb(255,229,196)`) → Primaire `#AF8255` (`rgb(175,130,85)`).
- **Sons exacts `AudioConfig.luau` :** `Shoot_Pea` (`PistoSigma`), `Shoot_DoubleSnap` (`CactusTungTung`), `Shoot_Sun` (`TournesolSkibidi` récolte), `Plant_TankFlex` (`NoixGigaChad`), `Impact_Hit` (impact `"H"`).
- **Paramètres Roblox précis :**
  - `MuzzlePop` (`ParticleEmitter`) : `FlipbookLayout = Grid4x4`, `FlipbookMode = OneShot`, `Lifetime = 0.10..0.15`, `Size = 0.65 -> 1.15`, `LightEmission = 0.85`, `Transparency = 0.05 -> 1`.
  - `_VFXTrail` (`Trail`) : `FaceCamera = true`, `Lifetime = 0.16` (`0.14` Deagle), `MinLength = 0.08`, `LightEmission = 0.65`, `WidthScale = 0.9 -> 0`, `TextureMode = Stretch`.
  - `ImpactFlipbook` (`ParticleEmitter`) : `FlipbookLayout = Grid4x4`, `FlipbookMode = OneShot`, `Lifetime = 0.18..0.26`, `Size = 0.95 -> 1.75`, `LightEmission = 0.78`, `Transparency = 0.06 -> 1`.
  - `Highlight` : **`0` (interdit)**.
  - `TweenInfo` (`CoreFlash`) : `TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)`.

### Métadonnées Textures (Candidate A)
```json
[
  {
    "texture_key": "FB_MuzzleStar_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MuzzleStar_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.MuzzlePop (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "0.65 -> 1.15", "lifetime": "0.10..0.15", "lightEmission": 0.85 },
    "leger_settings": { "emitCount": 1, "size": "0.58 -> 1.04", "lifetime": "0.09..0.13", "lightEmission": 0.85 }
  },
  {
    "texture_key": "TR_CleanStreak",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_CleanStreak.png",
    "existing_vfxassets_ref": "VFXAssets.Trails.CleanStreak (remplacée)",
    "size": "256x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "lifetime": 0.16, "widthScale": "0.9 -> 0", "lightEmission": 0.65, "enabled": true },
    "leger_settings": { "lifetime": 0.13, "widthScale": "0.81 -> 0", "lightEmission": 0.65, "enabled": true }
  },
  {
    "texture_key": "FB_PeaPop_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.CartoonImpact (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 2, "size": "0.95 -> 1.75", "lifetime": "0.18..0.26", "lightEmission": 0.78 },
    "leger_settings": { "emitCount": 1, "size": "0.86 -> 1.58", "lifetime": "0.16..0.23", "lightEmission": 0.78 }
  }
]
```

---

## 4. Candidate B — Agent B (« Plus spectaculaire / stylisé mais lisible »)

### Description
Reprend le contraste ultra-lisible observé sur `gw1-02`/`gw1-03`/`bfn-01` en 3 micro-couches cartoon synchronisées **sans alourdir ni cacher la ligne** :
1. **Bouche de canon orientée :** en plus du flash étoile 3-lames `FB_MuzzleStar_4x4`, émet `2` éclats directionnels `SP_ShardDiamond` alignés dans le sens du tir (`VelocityInheritance = 0.2` / cône `SpreadAngle 22°`) pour donner une sensation immédiate de vélocité de sortie.
2. **Projectile & Traînée fuselée bicolore :** `TR_CleanStreak` bicolore (cœur `#FFFFFF` pur `0..0.25` vers teinte espèce saturée `0.25..1`), et pour `CactusTungTung` une micro-étincelle de douille tombante (`-Y` gravité, durée `0.18 s`, coupée en `Léger`).
3. **Impact directionnel propre (`"H"`) :** combine `FB_PeaPop_4x4` (`2` frames décalées `Size 1.05 -> 1.90`) + `SP_ShockStarburst` (`1` sprite net `0.12 s` tourné aléatoirement) + `3` aiguilles `SP_ShardDiamond` rebondissant vers l'arrière, tout en conservant strictement **`0 ShockRing`** au sol et **`0` secousse caméra**.

### Chronologie par phase (secondes)
1. **Anticipation (`0.000 → 0.055 s`) :** Compression `Motor6D.C0` (`Base`/`Stem`/`Core` `-0.08 st` X, `Hat` `+0.10 rad`), `0` particule prématurée.
2. **Libération (`0.055 → 0.200 s`) :**
   - `t = 0.055 s` : Claquement `Motor6D.C0` (`recDur = 0.34 s`, suivi `Hat` déphasé `0.035 s`).
   - Socket muzzle : `CoreFlash` (`0.32 -> 1.10 st`, `0.10 s`) + `FB_MuzzleStar_4x4` (`2` part. `Élevé` / `1` `Léger`, `0.11..0.15 s`) + `SP_ShardDiamond` (`3` aiguilles directionnelles cône `22°` en `Élevé` / `1` en `Léger`).
   - Traînée `TR_CleanStreak` (`Lifetime = 0.17 s` Pea / `0.14 s` Deagle, `MinLength = 0.06`, `WidthScale = 1.0 -> 0`).
3. **Impact (`t_hit → t_hit + 0.28 s`) :**
   - `CoreFlash` (`0.45 -> 1.50 st`, `0.15 s`), `SP_ShockStarburst` (`1` part., `0.11 s`, flash comic net), `FB_PeaPop_4x4` (`2` part. `Élevé` / `1` `Léger`, `0.18..0.28 s`), `SP_ShardDiamond` (`4` éclats `Élevé` / `2` `Léger`, `Drag = 4.5`), **`0` `ShockRing`**, **`0` `Highlight`**.
4. **Retour au calme (`t_hit + 0.28 → t_hit + 0.40 s`) :**
   - Retour strict `Motor6D.C0 = baseC0 * Idle` à `0.395 s`, nettoyage `Debris` à `0.36 s`, `GetActiveVFXCount() == 0`.

### Couleurs, sons & paramètres Roblox (Candidate B)
- **Couleurs :** Identiques par espèce à Candidate A pour respecter la règle *1 couleur = 1 élément* (`#5AFF50` Pisto, `#FFD73C` Cactus, `#FFD741` Tournesol, `#AF8255` Noix), mais avec un contraste cœur `#FFFFFF` étendu sur `0..0.28` de `ColorSequence` pour briller sur mobile `800×360`.
- **Sons exacts `AudioConfig.luau` :** `Shoot_Pea`, `Shoot_DoubleSnap`, `Shoot_Sun`, `Plant_TankFlex`, `Impact_Hit` (avec `audioPitchJitter = 0.08`, `Plot60`).
- **Paramètres Roblox précis :**
  - `MuzzleStar` (`ParticleEmitter`, `FB_MuzzleStar_4x4`) : `Grid4x4`, `OneShot`, `Lifetime = 0.11..0.15`, `Size = 0.72 -> 1.28`, `LightEmission = 0.88`.
  - `MuzzleNeedles` (`ParticleEmitter`, `SP_ShardDiamond`) : `Orientation = VelocityParallel`, `SpreadAngle = Vector2.new(22, 22)`, `Speed = 5.5..9.5`, `Lifetime = 0.09..0.15`, `Size = 0.26 -> 0`, `LightEmission = 0.90`.
  - `ImpactStar` (`ParticleEmitter`, `SP_ShockStarburst`) : `Lifetime = 0.10..0.13`, `Size = 0.95 -> 1.45 -> 0`, `Rotation = 0..360`, `LightEmission = 0.92`, `ZOffset = 0.7`.
  - `ImpactPop` (`ParticleEmitter`, `FB_PeaPop_4x4`) : `Grid4x4`, `OneShot`, `Lifetime = 0.18..0.28`, `Size = 1.05 -> 1.90`, `LightEmission = 0.80`.
  - `ImpactShards` (`ParticleEmitter`, `SP_ShardDiamond`) : `Orientation = VelocityParallel`, `Speed = 5..9`, `SpreadAngle = Vector2.new(135, 135)`, `Drag = 4.5`, `Size = 0.28 -> 0`, `LightEmission = 0.85`.
  - `Highlight` : **`0`**.

### Métadonnées Textures (Candidate B)
```json
[
  {
    "texture_key": "FB_MuzzleStar_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MuzzleStar_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.MuzzlePop (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 2, "size": "0.72 -> 1.28", "lifetime": "0.11..0.15", "lightEmission": 0.88 },
    "leger_settings": { "emitCount": 1, "size": "0.65 -> 1.15", "lifetime": "0.10..0.14", "lightEmission": 0.88 }
  },
  {
    "texture_key": "TR_CleanStreak",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_CleanStreak.png",
    "existing_vfxassets_ref": "VFXAssets.Trails.CleanStreak (remplacée)",
    "size": "256x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "lifetime": 0.17, "widthScale": "1.0 -> 0", "lightEmission": 0.72, "enabled": true },
    "leger_settings": { "lifetime": 0.13, "widthScale": "0.9 -> 0", "lightEmission": 0.72, "enabled": true }
  },
  {
    "texture_key": "FB_PeaPop_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.CartoonImpact (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 2, "size": "1.05 -> 1.90", "lifetime": "0.18..0.28", "lightEmission": 0.80 },
    "leger_settings": { "emitCount": 1, "size": "0.95 -> 1.71", "lifetime": "0.16..0.25", "lightEmission": 0.80 }
  },
  {
    "texture_key": "SP_ShardDiamond",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png",
    "existing_vfxassets_ref": "Nouvelle texture sprite combat (remplace carré blanc Roblox sur ImpactSparks/MuzzleSparks)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": "3 muzzle / 4 impact", "size": "0.28 -> 0", "lifetime": "0.09..0.26", "lightEmission": 0.88 },
    "leger_settings": { "emitCount": "1 muzzle / 2 impact", "size": "0.25 -> 0", "lifetime": "0.08..0.22", "lightEmission": 0.88 }
  },
  {
    "texture_key": "SP_ShockStarburst",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShockStarburst.png",
    "existing_vfxassets_ref": "Nouvelle texture sprite impact comic net",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "0.95 -> 1.45 -> 0", "lifetime": "0.10..0.13", "lightEmission": 0.92 },
    "leger_settings": { "emitCount": 1, "size": "0.85 -> 1.30 -> 0", "lifetime": "0.09..0.12", "lightEmission": 0.92 }
  }
]
```

---

## 5. Évaluation Multi-Agents (Concurrence M2)

### 5.1 Critique Zone par Zone
| Zone | Candidate A (`/10`) | Candidate B (`/10`) | Analyse détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source (`Muzzle`)** | `7.5/10` | **`9.2/10`** | **A** reste propre mais les `MuzzleSparks` sans texture restent des carrés Roblox par défaut. **B** remplace les carrés par `SP_ShardDiamond` orientés `VelocityParallel`, offrant une vraie lecture de direction comme `gw1-02`/`bfn-01`. |
| **(b) Projectile / Traînée** | `8.0/10` | **`9.0/10`** | **A** et **B** exploitent `TR_CleanStreak` sans couture ; **B** donne un cœur blanc `#FFFFFF` plus contrasté et une micro-douille sur `CactusTungTung` (coupée en `Léger`). |
| **(c) Sol / Anneau / Flaque** | `9.5/10` | **`9.5/10`** | Les deux respectent `0 ShockRing` sur `"H"`, gardant le terrain vert 100 % propre. |
| **(d) Popups / HUD** | `8.5/10` | **`9.0/10`** | Pas d'occlusion des boutons sur `800×360` ; chiffres de dégâts `UIScale` lisibles. |
| **(e) Arrière-plan / Ambiance** | `8.5/10` | **`9.0/10`** | Aucun halo envahissant ; le contraste cartoon reste net devant le décor et les parcelles voisines. |
| **Total moyen** | **8.4/10** | **9.14/10** | **Avantage net à B** pour la suppression totale des particules carrées sans texture et le punch de bouche directionnel. |

### 5.2 Juge Beauté / Fun
- **Candidate A :** `PASS` (propre mais un peu sage sur les étincelles carrées non texturées).
- **Candidate B :** `PASS` — *« Flash étoilé + aiguilles directionnelles `VelocityParallel` donnent immédiatement la sensation GW1/GW2 d'un tir nerveux et net, même à `800×360`, sans voler la vedette aux capacités spéciales. »*

### 5.3 Auditeur Technique (`800×360`, Budgets & Réseau)
- **Budgets `Élevé` vs `Léger` :**
  - `Élevé` : `5–6` particules totales par tir+impact (`<= 7`), `MAX_CONCURRENT_VFX = 120`, `MAX_ACTIVE_BILLBOARDS = 28`, `Highlight = 0`, `CameraShake = 0`.
  - `Léger` : `2–3` particules (`× 0.48`), taille `× 0.90`, douille Cactus coupée, `MAX_CONCURRENT_VFX = 60`, `MAX_ACTIVE_BILLBOARDS = 14`, `0` shake.
- **Réseau 20 joueurs :** `CombatVFXBatch` (`UnreliableRemoteEvent`), portée serveur `<= 95 st`, batch `0.06 s`, ~`32` octets par `"H"` → `< 0.15 Ko/s` en rafale standard (très en dessous du plafond `2 Ko/s`).
- **Risques identifiés :**
  1. *Risque :* Sur `CactusTungTung` (2 tirs rapides) ou `PistoSigma` sous Coup de Jus (`cadence ×2.2`), `MuzzleStar` pourrait se superposer si `Lifetime > 0.18 s`. **Mitigation :** plafonner `MuzzleStar.Lifetime <= 0.15 s` et laisser `tryAcquireBudget(false)` filtrer les dépassements.
  2. *Risque :* `VelocityParallel` mal orienté si le `ParticleEmitter` est sur une `Attachment` non tournée vers `+X`. **Mitigation :** orienter `att.Axis = Vector3.new(1, 0, 0)` (face plante `+X`).

### 5.4 Synthèse Critique/Juge & Plan d'Intégration Futur (NON appliqué — arbitrage en attente)
- **Statut arbitrage Coordinateur :** **En attente de décision (A vs B)** — l'audit relève l'exigence de ne laisser aucune particule sans texture (`SP_ShardDiamond` sur `MuzzleSparks`/`ImpactSparks`) et le respect strict de `0 ShockRing` sur `"H"`.
- **Plan d'intégration futur (non appliqué) :**
  1. `src/shared/VFXAssets.luau` : remplacer `MuzzlePop`, `CartoonImpact`, `CleanStreak` par les IDs de `FB_MuzzleStar_4x4`, `FB_PeaPop_4x4`, `TR_CleanStreak` et ajouter `VFXAssets.Sprites.ShardDiamond` + `ShockStarburst`.
  2. `src/shared/VFXConfig.luau` : unifier `SPECIES_VFX_PROFILES` et ajouter `shardSprite = "ShardDiamond"`.
  3. `src/client/modules/VFXManager.luau` : supprimer `SPECIES_VFX_STYLES` local (l.153–226), appliquer `SP_ShardDiamond` sur `MuzzleSparks` (l.1995) et `ImpactSparks` (l.869), et ajouter `SP_ShockStarburst` sur impact `"H"` en Mode `"B"`.
