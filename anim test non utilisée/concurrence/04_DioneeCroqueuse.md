# Concurrence Pilote 4 — `DioneeCroqueuse` (11 États)

> **Statut :** Lot `M1B` — Préparation isolée (aucune modification du code de production).  
> **Identité Pilote :** Prédateur punk bondissant de mêlée (*Chomp / Melee*), énorme mâchoire (`Organ_Core`, `3 160` tris), veste/torse nerveux (`Organ_Stem`, `2 616` tris), large collerette en feuilles pointues (`Organ_Head`, `1 344` tris, largeur `0.984` Blender = `3.51` studs), bras griffus (`Organ_Limbs`, `1 752` tris) et crête punk dorsale (`Organ_Hat`, `680` tris).  
> **Données gameplay & rig vérifiées :** `GameConfig.PLANTS.DioneeCroqueuse` (`fireRate = 4.5 s`, `chewDuration = 4.5 s`, `meleeRange = 11`, `damage = 115`, `armorPiercing = true`, couleur `#EB4480` + `#A5FF37`) ; `PlantAssembler.SPECIES_PROFILES.DioneeCroqueuse` (`style = "melee_bite"`, `sockets = { "Muzzle_Core" }`, `isArmedLimbs = false`, `attachTarget = "Core"`, `animArchetype = "Melee"`) ; `AudioConfig` (`Shoot_DioneeCroqueuse`, `Impact_Crit`, `Plant_Death`).

---

## 0. Contrat Technique Global & Arbitrage Rig `DioneeCroqueuse`

### 0.1 État Actuel vs Cible Retenue (`Motor6D.C0` & `LOCKED_HEAD_SPECIES`)
1. **Hiérarchie canonique (`PlantAssembler.luau:342-349`) :** `Root (Anchored=true)` → `Base` → `Stem` → `Limbs` | `Stem` → `Core` → `Head` → `Hat`. Tous les `Organ_*` ont `Anchored = false, Massless = true` ; pilotage exclusif via `Motor6D.C0 = baseC0[slot] * finalCF`, `Joint.Transform = CFrame.identity`, **zéro `Model:ScaleTo()` à 60 FPS**.
2. **Absence de rig facial séparé (mâchoire monobloc) :** `DioneeCroqueuse_final.blend` ne possède pas d'os séparé `Jaw_Upper`/`Jaw_Lower`. La mâchoire et le crâne forment un bloc unique `Organ_Core` (`Muzzle_Core` à `(0.285, 0.0, 0.815)` Blender). La morsure et les **4,5 s de mastication** doivent donc être vendues par la synergie biomécanique **`Stem` (extension/tassement) + `Core` (claquement vertical pitch + torsion rythmique) + `Head` (collerette vibrante) + `Hat` (crête punk à retard `0.035 s`)**, sans jamais donner l'impression d'un bloc figé pendant `3,8 s`.
3. **Option `LOCKED_HEAD_SPECIES.DioneeCroqueuse` :**
   - *Actuel (`PlantAnimationClips.luau:29`) :* `DioneeCroqueuse = true` (verrouille `Joint_Head = CFrame.identity`).
   - *Contrat retenu pour `M2B`/`M3` :* **Option déverrouillage ciblé `LOCKED_HEAD_SPECIES.DioneeCroqueuse = nil` sur plante pure (ou lorsque `organs.Head == "DioneeCroqueuse"` et `organs.Core == "DioneeCroqueuse"`)** afin que la collerette `Organ_Head` (`3.51` studs) pulse et s'écarte légèrement en pitch/roll (`±7°` max) à l'ouverture de gueule et pendant la mastication. En hybride hétérogène (`organs.Head ~= organs.Core`), `lockHeadToCore` reste `true` pour éviter tout glissement d'accessoires faciaux greffés.
4. **Hybrides & `Limbs` vs `Core` :** `isArmedLimbs = false` conservé ; si un hybride greffe des `Limbs` armés (`CactusTungTung`, `BambouSniper`, etc.), `PlantAnimationController.luau:738-743` applique le canal `Limbs` + `35 %` d'élan sur `Stem` tout en laissant le profil `Core` piloter la posture du corps.
5. **Réseau & Mobile (`800×360`) :** Canal `UnreliableRemoteEvent` (`PlantAnimAction`), portée serveur `<= 95 st`, micro-batch `0.06 s`, `< 2 Ko/s` (20 joueurs), culling client `> 90–95 st`. Aucun effet opaque ni `ShockRing` sur une morsure simple.

---

## 1. Synthèse de Concurrence & Boucle `VETO → Refonte`

| # | État | Canal Roblox | Cand A (Fidèle) | Cand B (Cartoon) | Cand C (Refonte Veto) | Verdict Final |
| :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| 1 | `idle` | `Idle` (loop) | Halètement `1.57 s` actuel | Sauts punks continuels | — | **Cand B calibrée (Retenue)** |
| 2 | `apparition` | `AppearPlayed` | Pop vertical simple | Bond prédateur + claquement à vide | — | **Cand B (Retenue)** |
| 3 | `déplacement` | `N/A` + `Move` | `N/A` ligne + saut `0.32 s` | `N/A` ligne + bond prédateur `0.32 s` | — | **Cand B sur `Move` + `N/A` ligne** |
| 4 | `anticipation` | `Pre-Attack` (`0.068 s`) | Tassement `0.055 s` | Repli extrême `-22°` | — | **Cand B calibrée (`0.068 s`)** |
| 5 | `attaque` | `Shoot` (`4.5 s` cycle) | Claquement `0.63 s` puis statue | Claquement énorme + secousse `3.5 s` | **VETO sur A & B → Cand C** (Fouet `0.55 s` + **mastication punk `3.95 s`** + rot final) | **Cand C (Retenue)** |
| 6 | `capacité spéciale` | `Special` (Perce-armure) | Copie `Shoot` | Vrille complète | **Cand B raffinée** (Morsure haute perce-bouclier + secousse latérale) | **Cand B raffinée (Retenue)** |
| 7 | `dégâts` | `Hit` + `TriggerStunAt` | Recul `0.40 s` | Projection arrière excessive | — | **Cand A enrichie (Retenue)** |
| 8 | `ralentissement` | `IsSlowed` | Frisson générique | Tremblement rapide + dents qui claquent | — | **Cand B (Retenue)** |
| 9 | `soin/boost` | `Heal` + `JB` (`4.0 s`) | Rebond standard | Frénésie prédatrice + posture tendue | — | **Cand B (Retenue)** |
| 10 | `mort` | `PDeath` (clone `0.42 s`) | Chute sèche latérale | Flétrissement torsadé + mâchoire vers le ciel | — | **Cand B (Retenue)** |
| 11 | `victoire/réaction` | `Victory` (`1.60 s`) | Sautillement générique | Grand bâillement triomphant + claquements | — | **Cand B (Retenue)** |

