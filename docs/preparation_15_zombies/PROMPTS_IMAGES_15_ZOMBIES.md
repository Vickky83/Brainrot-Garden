# Préparation Complète des Images — Les 15 Prochains Zombies de Brainrot Garden

> **Dossier isolé :** `docs/preparation_15_zombies/` (aucune image générée maintenant, zéro modification du jeu).  
> **Documents associés :** [PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md) • [CATALOGUE_ACCESSOIRES_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md) • [MECANIQUES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md)  
> **Règle d'or :** Toutes les images restent **100 % liées à la future 3D** : même personnage, mêmes proportions du rig 17 os, mêmes couleurs, mêmes accessoires et même échelle dans toutes les vues, style **cartoon propre, moderne et plus lisse** (jamais de low-poly facetté).

---

## 1. Références de Style à Garder à Côté (en lecture seule)

Lorsqu'on lancera la génération d'images plus tard, garder ces 3 références sous la main :
- **Style zombies officiel (Fusion A — Vinyl Chaos Pop) :** [fusion_A_vinyl_chaos_pop.png](file:///c:/Users/steve/Desktop/Roblox/docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png)
- **Qualité lisse cartoon propre des 15 nouvelles plantes :** [01_MentheChill/plante_complete.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/images/01_MentheChill/plante_complete.png)
- **Ambiance générale Brainrot Garden :** [v2_01_brainrot_max_overdrive.jpg](file:///c:/Users/steve/Desktop/Roblox/moodboard_fusion/images/v2_01_brainrot_max_overdrive.jpg)

---

## 2. Les 17 Images Prévues par Zombie (Chaîne de Cohérence Stricte)

Pour chaque dossier `images/XX_NomZombie/`, on suit toujours cet ordre exact afin que **chaque nouvelle image s'appuie sur `01_principal_3q_avant.png`** (même visage, mêmes couleurs, mêmes accessoires, même échelle) :

| # | Fichier prévu | Contenu exact |
| :-: | :--- | :--- |
| **01** | `01_principal_3q_avant.png` | **Image maître** : personnage entier de la tête aux pieds en **trois-quarts avant**, pose neutre expressive, fond studio bleu-ardoise sombre (`#141D2B → #24394E`). |
| **02** | `02_vue_face.png` | Vue strictement de **face** (orthogonale propre, bras légèrement écartés pour la 3D, même échelle). |
| **03** | `03_vue_dos.png` | Vue strictement de **dos** (montrant le harnais, le sac dorsal, la ceinture et l'arrière du casque). |
| **04** | `04_vue_profil_gauche.png` | Vue de **profil gauche** (90° exact, montrant la profondeur du sac, de la tête et des pieds). |
| **05** | `05_vue_profil_droit.png` | Vue de **profil droit** (90° exact, montrant l'arme ou l'accessoire tenu à droite). |
| **06** | `06_vue_3q_arriere.png` | Vue **trois-quarts arrière** (135° propre, pour vérifier le raccord dos/épaules/accessoires). |
| **07** | `07_vue_dessus.png` | Vue **du dessus** (plongée 90° sur case neutre, pour vérifier la largeur et l'encombrement). |
| **08** | `08_pose_attente.png` | Pose **d'attente (`Idle`)** propre à ce zombie. |
| **09** | `09_pose_marche.png` | Pose **de marche / course (`Walk`/`Run`)** propre à ce zombie. |
| **10** | `10_pose_attaque_speciale.png` | Pose **d'attaque ou de capacité spéciale** avec effet visuel propre et léger (ne cache jamais la silhouette). |
| **11** | `11_pose_touche.png` | Pose **touché (`Hit`)** : recul comique, expression surprise, accessoire qui vibre. |
| **12** | `12_pose_mort.png` | Pose **de mort (`Death`)** : chute cartoon en arrière / accessoires qui sautent (jamais gore). |
| **13** | `13_vue_explosee_accessoires.png` | **Vue découpée / explosée** : zombie debout au centre et ses accessoires (casque, sac, bouclier, arme, ceinture, chaussures) nettement séparés autour de lui. |
| **14** | `14_variation_A_base.png` | **Variation A (Base)** : version officielle du jeu (même cadrage 3/4 avant). |
| **15** | `15_variation_B_secondaire.png` | **Variation B (Secondaire)** : même personnage/rig/échelle, palette secondaire + 1 petit détail léger. |
| **16** | `16_variation_C_prestige.png` | **Variation C (Spéciale / Prestige)** : même personnage/rig/échelle, palette prestige/or/néon + petit ornement léger. |
| **17** | `17_planche_variations_ABC.png` | **Planche A / B / C côte à côte** sur une seule image à la même échelle pour vérifier l'harmonie. |

---

## 3. Modèles Universels de Prompts (à Combiner avec `01_principal_3q_avant.png`)

> **Important :** Les prompts sont rédigés en anglais simple pour obtenir des formes lisses et propres chez les générateurs d'images, avec les points de contrôle en français pour chaque zombie.

### Bloc de style commun (à garder dans tous les prompts)
```text
Modern smooth 3D cartoon vinyl-toy game character render in Roblox / PvZ Garden Warfare stylized finish, smooth clean rounded shapes with crisp readable bevels (NOT faceted low-poly, NOT realistic, NOT gritty gore), vibrant saturated colors, expressive asymmetric cartoon zombie eyes, standing firmly on a flat dark slate-blue studio floor (#141D2B to #24394E) with soft studio rim lighting. Exact same character proportions compatible with a 17-bone cartoon humanoid rig, mobile-friendly chunky shapes, zero text, zero letters, zero logos, zero watermark.
```

### Modèles de déclinaison pour les vues 02 à 17 (en fournissant `01_principal_3q_avant.png` comme image de référence)
- **Vues tournantes (`02_vue_face`, `03_vue_dos`, `04_vue_profil_gauche`, `05_vue_profil_droit`, `06_vue_3q_arriere`, `07_vue_dessus`) :**
  ```text
  Keep the EXACT same zombie character, face, colors, clothes, accessories, proportions and scale as the reference image. Show full body strictly in [FRONT VIEW / BACK VIEW / LEFT SIDE PROFILE / RIGHT SIDE PROFILE / THREE-QUARTER BACK VIEW / TOP-DOWN 90-DEGREE VIEW], neutral standing pose, feet flat on the floor, centered on the exact same dark slate-blue studio backdrop, smooth modern cartoon vinyl-toy finish, zero text, zero watermark.
  ```
- **Poses (`08_pose_attente`, `09_pose_marche`, `10_pose_attaque_speciale`, `11_pose_touche`, `12_pose_mort`) :**
  ```text
  Keep the EXACT same zombie character, colors, accessories and scale as the reference image. Full body three-quarter front view on the same dark slate-blue studio backdrop, showing a dynamic readable [IDLE / WALKING / SPECIAL ATTACK / HIT RECOIL / CARTOON KNOCKOUT DEFEAT] pose: [description spécifique de la pose]. Keep the silhouette and face clearly visible, clean cartoon effect only if needed, zero gore, zero text.
  ```
- **Vue explosée des accessoires (`13_vue_explosee_accessoires`) :**
  ```text
  Keep the EXACT same zombie character, colors, proportions and scale as the reference image. Clean 3D game asset exploded-parts breakdown sheet on a dark slate-blue studio backdrop: the zombie stands upright in the center while its main detachable gear pieces ([liste exacte des accessoires]) float neatly separated around the body with generous empty space between every piece, showing clean attachment faces for 3D modeling. Smooth modern cartoon vinyl-toy style, zero text, zero labels, zero arrows.
  ```
- **Variations B & C (`15_variation_B_secondaire`, `16_variation_C_prestige`) + Planche (`17_planche_variations_ABC`) :**
  ```text
  Keep the EXACT same zombie silhouette, body proportions, 17-bone posture, pose and scale as the reference image. Recolor and restyle into [Variation B / Variation C]: [changements exacts de couleurs et petit détail léger]. Same dark slate-blue studio backdrop, smooth modern cartoon vinyl-toy style, zero text.
  ```

---

## 4. Prompts Maîtres & Variations A / B / C des 15 Zombies

### Lot 1 — Trio Prioritaire (Validation du Style)

#### 01. Zombie Infirmier Patch (`01_ZombieInfirmier`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a funny clumsy zombie medic healer. Medium proportions, slightly leaning forward, light olive-green vinyl skin, big enthusiastic asymmetric cartoon eyes, crooked teeth, turquoise surgical mask pulled down under chin, pink tongue peeking out. Wearing a short off-white medic coat slightly splashed with bright neon-mint gel, turquoise medical pants with a chunky beige bandage on one knee, white chunky medical sneakers with neon-mint soles, utility belt with small medical pouches. On the back: a chunky rounded white-and-turquoise backpack holding a glossy bright neon-mint healing gel tank strapped cleanly to the chest. On the head: a jaunty tilted white nurse cap with a bold red cartoon plus emblem. Right hand holds a chunky plastic white-and-neon-mint cartoon syringe blaster, left hand holds a big smiling beige bandage. Friendly absurd PvZ vibe, smooth clean shapes, zero text.
  ```
- **Poses clés :** Attente = sautille en jonglant avec sa seringue ; Marche = petits pas trottinants penchés en avant ; Spécial = vise devant avec jet de gouttes vertes et petits `+` ; Touché = sursaut comique ; Mort = tombe assis en arrière, calotte qui saute.
- **Vue explosée :** calotte d'infirmier, sac médical dorsal, ceinture à poches, pistolet-seringue, gros pansement, chaussures médicales.
- **Variations :** **A (Base)** blanc/turquoise/vert soin • **B (Secondaire)** bleu nuit clair, bandes jaune sécurité, gel menthe clair, bandeau miroir médical • **C (Prestige)** blouse gris-perle & or, sac chrome & vert émeraude, petite visière dorée sur la calotte.

#### 02. Zombie Catapulte Pizza (`02_ZombieCatapulte`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a hilarious tall slender pizza-delivery catapult zombie. Olive-green vinyl skin, one eye squinting to aim far ahead, funny cartoon tomato-sauce mustache, big excited grin. Wearing a red-and-white striped delivery polo, short white apron with small red sauce spot, blue jeans, chunky red-and-white delivery sneakers, padded red cartoon oven mitts (right hand gripping a lever handle, left hand holding a chunky cheesy pizza slice). Strapped securely to the back with a dark harness: a compact red insulated pizza-delivery box topped with a chunky metallic catapult spoon arm holding a hot cardboard pizza box oozing glossy melted yellow cheese. On the head: a red delivery cap with flipped-up brim. Smooth clean toy shapes, zero text, zero letters on the box.
  ```
- **Poses clés :** Attente = penche en arrière en jaugeant la cible ; Marche = grandes enjambées chargées ; Spécial = bascule en avant pour catapulter la boîte pizza avec petites étincelles orange ; Touché = recule surpris ; Mort = s'étale en arrière, boîte ouverte à côté.
- **Vue explosée :** casquette de livreur, caisse-catapulte dorsale, boîte pizza chaude, gants de four, baskets.
- **Variations :** **A (Base)** rouge pizzeria, kraft beige, fromage jaune • **B (Secondaire)** vert/jaune taco épicé, caisse orange piment, bandeau flamme sur la casquette • **C (Prestige)** noir carbone et or, caisse rouge rubis et or, petite couronne flamme dorée sur la casquette.

#### 03. Zombie Perche Parkour (`03_ZombieParkour`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a lean athletic parkour pole-vault zombie in energetic ready stance. Pale mint-green vinyl skin, wide hyped cartoon eyes, confident toothy smirk. Wearing a sleek neon-yellow sleeveless sport jersey with bold black diagonal stripes, black athletic shorts with neon-yellow trim, electric-blue knee pads, chunky black-and-neon-yellow running sneakers, electric-blue wristbands and black fingerless gloves. On the head: a spiky dark hair tuft held by a bold black-and-electric-blue sports headband. Holding a compact smooth neon-yellow and black vaulting pole diagonally across the body with a thick glossy electric-blue rubber tip (pole length about 1.1x character height). Smooth modern cartoon forms, zero text, zero numbers.
  ```
- **Poses clés :** Attente = rebondit sur les genoux en faisant tourner la perche ; Marche = sprint rapide penché bas ; Spécial = bond athlétique groupé en l'air sur sa perche avec arc bleu ; Touché = trébuche en arrière ; Mort = s'aplatit comiquement jambes en l'air.
- **Vue explosée :** bandeau sport, perche de saut, genouillères bleues, mitaines, baskets sport.
- **Variations :** **A (Base)** jaune fluo, noir carbone, bleu électrique • **B (Secondaire)** gris clair, bandes orange corail, perche blanc/corail, lunettes sport sur le front • **C (Prestige)** bleu nuit mat, bandes cyan & magenta néon, perche chrome à embouts brillants.

---

### Lot 2 — Blindés, Chargeur & Élémentaires

#### 04. Zombie Bélier Frigo (`04_ZombieBelier`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a wide stocky heavy ramming zombie carrying a retro refrigerator door as a battering shield. Dark olive-green vinyl skin, fierce square jaw, angry furrowed brows peeking clearly over the top edge of the door. Wearing a thick steel-grey padded mover jacket with bold yellow-and-black hazard stripes on the shoulders, heavy waist support belt, dark grey work pants with black knee pads, chunky steel-toe work boots, thick black-and-yellow gloves. On the head: a glossy grey-and-yellow football helmet. Held tightly in front of the chest (leaving eyes and knees clearly visible): a chunky rounded cream-white enameled retro fridge door with a shiny chrome handle, yellow-and-black bumper strip at the bottom, and four colorful chunky magnets (red, cyan, lime, yellow). Smooth clean forms, zero text.
  ```
- **Poses clés :** Attente = piétine comme un taureau ; Marche = charge basse tête rentrée ; Spécial = coup de bélier violent avec onde jaune devant la porte ; Touché = secousse lourde ; Mort = tombe en arrière, porte renversée devant.
- **Vue explosée :** casque football, porte de frigo avec aimants, épaulettes, ceinture de force, bottes lourdes.
- **Variations :** **A (Base)** porte blanc crème, casque gris/jaune • **B (Secondaire)** porte vert menthe rétro, autocollants bleus, casque turquoise • **C (Prestige)** porte coffre-fort gris anthracite à boulons et roue dorés, casque noir et or.

#### 05. Zombie Casserole Chef (`05_ZombieChefMetal`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a plump comedic armored zombie chef covered in shiny metal cookware. Apple-olive vinyl skin, round chubby cheeks, funny curled black mustache, tongue poking out the side. Wearing a big shiny stainless-steel cooking pot upside-down on the head like a giant helmet with two chunky copper handles (leaving eyes and funny face clearly visible), a white chef apron with a red neckerchief, a round shiny steel pot lid strapped across the belly like a breastplate, black-and-white checkered chef pants, chunky black kitchen work boots. Right hand holds a heavy cartoon cast-iron frying pan, left hand holds a chunky steel soup ladle. Smooth glossy metal and vinyl finish, zero text.
  ```
- **Poses clés :** Attente = tape doucement sa louche sur sa poêle ; Marche = démarche lourde et dandinante ; Spécial = grand coup de poêle comique avec éclat argenté ; Touché = marmite qui tremble ; Mort = tombe assis, marmite basculée sur le côté.
- **Vue explosée :** grosse marmite inox, couvercle-plastron, poêle à frire, louche, ceinture, bottes noires.
- **Variations :** **A (Base)** inox argent, foulard rouge, carreaux noir/blanc • **B (Secondaire)** marmite cuivre brillant, tablier crème, foulard bleu marine, grosse spatule bois • **C (Prestige)** marmite noir satiné et or, veste de grand chef noire à boutons or, poêle dorée.

#### 06. Zombie Baril Toxique (`06_ZombieBarilTox`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a hunched heavy industrial worker zombie carrying a leaking toxic barrel on his right shoulder. Dark olive vinyl skin, funny wide yellow eyes peeking above a chunky black cartoon gas mask with two round yellow-green filters. Wearing a bright hazard-yellow protective jumpsuit with black reflective stripes, utility belt with two glossy lime-green vials, thick black rubber gloves and heavy black boots with bright lime splashes. On the head: a matte-black industrial safety helmet with yellow stripe. Resting firmly on his right shoulder held by his right hand: a dented yellow-and-black cylindrical industrial barrel with thick glossy cartoon neon-lime sludge overflowing smoothly over the cracked top rim (clean solid shapes, no messy fog). Smooth vinyl-toy finish, zero text, zero hazard symbols with letters.
  ```
- **Poses clés :** Attente = penche sous le baril en le tapotant ; Marche = démarche asymétrique lourde ; Spécial = bascule le baril devant pour projeter une gerbe de boue verte brillante ; Touché = vacille ; Mort = s'effondre à côté du baril couché.
- **Vue explosée :** casque sécurité, masque à gaz, gros baril toxique, ceinture à fioles, bottes caoutchouc.
- **Variations :** **A (Base)** jaune danger, boue vert fluo, casque noir • **B (Secondaire)** combinaison gris/orange chantier, boue violette toxique, casque blanc • **C (Prestige)** combinaison blanc labo/carbone, baril chrome à anneaux néon lime, lampe frontale brillante sur le casque.

#### 07. Zombie Frigo-Gel DJ (`07_ZombieCryo`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a bundled-up frost-blaster zombie wearing a puffy glacier-blue winter parka. Pale blue-green vinyl skin, bright frost-blue nose, chattering teeth grin, white-framed glossy blue mirror ski goggles resting on the forehead. Wearing a chunky glacier-blue winter puffer coat with thick white fur collar, dark-navy quilted snow pants, chunky white-and-blue winter boots, thick navy mittens. On the head: a cozy white-and-navy fur ushanka hat with short side flaps. Strapped to the back: twin glossy white-and-glacier-blue frost tanks with cyan gauges. Held in front with both hands: a chunky white, chrome and cyan snow-blower cannon tipped with three clean opaque glossy cyan ice crystals. Smooth modern cartoon shapes, zero text.
  ```
- **Poses clés :** Attente = frissonne comiquement en tenant son canon ; Marche = pas lourds stables ; Spécial = souffle un cône glacé propre de son canon avec cristaux brillants ; Touché = recule gelé ; Mort = tombe en arrière dans un petit tas de flocons cartoon.
- **Vue explosée :** chapka, lunettes de ski, doubles bonbonnes dorsales, canon à neige, bottes de neige.
- **Variations :** **A (Base)** parka bleu glacier, chapka blanc/bleu nuit • **B (Secondaire)** parka vert menthe glacé, bonnet rayé blanc/turquoise, bonbonnes argentées • **C (Prestige)** parka bleu nuit à reflets prismatiques violet-cyan, lunettes dorées, gros cristal saphir sur la bonbonne.

---

### Lot 3 — Mobilité, Pillage, Essaim & Soutien

#### 08. Zombie Roller Slalom (`08_ZombieRoller`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a playful retro roller-skating zombie leaning smoothly forward with arms out for balance. Mint-green vinyl skin, cheeky wide grin with pink tongue out, funky triangular pink-and-yellow retro sunglasses. Wearing a bright coral-pink sleeveless retro vest over a sunny-yellow t-shirt, turquoise waist fanny pack, light-blue denim shorts, tall white-and-pink striped socks, turquoise elbow pads, yellow wristbands. On the head: a glossy turquoise round skate helmet with yellow stripe and coral-pink retro headphones. On the feet: chunky turquoise retro quad roller skates with four thick bright-yellow wheels per skate sitting flat on the floor. Vibrant clean 80s toy aesthetic, zero text.
  ```
- **Poses clés :** Attente = se balance souplement sur ses patins ; Marche = patinage croisé fluide bras écartés ; Spécial = grand dérapage incliné latéral avec lignes rose/turquoise ; Touché = mouline des bras en perte d'équilibre ; Mort = glisse sur le dos patins en l'air.
- **Vue explosée :** casque skate + écouteurs, lunettes rétro, sac banane, coudières, patins 4 roues.
- **Variations :** **A (Base)** gilet rose corail, patins turquoise à roues jaunes • **B (Secondaire)** gilet vert lime, patins orange mandarine à roues blanches, visière sport • **C (Prestige)** gilet violet synthwave irisé, patins chrome à roues magenta/cyan brillantes.

#### 09. Zombie Ruche Drones (`09_ZombieRuche`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a tech-swarm zombie operator carrying a hexagonal drone hive on his back. Olive-green vinyl skin, excited tinkerer grin, round chrome-and-orange glowing pilot goggles over his eyes. Wearing a matte-black technical vest with bold bee-yellow side stripes, black cargo pants with hexagonal yellow knee pads, utility belt with yellow battery packs, chunky black-and-orange tech sneakers, yellow tech gloves. On the head: a matte-black helmet topped with a thick chunky orange radar dish antenna. Strapped securely to the back: a chunky rounded bee-yellow and black hexagonal hive backpack with three glowing circular orange launch pods peeking above the shoulders. Left hand holds a chunky grey drone controller with glowing orange screen. Smooth clean shapes, zero text.
  ```
- **Poses clés :** Attente = pianote sur sa télécommande ; Marche = marche concentrée yeux sur l'écran ; Spécial = appuie fort sur le bouton et pointe en avant pendant que 3 mini-drones ronds jaunes/noirs jaillissent ; Touché = secoue la télécommande ; Mort = tombe à plat, antenne tordue.
- **Vue explosée :** casque antenne, lunettes pilote, sac-ruche hexagonal, 1 mini-drone abeille simple, télécommande, baskets tech.
- **Variations :** **A (Base)** jaune abeille, noir mat, voyants orange • **B (Secondaire)** gris acier, bandes cyan électrique, double antenne • **C (Prestige)** noir satiné et or métallisé, alvéoles magenta-or, couronne d'antenne dorée.

#### 10. Zombie Aspirateur Cash (`10_ZombieAspiCash`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a sneaky hyperactive janitor zombie carrying a retro cash-vacuum backpack. Light olive-green vinyl skin, greedy wide eyes looking excitedly forward-down, mischievous grin. Wearing a teal-blue janitor jumpsuit with bright coral-orange chest pocket and cuffs, chunky orange-yellow cleaning gloves, chunky grey-and-orange sneakers. On the head: a tilted teal-blue janitor cap with coral-orange stripe. Strapped to the back: a rounded retro coral-orange vacuum tank with a glossy opaque painted golden window packed with shiny gold coins (clean glossy painted look, no heavy transparency). Held forward in both hands: a chunky chrome funnel vacuum nozzle connected by a short thick dark hose. Smooth clean cartoon style, zero text, zero dollar signs.
  ```
- **Poses clés :** Attente = balaye le sol du regard et de la buse ; Marche = course nerveuse courbée ; Spécial = aspire une pièce dorée dans sa buse avec spirale brillante ; Touché = serre son sac ; Mort = explose joyeusement en pluie de pièces d'or cartoon.
- **Vue explosée :** casquette concierge, réservoir aspirateur dorsal, buse chrome + tuyau court, gants, baskets.
- **Variations :** **A (Base)** aspirateur orange-corail, tenue bleu pétrole • **B (Secondaire)** aspirateur jaune citron, tenue vert menthe sombre, casquette retournée • **C (Prestige)** aspirateur chrome et or, tenue bleu nuit à bandes or, mini-antenne éclair sur la casquette.

#### 11. Zombie Disco Miroir (`11_ZombieMiroir`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a proud groovy disco zombie holding a shiny mirror-ball reflector shield. Olive-green vinyl skin, stylish star-shaped golden sunglasses, huge dazzling smile with one gold tooth. Wearing a crisp white disco jacket with big sparkly purple lapels, big golden disco-ball medallion on the chest, white flared trousers with purple side stripes, chunky silver-and-gold platform disco shoes. On the head: a huge smooth sculpted dark-purple afro hairdo with a shiny gold pick comb tucked in the side. Right hand points proudly upward in a classic disco finger pose; left hand holds a large glossy rounded rectangular mirror-ball shield framed in purple and gold (clean painted reflective silver tiles pattern, smooth surface). Smooth vinyl-toy finish, zero text.
  ```
- **Poses clés :** Attente = pointe le ciel en rythme disco ; Marche = pas glissés fiers et chaloupés ; Spécial = avance son panneau miroir avec un gros flash blanc-violet ; Touché = lunettes qui glissent ; Mort = pose théâtrale au sol bras en étoile.
- **Vue explosée :** coupe afro + peigne or, lunettes étoile, panneau miroir disco, médaillon, chaussures compensées.
- **Variations :** **A (Base)** costume blanc, panneau argent/violet • **B (Secondaire)** costume bleu ciel & or, panneau turquoise-argent, lunettes rondes cyan • **C (Prestige)** costume noir pailleté or, panneau prismatique rose-cyan-or, mini-boule à facettes dans l'afro.

#### 12. Zombie Tambour Hype (`12_ZombieTambour`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of an ultra-hyped marching-band drummer zombie. Olive-green vinyl skin, puffed energetic cheeks, wide excited eyes, big goofy grin with a tiny gold whistle at the corner of the mouth. Wearing a bright red marching-band jacket with shiny gold trim and chunky gold shoulder epaulets, royal-blue parade pants with gold side stripe, glossy black parade boots with gold cuffs, crisp white gloves. On the head: a tall royal-blue and gold cylindrical shako marching hat topped with a bold thick sculpted red plume. Suspended high on the chest/upper belly by crossed white straps (leaving legs completely free): a chunky round white, red and gold marching bass drum. Both hands hold chunky wooden drumsticks with red-and-white padded tips. Smooth clean cartoon shapes, zero text.
  ```
- **Poses clés :** Attente = tape un rythme léger alterné ; Marche = marche militaire comique genoux très hauts ; Spécial = lève haut les deux mailloches et frappe un gros coup d'onde dorée ; Touché = chapeau qui penche ; Mort = tombe assis, tambour posé sur les genoux.
- **Vue explosée :** haut chapeau à plume, grosse caisse, mailloches, épaulettes or, bottes parade.
- **Variations :** **A (Base)** veste rouge, pantalon bleu royal, tambour blanc/rouge/or • **B (Secondaire)** veste vert émeraude & argent, pantalon blanc, plume jaune vif • **C (Prestige)** veste violet impérial & or brillant, tambour noir/or, double plume lumineuse or/magenta.

---

### Lot 4 — Spéciaux de Fin de Vague & Mini-Boss

#### 13. Zombie Fumée Ninja (`13_ZombieFumee`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a mischievous sneaky ninja zombie in a compact crouching ready stance. Grey-green vinyl skin visible around bright expressive asymmetric eyes glowing light violet-white, wrapped in a sleek deep-indigo ninja hood and fitted tunic with grey chest cross-straps, grey wrist wraps, black fingerless gloves, indigo ninja pants with grey shin wraps and sleek black-and-violet ninja sneakers. On the head: a bold bright-red ninja headband with a shiny chrome forehead plate and two chunky short sculpted red ribbon tails angled backward. Around the waist: a bright-red utility belt carrying two big glossy neon-violet smoke orbs. Right hand holds a glowing neon-violet smoke bomb ready to slam down. Smooth clean shapes, no messy dark fog hiding the body, zero text.
  ```
- **Poses clés :** Attente = garde ninja basse faisant sauter sa boule ; Marche = course ninja bras tendus en arrière ; Spécial = claque la boule fumigène au sol avec un anneau violet propre ; Touché = recule en roulant des épaules ; Mort = s'effondre dans un petit "POUF" violet cartoon.
- **Vue explosée :** bandeau rouge à plaque chrome, boules fumigènes violettes, ceinture, protège-bras, chaussures ninja.
- **Variations :** **A (Base)** indigo, bandeau rouge, fumée violette • **B (Secondaire)** tenue blanc neige/gris clair, bandeau bleu cyan, fumée bleu glacier • **C (Prestige)** noir carbone & motifs or, bandeau magenta brillant, boules fumigènes or et violet.

#### 14. Zombie Poupée Gigogne (`14_ZombieGigogne`)
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a hilarious round heavy matryoshka nesting-doll zombie tank. Light olive-green vinyl skin framed inside a circular cream-wood face opening, cute painted rosy doll cheeks, goofy asymmetric wide eyes and silly grin. Its entire plump egg-shaped torso is a glossy lacquered cherry-red painted wooden nesting-doll shell decorated with bold clean cyan and gold folk-pop geometric shapes, split horizontally around the middle by a thick gleaming gold seam line. Short stubby olive arms with cyan mittens emerge cleanly from gold-rimmed side openings; short sturdy legs wearing chunky red-and-gold sneakers peek from the bottom. On the head: a glossy red-and-gold sculpted doll hood-scarf with a chunky cyan bow on the side. Smooth toy-lacquer finish, zero text.
  ```
- **Poses clés :** Attente = se balance en culbuto ; Marche = gros dandinement gauche-droite ; Spécial = gros coup de ventre ; Touché = joint doré qui brille et tremble ; Mort = coque ouverte en deux laissant sortir 2 petits zombies gigognes rapides.
- **Vue explosée :** capuche laquée à nœud cyan, demi-coque supérieure, demi-coque inférieure, mitaines, baskets.
- **Variations :** **A (Base)** rouge laqué, motifs cyan/or, bois crème • **B (Secondaire)** blanc porcelaine vernie, motifs bleu cobalt et rose, nœud jaune • **C (Prestige)** noir laqué brillant, motifs or métallisé et violet néon, petit diadème doré sur la capuche.

#### 15. Zombie Titan Chantier (`15_ZombieTitanChantier`) — *Mini-Boss*
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full body three-quarter front view of a towering massive construction-foreman mini-boss zombie (about 1.35x normal zombie scale, broad heroic-brute shoulders). Dark olive-green vinyl skin, big square tough jaw with clean painted stubble, thick angry eyebrows, bright glowing yellow eyes and a fierce comedic smirk. Wearing a bright excavator-yellow high-visibility safety vest with bold black hazard stripes over a dark grey shirt, massive gunmetal shoulder pads, oversized heavy tool belt, charcoal work pants with thick yellow knee armor, huge steel-toe work boots with orange soles, heavy black-and-yellow work gloves. On the head: a heavy armored excavator-yellow construction hard hat topped with a big glossy bright-orange warning beacon dome. Holding a massive chunky yellow, black and chrome cartoon jackhammer firmly in front with both hands. Smooth clean vinyl-toy boss style, zero text.
  ```
- **Poses clés :** Attente = appuyé lourdement sur son marteau-piqueur ; Marche = pas de géant pesants ; Spécial = plante son marteau-piqueur dans le sol avec onde orange et gyrophare allumé ; Touché = grogne en encaissant ; Mort = tombe lourdement en arrière, casque qui roule.
- **Vue explosée :** casque à gyrophare orange, grosses épaulières acier, marteau-piqueur géant, ceinture à outils, bottes blindées.
- **Variations :** **A (Base)** jaune pelleteuse, bandes noires, gyrophare orange • **B (Secondaire)** rouge démolition, bandes blanches, marteau acier sombre, gyrophare bleu • **C (Prestige)** armure noir carbone et plaques or, marteau-piqueur chrome/or à pointe cyan, double gyrophare doré.

---

## 5. Prompts des 3 Planches Comparatives 5 par 5 (Contrôle d'Échelle)

À générer en fin de lot pour vérifier côte à côte que les tailles, silhouettes et couleurs se distinguent parfaitement :

- **Planche 01 à 05 (`images/planche_comparative_01_a_05.png`) :**
  ```text
  Wide 3D smooth modern cartoon vinyl-toy character lineup of 5 distinct zombie enemies standing side-by-side on a dark slate-blue studio floor, zero text, zero overlap: (1) medium white-and-turquoise zombie medic with neon-mint gel backpack and syringe blaster; (2) tall slender red pizza-delivery zombie with back pizza catapult box; (3) lean athletic neon-yellow parkour zombie holding a black-and-blue vaulting pole; (4) wide stocky steel-grey ramming zombie holding a white retro fridge door with colorful magnets; (5) plump chef zombie wearing a shiny stainless-steel pot on his head holding a frying pan. Clear height and silhouette contrast, smooth lighting.
  ```
- **Planche 06 à 10 (`images/planche_comparative_06_a_10.png`) :**
  ```text
  Wide 3D smooth modern cartoon vinyl-toy character lineup of 5 distinct zombie enemies standing side-by-side on a dark slate-blue studio floor, zero text, zero overlap: (1) hunched hazard-yellow worker zombie with gas mask carrying a neon-lime leaking barrel on his shoulder; (2) bundled glacier-blue winter parka frost zombie holding a snow-blower cannon; (3) lean retro coral-and-turquoise roller-skating zombie on yellow quad skates; (4) matte-black and bee-yellow tech zombie with hexagonal drone-hive backpack and radar helmet; (5) small sneaky teal janitor zombie with coral-orange coin-filled vacuum backpack. Clear silhouette and color contrast, smooth lighting.
  ```
- **Planche 11 à 15 (`images/planche_comparative_11_a_15.png`) :**
  ```text
  Wide 3D smooth modern cartoon vinyl-toy character lineup of 5 distinct zombie enemies standing side-by-side on a dark slate-blue studio floor, zero text, zero overlap: (1) tall proud white-and-purple disco zombie with big afro holding a silver mirror shield; (2) red-and-gold marching-band zombie with tall plumed hat and chest bass drum; (3) crouching indigo ninja zombie with red headband and glowing violet smoke bomb; (4) plump round glossy cherry-red nesting-doll tank zombie with gold center seam; (5) towering massive 1.35x scale excavator-yellow construction mini-boss zombie with orange beacon hard hat and giant jackhammer. Clear scale jump for the mini-boss, smooth lighting.
  ```

---

## 6. Grille Rapide de Validation Avant de Garder une Image

- [ ] **Pieds (ou roues) posés à plat au sol** sans flotter.
- [ ] **Style lisse cartoon propre** (pas de low-poly facetté, pas de rendu sale ou gore).
- [ ] **Rig 17 os respecté** : proportions humaines cartoon, 2 bras, 2 jambes, tête dégagée (même avec casque ou porte).
- [ ] **Même personnage, mêmes couleurs, mêmes accessoires et même échelle** sur toutes les vues de ce zombie.
- [ ] **Zéro texte, zéro lettre, zéro logo** sur les habits, boîtes ou panneaux.
- [ ] **Faisable sur téléphone** : formes épaisses et propres, pas de verre transparent complexe ni de 50 micro-détails.
