# Visuels d'Appui — Nano Banana 3 (Prompts Prêts à l'Emploi & Journal de Quota)

> **Statut honnête :** **0 image générée** pendant cette session nocturne (`2026-12-18 01:00 UTC` / `02:00` heure locale).  
> Les 4 appels parallèles à l'agent `image-generator` (Nano Banana 3) ont tous retourné une limite de quota API temporaire :  
> `RESOURCE_EXHAUSTED (HTTP 429) — You have exhausted your capacity on this model. Your quota will reset after 3h34m37s` (~`05:35` heure locale).  
> Conformément aux règles de rigueur, **aucun visuel n'a été simulé ou fabriqué**, et les 4 appels n'ont pas été relancés en boucle sur erreur de quota.  
> Les **sons (77 prototypes `.wav` + 10 dossiers de compétition)** constituent le livrable principal complet et autonome.

---

## 1. Convention d'Archivage Préparée (Si Génération au Matin)

Si Victoria souhaite générer ces 4 planches d'appui une fois le quota Nano Banana 3 réinitialisé :
- `visuels_sources/` : sorties brutes Nano Banana 3 avant tri.
- `versions_rejetees/` : essais écartés (ex. texte parasite, rendu générique/sale, contraste insuffisant sur mobile) avec motif documenté.
- `visuels_finaux/` : planches validées (cartoon premium, couleurs franches, zéro copie PvZ, lisibilité mobile).

---

## 2. Les 4 Prompts Nano Banana 3 Prêts à Relancer (1 Clic)

### Planche 1 — Grille d'Icônes des 10 Familles Sonores (`01_icones_10_familles_sonores.png`)
- **Rôle :** Présentation visuelle rapide des 10 familles (`F01..F10`) sur fond ardoise profond `#1C2B3A` et cadres acier-menthe `#A9BDC4` (charte GW2 Moderne 2026 Brainrot Garden), **strictement sans texte** pour éviter toute typographie déformée.
- **Prompt exact :**
```text
Generate a single high-resolution 16:9 cartoon-premium presentation board displaying a clean 5-column by 2-row grid of 10 stylized 3D game sound-category icon badges on a deep matte slate-blue background (#1C2B3A) with subtle brushed mint-steel (#A9BDC4) rounded square badge frames. STRICTLY NO TEXT, NO LETTERS, NO NUMBERS anywhere in the image.

The 10 icons (left to right, top row then bottom row) are:
1. Vibrant cartoon green botanical plant sprout firing a glowing emerald bubble with crisp comic soundwave arcs.
2. Fiery red cartoon chili pepper with dual chrome turbo exhaust flames and punchy kinetic speed rings.
3. Chunky purple cartoon giant boot stomping onto soil with dramatic purple-and-gold shockwave ripples.
4. Goofy cartoon wide-eyed screaming garden weed sprout with vibrant yellow spiky comic shout bursts.
5. Gleaming golden cartoon coin beside a glowing emerald-gold glowing orb radiating celebratory sparkles.
6. Playful glowing neon DNA double-helix capsule floating inside a sleek slate-and-gold science jar with warm fusion sparks.
7. Radiant golden-yellow electric lightning energy battery surrounded by glowing turbo soundwave rings.
8. Warm polished wooden marimba bars with a bright floating musical note and soft crisp UI tap glow.
9. Joyful sunlit cartoon garden hill with floating musical notes and sleek colorful audio equalizer waves.
10. Glossy translucent Frutiger Aero turquoise water droplet with iridescent soap bubbles and a sparkling crystal lotus petal.

Art direction: modern stylized 3D cartoon game UI iconography (vinyl/clay premium toy aesthetic, bold crisp silhouettes, vibrant clean colors, high contrast and instant mobile readability, zero PvZ characters, zero muddy textures, zero text).
```

