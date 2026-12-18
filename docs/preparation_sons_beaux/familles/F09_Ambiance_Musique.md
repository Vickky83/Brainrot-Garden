# Famille F09 — Ambiance, Musique Dynamique & Défaite Pédagogique (*Brainrot Garden*)

> **Statut :** Proposition isolée de refonte sonore (aucune modification appliquée au jeu)  
> **Cible sensorielle :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)**  
> **Leçon critique BFN (`SOURCES.md #37` & `#16`, `#32`) :** *« Ne jamais laisser de silences étranges ou de vide sonore involontaire ; assurer une musique dynamique par couches et des transitions en crossfade doux sans coupure brutale. »*  
> **Prototypes audio associés (`prototypes_audio/`) :** `F09_Music_GardenChill_Loop_Retenu.wav`, `F09_Amb_Garden_Hub_Loop_Retenu.wav`, `F09_Music_WaveTension_Loop_Retenu.wav`, `F09_Amb_Danger_Layer_Loop_Retenu.wav`, `F09_Music_BossTheme_Loop_Retenu.wav`, `F09_Wave_Start_Cleared_Retenu.wav`, `F09_House_Hit_V2_Retenu.wav`, `F09_Game_Over_R1_Rejete.wav`, `F09_Game_Over_R2_Retenu.wav`

---

## 0. Architecture des Transitions par Couches & Ducking (Zéro Silence Brutal)

Actuellement dans `AudioManager.luau`, il existe 2 pistes musicales (`Music_GardenChill`, `Music_Meadows`) mais **aucun changement dynamique pendant les vagues ou les Boss**, aucun ducking sous les grands moments (`Lab_HybridBirth`, `Boss_Arrival`, `Wave_Cleared`, `Game_Over`), et aucune couche d'alerte progressive quand des zombies approchent de la maison.

### Matrice Officielle d'Enchaînement & Ducking (`CROSSFADE_DURATION_SEC = 0.8 s`)
| État du jeu | Piste `Music` active (2 slots `0.8 s` crossfade) | Couche `Ambient3D` Zone | Couche `Ambient3D` Danger / Météo | Ducking automatique sur `Music` |
| :--- | :--- | :--- | :--- | :--- |
| **Jardin / Hub calme (entre vagues)** | `Music_GardenChill_V2` | `Amb_Hub_V2` / `Amb_Plot_V2` / `Amb_WeedZone_V2` | `nil` (ou Météo active) | `-3.5 dB` (`×0.66`) pendant `1.2 s` si `Lab_HybridBirth` / `UI_CapsuleRare` |
| **Vague active (V1–V4, V6–V9)** | `Music_WaveTension` (crossfade `0.8 s` dès `WaveStart`) | `Amb_Plot_V2` (atténué `-2 dB`) | `Amb_Danger_Layer` activée si zombie `<= 25 %` distance maison (sinon `Amb_Graveyard_V2`) | `-4.5 dB` (`×0.60`) pendant `1.0 s` sur `Wave_Start_V2` et `House_Hit_V2` |
| **Vague Boss / Boss Mondial (V5, V10, Arène)** | `Music_BossTheme` (crossfade `0.8 s`) | `Amb_Arena_V2` / `Amb_Plot_V2` | `Amb_Danger_Layer` | `-6 dB` (`×0.50`) pendant `1.8 s` sur `Boss_Arrival` / `Boss_Death` |
| **Victoire de Vague / Rebirth** | Retour `Music_GardenChill_V2` (rampe douce `1.2 s`, zéro coupure) | `Amb_Plot_V2` | Coupure douce `Amb_Danger_Layer` (`0.8 s`) | `-5 dB` (`×0.56`) sous `Wave_Cleared_V2` / `Rebirth_Fanfare_V2` |
| **Défaite pédagogique (`GameOverUI`)** | Maintien `Music_GardenChill_V2` **duckée à `-8 dB`** (`×0.40`) — **jamais silence mort** (`SOURCES.md #37`) | `Amb_Plot_V2` | Coupure douce `Amb_Danger_Layer` | Ducking maintenu tant que `GameOverUI` est ouvert, puis remontée douce au clic `RetryWave` |
| **Qualité `Léger` (Téléphone faible perf)** | Piste `Music` conservée (identique) | Couches lointaines allégées (`×0.65` gain) | `Amb_Danger_Layer` conservée (critique gameplay), oiseaux décoratifs réduits | Identique |

