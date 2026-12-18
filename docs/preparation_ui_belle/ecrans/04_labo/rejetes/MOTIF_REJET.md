# Motif de Rejet & VETO — `04_labo` (Candidate A + VETO partagé Desktop `1280×720`)

- **Candidate archivée :** `candA.html`, `candA_mobile_800x360.png`, `candA_desktop_1280x720.png` (*GW2 Brainrot Premium*).
- **Statut :** **Rejetée** face à la Candidate B + **VETO technique partagé sur `1280×720`**.

## 1. Raisons spécifiques du rejet de Candidate A
1. **Identité Bio-Labo moins différenciée :** les cadres acier-menthe et cartouches rectangulaires de `candA` fonctionnent très bien en combat, mais l'esthétique *verre océan + lueur holographique aqua* de Candidate B sert nettement mieux l'univers « laboratoire génétique 3D » tout en offrant exactement la même lisibilité sur `800×360`.

## 2. Motif du VETO bloquant (présent sur A ET B en `1280×720`)
- **Clipping physique du nœud sélectionné `Bras / Cactus Nv.4` sur `1280×720` :** dans `.stage-3d` (`452 px` utiles intérieurs), la grille `.exploded-arena` (`164px + 1fr + 164px` forcée par `.holo-ped { width: 168px }`) exige `500 px` de large, ce qui fait déborder et **coupe d'environ `48 px` le bord droit de la carte `Bras`**. Une passe de correction CSS sur le breakpoint desktop est obligatoire avant sélection finale.

## Archive v1 de `candB` avant levée de VETO M5
- **Fichiers archivés :** `v1_candB.html`, `v1_candB_mobile_800x360.png`, `v1_candB_desktop_1280x720.png`.
- **Motifs de l'itération :** levée de VETO desktop `1280×720` (clipping droit du nœud `Bras / Cactus Nv.4` dans `.stage-3d`) et passage de `Btn_GW2_Close` à `44×44 px` sur mobile et desktop.
