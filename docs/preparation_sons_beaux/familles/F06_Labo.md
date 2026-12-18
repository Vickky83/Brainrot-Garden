# Famille F06 — Labo ADN 3D & Vue Explosée (*Brainrot Garden*)

> **Statut :** Proposition isolée de refonte sonore (aucune modification appliquée au jeu)  
> **Cible sensorielle :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)**  
> **Bus principal :** `UI` (`MAX_2D_UI_VOICES = 8`, priorité `4` non-volable)  
> **Modules concernés (futur) :** `AudioConfig.luau`, `AudioManager.luau` (`PlayLab`), `MachineUI.luau`, `OrganViewportPreview.luau`  
> **Prototypes audio associés (`prototypes_audio/`) :** `F06_Lab_Open_Retenu.wav`, `F06_Lab_Explode_R1_Rejete.wav`, `F06_Lab_Explode_R2_Retenu.wav`, `F06_Lab_SelectOrgan_Retenu.wav`, `F06_Lab_Graft_Sequence_Retenu.wav`, `F06_Lab_HybridBirth_A_Rejete.wav`, `F06_Lab_HybridBirth_R2_Retenu.wav`, `F06_Lab_Error_Soft_Retenu.wav`

---

## 0. Contexte & Problème Actuel à Corriger

Le Labo ADN 3D (`MachineUI.luau` + `OrganViewportPreview.luau`) est le cœur créatif du jeu : la **Vue Explosée** (`🧩 Éclater`), le remplacement d'un des **6 organes** (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) et la **naissance d'hybride** doivent offrir une satisfaction immédiate dès les 90 premières secondes de jeu (`PLAN_06` §1.3).

Actuellement dans `AudioConfig.luau` (lignes 1228–1353) :
- `Lab_Reassemble` et `Lab_GraftSuccess` partagent exactement le même `assetId` (`73779967088414`), différenciés seulement par un léger décalage de pitch (`1.04–1.08`), ce qui gomme la progression entre le réassemblage des 6 organes et la validation de greffe.
- `Lab_Error` pointe sur le même `assetId` que `UI_Error` (`88329698686819`), sans identité bois-labo dédiée.
- Il manque une clé dédiée `Lab_SynergyReveal` pour récompenser l'activation d'une des **8 Synergies d'Organes** (`PyroCryo`, `BioToxique`, etc.) ou d'une rareté supérieure lors de la greffe.
- Règle stricte de la Charte (`CHARTE_JUICE_VFX_ANIMATIONS.md` §2.8) : fermeture prématurée `< 0.4 s` doit couper proprement toute séquence sans son collé (`Trove` + `generation`).

---

## 1. Compétition Multi-Agents — Groupe 6.1 : Vue Éclatée (`Lab_Open`, `Lab_Explode`, `Lab_SelectOrgan`)

### Participants & Déroulé
- **Agent A (*Fidèle Brainrot Garden*) :** Propose un ensemble sobre : un léger « clic-verre » à l'ouverture (`Lab_Open`), un glissement d'air feutré pour `Lab_Explode` et un tap sec pour `Lab_SelectOrgan`.
- **Agent B (*Cartoon / Brainrot Exagéré — Round 1*) :** Propose pour `Lab_Explode` un gros « CLANG-CRACK ! » mécanique industriel très brillant (`3.7–4.3 kHz`) censé évoquer l'ouverture d'un caisson blindé (`F06_Lab_Explode_R1_Rejete.wav`).
- **Agent Critique (zone par zone) :**
  - *Attaque :* Agent A est trop timide sur `Lab_Explode` (on n'entend pas la surprise de la plante qui s'ouvre en 6 pièces). Agent B R1 attaque trop fort et pique les oreilles.
  - *Corps :* Agent B R1 concentre `79.8 %` d'énergie dans `2.5–5 kHz` — fatigant au casque dès le 3e essai de greffe.
  - *Queue :* Agent A manque d'ouverture spatiale pour représenter les 6 organes flottant dans `OrganViewportPreview`.
