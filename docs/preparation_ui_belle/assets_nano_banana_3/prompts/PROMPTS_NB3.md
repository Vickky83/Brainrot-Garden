# Catalogue des Prompts Nano Banana 3 (`PROMPTS_NB3`) — *Brainrot Garden*

> **Objectif (Jalon M1 — R3) :** Fournir la spécification complète des **15 planches Nano Banana 3** (3 vagues × 5 appels `generate_image`) alimentant l'intégralité des **10 écrans** de la refonte UI préparatoire.  
> **Direction artistique :** *Cartoon Premium Brainrot Garden* (couleurs franches saturées, contours sombres nets `#121E2A`, volumes vinyl/plastique poli, zéro dégradé boueux, zéro texte/chiffre/lettre incrusté, lisible dès `48×48 px` sur mobile `800×360`).

---

## 1. Règles Techniques Globales (Génération → Détourage M2)

1. **Format des planches :**
   - Grilles `2×2` (`4` cellules) → `AspectRatio: "1:1"`.
   - Grilles `3×2` (`6` cellules : 3 colonnes × 2 lignes) → `AspectRatio: "3:2"`.
2. **Séparation stricte de grille :** Chaque cellule doit contenir **1 seul objet centré avec marge de respiration (`>= 12 %`)** par rapport aux bords imaginaires de sa case (aucun chevauchement entre cellules, aucune ligne de séparation dessinée entre les cases).
3. **Chroma-Key & Détourage Alpha Propre :**
   - Toutes les planches détourables utilisent un **fond uni plat pur magenta `#FF00FF` (`RGB(255, 0, 255)`)** sans ombre portée ni vignettage sur le fond, afin que le script Python (Blender 5.3 / Pillow + NumPy) de M2 puisse extraire un canal alpha sans frange (erode + despill magenta).
   - **Exception explicite sur `nb3_frutiger_aero_kit.png` :** le magenta `#FF00FF` reste idéal pour les 3 premiers éléments (`Panel_Frutiger_Glass`, `Deco_Frutiger_Bubbles`, `Btn_Frutiger_AquaPill`) car la palette cyan/aqua/blanc pur ne contient aucune composante magenta. La cellule `(2,2)` (`Bg_Frutiger_CausticWater`) est une **texture de fond opaque bord-à-bord** (aucune transparence requise).
   - **Zéro ombres portées au sol** dans les sprites d'icônes et portraits (les ombres UI sont gérées en CSS/Luau).
4. **Zéro texte incrusté :** Aucun mot, chiffre, symbole `$`, `XP`, `NEW`, ni logo PvZ ne doit être généré dans l'image.
5. **Post-traitement M2 attendu (`assets_nano_banana_3/finaux/`) :**
   - Découpage en cellules exactes → détourage chroma-key + anti-frange → recadrage centré avec marge uniforme (`6–8 %`) → redimensionnement Lanczos aux dimensions cibles (`256×256`, `512×128`, `512×160`, `512×512`) → génération de `contact_sheets/` → archivage des échecs dans `rejetes/`.

---

## 2. VAGUE 1 — Architecture, Cadres, Ressources, Navigation & 6 Organes (5 appels)

### Planche 01 — `nb3_grid_frames_panels.png` (Vague 1 • `2×2` • `1:1`)
- **Usage :** Conteneurs 9-slice structurels « GW2 Moderne 2026 » pour tous les panneaux, modales, cartes sélectionnées et pancartes bois.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `2x2 evenly spaced game UI asset grid on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Cartoon premium stylized vector-3D UI frames with crisp dark navy #121E2A outlines and clean beveled highlights. Top-left: square 9-slice UI panel frame in brushed mint-steel metallic trim with subtle corner rivets around a solid deep slate #1C2B3A interior. Top-right: recessed inset square UI container frame in dark slate #16222E with soft inner bevel and steel-blue rim. Bottom-left: active selected square card slot frame with thick glowing warm gold #FFD859 border and bright chamfered corners around a dark slate center. Bottom-right: stylized cartoon warm wood plank header banner with brushed steel end-caps and metal rivets. Clean sharp edges, generous padding around each item.`
- **Découpage & Sorties (`finaux/frames/`) :**
  - `(1,1)` `Panel_GW2_Steel.png` (`256×256`, `sliceCenter: [56, 56, 200, 200]`) → Écrans `1, 3, 4, 5, 6, 7, 8, 9, 10` (note M2 : dériver aussi `Header_GW2_Slate.png` `512×128` par recadrage large).
  - `(2,1)` `Panel_GW2_Inset.png` (`256×256`, `sliceCenter: [36, 36, 220, 220]`) → Écrans `1, 2, 3, 4, 5, 6, 8, 10` (note M2 : dériver aussi `Slot_GW2_Slate.png` `256×256` avec bordure éclaircie).
  - `(1,2)` `Slot_GW2_Gold.png` (`256×256`, `sliceCenter: [44, 44, 212, 212]`) → Écrans `2, 3, 4, 5, 7, 10` (état `sélectionné` / `récompense`).
  - `(2,2)` `WoodPlank_GW2.png` (`512×128`, `sliceCenter: [56, 30, 456, 82]`) → Écrans `2` (`SeedInfoCard`), `5` (titres Codex), `9` (pancarte guide).

