# Famille F02 — Les 7 Pilotes Obligatoires (*Signatures Identitaires*)

> **Statut :** Dossier isolé de refonte sonore — **Niveau 4 « Abusé contrôlé »** (*Charte Juice Mode B*).  
> **Couverture stricte des 7 Pilotes imposés (`NOTES-REFERENCES.md §9` & `PLAN_15_NOUVELLES_PLANTES.md`) :**  
> 1. `RafflesiaToxique` — Souffle toxique bulleux, pétales charnus, nuage anti-soin continu, impact acide.  
> 2. `PimentTurbo` — Moteur cartoon au ralenti/sprint, drapeaux damier qui claquent, pots d'échappement pop, rafale vitesse.  
> 3. `BambouSniper` — Bois creux, souffle sarbacane sec « THWACK », zoom doux optique cyan, impact sec perforant.  
> 4. `DioneeCroqueuse` — Claquement mâchoire, dents cartoon, gulp, burp punk, feuilles qui claquent.  
> 5. `MaisPopcorn` — Mitraillette pop rapide, pistolets jouets cinéma, lunettes 3D glissando, gros pop beurré 1/4.  
> 6. `LotusCristal` — Cristal pur, eau douce, halo zen, harpe/carillon amplification `+20 %`.  
> 7. `ZombieBasique` — Grognements continus drôles, langue pendante, blazer/tissu, pas lourds comiques, mort pop vinyle.  
> **Prototypes `.wav` associés (11 fichiers Mono 44.1 kHz 16-bit dans `prototypes_audio/`) :**  
> `F02_Pilot_Rafflesia_Toxic_B.wav`, `F02_Pilot_Piment_Turbo_R1_Veto.wav` *(Rejeté VETO)*, `F02_Pilot_Piment_Turbo_R2.wav`, `F02_Pilot_Bambou_Sniper_B.wav`, `F02_Pilot_Dionee_Chomp_B.wav`, `F02_Pilot_Mais_Popcorn_R1_Veto.wav` *(Rejeté VETO)*, `F02_Pilot_Mais_Popcorn_R2.wav`, `F02_Pilot_Lotus_Cristal_B.wav`, `F02_Pilot_ZombieBasique_Groan_A.wav` *(Rejeté A)*, `F02_Pilot_ZombieBasique_Groan_B.wav`, `F02_Pilot_ZombieBasique_DeathPop_B.wav`.

---

## 1. Compétition Multi-Agents (6 Rôles) sur les 7 Pilotes

### Pilote 1 — `RafflesiaToxique` (`Pilot_Rafflesia_Toxic`)
- **Agent A :** Propose un simple jet d'acide court (`Shoot_AcidBubble` réutilisé) avec un léger sifflement.
- **Agent B :** Propose une véritable identité de fleur géante charnue : claquement lourd de 5 gros pétales au départ (`360 → 140 Hz`), souffle épais de spores (`880 Hz`) et 5 bulles visqueuses étagées (`340–590 Hz`) évoquant le nuage anti-soin.
- **Agent Critique :** *Agent A* confond `RafflesiaToxique` (Mythique) avec `ChampiAcide` (base). *Agent B* obtient `9.4/10` en Identité et `9.2/10` en Lisibilité mobile (`97.0 %` dans `300 Hz–4 kHz`).
- **Agent Juge Beauté/Fun :** **PASS Agent B** — le claquement de pétales charnus avant les bulles donne une vraie lourdeur royale mythique.
- **Agent Technique :** `0.44 s`, `-1.7 dBFS`, `maxConcurrent = 2`, `minIntervalSec = 0.140`, courbe `Plot60`.
- **Coordinateur :** Retient **Agent B** (`Pilot_Rafflesia_Toxic`, rétrocompatible `Shoot_RafflesiaToxique`). Référence `SOURCES.md #25` (Stink Cloud) & `#17` (matière organique enregistrée plutôt que synthé générique).

