# Famille F10 — Frutiger Aero (Biome 39B, Météos Aqua & Skin Labo)

> **Statut :** Proposition isolée de refonte sonore (aucune modification appliquée au jeu)  
> **Cible sensorielle :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)** adaptée à l'esthétique **Frutiger Aero** (eau limpide, bulles glossy, verre brillant, reflets aquatiques, optimisme Y2K doux)  
> **Ancrages existants dans le jeu :** `PLAN_03` Étape `39B` (Biome *Frutiger Aero* serre verre/eau), `PLAN_06` Monétisation #5 & #8 (*Skins Biome & Labo Bulles Frutiger*), `GameConfig.luau` (`PluieFrutigerAero` ligne 1911, `PluieCristal` ligne 2061, `SoleilFrutiger` ligne 2079)  
> **Prototypes audio associés (`prototypes_audio/`) :** `F10_Aero_UI_Pop_Retenu.wav`, `F10_Aero_WaterDrop_Chime_Retenu.wav`, `F10_Aero_Crystal_Harmonic_R1_Rejete.wav`, `F10_Aero_Crystal_Harmonic_R2_Retenu.wav`, `F10_Amb_FrutigerAero_Loop_Retenu.wav`, `F10_Music_FrutigerAero_Loop_Retenu.wav`

---

## 0. Direction Artistique Sonore *Frutiger Aero*

Dans `AudioManager.luau:1591`, `PluieFrutigerAero`, `PluieCristal` et `SoleilFrutiger` pointent actuellement vers une pluie générique (`Amb_Rain`) sans aucune identité aquatique/glossy dédiée.
Cette famille crée un écosystème sonore complet pour le futur **Biome 39B**, le **Skin Labo Bulles Frutiger** et les **Météos Frutiger/Cristal** :
- **Signature fréquentielle :** Pureté cristalline entre **`450 Hz` et `3.2 kHz`**, chirps de gouttes FM ascendants doux, accords célesta-verre sans aucune stridence `> 4 kHz`, nappes de piano électrique Y2K chaleureuses.
- **Principe anti-fatigue strict :** L'écueil classique du son « verre/cristal » est la résonance aiguë au-dessus de `4 kHz`. Chaque son *Frutiger Aero* doit rester soyeux au casque comme sur haut-parleur mobile.

---

## 1. Compétition Multi-Agents — Groupe 10.1 : UI Glossy & Gouttes (`Aero_UI_Pop`, `Aero_WaterDrop_Chime`)

