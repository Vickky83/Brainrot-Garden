# Motif de Rejet — `09_tutoriel` (`Candidate B`)

- **Candidate archivée :** `candB.html`, `candB_mobile_800x360.png`, `candB_desktop_1280x720.png`
- **Verdict :** **VETO** + rejetée face à `Candidate A` (`6,2 / 10` vs `7,2 / 10`, sachant que `Candidate A` reçoit aussi un VETO technique pour ses boutons `30/28 px` et `9.5 px`).

## Raisons exactes du rejet & du veto
1. **Pelouse visuellement « inondée » :** la superposition de `Bg_Frutiger_CausticWater.png` (`opacity: 0.22`) sur le gazon vert donne une ambiance sous-marine confuse qui réduit le contraste du jardin et des cases verrouillées.
2. **Boutons d'action critiques sous `44 px` :** `▶ LANCER VAGUE` mesure `28 px` de haut en `800×360` (`36 px` desktop) et `Passer` mesure `26 px` en `800×360`.
3. **Micro-textes `< 10 px` en `800×360` :** `.compass-tag`, `.labo-badge`, `.labo-call` et `.hidden-note` sont à `9.5 px`.
4. **Surcharge haute & note meta :** double bandeau empilé (`3/4` + `Hors tuto · Mini-Boussole`) touchant la grille + bulle développeur `"Shop, Bonus & Menu masqués pendant 60 s"`.


---

## Archive `v1` de la base provisoire (`v1_candA.*`)
- **Fichiers archivés :** `v1_candA.html`, `v1_candA_mobile_800x360.png`, `v1_candA_desktop_1280x720.png`
- **Motifs du veto `v1` avant réparation M4 :**
  1. Boutons critiques `< 44 px` (`▶ LANCER VAGUE` à `30 px` mobile / `38 px` desktop ; `Passer` à `28 px`).
  2. `4` textes à `9.5 px` en `800×360` (`.compass-tag`, `.labo-ready-badge`, `.labo-ready-call`, `.hidden-stage-note`).
  3. Note développeur `"Shop, Bonus & Menu masqués pendant 60 s"` affichée à l'écran, badge `+1 ⚙️` débordant hors de la tuile `Labo`, et double bandeau empilé (`TutorialBanner` + `Mini-Boussole`) empiétant sur le haut de la pelouse `5×9`.
