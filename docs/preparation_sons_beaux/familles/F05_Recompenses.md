# Famille F05 — Récompenses, Orbes Aimantés & Capsules Rares

> **Statut :** Dossier isolé de refonte sonore — **Niveau 4 « Abusé contrôlé »** (*Charte Juice Mode B*).  
> **Couverture des 5 sous-éléments obligatoires (`SPEC.md` §2.1 & `CHARTE_JUICE_VFX_ANIMATIONS.md` §2.7) :**  
> 1. `BrainCash` (`Orb_Collect_V2`)  
> 2. Orbes d'organes `⚙️` (`Organ_Collect_V2`)  
> 3. Capsule rare (`UI_CapsuleRare_V2`) — avec **VETO Round 1 -> Round 2**  
> 4. Pop de chiffres (`Reward_NumberPop` / `VisualFXController.SpawnDamageNumber`)  
> 5. Trajectoire aimantée vers UI (`Orb_Magnet_V2` + combo pitch croissant **`+0.035`** plafonné à **`1.38`** dans `AudioManager.luau:142–143` + pulse HUD unifié **`<= 1.26×`** + filtre strict **`isOwner == true`**).  
> **Prototypes `.wav` associés (5 fichiers Mono 44.1 kHz 16-bit dans `prototypes_audio/`) :**  
> `F05_Orb_Collect_B.wav`, `F05_Organ_Collect_B.wav`, `F05_Orb_Magnet_A.wav`, `F05_CapsuleRare_R1_Veto.wav` *(Rejeté VETO)*, `F05_CapsuleRare_R2.wav`.

---

## 1. Compétition Multi-Agents (6 Rôles)

### Groupe F05-A — `BrainCash` (`Orb_Collect_V2`), Orbe d'Organe `⚙️` (`Organ_Collect_V2`), Pop Chiffres & Aimantation (`Orb_Magnet_V2`)
- **Agent A :** Propose un bip de pièce simple et une courte aspiration douce `Orb_Magnet_A` (`F05_Orb_Magnet_A.wav`, `0.28 s`, `280 → 920 Hz` + air `1.2 kHz`) pour le décollage de l'orbe.
- **Agent B :** Propose deux signatures distinctives de collecte :
  - `Orb_Collect_V2` (`F05_Orb_Collect_B.wav`, `0.28 s`) : pop végétal joyeux (`440 → 760 Hz`) + double carillon chaud `Do6 → Sol6` conçu pour rester doux même à `pitch = 1.38` au bout d'un combo de `11` orbes (`+0.035` par orbe) !
  - `Organ_Collect_V2` (`F05_Organ_Collect_B.wav`, `0.34 s`) : double cliquetis mécanique d'engrenage (`620 / 830 Hz`) suivi d'un carillon cyan cristallin (`1174.66 / 1760 Hz`) pour distinguer à l'oreille un `⚙️ Organe` rare d'une pièce `BrainCash` !
  - `Reward_NumberPop` : micro-pop ultra-léger (`0.11 s`, `priority = 1`) pour les chiffres bonus dorés (`VisualFXController`).
