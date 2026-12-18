# Fiche de Cohérence 3D & Variations — Herbe #04 : Rougi-Pousse (`04_RougiPousse`)

> **Statut :** ⏸️ Pause quota (`1/19` PNG validée — maître `01_principal_3q_avant.png` ✅ inspecté visuellement, `18` vues `02..19` restantes) dans `docs/preparation_10_herbes_criardes/images/04_RougiPousse/`.  
> **SHA256 image maître (`01_principal_3q_avant.png`) :** `73039C7B011A9D7DD6430EC97EBB142F3E8876E2F6A51C7A9B232C6C2270F3C6` (`1024×1024`, PNG natif, `1 357 558` octets).  
> **Difficulté 3D estimée :** **Facile-Moyenne** (`~1 950` tris, formes rondes très propres, seul point technique : pivots de `LeafShield_L/R` sans clipping en pose cachée).  
> **Rareté / Poids :** Peu Commun (`11 %`, `1` à `2` présentes simultanément en `WeedZone`, légère affinité pour les bords près des buissons/brouette).  
> **Personnalité :** Ultra-timide et honteuse ; rougit comme une pivoine et s'enfonce dans son tertre-nid en refermant ses deux grandes feuilles-mains devant ses joues dès qu'un joueur approche.  
> **Récompense gameplay :** `9 $` BrainCash (`15 %` ⚙️) + **`1 💧 Rosée Fraîche` garantie** (`2` plantes de la parcelle reçoivent `25 s` d'arrosage gratuit ou `+15 %` soin hors combat ; stock `3` max).

---

## 1. Gabarit, Proportions & Cohérence 3D (Blender 5.3 → Roblox Studio)

- **Échelle cible :** **`2,1` studs** debout (`~0,59 m` Blender), **`1,4` studs** lorsqu'elle s'enfonce timidement dans son nid (`-35 %` de hauteur — contraste visuel immédiat à l'approche du joueur).
- **Orientation & Ancrage :** Avant du visage orienté vers **`+X`**, origine `(0, 0, 0)` exactement sous le tertre-nid (`minY = 0.000`, `gap = 0.000` sur `WeedFloor`).
- **Direction visuelle verrouillée :** Rendu **cartoon moderne propre et lisse** (`Shade Smooth`, biseaux doux lisibles, **zéro low-poly facetté**, zéro feuille papier 2D, zéro transparence verre empilée).
- **Budget cible mobile (`60 FPS` avec `16` herbes en `WeedZone`) :** **`~1 950` triangles** au total, **`1` seul atlas PBR `512×512`**, **`0` map Emissive**.
- **Confort tactile mobile (`800×360`) :** Même quand `Body_Bulb` s'enfonce de `-35 %` dans le terrier (`Roots_Nest`), le collider invisible / `ProximityPrompt` reste à pleine taille (`>= 48 px`) pour un arrachage court et fluide (`0,35 s`).

---

## 2. Verrouillage Visuel de l'Image Maître (`01_principal_3q_avant.png` — ✅ 10/10)

L'image maître `01_principal_3q_avant.png` est **validée sans défaut** (style vinyle cartoon lisse identique à `01_MentheChill`, fond bleu-ardoise `#141D2B → #24394E`, zéro texte, zéro facette low-poly). Toutes les futures vues `02..19` et la future 3D doivent **verrouiller strictement** ces repères observés sur `01` :
- **Silhouette chibi en 2 volumes doux fusionnés (`Body_Bulb`) :** un petit torse/bulbe vert pastel niché dans le terrier surmonté d'une grosse tête ronde expressive (transition cou douce, vert tendre `#6BE078` satiné).
- **Visage 100 % dégagé et iconique :** grands yeux en amande brillants regardant timidement sur le côté gauche, petits sourcils arqués inquiets, **énormes joues rose pivoine (`#FF5D8F`) marquées de 4 fines hachures obliques peintes** de chaque côté, petite bouche ondulée sombre (`﹏`).
- **Bonnet 3 pétales (`Flower_Hood`) :** 3 gros pétales épais et bombés, dégradé crème au sommet (`#FFF3E6`) vers rose pivoine aux pointes (`#FF5D8F`), avec un sillon central doux sur chaque pétale : **1 pétale frontal** retombant en mèche sur le front + **2 larges pétales latéraux** aux pointes légèrement relevées vers l'extérieur.
- **Feuilles-mains moufles (`LeafShield_L/R`) :** 2 feuilles vertes charnues en forme de moufles courbées (avec encoche façon petit pouce sur le bord externe et nervure centrale douce), relevées près du bas des joues **sans jamais masquer les yeux, les joues ni la bouche** sur `01` et `02..07`.
- **Tertre-nid creusé (`Roots_Nest`) :** anneau épais de terreau brun chaud (`#6E4A2E`) ponctué de petits galets/grumeaux lisses, bien à plat au sol (`minY = 0`), entouré de **4 grosses racines courbées** brun plus clair (2 à l'avant, 2 sur les côtés/arrière) et un vrai creux central où coulisse le bas du bulbe.

---

## 3. Découpe Modulaire en 5 Pièces Séparables (`15_vue_explosee_pieces.png`)

Chaque sous-partie dispose de faces de jonction fermées proprement (zéro trou visible en vue explosée ou lors de l'arrachage) et s'intègre au mini-rig commun (`Root` seul `Anchored = true`, organes enfants désancrés `Massless = true`) :

| Pièce / Os | Rôle visuel & mécanique | Budget indicatif | Point d'ancrage / Pivot |
| :--- | :--- | :---: | :--- |
| **`Roots_Nest`** | Tertre-nid creusé de terreau chaud (`#6E4A2E`) avec **4 racines courtes** dodues. Reste fixe au sol au début du décollage (`0,35 s`). | `260 – 340` tris | `Root` (`0, 0, 0`, `minY = 0`). Creux central net pour coulisser `Body_Bulb` sans clipping. |
| **`Body_Bulb`** | Corps-bouton arrondi vert tendre pastel (`#6BE078`), grands yeux en amande fuyants, petits sourcils gênés, **énormes joues rose pivoine (`#FF5D8F`) striées** (peintes en texture `512×512`) et petite bouche ondulée `﹏` (passant en « O » de honte). | `550 – 700` tris | Pivot bas-centre dans le nid : gère la respiration douce, la descente `-0,5 st` en honte et l'étirement `Scale Y` à l'arrachage. |
| **`LeafShield_L`** | Très large feuille-main gauche bombée et lisse (`>= 3 cm` d'épaisseur). | `260 – 320` tris | Pivot d'épaule latéral gauche sur `Body_Bulb`, calibré avec **`4 cm` de marge avant** devant la joue. |
| **`LeafShield_R`** | Très large feuille-main droite bombée et lisse (symétrique de `LeafShield_L`). | `260 – 320` tris | Pivot d'épaule latéral droit sur `Body_Bulb`, calibré avec **`4 cm` de marge avant** devant la joue. |
| **`Flower_Hood`** | Collerette / bonnet sommitale de **3 gros pétales bombés** lisses crème et rose pivoine (`#FFF3E6 → #FF5D8F`), posé sur le haut du bouton. | `300 – 400` tris | `Attach_Top` au sommet de `Body_Bulb` : frémit de gêne et s'entrouvre légèrement à l'arrachage. |

### Ce qui reste strictement identique sur les 19 vues et les 3 variations (Règle `3B`)
- **Même maillage de base** (`Roots_Nest`, `Body_Bulb`, `LeafShield_L/R`, `Flower_Hood`), même mini-rig, mêmes proportions compactes (`2,1` studs) et même silhouette de bouton caché derrière ses deux larges feuilles-mains.
- **Règle image maître `01_principal_3q_avant.png` :** les deux grandes feuilles-mains sont relevées sur les côtés près des joues (prêtes à se refermer), mais **sans jamais masquer les yeux, les joues roses ni la bouche** sur la vue `01` et les vues tournantes `02..07`. C'est la pose **`10_pose_approche_reaction.png`** qui montre la position enfoncée avec les feuilles-mains refermées devant les joues !

---

## 4. Les 3 Variations Officielles (`16` à `19` — Règle `3B` Encadrée)

### Variation A (Base officielle V1) — Rougi-Pousse Pivoine
- **Couleurs clés :** Vert tendre pastel (`#6BE078`), joues et pétales rose pivoine vif (`#FF5D8F`), cœur/pointes crème (`#FFF3E6`), terreau chaud (`#6E4A2E`).
- **Identité :** Version principale du jeu. Contraste immédiatement sur la pelouse verte de la `WeedZone` grâce à son duo rose pivoine + crème et ses grosses joues rougissantes lisibles de loin sur smartphone.
- **Micro-détail :** Aucun ajout géométrique (silhouette de référence pure).

### Variation B (Secondaire) — Rougi-Pousse Sakura
- **Couleurs clés :** Vert frais menthe (`#78E8A8`), pétales rose cerisier clair (`#FFA8C8`) à bordure blanc pur (`#FFF9FB`), joues rose bonbon doux, terreau brun clair.
- **Ce qui change :** Nouvelle texture `512×512` à dégradé sakura + **1 seul micro-détail léger** autorisé : un **petit bourgeon rose** arrondi posé sur le bord supérieur d'une des feuilles-mains (`LeafShield_R`, `< 60` tris, zéro clipping en fermeture).
- **Intérêt en jeu :** Variante saisonnière/météo printanière très mignonne, idéale pour enrichir la collection sans casser la lecture immédiate de la silhouette.

### Variation C (Prestige / Shiny) — Rougi-Pousse Rosée Cristal
- **Couleurs clés :** Vert turquoise pâle nacré (`#7AEFD8`), pétales rose-or irisé (`#FF9EC4` / `#FFE29A`) avec fine bordure dorée peinte en texture, terreau ardoise-brun sombre ponctué de subtiles touches nacrées.
- **Ce qui change :** Finitions satinées/nacrées PBR propres (`Roughness ~0,20`, **zéro Emissive cassé**, zéro transparence verre) + **1 petit ornement prestige léger** sur `Flower_Hood` : une **goutte perle brillante** opaque satinée posée proprement au sommet du bonnet de 3 pétales (`< 80` tris, reliée solidement sans pièce flottante).
- **Intérêt en jeu :** Rappel direct de sa récompense signature (`Rosée Fraîche`), effet collector immédiat dans l'Herbier.

---

## 5. Points d'Attention Critiques pour la Future Fabrication 3D & Animation

1. **Zéro clipping en pose cachée (`LeafShield_L/R` vs `Body_Bulb`) :** Le mouvement de fermeture des deux grandes feuilles-mains devant les joues est l'animation signature de `Rougi-Pousse`. Il faut impérativement placer les pivots d'épaules légèrement décalés en `+X` et donner une courbure concave propre aux feuilles avec **`>= 4 cm` de marge** devant le visage fermé (et ne pas faire se traverser les bords internes des deux feuilles au centre).
2. **Coulissement vertical propre dans `Roots_Nest` :** Lorsque `Body_Bulb` descend de `-0,5` stud (`-35 %`) en réaction d'approche, le bas du bulbe ne doit jamais traverser la paroi avant/arrière du tertre ni dépasser sous `Y = 0`. Le tertre-nid doit donc être sculpté comme une vraie coupe/cuvette épaisse suffisamment large autour du bulbe.
3. **Épaisseur des feuilles & pétales (lisibilité mobile `800×360`) :** `LeafShield_L/R` et les 3 pétales de `Flower_Hood` doivent rester charnus, bombés et doux (`>= 3 cm` réels) pour garder un bel éclairage studio et éviter tout effet papier tranchant.
4. **Joues rougissantes & expression :** Les stries roses des joues et les reflets des yeux sont **peints sur l'atlas `512×512`** (pas de géométrie flottante sur les joues). En jeu, le rougissement supplémentaire se fait via un léger décalage de teinte ou une bouffée VFX discrète sans `Highlight` permanent.
5. **Bouche ondulée → « O » de honte :** Garder le visage bien avancé sur la face `+X` du bulbe pour que la petite bouche `﹏` reste parfaitement lisible de trois-quarts avant et de profil, sans s'enfoncer dans le volume rond.

---

## 6. Checklist des 19 Images Prévues & Suivi Qualité

| # | Fichier cible | Statut | Points vérifiés |
| :-: | :--- | :---: | :--- |
| 01 | `01_principal_3q_avant.png` | ✅ Validée (`10/10`) | Maître 3/4 avant converti PNG `1024×1024`, lisse cartoon propre, visage/joues/4 stries dégagés, bonnet 3 pétales crème-rose, 2 feuilles-moufles, tertre-nid 4 racines, fond `#141D2B→#24394E`, 0 texte |
| 02 | `02_vue_face.png` | ⏳ À générer | Face stricte orthogonale, symétrie des feuilles-mains |
| 03 | `03_vue_dos.png` | ⏳ À générer | Dos strict, raccord bonnet 3 pétales + tertre-nid arrière |
| 04 | `04_vue_profil_gauche.png` | ⏳ À générer | Profil gauche 90°, profondeur visage + courbure feuille-main |
| 05 | `05_vue_profil_droit.png` | ⏳ À générer | Profil droit 90°, symétrie & dégagement avant |
| 06 | `06_vue_3q_arriere.png` | ⏳ À générer | 3/4 arrière 135°, raccord feuilles/pétales/nid |
| 07 | `07_vue_dessus.png` | ⏳ À générer | Plongée 90°, empreinte circulaire `WeedZone` |
| 08 | `08_pose_attente.png` | ⏳ À générer | Entrebâille ses feuilles-mains pour jeter un coup d'œil timide |
| 09 | `09_pose_croissance.png` | ⏳ À générer | Bouton 3 pétales fermé émergeant du nid de terre |
| 10 | `10_pose_approche_reaction.png` | ⏳ À générer | Enfoncée `-35 %`, feuilles-mains refermées devant les joues, yeux gênés visibles |
| 11 | `11_pose_arrachage_etirement.png` | ⏳ À générer | Tirée du nid, feuilles écartées malgré elle, joues écarlates, bouche en O |
| 12 | `12_pose_cri_sortie_terre.png` | ⏳ À générer | Hors du sol, se tortille de gêne, pétales roses qui voltigent |
| 13 | `13_pose_disparition.png` | ⏳ À générer | Brise douce de 5 pétales roses et gouttelettes fraîches |
| 14 | `14_pose_reapparition.png` | ⏳ À générer | Sort juste les yeux et les pétales hors du nid prudemment |
| 15 | `15_vue_explosee_pieces.png` | ⏳ À générer | 5 pièces nettement séparées (`Roots_Nest`, `Body_Bulb`, `LeafShield_L`, `LeafShield_R`, `Flower_Hood`) |
| 16 | `16_variation_A_base.png` | ⏳ À générer | Rendu dédié Variation A (Pivoine) — SHA256 distinct de `01` |
| 17 | `17_variation_B_secondaire.png` | ⏳ À générer | Variation B (Sakura) + petit bourgeon sur une feuille-main |
| 18 | `18_variation_C_prestige.png` | ⏳ À générer | Variation C (Rosée Cristal) + goutte perle brillante au sommet |
| 19 | `19_planche_variations_ABC.png` | ⏳ À générer | Planche A / B / C côte à côte à la même échelle |