### Planche 02 — `nb3_grid_buttons_cta.png` (Vague 1 • `2×2` • `1:1`)
- **Usage :** Boutons CTA 9-slice et bouton fermer `X` conformes à la hiérarchie chromatique unique (Vert CTA, Or actif, Ardoise neutre/désactivé, Rouge fermer/alerte).
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `2x2 evenly spaced game UI button grid on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Stylized cartoon premium Roblox game UI buttons with crisp dark #121E2A outline, clean top specular bevel and glossy rim. Top-left: wide horizontal pill-rectangle CTA button in vibrant garden green #49C652 with bright lime top highlight. Top-right: wide horizontal pill-rectangle CTA button in warm golden yellow #FFD859 with rich amber bevel. Bottom-left: wide horizontal pill-rectangle neutral button in matte slate blue #33495F with brushed mint-steel trim. Bottom-right: square rounded close button in coral red #D04448 framed with riveted mint-steel border and a bold crisp white X symbol in the center. Sharp edges, high contrast, generous margin inside each cell.`
- **Découpage & Sorties (`finaux/frames/`) :**
  - `(1,1)` `Btn_GW2_Green.png` (`512×160`, `sliceCenter: [54, 34, 458, 94]`) → Écrans `1, 3, 4, 6, 7, 10` (`LANCER VAGUE`, `GREFFER / FUSER`, `ACHETER`, `RÉCLAMER`, `RÉESSAYER`).
  - `(2,1)` `Btn_GW2_Gold.png` (`512×160`, `sliceCenter: [54, 34, 458, 94]`) → Écrans `1, 3, 4, 6, 7, 9, 10` (CTA secondaires forts, onglets actifs, `Aller au Labo`).
  - `(1,2)` `Btn_GW2_Slate.png` (`512×160`, `sliceCenter: [54, 34, 458, 94]`) → Écrans `1..10` (boutons neutres, menus, base désaturée pour `Btn_Disabled`).
  - `(2,2)` `Btn_GW2_Close.png` (`160×160`, `sliceCenter: [36, 36, 124, 124]`) → Écrans `3, 4, 5, 6, 8, 10` (note M2 : dériver `Btn_GW2_Red.png` `512×160` en utilisant la teinte `#D04448` sur le gabarit de `Btn_GW2_Slate` pour actions destructives / recyclage).

### Planche 03 — `nb3_grid_hud_resources.png` (Vague 1 • `3×2` • `3:2`)
- **Usage :** Icônes de ressources TopBar, jauge Coup de Jus et récompenses majeures. Lisibles dès `28×28` et `48×48` sur `800×360`.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium game UI resource icons on a flat solid pure magenta #FF00FF background, no grid lines, no cast shadows, no text, no letters, no numbers, no currency symbols. Bold silhouette, thick dark #121E2A outline, saturated vibrant colors, readable at small mobile sizes. Top-left: shiny golden coin featuring an embossed playful cartoon brain emblem in the center. Top-center: bio-mechanical cyan steel gear cog surrounding a glowing DNA helix core. Top-right: glossy ruby red heart framed with a crisp bright green garden leaf sprouting from the top-right. Bottom-left: mischievous acid-green cartoon zombie skull crest with a sleek emerald wave banner behind it. Bottom-center: glowing electric yellow and cyan energy canister with a dynamic lightning bolt burst. Bottom-right: transparent glossy gacha capsule with golden metallic cap and neon magenta core containing a glowing mystery sprout. Clean edges, centered in each cell.`
- **Découpage & Sorties (`finaux/icons/`) :**
  - `(1,1)` `Icon_BrainCash.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6, 7, 9, 10`
  - `(2,1)` `Icon_OrganParts.png` (`256×256`) → Écrans `1, 4, 5, 7, 9, 10`
  - `(3,1)` `Icon_VieJardin.png` (`256×256`) → Écrans `1, 6, 9, 10`
  - `(1,2)` `Icon_Vague.png` (`256×256`) → Écrans `1, 5, 6, 9`
  - `(2,2)` `Icon_CoupDeJus.png` (`256×256`) → Écrans `1, 7, 9` (états `normal`, `cooldown`, `prêt/alerte`)
  - `(3,2)` `Icon_CapsuleRare.png` (`256×256`) → Écrans `1, 3, 7, 10`