- **Agent Juge Beauté/Fun :** **VETO STRICT sur Agent B R1 (`F06_Lab_Explode_R1_Rejete.wav`)** ! *Verdict :* « Trop métallique et agressif comme un accident de voiture — on répare une plante rigolote dans une serre bio-tech, pas une chaudière ! **Round 2 obligatoire** : garder l'énergie fun Niveau 4 mais avec un sas pneumatique doux + éventail harmonique stéréo qui donne envie d'appuyer sur `🧩 Éclater` en boucle. »
- **Proposition Round 2 (Hybride A+B retenue) :** `F06_Lab_Explode_R2_Retenu.wav` — micro-frémissement d'anticipation `0.06 s` (synchronisé avec `OrganViewportPreview`), pop pneumatique chaleureux (`140–420 Hz`) + éventail stéréo de 6 harmoniques cristallines douces (`0.024 s` d'écart, `0.1 %` seulement dans `2.5–5 kHz`).
- **Agent Technique :** Vérifie la lisibilité mobile `300 Hz–4 kHz` (`84.5 %` sur `Lab_Open`, `81.1 %` sur `Lab_Explode R2`, `100 %` sur `Lab_SelectOrgan`), zéro clipping, `priority = 4` sur bus `UI`.
- **Coordinateur :** Retient `Lab_Open` (Agent A raffiné), **`Lab_Explode` Round 2** et `Lab_SelectOrgan` (hybride bois-bulle tactile).

---

### Fiche 6.1A — `Lab_Open` (Ouverture du Labo ADN 3D)
1. **Intention et personnalité :** Accueillir le joueur dans son atelier de généticien fou bienveillant : propre, curieux, immédiatement distinct du jeu de combat.
2. **Description précise du son :** Doux souffle de sas vitré suivi d'un double tintement ascendant `C5 → G5` mêlant marimba feutré et verre clair.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.42 s` ; attaque `3 ms` ; decay `0.32 s` ; pitch `0.98–1.03` ; `volumeJitter = 0.02`.
4. **Couches sonores (base, accent, queue, réverbération éventuelle) :** Base marimba `C4` (`0.01 s`), accent souffle filtré `500–2200 Hz`, double carillon verre stéréo `(-0.22 / +0.22)`, réverbération courte serre (`16 %` wet).
5. **Volume relatif et priorité (`1..4`) :** `volume = 0.64`, `priority = 4` (protégé contre tout vol par des voix `<= 3`).
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `attenuationCurve = nil`, `maxConcurrent = 2`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée avec animation / VFX :** Déclenché dès l'ouverture de `MachineUI` (`Tween` cadre `GW2` + apparition du modèle `WorldModel`).
8. **Prototype audio `.wav` isolé :** `F06_Lab_Open_Retenu.wav` (Stereo `44.1 kHz / 16-bit`, `-1.80 dBFS`, `84.5 %` énergie `300 Hz–4 kHz`). Synthèse : bruit filtré `500–2200 Hz` + `marimba_note(C4)` + 2 `glass_chime_note(C5, G5)` + réverb courte.
9. **Verdict critique zone par zone :** Attaque douce `4.5/5`, Corps chaud `4.5/5`, Queue propre `4.5/5`, Identité Labo `4.5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS (Round 1)** — Ouverture engageante et jamais envahissante.
11. **Verdict technique :** `0 %` dans `2.5–5 kHz` agressif, `0` clipping, compatible écouteurs et haut-parleur téléphone `800×360`.
12. **Candidate retenue & justification + références GW :** **Agent A raffiné (`F06_Lab_Open_Retenu.wav`)**. Transposition de `SOURCES.md #12` (*Sticker Shop UI_CardStore enter*) : entrée d'atelier claire qui sépare acoustiquement le menu de création du terrain de combat, sans copier la mélodie ni les timbres PvZ.
13. **Plan d'intégration futur fichier par fichier (non appliqué) :**
    - `src/shared/AudioConfig.luau` : mettre à jour `AudioConfig.Sounds.Lab_Open` (`volume = 0.64`).
    - `src/client/modules/AudioManager.luau` : conserver `PlayLab("Open") -> Play2D("Lab_Open", "UI")`.
    - `src/client/modules/MachineUI.luau` : appeler `AudioManager.PlayLab("Open")` à l'ouverture effective du panneau.

---

