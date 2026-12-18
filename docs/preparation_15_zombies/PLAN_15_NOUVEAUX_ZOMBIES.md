# Plan de Préparation — Les 15 Prochains Zombies de Brainrot Garden

> **Statut :** ✅ Plan validé — Dossier de préparation isolé (`docs/preparation_15_zombies/`).  
> **Isolation totale garantie :** Ce travail ne modifie **rien** dans le jeu actuel (`Jardin1212`), ni le Master Index, ni les plans existants, ni `VFXManager`, ni `CombatEngine`, ni les plantes, ni les modèles 3D existants.  
> **Aucune image générée, aucun modèle 3D créé** à cette étape.  
> **Zéro mutation zombie :** Chaque zombie ci-dessous est un ennemi à part entière, avec son propre comportement et son propre visuel. Aucune mutation n'est proposée.  
> **Fichiers compagnons dans ce dossier :**  
> - Mécaniques & garde-fous : [MECANIQUES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md)  
> - Catalogue d'accessoires réutilisables : [CATALOGUE_ACCESSOIRES_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md)  
> - Préparation complète des images : [PROMPTS_IMAGES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PROMPTS_IMAGES_15_ZOMBIES.md)

---

## 1. Objectif & Cadre Vérifié sur le Jeu Actuel

### Ce qui existe déjà dans le jeu (à ne pas recopier)
Le jeu possède déjà **9 zombies + 1 Méga-Boss** :
1. **Zombie Basique** : marcheur simple (blazer marron, lunettes pixel, baskets cyan).
2. **Zombie Cône** : résistant moyen (blouson cuir noir, 1 cône orange néon).
3. **Zombie Cône ×3** : tank lourd (plastron acier, 3 cônes empilés).
4. **Zombie Bouclier** : bloqué de face par un bouclier cassable (tenue SWAT + bouclier cyan).
5. **Zombie Sprinter** : coureur très rapide (survêtement rouge, ressorts aux chevilles).
6. **Zombie VR Glitch** : se téléporte en avant par petits sauts (casque VR magenta/cyan, hoodie violet).
7. **Zombie Invoqueur** : fait apparaître 2 Mini-Zombies à moitié vie (mage violet/or, sceptre).
8. **Zombie Trésor** : court vite sans attaquer pour fuir avec son coffre plein d'or.
9. **Mini-Zombie** : petit sbire rapide et léger invoqué par l'Invoqueur.
10. **Méga-Zombie Boss** : colosse géant (toutes les 5 vagues) qui frappe le sol et étourdit une plante.

### Ce qui manque pour créer de vraies décisions face aux 21 plantes (6 actuelles + 15 nouvelles)
Les 15 nouvelles plantes apportent du **soin** (`Aloe Docteur`), du **gel** (`Menthe Chill`, `Lotus Cristal`), de l'**anti-soin** (`Rafflésia Toxique`), un **sniper précis** (`Bambou Sniper`), un **aimant anti-métal** (`Orchidée Aimant`), des **pièges glissants** (`Banane Glissade`), du **recul** (`Oignon Pleureur`), une **onde sur 3 lignes** (`Ananas Bass`), un **bouclier arrière** (`Citrouille Bunker`) et une **morsure mêlée** (`Dionée Croqueuse`).

Les 15 nouveaux zombies ci-dessous sont pensés en miroir exact pour que **chaque plante ait une vraie raison d'être choisie** : soigneur ennemi, lanceur qui vise l'arrière, sauteur à la perche, bélier briseur de murs, blindé métallique, pollueur anti-soin, bloqueur de glace, patineur changeur de ligne, ruche à drones sur 3 lignes, pilleur d'orbes, tank miroir, booster de groupe, ninja fumigène, zombie qui se divise en deux et mini-boss intermédiaire.

---

## 2. Règles Techniques & Artistiques Conservées (Sans Rien Casser)