### Planche 04 — `nb3_grid_hud_nav_tools.png` (Vague 1 • `3×2` • `3:2`)
- **Usage :** Icônes de navigation HUD (colonnes gauche/droite, tiroir Menu) et outils épinglés de la barre inférieure.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium game UI navigation and tool icons on a flat solid pure magenta #FF00FF background, no grid lines, no drop shadows on background, no text, no letters, no numbers. Bold readable silhouettes, crisp dark #121E2A outlines, vibrant toy-like 3D shading. Top-left: glowing glass laboratory beaker flask bubbling with electric cyan and magenta DNA liquid. Top-center: cute cartoon garden market stall awning in green and gold with shiny golden coins peeking out. Top-right: festive golden gift box tied with a bright coral red ribbon and sparkling stars. Bottom-left: ornate leather-and-gold garden almanac spellbook with a fresh green leaf bookmark sticking out. Bottom-center: diagonal red and chrome-steel garden shovel tool with bright specular shine. Bottom-right: glossy sky-blue garden watering can with a bright water droplet and a golden fertilizer leaf badge beside it. Centered in each cell with safe margins.`
- **Découpage & Sorties (`finaux/icons/`) :**
  - `(1,1)` `Icon_Hud_Labo.png` (`256×256`) → Écrans `1, 4, 6, 9, 10`
  - `(2,1)` `Icon_Hud_Shop.png` (`256×256`) → Écrans `1, 3, 10`
  - `(3,1)` `Icon_Hud_Bonus.png` (`256×256`) → Écrans `1, 7, 9`
  - `(1,2)` `Icon_Hud_Quetes_Codex.png` (`256×256`) → Écrans `1, 5, 9` (note M2 : utilisable pour `Codex` & `Quêtes` ou associé à un badge étoile)
  - `(2,2)` `Icon_Tool_Pelle.png` (`256×256`) → Écrans `1, 2`
  - `(3,2)` `Icon_Tool_Arrosoir_Engrais.png` (`256×256`) → Écrans `1, 2` (note M2 : permet aussi de détourer/isoler l'arrosoir et la feuille dorée pour `Arrosoir` / `Engrais`, tandis que `Inspecter` peut utiliser une loupe vectorielle ou réutiliser l'asset existant `Icon_Tool_Inspecter` documenté).

### Planche 05 — `nb3_grid_organs_6.png` (Vague 1 • `3×2` • `3:2`)
- **Usage :** Icônes des **6 organes 3D** du Labo (`04_labo`), des fiches Codex (`05_codex`) et du contre conseillé Game Over (`06_game_over`). Jamais tronquées.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium botanical-tech organ icons on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Thick dark #121E2A outline, distinct silhouette per organ, vibrant colors. Top-left: golden spiky crown-hat topped with a fresh green sprout leaf (Hat organ). Top-center: radiant ring of vibrant coral-pink and sunny-orange flower petals forming a collar (Head petals organ). Top-right: sturdy armored emerald-green plant stem torso with ribbed leaf plates (Stem organ). Bottom-left: muscular cartoon green-cyan plant arm flexing while holding a tiny toy blaster (Limbs arms organ). Bottom-center: glowing neon magenta-and-cyan energy heart core wearing tiny cool pixel sunglasses (Core heart organ). Bottom-right: intertwined golden-brown garden roots gripping a bright green turf clump (Base roots organ). Clean edges, centered.`
- **Découpage & Sorties (`finaux/cards_badges/`) :**
  - `(1,1)` `Icon_Organ_Hat.png` (`256×256`) — *Coiffe* → Écrans `4, 5, 6`
  - `(2,1)` `Icon_Organ_Head.png` (`256×256`) — *Pétales* → Écrans `4, 5, 6`
  - `(3,1)` `Icon_Organ_Stem.png` (`256×256`) — *Tige* → Écrans `4, 5, 6`
  - `(1,2)` `Icon_Organ_Limbs.png` (`256×256`) — *Bras* → Écrans `4, 5, 6`
  - `(2,2)` `Icon_Organ_Core.png` (`256×256`) — *Cœur* → Écrans `4, 5, 6`
  - `(3,2)` `Icon_Organ_Base.png` (`256×256`) — *Racines* → Écrans `4, 5, 6`

