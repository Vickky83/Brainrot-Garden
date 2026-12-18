# Concurrence d'Animation — Pilote 02 : `PimentTurbo`

> **Statut :** Dossier de préparation isolé (`M1A`) — Aucun fichier source du jeu modifié.  
> **Rôle Gameplay :** Tireur Rapide & Aura (`Feu`, `BrainrotCore`, coût `120 $`, `PV 90`, `cadence 0.85 s`, `dégâts 12`, `auraSpeedBonus = +25 %` sur les 4 voisins cardinaux, `animArchetype = "Aura"`).  
> **Personnalité cible :** **Pilote de course hyperactif sous caféine** — nervosité électrique, moteur qui ronronne à l'arrêt, drapeaux à damier en agitation permanente, dash aérodynamique vers `+X` à chaque crachat de flamme et pulsation d'aura turbo sur ses voisins.

---

## 1. Anatomie Rig 6 Organes & Diagnostic Technique de Base

Mesures extraites de `copies_ref/rigs/PimentTurbo/PimentTurbo_final.blend` (converties en studs Roblox via `SCALE_TO_STUDS = 3.5714`) et croisées avec `PlantAssembler.luau`, `PlantAnimationClips.luau`, `VFXConfig.luau` et `AudioConfig.luau` :

| Organe (`Motor6D`) | Parent rig | Boîte englobante approx. (studs) | Rôle anatomique & sockets | Contrainte critique hybride & animation |
| :--- | :--- | :--- | :--- | :--- |
| **`Root`** | `—` | Pivot `(0, 0, 0)` | Seule pièce `Anchored = true` (`CanCollide = false`). | Jamais animé directement. |
| **`Base`** | `Root` | `X[-0.18, +0.73]`, `Z[-0.91, +0.91]`, `Y[0.00, 0.68]` | Chaussures / pédales racing basses (`Attach_Top = 0.59 st`). | Très agile : petits rebonds rapides / appui en pointe vers `+X`. |
| **`Stem`** | `Base` | `X[-0.86, +0.59]`, `Z[-0.99, +0.99]`, `Y[0.40, 2.74]` | Corps fuselé avec **doubles pots d'échappement arrière** (`X = -0.86 st`). | Bascule dynamique vers l'avant (`-rz`) pour exposer les échappements. |
| **`Limbs`** | `Stem` | `X[-0.16, +0.80]`, `Z[-2.36, +2.35]`, `Y[1.35, 2.61]` | **Drapeaux à damier racing gauche/droite** (`4.71 st` d'envergure !). `Limbs_Muzzle_L/R` sur mesh mais `isArmedLimbs = false`. | Étant très larges (`±2.36 st`), limiter l'écartement latéral pour zéro chevauchement en grille `800×360` ; rôle clé pour signaler l'aura `+25 %` ! |
| **`Core`** | `Stem` | `X[-0.59, +0.76]`, `Z[-0.66, +0.66]`, `Y[2.31, 3.57]` | Tête de piment flamme expressive (`Muzzle_Core` à `(+0.80, 2.77, 0)`). | Porte le tir rapide `shooter_single` (`0.85 s`) et les micro-vibrations moteur. |
| **`Head`** | `Core` | `X[-0.71, +0.50]`, `Z[-0.89, +0.89]`, `Y[2.14, 2.60]` | Collerette / calice vert du col (`Attach_Bottom = 2.32 st`, `Attach_Hat = 3.14 st`). | **Verrouillé sur `Core`** (`LOCKED_HEAD_SPECIES.PimentTurbo = true`). |
| **`Hat`** | `Head` | `X[-0.88, +0.86]`, `Z[-0.89, +0.89]`, `Y[2.52, 4.58]` | **Casque racing** enveloppant le sommet/arrière de `Core`. | **Garde-fou clipping critique** : le casque descend jusqu'à `Y = 2.52 st` autour de `Core` (`2.31..3.57 st`) → `Hat` pitch borné à `[-12°, +10°]` avec `hatFollowThroughLag = 1.00`. |

### Décisions Architecturales Verrouillées (`M2B` / `M3`)
1. **Maintien strict `LOCKED_HEAD_SPECIES.PimentTurbo = true` :**
   - `Organ_Head` est une collerette basse (`Y = 2.14..2.60 st`) enchâssée sous `Organ_Core` et sous le casque `Organ_Hat` (`Y = 2.52..4.58 st`).
   - Laisser `Head` verrouillé à `CFrame.identity` évite tout déboîtement de la collerette et stabilise le pivot du casque `Hat`. Toute l'expressivité faciale passe par `Core` + le suivi sec du casque `Hat`.
2. **Statut `isArmedLimbs = false` & Traitement du manque `Special` / `JB` :**
   - `PimentTurbo` tire depuis **`Muzzle_Core`** toutes les `0.85 s` (`cadence rapide`, `0.38 s` sous `JB` avec plancher `0.25 s` !). Ses `Limbs` (drapeaux à damier) ne sont pas des armes : `isArmedLimbs = false` reste **exact**.
   - **Manque actuel corrigé :** dans `PlantAnimationClips.luau:2357-2437`, `PimentTurbo` n'a que `Idle`, `Shoot`, `Hit` — pas de clip `Special` ni `JB` ! Or `PlantAssembler` lui donne `animArchetype = "Aura"` (`auraSpeedBonus = 0.25`). La refonte dote `PimentTurbo` d'un **clip `Special` (Impulsion Aura Drapeaux)** et d'un **clip `JB` (Mode Nitro Overdrive `4.0 s`)**.
   - **Contrainte cadence `0.85 s` (et `0.38 s` sous `JB`) :** les clips `Shoot` doivent rester courts (`<= 0.46 s`, recul additif `0.26–0.32 s`) pour ne jamais « manger » le tir suivant ni saturer la file.

---

## 2. Synthèse de Couverture des 11 États & Historique des Vetos

| # | État | Famille | Candidate Retenue | Décision Concurrence | Storyboard associé |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **1** | `idle` | Famille 1 | **Cand B** | Retenue (ralenti moteur nervosité racing + drapeaux vifs `1.15 s`) | `SB_02_Piment_Idle_Boost` |
| **2** | `apparition` | Famille 2 | **Cand B** | Retenue (vrille racing serrée `360°` / freinage dérapé) | `SB_02_Piment_Apparition_Move` |
| **3** | `déplacement` | Famille 2 | **`N/A` continu + `Move` Cand B** | Enracinée (`N/A` locomotion) + saut fusée incliné `0.28 s` | `SB_02_Piment_Apparition_Move` |
| **4** | `anticipation` | Famille 3 | **Cand C (Refonte post-Veto)** | Veto Juge sur A & B → Pose « Ninja Dash » ramassée `0.055 s` | `SB_02_Piment_Attaque_Speciale` |
| **5** | `attaque` | Famille 3 | **Cand C (Refonte post-Veto)** | Veto Juge → Crachat claqué + kick arrière des échappements `0.46 s` | `SB_02_Piment_Attaque_Speciale` |
| **6** | `capacité spéciale` | Famille 3 | **Cand C (Refonte post-Veto)** | Veto Juge → Vague d'aura drapeaux croisés + surrégime (`0.60 s`) | `SB_02_Piment_Attaque_Speciale` |
| **7** | `dégâts` | Famille 4 | **Cand B** | Retenue (sursaut électrique sec + rebond casque sans clipping) | `SB_02_Piment_Degats_Slow` |
| **8** | `ralentissement` | Famille 4 | **Cand A** | Retenue (moteur qui toussote / hoquet gelé `IsSlowed`) | `SB_02_Piment_Degats_Slow` |
| **9** | `soin/boost` | Famille 5 | **Cand B** | Retenue (`Heal` plein d'essence + `JB` Nitro Overdrive `4.0 s`) | `SB_02_Piment_Idle_Boost` |
| **10** | `mort` | Famille 6 | **Cand B** | Retenue (`PDeath` clone client `0.42 s` tête-à-queue & explosion pétard) | `SB_02_Piment_Mort_Victoire` |
| **11** | `victoire/réaction` | Famille 6 | **Cand B** | Retenue (drapeau à damier brandi façon podium F1 `1.60 s`) | `SB_02_Piment_Mort_Victoire` |

---

## 3. Concurrence Détaillée par Famille d'Animation

---

### FAMILLE 1 — `idle` (État 1 : Ralenti Moteur Racing)

#### Candidate A (Rejetée — Archivée) — *Oscillation Rapide Standard (`1.37 s`)*
- **Intention & personnalité :** Version actuelle d'`animate_pilot_7_rework.py` (`1.3667 s`, `42 frames`) : rebond de base `±0.035 st`, balancement des bras drapeaux à double fréquence `±6°/±7°`, casque quasiment neutre.
- **Timings (`1.37 s`) :** cycle régulier symétrique (`0 -> 0.34 -> 0.68 -> 1.03 -> 1.37 s`).
- **Mouvements (`Motor6D.C0`) :** `Base py = 0.035 * |sin(w*2)|`, `Stem ±3°`, `Limbs rx = 6°*sin(w*2), rz = 7°*cos(w*2)`, `Core ry = 4.5°*sin(w)`, `Head` ignoré (`LOCKED_HEAD`), `Hat ±2°`.
- **VFX & Sons :** Aucun son ; micro-braises `CartoonFireBlast` rares en `Élevé`.
- **Références GW :** `gw1-03-gw-peashooter-idle-pose-screenshot.webp`.
- **Storyboard :** `SB_02_Piment_Idle_Boost` (panneau rejeté A).
- **Raison du rejet :** **Critique & Juge** — Trop lisse et neutre verticalement : un piment de course avec pots d'échappement doit être **penché en avant en posture de départ (`Line of Action`)**, pas droit comme un piquet !

#### Candidate B — RETENUE — *Ralenti V8 Nerveux & Drapeaux en Alerte (`1.15 s`)*
- **Intention & personnalité :** Posture de sprinteur prêt à bondir (`Stem` incliné en avant de `-4°` permanent comme base d'idle !), micro-vibrations rapides de « ralenti moteur » sur `Core` et `Base`, et drapeaux à damier `Limbs` qui battent de façon asymétrique au vent de course.
- **Timings phase par phase (`1.15 s` = `35 frames @ 30 FPS`, boucle exacte) :**
  - `0.00 -> 0.28 s` (**Double coup de gaz 1**) : `Base` tape vite `py = +0.04 st -> 0.00`, `Stem` pique légèrement vers `+X` (`rz = -6°`), `Core` regarde à droite (`ry = -5°`) puis gauche (`+5°`).
  - `0.28 -> 0.58 s` (**Tension & Rebond drapeaux**) : `Limbs` claquent en opposition de phase (`rx = +8°`, `rz = -6°`, `ry = +7°`), `Hat` (casque) rebondit avec retard (`py = +0.035 st`, `rz = +4°`).
  - `0.58 -> 0.87 s` (**Double coup de gaz 2 asymétrique**) : petit sursaut `Base py = +0.03 st`, `Core` hoche vite vers `+X` (`rz = -4°`), échappements arrière vibrent (`Stem rz = -3°..-7°`).
  - `0.87 -> 1.15 s` (**Retour continu**) : raccord exact à la frame `1` (`seam = 0.000°`).
- **Paramètres Roblox précis (`Motor6D.C0 = baseC0 * finalCF`) :**

| Organe | Translation `(px, py, pz)` studs | Rotation `(rx, ry, rz)` degrés | Courbe & Phase | Compatibilité Hybrides |
| :--- | :--- | :--- | :--- | :--- |
| **`Base`** | `py = 0.038 * |sin(w*2)|` | `rx = 2.0 * sin(w*2)`, `rz = -2.0 + 1.5 * cos(w*2)` | Double battement rapide | `0 ScaleTo` |
| **`Stem`** | `px = 0.02 * sin(w*2)` | `rx = 2.5 * sin(w)`, `ry = 3.0 * sin(w*2)`, `rz = -4.2 + 2.8 * cos(w*2)` | Posture penchée `+X` | Met en valeur les pots arrière |
| **`Limbs`** | `py = 0.025 * sin(w*2)` | `rx = 7.5 * sin(w*2)`, `ry = 5.0 * cos(w)`, `rz = 6.0 * cos(w*2)` | Drapeaux vifs contenus | Compact `<= ±2.3 st` (`800×360` sûr) |
| **`Core`** | `px = 0.02 * cos(w*2)` | `ry = 5.5 * sin(w - 0.3)`, `rz = -2.5 * sin(w*2)` | Micro-coups d'œil vifs | Supporte lunettes/casques |
| **`Head`** | `(0, 0, 0)` | `(0, 0, 0)` | `LOCKED_HEAD_SPECIES = true` | Zéro drift collerette |
| **`Hat`** | `py = 0.03 * |sin(w*2 - 0.6)|` | `rx = 2.0 * sin(w - 0.6)`, `rz = 3.0 * cos(w*2 - 0.6)` | `hatSmoothAlpha` (`lag 1.00`) | Borné `<= ±5°` (0 clipping visage) |

- **VFX & Sons synchronisés :** Aucun son (cadence de tir déjà très présente). Micro-étincelles chaudes orange `#FFD428` discrètes derrière les échappements en `Élevé` uniquement (`rate 1.8/s`, coupées en `Léger`).
- **Références GW & Transposition :**
  - `bfn-40-bfn-nightcap-pose.webp` (posture basse inclinée en avant *Low Ninja Dash*, transposée en posture de départ F1).
  - `gw2-20-gw-2-citron-roll-animation.jpg` (lisibilité des accessoires `Hat` en groupe sur une grille serrée).
- **Storyboard & Mapping :** `SB_02_Piment_Idle_Boost` (`CLIPS.PimentTurbo.Idle`, `1.15 s`, `loop = true`).
- **Agent Critique / Juge / Technique / Coordinateur :** Critique `8.5/10` (très haute lisibilité `800×360` grâce au profil incliné vers `+X`) ; Juge valide l'énergie nerveuse ; Technique vérifie zéro clipping du casque sur `Core`. **Cand B retenue.**

---

### FAMILLE 2 — `apparition` & `déplacement` (États 2 & 3)

#### État 2 : `apparition` (`AppearPlayed`, `0.34 s`)
##### Candidate A (Rejetée — Archivée) — *Petit Bond Vertical Simple*
- **Intention :** Enveloppe standard `0.34 s` (`Base py = +0.08 st`, `Stem rz = ±4.5°`).
- **Raison du rejet :** **Juge** — Trop banale, aucune trace de l'identité « Turbo Racing ».

##### Candidate B — RETENUE — *Vrille Turbo & Freinage Piste (`0.34 s`)*
- **Intention & personnalité :** `PimentTurbo` arrive comme un bolide qui fait un **360° serré** en l'air puis plante ses deux chaussures racing en dérapage avant (`-rz -> +rz`), drapeaux claqués en l'air !
- **Timings phase par phase (`0.34 s`) :**
  - `0.00 -> 0.16 s` (**Action / Vrille serrée**) : `Base` monte `+0.14 st` pendant une rotation yaw rapide `0 -> 360°` (`ry = 2*pi*u`) sur `Stem`/`Core`, `Limbs` serrés (`rx = +12°`) pour rester à l'intérieur de la case.
  - `0.16 -> 0.25 s` (**Freinage Squash**) : atterrissage sec `Base py = -0.05 st`, `Stem` pique vers l'avant (`rz = -12°`, `px = +0.07 st`), `Limbs` s'ouvrent en V (`rz = +16°`, `ry = ±12°`).
  - `0.25 -> 0.34 s` (**Overshoot Casque & Retour**) : `Hat` bascule brièvement en avant (`-9°`, borné anti-clipping) puis revient exact à `CFrame.identity`.
- **VFX & Sons :** `Plant_Place` (pitch `1.08` dynamique) + `2–3` étincelles orange au pied (`0` ShockRing).
- **Références GW :** `gw2-17-gw-2-emote-gesture-dance.jpg` (vrille acrobatique rapide lisible en vignette), `gw2-21-gw-2-citron-roll-animation.jpg`.
- **Storyboard :** `SB_02_Piment_Apparition_Move`.

#### État 3 : `déplacement` (`N/A` locomotion continue + saut `Move` inter-vague `0.28 s`)
- **Statut gameplay explicite :** **`N/A` locomotion continue sur la ligne** (plante enracinée). Canal `"Move"` inter-vague / pelle uniquement.

##### Candidate A (Rejetée — Archivée) — *Saut Standard `0.32 s`*
- **Intention :** Arc vertical symétrique générique.
- **Raison du rejet :** **Critique** — Manque d'élan aérodynamique.

##### Candidate B — RETENUE — *Sprint Fusée Incliné (`0.28 s`)*
- **Intention & personnalité :** Plus nerveux et court que la moyenne (`0.28 s` vs `0.32 s`), incliné à `-16°` vers la nouvelle tuile comme une flèche rouge.
- **Timings (`0.28 s`) :** `0.00 -> 0.04 s` squash `-0.04 st` → `0.04 -> 0.18 s` arc `Base py = +0.26 st`, `Stem rz = -16°`, `Limbs` rabattus en ailerons arrière (`rz = +18°`) → `0.18 -> 0.24 s` réception `rz = +8°` → `0.24 -> 0.28 s` retour `CFrame.identity`.
- **VFX & Sons :** `Plant_Place` + `2` étincelles de dérapage (`0` en `Léger`).
- **Références GW :** `bfn-40-bfn-nightcap-pose.webp`, `gw2-21-gw-2-citron-roll-animation.jpg`.
- **Storyboard :** `SB_02_Piment_Apparition_Move`.

---

### FAMILLE 3 — `anticipation`, `attaque` & `capacité spéciale` (États 4, 5 & 6)

> **Contrainte cadence :** `PimentTurbo` tire toutes les **`0.85 s`** (`~0.38 s` sous Coup de Jus `4 s`). Ses clips `Shoot` doivent durer **`0.46 s`** max pour que chaque tir soit net et lisible même en rafale !

#### Candidate A (Rejetée — Archivée) — *Coup de Tête Simple (`0.57 s`)*
- **Intention :** Version actuelle d'`animate_pilot_7_rework.py` (`18 frames = 0.5667 s`) : recul arrière `+9°`, coup de tête avant `-12°`, drapeaux synchrones.
- **Timings :** `0.00 -> 0.13 s` anticipation arrière, `0.13 -> 0.27 s` tir avant, `0.27 -> 0.57 s` retour.
- **VFX & Sons :** `Shoot_PimentTurbo` + `MuzzlePop` feu.
- **Références GW :** `gw1-02-gw-peashooter-idle-pose-screenshot.jpg`.
- **Raison du rejet :** **VETO du Juge & Technique** — `0.57 s` est trop mou pour un piment « Turbo » à `0.85 s`, pas de clip `Special` pour son aura `+25 %`, et le mouvement ressemble à un `PistoSigma` accéléré.

#### Candidate B (Rejetée — Archivée) — *Tourbillon Flammes `360°` à Chaque Tir*
- **Intention :** À chaque tir de `0.85 s`, le piment fait un tour complet sur lui-même (`ry = 360°`) en crachant.
- **Timings :** `0.00 -> 0.06 s` squash, `0.06 -> 0.30 s` toupie `360°`, `0.30 -> 0.48 s` arrêt brusque.
- **Raison du rejet :** **VETO Critique & Technique** — À `0.38 s` d'intervalle sous `JB`, une toupie de `360°` toutes les `0.38 s` devient un flou illisible qui brise l'orientation visuelle vers `+X` sur `800×360` !

#### Verdicts de Concurrence (Famille 3)
- **Agent Critique (zone par zone) :**
  - *Base :* A `6/10` (trop statique), B `4/10` (tournis constant).
  - *Stem/Échappements :* A `5.5/10` (on ne sent pas la poussée des pots), B `5/10`.
  - *Limbs/Drapeaux :* A `6/10`, B `4/10` (encombrants en rotation `360°`).
  - *Core :* A `6.5/10`, B `3/10` (perd la cible des yeux).
  - *Hat/Casque :* A `7/10`, B `5/10`.
  - *Lisibilité `800×360` :* A `7/10`, B `3/10`.
- **Agent Juge Beauté/Personnalité — VETO STRICT :**
  > **VETO sur A (trop proche d'un PistoSigma banal, aucun clip `Special` pour son Aura `+25 %`) et sur B (toupie illisible sous `JB`).**  
  > **Refonte imposée (Candidate C) :** garder le regard verrouillé sur `+X` (comme `bfn-40` / `gw2-20`), utiliser **une compression « départ arrêté » ultracourte (`0.055 s`)** suivie d'un **crachat claqué avec recul des pots d'échappement** (`0.46 s`), et créer une vraie **animation `Special` d'Aura Turbo (`0.60 s`)** où `PimentTurbo` croise et claque ses drapeaux à damier en l'air pour « donner le top départ » aux plantes voisines !

#### Candidate C — RETENUE (Refonte Post-Veto) — *Crachat Nitro & Signal de Départ Aura*

##### État 4 : `anticipation` (`0.055 s` additif Juice B / `0.067 s` frames `1→3` Blender)
- **Intention :** Compression de sprinter dans les starting-blocks : tout le corps se ramasse près du sol en reculant légèrement avant d'exploser vers `+X`.
- **Organes (`Motor6D.C0`) :**
  - `Base` : `py = -0.05 st`.
  - `Stem` : `px = -0.06 st`, `py = -0.06 st`, `rz = +10°` (arrière), `rx = -4°` (léger appui épaule gauche).
  - `Limbs` : `rz = +14°`, `rx = +10°`, `ry = +10°` (drapeaux repliés en arrière comme des ailes aérodynamiques).
  - `Core` : `px = -0.07 st`, `rz = +8°` (joues gonflées de feu).
  - `Head` : `CFrame.identity` (`LOCKED_HEAD`).
  - `Hat` : `py = -0.02 st`, `rz = -6°` (visière baissée sur les yeux).

##### État 5 : `attaque` (`Shoot` — `0.46 s` total = `14 frames @ 30 FPS`)
- **Intention :** Crachat rapide et claqué depuis `Muzzle_Core` (`Pea`/`Feu`), propulsion du buste en avant puis **recul sec de moteur à réaction** avec soubresaut des échappements arrière et battement sec des drapeaux.
- **Timings phase par phase (`0.46 s`) :**
  - `0.00 -> 0.067 s` (**Anticipation**) : compression ci-dessus.
  - `0.067 -> 0.167 s` (**Action / Détente vers `+X`**) : `Base` monte `+0.04 st`, `Stem` claque en avant (`px = +0.09 st`, `rz = -14°`), `Core` projette le tir (`px = +0.11 st`, `rz = -11°`), `Limbs` fouettent en arrière (`rz = +18°`, `ry = ±14°`) pour dégager la ligne de tir, `Hat` suit à `+0.035 s` (`rz = +8°`, borné anti-clipping).
  - `0.167 -> 0.300 s` (**Recoil & Overshoot**) : recul sec `Core px = -0.09 st / rz = +7°`, `Stem rz = +5°` (échappements qui toussent), `Limbs` reviennent vers l'avant (`rz = -8°`), `Hat` bascule `-8°` (`py = +0.05 st`).
  - `0.300 -> 0.460 s` (**Retour au calme**) : amortissement rapide vers `CFrame.identity` (toujours terminé avant le tir suivant à `0.85 s`, et crossfade doux à `0.38 s` sous `JB` !).
- **VFX & Sons recommandés :** `Shoot_PimentTurbo` (`AudioConfig`, pitch `0.94–1.12`) ; `MuzzlePop` sur `Muzzle_Core` (`CartoonFireBlast` `#FF3E2E` / `#FFD428`, `3–4` étincelles, `Trail = CleanStreak` `0.16 s`) ; **`0` `ShockRing` au sol (`allowGroundRingNormalShot = false`)**, **`0` shake caméra**.

##### État 6 : `capacité spéciale` (`Special` — `0.60 s` — Impulsion d'Aura `+25 %` Cadence Voisins)
- **Intention :** Bien que l'aura `+25 %` de `PimentTurbo` soit passive en jeu (`PlantAbilities.GetFireRateMultiplier`), ce clip `Special` (`0.60 s`, déclenchable périodiquement toutes les `~5 s` en vague ou à la pose/boost) matérialise le rôle `animArchetype = "Aura"` : **le piment lève ses deux drapeaux à damier en X au-dessus de son casque et les rabat d'un coup sec** comme un commissaire de piste lançant le turbo !
- **Timings phase par phase (`0.60 s` = `18 frames @ 30 FPS`) :**
  - `0.00 -> 0.10 s` (**Anticipation**) : `Base` `-0.05 st`, `Stem` `+8°`, `Limbs` croisés bas devant.
  - `0.10 -> 0.27 s` (**Action — Drapeaux Levés & Coup de Gaz**) : `Base` saute `+0.08 st`, `Stem` se redresse droit (`py = +0.06 st`, `rz = +4°`), **`Limbs` montent en V triomphant** (`rz = -26°`, `rx = ±16°`), `Core` lève la tête (`rz = +9°`), `Hat` suit à `+0.06 st`.
  - `0.27 -> 0.43 s` (**Abattement / Signal Turbo & Overshoot**) : `Limbs` s'abattent vers `+X` (`rz = +16°`), `Stem` pique `-10°` avant, `Hat` rebondit `-7°`.
  - `0.43 -> 0.60 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
- **VFX & Sons recommandés :** `Bomb_Fuse` court à volume doux (`0.40`) ou `Shoot_PimentTurbo` + `2–3` étincelles dorées vers les 4 voisins (`0` fumée opaque, `0` masquer la ligne).
- **Références GW & Transposition :** `gw2-21-gw-2-citron-roll-animation.jpg` (traînée vitesse arrière), `bfn-40-bfn-nightcap-pose.webp` (posture basse agressive), `gw2-16-gw-2-emote-gesture-dance.jpg` (geste clair et lisible même en miniature).
- **Storyboard & Mapping :** `SB_02_Piment_Attaque_Speciale`.

---

### FAMILLE 4 — `dégâts` & `ralentissement` (États 7 & 8)

#### État 7 : `dégâts` (`Hit` `0.38 s` + `TriggerStunAt` Boss)
##### Candidate A (Rejetée — Archivée) — *Recul Lourd `0.40 s`*
- **Intention :** Copie des valeurs `Rafflesia`/`PistoSigma` (`Stem -13°` sur 13 frames).
- **Raison du rejet :** **Critique** — Pas assez vif/électrique pour une plante hyperactive légère (`PV 90`).

##### Candidate B — RETENUE — *Dérapage Sec & Sursaut Électrique (`0.38 s`)*
- **Intention & personnalité :** Sur un coup reçu, `PimentTurbo` sursaute comme s'il avait touché un fil haute tension, casque qui claque brièvement en arrière (`+9°`) et drapeaux qui se cabrent en V défensif.
- **Timings (`0.38 s`) :**
  - `0.00 -> 0.03 s` (**Impact brutal**) : `Base` `-0.05 st`.
  - `0.03 -> 0.12 s` (**Recul vif**) : `Stem` recule (`rz = +14°`, `ry = -9°`, `rx = -6°`), `Limbs` cabrés (`rz = -16°`, `rx = ±12°`), `Core` `rz = +9°`, `Hat` `rz = +9°` (borné `<= +10°` anti-clipping) + `py = +0.06 st`.
  - `0.12 -> 0.24 s` (**Double sursaut / Overshoot**) : contre-fouet rapide `Stem rz = -6°`, `Hat rz = -8°`.
  - `0.24 -> 0.38 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
- **VFX & Sons :** `Zombie_Bite` + `2` micro-étincelles rouge/or (`0 Highlight`).
- **Références GW :** `bfn-37-bfn-snapdragon-fire-attack.jpg`.
- **Storyboard :** `SB_02_Piment_Degats_Slow`.

#### État 8 : `ralentissement` (`IsSlowed` — Gel / `ZombieCryo`)
##### Candidate A — RETENUE — *Moteur Calé qui Toussote (`IsSlowed`)*
- **Intention & personnalité :** L'effet comique maximal pour un piment de feu : sous le givre, son moteur cale ! Il baisse le nez, drapeaux pendants, avec des **hoquets de moteur irréguliers** (frissons rapides `32 Hz` par courtes rafales) au lieu d'une vibration uniforme.
- **Timings (état continu tant que `isSlowed == true`) :**
  - Posture basse : `Stem py = -0.06 st`, `rz = -6°` (nez piqué), `Limbs` tombants (`rz = +14°`, `rx = -8°`), `Hat` baissé (`rz = -8°`).
  - Hoquets de moteur : `shiver = sin(now * 32 + seedPhase) * max(0, sin(now * 4.5)) * 3.5°` (ratés cycliques qui font vibrer les pots d'échappement !).
- **VFX & Sons :** Aucun son en boucle ; particules `IceShatter` légères existantes si gel actif.
- **Références GW :** `bfn-48-bfn-character-select-animation.jpg`.
- **Storyboard :** `SB_02_Piment_Degats_Slow`.

##### Candidate B (Rejetée — Archivée) — *Gel Statique Total*
- **Intention :** Ralentissement total jusqu'à quasi-immobilité (`0.1×` idle).
- **Raison du rejet :** **Juge** — Fait passer l'unité pour morte ou déconnectée sur mobile `800×360`.

---

### FAMILLE 5 — `soin/boost` (État 9 : `Heal` `0.45 s` & `JB` Coup de Jus `4.0 s`)

##### Candidate A (Rejetée — Archivée) — *Sautillement `JB` Actuel*
- **Intention :** Saut vertical standard (`now * 16`).
- **Raison du rejet :** **Juge** — Manque de vitesse latérale et d'attitude « Nitro ».

##### Candidate B — RETENUE — *`Heal` Plein de Carburant & `JB` Mode Nitro Overdrive (`4.0 s`)*
- **Intention & personnalité :**
  - **`Heal` (`0.45 s`) :** « Glou-glou » énergétique — petit cabrage en arrière (`+8°`), drapeaux qui applaudissent deux fois vite en haut (`+14°`), puis retour en ligne.
  - **`JB` (`4.00 s`) :** **Mode Nitro F1 !** `PimentTurbo` se penche à `-10°` vers `+X`, ses drapeaux `Limbs` battent frénétiquement en alternance gauche/droite (`18 rad/s`), et ses pots d'échappement `Stem` vibrent à haute fréquence pendant que les tirs partent toutes les `0.38 s` !
- **Timings :**
  - *`Heal` (`0.45 s`) :* `0.00 -> 0.08 s` squash `-0.04 st` → `0.08 -> 0.28 s` cabrage `Stem +0.08 st`, `Limbs` double clap `±14°` → `0.28 -> 0.45 s` retour calme.
  - *`JB` (`4.00 s`, clip boucle `0.42 s` + enveloppe `4.0 s`) :* `Base py = +0.05 * |sin(w)|`, `Stem rz = -10° + 3°*sin(w*2)`, `Limbs` alternance `rx = ±16°, ry = ±12°`, `Core px = +0.06 st, rz = -4°`, `Hat py = +0.05 st, rz = +5°` (`0.035 s` lag).
- **VFX & Sons :** `Plant_Fertilize` / `Orb_Collect` ; lueur jaune or `JB` + micro-flammes d'échappement arrière en `Élevé` (`<= 3` part., `0` obstruction).
- **Références GW :** `gw2-21-gw-2-citron-roll-animation.jpg` (traînée turbo arrière), `bfn-40-bfn-nightcap-pose.webp`.
- **Storyboard :** `SB_02_Piment_Idle_Boost`.

---

### FAMILLE 6 — `mort` (`PDeath`) & `victoire/réaction` (`Victory`) (États 10 & 11)

#### État 10 : `mort` (`PDeath` — Clone Client Détaché `0.42 s`)
##### Candidate A (Rejetée — Archivée) — *Aplatissement Droit*
- **Intention :** Écrasement vertical simple sur place.
- **Raison du rejet :** **Juge** — Trop fade pour un bolide explosif.

##### Candidate B — RETENUE — *Tête-à-Queue & Surchauffe Pétard (`0.42 s`)*
- **Intention & personnalité :** Comme un kart qui déjante : bref tourbillon dérapé de `180°` en yaw sur `0.22 s`, drapeaux éjectés sur les côtés, puis tassement sec et disparition en pétard propre.
- **Timings (`0.42 s` sur clone client détaché `Trove`/`Debris`) :**
  - `0.00 -> 0.08 s` (**Sursaut surchauffe**) : `Core` saute `+0.10 st`, `Hat` décolle de `+0.12 st`.
  - `0.08 -> 0.28 s` (**Tête-à-queue dérapé**) : `Stem` tourne `ry = +180°` et s'incline `rz = +25°`, `Limbs` grand ouverts (`rz = -24°`), `Hat` part en arrière (`rz = +28°`).
  - `0.28 -> 0.42 s` (**Squash-shrink & Fade**) : `Y * 0.22, XZ * 1.25` + `Transparency -> 1`.
- **VFX & Sons :** `Plant_Death` + `CartoonFireBlast` (`4` petites étincelles orange, `0` fumée opaque).
- **Références GW :** `gw2-17-gw-2-emote-gesture-dance.jpg`, `bfn-36-bfn-emote-pose.jpg`.
- **Storyboard :** `SB_02_Piment_Mort_Victoire`.

#### État 11 : `victoire/réaction` (`Victory` via `WaveCleared`, `1.60 s`)
##### Candidate A (Rejetée — Archivée) — *Sautillement Vertical*
- **Intention :** Rebond standard `10.5 rad/s` de `PlantAnimationController.luau:550-564`.
- **Raison du rejet :** **Juge** — Indiscernable des autres plantes.

##### Candidate B — RETENUE — *Tour d'Honneur & Coup de Drapeaux à Damier (`1.60 s`)*
- **Intention & personnalité :** `PimentTurbo` célèbre la vague nettoyée en **agitant frénétiquement ses deux drapeaux à damier au-dessus de la tête** en cadence avec deux petits sauts de podium F1, puis fait un clin d'œil 3/4 vers la caméra !
- **Timings (`1.60 s`) :**
  - `0.00 -> 0.65 s` (**Double Saut & Agitation Drapeaux**) : `2` sauts rapides `Base py = +0.16 st`, `Limbs` en haut `rz = -22°` agités en alternance (`rx = ±18°`), `Stem` fier (`+6°`).
  - `0.65 -> 1.25 s` (**Pose Podium 3/4**) : `Core` + `Stem` tournent de `ry = -22°` (pose champion), un drapeau pointé haut (`Limbs rx = +20°`), `Hat` suit à `0.035 s` de retard.
  - `1.25 -> 1.60 s` (**Retour au calme**) : fade vers `Idle`.
- **VFX & Sons :** `2–3` mini-étincelles or/rouge en `Élevé` (`0` blocage UI `800×360`).
- **Références GW :** `gw2-31-gw-2-victory-podium-plants-zombies.jpg` (podium personnalisé), `bfn-34-bfn-emote-pose.webp` (ligne diagonale showbiz).
- **Storyboard :** `SB_02_Piment_Mort_Victoire`.

---

## 4. Table de Correspondance Storyboards → `Motor6D.C0` (`PimentTurbo`)

| Storyboard ID | État(s) couverts | Clip / Canal Luau cible | Pics clés `Motor6D.C0` (en studs & degrés) |
| :--- | :--- | :--- | :--- |
| `SB_02_Piment_Idle_Boost` | `idle`, `soin/boost` (`Heal` + `JB`) | `CLIPS.PimentTurbo.Idle` (`1.15 s`), `healUntil` (`0.45 s`), `JB` (`0.42 s` boucle sur `4.0 s`) | Idle: `Stem rz=-4.2°±2.8°`, `Limbs rx=±7.5°/rz=±6°`, `Head=id`; JB: `Stem rz=-10°`, `Limbs rx=±16°/ry=±12°` (`18 rad/s`), `Hat lag 0.035s` |
| `SB_02_Piment_Apparition_Move` | `apparition`, `déplacement` | `appearUntil` (`0.34 s`), `moveUntil` (`0.28 s`) | Apparition: vrille `ry=360°`, freinage `Stem rz=-12°`; Move: `Base py=+0.26`, `Stem rz=-16°`, `Limbs rz=+18°` |
| `SB_02_Piment_Attaque_Speciale` | `anticipation`, `attaque`, `capacité spéciale` | `Shoot` (`0.46 s`), `Special` (`0.60 s`), Juice `0.055 s` | Ant: `Stem rz=+10°`, `Core px=-0.07`; Shoot: `Core px=+0.11/rz=-11°`, `Limbs rz=+18°`, `Hat <= ±8°`; Special: `Limbs rz=-26° -> +16°` (drapeaux aura) |
| `SB_02_Piment_Degats_Slow` | `dégâts`, `ralentissement` | `Hit` (`0.38 s`), `stunUntil`, `isSlowed` | Hit: `Stem rz=+14°/ry=-9°`, `Hat rz=+9°` (anti-clipping); Slow: `Stem rz=-6°`, hoquets `32 Hz` modulés |
| `SB_02_Piment_Mort_Victoire` | `mort` (`PDeath`), `victoire/réaction` | Clone `PDeath` (`0.42 s`), `victoryUntil` (`1.60 s`) | PDeath: tête-à-queue `ry=+180°/rz=+25°`, shrink final; Victory: `2` sauts `py=+0.16`, drapeaux `rz=-22°`, pose `ry=-22°` |
