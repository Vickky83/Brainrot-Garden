# Concurrence Pilote 5 — `MaisPopcorn` (11 États)

> **Statut :** Lot `M1B` — Préparation isolée (aucune modification du code de production).  
> **Identité Pilote :** Showbiz cinéma bondissant (*Shooter / Pop-Stun*), lunettes 3D rouge/cyan (`Organ_Head`, `1 056` tris), tête d'épi expressive (`Organ_Core`, `1 502` tris), touffe de popcorn éclaté (`Organ_Hat`, `2 600` tris), pot rayé rouge/blanc (`Organ_Stem`, `2 608` tris) et double blasters popcorn akimbo (`Organ_Limbs`, `2 312` tris).  
> **Données gameplay & rig vérifiées :** `GameConfig.PLANTS.MaisPopcorn` (`fireRate = 1.50 s`, `damage = 30`, `shotsPerVolley = 1`, `splashRadius = 4.5`, `stunEveryNShots = 4`, `stunDuration = 1.5 s`, `stunImmunitySec = 3.2 s`, `element = "Feu"`, couleur `#FFCE34`) ; `PlantAbilities.luau:379-385` (`popcornShotCount`, `nextShotPopcornStun` 1 tir sur 4) ; `VFXManager.luau:2904-2923` (`PopcornStunSparks` + `ShockRing` or beurre `#FFE055`) ; `AudioConfig` (`Shoot_MaisPopcorn`, `Bomb_Explode`, `Impact_Fire`, `Plant_Death`).

---

## 0. Contrat Technique Global & Résolution du Désalignement `PlantAssembler`

### 0.1 Verrouillage Strict des Lunettes 3D (`LOCKED_HEAD_SPECIES.MaisPopcorn = true`)
- **Règle non négociable (`SPEC.md §3.1`) :** **`LOCKED_HEAD_SPECIES.MaisPopcorn = true` DOIT ÊTRE CONSERVÉ** (`lockHeadToCore = true`, `Joint_Head = CFrame.identity` sur `100 %` des frames en jeu pur comme en hybride tant que `Head` porte les lunettes).
- **Pourquoi :** Dans `MaisPopcorn_final.blend`, `Organ_Head` (`0.425 × 0.643 × 0.212`, `1 056` tris) représente les lunettes 3D rouge/cyan posées devant les yeux d'`Organ_Core`. Tout offset sur `Joint_Head` ferait immédiatement glisser ou flotter les lunettes devant le visage.
- **Où vit l'expressivité :** Toute l'attitude « cool cinéma / star de blockbuster » est portée par :
  1. **`Core`** (bascule de tête malicieuse en `pitch`/`roll`/`yaw`, les lunettes 3D suivant à `100 %` sans aucun glissement),
  2. **`Hat`** (couronne de popcorn `2 600` tris avec suivi retardé `0.035 s` et rebonds verticaux `py` comme des grains qui sautent),
  3. **`Limbs`** (double blasters akimbo `2 312` tris en garde alternée) + **`Stem`** (élan du torse rayé).

### 0.2 Résolution Explicite du Désalignement `PlantAssembler.luau` (`isArmedLimbs = false` vs `ShootL`/`ShootR`)
- **Constat précis dans les sources :**
  1. `PlantAssembler.luau:246-257` déclare `MaisPopcorn` avec `isArmedLimbs = false`, `sockets = { MUZZLE_CORE }`, `attachTarget = "Core"`, `burstCount = 1`, `muzzleOffset = Vector3.new(0.75, 0.14, 0)`.
  2. Pourtant, `PlantAssembler.luau:562-573` (`EnsureMultiWeaponSockets`) et `MaisPopcorn_final.blend` définissent **`Muzzle_L`** `(0.281, +0.363, 0.492)` et **`Muzzle_R`** `(0.281, -0.363, 0.492)` sur `Organ_Limbs` !
  3. Et `PlantAnimationClips.luau:2679-2714` contient déjà les clips **`ShootL`** et **`ShootR`**, tandis que `PlantAnimationController.luau:479-480` choisit `ShootL` si `shotIdx % 2 == 1` et `ShootR` sinon.
  4. Conséquence actuelle : en jeu réel, `ResolveFireProfile` lit `isArmedLimbs = false`, donc `CombatEngine.firePlantProjectile` tire depuis `Muzzle_Core` (le nez/visage) au lieu des blasters `Muzzle_L`/`Muzzle_R`, et comme `shotsPerVolley = 1`, `PlantAnimationController` reçoit toujours `shotIndex = 1` → seul `ShootL` est joué, jamais `ShootR` ! De plus, en hybride, `Organ_Limbs` de `MaisPopcorn` n'est pas reconnu comme bras armé (`ARMED_LIMBS_SPECIES.MaisPopcorn == nil`).
