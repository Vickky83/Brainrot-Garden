# Famille F07 — Coup de Jus / Survoltage 4 Secondes (*Brainrot Garden*)

> **Statut :** Proposition isolée de refonte sonore (aucune modification appliquée au jeu)  
> **Cible sensorielle :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)**  
> **Paramètres source (`GameConfig.JUICE_BOOST_CONFIG`) :** `durationSec = 4.0`, `fireRateMultiplier = 2.2`, `damageMultiplier = 1.5`, `sunYieldMultiplier = 2.2`, `gaugeMax = 100`  
> **Format strict des prototypes :** **Mono (`1` ch), `44.1 kHz / 16-bit PCM`**, boucle `Juice_Loop4s` exactement **`4.000 s` (`176 400` échantillons)** sans couture (`|end - start| < 0.01`).  
> **Prototypes audio associés (`prototypes_audio/`) :** `F07_Juice_GaugeFull_Retenu.wav`, `F07_Juice_Activate_R1_Rejete.wav`, `F07_Juice_Activate_R2_Retenu.wav`, `F07_Juice_Loop4s_A_Rejete.wav`, `F07_Juice_Loop4s_R2_Retenu.wav`, `F07_Juice_End_Retenu.wav`

---

## 0. Diagnostic Critique : Le Trou Sonore Actuel (`VFXManager.luau:3430`)

Dans `src/client/modules/VFXManager.luau` (lignes 3430–3434) :
```lua
if AudioConfig.GetSound("Juice_Activate") then
    AudioManager.Play3D("Juice_Activate", worldPos)
elseif AudioConfig.GetSound("Plant_Fertilize") then
    AudioManager.Play3D("Plant_Fertilize", worldPos)
end
```
**Problème constaté :** `Juice_Activate` n'existe pas encore dans `AudioConfig.Sounds` ! Le pouvoir actif phare validé par la Décision #5 (`PLAN_06`) tombe donc silencieusement en repli sur `Plant_Fertilize` (son de jardinage calme), sans alerte de jauge `100 %`, sans boucle de survoltage `4.0 s` et sans son de fin propre.

La refonte structure le **Coup de Jus en 4 phases audio distinctes et propres** :
1. **`Juice_GaugeFull`** (`SFX` 2D) : jauge atteint `100 %` (`HudLayoutController.luau:2595`).
2. **`Juice_Activate`** (`3D`, `Plot60`) : explosion jus + survoltage au tap sur la plante (`VFXManager.luau:3430`).
3. **`Juice_Loop4s`** (`3D`, `Plot60`, `looped = true`) : pulsation électrique-agrumes de **`4.000 s` exactes** pendant le boost (`×2.2` cadence), avec arrêt garanti à `t = 4.0 s` ou en cas de mort de plante / fin de vague (prévention absolue du bug *BFN Torchwood water-balloon collé* `SOURCES.md #44`).
4. **`Juice_End`** (`3D`, `Plot60`) : redescente propre vers le calme (`CHARTE_JUICE_VFX_ANIMATIONS.md` §3.12).

---

## 1. Compétition Multi-Agents — Groupe 7.1 : Jauge Pleine (`Juice_GaugeFull`)

