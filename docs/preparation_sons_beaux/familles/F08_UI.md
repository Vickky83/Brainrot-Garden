# Famille F08 — Interface Utilisateur UI (Mobile & Casque Sans Fatigue)

> **Statut :** Proposition isolée de refonte sonore (aucune modification appliquée au jeu)  
> **Cible sensorielle :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)** avec tolérance zéro aux pics agressifs sur téléphone ou casque  
> **Bus principal :** `UI` (`MAX_2D_UI_VOICES = 8`, `uiVolume = 0.80` dans `SettingsUI.luau`, `priority = 4`)  
> **Prototypes audio associés (`prototypes_audio/`) :** `F08_UI_Tab_Retenu.wav`, `F08_UI_Click_Retenu.wav`, `F08_UI_Close_Retenu.wav`, `F08_UI_Buy_Retenu.wav`, `F08_UI_Sell_Retenu.wav`, `F08_UI_Error_R1_Rejete.wav`, `F08_UI_Error_R2_Retenu.wav`, `F08_UI_Notify_Soft_Retenu.wav`

---

## 0. Principes d'Ergonomie UI Mobile & Casque

L'interface « GW2 Moderne 2026 » (`HudLayoutController.luau`, `ShopUI.luau`, `QuestsUI.luau`, `CodexUI.luau`, `RetentionUI.luau`, `SettingsUI.luau`) est manipulée des centaines de fois par session, souvent sur haut-parleur téléphone (`800×360`) ou avec des écouteurs.
- **Matière unifiée :** Bois-marimba chaud et céramique douce (cohérent avec le jardin et la pancarte `WoodPlank_GW2`), **jamais** de clics sinusoïdaux « laser » ou d'ondes carrées agressives.
- **Corrections ciblées par rapport à `AudioConfig.luau` / `AudioManager.luau` :**
  1. `UI_Close` : actuellement (`AudioManager.luau:1099`), la fermeture réutilise `UI_Click` avec `{ pitchMult = 0.90 }`. On introduit une clé dédiée `UI_Close` à double note descendante douce.
  2. `UI_Tab` et `Lab_SelectOrgan` partageaient le même `assetId` (`138104035028198`) — désormais bien séparés (`F08_UI_Tab_Retenu.wav` vs `F06_Lab_SelectOrgan_Retenu.wav`).
  3. `UI_QuestDone` et `UI_Reward` partageaient le même `assetId` (`82270513113226`) — on ajoute `UI_Notify_Soft` et on raffine `UI_QuestDone` pour les notifications discrètes (`Toast` non bloquants).

---

## 1. Compétition Multi-Agents — Groupe 8.1 : Navigation & Fermeture (`UI_Tab`, `UI_Click`, `UI_Close`)

### Participants & Déroulé
- **Agent A :** Propose un trio ultra-tactile en bois-bambou/marimba feutré : `UI_Tab` très court (`0.072 s`), `UI_Click` plus plein (`0.10 s`), `UI_Close` descendant (`C5 → G4`, `0.125 s`).
- **Agent B :** Propose des clics numériques « pop-glossy » très brillants (`> 3.5 kHz`) avec une forte réverbération UI.
- **Agent Critique :** Sur un menu dépliable `☰ Menu` ou une grille de boutique, la réverbération UI d'Agent B embourbe les clics rapides (`minIntervalSec = 0.035–0.040`), tandis que les pointes `> 3.5 kHz` deviennent vite pénibles au casque. Agent A est sec, chaud, immédiatement compréhensible même les yeux fermés (`Tab < Click > Close`).
- **Agent Juge Beauté/Fun :** **PASS Agent A** — Rejette Agent B pour fatigue auditive potentielle et préfère réserver le côté « glossy bulle » exclusivement au thème *Frutiger Aero* (`F10`).
- **Agent Technique :** `100 %` (`UI_Tab`), `100 %` (`UI_Click`), `99.8 %` (`UI_Close`) dans la bande `300 Hz–4 kHz` ; dureté `2.5–5 kHz` `<= 1.3 %`.
- **Coordinateur :** Retient **Agent A** pour le trio de base (`UI_Tab`, `UI_Click`, `UI_Close`).

---

