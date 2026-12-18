# Concurrence d'Animation — Pilote 01 : `RafflesiaToxique`

> **Statut :** Dossier de préparation isolé (`M1A`) — Aucun fichier source du jeu modifié.  
> **Rôle Gameplay :** Tireur Légendaire Anti-Soin (`Acide`, `Cyberpunk`, coût `390 $`, `PV 165`, `cadence 1.70 s`, `dégâts 42`, `splash 7.5 st`, `antiHealDuration 4.0 s`).  
> **Personnalité cible :** **Colosse floral toxique, massif, arrogant et charnu** — un « caïd des marais néon » qui respire lentement à pleins poumons, se tasse lourdement sur ses racines avant d'expirer un souffle acide corrupteur avec contrepoids musculaire et vibration charnue de ses 5 pétales.

---

## 1. Anatomie Rig 6 Organes & Diagnostic Technique de Base

Mesures extraites de `copies_ref/rigs/RafflesiaToxique/RafflesiaToxique_final.blend` (converties en studs Roblox via `SCALE_TO_STUDS = 1 / 0.28 = 3.5714`) et croisées avec `PlantAssembler.luau`, `PlantAnimationClips.luau`, `VFXConfig.luau` et `AudioConfig.luau` :

| Organe (`Motor6D`) | Parent rig | Boîte englobante approx. (studs) | Rôle anatomique & sockets | Contrainte critique hybride & animation |
| :--- | :--- | :--- | :--- | :--- |
| **`Root`** | `—` | Pivot `(0, 0, 0)` | Seule pièce `Anchored = true` (`CanCollide = false`). | Jamais animé directement. |
| **`Base`** | `Root` | `X[-1.38, +1.37]`, `Z[-1.47, +1.47]`, `Y[0.00, 0.89]` | Racines larges et lourdes ancrées au sol (`Attach_Top = 0.84 st`). | Amortisseur de masse ; compression verticale max `-0.08 st` (`0 ScaleTo`). |
| **`Stem`** | `Base` | `X[-0.54, +0.53]`, `Z[-0.58, +0.58]`, `Y[0.79, 2.59]` | Tronc trapu et noueux (`Attach_Limbs = 1.66 st`, `Attach_Top = 2.43 st`). | Pilier de torsion et poussée vers `+X` (`line of action` en C). |
| **`Limbs`** | `Stem` | `X[-0.21, +1.60]`, `Z[-2.25, +2.25]`, `Y[1.05, 1.94]` | Bras-fleurs équipés de **2 bio-canons latéraux** (`Muzzle_L` à `(+1.51, 1.58, -1.96)`, `Muzzle_R` à `(+1.51, 1.58, +1.96)`). | **Désalignement détecté** (`isArmedLimbs = false` vs `Muzzle_L/R` présents — voir décision Agent Technique ci-dessous). |
| **`Core`** | `Stem` | `X[-0.27, +0.87]`, `Z[-0.61, +0.61]`, `Y[2.61, 3.81]` | Visage expressif + gueule toxique centrale (`Muzzle_Core` à `(+0.84, 3.03, 0)`). | Porte le tir `toxic_breath` (`AcidGlob`) et l'expression faciale. |
| **`Head`** | `Core` | `X[-0.73, +0.51]`, `Z[-1.95, +1.95]`, `Y[1.82, 5.00]` | **Immense corolle à 5 pétales charnus** (`3.90 st` d'envergure !) encadrant `Core`. | **Arbitrage `LOCKED_HEAD_SPECIES` crucial** : actuellement verrouillé (`true`), ce qui fige les 5 pétales sur le visage ! |
| **`Hat`** | `Head` | `X[-0.50, +0.38]`, `Z[-0.45, +0.46]`, `Y[3.85, 5.02]` | Couronne de spores au sommet (`Attach_Hat = (-0.05, 3.91, 0)`). | Suivi retardé `hatFollowThroughLag = 1.00` (`0.035 s` de déphasage). |

### Décisions Architecturales Verrouillées (`M2B` / `M3`)
1. **Déverrouillage ciblé `LOCKED_HEAD_SPECIES.RafflesiaToxique = nil` (avec garde-fou hybride) :**
   - `RafflesiaToxique` ne porte **aucune lunette MLG** (`Organ_Hat` est la couronne de spores au sommet `Y = 3.85..5.02 st`, et `Organ_Head` est la grande corolle à 5 pétales).
   - Verrouiller `Head` à `CFrame.identity` prive la plante de son plus fort atout de silhouette : l'épanouissement/contraction de la corolle autour du visage.
   - **Contrat technique retenu :** passer `LOCKED_HEAD_SPECIES.RafflesiaToxique = nil` (déverrouillé en plante pure) avec rotations bornées (`|pitch| <= 12°`, `|roll| <= 8°`, `py` léger `<= ±0.05 st`) autour de `Attach_Bottom` pour éviter tout décrochage visuel de `Core`, **et** conserver le garde-fou dans `PlantAnimationController.luau:318-320` : si un hybride greffe une tête avec lunettes (`MaisPopcorn`/`TournesolSkibidi`) sur un autre `Core`, `lockHeadToCore` reste géré par l'espèce de `Head` ou la règle hybride. *(En fallback strict si le verrou restait actif, les valeurs `Head` ci-dessous s'additionnent à `Core` à 40 % d'amplitude).*
2. **Alignement `isArmedLimbs = false` vs `Muzzle_L` / `Muzzle_R` (`PlantAssembler.luau:293-304` vs `586-597`) :**
   - **Diagnostic :** `PlantAssembler.SPECIES_PROFILES.RafflesiaToxique` déclare `isArmedLimbs = false`, `sockets = { MUZZLE_CORE }`, `style = "toxic_breath"`, alors que `EnsureMultiWeaponSockets` crée `Muzzle_L` et `Muzzle_R` sur `Organ_Limbs`.
   - **Arbitrage retenu :** `RafflesiaToxique` conserve **`isArmedLimbs = false`** sur son profil standard afin de préserver son identité de **souffle acide central depuis la gueule (`Muzzle_Core`)** en tir normal (`Shoot`), sans casser les hybrides dont le `Core` porte le souffle. En revanche :
     - Sur **`Shoot`**, les 2 bio-canons `Organ_Limbs` effectuent un **recul d'appoint synchronisé** (appui musculaire latéral) sans voler la vedette à la gueule `Muzzle_Core`.
     - Sur **`Special`** (décharge splash corrosive / `JB` Survoltage), les 2 bio-canons `Organ_Limbs` s'ouvrent vers l'avant et alignent `Muzzle_L/R` comme soupapes de surpression VFX (vapeurs acides latérales), justifiant pleinement la présence des sockets dans `EnsureMultiWeaponSockets` !

---

## 2. Synthèse de Couverture des 11 États & Historique des Vetos

| # | État | Famille | Candidate Retenue | Décision Concurrence | Storyboard associé |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **1** | `idle` | Famille 1 | **Cand C (Refonte post-Veto)** | Veto Juge sur A & B → Refonte respiration de gueule + ondulation corolle | `SB_01_Rafflesia_Idle` |
| **2** | `apparition` | Famille 2 | **Cand B** | Retenue (atterrissage lourd + déploiement corolle) | `SB_01_Rafflesia_Apparition_Move` |
| **3** | `déplacement` | Famille 2 | **`N/A` continu + `Move` Cand A** | Enracinée (`N/A` locomotion) + saut `Move` lourd `0.32 s` | `SB_01_Rafflesia_Apparition_Move` |
| **4** | `anticipation` | Famille 3 | **Cand C (Refonte post-Veto)** | Veto Juge sur A & B → Gonflement thoracique asymétrique `0.074 s` | `SB_01_Rafflesia_Attaque_Speciale` |
| **5** | `attaque` | Famille 3 | **Cand C (Refonte post-Veto)** | Veto Juge → Coup de mâchoire/gueule + contre-appui `Limbs` | `SB_01_Rafflesia_Attaque_Speciale` |
| **6** | `capacité spéciale` | Famille 3 | **Cand B** | Retenue (éruption corolle + purge soupapes `Muzzle_L/R`) | `SB_01_Rafflesia_Attaque_Speciale` |
| **7** | `dégâts` | Famille 4 | **Cand A** | Retenue (encaissement tank lourd + tremblement pétales + Stun Boss) | `SB_01_Rafflesia_Degats_Slow` |
| **8** | `ralentissement` | Famille 4 | **Cand B** | Retenue (corolle repliée frigorifiée + frisson grave `IsSlowed`) | `SB_01_Rafflesia_Degats_Slow` |
| **9** | `soin/boost` | Famille 5 | **Cand B** | Retenue (`Heal` aspiration + `JB` pompe toxique survoltée `4.0 s`) | `SB_01_Rafflesia_Soin_Boost` |
| **10** | `mort` | Famille 6 | **Cand B** | Retenue (`PDeath` clone client `0.42 s` affaissement floral en spirale) | `SB_01_Rafflesia_Mort_Victoire` |
| **11** | `victoire/réaction` | Famille 6 | **Cand A** | Retenue (double flex caïd + rot/soupir satisfait `1.60 s`) | `SB_01_Rafflesia_Mort_Victoire` |

---

## 3. Concurrence Détaillée par Famille d'Animation

---

### FAMILLE 1 — `idle` (État 1 : Respiration & Présence)

#### Candidate A (Rejetée — Archivée) — *Respiration Gravitaire Fidèle*
- **Intention & personnalité :** Version lissée du clip `animate_pilot_7_rework.py` (`1.7667 s`) : respiration lente en S du tronc, balancement symétrique des canons `Limbs`, `Head` figé sur `Core`.
- **Timings (boucle `1.80 s` à `30 FPS`, `54 frames`) :**
  - `0.00 -> 0.45 s` : Inspiration (tassement `Base` `-0.03 st`, bascule arrière `Stem` `+3°`).
  - `0.45 -> 0.90 s` : Apogée gonflement (`Limbs` montent de `+0.04 st`, `Hat` suit à `+0.06 st`).
  - `0.90 -> 1.35 s` : Expiration douce vers `+X` (`Stem` `-2.5°`, `Core` `+2°`).
  - `1.35 -> 1.80 s` : Retour continu exact au point de départ (`seam < 0.05°`).
- **Mouvements par organe (`Motor6D.C0`) :** `Base` `(0, ±0.03, 0)` + `±1.5°` roll ; `Stem` `±2.8°` pitch/roll ; `Limbs` `±4.0°` pitch, `±0.04 st` Y ; `Core` `∓2.0°` pitch ; `Head` `CFrame.identity` ; `Hat` `±3.0°` avec retard.
- **VFX & Sons recommandés :** Aucun son en idle ; micro-spores ambiantes `BG_Cyberpunk` uniquement en qualité `Élevé` (`<= 90 st`).
- **Références GW :** `gw1-02-gw-peashooter-idle-pose-screenshot.jpg` (ligne d'action), `gw2-23-gw-2-rose-magic-pose.png` (ancrage racines).
- **Storyboard :** `SB_01_Rafflesia_Idle` (panneau comparatif Rejetée A).
- **Raison du rejet :** **VETO du Juge Beauté/Personnalité** — L'ensemble est fluide mais trop « métronome » : `Head` bloqué empêche la corolle de respirer et les bras bougent trop symétriquement.

#### Candidate B (Rejetée — Archivée) — *Caïd Toxique Exagéré*
- **Intention & personnalité :** Balancement très marqué façon gros gorille floral, grognement visuel toutes les `1.4 s` avec secousse de tête de `-8°` à `+10°` et gros mouvements de bras `±14°`.
- **Timings (boucle `1.40 s`) :**
  - `0.00 -> 0.35 s` : Écrasement large (`Base` `-0.07 st`, `Stem` `+6°` roll).
  - `0.35 -> 0.70 s` : Redressement brutal (`Core` `-10°` avant, `Limbs` `+14°` écartés).
  - `0.70 -> 1.05 s` : Contre-bascule gauche (`Stem` `-6°` roll, `Hat` `+11°` fouetté).
  - `1.05 -> 1.40 s` : Retour lourd.
- **Mouvements par organe (`Motor6D.C0`) :** `Base` `py=-0.07..+0.02`, `rx=±4°` ; `Stem` `rx=±6°`, `rz=±5°` ; `Limbs` `rz=±14°`, `ry=±8°` ; `Core` `rz=-10°..+6°` ; `Head` `rz=±7°` ; `Hat` `rx=±11°`.
- **VFX & Sons recommandés :** Aucun son ; particules `AcidSplash` légères (`rate 1.5`) en `Élevé`.
- **Références GW :** `bfn-46-bfn-character-select-animation.jpg`, `bfn-51-bfn-acorn-oak-pose.jpg`.
- **Storyboard :** `SB_01_Rafflesia_Idle` (panneau comparatif Rejetée B).
- **Raison du rejet :** **VETO du Juge & Critique** — Trop agité pour un tank lourd à `cadence 1.70 s` : sur une ligne de `800×360` avec 3 Rafflesias côte à côte, le balancement latéral `±6°` crée du bruit visuel et fait chevaucher les pétales (`±1.95 st`) entre cases voisines !

#### Verdicts de Concurrence (Famille 1)
- **Agent Critique (zone par zone sur A vs B) :**
  - *Base/Racines :* A `7/10` (stable), B `6/10` (trop nerveux pour sa masse).
  - *Stem/Torse :* A `6.5/10` (raideur en Z), B `5.5/10` (amplitude excessive en parcelle 5×5).
  - *Limbs/Bras-Armes :* A `6/10` (trop mécanique/synchrone), B `7/10` (bon poids mais trop large).
  - *Core/Visage :* A `6/10` (manque d'attitude), B `7.5/10` (expressif mais agité).
  - *Head/Pétales :* A `3/10` (figé par `LOCKED_HEAD_SPECIES` !), B `6.5/10` (respire mais entre en collision latérale).
  - *Hat/Couronne :* A `7/10`, B `5.5/10` (trop fouetté en idle).
  - *Lisibilité `800×360` :* A `7.5/10`, B `5/10`.
- **Agent Juge Beauté/Personnalité — VETO STRICT :**
  > **VETO DÉCLENCHÉ sur Cand A et Cand B.** Aucune des deux ne capture le charisme d'un *monstre floral lourd et menaçant* : A a la corolle pétrifiée (`Head = 0`) et B gesticule comme un lutin nerveux. **Exigence de refonte (Candidate C) :** respiration profonde thoracique asymétrique (`2.10 s`), corolle `Head` vivante qui s'entrouvre à l'inspiration et se resserre légèrement à l'expiration (`LOCKED_HEAD_SPECIES = nil`), et contre-balancement asymétrique des bio-canons `Limbs`.

#### Candidate C — RETENUE (Refonte Post-Veto) — *Respiration Thoracique de Caïd & Corolle Vivante*
- **Intention & personnalité :** Respiration lente, lourde et menaçante (`2.10 s`). Le tronc se tasse puis bombe le torse vers `+X` comme un molosse qui jauge la ligne ; la corolle `Head` s'ouvre de `5°` en cadence déphasée tandis que les bio-canons `Limbs` respirent en décalage gauche/droite (`phase 0.4 rad`).
- **Timings phase par phase (boucle `2.10 s` = `63 frames @ 30 FPS`) :**
  - `0.00 -> 0.70 s` (**Inspiration & Tassement**) : `Base` s'enfonce doucement (`-0.025 st`), `Stem` se redresse (`+3.5°` arrière), `Core` monte (`+0.04 st`) en redressant le menton (`+3°`), `Head` (corolle) bascule légèrement en arrière (`+4.5°`) pour « ouvrir » la fleur.
  - `0.70 -> 1.05 s` (**Suspension lourde / Overshoot respiratoire**) : `Hat` atteint son pic d'élévation (`+0.055 st`) avec `0.035 s` de retard, les canons `Limbs` effectuent une micro-torsion asymétrique (`yaw ±3.5°`, `roll ±2.0°`).
  - `1.05 -> 1.75 s` (**Expiration menaçante vers `+X`**) : `Stem` bascule vers l'avant (`-3.0°`), `Core` projette le regard vers la ligne (`-3.5°`, `px = +0.03 st`), `Head` se referme vers l'avant (`-2.5°`), `Limbs` retombent lourdement (`py = -0.03 st`).
  - `1.75 -> 2.10 s` (**Retour au calme continu**) : lissage sinusoïdal exact vers la pose initiale (`seam = 0.000°`).
- **Mouvements par organe & paramètres Roblox (`Motor6D.C0 = baseC0 * finalCF`) :**

| Organe | Translation `(px, py, pz)` studs | Rotation `(rx, ry, rz)` degrés | Courbe & Phase | Compatibilité Hybrides |
| :--- | :--- | :--- | :--- | :--- |
| **`Root`** | `(0, 0, 0)` | `(0, 0, 0)` | Fixe | Invariant |
| **`Base`** | `py = 0.025 * sin(w)` | `rx = 1.2 * sin(w)`, `rz = 0.8 * cos(w)` | Sinusoïde `2.10 s` | `0 ScaleTo`, ancrage sol constant |
| **`Stem`** | `px = 0.02 * cos(w - 0.2)` | `rx = 1.8 * sin(w)`, `ry = 1.5 * sin(w*2)`, `rz = 3.2 * sin(w - 0.2)` | Déphasage `-0.2 rad` | Fonctionne sur tige fine ou épaisse |
| **`Limbs`** | `py = 0.035 * sin(w - 0.45)` | `rx = 2.2 * sin(w*2)`, `ry = 3.5 * cos(w - 0.4)`, `rz = 4.0 * sin(w - 0.45)` | Poids lourd déphasé | Préservé si `Limbs` greffés (`idleLimbsClip`) |
| **`Core`** | `px = 0.025 * cos(w - 0.5)`, `py = 0.03 * sin(w - 0.3)` | `ry = 2.5 * sin(w*0.5)`, `rz = -3.2 * cos(w - 0.4)` | Regard fier `+X` | Garde-fou `lockHeadToCore` si hybride lunettes |
| **`Head`** | `py = -0.02 * sin(w - 0.6)` | `rx = 1.5 * cos(w)`, `rz = 4.5 * sin(w - 0.5)` | `LOCKED_HEAD_SPECIES = nil` | Si hybride `Head != Core`, borné `<= 4.5°` |
| **`Hat`** | `py = 0.045 * sin(w - 0.9)` | `rx = 2.8 * sin(w - 0.9)`, `rz = -3.5 * sin(w - 0.9)` | `hatSmoothAlpha` (`lag 1.00`) | Zéro clipping avec couronne de spores |

- **VFX & Sons synchronisés :** Aucun son (silence tactique). Particule ambiante `AcidSplash` discrète uniquement en `Élevé` (`rate 1.5/s`, `<= 90 st`), coupée en `Léger`.
- **Références GW & Transposition :**
  - `gw1-02-gw-peashooter-idle-pose-screenshot.jpg` (ligne d'action en S et regard concentré vers l'avant, transposé sans copie sur la projection `Core + Stem` vers `+X`).
  - `bfn-46-bfn-character-select-animation.jpg` (présence massive centrée sur la gueule et le regard lourd, transposée à l'ouverture lente de `Head`).
  - `gw2-23-gw-2-rose-magic-pose.png` (contraste entre racines lourdement ancrées et haut du corps mobile).
- **Storyboard & Mapping :** `SB_01_Rafflesia_Idle` (`Clip: RafflesiaToxique.Idle`, `duration = 2.10`, `loop = true`).
- **Agent Technique :** `0 ScaleTo`, `63 frames` à `30 FPS` Slerp `60 FPS`, envergure latérale contenue dans `±2.05 st` (zéro collision entre cases voisines espacées de `6.5 st`), `0` trafic réseau.
- **Coordinateur :** **Cand C retenue** — Restitue immédiatement la lourdeur carnassière de la Rafflesia tout en restant propre sur grille `800×360`.

---

### FAMILLE 2 — `apparition` & `déplacement` (États 2 & 3)

#### État 2 : `apparition` (`AppearPlayed`, `0.34 s` -> portée à `0.48 s` pour la lourdeur tank)
- **Rappel technique :** Joué automatiquement côté client à la fin du tween de pousse (`GrowDone == true`), via offset additif `Motor6D.C0` (`0 ScaleTo` pendant l'animation post-`GrowDone`).

##### Candidate A (Rejetée — Archivée) — *Rebond Standard Actuel*
- **Intention :** Utilise l'enveloppe générique actuelle de `PlantAnimationController.luau:495-506` (`0.34 s`).
- **Timings :** `0.00 -> 0.12 s` petit saut (`+0.08 st`), `0.12 -> 0.24 s` oscillation tige (`±4.5°`), `0.24 -> 0.34 s` retour au calme.
- **Organes :** `Base/Core` `py = +0.08 * env`, `Stem` `rz = ±4.5°`, `Hat` `py = +0.10 * bob`.
- **VFX & Sons :** `Plant_Place` / `Plant_Grow` (`AudioConfig`).
- **Références GW :** `gw1-06-gw-sunflower-heal-animation-screenshot.webp`.
- **Storyboard :** `SB_01_Rafflesia_Apparition_Move` (panneau rejeté A).
- **Raison du rejet :** **Trop légère et identique à `PimentTurbo` ou `TournesolSkibidi`** — Une Rafflesia de `390 $` ne doit pas rebondir comme une plume pendant `0.34 s` !

##### Candidate B — RETENUE — *Impact Tellurique & Déploiement des 5 Pétales*
- **Intention & personnalité :** La plante s'enracine avec le poids d'un canon de siège : tassement ferme à l'atterrissage, puis la corolle `Head` et les deux bio-canons `Limbs` claquent en éventail d'intimidation.
- **Timings phase par phase (`0.48 s` total) :**
  - `0.00 -> 0.08 s` (**Compression d'impact / Squash**) : `Base` tasse `-0.08 st`, `Stem` baisse `-0.10 st` + `+6°` arrière, `Limbs` repliés près du tronc (`rz = +10°`).
  - `0.08 -> 0.22 s` (**Déploiement / Action**) : détente verticale `Stem` `+0.06 st` (`-4°` avant), `Core` monte `+0.08 st`, `Head` (corolle) s'ouvre brusquement (`rz = +9°` arrière puis `-3°`), `Limbs` projettent les canons vers l'avant (`rz = -12°`, `ry = ±8°`).
  - `0.22 -> 0.34 s` (**Overshoot**) : `Hat` rebondit à `+0.11 st` (`0.035 s` de déphasage) et oscille `-8° -> +4°`.
  - `0.34 -> 0.48 s` (**Retour au calme**) : amortissement exponentiel (`exp(-t*9)`) jusqu'à `CFrame.identity`.
- **Paramètres Roblox (`Motor6D.C0`) :** `appearDuration = 0.48 s` (profil lourd), `Base py = -0.08..+0.02 st`, `Stem py = -0.10..+0.06 st / rz = +6°..-4°`, `Limbs rz = +10°..-12°`, `Head rz = +9°..-3°`, `Hat py = +0.11 st / rz = -8°..+4°`.
- **VFX & Sons recommandés :** `Plant_Place` (`AudioConfig` catégorie `apparition`, pitch `0.90` plus grave pour la masse) + micro-éclat vert acide `AcidSplash` (`3` particules max, `0` fumée opaque, `0` shake caméra).
- **Références GW :** `bfn-51-bfn-acorn-oak-pose.jpg` (ancrage lourd *Heavy Wide Stance*), `gw1-13-gw-character-select-pose-plants-zombies.jpg` (ouverture hero framing).
- **Storyboard & Mapping :** `SB_01_Rafflesia_Apparition_Move` → `computeJuiceAdditiveOffset` canal `appearUntil` spécialisé par archétype lourd.
- **Critique / Juge / Technique / Coordinateur :** Critique `9/10` sur poids et silhouette ; Juge valide le caractère massif dès la plantation ; Technique confirme `0 ScaleTo` et `0` trafic réseau supplémentaire. **Cand B retenue.**

---

#### État 3 : `déplacement` (`N/A` locomotion continue + saut `Move` inter-vague / pelle)
- **Statut gameplay explicite :** Comme toutes les plantes enracinées de *Brainrot Garden*, `RafflesiaToxique` n'a **pas de locomotion continue sur la ligne (`N/A` walk/run)**. L'état `déplacement` correspond exclusivement au **déplacement tactique gratuit inter-vague / pelle** (`CombatEngine.MovePlantOnPlot`, action réseau `"Move"`, durée `0.32 s` -> portée à `0.40 s` pour profil lourd).

##### Candidate A — RETENUE — *Déterrage Lourd & Replantation Ancre*
- **Intention & personnalité :** Déracinement sec, bref vol compact (bras repliés contre le tronc pour rester propre pendant le `PivotTo`), puis replantation lourde qui secoue la couronne de spores.
- **Timings (`0.40 s` total) :**
  - `0.00 -> 0.06 s` (**Anticipation décollage**) : `Base` `-0.05 st`, `Stem` `+5°`.
  - `0.06 -> 0.22 s` (**Arc de saut `Move`**) : `Base` monte `+0.22 st` (`sin(u*pi)`), `Stem` bascule `-8°` vers la nouvelle case, `Limbs` rentrés `rx = +8°, rz = +10°` (compacité), `Head` légèrement rentrée `-5°`.
  - `0.22 -> 0.32 s` (**Réception / Squash**) : tassement `Base` `-0.07 st`, `Stem` `-0.06 st` (`+6°`), `Hat` lag `+0.09 st` puis `-10°` en contre-phase.
  - `0.32 -> 0.40 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
- **Paramètres Roblox (`Motor6D.C0`) :** `moveDuration = 0.40 s` (`Base py = +0.22 * arc - 0.07 * impact`, `Stem rz = -8°..+6°`, `Limbs rx = +8°, rz = +10°`, `Hat lag 0.035 s`).
- **VFX & Sons recommandés :** `Plant_Place` + `2–3` particules terre/acide (`0` ShockRing).
- **Références GW :** `gw2-19-gw-2-citron-roll-animation.jpg` (compaction de silhouette pendant un déplacement rapide), `gw1-06-gw-sunflower-heal-animation-screenshot.webp`.
- **Storyboard :** `SB_01_Rafflesia_Apparition_Move` (`Move` lourd).

##### Candidate B (Rejetée — Archivée) — *Saut Acrobate Aérien*
- **Intention :** Vrille de `180°` en yaw pendant le saut `Move` (`+0.38 st` de haut).
- **Timings :** `0.00 -> 0.06 s` anticipation, `0.06 -> 0.26 s` vrille yaw `180°` sur `Base`/`Stem`, `0.26 -> 0.36 s` réception.
- **Organes :** `Base py = +0.38 st`, `Stem ry = 180°`, `Limbs rz = -22°` grand ouverts.
- **VFX & Sons :** `Shoot_ThrowWhoosh`.
- **Références GW :** `gw2-17-gw-2-emote-gesture-dance.jpg`.
- **Raison du rejet :** **Critique & Juge** — Une vrille aérienne de `180°` détruit l'identité de plante tank lourde (et appartient à `PimentTurbo` / aux Herbes criardes).

---

### FAMILLE 3 — `anticipation`, `attaque` & `capacité spéciale` (États 4, 5 & 6)

> **Rappel Charte Juice Niveau 4 :** `plantAnticipationSec = 0.055 s`, multiplié par `1.35` (`0.074 s` – `0.10 s` dans le clip Blender) pour les unités lourdes/explosives. **`allowGroundRingNormalShot = false`**, **`0` secousse caméra sur tir normal `"H"`**, **`0` fumée opaque**.

#### Candidate A (Rejetée — Archivée) — *Souffle Linéaire Symétrique (Base v4)*
- **Intention :** Version actuelle de `PlantAnimationClips.RafflesiaToxique.Shoot` (`0.6667 s`) et `Special` (`0.7667 s`).
- **Timings :**
  - *Anticipation (`0.00 -> 0.13 s`, frame 1→4) :* `Base` `-0.05 st`, `Stem` `-0.036 st X` et `+10°` arrière, `Limbs` `+12°`, `Core` `+6°`, `Hat` `-7°`.
  - *Attaque (`0.13 -> 0.27 s`, frame 4→8) :* poussée vers `+X` (`Stem -11°`, `Limbs -15°`, `Core -10°`, `Hat +10°`).
  - *Overshoot & Retour (`0.27 -> 0.67 s`, frame 8→21) :* rebond `Stem +3°` puis retour repos.
  - *Spéciale (`0.77 s`) :* identique mais `+25 %` plus ample avec écartement `Limbs` (`±15°`).
- **VFX & Sons :** `Shoot_RafflesiaToxique` + `MuzzlePop` vert acide.
- **Références GW :** `bfn-37-bfn-snapdragon-fire-attack.jpg`.
- **Raison du rejet :** **VETO du Juge Beauté/Personnalité** — La pose est propre mais **générique** : `Head` (les 5 pétales) reste pétrifié sur `Core`, les deux canons `Limbs` ne font qu'accompagner sans contrepoids arrière (`bfn-38`), et `Special` ressemble trop à un `Shoot` un peu plus grand !

#### Candidate B (Rejetée — Archivée) — *Catapulte Cartoon Élastique*
- **Intention :** Exagération extrême façon ressort de cartoon : le tronc s'incline de `+28°` en arrière en anticipation puis fouette à `-26°` en avant sur le zombie.
- **Timings :**
  - *Anticipation (`0.00 -> 0.12 s`) :* `Stem` `+28°` arrière (`px = -0.18 st`), `Head` `+18°` vers le ciel, `Limbs` croisés devant.
  - *Attaque (`0.12 -> 0.22 s`) :* fouet `Stem` `-26°` avant (`px = +0.28 st`), `Core` `-18°`, `Hat` projeté `+0.16 st` en avant.
  - *Recoil / Overshoot (`0.22 -> 0.45 s`) :* oscillation `±10°` rapide.
  - *Retour (`0.45 -> 0.65 s`) :* amortissement.
- **VFX & Sons :** `Shoot_RafflesiaToxique` + `AcidSplash`.
- **Références GW :** `gw1-07-gw-chomper-bite-attack.jpg`.
- **Raison du rejet :** **Critique & Technique** — `-26°` + `+0.28 st` projette `Organ_Head` (`5 st` de haut, `3.9 st` de large) **à travers la case devant lui (`col + 1`)**, créant du clipping avec la plante de devant et masquant le projectile `AcidGlob` sur `800×360`.

#### Verdicts de Concurrence (Famille 3)
- **Agent Critique (zone par zone) :**
  - *Base :* A `7/10`, B `6/10` (trop relevée).
  - *Stem :* A `6/10` (courbe trop plate), B `5/10` (dépassement dans la case voisine).
  - *Limbs :* A `5.5/10` (sans rôle de contrepoids), B `6/10` (confus avec le tir central).
  - *Core :* A `6.5/10`, B `7/10` (bon impact mais trop bas en avant).
  - *Head (5 pétales) :* A `2/10` (figé !), B `7/10` (bonne ouverture mais clipping).
  - *Hat :* A `6.5/10`, B `5/10` (risque de sortie d'axe).
  - *Lisibilité `800×360` :* A `7/10`, B `4.5/10` (chevauchement case devant).
- **Agent Juge Beauté/Personnalité — VETO STRICT :**
  > **VETO sur A (trop générique, `Head` mort, `Special` indiscernable) et rejet de B (clipping case voisine).**  
  > **Refonte imposée (Candidate C) :** appliquer la règle d'or `bfn-38-bfn-snapdragon-fire-attack.jpg` : quand `Core` + gueule projettent le souffle vers `+X`, **`Limbs` (les deux bras-canons) partent en contrepoids vers l'arrière et les côtés** en tir normal (en gardant `Muzzle_Core` totalement dégagé sur `800×360`), tandis que les **5 pétales `Head` s'ouvrent en fleur prédatrice** à l'inspiration puis claquent à l'expiration. Et pour **`capacité spéciale`** (éruption Anti-Soin splash `7.5 st` / survoltage), **les 2 bio-canons `Limbs` pivotent vers l'avant** pour encadrer la purge corolle grande ouverte !

#### Candidate C — RETENUE (Refonte Post-Veto) — *Souffle du Léviathan & Purge des Bio-Canons*

##### État 4 : `anticipation` (`0.074 s` additif client / frames `1→5` `0.13 s` dans le clip Blender)
- **Intention :** Gonflement lourd de la cage thoracique et repli arrière en C : les pétales se resserrent légèrement pour concentrer le venin, puis se tendent.
- **Timings :** `0.00 -> 0.074 s` (profil Juice B lourd `0.055 × 1.35`).
- **Organes (`Motor6D.C0`) :**
  - `Base` : `py = -0.045 st` (enracinement ferme).
  - `Stem` : `px = -0.07 st`, `py = -0.06 st`, `rz = +11°` (`+0.192 rad` arrière), `ry = +3°` (légère torsion d'armement).
  - `Limbs` : `px = +0.05 st`, `rz = -8°` (bras avancés en garde pendant que le buste recule, préparant le fouet arrière).
  - `Core` : `px = -0.06 st`, `rz = +7°` (menton relevé, gueule chargée).
  - `Head` : `rz = +6°` (corolle repliée en entonnoir prêt à éclater).
  - `Hat` : `py = -0.03 st`, `rz = -7°` (couronne de spores écrasée par inertie).

##### État 5 : `attaque` (`Shoot` — `0.66 s` total dont `0.13 s` anticipation + `0.14 s` projection + `0.16 s` recoil/overshoot + `0.23 s` retour)
- **Intention :** Expiration corrosive puissante depuis `Muzzle_Core` (`AcidGlob`), avec **contrepoids arrière des `Limbs`** (`bfn-38`) et **épanouissement brutal de la corolle `Head`** pour dégager la silhouette sur mobile `800×360`.
- **Timings phase par phase :**
  - `0.00 -> 0.13 s` (**Anticipation**) : pose ci-dessus.
  - `0.13 -> 0.27 s` (**Action / Souffle `+X`**) : `Stem` fouette vers `+X` (`rz = -13°`, `px = +0.10 st`, `py = +0.04 st`) ; `Core` projette la gueule (`px = +0.12 st`, `rz = -11°`) ; **`Limbs` partent en contrepoids arrière** (`px = -0.09 st`, `rz = +18°`, `ry = ±10°` écartement latéral) ; **`Head` (5 pétales) s'ouvre en arrière** (`rz = +10°`, `py = +0.03 st`) pour encadrer la gueule comme un col de dragon ; `Hat` reste en retard (`lag 0.035 s`, `rz = +14°`).
  - `0.27 -> 0.43 s` (**Recoil & Overshoot**) : `Core` recule (`px = -0.06 st`, `rz = +5°`), `Stem` rebondit à `+4°`, `Limbs` reviennent avec inertie (`rz = -5°`), `Hat` fouette en contre-phase (`rz = -9°`, `py = +0.07 st`).
  - `0.43 -> 0.66 s` (**Retour au calme**) : interpolation douce vers `CFrame.identity` (`recDur = 0.34 s` côté additif, crossfade `0.12 s`).
- **VFX & Sons recommandés :** `Shoot_RafflesiaToxique` (`AudioConfig`, bus 3D, `Plot60`, pitch `0.93–1.06`) ; `MuzzlePop` sur `Muzzle_Core` (`AcidSplash`, `3–4` gouttelettes vert lime `#AEFF4E` + cœur `#AE44E2`, `Trail = AcidDrip` `0.20 s`) ; **`0` `ShockRing` au sol (`allowGroundRingNormalShot = false`)**, **`0` secousse caméra**.

##### État 6 : `capacité spéciale` (`Special` — `0.84 s` — Décharge Anti-Soin Splash `7.5 st` / Purge des Bio-Canons)
- **Intention :** Contrairement au tir normal `Shoot`, `RafflesiaToxique` engage ici **toute son artillerie** : les deux bio-canons `Limbs` (`Muzzle_L` / `Muzzle_R`) s'arment vers le haut puis s'abattent vers `+X` en même temps que la gueule centrale et les 5 pétales !
- **Timings phase par phase (`0.84 s` = `25 frames @ 30 FPS`) :**
  - `0.00 -> 0.17 s` (**Anticipation lourde + Squash**) : `Base` `-0.08 st`, `Stem` `+15°` arrière, `Limbs` levés en arche (`rz = +22°`, `rx = ±14°`), `Head` resserrée (`rz = -6°`).
  - `0.17 -> 0.34 s` (**Éruption Multi-Sockets**) : `Base` détend `+0.03 st`, `Stem` `-15°` vers `+X`, `Core` `+0.14 st` avant (`rz = -14°`), **`Limbs` verrouillent les deux canons devant** (`rz = -20°`, `px = +0.14 st`, `Muzzle_L/R` alignés sur la ligne), **`Head` s'écarte à fond** (`rz = +14°`, `py = +0.06 st`), `Hat` propulsé `+0.12 st`.
  - `0.34 -> 0.54 s` (**Recoil hydraulique & Overshoot**) : double pulsation amortie (`22 Hz` décroissant) sur `Limbs` et `Hat` (`rz = -12° -> +5°`).
  - `0.54 -> 0.84 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
- **VFX & Sons recommandés :** `Impact_Acid` + `Shoot_RafflesiaToxique` ; `AcidSplash` sur `Muzzle_Core` + mini-jets latéraux sur `Muzzle_L`/`Muzzle_R` (`<= 6` particules total) + flaque acide translucide au point d'impact (`7.5 st`, `Transparency >= 0.55`, durée `<= 0.42 s`, `0` fumée opaque).
- **Références GW & Transposition :** `bfn-37-bfn-snapdragon-fire-attack.jpg` (poussée de gueule vers la cible), `bfn-38-bfn-snapdragon-fire-attack.jpg` (ailes/membres en contrepoids arrière en tir normal), `gw2-26-gw-2-imp-z-mech-pose.png` (canons latéraux en tir lourd pour `Special`), `bfn-46-bfn-character-select-animation.jpg`.
- **Storyboard & Mapping :** `SB_01_Rafflesia_Attaque_Speciale` (`Shoot` + `Special`).

---

### FAMILLE 4 — `dégâts` & `ralentissement` (États 7 & 8)

#### État 7 : `dégâts` (`Hit` `0.44 s` + `TriggerStunAt` Boss)
##### Candidate A — RETENUE — *Encaissement de Colosse & Vibration Charnue*
- **Intention & personnalité :** Une morsure de zombie ou une onde de Boss ne fait pas voler Rafflesia comme un roseau : ses racines `Base` tiennent bon tandis que l'impact traverse le tronc en torsion latérale et fait frémir la corolle épaisse.
- **Timings phase par phase (`0.44 s`) :**
  - `0.00 -> 0.04 s` (**Anticipation choc**) : compression brute `Base` `-0.05 st`.
  - `0.04 -> 0.14 s` (**Impact / Recul asymétrique**) : `Stem` recule et tord (`rz = +12°`, `ry = -7°`, `rx = -5°`), `Core` encaisse (`rz = +8°`, `px = -0.08 st`), `Head` (5 pétales) vibre en contre-choc (`rz = -8°`, `rx = +6°`), `Limbs` s'écartent par réflexe (`rz = +12°`, `rx = ±8°`).
  - `0.14 -> 0.28 s` (**Overshoot charnu**) : retour élastique vers l'avant (`Stem -5°`, `Head +5°`, `Hat` fouetté `+0.07 st` avec retard `0.035 s`).
  - `0.28 -> 0.44 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
  - *(Si `stunUntil > now` par Boss : tremblement haute fréquence `44 Hz` sur `Stem`/`Core`/`Head`/`Hat` d'amplitude `±4.5°` sous les 3 étoiles).*
- **VFX & Sons recommandés :** `Zombie_Bite` (`AudioConfig`) + micro-éclats `CartoonImpact` (`2–3` part.), `0 Highlight`.
- **Références GW :** `bfn-37-bfn-snapdragon-fire-attack.jpg` (réaction action-réaction), `bfn-51-bfn-acorn-oak-pose.jpg` (résistance d'un tank lourd).
- **Storyboard :** `SB_01_Rafflesia_Degats_Slow`.

##### Candidate B (Rejetée — Archivée) — *Cabriole Éjectée*
- **Intention :** Projection violente en arrière à `+24°` avec décollement de la `Base` (`+0.14 st`).
- **Timings :** `0.00 -> 0.12 s` bascule `+24°`, `0.12 -> 0.36 s` oscillation longue.
- **Raison du rejet :** **Critique & Juge** — Contredit la nature de tank lourd (`PV 165`, racines massives) et risque de traverser la plante derrière (`col - 1`).

#### État 8 : `ralentissement` (`IsSlowed` — Gel / `ZombieCryo`)
##### Candidate A (Rejetée — Archivée) — *Frisson Standard Controller*
- **Intention :** Simple tremblement `±2.5°` (`sin(now * 28)`) avec abaissement `-0.05 st`.
- **Raison du rejet :** **Critique** — Trop proche d'une vibration générique ; ne montre pas les pétales engourdis par le froid.

##### Candidate B — RETENUE — *Corolle Recroquevillée & Frisson Grave*
- **Intention & personnalité :** Sous le gel, la fleur toxique se recroqueville comme une plante frileuse tout en claquant des pétales à fréquence plus grave (`20 Hz` au lieu de `28 Hz` pour respecter la masse).
- **Timings (état continu tant que `isSlowed == true`) :**
  - Posture de base maintenue : `Stem` tassé (`py = -0.07 st`, `rz = -5°` penché en avant frileux), `Limbs` serrés (`rz = +9°`), **`Head` (pétales) rabattu vers le visage (`rz = -7°`)**, `Hat` incliné (`rz = -6°`).
  - Superposition frisson : `sin(now * 20 + seedPhase) * 3.0°` en roll sur `Stem`, `Head` et `Hat` (cadence de repos divisée par ~`0.5` sur le clip `Idle`).
  - **Sortie :** crossfade `0.12 s` vers `Idle` normal dès `IsSlowed == false`.
- **VFX & Sons recommandés :** Teinte givrée légère (déjà gérée sur projectile/aura `Gel`, `0 Highlight`).
- **Références GW :** `bfn-48-bfn-character-select-animation.jpg` (posture de garde repliée sur soi).
- **Storyboard :** `SB_01_Rafflesia_Degats_Slow`.

---

### FAMILLE 5 — `soin/boost` (État 9 : `Heal` `0.45 s` & `JB` Coup de Jus `4.0 s`)

##### Candidate A (Rejetée — Archivée) — *Sautillement Générique*
- **Intention :** Utilise le sautillement uniforme `math.abs(math.sin(now * 16))` de `PlantAnimationController.luau:584-601`.
- **Raison du rejet :** **Juge** — Fait sauter la lourde Rafflesia sur place comme un ressort léger, effaçant sa personnalité de caïd survolté.

##### Candidate B — RETENUE — *`Heal` Respiration Régénérante & `JB` Surpression de Turbine Acide (`4.0 s`)*
- **Intention & personnalité :**
  - **`Heal` (`0.45 s`) :** Onde ascendante douce — la fleur s'étire vers le haut (`+0.08 st`), ouvre les pétales `Head` (`+7°`) pour boire le soin, puis se repose.
  - **`JB` Coup de Jus (`4.0 s`) :** La plante passe en mode **« Survoltage Toxique »** : au lieu de sautiller bêtement, elle **pompe rythmiquement** de la base aux canons (`~2.4 Hz`, rythme d'un moteur V8 toxique), `Limbs` prêts en avant, corolle grande ouverte palpitante, `Hat` crachant l'élan en contre-phase.
- **Timings :**
  - *`Heal` (`0.45 s`) :* `0.00 -> 0.10 s` tassement `-0.03 st` → `0.10 -> 0.28 s` élévation `Stem +0.07 st`, `Head +7°`, `Limbs +10°` → `0.28 -> 0.45 s` retour calme.
  - *`JB` (`4.00 s`, clip boucle `0.80 s` + enveloppe fade-out `0.35 s`) :* cycles de `0.40 s` : `Base py = -0.02..+0.03 st`, `Stem rz = -6°..+5°` + `py = +0.06 st`, `Limbs` alternance gauche/droite `ry = ±10°, rz = -8°..+6°` (canons armés !), `Core px = +0.05 st`, `Head` ouverture `rz = +6° ± 3°`, `Hat py = +0.08 st` avec lag `0.035 s`.
- **VFX & Sons recommandés :** `Plant_Fertilize` / `Orb_Collect` ; anneau/aura dorée `JB` (`VFXManager`, sans boucher les lignes).
- **Références GW :** `gw1-05-gw-sunflower-heal-animation-screenshot.jpg` (ouverture radiale sur soin), `bfn-45-bfn-zombie-victory-pose.jpg` (assurance/flex de surpuissance).
- **Storyboard :** `SB_01_Rafflesia_Soin_Boost`.

---

### FAMILLE 6 — `mort` (`PDeath`) & `victoire/réaction` (`Victory`) (États 10 & 11)

#### État 10 : `mort` (`PDeath` — Contrat Clone Client Détaché `0.42 s`)
> **Contrat Technique Obligatoire :** Lorsque `CombatEngine.removePlantFromPlot` appelle `:Destroy()`, le rig serveur disparaît immédiatement. Le client instancie un **clone visuel client détaché** (`SkipRig = true`, aucune physique, géré par `Trove` + `Debris` `0.45 s`) pour jouer l'animation `PDeath` de `0.42 s` sans bloquer la case (le joueur peut replanter aussitôt !).

##### Candidate A (Rejetée — Archivée) — *Disparition Rétrécie Simple*
- **Intention :** Rétrécissement uniforme linéaire (`ScaleTo 1.0 -> 0.05` sur le clone détaché).
- **Raison du rejet :** **Critique & Juge** — Trop sec/clinique, similaire à un pop d'objet UI, sans aucune dramaturgie florale.

##### Candidate B — RETENUE — *Flétrissement Charnu en Spirale & Chute de Couronne (`0.42 s`)*
- **Intention & personnalité :** La corolle s'affaisse d'un coup, le tronc s'effondre en spirale molle vers le sol pendant que la couronne `Hat` bascule sur le côté avant de se dissoudre proprement.
- **Timings phase par phase (`0.42 s` sur clone client détaché) :**
  - `0.00 -> 0.07 s` (**Choc final / Pop**) : sursaut vertical bref `+0.06 st` sur `Core`, `Head` s'ouvre de `+8°` sous l'impact.
  - `0.07 -> 0.28 s` (**Flétrissement & Torsion**) : `Stem` s'écrase (`py = -0.35 st`, `rz = -32°` affaissé avant, `ry = +22°`), `Limbs` tombent inertes (`rz = +28°`, `rx = ±18°`), `Head` (5 pétales) se replie vers le bas (`rz = -26°`), `Hat` décroche visuellement vers l'avant (`py = -0.22 st`, `rz = -35°`).
  - `0.28 -> 0.42 s` (**Squash-shrink propre**) : sur le clone client détaché (hors `Motor6D` actif de parcelle), tassement vertical final (`Y * 0.25`, `XZ * 1.18`) + montée de `Transparency -> 1` puis destruction par `Trove`.
- **VFX & Sons recommandés :** `Plant_Death` (`AudioConfig`, `Plot60`) + `AcidSplash` (`4–5` gouttelettes tombantes, `0` fumée opaque).
- **Références GW :** `bfn-35-bfn-emote-pose.jpg` (changement de niveau vertical vers le sol), `gw1-09-gw-chomper-bite-attack.webp`.
- **Storyboard :** `SB_01_Rafflesia_Mort_Victoire` (`PDeath`).

#### État 11 : `victoire/réaction` (`Victory` via `WaveCleared`, `1.60 s`)
##### Candidate A — RETENUE — *Double Flex de Caïd & Soupir Triomphant*
- **Intention & personnalité :** Zéro danse sautillante générique ! `RafflesiaToxique` bombe le torse, lève ses deux bio-canons `Limbs` en **double flex de gros bras** (clin d'œil viril décalé) puis lâche un hochement de tête satisfait vers le joueur/ligne nettoyée.
- **Timings phase par phase (`1.60 s` total, fade-out `0.35 s`) :**
  - `0.00 -> 0.18 s` (**Préparation**) : tassement `Base` `-0.04 st`, `Stem` `+6°`.
  - `0.18 -> 0.72 s` (**Double Flex**) : `Stem` se dresse (`-4°` avant, `+0.06 st`), `Limbs` montent et se ferment en arc musclé (`rz = +16°`, `ry = ±14°`, `rx = ±12°`), `Head` s'ouvre grand fièrement (`rz = +10°`), `Core` hoche 2 fois (`rz = ±6°`).
  - `0.72 -> 1.25 s` (**Salut / Hochement satisfait**) : petit battement des canons + rotation `Core` `ry = +8°` puis `-8°`, `Hat` suit à `0.035 s` de retard.
  - `1.25 -> 1.60 s` (**Retour au calme**) : fade doux vers `Idle`.
- **VFX & Sons recommandés :** Aucun spam sonore (l'event `WaveCleared` joue déjà son audio HUD) ; `2–3` micro-étincelles vert/or discrètes autour de la couronne en `Élevé` (`0` blocage HUD `800×360`).
- **Références GW :** `bfn-45-bfn-zombie-victory-pose.jpg` (*Double Bicep Flex* transposé en caïd floral sans copier le zombie), `gw2-31-gw-2-victory-podium-plants-zombies.jpg` (podium différencié par personnalité).
- **Storyboard :** `SB_01_Rafflesia_Mort_Victoire` (`Victory`).

##### Candidate B (Rejetée — Archivée) — *Danse Twist Rapide*
- **Intention :** Sautillement rapide `10.5 rad/s` et twist de hanches `±18°` identique aux plantes légères.
- **Raison du rejet :** **Juge & Critique** — Rend toutes les plantes indiscernables en fin de vague et fait trop « léger » pour un colosse de `390 $`.

---

## 4. Table de Correspondance Storyboards → `Motor6D.C0` (`RafflesiaToxique`)

| Storyboard ID | État(s) couverts | Clip / Canal Luau cible | Pics clés `Motor6D.C0` (en studs & degrés) |
| :--- | :--- | :--- | :--- |
| `SB_01_Rafflesia_Idle` | `idle` | `CLIPS.RafflesiaToxique.Idle` (`2.10 s`, loop) | `Base py=±0.025`, `Stem rz=±3.2°`, `Limbs ry=±3.5°/rz=±4°`, `Core rz=∓3.2°`, `Head rz=±4.5°` (`LOCKED_HEAD=nil`), `Hat py=±0.045/lag 0.035s` |
| `SB_01_Rafflesia_Apparition_Move` | `apparition`, `déplacement` | `appearUntil` (`0.48 s`) / `moveUntil` (`0.40 s`) | Apparition: `Base py=-0.08`, `Limbs rz=-12°`, `Head rz=+9°`; Move: `Base py=+0.22`, `Limbs rx=+8°/rz=+10°` |
| `SB_01_Rafflesia_Attaque_Speciale` | `anticipation`, `attaque`, `capacité spéciale` | `Shoot` (`0.66 s`) + `Special` (`0.84 s`) + Juice `0.074 s` | Ant: `Stem rz=+11°`, `Core px=-0.06`; Attaque: `Core px=+0.12/rz=-11°`, `Limbs px=-0.09/rz=+18°` (contrepoids), `Head rz=+10°`; Spéciale: `Limbs rz=-20°/px=+0.14` |
| `SB_01_Rafflesia_Degats_Slow` | `dégâts`, `ralentissement` | `Hit` (`0.44 s`), `stunUntil`, `isSlowed` | Hit: `Stem rz=+12°/ry=-7°`, `Head rz=-8°`; Slow: `Stem py=-0.07/rz=-5°`, `Head rz=-7°`, frisson `20 Hz ±3°` |
| `SB_01_Rafflesia_Soin_Boost` | `soin/boost` | `healUntil` (`0.45 s`) + `JB` (`4.00 s`) | Heal: `Stem py=+0.07`, `Head rz=+7°`; JB: pompe `2.4 Hz` `Stem rz=-6°..+5°`, `Limbs ry=±10°/rz=-8°` |
| `SB_01_Rafflesia_Mort_Victoire` | `mort` (`PDeath`), `victoire/réaction` | Clone `PDeath` (`0.42 s`), `victoryUntil` (`1.60 s`) | PDeath: `Stem py=-0.35/rz=-32°`, `Head rz=-26°`, shrink final; Victory: `Limbs rz=+16°/ry=±14°`, `Head rz=+10°` |