### Pilote 2 — `PimentTurbo` (`Pilot_Piment_Turbo`) — *Avec VETO Round 1 -> Round 2*
- **Agent A :** Propose un simple petit « pew » rapide répété.
- **Agent B (Round 1) :** Propose un moteur aigu strident monté à `2.6–2.8 kHz` (`F02_Pilot_Piment_Turbo_R1_Veto.wav`).
- **Agent Critique :** *Agent A* n'a aucune identité de course/moteur. *Agent B R1* agresse l'oreille dès que 2 `PimentTurbo` accélèrent une ligne : Attaque `7.0`, Anti-fatigue `3.5` !
- **Agent Juge Beauté/Fun :** **VETO STRICT Round 1** sur `F02_Pilot_Piment_Turbo_R1_Veto.wav` (trop strident à `2.8 kHz`, intenable au casque) → **Round 2 (`F02_Pilot_Piment_Turbo_R2.wav`)** : vroom moteur cartoon chaud descendant dans le bas-médium (`195 → 420 Hz` avec harmoniques rondes), **2 claquements nets de drapeau à damier** (`0.05 s` & `0.13 s`) et **double pop rigolo de pot d'échappement** (`0.19 s` & `0.26 s`). **PASS Round 2**.
- **Agent Technique :** `0.38 s`, `-1.6 dBFS`, `88.0 %` d'énergie `300 Hz–4 kHz`, `minIntervalSec = 0.180` (respectant le plafond anti-saturation M2 dans `AudioManager.luau:1170`).
- **Coordinateur :** Retient **Round 2 (`Pilot_Piment_Turbo`)**, rétrocompatible `Shoot_PimentTurbo`. Référence `SOURCES.md #28` (corriger la lisibilité audio d'une arme au lieu de baisser juste le volume) & `#34`.

### Pilote 3 — `BambouSniper` (`Pilot_Bambou_Sniper`)
- **Agent A :** Propose un coup de fusil sec générique.
- **Agent B :** Propose `F02_Pilot_Bambou_Sniper_B.wav` (`0.42 s`) : micro-verrouillage optique cyan (`1480 Hz`, `65 ms`) → souffle sarbacane sec « THWACK » (`740 → 165 Hz` + souffle `2.1 kHz`) → résonance boisée **Karplus-Strong** de tube de bambou creux (`310 Hz`).
- **Agent Critique :** *Agent A* sonne comme un jeu militaire générique. *Agent B* atteint `9.6/10` : le bambou creux Karplus-Strong rend le personnage immédiatement iconique.
- **Agent Juge Beauté/Fun :** **PASS enthousiaste Agent B** — le ping cyan + « THWACK » boisé résume l'arme en `0.42 s`.
- **Agent Technique :** `priority = 3` (sniper perforant anti-bouclier), `minIntervalSec = 0.180`, `maxConcurrent = 2`, `95.0 %` énergie `300 Hz–4 kHz`.
- **Coordinateur :** Retient **Agent B (`Pilot_Bambou_Sniper`)**, rétrocompatible `Shoot_BambouSniper`. Référence `SOURCES.md #14` (Cactus sniper zoom/tir) & `#8` (Cactus signature).

### Pilote 4 — `DioneeCroqueuse` (`Pilot_Dionee_Chomp`)
- **Agent A :** Propose une morsure standard identique à `Zombie_Bite`.
- **Agent B :** Propose `F02_Pilot_Dionee_Chomp_B.wav` (`0.58 s`) : grand claquement de mâchoire + cliquetis de dents cartoon (`0.05 s`) → « gulp » montant (`210 → 560 Hz` à `0.22 s`) → **mini burp punk comique** (`135 → 92 Hz` en formant à `0.36 s`).
- **Agent Critique :** *Agent A* efface la personnalité punk/gourmande. *Agent B* obtient `9.5/10` en Identité Brainrot & Humour.
- **Agent Juge Beauté/Fun :** **PASS Agent B** — le « clac-gulp-burp » cartoon en `0.58 s` est du pur Level 4 PvZ GW2.
- **Agent Technique :** `-1.6 dBFS`, `72.2 %` énergie `300 Hz–4 kHz`, `priority = 3`, `minIntervalSec = 0.140`, `maxConcurrent = 2`.
- **Coordinateur :** Retient **Agent B (`Pilot_Dionee_Chomp`)**, rétrocompatible `Shoot_DioneeCroqueuse`. Référence `SOURCES.md #6` (Chomper bite/gulp) & `#21` (Chomper mémorable).

### Pilote 5 — `MaisPopcorn` (`Pilot_Mais_Popcorn`) — *Avec VETO Round 1 -> Round 2*
- **Agent A :** Propose 1 seul pop sec générique répété.
- **Agent B (Round 1) :** Propose `F02_Pilot_Mais_Popcorn_R1_Veto.wav`, une rafale mécanique régulière à `1600 Hz` qui sonne comme une machine à écrire synthétique.
- **Agent Critique :** Attaque `7.0`, Identité `3.5` — aucune texture maïs/popcorn/cinéma !
- **Agent Juge Beauté/Fun :** **VETO STRICT Round 1** sur `F02_Pilot_Mais_Popcorn_R1_Veto.wav` (trop synthétique et mécanique) → **Round 2 (`F02_Pilot_Mais_Popcorn_R2.wav`, `0.48 s`)** : salve **irrégulière** de 3 pops légers de pistolets jouets cinéma (`720 / 840 / 780 Hz`) + **4e gros pop beurré chaud** (`460 → 130 Hz` à `0.25 s`) accompagné d'un **mini glissando fun de lunettes 3D** (`660 → 1480 Hz`). **PASS Round 2**.
- **Agent Technique :** `-1.7 dBFS`, `86.1 %` énergie `300 Hz–4 kHz`, `minIntervalSec = 0.100`, `maxConcurrent = 3`.
- **Coordinateur :** Retient **Round 2 (`Pilot_Mais_Popcorn`)**, rétrocompatible `Shoot_MaisPopcorn`. Référence `SOURCES.md #17` (texture organique réelle) & `#40` (humour cartoon).

### Pilote 6 — `LotusCristal` (`Pilot_Lotus_Cristal`)
- **Agent A :** Propose un rayon glacé continu type laser générique (`NOTES-REFERENCES.md §2` l'interdit explicitement).
- **Agent B :** Propose `F02_Pilot_Lotus_Cristal_B.wav` (`0.55 s`) : cloche de cristal FM pure (`880 Hz` modulée `2430 Hz`, rapport `1:2.76` cristallin sans dureté) + goutte d'eau douce montante (`540 → 1280 Hz` à `0.09 s`) + halo harmonique zen (`1760 Hz`) signalant l'amplification `+20 %`.
- **Agent Critique & Juge Beauté/Fun :** **VETO immédiat sur Agent A** (laser banal), **PASS unanime sur Agent B** (`9.6/10` beauté sonore, zéro fatigue, contraste magnifique au milieu du chaos).
- **Agent Technique :** `-1.8 dBFS`, `99.9 %` énergie `300 Hz–4 kHz`, douce saturation `tanh(1.25)`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
- **Coordinateur :** Retient **Agent B (`Pilot_Lotus_Cristal`)**, rétrocompatible `Shoot_LotusCristal`. Référence `SOURCES.md #3` (Sunflower aura/support) & `#27` (Rose support élégant sans laser banal).

### Pilote 7 — `ZombieBasique` (`Pilot_ZombieBasique_Groan` & `Pilot_ZombieBasique_DeathPop`)
- **Agent A :** Propose `F02_Pilot_ZombieBasique_Groan_A.wav` (`0.45 s`), un grognement court et monotone qui passe inaperçu en vague.
- **Agent B :** Propose deux signatures complémentaires :
  - `F02_Pilot_ZombieBasique_Groan_B.wav` (`0.72 s`) : pas lourd comique (`220 → 95 Hz`) + froissement tissu blazer (`1.25 kHz`) + grognement formant ondulé « braaa-blbl » modulé à `18 Hz` (langue pendante) + clap mouillé final à `0.52 s`.
  - `F02_Pilot_ZombieBasique_DeathPop_B.wav` (`0.36 s`) : soupir comique descendant (`0–0.18 s`) calé sur le shrink-pop de `0.18 s`, puis **pop vinyle caoutchouc** net (`580 → 145 Hz`) !
- **Agent Critique & Juge Beauté/Fun :** **Rejet d'Agent A** (trop sérieux/fade), **PASS Agent B** (`9.3/10` humour PvZ immédiat — le « blbl » de langue pendante et le pop vinyle de mort rendent même le zombie de base hilarant).
- **Agent Technique :** `Groan_B` (`84.3 %` dans `300 Hz–4 kHz`, `minIntervalSec = 1.400`, `maxConcurrent = 2`) et `DeathPop_B` (`95.5 %`, `minIntervalSec = 0.060`, `maxConcurrent = 3`).
- **Coordinateur :** Retient **Agent B (`Pilot_ZombieBasique_Groan`, `Pilot_ZombieBasique_DeathPop`)**, rétrocompatible `Zombie_Spawn` / `Zombie_Death`. Référence `SOURCES.md #11` (1 455 voix drôles de zombies spawnables) & `#22` (humour vocal GW2 sans mots compréhensibles).

---

## 2. Fiches Complètes à 13 Champs (Les 7 Pilotes)

### Fiche F02.1 — `Pilot_Rafflesia_Toxic` *(Retenu B — `RafflesiaToxique`)*
1. **Intention et personnalité :** Fleur carnivore royale et toxique qui projette un nuage acide lourd bloquant le soin des zombies.
2. **Description précise du son :** Claquement épais de pétales charnus (`360 → 140 Hz`), suivi d'un souffle épais `880 Hz` ponctué de 5 grosses bulles acides montantes (`340–590 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.44 s`, attaque `6 ms`, decay `340 ms`, `pitchMin = 0.93`, `pitchMax = 1.06`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (pétales charnus) + Accent (5 bulles toxiques) + Queue (souffle acide + room `15/29 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.140`.
7. **Synchronisation recommandée :** Sur le repli/claquement avant des 5 pétales (`Head`) et le nuage vert fluo devant `Muzzle_Core`.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Rafflesia_Toxic_B.wav` (`0.44 s`, `-1.7 dBFS`, `97.0 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `9.3`, Queue `9.1`, Identité `9.4`, Mobile `9.2`, Anti-fatigue `8.8`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Passe-haut `140 Hz`, saturation `1.55`, parfait équilibre mobile/casque.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #25` & `#17`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.RafflesiaToxique.shootKey` vers `Pilot_Rafflesia_Toxic` (alias `Shoot_RafflesiaToxique`).

### Fiche F02.2 — `Pilot_Piment_Turbo` *(Retenu R2 — `PimentTurbo`)*
1. **Intention et personnalité :** Petit bolide hyperactif de course : moteur nerveux, drapeaux damier et pots d'échappement pop qui boostent la cadence.
2. **Description précise du son :** Vrombissement moteur rond (`195 → 420 Hz`, harmoniques `2x/3x/4x`), 2 snaps secs de drapeaux à damier (`0.05/0.13 s`) et double pop d'échappement (`0.19/0.26 s`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.38 s`, attaque `12 ms`, decay `240 ms`, `pitchMin = 0.94`, `pitchMax = 1.12`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (moteur cartoon) + Accent (snaps drapeaux `1.55 kHz`) + Queue (double pop `440/560 → 210 Hz`).
5. **Volume relatif et priorité :** `volume = 0.58`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.180`.
7. **Synchronisation recommandée :** `0–50 ms` vibration `Stem`, `50–190 ms` secousse des drapeaux (`Limbs`), `190 ms` bouffée jaune des pots dorsaux.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Piment_Turbo_R2.wav` (`0.38 s`, `-1.6 dBFS`, `88.0 %` `300 Hz–4 kHz`) — VETO R1 archivé : `F02_Pilot_Piment_Turbo_R1_Veto.wav`.
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `8.9`, Queue `9.2`, Identité `9.5`, Mobile `9.0`, Anti-fatigue `8.9` (vs `3.5` en R1).
10. **Verdict juge beauté/fun :** **PASS Round 2** (après VETO strict sur R1 strident `2.8 kHz`).
11. **Verdict technique :** Cooldown minimum `0.18 s` empêchant la saturation si plusieurs `PimentTurbo` s'auto-accélèrent.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #28` (refaire un son illisible/agressif) & `#34`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.PimentTurbo.shootKey` vers `Pilot_Piment_Turbo` (alias `Shoot_PimentTurbo`).

### Fiche F02.3 — `Pilot_Bambou_Sniper` *(Retenu B — `BambouSniper`)*
1. **Intention et personnalité :** Tireur d'élite zen et précis : visée optique cyan puis coup de sarbacane en bambou qui perce les boucliers.
2. **Description précise du son :** Bip optique bref (`1480 Hz`, `65 ms`) → souffle sarbacane sec « THWACK » (`740 → 165 Hz` + air `2.1 kHz`) → résonance bois creux Karplus-Strong (`310 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.42 s`, attaque `3 ms` (aim) + `1 ms` (tir à `65 ms`), decay `180 ms`, `pitchMin = 0.95`, `pitchMax = 1.05`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (résonance bambou Karplus-Strong `310 Hz`) + Accent (ping optique `1480 Hz` + thwack `740 Hz`) + Queue (air `2.1 kHz` + room `12/23 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.180`.
7. **Synchronisation recommandée :** `0–65 ms` lueur cyan sur le viseur du chapeau, `65 ms` recul fort du tube `Muzzle_R` et rayon perforant.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Bambou_Sniper_B.wav` (`0.42 s`, `-1.6 dBFS`, `95.0 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.6`, Corps `9.4`, Queue `9.1`, Identité `9.8`, Mobile `9.4`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS** — son pilote de référence pour les tirs lents de haute précision.
11. **Verdict technique :** Priorité `3` méritée (cadence lente, fort impact tactique anti-bouclier).
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #14` & `#8`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.BambouSniper.shootKey` vers `Pilot_Bambou_Sniper` (alias `Shoot_BambouSniper`).

### Fiche F02.4 — `Pilot_Dionee_Chomp` *(Retenu B — `DioneeCroqueuse`)*
1. **Intention et personnalité :** Plante carnivore punk et gourmande : croque net, avale bruyamment et lâche un mini-rot rebelle en digérant.
2. **Description précise du son :** Claquement de mâchoire sec (`520 → 110 Hz`) + cliquetis de dents cartoon (`2.7 kHz`) à `0.05 s`, suivi d'un « gulp » montant (`210 → 560 Hz` à `0.22 s`) et d'un mini burp formant grave (`135 → 92 Hz` à `0.36 s`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.58 s`, attaque `1 ms` (morsure), decay `160 ms` (burp), `pitchMin = 0.93`, `pitchMax = 1.07`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (jaw + burp) + Accent (dents `2.7 kHz` + gulp) + Queue (room `13/24 ms`).
5. **Volume relatif et priorité :** `volume = 0.68`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.140`.
7. **Synchronisation recommandée :** `0.05 s` fermeture de la mâchoire `Core`, `0.22–0.55 s` deux mouvements de mastication + petite bulle acide.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Dionee_Chomp_B.wav` (`0.58 s`, `-1.6 dBFS`, `72.2 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.4`, Corps `9.2`, Queue `9.5`, Identité `9.7`, Mobile `8.9`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS** — cohérence 100 % avec l'identité punk (veste clous + crête rose).
11. **Verdict technique :** `maxConcurrent = 2` empêche le chevauchement de plusieurs burps simultanés.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #6` & `#21` (Chomper Burrow/Gulp).
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.DioneeCroqueuse.shootKey` vers `Pilot_Dionee_Chomp` (alias `Shoot_DioneeCroqueuse`).

### Fiche F02.5 — `Pilot_Mais_Popcorn` *(Retenu R2 — `MaisPopcorn`)*
1. **Intention et personnalité :** Épi de maïs fan de cinéma à l'humour joyeux et imprévisible (mitraille rapide + gros popcorn 1 coup sur 4).
2. **Description précise du son :** Salve syncopée de 3 petits pops secs (`720/840/780 Hz`) suivie à `0.25 s` d'un gros pop beurré chaud (`460 → 130 Hz`) et d'un glissando ludique de lunettes 3D (`660 → 1480 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.48 s`, attaque `1 ms`, decay `85 ms`, `pitchMin = 0.94`, `pitchMax = 1.08`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (3 pops + 1 gros pop) + Accent (croustillant `2.2 kHz` + glissando 3D) + Queue (`11/22 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.100`.
7. **Synchronisation recommandée :** Alternance `Muzzle_L`/`Muzzle_R` sur les 3 pops, puis double coup + saut du `Hat` touffe popcorn sur le 4e gros pop étourdissant.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Mais_Popcorn_R2.wav` (`0.48 s`, `-1.7 dBFS`, `86.1 %` `300 Hz–4 kHz`) — VETO R1 archivé : `F02_Pilot_Mais_Popcorn_R1_Veto.wav`.
9. **Verdict critique zone par zone :** Attaque `9.1`, Corps `8.9`, Queue `9.0`, Identité `9.5`, Mobile `9.2`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS Round 2** (après **VETO R1** contre la rafale robotique monotone).
11. **Verdict technique :** L'irrégularité rythmique (`0.03 / 0.105 / 0.17 / 0.25 s`) rend l'effet organique même en répétition.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #17` & `#40`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.MaisPopcorn.shootKey` vers `Pilot_Mais_Popcorn` (alias `Shoot_MaisPopcorn`).

### Fiche F02.6 — `Pilot_Lotus_Cristal` *(Retenu B — `LotusCristal`)*
1. **Intention et personnalité :** Fleur Légendaire zen en cristal et eau pure qui gèle la voie et amplifie de `+20 %` les dégâts de toute l'équipe.
2. **Description précise du son :** Cloche de cristal FM cristalline (`880 Hz` / mod `2430 Hz`), doublée d'une goutte d'eau montante (`540 → 1280 Hz` à `0.09 s`) et d'une quinte halo brillante (`1760 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.55 s`, attaque `4 ms`, decay `220 ms`, `pitchMin = 0.95`, `pitchMax = 1.07`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (cloche cristal FM + tierce `1320 Hz`) + Accent (goutte d'eau) + Queue (halo zen `1760 Hz` + room `17/31/47 ms`).
5. **Volume relatif et priorité :** `volume = 0.64`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Sur la jonction des deux prismes `Limbs` puis ouverture des 8 pétales cristal (`Head`) et apparition de la flaque gelée.
8. **Prototype audio `.wav` isolé :** `F02_Pilot_Lotus_Cristal_B.wav` (`0.55 s`, `-1.8 dBFS`, `99.9 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.2`, Corps `9.4`, Queue `9.6`, Identité `9.8`, Mobile `9.6`, Anti-fatigue `9.7`.
10. **Verdict juge beauté/fun :** **PASS** — zéro laser banal, pure grâce sonore.
11. **Verdict technique :** Saturation ultra-douce `1.25` pour garder les harmoniques FM cristallines sans aucune dureté à `3–5 kHz`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #3` (Sunflower aura/support) & `#27` (Rose magie élégante).
13. **Plan d'intégration futur (non appliqué) :** Pointer `PlantProfiles.LotusCristal.shootKey` vers `Pilot_Lotus_Cristal` (alias `Shoot_LotusCristal`).

### Fiche F02.7 — `Pilot_ZombieBasique_Groan` & `Pilot_ZombieBasique_DeathPop` *(Retenus B — `ZombieBasique`)*
1. **Intention et personnalité :** Mascotte comique des zombies : pataud en blazer froissé, langue pendante qui fait « blbl » en grognant, et mort en pop caoutchouc vinyle.
2. **Description précise du son :**
   - `Groan` (`0.72 s`) : pas lourd comique (`220 → 95 Hz`) + froissement blazer (`1.25 kHz`) + grognement formant ondulé modulé langue (`18 Hz`) + clap humide final à `0.52 s`.
   - `DeathPop` (`0.36 s`) : soupir descendant `0.18 s` suivi d'un gros pop vinyle (`580 → 145 Hz`) et étincelle de confettis.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `Groan` (`0.72 s`, `pitchMin = 0.90`, `pitchMax = 1.12`), `DeathPop` (`0.36 s`, `pitchMin = 0.90`, `pitchMax = 1.12`, `volumeJitter = 0.06`).
4. **Couches sonores :** `Groan` = Base (formants `520/1120 Hz` modulés `18 Hz`) + Accent (pas lourd + clap langue) + Queue (froissement blazer) ; `DeathPop` = Base (soupir) + Accent (pop vinyle `580 Hz`).
5. **Volume relatif et priorité :** `Groan` (`volume = 0.54`, `priority = 2`) ; `DeathPop` (`volume = 0.68`, `priority = 3`).
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `Groan` (`maxConcurrent = 2`, `minIntervalSec = 1.400`), `DeathPop` (`maxConcurrent = 3`, `minIntervalSec = 0.060`).
7. **Synchronisation recommandée :** `Groan` sur spawn/marche périodique (`bucket 55 st`), `DeathPop` synchronisé sur le shrink-pop de `0.18 s` (`ZDeath` dans `ZombieAnimationController`).
8. **Prototype audio `.wav` isolé :** `F02_Pilot_ZombieBasique_Groan_B.wav` (`0.72 s`, `-1.7 dBFS`, `84.3 %` `300 Hz–4 kHz`) & `F02_Pilot_ZombieBasique_DeathPop_B.wav` (`0.36 s`, `-1.7 dBFS`, `95.5 %`) — comparaison rejetée : `F02_Pilot_ZombieBasique_Groan_A.wav`.
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `9.2`, Queue `9.1`, Identité `9.6`, Mobile `9.0`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS** — la langue pendante + pop vinyle donnent immédiatement le ton *Vinyl Chaos Pop*.
11. **Verdict technique :** `minIntervalSec = 1.4 s` + spatial bucket `55 st` empêchent 10 zombies de grogner à l'unisson.
12. **Candidate retenue & justification + références GW :** Retenus B — `SOURCES.md #11` & `#22` (voix zombies grognées et drôles).
13. **Plan d'intégration futur (non appliqué) :** Associer à `ZombieBasique` dans `AudioConfig_PropositionRefonte.luau` (`spawnKey = "Pilot_ZombieBasique_Groan"`, `deathKey = "Pilot_ZombieBasique_DeathPop"`).

---

## 3. Archive des Candidats Rejetés (F02)

| Candidat Rejeté | Prototype `.wav` | Paramètres Clés | Raison Exacte du Rejet / Veto |
| :--- | :--- | :--- | :--- |
| `Pilot_Piment_Turbo_R1` | `F02_Pilot_Piment_Turbo_R1_Veto.wav` | `0.32 s`, `-2.0 dBFS`, `2.8 kHz` strident | **VETO strict Juge** : fatigue auditive immédiate au casque et en rafale. Remplacé par `F02_Pilot_Piment_Turbo_R2.wav`. |
| `Pilot_Mais_Popcorn_R1` | `F02_Pilot_Mais_Popcorn_R1_Veto.wav` | `0.36 s`, 4 bips fixes `1.6 kHz` | **VETO strict Juge** : clic monotone sans aucune saveur maïs/popcorn/cinéma. Remplacé par `F02_Pilot_Mais_Popcorn_R2.wav`. |
| `Pilot_ZombieBasique_Groan_A` | `F02_Pilot_ZombieBasique_Groan_A.wav` | `0.45 s`, `-2.0 dBFS`, grognement droit | Trop sage : manque le pas comique, le blazer et l'ondulation langue pendante de `Groan_B`. |
| `Pilot_Lotus_Laser_A` | — | Rayon continu sinusoïdal | Rejeté : viole la règle explicite `NOTES-REFERENCES.md §2` (« jamais un laser générique »). |

---

## Table Récapitulative des Clés Audio (F02)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- | :---: |
| `Pilot_Rafflesia_Toxic` *(alias `Shoot_RafflesiaToxique`)* | `3D` | `tir` | `2` | `0.66` | `0.93` | `1.06` | `0.04` | `0.140` | `2` | `Plot60` | `false` | `F02_Pilot_Rafflesia_Toxic_B.wav` | Retenu |
| `Pilot_Piment_Turbo` *(alias `Shoot_PimentTurbo`)* | `3D` | `tir` | `2` | `0.58` | `0.94` | `1.12` | `0.05` | `0.180` | `3` | `Plot60` | `false` | `F02_Pilot_Piment_Turbo_R2.wav` | Retenu |
| `Pilot_Piment_Turbo_R1_Veto` | `3D` | `tir` | `2` | `0.58` | `0.94` | `1.12` | `0.05` | `0.180` | `3` | `Plot60` | `false` | `F02_Pilot_Piment_Turbo_R1_Veto.wav` | Rejeté |
| `Pilot_Bambou_Sniper` *(alias `Shoot_BambouSniper`)* | `3D` | `tir` | `3` | `0.66` | `0.95` | `1.05` | `0.04` | `0.180` | `2` | `Plot60` | `false` | `F02_Pilot_Bambou_Sniper_B.wav` | Retenu |
| `Pilot_Dionee_Chomp` *(alias `Shoot_DioneeCroqueuse`)* | `3D` | `tir` | `3` | `0.68` | `0.93` | `1.07` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `F02_Pilot_Dionee_Chomp_B.wav` | Retenu |
| `Pilot_Mais_Popcorn` *(alias `Shoot_MaisPopcorn`)* | `3D` | `tir` | `2` | `0.66` | `0.94` | `1.08` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `F02_Pilot_Mais_Popcorn_R2.wav` | Retenu |
| `Pilot_Mais_Popcorn_R1_Veto` | `3D` | `tir` | `2` | `0.60` | `0.96` | `1.04` | `0.04` | `0.100` | `3` | `Plot60` | `false` | `F02_Pilot_Mais_Popcorn_R1_Veto.wav` | Rejeté |
| `Pilot_Lotus_Cristal` *(alias `Shoot_LotusCristal`)* | `3D` | `tir` | `2` | `0.64` | `0.95` | `1.07` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `F02_Pilot_Lotus_Cristal_B.wav` | Retenu |
| `Pilot_ZombieBasique_Groan` *(alias `Zombie_Spawn`)* | `3D` | `apparition` | `2` | `0.54` | `0.90` | `1.12` | `0.06` | `1.400` | `2` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_Groan_B.wav` | Retenu |
| `Pilot_ZombieBasique_Groan_A` | `3D` | `apparition` | `2` | `0.50` | `0.92` | `1.08` | `0.05` | `1.400` | `2` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_Groan_A.wav` | Rejeté |
| `Pilot_ZombieBasique_DeathPop` *(alias `Zombie_Death`)* | `3D` | `mort` | `3` | `0.68` | `0.90` | `1.12` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` | Retenu |
