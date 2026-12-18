# Index des Storyboards & Table de Correspondance Exacte (`M2A`)

> **Statut :** ✅ **COMPLET & VÉRIFIÉ VISUELLEMENT** (11 planches finales + 3 planches rejetées/veto + 11 prompts Nano Banana 3 + 3 prompts rejetés).  
> **Scripts déterministes :**
> - Rendu Blender 5.3.1 headless (sur `copies_ref/rigs/` uniquement) : [render_storyboard_poses.py](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/scripts/render_storyboard_poses.py)
> - Composition & annotations `.NET System.Drawing` (`1600×900`) : [compose_storyboard_sheets.ps1](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/scripts/compose_storyboard_sheets.ps1)

---

## 1. Inventaire Complet des Livrables Storyboards

### 1.1 Planches Finales (`storyboards/planches_finales/*.png` — `1600×900`, Mobile `800×360 OK`)
| ID | Fichier PNG | Sujet & Architecture | Références GW transposées (0 copie PvZ) | Prompt NB3 associé |
| :--- | :--- | :--- | :--- | :--- |
| **SB_01** | [SB_01_RafflesiaToxique.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_01_RafflesiaToxique.png) | `RafflesiaToxique` — 6 organes `Motor6D.C0` | `gw1-07`, `bfn-37`, `bfn-38`, `bfn-46`, `bfn-51` | [SB_01_RafflesiaToxique.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_01_RafflesiaToxique.md) |
| **SB_02** | [SB_02_PimentTurbo.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_02_PimentTurbo.png) | `PimentTurbo` — 6 organes `Motor6D.C0` | `gw2-17`, `gw2-19`, `gw2-21`, `bfn-36`, `bfn-40` | [SB_02_PimentTurbo.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_02_PimentTurbo.md) |
| **SB_03** | [SB_03_BambouSniper.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_03_BambouSniper.png) | `BambouSniper` — `Limbs` armés (`Muzzle_R`) + `35% Stem` | `gw1-03`, `gw2-20`, `gw2-26`, `bfn-42` | [SB_03_BambouSniper.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_03_BambouSniper.md) |
| **SB_04** | [SB_04_DioneeCroqueuse.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_04_DioneeCroqueuse.png) | `DioneeCroqueuse` — Morsure mêlée `4.5 s` (C-curve) | `gw1-03`, `gw1-07`, `gw1-09`, `gw2-18`, `bfn-37` | [SB_04_DioneeCroqueuse.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_04_DioneeCroqueuse.md) |
| **SB_05** | [SB_05_MaisPopcorn.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_05_MaisPopcorn.png) | `MaisPopcorn` — `LOCKED_HEAD_SPECIES` + Akimbo `L/R` | `gw1-02`, `gw2-20`, `gw2-29`, `bfn-34` | [SB_05_MaisPopcorn.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_05_MaisPopcorn.md) |
| **SB_06** | [SB_06_LotusCristal.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_06_LotusCristal.png) | `LotusCristal` — Lévitation en S & ouverture radiale | `gw1-04`, `gw1-05`, `gw2-22`, `gw2-23`, `bfn-47` | [SB_06_LotusCristal.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_06_LotusCristal.md) |
| **SB_07** | [SB_07_ZombieBasique.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_07_ZombieBasique.png) | `ZombieBasique` — `17` os `Bone.Transform` (`Mesh_Body` continu) | `gw1-10`, `gw1-11`, `gw1-09`, `bfn-37`, `bfn-45` | [SB_07_ZombieBasique.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_07_ZombieBasique.md) |
| **SB_08** | [SB_08_HerbesCriardes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_08_HerbesCriardes.png) | `Paniquille` — `6` états Herbes criardes + invariant `0.0000 st` | `bfn-35`, `bfn-40`, `bfn-46`, `bfn-48`, `gw2-17` | [SB_08_HerbesCriardes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_08_HerbesCriardes.md) |
| **SB_09** | [SB_09_Labo_Greffe_Hybride.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_09_Labo_Greffe_Hybride.png) | Labo 3D : Vue éclatée, Greffe & Naissance Hybride (`ViewportFrame`) | `gw1-13`, `gw1-14`, `gw2-27`, `gw2-29` | [SB_09_Labo_Greffe_Hybride.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_09_Labo_Greffe_Hybride.md) |
| **SB_10** | [SB_10_BossStomp_CoupDeJus_Orbes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_10_BossStomp_CoupDeJus_Orbes.png) | Moments Spéciaux : Coup de Jus `4 s`, `ZombieBoss` Stomp & Orbes | `gw1-05`, `gw2-21`, `gw2-25`, `gw2-32`, `bfn-39`, `bfn-50`, `bfn-51` | [SB_10_BossStomp_CoupDeJus_Orbes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_10_BossStomp_CoupDeJus_Orbes.md) |
| **SB_11** | [SB_11_FrutigerAero_Variantes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_11_FrutigerAero_Variantes.png) | Variantes futures *Frutiger Aero* (mêmes rigs `Motor6D.C0`) | `gw2-19`, `gw2-22`, `gw2-33`, `bfn-47` | [SB_11_FrutigerAero_Variantes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_11_FrutigerAero_Variantes.md) |

