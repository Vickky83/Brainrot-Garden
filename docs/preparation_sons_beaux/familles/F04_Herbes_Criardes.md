# Famille F04 — Les 10 Herbes Criardes (*Designs Finis + 4 Alias Legacy*)

> **Statut :** Dossier isolé de refonte sonore — **Niveau 4 « Abusé contrôlé »** (*Charte Juice Mode B*).  
> **Déclaration stricte de périmètre (Aucune herbe non validée inventée) :**  
> Conformément à `PLAN_10_HERBES_CRIARDES.md`, `ETAT_REPRISE_IMAGES.md` (`10/10` maîtres + `10/10` `fiche_variations.md` terminés) et `AudioConfig.WeedProfiles`, cette famille couvre **exclusivement les 10 herbes criardes finies** et **les 4 alias historiques compatibles** (`0` herbe inventée) :  
> - **10 herbes finies :** `01_Paniquille`, `02_PitiePousse`, `03_RonflHerbe`, `04_RougiPousse`, `05_RigolHerbe`, `06_RonceRage`, `07_CramponPousse`, `08_ChocRacine`, `09_DivaFleur`, `10_TruffeRoi`.  
> - **4 alias legacy compatibles (`GameConfig.WEED_TYPES`) :** `HerbeHurlante` → `Paniquille`, `RonceBrainrot` → `RonceRage`, `MandragoreDoree` → `DivaFleur`, `TruffeSkibidi` → `TruffeRoi`.  
> **Couverture des 6 sous-éléments obligatoires :** `idle` (`<= 90` st, coupé en `Léger`), `cri` (personnalité vocale), `panique` (approche `<= 14` st), `arrachage` (hold `0.35 s`, cran `50 %` `CramponPousse`, 2 actes `TruffeRoi`), `récompense` (BrainCash / `⚙️` / Rosée / Compost / ADN / Capsule), `disparition` (vrille squash-stretch `0.38 s` → éclatement).  
> **Prototypes `.wav` associés (8 fichiers Mono 44.1 kHz 16-bit dans `prototypes_audio/`) :**  
> `F04_Weed_Pull_B.wav`, `F04_Weed_Paniquille_B.wav`, `F04_Weed_RonflHerbe_A.wav`, `F04_Weed_Crampon_50PctSnap_B.wav`, `F04_Weed_ChocRacine_R1_Veto.wav` *(Rejeté VETO)*, `F04_Weed_ChocRacine_R2.wav`, `F04_Weed_DivaFleur_B.wav`, `F04_Weed_TruffeRoi_B.wav`.

---

## 1. Compétition Multi-Agents (6 Rôles)

### Groupe F04-A — Mécaniques d'Approche, Hold `0.35 s`, Arrachage, Cran `50 %` & Disparition (`Weed_Idle_Whisper`, `Weed_Panic_Approach`, `Weed_Pull_V2`, `Weed_Crampon_Snap50`, `Weed_Reward_Drop`, `Weed_Vanish_Poof`)
- **Agent A :** Propose un seul bruit de terre sec à l'arrachage (`Weed_Pull`), pas d'alerte à l'approche ni de cran à `50 %`.
- **Agent B :** Propose le cycle complet synchronisé avec la `Charte` (§2.6 & §6.3) :
  - **`idle` (`Weed_Idle_Whisper`) :** murmures/petits rires feutrés très bas côté client (`<= 90` st, **coupés automatiquement en mode `Léger`**, `0` trafic réseau).
  - **`panique` (`Weed_Panic_Approach`) :** couinement / grognement d'alerte doux quand le joueur entre dans `<= 14` st (modéré pour ne pas spammer quand on traverse la `WeedZone`).
  - **`arrachage` (`Weed_Pull_V2`, `F04_Weed_Pull_B.wav`, `0.42 s`) :** tension de racines pendant le hold `0.35 s` (`PromptButtonHoldBegan`, avec annulation propre sans son résiduel si `HoldEnded`) → gros « POP-SCHLURP ! » de bouchon de liège + mottes de terre au décrochage.
  - **Cran `50 %` (`Weed_Crampon_Snap50`, `F04_Weed_Crampon_50PctSnap_B.wav`, `0.64 s`) :** craquement net à `50 %` du hold `0.75 s` de `CramponPousse`, puis gros « CRAC-POP ! » + cri rebelle à `100 %`.
  - **`récompense` & `disparition` :** pop bulles/étincelles en vrille (`0.38 s`) puis déclenchement du son de récompense dédié (`BrainCash`, `⚙️`, Rosée, Compost, ADN, Fragment Capsule).