- **Style visuel :** cartoon propre, moderne et plus lisse (façon figurine vinyle *Fusion A*, volumes arrondis et nets, couleurs franches, expressions drôles lisibles de loin — **pas** de low-poly facetté ni de détails minuscules invisibles sur téléphone).
- **Proportions et taille :**
  - Zombie normal : environ **4,3 à 5,5 studs** de haut (pieds posés au sol à `Y = 0`, regard tourné vers l'avant `-X` en jeu).
  - Mini-Boss intermédiaire (`Zombie Titan Chantier`) : environ **6,2 studs** de haut (plus grand qu'un zombie élite, mais plus compact que le Méga-Zombie Boss de `7,5 studs`).
- **Rig canonique 17 os conservé à 100 % :**
  - `Root` (au sol, 0 poids) + **16 os de mouvement** : `Pelvis` (bassin), `Spine` (ventre), `Chest` (torse), `Neck` (cou), `Head` (tête), `Hat` (coiffe/casque), `UpperArm.L/R` (bras haut), `LowerArm.L/R` (avant-bras/mains), `Thigh.L/R` (cuisses), `Shin.L/R` (tibias), `Foot.L/R` (pieds).
- **Découpage 3D identique aux zombies actuels :**
  - Les **5 parties séparables** : `Mesh_Head` (tête), `Mesh_Hat` (coiffe), `Mesh_Torso` (torse), `Mesh_Arms` (bras), `Mesh_Legs` (jambes).
  - Un **6e objet séparable optionnel** (`Equip_*`, comme `FrontShield` sur le Zombie Bouclier actuel) uniquement quand un bouclier, une marmite ou un panneau peut être cassé ou arraché en combat.
- **Poids mobile léger :** viser **4 200 à 5 400 triangles** par zombie normal (`< 6 500` pour le Mini-Boss), textures propres `512×512`, **zéro transparence empilée** (les verres, l'eau ou la glace sont peints brillants et opaques), effets visuels simples qui réutilisent les flipbooks du jeu.

---

## 3. Catalogue des Accessoires Réutilisables (Gain de Temps 3D & Cohérence)

Pour fabriquer les futurs modèles plus vite tout en gardant des silhouettes uniques, plusieurs familles d'accessoires seront partagées avec des couleurs et textures différentes :

| Famille d'accessoire | Point d'attache (rig 17 os) | Zombies qui le réutilisent | Ce qui change entre eux |
| :--- | :--- | :--- | :--- |
| **Harnais / Sac dorsal universel** | Dos du torse (`Chest`) | Infirmier (sac soin), Catapulte (boîte pizza), Cryo (bonbonne givre), Ruche (sac-ruche), AspiCash (sac aspirateur) | Même sangles et attache dorsale ; seule la forme simple du réservoir change. |
| **Baskets sport chunky** | Pieds (`Foot.L` / `Foot.R`) | Parkour, Roller (avec 4 roues clipsées dessous), Fumée, Gigogne, Infirmier | Couleurs, lacets et petite pièce optionnelle sous la semelle. |
| **Bottes lourdes de chantier** | Pieds (`Foot.L` / `Foot.R`) | Bélier, Chef Métal, Baril Toxique, Cryo, Tambour, Titan Chantier | Échelle et couleurs (acier, jaune chantier, caoutchouc noir, blanc neige). |
| **Ceinture utilitaire à poches** | Bassin (`Pelvis`) | Infirmier, Chef Métal, Baril Toxique, Ruche, Fumée, Titan Chantier | Poches médicales, boules fumigènes, mini-outils ou aimants. |
| **Panneau / Bouclier tenu devant** | Torse / Avant-bras (`Chest` + `LowerArm.L/R`) | Bélier (porte de frigo), Miroir (panneau disco), réutilise le système `FrontShield` | Forme frontale plate ou bombée, cassable/arrachable proprement. |
| **Casque / Coiffe clipsée** | Sommet tête (`Hat`) | Chef Métal (marmite), Baril Toxique (casque), Ruche (casque antenne), Titan Chantier (casque gyrophare) | Même zone d'emboîtement sur le crâne sans jamais cacher les yeux. |
| **Lunettes / Visière frontale** | Visage (`Head`) | Catapulte (visière), Parkour (bandeau sport), Cryo (lunettes ski), Ruche (lunettes tech), Roller (lunettes rétro) | Forme légère posée sur le front ou le nez, toujours lisible de loin. |

---

## 4. Organisation du Dossier Séparé & Préparation des Images

> [!NOTE]
> Après ta validation de ce plan, tout sera rangé dans un **dossier 100 % séparé** : `docs/preparation_15_zombies/`. Aucun fichier existant du jeu ne sera touché.

### Arborescence prévue après validation
```text
docs/preparation_15_zombies/
├── PLAN_15_NOUVEAUX_ZOMBIES.md            # Copie propre de ce plan validé
├── PROMPTS_IMAGES_15_ZOMBIES.md           # Prompts prêts à l'emploi pour les 15 zombies
├── CATALOGUE_ACCESSOIRES_ZOMBIES.md       # Fiche détaillée des accessoires partagés
└── images/                                # Créé plus tard quand tu lanceras les images
    ├── planche_comparative_01_a_05.png    # Vérification échelle & couleurs (1 à 5)
    ├── planche_comparative_06_a_10.png    # Vérification échelle & couleurs (6 à 10)
    ├── planche_comparative_11_a_15.png    # Vérification échelle & couleurs (11 à 15)
    └── 01_ZombieInfirmier/ ... 15_ZombieTitanChantier/
        ├── 01_principal_3q_avant.png      # Image maître (référence de toutes les autres)
        ├── 02_vue_face.png
        ├── 03_vue_dos.png
        ├── 04_vue_profil_gauche.png
        ├── 05_vue_profil_droit.png
        ├── 06_vue_3q_arriere.png
        ├── 07_vue_dessus.png
        ├── 08_pose_attente.png
        ├── 09_pose_marche.png
        ├── 10_pose_attaque_speciale.png
        ├── 11_pose_touche.png
        ├── 12_pose_mort.png
        ├── 13_vue_explosee_accessoires.png
        ├── 14_variation_A_base.png        # Version de base officielle
        ├── 15_variation_B_secondaire.png  # Variante secondaire (couleurs + petit détail)
        ├── 16_variation_C_prestige.png    # Version spéciale / prestige
        ├── 17_planche_variations_ABC.png  # Les 3 versions côte à côte à la même échelle
        └── fiche_variations.md            # Notes de cohérence pour la future 3D
```

### Règles strictes pour les futures images (lien fidèle Image → 3D)
1. **Un même studio neutre partout :** fond bleu-ardoise sombre propre (`#141D2B` → `#24394E`), sol plat avec ombre douce, éclairage cartoon net, **zéro texte et zéro logo**.
2. **Même personnage dans toutes les vues :** on génère d'abord `01_principal_3q_avant.png` et on l'utilise comme référence visuelle pour toutes les autres vues (face, dos, profils, 3/4 arrière, dessus, poses, vue explosée et variations A/B/C) afin de garder **exactement la même tête, les mêmes proportions, les mêmes couleurs, les mêmes accessoires et la même échelle**.
3. **Vue explosée des accessoires :** le zombie reste proprement debout au centre et ses accessoires (casque, sac dorsal, arme, bouclier, ceinture, chaussures) s'écartent autour de lui sur fond uni pour montrer clairement comment ils s'attachent en 3D.
4. **Règle des 3 variations (A, B, C) :** même corps et même rig 17 os sur les 3 versions ; **A** est la version de base la plus lisible en combat ; **B** change les couleurs et un petit détail d'accessoire ; **C** est la version spéciale / prestige (couleurs riches, finitions brillantes/néon, petit ornement supplémentaire léger).

---

## 5. Tableau Récapitulatif des 15 Nouveaux Zombies

| # | Nom du zombie | Rôle principal | Menace / Rareté | Élément / Résistance / Faiblesse | Vague d'arrivée | Contre-stratégie claire (plantes) |
| :-: | :--- | :--- | :---: | :--- | :---: | :--- |
| **1** | **Zombie Infirmier Patch** | Soigneur | Moyenne (Rare) | Neutre • Faible à l'**Acide** (anti-soin) | Vague 6+ | `Rafflésia Toxique` (coupe son soin) ou `Bambou Sniper` (l'élimine en premier) |
| **2** | **Zombie Catapulte Pizza** | Lanceur (vise l'arrière) | Élevée (Épique) | **Feu** • Résiste au Feu, faible au **Gel** | Vague 7+ | `Citrouille Bunker` (protège l'arrière), `Aloe Docteur` (soigne), `Bambou Sniper` |
| **3** | **Zombie Perche Parkour** | Sauteur | Moyenne (Rare) | Neutre • Peu de PV une fois au sol | Vague 6+ | `Banane Glissade` (casse son saut), `Menthe Chill` (ralentit son élan), `Citrouille Bunker` |
| **4** | **Zombie Bélier Frigo** | Briseur de bouclier / Chargeur | Élevée (Épique) | Métal • Résiste au choc, faible **Acide** & **Aimant** | Vague 8+ | `Oignon Pleureur` (stoppe la charge), `Banane Glissade`, `Orchidée Aimant`, `Maïs Popcorn` |
| **5** | **Zombie Casserole Chef** | Blindé métallique | Moyenne-Élevée (Rare) | Métal • Résiste aux tirs Neutres, très faible **Aimant** & **Acide** | Vague 6+ | `Orchidée Aimant` (arrache la marmite), `Champi Acide`, `Dionée Croqueuse` |
| **6** | **Zombie Baril Toxique** | Anti-soin | Élevée (Épique) | **Acide** • Résiste à l'Acide, faible au **Feu** | Vague 9+ | `Bomba Brainrot` / `Piment Turbo` (Feu), `Bambou Sniper` (le tuer loin), `Oignon Pleureur` |
| **7** | **Zombie Frigo-Gel DJ** | Contrôle (gèle les plantes) | Élevée (Épique) | **Gel** • Résiste au Gel, très faible au **Feu** | Vague 9+ | `Bomba Brainrot`, `Piment Turbo`, `Maïs Popcorn` (Feu + cadence), `Citrouille Bunker` |
| **8** | **Zombie Roller Slalom** | Rapide (change de ligne) | Moyenne (Rare) | Neutre • Très fragile | Vague 7+ | `Ananas Bass` (couvre 3 lignes), `Lotus Cristal` (zone de gel), `Banane Glissade` |
| **9** | **Zombie Ruche Drones** | Invocateur d'essaim (3 lignes) | Élevée (Épique) | **Brainrot** • Faible aux ondes et zones | Vague 10+ | `Ananas Bass` (détruit l'essaim 3 lignes), `Maïs Popcorn`, `Bomba Brainrot` |
| **10** | **Zombie Aspirateur Cash** | Rapide (pilleur d'orbes) | Moyenne (Rare) | Neutre • Fragile, lâche un gros butin | Vague 7+ | `Trèfle Stonks` / `Orchidée Aimant` (ramassent avant lui), `Cactus TungTung`, `Menthe Chill` |
| **11** | **Zombie Disco Miroir** | Tank Réflecteur | Élevée (Épique) | Miroir • Renvoie tirs droits, faible **Cloche / Mêlée / Onde / Aimant** | Vague 10+ | `Bomba Brainrot` (cloche), `Dionée Croqueuse` (mêlée), `Ananas Bass`, `Orchidée Aimant` |
| **12** | **Zombie Tambour Hype** | Soutien Booster | Moyenne-Élevée (Rare) | Neutre • Faible seul, très dangereux en groupe | Vague 8+ | `Bambou Sniper` (cible prioritaire), `Lotus Cristal` / `Menthe Chill` (cassent la vitesse) |
| **13** | **Zombie Fumée Ninja** | Contrôle (écran de fumée) | Élevée (Épique) | **Brainrot** • Gêne tirs droits lointains, faible **Zone & Mêlée** | Vague 11+ | `Oignon Pleureur`, `Ananas Bass`, `Rafflésia Toxique`, `Bomba Brainrot`, `Dionée Croqueuse` |
| **14** | **Zombie Poupée Gigogne** | Tank Divisionnaire (1 → 2) | Très Élevée (Légendaire) | Neutre • 2 petits rapides sortent à sa mort | Vague 11+ | `Bomba Brainrot`, `Maïs Popcorn`, `Rafflésia Toxique`, `Lotus Cristal` (zone prête) |
| **15** | **Zombie Titan Chantier** | Mini-Boss Intermédiaire | Très Élevée (Mini-Boss) | Lourd • Résiste aux petits tirs, faible **Acide + Gel + Critiques** | Vagues 8, 12, 16+ | `Noix GigaChad` / `Citrouille Bunker` + `Aloe Docteur` devant ; `Lotus Cristal` + `Champi Acide` / `Dragonfruit Omega` derrière |

---

## 6. Les 15 Fiches Complètes (10 Points + 6 Parties Détaillées + Préparation Images)

---

### Zombie 1 — Zombie Infirmier Patch (`ZombieInfirmier`)

1. **Nom :** Zombie Infirmier Patch (`ZombieInfirmier`)
2. **Idée principale :** Un zombie docteur maladroit qui répare les zombies devant lui avec un pistolet à gel vert fluo.
3. **Rôle dans le jeu :** Soigneur de ligne.
4. **Niveau de menace / rareté :** Moyenne (Rare).
5. **Élément, résistance ou faiblesse :** Neutre. Aucune résistance particulière ; très vulnérable aux effets anti-soin (**Acide** de `Rafflésia Toxique`) et aux gros dégâts directs.
6. **Silhouette générale :** Taille moyenne, légèrement penché en avant, sac médical rebondi dans le dos, air drôle et pressé.
7. **Couleurs principales :** Blanc cassé hôpital (`#EEF4F6`), vert soin fluo (`#4BFF9A`), bleu turquoise médical (`#34C8D8`), croix rouge cassée (`#FF4858`), peau olive claire (`#7DA84C`).
8. **Ce qui le rend différent :** C'est le seul zombie qui rend des points de vie aux autres. Si le joueur l'ignore derrière un Zombie Cône ou un Zombie Bouclier, la ligne devient très dure à percer.
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Reste un peu en retrait derrière les zombies lents et les remet sur pied toutes les quelques secondes.
   - *Point faible :* Peu de PV lui-même et attaque de mêlée très faible quand il est seul.
   - *Plantes qui le contrent :* **`Rafflésia Toxique`** (bloque totalement son soin), **`Bambou Sniper`** (le traverse derrière les tanks et l'abat vite), **`Bomba Brainrot`** (le touche en zone derrière un mur).
10. **Quand le joueur le rencontre :** À partir de la **Vague 6**, toujours accompagné d'au moins un zombie résistant devant lui.

#### Découpage en 6 parties — Zombie Infirmier Patch
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon médical turquoise large un peu froissé avec gros pansement collé sur un genou, et chaussures médicales blanches épaisses à semelles vert fluo.
  - *Taille :* Environ 34 % de la hauteur totale.
  - *Couleurs :* Turquoise médical, pansement beige, chaussures blanches et semelles vert soin.
  - *Attache :* Os `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (semelles à plat à `Y = 0`).
  - *Gameplay :* Lui donne une vitesse de marche moyenne qui lui permet de rester juste derrière les zombies blindés.
  - *Animation d'attente :* Sautille légèrement d'un pied sur l'autre, prêt à courir soigner un copain.
  - *Animation de marche :* Pas rapides mais courts, un peu trottinants, pieds qui se lèvent nettement.
  - *Animation d'attaque / capacité :* Écarte les pieds pour se caler solidement au sol pendant qu'il projette son jet de soin.
  - *Effet visuel :* Petit rond lumineux vert clair au sol sous ses semelles au moment du soin.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Blouse blanche courte tachée d'un peu de gel vert, ceinture à poches médicales à la taille et stéthoscope jouet pendant sur le ventre.
  - *Taille :* Environ 30 % de la hauteur totale.
  - *Couleurs :* Blanc cassé, bande turquoise, ceinture gris clair, poches rouge et vert.
  - *Attache :* Os `Pelvis`, `Spine`, `Chest` (avec point d'accroche dorsal pour le sac).
  - *Gameplay :* Rend son rôle de soigneur lisible en un clin d'œil même dans une grosse foule.
  - *Animation d'attente :* Respire vite avec un petit mouvement avant-arrière du buste.
  - *Animation de marche :* Penche légèrement le buste vers l'avant en se balançant de gauche à droite.
  - *Animation d'attaque / capacité :* Se redresse puis pousse la poitrine en avant pour libérer la vague de soin.
  - *Effet visuel :* Flash vert doux qui parcourt les bretelles de son harnais.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches de blouse retroussées, gros gants en latex turquoise ; la main droite tient un gros pistolet-seringue cartoon en plastique, la main gauche tient un gros pansement souriant.
  - *Taille :* Environ 45 % de la largeur totale.
  - *Couleurs :* Blanc manches, turquoise gants, seringue blanche et vert fluo, pansement beige.
  - *Attache :* Os `UpperArm.L/R`, `LowerArm.L/R` (pistolet soudé à `LowerArm.R`).
  - *Gameplay :* Point de départ visuel du rayon/jet de soin envoyé sur le zombie devant lui.
  - *Animation d'attente :* Fait rebondir son pistolet-seringue dans sa main comme un jouet.
  - *Animation de marche :* Bras gauche qui balance normalement, bras droit tenu en avant prêt à soigner.
  - *Animation d'attaque / capacité :* Lève le bras droit en visant le zombie devant lui avec un petit recul sec.
  - *Effet visuel :* Jet de gouttes vert clair et petits signes `+` qui filent de la seringue vers son allié.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Tête vinyle olive expressive avec un énorme œil rond plein d'enthousiasme, un œil un peu plissé, un masque chirurgical bleu descendu sous le menton et deux dents qui dépassent.
  - *Taille :* Environ 24 % de la hauteur totale.
  - *Couleurs :* Peau olive claire, yeux blancs nets, masque bleu turquoise, langue rose.
  - *Attache :* Os `Neck`, `Head`.
  - *Gameplay :* Donne un air drôle et bienveillant-absurde qui se distingue des zombies méchants.
  - *Animation d'attente :* Regarde à gauche et à droite pour chercher qui a un bobo.
  - *Animation de marche :* Hochement vif de la tête vers l'avant à chaque pas.
  - *Animation d'attaque / capacité :* Plisse les yeux avec un grand sourire fier pendant le soin.
  - *Effet visuel :* Petites étincelles vertes près des joues quand le soin réussit.
- **5. Accessoire principal (`Mesh_Hat` + Sac dorsal sur `Chest`) :**
  - *Aspect :* Un gros sac médical arrondi dans le dos avec un bocal de gel vert fluo (réutilise le harnais dorsal partagé) + une petite calotte d'infirmier blanche avec croix rouge de travers sur la tête.
  - *Taille :* Sac = 26 % du volume du dos ; calotte = 12 % de la hauteur totale.
  - *Couleurs :* Sac blanc et turquoise, gel vert fluo brillant, calotte blanche à croix rouge.
  - *Attache :* Sac attaché sur `Chest` (dos) ; calotte sur `Hat`.
  - *Gameplay :* Signale que son pouvoir de soin est chargé (le bocal pulse juste avant de soigner).
  - *Animation d'attente :* La calotte penche doucement avec la tête, le sac suit le dos.
  - *Animation de marche :* Le sac tressaute avec le rythme des pas.
  - *Animation d'attaque / capacité :* La calotte fait un petit bond joyeux vers le haut quand le jet part.
  - *Effet visuel :* Bulles lumineuses vert fluo qui montent brièvement au-dessus du sac dorsal.
- **6. Trait spécial visible (Signe de soin) :**
  - *Aspect :* Le tuyau vert épais qui relie le sac dorsal au pistolet-seringue et le gros badge `+` brillant sur le sac.
  - *Taille :* Gros tuyau lisse et épais (lisible même sur petit écran, jamais filiforme).
  - *Couleurs :* Vert soin fluo lumineux et blanc propre.
  - *Attache :* Relie `Chest` vers `LowerArm.R` (gardé court et souple près du corps).
  - *Gameplay :* Indique clairement au joueur : « élimine-le vite, c'est lui qui soigne les autres ! ».
  - *Animation d'attente :* Légère pulsation lumineuse calme.
  - *Animation de marche :* Suit le bras sans le gêner.
  - *Animation d'attaque / capacité :* S'illumine d'un coup en vert vif pendant 0,5 s.
  - *Effet visuel :* Petit halo vert et signes `+` qui flottent autour du zombie soigné.

#### Préparation des images & 3 Variations — Zombie Infirmier Patch
- **Vues à générer :** `01_principal_3q_avant`, face, dos (montrant bien le sac médical), profils gauche/droit, 3/4 arrière, dessus, poses (attente, marche trottinante, jet de soin, touché, mort) et vue explosée (calotte, sac dorsal, ceinture à poches, pistolet-seringue, chaussures).
- **Variation A (Base) — Infirmier Patch Classique :** blouse blanche, pantalon turquoise, gel vert soin fluo, croix rouge.
- **Variation B (Secondaire) — Infirmier Urgence Corail :** blouse bleu nuit clair, bandes jaune sécurité, sac et gel bleu menthe, petit bandeau de tête à miroir médical sur `Hat`.
- **Variation C (Prestige) — Docteur Bio-Or :** blouse gris-perle bordée d'or, sac à finition chrome et gel vert émeraude brillant, petite visière de soin dorée sur la calotte.

---

### Zombie 2 — Zombie Catapulte Pizza (`ZombieCatapulte`)

1. **Nom :** Zombie Catapulte Pizza (`ZombieCatapulte`)
2. **Idée principale :** Un zombie livreur qui s'arrête loin sur la ligne et balance des boîtes de pizza brûlantes sur tes plantes arrière.
3. **Rôle dans le jeu :** Lanceur / Artilleur longue portée.
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Élément **Feu** (résiste partiellement aux brûlures de Feu, **faible au Gel** qui le ralentit fortement).
6. **Silhouette générale :** Grand, un peu maigre, légèrement penché en arrière, avec une grosse caisse à pizzas montée en catapulte sur son dos.
7. **Couleurs principales :** Rouge pizzeria (`#E83636`), jaune fromage chaud (`#FFD33D`), carton kraft beige (`#D9A76A`), blanc tablier, peau olive (`#749E3B`).
8. **Ce qui le rend différent :** Contrairement aux zombies classiques qui mordent la première plante devant eux, il s'arrête en milieu ou fond de ligne et vise directement tes plantes de ferme ou de soutien placées derrière tes murs !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Met la pression sur tes `Tournesol Skibidi` et `Aloe Docteur` cachés à l'arrière.
   - *Point faible :* S'arrête pour charger son lancer (temps mort lisible) et possède des PV moyens.
   - *Plantes qui le contrent :* **`Bambou Sniper`** (le détruit avant qu'il lance 2 fois), **`Citrouille Bunker`** (protège la plante juste derrière elle), **`Aloe Docteur`** (soigne les plantes bombardées), **`Menthe Chill`** (ralentit sa cadence de lancer).
10. **Quand le joueur le rencontre :** À partir de la **Vague 7**, puis régulièrement sur les vagues mixtes.

#### Découpage en 6 parties — Zombie Catapulte Pizza
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Jean bleu délavé un peu court avec baskets rouges et blanches de livreur rapide.
  - *Taille :* Environ 35 % de la hauteur totale, jambes longues et souples.
  - *Couleurs :* Bleu jean, rouge pizzeria, semelles blanches.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Marche d'abord vite pour arriver à sa zone de tir, puis se plante solidement au sol.
  - *Animation d'attente :* Pieds bien écartés en position de tir, genoux légèrement pliés.
  - *Animation de marche :* Grandes enjambées dégingandées avec le poids du sac dans le dos.
  - *Animation d'attaque / capacité :* Fléchit les genoux puis se détend vers le haut au moment de propulser la boîte.
  - *Effet visuel :* Petite poussière au sol quand il se cale pour tirer.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Polo rayé rouge et blanc de livreur sous un petit tablier de cuisine taché de sauce tomate, harnais solide sur la poitrine.
  - *Taille :* Environ 28 % de la hauteur totale, assez fin.
  - *Couleurs :* Rouge, blanc, sangles noires du harnais dorsal partagé.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Silhouette élancée facile à distinguer des zombies lourds.
  - *Animation d'attente :* Penche légèrement le dos en arrière pour équilibrer la boîte-catapulte.
  - *Animation de marche :* Le buste oscille d'avant en arrière à cause du poids sur les épaules.
  - *Animation d'attaque / capacité :* Se cambre fort en arrière pour armer la catapulte, puis claque vers l'avant.
  - *Effet visuel :* Petite bouffée de chaleur orange autour du col au moment du lancer.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Bras longs avec gros gants de four rouges matelassés ; la main droite tient une poignée de déclenchement, la main gauche tient une part de pizza chaude.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Peau olive, gants de four rouge vif et jaune, pizza jaune/rouge.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Montre clairement le moment où il charge et tire.
  - *Animation d'attente :* Agite sa part de pizza d'un air gourmand.
  - *Animation de marche :* Balance les bras largement pour garder l'équilibre.
  - *Animation d'attaque / capacité :* Tire la poignée d'un coup sec avec le bras droit pour lâcher la catapulte.
  - *Effet visuel :* Petites étincelles chaudes sur le gant de four au déclenchement.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage fin et comique, un œil plissé pour viser loin, petite moustache cartoon en sauce tomate et grand sourire ravi.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau olive, moustache rouge-tomate, yeux blancs nets.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Son regard levé vers l'arrière de ton jardin annonce la trajectoire en cloche.
  - *Animation d'attente :* Lève le menton pour jauger la distance de ta plante arrière.
  - *Animation de marche :* Tête qui dodeline avec un air pressé de livreur en retard.
  - *Animation d'attaque / capacité :* Suit des yeux la boîte de pizza qui part en l'air.
  - *Effet visuel :* Petit éclat orange dans son œil qui vise.
- **5. Accessoire principal (Boîte-catapulte dorsale sur `Chest` + Casquette visière sur `Hat`) :**
  - *Aspect :* Gros sac-caisse rouge isotherme dans le dos surmonté d'un bras-cuillère en métal qui porte une boîte de pizza chaude + casquette de livreur rouge à visière relevée sur la tête.
  - *Taille :* Caisse = 32 % du volume total (bien visible de loin) ; casquette = 15 % de la hauteur.
  - *Couleurs :* Rouge pizzeria, métal gris, carton beige, jaune fromage, bande blanche.
  - *Attache :* Caisse-catapulte sur `Chest` (harnais partagé) ; casquette sur `Hat`.
  - *Gameplay :* L'arme principale qui projette les pizzas en cloche par-dessus tes tanks.
  - *Animation d'attente :* La boîte sur le dessus tremble légèrement de chaleur.
  - *Animation de marche :* La caisse se balance doucement dans le dos.
  - *Animation d'attaque / capacité :* Le buste bascule en avant pour envoyer la boîte de pizza en grande cloche.
  - *Effet visuel :* Traînée de fumée chaude et d'étincelles orange derrière la boîte qui vole.
- **6. Trait spécial visible (Chaleur de pizza) :**
  - *Aspect :* Petit voyant orange chaud sur la caisse isotherme et bord de fromage doré brillant qui déborde de la boîte.
  - *Taille :* Formes épaisses et propres bien lisibles en vue haute.
  - *Couleurs :* Jaune fromage fondu et orange braise.
  - *Attache :* Intégré à la caisse sur `Chest`.
  - *Gameplay :* Montre son élément Feu et annonce qu'un lancer arrive dans 1 seconde.
  - *Animation d'attente :* Brille doucement.
  - *Animation de marche :* Reste allumé en orange doux.
  - *Animation d'attaque / capacité :* Flash vif juste avant le départ du projectile.
  - *Effet visuel :* Cercle d'impact enflammé léger sur la case ciblée à l'atterrissage.

#### Préparation des images & 3 Variations — Zombie Catapulte Pizza
- **Vues à générer :** 3/4 avant, face, dos (montrant le mécanisme simple de catapulte), profils gauche/droit, 3/4 arrière, dessus, poses (attente, marche chargée, armement/lancer en cloche, touché, mort) et vue explosée (casquette, caisse-catapulte, boîte pizza, gants de four, baskets).
- **Variation A (Base) — Livreur Pizza Classique :** rouge pizzeria, carton kraft beige, fromage jaune.
- **Variation B (Secondaire) — Livreur Taco Épicé :** tenue verte et jaune vif, caisse orange piment, petit bandeau flamme sur la casquette.
- **Variation C (Prestige) — Chef Four-Doré :** tenue noir carbone et or, caisse métallisée rouge rubis et or, petite couronne de flamme brillante sur la casquette.

---

### Zombie 3 — Zombie Perche Parkour (`ZombieParkour`)

1. **Nom :** Zombie Perche Parkour (`ZombieParkour`)
2. **Idée principale :** Un zombie acrobate muni d'une perche fluo qui saute par-dessus ta première plante pour attaquer directement derrière.
3. **Rôle dans le jeu :** Sauteur (contourne les murs de première ligne).
4. **Niveau de menace / rareté :** Moyenne (Rare).
5. **Élément, résistance ou faiblesse :** Neutre. Rapide avant son saut, mais fragile et lent dès qu'il a utilisé sa perche.
6. **Silhouette générale :** Fin, grand, athlétique, très dynamique, penché en avant avec une longue perche en diagonale.
7. **Couleurs principales :** Jaune sport fluo (`#FFE42E`), noir carbone (`#222834`), bleu électrique (`#2EA8FF`), peau vert menthe (`#5BA67C`).
8. **Ce qui le rend différent :** Le Zombie Sprinter court vite mais reste bloqué par `Noix GigaChad`. Lui saute **par-dessus** `Noix GigaChad` pour manger tes tireurs placés juste derrière !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Punit les défenses qui n'ont qu'un seul mur sans piège ni protection arrière.
   - *Point faible :* Ne saute qu'une seule fois ; si un piège ou un fort ralentissement brise son élan, il perd son avantage et tombe vite.
   - *Plantes qui le contrent :* **`Banane Glissade`** (le fait déraper et annule sa course), **`Menthe Chill`** (ralentit son élan), **`Citrouille Bunker`** (donne un bouclier à la plante derrière elle), **`Oignon Pleureur`** (le repousse après l'atterrissage).
10. **Quand le joueur le rencontre :** À partir de la **Vague 6**, pour apprendre au joueur à ne pas tout miser sur un seul mur devant.

#### Découpage en 6 parties — Zombie Perche Parkour
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Short de sport noir à bandes jaune fluo, genouillères bleu électrique et baskets sport chunky à semelles jaune vif.
  - *Taille :* Environ 38 % de la hauteur totale, jambes longues et nerveuses.
  - *Couleurs :* Noir, jaune fluo, bleu électrique, peau menthe.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Donne sa grande vitesse de course avant le saut.
  - *Animation d'attente :* Genoux souples qui rebondissent en cadence comme un athlète qui s'échauffe.
  - *Animation de marche :* Grande foulée rapide et légère (style sprint bondissant).
  - *Animation d'attaque / capacité :* Impulsion groupée jambes repliées en l'air pendant le saut par-dessus la plante, puis réception souple.
  - *Effet visuel :* Petites lignes de vitesse jaunes et nuage de poussière au décollage et à l'atterrissage.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Débardeur de sport jaune fluo à bandes noires diagonales avec numéro géométrique peint (sans texte ni chiffre lisible) et sangle thoracique légère.
  - *Taille :* Environ 27 % de la hauteur totale, fin et profilé.
  - *Couleurs :* Jaune fluo, noir carbone, touches bleu électrique.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Silhouette fine facile à repérer au milieu des zombies plus larges.
  - *Animation d'attente :* Légère torsion du buste d'un côté puis de l'autre.
  - *Animation de marche :* Buste très incliné vers l'avant pour fendre l'air.
  - *Animation d'attaque / capacité :* Bascule en avant en arc propre pendant le saut à la perche.
  - *Effet visuel :* Fin sillage bleu-jaune derrière le dos pendant le bond.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Bras athlétiques avec poignets éponge bleu électrique et mitaines noires tenant fermement la perche à deux mains.
  - *Taille :* Environ 46 % de la largeur totale.
  - *Couleurs :* Peau menthe, bleu électrique, noir mitaines.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Tiennent la perche tant qu'il n'a pas sauté, puis griffent vite au corps à corps.
  - *Animation d'attente :* Fait pivoter légèrement la perche devant lui.
  - *Animation de marche :* Tient la perche basse pointée vers l'avant, coudes serrés.
  - *Animation d'attaque / capacité :* Plante la perche vers le bas, pousse fort pour passer au-dessus, puis la lâche après réception.
  - *Effet visuel :* Petite étincelle bleu électrique au point d'appui de la perche au sol.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage fin plein d'énergie, grands yeux excités tournés vers l'avant, sourire confiant avec une dent en moins et sourcils relevés.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau vert menthe, yeux blancs nets, bouche sombre.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Expression hyper dynamique facile à reconnaître.
  - *Animation d'attente :* Hoche la tête vite comme sur de la musique rythmée.
  - *Animation de marche :* Regard fixe vers l'avant, menton tendu.
  - *Animation d'attaque / capacité :* Tête rentrée pendant le saut puis relevée fièrement à l'atterrissage.
  - *Effet visuel :* Aucune surcharge autour du visage pour garder sa lecture nette.
- **5. Accessoire principal (Perche de saut sur `LowerArm.R` + Bandeau sport sur `Hat`) :**
  - *Aspect :* Perche souple rayée jaune fluo et noir carbone avec gros embout caoutchouc bleu (longueur raisonnable pour ne pas traverser toute la grille) + gros bandeau sport noir/bleu qui retient une mèche hérissée.
  - *Taille :* Perche = 1,1× la hauteur du zombie ; bandeau/coiffure = 13 % de la hauteur.
  - *Couleurs :* Jaune fluo, noir carbone, embout bleu électrique.
  - *Attache :* Perche séparable attachée sur `LowerArm.R` (disparaît après le saut) ; bandeau/cheveux sur `Hat`.
  - *Gameplay :* Permet de voir immédiatement si le zombie a **encore** son saut disponible ou non !
  - *Animation d'attente :* La perche oscille légèrement en diagonale.
  - *Animation de marche :* Maintenue bien droite devant lui pendant le sprint.
  - *Animation d'attaque / capacité :* Plante vers le sol pour propulser le saut, puis s'éjecte avec un petit effet cartoon.
  - *Effet visuel :* Anneau lumineux bleu électrique quand l'embout touche le sol.
- **6. Trait spécial visible (Embouts et bandes d'élan) :**
  - *Aspect :* Bandes fluo sur les genouillères et embout lumineux bleu au bout de la perche.
  - *Taille :* Bandes épaisses bien visibles de loin.
  - *Couleurs :* Bleu électrique et jaune fluo.
  - *Attache :* Sur `Mesh_Legs` et sur la perche.
  - *Gameplay :* Annonce au joueur que le zombie va sauter dès qu'il approche la première plante.
  - *Animation d'attente :* Brille calmement.
  - *Animation de marche :* S'intensifie quand il prend sa vitesse de course.
  - *Animation d'attaque / capacité :* Arc lumineux courbé qui dessine la trajectoire du saut.
  - *Effet visuel :* Traînée courbe courte et propre (style flipbook choc).

#### Préparation des images & 3 Variations — Zombie Perche Parkour
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit (montrant bien la longueur propre de la perche), 3/4 arrière, dessus, poses (attente échauffement, course rapide, saut à la perche, touché, mort) et vue explosée (bandeau, perche, genouillères, mitaines, baskets).
- **Variation A (Base) — Parkour Fluo :** jaune fluo, noir carbone, bleu électrique.
- **Variation B (Secondaire) — Parkour Urbain Corail :** sweat sans manches gris clair, bandes orange corail, perche blanche/corail, lunettes sport sur le front.
- **Variation C (Prestige) — Parkour Nuit Néon :** tenue bleu nuit mat, bandes cyan et magenta néon, perche chrome à embouts brillants.

---

### Zombie 4 — Zombie Bélier Frigo (`ZombieBelier`)

1. **Nom :** Zombie Bélier Frigo (`ZombieBelier`)
2. **Idée principale :** Un gros zombie costaud qui charge tête baissée avec une porte de frigo blindée pour démolir tes murs et boucliers.
3. **Rôle dans le jeu :** Briseur de bouclier / Chargeur lourd.
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Armure métallique frontale. Résiste très bien aux chocs directs pendant sa charge, mais **faible à l'Acide** et à **`Orchidée Aimant`** (qui affaiblit/casse sa porte métallique).
6. **Silhouette générale :** Très large, trapu, massif, épaules rentrées et posture basse prête à foncer.
7. **Couleurs principales :** Blanc crème émail frigo (`#F0F4F8`), gris acier (`#5A6678`), jaune et noir danger (`#FFD02B` / `#1E232C`), petits aimants rouge/cyan/vert, peau olive sombre (`#5E8734`).
8. **Ce qui le rend différent :** Le Zombie Bouclier avance lentement pour bloquer les tirs. Lui **accélère en ligne droite** et inflige un énorme premier coup capable de fissurer un mur (`Noix GigaChad` ou bouclier de `Citrouille Bunker`) s'il n'est pas stoppé avant l'impact !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Percée brutale contre les lignes trop statiques qui comptent seulement sur un Tank.
   - *Point faible :* Perd toute sa charge s'il est repoussé, étourdi ou glissé ; devient lent et vulnérable sans sa porte.
   - *Plantes qui le contrent :* **`Oignon Pleureur`** (le repousse et coupe net sa charge), **`Banane Glissade`** (le fait glisser et annule l'impact), **`Maïs Popcorn`** (l'étourdit), **`Orchidée Aimant`** (brise sa porte métallique), **`Menthe Chill`** (empêche sa montée en vitesse).
10. **Quand le joueur le rencontre :** À partir de la **Vague 8**, quand les joueurs commencent à poser de gros murs.

#### Découpage en 6 parties — Zombie Bélier Frigo
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon de déménageur gris-bleu renforcé aux genoux et grosses bottes lourdes de chantier (partagées) à bouts acier.
  - *Taille :* Environ 32 % de la hauteur totale, jambes épaisses et larges.
  - *Couleurs :* Gris-bleu foncé, genouillères noires, bottes noires et acier.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Montre visuellement la puissance de sa course lourde.
  - *Animation d'attente :* Piétine lourdement le sol comme un taureau avant de charger.
  - *Animation de marche :* Pas lourds qui s'accélèrent progressivement en foulées puissantes.
  - *Animation d'attaque / capacité :* Grosse poussée avant des deux jambes au moment du coup de bélier.
  - *Effet visuel :* Gros nuages de poussière sous les bottes pendant la charge.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Gros blouson matelassé de déménageur gris acier à bandes jaune/noir sur les épaules et grosse ceinture de force lombaire.
  - *Taille :* Environ 34 % de la hauteur totale, très large d'épaules.
  - *Couleurs :* Gris acier, bandes jaune danger et noir, ceinture marron-noir.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Indique une grosse réserve de PV même après la perte de sa porte.
  - *Animation d'attente :* Respire fort en gonflant les épaules.
  - *Animation de marche :* Penché très bas vers l'avant en position de charge.
  - *Animation d'attaque / capacité :* Coup d'épaule violent vers l'avant puis léger recul après le choc.
  - *Effet visuel :* Onde de choc courte devant le torse lors de l'impact.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Gros bras musclés avec épaulettes de protection noires et gants renforcés tenant la porte de frigo solidement contre lui.
  - *Taille :* Environ 54 % de la largeur totale.
  - *Couleurs :* Peau olive sombre, gants noirs et jaune danger.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Maintiennent solidement la porte devant lui puis frappent fort au corps à corps si la porte casse.
  - *Animation d'attente :* Secoue la porte de frigo d'impatience.
  - *Animation de marche :* Bras verrouillés contre le torse en position bélier.
  - *Animation d'attaque / capacité :* Projette les deux bras en avant pour enfoncer le mur.
  - *Effet visuel :* Étincelles métalliques sur les poignées à l'impact.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Grosse mâchoire carrée très décidée, sourcils ultra froncés, yeux qui regardent par-dessus le bord supérieur de la porte et dents serrées.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau olive sombre, yeux blancs et jaunes, dents ivoire.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Son regard baissé vers l'avant fait comprendre qu'il va foncer droit devant.
  - *Animation d'attente :* Souffle fort en secouant la tête de côté.
  - *Animation de marche :* Tête rentrée entre les épaules pendant la charge.
  - *Animation d'attaque / capacité :* Rejette la tête en arrière sous le choc puis grogne.
  - *Effet visuel :* Petites bouffées de vapeur cartoon près du nez avant de démarrer sa charge.
- **5. Accessoire principal (Porte de frigo blindée séparable `Equip_FridgeDoor` + Casque football sur `Hat`) :**
  - *Aspect :* Une grosse porte de frigo rétro blanche émaillée, poignée chrome sur le côté, renforts jaune/noir en bas et 4 gros aimants colorés rigolos collés dessus + un casque de football américain gris/jaune sur la tête.
  - *Taille :* Porte = 55 % de la hauteur du zombie (laisse voir les yeux et le casque au-dessus) ; casque = 14 % de la hauteur.
  - *Couleurs :* Blanc émail, chrome, jaune/noir danger, aimants rouge, bleu, vert.
  - *Attache :* Porte séparable attachée sur `Chest` (contrat identique à `FrontShield`, cassable/arrachable) ; casque sur `Hat`.
  - *Gameplay :* Absorbe les chocs et multiplie les dégâts du premier impact contre les murs/boucliers ; une fois cassée, il ne peut plus charger.
  - *Animation d'attente :* Suit le balancement lourd du buste.
  - *Animation de marche :* Inclinée vers l'avant comme un chasse-neige.
  - *Animation d'attaque / capacité :* Frappe d'un coup sec vers l'avant (et vole en éclats si détruite).
  - *Effet visuel :* Grosse onde jaune-blanc et étincelles métal à l'impact sur un Tank.
- **6. Trait spécial visible (Bandes de charge & aimants) :**
  - *Aspect :* Grosses rayures jaune/noir sur le bas de la porte et aimants colorés brillants qui attirent immédiatement l'œil.
  - *Taille :* Épais et très contrastés.
  - *Couleurs :* Jaune vif, noir, rouge, cyan.
  - *Attache :* Peints et en léger relief sur la porte de frigo.
  - *Gameplay :* Les aimants rappellent au joueur que **`Orchidée Aimant`** adore cette porte métallique !
  - *Animation d'attente :* Aucune animation séparée.
  - *Animation de marche :* Clignotement discret quand sa vitesse de charge atteint son maximum.
  - *Animation d'attaque / capacité :* Flash jaune intense à l'impact.
  - *Effet visuel :* Traits de vitesse horizontaux derrière lui pendant le sprint de charge.

#### Préparation des images & 3 Variations — Zombie Bélier Frigo
- **Vues à générer :** 3/4 avant, face (porte + yeux bien visibles au-dessus), dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente taureau, charge bélier, choc contre mur, touché, mort) et vue explosée (casque football, porte de frigo, épaulettes, ceinture de force, bottes lourdes).
- **Variation A (Base) — Bélier Frigo Rétro :** porte blanc crème, casque gris/jaune, blouson gris acier.
- **Variation B (Secondaire) — Bélier Congélateur Menthe :** porte vert pastel rétro avec autocollants pop bleus, casque turquoise, blouson bleu ardoise.
- **Variation C (Prestige) — Bélier Coffre-Fort Or :** porte gris anthracite renforcée de boulons dorés avec roue de coffre au centre, casque noir et or.

---

### Zombie 5 — Zombie Casserole Chef (`ZombieChefMetal`)

1. **Nom :** Zombie Casserole Chef (`ZombieChefMetal`)
2. **Idée principale :** Un zombie cuistot couvert de casseroles et d'une grosse marmite en acier qui résiste très bien aux tirs simples tant qu'on ne retire pas son métal.
3. **Rôle dans le jeu :** Blindé métallique.
4. **Niveau de menace / rareté :** Moyenne-Élevée (Rare).
5. **Élément, résistance ou faiblesse :** Blindage métallique (réduit de moitié les dégâts des tirs Neutres). **Très faible contre `Orchidée Aimant`** (qui arrache sa marmite) et contre l'**Acide** (`Champi Acide`, `Dionée Croqueuse`).
6. **Silhouette générale :** Trapu, rondouillard, très comique, énorme marmite brillante posée sur la tête et poêle tenue comme une arme.
7. **Couleurs principales :** Acier inox brillant (`#CFD9E3`), rouge cuisine (`#E84141`), blanc tablier (`#F4F6F8`), cuivre poignées (`#D98245`), peau vert pomme-olive (`#619E42`).
8. **Ce qui le rend différent :** Le Zombie Cône ×3 a juste beaucoup de PV bruts. Lui possède une **vraie armure métallique** qui récompense l'utilisation de plantes anti-métal ou anti-armure au lieu de simplement empiler des Pisto-Sigma.
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Encaisse très bien les tireurs simples (`Pisto-Sigma`, `Cactus TungTung`) sans s'arrêter.
   - *Point faible :* Lent, et devient aussi fragile qu'un Zombie Basique dès que sa marmite est arrachée ou fondue.
   - *Plantes qui le contrent :* **`Orchidée Aimant`** (arrache son blindage métallique d'un coup), **`Champi Acide`** (ignore son métal), **`Dionée Croqueuse`** (le croque à travers la marmite), **`Bambou Sniper`** (perforant).
10. **Quand le joueur le rencontre :** À partir de la **Vague 6**, en duo avec des zombies plus rapides.

#### Découpage en 6 parties — Zombie Casserole Chef
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon à gros carreaux noirs et blancs de cuisinier et bottes de cuisine épaisses noires (base bottes partagées) avec petit rebord métallique.
  - *Taille :* Environ 31 % de la hauteur totale, jambes courtes et solides.
  - *Couleurs :* Carreaux noir/blanc, bottes noires, semelles gris clair.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Marche lourde et régulière facile à anticiper.
  - *Animation d'attente :* Se dandine lourdement sur place en tapotant du pied.
  - *Animation de marche :* Pas lents et lourds avec déhanchement comique.
  - *Animation d'attaque / capacité :* Fait un petit pas en avant en frappant de sa poêle.
  - *Effet visuel :* Petite étincelle grise au sol quand il avance.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Gros ventre rond protégé par un couvercle de casserole brillant attaché comme un plastron sur son tablier blanc, avec foulard rouge au cou et ceinture à ustensiles.
  - *Taille :* Environ 33 % de la hauteur totale, très rond et blindé.
  - *Couleurs :* Blanc tablier, acier inox couvercle, rouge foulard, poignées cuivre.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Indique tout de suite qu'il est blindé en métal de la tête au ventre.
  - *Animation d'attente :* Le ventre se gonfle et se relâche avec un air satisfait.
  - *Animation de marche :* Roule légèrement des épaules en avançant.
  - *Animation d'attaque / capacité :* Pivote du buste pour donner un grand coup de poêle.
  - *Effet visuel :* Reflet métallique net quand un projectile rebondit sur le couvercle.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches blanches retroussées, avant-bras protégés par deux petits manchons en métal ; main droite tient une grosse poêle à frire en fonte/acier, main gauche tient une grosse louche.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Blanc manches, peau verte, poêle acier/gris sombre, louche inox.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Attaque de mêlée lourde au rythme un peu lent.
  - *Animation d'attente :* Tape doucement sur sa poêle avec sa louche comme une cloche.
  - *Animation de marche :* Balance sa poêle devant lui en rythme lourd.
  - *Animation d'attaque / capacité :* Lève haut sa poêle puis la rabat d'un grand coup comique sur la plante.
  - *Effet visuel :* Petit éclat "CLANG" cartoon argenté quand la poêle frappe.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage rond joufflu, un œil un peu recouvert par le bord de la marmite, petite moustache bouclée noire et langue gourmande qui sort sur le côté.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau verte, moustache noir mat, langue rose.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Garde le visage parfaitement expressif malgré l'énorme marmite au-dessus.
  - *Animation d'attente :* Renifle l'air comme s'il sentait une bonne salade.
  - *Animation de marche :* Penche la tête sur le côté sous le poids de la marmite.
  - *Animation d'attaque / capacité :* Ouvre grand la bouche en abattant sa poêle.
  - *Effet visuel :* Petites étoiles cartoon si la marmite se fait arracher par l'aimant.
- **5. Accessoire principal (Grosse marmite inox séparable sur `Hat`) :**
  - *Aspect :* Une grosse marmite ronde en acier inoxydable posée à l'envers comme un casque géant, avec deux poignées en cuivre sur les côtés et une petite bosse comique.
  - *Taille :* Environ 22 % de la hauteur totale (très lisible de loin).
  - *Couleurs :* Acier inox argenté très propre, poignées cuivre, liseré rouge.
  - *Attache :* `Hat` (séparable comme un équipement arrachable par `Orchidée Aimant` ou destructible).
  - *Gameplay :* Tant que la marmite est là, il réduit fortement les dégâts des tirs normaux.
  - *Animation d'attente :* Oscille légèrement avec la tête.
  - *Animation de marche :* Rebondit d'un léger cran à chaque pas lourd.
  - *Animation d'attaque / capacité :* Bascule un peu vers l'avant quand il frappe (ou s'envole si arrachée !).
  - *Effet visuel :* Petites étincelles argentées quand un tir normal ricoche dessus.
- **6. Trait spécial visible (Brillance métal & poignées cuivre) :**
  - *Aspect :* Surface métallique lisse très brillante sur la marmite et le couvercle ventral, contrastant fort avec le tablier mat.
  - *Taille :* Couvre la tête et le centre du ventre.
  - *Couleurs :* Argent chrome/inox brillant et cuivre chaud.
  - *Attache :* Sur `Hat` et `Chest`.
  - *Gameplay :* Code visuel universel « métal = utilise l'Aimant ou l'Acide ».
  - *Animation d'attente :* Reflet propre.
  - *Animation de marche :* Brille à chaque mouvement.
  - *Animation d'attaque / capacité :* Flash métallique à chaque ricochet bloqué.
  - *Effet visuel :* Petits arcs bleus-magenta quand `Orchidée Aimant` le cible.

#### Préparation des images & 3 Variations — Zombie Casserole Chef
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente cloche poêle/louche, marche lourde, grand coup de poêle, touché/marmite qui vibre, mort) et vue explosée (marmite, couvercle-plastron, poêle, louche, ceinture, bottes).
- **Variation A (Base) — Chef Inox Classique :** marmite inox argent, tablier blanc, foulard rouge, pantalon carreaux noir/blanc.
- **Variation B (Secondaire) — Chef Cuivre Pâtissier :** marmite en cuivre brillant, tablier crème, foulard bleu marine, grosse spatule en bois au lieu de la louche.
- **Variation C (Prestige) — Chef Étoilé Or :** marmite noir satiné et or brillant, veste de grand chef noire à boutons dorés, poêle dorée.

---

### Zombie 6 — Zombie Baril Toxique (`ZombieBarilTox`)

1. **Nom :** Zombie Baril Toxique (`ZombieBarilTox`)
2. **Idée principale :** Un zombie ouvrier qui porte un baril percé de boue verte empêchant tes plantes proches de se faire soigner.
3. **Rôle dans le jeu :** Anti-soin (et zone courte corrosive).
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Élément **Acide** (résiste bien aux dégâts d'Acide, **faible au Feu** qui enflamme et détruit vite sa boue toxique).
6. **Silhouette générale :** Voûté et penché d'un côté sous le poids d'un gros baril jaune et vert fluo calé sur son épaule.
7. **Couleurs principales :** Jaune danger industriel (`#F5C428`), vert boue fluo (`#98FF2E`), noir caoutchouc (`#242933`), gris métal (`#687488`), peau olive foncée (`#4E7034`).
8. **Ce qui le rend différent :** Si le joueur s'appuie sur un duo immortel `Noix GigaChad + Aloe Docteur`, ce zombie vient briser cette sécurité en bloquant temporairement les soins sur les plantes qu'il éclabousse !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Empêche `Aloe Docteur` de soigner le Tank en face de lui pendant quelques secondes et lâche une petite flaque acide en mourant s'il est trop près.
   - *Point faible :* Marche lentement et explose vite sous les attaques de **Feu**.
   - *Plantes qui le contrent :* **`Bomba Brainrot`** et **`Piment Turbo`** (le brûlent avant qu'il arrive au contact), **`Bambou Sniper`** (l'abat de loin), **`Oignon Pleureur`** (le repousse pour que sa boue ne touche pas le Tank).
10. **Quand le joueur le rencontre :** À partir de la **Vague 9**, une fois que les joueurs utilisent le soin et les gros murs.

#### Découpage en 6 parties — Zombie Baril Toxique
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon de combinaison jaune renforcé avec gros genoux caoutchouc noirs et bottes lourdes étanches noires (base bottes partagées) tachées de gouttes vert fluo.
  - *Taille :* Environ 33 % de la hauteur totale.
  - *Couleurs :* Jaune industriel, noir caoutchouc, éclaboussures vert fluo.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Marche lourde et traînante qui laisse au joueur le temps de réagir.
  - *Animation d'attente :* Balance son poids d'une jambe à l'autre pour supporter le baril.
  - *Animation de marche :* Démarche asymétrique un peu boiteuse (un côté plus lourd que l'autre).
  - *Animation d'attaque / capacité :* Fait un grand pas en avant en penchant le corps pour renverser un jet de boue.
  - *Effet visuel :* Petites gouttes vert fluo qui tombent de ses bottes à chaque pas.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Combinaison de sécurité jaune épaisse avec bandes réfléchissantes noires et ceinture utilitaire (partagée) garnie de 2 petites fioles vertes.
  - *Taille :* Environ 31 % de la hauteur totale, un peu penché.
  - *Couleurs :* Jaune danger, bandes noires, gris ceinture, vert fluo fioles.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Code couleur jaune + vert fluo qui crie « danger toxique » de très loin.
  - *Animation d'attente :* Se voûte et respire lourdement.
  - *Animation de marche :* Tangue légèrement sous la charge du baril.
  - *Animation d'attaque / capacité :* Penche brusquement le buste vers l'avant pour verser sa boue anti-soin.
  - *Effet visuel :* Petites bulles vert fluo qui remontent autour de son épaule.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Gros gants caoutchouc noirs épais ; le bras droit tient solidement le gros baril posé sur son épaule droite, le bras gauche se tend devant pour l'équilibre.
  - *Taille :* Environ 50 % de la largeur totale.
  - *Couleurs :* Jaune manches, noir gants, reflets vert acide.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Le bras droit contrôle le basculement du baril lors de son jet anti-soin.
  - *Animation d'attente :* Tapote le baril de la main droite.
  - *Animation de marche :* Bras droit fixe sur le baril, bras gauche qui se balance lourdement devant.
  - *Animation d'attaque / capacité :* Bascule le baril vers l'avant à deux mains pour asperger la plante devant lui.
  - *Effet visuel :* Gerbe de boue verte brillante qui gicle de l'ouverture du baril.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage olive foncé portant un gros masque à gaz cartoon à deux filtres ronds sur le bas du visage, avec deux grands yeux jaunes un peu louches au-dessus.
  - *Taille :* Environ 23 % de la hauteur totale.
  - *Couleurs :* Peau olive foncée, masque noir/gris, filtres jaune/vert, yeux jaune clair.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Donne immédiatement un look de pollueur industriel comique et lisible.
  - *Animation d'attente :* Les yeux roulent d'un côté à l'autre avec un léger hochement.
  - *Animation de marche :* Tête légèrement inclinée vers la gauche pour laisser place au baril.
  - *Animation d'attaque / capacité :* Penche la tête en avant en plissant les yeux pendant le jet.
  - *Effet visuel :* Petites bulles vertes près des filtres du masque quand il s'énerve.
- **5. Accessoire principal (Gros baril toxique sur `UpperArm.R` / `Chest` + Casque sécurité sur `Hat`) :**
  - *Aspect :* Un gros bidon cylindrique cabossé jaune et noir avec un gros bourrelet de boue vert fluo qui déborde du couvercle entrouvert + un casque de sécurité industriel noir à bande jaune sur la tête (base casque partagée).
  - *Taille :* Baril = 34 % du volume total ; casque = 13 % de la hauteur.
  - *Couleurs :* Jaune danger, anneaux noir/métal, boue vert fluo, casque noir/jaune.
  - *Attache :* Baril attaché sur `Chest` (côté épaule droite) ; casque sur `Hat`.
  - *Gameplay :* Source de l'éclaboussure anti-soin ; s'il est éliminé par du Feu, le baril se fissure proprement sans nuire aux plantes loin derrière.
  - *Animation d'attente :* Suit le balancement lent du haut du corps.
  - *Animation de marche :* Oscille doucement sur l'épaule.
  - *Animation d'attaque / capacité :* Bascule fortement vers l'avant pour verser une giclée de boue.
  - *Effet visuel :* Gouttes épaisses vertes et petites bulles qui éclatent au sommet du baril.
- **6. Trait spécial visible (Boue verte anti-soin qui déborde) :**
  - *Aspect :* Gros amas lisse et brillant de boue vert fluo coulant sur le bord du baril (formes épaisses cartoon, zéro particule lourde).
  - *Taille :* Couronne bien visible autour du haut du baril.
  - *Couleurs :* Vert acide fluo lumineux (`#98FF2E`).
  - *Attache :* Moulé directement sur le haut du baril.
  - *Gameplay :* Sur une plante touchée, affiche un petit anneau vert toxique qui indique que le soin est bloqué 5 secondes.
  - *Animation d'attente :* Brille légèrement.
  - *Animation de marche :* Laisse de discrètes gouttes au sol.
  - *Animation d'attaque / capacité :* Projette un arc de gouttes vers la plante devant lui.
  - *Effet visuel :* Flipbook `FB_AcidSplash` déjà présent dans le jeu (léger et 100 % compatible mobile).

#### Préparation des images & 3 Variations — Zombie Baril Toxique
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente penchée, marche lourde asymétrique, jet de boue anti-soin, touché, mort) et vue explosée (casque sécurité, masque à gaz, baril toxique, ceinture à fioles, bottes).
- **Variation A (Base) — Ouvrier Baril Jaune :** combinaison jaune danger, boue vert fluo, casque noir.
- **Variation B (Secondaire) — Ouvrier Baril Orange :** combinaison gris foncé et orange chantier, boue violette toxique, casque blanc.
- **Variation C (Prestige) — Chimiste Bio-Néon :** combinaison blanc labo et noir carbone, baril chrome à anneaux néon lime, petite lampe frontale brillante sur le casque.

---

### Zombie 7 — Zombie Frigo-Gel DJ (`ZombieCryo`)

1. **Nom :** Zombie Frigo-Gel DJ (`ZombieCryo`)
2. **Idée principale :** Un zombie livreur de glaçons avec gros canon à neige qui gèle brièvement la première plante devant lui pour bloquer ses tirs.
3. **Rôle dans le jeu :** Contrôle (bloque la cadence d'une plante en première ligne).
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Élément **Gel** (résiste au ralentissement de Gel, **très faible au Feu** qui fait fondre son réservoir).
6. **Silhouette générale :** Moyen-large, grosse parka d'hiver bleue gonflée, bonbonne de givre dans le dos, gros canon souffleur dans les bras.
7. **Couleurs principales :** Bleu glacier (`#42D4FF`), bleu nuit (`#223A5E`), blanc neige (`#F2FAFF`), cyan brillant (`#8AF4FF`), peau vert-bleu pâle (`#65ABA8`).
8. **Ce qui le rend différent :** Le Méga-Boss étourdit avec un gros choc rare. Lui **gèle régulièrement à courte-moyenne portée** (2 cases devant lui) une seule plante pendant 2,5 secondes : si tu n'as qu'un seul tireur sur la ligne, ta défense s'arrête net !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Coupe la cadence de tes tireurs exposés et résiste au Gel de `Menthe Chill` / `Lotus Cristal`.
   - *Point faible :* Très sensible au **Feu** (`+50 %` dégâts) et s'arrête brièvement pour souffler son givre.
   - *Plantes qui le contrent :* **`Bomba Brainrot`**, **`Piment Turbo`** et **`Maïs Popcorn`** (élément Feu + boost vitesse pour compenser le gel), **`Citrouille Bunker`** (encaisse le souffle glacé devant tes tireurs).
10. **Quand le joueur le rencontre :** À partir de la **Vague 9**, souvent sur des vagues mixtes pour tester la diversité d'éléments du joueur.

#### Découpage en 6 parties — Zombie Frigo-Gel DJ
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon de ski matelassé bleu nuit avec grosses bottes de neige épaisses blanches et bleues (base bottes partagées).
  - *Taille :* Environ 32 % de la hauteur totale, assise stable.
  - *Couleurs :* Bleu nuit, blanc neige, semelles bleu glacier.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Démarche ferme qui glisse un tout petit peu sur la pelouse gelée.
  - *Animation d'attente :* Tape légèrement des pieds comme s'il avait froid.
  - *Animation de marche :* Pas réguliers un peu lourds en balançant les hanches.
  - *Animation d'attaque / capacité :* Plie les genoux en appui arrière pour encaisser le recul du canon à neige.
  - *Effet visuel :* Petit rond de givre blanc sous les semelles au tir.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Grosse parka d'hiver bleu glacier matelassée avec col en fausse fourrure blanche épaisse et sangles du harnais dorsal partagé.
  - *Taille :* Environ 33 % de la hauteur totale, bien bouffante et large.
  - *Couleurs :* Bleu glacier, blanc fourrure, sangles bleu nuit.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Sa silhouette bleue et blanche annonce tout de suite son élément Gel.
  - *Animation d'attente :* Frissonne de façon rigolote en gonflant la parka.
  - *Animation de marche :* Avance buste bien droit en maintenant le canon devant lui.
  - *Animation d'attaque / capacité :* Recule légèrement du buste sous la poussée du souffle de neige.
  - *Effet visuel :* Petits flocons légers qui tombent autour du col blanc.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Grosses manches matelassées et moufles bleu nuit tenant un gros souffleur-canon à glaçons cylindrique devant la taille.
  - *Taille :* Environ 50 % de la largeur totale.
  - *Couleurs :* Bleu glacier, moufles bleu nuit, canon blanc/cyan/métal.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R` (canon porté par `LowerArm.R` + soutenu par `LowerArm.L`).
  - *Gameplay :* Point de sortie clair du souffle glacé qui gèle la plante ciblée.
  - *Animation d'attente :* Secoue doucement son canon à neige comme un gros sèche-cheveux.
  - *Animation de marche :* Tient le canon bas prêt à tirer devant lui.
  - *Animation d'attaque / capacité :* Lève le canon à l'horizontale et vibre fort pendant le jet de givre.
  - *Effet visuel :* Cône de neige et éclats glacés (flipbook `FB_IceShatter`) qui sortent de la buse.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage vert-bleu pâle avec gros nez gelé bleu clair, dents qui claquent de froid, lunettes de ski miroir relevées sur le front (accessoire visière partagé) et expression un peu givrée.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau vert-bleu pâle, nez cyan, lunettes bleu miroir et blanc.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Visage drôle qui rappelle le thème froid sans ressembler à la plante `Menthe Chill` (lui est grand, zombie anguleux-vinyle et agressif avec son canon).
  - *Animation d'attente :* Claque des dents et frissonne vite.
  - *Animation de marche :* Regarde devant en penchant légèrement la tête.
  - *Animation d'attaque / capacité :* Plisse les yeux derrière le souffle glacé.
  - *Effet visuel :* Petit nuage de buée froide devant la bouche.
- **5. Accessoire principal (Bonbonne de givre dorsale sur `Chest` + Chapka / Bonnet d'hiver sur `Hat`) :**
  - *Aspect :* Deux petites bonbonnes de givre bleu glacier reliées au harnais dorsal partagé + grosse chapka / bonnet de fourrure blanc et bleu nuit avec rabats courts sur les côtés.
  - *Taille :* Bonbonne = 28 % du volume dorsal ; chapka = 16 % de la hauteur.
  - *Couleurs :* Blanc, bleu glacier, bleu nuit, cadran cyan.
  - *Attache :* Bonbonnes sur `Chest` (dos) ; chapka sur `Hat`.
  - *Gameplay :* Indique l'élément Gel et montre quand son souffle est prêt à repartir.
  - *Animation d'attente :* Les rabats courts de la chapka suivent le frisson de la tête.
  - *Animation de marche :* Les bonbonnes tressautent légèrement sur le dos.
  - *Animation d'attaque / capacité :* Les bonbonnes pulsent en cyan brillant pendant le jet glacé.
  - *Effet visuel :* Petite brume froide autour de la valve au sommet des bonbonnes.
- **6. Trait spécial visible (Gros cristaux de givre sur le canon) :**
  - *Aspect :* Trois petits pics de glace facettés opaques et brillants accrochés au bout du canon et sur les épaules.
  - *Taille :* Formes épaisses cartoon, très propres pour mobile.
  - *Couleurs :* Cyan brillant et blanc glacier.
  - *Attache :* Sur l'embout du canon (`LowerArm.R`) et sur `Chest`.
  - *Gameplay :* Explique immédiatement qu'il peut congeler les plantes et qu'il craint le Feu.
  - *Animation d'attente :* Scintille doucement.
  - *Animation de marche :* Reste bien visible devant lui.
  - *Animation d'attaque / capacité :* S'illumine fort en cyan au moment du souffle.
  - *Effet visuel :* Bloc/halo de givre temporaire autour de la plante congelée pendant 2,5 s.

#### Préparation des images & 3 Variations — Zombie Frigo-Gel DJ
- **Vues à générer :** 3/4 avant, face, dos (bonbonnes de givre), profils gauche/droit, 3/4 arrière, dessus, poses (attente frissonnante, marche lourde, souffle glacé au canon, touché, mort) et vue explosée (chapka, lunettes de ski, bonbonnes dorsales, canon à neige, bottes).
- **Variation A (Base) — Frigo-Gel Classique :** parka bleu glacier, chapka blanc/bleu nuit, canon blanc/cyan.
- **Variation B (Secondaire) — Sorbet-Menthe Polaire :** parka vert menthe glacé, bonnet rayé blanc/turquoise, bonbonnes argentées.
- **Variation C (Prestige) — Cryo-Cristal Royal :** parka bleu nuit profond à reflets prismatiques violet-cyan, lunettes miroir dorées, gros cristal bleu saphir sur la bonbonne.

---

### Zombie 8 — Zombie Roller Slalom (`ZombieRoller`)

1. **Nom :** Zombie Roller Slalom (`ZombieRoller`)
2. **Idée principale :** Un zombie en patins à roulettes rétro qui fonce vite et dérape sur la ligne d'à côté dès qu'il prend un premier gros coup.
3. **Rôle dans le jeu :** Rapide / Changeur de ligne.
4. **Niveau de menace / rareté :** Moyenne (Rare).
5. **Élément, résistance ou faiblesse :** Neutre. Très peu de PV, mais difficile à finir si une seule ligne est défendue.
6. **Silhouette générale :** Fin, dynamique, très penché en avant avec les bras écartés en patineur et de gros patins à 4 roues fluo.
7. **Couleurs principales :** Rose corail rétro (`#FF5488`), turquoise fluo (`#2EE8D6`), jaune soleil (`#FFE042`), jean bleu clair (`#6FA4E8`), peau vert menthe (`#64B084`).
8. **Ce qui le rend différent :** Le Zombie Sprinter va tout droit sur sa ligne. Lui **change de ligne une fois** (monte ou descend d'une rangée) quand sa vie passe sous 70 %, ce qui piège les joueurs qui ont laissé une rangée mal protégée !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Contourne une ligne trop forte en glissant brusquement vers une ligne plus faible.
   - *Point faible :* Meurt très vite sous un bon coup ou une attaque multi-lignes ; glisse hors de contrôle sur une peau de banane.
   - *Plantes qui le contrent :* **`Ananas Bass`** (frappe 3 lignes en même temps, impossible d'esquiver !), **`Lotus Cristal`** (zone de gel large), **`Banane Glissade`** (le fait chuter net), **`Menthe Chill`** (casse sa vitesse).
10. **Quand le joueur le rencontre :** À partir de la **Vague 7**, dès que toutes les lignes sont ouvertes ou sur les 3 lignes centrales.

#### Découpage en 6 parties — Zombie Roller Slalom
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Short en jean rétro, hautes chaussettes rayées blanc/rose et **baskets sport partagées clipsées sur 4 grosses roues jaunes** de patins rétro.
  - *Taille :* Environ 37 % de la hauteur totale, patins très visibles.
  - *Couleurs :* Bleu jean, blanc/rose chaussettes, patins turquoise à roues jaunes.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (roues posées à plat à `Y = 0`).
  - *Gameplay :* Explique visuellement sa vitesse et son dérapage latéral vers une autre ligne.
  - *Animation d'attente :* Glisse doucement d'avant en arrière sur place en se balançant.
  - *Animation de marche :* Mouvement fluide de patinage croisé (jambe gauche puis jambe droite qui poussent sur les côtés).
  - *Animation d'attaque / capacité :* Grand dérapage incliné de côté pour changer de ligne en une fraction de seconde.
  - *Effet visuel :* Deux lignes néon rose/turquoise qui glissent derrière les roues pendant le changement de ligne.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Gilet rétro sans manches rose corail ouvert sur un tee-shirt jaune soleil et sac banane turquoise autour de la taille.
  - *Taille :* Environ 28 % de la hauteur totale, svelte.
  - *Couleurs :* Rose corail, jaune soleil, turquoise banane.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Palette rétro 80s unique qui se repère instantanément dans la horde.
  - *Animation d'attente :* Se balance de gauche à droite comme s'il dansait en patins.
  - *Animation de marche :* Buste penché en avant qui s'incline à chaque poussée de patin.
  - *Animation d'attaque / capacité :* S'incline très fort dans le virage lors du changement de ligne.
  - *Effet visuel :* Petites étincelles jaunes autour du sac banane en dérapage.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Bras fins avec coudières turquoise et poignets éponge jaune, écartés comme un patineur de vitesse.
  - *Taille :* Environ 52 % de la largeur totale (pose ouverte très lisible).
  - *Couleurs :* Peau menthe, turquoise coudières, jaune poignets.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Rendent sa silhouette totalement différente des zombies bras tendus.
  - *Animation d'attente :* Balance les bras souplement en rythme disco-skate.
  - *Animation de marche :* Un bras devant, un bras derrière en grand balancement fluide.
  - *Animation d'attaque / capacité :* Étend un bras vers la nouvelle ligne pour pointer son virage, puis griffe vite au contact.
  - *Effet visuel :* Fin ruban lumineux rose au bout des mains pendant le slalom.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage espiègle, lunettes de soleil rétro triangulaires rose/jaune (visière partagée), grand sourire moqueur et langue tirée sur le côté.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau menthe, lunettes rose corail/jaune, langue rose.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Expression cool et farceuse qui colle parfaitement au ton Brainrot.
  - *Animation d'attente :* Hoche la tête sur un rythme fun.
  - *Animation de marche :* Regarde vers la gauche puis vers la droite en slalomant.
  - *Animation d'attaque / capacité :* Tourne vivement la tête vers la ligne où il dérape.
  - *Effet visuel :* Petit reflet étoilé sur les lunettes rétro lors du virage.
- **5. Accessoire principal (Casque skate rétro + mini-casque audio sur `Hat` et Patins sur `Foot.L/R`) :**
  - *Aspect :* Casque rond de roller turquoise avec grosse bande jaune et casque audio rétro à coussinets rose corail sur les oreilles.
  - *Taille :* Casque = 15 % de la hauteur totale.
  - *Couleurs :* Turquoise, jaune soleil, rose corail.
  - *Attache :* `Hat` (et roues intégrées à `Mesh_Legs`).
  - *Gameplay :* Renforce son look de patineur 100 % reconnaissable en vue haute.
  - *Animation d'attente :* Suit le balancement musical de la tête.
  - *Animation de marche :* S'incline avec le corps dans chaque courbe.
  - *Animation d'attaque / capacité :* Se penche brusquement sur le côté pendant le slalom.
  - *Effet visuel :* Petite onde musicale colorée près des écouteurs quand il change de ligne.
- **6. Trait spécial visible (Roues lumineuses de slalom) :**
  - *Aspect :* 4 grosses roues jaunes brillantes sous chaque pied (modélisées en cylindres simples très légers, 2 paires propres par pied).
  - *Taille :* Grosses roues cartoon bien visibles dès la caméra normale.
  - *Couleurs :* Jaune fluo et moyeu rose corail.
  - *Attache :* Bas de `Foot.L` et `Foot.R`.
  - *Gameplay :* Signale au joueur : « attention, il va changer de ligne au premier coup ! ».
  - *Animation d'attente :* Stables au sol.
  - *Animation de marche :* Glissent avec des traces rapides.
  - *Animation d'attaque / capacité :* Flashent en turquoise au moment du changement de ligne.
  - *Effet visuel :* Deux courtes traces lumineuses courbes sur l'herbe.

#### Préparation des images & 3 Variations — Zombie Roller Slalom
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente balancée, patinage fluide, dérapage changement de ligne, touché, mort) et vue explosée (casque+écouteurs, lunettes rétro, sac banane, coudières, patins à roulettes).
- **Variation A (Base) — Roller Rétro Corail :** gilet rose corail, patins turquoise à roues jaunes.
- **Variation B (Secondaire) — Roller Citron-Lime :** gilet vert lime, patins orange mandarine à roues blanches, visière sport transparente-peinte.
- **Variation C (Prestige) — Roller Synthwave Chrome :** gilet violet profond irisé, patins chrome argenté à roues magenta/cyan brillantes.

---

### Zombie 9 — Zombie Ruche Drones (`ZombieRuche`)

1. **Nom :** Zombie Ruche Drones (`ZombieRuche`)
2. **Idée principale :** Un zombie technicien équipé d'une sacoche-ruche qui lâche de petits drones agaçants sur sa ligne et les deux lignes voisines.
3. **Rôle dans le jeu :** Invocateur d'essaim multi-lignes.
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Élément **Brainrot** (faible aux attaques de zone et aux ondes sonores qui balayent ses petits drones en un coup).
6. **Silhouette générale :** Taille moyenne, gros sac-ruche hexagonal jaune et noir dans le dos, antenne radar qui clignote sur le casque.
7. **Couleurs principales :** Jaune abeille-tech (`#FFD026`), noir mat (`#1E222B`), orange néon (`#FF7824`), gris chrome (`#B8C4D4`), peau olive (`#709A40`).
8. **Ce qui le rend différent :** Le Zombie Invoqueur actuel lâche 2 Mini-Zombies uniquement sur sa propre ligne quand il atteint 50 % de vie. Lui lâche régulièrement **3 petits drones très fragiles** (1 sur sa ligne, 1 sur la ligne du haut, 1 sur la ligne du bas) pour tester ta couverture sur plusieurs lignes !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Met la pression sur 3 lignes en même temps et distrait les plantes à tir unique lent.
   - *Point faible :* Ses drones ont très peu de PV (1 seul coup de zone les détruit tous) et lui-même marche lentement.
   - *Plantes qui le contrent :* **`Ananas Bass`** (son onde sur 3 lignes efface tout son essaim d'un coup !), **`Maïs Popcorn`** (rafale rapide + zone), **`Bomba Brainrot`** (zone), **`Bambou Sniper`** (le coupe avant un second lâcher).
10. **Quand le joueur le rencontre :** À partir de la **Vague 10**, puis dans les vagues avancées.

#### Découpage en 6 parties — Zombie Ruche Drones
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon cargo noir avec genouillères jaunes hexagonales et baskets techniques noires et orange (baskets partagées).
  - *Taille :* Environ 33 % de la hauteur totale.
  - *Couleurs :* Noir cargo, jaune abeille, orange néon.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Marche posée et mécanique pendant qu'il pilote ses drones.
  - *Animation d'attente :* Pieds bien campés, genoux souples.
  - *Animation de marche :* Pas cadencés et réguliers, un peu raides comme un opérateur concentré.
  - *Animation d'attaque / capacité :* S'arrête net et écarte légèrement les appuis pour ouvrir sa ruche.
  - *Effet visuel :* Petit signal radar jaune au sol autour de ses pieds.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Gilet technique noir à rayures jaune abeille sur les côtés, ceinture utilitaire (partagée) avec petites piles et harnais solide pour le sac-ruche.
  - *Taille :* Environ 30 % de la hauteur totale.
  - *Couleurs :* Noir mat, jaune abeille, orange néon, gris chrome.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Motif abeille-tech noir/jaune unique dans tout le roster zombie.
  - *Animation d'attente :* Légère respiration calme.
  - *Animation de marche :* Buste droit qui pivote très peu pour stabiliser sa ruche.
  - *Animation d'attaque / capacité :* Se penche en avant pour laisser les drones sortir par-dessus ses épaules.
  - *Effet visuel :* Petites étincelles orange sur le harnais au lancement.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches noires avec gants tech jaunes ; la main gauche tient une grosse télécommande de drone à deux boutons lumineux, la main droite pointe la direction des plantes.
  - *Taille :* Environ 46 % de la largeur totale.
  - *Couleurs :* Noir, jaune, télécommande grise à écran orange.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Montre exactement quand il appuie sur le bouton pour lâcher ses 3 drones.
  - *Animation d'attente :* Pianote nerveusement sur sa télécommande.
  - *Animation de marche :* Garde la télécommande levée devant le ventre en regardant l'écran.
  - *Animation d'attaque / capacité :* Presse fort le gros bouton avec la main droite puis lève le bras en grand geste de commandement.
  - *Effet visuel :* Petits anneaux radio orange qui partent de la télécommande.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage olive concentré avec de grosses lunettes de pilote de drone rondes à verres orange brillant (visière partagée) et sourire excité de bricoleur fou.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau olive, lunettes chrome/orange, dents ivoire.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Look de pilote de drones super lisible.
  - *Animation d'attente :* Regarde sa télécommande puis relève les yeux vers tes plantes.
  - *Animation de marche :* Hochements secs et rapides comme s'il comptait ses drones.
  - *Animation d'attaque / capacité :* Grand sourire en regardant ses drones décoller.
  - *Effet visuel :* Reflet orange brillant sur les deux verres de lunettes.
- **5. Accessoire principal (Sac-ruche hexagonal dorsal sur `Chest` + Casque antenne sur `Hat`) :**
  - *Aspect :* Gros sac à dos jaune et noir sculpté en forme de ruche high-tech à 3 grosses alvéoles rondes d'où dépassent les nez de petits drones + casque noir à petite antenne parabole orange (harnais et casque partagés).
  - *Taille :* Sac-ruche = 34 % du volume dorsal ; casque + antenne = 17 % de la hauteur.
  - *Couleurs :* Jaune abeille, noir mat, chrome, voyants orange néon.
  - *Attache :* Sac-ruche sur `Chest` (dos) ; casque sur `Hat`.
  - *Gameplay :* Permet de voir visuellement quand la ruche est chargée (voyants allumés) ou vide en recharge.
  - *Animation d'attente :* L'antenne oscille doucement.
  - *Animation de marche :* Le sac vibre légèrement comme si ça bourdonnait dedans.
  - *Animation d'attaque / capacité :* Secousse nette du buste quand les 3 petits drones jaillissent sur 3 lignes.
  - *Effet visuel :* Petits traits lumineux jaune/orange et cubes glitch (`FB_GlitchPixel`) au décollage.
- **6. Trait spécial visible (3 alvéoles lumineuses + antenne radar) :**
  - *Aspect :* Les 3 gros trous ronds lumineux du sac-ruche et le bout orange de l'antenne sur le casque.
  - *Taille :* Gros cercles nets bien visibles même sur petit téléphone.
  - *Couleurs :* Orange néon et jaune lumineux.
  - *Attache :* Sur le sac-ruche (`Chest`) et le haut du casque (`Hat`).
  - *Gameplay :* Prévient 1 seconde avant le lâcher d'essaim sur les 3 lignes.
  - *Animation d'attente :* Clignotement doux.
  - *Animation de marche :* S'allume plus vite à mesure que le chrono approche.
  - *Animation d'attaque / capacité :* Flash triple qui suit le départ des 3 drones.
  - *Effet visuel :* Petit anneau de signal au sommet de l'antenne.

#### Préparation des images & 3 Variations — Zombie Ruche Drones
- **Vues à générer :** 3/4 avant, face, dos (vue superbe des 3 alvéoles du sac-ruche), profils gauche/droit, 3/4 arrière, dessus, poses (attente télécommande, marche opérateur, lâcher d'essaim, touché, mort) et vue explosée (casque antenne, lunettes pilote, sac-ruche, 1 mini-drone simple, télécommande, baskets).
- **Variation A (Base) — Ruche Abeille-Tech :** jaune abeille, noir mat, voyants orange néon.
- **Variation B (Secondaire) — Ruche Guêpe-Cyan :** corps gris acier, bandes cyan électrique, antenne double.
- **Variation C (Prestige) — Ruche Reine Dorée :** noir satiné et or métallisé, alvéoles magenta-or lumineuses, petite couronne d'antenne dorée.

---

### Zombie 10 — Zombie Aspirateur Cash (`ZombieAspiCash`)

1. **Nom :** Zombie Aspirateur Cash (`ZombieAspiCash`)
2. **Idée principale :** Un zombie agent d'entretien pressé qui aspire tes pièces de BrainCash qui traînent au sol pour s'enfuir plus vite avec.
3. **Rôle dans le jeu :** Rapide / Pilleur économique (force à ramasser vite ou utiliser un aimant).
4. **Niveau de menace / rareté :** Moyenne (Rare).
5. **Élément, résistance ou faiblesse :** Neutre. Peu de PV ; si tu le bats avant qu'il s'échappe, il explose en rendant **toutes les pièces volées + un joli bonus** !
6. **Silhouette générale :** Petit-moyen, nerveux, dos courbé, gros réservoir aspirateur rond sur le dos et long tuyau-suceur devant lui.
7. **Couleurs principales :** Orange-corail aspirateur (`#FF6B35`), bleu pétrole combinaison (`#2B6E7D`), or pièces (`#FFD638`), gris argent (`#C7D2DE`), peau olive claire (`#80AA4D`).
8. **Ce qui le rend différent :** Le Zombie Trésor arrive déjà plein d'or et fuit sans rien voler. Lui **menace ton économie** en aspirant les orbes de tes `Tournesol Skibidi` s'ils traînent au sol, créant une vraie urgence amusante !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Accélère dès qu'il a aspiré 2 orbes et peut priver un joueur distrait de son argent.
   - *Point faible :* N'attaque presque pas les plantes tant qu'il cherche des pièces et tombe vite sous des rafales rapides.
   - *Plantes qui le contrent :* **`Trèfle Stonks`** et **`Orchidée Aimant`** (aspirent tes pièces avant qu'il y touche !), **`Cactus TungTung`** (le descend vite et empoche un bonus cash), **`Menthe Chill`** (l'empêche de fuir).
10. **Quand le joueur le rencontre :** À partir de la **Vague 7**, surtout sur les lignes où le joueur a posé des plantes de ferme.

#### Découpage en 6 parties — Zombie Aspirateur Cash
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Bas de combinaison bleu pétrole retroussé aux chevilles et grosses baskets confortables grises et orange (baskets partagées).
  - *Taille :* Environ 34 % de la hauteur totale.
  - *Couleurs :* Bleu pétrole, gris argent, orange-corail.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Course nerveuse et trottinante.
  - *Animation d'attente :* Piétine vite sur place en lorgnant le sol.
  - *Animation de marche :* Course penchée à petits pas très rapides.
  - *Animation d'attaque / capacité :* Fait un brusque demi-tour ou grand sprint accéléré dès que son sac est plein.
  - *Effet visuel :* Petits éclats de poussière et mini-pièces qui tintent derrière lui.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Combinaison de nettoyage bleu pétrole avec petite poche poitrine orange, badge rond brillant et bretelles du harnais dorsal partagé.
  - *Taille :* Environ 30 % de la hauteur totale, un peu courbé.
  - *Couleurs :* Bleu pétrole, orange-corail, sangles gris foncé.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Contraste fort orange/bleu pétrole très lisible sur l'herbe verte.
  - *Animation d'attente :* Dos légèrement rond qui remue vite.
  - *Animation de marche :* Penche le torse vers le sol comme s'il cherchait des pièces perdues.
  - *Animation d'attaque / capacité :* Redresse fièrement le buste quand il aspire un gros orbe.
  - *Effet visuel :* Petite étincelle dorée sur le harnais à chaque pièce volée.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Gants de ménage jaune-orange épais tenant à deux mains le gros embout-buse de son aspirateur pointé devant lui vers le sol.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Bleu pétrole manches, orange-jaune gants, buse gris argent et orange.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Balaye la ligne devant lui pour aspirer les orbes proches.
  - *Animation d'attente :* Balaye de gauche à droite au ras du sol avec sa buse.
  - *Animation de marche :* Maintient l'aspirateur tendu devant lui en zigzaguant légèrement.
  - *Animation d'attaque / capacité :* Pointe la buse droit vers une pièce (ou une plante) avec une forte aspiration.
  - *Effet visuel :* Petites lignes d'air blanches et spirale dorée qui entrent dans l'embout.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage malicieux et gourmand, yeux écarquillés brillants qui regardent vers le bas, gros sourire rusé et petite mèche en bataille.
  - *Taille :* Environ 23 % de la hauteur totale.
  - *Couleurs :* Peau olive claire, reflets or dans les pupilles, dents blanches.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Expression de petit voleur farceur impossible à confondre avec un tank.
  - *Animation d'attente :* Regarde nerveusement partout autour de lui.
  - *Animation de marche :* Nez tourné vers le sol, air hyper concentré sur l'argent.
  - *Animation d'attaque / capacité :* Rit grand en inclinant la tête quand il aspire un orbe.
  - *Effet visuel :* Petites étoiles dorées autour des yeux quand il réussit un vol.
- **5. Accessoire principal (Réservoir aspirateur dorsal sur `Chest` + Casquette visière sur `Hat`) :**
  - *Aspect :* Grosse coque d'aspirateur rétro arrondie orange-corail dans le dos avec fenêtre brillante peinte remplie de pièces d'or (pas de transparence lourde, effet verre peint brillant) + casquette de concierge bleu pétrole à bande orange.
  - *Taille :* Aspirateur dorsal = 32 % du volume du dos ; casquette = 14 % de la hauteur.
  - *Couleurs :* Orange-corail, gris chrome, or brillant, bleu pétrole.
  - *Attache :* Aspirateur sur `Chest` (harnais partagé) ; casquette sur `Hat`.
  - *Gameplay :* Montre que plus il vole de pièces, plus la récompense s'il est abattu est énorme !
  - *Animation d'attente :* L'aspirateur vibre doucement comme un moteur en marche.
  - *Animation de marche :* Rebondit vite à chaque foulée.
  - *Animation d'attaque / capacité :* Gonfle/secoue brusquement d'un petit cran à chaque orbe aspiré.
  - *Effet visuel :* Pluie d'orbes et étincelles dorées quand le zombie est vaincu.
- **6. Trait spécial visible (Fenêtre pleine de pièces d'or & buse aspirante) :**
  - *Aspect :* Grande bande dorée lumineuse sur le réservoir dorsal et gros embout chromé en forme d'entonnoir devant.
  - *Taille :* Larges formes nettes lisibles de loin.
  - *Couleurs :* Or vif (`#FFD638`) et chrome.
  - *Attache :* Sur le réservoir (`Chest`) et l'embout (`LowerArm.R`).
  - *Gameplay :* Rappele au joueur qu'il porte un vrai jackpot à récupérer vite.
  - *Animation d'attente :* Scintille doucement.
  - *Animation de marche :* Brille plus fort s'il a déjà volé des orbes.
  - *Animation d'attaque / capacité :* Flash doré au moment de l'aspiration.
  - *Effet visuel :* Flipbook `FB_SparkleBubble` teinté or.

#### Préparation des images & 3 Variations — Zombie Aspirateur Cash
- **Vues à générer :** 3/4 avant, face, dos (gros réservoir aspirateur plein d'or), profils gauche/droit, 3/4 arrière, dessus, poses (attente balayage, course courbée, aspiration d'orbe, touché, mort pluie de pièces) et vue explosée (casquette, réservoir aspirateur, buse/tuyau court, gants, baskets).
- **Variation A (Base) — Aspirateur Corail :** réservoir orange-corail, combinaison bleu pétrole, pièces d'or.
- **Variation B (Secondaire) — Aspirateur Citron :** réservoir jaune vif, combinaison vert menthe sombre, casquette retournée.
- **Variation C (Prestige) — Aspirateur Turbo-Or :** réservoir chrome et or brillant, combinaison bleu nuit à bandes dorées, petite antenne éclair sur la casquette.

---

### Zombie 11 — Zombie Disco Miroir (`ZombieMiroir`)

1. **Nom :** Zombie Disco Miroir (`ZombieMiroir`)
2. **Idée principale :** Un zombie danseur disco qui porte un grand panneau miroir renvoyant les petits tirs droits vers tes plantes.
3. **Rôle dans le jeu :** Tank Réflecteur (contre les tirs droits basiques).
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Panneau miroir frontal (renvoie les tirs droits simples non perforants). **Ne bloque ni les tirs en cloche, ni la mêlée, ni les ondes sonores, ni `Orchidée Aimant`** (qui casse son cadre métallique).
6. **Silhouette générale :** Grand, fier, torse bien droit, énorme coupe afro brillante et grand panneau boule-à-facettes tenu devant lui.
7. **Couleurs principales :** Argent miroir (`#E4EDF7`), violet disco (`#8A3CFF`), or pailleté (`#FFD442`), blanc costume (`#F8FAFC`), peau olive (`#6E9B45`).
8. **Ce qui le rend différent :** Le Zombie Bouclier encaisse simplement les tirs. Lui **renvoie** une partie des pois simples vers tes propres plantes ! Ça oblige le joueur à varier ses attaques (cloche, mêlée, onde ou aimant) au lieu de poser seulement des tireurs droits.
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Punit les lignes composées uniquement de `Pisto-Sigma` ou `Cactus TungTung` sans autre outil.
   - *Point faible :* Lent (danse en avançant) et totalement sans défense contre la mêlée, les bombes en cloche ou les ondes sonores.
   - *Plantes qui le contrent :* **`Bomba Brainrot`** (passe par-dessus le miroir en cloche), **`Dionée Croqueuse`** (le croque au corps à corps), **`Ananas Bass`** (onde sonore qui traverse le miroir), **`Orchidée Aimant`** (arrache le cadre métallique du miroir), **`Bambou Sniper`** (tir perforant).
10. **Quand le joueur le rencontre :** À partir de la **Vague 10**, sur les lignes où le joueur a beaucoup de tireurs droits.

#### Découpage en 6 parties — Zombie Disco Miroir
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon pattes d'éléphant blanc à bande violette et chaussures compensées disco argent et or.
  - *Taille :* Environ 35 % de la hauteur totale, jambes longues et fières.
  - *Couleurs :* Blanc costume, violet disco, semelles compensées or et argent.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Démarche dansée lente qui laisse au joueur le temps de placer un contre.
  - *Animation d'attente :* Pointe du pied en rythme disco de gauche à droite.
  - *Animation de marche :* Pas glissés fiers et chaloupés (style marche disco).
  - *Animation d'attaque / capacité :* Fait une pose de danseur appui avant quand il renvoie un tir.
  - *Effet visuel :* Petits carreaux lumineux violet/or au ras des semelles.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Veste disco blanche à grand col pointu violet pailleté, chemise ouverte violette et gros médaillon boule à facettes doré sur la poitrine.
  - *Taille :* Environ 30 % de la hauteur totale, bien droit.
  - *Couleurs :* Blanc brillant, violet disco, or médaillon.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Donne une silhouette élégante et drôle unique dans le jeu.
  - *Animation d'attente :* Balance les épaules en rythme disco.
  - *Animation de marche :* Buste fier qui ondule doucement.
  - *Animation d'attaque / capacité :* Bombe le torse en présentant son panneau miroir vers l'avant.
  - *Effet visuel :* Reflets lumineux blancs qui clignotent sur le col et le médaillon.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches blanches évasées ; la main gauche tient la poignée du panneau miroir, la main droite pointe fièrement vers le ciel en doigt disco.
  - *Taille :* Environ 50 % de la largeur totale.
  - *Couleurs :* Blanc, peau olive, manchette or.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Sa pose à un doigt en l'air le rend lisible à 100 mètres de distance !
  - *Animation d'attente :* Monte et descend le bras droit en rythme disco.
  - *Animation de marche :* Maintient le panneau miroir stable devant lui avec le bras gauche tout en pointant du bras droit.
  - *Animation d'attaque / capacité :* Claque son panneau vers l'avant au moment du ricochet (et attaque au corps à corps si le panneau est cassé).
  - *Effet visuel :* Petit flash d'étoile blanche au bout de son doigt disco.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage confiant et très drôle, lunettes étoile dorées, grand sourire brillant à une dent en or et sourcils stylés.
  - *Taille :* Environ 21 % de la hauteur totale.
  - *Couleurs :* Peau olive, lunettes or, dents blanches + 1 dent or.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Visage hyper expressif qui fait tout de suite sourire le joueur.
  - *Animation d'attente :* Hoche la tête en rythme groovy.
  - *Animation de marche :* Regarde fièrement droit devant lui.
  - *Animation d'attaque / capacité :* Clin d'œil triomphant quand il renvoie un projectile.
  - *Effet visuel :* Petite étincelle sur sa dent en or lors d'un renvoi.
- **5. Accessoire principal (Panneau Miroir Disco séparable `Equip_MirrorShield` + Grosse coupe afro sur `Hat`) :**
  - *Aspect :* Grand panneau rectangulaire arrondi facetté façon boule à facettes argentée dans un cadre violet et or (contrat identique à `FrontShield`, cassable/arrachable) + énorme coupe afro ronde violet-noir piquée d'un petit peigne doré sur la tête.
  - *Taille :* Panneau = 52 % de la hauteur du zombie ; coupe afro = 18 % de la hauteur.
  - *Couleurs :* Argent miroir brillant (carreaux peints en texture propre, pas 100 petits cubes 3D), cadre violet/or, afro noir-violet.
  - *Attache :* Panneau séparable sur `Chest` / `LowerArm.L` ; afro sur `Hat`.
  - *Gameplay :* Tant que le panneau tient, les tirs droits simples ricochent dessus ; une fois brisé, le zombie perd son renvoi.
  - *Animation d'attente :* L'afro rebondit mollement sur le tempo.
  - *Animation de marche :* Le panneau reste face à l'avant pour couvrir la ligne.
  - *Animation d'attaque / capacité :* Le panneau s'incline sec et flashe en blanc brillant quand il renvoie un tir.
  - *Effet visuel :* Éclat miroir étoilé blanc-violet à chaque tir renvoyé.
- **6. Trait spécial visible (Surface miroir à facettes & flash de renvoi) :**
  - *Aspect :* Gros motifs de carreaux miroir très contrastés (blanc/argent/violet) sur toute la face avant du panneau.
  - *Taille :* Occupe tout l'avant du panneau.
  - *Couleurs :* Argent brillant, blanc éclatant, bordure or.
  - *Attache :* Face avant de `Equip_MirrorShield`.
  - *Gameplay :* Fait comprendre dès la première seconde qu'il renvoie les tirs directs.
  - *Animation d'attente :* Reflet brillant calme.
  - *Animation de marche :* Scintille légèrement.
  - *Animation d'attaque / capacité :* Flash net qui accompagne le tir renvoyé.
  - *Effet visuel :* Flipbook `FB_ShockRing` fin blanc-violet au point d'impact.

#### Préparation des images & 3 Variations — Zombie Disco Miroir
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente danse, marche disco, renvoi de tir, touché, mort) et vue explosée (coupe afro + peigne, lunettes étoile, panneau miroir, médaillon, chaussures compensées).
- **Variation A (Base) — Disco Argent-Violet :** costume blanc, panneau miroir argent/violet, afro sombre.
- **Variation B (Secondaire) — Disco Funk Turquoise :** costume bleu ciel et jaune or, panneau turquoise-argent, lunettes rondes cyan.
- **Variation C (Prestige) — Disco Platine-Arc-en-Ciel :** costume noir pailleté or, panneau prismatique rose-cyan-or, mini-boule à facettes fixée dans l'afro.

---

### Zombie 12 — Zombie Tambour Hype (`ZombieTambour`)

1. **Nom :** Zombie Tambour Hype (`ZombieTambour`)
2. **Idée principale :** Un zombie fanfare survolté qui tape sur une grosse caisse pour faire avancer et mordre plus vite tous les zombies autour de lui.
3. **Rôle dans le jeu :** Soutien Booster de groupe (aura de vitesse sur sa ligne et les deux lignes voisines).
4. **Niveau de menace / rareté :** Moyenne-Élevée (Rare).
5. **Élément, résistance ou faiblesse :** Neutre. Attaque très faible seul, mais transforme n'importe quelle horde en menace sérieuse tant qu'il joue du tambour !
6. **Silhouette générale :** Large devant à cause de sa grosse caisse suspendue sur le ventre, grand chapeau haut de fanfare à plume qui dépasse au-dessus de tous les autres zombies.
7. **Couleurs principales :** Rouge fanfare (`#E63244`), or galon (`#FFD23B`), bleu royal (`#2A4EA8`), blanc tambour (`#FAF6EA`), peau olive (`#77A243`).
8. **Ce qui le rend différent :** Le Zombie Infirmier soigne les PV. Lui **accélère la vitesse et la cadence de morsure** de tous les zombies proches (sans rien soigner). Son grand chapeau à plume sert de panneau cible géant pour le joueur !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Booste des zombies lents (`Cône ×3`, `Bélier`, `Chef Métal`) pour les faire arriver bien plus vite sur tes murs.
   - *Point faible :* Ses PV sont moyens et il est très visible grâce à son haut chapeau de fanfare.
   - *Plantes qui le contrent :* **`Bambou Sniper`** (cible prioritaire facile à abattre vite), **`Lotus Cristal`** et **`Menthe Chill`** (annulent son bonus de vitesse grâce au Gel), **`Maïs Popcorn`** (l'étourdit et coupe sa musique).
10. **Quand le joueur le rencontre :** À partir de la **Vague 8**, au milieu des vagues denses.

#### Découpage en 6 parties — Zombie Tambour Hype
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon de fanfare bleu royal à bande dorée sur les côtés et bottes de parade noires à revers doré (base bottes partagées).
  - *Taille :* Environ 34 % de la hauteur totale.
  - *Couleurs :* Bleu royal, or bande, bottes noires et or.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Marche militaire comique très lisible au milieu de la foule.
  - *Animation d'attente :* Marque le pas sur place en levant haut les genoux.
  - *Animation de marche :* Marche de défilé exagérée, genoux levés bien haut en cadence.
  - *Animation d'attaque / capacité :* Fait un petit saut d'appui puis frappe le rythme fort.
  - *Effet visuel :* Petits anneaux dorés qui s'élargissent au sol à chaque tempo.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Veste rouge de fanfare boutonnée à galons dorés, grosses épaulettes à franges or (formes pleines cartoon, pas de fils fins) et bretelles croisées qui portent la grosse caisse.
  - *Taille :* Environ 30 % de la hauteur totale.
  - *Couleurs :* Rouge fanfare, or galons, bleu col.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Couleur rouge et or très chaude qui tranche instantanément avec le vert du jardin.
  - *Animation d'attente :* Se redresse fièrement en se balançant sur le rythme.
  - *Animation de marche :* Buste bien droit qui roule au tempo de la fanfare.
  - *Animation d'attaque / capacité :* Secoue le buste à chaque gros coup de tambour.
  - *Effet visuel :* Onde circulaire dorée qui part du tambour sur 3 lignes.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches rouges à poignets dorés, gants blancs tenant deux grosses mailloches de tambour à têtes rondes rouges et blanches.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Rouge, or, gants blancs, mailloches bois/rouge.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Jouent constamment pour rappeler au joueur que le boost est actif.
  - *Animation d'attente :* Tapote un petit rythme alterné gauche-droite sur le tambour.
  - *Animation de marche :* Frappe en cadence à chaque pas (gauche, droite, boum !).
  - *Animation d'attaque / capacité :* Lève haut les deux mailloches et frappe un énorme double coup de boost !
  - *Effet visuel :* Notes de musique cartoon et éclats jaune-rouge qui jaillissent des mailloches.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage super enthousiaste, joues gonflées d'énergie, grands yeux ronds hyper excités, grand sourire édenté et petit sifflet doré dans le coin de la bouche.
  - *Taille :* Environ 21 % de la hauteur totale.
  - *Couleurs :* Peau olive, sifflet or, dents ivoire.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Exprime clairement son rôle de "meneur d'ambiance".
  - *Animation d'attente :* Hoche la tête en cadence très franche.
  - *Animation de marche :* Regarde fièrement devant en battant la mesure du menton.
  - *Animation d'attaque / capacité :* Rejette la tête en arrière dans un grand cri de fanfare sur le double coup.
  - *Effet visuel :* Petite étincelle dorée près du sifflet lors du boost.
- **5. Accessoire principal (Grosse caisse ventrale sur `Chest` + Grand chapeau de fanfare sur `Hat`) :**
  - *Aspect :* Grosse caisse ronde blanche et rouge cerclée d'or suspendue devant le ventre + très haut chapeau cylindrique de fanfare bleu royal/or surmonté d'une grosse plume rouge épaisse (le point le plus haut du personnage).
  - *Taille :* Tambour = 28 % du volume avant ; chapeau + plume = 22 % de la hauteur totale.
  - *Couleurs :* Blanc peau tambour, rouge, or, bleu royal.
  - *Attache :* Tambour attaché devant `Chest` ; chapeau sur `Hat`.
  - *Gameplay :* La hauteur du chapeau permet de le repérer tout de suite même caché derrière 4 autres zombies !
  - *Animation d'attente :* La plume oscille doucement au sommet du chapeau.
  - *Animation de marche :* Le chapeau balance à chaque pas militaire, le tambour tressaute.
  - *Animation d'attaque / capacité :* Le tambour vibre visiblement et envoie son onde dorée.
  - *Effet visuel :* Anneau sonore doré (`VFXMesh_ShockRing` déjà dans le jeu) autour du tambour.
- **6. Trait spécial visible (Aura rythmique dorée) :**
  - *Aspect :* Grosses étoiles dorées peintes sur le tambour et petit halo rythmique au sol autour des zombies boostés.
  - *Taille :* Cercle simple au sol (zéro surcharge mobile).
  - *Couleurs :* Jaune-or brillant et rouge vif.
  - *Attache :* Sur le tambour (`Chest`) et au sol sous les alliés boostés.
  - *Gameplay :* Montre exactement quels zombies reçoivent le bonus de vitesse.
  - *Animation d'attente :* Pulse au rythme du tambour.
  - *Animation de marche :* Suit sa progression.
  - *Animation d'attaque / capacité :* S'élargit d'un coup sec pendant 1 seconde à chaque double coup.
  - *Effet visuel :* Petites flèches/étincelles rapides dorées au-dessus des zombies accélérés.

#### Préparation des images & 3 Variations — Zombie Tambour Hype
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente tempo, marche fanfare genoux hauts, double coup de tambour, touché, mort) et vue explosée (chapeau à plume, grosse caisse, mailloches, épaulettes, bottes).
- **Variation A (Base) — Fanfare Rouge & Or :** veste rouge, pantalon bleu royal, tambour blanc/rouge/or.
- **Variation B (Secondaire) — Fanfare Émeraude :** veste vert émeraude et argent, pantalon blanc, plume jaune vif.
- **Variation C (Prestige) — Chef d'Orchestre Royal :** veste violet impérial et or brillant, tambour noir et or, double plume lumineuse or/magenta.

---

### Zombie 13 — Zombie Fumée Ninja (`ZombieFumee`)

1. **Nom :** Zombie Fumée Ninja (`ZombieFumee`)
2. **Idée principale :** Un zombie ninja malicieux qui lâche un petit écran de fumée violette autour de lui pour faire rater une partie des tirs directs lointains.
3. **Rôle dans le jeu :** Contrôle / Camouflage de groupe.
4. **Niveau de menace / rareté :** Élevée (Épique).
5. **Élément, résistance ou faiblesse :** Élément **Brainrot**. Tant que son nuage est actif, les projectiles droits tirés de loin ont une chance de passer à côté ; **totalement vulnérable aux attaques de zone, à la mêlée et aux ondes sonores** qui ignorent sa fumée !
6. **Silhouette générale :** Fin, ramassé, posture furtive un peu accroupie, longue écharpe courte et rigide qui pointe en arrière, deux grosses boules fumigènes à la ceinture.
7. **Couleurs principales :** Bleu indigo sombre (`#242B4D`), violet fumée néon (`#B85CFF`), rouge bandeau (`#F03E52`), gris anthracite (`#3A4256`), peau vert-gris (`#5C8768`).
8. **Ce qui le rend différent :** Aucun autre zombie ne protège son groupe par le camouflage. Il ne bloque pas les dégâts avec de l'armure : il force le joueur à utiliser des plantes de zone (`Bomba Brainrot`, `Ananas Bass`, `Rafflésia Toxique`, `Oignon Pleureur`) ou de mêlée (`Dionée Croqueuse`).
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Couvre brièvement les zombies juste derrière lui contre les snipers et tirs droits longue portée.
   - *Point faible :* Peu de PV, et son écran de fumée ne bloque ni le feu en zone, ni le souffle acide, ni le son, ni le corps à corps.
   - *Plantes qui le contrent :* **`Oignon Pleureur`** (chasse la fumée et le repousse), **`Ananas Bass`** (onde 3 lignes imparable), **`Bomba Brainrot`** (zone feu), **`Rafflésia Toxique`** (zone acide), **`Dionée Croqueuse`** (mêlée directe).
10. **Quand le joueur le rencontre :** À partir de la **Vague 11**, en escorte devant des zombies rapides ou fragiles.

#### Découpage en 6 parties — Zombie Fumée Ninja
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Pantalon ninja indigo souple resserré aux mollets avec bandages gris et chaussures ninja souples noires à semelle violette (base baskets partagées affinée).
  - *Taille :* Environ 35 % de la hauteur totale, genoux pliés en posture furtive.
  - *Couleurs :* Bleu indigo, gris bandages, noir et violet semelles.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Démarche souple et rapide qui glisse entre les tirs.
  - *Animation d'attente :* Genoux fléchis bas en garde ninja qui oscille doucement.
  - *Animation de marche :* Course furtive rapide penchée très bas (style course ninja cartoon).
  - *Animation d'attaque / capacité :* Petit saut accroupi en écrasant sa boule fumigène au sol.
  - *Effet visuel :* Petits anneaux de fumée violette légers sous ses pieds.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Tunique ninja indigo ajustée avec croix de sangles grises sur la poitrine et ceinture utilitaire (partagée) rouge portant deux grosses boules fumigènes violettes brillantes.
  - *Taille :* Environ 29 % de la hauteur totale, fin et agile.
  - *Couleurs :* Bleu indigo, gris sangles, rouge ceinture, violet boules fumigènes.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Silhouette basse et sombre éclairée par son bandeau rouge et ses boules violettes.
  - *Animation d'attente :* Respire calmement en garde basse.
  - *Animation de marche :* Buste penché très en avant.
  - *Animation d'attaque / capacité :* Se replie en boule puis se redresse d'un coup quand le nuage de fumée s'ouvre.
  - *Effet visuel :* Halo violet propre (pas de brouillard opaque qui cache tout l'écran).
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Manches indigo avec protège-avant-bras gris et mitaines noires ; la main droite tient une boule fumigène prête à jeter au sol, la main gauche fait un geste ninja comique.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Indigo, gris, noir, boule violette brillante.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Montre au joueur quand la prochaine boule fumigène va éclater.
  - *Animation d'attente :* Fait sauter sa boule fumigène dans sa paume.
  - *Animation de marche :* Bras tendus vers l'arrière façon course ninja humoristique !
  - *Animation d'attaque / capacité :* Claque brusquement la boule fumigène vers le sol devant ses pieds.
  - *Effet visuel :* Petite étincelle violette au claquement de la boule.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Cagoule ninja bleu indigo qui laisse voir seulement deux grands yeux asymétriques malicieux brillant en violet-blanc et un gros bandeau rouge noué sur le front.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Indigo cagoule, peau vert-gris autour des yeux, rouge bandeau, yeux clairs.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Silhouette ninja immédiatement reconnaissable même en tout petit.
  - *Animation d'attente :* Regarde vite à gauche puis à droite d'un air sournois.
  - *Animation de marche :* Tête basse fixant droit devant.
  - *Animation d'attaque / capacité :* Plisse les yeux avec un petit rire furtif dans la fumée.
  - *Effet visuel :* Reflet violet rapide dans ses yeux quand le nuage démarre.
- **5. Accessoire principal (Bandeau + Écharpe courte sur `Hat` et Boules fumigènes sur `Pelvis`) :**
  - *Aspect :* Gros bandeau ninja rouge vif avec plaque frontale chrome et deux pans courts sculptés en arrière (assez épais et courts pour bien se tenir en 3D mobile) + deux grosses boules fumigènes violettes à la ceinture.
  - *Taille :* Bandeau/pans = 14 % de la hauteur ; boules = bien visibles sur les hanches.
  - *Couleurs :* Rouge vif, chrome, violet néon.
  - *Attache :* Bandeau sur `Hat` ; boules sur `Pelvis` (ceinture partagée).
  - *Gameplay :* Donne un fort point de couleur rouge-violet qui reste toujours lisible malgré sa tenue sombre.
  - *Animation d'attente :* Les pans du bandeau ondulent doucement.
  - *Animation de marche :* Pointent franchement vers l'arrière dans la vitesse de course.
  - *Animation d'attaque / capacité :* Tournoient brièvement quand il claque sa fumigène.
  - *Effet visuel :* Discret panache violet au bout des pans du bandeau.
- **6. Trait spécial visible (Anneau de fumée violette transparent et propre) :**
  - *Aspect :* Petit cercle au sol + légères volutes cartoon violettes autour de lui (limité en taille et en opacité pour **ne jamais** cacher les plantes ni ralentir les téléphones).
  - *Taille :* Environ 1,5 case autour de lui.
  - *Couleurs :* Violet néon doux (`#B85CFF`) et lilas clair.
  - *Attache :* Autour de `Root` quand le pouvoir est actif.
  - *Gameplay :* Montre exactement la zone où les tirs directs lointains ratent partiellement.
  - *Animation d'attente :* Éteint avant le premier lancer.
  - *Animation de marche :* Avance avec lui pendant 4 secondes puis se dissipe.
  - *Animation d'attaque / capacité :* "POUF !" net au claquement de la boule.
  - *Effet visuel :* Flipbook `FB_GlitchPixel` + `FB_SparkleBubble` teintés violet clair.

#### Préparation des images & 3 Variations — Zombie Fumée Ninja
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente furtive, course ninja bras arrière, claquement fumigène, touché, mort) et vue explosée (bandeau rouge, boules fumigènes, ceinture, protège-bras, chaussures ninja).
- **Variation A (Base) — Ninja Fumée Indigo :** tenue bleu indigo, bandeau rouge, fumée violette.
- **Variation B (Secondaire) — Ninja Brume Blanc :** tenue blanc neige et gris clair, bandeau bleu cyan, fumée bleu glacier.
- **Variation C (Prestige) — Ninja Ombre Dorée :** tenue noir carbone et motifs or, bandeau magenta brillant, boules fumigènes or et violet.

---

### Zombie 14 — Zombie Poupée Gigogne (`ZombieGigogne`)

1. **Nom :** Zombie Poupée Gigogne (`ZombieGigogne`)
2. **Idée principale :** Un gros zombie tout rond en costume de poupée-tonneau qui, une fois brisé, s'ouvre en deux zombies plus petits et rapides.
3. **Rôle dans le jeu :** Tank Divisionnaire (1 gros tank → 2 petits rapides sur place).
4. **Niveau de menace / rareté :** Très Élevée (Légendaire).
5. **Élément, résistance ou faiblesse :** Neutre. Très solide avant de s'ouvrir ; ses 2 petits zombies internes sont fragiles contre les dégâts de zone et le gel.
6. **Silhouette générale :** Très rond, ventru, en forme d'œuf/poupée gigogne rigolote, avec une grosse ligne de séparation dorée au milieu du ventre.
7. **Couleurs principales :** Rouge laqué brillant (`#E82E42`), jaune or motifs (`#FFD640`), bleu cyan (`#36D4F5`), bois clair crème (`#F5DEC0`), peau olive (`#77A648`).
8. **Ce qui le rend différent :** Le Zombie Invoqueur crée 2 petits sbires *en restant en vie* à 50 % PV. Lui **se casse littéralement en deux** à sa mort pour libérer 2 petits zombies nerveux (qui réutilisent une variante simple du gabarit `ZombieMini` en version poupée) juste devant ta ligne !
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Peut surprendre une ligne qui vient juste de finir de tuer le gros modèle avec des tireurs trop lents.
   - *Point faible :* Très lent avant sa séparation ; une bonne attaque de zone élimine les deux petits dès qu'ils sortent.
   - *Plantes qui le contrent :* **`Bomba Brainrot`** (grosse explosion prête à cueillir les 2 petits), **`Maïs Popcorn`** (étourdit les deux dès la sortie), **`Rafflésia Toxique`** (nuage acide continu sur place), **`Lotus Cristal`** (ralentit et amplifie les dégâts sur les 2).
10. **Quand le joueur le rencontre :** À partir de la **Vague 11**, comme gros ennemi marquant de fin de vague.

#### Découpage en 6 parties — Zombie Poupée Gigogne
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Petites jambes courtes et trapues qui dépassent sous la coque ronde de la poupée, chaussées de baskets rouges et or chunky (baskets partagées).
  - *Taille :* Environ 28 % de la hauteur totale (effet comique gros corps / petites jambes).
  - *Couleurs :* Bois clair, baskets rouge laqué et semelles or.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Explique sa démarche lente et dandinante.
  - *Animation d'attente :* Se balance d'un côté puis de l'autre comme un culbuto !
  - *Animation de marche :* Gros dandinement gauche-droite très amusant à petits pas lourds.
  - *Animation d'attaque / capacité :* Fait un petit saut sec avant de s'ouvrir en deux à sa mort.
  - *Effet visuel :* Petits éclats dorés au sol quand il se dandine.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Énorme coque ronde vernie en bois peint façon poupée russe pop (rouge laqué, gros motifs géométriques cyan et or peints en texture) coupée nettement au milieu par un joint doré brillant.
  - *Taille :* Environ 38 % de la hauteur totale, très large et bombé.
  - *Couleurs :* Rouge laqué, joint or brillant, motifs cyan/jaune peints.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* La grosse ligne de joint au milieu annonce visuellement au joueur que ça va s'ouvrir en deux !
  - *Animation d'attente :* Le ventre tremble un tout petit peu comme si quelque chose bougeait dedans.
  - *Animation de marche :* Roule comiquement de gauche à droite en avançant.
  - *Animation d'attaque / capacité :* Donne un coup de ventre lourd contre les plantes ; à 0 PV, la coque "POP !" pour libérer les 2 petits.
  - *Effet visuel :* Éclats de bois peint cartoon et confettis dorés au moment de la séparation.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Deux petits bras ronds qui sortent par deux ouvertures cerclées d'or sur les flancs de la coque, avec des mitaines bleu cyan.
  - *Taille :* Environ 46 % de la largeur totale (courts et rigolos).
  - *Couleurs :* Peau olive, cercles or, mitaines bleu cyan.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Ajoutent de la vie et de l'humour au gros corps rond.
  - *Animation d'attente :* Agite ses petits bras sur les côtés pour garder l'équilibre.
  - *Animation de marche :* Balance les bras vite en opposition avec son gros dandinement.
  - *Animation d'attaque / capacité :* Tape à deux poings courts devant lui.
  - *Effet visuel :* Petit rond d'impact doré devant ses gants.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Visage encadré par une ouverture ronde peinte en bois clair, joues rondes peintes en rose poupée, yeux globuleux un peu louches et sourire rigolo figé-vivant.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Peau olive claire, joues roses peintes, tour bois crème.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Look de jouet géant inquiétant-drôle qui colle à 100 % à l'esprit *Vinyl Chaos Pop*.
  - *Animation d'attente :* Incline la tête de côté en clignant d'un œil.
  - *Animation de marche :* Hoche lourdement avec tout le corps rond.
  - *Animation d'attaque / capacité :* Ouvre grand les yeux juste avant de s'ouvrir en deux !
  - *Effet visuel :* Petite étincelle comique sur ses joues peintes.
- **5. Accessoire principal (Capuche/Foulard laqué sur `Hat` + Coque gigogne intégrée sur `Chest`) :**
  - *Aspect :* Grande capuche vernie rouge et or en forme de dôme de poupée gigogne avec nœud bleu cyan sur le côté, parfaitement raccord avec la coque ronde.
  - *Taille :* Environ 16 % de la hauteur totale.
  - *Couleurs :* Rouge laqué, bordure or, nœud bleu cyan.
  - *Attache :* `Hat` (coque sur `Mesh_Torso`).
  - *Gameplay :* Complète la silhouette œuf/poupée reconnaissable en une demi-seconde.
  - *Animation d'attente :* Suit souplement le balancement culbuto.
  - *Animation de marche :* Penche fort de gauche à droite.
  - *Animation d'attaque / capacité :* Saute vers le haut comme un couvercle qui s'ouvre quand il se divise !
  - *Effet visuel :* Petite étoile dorée au sommet quand le couvercle saute.
- **6. Trait spécial visible (Joint doré central qui vibre) :**
  - *Aspect :* Grosse rainure cerclée d'or brillant qui fait tout le tour du milieu du ventre.
  - *Taille :* Bande épaisse très nette sur tout le tour.
  - *Couleurs :* Or brillant et trait lumineux cyan quand sa vie descend sous 35 %.
  - *Attache :* Autour de `Spine` / `Chest`.
  - *Gameplay :* Prévient clairement le joueur qu'elle est presque prête à s'ouvrir en deux !
  - *Animation d'attente :* Ferme et propre.
  - *Animation de marche :* Scintille doucement.
  - *Animation d'attaque / capacité :* S'illumine fort sous 35 % PV puis éclate proprement à 0 PV.
  - *Effet visuel :* Flipbook `FB_CartoonImpact` + `FB_SparkleBubble` à la division.

#### Préparation des images & 3 Variations — Zombie Poupée Gigogne
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente culbuto, marche dandinante, coup de ventre, touché fissuré au joint, mort/ouverture en deux avec les 2 petits aperçus) et vue explosée (capuche vernie, demi-coque supérieure, demi-coque inférieure, nœud cyan, baskets).
- **Variation A (Base) — Gigogne Laque Rouge :** rouge laqué, motifs cyan/or, bois crème.
- **Variation B (Secondaire) — Gigogne Porcelaine Bleue :** blanc porcelaine vernie, motifs bleu cobalt et rose, nœud jaune.
- **Variation C (Prestige) — Gigogne Impériale Or & Violet :** noir laqué brillant, motifs or métallisé et violet néon, petit diadème doré sur la capuche.

---

### Zombie 15 — Zombie Titan Chantier (`ZombieTitanChantier`) — *Mini-Boss Intermédiaire*

1. **Nom :** Zombie Titan Chantier (`ZombieTitanChantier`)
2. **Idée principale :** Le chef de chantier géant armé d'un gros marteau-piqueur qui martèle le sol pour fissurer ta ligne avant et tester toute ton équipe entre deux Méga-Boss.
3. **Rôle dans le jeu :** Mini-Boss Intermédiaire (meneur blindé + secousse de ligne).
4. **Niveau de menace / rareté :** Très Élevée (Mini-Boss).
5. **Élément, résistance ou faiblesse :** Armure lourde de chantier (réduit un peu les tout petits tirs rapides sans effet). **Vulnérable à l'Acide** (`Champi Acide`, `Rafflésia Toxique`), au **Gel + Amplification** (`Lotus Cristal`) et aux **gros coups critiques** (`Dragonfruit Omega`, `Bambou Sniper`).
6. **Silhouette générale :** Très grand et très massif (`~6,2 studs`, soit `1,35×` un zombie normal — nettement plus imposant que les élites, mais clairement plus petit que le Méga-Zombie Boss `7,5 studs`), épaules carrées gigantesques, gros marteau-piqueur jaune et noir.
7. **Couleurs principales :** Jaune pelleteuse vif (`#FFB81C`), noir bandes chantier (`#1F242D`), gris acier lourd (`#667385`), orange gyrophare (`#FF5A1F`), peau olive foncée (`#557D32`).
8. **Ce qui le rend différent :** Le Méga-Zombie Boss arrive toutes les 5 vagues (V5, V10, V15) avec sa grosse barre de vie et son onde qui étourdit une plante. Ce Mini-Boss arrive sur les **vagues intermédiaires (V8, V12, V16+)** : il avance lourdement et, toutes les 6 secondes, plante son marteau-piqueur pour infliger des dégâts de zone sur les 2 cases devant lui et secouer la ligne, sans étourdir toute la rangée.
9. **Point fort, point faible et contre-stratégie :**
   - *Point fort :* Gros PV, encaisse les petits tirs et met une forte pression sur le Tank de première ligne avec son marteau-piqueur.
   - *Point faible :* Très lent, s'arrête 1,2 seconde pour forer le sol (fenêtre parfaite pour lui envoyer de gros dégâts).
   - *Plantes qui le contrent :* Combinaison d'équipe : **`Citrouille Bunker`** ou **`Noix GigaChad` + `Aloe Docteur`** devant pour tenir le choc, et **`Lotus Cristal`** (`+20 %` dégâts subis) + **`Champi Acide`** / **`Bambou Sniper`** / **`Dragonfruit Omega`** derrière pour le faire fondre !
10. **Quand le joueur le rencontre :** Aux **Vagues 8, 12, 16** (puis comme élite rare à partir de la Vague 18+).

#### Découpage en 6 parties — Zombie Titan Chantier
- **1. Jambes / pieds (`Mesh_Legs`) :**
  - *Aspect :* Gros pantalon de chantier gris-noir avec grosses plaques de genouillères jaune pelleteuse et énormes bottes blindées de chantier (base bottes partagées agrandies) à bouts acier.
  - *Taille :* Environ 34 % de la hauteur totale, jambes massives comme des piliers.
  - *Couleurs :* Gris anthracite, jaune pelleteuse, acier lourd, semelles orange.
  - *Attache :* `Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` (`Y = 0`).
  - *Gameplay :* Pas lourds qui font sentir immédiatement l'arrivée d'un Mini-Boss.
  - *Animation d'attente :* Pieds très écartés, solide comme un rocher.
  - *Animation de marche :* Pas lents, puissants et pesants, genoux lourds.
  - *Animation d'attaque / capacité :* S'ancre fort jambes fléchies pendant que tout son corps vibre sur le marteau-piqueur.
  - *Effet visuel :* Petites secousses de poussière et graviers cartoon autour des bottes.
- **2. Torse (`Mesh_Torso`) :**
  - *Aspect :* Énorme torse musclé en gilet haute-visibilité jaune pelleteuse ouvert sur un tee-shirt gris, bandes noires diagonales, ceinture à outils massive (ceinture partagée agrandie) et plaques acier sur les épaules.
  - *Taille :* Environ 34 % de la hauteur totale, très large et trapu.
  - *Couleurs :* Jaune pelleteuse, bandes noir/gris réfléchissant, acier lourd.
  - *Attache :* `Pelvis`, `Spine`, `Chest`.
  - *Gameplay :* Couleur jaune chantier impossible à rater dans toute la parcelle.
  - *Animation d'attente :* Grosse respiration lourde des épaules.
  - *Animation de marche :* Roule massivement des épaules à chaque pas.
  - *Animation d'attaque / capacité :* S'appuie de tout son poids vers le bas sur son marteau-piqueur.
  - *Effet visuel :* Vibrations rapides et étincelles orange autour des plaques d'épaule.
- **3. Bras (`Mesh_Arms`) :**
  - *Aspect :* Bras énormes avec gros gants de chantier noir et jaune tenant fermement à deux mains les poignées en T de son gros marteau-piqueur.
  - *Taille :* Environ 56 % de la largeur totale.
  - *Couleurs :* Peau olive foncée, gants jaune/noir, poignées acier.
  - *Attache :* `UpperArm.L/R`, `LowerArm.L/R`.
  - *Gameplay :* Portent l'arme iconique qui déclenche son attaque de secousse au sol.
  - *Animation d'attente :* Tient le marteau-piqueur posé au sol devant lui et le secoue d'un air menaçant.
  - *Animation de marche :* Porte le marteau-piqueur calé sur le côté/devant en avançant lourdement.
  - *Animation d'attaque / capacité :* Plante la pointe dans le sol et vibre très vite de haut en bas pendant 1 seconde !
  - *Effet visuel :* Gros éclats de pierre cartoon et onde de choc orange au bout du foret.
- **4. Tête / visage (`Mesh_Head`) :**
  - *Aspect :* Mâchoire carrée très costaude (cousin ouvrier du Méga-Boss), grosse barbe mal rasée peinte proprement en texture, sourcils épais froncés, yeux jaunes brillants et sourire de gros dur comique.
  - *Taille :* Environ 21 % de la hauteur totale.
  - *Couleurs :* Peau olive foncée, yeux jaune vif, dents ivoire, barbe gris-vert peinte.
  - *Attache :* `Neck`, `Head`.
  - *Gameplay :* Impose le respect dès son apparition tout en restant drôle et cartoon.
  - *Animation d'attente :* Hoche lentement la tête avec assurance.
  - *Animation de marche :* Regard fixé droit devant sur tes plantes.
  - *Animation d'attaque / capacité :* Serre les dents et vibre de la tête pendant le forage !
  - *Effet visuel :* Petites étincelles jaunes près de ses yeux quand il charge son coup.
- **5. Accessoire principal (Gros marteau-piqueur sur `LowerArm.L/R` + Casque de chantier à gyrophare sur `Hat`) :**
  - *Aspect :* Enorme marteau-piqueur stylisé jaune pelleteuse, noir et acier à grosse pointe grise + casque de chantier jaune blindé surmonté d'un gros gyrophare orange brillant (base casque partagée agrandie).
  - *Taille :* Marteau-piqueur = 55 % de la hauteur du Mini-Boss ; casque + gyrophare = 18 % de la hauteur.
  - *Couleurs :* Jaune pelleteuse, noir, acier chrome, orange gyrophare.
  - *Attache :* Marteau-piqueur sur `LowerArm.R` (rejoint par `LowerArm.L`) ; casque sur `Hat`.
  - *Gameplay :* Le gyrophare orange au sommet s'illumine fort 1 seconde avant la secousse au sol pour prévenir le joueur.
  - *Animation d'attente :* Le casque reste bien calé ; le marteau-piqueur repose solidement.
  - *Animation de marche :* Le gyrophare oscille haut au-dessus des autres zombies.
  - *Animation d'attaque / capacité :* Le marteau-piqueur martèle 3 coups rapides dans le sol tandis que le gyrophare flashe !
  - *Effet visuel :* Fissure lumineuse courte devant lui + anneau `VFXMesh_ShockRing` orange.
- **6. Trait spécial visible (Gyrophare orange & rayures chantier) :**
  - *Aspect :* Gros dôme de gyrophare orange vif au sommet du casque + rayures jaunes/noires épaisses sur le corps du marteau-piqueur.
  - *Taille :* Très lisible de n'importe où sur la parcelle.
  - *Couleurs :* Orange gyrophare brillant (`#FF5A1F`) et jaune/noir.
  - *Attache :* Sommet de `Hat` et corps du marteau-piqueur.
  - *Gameplay :* Sert de signal visuel clair pour son attaque spéciale et son statut de Mini-Boss.
  - *Animation d'attente :* Lueur douce.
  - *Animation de marche :* Clignotement lent régulier.
  - *Animation d'attaque / capacité :* Flash vif rapide 1 seconde avant de forer le sol.
  - *Effet visuel :* Flipbook `FB_CartoonImpact` + `FB_ShockRing` teintés orange chantier.

#### Préparation des images & 3 Variations — Zombie Titan Chantier
- **Vues à générer :** 3/4 avant, face, dos, profils gauche/droit, 3/4 arrière, dessus, poses (attente lourde sur marteau, marche pesante, forage marteau-piqueur au sol, touché, mort) et vue explosée (casque gyrophare, épaulières acier, marteau-piqueur, ceinture outils, bottes lourdes).
- **Variation A (Base) — Titan Chantier Jaune :** casque et gilet jaune pelleteuse, bandes noires, gyrophare orange.
- **Variation B (Secondaire) — Titan Démolition Rouge :** casque et gilet rouge pompier/démolition, bandes blanches, marteau-piqueur acier sombre, gyrophare bleu.
- **Variation C (Prestige) — Titan Industriel Or & Carbone :** armure noir carbone et plaques dorées, marteau-piqueur chrome et or à pointe cyan brillante, double gyrophare doré.

---

## 7. Les 3 Zombies Recommandés à Fabriquer en Premier (et Pourquoi)

Si on commence par un **premier trio** (d'abord en images complètes, puis plus tard en 3D), voici les **3 meilleurs choix** pour obtenir tout de suite un énorme gain de gameplay avec un risque technique minimal et une synergie directe avec la **Vague 1 des nouvelles plantes** (`Menthe Chill`, `Aloe Docteur`, `Bambou Sniper`, `Piment Turbo`, `Trèfle Stonks`) :

### 🥇 1. Zombie Infirmier Patch (`ZombieInfirmier` — Soigneur)
- **Pourquoi en premier :** C'est le **plus gros manque stratégique** côté zombies aujourd'hui. Aucun ennemi ne soigne ses alliés ! Dès son arrivée, le joueur doit choisir sa cible prioritaire avec **`Bambou Sniper`** ou contrer le soin avec **`Rafflésia Toxique`**.
- **Atout fabrication :** Proportions standards sur le rig 17 os, silhouette propre (blouse + sac médical + calotte), risque technique très faible, et son **harnais/sac dorsal** + sa **ceinture à poches** seront immédiatement réutilisés sur 4 à 5 autres zombies !

### 🥈 2. Zombie Catapulte Pizza (`ZombieCatapulte` — Lanceur arrière)
- **Pourquoi en premier :** Aujourd'hui, presque tous les zombies marchent bêtement jusqu'au premier mur devant eux. Un lanceur qui attaque les plantes de l'arrière force le joueur à utiliser **`Aloe Docteur`** (soin), **`Citrouille Bunker`** (protection arrière) et **`Bambou Sniper`** (tir longue portée), tout en étant hilarant et très Brainrot.
- **Atout fabrication :** Réutilise exactement le **harnais dorsal** du Zombie Infirmier avec une simple caisse-catapulte cubique propre (peu de triangles sur téléphone) et une animation de lancer facile à faire sur le rig 17 os (`Spine` + `Chest` + `LowerArm.R`).

### 🥉 3. Zombie Perche Parkour (`ZombieParkour` — Sauteur)
- **Pourquoi en premier :** Il apporte un vrai **moment "wahou !" classique PvZ** dès la Vague 6 : voir un zombie sauter par-dessus sa `Noix GigaChad` force aussitôt le joueur à réfléchir à sa ligne (poser **`Menthe Chill`** pour casser son élan, **`Banane Glissade`** devant ou **`Citrouille Bunker`**).
- **Atout fabrication :** Corps très léger (peu de triangles, vêtements simples, baskets sport réutilisables sur Roller/Fumée/Gigogne), perche simple en cylindre lisse qui se détache proprement après le saut, et contraste de silhouette parfait (grand et fin) à côté de l'Infirmier et du Catapulte.

---

## 8. Risques et Difficultés de Fabrication pour Chaque Zombie

| # | Zombie | Niveau de risque | Difficultés principales à anticiper (images, 3D, rig 17 os, téléphone) | Comment éviter le problème dès la préparation |
| :-: | :--- | :---: | :--- | :--- |
| **1** | **Zombie Infirmier Patch** | 🟢 Faible | Le tuyau entre le sac dorsal (`Chest`) et la seringue (`LowerArm.R`) peut s'étirer bizarrement quand le bras bouge. | Garder un tuyau court et épais qui longe l'épaule/le bras, ou intégrer la réserve de gel directement sur la seringue avec un embout court. |
| **2** | **Zombie Catapulte Pizza** | 🟡 Moyen | La caisse-catapulte au dos peut paraître trop grande en vue de dessus ou gêner la tête quand le torse bascule. | Garder la caisse compacte derrière les épaules (sous la hauteur du sommet du crâne au repos) et centrer le bras-cuillère proprement. |
| **3** | **Zombie Perche Parkour** | 🟡 Moyen | Une perche trop longue traverserait la plante ou les zombies devant lui sur la grille ; le saut doit rester propre en animation. | Limiter la perche à `~1,1×` la hauteur du zombie, tenue en diagonale compacte, et faire disparaître la perche dès qu'il a sauté. |
| **4** | **Zombie Bélier Frigo** | 🟡 Moyen | La porte de frigo devant le torse peut cacher son visage ou traverser ses jambes pendant la course. | Arrêter le haut de la porte sous les yeux (pour garder le regard féroce visible) et le bas au-dessus des genoux ; réutiliser le contrat exact `FrontShield`. |
| **5** | **Zombie Casserole Chef** | 🟢 Faible | La grosse marmite peut paraître flotter si elle n'est pas bien emboîtée, et les ustensiles de ceinture peuvent coûter trop de triangles. | Emboîter la marmite proprement jusqu'aux sourcils et limiter la ceinture à 2 gros accessoires simples (poêle en main + 1 louche). |
| **6** | **Zombie Baril Toxique** | 🟡 Moyen | Un baril posé sur une seule épaule peut heurter la tête (`Head`) dans les animations de marche/morsure. | Incliner légèrement la tête de repos à gauche et caler le baril bien déporté sur l'épaule droite avec des bords lisses. |
| **7** | **Zombie Frigo-Gel DJ** | 🟡 Moyen | Le canon tenu à deux mains (`LowerArm.L/R`) peut légèrement se décaler pendant la marche si les 2 bras bougent différemment. | Attacher le canon 100 % sur `LowerArm.R` et poser `LowerArm.L` en appui dessous (même astuce éprouvée que le sceptre et le bouclier). |
| **8** | **Zombie Roller Slalom** | 🟡 Moyen | 4 roues par patin (8 roues au total) peuvent vite coûter trop de triangles sur mobile ; hauteur totale relevée par les roues. | Modéliser des roues en cylindres simples (8–10 côtés) bien posées à `Y = 0` et raccourcir un tout petit peu les jambes pour garder la hauteur standard. |
| **9** | **Zombie Ruche Drones** | 🟠 Moyen-Élevé | Les alvéoles creuses en 3D + l'antenne fine + 3 modèles de mini-drones à part demandent de la rigueur sur le budget mobile. | Faire le sac-ruche en une forme hexagonale propre avec alvéoles peu profondes peintes, une antenne épaisse cartoon, et 1 seul modèle de mini-drone ultra-léger (`< 400` tris) réutilisé ×3. |
| **10** | **Zombie Aspirateur Cash** | 🟡 Moyen | Le réservoir « transparent plein de pièces » et le tuyau d'aspirateur ne doivent jamais utiliser de verre transparent lourd ni 50 pièces 3D. | Peindre les pièces d'or brillantes sur une surface opaque satinée (zéro transparence empilée) et faire un tuyau court et épais. |
| **11** | **Zombie Disco Miroir** | 🟠 Moyen-Élevé | Le panneau miroir à facettes peut devenir trop lourd si chaque carré est sculpté, et la grosse afro peut élargir trop la silhouette. | Faire un panneau lisse bombé avec les carreaux miroir peints en texture brillante (`Metalness`/`Roughness`), et garder l'afro bien proportionnée. |
| **12** | **Zombie Tambour Hype** | 🟡 Moyen | La grosse caisse devant le ventre peut gêner les cuisses en marche si elle descend trop bas, et le haut chapeau peut dépasser la caméra. | Placer le tambour au niveau poitrine/haut du ventre (jambes 100 % libres) et limiter la hauteur totale avec plume à `5,6` studs max. |
| **13** | **Zombie Fumée Ninja** | 🟡 Moyen | Une tenue trop sombre peut mal ressortir dans le cimetière ou pendant la météo sombre ; l'écran de fumée ne doit pas gêner la vue. | Garder un indigo moyen lumineux avec bandeau rouge vif et boules violet néon très contrastés, et un VFX de fumée fin et léger. |
| **14** | **Zombie Poupée Gigogne** | 🟠 Moyen-Élevé | Un corps très rond en « œuf » déforme vite le bassin (`Pelvis`) et les épaules (`UpperArm`) sur le rig 17 os si mal pondéré. | Pondérer la coque rigide surtout sur `Spine`/`Chest` (très peu de torsion interne) et garder des ouvertures nettes aux hanches/épaules pour que jambes et bras bougent librement. |
| **15** | **Zombie Titan Chantier** | 🟠 Moyen-Élevé | Grosse échelle Mini-Boss (`1,35×`) + gros marteau-piqueur tenu à deux mains + budget mobile `< 6 500` tris. | Même méthode que le Méga-Zombie Boss (`6 224` tris validés) : grosses formes propres, marteau-piqueur attaché sur `LowerArm.R`, gyrophare opaque brillant. |

---

## 9. Ordre Conseillé : Images d'Abord, Puis 3D Plus Tard

### Phase A — Génération des Images (en 4 lots propres, après ton accord)
Pour éviter les erreurs de style, de proportions ou d'échelle, on génère les images dans cet ordre précis :

1. **Lot Image 1 — Validation du style (les 3 zombies prioritaires) :**
   - `01_ZombieInfirmier` → `02_ZombieCatapulte` → `03_ZombieParkour`.
   - On commence par leurs 3 images principales (`01_principal_3q_avant.png`) + une vérification côte à côte avec nos zombies actuels (`fusion_A_vinyl_chaos_pop.png`).
   - Une fois que tu valides le style lisse cartoon propre, on génère toutes leurs vues (face, dos, profils, 3/4 arrière, dessus), poses (attente, marche, attaque/capacité, touché, mort), vue explosée et 3 variations A/B/C.
2. **Lot Image 2 — Les 4 rôles d'armure & de contre (4 à 7) :**
   - `05_ZombieChefMetal` → `04_ZombieBelier` → `06_ZombieBarilTox` → `07_ZombieCryo` + planche comparative d'échelle (`01 à 05`).
3. **Lot Image 3 — Les 4 zombies rapides, essaim & soutien (8 à 12) :**
   - `08_ZombieRoller` → `10_ZombieAspiCash` → `12_ZombieTambour` → `09_ZombieRuche` + planche comparative (`06 à 10`).
4. **Lot Image 4 — Les 4 zombies avancés & le Mini-Boss (11, 13, 14, 15) :**
   - `11_ZombieMiroir` → `13_ZombieFumee` → `14_ZombieGigogne` → `15_ZombieTitanChantier` + planche comparative (`11 à 15`, vérifiant que `Titan Chantier` est bien plus grand que les 14 autres mais plus petit que le Méga-Zombie Boss).

### Phase B — Fabrication des Modèles 3D Plus Tard (en 4 lots, 100 % isolés d'abord)
Quand toutes les images seront validées et que tu lanceras la fabrication 3D dans Blender 5.3 :

1. **Étape 0 (1 fois pour tous) — Kit d'Accessoires Réutilisables Blender :**
   - Modéliser proprement les 7 bases partagées (harnais dorsal, baskets sport, bottes lourdes, ceinture utilitaire, base bouclier/panneau frontal, base casque, monture lunettes) sur le rig canonique 17 os (`zombie_kit.py`).
2. **Lot 3D 1 — Trio Prioritaire (accompagne la Vague 1 des nouvelles plantes) :**
   - `01_ZombieInfirmier` → `02_ZombieCatapulte` → `03_ZombieParkour`.
   - Permet de tester tout de suite les 3 nouveaux comportements (soin, lancer arrière, saut) et 3 nouveaux clips Slerp réutilisables (`HealCast`, `LobThrow`, `PoleVault`).
3. **Lot 3D 2 — Blindés, Élémentaires & Pression (5, 4, 6, 7) :**
   - `05_ZombieChefMetal` → `04_ZombieBelier` → `06_ZombieBarilTox` → `07_ZombieCryo`.
   - Réutilise le contrat `FrontShield` pour la porte de frigo et la marmite arrachable, plus les flipbooks Acide/Gel déjà dans le jeu.
4. **Lot 3D 3 — Mobilité, Économie & Soutien (8, 10, 12, 9) :**
   - `08_ZombieRoller` → `10_ZombieAspiCash` → `12_ZombieTambour` → `09_ZombieRuche` (+ son mini-drone ultra-léger `< 400` tris).
5. **Lot 3D 4 — Spéciaux de Fin de Vague & Mini-Boss (11, 13, 14, 15) :**
   - `11_ZombieMiroir` → `13_ZombieFumee` → `14_ZombieGigogne` (+ sa variante miniature issue de `ZombieMini`) → `15_ZombieTitanChantier`.

---

## 9 bis. Détail Complet des Nouvelles Mécaniques de Gameplay à Créer (et Garde-Fous)

> **Principe d'architecture (anti-surcharge de `CombatEngine.luau`) :**  
> Quand le moment viendra d'intégrer ces zombies dans le jeu, leurs capacités ne devront pas être empilées dans `CombatEngine.luau`. Elles seront rangées dans un futur module dédié **`src/server/modules/ZombieAbilities.luau`** (en miroir du futur `PlantAbilities.luau` de `PLAN_05`), avec des effets visuels légers passant par les canaux déjà protégés (`UnreliableRemoteEvent`, proximité `<= 95` studs, micro-batch `0,06 s`).

### A. Ce qui existe déjà vs ce qu'il faudra créer

| Catégorie | Briques de gameplay | Zombies concernés | Travail futur côté code |
| :--- | :--- | :--- | :--- |
| **Déjà dans le jeu** | Bouclier / équipement frontal cassable (`shieldHp` + `FrontShield`) | Bélier Frigo, Casserole Chef, Disco Miroir | Réutiliser le système existant + ajouter une étiquette `isMetal = true` pour `Orchidée Aimant`. |
| **Déjà dans le jeu** | Blocage temporaire d'une plante (`stunTimer`) | Frigo-Gel DJ | Réutiliser `stunTimer` avec un visuel de givre bleu au lieu du choc Boss. |
| **Déjà dans le jeu** | Invocation de petits ennemis (`summonCount`) | Ruche Drones, Poupée Gigogne | Étendre l'invocation pour choisir la ligne (`-1 / 0 / +1`) ou se déclencher à `0 PV`. |
| **Nouveau (simple)** | Saut unique par-dessus la 1re plante (`vaulted`) | Perche Parkour | 1 saut propre vers la case derrière la 1re plante, puis retrait de la perche. |
| **Nouveau (simple)** | Soin d'un allié devant (`HealAlly`) | Infirmier Patch | Soin périodique sur le zombie devant lui sur la même ligne. |
| **Nouveau (simple)** | Projectile zombie en cloche (`ZombieLob`) | Catapulte Pizza | Arrêt en milieu de ligne + tir en arc vers la plante la plus à gauche. |
| **Nouveau (simple)** | Charge bélier cassable (`RamCharge`) | Bélier Frigo | Accélération progressive + 1 gros coup briseur de mur/bouclier. |
| **Nouveau (simple)** | État anti-soin sur plante (`antiHealTimer`) | Baril Toxique | Empêche `Aloe Docteur` de soigner la plante touchée pendant quelques secondes. |
| **Nouveau (simple)** | Changement de ligne unique (`LaneSwitch`) | Roller Slalom | 1 seul glissement propre vers une ligne voisine débloquée sous `70 %` PV. |
| **Nouveau (simple)** | Pillage d'orbes au sol (`StealOrb`) | Aspirateur Cash | Aspire 1 à 3 orbes proches, accélère et rend tout (+ bonus) à sa mort. |
| **Nouveau (simple)** | Renvoi de projectiles droits (`ReflectShot`) | Disco Miroir | Renvoie une partie des tirs droits non perforants tant que le panneau tient. |
| **Nouveau (simple)** | Aura de boost alliés (`HypeAura`) | Tambour Hype | Accélère les zombies proches sur 3 lignes (non cumulable). |
| **Nouveau (simple)** | Écran de fumée (`SmokeDodge`) & Forage 2 cases (`DrillSlam`) | Fumée Ninja, Titan Chantier | Esquive partielle des tirs droits lointains (jamais zone/mêlée) + frappe au sol 2 cases devant. |

### B. Fiche Mécanique & Garde-Fous (pour les 15 Zombies)

1. **Zombie Infirmier Patch — Soin d'allié (`HealAlly`) :**
   - *Fonctionnement :* Toutes les `4,5 s`, soigne le zombie allié le plus proche devant lui sur la même ligne (jusqu'à `~18 %` des PV max de cet allié, plafonné).
   - *Garde-fous :* Ne se soigne **jamais** lui-même ; ne soigne pas le Méga-Zombie Boss à pleine puissance (soin divisé par 3 sur Boss/Mini-Boss) ; totalement bloqué si la cible porte l'anti-soin de `Rafflésia Toxique`.
2. **Zombie Catapulte Pizza — Tir en cloche arrière (`ZombieLob`) :**
   - *Fonctionnement :* S'arrête vers les colonnes `6–7` dès qu'une plante existe sur sa ligne et lance une boîte de pizza toutes les `4,2 s` vers la plante la plus à gauche (priorité aux plantes de ferme/soutien).
   - *Garde-fous :* Temps de chargement visible (`1,0 s`) avant chaque tir ; ne détruit jamais une plante de départ en 1 coup ; si toutes les plantes sont devant lui, avance normalement.
3. **Zombie Perche Parkour — Saut unique (`PoleVault`) :**
   - *Fonctionnement :* Avance vite ; au contact de la première plante rencontrée, saute en arc (`~0,6 s`) pour atterrir juste derrière elle, lâche sa perche et passe en marche normale.
   - *Garde-fous :* **1 seul saut** par zombie ; si `Banane Glissade` le fait glisser avant la plante ou si `Menthe Chill` le ralentit fortement juste avant, son saut est annulé ; ne peut jamais sauter directement dans la maison (colonne `1` bloquée par un mur = atterrissage stoppé devant la maison).
4. **Zombie Bélier Frigo — Charge brise-bouclier (`RamCharge`) :**
   - *Fonctionnement :* Après `2,5 s` de marche libre, passe en course rapide (`×1,65` vitesse) tant qu'il porte sa porte de frigo ; son premier choc contre une plante ou un bouclier inflige de gros dégâts bonus (et brise instantanément le bouclier arrière de `Citrouille Bunker`), puis consomme sa charge.
   - *Garde-fous :* **1 seule charge** par porte ; tout recul (`Oignon Pleureur`), glissade (`Banane Glissade`), étourdissement (`Maïs Popcorn`) ou perte de porte (`Orchidée Aimant`) coupe net la charge.
5. **Zombie Casserole Chef — Blindage métallique (`MetalArmor`) :**
   - *Fonctionnement :* Tant que sa marmite (`shieldHp` métallique) est intacte, réduit de `50 %` les dégâts des projectiles Neutres.
   - *Garde-fous :* `Orchidée Aimant` retire/brise son blindage d'un seul déclenchement ; les attaques `Acide` (`Champi Acide`, `Dionée Croqueuse`, `Rafflésia Toxique`) et `Perforant` (`Bambou Sniper`) ignorent cette réduction.
6. **Zombie Baril Toxique — Boue anti-soin (`AntiHealSplash`) :**
   - *Fonctionnement :* Lorsqu'il attaque une plante (ou meurt à moins d'une case d'une plante), applique `antiHealTimer = 5 s` sur cette plante : `Aloe Docteur` ne peut plus la soigner pendant 5 secondes.
   - *Garde-fous :* Ne bloque pas les tirs ni les boucliers ; subit `+40 %` de dégâts contre l'élément **Feu** (`Bomba Brainrot`, `Piment Turbo`, `Maïs Popcorn`), et meurt sans éclabousser s'il est abattu loin.
7. **Zombie Frigo-Gel DJ — Souffle givrant (`FreezePlant`) :**
   - *Fonctionnement :* À courte portée (`<= 2` cases devant une plante), s'arrête `0,8 s` puis gèle la première plante devant lui pendant `2,5 s` (`stunTimer`), avec un délai de recharge de `6,5 s`.
   - *Garde-fous :* Immunité de `4 s` sur la plante après chaque dégel (zéro blocage infini) ; subit `+50 %` de dégâts contre l'élément **Feu**.
8. **Zombie Roller Slalom — Changement de ligne (`LaneSwitch`) :**
   - *Fonctionnement :* Une seule fois quand sa vie tombe sous `70 %`, glisse en `0,45 s` vers une ligne voisine (`row - 1` ou `row + 1`) déjà débloquée par le palier de parcelle du joueur.
   - *Garde-fous :* **1 seul changement de ligne** ; interdit d'aller sur une ligne verrouillée (`GRID.IsRowUnlocked`) ; si le joueur est au Tier 1 (lignes `2–4`), reste strictement dans `2..4`.
9. **Zombie Ruche Drones — Essaim 3 lignes (`MultiLaneSwarm`) :**
   - *Fonctionnement :* Toutes les `7 s` (max `2` fois par zombie), lâche `3` petits drones ultra-légers (1 sur sa ligne, 1 au-dessus, 1 en dessous si débloquées).
   - *Garde-fous :* Chaque mini-drone a très peu de PV (meurt en 1 coup d'`Ananas Bass` ou `Maïs Popcorn`), ne rapporte pas de double jackpot infini et est limité à **6 drones actifs max** par parcelle pour le budget mobile.
10. **Zombie Aspirateur Cash — Pilleur d'orbes (`StealOrb`) :**
    - *Fonctionnement :* Dès qu'un orbe de BrainCash traîne à moins de `1,5` case sur sa ligne, l'aspire dans son sac (jusqu'à `3` orbes max) et gagne `+25 %` de vitesse.
    - *Garde-fous :* S'il est éliminé, il rend **100 % des pièces aspirées + un bonus de +30 %** ; ne vole jamais l'argent déjà dans la banque du joueur, uniquement les orbes non ramassés au sol.
11. **Zombie Disco Miroir — Renvoi de tirs droits (`ReflectShot`) :**
    - *Fonctionnement :* Tant que son panneau miroir (`shieldHp`) tient, renvoie `1` projectile droit simple sur `2` vers la première plante devant lui (à dégâts réduits `~35 %` pour rester juste).
    - *Garde-fous :* Ne renvoie **jamais** les tirs en cloche (`Bomba Brainrot`), les ondes (`Ananas Bass`), la mêlée (`Dionée Croqueuse`), les nuages (`Rafflésia Toxique`), les tirs `Perforant` (`Bambou Sniper`) ni `Orchidée Aimant` (qui casse son cadre métal).
12. **Zombie Tambour Hype — Aura de vitesse (`HypeAura`) :**
    - *Fonctionnement :* Donne `+25 %` vitesse de marche et `+20 %` vitesse de morsure aux zombies alliés dans un rayon de `1,5` case (y compris lignes voisines).
    - *Garde-fous :* **Strictement non cumulable** (2 Tambours côte à côte donnent toujours `+25 %`, jamais `+50 %`), recalculé seulement toutes les `0,35 s` côté serveur pour garder `< 4 ms` Heartbeat sur 20 parcelles.
13. **Zombie Fumée Ninja — Camouflage partiel (`SmokeDodge`) :**
    - *Fonctionnement :* Toutes les `8 s`, pose autour de lui pendant `4 s` un nuage léger (`1,5` case) qui donne `40 %` de chance aux tirs droits tirés à plus de `3` cases de passer à côté.
    - *Garde-fous :* **0 % d'esquive** contre les tirs à courte portée (`<= 3` cases), les zones (`Bomba Brainrot`, `Rafflésia Toxique`, `Lotus Cristal`), les ondes (`Ananas Bass`, `Oignon Pleureur`) et la mêlée (`Dionée Croqueuse`).
14. **Zombie Poupée Gigogne — Division à la mort (`SplitOnDeath`) :**
    - *Fonctionnement :* À `0 PV`, sa coque s'ouvre et fait apparaître `2` petites poupées zombies rapides sur la même ligne (légèrement décalées en `X` de `±1,5` stud).
    - *Garde-fous :* Les 2 petites poupées ne se re-divisent jamais ; elles héritent des effets de zone déjà actifs au sol (flaque de `Lotus Cristal`, souffle de `Rafflésia Toxique`, peau de `Banane Glissade`).
15. **Zombie Titan Chantier — Forage Mini-Boss (`DrillSlam`) :**
    - *Fonctionnement :* Toutes les `6 s`, s'arrête `1,0 s` (gyrophare qui clignote fort) puis plante son marteau-piqueur pour infliger des dégâts de zone aux plantes sur les `2` cases devant lui (sans étourdir toute la ligne comme le Méga-Boss).
    - *Garde-fous :* Résiste légèrement aux tout petits coups bruts sans élément (`-20 %`), mais subit dégâts complets + bonus contre `Acide`, `Lotus Cristal` et coups critiques `Brainrot` ; ne déclenche pas de coffre géant de Méga-Boss mais donne un gros bonus BrainCash + chance élevée de Capsule Rare + `⚙️ Organes`.

### C. Budget Performance 20 Joueurs & Mobile (Verrouillé)
- **Zéro boucle lourde par zombie :** les auras (`Tambour Hype`, `Fumée Ninja`) et ciblages (`Infirmier`, `Aspirateur Cash`) tournent sur un rythme léger (`0,25–0,35 s`), jamais à chaque frame serveur.
- **Plafond strict sur les objets invoqués :** max `6` mini-drones par parcelle (`Zombie Ruche Drones`) pour éviter toute chute de FPS sur téléphone.
- **Zéro `Highlight` supplémentaire :** tous les signes de statut (soin, anti-soin, boost, fumée, gel) utilisent les flipbooks et anneaux déjà dans `VFXManager.luau`.

---

## 10. Ce Qui Sera Créé Après Ta Validation (Dossier Séparé Uniquement)

> [!IMPORTANT]
> **Rappel de sécurité :** Cette préparation reste **100 % isolée** dans `docs/preparation_15_zombies/`. Aucun fichier du jeu, aucun script Luau, aucun modèle existant et aucun plan officiel n'est touché.

### Fichiers créés dans le dossier isolé `docs/preparation_15_zombies/`
- **[NEW] `docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md`** : copie complète et propre de ce plan validé (tableau, 15 fiches complètes, découpage en 6 parties, top 3, risques, ordre conseillé).
- **[NEW] `docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md`** : guide détaillé des nouvelles mécaniques de gameplay à créer plus tard (ce qui existe déjà vs ce qu'il faut créer dans `ZombieAbilities.luau`, déclencheurs, durées, garde-fous anti-abus et règles perf 20 joueurs / mobile).
- **[NEW] `docs/preparation_15_zombies/PROMPTS_IMAGES_15_ZOMBIES.md`** : tous les prompts prêts à lancer pour chaque zombie (image principale 3/4 avant, face, dos, profils, 3/4 arrière, dessus, 5 poses, vue explosée des accessoires, variations A/B/C et 3 planches comparatives 5 par 5), avec la grille de contrôle qualité.
- **[NEW] `docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md`** : tableau précis des accessoires réutilisables, de leurs points d'attache sur le rig 17 os et de leurs variantes couleurs/textures.

### Vérification prévue une fois les fichiers de préparation créés
- Vérifier que **seul** le dossier `docs/preparation_15_zombies/` contient de nouveaux fichiers (zéro changement dans `src/`, `blender/`, `docs/plans/`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `SESSION_HANDOFF.md` ni dans `Jardin1212`).
- Vérifier qu'aucune mutation zombie n'apparaît dans les fiches, les mécaniques ni les prompts.
- Vérifier que les 15 zombies sont tous présents dans le tableau, les fiches, les mécaniques, les prompts, les variations A/B/C et le tableau des risques.