- **Contrat de résolution documenté pour `M2B` & `M3` (sans altérer le DPS `1.50 s` / `1` projectile par tir) :**
  1. Passer `PlantAssembler.SPECIES_PROFILES.MaisPopcorn` à :
     - **`isArmedLimbs = true`**, `attachTarget = "Limbs"`,
     - **`sockets = { MUZZLE_L, MUZZLE_R }`**, `burstCount = 1` *(conserve strictement `1` projectile par tir pour ne pas doubler le DPS)*,
     - `ARMED_LIMBS_SPECIES.MaisPopcorn = true` est alors automatiquement généré (`PlantAssembler.luau:319-324`), ce qui garantit aussi le bon socket sur les **hybrides** greffés avec `Limbs = "MaisPopcorn"`.
  2. Synchronisation de l'alternance Gauche/Droite (`ShootL` ↔ `ShootR` + `Muzzle_L` ↔ `Muzzle_R`) :
     - Côté serveur (`CombatEngine.firePlantProjectile` / `PlantAbilities.ExecuteAttack`), utiliser `(plant.popcornShotCount or 1)` (ou un compteur générique `plant.altShotIndex`) pour passer `shotIndex = plant.popcornShotCount` à `firePlantProjectile` (`sockets[((sIdx - 1) % 2) + 1]`) et encoder la parité dans `PlantAnimAction` (`a = "Shoot"` ou `"Special"` avec `s = sIdx` ou alternance par `actionParity` client sur `RigHandle.juiceShotIndex` avec `0` octet supplémentaire sur le paquet réseau !).
  3. **4e tir Stun (`1/4` `nextShotPopcornStun == true`) :** Déclenche l'état **`capacité spéciale`** (`"Special"` / double pose akimbo croisée avec tir amplifié `PopStun` sans changer le `burstCount = 1` de dégâts, tout en autorisant `ShockRing` beurre doré `3.4 st` conforme à la Charte Juice Niv. 4).

---

## 1. Synthèse de Concurrence & Boucle `VETO → Refonte`

| # | État | Canal Roblox | Cand A (Fidèle) | Cand B (Cartoon) | Cand C (Refonte Veto) | Verdict Final |
| :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| 1 | `idle` | `Idle` (loop) | Rebond simple `1.57 s` | Danse disco exagérée | — | **Cand B calibrée (Retenue)** |
| 2 | `apparition` | `AppearPlayed` | Pop `0.34 s` générique | Salut star + ajustement lunettes 3D | — | **Cand B (Retenue)** |
| 3 | `déplacement` | `N/A` + `Move` | `N/A` ligne + saut `0.32 s` | `N/A` ligne + rebond pop `0.34 s` | — | **Cand B sur `Move` + `N/A` ligne** |
| 4 | `anticipation` | `Pre-Attack` (`0.055 s`) | Tassement symétrique | Repli trop ample | — | **Cand B calibrée (`0.055 s`)** |
| 5 | `attaque` | `ShootL` / `ShootR` | `Muzzle_Core` + `ShootL` bloqué | Double tir simultané (casse `burstCount=1`) | **VETO sur A & B → Cand C** (Vraie alternance akimbo `Muzzle_L`/`Muzzle_R`, `LOCKED_HEAD=true`) | **Cand C (Retenue)** |
| 6 | `capacité spéciale` | `Special` (Stun `1/4`) | Même clip que `ShootL` | Saut périlleux + flash blanc | **VETO sur A & B → Cand C** (Croisement akimbo « Blockbuster Pop » + `ShockRing` beurre doré) | **Cand C (Retenue)** |
| 7 | `dégâts` | `Hit` + `TriggerStunAt` | Recul `0.40 s` | Bascule `Hat` hors cadre | — | **Cand A enrichie (Retenue)** |
| 8 | `ralentissement` | `IsSlowed` | Frisson neutre | Grains figés + grelottement saccadé | — | **Cand B (Retenue)** |
| 9 | `soin/boost` | `Heal` + `JB` (`4.0 s`) | Rebond standard | Rythme pop-jazz rapide + mitraille visuelle | — | **Cand B (Retenue)** |
| 10 | `mort` | `PDeath` (clone `0.42 s`) | Flash simple | Éclatement popcorn en vrille + lunettes tombantes | — | **Cand B (Retenue)** |
| 11 | `victoire/réaction` | `Victory` (`1.60 s`) | Sautillement générique | Pose « Disco Showbiz » akimbo levé | — | **Cand B (Retenue)** |

---

## 2. Fiches Détaillées des 11 États (Candidates Retenues & Rejetées)

### État 1 — `idle` (Attente rythmique « Pop-Beat »)