### Planche 2 — Ambiance Boss / Danger & Coup de Jus 4 s (`02_ambiance_boss_danger_coup_de_jus.png`)
- **Rôle :** Visualiser côte à côte l'énergie sonore **F03 (Boss Stomp / Titan Chantier / Danger)** et **F07 (Coup de Jus 4.000 s)**.
- **Prompt exact :**
```text
Generate a single high-resolution 16:9 widescreen split-screen audio moodboard illustration for a stylized 3D cartoon garden defense game. STRICTLY NO TEXT, NO LETTERS, NO LABELS anywhere in the image.

Left half (Boss Arrival & Danger Sound Mood): dramatic vibrant purple-and-amber twilight cartoon garden lane, an imposing yet humorous silhouette of a chunky oversized cartoon construction-titan boss slamming a giant mallet/boot onto the ground, unleashing glowing purple-and-gold concentric shockwave rings, stylized bouncing pebbles, warm amber rotating warning-beacon glow, and expressive comic soundwave arcs. Exciting, readable, playful—not horror or muddy.

Right half (4-Second Overdrive "Coup de Jus" Sound Mood): radiant sunlit vibrant garden plot exploding with electric golden-yellow and bright lime overdrive energy, dynamic swirling electric arcs, joyful stylized original mutant garden plants (a sleek bamboo sprout and a glowing crystal lotus—NO Plants vs Zombies characters) pulsing with vibrant turbo speed lines and crisp concentric golden sonic ripples.

Clean diagonal lightning-bolt divider separating left and right halves. Style: modern stylized 3D cartoon game concept art (premium toy/vinyl aesthetic, punchy saturated colors, crystal-clear silhouettes for mobile screens, zero text, zero watermarks).
```

### Planche 3 — Ambiance Récompenses & Labo ADN 3D (`03_ambiance_recompenses_et_labo_adn.png`)
- **Rôle :** Illustrer le plaisir sensoriel **F05 (BrainCash, Orbes, Capsule Rare)** et **F06 (Vue Éclatée, Greffe 4 temps, Naissance Hybride)**.
- **Prompt exact :**
```text
Generate a single high-resolution 16:9 widescreen split-screen audio moodboard illustration for a stylized 3D cartoon garden genetics game. STRICTLY NO TEXT, NO LETTERS, NO LABELS anywhere in the image.

Left half (Rewards & Jackpot Sound Mood): joyful celebratory cascade of gleaming embossed golden coins, luminous cyan and emerald botanical orbs sweeping along curved golden magnetic light trails, and a faceted golden-purple rare mystery capsule popping open in mid-air with warm sunburst beams, crisp comic chime stars, and confetti sparkles over a rich deep slate-blue backdrop.

Right half (3D DNA Grafting Lab Sound Mood): sleek playful futuristic garden genetics workbench framed in brushed mint-steel (#A9BDC4) and deep matte slate-blue (#1C2B3A), a warm glowing holographic pedestal displaying an original stylized cartoon mutant plant cleanly separated into floating modular exploded-view parts (terracotta tech pot, coiled green stem, glowing amber core, quirky spiky crown) connected by soft golden magnetic fusion arcs and gentle sparkling marimba-like light dots.

Clean subtle brushed-steel vertical divider between halves. Style: modern stylized 3D cartoon game art (premium polished vinyl/clay rendering, vibrant bold colors, high contrast, super clean mobile readability, zero PvZ characters, zero text).
```

### Planche 4 — Ambiance Frutiger Aero Biome 39B (`04_ambiance_frutiger_aero_aquatique.png`)
- **Rôle :** Illustrer la direction sonore douce, brillante et aquatique **F10 (Eau, Bulles, Verre, Lotus Cristal, Biome 39B)**.
- **Prompt exact :**
```text
Generate a single high-resolution 16:9 widescreen Frutiger Aero audio moodboard illustration for a stylized 3D cartoon aquatic crystal garden biome. STRICTLY NO TEXT, NO LETTERS, NO LABELS anywhere in the image.

Scene: a luminous, joyful sunlit water-garden sanctuary rendered in glossy modern Frutiger Aero style mixed with stylized 3D cartoon game art. Foreground features a radiant translucent faceted crystal lotus flower resting on sparkling turquoise-cyan water with delicate glowing concentric chime ripples, giant glossy suspended water droplets catching bright prismatic rainbow caustics, floating iridescent glass-like soap bubbles, smooth frosted aquamarine glass stepping stones, lush bright mint-green leaves beaded with shiny dew, and a luminous sky-blue sunlit backdrop with soft airy bokeh sunbeams.

Color palette: crystal turquoise, bright cyan, fresh mint green, pearlescent white, and warm sunlit gold accents. Crisp, soothing, sparkling, ultra-clean glossy materials, high mobile readability, zero clutter, zero PvZ characters, zero text.
```