### 1.2 Versions Rejetées / Veto Archivées (`storyboards/versions_rejetees/*.png`)
| ID | Fichier PNG | Motif du Veto (Juge / Critique / Technique / Charte) | Planche approuvée de remplacement |
| :--- | :--- | :--- | :--- |
| **REJET_01** | [REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png) | Idle statue à `0°`, tir sans anticipation (`0.000 s`), `Model:ScaleTo()` à 60 FPS cassant les `Motor6D`, `Hat` non retardé. | `SB_01_RafflesiaToxique.png` |
| **REJET_02** | [REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png) | Dérive `Head` (lunettes `MaisPopcorn` décollées), fumée grise opaque + `ShockRing` sur tir normal (`800×360` bloqué), coup sec sans arc en C, flash blanc `(1,1,1)`. | `SB_04` & `SB_05` |
| **REJET_03** | [REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png) | Idle/Walk robot symétrique sans flexion genoux, flash blanc + `Highlight`, disparition sèche sans `ZDeath` ni shrink-pop `0.18 s`. | `SB_07_ZombieBasique.png` |

### 1.3 Archive Prompts Nano Banana 3 & Rejets
- **Manifest batch JSON :** [prompts_manifest.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/prompts_manifest.json) (`11` entrées prêtes pour `image-generator`).
- **Prompts brouillons rejetés :**
  - [REJET_PROMPT_01_Copie_PvZ_Directe.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_01_Copie_PvZ_Directe.md)
  - [REJET_PROMPT_02_Surcharge_VFX_Illisible_Mobile.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_02_Surcharge_VFX_Illisible_Mobile.md)
  - [REJET_PROMPT_03_Poses_Statiques_Statue.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_03_Poses_Statiques_Statue.md)

---

## 2. Table de Correspondance Exacte : Panneaux → `Motor6D.C0` / `Bone.Transform` / `TweenInfo`

> **Conventions de conversion Blender → Roblox (`animate_pilot_7_rework.py` & `animate_zombies_v1.py`) :**
> - **Plantes (`Motor6D.C0`) :** `SCALE_TO_STUDS = 1 / 0.28 = 3.57143`. Dans Blender `(+X avant, -Y droite, +Z haut)` → Roblox `(+X avant, +Y haut, -Z droite)`. Exécuté exclusivement via **`Joint.C0 = baseC0[slot] * finalCF`** (`Joint.Transform = CFrame.identity`, **zéro `Model:ScaleTo()`** à 60 FPS). `Head` reste verrouillé sur `Core` (`CFrame.identity`) lorsque `LOCKED_HEAD_SPECIES[sp] == true`, et `Hat` applique le lissage déphasé `hatFollowThroughLag = 1.00` (`0.035 s`).
> - **Zombies (`Bone.Transform`, 17 os) :** Avant = `-X`, Haut = `+Y`, Droite = `-Z`. Formule exacte : `Bone.Transform = CFrame.new(Q:VectorToObjectSpace(Vector3.new(-fwdStuds, upStuds, -rightStuds))) * (QInv * R_model * Q)` où `R_model = CFrame.fromAxisAngle(AXIS_UP, yaw) * CFrame.fromAxisAngle(AXIS_RIGHT, pitch) * CFrame.fromAxisAngle(AXIS_FWD, roll)`.