### Fiche 10.1A — `Aero_UI_Pop` (UI Glossy Pop — Skin Frutiger / Boutons Biome)
1. **Intention et personnalité :** Remplacer le bois-marimba standard par une bulle d'eau brillante et tactile lorsque le joueur active le skin *Labo Frutiger Aero* ou interagit avec le sélecteur de Biome `39B`.
2. **Description précise du son :** Chirp liquide ascendant (`480 → 1280 Hz`) sur `0.11 s` doublé d'un micro-éclat de verre `C6` à `12 ms`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.16 s`, attaque `2 ms`, decay `0.10 s`, pitch `0.97–1.07`, `volumeJitter = 0.03`.
4. **Couches sonores :** Base `water_droplet(480→1280 Hz)` centrée, accent `glass_chime_note(C6)` (`+0.15`), réverb aqueuse `14 %`.
5. **Volume relatif et priorité :** `volume = 0.54`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 3`, `minIntervalSec = 0.045`.
7. **Synchronisation recommandée avec animation / VFX :** Option skin UI activable (comme `UIThemeAssets.USE_SKIN_ASSETS`) ou clic dans le sélecteur de Biome `39B` / Skin Labo Frutiger.
8. **Prototype audio `.wav` isolé :** `F10_Aero_UI_Pop_Retenu.wav` (`Stereo`, `0.1600 s`, `-1.80 dBFS`, `99.8 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Effet « bulle glossy » `5/5`, Douceur `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Iconique Frutiger Aero dès le premier clic !
11. **Verdict technique :** `99.8 %` dans `300 Hz–4 kHz`, `0.0 %` dans `2.5–5 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent B modéré (`F10_Aero_UI_Pop_Retenu.wav`)**. Transposition de `SOURCES.md #5` (*UI tablette futuriste/propre*) et `#31` (*signature sonore immédiatement reconnaissable*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Aero_UI_Pop` dans `AudioConfig.luau` et router `AudioManager.PlayUI` quand le skin Labo/UI Frutiger est équipé.

### Fiche 10.1B — `Aero_WaterDrop_Chime` (Goutte d'Eau + Carillon — Greffe Frutiger / Arrosage Aqua)
1. **Intention et personnalité :** Sublimer l'instant de greffe dans le skin Labo Frutiger ou la récolte bonus sous `PluieFrutigerAero`.
2. **Description précise du son :** Double goutte d'eau résonante (`420→1420 Hz` puis `640→1860 Hz`) s'ouvrant sur un arpège verre doux `D5–G5–B5–D6`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.64 s`, attaque `2 ms`, decay `0.42 s`, pitch `0.98–1.05`, `volumeJitter = 0.02`.
4. **Couches sonores :** Deux gouttes FM stéréo (`-0.15` / `+0.25`) + 4 notes verre célesta (`45 ms` d'écart), réverb `22 %`.
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"` ou `"SFX"`), `maxConcurrent = 2`, `minIntervalSec = 0.140`.
7. **Synchronisation recommandée avec animation / VFX :** Remplace `Lab_GraftSuccess` lorsque le skin Labo Frutiger est actif, ou joue sur arrosage / bonus `PluieFrutigerAero`.
8. **Prototype audio `.wav` isolé :** `F10_Aero_WaterDrop_Chime_Retenu.wav` (`Stereo`, `0.6400 s`, `-1.80 dBFS`, `99.9 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Fraîcheur aquatique `5/5`, Harmonie `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Rafraîchissant, propre et gratifiant.
11. **Verdict technique :** `99.9 %` dans `300 Hz–4 kHz`, `0.1 %` dans `2.5–5 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F10_Aero_WaterDrop_Chime_Retenu.wav`)**. Transposition de `SOURCES.md #3` (*Sunflower heal/rainbow timbre distinct*) : associer immédiatement l'eau et l'éclat végétal positif.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Aero_WaterDrop_Chime` dans `AudioConfig.luau` + skin override dans `AudioManager.PlayLab`.

---

## 2. Compétition Multi-Agents — Groupe 10.2 : Verre & Cristal (`Aero_Crystal_Harmonic`)

### Participants & Déroulé
- **Agent A (*Fidèle Brainrot Garden*) :** Propose des bulles douces (`Aero_UI_Pop`), gouttes d'eau (`Aero_WaterDrop_Chime`) et un cristal célesta adouci (`220–3600 Hz`) pour la serre Biome `39B`.
- **Agent B (Round 1) :** Propose un cristal pur très aigu (`4650 Hz + 5180 Hz`, `F10_Aero_Crystal_Harmonic_R1_Rejete.wav`) et un arpège brillant sur les boucles aquatiques.
- **Agent Critique :** **Désastre ergonomique sur Agent B R1 !** `0.0 %` d'énergie dans `300 Hz–4 kHz` (hors bande principale mobile / perçu comme un sifflement acouphène), `67.6 %` dans la zone stridente `2.5–5 kHz` et très douloureux au casque.
- **Agent Juge Beauté/Fun :** **VETO STRICT sur Agent B R1 (`F10_Aero_Crystal_Harmonic_R1_Rejete.wav`)** ! *Verdict :* « On dirait un verre qui crisse ! Le cristal *Frutiger Aero* doit être **soyeux comme du célesta dans de l'eau claire** (`1.0–3.0 kHz`). »
- **Agent Technique :** Audite la suite *Frutiger Aero* : `92.2–100.0 %` d'énergie utile mobile `300 Hz–4 kHz` sur les 5 retenus, `0.0–1.7 %` seulement dans `2.5–5 kHz`, discontinuité de boucle `loop_disc = 0.00000`, `0` clipping.
- **Coordinateur (Arbitrage final F10) :** Retient la refonte **Round 2 (`F10_Aero_Crystal_Harmonic_R2_Retenu.wav`)** (accord célesta-verre `C5–E5–G5–B5–D6` filtré `220–3600 Hz` avec micro-goutte centrale) ainsi que l'ensemble `Aero_UI_Pop`, `Aero_WaterDrop_Chime`, `Amb_FrutigerAero_Loop` et `Music_FrutigerAero_Loop` (`SOURCES.md #3`, `#21`, `#28`, `#29`, `#35`).

---

### Fiche 10.2 — `Aero_Crystal_Harmonic` (Round 2 Retenu)
1. **Intention et personnalité :** Révéler les Capsules Rares *Frutiger Aero* / *Cristal* et les transitions météo `PluieCristal` / `SoleilFrutiger` avec élégance.
2. **Description précise du son :** Arpège cristallin rapide (`48 ms`/note) sur accord `Cmaj9`, adouci par une micro-goutte d'eau centrale et une réverbération lumineuse.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.85 s`, attaque `3 ms`, decay `0.55 s`, pitch `0.98–1.03`, `volumeJitter = 0.02`.
4. **Couches sonores :** 5 harmoniques verre panoramiquées `[-0.44 .. +0.44]`, goutte centrale `560→1320 Hz`, passe-bande `220–3600 Hz`, réverb `24 %`.
5. **Volume relatif et priorité :** `volume = 0.70`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.250`.
7. **Synchronisation recommandée avec animation / VFX :** Déclenché sur alerte `PluieCristal` / `SoleilFrutiger` (`Weather_Alert` variante Aero) ou ouverture de Capsule Frutiger.
8. **Prototype audio `.wav` isolé :** `F10_Aero_Crystal_Harmonic_R2_Retenu.wav` (`Stereo`, `0.8500 s`, `-1.80 dBFS`, **`100.0 %` `300 Hz–4 kHz`**, **`0.0 %` `2.5–5 kHz`**). *(Rejeté R1 : `F10_Aero_Crystal_Harmonic_R1_Rejete.wav`)*
9. **Verdict critique zone par zone :** Douceur cristalline `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **VETO R1 → PASS R2** — L'incarnation parfaite de l'éclat sans douleur.
11. **Verdict technique :** `0.0 %` dans `2.5–5 kHz`, `100 %` dans `300 Hz–4 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A R2 (`F10_Aero_Crystal_Harmonic_R2_Retenu.wav`)**. Transposition de `SOURCES.md #28` (*refonte audio d'un son défectueux*) et `#21` (*signature rare mémorable*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Aero_Crystal_Harmonic` dans `AudioConfig.luau` et l'utiliser dans `AudioManager.PlayWorldEvent` pour `PluieFrutigerAero` / `PluieCristal` / `SoleilFrutiger`.

---

## 3. Compétition Multi-Agents — Groupe 10.3 : Boucles Ambiance & Thème Biome 39B (`Amb_FrutigerAero_Loop`, `Music_FrutigerAero_Loop`)

### Fiche 10.3A — `Amb_FrutigerAero_Loop` (Ambiance Bulles Aquatiques & Fontaine)
1. **Intention et personnalité :** Immerger la parcelle Biome `39B` (serre verre/eau) et la météo `PluieFrutigerAero` dans un ruissellement clair, apaisant et optimiste.
2. **Description précise du son :** Boucle `6.000 s` : flux de fontaine cristalline filtré (`380–2200 Hz`) ponctué de 18 micro-bulles aquatiques douces et 3 reflets verre lointains.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `6.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Ruissellement stéréo doux `sin/cos`, bulles aléatoires stéréo `±0.65`, 3 touches célesta (`G5–B5–D6`), réverb `22 %`.
5. **Volume relatif et priorité :** `volume = 0.24`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `Ambient3D`, `attenuationCurve = "AmbientZone"`, `maxConcurrent = 2`, `minIntervalSec = 0.500`.
7. **Synchronisation recommandée avec animation / VFX :** Routé automatiquement dans `AudioManager.SetZoneAndWeather` dès que `weatherId == "PluieFrutigerAero" | "PluieCristal" | "SoleilFrutiger"` OU que le joueur se trouve sur une parcelle équipée du **Biome 39B Frutiger Aero**.
8. **Prototype audio `.wav` isolé :** `F10_Amb_FrutigerAero_Loop_Retenu.wav` (`Stereo`, `6.0000 s`, `-1.80 dBFS`, `99.6 %` `300 Hz–4 kHz`, `1.7 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Fraîcheur `5/5`, Bouclage `5/5`, Coexistence combat `5/5`, Mobile `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Donne instantanément envie de débloquer le Biome 39B !
11. **Verdict technique :** `99.6 %` dans `300 Hz–4 kHz`, zéro masquage grave/aigu.
12. **Candidate retenue & justification + références GW :** **Agent A (`F10_Amb_FrutigerAero_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #35` (*régions thématiques distinctes à l'oreille*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Amb_FrutigerAero_Loop` dans `AudioConfig.luau` et remplacer `Amb_Rain` pour les 3 météos Frutiger/Cristal dans `AudioManager.SetZoneAndWeather`.

### Fiche 10.3B — `Music_FrutigerAero_Loop` (Thème Musical Biome 39B / Soleil Frutiger)
1. **Intention et personnalité :** Thème musical lumineux Y2K/2008 optionnel pour le Biome `39B` (entre vagues) ou le skin Labo Frutiger.
2. **Description précise du son :** Boucle `8.000 s` sur progression `Fmaj7 → G6 → Em7 → Am7` : piano électrique doux glossy, basse ronde et arpèges cristal + gouttes légères.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `8.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Pad piano électrique stéréo, basse douce, arpège verre `±0.45`, micro-gouttes rythmées, réverb `22 %`.
5. **Volume relatif et priorité :** `volume = 0.34`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "Music"`), `maxConcurrent = 2`, `minIntervalSec = 1.000`.
7. **Synchronisation recommandée avec animation / VFX :** Crossfade `0.8 s` quand le joueur entre sur une parcelle Biome `39B` (entre vagues) ou pendant `SoleilFrutiger`.
8. **Prototype audio `.wav` isolé :** `F10_Music_FrutigerAero_Loop_Retenu.wav` (`Stereo`, `8.0000 s`, `-1.80 dBFS`, `92.2 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Esthétique Frutiger Aero `5/5`, Douceur `5/5`, Bouclage `5/5`, Mobile `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Le skin cosmétique de parcelle (`199–299 R$`, `PLAN_06` #5) devient une vraie expérience sensorielle complète !
11. **Verdict technique :** `0.0 %` dans `2.5–5 kHz`, `92.2 %` dans `300 Hz–4 kHz`, zéro clic de boucle.
12. **Candidate retenue & justification + références GW :** **Agent A+B (`F10_Music_FrutigerAero_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #29` (*musique comme marqueur d'identité d'un lieu*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Music_FrutigerAero_Loop` dans `AudioConfig.luau` et l'associer au sélecteur Biome `39B` / `SetMusicState`.

---

## 4. Archive des Rejets (F10)

| Prototype Rejeté | Agent | Raison du rejet / Veto | Paramètres clés |
| :--- | :---: | :--- | :--- |
| `F10_Aero_Crystal_Harmonic_R1_Rejete.wav` | Agent B (R1) | **VETO Juge :** Verre strident à `4.65–5.18 kHz` (`67.6 %` énergie agressive `2.5–5 kHz`, `0.0 %` dans `300 Hz–4 kHz`), douloureux au casque. | Stereo `0.75 s`, sinusoïdes `4650/5180 Hz`, peak `-1.80 dBFS`. |

---

## Table Récapitulative des Clés Audio (F10)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut (Retenu/Rejeté) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `Aero_UI_Pop` | `UI` | `recompense` | `4` | `0.54` | `0.97` | `1.07` | `0.03` | `0.045` | `3` | `nil` | `false` | `F10_Aero_UI_Pop_Retenu.wav` | **Retenu (Nouveau)** |
| `Aero_WaterDrop_Chime` | `UI` | `capacite_speciale` | `4` | `0.66` | `0.98` | `1.05` | `0.02` | `0.140` | `2` | `nil` | `false` | `F10_Aero_WaterDrop_Chime_Retenu.wav` | **Retenu (Nouveau)** |
| `Aero_Crystal_Harmonic_R1` | `UI` | `recompense` | `4` | `0.70` | `0.98` | `1.03` | `0.02` | `0.250` | `2` | `nil` | `false` | `F10_Aero_Crystal_Harmonic_R1_Rejete.wav` | Rejeté (Veto R1) |
| `Aero_Crystal_Harmonic` | `UI` | `recompense` | `4` | `0.70` | `0.98` | `1.03` | `0.02` | `0.250` | `2` | `nil` | `false` | `F10_Aero_Crystal_Harmonic_R2_Retenu.wav` | **Retenu (R2 / Nouveau)** |
| `Amb_FrutigerAero_Loop` | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F10_Amb_FrutigerAero_Loop_Retenu.wav` | **Retenu (Nouveau)** |
| `Music_FrutigerAero_Loop` | `Music` | `ambiance` | `4` | `0.34` | `1.00` | `1.00` | `0.00` | `1.000` | `2` | `nil` | `true` | `F10_Music_FrutigerAero_Loop_Retenu.wav` | **Retenu (Nouveau)** |