---

## 2. Fiches Détaillées des 11 États (Candidates Retenues & Rejetées)

### État 1 — `idle` (Attente vivante prédatrice)

#### Candidate A — *Halètement mécanique actuel* — **[REJETÉE]**
1. **Intention :** Conserver le clip `DioneeCroqueuse.Idle` actuel (`1.56667 s` à `30 FPS`, `PlantAnimationClips.luau:2540-2589`).
2. **Timings :** Boucle `1.57 s` symétrique (0.00–0.78 s montée, 0.78–1.57 s retour), aucune asymétrie de garde.
3. **Mouvements par organe :** `Base` oscille de `±0.02 st` ; `Stem` `±1.2°` ; `Limbs` `±2.0°` ; `Core` quasi neutre (`±1.5°` yaw/roll) ; `Head` verrouillé (`0°`) ; `Hat` suit à `±1.5°`.
4. **Paramètres Roblox :** Clip `Idle` `48 frames` (`fps=30, loop=true`), `CROSSFADE_SEC = 0.12`.
5. **VFX & Audio :** Aucun.
6. **Citations GW & Transposition :** Principe GW1 (`gw1-03`) incomplètement appliqué (les bras ne sont pas assez asymétriques).
7. **Storyboard :** `SB-04-DC-IDLE-REJ-A` (`Motor6D.C0` symétrique).
8. **Verdicts :** *Critique (9/20)* : trop sage, ne vend pas le prédateur punk. *Juge Beauté* : manque de tension prête à mordre. *Coordinateur* : **Archivée rejetée** au profit de la Candidate B calibrée.

#### Candidate B (Retenue) — *Garde de boxeur punk & halètement asymétrique* — **[RETENUE]**
1. **Intention :** Prédateur nerveux toujours prêt à bondir : épaules/griffes en garde asymétrique, buste en légère courbe avant, crête punk qui frémit en contre-temps.
2. **Timings (`1.40 s` boucle `42 frames` @ 30 FPS) :**
   - `0.00–0.35 s` : Inspiration / compression basse (`squash` léger).
   - `0.35–0.75 s` : Redressement alerte, coup d'œil latéral (`yaw +4°` vers la droite), garde gauche avancée.
   - `0.75–1.10 s` : Relâchement souple avec léger *overshoot* de la crête `Hat`.
   - `1.10–1.40 s` : Retour continu exact vers `t = 0.00 s` (`loop seam < 0.05°`).
3. **Mouvements par organe (`Motor6D.C0`, `Base`→`Hat`) :**
   - `Root` : fixe (`Anchored = true`).
   - `Base` : `py = -0.015 * sin(w)` (ancrage souple), `roll = ±1.4°`.
   - `Stem` : léger appui avant permanent (`pitch +4.5°` vers `+X`) + respiration `pitch ±3.0°`, `yaw ±2.8°`.
   - `Limbs` : garde asymétrique permanente (`pitch +6°` gauche / `-4°` droite simulée par `yaw +5.5°` + `roll ±4.5°`).
   - `Core` : oscillation prédatrice `pitch -3.0°..+4.5°`, `yaw ±4.0°` (scrute la ligne `+X`).
   - `Head` : **option `LOCKED_HEAD_SPECIES = nil` (plante pure)** → micro-ouverture collerette `pitch ∓1.8°` en contre-phase du `Core` (sinon `CFrame.identity` en hybride).
   - `Hat` : suivi retardé (`0.035 s` / `hatSmoothAlpha`), fouet de crête `pitch ±4.5°`, `py +0.015 * abs(sin(2w))`.
4. **Paramètres Roblox :** Clip `Idle` (`duration = 1.40`, `fps = 30`, `loop = true`), `hatFollowThroughLag = 1.00`, `CFrame:Lerp` 60 FPS.
5. **VFX & Audio :** `0` VFX, `0` son (conformité budget mobile).
6. **Citations GW & Transposition :** `gw1/gw1-03-gw-peashooter-idle-pose-screenshot.webp` (garde asymétrique des bras + suivi arrière de la crête) + `gw1/gw1-13` (buste incliné en alerte). **Transposition :** pas de gants de boxe ni de canon ; les deux bras végétaux griffus et la crête punk créent une garde de prédateur de parcelle.
7. **Storyboard & Mapping :** `SB-04-DC-IDLE` (Panneaux 1–4 : compression, alerte droite, alerte gauche, boucle) → `PlantAnimProfilesV2.DioneeCroqueuse.Idle`.
8. **Verdicts :** *Critique (17.5/20)* : Silhouette 5/5, Rythme 4.5/5, Expressivité 4/5, Mobile `800×360` 4/5. *Juge Beauté* : approuvé, zéro statue. *Technique* : `0` allocation/frame, culling `> 90 st`. *Coordinateur* : **RETENUE**.

---

### État 2 — `apparition` (Atterrissage après `GrowDone`)