### 2.1 `SB_01` — `RafflesiaToxique` (`Motor6D.C0`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles `(roll, pitch, yaw)` & Translation `(fwd, up, right)` studs | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–2.10` (loop) | `Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Stem ±(2.5°, 4°, 3°)`, `Limbs ±(4°, -5°, 5°)`, `Head ±4.5°` (`LOCKED_HEAD=nil` pur), `Hat +0.045 st` déphasé | `PlantAnimProfilesV2["RafflesiaToxique"].Idle` (`2.10 s`, `Appear 0.48 s`, `Move 0.40 s`) |
| `#2 Anticipation` | `0.00 → 0.074` | `Base`, `Stem`, `Limbs`, `Core`, `Hat` | `Base py=-0.089 st`, `Stem pitch=-14°`, `Limbs pitch=-16°`, `Core -9°`, `Hat +10°` | `plantAnticipationSec * 1.35 = 0.074 s`, `ComputeJuiceAdditiveOffset` |
| `#3 Action` | `0.074 → 0.66` | `Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Stem +16° (fwd=+0.089 st)`, `Core +14°`, `Limbs -18°` contrepoids (`bfn-38`), `Hat -15°` | `Shoot` (`0.66 s`) + `Muzzle_Core` (`AcidGlob`), `allowGroundRingNormalShot=false` |
| `#4 Spéciale` | `0.00 → 0.80` | `Limbs`, `Stem`, `Core`, `Head`, `Hat` | `Limbs (-18°, -22°, -14°)` soupapes `Muzzle_L`/`Muzzle_R`, `Hat lag 0.035 s` | `Special` (`0.80 s`, `isArmedLimbs = false` sur tir normal) |
| `#5 Hit / Slow` | `0.00 → 0.43` | `Stem`, `Limbs`, `Core`, `Hat` | `Stem (-7°, -16°, -6°)` arrière, `Hat (+9°, +14°, +8°)` | `Hit` (`0.43 s`) + `IsSlowed` garde défensive (`alpha = dt*28`) |
| `#6 PDeath / Victory` | `0.42 / 1.60` | Clone client / `Limbs`, `Core` | `Victory`: `Limbs (-22°, +14°, -24°) up=+0.214 st` ; `PDeath`: wilt `-0.45 st` | `PDeath` clone sans `Motor6D` (`TweenInfo(0.42, Quad, In)`) + `Trove` |

