# Concurrence Pilote 6 — `LotusCristal` (11 États)

> **Statut :** Lot `M1B` — Préparation isolée (aucune modification du code de production).  
> **Identité Pilote :** Élégance mystique & soutien prismatique (*Support / Gel Zone*), nénuphar d'ancrage large (`Organ_Base`, `0.898 × 0.902 × 0.284`, `728` tris), tige fine élancée (`Organ_Stem`, `504` tris), bras pétales-cristaux flottants (`Organ_Limbs`, `1 384` tris), cœur prismatique (`Organ_Core`, `3 000` tris), couronne de 8 pétales facettés (`Organ_Head`, `2 760` tris) et cristal apex lévitant (`Organ_Hat`, `484` tris).  
> **Données gameplay & rig vérifiées :** `GameConfig.PLANTS.LotusCristal` (`fireRate = 1.65 s`, `damage = 22`, `slowFactor = 0.52`, `slowDuration = 3.0 s`, `gelZoneAmplify = 0.20`, `element = "Gel"`, `category = "Cristal"`, couleur `#84E8FF`) ; `PlantAssembler.SPECIES_PROFILES.LotusCristal` (`style = "gel_zone_shooter"`, `sockets = { "Muzzle_Core", "Orb_Top" }`, `isArmedLimbs = false`, `attachTarget = "Core"`, `animArchetype = "Support"`) ; `PlantAbilities.luau:852-865` (`gelAmplifyUntil = now + 3.5 s`, rayon `8 st`) ; `VFXManager.luau:2982-3001` (`CrystalAmp` + `ShockRing` `#B296FF` + `LotusPrismSparks` `IceShatter`) ; `AudioConfig` (`Shoot_LotusCristal`, `Plant_Fertilize`, `Impact_Ice`, `Plant_Death`).

---

## 0. Contrat Technique Global & Contraintes Matériaux Mobile (`LotusCristal`)

### 0.1 Matériaux `flat shading` vs Transparence Mobile (`800×360`)
- **Constat rig (`LotusCristal_final.blend`) :** Les prismes et les 8 pétales de la couronne utilisent un rendu **facetté (`flat shading`)** avec matériau opaque (`AlphaMode.Opaque`).
- **Règle d'optimisation mobile (`SPEC.md` & `CHARTE_JUICE_VFX_ANIMATIONS.md`) :** **Interdiction de recourir à de la transparence lourde empilée (multi-couches `Glass` ou `Transparency = 0.3..0.6` sur plusieurs meshes/particules)** qui provoquerait de l'overdraw GPU sur téléphone `800×360`.
- **Comment vendre la brillance cristalline à coût zéro :** Exploiter les **arêtes `flat shading`** par des **rotations lentes et fluides (`yaw`/`roll` doux déphasés entre `Core`, `Head` et `Hat`)** afin que chaque facette accroche naturellement la lumière directionnelle du jardin, complétées uniquement sur les actions fortes par de rares micro-éclats `IceShatter` (`<= 5` en `Élevé`, `<= 3` en `Léger`).

### 0.2 Option Déverrouillage `LOCKED_HEAD_SPECIES.LotusCristal` (Couronne de 8 Pétales)
- *Actuel (`PlantAnimationClips.luau:33`) :* `LotusCristal = true` (verrouille `Joint_Head = CFrame.identity`).
- *Contrat retenu pour `M2B`/`M3` :* **Option déverrouillage ciblé `LOCKED_HEAD_SPECIES.LotusCristal = nil` sur plante pure (`organs.Head == "LotusCristal"` et `organs.Core == "LotusCristal"`)**.
- **Pourquoi c'est sûr sur `LotusCristal` :** Dans `LotusCristal_final.blend`, `Organ_Head` (`0.371 × 0.545 × 0.354`) est une **couronne de 8 pétales** posée autour du cou/cœur (`Head_Attach_Bottom` à `z = 0.59`, `Core_Attach_Center` à `z = 0.72`), et **non** des lunettes collées sur des yeux ! En bornant `Joint_Head` à une respiration verticale douce (`py ±0.032 st`) + inclinaison gracieuse (`±3.5°` pitch/roll, `±3.0°` yaw) en léger déphasage de `Core`, la couronne semble respirer et flotter sans jamais se détacher de `Hat` (`Hat_Attach_Bottom` à `z = 0.865`). Sur un **hybride hétérogène** (`organs.Head ~= organs.Core`), `lockHeadToCore` reste `true` pour préserver la sécurité d'assemblage.

### 0.3 Hiérarchie `Motor6D.C0` & Réseau
- `Root (Anchored=true)` → `Base` (nénuphar stable) → `Stem` → `Limbs` | `Core` → `Head` → `Hat` (cristal apex). `0 ScaleTo` 60 FPS, `0` nouveau `RemoteEvent`, budget `< 2 Ko/s` (`UnreliableRemoteEvent` `<= 95 st`, micro-batch `0.06 s`), culling `> 90–95 st`.

