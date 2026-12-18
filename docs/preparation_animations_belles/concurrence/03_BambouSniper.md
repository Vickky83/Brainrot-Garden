# Concurrence d'Animation — Pilote 03 : `BambouSniper`

> **Statut :** Dossier de préparation isolé (`M1A`) — Aucun fichier source du jeu modifié.  
> **Rôle Gameplay :** Tireur d'Élite Perforant (`Neutre`, `Cristal`, coût `185 $`, `PV 115`, `cadence 2.35 s`, `dégâts 72`, `portée 72 st`, `pierceCount = 2`, ciblage prioritaire `Boucliers` & `Infirmiers`).  
> **Personnalité cible :** **Maître tireur zen des forêts de bambou** — calme olympien en attente sous son large chapeau tressé incliné sur les yeux (`bfn-42`), verrouillage chirurgical silencieux puis **recul sec et propre du long fusil-sarbacane (`Limbs`)** suivi d'un réarmement maître d'armes.

---

## 1. Anatomie Rig 6 Organes & Diagnostic Technique de Base

Mesures extraites de `copies_ref/rigs/BambouSniper/BambouSniper_final.blend` (converties en studs Roblox via `SCALE_TO_STUDS = 3.5714`) et croisées avec `PlantAssembler.luau`, `PlantAnimationClips.luau`, `PlantAbilities.luau`, `VFXConfig.luau` et `AudioConfig.luau` :

| Organe (`Motor6D`) | Parent rig | Boîte englobante approx. (studs) | Rôle anatomique & sockets | Contrainte critique hybride & animation |
| :--- | :--- | :--- | :--- | :--- |
| **`Root`** | `—` | Pivot `(0, 0, 0)` | Seule pièce `Anchored = true` (`CanCollide = false`). | Jamais animé directement. |
| **`Base`** | `Root` | `X[-1.03, +0.86]`, `Z[-0.86, +0.86]`, `Y[0.00, 1.23]` | Pieds/racines en garde tactique (`Attach_Top = 1.21 st`). | Garde large stable ; absorption minime pour ne jamais faire « trembler la visée ». |
| **`Stem`** | `Base` | `X[-0.76, +0.56]`, `Z[-0.60, +0.50]`, `Y[1.14, 2.79]` | Tige de bambou segmentée + gilet/écharpe (`Attach_Limbs = 2.00 st`, `Attach_Top = 2.48 st`). | En hybride armé, hérite à **`35 %`** de l'élan d'arme (`idleCF:Lerp(armStem, 0.35)`). |
| **`Limbs`** | `Stem` | `X[-0.18, +2.35]`, `Z[-0.99, +0.75]`, `Y[1.44, 2.22]` | **Long fusil-sarbacane en bambou** pointant droit vers `+X` (`+2.35 st`), avec **`Muzzle_R` à `(+2.34, 1.98, +0.07)`**. | **`isArmedLimbs = true` (`attachTarget = "Limbs"`).** C'est le bras armé prioritaire sur tous les hybrides ! |
| **`Core`** | `Stem` | `X[-0.44, +0.78]`, `Z[-0.46, +0.49]`, `Y[2.55, 3.63]` | Visage concentré + lunette tactique de visée (`Muzzle_Core` secours). | Garde la tête froide ; légère inclinaison d'œil vers la lunette à l'armement. |
| **`Head`** | `Core` | `X[-0.76, +0.63]`, `Z[-0.92, +0.92]`, `Y[2.22, 2.71]` | Col feuillu / capuche tactique autour du cou (`Attach_Hat = 3.55 st`). | **Verrouillé sur `Core`** (`LOCKED_HEAD_SPECIES.BambouSniper = true`) — aucun drift du col. |
| **`Hat`** | `Head` | `X[-1.14, +1.14]`, `Z[-1.14, +1.14]`, `Y[3.04, 4.45]` | **Large chapeau conique tressé** (`2.28 st` de diamètre !) posé bas sur le front. | Arme narrative clé (`bfn-42`) : incliné vers l'avant en calme/visée, puis relevé net au recul ! |

### Décisions Architecturales Verrouillées (`M2B` / `M3`)
1. **Maintien strict `LOCKED_HEAD_SPECIES.BambouSniper = true` :**
   - `Organ_Head` (`Y = 2.22..2.71 st`) est le col tactique sous `Organ_Core`. Le garder verrouillé sur `Core` empêche tout décalage sous la mâchoire, tandis que `Organ_Hat` (le grand chapeau conique `±1.14 st`) porte toute l'expressivité de « visée cachée / recul dégagé ».