### 2.2 `SB_02` — `PimentTurbo` (`Motor6D.C0`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles & Translation (studs) | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–1.15` (loop) | `Base`, `Stem`, `Limbs`, `Core`, `Hat` | `Base up=+0.038 st`, `Limbs ±(7.5°, 5°, 6°)`, `Stem -4.2°` penché `+X` | `PlantAnimProfilesV2["PimentTurbo"].Idle` (`1.15 s`, `35` frames) |
| `#2 Appear/Move` | `0.34 / 0.28` | `Base`, `Stem`, `Limbs`, `Hat` | `Appear 0.34 s` vrille racing, `Move 0.28 s` saut fusée `py=+0.26 st` | `appearUntil = 0.34 s` / `moveUntil = 0.28 s` |
| `#3 Anticipation` | `0.00 → 0.055` | `Base`, `Stem`, `Limbs`, `Core` | `Base up=-0.05 st`, `Stem -10°`, `Limbs -14°` aero tuck | `plantAnticipationSec = 0.055 s` |
| `#4 Attaque` | `0.055 → 0.46` | `Stem`, `Limbs`, `Core`, `Hat` | `Stem +14° fwd=+0.09 st`, `Core +11°`, `Hat -8° up=+0.05 st` | `Shoot` (`0.46 s` compatible cadence `0.85 s`) + `Muzzle_Core` |
| `#5 Special / JB` | `0.60 / 4.00` | `Stem`, `Limbs`, `Core`, `Hat` | `Special 0.60 s` drapeaux X Aura `+25%` ; `JB 4.00 s` Low Dash `Stem +22°` | `Special` (`0.60 s`) + `JB` (`juiceBoostUntil = 4.0 s`) |
| `#6 PDeath/Victory` | `0.42 / 1.60` | `Stem`, `Limbs`, `Hat` / Clone | `Victory` (`1.60 s`) drapeau F1 ; `Hit 0.38 s` ; `PDeath` wilt `0.42 s` | `Victory` (`WaveCleared`) / `PDeath` clone client `Trove` |

### 2.3 `SB_03` — `BambouSniper` (`Motor6D.C0`, `Limbs` armés)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles & Translation (studs) | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–2.20` (loop) | `Base`, `Stem`, `Limbs`, `Core`, `Hat` | `Stem (1.5°, 3°, 2°)`, `Hat +5°` incliné bas (`Appear 0.38 s / Move 0.30 s`) | `PlantAnimProfilesV2["BambouSniper"].Idle` (`2.20 s`, `66` frames) |
| `#2 Anticipation` | `0.00 → 0.055` | `Stem`, `Limbs`, `Core`, `Hat` | `Limbs +3° fwd=+0.035 st`, `Stem +3.5°`, `Hat -3°` | `plantAnticipationSec = 0.055 s` |
| `#3 Action (Recul)` | `0.055 → 0.62` | `Limbs`, `Stem` (`35%`), `Core`, `Hat` | `Limbs -14° fwd=-0.18 st`, `Stem -8° (35% élan)`, `Hat +10°` (`Special 0.76 s`) | `Shoot` (`0.62 s`) / `Special` (`0.76 s`, `Muzzle_R`, `0` ShockRing tir) |
| `#4 Overshoot` | `0.20 → 0.62` | `Stem`, `Limbs`, `Hat` | `Limbs +0.03 st -> 0`, `Hat -5°` amorti avec `0.035 s` lag | `hatSmoothAlpha = smoothAlpha / (1 + hatLag * 0.65)` |
| `#5 Hit / Slow` | `0.00 → 0.40` | `Stem`, `Limbs`, `Hat` | `Stem (-11°, -7°)`, `Hat (+14°, py=+0.08 st)` | `Hit` (`0.40 s`) + `IsSlowed` micro-tremble canon |
| `#6 PDeath/Victory` | `0.42 / 1.60` | `Limbs`, `Stem`, `Hat` | `Victory` (`1.60 s`) salut chapeau + fusil ; `PDeath`: pliage `0.42 s` | `Victory` (`1.60 s`) / `PDeath` (`0.42 s`) |