---

## 1. Synthèse de Concurrence & Boucle `VETO → Refonte`

| # | État | Canal Roblox | Cand A (Fidèle) | Cand B (Cartoon) | Cand C (Refonte Veto) | Verdict Final |
| :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| 1 | `idle` | `Idle` (loop) | Balancement `1.97 s` actuel | Rotation continue 360° + flottement haut | **VETO sur A & B → Cand C** (Courbe en S `2.40 s` + respiration couronne 8 pétales + miroitement `flat shading`) | **Cand C (Retenue)** |
| 2 | `apparition` | `AppearPlayed` | Pop `0.34 s` brusque | Spirale verticale + éclats d'eau | **Cand B calibrée** (Éclosion lente et gracieuse `0.46 s`) | **Cand B calibrée (Retenue)** |
| 3 | `déplacement` | `N/A` + `Move` | `N/A` ligne + saut `0.32 s` sec | `N/A` ligne + lévitation glissée `0.40 s` | — | **Cand B sur `Move` + `N/A` ligne** |
| 4 | `anticipation` | `Pre-Attack` (`0.065 s`) | Compression `0.055 s` | Recul brusque | — | **Cand B calibrée (`0.065 s` fluide)** |
| 5 | `attaque` | `Shoot` (`1.65 s` cycle) | Tir `0.70 s` actuel | Geste ample de sceptre magique | — | **Cand B (Retenue)** |
| 6 | `capacité spéciale` | `Special` / `Harvest` (Zone Gel `+20 %`) | `Harvest` `0.70 s` simple | Dôme de cristal semi-transparent lourd | **VETO sur A & B → Cand C** (Ouverture radiale prismatique `0.85 s` + anneau sol court `0.34 s`, `0` transparence lourde) | **Cand C (Retenue)** |
| 7 | `dégâts` | `Hit` + `TriggerStunAt` | Recul `0.40 s` sec | Chute de pétales excessive | — | **Cand A adoucie (Retenue)** |
| 8 | `ralentissement` | `IsSlowed` | Frisson rapide `28 rad/s` | Oscillation cristallisée très lente + léger frisson | — | **Cand B (Retenue)** |
| 9 | `soin/boost` | `Heal` + `JB` (`4.0 s`) | Sautillement sautillant | Lévitation radieuse & harmonie prismatique | — | **Cand B (Retenue)** |
| 10 | `mort` | `PDeath` (clone `0.42 s`) | Flash vert simple | Éclosion inverse : pétales se referment + cristal chute | — | **Cand B (Retenue)** |
| 11 | `victoire/réaction` | `Victory` (`1.60 s`) | Sautillement rapide générique | Révérence royale en lévitation + halo tournant | — | **Cand B (Retenue)** |

---

## 2. Fiches Détaillées des 11 États (Candidates Retenues & Rejetées)

### État 1 & État 6 — `idle` & `capacité spéciale` (Zone Gel `+20 %`) — **BOUCLE VETO → REFONTE**

#### Candidate A — *Boucle `Idle` `1.97 s` & `Harvest` `0.70 s` actuels* — **[REJETÉE PAR VETO]**
1. **Intention :** Utiliser `LotusCristal.Idle` (`1.96667 s`, `PlantAnimationClips.luau:2732-2793`) et `Harvest` (`0.70 s`, `2818-2841`) existants.
2. **Timings :** `Idle` `1.97 s` uniforme ; `Harvest` `0.20 s` tassement + `0.20 s` levée + `0.30 s` retour.
3. **Organes :** `Head` verrouillé (`0°`), `Core` ne tourne que de `±1.2°` en roll (aucun miroitement des facettes !), `Hat` se contente d'osciller de `±0.025 st` en `py`.
4. **Paramètres Roblox :** `LOCKED_HEAD_SPECIES.LotusCristal = true`, `fps = 30`.
5. **VFX & Audio :** `CrystalAmp` basique uniquement sur `PAB`.
6. **Citations GW :** L'élégance en S de `gw2-22` et le miroitement de `bfn-47` sont absents.
7. **Storyboard :** `SB-06-LC-IDLE-REJ-A` & `SB-06-LC-SPECIAL-REJ-A`.
8. **Verdicts :**
   - *Critique (9/20)* : La couronne de 8 pétales reste figée comme du plastique ; la plante paraît raide et oublie son identité cristalline.
   - *Juge Beauté/Personnalité :* **⛔ VETO #1** — *« LotusCristal doit être la plante la plus gracieuse du jeu : si sa couronne reste soudée sans respiration et si ses facettes ne tournent jamais doucement pour capter la lumière, elle ressemble à un plot décoratif. »*

