# Fiche de Cohérence 3D & Variations — Herbe #10 : Truffe-Roi (`10_TruffeRoi`)

> **Dossier isolé :** `docs/preparation_10_herbes_criardes/images/10_TruffeRoi/`  
> **Statut :** 🔄 Maître `01_principal_3q_avant.png` validé (`10/10`) — **`1 / 19` PNG** (`02..19` à générer depuis ce maître).  
> **Passerelle avec l'existant :** Évolution directe de `TruffeSkibidi` (`Brainrot`, `0,8 %` poids, `1` max dans la `WeedZone`).  
> **Échelle Roblox cible :** **`3,5` studs de haut × `2,8` studs de large** (`1 stud = 0,28 m`, soit `0,98 m × 0,78 m` dans Blender ; `minY = 0.000`, face avant **`+X`**).

---

## 1. Identité, Silhouette & Règles de Cohérence 3D

- **Personnalité :** Fière, snob et mégalomane (« Je suis le roi de ce potager ! »), puis panique royale hilarante à `45 %` d'arrachage lorsque sa grande couronne bascule de travers.
- **Silhouette signature (la plus grande des 10 herbes) :**
  - Large dôme de champignon-truffe bombé violet-magenta (`#D83BFF`), constellé de **6 à 8 grosses pépites d'or lisses** (`#FFD644`) incrustées sur le dessus et doublé dessous de **lamelles cyan brillantes** (`#32EEFF`).
  - Grande **couronne royale en or massif à 5 pointes** sertie d'une gemme cyan centrale, solidement posée au sommet du dôme mais montée sur pivot séparé pour basculer net à `45 %` d'arrachage.
  - Pied / corps galbé **violet royal profond** (`#6B2FD9`) avec visage ultra-lisible sur mobile : yeux arrogants mi-clos, **monocle doré** (verre peint opaque brillant, zéro transparence verre réelle), sourire suffisant montrant **1 dent en or massif**.
  - **Cape-feuille pourpre velours** (`#9E1F58`) à bordure dorée, drapée d'un seul bloc épais derrière le dos (jamais papier 2D).
  - **Deux petits bras royaux** croisés fièrement sur la poitrine (puis battants en panique).
  - **Socle de terreau cosmique sombre** incrusté de **4 grosses pépites-racines dorées** posées à plat sur `WeedFloor` (`gap = 0.000`).
- **Direction plastique :** Style **cartoon moderne propre et lisse** (`Shade Smooth`, transitions douces, biseaux lisibles, **zéro low-poly facetté**, **zéro map Emissive**, **zéro pièce flottante**).

---

## 2. Découpe Modulaire en Pièces Séparées (Mini-Rig `7` pièces — Budget `< 3 000` tris)

Toutes les pièces partagent **`1` seul atlas PBR `512×512`** (`ColorMap` + `RoughnessMap` + `MetalnessMap`, `0` Emissive, `0` transparence empilée) et restent fermées sur leurs faces de jonction pour la vue explosée :