### 2.4 `SB_04` — `DioneeCroqueuse` (`Motor6D.C0`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles & Translation (studs) | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–1.40` (loop) | `Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Limbs (5.5°, 4.5°)` garde asymétrique, `Core ±4°` (`Appear 0.42 s / Move 0.36 s`) | `PlantAnimProfilesV2["DioneeCroqueuse"].Idle` (`1.40 s`, `42` frames) |
| `#2 Anticipation` | `0.00 → 0.074` | `Base`, `Stem`, `Limbs`, `Core`, `Hat` | `Stem -16° fwd=-0.11 st`, `Core -14°`, `Base up=-0.08 st` | `plantAnticipationSec * 1.35 = 0.074 s` (calibrée heavy) |
| `#3 Acte I+II (Chew)` | `0.00 → 3.75` | `Stem`, `Core`, `Limbs`, `Head`, `Hat` | Fente `0.52 s` (`Stem/Core +22°/+24°`) + `6` mâchonnements `3.23 s` (`±8° roll`) | `Attack/Chew 4.45 s` (`0.52 s + 3.23 s + 0.70 s`) + `Muzzle_Core` |
| `#4 Acte III (Déglut.)` | `3.75 → 4.45` | `Stem`, `Core`, `Hat` | Déglutition `0.70 s` (`Core -9° → +5°`) + `Hat` lag `0.035 s` → `CFrame.identity` | `chewUntil = now + 4.45` (`PlantAdditiveStatesV2`) |
| `#5 Hit / Spéciale` | `0.40 / 0.65` | `Stem`, `Limbs`, `Core`, `Hat` | `Special` perce-armure `0.65 s` vs `Hit` `0.40 s` (`Stem -10°`, `Hat ±10°`) | `Special` (`0.65 s`) / `Hit` (`0.40 s`) |
| `#6 PDeath/Victory` | `0.42 / 1.60` | `Stem`, `Core`, `Limbs`, `Hat` | `Victory`: `Core -24°` bâillement ciel ; `PDeath`: wilt `0.42 s` | `Victory` (`WaveCleared`) / `PDeath` |

### 2.5 `SB_05` — `MaisPopcorn` (`Motor6D.C0` + `LOCKED_HEAD_SPECIES = true`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles & Translation (studs) | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–1.50` (loop) | `Base`, `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | `Head = CFrame.identity` (lunettes 3D solidaires), `Appear 0.38 s / Move 0.34 s` | `LOCKED_HEAD_SPECIES.MaisPopcorn = true` (`Idle 1.50 s`, `45` frames) |
| `#2 ShootL` | `0.00 → 0.48` | `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | `Stem yaw=-9°`, `Limbs yaw=-14°` vers `Muzzle_L`, **`burstCount = 1`** | `ShootL` (`0.48 s`, `isArmedLimbs = true`) + micro-batch `0.06 s` |
| `#3 ShootR` | `0.00 → 0.48` | `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | `Stem yaw=+9°`, `Limbs yaw=+14°` vers `Muzzle_R`, **`burstCount = 1` alterné** | `ShootR` (`0.48 s`, alternance par parité `popcornShotCount`) |
| `#4 Pop-Stun` | `0.00 → 0.62` | `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | 4e tir `Special 0.62 s` croisé + `Hat` saute `up=+0.14 st` (`0.035 s` lag) | `popcorn_stun` (`1` tir sur `4`, `Special 0.62 s`) |
| `#5 Hit / JB` | `0.40 / 4.00` | `Base`, `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | `Hit 0.40 s` (`Core roll +12° → 0°`), `Head = CFrame.identity` strict | `Hit` (`0.40 s`) / `JB` (`4.0 s`) |
| `#6 PDeath/Victory` | `0.42 / 1.60` | `Stem`, `Limbs`, `Core`, **`Head=Id`**, `Hat` | `Victory`: `Stem (8°, -6°, 10°)`, `Limbs (-16°, 12°, -14°)` Disco-Point | `Victory` (`1.60 s`) / `PDeath` (`0.42 s`) |

