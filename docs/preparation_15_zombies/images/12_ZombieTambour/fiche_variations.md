# Fiche des Variations — Zombie 12 : Zombie Tambour Hype (`ZombieTambour`)

> **Statut :** ⏸️ **En pause quota image (`1/17` PNG générée et validée `PASS`)** — reset quota API attendu (`RESOURCE_EXHAUSTED`, ~2h39).  
> **Dossier :** `docs/preparation_15_zombies/images/12_ZombieTambour/`  
> **Rôle gameplay :** Soutien Booster de groupe (Vague 8+, Rare, Neutre — accélère la vitesse de marche et la cadence de morsure de tous les zombies proches sur sa ligne et les deux voisines via une aura dorée non cumulable). Contres clés : `Bambou Sniper`, `Lotus Cristal`, `Menthe Chill`, `Maïs Popcorn`.  
> **Zéro mutation :** Ennemi à part entière, rig canonique `17` os *Fusion A Vinyl Chaos Pop* lisse moderne.

---

## 1. État Exact des Images (Vérifié sur Disque — 0 Doublon)

| Statut | Quantité | Fichiers exacts |
| :--- | :---: | :--- |
| ✅ **Validée (`PASS`)** | **1 / 17** | `01_principal_3q_avant.png` (`1 291 634` octets • SHA256 `0013CED1D3868987…`) — également intégrée et validée sur [planche_comparative_11_a_15.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/planche_comparative_11_a_15.png). |
| ⏳ **Restantes (au retour du quota)** | **16 / 17** | `02_vue_face.png`, `03_vue_dos.png`, `04_vue_profil_gauche.png`, `05_vue_profil_droit.png`, `06_vue_3q_arriere.png`, `07_vue_dessus.png`, `08_pose_attente.png`, `09_pose_marche.png`, `10_pose_attaque_speciale.png`, `11_pose_touche.png`, `12_pose_mort.png`, `13_vue_explosee_accessoires.png`, `14_variation_A_base.png` *(DOIT être une nouvelle génération unique dédiée, jamais une copie de `01_principal_3q_avant.png`)*, `15_variation_B_secondaire.png`, `16_variation_C_prestige.png`, `17_planche_variations_ABC.png`. |

> **Règle de reprise stricte :** Toujours passer [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/12_ZombieTambour/01_principal_3q_avant.png) comme référence visuelle obligatoire pour générer les 16 vues manquantes (`02..17`) et vérifier `17/17` SHA256 uniques (`0` copie déguisée).

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (À Verrouiller pour `02..17` et la 3D)

Inspection visuelle directe de [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/12_ZombieTambour/01_principal_3q_avant.png) : **10/10** — style vinyle lisse *Fusion A* éclatant, silhouette de fanfare immédiatement reconnaissable au-dessus de toute une horde grâce au shako + plume rouge, zéro texte, bottes bien à plat au sol.