#### Candidate B — *Lévitation haute 360° + dôme de cristal semi-transparent* — **[REJETÉE PAR VETO]**
1. **Intention :** Faire tourner `Core` et `Hat` à `360°` continus en lévitation (`py +0.35 st`) et afficher un dôme/aura de glace translucide permanent de `8` studs sur `Zone Gel`.
2. **Timings :** `Idle` rotation infinie ; `Special` dôme persistant `3.5 s`.
3. **Organes :** `Stem` s'étire anormalement (`+0.25 st`), `Core` et `Hat` tournent à `360°` (provoque des flips de quaternions `q` ou des torsions étranges sur `Motor6D.C0` avec `Base` fixe), `Organ_Head` décolle du tronc.
4. **Paramètres Roblox :** Multiples `Part` semi-transparentes (`Transparency = 0.45`) + `3` `ParticleEmitter` continus sur `Zone Gel`.
5. **VFX & Audio :** Dôme bleu semi-transparent couvrant toute la ligne.
6. **Citations GW :** Copie littérale maladroite d'une sphère d'énergie (`gw2-19`) sur un archétype qui doit rester aéré.
7. **Storyboard :** `SB-06-LC-IDLE-REJ-B` & `SB-06-LC-SPECIAL-REJ-B`.
8. **Verdicts :**
   - *Critique (10/20)* : Le dôme semi-transparent viole la lisibilité mobile `800×360` en cachant les zombies ; la rotation `360°` sur `Core` fait tourner le visage vers l'arrière (perte de regard vers `+X`).
   - *Juge Beauté/Personnalité :* **⛔ VETO #2 (Boucle `VETO → Refonte`)** — *« Trop de transparence mobile tue le FPS et cache les zombies, et tourner le visage à 360° fait perdre la ligne d'action ! Gardez le visage orienté vers `+X`, utilisez les rotations douces `±14°` sur les facettes `flat shading`, et libérez `Organ_Head` proprement pour une respiration de lotus. »*
   - *Technique :* Violation directe de la Charte Juice Niv. 4 (`§5 Interdits #1 & #2` : pas de dôme opaque/couvrant persistant) et surcoût fillrate mobile.

#### Candidate C (Refonte Post-Veto — État 1 `idle`) — *Courbe en S « Gemme Respirante » & Miroitement `flat shading` (`2.40 s`)* — **[RETENUE]**
1. **Intention :** Un rythme **lent, ample et soyeux** (`2.40 s`, le plus lent des 6 pilotes pour contraster avec `PimentTurbo`) : le nénuphar `Base` reste sagement ancré, la tige `Stem` dessine une courbe en S lente, la couronne de 8 pétales (`Head`) respire en flottant légèrement, et le cristal `Hat` pivote doucement en lacet (`±14°` — jamais `360°`) pour faire briller ses facettes `flat shading` sans aucune transparence lourde.
2. **Timings (`2.40 s` boucle `72 frames` @ 30 FPS) :**
   - `0.00–0.60 s` : Élévation inspiratoire (les pétales se soulèvent, `Stem` se redresse en S).
   - `0.60–1.20 s` : Miroitement droit (`Head`/`Hat` inclinaison précieuse `+4°` roll, cristal `Hat` pivote `+14°` yaw).
   - `1.20–1.80 s` : Descente apaisée (tassement très doux de la tige).
   - `1.80–2.40 s` : Miroitement gauche (`-14°` yaw) et retour exact à `t = 0.00 s` (`loop seam < 0.03°`).
3. **Mouvements par organe (`Motor6D.C0`) :**
   - `Root` : fixe (`Anchored = true`).
   - `Base` : quasi immobile (ancrage nénuphar `py = 0.004 * sin(2w)`, `roll ±0.6°`).
   - `Stem` : courbe en S lente `pitch ±2.6°`, `roll ±2.4°`, `yaw ±2.0°` (déphasé `-0.4 rad`).
   - `Limbs` : bras cristal en balancier gracieux d'ouverture `roll ±5.0°`, `pitch ±3.0°`, `py +0.025 * sin(w)`.
   - `Core` : bascule précieuse (« *Gem Tilt* ») `roll ∓2.5°`, `pitch ±1.8°` (visage toujours face à `+X`).
   - `Head` *(option `LOCKED_HEAD_SPECIES.LotusCristal = nil` en pur)* : respiration de la couronne `py +0.028 * sin(w - 0.5)`, `pitch ±2.8°`, `yaw ±4.0°` en contre-phase ; en hybride hétérogène → `CFrame.identity`.
   - `Hat` : lévitation douce `py +0.045 + 0.022 * sin(2w - 1.0)`, miroitement `yaw ±14°` (capte la lumière sur les facettes `flat shading` !) avec suivi retardé `0.035 s`.