### 2.6 `SB_06` — `LotusCristal` (`Motor6D.C0`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Angles & Translation (studs) | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | `0.00–2.40` (loop) | `Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Stem ±2.6°`, `Hat ±14° yaw` (`flat shading`), `Appear 0.46 s / Move 0.40 s` | `PlantAnimProfilesV2["LotusCristal"].Idle` (`2.40 s`, `72` frames) |
| `#2 Anticipation` | `0.00 → 0.065` | `Base`, `Stem`, `Limbs`, `Core` | `Limbs (-12°)` rassemblement, `Stem -7°` | `antSec = 0.065 s` (`Shoot` frames `1..3`) |
| `#3 Attaque` | `0.065 → 0.72` | `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Stem +10°`, `Limbs +16°`, `Hat up=+0.09 st` | `Shoot` (`0.72 s`, `Muzzle_Core` + `Orb_Top`, `<= 4` part.) |
| `#4 Soin / Special` | `0.00 → 0.82` | `Stem`, `Limbs`, `Core`, `Head`, `Hat` | `Stem +8% up=+0.07 st`, `Limbs ±18°`, `Hat up=+0.14 st yaw +20°` | `Special` / `Harvest` (`0.82 s`) + `ShockRing` sol `0.34 s` |
| `#5 Hit / Slow` | `0.00 → 0.42` | `Stem`, `Limbs`, `Core`, `Hat` | `Stem (-8°, -6°)` amorti, `Hat (±9°)` ; `IsSlowed 0.45×` | `Hit` (`0.42 s`) + `IsSlowed` |
| `#6 PDeath/Victory` | `0.42 / 1.60` | `Stem`, `Limbs`, `Core`, `Hat` | `Victory`: `Stem +12°`, `Core +8°` révérence ; `PDeath`: repli `0.42 s` | `Victory` (`1.60 s`) / `PDeath` (`0.42 s`) |

### 2.7 `SB_07` — `ZombieBasique` (`Bone.Transform` sur `Mesh_Body` 17 os)
| Panneau | Temps `t (s)` | Os pilotés (`Bone.Transform`) | Angles Model-Space `(pitch, yaw, roll)` & `(fwd, up, right)` | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle & Spawn` | `1.20 / 0.50` | `Pelvis..Hat`, `UpperArm.L/R`, `Thigh/Shin.L/R` | `Idle 1.20 s` (`Spine/Chest -11°`, `Head +10°`, `Arms 34°/14°`) + `ZSpawn 0.50 s` | `ZombieAnimClipsV2.Idle` (`1.20 s`) + `ZSpawn` (`0.50 s`) |
| `#2 Walk_V2` | `0.00–1.133` (loop) | Tous les `16` deform bones | Boiterie `56/44%`, `Pelvis +8°/-5° roll`, `UpperArm L68°/R48°`, `Shin -44°/-28°` | `ZombieAnimClipsV2.Walk_V2` (`1.133 s`, `34` frames) |
| `#3 ZAnticip. & Bite` | `0.32 / 0.70` | `Pelvis..Hat`, `UpperArm/LowerArm.L/R` | `ZAnticipate 0.32 s` (`fwd=-0.16 st`) → `Bite 0.70 s` (`fwd=+0.26 st`, `Head -22°`) | `ZAnticipate` (`0.32 s`) + `Bite` (`0.70 s`) |
| `#4 Hit (ZHit)` | `0.00 → 0.18` | `Pelvis`, `Spine`, `Chest`, `Head`, `Arms` | `Head (+0.34 rad)`, `Pelvis fwd=-0.26 st` + flash `0.075 s` `(255,105,90)` | `ZombieAnimationController` additif (`alpha >= 0.72`, `0 Highlight`) |
| `#5 Frozen / Buff / React` | `0.48× / 0.38 / 0.72` | `Spine`, `Head`, `Arms`, `Thigh/Shin` | `IsFrozen 0.48×`, `BuffReact 0.38 s` (`Chest -0.26 rad`), `ZReact 0.72 s` double-flex | `IsFrozen` / `BuffReactTick` (`0.38 s`) / `ZReact` (`0.72 s`) |
| `#6 ZDeath` | `0.80 + 0.18` | `Pelvis` + membres en X | `Pelvis +84° yaw +14° up +0.40→-1.25 st`, `UpperArm ±72°` + shrink `0.18 s` | `Death` (`0.80 s`, `hold=true`) + shrink-pop à `t+0.62 s` |