---

## 3. VAGUE 2 — Éléments, Raretés Redondantes, Écrans Futurs, Frutiger Aero & Décors (5 appels)

### Planche 06 — `nb3_grid_elements_5_plus_orb.png` (Vague 2 • `3×2` • `3:2`)
- **Usage :** Les **5 éléments** (`Feu`, `Gel`, `Acide`, `Brainrot`, `Neutre`) avec icône distincte pour la redondance anti-daltonisme + l'**Orbe Solaire** pour les animations/récompenses.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium elemental emblems and solar orb on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters. Bold dark #121E2A outline, high-contrast saturated shading. Top-left: dynamic blazing orange-red flame with bright yellow core (Fire). Top-center: crisp faceted ice-blue snowflake crystal with glowing cyan core (Frost). Top-right: bubbling neon lime-green toxic acid droplet with small rising bubbles (Acid). Bottom-left: swirling electric violet-magenta brain-energy vortex with lightning sparks (Brainrot). Bottom-center: clean fresh emerald-green botanical leaf with crisp central vein (Neutral). Bottom-right: radiant glowing golden solar energy orb sphere with warm luminous ring (Solar Orb). Centered with generous margin.`
- **Découpage & Sorties (`finaux/cards_badges/` & `finaux/icons/`) :**
  - `(1,1)` `Icon_Elem_Feu.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,1)` `Icon_Elem_Gel.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,1)` `Icon_Elem_Acide.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(1,2)` `Icon_Elem_Brainrot.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,2)` `Icon_Elem_Neutre.png` (`256×256`) → Écrans `2, 3, 4, 5`
  - `(3,2)` `Icon_OrbeSolaire.png` (`256×256`) → Écrans `1, 7, 9`

### Planche 07 — `nb3_grid_rarities_6.png` (Vague 2 • `3×2` • `3:2`)
- **Usage :** **6 gemmes/badges à silhouette géométrique unique** pour garantir que la rareté n'est jamais encodée par la couleur seule.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium rarity gem badges, each with a completely unique geometric silhouette, on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Bold #121E2A outline, jewel-like glossy bevels. Top-left: smooth round beveled silver-slate pebble gem #A5AFC3 (Common - circle). Top-center: tall sharp diamond lozenge gem in bright sapphire blue #46A0FF (Rare - diamond). Top-right: faceted hexagon shield gem in vibrant neon violet #B255FF (Epic - hexagon). Bottom-left: five-pointed golden star crown gem in warm gold #FFC32D (Legendary - 5-point star). Bottom-center: octagonal prism crystal gem shimmering cyan-blue and white #3AEEFF (Mythic - octagon prism). Bottom-right: crowned electric brain-shaped jewel in vibrant hot pink #FF41D2 and cyan lightning aura (Brainrot - crowned emblem). Clean crisp edges.`
- **Découpage & Sorties (`finaux/cards_badges/`) :**
  - `(1,1)` `Badge_Rarity_Commun.png` (`256×256`, forme : Cercle) → Écrans `2, 3, 4, 5, 7`
  - `(2,1)` `Badge_Rarity_Rare.png` (`256×256`, forme : Losange) → Écrans `2, 3, 4, 5, 7`
  - `(3,1)` `Badge_Rarity_Epique.png` (`256×256`, forme : Hexagone) → Écrans `2, 3, 4, 5, 7`
  - `(1,2)` `Badge_Rarity_Legendaire.png` (`256×256`, forme : Étoile 5) → Écrans `2, 3, 4, 5, 7`
  - `(2,2)` `Badge_Rarity_Mythique.png` (`256×256`, forme : Prisme Octogonal) → Écrans `2, 3, 4, 5, 7`
  - `(3,2)` `Badge_Rarity_Brainrot.png` (`256×256`, forme : Couronne Cerveau) → Écrans `2, 3, 4, 5, 7`