### Fiche 8.1A — `UI_Tab` (Hover / Onglet / Menu `☰`)
1. **Intention et personnalité :** Touche plume discrète pour changer d'onglet (`Boutique`, `Codex`, `Quêtes`, `☰ Menu`) sans jamais agacer lors d'un scroll ou tap rapide.
2. **Description précise du son :** Micro-tap bambou feutré sur `G5` (`784 Hz`), net mais rond.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.072 s`, attaque `2 ms`, decay `0.045 s`, pitch `0.97–1.05`, `volumeJitter = 0.03`.
4. **Couches sonores :** Mono-couche `marimba_note(G5)` filtrée `350–3100 Hz`, zéro réverbération longue.
5. **Volume relatif et priorité :** `volume = 0.48`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 3`, `minIntervalSec = 0.040`.
7. **Synchronisation recommandée avec animation / VFX :** Appelé par `AudioManager.PlayUI("Tab")` sur changement d'onglet ou ouverture du tiroir `☰ Menu`.
8. **Prototype audio `.wav` isolé :** `F08_UI_Tab_Retenu.wav` (`Stereo`, `0.0720 s`, `-1.80 dBFS`, `100.0 %` `300 Hz–4 kHz`, `1.3 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Attaque `5/5`, Corps `4.8/5`, Queue propre `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Léger comme une touche de clavier bois haut de gamme.
11. **Verdict technique :** `0` aliasing, `1.3 %` dans `2.5–5 kHz`, sûr au casque à haut volume.
12. **Candidate retenue & justification + références GW :** **Agent A (`F08_UI_Tab_Retenu.wav`)**. Transposition de `SOURCES.md #12` (*Sticker Shop navigation*) et `#34` (*priorisation UI Switch*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `UI_Tab` dans `AudioConfig.luau` (`volume = 0.48`).

### Fiche 8.1B — `UI_Click` (Validation / Bouton Principal)
1. **Intention et personnalité :** Confirmer franchement un choix (`Lancer Vague`, `Équiper`, `Sélectionner graine`) avec chaleur.
2. **Description précise du son :** Tap marimba `D5` épaulé par un micro-éclat céramique doux `D6` (`5 ms` après).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.100 s`, attaque `2 ms`, decay `0.065 s`, pitch `0.96–1.06`, `volumeJitter = 0.03`.
4. **Couches sonores :** Base bois `D5` + micro-accent céramique `D6` (`0.35` gain), passe-bande `280–3400 Hz`.
5. **Volume relatif et priorité :** `volume = 0.54`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 4`, `minIntervalSec = 0.035`.
7. **Synchronisation recommandée avec animation / VFX :** Sur tout bouton CTA et sélection Hotbar (`AudioManager.PlayUI("Click")`).
8. **Prototype audio `.wav` isolé :** `F08_UI_Click_Retenu.wav` (`Stereo`, `0.1000 s`, `-1.80 dBFS`, `100.0 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Attaque `5/5`, Corps `5/5`, Queue `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Plus rond et tactile que l'actuel.
11. **Verdict technique :** `0.0 %` dans `2.5–5 kHz`, `100 %` dans `300 Hz–4 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F08_UI_Click_Retenu.wav`)**. Transposition de `SOURCES.md #5` (*UI tablette confirmation*) et `#12` (*UI enter*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `UI_Click` dans `AudioConfig.luau` (`volume = 0.54`).

### Fiche 8.1C — `UI_Close` (Retour / Fermeture Modale)
1. **Intention et personnalité :** Fermer une fenêtre (`X`, `Fermer`) avec un geste descendant naturel et apaisant.
2. **Description précise du son :** Double note marimba feutrée descendante `C5 → G4` espacée de `32 ms`, filtrée `<= 2.8 kHz`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.125 s`, attaque `2 ms`, decay `0.08 s`, pitch `0.97–1.02`, `volumeJitter = 0.02`.
4. **Couches sonores :** Deux notes marimba douces panoramiquées légèrement `+0.05 → -0.05`.
5. **Volume relatif et priorité :** `volume = 0.50`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.060`.
7. **Synchronisation recommandée avec animation / VFX :** Sur fermeture de panneau (`AudioManager.PlayUI("Close")` & `PlayLab("Close")`, remplace la réutilisation `{ pitchMult = 0.90 }` de `UI_Click`).
8. **Prototype audio `.wav` isolé :** `F08_UI_Close_Retenu.wav` (`Stereo`, `0.1250 s`, `-1.80 dBFS`, `99.8 %` `300 Hz–4 kHz`, `0.0 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Clarté du geste « retour » `5/5`, Douceur `5/5`, Mobile `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Plus expressif qu'un simple clic baissé de 10 %.
11. **Verdict technique :** Zéro agressivité, léger, `maxConcurrent = 2`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F08_UI_Close_Retenu.wav`)**. Transposition de `SOURCES.md #12` (*UI_CardStore back*) : distinction claire entre validation montante et retour descendant.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `UI_Close` dans `AudioConfig.luau` et pointer `AudioManager.PlayUI("Close")` et `PlayLab("Close")` sur `"UI_Close"`.

---

## 2. Compétition Multi-Agents — Groupe 8.2 : Économie (`UI_Buy`, `UI_Sell`)

### Fiche 8.2A — `UI_Buy` (Achat Boutique / Amélioration Parcelle)
1. **Intention et personnalité :** Célébrer l'investissement dans son armée (achat graine, palier parcelle, boutique) comme une récompense immédiate.
2. **Description précise du son :** Deux tintements de pièces céramiques-verre (`C6 → E6`) qui enchaînent sur une triade marimba enjouée `C5–E5–G5`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.44 s`, attaque `2 ms`, decay `0.26 s`, pitch `0.98–1.04`, `volumeJitter = 0.02`.
4. **Couches sonores :** Pièces cristallines stéréo (`-0.18 / +0.18`, sans stridence) + corps marimba jardin (`C5–E5–G5`) + réverb courte `12 %`.
5. **Volume relatif et priorité :** `volume = 0.68`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.080`.
7. **Synchronisation recommandée avec animation / VFX :** Sur confirmation serveur d'achat dans `ShopUI.luau` / `PlotInteraction.luau` (`AudioManager.PlayUI("Buy")`).
8. **Prototype audio `.wav` isolé :** `F08_UI_Buy_Retenu.wav` (`Stereo`, `0.4400 s`, `-1.80 dBFS`, `100.0 %` `300 Hz–4 kHz`, `1.3 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Joie d'achat `5/5`, Matière pièces + bois `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Donne le sourire à chaque achat sans sonner comme une caisse enregistreuse métallique criarde.
11. **Verdict technique :** `1.3 %` dans `2.5–5 kHz`, fade-out `30 ms` propre.
12. **Candidate retenue & justification + références GW :** **Agent B modéré (`F08_UI_Buy_Retenu.wav`)**. Transposition de `SOURCES.md #12` (*Sticker Shop coins added*) et `#18` (*satisfaction pièces gagnées*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `UI_Buy` dans `AudioConfig.luau`.

### Fiche 8.2B — `UI_Sell` (Vente / Recyclage Graine en `+1 ⚙️`)
1. **Intention et personnalité :** Souligner l'action utile de recyclage (transformer un doublon en pièce/organe) avec légèreté.
2. **Description précise du son :** Doux bruissement de feuille recyclée (`600–2500 Hz`) suivi d'un rebond marimba `A4` et d'une pièce claire `A5`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.36 s`, attaque `3 ms`, decay `0.22 s`, pitch `0.97–1.05`, `volumeJitter = 0.03`.
4. **Couches sonores :** Bruit organique filtré `-0.25` + marimba `A4` + carillon pièce `A5` `+0.22`, réverb `10 %`.
5. **Volume relatif et priorité :** `volume = 0.64`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.080`.
7. **Synchronisation recommandée avec animation / VFX :** Appelé par `AudioManager.PlayUI("Sell")` et `PlayLab("Recycle")` (recyclage graine custom → `+1 ⚙️`).
8. **Prototype audio `.wav` isolé :** `F08_UI_Sell_Retenu.wav` (`Stereo`, `0.3600 s`, `-1.80 dBFS`, `99.9 %` `300 Hz–4 kHz`, `0.3 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Clarté geste recyclage `4.9/5`, Douceur `5/5`, Mobile `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Bien distinct de `UI_Buy` tout en restant positif.
11. **Verdict technique :** `0.3 %` dans `2.5–5 kHz`, `99.9 %` mobile.
12. **Candidate retenue & justification + références GW :** **Agent A (`F08_UI_Sell_Retenu.wav`)**. Transposition de `SOURCES.md #12` (*Sticker Shop*) : geste économique rapide sans ambiguïté avec l'achat.
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `UI_Sell` dans `AudioConfig.luau`.

---

## 3. Compétition Multi-Agents — Groupe 8.3 : Erreur Non Punitive (`UI_Error`)

### Participants & Déroulé
- **Agent B (Round 1) :** Propose un buzzer classique type jeu télévisé (`F08_UI_Error_R1_Rejete.wav`, onde carrée `240 Hz + 3.1 kHz`).
- **Agent Critique :** **Rejet immédiat sur critique technique et UX !** `28.4 %` d'énergie dure dans `2.5–5 kHz`, sonorité agressive et punitive quand un enfant ou joueur mobile tape sur une case sans avoir assez de BrainCash.
- **Agent Juge Beauté/Fun :** **VETO STRICT sur Agent B R1 (`F08_UI_Error_R1_Rejete.wav`)** ! *Verdict :* « On ne veut pas gronder le joueur à chaque tap manqué ! Je veux un **double toc feutré en bois/caoutchouc** : on comprend tout de suite "pas possible", mais sans stress ni mal de tête. »
- **Agent A (Round 2 retenu) :** `F08_UI_Error_R2_Retenu.wav` — double toc marimba feutré `G4 → Eb4` filtré strictement à `220–2200 Hz` (`0.0 %` dans `2.5–5 kHz`!).

---

### Fiche 8.3 — `UI_Error` (Round 2 Retenu)
1. **Intention et personnalité :** Informer gentiment qu'une action est bloquée (`Pas assez de $`, `Parcelle pleine`) sans casser l'ambiance positive du jeu.
2. **Description précise du son :** Double tap bois mat descendant (`G4 → Eb4`, intervalle `85 ms`), rond et court.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.26 s`, attaque `2 ms`, decay `0.15 s`, pitch `0.97–1.03`, `volumeJitter = 0.02`.
4. **Couches sonores :** Deux notes marimba chaudes filtrées `220–2200 Hz`, panoramique `-0.08 → +0.08`.
5. **Volume relatif et priorité :** `volume = 0.56`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.120` (empêche le mitraillage sonore si on tape 5 fois vite).
7. **Synchronisation recommandée avec animation / VFX :** Appelé par `AudioManager.PlayUI("Error")` et les toasts `⚠️ / ❌ / 💸` (`VisualFXController.luau:1581`).
8. **Prototype audio `.wav` isolé :** `F08_UI_Error_R2_Retenu.wav` (`Stereo`, `0.2600 s`, `-1.80 dBFS`, `96.3 %` `300 Hz–4 kHz`, **`0.0 %` `2.5–5 kHz`**). *(Rejeté R1 : `F08_UI_Error_R1_Rejete.wav`)*
9. **Verdict critique zone par zone :** Douceur casque `5/5`, Compréhension `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **VETO R1 → PASS R2** — Zéro agressivité, 100 % cohérent avec l'univers bois-jardin.
11. **Verdict technique :** Chute totale des harmoniques dures (`28.4 %` R1 → `0.0 %` R2) tout en passant de `38.4 %` à `96.3 %` de lisibilité sur haut-parleur mobile !
12. **Candidate retenue & justification + références GW :** **Agent A R2 (`F08_UI_Error_R2_Retenu.wav`)**. Transposition de `SOURCES.md #22` (*éviter les sons irritants*) et `#36` (*BFN negative UI cue clair mais propre*).
13. **Plan d'intégration futur (non appliqué) :** Mettre à jour `UI_Error` dans `AudioConfig.luau` (`volume = 0.56`, `minIntervalSec = 0.120`).

---

## 4. Compétition Multi-Agents — Groupe 8.4 : Notification Douce (`UI_Notify_Soft` / `UI_QuestDone`)

### Fiche 8.4 — `UI_Notify_Soft` & `UI_QuestDone`
1. **Intention et personnalité :** Signaler un toast positif, un objectif de la Mini-Boussole validé ou une quête prête à réclamer sans interrompre le combat.
2. **Description précise du son :** Deux notes pastel `D5 → A5` mêlant marimba doux et carillon de verre arrondi (`<= 3.6 kHz`), comme une notification zen bienveillante.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.48 s`, attaque `3 ms`, decay `0.36 s`, pitch `0.98–1.04` (`UI_Notify_Soft`) et `1.04–1.08` (`UI_QuestDone`), `volumeJitter = 0.02`.
4. **Couches sonores :** Base `marimba_note(D5)` (`-0.15`), accent `glass_chime_note(A5)` (`+0.15`), réverb douce `15 %`.
5. **Volume relatif et priorité :** `UI_Notify_Soft = 0.58`, `UI_QuestDone = 0.72`, `priority = 4`.
6. **Distance 3D, rolloff et nombre max de voix :** `2D` (`bus = "UI"`), `maxConcurrent = 2`, `minIntervalSec = 0.180`.
7. **Synchronisation recommandée avec animation / VFX :** Slide-in du toast (`VisualFXController.luau:1537`) ou badge point vert sur `Quêtes` / `Mini-Boussole`.
8. **Prototype audio `.wav` isolé :** `F08_UI_Notify_Soft_Retenu.wav` (`Stereo`, `0.4800 s`, `-1.80 dBFS`, `100.0 %` `300 Hz–4 kHz`, `0.1 %` `2.5–5 kHz`).
9. **Verdict critique zone par zone :** Douceur `5/5`, Clarté `5/5`, Mobile `5/5`, Anti-fatigue `5/5`.
10. **Verdict juge beauté/fun :** **PASS** — Discret pendant la vague, gratifiant quand une quête se valide.
11. **Verdict technique :** `0.1 %` dans `2.5–5 kHz`, `100 %` dans `300 Hz–4 kHz`.
12. **Candidate retenue & justification + références GW :** **Agent A (`F08_UI_Notify_Soft_Retenu.wav`)**. Transposition de `SOURCES.md #36` (*BFN New Objective / Complete*) et `#5` (*Boss Mode UI cues*) : signalement doux hiérarchisé sous `UI_CapsuleRare`.
13. **Plan d'intégration futur (non appliqué) :** Ajouter `UI_Notify_Soft` et dédier un asset distinct à `UI_QuestDone` dans `AudioConfig.luau` ; router les toasts neutres/positifs vers `AudioManager.PlayUI("UI_Notify_Soft")`.

---

## 5. Archive des Rejets (F08)

| Prototype Rejeté | Agent | Raison du rejet / Veto | Paramètres clés |
| :--- | :---: | :--- | :--- |
| `F08_UI_Error_R1_Rejete.wav` | Agent B (R1) | **VETO Juge :** Buzzer onde carrée `240 Hz + 3.1 kHz` agressif et punitif (`28.4 %` énergie dure `2.5–5 kHz`). | Stereo `0.30 s`, ondes carrées dures, peak `-1.80 dBFS`. |

---

## Table Récapitulative des Clés Audio (F08)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut (Retenu/Rejeté) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| `UI_Tab` | `UI` | `recompense` | `4` | `0.48` | `0.97` | `1.05` | `0.03` | `0.040` | `3` | `nil` | `false` | `F08_UI_Tab_Retenu.wav` | **Retenu** |
| `UI_Click` | `UI` | `recompense` | `4` | `0.54` | `0.96` | `1.06` | `0.03` | `0.035` | `4` | `nil` | `false` | `F08_UI_Click_Retenu.wav` | **Retenu** |
| `UI_Close` | `UI` | `recompense` | `4` | `0.50` | `0.97` | `1.02` | `0.02` | `0.060` | `2` | `nil` | `false` | `F08_UI_Close_Retenu.wav` | **Retenu (Nouveau)** |
| `UI_Buy` | `UI` | `recompense` | `4` | `0.68` | `0.98` | `1.04` | `0.02` | `0.080` | `2` | `nil` | `false` | `F08_UI_Buy_Retenu.wav` | **Retenu** |
| `UI_Sell` | `UI` | `recompense` | `4` | `0.64` | `0.97` | `1.05` | `0.03` | `0.080` | `2` | `nil` | `false` | `F08_UI_Sell_Retenu.wav` | **Retenu** |
| `UI_Error_R1` | `UI` | `degats` | `4` | `0.66` | `0.96` | `1.02` | `0.02` | `0.100` | `2` | `nil` | `false` | `F08_UI_Error_R1_Rejete.wav` | Rejeté (Veto R1) |
| `UI_Error` | `UI` | `degats` | `4` | `0.56` | `0.97` | `1.03` | `0.02` | `0.120` | `2` | `nil` | `false` | `F08_UI_Error_R2_Retenu.wav` | **Retenu (R2)** |
| `UI_Notify_Soft` | `UI` | `recompense` | `4` | `0.58` | `0.98` | `1.04` | `0.02` | `0.180` | `2` | `nil` | `false` | `F08_UI_Notify_Soft_Retenu.wav` | **Retenu (Nouveau)** |
| `UI_QuestDone` | `UI` | `recompense` | `4` | `0.72` | `1.04` | `1.08` | `0.02` | `0.150` | `2` | `nil` | `false` | `F08_UI_Notify_Soft_Retenu.wav` | **Retenu** |