### Éléments anatomiques et accessoires verrouillés (invariants des 3 variations A / B / C)
- **Gabarit & posture :** corps de taille normale (`~4,6` studs jusqu'au sommet du crâne) surmonté d'un grand chapeau shako à plume rouge qui porte sa hauteur lisible à `~5,7` studs (le point le plus haut parmi les zombies normaux, tout en restant clairement sous le Mini-Boss `15 Titan Chantier` `6,2` studs sur `planche_comparative_11_a_15.png`).
- **`Mesh_Hat` (`Hat`) :**
  - Haut chapeau cylindrique **shako bleu royal** (`#2A4EA8`) légèrement évasé vers le haut, large rebord supérieur doré, visière noire bordée d'or.
  - Cordon tressé doré en guirlande devant, retenu par deux boutons dorés latéraux et un médaillon rond central doré d'où sort une **grosse plume sculptée rouge vif** inclinée légèrement vers le haut.
  - Fine jugulaire sombre sur le côté du visage *(à simplifier proprement en 3D — voir section 5)*.
- **`Mesh_Head` (`Neck`, `Head`) :**
  - Peau vinyle olive (`#77A243`), grands yeux blancs ronds très écarquillés pleins d'énergie, bouche largement ouverte avec dents carrées décalées.
  - **Gros sifflet doré** tenu dans le coin gauche de la bouche (côté droit à l'écran).
- **`Mesh_Torso` (`Pelvis`, `Spine`, `Chest`) :**
  - Veste de fanfare **rouge vif** (`#E63244`) boutonnée à double rangée de boutons et brandebourgs dorés, col droit rouge/or, **grosses épaulettes dorées à franges**, **ceinture blanche** à la taille et **sangles blanches croisées** sur la poitrine.
  - **Grosse caisse de fanfare (`Chest`) :** tambour cylindrique blanc crème (`#FAF6EA`) cerclé d'or avec fût rouge à motifs triangulaires rouges/blancs/or et gros tirants métalliques dorés, suspendu devant le bas-torse / côté gauche en laissant les jambes libres.
- **`Mesh_Arms` (`UpperArm.L/R`, `LowerArm.L/R`) :**
  - Manches rouges à revers de poignets rouge/or, **gros gants blancs** levés en l'air.
  - Chaque main tient une **grosse mailloche en bois marron** terminée par une **tête ronde rembourrée rouge/blanc/rouge**.
- **`Mesh_Legs` (`Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`) :**
  - Pantalon de parade **bleu royal** à bande verticale dorée sur l'extérieur des jambes.
  - **Bottes lourdes de parade partagées (`Kit_HeavyBoot`)** : noir brillant à **revers supérieur doré en pointe V** devant et semelles épaisses noires à liseré blanc crème posées bien à plat (`minY = 0`).

---

## 3. Les 3 Variations Prévues (Règle `3B` — Même Corps & Rig `17` Os)

### Variation A (Base) — Fanfare Rouge & Or (`14_variation_A_base.png` à générer)
- **Nom :** Fanfare Rouge & Or
- **Couleurs :** Veste rouge fanfare (`#E63244`), pantalon & shako bleu royal (`#2A4EA8`), galons & épaulettes or (`#FFD23B`), tambour blanc/rouge/or (`#FAF6EA`), bottes noires/or, peau olive (`#77A243`).
- **Ce qui change :** Version officielle de base correspondant exactement à `01_principal_3q_avant.png` (présentée en nouvelle pose vitrine de défilé sur `14_variation_A_base.png`).
- **Rareté / Usage conseillé :** **Standard V1 (Vague 8+)** — meneur de horde prioritaire à éliminer vite.
- **Intérêt en jeu :** Le duo **rouge fanfare + plume géante + or** fonctionne comme un véritable gyrophare visuel au-dessus des zombies lents (`Cône ×3`, `Bélier`, `Chef Métal`) pour avertir le joueur : « coupe la musique d'abord ! ».

### Variation B (Secondaire) — Fanfare Émeraude (`15_variation_B_secondaire.png` à générer)
- **Nom :** Fanfare Émeraude
- **Couleurs :** Veste **vert émeraude** (`#1CA86B`) à galons et épaulettes **argent poli**, pantalon blanc cassé à bande émeraude, shako émeraude/argent, tambour blanc/émeraude/argent, bottes noires à revers argent.
- **Ce qui change :** Recoloration fanfare de parade printanière/stade + **1 petit changement léger sur `Hat`** : **plume jaune vif en éventail** légèrement plus large au sommet du shako (même base `Hat`).
- **Ce qui ne change pas :** Exactement le même corps, le même sifflet, la même grosse caisse, les mêmes mailloches, les mêmes bottes `Kit_HeavyBoot` et le même rig `17` os.
- **Rareté / Usage conseillé :** **Variante Élite / Vagues avancées (V13+)**.

### Variation C (Prestige) — Chef d'Orchestre Royal (`16_variation_C_prestige.png` à générer)
- **Nom :** Chef d'Orchestre Royal
- **Couleurs :** Veste & shako **violet impérial** (`#5C22A8`) à galons/épaulettes **or brillant**, pantalon noir satiné à bande or, tambour **noir brillant et or**, mailloches à têtes magenta/or, bottes noir & or.
- **Ce qui change :** Finition royale ultra contrastée + **1 petit ornement prestige léger sur `Hat`** : **double plume lumineuse or & magenta** fixée dans le médaillon frontal du shako.
- **Ce qui ne change pas :** Exactement le même corps, les mêmes proportions, le même rig `17` os et les mêmes 5 sous-meshes canoniques.
- **Rareté / Usage conseillé :** **Variante Prestige / Vagues Boss & Codex Collector**.

---

## 4. Variation la Plus Recommandée

1. **Pour la version de base en jeu (V1) : Variation A — Fanfare Rouge & Or.** Son rouge chaud et son shako bleu royal à grande plume rouge offrent une lisibilité exemplaire sur l'herbe verte et s'accordent à merveille avec le reste du roster sur `planche_comparative_11_a_15.png`.
2. **Pour une variante spéciale / élite : Variation C — Chef d'Orchestre Royal**, dont le tambour noir & or et la double plume or/magenta crient immédiatement « gros boost de horde » sans ajouter de lourdeur 3D.

---

## 5. Risques 3D Précis Observés sur l'Image Maître (À Anticiper en Blender / Roblox)

1. **Franges des épaulettes & cordon tressé du shako (`Mesh_Torso` / `Mesh_Hat`) :** sur `01_principal_3q_avant.png`, chaque frange dorée et chaque torsion de corde est très détaillée. En 3D mobile (`4 200 – 5 400` tris), **ne jamais modéliser des dizaines de franges individuelles** : utiliser des **épaulettes en blocs pleins bombés** (légèrement cannelés) et un **tube simple courbe** pour la guirlande du shako, en peignant le relief des franges et tresses dans la `ColorMap` + `NormalMap` `512×512`.
2. **Position de la grosse caisse (`Chest`) vs marche militaire genoux hauts (`Walk`) :** sur l'image maître, la grosse caisse descend assez bas devant la cuisse gauche. En 3D, la **remonter et la centrer légèrement plus haut sur `Chest`** (au-dessus de la ligne des hanches) pour garantir **zéro clipping** lorsque `Thigh.L/R` lèvent haut les genoux en marche de défilé, tout en permettant aux deux mailloches (`LowerArm.L/R`) de frapper proprement la caisse pendant `ZSpecialCast`.
3. **Tirants du tambour & double boutonnage de veste (`Mesh_Torso`) :** limiter le tambour à **`6` tirants cylindriques épais** bien propres (plutôt que 12–16 tiges fines) et peindre les triangles rouges/or, les brandebourgs et les petits boutons en texture `512×512` (ou garder seulement 4 gros boutons simples en relief).
4. **Jugulaire du shako (`Mesh_Hat` vs `Mesh_Head`) :** sur l'image maître, une jugulaire passe du chapeau jusqu'au bas de la mâchoire. Comme `Mesh_Hat` (`Hat`) doit pouvoir rebondir librement (anim `Hit` / `Death` / échange Bio-Lab), **ne pas attacher une longue sangle rigide sous le menton à l'os `Hat`** (elle traverserait les joues dès que le chapeau penche) : arrêter proprement l'attache sur les boutons latéraux du shako (ou peindre un léger détail sur `Mesh_Head` si souhaité, idéalement omis pour un `Mesh_Hat` 100 % propre).
5. **Sifflet doré dans la bouche (`Mesh_Head`) :** souder rigidement le sifflet dans `Mesh_Head` (`~60–80` tris, volume épais style jouet bien lisible de loin), jamais détaché ni trop fin.
6. **Hauteur totale & centre de gravité :** garder le corps humain à taille standard (`~4,6` studs) et le sommet de la plume vers `~5,7` studs (toujours inférieur au Mini-Boss `15` `6,2` studs), avec les semelles de `Kit_HeavyBoot` parfaitement posées à `minY = 0.000`.
7. **Budget global :** viser **`4 500 – 5 200` tris** (toutes micro-gravures de plume, coutures, franges et motifs tambour peints en texture `512×512`).
