# Fiche des Variations — Zombie 01 : Zombie Infirmier Patch (`ZombieInfirmier`)

> **Statut :** ✅ Complet et inspecté visuellement (`17/17` PNG uniques vérifiés par **SHA256**, `0` doublon + `1` fiche dans `docs/preparation_15_zombies/images/01_ZombieInfirmier/`).  
> **Rôle gameplay :** Soigneur de ligne (Vague 6+, Rare, Neutre, faible à l'Acide / anti-soin de `Rafflésia Toxique` et au tir perforant de `Bambou Sniper`).  
> **Zéro mutation :** Ennemi à part entière, rig canonique `17` os *Fusion A Vinyl Chaos Pop* lisse moderne.

---

## Ce qui ne change pas entre les 3 variations (100 % compatible rig 17 os)

Sur les 3 variations **A, B et C**, la silhouette (taille moyenne `~4,6` studs, posture légèrement penchée vers l'avant, air maladroit et enthousiaste), les proportions et le découpage canonique en **5 sous-meshes séparables** restent strictement identiques :
- **`Mesh_Legs`** (`Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`) : pantalon médical un peu froissé avec déchirure au genou droit et pansement en croix au genou gauche + **baskets sport chunky partagées (`Kit_SportSneaker`)** à semelles plates au sol (`minY = 0`).
- **`Mesh_Torso`** (`Pelvis`, `Spine`, `Chest`) : blouse médicale courte boutonnée tachée de gel, **ceinture utilitaire à poches partagée (`Kit_UtilityBelt`)** sur `Pelvis`, et **harnais / sac dorsal universel (`Kit_BackHarness`)** solidement sanglé sur `Chest` portant le bocal de gel de soin.
- **`Mesh_Arms`** (`UpperArm.L/R`, `LowerArm.L/R`) : manches courtes retroussées, mains vinyle olive expressives ; main droite tenant le **pistolet-seringue cartoon** (`LowerArm.R`), main gauche tenant le **gros pansement beige souriant** (`LowerArm.L`).
- **`Mesh_Head`** (`Neck`, `Head`) : crâne vinyle olive clair lisse, deux grands yeux asymétriques ronds très lisibles, bouche ouverte à dents décalées, langue rose tirée et masque chirurgical descendu sous le menton.
- **`Mesh_Hat`** (`Hat`) : petite calotte d'infirmier penchée sur le côté droit de la tête, posée haut au-dessus du front sans jamais masquer les yeux.

---

## Variation A (Base) — Infirmier Patch Classique (`14_variation_A_base.png`)

- **Nom :** Infirmier Patch Classique
- **Couleurs :** Blanc cassé hôpital (`#EEF4F6`), bleu turquoise médical (`#34C8D8`), vert soin fluo (`#4BFF9A`), croix rouge vif (`#FF4858`), sangles gris ardoise, peau olive claire (`#7DA84C`).
- **Ce qui change :** C'est la version officielle de base du jeu. Blouse blanc cassé tachée de gel vert menthe, pantalon turquoise, baskets blanches à semelles vert menthe lumineux, sac dorsal blanc à grand réservoir cylindrique de gel vert soin, pistolet-seringue blanc/menthe et calotte blanche à croix rouge.
- **Ce qui ne change pas :** Corps, visage, proportions, rig `17` os et les 5 sous-meshes canoniques.
- **Rareté / Usage conseillé :** **Standard V1 (Vague 6+)** — version de base rencontrée dans les vagues classiques.
- **Intérêt en jeu :** Lisibilité instantanée sur téléphone : le trio blanc hôpital + croix rouge + gel vert soin fluo crie immédiatement « **Soigneur prioritaire** » au milieu d'une vague de zombies sombres ou blindés.

---

## Variation B (Secondaire) — Infirmier Urgence Secours (`15_variation_B_secondaire.png`)

- **Nom :** Infirmier Urgence Secours *(variante secours / paramédic de la fiche projet)*
- **Couleurs :** Bleu nuit clair / paramédic (`#3C6092`), bandes haute visibilité jaune sécurité (`#E8EC54`), pantalon bleu-pétrole foncé, gel et semelles bleu-menthe glacé (`#5DF3FA`), sangles gris sombre.
- **Ce qui change :** Recoloration complète façon secouriste d'urgence (blouse et poches bleues à bandes jaune fluo sur les manches et le bas, pantalon bleu-pétrole, gel et semelles cyan-menthe), + **1 petit accessoire léger sur `Hat`** : un **bandeau métallique avec miroir frontal de médecin** ceinturé proprement autour de la calotte blanche à croix rouge.
- **Ce qui ne change pas :** Même corps, même rig `17` os, même pistolet-seringue, même pansement souriant, même sac dorsal et mêmes baskets blanches.
- **Rareté / Usage conseillé :** **Variante Élite / Vagues avancées (ou événement nocturne)**.
- **Intérêt en jeu :** Contraste fort avec la blouse blanche de la Variation A tout en restant 100 % identifiable comme soigneur (croix rouge + miroir médical + seringue + bocal lumineux).

---

## Variation C (Prestige) — Docteur Bio-Or (`16_variation_C_prestige.png`)

- **Nom :** Docteur Bio-Or
- **Couleurs :** Blanc perle satiné (`#F2F3F5`), finitions or métallisé (`#D9A83B`), pantalon et poches gris anthracite (`#343B44`), gel vert émeraude vif (`#38E874`), chrome poli.
- **Ce qui change :** Habillage prestige ultra net : blouse blanc perle bordée de galons dorés, boucles de harnais et boutons or, pantalon et masque anthracite, sac dorsal finition chrome/or à gel émeraude, **pistolet-seringue doré**, + **1 petit ornement prestige léger sur `Hat`** : calotte blanche à **croix dorée et petite visière dorée brillante**.
- **Ce qui ne change pas :** Exactement la même silhouette, le même rig `17` os, le même visage, le même pansement et les mêmes baskets blanches (avec œillets/liserés dorés et semelles vert fluo).
- **Rareté / Usage conseillé :** **Variante Prestige / Vagues Boss & Codex Collector**.
- **Intérêt en jeu :** Effet « chef de clinique » immédiatement valorisant sans ajouter aucune géométrie lourde ; se marie parfaitement avec les récompenses dorées et les boss de fin de palier.

---

## Variation la plus recommandée

1. **Pour la version de base en jeu (V1) : Variation A — Infirmier Patch Classique.** C'est le meilleur contraste visuel face au sol vert du jardin et aux autres zombies : sa blouse blanche et son gel vert soin attirent l'œil en moins d'une seconde pour inciter le joueur à le cibler avec `Bambou Sniper` ou `Rafflésia Toxique`.
2. **Pour une variante spéciale / élite : Variation C — Docteur Bio-Or**, très classe et lisible avec sa seringue dorée et son contraste blanc-anthracite-or (en prenant `16_variation_C_prestige.png` comme référence exacte). La Variation B (`15_variation_B_secondaire.png`) est idéale en variante paramédic nocturne.

---

## Auto-évaluation honnête des 17 images

- **Unicité SHA256 :** `17/17` fichiers PNG uniques (`0` doublon, `0` copie déguisée).
- **Zéro texte / zéro logo :** Validé sur les 16 vues individuelles (`01` à `16`) ; seuls les repères propres `A`, `B`, `C` figurent sous la planche `17_planche_variations_ABC.png`.
- **Aucune image bloquante à refaire (`17/17` exploitables pour la future 3D).**

### Meilleures images (références principales pour la future 3D)
- **`01_principal_3q_avant.png`**, **`02_vue_face.png`**, **`04_vue_profil_gauche.png`**, **`05_vue_profil_droit.png`**, **`06_vue_3q_arriere.png`** : **10/10** — cohérence exceptionnelle entre tous les angles (même tache de gel, même trou genou droit, même pansement en croix genou gauche, même gauche/droite pour la seringue et le pansement, pieds bien à plat au sol, finition vinyle lisse *Fusion A* impeccable).
- **`08_pose_attente.png`**, **`09_pose_marche.png`**, **`10_pose_attaque_speciale.png`**, **`11_pose_touche.png`**, **`12_pose_mort.png`** : **10/10** — expressions hilarantes et lisibles de loin ; le jet de soin vert avec petits `+` sur `10` laisse la silhouette 100 % claire, la calotte qui saute sur `11` et le KO assis sans gore sur `12` donnent des références parfaites pour les futurs clips Slerp (`ZHealCast`, `ZHit`, `ZDeath`).
- **`13_vue_explosee_accessoires.png`** : **10/10** — découpage propre et aéré de tous les accessoires autour du corps (calotte, pansement, ceinture à poches, sac dorsal, pistolet-seringue, chaussures), zéro texte et zéro flèche parasite.
- **`14_variation_A_base.png`**, **`15_variation_B_secondaire.png`**, **`16_variation_C_prestige.png`** : **10/10** — `14` propose une vraie nouvelle pose vitrine unique (pansement ramené devant le buste, seringue levée), et `15`/`16` respectent à la lettre la règle `3B` (même corps/rig + palette + 1 petit ornement sur `Hat`).

### Petits défauts mineurs repérés (honnêteté & arbitrage 3D)
1. **`07_vue_dessus.png`** : l'angle est une forte plongée (`~65°`) plutôt qu'une vue zénithale stricte à `90°`, mais l'encombrement horizontal, la largeur des bras et le dessus de la calotte restent parfaitement lisibles.
2. **Volume du bocal dorsal (`03_vue_dos.png` & `13_vue_explosee_accessoires.png`)** : sur `03_vue_dos.png`, le bocal vert apparaît un peu plus petit/centré, et sur `13_vue_explosee_accessoires.png`, le sac montre deux petits réservoirs latéraux ; **pour la 3D, conserver le grand bocal cylindrique unique** visible sur `01`, `04`, `05` et `06` (plus lisible de loin et plus léger en triangles).
3. **Mains nues vs gants latex** : la fiche texte initiale mentionnait des gants en latex turquoise, mais les 17 rendus utilisent les **mains vert olive nues** (cohérentes avec les autres zombies *Fusion A* et plus lisibles contre le pantalon turquoise) — à conserver tel quel en 3D.
4. **Légers écarts sur `17_planche_variations_ABC.png`** : la planche comparative montre un très bon alignement d'échelle et de contraste entre A, B et C, mais la Variation B y porte une casquette bleu marine + baskets bleu marine, et la Variation C une casquette d'officier + seringue blanche/or. **En 3D, s'appuyer strictement sur `15_variation_B_secondaire.png` et `16_variation_C_prestige.png`** qui conservent exactement la même géométrie de base (`Hat` calotte + `Kit_SportSneaker`).

---

## Risques 3D à anticiper lors de la future fabrication (Blender / Roblox)

1. **Bocal de gel vert fluo (zéro transparence empilée mobile) :** ne jamais utiliser de double paroi transparente (`Glass`/`AlphaBlend`) coûteuse sur téléphone ; modéliser un **cylindre opaque peint brillant** (`Roughness ~0.22`) avec dégradé lumineux vert menthe et reflets peints dans la texture `512×512` (idem pour le réservoir de la seringue).
2. **Tuyau dorsal vers le sac / bras :** sur `06_vue_3q_arriere.png`, un petit tuyau court relie le bocal au boîtier du sac (`Chest`). **Ne pas faire un long tuyau déformable entre `Chest` et `LowerArm.R`** (risque de stretching/clipping à l'animation) : garder la petite boucle de tuyau 100 % rigide sur le sac dorsal (`Chest`) pour zéro artefact.
3. **Masque chirurgical sous le menton (`Mesh_Head`) :** ses deux élastiques blancs vers les oreilles sont très fins sur les images ; en 3D, les épaissir légèrement et les plaquer directement sur les joues (`Mesh_Head`) pour éviter tout flottement ou polygone filiforme invisible.
4. **Accessoires tenus en main (`LowerArm.R` et `LowerArm.L`) :** souder le pistolet-seringue à `LowerArm.R` (avec un `Attachment` `Muzzle_Heal` au bout de l'embout gris) et le gros pansement souriant à `LowerArm.L` ; arrondir l'embout de la seringue (style jouet épais, jamais une aiguille fine).
5. **Budget triangles & micro-détails en texture `512×512` :** viser **`4 400 – 5 000` tris** au total en gardant les volumes principaux en 3D et en peignant en texture : graduations de la seringue, perforations + sourire du pansement, boutons/coutures de la blouse, taches de gel, micro-cratères de peau et lacets fins des baskets.
6. **Pieds & contact au sol :** bien caler les semelles vert fluo de `Kit_SportSneaker` à plat sur `Y = 0.000` (`Root` au sol, `0` poids).