#### Candidate A — *Rebond vertical standard `0.34 s`* — **[REJETÉE]**
1. **Intention :** Utiliser tel quel le bloc `appearUntil` (`0.34 s`) générique de `PlantAnimationController.luau:495-506`.
2. **Timings :** `0.00–0.17 s` élévation `+0.08 st` ; `0.17–0.34 s` retour amorti.
3. **Mouvements par organe :** `Base`/`Core` `py +0.08`, `Stem` `py -0.06` / `roll ±4.5°`, `Hat` `py +0.10` / `roll ∓8°`. `Limbs` et `Head` immobiles.
4. **Paramètres Roblox :** Additif `appearUntil = 0.34 s`.
5. **VFX & Audio :** `PlantGrown` standard.
6. **Citations GW :** Principe `gw1-06` (ancrage au sol), sans personnalité carnivore.
7. **Storyboard :** `SB-04-DC-APPEAR-REJ-A`.
8. **Verdicts :** *Critique (10/20)* : identique à un Tournesol, aucune agressivité. *Coordinateur* : **Archivée rejetée**.

#### Candidate B (Retenue) — *Jaillissement carnassier + mini-claquement d'installation (`0.42 s`)* — **[RETENUE]**
1. **Intention :** Dès la fin du tween de pousse (`GrowDone == true`), Dionée se tasse, jaillit vers `+X`, claque la mâchoire à vide pour tester ses crocs, puis se pose en garde.
2. **Timings (`0.42 s`) :**
   - `0.00–0.08 s` (*Anticipation squash*) : tassement rapide au sol.
   - `0.08–0.22 s` (*Action*) : redressement brusque + projection `Core` `+14°` (claquement à vide).
   - `0.22–0.32 s` (*Overshoot*) : recul léger `-6°`, crête `Hat` fouette en arrière.
   - `0.32–0.42 s` (*Retour au calme*) : transition lissée vers `Idle`.
3. **Mouvements par organe (`Motor6D.C0`) :**
   - `Base` : `py -0.08 → +0.06 → 0.00 st`.
   - `Stem` : `pitch -10°` (charge) → `+14°` (jaillissement) → `-4°` → `0°`.
   - `Limbs` : écartement vif `roll ±12°` au sommet du saut.
   - `Core` : bascule `-12°` (ouverture gueule vers le haut) → `+16°` (claquement net).
   - `Head` : `pitch +5°` à l'ouverture si déverrouillée, sinon `CFrame.identity`.
   - `Hat` : retard `0.035 s`, amplitude `pitch ±14°`, `py +0.12 st`.
4. **Paramètres Roblox :** Enveloppe `appearUntil = 0.42 s` pilotée par `PlantAnimProfilesV2` (additif sur `Motor6D.C0`, **0 `ScaleTo`**).
5. **VFX & Audio :** `VFXManager` petit anneau terre discret + `2–3` éclats `CartoonImpact` rose/vert (`#EB4480`/`#A5FF37`) ; audio `Plant_Grow` + mini-clic `Shoot_DioneeCroqueuse` volume `0.38`.
6. **Citations GW & Transposition :** `gw1/gw1-07` (jaillissement hors du sol en arc) + `gw2/gw2-18` (ouverture buccale fière). **Transposition :** pas d'enfouissement complet sous la tuile (la tuile reste plate), le jaillissement est exprimé via `Base`/`Stem` en `Motor6D.C0`.
7. **Storyboard & Mapping :** `SB-04-DC-APPEAR` → `PlantAdditiveStatesV2.ComputeAppearOffset("DioneeCroqueuse", u)`.
8. **Verdicts :** *Critique (18/20)*. *Juge Beauté* : pose immédiatement le caractère carnassier dès la plantation. *Technique* : compatible `CombatEngine.animatePlantGrow` (`GrowDone == true`). *Coordinateur* : **RETENUE**.

---

### État 3 — `déplacement` (Contrat `N/A` locomotion continue + saut `Move` inter-vague / pelle)

#### Statut Locomotion Continue — **`N/A` (Plante enracinée sur parcelle)**
Conformément à `SPEC.md §3.1 & §4.1`, les plantes ne se déplacent pas le long des lignes : `Root` est `Anchored = true` sur sa tuile `(Row, Col)`. La locomotion continue est explicitement **`N/A`**.

#### Canal `Move` (Déplacement de case inter-vague / pelle) — Candidate A vs Candidate B