### Fiche 6.1B — `Lab_Explode` (Vue Explosée — Round 2 Retenu)
1. **Intention et personnalité :** Révéler les 6 organes détachables avec un effet « waouh ! » jouet/sci-fi propre qui symbolise l'ADN modulaire.
2. **Description précise du son :** Micro-frémissement d'anticipation (`0.06 s`) suivi d'un pop pneumatique rond (`420 → 140 Hz`) et d'un éventail stéréo de 6 notes cristallines légères (`E4–G4–B4–D5–E5–G5`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.56 s` ; anticipation `0.06 s` ; decay `0.36 s` ; pitch `0.97–1.04` ; `volumeJitter = 0.03`.
4. **Couches sonores :** Base frémissement `170–260 Hz` (`0–0.06 s`), accent pop pneumatique + air `400–2400 Hz` (`0.06 s`), queue éventail 6 notes panoramiquées `[-0.65 .. +0.65]`, réverbération `18 %`.
5. **Volume relatif et priorité :** `volume = 0.72`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée avec animation / VFX :** `0.00 s` = micro-frémissement (`OrganViewportPreview` phase anticipation `0.06 s`) → `0.06 s` = écartement élastique `Back.Out` + apparition des 6 pilules `ExplodedLabel_*`.
8. **Prototype audio `.wav` isolé :** `F06_Lab_Explode_R2_Retenu.wav` (Stereo `0.5600 s`, `-1.80 dBFS`, `81.1 %` dans `300 Hz–4 kHz`, `0.1 %` dans `2.5–5 kHz`). *(R1 rejeté : `F06_Lab_Explode_R1_Rejete.wav`)*
9. **Verdict critique zone par zone :** Attaque synchrone `5/5`, Corps pneumatique `5/5`, Queue 6 notes `4.8/5`, Identité Brainrot `5/5`, Mobile `4.8/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **VETO R1 → PASS R2** — Le R2 transforme un bruit d'usine strident en magie tactile de laboratoire végétal.
11. **Verdict technique :** Chute spectaculaire de la dureté `2.5–5 kHz` (`79.8 %` en R1 → `0.1 %` en R2) tout en gardant `81.1 %` d'énergie utile mobile.
12. **Candidate retenue & justification + références GW :** **Round 2 Hybride (`F06_Lab_Explode_R2_Retenu.wav`)**. Transposition de `SOURCES.md #25` (*customization booth*) et `#28` (*refaire un son illisible au lieu de baisser son volume*) : correction complète de l'agressivité en R2 pour magnifier le geste signature.
13. **Plan d'intégration futur (non appliqué) :** `AudioConfig.luau` (`Lab_Explode`, `volume = 0.72`) + `OrganViewportPreview.luau:1276` (`AudioManager.PlayLab("Explode")`, nettoyé par `sequenceTrove` si fermeture `< 0.4 s`).

---

### Fiche 6.1C — `Lab_SelectOrgan` (Sélection d'un Organe / Slot)
1. **Intention et personnalité :** Feedback immédiat, léger et précis quand on clique sur `Base`, `Stem`, `Limbs`, `Core`, `Head` ou `Hat`.
2. **Description précise du son :** Micro-tap marimba aigu feutré doublé d'une mini-bulle vitrée ascendante (`720 → 1180 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.15 s` ; attaque `2 ms` ; decay `0.10 s` ; pitch `1.04–1.14` (variation anti-répétition quand on parcourt les 6 slots) ; `volumeJitter = 0.03`.
4. **Couches sonores :** Base bois sec `E5`, accent micro-goutte panoramiquée `+0.15`, aucune réverbération longue pour garder la réactivité.
5. **Volume relatif et priorité :** `volume = 0.58`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 3`, `minIntervalSec = 0.050`.
7. **Synchronisation recommandée avec animation / VFX :** Immédiate au tap sur une pilule `ExplodedLabel_*` ou un slot d'organe dans `MachineUI`.
8. **Prototype audio `.wav` isolé :** `F06_Lab_SelectOrgan_Retenu.wav` (Stereo `0.1500 s`, `-1.80 dBFS`, `100.0 %` dans `300 Hz–4 kHz`, `2.4 %` dans `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Attaque sèche `5/5`, Corps bulle-bois `4.8/5`, Queue nette `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Très agréable à cliquer rapidement d'un organe à l'autre.
11. **Verdict technique :** `100 %` dans la bande vocale/mobile `300 Hz–4 kHz`, zéro sub superflu, zéro pic `> 3.2 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F06_Lab_SelectOrgan_Retenu.wav`)**. Transposition de `SOURCES.md #5` (*Boss Mode UI tablette*) : micro-confirmation tactile chirurgicale distincte de la navigation menu générale (`UI_Tab`).
13. **Plan d'intégration futur (non appliqué) :** `AudioConfig.luau` (`Lab_SelectOrgan`, `volume = 0.58`) + `AudioManager.luau:1119` (`PlayLab("SelectOrgan")`).