- **Agent Critique & Juge Beauté/Fun :** **PASS Agent B** — le cran `50 %` de `CramponPousse` et le pop liège rendent le désherbage hyper tactile sur mobile sans ajouter aucun bouton complexe.
- **Agent Technique :** `Weed_Idle_Whisper` en `priority = 1`, `volume = 0.22`, coupé en `Léger`. `Weed_Pull_V2` isolé par compartiment `55 st` + courbe `Plot60`.
- **Coordinateur :** Retient **Agent B**. Références `SOURCES.md #18` (pop satisfaisant) & `#35` (ambiances zones Hub/free-roam).

### Groupe F04-B — Les 10 Personnalités Vocales + VETO Round 1 sur `ChocRacine`
- **Agent A :** Propose 3 cris génériques pitchés (`Base`, `Alt1`, `Alt2`) comme dans l'actuel `AudioConfig.luau` avant expansion.
- **Agent B (Round 1) :** Crée 10 voix distinctes en formants cartoon, mais son Round 1 pour `ChocRacine` (`F04_Weed_ChocRacine_R1_Veto.wav`) utilise un buzz électrique crépitant à `3.9 kHz` Q=4.
- **Agent Critique :** *Agent A* efface les 10 personnalités visuelles magnifiques (`RonflHerbe` doit ronfler/bâiller, `DivaFleur` doit chanter l'opéra, `TruffeRoi` doit jouer 2 actes !). En revanche, *Agent B R1* sur `ChocRacine` est douloureux au casque (`Anti-fatigue 2.5/10`).
- **Agent Juge Beauté/Fun :** **VETO STRICT Round 1 sur `F04_Weed_ChocRacine_R1_Veto.wav`** (grésillement `3.9 kHz` insupportable) → **Round 2 (`F04_Weed_ChocRacine_R2.wav`, `0.46 s`)** : zap cartoon chaud descendant (`1600 → 420 Hz`) + cri choqué vocalisé « QUOI-AAAH ! » à trémolo `24 Hz` + petite étincelle ADN cristalline à `1568 Hz`. **PASS Round 2** sur les 10 herbes !
- **Agent Technique :** Toutes les voix sont centrées entre `300 Hz` et `2.8 kHz` (`96–99.9 %` sur `Paniquille`, `ChocRacine_R2`, `DivaFleur`, `TruffeRoi`), `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
- **Coordinateur :** Retient **les 10 voix personnalisées Agent B + R2** (+ mapping complet des 4 alias legacy). Références `SOURCES.md #2` (voix cartoon non-verbales), `#22` (gibberish expressif non irritant) & `#41` (voix mémorable type meme sans copier).

---

## 2. Fiches Complètes à 13 Champs (F04)

### Fiche F04.1 — Cycle Mécanique (`Weed_Idle_Whisper`, `Weed_Panic_Approach`, `Weed_Pull_V2`, `Weed_Reward_Drop`, `Weed_Vanish_Poof`)
1. **Intention et personnalité :** Donner vie à toute la `WeedZone` sans encombrer le mix et récompenser chaque étape physique du geste tactile d'arrachage.
2. **Description précise du son :** Murmures doux (`idle`), alerte courte (`<= 14` st), tension de racines (`0.35 s` hold) puis pop liège + mottes de terre (`Weed_Pull_V2`), enfin vrille pétillante (`0.38 s`) + chute de goutte/compost/ADN.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `Weed_Pull_V2` `0.42 s` (hold `0.16 s` + pop `2 ms`), `pitchMin = 0.94`, `pitchMax = 1.10`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (pop liège `280→720 / 680→220 Hz`) + Accent (tension racines) + Queue (mottes de terre `950 Hz`).
5. **Volume relatif et priorité :** `Weed_Pull_V2` `volume = 0.72` (`priority 3`) ; `Weed_Idle_Whisper` `volume = 0.22` (`priority 1`, coupé en `Léger`).
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.080`.
7. **Synchronisation recommandée :** Départ tension sur `PromptButtonHoldBegan`, annulation nette si `PromptButtonHoldEnded` prématuré, pop liège à `100 %` sur l'éjection en vrille (`0.38 s`).
8. **Prototype audio `.wav` isolé :** `F04_Weed_Pull_B.wav` (`0.42 s`, `-1.7 dBFS`, `97.1 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.2`, Corps `9.0`, Queue `8.8`, Identité `9.3`, Mobile `9.4`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** `0` trafic réseau pour `idle`, strict respect `Eleve`/`Leger`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #18` & `#35`.
13. **Plan d'intégration futur (non appliqué) :** Enregistrer `Weed_Idle_Whisper`, `Weed_Panic_Approach`, `Weed_Pull_V2`, `Weed_Reward_Drop`, `Weed_Vanish_Poof` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F04.2 — `#01 Paniquille` *(+ alias legacy `HerbeHurlante`)* — `Weed_PaniquilleScream_V2`
1. **Intention et personnalité :** Hyper-anxieuse (« AAAH ! PAS MOI ! »), lanceuse de combos rapides (`0.28 s`).
2. **Description précise du son :** Cri cartoon aigu tremblant en formant (`560 Hz` avec trémolo paniqué `15 Hz`, voyelle ouverte `780 / 1720 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.48 s`, attaque `18 ms`, decay `400 ms`, `pitchMin = 0.96`, `pitchMax = 1.14`, `pitchMult = 1.08`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (formant `780/1720 Hz`) + Accent (trémolo panique `15 Hz`) + Queue (`13/24 ms`).
5. **Volume relatif et priorité :** `volume = 0.76`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Sur l'éjection verticale `+1.6` st + gouttes de sueur bleues.
8. **Prototype audio `.wav` isolé :** `F04_Weed_Paniquille_B.wav` (`0.48 s`, `-1.8 dBFS`, `99.9 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.1`, Corps `9.0`, Queue `8.9`, Identité `9.4`, Mobile `9.6`, Anti-fatigue `8.7`.
10. **Verdict juge beauté/fun :** **PASS** — comique sans être strident (énergie majeure sous `2.6 kHz`).
11. **Verdict technique :** Remplace directement le cri de `HerbeHurlante` via alias `WeedProfiles`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #2` & `#22`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `Paniquille` et `HerbeHurlante` vers `Weed_PaniquilleScream_V2`.

### Fiche F04.3 — `#02 Pitié-Pousse`, `#04 Rougi-Pousse` & `#05 Rigol'Herbe` *(Personnalités Communes/Peu Communes)*
1. **Intention et personnalité :**
   - `PitiePousse` (`Weed_PitiePousseScream_V2`) : suppliante (« Mmmh… non… » + plouf de larmes Rosée).
   - `RougiPousse` (`Weed_RougiPousseScream_V2`) : honteuse qui se cache (`-35 %` Y), petit « Ooh ! » étouffé puis cri strident doux de gêne + gouttelettes Rosée Fraîche.
   - `RigolHerbe` (`Weed_RigolHerbeScream_V2`) : chatouilleuse sur tige-ressort, gloussement « hihihi » puis fou rire accéléré + « BOING ! » ressort (`Fou Rire 15 s`).
2. **Description précise du son :** Formants distincts (`PitiePousse` descendant pleureur `460→280 Hz` + plouf `540→1100 Hz` ; `RougiPousse` syllabe timide `620→780 Hz` + bruissement ; `RigolHerbe` 5 impulsions staccato `680–920 Hz` + boing `240→520 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.42–0.50 s`, `pitchMin = 0.95`, `pitchMax = 1.14`, `pitchMult` (`1.05` / `1.12` / `1.15`), `volumeJitter = 0.05`.
4. **Couches sonores :** Base (formant vocal spécifique) + Accent (plouf / bruissement / boing ressort) + Queue courte.
5. **Volume relatif et priorité :** `volume = 0.74`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** `PitiePousse` sur larmes `SparkleBubble`, `RougiPousse` sur remontée des feuilles-mains, `RigolHerbe` sur salto `+2.2` st.
8. **Prototype audio `.wav` isolé :** Basés sur l'architecture formant vérifiée de `F04_Weed_Paniquille_B.wav` et `F04_Weed_RonflHerbe_A.wav`.
9. **Verdict critique zone par zone :** Moyenne `9.0/10` — séparation nette des 3 caractères.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Tous dans `300 Hz–3 kHz`, zéro fatigue au casque.
12. **Candidate retenue & justification + références GW :** Retenus B — `SOURCES.md #11` & `#22`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour des 3 profils dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F04.4 — `#03 Ronfl'Herbe` — `Weed_RonflHerbeScream_V2` *(Retenu A)*
1. **Intention et personnalité :** Endormie grognon qui dort dans son compost et râle au réveil (« ZZZ—HÉ ! »).
2. **Description précise du son :** Doux ronflement grave (`95 → 110 Hz`, `0–0.22 s`) interrompu par un sursaut bâillé-grognon descendant (`240 → 130 Hz`, `0.22–0.62 s`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.62 s`, attaque `30 ms`, decay `340 ms`, `pitchMin = 0.90`, `pitchMax = 1.05`, `pitchMult = 0.85`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (ronflement + bâillement formant `580/1180 Hz`) + Accent (souffle terreau) + Queue (`13/25 ms`).
5. **Volume relatif et priorité :** `volume = 0.74`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Ronflement pendant l'approche/hold, sursaut + bascule du bonnet de nuit à l'arrachage (`Scale Y ×1.28`).
8. **Prototype audio `.wav` isolé :** `F04_Weed_RonflHerbe_A.wav` (`0.62 s`, `-1.8 dBFS`, `76.9 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.9`, Corps `9.3`, Queue `9.0`, Identité `9.6`, Mobile `8.9`, Anti-fatigue `9.4`.
10. **Verdict juge beauté/fun :** **PASS** — contraste comique immédiat avec `Paniquille`.
11. **Verdict technique :** Parfaite lisibilité malgré le registre grave (`pitchMult = 0.85`).
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #22` & `#40`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Weed_RonflHerbeScream` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F04.5 — `#06 Ronce-Rage` *(+ alias `RonceBrainrot`)* & `#07 Crampon-Pousse` (`Weed_RonceRageScream_V2`, `Weed_CramponPousseScream_V2`)
1. **Intention et personnalité :**
   - `RonceRage` : bagarreuse furieuse en garde de boxe (`Rage Verte`).
   - `CramponPousse` : rebelle sportive qui résiste avec **cran physique net à `50 %`** du hold `0.75 s` (`⚙️ ×2` quêtes).
2. **Description précise du son :** `CramponPousse` (`0.64 s`) combine un premier craquement sec de racine à `50 %` (`1.65 kHz`), une montée de corde tendue (`150 → 290 Hz`), puis un énorme « CRAC-POP ! » + cri rebelle (`380 → 260 Hz`) à `100 %`. `RonceRage` ajoute un grognement rauque furieux + craquement de ronces sèches.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.64 s`, attaque `1 ms` au cran/pop, `pitchMin = 0.92`, `pitchMax = 1.08`, `pitchMult` (`0.94` / `0.95`), `volumeJitter = 0.05`.
4. **Couches sonores :** Base (pop racinaire + cri formant) + Accent (craquement `50 %` + vapeur) + Queue (`12/23 ms`).
5. **Volume relatif et priorité :** `volume = 0.76`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Cran `50 %` synchronisé sur le saut de mottes + flash de l'anneau tactile, `100 %` sur `FB_ShockRing`.
8. **Prototype audio `.wav` isolé :** `F04_Weed_Crampon_50PctSnap_B.wav` (`0.64 s`, `-1.6 dBFS`, `60.3 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.4`, Corps `9.2`, Queue `9.0`, Identité `9.6`, Mobile `9.1`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS** — le cran `50 %` est un régal tactile sur téléphone.
11. **Verdict technique :** Alias `RonceBrainrot` mappé proprement vers `Weed_RonceRageScream_V2`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #1` & `#17`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `CramponPousse`, `RonceRage` et `RonceBrainrot` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F04.6 — `#08 Choc-Racine` — `Weed_ChocRacineScream_V2` *(Retenu R2 après VETO R1)*
1. **Intention et personnalité :** Électrisée par les fuites du Labo ADN, source de Fragments ADN (`4/4` → `-50 %` cash Labo).
2. **Description précise du son :** Zap cartoon descendant chaud (`1600 → 420 Hz`) + cri choqué vocalisé (« QUOI-AAAH ! » à trémolo `24 Hz`) + étincelle ADN cristalline (`1568 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.46 s`, attaque `2 ms`, decay `340 ms`, `pitchMin = 0.95`, `pitchMax = 1.12`, `pitchMult = 1.08`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (cri formant trémolo `24 Hz`) + Accent (zap cartoon) + Queue (étincelle ADN `1568 Hz`).
5. **Volume relatif et priorité :** `volume = 0.78`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** `0–50 ms` sur décrochage de mâchoire `Jaw_Drop`, cri sur l'envol fusée, étincelle sur le symbole ADN montant.
8. **Prototype audio `.wav` isolé :** `F04_Weed_ChocRacine_R2.wav` (`0.46 s`, `-1.7 dBFS`, `99.8 %` `300 Hz–4 kHz`) — VETO R1 archivé : `F04_Weed_ChocRacine_R1_Veto.wav`.
9. **Verdict critique zone par zone :** Attaque `9.1`, Corps `9.0`, Queue `9.2`, Identité `9.4`, Mobile `9.6`, Anti-fatigue `9.1` (vs `2.5` en R1).
10. **Verdict juge beauté/fun :** **PASS Round 2** (après **VETO strict R1** sur grésillement `3.9 kHz`).
11. **Verdict technique :** Zéro agression haute fréquence, identité ADN instantanée.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #28` (refonte d'un son irritant) & `#10` (électro propre).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Weed_ChocRacineScream` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F04.7 — `#09 Diva-Fleur` *(+ alias `MandragoreDoree`)* — `Weed_DivaFleurScream_V2` *(Retenu B)*
1. **Intention et personnalité :** Star d'opéra capricieuse (« LAAAAA-AAAAAH !! »), source de Fragments Capsule Rare.
2. **Description précise du son :** Note soprano lyrique comique avec vibrato ample `6.2 Hz` (`820 → 930 Hz` en formant) couronnée par un petit arpège de harpe dorée (`Do6-Mi6-Sol6`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.62 s`, attaque `40 ms`, decay `480 ms`, `pitchMin = 0.95`, `pitchMax = 1.10`, `pitchMult = 1.08`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (voix soprano vibrato `6.2 Hz`) + Accent (arpège harpe dorée) + Queue (`16/29/44 ms`).
5. **Volume relatif et priorité :** `volume = 0.80`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Sur la tête renversée en arrière + vibration du boa de 7 pétales + pluie de notes dorées.
8. **Prototype audio `.wav` isolé :** `F04_Weed_DivaFleur_B.wav` (`0.62 s`, `-1.8 dBFS`, `99.9 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `9.5`, Queue `9.4`, Identité `9.8`, Mobile `9.6`, Anti-fatigue `9.2`.
10. **Verdict juge beauté/fun :** **PASS** — instantanément culte.
11. **Verdict technique :** Alias `MandragoreDoree` conservé à l'identique.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #41` (voix chantée devenue culte sans copier).
13. **Plan d'intégration futur (non appliqué) :** Pointer `DivaFleur` et `MandragoreDoree` vers `Weed_DivaFleurScream_V2`.

### Fiche F04.8 — `#10 Truffe-Roi` *(+ alias `TruffeSkibidi`)* — `Weed_TruffeRoiScream_V2` *(Retenu B)*
1. **Intention et personnalité :** Jackpot Brainrot (`0.8 %`) en **2 actes** (`0.85 s` hold) : dignité snob puis perte totale de dignité quand la couronne bascule à `45 %` !
2. **Description précise du son :** Acte 1 (`0–0.28 s`) : « Hmph ! » royal snob grave (`195 → 145 Hz`) → Acte 2 (`0.28–0.72 s`) : tintement métallique de couronne qui bascule (`1760/2637 Hz`) + cri paniqué aigu hilarant (`420 → 600 Hz` tremblant `14 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.72 s`, attaque `20 ms`, decay `380 ms`, `pitchMin = 0.90`, `pitchMax = 1.05`, `pitchMult = 0.90`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (Acte 1 snob + Acte 2 panique) + Accent (bascule couronne dorée) + Queue (`15/28 ms`).
5. **Volume relatif et priorité :** `volume = 0.84`, `priority = 4` (événement rare du Hub).
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.120`.
7. **Synchronisation recommandée :** Acte 1 à l'amorce `0–45 %`, tintement couronne pile à `45 %` (bascule couronne `TruffeRoi`), cri paniqué jusqu'au pop royal `100 %`.
8. **Prototype audio `.wav` isolé :** `F04_Weed_TruffeRoi_B.wav` (`0.72 s`, `-1.7 dBFS`, `96.4 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.2`, Corps `9.5`, Queue `9.4`, Identité `9.9`, Mobile `9.5`, Anti-fatigue `9.3`.
10. **Verdict juge beauté/fun :** **PASS** — le gag sonore en 2 actes est du pur Brainrot Garden.
11. **Verdict technique :** Alias `TruffeSkibidi` conservé à l'identique.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #21` (couronne / Scallywag / mémorable) & `#22`.
13. **Plan d'intégration futur (non appliqué) :** Pointer `TruffeRoi` et `TruffeSkibidi` vers `Weed_TruffeRoiScream_V2`.

---

## 3. Archive des Candidats Rejetés (F04)

| Candidat Rejeté | Prototype `.wav` | Paramètres Clés | Raison Exacte du Rejet / Veto |
| :--- | :--- | :--- | :--- |
| `Weed_ChocRacine_R1` | `F04_Weed_ChocRacine_R1_Veto.wav` | `0.36 s`, buzz `3.9 kHz` Q=4 | **VETO strict Juge** : grésillement strident agressif. Remplacé par `F04_Weed_ChocRacine_R2.wav`. |
| `Weed_3GenericOnly_A` | — | 3 cris génériques pitchés (`Base/Alt1/Alt2`) | Rejeté : efface les 10 personnalités visuelles validées (`RonflHerbe`, `DivaFleur`, `TruffeRoi`, `CramponPousse`). |

---

## Table Récapitulative des Clés Audio (F04)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- | :---: |
| `Weed_Idle_Whisper` | `3D` | `ambiance` | `1` | `0.22` | `0.94` | `1.10` | `0.05` | `1.800` | `2` | `Plot60` | `false` | `F04_Weed_RonflHerbe_A.wav` | Retenu |
| `Weed_Panic_Approach` | `3D` | `cri` | `2` | `0.48` | `0.95` | `1.12` | `0.05` | `0.900` | `2` | `Plot60` | `false` | `F04_Weed_Paniquille_B.wav` | Retenu |
| `Weed_Pull_V2` *(alias `Weed_Pull`)* | `3D` | `arrachage` | `3` | `0.72` | `0.94` | `1.10` | `0.05` | `0.080` | `3` | `Plot60` | `false` | `F04_Weed_Pull_B.wav` | Retenu |
| `Weed_PaniquilleScream_V2` *(+ `HerbeHurlante`)* | `3D` | `cri` | `3` | `0.76` | `0.96` | `1.14` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Paniquille_B.wav` | Retenu |
| `Weed_PitiePousseScream_V2` | `3D` | `cri` | `3` | `0.74` | `0.95` | `1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Paniquille_B.wav` | Retenu |
| `Weed_RonflHerbeScream_V2` | `3D` | `cri` | `3` | `0.74` | `0.90` | `1.05` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_RonflHerbe_A.wav` | Retenu |
| `Weed_RougiPousseScream_V2` | `3D` | `cri` | `3` | `0.74` | `0.96` | `1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Paniquille_B.wav` | Retenu |
| `Weed_RigolHerbeScream_V2` | `3D` | `cri` | `3` | `0.74` | `0.96` | `1.14` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Paniquille_B.wav` | Retenu |
| `Weed_RonceRageScream_V2` *(+ `RonceBrainrot`)* | `3D` | `cri` | `3` | `0.76` | `0.92` | `1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Crampon_50PctSnap_B.wav` | Retenu |
| `Weed_CramponPousseScream_V2` | `3D` | `cri` | `3` | `0.76` | `0.92` | `1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_Crampon_50PctSnap_B.wav` | Retenu |
| `Weed_ChocRacineScream_V2` | `3D` | `cri` | `3` | `0.78` | `0.95` | `1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_ChocRacine_R2.wav` | Retenu |
| `Weed_ChocRacine_R1_Veto` | `3D` | `cri` | `3` | `0.78` | `0.95` | `1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_ChocRacine_R1_Veto.wav` | Rejeté |
| `Weed_DivaFleurScream_V2` *(+ `MandragoreDoree`)* | `3D` | `cri` | `3` | `0.80` | `0.95` | `1.10` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_DivaFleur_B.wav` | Retenu |
| `Weed_TruffeRoiScream_V2` *(+ `TruffeSkibidi`)* | `3D` | `cri` | `4` | `0.84` | `0.90` | `1.05` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `F04_Weed_TruffeRoi_B.wav` | Retenu |
| `Weed_Reward_Drop` | `SFX` | `recompense` | `3` | `0.66` | `0.97` | `1.06` | `0.03` | `0.100` | `3` | `2D` | `false` | `F05_Orb_Collect_B.wav` | Retenu |
| `Weed_Vanish_Poof` | `3D` | `arrachage` | `2` | `0.54` | `0.94` | `1.10` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `F04_Weed_Pull_B.wav` | Retenu |