- **Agent Critique :** *Agent A* excelle sur `Orb_Magnet_A` (`9.0/10`, discret et fluide). *Agent B* excelle sur `Orb_Collect_B` (`9.4/10`, testé jusqu'à `pitch 1.38×` sans aucune dureté) et `Organ_Collect_B` (`9.6/10` distinction immédiate cash vs `⚙️`).
- **Agent Juge Beauté/Fun :** **PASS mixte** — *Agent A* sur `Orb_Magnet_V2`, *Agent B* sur `Orb_Collect_V2`, `Organ_Collect_V2` et `Reward_NumberPop`.
- **Agent Technique :** Règle absolue respectée : `Orb_Collect_V2` et `Organ_Collect_V2` ne jouent que côté propriétaire (`isOwner == true`), jamais sur les orbes des voisins, avec `isOrbCombo = true` (`ORB_COMBO_WINDOW_SEC = 0.45`, `ORB_COMBO_STEP = 0.035`, `ORB_COMBO_MAX_PITCH = 1.38`).
- **Coordinateur :** Retient **A (`Orb_Magnet_V2`) + B (`Orb_Collect_V2`, `Organ_Collect_V2`, `Reward_NumberPop`)**. Références `SOURCES.md #12` (Sticker Shop `coins added`), `#18` (satisfaction pièces gagnées) & `#5` (Boss Mode collect).

### Groupe F05-B — Capsule Rare (`UI_CapsuleRare_V2`) — *Avec VETO Round 1 -> Round 2*
- **Agent A :** Propose un accord majeur rapide sans montée.
- **Agent B (Round 1) :** Propose `F05_CapsuleRare_R1_Veto.wav` (`0.45 s`), trois notes simples `784 / 988 / 1175 Hz` qui démarrent immédiatement sans suspense.
- **Agent Critique :** Attaque `6.5`, Queue `5.5`, Identité `5.0` — sonne comme un petit toast banal, pas comme une récompense rare de Boss ou de WeedZone !
- **Agent Juge Beauté/Fun :** **VETO STRICT Round 1** sur `F05_CapsuleRare_R1_Veto.wav` (*« Pas de pause dramatique, aucune excitation de pack opening ! »*, violation directe de `NOTES-REFERENCES.md §3` et `SOURCES.md #21`) → **Round 2 (`F05_CapsuleRare_R2.wav`, `0.88 s`)** :
  1. **Micro-silence dramatique (`0–70 ms`)** pour nettoyer l'attention (+ ducking musique `-6 dB` prévu dans `AudioManager_PropositionHooks.luau`).
  2. **Montée spirale scintillante (`70–340 ms`)** : 5 notes ascendantes rapides (`Do5-Mi5-Sol5-Do6-Mi6`).
  3. **Éclosion festive (`340–880 ms`)** : pop chaud d'ouverture + accord majeur brillant + pluie de clochettes douces.
  **PASS enthousiaste Round 2 !**
- **Agent Technique :** `0.88 s`, `-1.6 dBFS`, `99.2 %` énergie `300 Hz–4 kHz`, `priority = 4`, `bus = "UI"`, `minIntervalSec = 0.250`.
- **Coordinateur :** Retient **Round 2 (`UI_CapsuleRare_V2`)**. Référence `SOURCES.md #21` (GW2 Legendary Character unlock #1 fan sound / montée en rareté) & `#12` (Sticker Shop pack).

---

## 2. Fiches Complètes à 13 Champs (F05)

### Fiche F05.1 — `Orb_Collect_V2` *(Retenu B — `BrainCash` + combo `+0.035`)*
1. **Intention et personnalité :** Satisfaction pétillante et addictive à chaque pièce qui frappe le badge HUD `CashBadge` (`<= 1.26×`).
2. **Description précise du son :** Pop végétal chaud (`440 → 760 Hz`) suivi de deux notes claires `Do6 → Sol6` (sans harmoniques agressives au-dessus de `3.5 kHz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.28 s`, attaque `2 ms`, decay `130 ms`, `pitchMin = 0.98`, `pitchMax = 1.04` (+ pas combo `+0.035` jusqu'à `1.38`), `volumeJitter = 0.04`.
4. **Couches sonores :** Base (pop végétal) + Accent (carillon `Do6→Sol6`) + Queue (`12/22 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"SFX"` (2D propriétaire uniquement, `isOwner == true`), `maxConcurrent = 4`, `minIntervalSec = 0.040`.
7. **Synchronisation recommandée :** Joué à l'arrivée de l'orbe sur le `CashBadge` (`HudLayoutController` pulse `<= 1.26×`) avec `isOrbCombo = true`.
8. **Prototype audio `.wav` isolé :** `F05_Orb_Collect_B.wav` (`0.28 s`, `-1.8 dBFS`, `99.7 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.4`, Corps `9.3`, Queue `9.2`, Identité `9.4`, Mobile `9.6`, Anti-fatigue `9.3`.
10. **Verdict juge beauté/fun :** **PASS** — reste musical et joyeux jusqu'à `1.38×`.
11. **Verdict technique :** `0` clip même en rafale de `8` pièces.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #12` & `#18`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Orb_Collect` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F05.2 — `Organ_Collect_V2` *(Retenu B — Orbes d'Organes `⚙️`)*
1. **Intention et personnalité :** Récompense bio-mécanique précieuse : distincte immédiatement d'une pièce `BrainCash` ordinaire.
2. **Description précise du son :** Double cliquetis mécanique d'engrenage propre (`620 / 830 Hz` + snap `2.1 kHz`) suivi à `85 ms` d'un carillon cyan brillant (`1174.66 / 1760 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.34 s`, attaque `1 ms`, decay `150 ms`, `pitchMin = 0.96`, `pitchMax = 1.06` (+ combo `isOrbCombo = true`), `volumeJitter = 0.04`.
4. **Couches sonores :** Base (double clic engrenage) + Accent (carillon cyan) + Queue (`13/25 ms`).
5. **Volume relatif et priorité :** `volume = 0.74`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"SFX"` (2D `isOwner == true`), `maxConcurrent = 3`, `minIntervalSec = 0.060`.
7. **Synchronisation recommandée :** Arrivée sur `OrganPartsBadge` après arc `2.20 st` + anneau cyan rotatif (`pulse <= 1.26×`).
8. **Prototype audio `.wav` isolé :** `F05_Organ_Collect_B.wav` (`0.34 s`, `-1.7 dBFS`, `99.8 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.5`, Corps `9.4`, Queue `9.5`, Identité `9.7`, Mobile `9.6`, Anti-fatigue `9.2`.
10. **Verdict juge beauté/fun :** **PASS** — on reconnaît le `⚙️` les yeux fermés.
11. **Verdict technique :** Priorité `3`, filtre propriétaire strict.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #5` (items rares / supply) & `#31`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Organ_Collect` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F05.3 — `Orb_Magnet_V2` *(Retenu A — Trajectoire aimantée vers UI)*
1. **Intention et personnalité :** Légère aspiration magnétique spatialisée quand l'orbe décolle du sol vers le joueur propriétaire.
2. **Description précise du son :** Glissando sinusoïdal fluide ascendant (`280 → 920 Hz`) enveloppé d'un whoosh d'air doux (`1.2 kHz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.28 s`, attaque `30 ms`, decay `220 ms`, `pitchMin = 0.95`, `pitchMax = 1.08`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (hum ascendant) + Accent (air `1.2 kHz`) + Queue (`11/20 ms`).
5. **Volume relatif et priorité :** `volume = 0.42`, `priority = 1`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.140`.
7. **Synchronisation recommandée :** Déclenché sur `OrbMagnet` au début de l'arc `2.20 st` vers le HUD du propriétaire.
8. **Prototype audio `.wav` isolé :** `F05_Orb_Magnet_A.wav` (`0.28 s`, `-2.0 dBFS`, `94.1 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.6`, Corps `9.0`, Queue `8.8`, Identité `8.9`, Mobile `9.1`, Anti-fatigue `9.5`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Volume bas (`0.42`) et `priority = 1` pour ne jamais couvrir `Orb_Collect`.
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #5` & `#34`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Orb_Magnet` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F05.4 — `UI_CapsuleRare_V2` *(Retenu R2 — Capsule rare après VETO R1)*
1. **Intention et personnalité :** Moment événementiel de récompense (Boss, Zombie Trésor, 5/5 Fragments WeedZone) avec suspense et éclat mémorable.
2. **Description précise du son :** Micro-silence dramatique (`70 ms`) → arpège ascendant scintillant (`Do5..Mi6`, `70–340 ms`) → pop d'ouverture + accord majeur brillant + pluie de clochettes.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.88 s`, pause `70 ms`, montée `270 ms`, éclosion `540 ms`, `pitchMin = 0.99`, `pitchMax = 1.03`, `volumeJitter = 0.02`.
4. **Couches sonores :** Base (accord majeur chaud) + Accent (montée 5 notes + pop) + Queue (clochettes `2.6 kHz` + room `16/31/49 ms`).
5. **Volume relatif et priorité :** `volume = 0.80`, `priority = 4`.
6. **Distance 3D, rolloff et voix max :** `"UI"` (2D), `maxConcurrent = 2`, `minIntervalSec = 0.250` (+ ducking musique `-6 dB` sur `0.9 s`).
7. **Synchronisation recommandée :** Pause `70 ms` pendant l'élan d'ouverture de la capsule, éclosion à `340 ms` sur la pluie de confettis.
8. **Prototype audio `.wav` isolé :** `F05_CapsuleRare_R2.wav` (`0.88 s`, `-1.6 dBFS`, `99.2 %` `300 Hz–4 kHz`) — VETO R1 archivé : `F05_CapsuleRare_R1_Veto.wav`.
9. **Verdict critique zone par zone :** Attaque `9.6`, Corps `9.5`, Queue `9.6`, Identité `9.7`, Mobile `9.6`, Anti-fatigue `9.4`.
10. **Verdict juge beauté/fun :** **PASS Round 2** (après **VETO R1** contre la fanfare sans suspense).
11. **Verdict technique :** `0` clip, très claire même au milieu des vagues grâce au ducking musique proposé.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #21` (GW2 Legendary Character unlock #1 fan sound) & `#12`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `UI_CapsuleRare` dans `AudioConfig_PropositionRefonte.luau` + hook ducking dans `AudioManager_PropositionHooks.luau`.

### Fiche F05.5 — `Reward_NumberPop` *(Retenu B — Pop de chiffres `VisualFXController`)*
1. **Intention et personnalité :** Micro-tick doux accompagnant le rebond `UIScale (0.45 → 1.25 → 1.0)` d'un chiffre bonus doré important sans spammer sur les dégâts normaux.
2. **Description précise du son :** Micro-bulle marimba courte (`880 → 1180 Hz`, `0.11 s`), déclenchée uniquement sur pop de récompense dorée / jackpot (pas sur les 28 billboards de dégâts par seconde).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.11 s`, attaque `1 ms`, decay `45 ms`, `pitchMin = 0.96`, `pitchMax = 1.12`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (marimba court) + Accent (micro-pop) + Queue sèche.
5. **Volume relatif et priorité :** `volume = 0.36`, `priority = 1`.
6. **Distance 3D, rolloff et voix max :** `"UI"` (2D), `maxConcurrent = 2`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Sur `VisualFXController.SpawnDamageNumber` uniquement quand `kind == "Reward"` ou `isJackpot == true`.
8. **Prototype audio `.wav` isolé :** Dérivé de la première harmonique pop de `F05_Orb_Collect_B.wav` (`0..0.11 s`).
9. **Verdict critique zone par zone :** Attaque `8.8`, Corps `8.6`, Queue `8.5`, Identité `8.8`, Mobile `9.2`, Anti-fatigue `9.7`.
10. **Verdict juge beauté/fun :** **PASS** (strictement filtré hors dégâts normaux pour respecter les `8` voix 2D).
11. **Verdict technique :** `minIntervalSec = 0.120` + `priority = 1` protège le pool 2D.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #5` & `#34`.
13. **Plan d'intégration futur (non appliqué) :** Ajout `Reward_NumberPop` dans `AudioConfig_PropositionRefonte.luau`.

---

## 3. Archive des Candidats Rejetés (F05)

| Candidat Rejeté | Prototype `.wav` | Paramètres Clés | Raison Exacte du Rejet / Veto |
| :--- | :--- | :--- | :--- |
| `UI_CapsuleRare_R1` | `F05_CapsuleRare_R1_Veto.wav` | `0.45 s`, 3 notes directes sans pause | **VETO strict Juge** : zéro tension dramatique ni sentiment de récompense rare. Remplacé par `F05_CapsuleRare_R2.wav`. |
| `NumberPop_AllDamage_A` | — | Son sur chaque billboard dégât | Rejeté immédiatement par Agent Technique : saturerait les `8` voix 2D avec `28` billboards/s. |

---

## Table Récapitulative des Clés Audio (F05)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- | :---: |
| `Orb_Collect_V2` *(alias `Orb_Collect`)* | `SFX` | `recompense` | `3` | `0.66` | `0.98` | `1.04` | `0.04` | `0.040` | `4` | `2D` | `false` | `F05_Orb_Collect_B.wav` | Retenu |
| `Organ_Collect_V2` *(alias `Organ_Collect`)* | `SFX` | `recompense` | `3` | `0.74` | `0.96` | `1.06` | `0.04` | `0.060` | `3` | `2D` | `false` | `F05_Organ_Collect_B.wav` | Retenu |
| `Orb_Magnet_V2` *(alias `Orb_Magnet`)* | `3D` | `capacite_speciale` | `1` | `0.42` | `0.95` | `1.08` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `F05_Orb_Magnet_A.wav` | Retenu |
| `UI_CapsuleRare_V2` *(alias `UI_CapsuleRare`)* | `UI` | `recompense` | `4` | `0.80` | `0.99` | `1.03` | `0.02` | `0.250` | `2` | `2D` | `false` | `F05_CapsuleRare_R2.wav` | Retenu |
| `UI_CapsuleRare_R1_Veto` | `UI` | `recompense` | `4` | `0.72` | `0.99` | `1.01` | `0.02` | `0.250` | `2` | `2D` | `false` | `F05_CapsuleRare_R1_Veto.wav` | Rejeté |
| `Reward_NumberPop` | `UI` | `recompense` | `1` | `0.36` | `0.96` | `1.12` | `0.04` | `0.120` | `2` | `2D` | `false` | `F05_Orb_Collect_B.wav` | Retenu |