---

## 1. Compétition Multi-Agents — Groupe 9.1 : Jardin Calme (`Music_GardenChill_V2`, `Amb_Hub_V2`, `Amb_Plot_V2`, `Amb_WeedZone_V2`)

### Fiche 9.1A — `Music_GardenChill_V2` (Boucle Principale Jardin)
1. **Intention et personnalité :** Thème accueillant, ensoleillé et malicieux qui incarne *Brainrot Garden* : l'humour synth-pop/marimba des jeux PvZ modernisé, sans copier aucune mélodie.
2. **Description précise du son :** Boucle `8.000 s` à 120 BPM sur progression `Cmaj9 → Fmaj7 → G6 → Am7` : basse pizzicato boisée, pad chaud et mélodie marimba légère.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `8.0000 s` sans couture (`loop_disc = 0.00000`), pitch fixe `1.00`, `volumeJitter = 0.0`, `looped = true`.
4. **Couches sonores :** Basse pizzicato marimba, pad harmonique 4 voix stéréo `±0.38`, ligne mélodique marimba stéréo, réverb `18 %`.
5. **Volume relatif et priorité :** `volume = 0.34` (laisse toute la place aux tirs/UI/voix sur `musicVolume = 0.50`), `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "Music"`), `maxConcurrent = 2` (crossfade dual-slot `0.8 s`), `minIntervalSec = 1.0`.
7. **Synchronisation recommandée avec animation / VFX :** Boucle par défaut au démarrage (`AudioManager.Init`), reprend en douceur après chaque fin de vague.
8. **Prototype audio `.wav` isolé :** `F09_Music_GardenChill_Loop_Retenu.wav` (`Stereo`, `8.0000 s`, `-1.80 dBFS`, `89.8 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Groove `5/5`, Chaleur `5/5`, Bouclage `5/5`, Mobile `5/5`, Anti-fatigue `5/5` (zéro aigu criard).
10. **Verdict juge beauté/fun :** **PASS** — Mélodie immédiatement mémorable mais non envahissante après 30 minutes de session.
11. **Verdict technique :** `89.8 %` dans `300 Hz–4 kHz`, `0.1 %` dans `2.5–5 kHz`, boucle circulaire sans clic.
12. **Candidate retenue & justification + références GW :** **Agent A+B (`F09_Music_GardenChill_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #16` (*Peter McConnell synth-pop humour*) et `#33` (*thème de hub entraînant*).
13. **Plan d'intégration futur (non appliqué) :** Remplacer `Music_GardenChill` (ou ajouter `Music_GardenChill_V2`) dans `AudioConfig.luau`.

### Fiche 9.1B — Ambiances Nature (`Amb_Hub_V2`, `Amb_Plot_V2`, `Amb_WeedZone_V2`)
1. **Intention et personnalité :** Tapis organique vivant qui empêche tout vide sonore (`SOURCES.md #37`) tout en restant sous les cues de gameplay (`SOURCES.md #34`).
2. **Description précise du son :** Brise végétale douce modulée lentement (`320–1500 Hz`) ponctuée de 5 trilles d'oiseaux flûtés cartoon stéréo (`1.6–2.2 kHz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `6.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Bruit rose filtré en LFO stéréo opposé (`sin/cos`) + trilles doux `±0.55`, réverb `20 %`.
5. **Volume relatif et priorité :** `Amb_Hub_V2 = 0.22`, `Amb_Plot_V2 = 0.20`, `Amb_WeedZone_V2 = 0.24`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `Ambient3D`, `attenuationCurve = "AmbientZone"`, `maxConcurrent = 2`, `minIntervalSec = 0.5`.
7. **Synchronisation recommandée avec animation / VFX :** Piloté par `WeatherVisuals.luau:718` → `AudioManager.SetZoneAndWeather(...)`. En mode `Léger`, gain réduit à `×0.65` (jamais coupé brutalement).
8. **Prototype audio `.wav` isolé :** `F09_Amb_Garden_Hub_Loop_Retenu.wav` (`Stereo`, `6.0000 s`, `-1.80 dBFS`, `96.7 %` `300 Hz–4 kHz`, `5.1 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Douceur `5/5`, Espace naturel `5/5`, Bouclage `5/5`, Anti-masquage `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Le jardin respire enfin !
11. **Verdict technique :** `96.7 %` dans `300 Hz–4 kHz`, volume volontairement contenu (`0.20–0.24`) pour ne jamais couvrir `Weed_Pull` ou `Shoot_Pea`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F09_Amb_Garden_Hub_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #34` (*Switch ambient priority*) et `#35` (*Giddy Park contextes d'ambiance*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `Amb_Hub`, `Amb_Plot`, `Amb_WeedZone` (ou `*_V2`) dans `AudioConfig.luau`.

---

## 2. Compétition Multi-Agents — Groupe 9.2 : Vague & Tension Combat (`Wave_Start_V2`, `Music_WaveTension`)

### Fiche 9.2A — `Music_WaveTension` (Couche Dynamique de Vague)
1. **Intention et personnalité :** Basculer instantanément de la détente jardinage à l'adrénaline joyeuse dès que les zombies sortent du cimetière.
2. **Description précise du son :** Boucle `6.000 s` à 140 BPM sur groove `Am` : basse synth-pop riche en harmoniques (`2x–4x` pour téléphone), marimba syncopé gauche-droite et charleston filtré doux.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `6.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Basse punchy (harmoniques `110–880 Hz`), percussions bois marimba `±0.35`, hat filtré `1.4–3.4 kHz`, réverb `14 %`.
5. **Volume relatif et priorité :** `volume = 0.38`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "Music"`), `maxConcurrent = 2`, `minIntervalSec = 1.0`.
7. **Synchronisation recommandée avec animation / VFX :** Crossfade `0.8 s` à l'appel de `VisualFX("WaveStart")` dans `AudioManager.PlayWorldEvent` (via `AudioManager.SetMusicState("Wave")`).
8. **Prototype audio `.wav` isolé :** `F09_Music_WaveTension_Loop_Retenu.wav` (`Stereo`, `6.0000 s`, `-1.80 dBFS`, `82.4 %` `300 Hz–4 kHz`, `0.3 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Énergie `5/5`, Groove mobile `5/5`, Lisibilité sous tirs `4.8/5`, Bouclage `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Donne un vrai coup de fouet aux vagues sans tomber dans le métal agressif.
11. **Verdict technique :** Harmoniques basses calibrées pour haut-parleur mobile (`82.4 %` `300 Hz–4 kHz`), `0.3 %` dans `2.5–5 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent B (`F09_Music_WaveTension_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #16` (*tempo shooter dynamique*) et `#32` (*Graveyard Ops Normal Wave High*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Music_WaveTension` dans `AudioConfig.luau` et ajouter `AudioManager.SetMusicState(state)` dans `AudioManager.luau`.

### Fiche 9.2B — `Wave_Start_V2` & `Wave_Cleared_V2` / `Rebirth_Fanfare_V2`
1. **Intention et personnalité :** Ponctuer nettement le début de vague (appel héroïque) et la victoire (bouquet de récompense).
2. **Description précise du son :** `Wave_Start_V2` = appel ascendant `C5–E5–G5` chaud ; `Wave_Cleared_V2` / `Rebirth_Fanfare_V2` = fanfare brillante `G5–B5–D6–G6` doublée d'éclats célesta.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `Wave_Start_V2` `0.65 s` (`pitch 0.98–1.03`), `Wave_Cleared_V2` `0.85 s` (`pitch 0.99–1.02`), `Rebirth_Fanfare_V2` `1.20 s` (`pitch 0.99–1.01`).
4. **Couches sonores :** Marimba chaleureux + harmoniques verre `±0.25`, réverb `18 %`.
5. **Volume relatif et priorité :** `Wave_Start_V2 = 0.74`, `Wave_Cleared_V2 = 0.78`, `Rebirth_Fanfare_V2 = 0.82`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`SFX` pour Vagues, `UI` pour `Rebirth_Fanfare_V2`), `maxConcurrent = 1`, `minIntervalSec = 0.600`.
7. **Synchronisation recommandée avec animation / VFX :** `WaveStart` / `WaveCleared` (`AudioManager.luau:1480`) avec ducking automatique `-4.5 dB` sur `Music` pendant `1.0 s`.
8. **Prototype audio `.wav` isolé :** `F09_Wave_Start_Cleared_Retenu.wav` (`Stereo`, `1.6500 s`, `-1.80 dBFS`, `90.4 %` `300 Hz–4 kHz`, `0.3 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Lisibilité annonce `5/5`, Gratification `5/5`, Mobile `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Enchaîne idéalement vers le ramassage d'orbes de fin de vague.
11. **Verdict technique :** `0.3 %` dans `2.5–5 kHz`, fade-out `30 ms` propre.
12. **Candidate retenue & justification + références GW :** **Agent B (`F09_Wave_Start_Cleared_Retenu.wav`)**. Transposition de `SOURCES.md #42` (*round ending horn*) et `#36` (*Final Objective Complete*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `Wave_Start`, `Wave_Cleared`, `Rebirth_Fanfare` dans `AudioConfig.luau` + hook `DuckMusic` dans `AudioManager.luau`.

---

## 3. Compétition Multi-Agents — Groupe 9.3 : Danger & Maison (`Amb_Danger_Layer`, `Amb_Graveyard_V2`, `House_Hit_V2`)

### Fiche 9.3A — `Amb_Danger_Layer` & `Amb_Graveyard_V2`
1. **Intention et personnalité :** Avertir intuitivement qu'un zombie menace la maison (ou qu'on approche du cimetière) avant même le coup critique.
2. **Description précise du son :** Boucle `4.000 s` : double battement cardiaque chaud (`E3 → D3` avec harmoniques `350–900 Hz` audibles sur téléphone) sur brise grave `320–1450 Hz` et micro-cloche de tension discrète.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `4.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Vent filtré + double thump cardiaque toutes les `1.0 s` + carillon tension `Eb5` doux, zéro sirène stridente.
5. **Volume relatif et priorité :** `Amb_Danger_Layer = 0.26`, `Amb_Graveyard_V2 = 0.24`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `Ambient3D`, `attenuationCurve = "AmbientZone"`, `maxConcurrent = 2`, `minIntervalSec = 0.5`.
7. **Synchronisation recommandée avec animation / VFX :** Activé sur `ambientWeatherLayer` (ou couche dédiée `ambientDangerLayer`) dès qu'un zombie passe le dernier tiers de ligne (`<= 25 %` distance maison) ; coupé en `0.8 s` dès que la menace recule.
8. **Prototype audio `.wav` isolé :** `F09_Amb_Danger_Layer_Loop_Retenu.wav` (`Stereo`, `4.0000 s`, `-1.80 dBFS`, `74.1 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Tension lisible `5/5`, Mobile `4.9/5`, Anti-stress excessif `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Crée une vraie tension tactique (incite à utiliser le Coup de Jus `4 s` pour sauver la ligne !).
11. **Verdict technique :** `74.1 %` dans `300 Hz–4 kHz` grâce aux harmoniques `2x/3x` du battement cardiaque ; conservé en qualité `Léger`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F09_Amb_Danger_Layer_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #42` (*Loggy Acres progressive danger feedback*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Amb_Danger_Layer` dans `AudioConfig.luau` et un état `dangerActive` dans `AudioManager.SetZoneAndWeather`.

### Fiche 9.3B — `House_Hit_V2`
1. **Intention et personnalité :** Impact dramatique mais propre lorsqu'une vie de maison est perdue.
2. **Description précise du son :** Coup sourd de porte en bois (`380 → 95 Hz` + toc `420–2200 Hz`) suivi de deux notes descendantes d'avertissement `Ab4 → F4`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.62 s`, attaque `2 ms`, decay `0.28 s`, pitch `0.96–1.04`, `volumeJitter = 0.03`.
4. **Couches sonores :** Impact bois grave/médium + deux notes marimba descendantes `±0.20`, réverb `14 %`.
5. **Volume relatif et priorité :** `volume = 0.80`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "SFX"`), `maxConcurrent = 2`, `minIntervalSec = 0.250`.
7. **Synchronisation recommandée avec animation / VFX :** `AudioManager.PlayWorldEvent("HouseHit")` + flash bordure rouge léger sur le badge `Vies`.
8. **Prototype audio `.wav` isolé :** `F09_House_Hit_V2_Retenu.wav` (`Stereo`, `0.6200 s`, `-1.80 dBFS`, `92.9 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Urgence `5/5`, Mobile `5/5`, Propreté `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Clair, dramatique mais jamais agressif.
11. **Verdict technique :** `92.9 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F09_House_Hit_V2_Retenu.wav`)**. Transposition de `SOURCES.md #36` (*Objective Lost*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `House_Hit` dans `AudioConfig.luau` + ducking `-4.5 dB` `0.8 s`.

---

## 4. Compétition Multi-Agents — Groupe 9.4 : Boss & Arène (`Music_BossTheme`, `Amb_Arena_V2`)

### Fiche 9.4 — `Music_BossTheme` & `Amb_Arena_V2`
1. **Intention et personnalité :** Transformer les Vagues Boss (V5, V10, `ZombieTitanChantier`, futur Boss Mondial Hub) en grand spectacle comique et épique (*Vinyl Chaos Pop*).
2. **Description précise du son :** Boucle `6.000 s` à 130 BPM en mode phrygien cartoon (`E–F–G–A–Bb`) : cuivres synthé saturés doux + stomp tom toutes les `1.0 s` + contre-chant marimba stéréo nerveux.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `6.0000 s` sans couture (`loop_disc = 0.00000`), pitch `1.00`, `looped = true`.
4. **Couches sonores :** Basse-cuivre `soft_clip(1.7)` (`140–3200 Hz`), stomp tom (`380 → 82 Hz`), marimba syncopé `±0.40`, réverb `15 %`.
5. **Volume relatif et priorité :** `Music_BossTheme = 0.42`, `Amb_Arena_V2 = 0.22`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `Music_BossTheme` = `2D` (`Music`), `Amb_Arena_V2` = `Ambient3D` (`AmbientZone`), `maxConcurrent = 2`.
7. **Synchronisation recommandée avec animation / VFX :** Crossfade `0.8 s` à `BossArrival` (`AudioManager.SetMusicState("Boss")`) ; ducké `-6 dB` sur `Boss_Stomp` / `Boss_Death`.
8. **Prototype audio `.wav` isolé :** `F09_Music_BossTheme_Loop_Retenu.wav` (`Stereo`, `6.0000 s`, `-1.80 dBFS`, `68.3 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`, `loop_disc = 0.00000`).
9. **Verdict critique zone par zone :** Épique & drôle `5/5`, Coexistence avec `Boss_Stomp` `4.8/5`, Mobile `4.8/5`.
10. **Verdict juge beauté/fun :** **PASS** — « On sent tout de suite qu'un gros Boss absurde arrive ! »
11. **Verdict technique :** `0.0 %` dans `2.5–5 kHz`, basse lisible sur téléphone (`68.3 %` dans `300 Hz–4 kHz`).
12. **Candidate retenue & justification + références GW :** **Agent B (`F09_Music_BossTheme_Loop_Retenu.wav`)**. Transposition de `SOURCES.md #15` (*The Gig Gargantuar / One Bad Boss*) et `#23` (*Treasure Yeti OST*) : intensité humoristique à large spectre sans copier aucun riff.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Music_BossTheme` et mettre à jour `Amb_Arena` dans `AudioConfig.luau` ; basculer sur `BossArrival` et `StealArena` dans `AudioManager.luau`.

---

## 5. Compétition Multi-Agents — Groupe 9.5 : Défaite Pédagogique (`Game_Over_V2` pour `GameOverUI.luau`)

### Participants & Déroulé
- **Agent A (*Fidèle Brainrot Garden*) :** Propose une courte cadence mineure sobre de `0.9 s` pour `Game_Over_V2` et des ambiances naturelles basses pour le jardin.
- **Agent B (Round 1) :** Propose un trombone funèbre cliché descendant chromatiquement (`G3 → F#3 → F3 → E3` avec chute de pitch triste, `F09_Game_Over_R1_Rejete.wav`).
- **Agent Critique :** Contresens total sur le design de `GameOverUI.luau` ! Dans Brainrot Garden, la défaite est **pédagogique et motivante** (`PLAN_06` §1.2.7 : plantes conservées à 100 % PV, remboursement `50 %`, bouton vert `🔄 Réessayer cette vague` + `🧬 Aller au Labo`). Un « wah-wah-waaaah » funèbre pousse le joueur à quitter la partie. De plus, R1 n'a que `12.1 %` d'énergie dans `300 Hz–4 kHz`.
- **Agent Juge Beauté/Fun :** **VETO STRICT sur Agent B R1 (`F09_Game_Over_R1_Rejete.wav`)** ! *Verdict :* « Trop déprimant et moqueur ! Je veux un cue qui dise : *"Aïe, dommage… mais regarde, on repart tout de suite au Labo !"* »
- **Agent Technique :** Vérifie que toutes les boucles (`GardenChill_V2`, `Amb_Garden_Hub`, `Music_WaveTension`, `Amb_Danger_Layer`, `Music_BossTheme`) ont une discontinuité `loop_disc = 0.00000`, `0.0–5.1 %` dans `2.5–5 kHz`, `68.3–96.7 %` de présence mobile `300 Hz–4 kHz`, et que `Game_Over_V2` R2 remonte de `12.1 %` (R1) à `86.0 %` dans `300 Hz–4 kHz`.
- **Coordinateur (Arbitrage final F09) :** Retient la proposition **Round 2 (`F09_Game_Over_R2_Retenu.wav`)** — descente empathique douce `G4 → E4 → D4` suivie d'une résolution ouverte et motivante `G4 → C5 + G5` — ainsi que l'architecture complète de couches sans silence (`SOURCES.md #16`, `#32`, `#37`).

---

### Fiche 9.5 — `Game_Over_V2` (Round 2 Retenu)
1. **Intention et personnalité :** Empathie courte sans punition, ouvrant psychologiquement vers les CTA de `GameOverUI.luau` (`RetryWave` et `Labo`).
2. **Description précise du son :** Trois notes marimba descendantes chaleureuses (`G4–E4–D4`) qui rebondissent sur une résolution claire `G4–C5` + halo verre `G5`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `1.25 s`, attaque `3 ms`, decay `0.48 s`, pitch `0.99–1.01`, `volumeJitter = 0.01`.
4. **Couches sonores :** Marimba doux stéréo `-0.20 → +0.24` + éclat verre discret `G5`, réverb `20 %`.
5. **Volume relatif et priorité :** `volume = 0.72`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "SFX"`), `maxConcurrent = 1`, `minIntervalSec = 1.000`.
7. **Synchronisation recommandée avec animation / VFX :** Déclenché à l'ouverture de `GameOverUI` (`VisualFXController.luau:1187`), pendant que `Music_GardenChill_V2` passe en ducking doux `-8 dB` (pas de silence mort).
8. **Prototype audio `.wav` isolé :** `F09_Game_Over_R2_Retenu.wav` (`Stereo`, `1.2500 s`, `-1.80 dBFS`, `86.0 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`). *(Rejeté R1 : `F09_Game_Over_R1_Rejete.wav`)*
9. **Verdict critique zone par zone :** Psychologie rétention `5/5`, Mobile `5/5`, Douceur `5/5`.
10. **Verdict juge beauté/fun :** **VETO R1 → PASS R2** — Transforme la défaite en invitation à réessayer immédiatement.
11. **Verdict technique :** Passe de `12.1 %` (R1) à `86.0 %` (R2) dans `300 Hz–4 kHz`, `0.0 %` dans `2.5–5 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A R2 (`F09_Game_Over_R2_Retenu.wav`)**. Transposition de `SOURCES.md #20` (*defeat/tombstone taxonomie*) et `#37` (*éviter le vide dépressif post-échec*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `Game_Over` dans `AudioConfig.luau` + hook `DuckMusic(0.40, nil)` dans `AudioManager.luau` tant que `GameOverUI` est affiché.

---

## 6. Archive des Rejets (F09)

| Prototype Rejeté | Agent | Raison du rejet / Veto | Paramètres clés |
| :--- | :---: | :--- | :--- |
| `F09_Game_Over_R1_Rejete.wav` | Agent B (R1) | **VETO Juge :** Trombone funèbre déprimant contraire à `GameOverUI` pédagogique ; seulement `12.1 %` d'énergie mobile `300 Hz–4 kHz`. | Stereo `1.30 s`, descente chromatique `G3→E3` saturée `2.2`, peak `-1.80 dBFS`. |

---

## Table Récapitulative des Clés Audio (F09)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut (Retenu/Rejeté) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `Music_GardenChill_V2` | `Music` | `ambiance` | `4` | `0.34` | `1.00` | `1.00` | `0.00` | `1.000` | `2` | `nil` | `true` | `F09_Music_GardenChill_Loop_Retenu.wav` | **Retenu** |
| `Music_WaveTension` | `Music` | `ambiance` | `4` | `0.38` | `1.00` | `1.00` | `0.00` | `1.000` | `2` | `nil` | `true` | `F09_Music_WaveTension_Loop_Retenu.wav` | **Retenu (Nouveau)** |
| `Music_BossTheme` | `Music` | `ambiance` | `4` | `0.42` | `1.00` | `1.00` | `0.00` | `1.000` | `2` | `nil` | `true` | `F09_Music_BossTheme_Loop_Retenu.wav` | **Retenu (Nouveau)** |
| `Amb_Hub_V2` | `Ambient3D` | `ambiance` | `4` | `0.22` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` | **Retenu** |
| `Amb_Plot_V2` | `Ambient3D` | `ambiance` | `4` | `0.20` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` | **Retenu** |
| `Amb_WeedZone_V2` | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` | **Retenu** |
| `Amb_Danger_Layer` | `Ambient3D` | `ambiance` | `4` | `0.26` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Amb_Danger_Layer_Loop_Retenu.wav` | **Retenu (Nouveau)** |
| `Amb_Graveyard_V2` | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Amb_Danger_Layer_Loop_Retenu.wav` | **Retenu** |
| `Amb_Arena_V2` | `Ambient3D` | `ambiance` | `4` | `0.22` | `1.00` | `1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `F09_Music_BossTheme_Loop_Retenu.wav` | **Retenu** |
| `Wave_Start_V2` | `SFX` | `apparition` | `4` | `0.74` | `0.98` | `1.03` | `0.02` | `0.600` | `1` | `nil` | `false` | `F09_Wave_Start_Cleared_Retenu.wav` | **Retenu** |
| `Wave_Cleared_V2` | `SFX` | `recompense` | `4` | `0.78` | `0.99` | `1.02` | `0.02` | `0.600` | `1` | `nil` | `false` | `F09_Wave_Start_Cleared_Retenu.wav` | **Retenu** |
| `Rebirth_Fanfare_V2` | `UI` | `recompense` | `4` | `0.82` | `0.99` | `1.01` | `0.01` | `1.000` | `1` | `nil` | `false` | `F09_Wave_Start_Cleared_Retenu.wav` | **Retenu** |
| `House_Hit_V2` | `SFX` | `degats` | `4` | `0.80` | `0.96` | `1.04` | `0.03` | `0.250` | `2` | `nil` | `false` | `F09_House_Hit_V2_Retenu.wav` | **Retenu** |
| `Game_Over_R1` | `SFX` | `mort` | `4` | `0.78` | `0.99` | `1.01` | `0.01` | `1.000` | `1` | `nil` | `false` | `F09_Game_Over_R1_Rejete.wav` | Rejeté (Veto R1) |
| `Game_Over_V2` | `SFX` | `mort` | `4` | `0.72` | `0.99` | `1.01` | `0.01` | `1.000` | `1` | `nil` | `false` | `F09_Game_Over_R2_Retenu.wav` | **Retenu (R2)** |