### Fiche 7.1 — `Juice_GaugeFull`
1. **Intention et personnalité :** Attirer joyeusement l'attention du joueur sur le bouton `⚡ Coup de Jus PRÊT !` sans casser le rythme du combat.
2. **Description précise du son :** Pétillement agrumes ascendant (`900–3600 Hz`) suivi d'un arpège cristallin majeur rapide (`C5–E5–G5–C6`) + mini-goutte brillante.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.65 s` ; attaque `3 ms` ; decay `0.35 s` ; pitch `0.99–1.03` ; `volumeJitter = 0.02`.
4. **Couches sonores :** Base fizz doux filtré, accent 4 notes verre-célesta (`65 ms` d'écart), queue goutte aquatique, réverb `14 %`.
5. **Volume relatif et priorité :** `volume = 0.72`, `priority = 4` (ne jamais rater l'annonce d'un super-pouvoir).
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "SFX"`, audible même si la caméra regarde la ligne arrière), `maxConcurrent = 1`, `minIntervalSec = 1.500` (anti-spam si la jauge oscille).
7. **Synchronisation recommandée avec animation / VFX :** Déclenché **une seule fois** sur la transition `prevGauge < 100 and juiceGauge >= 100` dans `HudLayoutController.luau:2595` (au moment où `JuiceBoostBtn` passe en variante dorée `⚡ Coup de Jus PRÊT !`).
8. **Prototype audio `.wav` isolé :** `F07_Juice_GaugeFull_Retenu.wav` (`Mono 1 ch`, `0.6500 s`, `-1.80 dBFS`, `100.0 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Attaque `5/5`, Corps pétillant `5/5`, Queue nette `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Donne immédiatement envie de taper sur une plante.
11. **Verdict technique :** `100 %` dans `300 Hz–4 kHz`, `0.1 %` dans `2.5–5 kHz`, Mono propre sans conflit de phase sur haut-parleur mobile.
12. **Candidate retenue & justification + références GW :** **Agent B modéré (`F07_Juice_GaugeFull_Retenu.wav`)**. Transposition de `SOURCES.md #42` (*Loggy Acres progressive feedback*) et `#5` (*Boss Mode ready cue*) : signal clair de palier `100 %` qui déclenche la prise de décision tactique.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Juice_GaugeFull` dans `AudioConfig.luau` ; dans `HudLayoutController.luau`, mémoriser `prevJuiceGauge` et appeler `AudioManager.Play2D("Juice_GaugeFull", "SFX")` uniquement sur front montant `>= 100`.

---

## 2. Compétition Multi-Agents — Groupe 7.2 : Activation (`Juice_Activate` — Correctif `VFXManager:3430`)

### Participants & Déroulé
- **Agent A :** Propose un petit zap électrique simple de `0.4 s`.
- **Agent B (Round 1) :** Propose une énorme sirène laser (`2.8–3.7 kHz` modulée à `12 Hz`) sur une basse saturée `75 Hz` (`F07_Juice_Activate_R1_Rejete.wav`).
- **Agent Critique :** Agent A manque complètement de jus (Niveau 2). Agent B R1 est **insupportable** sur écouteurs et inaudible/saturé sur mobile (`18.4 %` seulement dans `300 Hz–4 kHz`, `12.2 %` de sifflement strident).
- **Agent Juge Beauté/Fun :** **VETO ABSOLU sur Agent B R1 (`F07_Juice_Activate_R1_Rejete.wav`)** ! *Verdict :* « C'est du Niveau 5 chaotique et ça fait mal aux oreilles. Un Coup de Jus, c'est un **pop de bouteille de jus vitaminé + décharge héroïque chaleureuse** ! »
- **Round 2 (Retenu) :** `F07_Juice_Activate_R2_Retenu.wav` (`0.85 s`, Mono) — Pop de bouchon fruité (`240 → 880 Hz`), montée électrique saturée douce (`146.8 → 293.7 Hz`, passe-bande `180–3400 Hz`), accord héroïque `D5–F#5–A5` et pétillement agrume propre.
- **Coordinateur :** Retient **Round 2 (`F07_Juice_Activate_R2_Retenu.wav`)** qui corrige enfin `VFXManager.luau:3430`.

---

### Fiche 7.2 — `Juice_Activate`
1. **Intention et personnalité :** Transmettre la puissance instantanée (`×2.2` cadence, `×1.5` dégâts) avec humour vitaminé et punch Niveau 4.
2. **Description précise du son :** Pop tonique de bouchon pressurisant suivi d'un surge synthé chaud montant d'une octave (`D3 → D4`), couronné par un accord majeur lumineux et un pschitt agrume.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.85 s` ; attaque `2 ms` ; decay `0.55 s` ; pitch `0.97–1.05` ; `volumeJitter = 0.03`.
4. **Couches sonores :** Base surge médium-grave saturé doux, accent pop jus (`0.00 s`) + accord marimba/verre `D5–F#5–A5` (`0.14 s`), queue pétillement `1.1–3.6 kHz`, réverb `15 %`.
5. **Volume relatif et priorité :** `volume = 0.78`, `priority = 4` (impossibilité de se faire couper par les tirs de plantes pendant le burst).
6. **Distance 3D, rolloff et nombre max de voix :** `3D`, `attenuationCurve = "Plot60"` (isolé des parcelles voisines à `> 62` st), `maxConcurrent = 2`, `minIntervalSec = 0.250`.
7. **Synchronisation recommandée avec animation / VFX :** Déclenché dans `VFXManager.luau:3430` (`playJuiceBoostAuraFX`) en même temps que `spawnShockRingMesh`, `spawnCoreFlash` et l'aura `JuiceBoostSparkles` (`4.0 s`).
8. **Prototype audio `.wav` isolé :** `F07_Juice_Activate_R2_Retenu.wav` (`Mono 1 ch`, `0.8500 s`, `-1.80 dBFS`, `69.6 %` `300 Hz–4 kHz`, `0.6 %` `2.5–5 kHz`). *(Rejeté R1 : `F07_Juice_Activate_R1_Rejete.wav`)*
9. **Verdict critique zone par zone :** Attaque pop `5/5`, Corps vitaminé `5/5`, Queue propre `4.8/5`, Identité Brainrot `5/5`, Mobile `4.9/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **VETO R1 → PASS R2** — Remplace brillamment le fallback `Plant_Fertilize`.
11. **Verdict technique :** `69.6 %` d'énergie dans `300 Hz–4 kHz`, `0.6 %` seulement dans `2.5–5 kHz`, Mono `Plot60` parfaitement isolé entre parcelles.
12. **Candidate retenue & justification + références GW :** **Round 2 (`F07_Juice_Activate_R2_Retenu.wav`)**. Transposition de `SOURCES.md #38` (*BFN inverse : éviter les effets trop humbles*) et `#43` (*Mindblower : payoff festif fort et lisible*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Juice_Activate` dans `AudioConfig.luau` ; `VFXManager.luau:3430` appellera automatiquement `AudioManager.Play3D("Juice_Activate", worldPos)` sans même devoir changer son `if/elseif`.

---

## 3. Compétition Multi-Agents — Groupe 7.3 : Boucle Survoltage 4 s (`Juice_Loop4s`)

### Participants & Déroulé
- **Agent A (Round 1) :** Propose un bourdonnement électrique continu à `220 Hz + 440 Hz` sur `4.000 s` (`F07_Juice_Loop4s_A_Rejete.wav`).
- **Agent B / Coordinateur (Round 2) :** Propose une boucle rythmée exacte de **`4.000 s` (`176 400` échantillons)** à 16 pulsations (`0.25 s`), mêlant basse vibrante synchro (`147 Hz` × `588` cycles exacts), arpège marimba joyeux et micro-bulles électriques toutes les demi-secondes (`F07_Juice_Loop4s_R2_Retenu.wav`).
- **Agent Critique :** Agent A n'a que `11.3 %` d'énergie dans `300 Hz–4 kHz` (quasi inaudible sur téléphone !) et sonne comme un transformateur en panne. Round 2 pulse en rythme avec les tirs accélérés `×2.2`, donne une sensation d'urgence joyeuse et s'entend à `70.9 %` sur mobile.
- **Agent Juge Beauté/Fun :** **VETO sur Agent A (`F07_Juice_Loop4s_A_Rejete.wav`) → PASS Round 2 (`F07_Juice_Loop4s_R2_Retenu.wav`)**.
- **Agent Technique :** Vérifie la longueur exacte (`176 400` échantillons = `4.0000 s`), le zéro-clic de bouclage (`loop_disc = 0.00000`), et exige un **jeton d'instance + `Trove`** côté client pour tuer la boucle si la plante est arrachée, détruite ou si la vague s'arrête avant `4.0 s` (`SOURCES.md #44`).

---

### Fiche 7.3 — `Juice_Loop4s`
1. **Intention et personnalité :** Maintenir l'euphorie active pendant les `4.0 s` de survoltage sans masquer les tirs rapides `×2.2` ni fatiguer l'oreille.
2. **Description précise du son :** Groove pulsé à 16 pas sur `4.000 s` : nappe harmonique modulée à `4 Hz` + arpège boisé tonique (`D4–F#4–A4–D5`) + micro-étincelles liquides tous les 2 pas.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée **exacte `4.0000 s` (`176 400` échantillons)** ; boucle sans couture (`loop_disc = 0.00000`) ; pitch fixe `1.00–1.00` (pour tenir le timing `4.0 s`) ; `volumeJitter = 0.0`.
4. **Couches sonores :** Base harmonique `147/294/441 Hz` filtrée `200–3200 Hz`, accent 16 pulsations marimba, queue micro-gouttes `740–1380 Hz`.
5. **Volume relatif et priorité :** `volume = 0.56` (volontairement sous `Juice_Activate` et sous les tirs pour ne pas saturer), `priority = 3`.
6. **Distance 3D, rolloff et nombre max de voix :** `3D`, `attenuationCurve = "Plot60"`, `maxConcurrent = 1` (un seul Coup de Jus actif par parcelle), `minIntervalSec = 0.500`, `looped = true`.
7. **Synchronisation recommandée avec animation / VFX :** Démarrée à `t = 0.12 s` après `Juice_Activate` dans `VFXManager.playJuiceBoostAuraFX` ; stoppée proprement à `t = dur - 0.15 s` (ou sur `PlantDeath` / `UprootPlant` / `WaveCleared` / `GameOver`) en enchaînant `Juice_End`.
8. **Prototype audio `.wav` isolé :** `F07_Juice_Loop4s_R2_Retenu.wav` (`Mono 1 ch`, **`4.0000 s` / `176 400` samples**, `-1.80 dBFS`, `70.9 %` `300 Hz–4 kHz`, `0.2 %` `2.5–5 kHz`, `loop_disc = 0.00000`). *(Rejeté : `F07_Juice_Loop4s_A_Rejete.wav`)*
9. **Verdict critique zone par zone :** Dynamisme `5/5`, Coexistence avec tirs `4.8/5`, Bouclage `5/5`, Mobile `4.9/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **VETO A → PASS R2** — Donne un vrai rythme de « Star Power végétal » sans copier aucune musique protégée.
11. **Verdict technique :** Exactitude stricte `4.0000 s`, `loop_disc = 0.00000`, `0` clipping, garde-fou anti-son collé obligatoire via `Trove` + `generation`.
12. **Candidate retenue & justification + références GW :** **Round 2 (`F07_Juice_Loop4s_R2_Retenu.wav`)**. Transposition de `SOURCES.md #3` (*Sunflower sunbeam start/loop*) et `#44` (*BFN Torchwood sticky water-balloon audio bug*) : séparation propre `Activate → Loop → End` avec garantie de nettoyage strict.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Juice_Loop4s` (`looped = true`) dans `AudioConfig.luau`, ajouter `PlayLoop3DWithDuration(key, pos, dur, onEndKey)` dans `AudioManager.luau` connecté à `plantModel.AncestryChanged` & fin de vague, et l'appeler dans `VFXManager.luau:3430`.

---

## 4. Compétition Multi-Agents — Groupe 7.4 : Fin / Retour au Calme (`Juice_End`)

### Fiche 7.4 — `Juice_End`
1. **Intention et personnalité :** Fermer la parenthèse des 4 secondes avec clarté et douceur : « le boost est fini, on revient au rythme normal », en respectant la Règle d'Or §3.12 (retour au calme strict).
2. **Description précise du son :** Descente de régime fluide (`520 → 195 Hz`) accompagnée de deux notes marimba descendantes (`A4 → D4`) qui se posent proprement sur `0.000`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.55 s` ; attaque `3 ms` ; decay `0.38 s` ; pitch `0.97–1.03` ; `volumeJitter = 0.02`.
4. **Couches sonores :** Glide sinusoïdal filtré `180–2600 Hz` + deux notes bois chaudes (`0.02 s` et `0.14 s`).
5. **Volume relatif et priorité :** `volume = 0.62`, `priority = 3`.
6. **Distance 3D, rolloff et nombre max de voix :** `3D`, `attenuationCurve = "Plot60"`, `maxConcurrent = 2`, `minIntervalSec = 0.250`.
7. **Synchronisation recommandée avec animation / VFX :** Déclenché au même instant que `aura.Enabled = false` (`VFXManager.luau:3471`) lorsque `IsJuiceBoosted` repasse à `false`.
8. **Prototype audio `.wav` isolé :** `F07_Juice_End_Retenu.wav` (`Mono 1 ch`, `0.5500 s`, `-1.80 dBFS`, `83.2 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Transition sortie `5/5`, Lisibilité `4.8/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Doux, compréhensible et évite toute coupure brutale façon bug audio.
11. **Verdict technique :** `0.0 %` dans `2.5–5 kHz`, fade-out `25 ms` vers `0.00000`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F07_Juice_End_Retenu.wav`)**. Transposition de `SOURCES.md #44` (*reset propre de boucle*) et `#3` (*fin de beam lisible*).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Juice_End` dans `AudioConfig.luau` et le déclencher automatiquement en sortie de `Juice_Loop4s` (ou `task.delay(dur - 0.15)` si la plante existe toujours).

---

## 5. Archive des Rejets (F07)

| Prototype Rejeté | Agent | Raison du rejet / Veto | Paramètres clés |
| :--- | :---: | :--- | :--- |
| `F07_Juice_Activate_R1_Rejete.wav` | Agent B (R1) | **VETO Juge :** Sirène `2.8–3.7 kHz` fatigante + sub boueux `75 Hz` ; seulement `18.4 %` de lisibilité mobile `300 Hz–4 kHz`. | Mono `0.80 s`, FM sirène `12 Hz` + `tanh(3.5 * sin(75 Hz))`, peak `-1.80 dBFS`. |
| `F07_Juice_Loop4s_A_Rejete.wav` | Agent A (R1) | **VETO Juge :** Bourdonnement monotone `220/440 Hz` ennuyeux et inaudible sur téléphone (`11.3 %` dans `300 Hz–4 kHz`). | Mono `4.0000 s` (`176 400` samples), sinusoïdes statiques, peak `-1.80 dBFS`. |

---

## Table Récapitulative des Clés Audio (F07)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut (Retenu/Rejeté) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `Juice_GaugeFull` | `SFX` | `recompense` | `4` | `0.72` | `0.99` | `1.03` | `0.02` | `1.500` | `1` | `nil` | `false` | `F07_Juice_GaugeFull_Retenu.wav` | **Retenu (Nouveau)** |
| `Juice_Activate_R1` | `3D` | `capacite_speciale` | `4` | `0.80` | `0.97` | `1.05` | `0.03` | `0.250` | `2` | `Plot60` | `false` | `F07_Juice_Activate_R1_Rejete.wav` | Rejeté (Veto R1) |
| `Juice_Activate` | `3D` | `capacite_speciale` | `4` | `0.78` | `0.97` | `1.05` | `0.03` | `0.250` | `2` | `Plot60` | `false` | `F07_Juice_Activate_R2_Retenu.wav` | **Retenu (R2 / Fix VFXManager:3430)** |
| `Juice_Loop4s_R1` | `3D` | `capacite_speciale` | `3` | `0.56` | `1.00` | `1.00` | `0.00` | `0.500` | `1` | `Plot60` | `true` | `F07_Juice_Loop4s_A_Rejete.wav` | Rejeté (Veto R1) |
| `Juice_Loop4s` | `3D` | `capacite_speciale` | `3` | `0.56` | `1.00` | `1.00` | `0.00` | `0.500` | `1` | `Plot60` | `true` | `F07_Juice_Loop4s_R2_Retenu.wav` | **Retenu (R2 / Exact 4.000 s)** |
| `Juice_End` | `3D` | `capacite_speciale` | `3` | `0.62` | `0.97` | `1.03` | `0.02` | `0.250` | `2` | `Plot60` | `false` | `F07_Juice_End_Retenu.wav` | **Retenu (Nouveau)** |