### Planche 08 — `nb3_grid_future_boss_leagues.png` (Vague 2 • `3×2` • `3:2`)
- **Usage :** Emblèmes V1.0A/V1.0B (`10_ecrans_futurs`) + socle holographique pour Labo (`04_labo`) & Codex (`05_codex`).
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium game emblems and hologram pedestal on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Bold #121E2A outlines, crisp toy-3D shading. Top-left: fierce armored colossal zombie boss head emblem with glowing crimson eyes and steel horns (World Boss). Top-center: bronze-and-leaf circular league shield crest cradling a cute sprouting green seed (Seed League). Top-right: winged golden shield crest adorned with a gleaming laurel leaf (Gold League). Bottom-left: platinum-and-violet elite shield crest crowned with neon cyan lightning bolts (Brainrot League). Bottom-center: gleaming golden trophy cup holding a miniature stylized colorful hybrid flower (Hybrid Contest Trophy). Bottom-right: three-quarter view circular glowing cyan-mint sci-fi holographic projector pad pedestal ring (Holo Pedestal). Centered in each cell.`
- **Découpage & Sorties (`finaux/cards_badges/` & `finaux/frames/`) :**
  - `(1,1)` `Icon_Boss_Mondial.png` (`512×512`) → Écrans `1, 10`
  - `(2,1)` `Badge_League_Graine.png` (`512×512`) → Écran `10`
  - `(3,1)` `Badge_League_Or.png` (`512×512`) → Écran `10`
  - `(1,2)` `Badge_League_Brainrot.png` (`512×512`) → Écran `10`
  - `(2,2)` `Icon_Trophy_HybridContest.png` (`512×512`) → Écran `10`
  - `(3,2)` `HoloPedestal_GW2.png` (`512×512`) → Écrans `4, 5, 10`

### Planche 09 — `nb3_frutiger_aero_kit.png` (Vague 2 • `2×2` • `1:1`)
- **Usage :** Couche skinnable **Frutiger Aero** (panneau verre dépoli, bulles spéculaires, bouton gélule aqua brillant, texture caustique ciel/eau) utilisée dans les variantes Frutiger Aero (`10_ecrans_futurs`) et les cartes catégorie `FrutigerAero` (`03_boutique`, `05_codex`).
- **Fond :** Uni plat `#FF00FF` (le cyan/aqua/blanc Frutiger Aero ne contient aucun magenta pur, garantissant un détourage parfait des 3 premiers assets ; la cellule `(2,2)` remplit toute sa case en texture eau/ciel caustique).
- **Prompt Nano Banana 3 :**
  > `2x2 evenly spaced Frutiger Aero UI kit on a flat solid pure magenta #FF00FF background, no grid lines, no text, no letters, no numbers. Glossy 2000s-modern aquatic glassmorphism aesthetic, crystal clear cyan, aqua, fresh lime and bright white specular highlights. Top-left: rounded square frosted aqua-glass 9-slice UI panel with luminous white top specular gloss and crisp teal-cyan rim over semi-translucent ocean blue tint. Top-right: cluster of 4 crystal-clear glossy soap and water bubbles with rainbow-aqua rim reflections and sharp white specular glints. Bottom-left: wide glossy gel-capsule pill button in luminous turquoise-aqua gradient with liquid glass shine and crisp white-cyan border. Bottom-right: full square tileable sunlit clear turquoise water caustics and bright sky-blue underwater light rays background texture filling its quadrant cleanly. High clarity, sharp edges.`
- **Découpage & Sorties (`finaux/frutiger_aero/`) :**
  - `(1,1)` `Panel_Frutiger_Glass.png` (`256×256`, `sliceCenter: [48, 48, 208, 208]`) → Écrans `3, 4, 5, 10`
  - `(2,1)` `Deco_Frutiger_Bubbles.png` (`256×256`) → Écrans `3, 5, 7, 10`
  - `(1,2)` `Btn_Frutiger_AquaPill.png` (`512×160`, `sliceCenter: [64, 40, 448, 120]`) → Écrans `1, 3, 4, 10`
  - `(2,2)` `Bg_Frutiger_CausticWater.png` (`512×512`, opaque) → Écrans `3, 5, 10`