### 2.8 `SB_08` — `Herbes Criardes : Paniquille` (`6` états)
| Panneau | Temps `t (s)` | Objets / UI pilotés | Paramètres de transformation | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Idle` | Loop client | `Body_Core`, `Leaves_Crown`, `Arms_Leaves_L/R` | Micro-frémissement `±2°`, scale `(1.02, 1.02, 0.96)`, `Roots_Mound` fixe | Désactivé `> 90 st` et en mode `Léger` (`0` réseau) |
| `#2 Cri` | `0.00 → 0.35` | `Mouth_Jaw`, `Body_Core`, `Arms_Leaves` | `Mouth_Jaw +38°`, stretch `Z=1.12`, vibration hold | `PromptButtonHoldBegan` + `AudioManager` `Weed_Scream_*` |
| `#3 Panique` | Annulation hold | `PQ_Root` / Pivot modèle | Oscillation `±14°`, `Z=0.86` → **annulation = `0.0000 st` exact** | `PromptButtonHoldEnded` → `stopActiveWeedHold()` |
| `#4 Arrachage` | `0.00 → 0.38` | Clone client `Assets.Weeds` | `LocalTransparencyModifier = 1` serveur + vrille `+145°` `up=+1.00 st` + anneau terre | `VFXManager.PlayWeedPull` (`TweenInfo(0.38, Back, Out)`) |
| `#5 Récompense` | `0.14` pop | `SparkleBubble` + Billboards | `<= 7` particules + bulles `UIScale` (`0.45 → 1.25 → 1.0`) | `MAX_ACTIVE_BILLBOARDS` (`28 Élevé / 14 Léger`) |
| `#6 Disparition` | `0.18` shrink | Clone client + `Debris` | Scale `1.0 → 0.0` sur `0.18 s`, `GetActiveVFXCount() == 0` | `TweenInfo(0.18, Quad, In)` + `Debris:AddItem` |

### 2.9 `SB_09` — `Labo 3D : Vue Éclatée, Greffe & Hybride` (`OrganViewportPreview`)
| Panneau | Temps `t (s)` | Objets `WorldModel` / `GuiObject` | Valeurs exactes | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Hero Idle` | Continu | `PreviewPlant` (`skipRig=true`) | `yawAngle = 22°`, `pitch = -14°`, `FOV = 34` | `OrganViewportPreview.SetPlant` + `LabPedestal` |
| `#2 Vue Éclatée` | `0.06 + 0.32` | `Organ_Base..Hat` + `ExplodedLabel_*` | Micro-tremble `0.06 s` → `EXPLODE_OFFSETS` + `6` pilules échelonnées `0.032 s` | `TweenInfo.new(0.32, Enum.EasingStyle.Back, Out)` |
| `#3 Greffe Out` | `0.07 + 0.26` | `Organ_<Slot>` sortant + `LabSocketRing3D` | Pullback `0.07 s` → éjection spin `135°` `0.26 s` + anneau cyan 3D | `TweenInfo.new(0.26, Back, In)` + `spawnSocketRing3D` |
| `#4 Greffe In` | `0.28 + 0.14` | `Organ_<Slot>` entrant + `LabSocketRing3D` | Entrée spin `-110°` `0.28 s Back.Out` + squash 3D `0.14 s` + anneau or 3D | `playOrganSquashPop(..., 0.14)` (`0 ParticleEmitter`) |
| `#5 Naiss. Hybride` | `0.46 + 0.05` | `6` `Organ_<Slot>` hybrides | Convergence spirale en cascade (`0.05 s` stagger) | `PlayHybridBirthSequence` + `Trove` |
| `#6 Triple ADN 3D` | `0.45` | `LabDnaRingFlash_1..3` + `LabBurstShard3D_*` | `3` anneaux néon (`±18°`, `24°`) + `10` éclats or + `GraftSuccessFlash` `GoldBg` | `spawnDnaRingFlash` + `spawn3DBurstShards` |

