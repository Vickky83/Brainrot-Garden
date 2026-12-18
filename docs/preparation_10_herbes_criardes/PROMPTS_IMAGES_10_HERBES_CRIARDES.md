# Préparation Complète des Images — Les 10 Nouvelles Herbes qui Crient (*Brainrot Garden*)

> **Dossier isolé :** `docs/preparation_10_herbes_criardes/` (**aucune image générée maintenant**, zéro modification du jeu).  
> **Documents associés :** [PLAN_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md) • [CATALOGUE_PIECES_10_HERBES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/CATALOGUE_PIECES_10_HERBES.md)  
> **Mode d'exécution validé :** **Un seul `/swarm` parallèle pour les 10 herbes d'un coup** (pas de lots séparés) dès que tu donneras le feu vert pour lancer la génération d'images.  
> **Règle d'or :** Toutes les images sont **strictement liées à la future fabrication 3D** : même personnage, mêmes proportions compactes (`2,0–3,5` st), même tertre racinaire, mêmes couleurs, mêmes accessoires et même échelle dans toutes les vues, style **cartoon propre, moderne et plus lisse** (*jamais* de low-poly facetté).

---

## 1. Références de Style à Garder à Côté (en lecture seule)

Lors du futur `/swarm` images, chaque worker s'aligne sur ces 3 références visuelles officielles du projet :
- **Qualité lisse cartoon propre des nouvelles plantes :** [01_MentheChill/plante_complete.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/images/01_MentheChill/plante_complete.png)
- **Style figurine vinyle expressive Brainrot Garden :** [fusion_A_vinyl_chaos_pop.png](file:///c:/Users/steve/Desktop/Roblox/docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png)
- **Ambiance & couleurs vives du jeu :** [v2_01_brainrot_max_overdrive.jpg](file:///c:/Users/steve/Desktop/Roblox/moodboard_fusion/images/v2_01_brainrot_max_overdrive.jpg)

---

## 2. Les 19 Images Prévues par Herbe (Chaîne de Cohérence Stricte)

Pour chaque dossier `docs/preparation_10_herbes_criardes/images/XX_NomHerbe/`, chaque worker suit cet ordre exact afin que **toutes les vues `02..19` s'appuient sur `01_principal_3q_avant.png`** :

| # | Fichier prévu | Contenu exact |
| :-: | :--- | :--- |
| **01** | `01_principal_3q_avant.png` | **Image maître** : herbe entière posée dans son tertre de terre en **trois-quarts avant**, pose neutre expressive, fond studio bleu-ardoise sombre (`#141D2B → #24394E`). |
| **02** | `02_vue_face.png` | Vue strictement de **face** (orthogonale propre, bras/feuilles lisibles pour la 3D, même échelle). |
| **03** | `03_vue_dos.png` | Vue strictement de **dos** (montrant l'arrière du bulbe, nœud de bandeau, cape-feuille, bonnet et racines arrière). |
| **04** | `04_vue_profil_gauche.png` | Vue de **profil gauche** (90° exact, montrant la profondeur du visage, de la bouche et du tertre). |
| **05** | `05_vue_profil_droit.png` | Vue de **profil droit** (90° exact, vérifiant la symétrie ou l'accessoire droit). |
| **06** | `06_vue_3q_arriere.png` | Vue **trois-quarts arrière** (135° propre, raccord feuilles/coiffe/dos/racines). |
| **07** | `07_vue_dessus.png` | Vue **du dessus** (plongée 90° exacte, pour vérifier l'encombrement circulaire et l'espacement `WeedZone`). |
| **08** | `08_pose_attente.png` | Pose **d'attente / respiration (`Idle`)** fidèle à la personnalité. |
| **09** | `09_pose_croissance.png` | Pose **de croissance** : petite pousse qui sort progressivement de son tertre de terre. |
| **10** | `10_pose_approche_reaction.png` | Pose **de réaction quand le joueur s'approche** (panique, supplique, cachée, garde de boxe, snobisme, choc). |
| **11** | `11_pose_arrachage_etirement.png` | Pose **d'arrachage & étirement** : corps tendu vers le haut, racines qui craquent dans la terre, expression maximale. |
| **12** | `12_pose_cri_sortie_terre.png` | Pose **de cri & sortie de terre** : l'herbe décolle hors de son tertre, racines à l'air, bouche grande ouverte, mottes de terre. |
| **13** | `13_pose_disparition.png` | Pose **de disparition** : envol tourbillonnant / éclatement comique en feuilles, larmes, paillettes ou étincelles (jamais gore). |
| **14** | `14_pose_reapparition.png` | Pose **de réapparition (`Regrow`)** : émerge fraîchement d'un nouveau petit tertre avec expression typique. |
| **15** | `15_vue_explosee_pieces.png` | **Vue découpée / explosée** : les 4 à 6 pièces séparables (tertre/racines, corps, bouche/mâchoire, feuilles, bras éventuels, accessoires) flottant proprement espacées sur fond uni pour la 3D. |
| **16** | `16_variation_A_base.png` | **Variation A (Base)** : version officielle principale du jeu (cadrage 3/4 avant). |
| **17** | `17_variation_B_secondaire.png` | **Variation B (Secondaire)** : même maillage/silhouette/échelle, palette secondaire + au plus 1 micro-détail léger. |
| **18** | `18_variation_C_prestige.png` | **Variation C (Prestige / Shiny)** : même maillage/silhouette/échelle, finitions riches/or/cristal + 1 petit ornement prestige léger. |
| **19** | `19_planche_variations_ABC.png` | **Planche A / B / C côte à côte** sur une seule image à la même échelle pour vérifier la cohérence `3B`. |

*+ **`fiche_variations.md`** générée dans chaque dossier d'herbe (notes de cohérence pour la future 3D) + **`3` planches comparatives** au sommet de `images/` : `planche_comparative_01_a_05.png`, `planche_comparative_06_a_10.png` et `planche_comparative_01_a_10.png`.*

---

## 3. Orchestration du `/swarm` Unique (10 Herbes d'un Coup)

Quand tu lanceras la génération d'images plus tard, l'architecture du `/swarm` unique sera :
1. **10 workers en parallèle (`weed-01` à `weed-10`) :**
   - Chacun reçoit son dossier cible `docs/preparation_10_herbes_criardes/images/XX_NomHerbe/`, le bloc de style commun verrouillé ci-dessous et sa fiche-prompt exacte.
   - Chaque worker génère **d'abord `01_principal_3q_avant.png`**, vérifie visuellement le style (lisse cartoon propre, pas low-poly, tertre visible, zéro texte), puis génère **`02..19`** en référençant son image maître + rédige `fiche_variations.md`.
2. **Contrôle qualité & assemblage final (coordinateur / worker d'assemblage) :**
   - Vérification de l'unicité de toutes les images (`SHA256`, zéro doublon caché) et inspection visuelle des `10` images maîtres.
   - Génération / montage des **`3` planches comparatives** (`01_a_05`, `06_a_10` et `01_a_10`) respectant les échelles relatives exactes (`2,0 st` pour `Ronfl'Herbe` jusqu'à `3,5 st` pour `Truffe-Roi`).

---

## 4. Modèles Universels de Prompts (Bloc Commun + Déclinaisons `02..19`)

> Les prompts de rendu sont en anglais clair et précis pour garantir des formes lisses et propres sans texte parasite ; les repères métier restent en français.

### Bloc de style commun (obligatoire dans tous les prompts)
```text
Modern smooth 3D cartoon vinyl-toy game character render in Roblox / PvZ Garden Warfare stylized finish, clean smooth rounded organic volumes with soft readable bevels (NOT faceted low-poly, NOT realistic, NOT gritty), vibrant saturated colors, oversized highly expressive cartoon face readable from far away on a small smartphone screen, rooted cleanly inside a chunky smooth dirt mound with visible stylized roots sitting flat on a dark slate-blue studio floor (#141D2B to #24394E), soft studio rim lighting, chunky mobile-friendly shapes (no paper-thin leaves, no real glass transparency), zero text, zero letters, zero logos, zero watermark.
```

### Modèles de déclinaison (`02..19` en fournissant `01_principal_3q_avant.png` en référence stricte)
- **Vues tournantes (`02_vue_face`, `03_vue_dos`, `04_vue_profil_gauche`, `05_vue_profil_droit`, `06_vue_3q_arriere`, `07_vue_dessus`) :**
  ```text
  Keep the EXACT same screaming weed character, face, colors, leaves, dirt mound, roots, accessories, proportions and scale as the reference image. Show the full character strictly in [FRONT VIEW / BACK VIEW / LEFT SIDE PROFILE / RIGHT SIDE PROFILE / THREE-QUARTER BACK VIEW / TOP-DOWN 90-DEGREE VIEW], neutral upright pose planted firmly on its dirt mound, centered on the exact same dark slate-blue studio backdrop, smooth modern cartoon vinyl-toy finish, zero text, zero watermark.
  ```
- **Poses d'animation (`08_pose_attente`, `09_pose_croissance`, `10_pose_approche_reaction`, `11_pose_arrachage_etirement`, `12_pose_cri_sortie_terre`, `13_pose_disparition`, `14_pose_reapparition`) :**
  ```text
  Keep the EXACT same screaming weed character, colors, leaves, dirt mound, accessories and scale as the reference image. Full character three-quarter front view on the same dark slate-blue studio backdrop, showing a super readable cartoon [IDLE / GROWING OUT OF SOIL / PLAYER APPROACH REACTION / BEING PULLED AND STRETCHING / SCREAMING POPPING OUT OF SOIL WITH ROOTS EXPOSED / CARTOON VANISHING POOF / FRESH REGROWTH SPAWN] pose: [description exacte de la pose]. Keep the face and silhouette crisp and readable, only light clean cartoon effects, zero text.
  ```
- **Vue explosée des pièces (`15_vue_explosee_pieces`) :**
  ```text
  Keep the EXACT same screaming weed character, colors, proportions and scale as the reference image. Clean 3D game asset exploded-parts breakdown sheet on a dark slate-blue studio backdrop: all separate modular parts ([liste exacte des 4 à 6 pièces]) float neatly separated vertically and laterally above the dirt mound with generous empty space between every piece, showing clean closed attachment surfaces for 3D rigging and animation. Smooth modern cartoon vinyl-toy style, zero text, zero labels, zero arrows.
  ```
- **Variations B & C (`17_variation_B_secondaire`, `18_variation_C_prestige`) + Planche (`19_planche_variations_ABC`) :**
  ```text
  Keep the EXACT same screaming weed silhouette, body mesh, dirt mound, proportions, pose and scale as the reference image (same base 3D mesh rule). Recolor and restyle into [Variation B / Variation C]: [changements exacts de palette et micro-détail léger]. Same dark slate-blue studio backdrop, smooth modern cartoon vinyl-toy style, zero text.
  ```

---

## 5. Les 10 Fiches-Prompts Complètes (Prêtes pour le `/swarm` Unique)

---

### 01. Paniquille (`01_Paniquille`) — Commun • Paniquée • `2,3` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a hilarious hyper-panicked screaming garden weed creature (compact 2.3-stud proportions). Sleek teardrop-shaped vibrant prairie-green smooth vinyl bulb (#4ED144 to #86F068) rooted in a warm brown dirt mound with 5 chunky curved brown roots gripping the floor. Oversized asymmetric panicked cartoon eyes (one slightly bigger than the other) with tiny terrified pupils, high worried eyebrows shaped like ^ ^, huge vertical O-shaped screaming mouth showing 2 small rounded white teeth and a pink tongue. Topped with a bristling crown of 5 thick glossy green pointed leaves and a bright vibrant pink tulip bud (#FF4E9E) right at the apex. Two small chunky leaf-arms raised high in panic (\o/). Super readable silhouette, smooth clean cartoon toy finish, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : regarde nerveusement de côté en rentrant les épaules, feuilles-bras près du corps.
  - `09_pose_croissance` : petit bourgeon rose et sommet des yeux terrifiés émergeant à moitié d'un petit tas de terre fraîche.
  - `10_pose_approche_reaction` : sursaut de panique vers l'avant, yeux encore plus écarquillés, 3 gouttes de sueur bleues cartoon en l'air, bras levés `\o/`.
  - `11_pose_arrachage_etirement` : corps étiré en élastique vers le haut, racines tendues qui soulèvent des mottes de terre, mâchoire grande ouverte.
  - `12_pose_cri_sortie_terre` : entièrement décollée au-dessus du tertre fissuré, 5 racines qui pédalent dans le vide, bouche géante hurlante, petites mottes de terre et feuilles autour.
  - `13_pose_disparition` : tourbillon comique ascendant qui rétrécit dans un petit nuage de 4 feuilles vertes et étincelles blanches.
  - `14_pose_reapparition` : jaillit brusquement du tertre en sursautant d'effroi à la vue du monde.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre + 5 racines (`Roots_Mound`), bulbe-visage (`Body_Core`), mâchoire/bouche mobile (`Mouth_Jaw`), couronne 5 feuilles + bourgeon rose (`Leaves_Crown`), 2 bras-feuilles (`Arms_Leaves_L/R`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** vert prairie vif, bourgeon rose vif, terreau brun chaud.
  - **B (Secondaire — Paniquille Automne) :** vert olive-doré, feuilles pointes orange citrouille, bourgeon jaune vif, petite tache de rousseur peinte sur les joues.
  - **C (Prestige — Paniquille Néon-Étoile) :** vert menthe éclatant à reflets cyan, bourgeon magenta brillant à petit pistil étoile dorée au sommet, terreau sombre parsemé de minuscules éclats dorés peints.

---

### 02. Pitié-Pousse (`02_PitiePousse`) — Commun • Suppliante • `2,2` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of an irresistibly cute pleading puppy-eyed garden weed creature (compact 2.2-stud proportions). Plump soft round mint-green vinyl bulb (#6DE69C to #B2F7C8) nestled in a soft warm brown dirt mound with 4 chubby rounded roots. Huge glossy sparkling pleading eyes taking up nearly half the face with big painted white highlights and an opaque glossy sky-blue watery rim (#6BE0FF), drooping sad eyebrows (/ \), rosy peach cheeks (#FF9EBA), tiny quivering downturned mouth. Two large chunky soft drooping leaves hanging on the sides like floppy puppy ears, a tiny glossy blue water-drop sprout on top of the head, and two small leaf-hands clasped together politely under the chin in a begging pose. Smooth adorable vinyl toy finish, zero real glass transparency, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : soupir doux, feuilles-oreilles légèrement affaissées, mains croisées calmement.
  - `09_pose_croissance` : bout de la tête menthe et petite pousse-goutte sortant doucement du tertre.
  - `10_pose_approche_reaction` : tête penchée à 15° vers le joueur, yeux brillants géants, feuilles-mains jointes suppliantes sous le menton.
  - `11_pose_arrachage_etirement` : corps étiré vers le haut, deux jets de grosses larmes bleues cartoon (opaques brillantes) partant sur les côtés, bouche en sanglot.
  - `12_pose_cri_sortie_terre` : décollée hors du tertre, battant des feuilles-oreilles en sanglotant comiquement, petites gouttes d'eau bleues autour.
  - `13_pose_disparition` : éclate en une gerbe joyeuse de gouttelettes bleu cristal et pétales menthe.
  - `14_pose_reapparition` : pointe timidement le haut du crâne et ses grands yeux hors d'un petit tertre humide.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre + 4 racines (`Roots_Mound`), bulbe rond (`Body_Head`), feuille-oreille gauche (`Ears_Leaves_L`), feuille-oreille droite (`Ears_Leaves_R`), petits bras joints (`Arms_Pray`), pousse-goutte sommitale (`Top_Sprout`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** vert menthe tendre, reflets bleu eau, joues pêche.
  - **B (Secondaire — Pitié-Pousse Rosée Pêche) :** vert pistache crème, feuilles-oreilles pointes abricot pastel, petite feuille-cœur sur la pousse sommitale.
  - **C (Prestige — Pitié-Pousse Perle d'Eau) :** vert lagon nacré brillant, reflets bleu saphir-cyan, petite perle dorée brillante au sommet de la pousse-goutte.

---

### 03. Ronfl'Herbe (`03_RonflHerbe`) — Commun • Fatiguée / Endormie • `2,0` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a super sleepy grumpy-lazy weed creature (low wide 2.0-stud proportions). Wide squishy sage-green vinyl bulb (#74B86E) slumped comfortably inside an oversized rich dark-chocolate compost mound (#543720) with 4 thick roots. Heavy half-closed droopy eyelids with soft painted lavender under-eye bags, small round snoring mouth with a tiny opaque glossy pastel-blue cartoon sleep bubble near one side. Wearing a big folded chunky lavender-indigo leaf shaped like a cozy nightcap (#7C72D6) tipped with a fluffy cream flower pom-pom (#FFF0A6), plus two broad soft green leaves resting flat on the soil like a cozy blanket/pillow. Comedic cozy sleepy toy vibe, smooth rounded volumes, zero text, zero floating Z letters.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : profondément affaissée et gonflée en plein ronflement paisible.
  - `09_pose_croissance` : bonnet lavande et pompon crème qui poussent paresseusement hors du gros coussin de compost.
  - `10_pose_approche_reaction` : ouvre un seul œil mi-clos super agacé vers le joueur tandis que l'autre reste fermé.
  - `11_pose_arrachage_etirement` : réveil brutal en sursaut ! Deux yeux grands ouverts choqués, bonnet basculé en arrière, énorme bâillement furieux, corps mou étiré.
  - `12_pose_cri_sortie_terre` : arrachée lourdement hors du gros terreau en râlant, grosses mottes de compost sombre autour des racines.
  - `13_pose_disparition` : tourne mollement dans un nuage doux de poussière de compost vert-or.
  - `14_pose_reapparition` : se tortille dans le terreau frais pour se recoucher confortablement.
- **Vue explosée (`15_vue_explosee_pieces`) :** gros tertre de compost (`Roots_CompostMound`), bulbe mou (`Body_Squish`), feuille-bonnet de nuit + pompon (`Nightcap_Leaf`), 2 feuilles-couette (`Side_PillowLeaves`), petite bulle de sommeil opaque (`SleepBubble`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** vert sauge, bonnet lavande-indigo, pompon crème, terreau chocolat.
  - **B (Secondaire — Ronfl'Herbe Matin Brumeux) :** vert tilleul clair, bonnet bleu ciel rayé crème, petit masque de sommeil peint relevé sur le front.
  - **C (Prestige — Ronfl'Herbe Compost Royal) :** vert émeraude velours, bonnet violet nuit constellé de petits points dorés peints, pompon étoile en or brillant.

---

### 04. Rougi-Pousse (`04_RougiPousse`) — Peu Commun • Timide / Honteuse • `2,1` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a super shy blushing flower-bud weed creature (compact 2.1-stud proportions). Soft rounded pastel-green bulb (#6BE078) sitting in a cozy scooped-out dirt nest mound with 4 short roots. Big sparkling almond eyes glancing nervously sideways, tiny worried eyebrows, huge bright peony-pink blushing cheeks (#FF5D8F) with cute painted blush lines, tiny wavy embarrassed mouth. Crowned by a neat hood of 3 smooth cream-and-pink flower petals (#FFF3E6 to #FF5D8F). Two very broad curved glossy green leaf-hands held partially up near its cheeks as if ready to hide its face at any moment (keeping eyes and blushing cheeks clearly visible). Smooth charming toy finish, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : entrebâille ses deux grandes feuilles-mains pour jeter un coup d'œil timide.
  - `09_pose_croissance` : bouton de 3 pétales rose-crème fermé émergeant du nid de terre.
  - `10_pose_approche_reaction` : enfoncée bas dans son nid de terre (`-35 %` hauteur), les 2 grandes feuilles-mains refermées devant les joues en ne laissant dépasser que ses yeux gênés et ses pétales.
  - `11_pose_arrachage_etirement` : tirée brusquement hors du nid, ses feuilles-mains s'écartent malgré elle, joues rouge pivoine, bouche en O de honte.
  - `12_pose_cri_sortie_terre` : hors du sol en se tortillant de gêne, tentant de couvrir ses racines-pieds, pétales roses qui voltigent.
  - `13_pose_disparition` : s'efface dans une petite brise de 5 pétales roses et gouttelettes fraîches.
  - `14_pose_reapparition` : sort juste les yeux et les pétales hors du nid en vérifiant que personne ne regarde.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre-nid creusé (`Roots_Nest`), corps-bouton (`Body_Bulb`), grande feuille-main gauche (`LeafShield_L`), grande feuille-main droite (`LeafShield_R`), bonnet 3 pétales (`Flower_Hood`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** vert tendre pastel, joues & pétales rose pivoine, crème.
  - **B (Secondaire — Rougi-Pousse Sakura) :** vert frais menthe, pétales rose cerisier clair à bord blanc, petit bourgeon rose sur une feuille-main.
  - **C (Prestige — Rougi-Pousse Rosée Cristal) :** vert turquoise pâle nacré, pétales rose-or irisé avec fine bordure dorée peinte, goutte perle brillante au sommet du bonnet.

---

### 05. Rigol'Herbe (`05_RigolHerbe`) — Peu Commun • Rire Nerveux • `2,5` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a bouncy nervously giggling ticklish weed creature (tall springy 2.5-stud proportions). Big joyful round lemon-yellow and apple-green head (#FFE042 to #6BE63B) perched atop a thick stylized spring-accordion stem made of 3 chunky smooth stacked green-and-yellow rings rooted in a dirt mound with 4 roots. Giant squinting laughing eyes shaped like happy > < arcs with tiny painted laughing tears at the corners, huge wide crescent giggling mouth with a bold clean white toothy grin and bright coral-red tongue (#FF5468). Topped with two bouncy curved jester-style looping leaves tipped with glossy yellow berry balls, and two small chunky leaf-arms hugging its belly. Energetic hilarious vinyl-toy aesthetic, smooth shapes, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : rebond élastique léger sur sa tige à 3 anneaux, petit sourire chatouilleux.
  - `09_pose_croissance` : les 2 feuilles-boucles de bouffon comprimées prêtes à jaillir du tertre.
  - `10_pose_approche_reaction` : penche la tête sur le côté en gloussant nerveusement, bras serrés sur le ventre.
  - `11_pose_arrachage_etirement` : tige ressort très étirée en zig-zag, tête renversée en arrière en crise de fou rire totale, mâchoire grande ouverte.
  - `12_pose_cri_sortie_terre` : bondit très haut hors du tertre façon diable à ressort en riant aux éclats, petites étoiles jaunes autour.
  - `13_pose_disparition` : éclate en confettis de feuilles jaune-vert et petites étoiles joyeuses.
  - `14_pose_reapparition` : surgit du sol en « boing ! » avec un grand sourire espiègle.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre + racines (`Roots_Mound`), tige 3 bourrelets-ressorts (`Spring_Stem`), grosse tête ronde (`Head_Laugh`), mâchoire souriante (`Jaw_Smile`), 2 feuilles-boucles de bouffon (`Jester_Leaves`), 2 bras-feuilles (`Arms_Belly`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** jaune citron, vert pomme, bouche corail, baies jaunes.
  - **B (Secondaire — Rigol'Herbe Agrume Pop) :** orange mandarine et vert citron, rayures vives sur la tige ressort, petites baies turquoise au bout des boucles.
  - **C (Prestige — Rigol'Herbe Bouffon d'Or) :** jaune or lumineux et émeraude brillant, grelots dorés brillants au bout des 2 feuilles-boucles de bouffon.

---

### 06. Ronce-Rage (`06_RonceRage`) — Rare • En Colère • `2,7` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a fierce hilariously angry thorny bramble weed creature (stocky broad-shouldered 2.7-stud proportions). Chunky V-shaped muscular deep violet-crimson smooth vinyl bulb (#9C28B8 with hot angry red forehead tint #FF3B5C) rooted in a coiled dark-purple thorny bramble base mound (#3D1C4A). Huge thick slanted angry eyebrows (\ /) crushing bright furious yellow eyes, cute painted cartoon anger cross-vein on forehead, wide rectangular roaring mouth with 4 chunky rounded white fangs and bright cyan tongue. 6 thick smooth neon acid-green conical thorns (#A6FF38) jutting cleanly from the sides, a spiky crown of 5 dark-violet clawed leaves gripping a glossy faceted golden-yellow crystal (#FFD840) firmly seated in the top cup, and two muscular thorny vine-arms raised in boxing fists. Bold comic tough-guy toy look, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : respire fort, donne de petits coups de poing épineux dans le vide d'un air impatient.
  - `09_pose_croissance` : pointe du cristal doré et 2 sourcils furieux perçant le socle de ronces.
  - `10_pose_approche_reaction` : penchée en avant en garde de boxe agressive, poings levés, deux mini-bouffées de vapeur blanche aux tempes.
  - `11_pose_arrachage_etirement` : se débat violemment de côté en serrant les crocs, épines hérissées, corps tendu.
  - `12_pose_cri_sortie_terre` : s'arrache dans un rugissement furieux, poings qui menacent encore en l'air, ronces et éclats vert acide autour.
  - `13_pose_disparition` : petite déflagration cartoon violette et vert acide en spirale.
  - `14_pose_reapparition` : défonce le sol d'un coup de tête rageur avec son cristal doré.
- **Vue explosée (`15_vue_explosee_pieces`) :** socle de ronces (`Roots_BriarBase`), corps/bulbe rageur (`Body_Angry`), gros sourcils mobiles (`Brow_Angry`), bras-poing gauche (`Arms_Fists_L`), bras-poing droit (`Arms_Fists_R`), crête 5 griffes + cristal or (`Crown_SpikesCrystal`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** violet-bordeaux, front rouge colère, épines vert acide, cristal jaune-or.
  - **B (Secondaire — Ronce-Rage Volcanique) :** rouge magma profond et charbon ardoise, épines orange lave, cristal ambre brûlant, petite fissure peinte sur le front.
  - **C (Prestige — Ronce-Rage Améthyste Royale) :** violet royal sombre satiné, épines cyan-or métalliques, gros cristal magenta-or taillé au sommet.

---

### 07. Crampon-Pousse (`07_CramponPousse`) — Rare • Rebelle qui Résiste • `2,6` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a stubborn muscular rebel garden weed creature refusing to leave the soil (wide grounded 2.6-stud proportions). Chunky square-shouldered sturdy forest-green vinyl body (#2F8F3E to #55BD4C) anchored deeply into a wide cracked dark-soil mound (#593C24) by 5 thick woody claw-roots (#9B6A3C). Determined half-squinted eyes, cocky defiant side-smirk, wearing a bold bright orange-red rebel headband (#FF5A26) tied snugly around the forehead with two short chunky tail ends at the back and a punk-brush crest of 4 thick green leaves standing up on top. Two huge thick muscular woody vine-arms firmly gripping the dirt mound on both sides as if daring the player to pull it out. Tough comedic toy finish, smooth chunky forms, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : pose ancrée confiante, tapote un gros poing-racine sur la terre en défiant.
  - `09_pose_croissance` : crête de feuilles et bandeau orange qui jaillissent d'un tertre fissuré.
  - `10_pose_approche_reaction` : fléchit bas, plante ses deux gros bras-lianes profondément dans le sol avec un sourire insolent.
  - `11_pose_arrachage_etirement` : **tension maximale (cran 50 %)** — dents serrées, joues gonflées d'effort, grosses mottes de terre qui craquent sous ses bras encore cramponnés.
  - `12_pose_cri_sortie_terre` : **décrochage brutal !** — grand bond arrière hors du sol, les 5 grosses racines-griffes et les 2 bras écartés de surprise, bouche grande ouverte.
  - `13_pose_disparition` : tourbillon rebelle entouré de grosses mottes de terre et feuilles vertes.
  - `14_pose_reapparition` : se replante solidement dans le sol en frappant la terre des deux poings.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre fissuré (`Roots_CrackedMound`), 5 racines-griffes (`Roots_Claws`), corps carré robuste (`Body_Sturdy`), bras-liane gauche (`Arms_Grip_L`), bras-liane droit (`Arms_Grip_R`), bandeau orange + crête 4 feuilles (`Bandana_Crest`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** vert forêt/mousse, bandeau orange-rouge, racines bois clair.
  - **B (Secondaire — Crampon-Pousse Dojo) :** vert jade, bandeau bleu électrique à motif vague blanche peint, racines gris-bois clair.
  - **C (Prestige — Crampon-Pousse Champion d'Or) :** vert émeraude profond, bandeau noir satiné bordé d'or avec petit emblème étoile dorée au centre, racines bronze doré.

---

### 08. Choc-Racine (`08_ChocRacine`) — Épique • Choquée / Électrisée • `2,9` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a hilarious permanently shocked electro-DNA garden weed creature (tall spiky-topped 2.9-stud proportions). Sleek electric-indigo smooth vinyl bulb (#3A46C8) accented with bright glossy cyan markings (#36EEFF), planted in a cracked slate-grey mound veined with bright cyan roots (#3B4C5E). Two giant perfectly round saucer eyes with tiny pinprick pupils and painted concentric shock rings, eyebrows shot high up the forehead, hinged lower jaw dropped wide open in pure disbelief. Crowned by 6 chunky smooth glossy lightning-bolt shaped leaves (#FFE838 yellow and #36EEFF cyan) standing straight up like electrocuted hair, topped with a small chunky cyan-and-gold DNA ring ornament solidly anchored by two short thick stems (zero floating parts). Two stiff little shocked arms stuck straight out to the sides. Crisp glossy toy look, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : yeux grands ouverts stupéfaits, petit tic électrique qui redresse ses feuilles-éclairs.
  - `09_pose_croissance` : pointes des feuilles-éclairs jaunes et mini-anneau ADN perçant le tertre ardoise.
  - `10_pose_approche_reaction` : complètement figée sur place, mâchoire inférieure tombée tout en bas, petites étincelles cyan/jaune autour de la tête.
  - `11_pose_arrachage_etirement` : corps vibrant et étiré en zig-zag électrique, yeux en spirale cartoon, feuilles-éclairs dressées à fond.
  - `12_pose_cri_sortie_terre` : jaillit droit vers le haut façon fusée électrique hors du tertre craquelé, anneau d'énergie cyan au sol.
  - `13_pose_disparition` : flash cyan propre et petite spirale d'étincelles jaune-cyan.
  - `14_pose_reapparition` : surgit instantanément du sol déjà en état de choc total.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre ardoise veiné cyan (`Roots_ChargedMound`), bulbe électrique (`Body_Shock`), mâchoire inférieure décrochée (`Jaw_Drop`), couronne 6 feuilles-éclairs (`Lightning_Crown`), antenne/anneau ADN (`DNA_Antenna`), 2 bras raides (`Arms_Stiff`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** indigo électrique, cyan vif, éclairs jaune citron.
  - **B (Secondaire — Choc-Racine Plasma Rose) :** bleu marine profond, magenta électrique et éclairs cyan-blanc, petites lunettes de labo cassées peintes de travers sur le front.
  - **C (Prestige — Choc-Racine Bio-Or) :** noir carbone satiné, veines or & cyan brillant, couronne d'éclairs dorés et anneau ADN or/cristal au sommet.

---

### 09. Diva-Fleur (`09_DivaFleur`) — Épique • Diva Dramatique • `3,2` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a glamorous overly dramatic opera-diva golden mandrake weed creature (tall regal 3.2-stud proportions). Graceful satin champagne-gold smooth vinyl body (#FFD852) rooted in a warm soil mound with 4 plump golden roots. Expressive dramatic eyes with thick stylized curled cartoon eyelashes and magenta eyelids, tiny chic gold butterfly sunglasses perched on top of the forehead, open singing oval mouth. Framed dramatically around the neck and head by a grand open fan collar of 7 chunky glossy gold-and-magenta velvet petals (#E8368C and #FFF5E4) like a star's feather boa, emerald-gold base leaves, and a glossy metallic gold tiara crowned with a bright ruby gem (#FF2458). Two elegant leaf-arms: one raised melodramatically to the forehead, the other resting on the hip. Glamorous hilarious PvZ toy style, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : se pavane avec grâce, une main sur la hanche, collerette-boa fièrement ouverte.
  - `09_pose_croissance` : bouton doré-magenta élégant s'ouvrant lentement comme un rideau de scène.
  - `10_pose_approche_reaction` : pose tragique main au front, regard outré vers le joueur, lunettes relevées.
  - `11_pose_arrachage_etirement` : grande inspiration dramatique, tête renversée en arrière, bouche ovale ouverte en note d'opéra, collerette ouverte au maximum en vibrant.
  - `12_pose_cri_sortie_terre` : pirouette théâtrale hors du sol, racines dorées croisées avec élégance, petites notes de musique dorées autour de la bouche.
  - `13_pose_disparition` : pluie glamour de paillettes dorées, pétales magenta et notes de musique.
  - `14_pose_reapparition` : éclôt majestueusement en écartant les bras comme pour saluer le public.
- **Vue explosée (`15_vue_explosee_pieces`) :** tertre + 4 racines dorées (`Roots_GoldMound`), corps élancé diva (`Body_Diva`), bouche chantante (`Mouth_Opera`), collerette-boa 7 pétales (`Petal_Boa`), 2 bras dramatiques (`Arms_Drama_L/R`), diadème or + lunettes papillon (`Crown_Tiara`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** or champagne, pétales magenta velours, gemme rubis.
  - **B (Secondaire — Diva-Fleur Gala Turquoise) :** crème perle doré, pétales bleu paon & turquoise, gemme améthyste, lunettes papillon turquoise.
  - **C (Prestige — Diva-Fleur Prima Donna) :** or rose métallique brillant, pétales blanc perle bordés d'or massif, double gemme diamant-cyan sur un diadème plus lumineux.

---

### 10. Truffe-Roi (`10_TruffeRoi`) — Brainrot • Fière / Snob Royale • `3,5` studs
- **Prompt maître (`01_principal_3q_avant.png`) :**
  ```text
  [STYLE COMMUN] Full character three-quarter front view of a pompous snobbish royal truffle-king legendary weed creature (largest commanding 3.5-stud proportions). Regal royal-violet mushroom-truffle stem body (#6B2FD9) standing proudly on a dark cosmic-soil mound studded with 4 chunky gold root-nuggets. Arrogant half-lidded snobbish eyes with a glossy golden monocle (or golden star shades) perched on the nose, smug superior smirk showing 1 shiny solid-gold tooth. Topped with a massive plush violet-magenta mushroom truffle cap (#D83BFF) with glossy cyan underside gills (#32EEFF) and 7 chunky smooth gold nuggets embedded on top, crowned high with a grand chunky metallic 5-point gold royal crown (#FFD644) set with a cyan gem. Wearing a single thick glossy crimson-purple velvet leaf cape (#9E1F58) trimmed with gold draped behind the back, and two small royal arms crossed smugly across the chest. Hilarious royal vinyl-toy finish, zero floating parts, zero text.
  ```
- **Les 7 poses clés (`08..14`) :**
  - `08_pose_attente` : posture royale imposante, menton levé, bras croisés fiers.
  - `09_pose_croissance` : pointe de la couronne d'or et haut du dôme constellé de pépites émergeant majestueusement.
  - `10_pose_approche_reaction` : lève le nez encore plus haut d'un air condescendant, ajuste son monocle/lunettes d'une main.
  - `11_pose_arrachage_etirement` : **Acte 2 (`45–100 %`)** — perte totale de dignité ! Couronne d'or basculée de travers, monocle qui saute, yeux paniqués grands ouverts, bras qui s'agitent dans tous les sens, corps étiré.
  - `12_pose_cri_sortie_terre` : saute hors du socle en essayant de rattraper sa couronne qui voltige juste au-dessus de son dôme, bouche grande ouverte hurlante.
  - `13_pose_disparition` : explosion royale de pépites d'or, étincelles cyan et confettis violets.
  - `14_pose_reapparition` : s'élève lentement du sol en remettant fièrement sa couronne droite.
- **Vue explosée (`15_vue_explosee_pieces`) :** socle + 4 pépites-racines (`Roots_GoldNuggets`), pied/visage (`Body_Stem`), gros dôme truffe (`Mushroom_Dome`), couronne royale articulée (`Crown_Royal`), cape-feuille pourpre (`Cape_Leaf`), bras royaux (`Arms_Royal`), monocle/lunettes or (`Monocle_Shades`).
- **Variations A / B / C (`16..19`) :**
  - **A (Base) :** violet royal, dôme magenta pépites or, lamelles cyan, cape pourpre, couronne or.
  - **B (Secondaire — Truffe-Roi Empereur Émeraude) :** bleu saphir profond, dôme émeraude pépites or, lamelles jaune soleil, cape bleu nuit bordée d'or, monocle rubis.
  - **C (Prestige — Truffe-Roi Diamant Cosmique) :** obsidienne satinée et blanc perle irisé, dôme violet cosmique à pépites or-platine, lamelles cyan prismatique, couronne impériale or à triple gemme cyan.

---

## 6. Prompts des 3 Planches Comparatives Finales (Échelles & Contrastes)

Générées en toute fin du `/swarm` unique en référençant les `01_principal_3q_avant.png` produites :

1. **`planche_comparative_01_a_05.png` (Communes & Peu Communes — `2,0 à 2,5` studs) :**
   ```text
   Clean side-by-side 3D game lineup comparison sheet on a wide flat dark slate-blue studio floor (#141D2B to #24394E), matching the exact 5 reference weed characters from left to right at their true relative heights: 1. Paniquille (2.3 units, green teardrop with pink bud), 2. Pitie-Pousse (2.2 units, round mint puppy-eyed with floppy leaf ears), 3. Ronfl-Herbe (2.0 units, lowest wide sleepy bulb in lavender nightcap), 4. Rougi-Pousse (2.1 units, shy pastel-green bud peeking over broad leaf-hands), 5. Rigol-Herbe (2.5 units, tallest of the five on spring-ring stem with yellow laughing head). Even spacing, all standing on their dirt mounds on the same ground baseline, smooth modern cartoon vinyl-toy finish, zero text, zero numbers, zero labels.
   ```
2. **`planche_comparative_06_a_10.png` (Rares, Épiques & Brainrot — `2,6 à 3,5` studs) :**
   ```text
   Clean side-by-side 3D game lineup comparison sheet on a wide flat dark slate-blue studio floor (#141D2B to #24394E), matching the exact 5 reference weed characters from left to right at their true relative heights: 6. Ronce-Rage (2.7 units, angry violet bramble with acid-green thorns and gold crystal), 7. Crampon-Pousse (2.6 units, wide muscular green rebel with orange headband gripping soil), 8. Choc-Racine (2.9 units, shocked indigo-cyan weed with upright lightning leaves and dropped jaw), 9. Diva-Fleur (3.2 units, tall dramatic gold-and-magenta opera diva with 7-petal boa and tiara), 10. Truffe-Roi (3.5 units, largest royal violet truffle king with gold crown, cape and monocle). Even spacing, same ground baseline, smooth modern cartoon vinyl-toy finish, zero text, zero numbers, zero labels.
   ```
3. **`planche_comparative_01_a_10.png` (Lineup complet des 10 Herbes qui Crient — `2,0` → `3,5` studs) :**
   ```text
   Wide horizontal full-roster 3D game lineup comparison sheet on a dark slate-blue studio floor (#141D2B to #24394E) showing all 10 screaming weed characters standing side-by-side in order from 1 (Paniquille) to 10 (Truffe-Roi) at their exact relative scale progression (2.0 to 3.5 units), proving distinct silhouettes, expressive faces, clear rarity hierarchy and vibrant contrast for mobile readability. Smooth modern cartoon vinyl-toy finish, zero text, zero numbers, zero labels.
   ```