4. **Paramètres Roblox :** Clip `Idle` (`duration = 2.40`, `fps = 30`, `loop = true`), zéro `Transparency` ajoutée.
5. **VFX & Audio :** `0` particule continue en `Léger` (`0` overdraw), option `1` micro-scintillement `SparkleBubble` très rare en `Élevé` uniquement.
6. **Citations GW & Transposition :** **`gw2/gw2-22-gw-2-rose-magic-pose.png`** (courbe en S continue + fluidité d'élan) + **`gw2/gw2-23`** (ancrage racines vs légèreté du haut) + **`bfn/bfn-47-bfn-character-select-animation.jpg`** (*« Gem Tilt »* faisant miroiter les facettes rigides). **Transposition :** pas de sceptre ni de cape ; la tige S + les 8 pétales `Head` + le cristal `Hat` reproduisent exactement cette préciosité cristalline.
7. **Storyboard & Mapping :** `SB-06-LC-IDLE` → `PlantAnimProfilesV2.LotusCristal.Idle`.
8. **Verdicts :** *Critique (19/20)* : Silhouette 5/5, Fluidité 5/5, Perfs mobile 5/5, Personnalité 4/5. *Juge Beauté* : **VETO levé — Grâce exemplaire**. *Technique* : `0` transparence lourde, zéro décollement `Head`/`Hat`. *Coordinateur* : **RETENUE**.

#### Candidate C (Refonte Post-Veto — État 6 `capacité spéciale`) — *Ouverture Radiale « Prisme de Gel +20 % » (`0.82 s`)* — **[RETENUE]**
1. **Intention :** Lorsque Lotus active/amplifie sa **Zone Gel (`+20 %` dégâts sur `8 st`, `3.5 s`)** ou joue son canal `Special`/`Harvest`, il s'ouvre comme une fleur de cristal qui pulse une onde froide **au ras du sol** (`ShockRing` plat court `0.34 s`), tout en maintenant les lignes de zombies 100 % visibles sur `800×360`.
2. **Timings (`0.82 s`, `25 frames` @ 30 FPS) :**
   - `0.00–0.14 s` : Recueillement (pétales et bras cristal se resserrent doucement vers le cœur, `Base` ancré).
   - `0.14–0.36 s` : Éclosion radiale (tige tendue `+0.07 st`, bras `Limbs` grand ouverts `±18°`, couronne `Head` élevée `+0.05 st`, cristal `Hat` en lévitation haute `+0.14 st`).
   - `0.36–0.58 s` : Maintien gracieux de l'aura avec rotation lente du cristal `Hat` (`+18°`).
   - `0.58–0.82 s` : Retour soyeux et amorti vers `Idle`.
3. **Mouvements par organe (`Motor6D.C0`) :**
   - `Base` : `py -0.02 → +0.02 → 0 st`.
   - `Stem` : `py -0.03 → +0.07 → 0 st`, `pitch -6° → +8° → 0°`.
   - `Limbs` : fermeture `-10°` → ouverture radiale majestueuse `roll ±18°`, `yaw ±12°`.
   - `Core` : redressement serein `pitch -8°` (regard vers le haut) + `py +0.04 st`.
   - `Head` *(si déverrouillée en pur)* : élévation `py +0.05 st`, `pitch +5°`, `yaw -10°` (les 8 pétales semblent tourner légèrement à l'unisson).
   - `Hat` : lévitation apex `py +0.14 st` + rotation miroitante `yaw +20°` (retourne ensuite doucement à `0°`).
4. **Paramètres Roblox :** Clip `Special` (`duration = 0.82`, `fps = 30`, `loop = false`) + compatibilité `Harvest`.
5. **VFX & Audio :** `VFXManager` `CrystalAmp` existant (`ShockRing` `#B296FF` `0.75 → 4.4 st` en `0.34 s` plat au sol + `CoreFlash` `#F2EBFF` + `<= 5` `IceShatter`, **`0` dôme semi-transparent**, **`0` camera shake**) ; audio `Plant_Fertilize` + `Impact_Ice` léger.
6. **Citations GW & Transposition :** `gw1/gw1-05-gw-sunflower-heal-animation-screenshot.jpg` (ouverture radiale et élan vertical lors du cast) + `bfn/bfn-47` (éclat prismatique). Transposé sans faisceaux opaques : la silhouette ouverte + le `ShockRing` plat court suffisent à lire la Zone Gel sur `800×360`.
7. **Storyboard & Mapping :** `SB-06-LC-SPECIAL` → `PlantAnimProfilesV2.LotusCristal.Special`.
8. **Verdicts :** *Critique (19/20)*. *Juge Beauté* : **VETO levé**. *Technique* : `0` transparence lourde mobile, `<= 5` part., conforme Charte Juice Niv. 4. *Coordinateur* : **RETENUE**.

---

### État 2 — `apparition` (Éclosion cristalline après `GrowDone`)

- **Candidate A (Rejetée) — *Pop sec `0.34 s`* :** Trop brutal pour un Lotus gracieux (`9/20`).
- **Candidate B Calibrée (Retenue) — *Éclosion lente & descente en plumes (`0.46 s`)* — [RETENUE] :**
  1. **Intention :** À l'inverse du jaillissement brutal de `DioneeCroqueuse`, Lotus Cristal éclot avec douceur : ses bras et ses pétales s'ouvrent comme une fleur au ralenti pendant qu'il se dépose sur son nénuphar.
  2. **Timings (`0.46 s`) :** `0.00–0.12 s` bouton fermé (tassement léger, bras rentrés) ; `0.12–0.32 s` éclosion souple vers le haut (`+0.09 st`, ouverture `Limbs`) ; `0.32–0.46 s` pose flottante du cristal `Hat`.
  3. **Organes :** `Base` (`py 0 → +0.02 → 0 st`), `Stem` (`py -0.04 → +0.08 → 0 st`, `roll ±3°`), `Limbs` (fermés `-12°` → déployés `+12°` → `0°`), `Core` (`pitch +6° → -4° → 0°`), `Head` (`py +0.04 st` si déverrouillée), `Hat` (descente en plume retardée `py +0.14 → 0 st`).
  4. **Paramètres Roblox :** `appearUntil = 0.46 s` dans `PlantAdditiveStatesV2` (courbe sinusoïdale amortie).
  5. **VFX & Audio :** `2–3` micro-éclats `IceShatter` `#84E8FF` + `Plant_Grow` pitch `1.08`.
  6. **Citations GW :** `gw1/gw1-04` & `gw2/gw2-22`.
  7. **Storyboard :** `SB-06-LC-APPEAR` → `PlantAdditiveStatesV2.ComputeAppearOffset("LotusCristal", u)`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 3 — `déplacement` (`N/A` locomotion continue + saut `Move` inter-vague / pelle)

- **Locomotion continue :** **`N/A`** (`Root.Anchored = true` sur parcelle).
- **Canal `Move` — Candidate A (Rejetée) :** Saut raide `0.32 s` (`9.5/20`).
- **Canal `Move` — Candidate B (Retenue) — *Glissade lévitée & pose nénuphar (`0.40 s`)* — [RETENUE] :**
  1. **Intention :** Déplacé d'une case, Lotus ne « saute » pas lourdement : il lévite en une courbe gracieuse avec le nénuphar `Base` légèrement incliné et se pose sans bruit comme sur de l'eau.
  2. **Timings (`0.40 s`) :** `0.00–0.08 s` léger soupir bas (`-0.03 st`) ; `0.08–0.28 s` lévitation haute (`+0.28 st`, courbe en S fluide) ; `0.28–0.40 s` atterrissage soyeux sans rebond dur.
  3. **Organes :** `Base` (`py +0.28 * sin(u*pi)`, `roll +5° * sin`), `Stem` (`pitch -6° * sin`, courbe S), `Limbs` (bras déployés en ailes d'équilibre `roll +14°`), `Core` (calme `pitch -4°`), `Head` (`py +0.03 st` si déverrouillée), `Hat` (flotte `+0.10 st` avec retard `0.035 s`).
  4. **Paramètres Roblox :** `moveUntil = 0.40 s`.
  5. **VFX & Audio :** `1` anneau bleu très fin ou `VFXManager.PlayJumpDust` (coupé en `Léger`) + `Plant_Water` léger.
  6. **Citations GW :** `gw2/gw2-22` (lévitation fluide) + `gw2/gw2-23`.
  7. **Storyboard :** `SB-06-LC-MOVE` → `PlantAdditiveStatesV2.ComputeMoveOffset("LotusCristal", u)`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 4 — `anticipation` (Concentration prismatique avant tir `0.065 s`)

- **Candidate A (Rejetée) — *Compression rapide `0.055 s`* :** Trop saccadée pour Lotus (`10/20`).
- **Candidate B Calibrée (Retenue) — *Inspiration flottante & retrait des bras pétales (`0.065 s`)* — [RETENUE] :**
  1. **Intention :** Avant de lancer un éclat de gel, Lotus aspire brièvement l'énergie en reculant ses deux bras-pétales vers l'arrière et en soulevant légèrement la tête (`Core`/`Head`) au lieu de s'écraser brutalement vers le sol.
  2. **Timings (`0.065 s`) :** `0.000–0.042 s` ouverture inspiratoire en arrière ; `0.042–0.065 s` concentration au point d'élan.
  3. **Organes :** `Base` (`py -0.02 st`), `Stem` (`pitch -7°`, `py +0.02 st`), `Limbs` (bras ramenés en arrière `pitch -12°`, `roll -8°`), `Core` (`pitch -5°`), `Head` (`py +0.02 st` si déverrouillée), `Hat` (`py +0.04 st`, `pitch +6°`).
  4. **Paramètres Roblox :** `antSec = 0.065 s` (`profile.plantAnticipationSec * 1.18`), non bloquant pour le projectile serveur.
  5. **VFX & Audio :** `0` VFX (réservé au tir).
  6. **Citations GW :** `gw2/gw2-22` (courbe d'élan gracieuse).
  7. **Storyboard :** `SB-06-LC-ANTICIP` → Phase A `Shoot`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 5 — `attaque` (Projection d'éclat Gel `Shoot`, `0.72 s`)

- **Candidate A (Rejetée) — *Clip `Shoot` actuel (`0.70 s`, `PlantAnimationClips.luau:2794-2817`)* :** Correct mécaniquement mais `Head` verrouillé et geste d'envoi trop symétrique sans élégance de poignet/pétale (`11.5/20`). *Verdict :* **Archivée rejetée**.
- **Candidate B (Retenue) — *Lancer de prisme en arc gracieux (`0.72 s`)* — [RETENUE] :**
  1. **Intention :** D'un geste ample et mesuré, Lotus projette les deux bras-cristaux en avant comme s'il libérait une onde de givre depuis `Muzzle_Core`, avec une contre-courbe souple de la tige et un miroitement du cristal `Hat`.
  2. **Timings (`0.72 s`, `22 frames` @ 30 FPS) :** `0.000–0.065 s` anticipation inspiratoire ; `0.065–0.250 s` projection fluide vers `+X` ; `0.250–0.460 s` *follow-through* majestueux des bras et du cristal `Hat` ; `0.460–0.720 s` retour lent sans à-coup à `Idle`.
  3. **Organes :** `Base` (`py -0.02 → +0.025 → 0 st`), `Stem` (`pitch -7° → +10°` en S fluide `→ 0°`), `Limbs` (`pitch -12° → +16°`, `roll -8° → +14°`, amplitude ample sans rigidité), `Core` (`pitch -5° → +8° → 0°`, `px +0.04 st`), `Head` (`py +0.03 st`, `pitch -4°` contre-mouvement gracieux si déverrouillée), `Hat` (suivi retardé `0.035 s`, `py +0.09 st`, `yaw +10°`).
  4. **Paramètres Roblox :** Clip `Shoot` (`duration = 0.72`, `fps = 30`, `loop = false`), socket `Muzzle_Core` (`(0.75, 0.10, 0)`).
  5. **VFX & Audio :** `PlayMuzzleFlash` cyan `#84E8FF` (`<= 4` part. `IceShatter`, **`0` `ShockRing`**, **`0` camera shake**) + `AudioManager.PlayPlantShoot("LotusCristal")` (`Shoot_LotusCristal`, `Plot60`).
  6. **Citations GW :** `gw2/gw2-22` & `gw2-23` (courbe d'envoi élégante).
  7. **Storyboard :** `SB-06-LC-ATTACK` → `PlantAnimProfilesV2.LotusCristal.Shoot`.
  8. **Verdicts :** Critique `18.5/20`, Juge Beauté validé, Technique `0` transparence lourde, Coordinateur **RETENUE**.

---

### État 7 — `dégâts` (`Hit` + `TriggerStunAt`)

- **Candidate B (Rejetée) — *Secousse brutale `±20°` type plante lourde* :** Casse la personnalité calme/aérienne (`10/20`). *Verdict :* **Archivée rejetée**.
- **Candidate A Adoucie (Retenue) — *Oscillation de cristal heurté (`0.42 s`)* — [RETENUE] :**
  1. **Intention :** Touché par un zombie, Lotus ondule comme un carillon de cristal heurté : recul modéré et ondulant sur `Stem`, les bras se replient en protection devant le cœur, le cristal `Hat` vibre doucement en fin d'onde.
  2. **Timings (`0.42 s`, `13 frames`) :** `0.00–0.11 s` recul ondulant ; `0.11–0.26 s` contre-onde douce ; `0.26–0.42 s` apaisement progressif.
  3. **Organes :** `Base` (`py -0.025 st`), `Stem` (`pitch -8°`, `roll -6°` → `+3°`), `Limbs` (se referment devant `Core` `yaw ±12°`), `Core` (`pitch -5°`), `Head` (`roll ∓3°` si déverrouillée), `Hat` (oscillation pendulaire retardée `±9°`, `py +0.05 st`).
  4. **Paramètres Roblox :** Clip `Hit` (`0.42 s`, `30 FPS`) + atténuation douce du `stunUntil` Boss (`amplitude ×0.75`).
  5. **VFX & Audio :** `0` `Highlight`, audio d'impact standard.
  6. **Citations GW :** `bfn/bfn-48` (repli protecteur des feuilles/bras).
  7. **Storyboard :** `SB-06-LC-HIT` → `PlantAnimProfilesV2.LotusCristal.Hit`.
  8. **Verdicts :** Critique `17.5/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 8 — `ralentissement` (`IsSlowed`)

- **Candidate A (Rejetée) — *Frisson rapide `28 rad/s`* :** Transforme Lotus en vibromasseur, contraire à la glace cristalline (`10/20`).
- **Candidate B (Retenue) — *« Cristal figé » : mouvement ultra-ralenti + micro-frisson précieux (`IsSlowed`)* — [RETENUE] :**
  1. **Intention :** Lotus (déjà d'élément `Gel`) réagit au ralentissement ennemi en se figeant partiellement : sa boucle `Idle` devient deux fois plus lente (`0.45×`), ses pétales `Limbs` se resserrent en bouton fermé et un très fin tintement/frisson traverse `Hat`.
  2. **Timings (continu tant que `isSlowed == true`) :** `Idle` à vitesse `0.45×` + léger repli fermé et micro-vibration `22 rad/s` sur `Hat` uniquement.
  3. **Organes :** `Base` (`py -0.01 st`), `Stem` (`py -0.03 st`, `pitch -4°`), `Limbs` (refermés en bouton `roll -10°`, `yaw ±8°`), `Core` (`pitch -3°` incliné), `Head` (`py -0.02 st` si déverrouillée), `Hat` (frisson fin `roll ±2.5°` à `22 rad/s`).
  4. **Paramètres Roblox :** `PlantAdditiveStatesV2.ComputeSlowedOffset("LotusCristal", now)` + `idleSpeedMult = 0.45`.
  5. **VFX & Audio :** Teinte givre existante, `0` particule bloquante.
  6. **Citations GW :** `bfn/bfn-47` (posture précieuse économe).
  7. **Storyboard :** `SB-06-LC-SLOW` → `PlantAdditiveStatesV2`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 9 — `soin/boost` (`Heal` `0.45 s` + `JB` Coup de Jus `4.0 s`)

- **Candidate A (Rejetée) — *Rebond sautillant générique `16 rad/s`* :** Trop saccadé, casse l'élégance de Lotus (`9.5/20`).
- **Candidate B (Retenue) — *« Harmonie Prismatique » : élévation radieuse & rotation cristalline (`Heal` `0.45 s` / `JB` `4.0 s`)* — [RETENUE] :**
  1. **Intention :** En `Heal`, Lotus s'élève avec sérénité et déploie ses pétales. En `JB` (`4.0 s`), au lieu de sauter comme un ressort fou, il **entre en lévitation soutenue** (`py +0.10 st`) avec un balancement harmonieux rapide mais fluide (`10 rad/s`, zéro saccade), faisant miroiter toutes ses facettes `flat shading`.
  2. **Timings :** `Heal` `0.45 s` ; `JB` `4.00 s` (`0.00–0.25 s` envol gracieux, `0.25–3.65 s` lévitation ondulante `10 rad/s`, `3.65–4.00 s` descente douce).
  3. **Organes :** `Base` (`py +0.02 * wave`), `Stem` (`py +0.08 * fade`, courbe en S amplifiée), `Limbs` (ouverts en ailes célestes `roll ±16°` + ondulation fluide), `Core` (`py +0.06 * fade`, `yaw ±8°` miroitement), `Head` (`py +0.04 * fade` si déverrouillée), `Hat` (flotte haut `+0.12 * fade` avec rotation douce `yaw ±18°`).
  4. **Paramètres Roblox :** `healUntil = 0.45 s`, `juiceBoostUntil = 4.00 s`, modulation fluide sans `abs(sin)` brutal.
  5. **VFX & Audio :** `JB` aura client existante + `Plant_Fertilize`.
  6. **Citations GW :** `gw1/gw1-05` (rayonnement d'énergie vers le haut) + `gw2/gw2-22` (lévitation gracieuse).
  7. **Storyboard :** `SB-06-LC-BUFF` → `PlantAdditiveStatesV2.ComputeBuffOffset("LotusCristal", ...)`.
  8. **Verdicts :** Critique `19/20`, Juge Beauté conquis (respecte enfin l'élégance même en survoltage), Technique `0 ScaleTo`, Coordinateur **RETENUE**.

---

### État 10 — `mort` (`PDeath` clone client détaché `0.42 s`)

- **Candidate A (Rejetée) — *Chute lourde brutale* :** Trop agressive pour Lotus (`9/20`).
- **Candidate B (Retenue) — *« Fleur Fanée de Cristal » : repli des pétales & descente douce du prisme (`0.42 s`)* — [RETENUE] :**
  1. **Intention :** À la destruction serveur (`CombatEngine.removePlantFromPlot`), le clone client détaché referme ses bras-pétales autour du cœur comme un lotus qui se ferme la nuit, s'incline élégamment sur le côté et s'évanouit avec le cristal `Hat` qui descend en dernier.
  2. **Timings (`0.42 s`) :** `0.00–0.14 s` fermeture des bras `Limbs` + léger soulèvement du cristal `Hat` ; `0.14–0.30 s` inclinaison gracieuse de la tige (`pitch -32°`, `roll +18°`) ; `0.30–0.42 s` descente du cristal + fondu transparence (`0 → 1`) + rétraction finale du clone.
  3. **Organes (clone client détaché sans `Motor6D` actif) :** `Base` s'affaisse ; `Stem` s'incline `-32°` ; `Limbs` se referment en coupe ; `Core` + `Head` s'inclinent ; `Hat` flotte `0.04 s` de plus puis retombe au centre.
  4. **Paramètres Roblox :** `PDeath` sur `CombatVFXBatch` `kind == "P"` (`sp == "LotusCristal"`), `Trove` + `Debris:AddItem(clone, 0.45)`.
  5. **VFX & Audio :** `VFXManager` `kind == "P"` + `3` éclats `IceShatter` `#84E8FF`, `Plant_Death`.
  6. **Citations GW :** `bfn/bfn-47` (préciosité conservée jusqu'à la disparition).
  7. **Storyboard :** `SB-06-LC-DEATH` → `PlantAdditiveStatesV2.PlayPlantDeathClone`.
  8. **Verdicts :** Critique `18.5/20`, Juge OK, Technique 100 % compatible `:Destroy()` serveur, Coordinateur **RETENUE**.

---

### État 11 — `victoire/réaction` (`Victory` `1.60 s` via `WaveCleared`)

- **Candidate A (Rejetée) — *Sautillement rapide `victoryUntil`* :** Fait sautiller un Lotus zen comme un ressort fou (`8/20`). *Verdict :* **Archivée rejetée**.
- **Candidate B (Retenue) — *Révérence Royale en Lévitation & Couronne Miroitante (`1.60 s`)* — [RETENUE] :**
  1. **Intention :** À la fin de la vague (`WaveCleared`), Lotus célèbre avec distinction : il s'élève doucement en lévitation, écarte ses bras-cristaux en révérence gracieuse, incline légèrement la tête (`Core` + `Head`) vers le jardin et fait miroiter son cristal `Hat`.
  2. **Timings (`1.60 s`) :** `0.00–0.40 s` élévation souple (`+0.12 st`) + ouverture des bras ; `0.40–1.20 s` révérence inclinée (`pitch +10°`, `yaw ±10°`, cristal tournant `±22°`) ; `1.20–1.60 s` retour apaisé sur le nénuphar.
  3. **Organes :** `Base` (`py +0.04 * wave`), `Stem` (`py +0.10 * wave`, courbe en S élégante), `Limbs` (ouverture en arc royal `roll ±20°`, `yaw ±12°`), `Core` (inclinaison gracieuse de révérence `pitch +10°`), `Head` (`py +0.04 * wave`, bascule douce si déverrouillée), `Hat` (`py +0.14 * wave`, rotation miroitante `yaw ±22°`).
  4. **Paramètres Roblox :** `victoryUntil = 1.60 s` dans `PlantAdditiveStatesV2.ComputeVictoryOffset("LotusCristal", ...)`.
  5. **VFX & Audio :** `0` particule bloquante en `800×360` ; son de victoire vague.
  6. **Citations GW & Transposition :** **`gw1/gw1-04-gw-sunflower-heal-animation-screenshot.jpg`** (inclinaison douce accueillante) + **`gw2/gw2-22`** (pose magique en lévitation) + **`gw2/gw2-31`** (podium à signatures distinctes). **Transposition :** révérence prismatique zen qui contraste fortement avec la pose showbiz de `MaisPopcorn` et les claquements punks de `DioneeCroqueuse`.
  7. **Storyboard :** `SB-06-LC-VICTORY` → `PlantAdditiveStatesV2.ComputeVictoryOffset("LotusCristal", rem, now)`.
  8. **Verdicts :** Critique `19.5/20`, Juge Beauté validée à l'unanimité, Technique `0` transparence lourde, Coordinateur **RETENUE**.

---

## 3. Récapitulatif Technique d'Intégration Future (`LotusCristal`)
- **`LOCKED_HEAD_SPECIES.LotusCristal` :** passer à `nil` pour plante pure afin de permettre la respiration douce de la couronne de 8 pétales (`Organ_Head`, bornée à `py ±0.032 st`, `±3.5°` pitch/roll), et garder verrouillée en hybride hétérogène.
- **Matériaux `flat shading` :** conserver `AlphaMode.Opaque` sur les organes (zéro transparence lourde mobile) ; la brillance est produite par les rotations lentes des facettes (`Core` + `Head` + `Hat`).
- **`PlantAnimationClips.luau` & `PlantAdditiveStatesV2.luau` :** allonger `Idle` à `2.40 s` (`72 frames`), ajouter `Special` (`0.82 s`) pour la Zone Gel `+20 %`, et remplacer les additifs sautillants génériques (`Appear`, `Move`, `JB`, `Victory`) par des courbes fluides dédiées à `LotusCristal`.
