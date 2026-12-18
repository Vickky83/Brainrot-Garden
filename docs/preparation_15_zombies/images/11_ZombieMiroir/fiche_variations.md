# Fiche des Variations — Zombie 11 : Zombie Disco Miroir (`ZombieMiroir`)

> **Statut :** ⏸️ **En pause quota image (`1/17` PNG générée et validée `PASS`)** — reset quota API attendu (`RESOURCE_EXHAUSTED`, ~2h39).  
> **Dossier :** `docs/preparation_15_zombies/images/11_ZombieMiroir/`  
> **Rôle gameplay :** Tank Réflecteur (Vague 10+, Épique — son panneau miroir renvoie les tirs droits simples non perforants vers tes plantes ; totalement vulnérable aux tirs en cloche, à la mêlée, aux ondes sonores, aux tirs perforants et à l'aimant). Contres clés : `Bomba Brainrot`, `Dionée Croqueuse`, `Ananas Bass`, `Orchidée Aimant`, `Bambou Sniper`.  
> **Zéro mutation :** Ennemi à part entière, rig canonique `17` os *Fusion A Vinyl Chaos Pop* lisse moderne.

---

## 1. État Exact des Images (Vérifié sur Disque — 0 Doublon)

| Statut | Quantité | Fichiers exacts |
| :--- | :---: | :--- |
| ✅ **Validée (`PASS`)** | **1 / 17** | `01_principal_3q_avant.png` (`1 437 607` octets • SHA256 `97FDF5F3FE49A7D5…`) — également intégrée et validée sur [planche_comparative_11_a_15.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/planche_comparative_11_a_15.png). |
| ⏳ **Restantes (au retour du quota)** | **16 / 17** | `02_vue_face.png`, `03_vue_dos.png`, `04_vue_profil_gauche.png`, `05_vue_profil_droit.png`, `06_vue_3q_arriere.png`, `07_vue_dessus.png`, `08_pose_attente.png`, `09_pose_marche.png`, `10_pose_attaque_speciale.png`, `11_pose_touche.png`, `12_pose_mort.png`, `13_vue_explosee_accessoires.png`, `14_variation_A_base.png` *(DOIT être une nouvelle génération unique dédiée, jamais une copie de `01_principal_3q_avant.png`)*, `15_variation_B_secondaire.png`, `16_variation_C_prestige.png`, `17_planche_variations_ABC.png`. |

> **Règle de reprise stricte :** Toujours passer [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/11_ZombieMiroir/01_principal_3q_avant.png) comme référence visuelle obligatoire pour générer les 16 vues manquantes (`02..17`) et vérifier `17/17` SHA256 uniques (`0` copie déguisée).

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (À Verrouiller pour `02..17` et la 3D)

Inspection visuelle directe de [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/11_ZombieMiroir/01_principal_3q_avant.png) : **10/10** — silhouette disco immédiatement culte et hilarante, style vinyle lisse *Fusion A* ultra propre, zéro texte, chaussures compensées solidement ancrées au sol.

### Éléments anatomiques et accessoires verrouillés (invariants des 3 variations A / B / C)
- **Gabarit & posture :** taille normale-grande (`~5,0` studs avec l'afro), buste fier et droit, pose disco emblématique (bras droit tendu vers le ciel avec l'index levé, bras gauche portant le bouclier miroir sur le côté gauche).
- **`Mesh_Head` (`Neck`, `Head`) :**
  - Peau vinyle olive (`#6E9B45`), **lunettes en forme d'étoiles dorées** (`Kit_GoggleMount`) laissant parfaitement lire les deux grands yeux asymétriques (œil droit grand ouvert, œil gauche mi-clos confiant).
  - Grand sourire éclatant avec **une dent supérieure en or brillant** à droite du personnage (côté gauche à l'écran) et dents blanches décalées.
- **`Mesh_Hat` (`Hat`) :**
  - Énorme **coupe afro ronde violet-noir foncé** sculptée en boucles sphériques lisses et régulières.
  - **Grand peigne afro doré brillant** (manche percé + dents épaisses) planté en biais en haut à gauche de l'afro (côté droit à l'écran).
- **`Mesh_Torso` (`Pelvis`, `Spine`, `Chest`) :**
  - Veste disco blanche ajustée à **grands revers pointus violet pailleté** et deux rabats de poches blancs, ouverte sur une chemise violette en V.
  - **Grosse chaîne dorée + gros médaillon boule à facettes dorée** pendant au centre de la poitrine, ceinture blanche à boucle rectangulaire dorée.
- **`Mesh_Arms` (`UpperArm.L/R`, `LowerArm.L/R`) :**
  - Manches blanches à **larges poignets violet pailleté**, mains vinyle olive nues : main droite pointant fièrement un doigt vers le haut, main gauche tenant le bouclier derrière sa poignée.
- **`Equip_MirrorShield` (6e sous-mesh séparable — `Kit_FrontPanel`) :**
  - **Forme verrouillée :** grand **bouclier écusson galbé à bords arrondis** *(encore plus lisible qu'un rectangle plat — à conserver absolument sur toutes les vues `02..17` et en 3D !)*, large bordure **violette** sertie de petits rivets dorés + liseré intérieur doré, surface bombée quadrillée de **carreaux miroir argent/gris/blanc** brillants.
  - Attaché sur `LowerArm.L` / `Chest` (contrat identique à `FrontShield`, cassable ou arrachable par `Orchidée Aimant`).
- **`Mesh_Legs` (`Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`) :**
  - **Pantalon pattes d'éléphant blanc** à bande latérale violet pailleté.
  - **Grosses chaussures compensées disco** : empeigne argent métallisé, liseré or au-dessus d'une épaisse semelle blanche à talon compensé bien à plat au sol (`minY = 0`).

---

## 3. Les 3 Variations Prévues (Règle `3B` — Même Corps & Rig `17` Os)

### Variation A (Base) — Disco Argent-Violet (`14_variation_A_base.png` à générer)
- **Nom :** Disco Argent-Violet
- **Couleurs :** Costume blanc brillant (`#F8FAFC`), revers/poignets/cadre violet disco (`#8A3CFF`), bouclier argent miroir (`#E4EDF7`), or pailleté (`#FFD442`), afro violet-noir, peau olive (`#6E9B45`).
- **Ce qui change :** Version officielle de base correspondant exactement à `01_principal_3q_avant.png` (présentée dans une nouvelle pose vitrine disco dédiée sur `14_variation_A_base.png`).
- **Rareté / Usage conseillé :** **Standard V1 (Vague 10+)** — contre-stratégie majeure contre les lignes composées uniquement de tireurs droits.
- **Intérêt en jeu :** Le trio **blanc pur + violet disco + miroir argenté** est immédiatement reconnaissable à l'autre bout de la grille et annonce instantanément la mécanique de renvoi des tirs.

### Variation B (Secondaire) — Disco Funk Turquoise (`15_variation_B_secondaire.png` à générer)
- **Nom :** Disco Funk Turquoise
- **Couleurs :** Costume bleu ciel lumineux (`#46B8F5`) à revers et bandes jaune-or, chemise bleu nuit, bouclier turquoise-argent à cadre or, compensées bleu ciel/or, afro brun-nuit.
- **Ce qui change :** Recoloration funk très ensoleillée + **1 petit changement léger sur `Head`** : **lunettes disco rondes oversize cyan** à monture dorée (à la place des étoiles) sur le même `Kit_GoggleMount`.
- **Ce qui ne change pas :** Exactement la même silhouette, la même coupe afro + peigne, le même bouclier écusson `Equip_MirrorShield`, le même pantalon pattes d'éléphant et le même rig `17` os.
- **Rareté / Usage conseillé :** **Variante Élite / Vagues avancées (V14+)**.

### Variation C (Prestige) — Disco Platine-Arc-en-Ciel (`16_variation_C_prestige.png` à générer)
- **Nom :** Disco Platine-Arc-en-Ciel
- **Couleurs :** Costume **noir pailleté or** (`#1D202C` + `#FFD442`), revers or métallisé, bouclier **miroir prismatique rose-cyan-or** à cadre noir & or, compensées chrome et or, afro noir jais.
- **Ce qui change :** Finition VIP ultra spectaculaire + **1 petit ornement prestige léger sur `Hat`** : **mini-boule à facettes argent/or** fixée dans le haut de l'afro à côté du peigne doré.
- **Ce qui ne change pas :** Exactement le même corps, les mêmes proportions, le même rig `17` os et les mêmes 5 sous-meshes + `Equip_MirrorShield`.
- **Rareté / Usage conseillé :** **Variante Prestige / Vagues Boss & Codex Collector**.

---

## 4. Variation la Plus Recommandée

1. **Pour la version de base en jeu (V1) : Variation A — Disco Argent-Violet.** Validée sur `planche_comparative_11_a_15.png` : son costume blanc éclatant crée un contraste maximal à côté du rouge du `12 Tambour`, de l'indigo du `13 Ninja`, du rouge laqué du `14 Gigogne` et du jaune chantier du `15 Titan`, tout en gardant le miroir argenté ultra lisible.
2. **Pour une variante collector / prestige : Variation C — Disco Platine-Arc-en-Ciel**, avec son bouclier prismatique et sa mini-boule à facettes dans l'afro (effet « star de fin de vague » immédiat sans surcharge 3D).

---

## 5. Risques 3D Précis Observés sur l'Image Maître (À Anticiper en Blender / Roblox)

1. **Coupe afro à boucles (`Mesh_Hat`) — piège #1 de triangle count :** sur `01_principal_3q_avant.png`, l'afro montre une multitude de petites boules serrées. **Interdiction en 3D mobile de modéliser 80–120 sphères séparées** (exploserait le budget `> 10 000` tris !).
   - **Recommandation 3D :** modéliser une **silhouette nuageuse propre à 12–18 gros lobes fusionnés** (`~450–650` tris max) et peindre le relief/ombrage des petites boucles dans la **`ColorMap` + `NormalMap` `512×512`**.
2. **Surface à facettes du bouclier (`Equip_MirrorShield`) :** ne jamais créer des dizaines de petits carreaux en géométrie 3D ; modéliser **un seul écusson bombé propre** (`~320–420` tris, bordure violette + rivets simplifiés) et tout faire via une **texture miroir quadrillée très contrastée** (`Metalness ~0.85`, `Roughness ~0.18`). Bien conserver une poignée arrière simple et pondérer à `100 %` sur `LowerArm.L` (ou `Chest`) pour le casser/arracher proprement en combat.
3. **Verres des lunettes étoile (`Mesh_Head`) — zéro transparence empilée :** sur l'image maître, les verres sont légèrement translucides devant les yeux. Sur Roblox mobile, **ne pas empiler un matériau `Glass`/`AlphaBlend` devant les globes oculaires** : laisser les **montures étoiles dorées évidées (sans vitre)** pour que les yeux expressifs restent 100 % nets à toute distance, zéro coût alpha.
4. **Chaîne et médaillon boule à facettes (`Mesh_Torso`) :** ne pas modéliser maillon par maillon ; utiliser un **collier tubulaire lisse** collé au torse (`Chest`) avec texture maillons + une sphère low-poly (`~64–96` tris) à texture boule à facettes pour le médaillon (zéro ballottement physique inutile).
5. **Pantalon pattes d'éléphant vs chaussures compensées (`Mesh_Legs`) :** les bas de jambes évasés descendent bas sur les talons compensés ; bien répartir les poids `Shin.L/R` → `Foot.L/R` et garder un léger dégagement intérieur autour de la cheville pour éviter tout clipping pendant la marche chaloupée disco (`Walk`), avec les 2 semelles compensées parfaitement planes à `minY = 0.000`.
6. **Dents du peigne doré (`Mesh_Hat`) :** épaissir légèrement les dents du peigne (5–6 dents robustes ou bloc cranté propre) pour qu'elles restent lisibles sur petit écran sans aliasing.
7. **Budget global :** viser **`4 600 – 5 300` tris** (incluant `Equip_MirrorShield`), textures `512×512` pour paillettes violettes, facettes miroir, boucles afro et coutures.
