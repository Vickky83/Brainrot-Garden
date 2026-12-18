# Motif de Rejet — `08_parametres` (`Candidate A`)

- **Candidate archivée :** `candA.html`, `candA_mobile_800x360.png`, `candA_desktop_1280x720.png`
- **Verdict :** **VETO** + archivée face à `Candidate B` (`6,0 / 10` vs `6,7 / 10`, sachant que `Candidate B` reçoit aussi un VETO ciblé pour ses toggles `26 px` et `.seg-s` `9.5 px`).

## Raisons exactes du rejet & du veto
1. **Débordement visuel avéré sur `candA_mobile_800x360.png` :** dans la colonne droite, la hauteur cumulée de `Qualité VFX 3D`, `Accessibilité` et `Réinitialiser par défaut` (`44 px`) dépasse la hauteur interne de `.col-box`, faisant sortir le bouton `Réinitialiser par défaut` hors de sa bordure en bas à droite et contre le cadre extérieur.
2. **Boutons tactiles Accessibilité trop petits (`26 px`) :** les bascules `ACTIVÉ`, `NORMAL`, `DÉSACTIVÉ` mesurent `26 px` de haut en `800×360` (`34 px` en desktop), sous le seuil `>= 44 px`.
3. **Micro-texte `< 10 px` :** `.seg-sub` mesure `9.5 px` en `800×360`.
4. **Surcharge d'emojis OS génériques :** le corps de la modale repose uniquement sur des emojis système au lieu d'icônes cartoon NB3.


---

## Archive `v1` de la base provisoire (`v1_candB.*`)
- **Fichiers archivés :** `v1_candB.html`, `v1_candB_mobile_800x360.png`, `v1_candB_desktop_1280x720.png`
- **Motifs du veto `v1` avant réparation M4 :**
  1. Sous-labels VFX `.seg-s` à `9.5 px` (`< 10 px`).
  2. Cibles tactiles `< 44 px` en `800×360` : `MUTE` (`23.6 px`), `3` bascules Accessibilité (`26 px`), `Réinitialiser` (`22.6 px`), bouton `X` CSS générique.
  3. Emojis OS dans les libellés au lieu d'icônes PNG NB3 / pictogrammes SVG nets.