### Planche 10 — `nb3_ui_decors_leaves_sunburst.png` (Vague 2 • `2×2` • `1:1`)
- **Usage :** Éléments décoratifs transversaux : petites feuilles de coins HUD, sunburst théâtral de récompense/vitrine Mythique, cadenas de verrouillage, ruban éclat/badge vide.
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `2x2 grid of 4 isolated cartoon premium UI decorative elements on a flat solid pure magenta #FF00FF background, no grid lines, no shadows on background, no text, no letters, no numbers. Crisp dark #121E2A outlines where appropriate, vibrant clean colors. Top-left: cheerful sprig of 3 stylized fresh green garden leaves curved nicely to decorate a UI panel corner. Top-right: radial golden-yellow and bright cream-white geometric sunburst light rays star burst fading cleanly outward toward the edges. Bottom-left: chunky cartoon shiny steel and gold padlock closed tightly with clear keyhole. Bottom-right: vibrant golden-orange ribbon banner emblem with small sparkling star accents, completely blank center with no text. Sharp clean edges.`
- **Découpage & Sorties (`finaux/frames/` & `finaux/icons/`) :**
  - `(1,1)` `Deco_LeafSprig_GW2.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 9`
  - `(2,1)` `Deco_Sunburst_GW2.png` (`512×512`) → Écrans `3` (Vitrine Mythique), `7` (Récompenses), `10`
  - `(1,2)` `Icon_Lock_Padlock.png` (`256×256`) → Écrans `2, 3, 4, 5, 10` (état `verrouillé`)
  - `(2,2)` `Deco_Ribbon_Badge.png` (`512×128`) → Écrans `1, 3, 7, 9, 10` (étiquettes `NEW`, `PRÊT`, `PROMO`, `TOP`)

---

## 4. VAGUE 3 — Portraits Cartoon Premium : 21 Plantes, 3 Herbes & 6 Zombies (5 appels)

> **Règle d'identité (R2) :** Toutes les illustrations s'inspirent fidèlement de nos vrais concepts Brainrot Garden (`GameConfig.PLANTS`, `ZOMBIES`, `WEED_TYPES` et les modèles 3D de `docs/preparation_5_plantes_base/`), en buste 3/4 face ultra expressif, lisible dès `48×48 px` dans la Hotbar et le Codex. **Zéro copie de PvZ.**

### Planche 11 — `nb3_grid_portraits_plants_1.png` (Vague 3 • `3×2` • `3:2`) — Plantes #1 à #6
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium bust portraits of quirky monster garden plants facing three-quarter right, on a flat solid pure magenta #FF00FF background, no grid lines, no ground shadows, no text, no letters. Bold #121E2A outline, vinyl-toy 3D shading, expressive faces readable at 48px. Top-left (TournesolSkibidi): cheerful square-headed golden sunflower wearing black pixel sunglasses, floating golden halo and gold sun chain. Top-center (PistoSigma): confident emerald-green pea warrior with chiseled GigaChad square jaw, smug eyebrows, leafy sprout on top and leaf cape. Top-right (NoixGigaChad): ultra-muscular angry-brow brown walnut tank wearing a gleaming ruby-studded gold crown. Bottom-left (MentheChill): super relaxed ice-blue mint plant wearing frosted cool shades with chilly mint mist swirls. Bottom-center (AloeDocteur): friendly mint-green aloe succulent wearing a cute medical headband with green cross and mini stethoscope. Bottom-right (PimentTurbo): hyper-energetic bright red chili pepper plant with flame hair and sporty speed visor. Centered bust crop.`
- **Découpage & Sorties (`finaux/portraits/plants/`) :**
  - `(1,1)` `Portrait_TournesolSkibidi.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6, 7, 9`
  - `(2,1)` `Portrait_PistoSigma.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6, 7, 9`
  - `(3,1)` `Portrait_NoixGigaChad.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6, 7`
  - `(1,2)` `Portrait_MentheChill.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6, 10`
  - `(2,2)` `Portrait_AloeDocteur.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 10`
  - `(3,2)` `Portrait_PimentTurbo.png` (`256×256`) → Écrans `1, 2, 3, 4, 5`

