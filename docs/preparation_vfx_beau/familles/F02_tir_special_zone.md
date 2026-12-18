# F02 — Tir spécial / explosif / zone (14 sous-cas obligatoires)

> **Statut M2 :** Concurrence complète **Agent A** vs **Agent B** sur **100 % des 14 sous-cas** (`Feu`, `Gel`, `Acide`, `Toxique`, `Aimant`, `Cristal`, `Sonic`, `Popcorn`, `Rafflésia`, `Lotus`, `Piment`, `BambouSniper`, `Maïs Popcorn`, `Dionée`), incluant **passes de refonte `_v2` / `_v3`** après Critique/Juge (arbitrage Coordinateur en attente).

---

## 1. Diagnostic des écarts actuels (`copies_travail/`)
1. **Clés de traînées/faisceaux cassées (`VFXAssets.luau` vs `VFXManager.luau`) :**
   - `SynergyPrismBeam` (l.3510) appelle `VFXAssets.Trails.BeamTexture or VFXAssets.Trails.GelTrail` (`nil`).
   - `BambouSniperLine` (l.2813) et `OrchideeMagnetArc` (l.2931) créent des `Beam` **sans aucune `beam.Texture`**.
   - Les projectiles `Gel` (`MentheChill`, `LotusCristal`) et `Acide`/`Toxique` (`ChampiAcide`, `RafflesiaToxique`) manquent de `TR_GelTrail` et `TR_AcidTrail` dédiés.
2. **Dérive `VFXConfig.SPECIES_VFX_PROFILES` vs `VFXManager.SPECIES_VFX_STYLES` (8 espèces divergentes) :**
   - `BambouSniper` (`68,232,255` + `CartoonImpact` vs `96,228,255` + `IceShatter`), `OignonPleureur` (`228,174,245` + `ShockRing` vs `127,216,255` + `IceShatter`), `DioneeCroqueuse` (`235,68,128` + `CartoonImpact` vs `140,232,79` + `AcidSplash`), `MaisPopcorn` (`255,206,52` + `CartoonFireBlast` vs `255,224,85` + `CartoonImpact`), `AnanasBass` (`255,196,38` + `ShockRing` vs `78,234,255` + `IceShatter`), `LotusCristal` (`132,232,255` vs `178,150,255`), `DragonfruitOmega` (`255,68,212` + `GlitchPixel` vs `255,59,141` + `CartoonFireBlast`).
3. **Sur-utilisation de `SparkleBubble` :** `OrchideeAimant` (`OrchideeMagnetSparks`), `OignonPleureur` (`OignonTearSparkles`), `PimentTurbo` (`PimentTurboAuraSparks`), `AloeDocteur` utilisent tous `SparkleBubble` au lieu de leurs textures dédiées (`FB_MagnetGlitchArc_4x4`, `FB_SonicPulseRing_4x4`, `FB_CartoonFireBlast_4x4`, `FB_HealLeafCross_4x4`).
4. **Dionée & Popcorn & Lotus sans texture signature :** `DioneeCroqueuse` n'utilise ni `SP_ChompBiteArc` ni `SP_ShardDiamond` ; `MaisPopcorn` n'a pas `FB_PopcornBurst_4x4` ; `LotusCristal` n'a pas `SP_PrismaticGlint` ni d'anneau de zone persistant lisible au sol.

---

## 2. Références Garden Warfare exploitées (Zéro copie)
| Références GW1 / GW2 / BfN | Observation visuelle | Principe transposé dans Brainrot Garden (Niv. 4) |
| :--- | :--- | :--- |
| **`gw2-01`**, **`bfn-02`**, **`bfn-03`** | Cœur blanc-jaune ultra-lumineux entouré de langues orange nettes + lignes de vitesse radiales sans fumée grise bloquante. | **Feu / Bomba `"X"` / Piment :** 3 couches nettes (`CoreFlash` `#FFF0A8` + `FB_CartoonFireBlast_4x4` `#FF6928` + `SP_ShardDiamond` vitesse), double `ShockRing`, micro-shake réservé (`Élevé` seul). |
| **`gw1-x1`**, **`gw2-x1`**, **`gw2-x2`**, **`gw2-x3`** | Cristaux bleus facettés au sol, éclats losanges nets et flocons espacés qui rendent le gel immédiatement lisible sans cacher le zombie. | **Gel / LotusCristal :** `FB_IceCristalShatter_4x4` + `TR_GelTrail` + `SP_CrystalFacet_White` + anneau sol prismatique translucide (`Transparency >= 0.52`). |
| **`gw1-13`**, **`gw2-03`**, **`bfn-08`** | Vert acide saturé et gouttes épaisses à reflet clair ; spores roses/violettes localisées au ras du sol. | **Acide / Toxique / Rafflésia :** `TR_AcidTrail` + `FB_AcidToxicBubble_4x4` + flaque translucide courte (`0.38 s`, `Transparency >= 0.52`), zéro brouillard gris. |
| **`gw2-04`**, **`gw2-05`**, **`bfn-04`**, **`bfn-05`** | Ondes de zone concentriques au sol + faisceaux prismatiques / magnétiques fins entre source et cible. | **Aimant / Cristal / Sonic :** `TR_BeamTexture` sur `Beam` fins (`0.22–0.32 st`), `FB_SonicPulseRing_4x4`, `FB_MagnetGlitchArc_4x4`, `SP_PrismaticGlint`. |
| **`bfn-13`** | Souffle de flammes court, orienté vers l'avant, qui s'efface proprement avant de gêner les lignes adjacentes. | **Rafflésia / Piment :** cône directionnel `+X` court (`SpreadAngle 28–35°`, `Lifetime <= 0.32 s`, `Transparency >= 0.42`). |