2. **Priorité Hybride `isArmedLimbs = true` (`Muzzle_R` sur `Limbs`) :**
   - `BambouSniper` est l'un des 6 archétypes `ARMED_LIMBS_SPECIES` (`PlantAssembler.luau:190-200`, `PlantAnimationController.luau:310-333`).
   - Sur un hybride portant `Limbs = BambouSniper`, **`Organ_Limbs` pilote le tir `Shoot` et `Stem` prend `35 %` de l'élan** (`PlantAnimationController.luau:740-743`).
   - **Règle critique de propreté sur hybrides :** les rotations du `Limbs` lors de `Shoot` / `Special` doivent rester **centrées dans le plan `XZ`/`XY` sans torsion excessive sur `rx`** afin que `Muzzle_R` (`+2.34 st` devant !) ne plonge pas dans le sol ni dans le `Core` d'une plante trapue comme `NoixGigaChad` ou `TournesolSkibidi` !
3. **Ajout d'un clip `Special` dédié (`Visée Laser / Tir Perforant Prioritaire`) :**
   - `PlantAnimationClips.luau:2438-2538` n'a que `Idle`, `Shoot`, `Hit`. Pour distinguer visuellement son tir perforant longue portée (`range = 72 st`, `pierceCount = 2`, ciblage Bouclier/Infirmier), on ajoute un clip `Special` court (pose d'épaulement sniper verrouillé + double kick) utilisable quand `BambouSniper` vise une cible prioritaire ou lors du survoltage `JB`.

---

## 2. Synthèse de Couverture des 11 États & Historique des Vetos

| # | État | Famille | Candidate Retenue | Décision Concurrence | Storyboard associé |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **1** | `idle` | Famille 1 | **Cand C (Refonte post-Veto)** | Veto Juge sur A & B → Garde de sniper zen + balayage lent du viseur & chapeau bas | `SB_03_Bambou_Idle` |
| **2** | `apparition` | Famille 2 | **Cand B** | Retenue (réception silencieuse de ninja + armement sec du canon) | `SB_03_Bambou_Apparition_Move` |
| **3** | `déplacement` | Famille 2 | **`N/A` continu + `Move` Cand B** | Enracinée (`N/A` locomotion) + bond félin précis `0.30 s` | `SB_03_Bambou_Apparition_Move` |
| **4** | `anticipation` | Famille 3 | **Cand A** | Retenue (verrouillage respiratoire immobile `0.055 s`, zéro tremblement) | `SB_03_Bambou_Sniper_Recul` |
| **5** | `attaque` | Famille 3 | **Cand A** | Retenue (claquement + recul sec du fusil `-0.08 st` + chapeau qui se lève `0.62 s`) | `SB_03_Bambou_Sniper_Recul` |
| **6** | `capacité spéciale` | Famille 3 | **Cand B** | Retenue (visée basse deux mains & tir perforant anti-bouclier `0.76 s`) | `SB_03_Bambou_Sniper_Recul` |
| **7** | `dégâts` | Famille 4 | **Cand A** | Retenue (déviation d'épaule + chapeau qui bascule puis se remet d'un coup) | `SB_03_Bambou_Degats_Slow` |
| **8** | `ralentissement` | Famille 4 | **Cand B** | Retenue (souffle glacé qui fait trembler le canon `IsSlowed` — contraste sniper) | `SB_03_Bambou_Degats_Slow` |
| **9** | `soin/boost` | Famille 5 | **Cand B** | Retenue (`Heal` calme + `JB` tir semi-automatique cadence froide `4.0 s`) | `SB_03_Bambou_Soin_Boost` |
| **10** | `mort` | Famille 6 | **Cand B** | Retenue (`PDeath` clone client `0.42 s` fusil planté & chapeau tombant en révérence) | `SB_03_Bambou_Mort_Victoire` |
| **11** | `victoire/réaction` | Famille 6 | **Cand C (Refonte post-Veto)** | Veto Juge sur A & B → Rangement d'arme + salut du chapeau deux doigts `1.60 s` | `SB_03_Bambou_Mort_Victoire` |

---

## 3. Concurrence Détaillée par Famille d'Animation

---

### FAMILLE 1 — `idle` (État 1 : Garde Zen & Balayage de Ligne)

#### Candidate A (Rejetée — Archivée) — *Oscillation Bambou Standard (`1.97 s`)*
- **Intention & personnalité :** Version actuelle d'`animate_pilot_7_rework.py` (`1.9667 s`, `60 frames`) : très faible amplitude (`Base ±0.8°`, `Stem ±2.8°`, `Limbs ±3.2°`, `Hat ±1.8°`).
- **Timings (`1.97 s`) :** sinusoïde lente symétrique.
- **VFX & Sons :** Aucun.
- **Références GW :** `bfn-42-bfn-nightcap-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Idle` (panneau rejeté A).
- **Raison du rejet :** **VETO du Juge Beauté/Personnalité** — L'amplitude est si minuscule (`~1–2°` en pratique) que sur un écran mobile `800×360`, **`BambouSniper` paraît totalement figé comme une statue !**