### Planche 12 — `nb3_grid_portraits_plants_2.png` (Vague 3 • `3×2` • `3:2`) — Plantes #7 à #12
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium bust portraits of quirky monster garden plants facing three-quarter right, on a flat solid pure magenta #FF00FF background, no grid lines, no ground shadows, no text, no letters. Bold #121E2A outline, vinyl-toy 3D shading, expressive faces readable at 48px. Top-left (CactusTungTung): manic grinning green cactus wearing a backwards black-and-red cap, holding two shiny golden pistols and a wooden bat. Top-center (BambouSniper): sleek crystal-green bamboo sharpshooter wearing a tactical beret and glowing cyan targeting monocle. Top-right (OignonPleureur): dramatic purple-pink round onion with huge watery crying anime eyes and puffed cheeks. Bottom-left (TrefleStonks): smug emerald four-leaf clover wearing a tiny suit tie with a shiny golden upward arrow pin. Bottom-center (DioneeCroqueuse): fierce magenta-and-lime carnivorous flytrap plant with huge chomping white teeth and neon green drool. Bottom-right (ChampiAcide): cheeky purple toxic mushroom with glowing lime-green spots, twin shoulder spore nozzles and glowing green eyes. Centered bust crop.`
- **Découpage & Sorties (`finaux/portraits/plants/`) :**
  - `(1,1)` `Portrait_CactusTungTung.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,1)` `Portrait_BambouSniper.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,1)` `Portrait_OignonPleureur.png` (`256×256`) → Écrans `1, 2, 3, 4, 5`
  - `(1,2)` `Portrait_TrefleStonks.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 10`
  - `(2,2)` `Portrait_DioneeCroqueuse.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,2)` `Portrait_ChampiAcide.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`

### Planche 13 — `nb3_grid_portraits_plants_3.png` (Vague 3 • `3×2` • `3:2`) — Plantes #13 à #18
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium bust portraits of quirky monster garden plants facing three-quarter right, on a flat solid pure magenta #FF00FF background, no grid lines, no ground shadows, no text, no letters. Bold #121E2A outline, vinyl-toy 3D shading, expressive faces readable at 48px. Top-left (CitrouilleBunker): stoic armored orange pumpkin fortress wearing riveted dark-steel bunker helmet and visor. Top-center (OrchideeAimant): sleek neon pink-and-silver orchid flower shaped like a glowing horseshoe magnet with floating sparkle arcs. Top-right (MaisPopcorn): cheerful golden corn cob character with explosive fluffy buttered popcorn popping out on top of its head. Bottom-left (BombaBrainrot): crazy-grinning crimson cherry-bomb head with sparking lit fuse, leaf sprout and black-yellow hazard armor chest. Bottom-center (AnanasBass): groovy golden pineapple DJ wearing oversized glowing neon-cyan headphones and golden shutter shades. Bottom-right (LotusCristal): serene translucent ice-blue geometric crystal lotus flower glowing with prismatic white highlights. Centered bust crop.`
- **Découpage & Sorties (`finaux/portraits/plants/`) :**
  - `(1,1)` `Portrait_CitrouilleBunker.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,1)` `Portrait_OrchideeAimant.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,1)` `Portrait_MaisPopcorn.png` (`256×256`) → Écrans `1, 2, 3, 4, 5`
  - `(1,2)` `Portrait_BombaBrainrot.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,2)` `Portrait_AnanasBass.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,2)` `Portrait_LotusCristal.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 10`

### Planche 14 — `nb3_grid_portraits_plants_4.png` (Vague 3 • `3×2` • `3:2`) — Plantes #19 à #21 + 3 Herbes Criardes
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium bust portraits of quirky monster plants and screaming weeds facing three-quarter right, on a flat solid pure magenta #FF00FF background, no grid lines, no ground shadows, no text, no letters. Bold #121E2A outline, vinyl-toy 3D shading, expressive faces readable at 48px. Top-left (BananeGlissade): cheeky bright yellow banana character half-peeled like a mischievous trap with cool grin. Top-center (RafflesiaToxique): cyberpunk neon purple-and-lime giant rafflesia blossom bubbling with toxic green glow in its center. Top-right (DragonfruitOmega): majestic mythic dragonfruit warrior with hot-pink scales, golden horns and swirling cosmic brainrot aura. Bottom-left (Paniquille): hysterical pink-and-green screaming garden weed with popping wide eyes and open panicked mouth. Bottom-center (PitiePousse): adorable trembling pale-green baby sprout weed with giant watery pleading puppy eyes and a tiny dew drop. Bottom-right (TruffeRoi): smug royal violet-black truffle mushroom weed wearing a gleaming spiked neon-gold crown. Centered bust crop.`
- **Découpage & Sorties (`finaux/portraits/plants/` & `finaux/portraits/weeds/`) :**
  - `(1,1)` `Portrait_BananeGlissade.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(2,1)` `Portrait_RafflesiaToxique.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 6`
  - `(3,1)` `Portrait_DragonfruitOmega.png` (`256×256`) → Écrans `1, 2, 3, 4, 5, 7, 10`
  - `(1,2)` `Portrait_Weed_Paniquille.png` (`256×256`) → Écrans `5, 9`
  - `(2,2)` `Portrait_Weed_PitiePousse.png` (`256×256`) → Écrans `5`
  - `(3,2)` `Portrait_Weed_TruffeRoi.png` (`256×256`) → Écrans `5, 7`

