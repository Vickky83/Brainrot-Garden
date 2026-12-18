# 09 — Risques Identifiés & Points à Trancher par Victoria

> Ce document récapitule les **compromis artistiques/techniques** observés durant l'audit et la **checklist de validation Oui / Non / Choix** à trancher avant toute future intégration.

---

## 1. Analyse des Risques & Compromis Techniques

| # | Risque Identifié | Probabilité / Impact | Mesure de Mitigation Déjà Prévue |
| :-: | :--- | :---: | :--- |
| **1** | **Saturation du pool `MAX_3D_VOICES = 24` lors d'une vague Boss sous Coup de Jus `4 s` (`×2.2` cadence)** | Moyenne / Élevée | Priorités strictes `1..4` (`Boss` & `Juice_Activate` en `4`, tirs normaux en `2`, éléments/pas/murmures en `1`), `minIntervalSec`, frein à `activePoolCount >= 18` et coupure automatique du 2e coup `DoubleSnap` à `>= 16`. |
| **2** | **Boucle `Juice_Loop4s` qui reste coincée si la plante est vendue/mangée ou si la vague finit avant `4.0 s`** (`SOURCES.md #44`) | Faible / Critique UX | `Trove` dédié par plante + jeton monotone `generation` + écoute `AncestryChanged` + appel systématique `StopAllJuiceBoostLoops` sur `WaveCleared` et `GameOver`. |
| **3** | **Fatigue auditive sur mobile ou casque à cause de la plage `2.5–5 kHz`** | Maîtrisée (`<= 8.3 %` sauf 1 gag) | Tous les prototypes stridents R1 (`Piment_R1`, `ChocRacine_R1`, `Lab_Explode_R1`, `UI_Error_R1`, `Crystal_R1`) ont reçu un **VETO strict** et été refaits sous `2.4 %` dans `2.5–5 kHz`. |
| **4** | **Troncature ou clic lors de la découpe `.wav → .ogg` des séquences groupées** (`F06_Lab_Graft_Sequence` et `F09_Wave_Start_Cleared`) | Faible / Moyenne | Lors de l'encodage `.ogg`, appliquer un fade-in/out de `10 ms` aux points de coupe exacts (ou régénérer les 4 sous-clips séparément depuis `synth_batch_2`). |
| **5** | **Délai d'upload Open Cloud & modération Roblox sur les cris d'herbes** | Faible / Moyenne | `100 %` synthèse procédurale sans paroles compréhensibles (`0` mot réel, `0` sample protégé) ; `fallbackKey` immédiat garanti si un asset met du temps à être validé. |

---

## 2. Checklist Décisionnelle pour Victoria (Oui / Non / Choix)

Cochez ou annotez vos choix ci-dessous après écoute de [prototypes_audio/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/) :

1. **Direction Artistique Globale (Niveau 4 « Abusé contrôlé ») :**
   - [ ] **OUI** — Valider le mariage *marimba/bois chaud (UI/Labo/Jardin)* + *effets cartoon expressifs (Combat/Pilotes/Herbes)* + *cristal/eau (Lotus & Frutiger Aero)*.
   - [ ] **AJUSTER** — Préciser si une famille vous semble encore trop sage ou trop forte : `___________________________`

2. **Arbitrage sur les 3 Pistes Clés les Plus Typées :**
   - **`DioneeCroqueuse` (`F02_Pilot_Dionee_Chomp_B.wav`) — Mini-burp punk final à `0.36 s` :**
     - [ ] **OUI**, garder le gag « clac-gulp-burp » (fidèle au style punk).
     - [ ] **NON**, remplacer la finale par un simple claquement sec de feuilles sans burp.
   - **`TruffeRoi` (`F04_Weed_TruffeRoi_B.wav`) — Scène en 2 actes (`Hmph !` snob → couronne qui tombe) :**
     - [ ] **OUI**, valider le gag en 2 actes (`45 %` bascule couronne) et ses `11.8 %` de brillance métal sur la couronne.
     - [ ] **ADOUCIR** la brillance métallique de la couronne de `-3 dB`.
   - **`GameOverUI` (`F09_Game_Over_R2_Retenu.wav`) — Motif empathique + résolution optimiste + musique maintenue à `-8 dB` :**
     - [ ] **OUI**, valider cette approche positive/rétention (au lieu du trombone triste R1).
     - [ ] **CHOIX** : couper complètement la musique sur `GameOverUI` ? `[ ] Non (garder -8 dB)` / `[ ] Oui`.

3. **Volume & Ducking Musical :**
   - [ ] **OUI**, valider le ducking dynamique automatique (`-3.5` à `-6.0 dB` sous `Boss`/`Capsule`/`Labo`/`Wave`, `-8 dB` sous `GameOver`).
   - [ ] **CHOIX** : préférer un ducking plus léger (`-2.5 dB` max) pour entendre davantage la musique pendant les vagues ? `[ ] Garder -4/-6 dB` / `[ ] Alléger à -2.5 dB`.

4. **Thème Optionnel *Frutiger Aero* (`F10`) :**
   - [ ] **OUI**, déployer `F10` dès maintenant sur les météos existantes (`PluieFrutigerAero`, `PluieCristal`, `SoleilFrutiger`) puis sur le Biome `39B` & Skin Labo.
   - [ ] **ATTENDRE** le lancement complet du Biome `39B` avant d'activer `Music_FrutigerAero_Loop` et `Aero_UI_Pop`.

5. **Qualité `Léger` (Téléphones d'entrée de gamme) :**
   - [ ] **OUI**, couper `Zombie_Move_Step` et `Weed_Idle_Whisper` en mode `Léger`, baisser l'ambiance calme à `×0.65`, mais **conserver `Amb_Danger_Layer`** (gameplay).

6. **Feu Vert d'Intégration Future (selon Section `08`) :**
   - [ ] **GO COMPLET** — Convertir en `.ogg`, uploader sur Open Cloud `1707725392` et intégrer dans `Jardin1212` étape par étape.
   - [ ] **GO PARTIEL** — Intégrer d'abord `F07` (correctif `VFXManager:3430`), `F06` (Labo) et `F08` (UI), puis `F01..F05/F09/F10` après ajustements.
   - [ ] **ANNULER / SUPPRIMER** — Exécuter la commande de suppression de [10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md).
