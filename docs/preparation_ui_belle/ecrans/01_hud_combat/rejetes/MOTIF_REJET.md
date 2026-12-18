# Motif de Rejet — `01_hud_combat` (Candidate B)

- **Candidate archivée :** `candB.html`, `candB_mobile_800x360.png`, `candB_desktop_1280x720.png` (*Brainrot Pop / Frutiger Aero*).
- **Statut :** Non retenue comme HUD Combat par défaut (conservée comme variante cosmétique switchable via les tokens Frutiger Aero).

## Raisons précises du rejet pour l'écran principal de combat
1. **Concurrence chromatique TopBar / Ciel :** la gélule CTA `LANCER VAGUE` en `#47F0C8` (aqua-menthe) et les halos cyan de `candB` sont chromatiquement proches du ciel caustique cyan (`Bg_Frutiger_CausticWater`) juste derrière la TopBar, réduisant la séparation instantanée comparé au vert jardin `#49C652` sur acier-menthe de la Candidate A.
2. **Bruit spéculaire en action rapide :** les doubles bordures blanches spéculaires (`#D9F7FF`), reflets *Aqua Gloss* et grappes de bulles aux angles (`Deco_Frutiger_Bubbles`) attirent l'œil en périphérie pendant les vagues actives alors que le HUD Combat doit rester ultra-directif.
3. **Polish commun à appliquer avant intégration (hérité aussi sur A) :** sur `800×360`, afficher la piste de jauge PV dans `BossBarFrame` (présente sur `1280×720` mais absente sur la pilule mobile) et fermer automatiquement `WavePreviewCard` lorsque `PlantInspectCard` est ouvert.

## Archive v1 du gagnant provisoire (`candA`) avant réparation M5
- **Fichiers archivés :** `v1_candA.html`, `v1_candA_mobile_800x360.png`, `v1_candA_desktop_1280x720.png`.
- **Motifs de l'itération :** `.nav-tile span` écrasait `.notif-dot` (`#FFFFFF` sur `#FFD859` au lieu de `#121E2A`), `Bonus` atteignait `y=212` (zone `DynamicThumbstick`), `LANCER VAGUE` < `44 px` sur `800×360`, piste PV `BossBarFrame` non affichée en `800×360`, boutons d'amélioration `PlantInspectCard` < `40–44 px`.