### 2.10 `SB_10` — `Coup de Jus, Boss Stomp & Orbes`
| Panneau | Temps `t (s)` | Cibles (`Motor6D` / `Bone` / `Part`) | Angles, Distances & Budgets | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Coup de Jus` | `0.00 → 4.00` | Plante (`JB` clip) | `Stem +20°`, `squash 1.20×`, rubans cyan/or arrière | `juiceBoostUntil = 4.0 s` |
| `#2 Boss Arrivée` | `0.00 → 0.50` | `ZombieBoss` (`17` os) + `ShockRing` | `Pelvis up=-0.143 st`, `Thigh ±10°`, double anneau or/pourpre + shake `0.38 s` | `BossService` + `VFXManager` (`0` shake en `Léger`) |
| `#3 Boss Windup` | `0.00 → 0.38` | `ZombieBoss` (`17` os) | `UpperArm.L/R +140°`, `Pelvis +14° up=+0.25 st`, `Thigh.L +36°` | `ZombieAnimationClips.CLIPS.BossStomp` (`u = 0..0.38`) |
| `#4 Boss Slam` | `0.38 → 0.58` | `ZombieBoss` + `BossVignetteOverlay` | `Pelvis -14° up=-0.393 st`, double `ShockRing` + vignette `Transp >= 0.76` (`>= 0.86 Léger`) | `ZBossStomp` + micro-shake `0.40/0.22 s` (`0` en `Léger`) |
| `#5 Stun & Orbes` | `0.14 / 2.20 st` | Plante (`TriggerStunAt`) + Orbes `$/⚙️` | Tremblement `Motor6D` sous 3 étoiles + arc orbe `2.20 st` + anneau cyan `⚙️` | `orbArcPopHeight = 2.20`, `isOwner == true` |
| `#6 HUD & Reset` | `+5.00 s` | `CashBadge` / `OrganPartsBadge` | Pulse HUD unifié **`<= 1.26×`**, `VFXCount == 0`, `CameraOffset == 0` | `hudBadgePulseScale = 1.26` (`HudLayoutController`) |

### 2.11 `SB_11` — `Variantes Futures Frutiger Aero` (`Motor6D.C0`)
| Panneau | Temps `t (s)` | Organes pilotés (`Motor6D.C0`) | Paramètres différentiels *Frutiger Aero* | API & Paramètres Roblox |
| :--- | :---: | :--- | :--- | :--- |
| `#1 Aquatic Idle` | `0.00–2.20` (loop) | `Base`, `Stem`, `Limbs`, `Hat` | Période allongée `2.20 s`, lévitation `Hat +0.150 st`, `2–3` micro-bulles | `FrutigerAeroAnimMod` (sur `PlantAnimationController` existant) |
| `#2 Water Squash` | `0.00 → 0.065` | `Base`, `Stem`, `Limbs`, `Core` | Tassement `Base/Stem -0.064 st` (**`0 ScaleTo()`**), anneau aqua fin | Enveloppe élastique `Motor6D.C0` |
| `#3 Aqua Wave` | `0.065 → 0.34` | `Stem`, `Limbs`, `Core`, `Hat` | Déploiement fluide `+14°/+20°`, `<= 5` bulles glossy cyan/or | Budget particules `<= 5` (`Élevé`) / `<= 2` (`Léger`) |
| `#4 Gel Bounce` | `0.34 → 0.72` | `Stem`, `Limbs`, `Hat` | Double rebond gélatineux amorti + `Hat` lag `0.045 s` | `Tween/Slerp` amorti sans nouvelle hiérarchie |
| `#5 Contraste Clair` | `800×360` UI | Fond clair cyan-blanc (`gw2-33`) | Silhouette & contours sombres lisibles sur décor lumineux | Validation contraste mobile `800×360` |
| `#6 Reset Invariant` | Fin action | Tous `6` organes | Retour exact `CFrame.identity`, `< 2 Ko/s`, `0` os ajouté | `UnreliableRemoteEvent` + `Trove` |