| # | Nom de la pièce | Rôle visuel & mécanique | Pivot / Parent | Budget tris cible |
| :-: | :--- | :--- | :--- | :---: |
| **1** | **`Roots_GoldNuggets`** | Socle sombre de terreau cosmique + 4 grosses pépites-racines en or. Reste `0,35 s` au sol quand le roi décolle. | `Root` (`minY = 0.000`, seule pièce `Anchored = true`) | `~340` tris |
| **2** | **`Body_Stem`** | Pied galbé violet royal + visage expressif (yeux mi-clos/paniqués, sourire avec 1 dent d'or massif, collerette royale basse). | Enfant de `Root` (pivot bas-centre : respiration, `LookAtPlayer ±45°`, étirement `Scale Y`). | `~620` tris |
| **3** | **`Mushroom_Dome`** | Gros dôme truffe violet-magenta, lamelles cyan peintes/sculptées douces dessous, **7 grosses pépites d'or lisses** incrustées sur le dessus. | Enfant de `Body_Stem` (`Attach_Top` : léger rebond élastique au cri). | `~720` tris |
| **4** | **`Crown_Royal`** | Grande couronne royale en or massif à 5 pointes + gemme cyan centrale. **Articulée indépendamment** pour basculer de travers à `45 %` d'arrachage et sauter au pop ! | Enfant de `Mushroom_Dome` (`Attach_Crown`). | `~380` tris |
| **5** | **`Cape_Leaf`** | Une seule grande feuille épaisse bombée pourpre velours (`>= 3 cm` d'épaisseur) à liseré or peinte, drapée derrière le dos. | Enfant de `Body_Stem` (dos `-X` : flotte en arrière lors du saut). | `~220` tris |
| **6** | **`Arms_Royal`** (`L`/`R`) | Deux petits bras royaux violets lisses (sans manchettes) : croisés fièrement en attente/approche, agités en panique dès `45 %`. | Enfants latéraux de `Body_Stem`. | `~260` tris |
| **7** | **`Monocle_Shades`** | Monocle doré épais sur l'**œil droit du personnage** (côté gauche image), avec petit pont nasal + tige rigide latérale ancrée vers le col doré de la cape (zéro verre transparent lourd, zéro chaîne molle). | Enfant de `Body_Stem` (face `+X` devant l'œil droit). | `~140` tris |
| **TOTAL** | **7 pièces modulaires** | **100 % compatible `WeedAnimationController.luau` + `Trove`** | **`Root` ancré, mobiles `Massless = true`** | **`~2 680` tris (< `3 000`)** |

---

## 3. Les 3 Variations A / B / C (Règle `3B` Stricte : Même Maillage, Même Rig)

Sur les 3 variations, **le maillage de base, les proportions (`3,5 × 2,8` st), la silhouette, les 7 pièces et le mini-rig sont strictement identiques**. Seules la palette PBR `512×512` et au plus `1` micro-détail léger sur `Crown_Royal` / `Monocle_Shades` changent :

### Variation A (Base Officielle) — Truffe-Roi Royal Violet
- **Palette :** Pied violet royal (`#6B2FD9`), dôme magenta profond (`#D83BFF`) à 7 pépites or (`#FFD644`), lamelles cyan (`#32EEFF`), cape pourpre velours (`#9E1F58`) bordée or, couronne or 5 pointes à gemme cyan, monocle or, socle sombre à 4 pépites-racines or.
- **Rôle en jeu :** Version officielle principale de la `WeedZone` (`Brainrot`, `0,8 %`). Contraste maximal Violet + Or + Cyan sur la pelouse verte, lisible à l'autre bout du Hub.

### Variation B (Secondaire) — Truffe-Roi Empereur Émeraude
- **Palette :** Pied bleu saphir profond (`#1D4E9E`), dôme vert émeraude riche (`#18A86B`) à 7 pépites or chaud (`#FFC938`), lamelles jaune soleil (`#FFE84D`), cape bleu nuit (`#192856`) bordée d'or, couronne or sertie d'un rubis rouge (`#FF2958`), socle ardoise sombre à 4 pépites-racines or-cuivre.
- **Micro-détail léger :** Monocle doré à **verre teinté rubis satiné** (même géométrie de monocle, simple retexturing brillant).
- **Intérêt en jeu :** Variante événement / météo spéciale ou collection saisonnière qui garde la prestance royale avec un code couleur bijou émeraude/saphir très frais.

### Variation C (Prestige / Shiny) — Truffe-Roi Diamant Cosmique
- **Palette :** Pied obsidienne satinée (`#1D1A2B`) et blanc perle irisé (`#F2F4FF`), dôme violet cosmique profond (`#4B1FA8`) constellé de pépites or-platine (`#FFF2B2`), lamelles cyan prismatique (`#4CFFFF`), cape blanc perle doublée or-violet, socle obsidienne à pépites platine-or.
- **Micro-ornement prestige léger :** Couronne impériale en or-platine arborant une **triple gemme cyan** (1 grosse gemme centrale + 2 petites gemmes latérales serties dans la bande de couronne, `+36` tris max, zéro pièce flottante).
- **Intérêt en jeu :** Jackpot ultime de collection / Herbier Prestige, sans aucun `Highlight` permanent ni transparence lourde.

---

## 4. Points d'Attention 3D & Risques à Anticiper (Blender 5.3 → Roblox Studio)

1. **Pépites d'or du dôme (`Mushroom_Dome`) :** limiter la géométrie 3D à **6–8 grosses pépites bombées lisses** bien incrustées dans le dôme (jamais de dizaines de micro-cailloux qui exploseraient le budget triangles) ; peindre les micro-éclats dorés et la texture truffe dans l'atlas `512×512`.
2. **Lamelles cyan sous le dôme :** ne pas sculpter 40 lamelles fines (aliasing mobile et surcoût tris) ; utiliser un anneau inférieur galbé lisse avec **12 à 16 légères ondulations radiales douces** + contraste peint `ColorMap`/`NormalMap` cyan lumineux (`Roughness 0,20`, zéro map Emissive).
3. **Cape-feuille (`Cape_Leaf`) :** sculpter comme **1 seul volume épais incurvé** (`~220` tris, épaisseur `>= 3 cm` réels) avec léger décalage arrière (`-X`) pour éviter tout clipping dans `Body_Stem` lors de l'étirement `Scale Y` ou de la rotation `LookAtPlayer`.
4. **Couronne basculante (`Crown_Royal`) :** placer son pivot exactement au centre-bas de la base de la couronne sur le sommet du dôme (`Attach_Crown`), en fermant la calotte du dôme sous la couronne afin qu'aucun trou n'apparaisse quand la couronne bascule de `30–40°` à `45 %` d'arrachage ou vole au-dessus de la tête dans `12_pose_cri_sortie_terre`.
5. **Monocle sans transparence lourde (`Monocle_Shades`) :** zéro `Glass` ou transparence empilée mobile ; modéliser un anneau doré épais proprement plaqué devant l'œil droit (`+X`, zéro chaîne fine pendante qui traverse le visage) avec un disque opaque brillant bleu-glace/reflet diagonal peint (`Roughness 0,12`).
6. **Contraste visage / dent en or :** bien dégager la face avant du pied (`Body_Stem`) sous le rebord du dôme (inclinaison du dôme légèrement relevée à l'avant) pour que les yeux, le monocle et la dent en or restent parfaitement lisibles en vue plongeante caméra joueur Roblox.

---

## 5. Journal d'Auto-Évaluation Visuelle & Verrouillage (`01..19`)

### Image Maître Validée (`1 / 19`)
- **`01_principal_3q_avant.png` — ✅ 10/10 (0 défaut)** : PNG natif (`89 50 4E 47`), `1024×1024`, `1 436 293` octets, SHA256 `F6E0A7EA5B9A2782AD21611A394EB7BC5340E5A2A52C672A2555ACD0275BD317`.
- **Repères visuels VERROUILLÉS pour les futures vues `02..19` et la 3D :**
  - **Style & fond :** vinyle cartoon moderne lisse (zéro low-poly facetté, zéro texte/logo), fond studio bleu-ardoise `#141D2B → #24394E`.
  - **Couronne (`Crown_Royal`) :** or métallique satiné **5 pointes** terminées chacune par une petite boule dorée + **1 gemme ovale cyan** sertie au centre avant, posée bien à plat sur le dôme.
  - **Dôme truffe (`Mushroom_Dome`) :** magenta-violet satiné légèrement lobé, **7–8 grosses pépites d'or facettées-douces** incrustées sur le dessus, **lamelles radiales cyan lumineuses** dessous.
  - **Visage & accessoires (`Body_Stem` + `Monocle_Shades`) :** pied/ventre violet royal lisse avec **2 petits pieds violets trapus** plantés dans le tertre ; regard snob mi-clos ; **monocle doré sur l'œil droit du personnage** (côté gauche image) avec pont nasal + petite tige latérale rigide descendant vers le col doré ; sourire arrogant avec **1 dent en or massif côté gauche du personnage** (côté droit image).
  - **Bras & cape (`Arms_Royal` + `Cape_Leaf`) :** 2 bras violets lisses croisés sur le ventre (sans manchettes) ; cape épaisse **pourpre-carmin velours** à **grosse bordure dorée bombée** en col sur les épaules, tombant jusqu'au tertre.
  - **Socle (`Roots_GoldNuggets`) :** tertre de terreau brun sombre bien posé à plat avec racines ramifiées apparentes et **4 pépites d'or** (2 grosses devant + 2 plus petites sur les côtés).

### Vues Restantes (`18 / 19`)
- `02_vue_face.png` à `19_planche_variations_ABC.png` : à générer en fournissant systématiquement `01_principal_3q_avant.png` comme référence absolue.