### Planche 15 — `nb3_grid_portraits_zombies_6.png` (Vague 3 • `3×2` • `3:2`) — 6 Zombies Emblématiques
- **Fond :** Uni plat `#FF00FF`.
- **Prompt Nano Banana 3 :**
  > `3x2 grid of 6 isolated cartoon premium vinyl-pop bust portraits of goofy Brainrot zombies facing three-quarter left, on a flat solid pure magenta #FF00FF background, no grid lines, no ground shadows, no text, no letters. Bold #121E2A outline, saturated colors, distinct silhouettes readable at 48px. Top-left (ZombieBasique): goofy olive-green classic cartoon zombie with huge mismatched popping eyes, crooked teeth and messy red tie. Top-center (ZombieBouclier): armored green-grey riot zombie holding a thick metallic steel-blue riot shield plate in front. Top-right (ZombieParkour): energetic athletic zombie wearing a bright yellow headband and holding a striped vaulting pole. Bottom-left (ZombieCatapulte): sneaky red-capped zombie grinning beside a miniature wooden catapult loaded with a hot cheesy pizza slice. Bottom-center (ZombieTitanChantier): massive bulky construction titan zombie wearing a yellow hard hat and gripping a heavy jackhammer. Bottom-right (ZombieBoss): imposing colossal purple-tinted zombie boss wearing spiky neon-violet shoulder armor and a cracked golden crown. Centered bust crop.`
- **Découpage & Sorties (`finaux/portraits/zombies/`) :**
  - `(1,1)` `Portrait_ZombieBasique.png` (`256×256`) → Écrans `1, 5, 6`
  - `(2,1)` `Portrait_ZombieBouclier.png` (`256×256`) → Écrans `1, 5, 6`
  - `(3,1)` `Portrait_ZombieParkour.png` (`256×256`) → Écrans `1, 5, 6`
  - `(1,2)` `Portrait_ZombieCatapulte.png` (`256×256`) → Écrans `1, 5, 6`
  - `(2,2)` `Portrait_ZombieTitanChantier.png` (`256×256`) → Écrans `1, 5, 6, 10`
  - `(3,2)` `Portrait_ZombieBoss.png` (`256×256`) → Écrans `1, 5, 6, 7, 10`

---

## 5. Récapitulatif de Couverture des 10 Écrans

| Écran | Planches NB3 Consommatrices |
| :--- | :--- |
| `01_hud_combat` | P01, P02, P03, P04, P06, P08, P09, P10, P11, P12, P13, P14, P15 |
| `02_barre_plantes` | P01, P02, P03, P04, P06, P07, P10, P11, P12, P13, P14 |
| `03_boutique` | P01, P02, P03, P04, P06, P07, P09, P10, P11, P12, P13, P14 |
| `04_labo` | P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12, P13, P14 |
| `05_codex` | P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12, P13, P14, P15 |
| `06_game_over` | P01, P02, P03, P04, P05, P06, P11, P12, P13, P14, P15 |
| `07_recompenses` | P01, P02, P03, P04, P06, P07, P09, P10, P11, P14, P15 |
| `08_parametres` | P01, P02, P04, P09 |
| `09_tutoriel` | P01, P02, P03, P04, P06, P10, P11, P14 |
| `10_ecrans_futurs` | P01, P02, P03, P04, P07, P08, P09, P10, P11, P12, P13, P14, P15 |