#### Candidate B (Rejetée — Archivée) — *Garde Nerveuse Façon Commando*
- **Intention :** Coups d'œil brusques gauche/droite toutes les `0.8 s`, fusil qui monte et descend de `±12°` en cadence rapide.
- **Timings (`1.20 s`) :** `Stem rz = ±6°`, `Limbs rz = ±12°`, `Core ry = ±14°` saccadés.
- **Raison du rejet :** **VETO du Juge & Critique** — Détruit complètement la personnalité « calme, patient, chirurgical » du sniper ; on dirait un `PimentTurbo` avec un chapeau !

#### Verdicts de Concurrence (Famille 1)
- **Agent Critique (zone par zone sur A vs B) :**
  - *Base :* A `6/10`, B `5/10` (trop sautillante).
  - *Stem :* A `4/10` (imperceptible sur mobile), B `5/10` (trop agitée).
  - *Limbs/Fusil :* A `4/10` (canon immobile), B `4.5/10` (vise les nuages).
  - *Core :* A `5/10`, B `6/10`.
  - *Hat/Chapeau tressé :* A `5/10` (ne joue pas l'ombre sur les yeux), B `4/10` (saute trop).
  - *Lisibilité `800×360` :* A `4/10` (statue), B `5/10` (confus avec unité rapide).
- **Agent Juge Beauté/Personnalité — VETO STRICT :**
  > **VETO sur Cand A (statue invisible sur `800×360`) et Cand B (trop nerveuse).**  
  > **Refonte imposée (Candidate C) :** un sniper calme ne gesticule pas — il **scanne sa ligne avec une fluidité féline (`2.20 s`)** ! Maintenir le canon bas et stable en angle vertical (`±2°`), mais faire pivoter doucement les hanches/épaules en yaw (`ry = ±6.5°`) comme un guetteur qui balaie la ligne de tir, avec une **inclinaison charismatique du chapeau tressé sur l'avant (`rz = -4°` permanent + oscillation lente `±3.5°`)** parfaitement lisible à `800×360` !

#### Candidate C — RETENUE (Refonte Post-Veto) — *Veille du Maître Sniper (`2.20 s`)*
- **Intention & personnalité :** Calme absolu et autorité silencieuse. `BambouSniper` garde une posture légèrement de biais (`ry` lent), le fusil-sarbacane calé horizontalement sur `+X` en léger balayage latéral (`±5.5°` yaw), le chapeau conique baissé vers l'avant pour cacher le haut du regard (`bfn-42`), et une respiration abdominale profonde et posée.
- **Timings phase par phase (`2.20 s` = `66 frames @ 30 FPS`, boucle exacte) :**
  - `0.00 -> 0.55 s` (**Balayage Gauche & Inspiration**) : `Stem` pivote doucement à gauche (`ry = +4.5°`) et se redresse légèrement (`+0.025 st`), `Limbs` suit le balayage (`ry = +5.5°`, canon reste horizontal), `Hat` penche un peu plus bas (`rz = -5.5°`).
  - `0.55 -> 1.10 s` (**Verrouillage Centre & Expiration**) : retour face à `+X` (`ry = 0°`), `Core` s'abaisse doucement (`-0.02 st`), `Hat` remonte légèrement (`-2.5°`) comme un souffle sous le bord du chapeau.
  - `1.10 -> 1.65 s` (**Balayage Droit**) : `Stem` pivote à droite (`ry = -4.5°`), `Limbs` balaie le flanc droit (`ry = -5.5°`), `Core` contre-compense légèrement pour garder le viseur sur la ligne (`ry = +2.5°`).
  - `1.65 -> 2.20 s` (**Retour au calme exact**) : raccord continu parfait à `frame 1` (`seam = 0.000°`).
- **Paramètres Roblox précis (`Motor6D.C0 = baseC0 * finalCF`) :**

| Organe | Translation `(px, py, pz)` studs | Rotation `(rx, ry, rz)` degrés | Courbe & Phase | Compatibilité Hybrides |
| :--- | :--- | :--- | :--- | :--- |
| **`Root`** | `(0, 0, 0)` | `(0, 0, 0)` | Fixe | Invariant |
| **`Base`** | `py = 0.015 * sin(w*2)` | `rx = 1.0 * sin(w)`, `rz = 1.0 * cos(w)` | Quasi ancrée | Stabilité totale |
| **`Stem`** | `(0, 0, 0)` | `rx = 1.6 * sin(w)`, `ry = 4.5 * sin(w)`, `rz = 2.2 * sin(w*2 - 0.3)` | Courbe lente `2.20 s` | Naturelle sur toute tige |
| **`Limbs`** | `py = 0.018 * sin(w*2 - 0.3)` | `rx = 0.8 * cos(w)`, `ry = 5.5 * sin(w - 0.15)`, `rz = 2.0 * sin(w*2)` | Canon horizontal stable | Parfait sur hybride armé |
| **`Core`** | `py = 0.015 * sin(w*2 - 0.4)` | `ry = -2.2 * sin(w - 0.2)`, `rz = -1.8 * sin(w*2 - 0.4)` | Contre-équilibre du regard | Lunettes/viseurs stables |
| **`Head`** | `(0, 0, 0)` | `(0, 0, 0)` | `LOCKED_HEAD_SPECIES = true` | Zéro drift col |
| **`Hat`** | `py = 0.02 * sin(w*2 - 0.7)` | `rx = 2.2 * sin(w - 0.7)`, `rz = -4.0 + 2.0 * cos(w*2 - 0.7)` | Ombre mystérieuse sur yeux | `2.28 st` bien lisible en `800×360` |

- **VFX & Sons synchronisés :** Aucun son ; reflets cristal très discrets (`BG_Cristal`) uniquement en `Élevé` (`<= 90 st`).
- **Références GW & Transposition :**
  - `bfn-42-bfn-nightcap-pose.jpg` (chapeau conique baissé sur le visage, charisme immobile, transposé en garde sniper).
  - `gw1-03-gw-peashooter-idle-pose-screenshot.webp` (asymétrie bras armé vs corps).
- **Storyboard & Mapping :** `SB_03_Bambou_Idle` (`CLIPS.BambouSniper.Idle`, `2.20 s`, `loop = true`).

---

### FAMILLE 2 — `apparition` & `déplacement` (États 2 & 3)

#### État 2 : `apparition` (`AppearPlayed`, `0.38 s`)
##### Candidate A (Rejetée — Archivée) — *Rebond Standard `0.34 s`*
- **Intention :** Petit rebond vertical générique sans attention particulière au fusil `Limbs`.
- **Raison du rejet :** **Critique** — Le long fusil (`+2.35 st`) reste passif et l'apparition n'a rien d'un tireur d'élite.

##### Candidate B — RETENUE — *Chute Silencieuse & Mise en Joue Sèche (`0.38 s`)*
- **Intention & personnalité :** `BambouSniper` se pose en silence comme une feuille de bambou, chapeau rabattu bas, puis **claque le fusil à l'horizontale** d'un geste net en relevant brièvement le bord du chapeau.
- **Timings (`0.38 s`) :**
  - `0.00 -> 0.10 s` (**Squash silencieux**) : `Base py = -0.05 st`, `Stem py = -0.05 st, rz = +4°`, `Limbs` pointé vers le bas (`rz = -16°`), `Hat` baissé (`rz = -8°`).
  - `0.10 -> 0.24 s` (**Mise en joue / Action**) : `Stem` se redresse droit (`py = +0.04 st, rz = -2°`), **`Limbs` claque à l'horizontale (`rz = +18° -> 0°`)** avec un léger `px = +0.06 st`, `Hat` se relève net (`rz = +6°`).
  - `0.24 -> 0.38 s` (**Overshoot & Verrouillage immobile**) : micro-oscillation amortie du chapeau (`0.035 s` lag) puis arrêt chirurgical `CFrame.identity`.
- **VFX & Sons :** `Plant_Place` + `2` micro-éclats cyan `#44E8FF` au bout du canon (`0` ShockRing).
- **Références GW :** `gw1-13-gw-character-select-pose-plants-zombies.jpg`, `bfn-42-bfn-nightcap-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Apparition_Move`.

#### État 3 : `déplacement` (`N/A` locomotion continue + saut `Move` inter-vague `0.30 s`)
- **Statut gameplay explicite :** **`N/A` locomotion continue sur la ligne** (plante enracinée). Canal `"Move"` inter-vague / pelle uniquement.

##### Candidate A (Rejetée — Archivée) — *Saut Vertical Standard*
- **Intention :** Arc générique `0.32 s`.
- **Raison du rejet :** **Critique** — Fusil horizontal trop encombrant s'il n'est pas relevé pendant le saut.

##### Candidate B — RETENUE — *Bond Félin & Canon Relevé (`0.30 s`)*
- **Intention & personnalité :** Pendant le bond vers la nouvelle tuile, `BambouSniper` **relève son fusil en diagonale (`rz = +22°`)** près du corps pour dégager l'espace et se replante immédiatement en position de tir !
- **Timings (`0.30 s`) :** `0.00 -> 0.05 s` compression `-0.04 st` → `0.05 -> 0.20 s` arc `Base py = +0.24 st`, `Limbs rz = +22°` (arme portée haute), `Stem rz = -7°`, `Hat` maintenu plat → `0.20 -> 0.30 s` atterrissage propre + retour arme à `0°`.
- **VFX & Sons :** `Plant_Place` + `2` feuilles/étincelles vertes.
- **Références GW :** `gw2-26-gw-2-imp-z-mech-pose.png`, `bfn-42-bfn-nightcap-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Apparition_Move`.

---

### FAMILLE 3 — `anticipation`, `attaque` & `capacité spéciale` (États 4, 5 & 6)

> **Rappel :** `BambouSniper` a `cadence 2.35 s`, `dégâts 72`, `pierceCount = 2`, `isArmedLimbs = true` (`Muzzle_R`). Chaque tir doit sentir la **puissance d'un gros calibre** avec **recul sec immédiat** (pas de mouvement mou ou moulinet !).

#### Candidate A — RETENUE (pour États 4 & 5) — *Visée Verrouillée & Recul Sec Chirurgical (`0.62 s`)*
- **Intention & personnalité :** La vraie signature du sniper : contrairement aux autres plantes qui se penchent en arrière puis fouettent vers l'avant, **`BambouSniper` avance légèrement pour verrouiller la visée (`anticipation`), reste figé une fraction de seconde, puis encaisse un recul sec vers l'arrière uniquement sur le fusil (`Limbs`), l'épaule (`Stem` à `35 %`) et le chapeau (`Hat`) qui se soulève sous le souffle !**

##### État 4 : `anticipation` (`0.055 s` additif / `0.10 s` frames `1→4` Blender)
- **Timings (`0.00 -> 0.10 s` Blender / `0.055 s` additif Juice B) :**
  - `Base` : `(0, 0, 0)` (immobilité absolue du socle pour la précision).
  - `Stem` : `px = +0.025 st`, `rz = -3.5°` (épaule calée vers `+X`).
  - `Limbs` : `px = +0.035 st`, `rz = -3.0°` (verrouillage du canon sur la cible — *zero wobble*!).
  - `Core` : `rz = -2.5°` (œil collé à la lunette).
  - `Head` : `CFrame.identity` (`LOCKED_HEAD`).
  - `Hat` : `rz = -3.0°` (bord du chapeau abaissé pour bloquer l'éblouissement).

##### État 5 : `attaque` (`Shoot` — `0.62 s` total = `19 frames @ 30 FPS`)
- **Timings phase par phase (`0.62 s`) :**
  - `0.00 -> 0.10 s` (**Anticipation / Verrouillage**) : ci-dessus.
  - `0.10 -> 0.20 s` (**Détonation & Recul Sec brutal**) : dès le départ de la fléchette `DeagleBullet` depuis `Muzzle_R`, **`Limbs` recule violemment vers `-X` et cabre vers le haut** (`px = -0.18 st`, `py = +0.05 st`, `rz = +14°`, `ry = +3°`) ; `Stem` encaisse à `35–40 %` (`px = -0.07 st`, `rz = +8°`) ; `Base` s'ancre (`py = -0.03 st`) ; `Core` suit le recul (`px = -0.05 st`, `rz = +6°`) ; **`Hat` décolle et bascule en arrière (`py = +0.08 st`, `rz = +10°`)** révélant brièvement le regard calme !
  - `0.20 -> 0.38 s` (**Réarmement / Overshoot**) : `Limbs` revient sec à `+0.03 st` puis `0.00 st` (comme un verrou de culasse !), `Stem` contre-oscille `-3°`, `Hat` retombe sur les yeux (`rz = -5°`, lag `0.035 s`).
  - `0.38 -> 0.62 s` (**Retour au calme zen**) : retour millimétré à `CFrame.identity`.
- **VFX & Sons recommandés :** `Shoot_BambouSniper` (`AudioConfig`, bus 3D, `Plot60`, volume `0.66`, pitch `0.95–1.05`) ; `MuzzlePop` sur `Muzzle_R` (`CartoonImpact` cyan `#44E8FF`, `3–4` étincelles directionnelles le long de `+X`, `Trail = CleanStreak` `0.15 s` net) ; **`0` `ShockRing` au sol (`allowGroundRingNormalShot = false`)**, **`0` secousse caméra**.
- **Références GW :** `gw2-26-gw-2-imp-z-mech-pose.png` (bras-canon horizontal + ligne de visée nette), `gw1-03-gw-peashooter-idle-pose-screenshot.webp`, `bfn-42-bfn-nightcap-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Sniper_Recul`.

##### Candidate B (Rejetée — Archivée pour États 4 & 5) — *Coup de Fouet Tout-Corps*
- **Intention :** Comme `PistoSigma`, toute la plante se penche à `+16°` en arrière puis `-16°` en avant avant de tirer.
- **Raison du rejet :** **VETO du Juge & Critique** — Un sniper ne fait pas de moulinet de tout le corps avant de presser la détente ; cela brise le contraste avec les tireurs rapides/lourds et casse la lecture sur `800×360`.

#### État 6 : `capacité spéciale` (`Special` — `0.76 s` — Tir Perforant Prioritaire Anti-Bouclier/Infirmier)
- **Intention :** Quand `BambouSniper` aligne un tir critique / cible prioritaire (`ZombieBouclier`, `ZombieChefMetal`, `ZombieMiroir`, `ZombieInfirmier`) ou sous `JB`, il joue un **verrouillage respiratoire plus profond suivi d'un double claquement de culasse** (`Shoot` renforcé).

##### Candidate A (Rejetée — Archivée) — *Simple `Shoot` Copié*
- **Raison du rejet :** **Critique** — Aucune différenciation pour son ciblage tactique haute valeur (`damage 72`, `pierceCount 2`).

##### Candidate B — RETENUE — *Épaulement Bas & Tir Perforant Verrouillé (`0.76 s`)*
- **Timings (`0.76 s`) :**
  - `0.00 -> 0.16 s` (**Anticipation basse / Genou fléchi**) : `Base` tasse `-0.06 st`, `Stem` s'abaisse `-0.05 st` (`rz = -6°`), `Limbs` avance le canon `+0.07 st` bien à plat, `Hat` plaqué bas (`rz = -7°`).
  - `0.16 -> 0.28 s` (**Détonation haute vélocité**) : recul sec prononcé `Limbs px = -0.22 st, rz = +17°`, `Stem px = -0.09 st, rz = +10°`, `Core rz = +7°`, `Hat py = +0.10 st, rz = +13°`.
  - `0.28 -> 0.50 s` (**Réarmement manuel / Twist culasse**) : micro-coup sec latéral `Limbs ry = -8° -> 0°` + bascule tête `-4°` pour réarmer le bambou.
  - `0.50 -> 0.76 s` (**Retour au calme**) : retour exact à `CFrame.identity`.
- **VFX & Sons :** `Shoot_BambouSniper` + `Impact_Crit` à l'impact (`ShockRing` cyan autorisé uniquement sur bris de bouclier `"S"` ou `"Crit"` selon Charte Juice Niv. 4).
- **Références GW :** `gw2-26-gw-2-imp-z-mech-pose.png`, `bfn-42-bfn-nightcap-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Sniper_Recul`.

---

### FAMILLE 4 — `dégâts` & `ralentissement` (États 7 & 8)

#### État 7 : `dégâts` (`Hit` `0.40 s` + `TriggerStunAt` Boss)
##### Candidate A — RETENUE — *Sursaut de Garde & Chapeau Recalé d'un Coup (`0.40 s`)*
- **Intention & personnalité :** Même touché au corps à corps, `BambouSniper` protège son fusil (relevé contre le buste) ; son grand chapeau conique bascule en arrière (`+14°`) découvrant son visage furieux, puis il le **rabaisse d'un coup sec** sur ses yeux !
- **Timings (`0.40 s`) :**
  - `0.00 -> 0.12 s` (**Impact**) : `Base` `-0.04 st`, `Stem` `rz = +11°, ry = -7°`, `Limbs` remonté en protection (`rz = +12°, py = +0.04 st`), `Hat` projeté en arrière (`rz = +14°, py = +0.08 st`).
  - `0.12 -> 0.25 s` (**Recalage sec du chapeau**) : `Stem` revient à `-3°`, `Hat` claque vers l'avant (`rz = -7°`) avec lag `0.035 s`.
  - `0.25 -> 0.40 s` (**Retour au calme**) : `CFrame.identity`.
- **VFX & Sons :** `Zombie_Bite` + `2` étincelles (`0 Highlight`).
- **Références GW :** `bfn-42-bfn-nightcap-pose.jpg`, `bfn-37-bfn-snapdragon-fire-attack.jpg`.
- **Storyboard :** `SB_03_Bambou_Degats_Slow`.

##### Candidate B (Rejetée — Archivée) — *Lâcher d'Arme Pendant*
- **Intention :** Le fusil tombe à `-35°` vers le sol à chaque coup.
- **Raison du rejet :** **Technique & Juge** — `Limbs` (`2.35 st` de long) transperce le sol ou la `Base`, et le sniper ne perd jamais la tenue de son arme.

#### État 8 : `ralentissement` (`IsSlowed` — Gel / `ZombieCryo`)
##### Candidate A (Rejetée — Archivée) — *Frisson Standard Indistinct*
- **Raison du rejet :** **Critique** — Pas de lecture spécifique du canon qui tremble.

##### Candidate B — RETENUE — *Main Gelée sur le Canon (`IsSlowed`)*
- **Intention & personnalité :** Le pire cauchemar d'un sniper : le froid fait trembler son canon ! `BambouSniper` baisse la tête sous son chapeau rabattu et tente de stabiliser son fusil `Limbs` agité d'un tremblement fin haute fréquence.
- **Timings (continu tant que `isSlowed == true`) :**
  - `Stem` tassé (`py = -0.05 st, rz = -5°`), `Hat` rabattu (`rz = -7°`), `Limbs` agité d'un micro-tremblement `rx/rz = ±3.2° * sin(now * 26 + seedPhase)` tandis que `Core` résiste (`±1.5°`).
- **Références GW :** `bfn-48-bfn-character-select-animation.jpg`.
- **Storyboard :** `SB_03_Bambou_Degats_Slow`.

---

### FAMILLE 5 — `soin/boost` (État 9 : `Heal` `0.45 s` & `JB` Coup de Jus `4.0 s`)

##### Candidate A (Rejetée — Archivée) — *Sautillement Joyeux Standard*
- **Raison du rejet :** **Juge** — Voir un sniper zen sautiller comme un lapin sous `JB` détruit 100 % de son charisme !

##### Candidate B — RETENUE — *`Heal` Respiration Zen & `JB` Mode Ballistique Froid (`4.0 s`)*
- **Intention & personnalité :**
  - **`Heal` (`0.45 s`) :** Inspiration lente, redressement noble de la tige (`+0.07 st`), léger lever de chapeau (`+5°`), puis retour en visée.
  - **`JB` Coup de Jus (`4.00 s`) :** **« Focus Absolu / Cadence Chirurgicale »** — Zéro sautillement ridicule ! `BambouSniper` s'ancre encore plus bas (`Base -0.04 st`), garde le canon verrouillé devant avec des **micro-recals mécaniques rythmés** entre chaque tir rapide (`cadence ~1.07 s` sous `JB`), pendant que le chapeau vibre d'une aura d'énergie froide.
- **Timings :**
  - *`Heal` (`0.45 s`) :* `Stem py = +0.07 st`, `Limbs rz = +6°`, `Hat py = +0.06 st / rz = +5°`.
  - *`JB` (`4.00 s`, clip boucle `0.76 s` + enveloppe `4.0 s`) :* `Base py = -0.03 st`, `Stem rz = -4° + 2°*sin(w)`, `Limbs` posture calée `px = +0.05 st` + micro-pompe `px = ±0.03 st` synchronisée, `Core rz = -3°`, `Hat py = +0.04 st * |sin(w*2)|`.
- **VFX & Sons :** `Plant_Fertilize` + aura or `JB` nette autour du chapeau/canon.
- **Références GW :** `gw1-05-gw-sunflower-heal-animation-screenshot.jpg`, `gw2-20-gw-2-citron-roll-animation.jpg` (regard déterminé sous accessoire).
- **Storyboard :** `SB_03_Bambou_Soin_Boost`.

---

### FAMILLE 6 — `mort` (`PDeath`) & `victoire/réaction` (`Victory`) (États 10 & 11)

#### État 10 : `mort` (`PDeath` — Clone Client Détaché `0.42 s`)
##### Candidate A (Rejetée — Archivée) — *Disparition Rapide Simple*
- **Raison du rejet :** **Juge** — Aucune émotion de samouraï/sniper.

##### Candidate B — RETENUE — *Salve d'Honneur : Fusil Planté & Chapeau qui Tombe (`0.42 s`)*
- **Intention & personnalité :** Digne jusqu'au bout : sur le clone client détaché (`Trove` + `Debris`), le tronc s'agenouille/s'affaisse proprement, la pointe du canon s'incline vers le bas et le grand chapeau tressé `Hat` glisse en avant pour couvrir le visage avant le fondu final.
- **Timings (`0.42 s` sur clone client détaché) :**
  - `0.00 -> 0.08 s` (**Choc**) : sursaut `Core +0.05 st`, `Hat +0.08 st`.
  - `0.08 -> 0.28 s` (**Révérence finale**) : `Stem` s'affaisse (`py = -0.32 st, rz = -22°`), `Limbs` pointe vers le bas (`rz = -28°`), `Hat` bascule sur le front (`rz = -32°, py = -0.15 st`).
  - `0.28 -> 0.42 s` (**Squash-shrink & Fade**) : `Y * 0.25, XZ * 1.15` + `Transparency -> 1`.
- **VFX & Sons :** `Plant_Death` + `3–4` feuilles de bambou / étincelles cyan (`0` fumée opaque).
- **Références GW :** `bfn-42-bfn-nightcap-pose.jpg`, `bfn-35-bfn-emote-pose.jpg`.
- **Storyboard :** `SB_03_Bambou_Mort_Victoire`.

#### État 11 : `victoire/réaction` (`Victory` via `WaveCleared`, `1.60 s`)
#### Candidate A (Rejetée — Archivée) — *Sautillement Joyeux `PlantAnimationController`*
- **Raison du rejet :** **VETO du Juge Beauté/Personnalité** — Voir `BambouSniper` sauter en l'air en secouant son fusil comme un hochet est totalement hors-personnage !

#### Candidate B (Rejetée — Archivée) — *Moulinet de Fusil Cowboy*
- **Intention :** Faire tourner le fusil de `360°` en pitch (`rz`) à la main droite.
- **Raison du rejet :** **VETO Critique & Technique** — `Organ_Limbs` mesure `2.35 st` de long : une rotation de `360°` autour du pivot d'épaule (`Y = 2.00 st`) fait transpercer le sol (`2.00 - 2.35 = -0.35 st`) ET le propre tronc de la plante !

#### Verdicts de Concurrence (Famille 6 — Victoire)
- **Agent Critique :** A `2/10` (hors personnage), B `3/10` (clipping sévère dans le sol et le corps).
- **Agent Juge — VETO STRICT :**
  > **VETO sur A et B.** Refonte (Candidate C) : **« Rangement d'arme + Salut à deux doigts du bord du chapeau »** ! Sobre, classe, 100 % lisible en `800×360` grâce au grand chapeau conique qui se relève d'un coup sec.

#### Candidate C — RETENUE (Refonte Post-Veto) — *Repos d'Arme & Salut du Chapeau (`1.60 s`)*
- **Intention & personnalité :** La vague est finie : `BambouSniper` redresse son fusil verticalement le long de son épaule droite (`+32°`, zéro contact avec le sol !), tourne le buste à `3/4` (`ry = -18°`), soulève fièrement le bord de son chapeau tressé (`Hat rz = +12°`) en un **salut de maître tireur**, puis le rabaisse avec un hochement calme.
- **Timings (`1.60 s`) :**
  - `0.00 -> 0.25 s` (**Mise au repos de l'arme**) : `Limbs` pivote doucement en garde haute (`rz = +32°, ry = -10°`), `Stem` se redresse (`py = +0.05 st, ry = -18°`).
  - `0.25 -> 1.05 s` (**Salut du Chapeau**) : `Core` hoche légèrement (`-4° -> +3°`), **`Hat` se relève net (`rz = +12°, py = +0.04 st`)** en dévoilant les yeux calmes puis redescend à `+2°`.
  - `1.05 -> 1.60 s` (**Retour au calme**) : lissage propre vers `Idle` (`Limbs` redescend à l'horizontale).
- **VFX & Sons :** `1–2` éclats cristal discrets sur la visière en `Élevé` (`0` blocage UI `800×360`).
- **Références GW :** `gw2-31-gw-2-victory-podium-plants-zombies.jpg` (pose de victoire sobre de droite sur le podium), `bfn-42-bfn-nightcap-pose.jpg` (jeu du chapeau).
- **Storyboard :** `SB_03_Bambou_Mort_Victoire`.

---

## 4. Table de Correspondance Storyboards → `Motor6D.C0` (`BambouSniper`)

| Storyboard ID | État(s) couverts | Clip / Canal Luau cible | Pics clés `Motor6D.C0` (en studs & degrés) |
| :--- | :--- | :--- | :--- |
| `SB_03_Bambou_Idle` | `idle` | `CLIPS.BambouSniper.Idle` (`2.20 s`, loop) | `Stem ry=±4.5°`, `Limbs ry=±5.5°` (canon plat), `Core ry=∓2.2°`, `Head=id`, `Hat rz=-4°±2°` |
| `SB_03_Bambou_Apparition_Move` | `apparition`, `déplacement` | `appearUntil` (`0.38 s`), `moveUntil` (`0.30 s`) | Apparition: `Limbs rz=-16° -> 0°`, `Hat rz=-8° -> +6°`; Move: `Base py=+0.24`, `Limbs rz=+22°` |
| `SB_03_Bambou_Sniper_Recul` | `anticipation`, `attaque`, `capacité spéciale` | `Shoot` (`0.62 s`), `Special` (`0.76 s`), Juice `0.055 s` | Ant: `Limbs px=+0.035/rz=-3°` (verrouillé); Shoot: `Limbs px=-0.18/rz=+14°`, `Stem +35%`, `Hat py=+0.08/rz=+10°`; Special: `Limbs px=-0.22/rz=+17°` + twist culasse `ry=-8°` |
| `SB_03_Bambou_Degats_Slow` | `dégâts`, `ralentissement` | `Hit` (`0.40 s`), `stunUntil`, `isSlowed` | Hit: `Stem rz=+11°`, `Hat rz=+14° -> -7°`; Slow: `Stem py=-0.05/rz=-5°`, tremblement `Limbs 26 Hz ±3.2°` |
| `SB_03_Bambou_Soin_Boost` | `soin/boost` | `healUntil` (`0.45 s`), `JB` (`0.76 s` boucle sur `4.0 s`) | Heal: `Stem py=+0.07`, `Hat rz=+5°`; JB: ancrage bas `Base py=-0.03`, `Limbs px=+0.05±0.03` focus froid |
| `SB_03_Bambou_Mort_Victoire` | `mort` (`PDeath`), `victoire/réaction` | Clone `PDeath` (`0.42 s`), `victoryUntil` (`1.60 s`) | PDeath: `Stem py=-0.32/rz=-22°`, `Hat rz=-32°`; Victory: `Limbs rz=+32°`, `Stem ry=-18°`, `Hat rz=+12°` |