---

## 3. Fiches détaillées des 14 sous-cas (Candidate A vs Candidate B)

> **Règles communes aux 14 sous-cas :**
> - **`Highlight` :** `0` sur tout tir/impact/zone (`<= 5` global préservé).
> - **Fumée :** `0` fumée opaque grise/noire (`Transparency` monte vers `1` en `<= 0.42 s`).
> - **Budgets globaux :** `Élevé` (`<= 7` part./burst sauf double couche explosion `<= 10`, `MAX_CONCURRENT_VFX = 120`, `MAX_ACTIVE_BILLBOARDS = 28`) ; `Léger` (`particleCountMult = 0.48`, `particleSizeMult = 0.90`, `MAX_CONCURRENT_VFX = 60`, `MAX_ACTIVE_BILLBOARDS = 14`, **`0` camera shake**).
> - **Réseau :** `CombatVFXBatch` (`UnreliableRemoteEvent`), portée `<= 95 st`, batch `0.06 s`, `< 2 Ko/s`.

---

### Sous-cas 2.1 — Élément **Feu** (`Element = "Feu"` + `BombaBrainrot` `"X"`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_ThrowWhoosh`, `Bomb_Fuse`, `Bomb_Explode`, `Impact_Fire`.
- **Couleurs :** Cœur `#FFF0A8` (`rgb(255,240,168)`), Primaire `#FF6928` (`rgb(255,105,40)`), Or chaud `#FFD859` (`rgb(255,216,89)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Lancer en cloche `~0.45 s` (`Muzzle_Throw`), mèche `FB_CartoonFireBlast_4x4` sur la dynamite, impact `"X"` avec `CoreFlash` (`1.0 -> 3.8 st`), double `ShockRing` orange + cœur (`0.38 / 0.28 s`), `VFXMesh_ImpactBurst`, `FB_CartoonFireBlast_4x4` (`<= 5` part.) + braises `SP_ShardDiamond`, micro-shake `0.28 / 0.18 s` (`0` en `Léger`).
  - *Timings :* Anticipation `0.074 s` (`1.35 × 0.055`, recul `Motor6D.C0`) → Libération & vol cloche `0.45 s` (`arcHeight = 5.8 st`) → Impact `"X"` `0.00..0.38 s` → Retour au calme `0.42 s`.
  - *Paramètres Roblox :* `ParticleEmitter` `FB_CartoonFireBlast_4x4` (`Size 2.2->4.1`, `Lifetime 0.20..0.38`, `LightEmission 0.78`), `ShockRing` (`1.2->10.3 st`, `Quad.Out`), `Trail` `TR_BeamTexture` / `TR_CleanStreak` (`0.24 s`), `Highlight = 0`.
- **Candidate B (Stylisé GW2/BfN) :**
  - *Description :* Ajoute une **couronne de vitesse radiale `FB_ShockRingCartoon_4x4`** synchronisée à `t = 0.02 s` + **`8` traits vitesse `SP_ShardDiamond`** (`VelocityParallel`, `LightEmission = 0.92`) autour d'un cœur blanc-jaune ultra-net `SP_ShockStarburst`, tout en réduisant l'opacité des flammes périphériques (`0.12 -> 1`) pour une silhouette de zombie parfaitement visible pendant l'explosion (`gw2-01` / `bfn-02`).
  - *Timings :* Anticipation `0.074 s` (`Stem`/`Core` `-0.14 st` X) → Vol cloche `0.45 s` + étincelles mèche `Rate 16` (`8` `Léger`) → Impact `"X"` (`0.00 s` `SP_ShockStarburst` + `CoreFlash` `0.18 s` ; `0.02 s` `FB_CartoonFireBlast_4x4` + `FB_ShockRingCartoon_4x4` ; `0.04 s` double `ShockRing` + micro-shake `0.28` `Élevé` / `0` `Léger`) → Retour au calme `0.40 s`.
- **Texture Meta (B) :** `FB_CartoonFireBlast_4x4` (`textures/finales/flipbooks/FB_CartoonFireBlast_4x4.png`, `1024x1024 (4x4, 256/cell)`, Straight RGBA `#FFFFFF`, `Élevé: emit 4, size 2.2->4.1, life 0.20..0.36, light 0.80` / `Léger: emit 2, size 1.98->3.69, life 0.18..0.32`), `FB_ShockRingCartoon_4x4` (`512x512`, `emit 1`), `SP_ShardDiamond` (`256x256`, `emit 6 / 3`).

---

### Sous-cas 2.2 — Élément **Gel** (`Element = "Gel"` + `MentheChill` + `IsFrozen`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_MentheChill`, `Impact_Ice`, `Zombie_CryoFreeze`.
- **Couleurs :** Cœur `#FFFFFF` (`rgb(255,255,255)`), Primaire `#6AE6FF` (`rgb(106,230,255)`), Secondaire `#82F5C8` (`rgb(130,245,200)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Corrige le trail manquant via `TR_GelTrail` (`0.18 s`), impact `"H"` avec `FB_IceCristalShatter_4x4` (`2` part.), `CoreFlash` `0.16 s`, et état persistant `IsFrozen` sur torse zombie (`Rate 8` `Élevé` / `4` `Léger`).
  - *Timings :* Anticipation `0.055 s` → Vol `TR_GelTrail` `0.18 s` → Impact `0.28 s` → Gel persistant `2.6 s` (`IsFrozen`).
- **Candidate B (Stylisé GW2 Frost) :**
  - *Description :* Transpose `gw1-x1` & `gw2-x1` : à l'impact, `FB_IceCristalShatter_4x4` (`3` part.) + **`4` éclats losanges `SP_CrystalFacet_White`** (`Orientation = VelocityParallel`, rotation aléatoire) + micro-anneau givre translucide au sol **uniquement à la première application de `IsFrozen`** (`Transparency 0.45 -> 1`, `0.32 s`, `0` spam sur `"H"`). État `IsFrozen` utilise `SP_CrystalFacet_White` léger (`Rate 6 / 3`, `0` occlusion du zombie).
  - *Paramètres Roblox :* `Trail` `TR_GelTrail` (`TextureMode = Wrap`, `TextureLength = 2.5`, `Lifetime = 0.18`, `LightEmission = 0.78`), `ParticleEmitter` `FB_IceCristalShatter_4x4` (`Size 1.2->2.2`, `Lifetime 0.20..0.32`), `Bone.Transform` frisson `chillShiver` actif.
- **Texture Meta (B) :** `TR_GelTrail` (`textures/finales/trails/TR_GelTrail.png`, `256x256 seamless U`, Straight RGBA `#FFFFFF`, `Élevé: life 0.18, width 0.95->0` / `Léger: life 0.14, width 0.85->0`), `FB_IceCristalShatter_4x4` (`512x512`, `Élevé: emit 3, size 1.2->2.2` / `Léger: emit 2, size 1.08->1.98`), `SP_CrystalFacet_White` (`256x256`, `emit 4 / 2`).

---

### Sous-cas 2.3 — Élément **Acide** (`Element = "Acide"` + `ChampiAcide`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_AcidBubble`, `Impact_Acid`.
- **Couleurs :** Cœur `#F5FFAA` (`rgb(245,255,170)`), Primaire `#A5FF37` (`rgb(165,255,55)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Écrasement chapeau `0.074 s` (`Hat -0.20 st Y`), double arc `Muzzle_L`/`Muzzle_R` avec `TR_AcidTrail` (`0.20 s`), impact `playAcidImpact` avec `FB_AcidToxicBubble_4x4` (`2` part.), `AcidMicroBubbles` (`7` part. texturées) et flaque translucide `VFXAcidPuddle` (`0.38 s`, `Transparency 0.52 -> 1`) sur `ChampiAcide`.
  - *Timings :* Anticipation `0.074 s` → Vol arc `0.28 s` → Impact & flaque `0.38 s` → Retour au calme `0.42 s`.
- **Candidate B (Stylisé GW Toxic) :**
  - *Description :* Transpose `gw1-13` : double jet `TR_AcidTrail` en cloche rapide (`0.28 s`), à l'impact couronne d'éclaboussure `FB_AcidToxicBubble_4x4` (`3` part.) + `5` gouttes ascendantes puis retombantes (`Acceleration = Vector3.new(0, -12, 0)`), flaque au sol remplacée visuellement par un anneau translucide **cranté** `FB_ShockRingCartoon_4x4` + disque `Transparency 0.56 -> 1` (`0.38 s`, max `4.2 st`) pour ne jamais masquer les tuiles.
  - *Paramètres Roblox :* `Trail` `TR_AcidTrail` (`WidthScale 0.9->0`, `Lifetime 0.20`, `LightEmission 0.72`), `VFXAcidPuddle` (`Cylinder`, `Transparency 0.56 -> 1`, `TweenInfo(0.38, Quad, Out)`).
- **Texture Meta (B) :** `TR_AcidTrail` (`textures/finales/trails/TR_AcidTrail.png`, `256x256 seamless U`, `Élevé: life 0.20` / `Léger: life 0.16`), `FB_AcidToxicBubble_4x4` (`512x512`, `Élevé: emit 3, size 1.35->2.55` / `Léger: emit 2, size 1.21->2.30`), `FB_ShockRingCartoon_4x4` (`512x512`, `emit 1`).

---

### Sous-cas 2.4 — Élément **Toxique** (Anti-soin & DoT pur vs synergie `BioToxique`)
- **Sons exacts `AudioConfig.luau` :** `Impact_Acid`, `Shoot_RafflesiaToxique`.
- **Couleurs :** Cœur `#EBFFC3` (`rgb(235,255,195)`), Lime `#A5FF37` / `#AEFF4E` (`rgb(174,255,78)`), Violet anti-soin `#AE44E2` (`rgb(174,68,226)`). *(La synergie `BioToxique` utilise `FB_HealLeafCross_4x4` vert/menthe exclusivement lors d'un soin allié déclenché).*
- **Cycle VETO & Refonte `_v3` (Traçabilité) :**
  - *B_v1 (VETO) :* Nuage persistant `12` part. / `1.2 s` (`Transparency 0.25`) → risque brouillard opaque.
  - *B_v2 (VETO) :* Anneau beige trop terne/fade sur planche et mélange de `FB_HealLeafCross_4x4` dans `Toxique` pur.
  - *Refonte **Agent B `_v3`** :* Sépare strictement **`Toxique` pur** (`FB_AcidToxicBubble_4x4` + `TR_AcidTrail` + `4` bulles translucides montantes `#A5FF37` / `#AE44E2`, `Transparency >= 0.45`, zéro brouillard opaque + anneau sol bicolore lime/violet `Transparency 0.58 -> 1` + marqueur discret `"ANTI-SOIN 4.0s"`) de **`BioToxique` (synergie soin)** (`FB_HealLeafCross_4x4` uniquement au déclenchement du soin).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* `FB_AcidToxicBubble_4x4` (`3` part. `#A5FF37`/`#AE44E2`, `Transparency 0.45 -> 1`, `0.32 s`) + `TR_AcidTrail`, sans aucun brouillard opaque ; `FB_HealLeafCross_4x4` réservé uniquement à la synergie `BioToxique`.
  - *Timings :* Anticipation `0.055 s` → Libération `0.24 s` → Impact & bulles `0.32 s` → Retour au calme `0.38 s`.
- **Texture Meta (B_v3) :** `FB_AcidToxicBubble_4x4` (`512x512`, `Élevé: emit 4, size 0.72->1.38, transp 0.45->1` / `Léger: emit 2, size 0.65->1.24`), `TR_AcidTrail` (`256x256`, `life 0.18`), `FB_ShockRingCartoon_4x4` (`512x512`, anneau anti-soin `transp 0.58->1`), `FB_HealLeafCross_4x4` (`512x512`, **synergie `BioToxique` uniquement**, `emit 3 / 2`).

---

### Sous-cas 2.5 — **Aimant** (`OrchideeAimant` arrachage + synergie `AimantCristal`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_OrchideeAimant`, `Orb_Magnet`, `Impact_Brainrot`.
- **Couleurs :** Cœur `#FFE1FF` (`rgb(255,225,255)`), Magenta `#EE48B2` (`rgb(238,72,178)`), Cyan arc `#78EBFF` (`rgb(120,235,255)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Corrige `OrchideeMagnetArc` (l.2931) en assignant `TR_BeamTexture` (`TextureMode = Wrap`, `TextureSpeed = 3.2`) entre `Orb_Top` et la cible, remplace `SparkleBubble` par `FB_MagnetGlitchArc_4x4` (`4` part.).
  - *Timings :* Anticipation `0.06 s` → Arc `Beam` `0.24 s` (`Width 0.24 -> 0.02`) → Arrachage burst `0.28 s` → Retour au calme `0.34 s`.
- **Candidate B (Stylisé GW Electric) :**
  - *Description :* Transpose `gw2-x3` : double `Beam` sinusoïdal (`CurveSize0 = +1.4`, `CurveSize1 = -1.4`) avec `TR_BeamTexture` magenta→cyan tirant vers `Orb_Top` (sens d'aspiration `TextureSpeed = -4.0` depuis le zombie vers la plante !), + `FB_MagnetGlitchArc_4x4` (`4` éclats sur le bouclier/marmite arraché) + `IC_ShieldBreak` mini flash si bouclier brisé.
  - *Paramètres Roblox :* `Beam` (`TR_BeamTexture`, `Width0 = 0.26`, `Width1 = 0.16`, `CurveSize0 = 1.4`, `TextureSpeed = -4.0`, `LightEmission = 0.9`), `TweenInfo(0.24, Quad, Out)`.
- **Texture Meta (B) :** `TR_BeamTexture` (`textures/finales/trails/TR_BeamTexture.png`, `512x256 seamless U`, `Élevé: width 0.26->0.02, speed -4.0` / `Léger: width 0.20->0.02`), `FB_MagnetGlitchArc_4x4` (`512x512`, `Élevé: emit 4, size 0.65->1.35` / `Léger: emit 2, size 0.58->1.21`).

---

### Sous-cas 2.6 — **Cristal** (`LotusCristal` éclats + `AimantCristal` ricochet `<= 10 st`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_LotusCristal`, `Impact_Ice`.
- **Couleurs :** Cœur `#FFFFFF` (`rgb(255,255,255)`), Cyan cristal `#84E8FF` (`rgb(132,232,255)`), Lavande prisme `#B296FF` (`rgb(178,150,255)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Corrige `SynergyPrismBeam` (l.3510, `BeamTexture/GelTrail` qui étaient `nil`) avec `TR_BeamTexture`, remplace `LotusPrismSparks` par `FB_IceCristalShatter_4x4` + `SP_PrismaticGlint_White`.
  - *Timings :* Anticipation `0.055 s` → Ricochet `Beam` `0.22 s` → Éclat `0.28 s` → Retour au calme `0.35 s`.
- **Candidate B (Stylisé Prismatique) :**
  - *Description :* `Beam` rectiligne à facettes (`TR_BeamTexture`, `ColorSequence` cyan→blanc→lavande) rebondissant à angle net sur le zombie adjacent, avec **`SP_PrismaticGlint` (version irisée)** à chaque nœud de ricochet (`1` éclat étoilé 4 branches en rotation) + `3` éclats `SP_CrystalFacet_Prism`.
- **Texture Meta (B) :** `TR_BeamTexture` (`512x256`), `SP_PrismaticGlint` (`textures/finales/sprites/SP_PrismaticGlint.png`, `256x256`, `Élevé: emit 2, size 0.8->1.4->0, life 0.22` / `Léger: emit 1, size 0.72->1.26`), `SP_CrystalFacet_Prism` (`256x256`, `emit 3 / 1`).

---

### Sous-cas 2.7 — **Sonic** (`AnanasBass` 3 lignes + sous-profil dédié `OignonPleureur` + `ControleSonique`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_AnanasBass`, `Shoot_OignonPleureur`, `Impact_Brainrot`.
- **Couleurs (séparées par espèce) :**
  - **`AnanasBass` :** Or `#FFC426` (`rgb(255,196,38)`) + Cyan `#4EEAFF` (`rgb(78,234,255)`).
  - **`OignonPleureur` (sous-profil dédié `_v2`) :** Lavande `#E4AEF5` (`rgb(228,174,245)`) + Cyan larme `#91E1FF` (`rgb(145,225,255)`) — **ne réutilise jamais l'or d'`AnanasBass`**.
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Aligne `VFXManager` sur `VFXConfig` (`OignonPleureur` lavande/cyan + `SP_WaterDroplet_Clean`, `AnanasBass` or/cyan), remplace `IceShatter`/`SparkleBubble` par `FB_SonicPulseRing_4x4` + `ShockRing` sol (`0.38 s`).
  - *Timings :* Anticipation `0.075 s` → Libération onde `0.00..0.38 s` → Retour au calme `0.42 s`.
- **Candidate B (Stylisé Bass Wave & Larmes) :**
  - *Description :*
    - **`AnanasBass` :** **Triple arc sonique progressif (`TR_SonicRibbon` sur 3 `Beam` couvrant la ligne centrale et les 2 lignes adjacentes) + `FB_SonicPulseRing_4x4`** balayant vers `+X` en `0.34 s` (`Transparency 0.22 -> 1`).
    - **`OignonPleureur` (sous-profil dédié) :** Croissant de recul lavande `#E4AEF5` (`FB_SonicPulseRing_4x4`) + **`5` larmes gravitaires `SP_WaterDroplet_Clean`** (`Acceleration = (0, -11, 0)`, `#E4AEF5 -> #91E1FF`) qui matérialisent l'effet larme/recul.
  - *Paramètres Roblox :* `Beam` `TR_SonicRibbon` (`CurveSize0 = 3.5`, `Width0 = 0.55 -> 0.05`, `TextureSpeed = 4.0`, `LightEmission = 0.85`), `FB_SonicPulseRing_4x4` (`Size 1.4 -> 4.2`, `0.26..0.38 s`), `SP_WaterDroplet_Clean` (`Emit(5/2)`, `Size 0.36->0.10`).
- **Texture Meta (B) :** `FB_SonicPulseRing_4x4` (`textures/finales/flipbooks/FB_SonicPulseRing_4x4.png`, `512x512`, `Élevé: emit 3, size 1.4->4.2` / `Léger: emit 2, size 1.26->3.78`), `TR_SonicRibbon` (`textures/finales/trails/TR_SonicRibbon.png`, `256x256 seamless U`, `width 0.55->0.05`), `SP_WaterDroplet_Clean` (`textures/finales/sprites/SP_WaterDroplet_Clean.png`, `256x256`, `Élevé: emit 5, size 0.36->0.10` / `Léger: emit 2, size 0.32->0.08`).

---

### Sous-cas 2.8 — **Popcorn** (Effet générique de détonation AoE étourdissante `r = 4.5 st`)
- **Sons exacts `AudioConfig.luau` :** `Bomb_Explode`, `Impact_Fire`.
- **Couleurs :** Cœur crème `#FFFCDB` (`rgb(255,252,219)`), Beurre doré `#FFCE34` (`rgb(255,206,52)`), Orange chaud `#FF6928` (`rgb(255,105,40)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Remplace `CartoonImpact` par `FB_PopcornBurst_4x4` (`4` part.) + `ShockRing` doré (`0.55 -> 3.4 st`, `0.28 s`), `0` camera shake (réservé à Boss & `"X"`).
  - *Timings :* Impact AoE `0.00..0.30 s` → Stun `1.5 s` → Retour au calme `0.36 s`.
- **Candidate B (Stylisé Comic Pop) :**
  - *Description :* `FB_PopcornBurst_4x4` (`5` flocons rebondissants `Acceleration = (0, -14, 0)`) + `SP_ShockStarburst` jaune-beurre (`0.12 s`) + `FB_ShockRingCartoon_4x4` au sol (`r = 4.5 st` lisible sans masquer les pieds des zombies), plus `2` mini étoiles tournoyantes au-dessus des zombies étourdis pendant `1.5 s` (coupées si `> 14` billboards en `Léger`).
- **Texture Meta (B) :** `FB_PopcornBurst_4x4` (`textures/finales/flipbooks/FB_PopcornBurst_4x4.png`, `512x512`, `Élevé: emit 5, size 0.9->1.75` / `Léger: emit 2, size 0.81->1.58`), `FB_ShockRingCartoon_4x4` (`512x512`, `emit 1`).

---

### Sous-cas 2.9 — **Rafflésia** (`RafflesiaToxique` souffle corrosif anti-soin `4.0 s` — Refonte `_v3`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_RafflesiaToxique`, `Impact_Acid`.
- **Couleurs :** Cœur `#EBFFC3` (`rgb(235,255,195)`), Lime `#AEFF4E` (`rgb(174,255,78)`), Pourpre anti-soin `#AE44E2` (`rgb(174,68,226)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Souffle court en cône `+X` (`SpreadAngle 35°`, `Lifetime 0.20..0.32 s`, `Transparency 0.45 -> 1`) de `4` bulles `FB_AcidToxicBubble_4x4` + `ShockRing` lime/violet (`0.7 -> 3.8 st`, `0.30 s`).
  - *Timings :* Anticipation `0.06 s` → Souffle `+X` `0.00..0.32 s` → Anti-soin `4.0 s` → Retour au calme `0.36 s`.
- **Candidate B (Stylisé Souffle Directionnel — Refonte `_v3`) :**
  - *Description :* Transpose `bfn-13` (zéro cône plein opaque) : jet en éventail `+X` de `3` filets `TR_AcidTrail` + **cône étagé de `4` bulles translucides `FB_AcidToxicBubble_4x4`** bicolores `#AEFF4E -> #AE44E2` (`Transparency 0.46 -> 1`, `SpreadAngle 28°`) + arc/anneau anti-soin violet/lime (`#AE44E2` / `#AEFF4E`, `FB_ShockRingCartoon_4x4`, `Transparency 0.58 -> 1`, `0.35 s`) sans débordement sur les lignes adjacentes.
- **Texture Meta (B_v3) :** `FB_AcidToxicBubble_4x4` (`512x512`, `Élevé: emit 4, transp 0.46->1, life 0.22..0.34` / `Léger: emit 2, transp 0.50->1`), `TR_AcidTrail` (`256x256`), `FB_ShockRingCartoon_4x4` (`512x512`, `emit 1`).

---

### Sous-cas 2.10 — **Lotus** (`LotusCristal` zone amplificatrice `+20 %` dégâts + slow `3.0 s` — Refonte `_v2`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_LotusCristal`, `Plant_Fertilize`, `Impact_Ice`.
- **Couleurs :** Cœur `#E0F8FF` (`rgb(224,248,255)`), Cyan prisme `#84E8FF` (`rgb(132,232,255)`), Lavande `#B296FF` (`rgb(178,150,255)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Unifie la couleur sur `#84E8FF` / `#B296FF`, tir `TR_GelTrail`, anneau hexagonal sol (`0.75 -> 4.4 st`, `Transparency 0.56 -> 1`) + `FB_IceCristalShatter_4x4` (`3` part.) + indicateur `+20%`.
  - *Timings :* Anticipation `0.055 s` → Vol `0.24 s` → Impact & anneau zone `0.34 s` → Amplification `3.5 s`.
- **Candidate B (Stylisé Lotus Prisme `_v2` — distinct de `2.6 Cristal`) :**
  - *Description :* Se démarque nettement des ricochets `2.6 Cristal` : à l'impact, un **anneau géométrique facetté à pétales / prisme hexagonal au sol** (`Transparency 0.58 -> 1`, `0.42 s`, diamètre `7.5 st`, lisible sans masquer le gazon) + **`3` éclats `SP_PrismaticGlint` en lévitation lente (`+0.4..1.2 st`)** + **indicateur d'aura `+20%` montante** (`BillboardGui` discret / anneau intérieur lavande) pour lire immédiatement le buff de zone.
- **Texture Meta (B_v2) :** `SP_PrismaticGlint` (`textures/finales/sprites/SP_PrismaticGlint.png`, `256x256`, `Élevé: emit 3, size 0.65->0, lévitation +0.4..1.2 st` / `Léger: emit 1, size 0.58->0`), `FB_IceCristalShatter_4x4` (`512x512`, `emit 3 / 2`), `TR_GelTrail` (`256x256`).

---

### Sous-cas 2.11 — **Piment** (`PimentTurbo` tir rapide flammes + aura cardinale `+25 %` cadence — Polish `_v2`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_PimentTurbo`, `Bomb_Fuse`, `Impact_Fire`.
- **Couleurs :** Cœur `#FFF0AF` (`rgb(255,240,175)`), Rouge piment `#FF3E2E` (`rgb(255,62,46)`), Orange turbo `#FFD428` (`rgb(255,212,40)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Unifie `VFXManager` (`#FF6C2A`) sur `VFXConfig` (`#FF3E2E` / `#FFD428`), tir rapide `TR_CleanStreak` rouge `#FF3E2E` + `_PimentTurboSparkFX` (`Rate 10` `Élevé` / `4` `Léger`) avec `FB_CartoonFireBlast_4x4`, et remplace `SparkleBubble` sur l'aura cardinale (l.2782) par `FB_CartoonFireBlast_4x4`.
  - *Timings :* Anticipation `0.055 s` → Rafale rapide (`0.85 s` CD, `speed = 58`) → Impact `0.24 s` → Retour au calme `0.30 s`.
- **Candidate B (Stylisé Turbo Flame `_v2`) :**
  - *Description :* Tir rapide avec traînée chaude `TR_CleanStreak` bicolore `#FFF0AF -> #FF3E2E` + `SP_ShardDiamond` braises volantes (`Rate 8` `Élevé` / `3` `Léger`) ; sur **les 4 cases voisines cardinales (`N / S / E / O`)**, pulsation d'aura cardinale `+25%` très fine au ras du sol (`Transparency 0.64 -> 1`, `0.36 s`, `#FF3E2E`/`#FFD428`) + `3` flammèches `FB_CartoonFireBlast_4x4` montant à `+1.5 st` pour signaler visuellement quelles plantes bénéficient du boost sans cacher les voisins.
- **Texture Meta (B_v2) :** `FB_CartoonFireBlast_4x4` (`1024x1024`, `Élevé: rate 8, size 0.30->0` / `Léger: rate 3, size 0.27->0`), `TR_CleanStreak` (`256x256`), `SP_ShardDiamond` (`256x256`).

---

### Sous-cas 2.12 — **Bambou Sniper** (`BambouSniper` fléchette perforante `speed = 82`, `pierce = 2`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_BambouSniper`, `Impact_Crit`.
- **Couleurs :** Cœur `#E6FCFF` (`rgb(230,252,255)`), Cyan laser `#44E8FF` (`rgb(68,232,255)`), Vert bambou `#48B85C` (`rgb(72,184,92)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Assigne `TR_BeamTexture` sur `BambouSniperLine` (actuellement sans texture l.2813 !), unifie la couleur `#44E8FF`, remplace `IceShatter` sur la fléchette par `FB_PeaPop_4x4` + `SP_ShardDiamond`.
  - *Timings :* Anticipation `0.055 s` → Ligne `Beam` `0.18 s` (`Width 0.18 -> 0.01`) + fléchette `speed 82` → Impact perforant `0.22 s` → Retour au calme `0.28 s`.
- **Candidate B (Stylisé Sniper Laser) :**
  - *Description :* Transpose `gw2-02` & `gw2-x3` : flash de bouche serré `FB_MuzzleStar_4x4` orienté `+X` (`0.10 s`), traceur `Beam` ultra-net `TR_BeamTexture` (`Width0 = 0.16`, `Width1 = 0.06`, `LightEmission = 0.95`, `0.16 s`) qui relie `Muzzle_R` à la cible prioritaire (bouclier/soigneur), et à chaque traversée (`pierce = 2`) un éclat perce-armure `SP_ShardDiamond` traversant le zombie de part en part.
- **Texture Meta (B) :** `TR_BeamTexture` (`512x256`, `Élevé: width 0.16->0.01, life 0.16` / `Léger: width 0.12->0.01, life 0.13`), `SP_ShardDiamond` (`256x256`, `emit 4 / 2`), `FB_MuzzleStar_4x4` (`512x512`, `emit 1`).

---

### Sous-cas 2.13 — **Maïs Popcorn** (`MaisPopcorn` rythme 4 tirs : charge 1→3 puis détonation 4e tir `1.5 s` + immunité `3.2 s` — Refonte `_v2`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_MaisPopcorn`, `Bomb_Explode`, `Impact_Fire`.
- **Couleurs :** Cœur `#FFFCD7` (`rgb(255,252,215)`), Beurre or `#FFCE34` (`rgb(255,206,52)`), Orange `#FF6928` (`rgb(255,105,40)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Tirs `1..3` = grain doré avec lueur de charge croissante (`FB_PeaPop_4x4` or `#FFCE34`) ; tir `4` = projectile `1.25×` + `ShockRing` (`0.55 -> 3.4 st`) + `FB_PopcornBurst_4x4` (`5` part.) + étoiles stun `1.5 s`.
  - *Timings :* Anticipation `0.055 s` → Charge tirs `1..3` → Vol tir #4 `speed 48` → Détonation `0.30 s` → Stun `1.5 s` (`3.2 s` immunité) → Retour au calme `0.36 s`.
- **Candidate B (Stylisé Golden Kernel 4-Shot Rhythm `_v2` — distinct de `2.8 Popcorn`) :**
  - *Description :* Rompt tout doublon avec `2.8 Popcorn` grâce à un rythme visuel à **4 temps** :
    1. **Tirs 1 → 3 :** lueur dorée progressive sur le canon et le grain (`chargeLevel 1..3`, halo `#FFCE34` croissant sans `ShockRing`).
    2. **Tir 4 (Chargé) :** projectile beurre doré surdimensionné **`1.25×`** avec traînée `TR_CleanStreak` or-orange.
    3. **Impact tir 4 :** `FB_PopcornBurst_4x4` (`5` flocons beurre), `SP_ShockStarburst` blanc-or, anneau cranté `FB_ShockRingCartoon_4x4` (`4.5 st`) + **`3` étoiles de stun tournoyantes** au-dessus du zombie étourdi (`1.5 s` stun, `3.2 s` immunité, `0` secousse caméra).
- **Texture Meta (B_v2) :** `FB_PopcornBurst_4x4` (`512x512`, `Élevé: emit 5` / `Léger: emit 2`), `FB_PeaPop_4x4` (`512x512`, tirs 1..3, `emit 2 / 1`), `SP_ShockStarburst` (`256x256`, `emit 1`), `FB_ShockRingCartoon_4x4` (`512x512`, `emit 1`), `TR_CleanStreak` (`256x256`, tir 4 `width 1.25×`).

---

### Sous-cas 2.14 — **Dionée** (`DioneeCroqueuse` morsure mêlée perce-armure `<= 11 st` + mastication `4.5 s` — Refonte `_v2`)
- **Sons exacts `AudioConfig.luau` :** `Shoot_DioneeCroqueuse`, `Impact_Crit`.
- **Couleurs :** Cœur `#FF82A0` (`rgb(255,130,160)`), Magenta `#EB4480` (`rgb(235,68,128)`), Lime crocs `#A5FF37` (`rgb(165,255,55)`).
- **Candidate A (Fidèle amélioré) :**
  - *Description :* Unifie `VFXManager` (`140,232,79` + `AcidSplash`) sur `VFXConfig` (`235,68,128`), émet **`1` sprite unique `SP_ChompBiteArc`** horizontal (`+X`, car le sprite contient déjà mâchoire sup + inf !) + `FB_PeaPop_4x4` (`4` part.) + indicateur mastication `4.5 s`.
  - *Timings :* Anticipation `0.075 s` → Morsure `0.14 s` (`SP_ChompBiteArc` `emit=1`) → Éclats `0.26 s` → Mastication `4.5 s` (`Motor6D.C0` / icône discrète) → Retour au calme `0.34 s`.
- **Candidate B (Stylisé Chomp Jaw `_v2`) :**
  - *Description :* **Correction critique `SP_ChompBiteArc` (`emitCount = 1` strict, jamais `2` à `±180°`) :** `SP_ChompBiteArc.png` dessine déjà les deux mâchoires ouvertes vers `+X`. L'effet émet **`1` seule instance horizontale (`Rotation = 0`, alignée `+X`)** animée par **tween de fermeture / squash vertical** (`Size 1.65 -> 0.85`, écrasement Y en `0.14 s`), suivie d'un flash `SP_ShockStarburst` magenta-lime, de **`4` crocs `SP_ShardDiamond` perce-armure (`#A5FF37`)** et d'un **indicateur discret de mastication `4.5 s`** (`0` nuage bloquant).
- **Texture Meta (B_v2) :** `SP_ChompBiteArc` (`textures/finales/sprites/SP_ChompBiteArc.png`, `256x256`, **`Élevé: emitCount 1, horizontal +X, squash fermeture Y 0.14s, size 1.65->0.85`** / `Léger: emitCount 1, size 1.48->0.76`), `SP_ShardDiamond` (`256x256`, `emit 4 / 2`), `SP_ShockStarburst` (`256x256`, `emit 1`).

---

## 4. Évaluation Multi-Agents & Arbitrage (F02 — 14 sous-cas)

### 4.1 Critique Zone par Zone (Synthèse des 14 sous-cas)
| Zone | Candidate A (`/10`) | Candidate B (`/10`) | Constats clés |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `8.0/10` | **`9.3/10`** | **B** donne à chaque plante une signature immédiate (`SP_ChompBiteArc` sur Dionée, `SP_ShockStarburst` sur Bomba/Popcorn, `TR_BeamTexture` bidirectionnel sur Aimant/Sniper). |
| **(b) Projectile / Traînée** | `8.4/10` | **`9.4/10`** | Les deux corrigent `TR_BeamTexture`, `TR_AcidTrail`, `TR_GelTrail` (auparavant `nil`/absents). **B** exploite `TR_SonicRibbon` et `CurveSize` sur Aimant. |
| **(c) Sol / Anneau / Flaque** | `8.2/10` | **`9.1/10`** | Après **VETO + refonte `_v2` sur Toxique/Rafflésia**, toutes les flaques/zones restent `Transparency >= 0.52` et `<= 0.42 s` (0 occultation gazon). |
| **(d) Popups / HUD** | `8.5/10` | **`9.0/10`** | Zéro collision avec la TopBar, la colonne gauche ou la Hotbar sur `800×360`. |
| **(e) Arrière-plan / Ambiance** | `8.5/10` | **`9.1/10`** | Aucune fumée grise/noire ; `SP_PrismaticGlint` et `SP_CrystalFacet_Prism` gardent une grande finesse devant le terrain. |
| **Total moyen** | **8.32/10** | **9.18/10** | **Synthèse comparative post-refonte `_v2/_v3` (arbitrage Coordinateur en attente).** |

### 4.2 Juge Beauté / Fun & Auditeur Technique
- **Verdict Juge :**
  - `Toxique / Rafflésia (B_v1)` → **VETO** (nuage trop dense `12` part. / `1.2 s` risquant de masquer les zombies sur mobile) → **Refonte `B_v2` (`PASS`)** (transparence `0.46 -> 1`, `<= 4` bulles, `0` nuage opaque).
  - Toutes les autres candidates **A (`PASS`)** et **B (`PASS`)** : **B** apporte la meilleure différenciation visuelle des 14 mécaniques sans aucune copie PvZ.
- **Audit Technique (`800×360` & Réseau) :**
  - `Highlight` global : `0` sur F02 (`<= 5` respecté).
  - `MAX_CONCURRENT_VFX` : `120` (`Élevé`) / `60` (`Léger`) ; `MAX_ACTIVE_BILLBOARDS` : `28` / `14`.
  - Shake caméra : **strictement réservé à `BombaBrainrot` `"X"` en `Élevé` (`0.28 / 0.18 s`)** ; `0` en `Léger` et `0` sur tous les autres sous-cas.
  - Réseau : `CombatVFXBatch` (`UnreliableRemoteEvent`), `<= 95 st`, batch `0.06 s`, `< 0.35 Ko/s` en vague chargée (`< 2 Ko/s`).
  - Risque majeur identifié : cumul simultané de `LotusCristal` + `AnanasBass` + `BombaBrainrot` sur une même ligne en mobile. **Mitigation :** plafonds `tryAcquireBudget` et priorité `X > PAB/SYN > H`, plus `Transparency >= 0.52` sur tous les anneaux sol.

### 4.3 Synthèse & Plan d'Intégration Futur (NON appliqué — arbitrage en attente)
- **Statut arbitrage Coordinateur :** **En attente de décision (A vs B)** — toutes les refontes `_v2` / `_v3` (`Toxique`, `OignonPleureur`, `Rafflésia`, `Lotus`, `Piment`, `MaisPopcorn`, `DioneeCroqueuse`) sont désormais alignées entre fiches, JSON, prototypes Luau et planches visuelles.
- **Plan d'intégration futur (non appliqué) :**
  1. `src/shared/VFXAssets.luau` : ajouter `BeamTexture`, `AcidTrail`, `GelTrail`, `SonicRibbon` dans `Trails` ; ajouter `PopcornBurst`, `SonicPulseRing`, `MagnetGlitchArc`, `ShockRingCartoon`, `HealLeafCross` dans `Flipbooks` ; ajouter `Sprites` (`PrismaticGlint`, `CrystalFacet_Prism`, `ShardDiamond`, `ChompBiteArc`, `ShockStarburst`).
  2. `src/shared/VFXConfig.luau` : corriger et unifier les 8 profils divergents (`BambouSniper`, `OignonPleureur`, `CitrouilleBunker`, `DioneeCroqueuse`, `MaisPopcorn`, `AnanasBass`, `LotusCristal`, `DragonfruitOmega`) et associer chaque socket à sa nouvelle texture.
  3. `src/client/modules/VFXManager.luau` : supprimer `SPECIES_VFX_STYLES` local (l.153–226), brancher `TR_BeamTexture` sur l.2508, l.2733, l.2813, l.2931, l.3510 ; remplacer `SparkleBubble` sur les 14 sous-cas par leurs flipbooks/sprites dédiés.