- **Candidate A (Rejetée) — *Rebond timide actuel (`1.56667 s`, `PlantAnimationClips.luau:2629-2678`)* :** `Base` `±0.02 st`, `Core` quasi immobile (`roll ±0.9°`), `Limbs` symétriques à `±2.5°`, aucun feeling showbiz ni d'attitude lunettes 3D. *Verdict :* **Archivée rejetée** (`10/20`).
- **Candidate B Calibrée (Retenue) — *Groove cinéma « Pop-Beat » avec pose 3/4 cool* — [RETENUE] :**
  1. **Intention :** Maïs Popcorn garde le tempo d'un générique de cinéma : petit rebond élastique en double-temps sur la base, blasters akimbo en garde décalée (droit prêt haut, gauche détendu bas), menton/lunettes 3D légèrement relevés de 3/4 vers `+X`, grains de `Hat` qui sautillent à chaque double-beat.
  2. **Timings (`1.50 s` boucle `45 frames` @ 30 FPS — calé sur sa cadence `1.50 s`) :**
     - `0.00–0.375 s` : Beat 1 (tassement léger + blaster gauche monte).
     - `0.375–0.750 s` : Contre-temps 1 (rebond haut + coup d'œil cool `+5° yaw`).
     - `0.750–1.125 s` : Beat 2 (tassement + blaster droit monte).
     - `1.125–1.500 s` : Contre-temps 2 + retour exact à `t = 0.000 s` (`loop seam < 0.05°`).
  3. **Mouvements par organe (`Motor6D.C0`) :**
     - `Root` : fixe (`Anchored = true`).
     - `Base` : double rebond `py = 0.022 * abs(sin(2w))`, `roll = ±1.6°`.
     - `Stem` : balancement latéral showbiz `roll = ±2.4°`, `yaw = ±3.8°`.
     - `Limbs` : alternance douce akimbo `pitch ±5.5°`, `yaw ±5.0°`, `py = +0.015 * sin(2w)`.
     - `Core` : attitude cool (`pitch -3.5°` menton haut + `roll ±2.2°` + `yaw ±4.5°`).
     - `Head` : **`CFrame.identity` STRICT** (`LOCKED_HEAD_SPECIES.MaisPopcorn = true` → lunettes 3D 100 % verrouillées sur `Core`).
     - `Hat` : suivi retardé `0.035 s` + micro-pop vertical `py = +0.024 * abs(sin(2w - 0.5))`, `pitch ±3.0°`.
  4. **Paramètres Roblox :** Clip `Idle` (`duration = 1.50`, `fps = 30`, `loop = true`), `lockHeadToCore = true`.
  5. **VFX & Audio :** `0` VFX, `0` son.
  6. **Citations GW & Transposition :** `gw1/gw1-02-gw-peashooter-idle-pose-screenshot.jpg` (attitude assurée paupières/regard + inclinaison légère) + `gw2/gw2-20` (lunettes dégagées orientées vers l'action). **Transposition :** pas de bouche-canon ; les lunettes 3D verrouillées sur `Core` orientent le regard au-dessus des deux blasters popcorn.
  7. **Storyboard & Mapping :** `SB-05-MP-IDLE` → `PlantAnimProfilesV2.MaisPopcorn.Idle`.
  8. **Verdicts :** Critique `18/20`, Juge Beauté validé, Technique `0` drift lunettes 3D, Coordinateur **RETENUE**.

---

### État 2 — `apparition` (Atterrissage après `GrowDone`)

- **Candidate A (Rejetée) — *Pop standard `0.34 s`* :** Identique aux autres tireurs sans geste akimbo. *Verdict :* **Archivée rejetée** (`10.5/20`).
- **Candidate B (Retenue) — *Entrée Star « Pop-Out » & double moulinet akimbo (`0.38 s`)* — [RETENUE] :**
  1. **Intention :** À la fin de la pousse, Maïs surgit comme un pop de maïs chaud, claque ses deux blasters vers `+X` et incline légèrement la tête (`Core` + lunettes 3D solidaires) en mode « prêt pour la séance ».
  2. **Timings (`0.38 s`) :** `0.00–0.08 s` tassement pop ; `0.08–0.21 s` jaillissement vertical + déploiement blasters ; `0.21–0.30 s` rebond de touffe `Hat` ; `0.30–0.38 s` pose finale.
  3. **Organes :** `Base` (`py -0.06 → +0.10 → 0 st`), `Stem` (`py -0.05 → +0.08`, `yaw -8° → +6° → 0°`), `Limbs` (écartement puis pointage `+X`, `roll ±14° → 0°`), `Core` (petit hochement cool `pitch -7° → +4° → 0°`), `Head` (`CFrame.identity` strict), `Hat` (pop différé `py +0.13 st` + `pitch ±10°`).
  4. **Paramètres Roblox :** `appearUntil = 0.38 s` dans `PlantAdditiveStatesV2` (via `Motor6D.C0`, **0 `ScaleTo`**).
  5. **VFX & Audio :** `2–3` micro-étincelles dorées `#FFCE34` (`SparkleBubble`) + `Plant_Grow` avec pitch `+0.08`.
  6. **Citations GW :** `gw2/gw2-29` (mise en scène devant cabine/projecteur) + `gw1-14`. Transposé en sortie de boîte popcorn.
  7. **Storyboard :** `SB-05-MP-APPEAR` → `PlantAdditiveStatesV2.ComputeAppearOffset("MaisPopcorn", u)`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique `lockHeadToCore = true` intact, Coordinateur **RETENUE**.

---

### État 3 — `déplacement` (`N/A` locomotion continue + saut `Move` inter-vague / pelle)

- **Locomotion continue :** **`N/A`** (plante ancrée sur parcelle, `Root.Anchored = true`).
- **Canal `Move` — Candidate A (Rejetée) :** Saut générique `0.32 s` (`10/20`).
- **Canal `Move` — Candidate B (Retenue) — *Bond élastique « Kernel Hop » (`0.34 s`)* — [RETENUE] :**
  1. **Intention :** Comme un grain qui saute dans la poêle : petit tassement rapide, bond en vrille légère (`yaw ±10°`) avec les deux blasters équilibrant le saut, et « pop » amusant du `Hat` à l'atterrissage.
  2. **Timings (`0.34 s`) :** `0.00–0.06 s` compression ; `0.06–0.21 s` arc `+0.26 st` ; `0.21–0.28 s` squash réception `-0.05 st` ; `0.28–0.34 s` retour exact.
  3. **Organes :** `Base` (`py +0.26 * arc`), `Stem` (`yaw 10° * sin`, `roll -8° * settle`), `Limbs` (bras écartés en balancier `roll ±15°`), `Core` (lunettes 3D suivent `Core` qui pique `-5°` au sommet), `Head` (`CFrame.identity`), `Hat` (`py +0.12 * settle`, `pitch ±12°`).
  4. **Paramètres Roblox :** `moveUntil = 0.34 s`.
  5. **VFX & Audio :** `VFXManager.PlayJumpDust` (en `Élevé`) + `Plant_Move` léger.
  6. **Citations GW :** `gw2/gw2-17` (bras balanciers en saut/rotation).
  7. **Storyboard :** `SB-05-MP-MOVE` → `PlantAdditiveStatesV2.ComputeMoveOffset("MaisPopcorn", u)`.
  8. **Verdicts :** Critique `17.5/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 4 — `anticipation` (Armement avant tir akimbo `0.055 s`)

- **Candidate A (Rejetée) — *Aucune anticipation (`0.00 s`)* :** Mode A (`plantAnticipationSec = 0`), tir sec sans armement du bras (`9/20`).
- **Candidate B (Retenue) — *Armement asymétrique du blaster actif (`0.055 s`)* — [RETENUE] :**
  1. **Intention :** Juste avant de presser la détente gauche ou droite, l'épaule et le blaster concernés reculent brièvement (`-0.06 st`) avec une torsion de `Stem` de `7°` qui charge le tir sans retarder le projectile serveur.
  2. **Timings (`0.055 s`) :** `0.000–0.035 s` armement du côté actif (`L` ou `R`) ; `0.035–0.055 s` verrouillage de visée.
  3. **Organes :** `Base` (`py -0.03 st`), `Stem` (`yaw ±7°`, `pitch -5°`), `Limbs` (côté actif armé vers l'arrière `px -0.07 st`, `yaw ±11°`), `Core` (`yaw ∓3°` pour garder les lunettes face à `+X`), `Head` (`CFrame.identity`), `Hat` (`roll ±6°` retardé).
  4. **Paramètres Roblox :** `plantAnticipationSec = 0.055` (Mode B Charte Juice Niv. 4).
  5. **VFX & Audio :** `0` VFX (réservé au départ de tir).
  6. **Citations GW :** `gw2/gw2-26` (contre-appui net de l'arme et de l'épaule avant le tir).
  7. **Storyboard :** `SB-05-MP-ANTICIP` → Phase A `ShootL`/`ShootR`.
  8. **Verdicts :** Critique `17.5/20`, Juge OK, Technique `0` latence gameplay, Coordinateur **RETENUE**.

---

### État 5 & État 6 — `attaque` (`ShootL`/`ShootR`) & `capacité spéciale` (Tir Stun `1/4`) — **BOUCLE VETO → REFONTE**

> Ici, les états 5 (`attaque` normale) et 6 (`capacité spéciale` 4e tir Stun) forment un **duo indissociable** à cause du désalignement `PlantAssembler` (`isArmedLimbs = false` vs `ShootL`/`ShootR`).

#### Candidate A — *Tir simple actuel (`Muzzle_Core` + `ShootL` unique bloqué)* — **[REJETÉE PAR VETO]**
1. **Intention :** Laisser `PlantAssembler.MaisPopcorn.isArmedLimbs = false` et jouer `ShootL` (`0.50 s`, `15 frames`, `PlantAnimationClips.luau:2679-2695`) à chaque tir.
2. **Timings :** `0.00–0.13 s` armement gauche ; `0.13–0.30 s` retour ; `0.30–0.50 s` repos. Aucune animation dédiée pour le 4e tir Stun.
3. **Organes :** `Limbs` pivote à gauche uniquement, le projectile sort de `Organ_Core` (le visage) ! `ShootR` est du code mort.
4. **Paramètres Roblox :** `isArmedLimbs = false`, `sockets = { MUZZLE_CORE }`, `burstCount = 1`.
5. **VFX & Audio :** `MuzzlePop` devant le visage (masque les lunettes 3D) + `Shoot_MaisPopcorn`.
6. **Citations GW :** Non conforme (`gw2-20` interdit de masquer les lunettes).
7. **Storyboard :** `SB-05-MP-ATTACK-REJ-A`.
8. **Verdicts :**
   - *Critique (7/20)* : Contresens visuel complet (le maïs a deux gros blasters popcorn mais tire par le nez, et son bras droit est paralysé !).
   - *Juge Beauté/Personnalité :* **⛔ VETO #1** — *« Inacceptable : pourquoi modéliser deux blasters rétro popcorn avec `Muzzle_L`/`Muzzle_R` et écrire `ShootL`/`ShootR` si le tir part du front et si le 4e tir étourdissant est invisible dans l'animation ? »*

#### Candidate B — *Double tir simultané akimbo (`burstCount = 2` forcé + salto `Hat`)* — **[REJETÉE PAR VETO]**
1. **Intention :** Passer `burstCount = 2` et tirer des deux bras à chaque coup (`0.38 s`) ; sur le 4e tir, faire un grand saut `py +0.45 st` avec rotation `Core` `360°` et gros flash beurre.
2. **Timings :** `0.00–0.06 s` anticip. ; `0.06–0.22 s` double recul ; `0.22–0.38 s` retour. Spéciale `0.75 s`.
3. **Organes :** `Limbs` tire les 2 bras en même temps symétriquement ; `Core` tourne à `360°` en spéciale.
4. **Paramètres Roblox :** `burstCount = 2`, `shotsPerVolley = 2` (casserait l'équilibrage DPS de `GameConfig` !).
5. **VFX & Audio :** `2` `MuzzlePop` à chaque tir + `ShockRing` sur chaque tir.
6. **Citations GW :** Perd le rythme « gauche-droite-gauche-BOOM » ; viole la Charte Juice Niv. 4.
7. **Storyboard :** `SB-05-MP-ATTACK-REJ-B`.
8. **Verdicts :**
   - *Critique (10/20)* : Symétrie robotique sur tir normal ; rotation `360°` trop longue et illisible sur `800×360`.
   - *Juge Beauté/Personnalité :* **⛔ VETO #2 (Boucle `VETO → Refonte`)** — *« Un tireur akimbo brille par l'alternance gauche/droite (1-2-3), suivie d'un 4e coup signature théâtral avec les deux canons ! De plus, interdit de modifier le gameplay `burstCount = 1` ou d'ajouter un `ShockRing` sur tir normal. »*
   - *Technique :* `burstCount = 2` doublerait le DPS réel en jeu ; `allowGroundRingNormalShot = false` violé.

#### Candidate C (Refonte Post-Veto — État 5 `attaque`) — *Alternance Akimbo Showbiz `ShootL` ↔ `ShootR` (`0.48 s`)* — **[RETENUE]**
1. **Intention :** Résoudre le désalignement `PlantAssembler` tout en gardant `1` seul projectile par tir (`1.50 s` cadence) : tir `1` part de `Muzzle_L` (`ShootL`), tir `2` part de `Muzzle_R` (`ShootR`), tir `3` part de `Muzzle_L` (`ShootL`), avec un déhanchement cool de star qui garde ses lunettes 3D braquées sur l'ennemi (`Core` contre-pivote légèrement pour stabiliser le regard).
2. **Timings (`0.48 s`, `15 frames` @ 30 FPS) :**
   - `0.000–0.055 s` : Anticipation côté actif (`L` ou `R`).
   - `0.055–0.145 s` : Claquement avant du blaster actif + recul élastique `Motor6D.C0` (`px -0.09 st` sur `Limbs`).
   - `0.145–0.280 s` : *Overshoot* épaule opposée + rebond déphasé de la touffe `Hat` (`+0.035 s`).
   - `0.280–0.480 s` : Retour exact à `Idle`.
3. **Mouvements par organe (`Motor6D.C0`) — exemple `ShootL` (miroir exact pour `ShootR`) :**
   - `Base` : `py -0.025 st` au recul → `0`.
   - `Stem` : `yaw -9°` (avance épaule gauche) → `+6°` (recul) → `0°`, `roll -5° → +3° → 0°`.
   - `Limbs` : `px -0.04 → +0.06 (tir) → -0.08 (recul)`, `yaw -14° → +10°`, `pitch -12°` (relevé du canon au recul !).
   - `Core` : contre-rotation `yaw +4°` (les lunettes 3D restent face à la cible `+X`) + hochement cool `pitch -5°` au recul.
   - `Head` : **`CFrame.identity` STRICT** (`LOCKED_HEAD_SPECIES.MaisPopcorn = true`).
   - `Hat` : suivi retardé `0.035 s`, saut vertical `py +0.06 st` + bascule `pitch +8°`.
4. **Paramètres Roblox :** `PlantAssembler.MaisPopcorn.isArmedLimbs = true`, `sockets = { "Muzzle_L", "Muzzle_R" }`, `burstCount = 1`, `attachTarget = "Limbs"`. Synchronisation client/serveur par parité `shotIndex = popcornShotCount` (`ShootL` si impair, `ShootR` si pair) et repli hybride propre (`hasArmedHybridLimbs`).
5. **VFX & Audio :** `PlayMuzzleFlash` sur `Muzzle_L` ou `Muzzle_R` (selon parité, **plus jamais sur le visage !**) + `3–4` étincelles `#FFCE34`, **`0` `ShockRing`**, **`0` camera shake** ; son `Shoot_MaisPopcorn` (`Plot60`, pitch `±0.08`).
6. **Citations GW & Transposition :** `gw1/gw1-02` (visée assurée) + `gw2/gw2-20` (lunettes dégagées) + `bfn/bfn-34` (dégaine star). Transposition : alternance akimbo propre à `1` projectile/salve.
7. **Storyboard & Mapping :** `SB-05-MP-ATTACK` → `PlantAnimProfilesV2.MaisPopcorn.ShootL` & `ShootR`.
8. **Verdicts :** Critique `19/20`, Juge Beauté **VETO levé**, Technique `0` régression DPS, `0` glissement lunettes, Coordinateur **RETENUE**.

#### Candidate C (Refonte Post-Veto — État 6 `capacité spéciale`) — *4e Tir « Blockbuster Pop-Stun » (Double Croisement Akimbo, `0.62 s`)* — **[RETENUE]**
1. **Intention :** Le **4e tir** (`popcornShotCount % 4 == 0`, `isPopcornStun = true`) est le clou du spectacle ! Maïs croise brièvement ses deux blasters vers l'intérieur puis les projette simultanément vers `+X` pour tirer le grain super-explosif étourdissant (`splashRadius = 4.5 st`, `stunDuration = 1.5 s`), faisant sauter son `Hat` popcorn très haut avant qu'il ne retombe sur les lunettes intactes.
2. **Timings (`0.62 s`, `19 frames` @ 30 FPS) :**
   - `0.000–0.075 s` : Anticipation double-blaster (les deux bras rentrent vers la poitrine, `Base`/`Stem` se tassent `-0.07 st`).
   - `0.075–0.190 s` : Projection double symétrique-dynamique (`Limbs` jaillit en avant `+0.08 px`, `pitch -16°` au tir).
   - `0.190–0.380 s` : Grand recul double (`Core` `-11°` menton fier, `Hat` s'envole `py +0.14 st` avec `0.035 s` de retard).
   - `0.380–0.620 s` : Amorti élastique double-rebond + retour strict à `CFrame.identity`.
3. **Mouvements par organe (`Motor6D.C0`) :**
   - `Base` : `py -0.06 → +0.05 → 0 st`.
   - `Stem` : `pitch -11°` (charge) → `+13°` (projection) → `-8°` (recul) → `0°`.
   - `Limbs` : recul double `-0.12 px`, `pitch -16°` (canons cabrés après le gros coup), `roll ±8°`.
   - `Core` : `pitch +6°` → `-11°` (lunettes 3D inclinées façon « deal with it » au recul !).
   - `Head` : **`CFrame.identity` STRICT**.
   - `Hat` : `py +0.14 st` (effet popcorn qui éclate au sommet du chapeau !), `pitch ±14°`.
4. **Paramètres Roblox :** Clip `Special` (`duration = 0.62`, `fps = 30`, `loop = false`) déclenché lorsque `nextShotPopcornStun == true` (`CombatEngine.firePlantProjectile` envoie `actionKind = "Special"` au lieu de `"Shoot"` — `0` nouveau RemoteEvent !).
5. **VFX & Audio :** `PlayMuzzleFlash` doré sur `Muzzle_R` (ou double flash léger `<= 5` part.) + à l'impact `VFXManager` `PopStun` déjà en place (`ShockRing` or beurre `0.55 → 3.4 st` + `PopcornStunSparks` `5` part., `0` camera shake) ; son `Shoot_MaisPopcorn` + `Bomb_Explode` léger à l'impact.
6. **Citations GW & Transposition :** `bfn/bfn-34-bfn-emote-pose.webp` (attitude showbiz bombée) + `gw2/gw2-20` (lunettes 3D en gros plan). Transposé en tir spécial `1/4` ultra lisible même sur mobile `800×360`.
7. **Storyboard & Mapping :** `SB-05-MP-SPECIAL` → `PlantAnimProfilesV2.MaisPopcorn.Special`.
8. **Verdicts :** Critique `19.5/20`, Juge Beauté **Validée**, Technique `0` nouveau Remote, `LOCKED_HEAD=true` préservé, Coordinateur **RETENUE**.

---

### État 7 — `dégâts` (`Hit` + `TriggerStunAt`)

- **Candidate B (Rejetée) — *Secousse excessive faisant trembler `Core` à `±24°`* :** Rend les lunettes 3D floues et chaotiques sur `800×360` (`11/20`). *Verdict :* **Archivée rejetée**.
- **Candidate A Enrichie (Retenue) — *Choc « Lunettes de travers ! » redressées d'un coup sec (`0.40 s`)* — [RETENUE] :**
  1. **Intention :** Quand il encaisse un coup, Maïs penche brusquement la tête (`Core` + lunettes solidaires `roll +12°`), protège son pot avec ses blasters, puis redresse fièrement le menton (`Core`) comme s'il rajustait ses lunettes 3D.
  2. **Timings (`0.40 s`, `13 frames`) :** `0.00–0.10 s` choc latéral ; `0.10–0.24 s` petit coup de menton redresseur ; `0.24–0.40 s` retour `Idle`.
  3. **Organes :** `Base` (`py -0.04 st`), `Stem` (`pitch -10°`, `roll +8°`), `Limbs` (blasters levés en croix devant le pot `pitch +10°`), `Core` (`roll +12°` → `-4°` → `0°`), `Head` (`CFrame.identity`), `Hat` (touffe popcorn saute `py +0.06 st`, `roll -14°`).
  4. **Paramètres Roblox :** Clip `Hit` (`0.40 s`, `30 FPS`) + additif `stunUntil` Boss.
  5. **VFX & Audio :** `0` `Highlight`, audio d'impact standard.
  6. **Citations GW :** `gw1/gw1-14` (protection de l'accessoire frontal).
  7. **Storyboard :** `SB-05-MP-HIT` → `PlantAnimProfilesV2.MaisPopcorn.Hit`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique `lockHeadToCore = true`, Coordinateur **RETENUE**.

---

### État 8 — `ralentissement` (`IsSlowed`)

- **Candidate A (Rejetée) — *Frisson générique `PlantAnimationController`* :** Pas de contraste avec sa nature chaude (`Feu`) (`10/20`).
- **Candidate B (Retenue) — *« Maïs refroidi » : blasters pendants & tremblement de beurre figé* — [RETENUE] :**
  1. **Intention :** Privé de chaleur, Maïs Popcorn perd son groove : ses deux blasters tombent bas le long du pot, il rentre la tête dans les épaules et grelotte par à-coups (`28 rad/s`).
  2. **Timings (continu tant que `isSlowed == true`) :** Cycle `Idle` ralenti à `0.50×` + frisson continu `28 rad/s`.
  3. **Organes :** `Base` (`py -0.02 st`), `Stem` (`py -0.05 st`, `pitch -6°`, `roll -4°`), `Limbs` (bras tombants `pitch +16°` vers le sol), `Core` (tête rentrée `py -0.04 st`, `roll shiver ±2.5°`), `Head` (`CFrame.identity`), `Hat` (`py -0.03 st`, `roll -5°` + frisson).
  4. **Paramètres Roblox :** `PlantAdditiveStatesV2.ComputeSlowedOffset("MaisPopcorn", now)`.
  5. **VFX & Audio :** Teinte givre existante, `0` particule opaque.
  6. **Citations GW :** `bfn/bfn-48` (repli frileux/défensif).
  7. **Storyboard :** `SB-05-MP-SLOW` → `PlantAdditiveStatesV2`.
  8. **Verdicts :** Critique `17.5/20`, Juge OK, Technique OK, Coordinateur **RETENUE**.

---

### État 9 — `soin/boost` (`Heal` `0.45 s` + `JB` Coup de Jus `4.0 s`)

- **Candidate A (Rejetée) — *Rebond standard sans rythme akimbo* :** Trop sage (`10.5/20`).
- **Candidate B (Retenue) — *« Micro-Ondes Turbo » : pop-pop frénétique & cadence showbiz (`Heal` `0.45 s` / `JB` `4.0 s`)* — [RETENUE] :**
  1. **Intention :** En `Heal`, maïs gonfle joyeusement et fait sauter son `Hat`. En `JB` (`4.0 s`), c'est l'effervescence d'une machine à popcorn en surchauffe : rebonds secs rapides sur `Base`, moulinets alternés des deux blasters, `Hat` qui crépite verticalement.
  2. **Timings :** `Heal` `0.45 s` ; `JB` `4.00 s` (`phase = now * 19 + seedPhase`, fade-out `0.35 s`).
  3. **Organes :** `Base` (`py +0.05 * bounce`), `Stem` (`py +0.08 * bounce`, `yaw ±6°`), `Limbs` (alternance rapide `pitch ±12°`), `Core` (petits hochements groovy `±5°`), `Head` (`CFrame.identity`), `Hat` (`py +0.09 * abs(sin(phase * 1.5))`).
  4. **Paramètres Roblox :** `healUntil = 0.45 s`, `juiceBoostUntil = 4.00 s` + clip `JB` / modulateur `1.40×`.
  5. **VFX & Audio :** `JB` aura client existante + `Orb_Collect`/`Plant_Fertilize`.
  6. **Citations GW :** `gw2/gw2-21` (surcharge énergétique rythmée) + `gw1/gw1-05`.
  7. **Storyboard :** `SB-05-MP-BUFF` → `PlantAdditiveStatesV2.ComputeBuffOffset("MaisPopcorn", ...)`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique `0 ScaleTo`, Coordinateur **RETENUE**.

---

### État 10 — `mort` (`PDeath` clone client détaché `0.42 s`)

- **Candidate A (Rejetée) — *Flash vert simple sans animation de clone* :** Aucun gag visuel (`6/20`).
- **Candidate B (Retenue) — *« Fin de Séance » : ultime sursaut pop & chute en spirale avec lunettes solidaires (`0.42 s`)* — [RETENUE] :**
  1. **Intention :** À la destruction serveur (`CombatEngine.removePlantFromPlot`), le clone client détaché joue un dernier pop comique (`+0.18 st`), écarte ses deux blasters comme un héros de film dramatique, puis s'affaisse en spirale dans son pot avant de disparaître en `0.42 s`.
  2. **Timings (`0.42 s`) :** `0.00–0.11 s` ultime pop vers le haut (`+0.18 st`, blasters ouverts) ; `0.11–0.28 s` chute en vrille (`yaw 32°`, `pitch -38°`) ; `0.28–0.42 s` tassement squash + fade-out transparence.
  3. **Organes (sur clone détaché sans `Motor6D` actif) :** `Base` au sol ; `Stem` vrille `yaw +32°` et bascule `-38°` ; `Limbs` bras écartés en croix ; `Core` + `Head` (lunettes 3D toujours solidaires !) partent en arrière `-20°` ; `Hat` saute plus haut puis retombe avec `0.04 s` de retard.
  4. **Paramètres Roblox :** `PDeath` déclenché sur `CombatVFXBatch` `kind == "P"` (`sp == "MaisPopcorn"`), `Trove` + `Debris:AddItem(clone, 0.45)`.
  5. **VFX & Audio :** `VFXManager` `kind == "P"` + `2` micro-éclats dorés `#FFCE34`, `Plant_Death`.
  6. **Citations GW :** `gw1/gw1-09` (bras écartés en X lors du KO) + `bfn/bfn-35`.
  7. **Storyboard :** `SB-05-MP-DEATH` → `PlantAdditiveStatesV2.PlayPlantDeathClone`.
  8. **Verdicts :** Critique `18.5/20`, Juge OK, Technique 100 % compatible `:Destroy()` serveur, Coordinateur **RETENUE**.

---

### État 11 — `victoire/réaction` (`Victory` `1.60 s` via `WaveCleared`)

- **Candidate A (Rejetée) — *Sautillement générique* :** Ne célèbre pas le thème cinéma/akimbo (`10/20`).
- **Candidate B (Retenue) — *Salve « Disco Blockbuster » (Blaster levé vers le ciel + pause star `1.60 s`)* — [RETENUE] :**
  1. **Intention :** À la victoire de vague, Maïs fait deux petits pas chassés groovy puis pointe son blaster droit en diagonale vers le ciel (« *Disco Point* ») tout en posant le blaster gauche sur le flanc et en tournant fièrement ses lunettes 3D en 3/4 !
  2. **Timings (`1.60 s`) :** `0.00–0.48 s` 2 rebonds showbiz G/D ; `0.48–1.25 s` pose diagonale « Disco Point » maintenue avec léger balancement `Hat` ; `1.25–1.60 s` redescente fluide vers `Idle`.
  3. **Organes :** `Base` (`py +0.10 * jump`), `Stem` (`pitch -8°` cambré, `yaw +12°` de 3/4), `Limbs` (blaster droit levé haut `-28°` en diagonale, gauche bas en appui hanche), `Core` (`yaw -8°` regard confiant vers `+X`), `Head` (`CFrame.identity` strict), `Hat` (rebond final `+0.08 st`).
  4. **Paramètres Roblox :** `victoryUntil = 1.60 s` dans `PlantAdditiveStatesV2.ComputeVictoryOffset("MaisPopcorn", ...)`.
  5. **VFX & Audio :** `0` particule bloquante en `800×360` ; son de victoire vague.
  6. **Citations GW & Transposition :** **`bfn/bfn-34-bfn-emote-pose.webp`** (ligne diagonale « Disco Point » : bras levé vers le coin, autre main sur la hanche, buste cambré 3/4) + **`gw2/gw2-31`** (pose de podium unique). **Transposition :** bras remplacés par les deux blasters rétro popcorn et visage remplacé par les lunettes 3D solidaires du `Core`.
  7. **Storyboard :** `SB-05-MP-VICTORY` → `PlantAdditiveStatesV2.ComputeVictoryOffset("MaisPopcorn", rem, now)`.
  8. **Verdicts :** Critique `19/20`, Juge Beauté coup de cœur, Technique OK, Coordinateur **RETENUE**.

---

## 3. Récapitulatif Technique d'Intégration Future (`MaisPopcorn`)
- **`PlantAnimationClips.LOCKED_HEAD_SPECIES.MaisPopcorn = true` :** **IMPÉRATIF CONSERVÉ** (`0` glissement des lunettes 3D).
- **`PlantAssembler.SPECIES_PROFILES.MaisPopcorn` :** corriger `isArmedLimbs = true`, `attachTarget = "Limbs"`, `sockets = { MUZZLE_L, MUZZLE_R }`, `burstCount = 1` (préserve le DPS).
- **`CombatEngine` / `PlantAnimationController` :** alterner `shotIndex` (`1, 2, 3...`) à chaque tir pour déclencher alternativement `Muzzle_L`/`ShootL` et `Muzzle_R`/`ShootR`, et router le **4e tir (`isPopcornStun`)** sur le clip **`Special`** (`0` Remote supplémentaire).