---

## 2. Compétition Multi-Agents — Groupe 6.2 : Chaîne de Greffe (`Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`)

### Participants & Déroulé
- **Agent A :** Propose 4 sons minimalistes séparés avec un simple bip pour la fin.
- **Agent B :** Propose une séquence rythmée en 4 actes calée au millimètre sur les phases de `OrganViewportPreview.playGraftSequence` :
  1. `Lab_OldOrganOut` : aspiration inversée + petit « pop » d'éjection tournoyante (`-0.35` stéréo).
  2. `Lab_NewOrganIn` : arrivée rapide (`260 → 740 Hz`) + verrouillage magnétique boisé + squash 3D (`+0.30 → 0.0`).
  3. `Lab_Reassemble` : cascade de **6 notes** marimba espacées de **`0.042 s`** (identique à la cascade visuelle `0.04 s` de la Charte §2.8).
  4. `Lab_GraftSuccess` : accord majeur 9e chaud (`Cmaj9`) + étincelle courte (distinct de `Lab_Reassemble`, contrairement à l'état actuel !).
- **Agent Critique :** Salue la séparation nette entre `Lab_Reassemble` et `Lab_GraftSuccess`, avec une narration sonore claire : *retirer → injecter → assembler → célébrer*.
- **Agent Juge Beauté/Fun :** **PASS** — La cascade `0.042 s` synchronisée avec les 6 organes qui claquent un par un est ultra satisfaisante (Juice Niveau 4 pur).
- **Agent Technique :** `92.3 %` d'énergie dans `300 Hz–4 kHz`, `0.1 %` dans `2.5–5 kHz`. Note importante : en jeu, ce sont 4 `SoundKey` séparées déclenchées par `OrganViewportPreview` via `sequenceTrove` pour rester annulables si la fenêtre ferme avant `0.4 s`.
- **Coordinateur :** Retient **Agent B** (`F06_Lab_Graft_Sequence_Retenu.wav` regroupe la démonstration complète des 4 étapes en une piste de `1.45 s`).

---

### Fiche 6.2 — Séquence Greffe (`Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`)
1. **Intention et personnalité :** Faire ressentir physiquement la chirurgie cartoon d'organes (on débranche l'ancien, on enclenche le nouveau, les 6 pièces s'emboîtent en cascade, puis la plante valide sa mutation).
2. **Description précise du son :** Quatre gestes complémentaires : (a) glissement descendant `640 → 220 Hz` ; (b) montée magnétique `260 → 740 Hz` + toc solide `G4` ; (c) arpège bois `C4–E4–G4–B4–C5–E5` à `42 ms` d'écart ; (d) accord cristallin `C5–E5–G5–D6`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `OldOrganOut` `0.24 s` (`pitch 0.97–1.03`), `NewOrganIn` `0.28 s` (`0.98–1.04`), `Reassemble` `0.36 s` (`0.98–1.03`), `GraftSuccess` `0.45 s` (`1.00–1.05`, plus besoin de décaler le même asset !).
4. **Couches sonores :** Bois marimba (corps mécanique végétal) + glissements sinusoïdaux propres (mouvement 3D) + verre célesta (récompense finale), réverb `18 %`.
5. **Volume relatif et priorité :** `OldOrganOut = 0.66`, `NewOrganIn = 0.72`, `Reassemble = 0.74`, `GraftSuccess = 0.76` ; tous `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.080` (`Out/In`) et `0.120` (`Reassemble/Success`).
7. **Synchronisation recommandée avec animation / VFX :** `OrganViewportPreview.luau` lignes `1320` (`OldOrganOut`), `1346` (`NewOrganIn`), `1393` (`Reassemble`), `MachineUI.luau` + `VisualFXController.luau:1420` (`GraftSuccess` + `GraftSuccessFlash` `GreenBg`).
8. **Prototype audio `.wav` isolé :** `F06_Lab_Graft_Sequence_Retenu.wav` (`1.4500 s`, Stereo, `-1.80 dBFS`, `92.3 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Lisibilité des 4 temps `5/5`, Cohérence bois-verre `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Résout le doublon actuel `Lab_Reassemble == Lab_GraftSuccess`.
11. **Verdict technique :** Chaque étape a son propre spectre sans masquer la voix précédente (`maxConcurrent = 2` suffit largement).
12. **Candidate retenue & justification + références GW :** **Agent B (`F06_Lab_Graft_Sequence_Retenu.wav`)**. Transposition de `SOURCES.md #4` (*Engineer deploy/reload*) et `#25` (*GW2 customization booth*) : séparation mécanique claire des temps d'assemblage sans jamais sonner froid ou robotique.
13. **Plan d'intégration futur (non appliqué) :** Donner 4 `assetId` distincts dans `AudioConfig.luau` (`Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`) et conserver les appels existants de `OrganViewportPreview.luau` et `VisualFXController.luau`.

---

## 3. Compétition Multi-Agents — Groupe 6.3 : Naissance d'Hybride & Révélation Synergie (`Lab_HybridBirth`, `Lab_SynergyReveal`)

### Participants & Déroulé
- **Agent A (Round 1) :** Propose une cloche unique polie (`F06_Lab_HybridBirth_A_Rejete.wav`, `0.75 s`) lors de la création d'un nouvel hybride.
- **Agent B (Round 2) :** Propose une **spirale ADN ascendante à 7 notes** (`C4 → C6` alternant verre et marimba en panoramique gauche-droite) qui converge à `0.52 s` sur un bloom sub-chaud (`130.8 Hz`) + accord majeur brillant + deux gouttes cristal (`Lab_HybridBirth` + couche `Lab_SynergyReveal` pour les synergies d'organes / raretés).
- **Agent Critique :** Agent A R1 est propre mais **beaucoup trop fade** pour le moment n°1 du jeu (« Fabrique ta plante monstre pièce par pièce »). L'animation visuelle fait une convergence spirale + éclats étoilés 3D + flash or GW2 (`GoldBg`) : une simple cloche casse la promesse émotionnelle.
- **Agent Juge Beauté/Fun :** **VETO sur Agent A R1 (`F06_Lab_HybridBirth_A_Rejete.wav`)** ! *Verdict :* « Trop sage (Niveau 1–2). On vient de créer une plante unique au monde, je veux sentir la spirale ADN monter puis éclore en or ! » **Validation Round 2 (`F06_Lab_HybridBirth_R2_Retenu.wav`)**.
- **Agent Technique :** `Lab_HybridBirth R2` délivre `76.6 %` d'énergie utile mobile (`300 Hz–4 kHz`), un grave propre à `130 Hz` (zéro boue `< 80 Hz`) et `0.1 %` dans `2.5–5 kHz`. En parallèle, prévoir un léger ducking musique `-3 dB` pendant `1.2 s` dans `AudioManager`.
- **Coordinateur :** Retient **Round 2 (`F06_Lab_HybridBirth_R2_Retenu.wav`)** pour `Lab_HybridBirth` et crée la nouvelle clé **`Lab_SynergyReveal`** pour l'apparition des Synergies d'Organes (`PyroCryo`, `BioToxique`, etc.) et raretés Épique/Mythique.

---

### Fiche 6.3 — `Lab_HybridBirth` & `Lab_SynergyReveal`
1. **Intention et personnalité :** Moment de gloire du créateur : fier, magique, drôle et mémorable sans agressivité.
2. **Description précise du son :** Spirale ADN ascendante de 7 notes bois/verre panoramiquées (`0.00–0.48 s`), suivie à `0.50 s` d'une éclosion harmonique (`C5–E5–G5–B5–C6`) portée par une basse ronde (`130.8 Hz`) et deux scintillements aqueux-cristal (révélation synergie).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `Lab_HybridBirth` `1.40 s` (`pitch 0.99–1.02`, `jitter 0.02`) ; `Lab_SynergyReveal` `0.85 s` (`pitch 1.00–1.05`).
4. **Couches sonores :** Base marimba grave + sub `130.8 Hz` (`0.50 s`), accent arpège spirale `0.065 s`/note, queue cristal + gouttes stéréo `±0.35`, réverb `22 %`.
5. **Volume relatif et priorité :** `Lab_HybridBirth = 0.80`, `Lab_SynergyReveal = 0.78`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 1` (`Birth`) / `2` (`SynergyReveal`), `minIntervalSec = 0.250`.
7. **Synchronisation recommandée avec animation / VFX :** `OrganViewportPreview.luau:1557` (`AudioManager.PlayLab("HybridBirth")`) calé sur la spirale de convergence + burst étoilé + `GraftSuccessFlash` `GoldBg`. Si une synergie s'active (`GameConfig.ORGAN_SYNERGY_ORDER`), déclencher `Lab_SynergyReveal` `+0.45 s` après la greffe sur l'apparition du badge doré.
8. **Prototype audio `.wav` isolé :** `F06_Lab_HybridBirth_R2_Retenu.wav` (`1.4000 s`, Stereo, `-1.80 dBFS`, `76.6 %` `300 Hz–4 kHz`). *(Rejeté : `F06_Lab_HybridBirth_A_Rejete.wav`)*
9. **Verdict critique zone par zone :** Spirale `5/5`, Bloom éclosion `5/5`, Lisibilité mobile `4.8/5`, Fun & fierté `5/5`.
10. **Verdict juge beauté/fun :** **VETO A R1 → PASS R2** — Donne envie immédiate de fabriquer un deuxième hybride.
11. **Verdict technique :** Ducking musique `-3 dB` recommandé pendant `1.2 s` pour que la spirale brille même pendant une vague.
12. **Candidate retenue & justification + références GW :** **Agent B R2 (`F06_Lab_HybridBirth_R2_Retenu.wav`)**. Transposition de `SOURCES.md #21` (*GW2 Legendary Character unlock, fan #1 sound*) et `#23` (*pack rarity escalation*) : montée progressive en tension suivie d'une signature cristalline unique plutôt que d'un simple volume plus fort.
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `Lab_HybridBirth` et ajouter `Lab_SynergyReveal` dans `AudioConfig.luau`, ajouter `elseif ev == "SynergyReveal"` dans `AudioManager.PlayLab`, et appeler `AudioManager.DuckMusic(0.55, 1.2)` lors de `HybridBirth`.

---

## 4. Compétition Multi-Agents — Groupe 6.4 : Erreur / Refus Doux (`Lab_Error`)

### Fiche 6.4 — `Lab_Error`
1. **Intention et personnalité :** Indiquer clairement qu'une greffe est impossible (manque de `⚙️` ou de `$`, inventaire plein `12` slots) **sans jamais punir ni agacer** le joueur.
2. **Description précise du son :** Double « toc » feutré en bois chaud (`G4 → E4`, tierce mineure douce) filtré à `<= 2.4 kHz` pour éliminer toute pointe aiguë.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.28 s` ; attaque `3 ms` ; decay `0.18 s` ; pitch `0.96–1.02` ; `volumeJitter = 0.02`.
4. **Couches sonores :** Deux notes marimba mates (`warm = 0.55`, sans cloche brillante), zéro bruit blanc, zéro buzzer carré.
5. **Volume relatif et priorité :** `volume = 0.60`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée avec animation / VFX :** Sur refus de `MachineUI` (secousse horizontale douce `±4 px` du bouton `GREFFER` + tooltip `"Manque 1 ⚙️"`).
8. **Prototype audio `.wav` isolé :** `F06_Lab_Error_Soft_Retenu.wav` (`0.2800 s`, Stereo, `-1.80 dBFS`, `98.8 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Attaque douce `5/5`, Clarté du refus `4.8/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Bienveillant, presque rigolo (« oops, pas assez d'organes ») au lieu d'un buzzer punitif.
11. **Verdict technique :** `98.8 %` dans `300 Hz–4 kHz`, `0.0 %` dans `2.5–5 kHz` — un modèle d'ergonomie casque/mobile.
12. **Candidate retenue & justification + références GW :** **Agent A (`F06_Lab_Error_Soft_Retenu.wav`)**. Transposition de `SOURCES.md #36` (*BFN Challenge Failed / UI feedback*) et `#22` (*éviter les sons irritants*) : signale l'obstacle clairement pour pousser vers l'objectif suivant (`WeedZone` ou `Vague`) sans décourager.
13. **Plan d'intégration futur (non appliqué) :** Donner un `assetId` propre à `Lab_Error` dans `AudioConfig.luau` (séparé de `UI_Error`) ; `AudioManager.PlayLab("Error")` l'utilise déjà directement.

---

## 5. Archive des Rejets (F06)

| Prototype Rejeté | Agent | Raison du rejet / Veto | Paramètres clés |
| :--- | :---: | :--- | :--- |
| `F06_Lab_Explode_R1_Rejete.wav` | Agent B (R1) | **VETO Juge :** `79.8 %` d'énergie agressive dans `2.5–5 kHz`, timbre métallique industriel hors univers serre bio-cartoon. | `0.48 s`, sinusoïdes `3750/4320 Hz` + bruit `2.2–6.2 kHz`, peak `-1.80 dBFS`. |
| `F06_Lab_HybridBirth_A_Rejete.wav` | Agent A (R1) | **VETO Juge :** Cloche unique trop plate (Niveau 1–2), indigne du moment créatif phare de *Brainrot Garden*. | `0.75 s`, `glass_chime_note(72)` seul, peak `-1.80 dBFS`. |

---

## Table Récapitulative des Clés Audio (F06)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut (Retenu/Rejeté) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `Lab_Open` | `UI` | `apparition` | `4` | `0.64` | `0.98` | `1.03` | `0.02` | `0.120` | `2` | `nil` | `false` | `F06_Lab_Open_Retenu.wav` | **Retenu** |
| `Lab_Explode_R1` | `UI` | `capacite_speciale` | `4` | `0.74` | `0.97` | `1.04` | `0.03` | `0.120` | `2` | `nil` | `false` | `F06_Lab_Explode_R1_Rejete.wav` | Rejeté (Veto R1) |
| `Lab_Explode` | `UI` | `capacite_speciale` | `4` | `0.72` | `0.97` | `1.04` | `0.03` | `0.120` | `2` | `nil` | `false` | `F06_Lab_Explode_R2_Retenu.wav` | **Retenu (R2)** |
| `Lab_SelectOrgan` | `UI` | `capacite_speciale` | `4` | `0.58` | `1.04` | `1.14` | `0.03` | `0.050` | `3` | `nil` | `false` | `F06_Lab_SelectOrgan_Retenu.wav` | **Retenu** |
| `Lab_OldOrganOut` | `UI` | `arrachage` | `4` | `0.66` | `0.97` | `1.03` | `0.02` | `0.080` | `2` | `nil` | `false` | `F06_Lab_Graft_Sequence_Retenu.wav` | **Retenu** |
| `Lab_NewOrganIn` | `UI` | `apparition` | `4` | `0.72` | `0.98` | `1.04` | `0.02` | `0.080` | `2` | `nil` | `false` | `F06_Lab_Graft_Sequence_Retenu.wav` | **Retenu** |
| `Lab_Reassemble` | `UI` | `capacite_speciale` | `4` | `0.74` | `0.98` | `1.03` | `0.02` | `0.120` | `2` | `nil` | `false` | `F06_Lab_Graft_Sequence_Retenu.wav` | **Retenu** |
| `Lab_GraftSuccess` | `UI` | `recompense` | `4` | `0.76` | `1.00` | `1.05` | `0.02` | `0.150` | `2` | `nil` | `false` | `F06_Lab_Graft_Sequence_Retenu.wav` | **Retenu** |
| `Lab_HybridBirth_R1` | `UI` | `recompense` | `4` | `0.80` | `0.99` | `1.02` | `0.02` | `0.250` | `1` | `nil` | `false` | `F06_Lab_HybridBirth_A_Rejete.wav` | Rejeté (Veto R1) |
| `Lab_HybridBirth` | `UI` | `recompense` | `4` | `0.80` | `0.99` | `1.02` | `0.02` | `0.250` | `1` | `nil` | `false` | `F06_Lab_HybridBirth_R2_Retenu.wav` | **Retenu (R2)** |
| `Lab_SynergyReveal` | `UI` | `recompense` | `4` | `0.78` | `1.00` | `1.05` | `0.02` | `0.180` | `2` | `nil` | `false` | `F06_Lab_HybridBirth_R2_Retenu.wav` | **Retenu (Nouveau)** |
| `Lab_Error` | `UI` | `degats` | `4` | `0.60` | `0.96` | `1.02` | `0.02` | `0.120` | `2` | `nil` | `false` | `F06_Lab_Error_Soft_Retenu.wav` | **Retenu** |