- **Candidate A (Rejetée) — *Saut générique `0.32 s`* :** Enveloppe `moveUntil = 0.32 s` actuelle (`PlantAnimationController.luau:509-522`) : `Base py +0.24`, `Stem roll -0.12`, `Limbs` `0.14/0.16`, sans arc de prédateur. *Verdict :* **Archivée rejetée** (neutre, `11/20`).
- **Candidate B (Retenue) — *Bond de félin végétal + atterrissage griffu (`0.36 s`)* — [RETENUE] :**
  1. **Intention :** Lors d'un repositionnement `MovePlantOnPlot`, Dionée bondit comme un prédateur qu'on déplace et plante ses racines avec hargne à l'arrivée.
  2. **Timings (`0.36 s`) :** `0.00–0.07 s` compression départ (`-0.06 st`) ; `0.07–0.21 s` arc aérien (`+0.30 st`, nez vers le haut `-10°`) ; `0.21–0.29 s` impact atterrissage (`-0.07 st`, `Core` claque `+8°`) ; `0.29–0.36 s` retour exact `CFrame.identity`.
  3. **Organes :** `Base` (`py -0.06 → +0.30 → -0.07 → 0`), `Stem` (`pitch -10° → +12° → 0`), `Limbs` (griffes écartées en vol `roll ±14°`), `Core` (tête haute puis claquement à l'atterrissage), `Head` (`±4°` si déverrouillée), `Hat` (fouet `±16°` retardé `0.035 s`).
  4. **Paramètres Roblox :** `moveUntil = 0.36 s`, `CombatEngine.MovePlantOnPlot` (`MoveSeq` incrémenté, `GrowDone = true`, `PlantMoved` rafraîchit `handle.worldPos`).
  5. **VFX & Audio :** `VFXManager.PlayJumpDust` (coupé en `Léger`) + `Plant_Move` (ou `Weed_Pull` léger).
  6. **Citations GW :** `bfn/bfn-36` (saut aérien expressif) + `gw1-09` (courbe tendue). Transposé sur pivot `Root` fixe pendant `0.36 s`.
  7. **Storyboard :** `SB-04-DC-MOVE` → `PlantAdditiveStatesV2.ComputeMoveOffset("DioneeCroqueuse", u)`.
  8. **Verdicts :** Critique `17/20`, Juge OK, Technique OK (`0` conflit `MoveSeq`), Coordinateur **RETENUE**.

---

### État 4 — `anticipation` (Mise en tension avant morsure)

- **Candidate A (Rejetée) — *Compression `0.055 s` uniforme* :** Trop brève et timide pour une attaque de `115` dégâts / `4,5 s` CD (`py -0.04`, `Stem -6°`). *Verdict :* **Archivée rejetée** (`10.5/20`).
- **Candidate B (Retenue) — *Ressort arrière en courbe C & gueule armée (`0.074 s`)* — [RETENUE] :**
  1. **Intention :** Avant de jaillir sur le zombie, Dionée se replie en arrière comme un ressort tendu à bloc (`C-curve`), tout en maintenant un temps d'anticipation lisible mais non bloquant (`0.074 s` = `0.055 × 1.35`, identique au palier lourd de la Charte Juice).
  2. **Timings (`0.074 s`) :** `0.000–0.050 s` repli rapide vers `-X` et tassement ; `0.050–0.074 s` verrouillage sous tension maximale juste avant le fouet.
  3. **Organes :** `Base` (`py -0.08 st`), `Stem` (`px -0.11 st`, `py -0.12 st`, `pitch -16°` en arrière), `Limbs` (bras ramenés en arrière `pitch -18°`, `yaw ±10°`), `Core` (`px -0.12 st`, `pitch -14°` gueule pointée vers le haut pour « ouvrir » visuellement le volume), `Head` (collerette rabattue `-8°` si déverrouillée), `Hat` (`pitch +12°` en avant par inertie).
  4. **Paramètres Roblox :** `antSec = profile.plantAnticipationSec * 1.35` (`0.074 s` en Mode B), courbe `math.sin(u * math.pi * 0.5)` + maintien pic.
  5. **VFX & Audio :** Léger son d'aspiration/tension (`0` `ShockRing`, `0` shake).
  6. **Citations GW :** `gw1/gw1-07-gw-chomper-bite-attack.jpg` & `gw1-09` (corps tendu en arc C avant claquement). Transposition : `Core` monobloc s'incline vers le haut (`-14°`) pour simuler une gueule grande ouverte sans os facial dédié.
  7. **Storyboard :** `SB-04-DC-ANTICIP` → Phase A de `ComputeActionOffset` / frames `1..4` de `Shoot`.
  8. **Verdicts :** Critique `18/20`, Juge Beauté validé, Technique `0` blocage gameplay (le dégât serveur reste immédiat), Coordinateur **RETENUE**.

---

### État 5 — `attaque` (Morsure mêlée `4,5 s` + mastication — **BOUCLE VETO → REFONTE**)

> **C'est l'état le plus critique de `DioneeCroqueuse`.** En jeu (`GameConfig:585-588` & `PlantAbilities:276`), `fireRate = 4.5 s` et `chewDuration = 4.5 s`.

#### Candidate A — *Claquement court `0.63 s` actuel* — **[REJETÉE]**
1. **Intention :** Jouer le clip `DioneeCroqueuse.Shoot` existant (`0.63333 s`, `19 frames`, `PlantAnimationClips.luau:2590-2611`).
2. **Timings :** `0.00–0.13 s` repli ; `0.13–0.27 s` avancée `+16°` ; `0.27–0.63 s` retour au repos.
3. **Organes :** `Stem` `+0.078 px / -16°`, `Core` `+0.064 px / -16°`, `Limbs` `-20°`, `Head` `0°`, `Hat` `+12°`.
4. **Paramètres Roblox :** `duration = 0.63333`, `loop = false`.
5. **VFX & Audio :** `Shoot_DioneeCroqueuse` + `DioneeChompSparks` (`5` part.).
6. **Citations GW :** Copie affadie d'un coup de tête sans suite.
7. **Storyboard :** `SB-04-DC-ATTACK-REJ-A`.
8. **Verdicts :**
   - *Critique (8.5/20)* : Après `0.63 s`, Dionée retourne en `Idle` calme pendant **`3,87 s`** alors qu'elle est censée être en train de **mâcher un zombie** !
   - *Juge Beauté/Personnalité :* **⛔ VETO #1** — *« Une plante carnivore qui claque une fois en 0,6 s puis sourit tranquillement pendant presque 4 secondes ne raconte pas sa mécanique de morsure/mastication. »*

#### Candidate B — *Morsure géante + secousse continue symétrique `4,2 s`* — **[REJETÉE PAR VETO]**
1. **Intention :** Exagérer l'avancée vers `+X` (`+40°`, `px +0.45 st`) puis secouer `Core` et `Head` en sinusoïde rapide (`6 Hz`) pendant `3,8 s`.
2. **Timings :** `0.00–0.08 s` anticipation ; `0.08–0.32 s` morsure loin en avant ; `0.32–4.20 s` secousse mécanique uniforme.
3. **Organes :** `Stem` `+34°` avant, `Core` oscille `±18°` en roll/yaw à `6 Hz` constant, `Head` (collerette `3.51 st`) bascule à `±20°` en coupant `Organ_Limbs`, `Hat` fouette en continu.
4. **Paramètres Roblox :** Clip `4.20 s`, fréquence fixe `37.7 rad/s`.
5. **VFX & Audio :** Éclats continus qui saturent la case devant elle.
6. **Citations GW :** Exagération brute de `gw1-07` sans rythme de déglutition.
7. **Storyboard :** `SB-04-DC-ATTACK-REJ-B`.
8. **Verdicts :**
   - *Critique (11/20)* : La secousse constante `6 Hz` donne un effet « perceuse/bug » mécanique ; l'amplitude `+34°` sur `Stem` + `±20°` sur `Head` traverse `Organ_Limbs` et déborde visuellement sur la tuile `col + 1` en mobile `800×360`.
   - *Juge Beauté/Personnalité :* **⛔ VETO #2 (Boucle `VETO → Refonte`)** — *« Ni la statue de Cand A ni la machine à laver de Cand B ! Une vraie mastication de 4,5 s a une attaque féroce, un choc de mâchoire qui se referme, puis une courbe de mastication organique asymétrique (gros mâchonnements gras qui ralentissent, déglutition, rot/soupir punk). »*
   - *Technique :* Risque de clipping `Organ_Head` (`3.51 st`) dans `Organ_Limbs` et obstruction de la ligne `800×360`.

#### Candidate C (Refonte Post-Veto) — *Morsure en Fouet + Mastication Rythmique 3 Actes (`4,45 s`)* — **[RETENUE]**
1. **Intention :** Vendre une véritable **morsure + mastication de `4,5 s` sans rig facial séparé**, grâce à une chorégraphie en **3 actes asymétriques** qui respecte la limite de la tuile et les `6` organes :
   - **Acte I (`0.00–0.52 s`) — Fente & Claquement :** Repli arrière rapide (`0.074 s`) → projection sèche vers `+X` (`0.14 s`) → impact de mâchoire verrouillée avec rebond sec (`0.30 s`) pour gober la cible.
   - **Acte II (`0.52–3.75 s`) — Mastication « Chomp-Chew » (6 mâchonnements décroissants) :** Cycles asymétriques (`0.65 s` → `0.55 s` → `0.48 s` → `0.55 s` → `0.62 s`) où `Core` hoche et pivote latéralement (`pitch +8°/-5°`, `roll ±7°` comme si elle mâchait de gauche à droite), `Stem` pompe verticalement (`py -0.04..+0.03 st`) en contre-phase, `Limbs` se serrent sur le ventre (`roll ∓6°`) comme pour retenir la proie, et la collerette `Head` frémit sans jamais toucher `Limbs`.
   - **Acte III (`3.75–4.45 s`) — Déglutition & Satisfecit Punk :** Compression ventrale (`3.75–4.02 s`), grand soulèvement de gorge + léger rejet de tête satisfait (`4.02–4.25 s`, crête `Hat` qui rebondit), retour exact à `CFrame.identity` à `4.45 s` (juste avant la prochaine morsure possible à `4.50 s`).
2. **Timings exacts (total `4.45 s`, soit `134 frames` @ 30 FPS ou `Shoot` `0.52 s` + boucle/phase `Chew` `3.93 s` gérée proprement par `PlantAnimationController`) :**
   - `0.000–0.074 s` : Anticipation (`C-curve` arrière).
   - `0.074–0.190 s` : Action morsure (fouet `+X` + fermeture brutale).
   - `0.190–0.340 s` : Recoil + Overshoot d'impact (vibrations de mâchoire).
   - `0.340–0.520 s` : Recul vers posture de mastication.
   - `0.520–3.750 s` : 6 cycles de mastication organique (amplitude décroissante de `100 %` à `55 %`).
   - `3.750–4.250 s` : Déglutition (tassement `Base`/`Stem` + renvoi `Core` `+10°` + pop `Hat`).
   - `4.250–4.450 s` : Retour au calme strict (`CFrame.identity`, `crossfade 0.12 s`).
3. **Mouvements par organe (`Motor6D.C0`) :**
   - `Base` : `py -0.07 st` (anticip.) → `+0.04` (saut) → `-0.03 * sin(chew)` (pompage sol) → `0`.
   - `Stem` : `pitch -15°` → `+22°` (`px +0.22 st`, sans sortir de la case) → maintien `+6°` penché pendant Acte II avec pompage `±4°` → `-5°` déglutition → `0°`.
   - `Limbs` : tirés arrière `-18°` → claquant en avant `+14°` → ramenés en garde ventrale (`yaw ∓10°`, `roll ±6°`) pendant la mastication.
   - `Core` : `pitch -14°` (ouverture) → `+24°` (claquement sec) → mâchonnements asymétriques (`pitch +10°..-4°`, `yaw ±6°`, `roll ±8°`) → déglutition `pitch -9° → +5°` → `0°`.
   - `Head` *(si `LOCKED_HEAD_SPECIES.DioneeCroqueuse = nil` en pur)* : ouverture collerette `pitch +6°` à l'impact, puis micro-vibration `roll ∓4.5°` en **contre-phase** du `Core` (bornée à `<= 6°` pour **zéro clipping** avec `Organ_Limbs`). Si hybride, `CFrame.identity`.
   - `Hat` : suivi retardé `0.035 s` (`hatSmoothAlpha`), fouette à `-16°` à l'impact, oscille souplement à chaque mâchonnement, et fait un dernier « flip » fier à `t = 4.10 s`.
4. **Paramètres Roblox :**
   - **Architecture propre :** plutôt qu'un monstre clip de `134 frames`, soit un clip `Shoot` de `0.55 s` (`17 frames`) suivi d'un état client `chewUntil = now + 4.45` dans `computeJuiceAdditiveOffset` (0 octet réseau en plus !), soit un clip `Shoot` (`0.55 s`) + `Chew` (`3.90 s` modulaire interrompu instantanément si la plante meurt, est déplacée, ou reçoit un `Hit`/`Stun`). **Recommandation technique :** `Shoot` `0.55 s` + état additif `chewUntil` (`0.55 → 4.45 s`) piloté par `Motor6D.C0` — zéro surcharge mémoire dans `PlantAnimationClips.luau` et interruption propre si `WaveCleared` (`Victory`) ou `Stun` survient !
5. **VFX & Audio :**
   - À `t = 0.08 s` : `AudioManager.PlayPlantShoot("DioneeCroqueuse")` (`Shoot_DioneeCroqueuse`, `Plot60`) + `DioneeChompSparks` (`<= 5` part. `CartoonImpact` rose `#FF82A0` / vert `#8CE84F`, **`0` `ShockRing`**, **`0` camera shake**).
   - Pendant Acte II (`t = 1.2 s, 2.4 s`) : `0` particule bloquante (option `1` micro-bulle salive/acide translucide en `Élevé` uniquement, coupée en `Léger`).
   - À `t = 4.05 s` : micro-éclat vert discret (`<= 2` part. en `Élevé`).
6. **Citations GW & Transposition :** `gw1/gw1-07-gw-chomper-bite-attack.jpg` & `gw1-09` (fente en arc C + mâchoire projetée) + `gw2/gw2-18` (large appui de base + fierté carnivore). **Transposition :** comme notre rig n'a pas d'os facial de mâchoire inférieure, l'angle de `Core` (`-14°` → `+24°`) combiné à l'élan du cou `Stem` et à la contre-vibration de la collerette `Head` crée une illusion de claquement et de mastication 100 % lisible, sans copier le design Chomper.
7. **Storyboard & Mapping :** `SB-04-DC-ATTACK` (6 vignettes : anticipation, claquement, mastication gauche, mastication droite, déglutition, retour au calme + encart comparatif vs `REJ-A`/`REJ-B` + aperçu `800×360`) → `PlantAnimProfilesV2.DioneeCroqueuse.Shoot` + `PlantAdditiveStatesV2.ComputeChewOffset`.
8. **Verdicts :** *Critique (19/20)* : Silhouette 5/5, Rythme 5/5, Lisibilité mobile 4.5/5, Personnalité 4.5/5. *Juge Beauté* : **VETO levé — Validée avec enthousiasme** (raconte enfin la mécanique `4,5 s` avec humour). *Technique* : `0` paquet réseau en plus, interruption propre sur `Stun`/`Victory`/`PDeath`, `0` clipping `Head`/`Limbs`. *Coordinateur* : **RETENUE**.

---

### État 6 — `capacité spéciale` (Morsure Perce-Armure / Impact Boss plafonné)

- **Contexte (`PlantAbilities.luau:276-316`) :** `DioneeCroqueuse` est une plante perce-armure (`armorPiercing = true`, `Impact_Crit` sur bouclier/Boss). L'action spéciale correspond à une morsure déclenchée sur cible blindée (`shieldHp > 0` / `isBossUnit`) ou sous canal `"Special"`.
- **Candidate A (Rejetée) — *Identique à `Shoot` sans distinction* :** Ne différencie pas une morsure simple d'un coup perce-armure. *Verdict :* **Archivée rejetée** (`10/20`).
- **Candidate B Raffinée (Retenue) — *Coup de mâchoire vertical « Broyeur d'Armure » + torsion d'arrachage* — [RETENUE] :**
  1. **Intention :** Contre du métal ou un Boss, Dionée lève la tête très haut puis s'abat verticalement pour briser l'armure, avec une torsion latérale d'arrachage (`roll ±12°`) avant la mastication.
  2. **Timings (`0.65 s` action + enchaînement `chewUntil`) :** `0.00–0.085 s` anticipation haute (`Stem` dressé vers l'arrière) ; `0.085–0.21 s` piqué brutal vers le bas et `+X` ; `0.21–0.44 s` torsion d'arrachage G/D (`±12°`) ; `0.44–0.65 s` transition vers mastication ou retour `Idle`.
  3. **Organes :** `Base` (`py -0.09 st` à l'impact), `Stem` (`pitch -18°` → `+25°` → torsion `yaw ±10°`), `Limbs` (griffes écartées vers le haut puis rabattues sur la proie), `Core` (`pitch -18°` → `+26°` + torsion `roll ±12°`), `Head` (`pitch +8°` si déverrouillée), `Hat` (crête hérissée `pitch -18°`).
  4. **Paramètres Roblox :** Clip `Special` (`20 frames`, `0.65 s`) + `antBase * 1.35` (`0.074 s`), `VFX` autorisé `ShockRing` uniquement si `Crit`/`ShieldBreak` (`allowGroundRingNormalShot = false` respecté).
  5. **VFX & Audio :** `Impact_Crit` + `DioneeChompSparks` (`5` part.) + petit `CoreFlash` `#FF82A0`.
  6. **Citations GW :** `bfn/bfn-37` (projection cou/tête) + `gw1-09` (torsion de tige). Transposé en piqué vertical perce-armure.
  7. **Storyboard :** `SB-04-DC-SPECIAL` → `PlantAnimProfilesV2.DioneeCroqueuse.Special`.
  8. **Verdicts :** Critique `18.5/20`, Juge OK, Technique OK (`0` `Highlight`), Coordinateur **RETENUE**.

---

### État 7 — `dégâts` (`Hit` + `TriggerStunAt` onde Boss)

- **Candidate B (Rejetée) — *Repli arrière `-28°` avec glissement d'organes* :** Déplace `Stem` et `Core` trop loin en arrière (`-0.25 st`), risque de chevaucher la plante en `col - 1`. *Verdict :* **Archivée rejetée** (`11/20`).
- **Candidate A Enrichie (Retenue) — *Sursaut hargneux + secousse de crête (`0.40 s`)* — [RETENUE] :**
  1. **Intention :** Quand un zombie la mord (ou lors d'un `TriggerStunAt` de Boss), Dionée encaisse avec hargne : elle recule sec mais garde la mâchoire braquée vers l'agresseur, la crête punk vibre de colère.
  2. **Timings (`0.40 s`, `13 frames`) :** `0.00–0.10 s` choc arrière ; `0.10–0.22 s` rebond avant de protestation (`+6°`) ; `0.22–0.40 s` retour exact à `Idle`/`Chew`.
  3. **Organes :** `Base` (`py -0.043 st`), `Stem` (`pitch -10°`, `roll -6°` → `+4°`), `Limbs` (`pitch +8°` réflexe de garde), `Core` (`pitch -6°` sec, tête qui garde l'axe `+X`), `Head` (`roll ∓4°` si déverrouillée), `Hat` (fouet ample `roll ±10°`, `py +0.043 st`). Sur `stunUntil` (Boss), ajout de la vibration `44 rad/s` de `PlantAnimationController.luau:567-581`.
  4. **Paramètres Roblox :** Clip `Hit` (`fps = 30`, `duration = 0.40`, `loop = false`) + `stunUntil` additif.
  5. **VFX & Audio :** Flash `0` `Highlight`, `Impact_Hit` zombie/plante standard.
  6. **Citations GW :** `bfn/bfn-37` (réaction de recul lisible sans perdre la posture).
  7. **Storyboard :** `SB-04-DC-HIT` → `PlantAnimProfilesV2.DioneeCroqueuse.Hit`.
  8. **Verdicts :** Critique `17/20`, Juge OK, Technique OK (`0` débordement sur `col - 1`), Coordinateur **RETENUE**.

---

### État 8 — `ralentissement` (`IsSlowed` via ZombieCryo / Boss)

- **Candidate A (Rejetée) — *Frisson générique `0.045 rad`* :** Même posture affaissée que les autres plantes (`PlantAnimationController.luau:525-534`), perd le côté carnivore. *Verdict :* **Archivée rejetée** (`10/20`).
- **Candidate B (Retenue) — *Claquement de dents frigorifié & épaules rentrées (`IsSlowed`)* — [RETENUE] :**
  1. **Intention :** Dionée grelotte de froid : elle rentre ses bras griffus contre sa veste et fait claquer sa mâchoire nerveusement à petite amplitude (`11 Hz`) comme des dents qui claquent.
  2. **Timings (boucle continue tant que `handle.isSlowed == true`) :** Vibration rapide `sin(now * 34 + seedPhase)` sur `Core` et `Hat` + affaissement progressif de `Stem`.
  3. **Organes :** `Base` (`py -0.02 st`), `Stem` (`py -0.06 st`, `pitch -8°` repli défensif), `Limbs` (rentrés vers l'intérieur `yaw ∓10°`, `roll -8°`), `Core` (micro-claquements de dents `pitch ±3.5°` à `34 rad/s` + frisson `roll ±2.5°`), `Head` (`roll ∓3°` si déverrouillée), `Hat` (crête rabattue `-9°` + grelottement).
  4. **Paramètres Roblox :** Additif `isSlowed` dans `PlantAdditiveStatesV2` + multiplication de la vitesse d'échantillonnage `Idle` par `0.55` (ralentit visuellement sa respiration).
  5. **VFX & Audio :** Teinte givre existante `IsSlowed`, `0` particule bloquante.
  6. **Citations GW :** `bfn/bfn-48` (posture recroquevillée défensive). Transposé avec claquement de dents carnivore.
  7. **Storyboard :** `SB-04-DC-SLOW` → `PlantAdditiveStatesV2.ComputeSlowedOffset("DioneeCroqueuse", now)`.
  8. **Verdicts :** Critique `17.5/20`, Juge OK, Technique OK (`0` conflit avec `Chew`), Coordinateur **RETENUE**.

---

### État 9 — `soin/boost` (`Heal` `0.45 s` + `JB` Coup de Jus `4.0 s`)

- **Candidate A (Rejetée) — *Sautillement uniforme `Heal`/`JB`* :** Pas de différence d'attitude entre `Tournesol` et `Dionee`. *Verdict :* **Archivée rejetée** (`11/20`).
- **Candidate B (Retenue) — *Bouffée carnassière (`Heal` `0.45 s`) & Frénésie Turbo-Prédatrice (`JB` `4.0 s`)* — [RETENUE] :**
  1. **Intention :** En `Heal`, Dionée se redresse fièrement et fait vibrer sa collerette comme une plante revigorée. En `JB` (Coup de Jus `4.0 s`), elle passe en mode *hyper-prédateur* : rythme `Idle`/`Chew` accéléré (`×1.45`), rebonds nerveux de boxeur, mâchoire avide pointée vers `+X`.
  2. **Timings :** `Heal` (`0.45 s` : `0.00–0.22 s` gonflement, `0.22–0.45 s` retour) ; `JB` (`4.00 s` : `0.00–0.25 s` rugissement vertical, `0.25–3.65 s` rebond nerveux `18 rad/s`, `3.65–4.00 s` fade-out doux).
  3. **Organes :** `Base` (`py +0.05 * bounce`), `Stem` (`py +0.09`, `pitch +7°` en avant sur `JB`), `Limbs` (griffes écartées prêtes à bondir `roll ±14°`), `Core` (hochements rapides `+8°` / `roll ±5°`), `Head` (collerette épanouie `+6°` si déverrouillée), `Hat` (crête dressée `+0.08 st`, oscillation `±10°`).
  4. **Paramètres Roblox :** `healUntil = 0.45 s` ; `juiceBoostUntil = 4.00 s` + clip `JB` (ou modulateur `speedMult = 1.45`).
  5. **VFX & Audio :** `VFXManager` `JB` existant (contour énergie + étincelles légères `<= 5`) + `Plant_Fertilize` / `Orb_Collect`.
  6. **Citations GW :** `gw1/gw1-05` (impulsion verticale d'énergie) + `bfn/bfn-45` (posture gonflée fière).
  7. **Storyboard :** `SB-04-DC-BUFF` → `PlantAdditiveStatesV2.ComputeBuffOffset("DioneeCroqueuse", ...)`.
  8. **Verdicts :** Critique `18/20`, Juge OK, Technique OK (`0 ScaleTo`), Coordinateur **RETENUE**.

---

### État 10 — `mort` (`PDeath` clone visuel client détaché `0.42 s`)

> **Contrat critique `SPEC.md §3.1` :** Le serveur appelle `plant.model:Destroy()` immédiatement dans `removePlantFromPlot` (`CombatEngine.luau:1166`). Le rig réel disparaît aussitôt ; `PDeath` est donc exécuté sur un **clone visuel client détaché** (`Motor6D` désactivés/supprimés, sub-parts tweenées ou pilotées `0.42 s`, nettoyé par `Trove`/`Debris`) déclenché sur `CombatVFXBatch` `kind == "P"` (`sp == "DioneeCroqueuse"`).

- **Candidate A (Rejetée) — *Disparition avec flash vert `kind == "P"` actuel* :** Aucun mouvement de chute, le modèle disparaît d'un coup. *Verdict :* **Archivée rejetée** (`6/20` — vide narratif).
- **Candidate B (Retenue) — *Chute dramatique gueule en l'air + flétrissement torsadé (`0.42 s`)* — [RETENUE] :**
  1. **Intention :** Avant de se volatiliser, Dionée s'effondre comme un prédateur KO : sa mâchoire bascule vers le ciel dans un dernier claquement mou, sa tige se tord en vrille et tout s'écrase au sol en rétrécissant sur les dernières `0.16 s`.
  2. **Timings (`0.42 s` strict) :**
     - `0.00–0.10 s` : Sursaut de choc vers le haut (`+0.15 st`) et bascule arrière de `Core` (`-28°`, gueule au ciel).
     - `0.10–0.28 s` : Effondrement torsadé vers le sol (`Stem` `-45°`, `Limbs` écartés en X, `Hat` détaché en retard).
     - `0.28–0.42 s` : Tassement final + fondu transparence (`0 → 1`) + rétraction (`ScaleTo` autorisé **uniquement** sur ce clone client détaché sans `Motor6D` actif !).
  3. **Mouvements par organe (sur clone client détaché, `Anchored = true` ou `CFrame` relatif) :** `Base` reste au sol et s'affaisse ; `Stem` bascule `-45°` + vrille `yaw 24°` ; `Limbs` s'ouvrent `±26°` en chute KO ; `Core` part `-28°` en arrière puis retombe à plat (`+35°`) ; `Head` suit ; `Hat` rebondit au sol avec `0.04 s` de retard.
  4. **Paramètres Roblox :** `PDeath` sur `VFXManager` (`kind == "P"`), clone via cache/snapshot avant destruction ou `AssetRegistry` fallback, `TweenInfo.new(0.42)`, `Trove` + `Debris:AddItem(clone, 0.45)`.
  5. **VFX & Audio :** `VFXManager` `kind == "P"` existant (`wiltCore` + `5` feuilles translucides, **`0` fumée opaque**) + `Plant_Death`.
  6. **Citations GW :** `gw1/gw1-09` (tête rejetée vers le ciel en arc KO) + `bfn/bfn-35` (affaissement au sol).
  7. **Storyboard :** `SB-04-DC-DEATH` → `LabSpecialMomentsV2` / `PlantAdditiveStatesV2.PlayPlantDeathClone`.
  8. **Verdicts :** Critique `18.5/20`, Juge OK, Technique **100 % compatible `:Destroy()` serveur** (clone sans `Motor6D` actif), Coordinateur **RETENUE**.

---

### État 11 — `victoire/réaction` (`Victory` `1.60 s` via `VisualFX "WaveCleared"`)

- **Candidate A (Rejetée) — *Sautillement générique `victoryUntil = 1.60 s`* :** Identique aux 5 autres espèces (`PlantAnimationController.luau:550-564`). *Verdict :* **Archivée rejetée** (`10/20`).
- **Candidate B (Retenue) — *Double claquement triomphant + pose « Rock Star Punk » (`1.60 s`)* — [RETENUE] :**
  1. **Intention :** À la fin de la vague (`WaveCleared`), Dionée célèbre en prédateur victorieux : deux claquements de mâchoire enthousiastes en l'air suivis d'un grand bâillement/cri de victoire cambré en arrière.
  2. **Timings (`1.60 s`) :**
     - `0.00–0.45 s` : Double bond joyeux avec 2 claquements de mâchoire rapides (`0.18 s` / `0.36 s`).
     - `0.45–1.20 s` : Pose star cambrée (`Stem` `-12°`, `Core` levé `-16°`, `Limbs` bras ouverts en V triomphant, crête `Hat` oscillante).
     - `1.20–1.60 s` : Descente souple et retour exact vers `Idle`.
  3. **Organes :** `Base` (`py +0.14 * jump`), `Stem` (`pitch -12°`, `yaw ±10°`), `Limbs` (bras levés en V `roll ±22°`), `Core` (claquements `+14°` puis maintien fier `-16°`), `Head` (`pitch +6°` collerette déployée si déverrouillée), `Hat` (suivi ample `±14°`, `py +0.12 st`).
  4. **Paramètres Roblox :** `victoryUntil = 1.60 s`, profil dédié `DioneeCroqueuse` dans `PlantAdditiveStatesV2.ComputeVictoryOffset`.
  5. **VFX & Audio :** `0` VFX encombrant (`800×360` reste dégagé pour le récap de vague), petit éclat audio `Victory` existant.
  6. **Citations GW :** `gw2/gw2-18-gw-2-emote-gesture-dance.jpg` (mâchoire grande ouverte fièrement + appui des feuilles) + `gw2/gw2-31` (podium à poses distinctes par personnage).
  7. **Storyboard :** `SB-04-DC-VICTORY` → `PlantAdditiveStatesV2.ComputeVictoryOffset("DioneeCroqueuse", rem, now)`.
  8. **Verdicts :** Critique `18.5/20`, Juge OK, Technique OK (`0` trafic réseau supplémentaire), Coordinateur **RETENUE**.

---

## 3. Récapitulatif Technique d'Intégration Future (`DioneeCroqueuse`)
- `LOCKED_HEAD_SPECIES.DioneeCroqueuse` : passer à `nil` pour plante pure (vérification zéro clipping `Organ_Head` / `Organ_Limbs` bornée à `±6°` roll / `±7°` pitch), garder verrouillé en hybride hétérogène.
- `PlantAssembler.SPECIES_PROFILES.DioneeCroqueuse` : conserver `isArmedLimbs = false`, `sockets = { "Muzzle_Core" }`.
- `PlantAnimationController.luau` : ajouter le canal `chewUntil = now + 4.45` sur `Shoot`/`Special` pour `DioneeCroqueuse` afin d'animer les `4,5 s` complètes de mastication avec `0` octet réseau supplémentaire.
