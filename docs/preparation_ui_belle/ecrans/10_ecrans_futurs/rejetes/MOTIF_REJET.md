# Motif de Rejet — `10_ecrans_futurs` (`Candidate B`)

- **Candidate archivée :** `candB.html`, `candB_mobile_800x360.png`, `candB_desktop_1280x720.png`
- **Verdict :** **VETO** + rejetée face à `Candidate A` (`6,1 / 10` vs `6,6 / 10`, sachant que `Candidate A` reçoit également un VETO pour correction ciblée M4).

## Raisons exactes du rejet & du veto
1. **Micro-textes `< 10 px` en `800×360` :** `.q-tag`, `.chip`, `.challengers-strip` sont à `9.5 px`.
2. **Boutons tactiles sous `44 px` :** les boutons de vote `(c)` (`🔥 18`, `👍 11`, `😂 9`) font `~18–22 px` de haut et le CTA `(d)` `LANCER VAGUE` fait `28 px` en mobile.
3. **Artéfact visuel sur `Btn_Frutiger_AquaPill.png` :** la combinaison image PNG + `border: 2px solid #FFFFFF` crée une double bordure/halo flou autour de `LANCER VAGUE` dans le quadrant `(d)`.
4. **Libellé concours tronqué & jargon technique :** `(c)` ampute la phrase de récompense en `+30 $ / 200 $ + 3 ⚙️` (perdant `votant` et `#1`), et `(d)` affiche des noms bruts de fichiers (`Panel_Frutiger_Glass`, etc.) et `WCAG 13,9:1` au lieu d'une vraie scène Frutiger Aero.
5. **Bouton `X` générique :** cercle CSS rouge au lieu de l'asset illustré NB3.


---

## Archive `v1` de la base provisoire (`v1_candA.*`)
- **Fichiers archivés :** `v1_candA.html`, `v1_candA_mobile_800x360.png`, `v1_candA_desktop_1280x720.png`
- **Motifs du veto `v1` avant réparation M4 :**
  1. `15` micro-textes à `9.5 px` (`< 10 px`) en `800×360`.
  2. Boutons de vote `(c)` (`~18–22 px` H) et bouton démo `(d)` (`28 px` H) sous le seuil tactile `44 px`.
  3. Artéfact double gélule/bordure blanche sur `Btn_Frutiger_AquaPill.png`.
  4. Jargon technique/noms de fichiers dans `(d)` au lieu d'une vraie mini-scène Frutiger Aero + grand vide vertical en `1280×720` dans `(a)` et `(b)`.
