# Plan de Préparation — Les 15 Prochaines Plantes de Brainrot Garden

> **Statut :** ✅ Plan validé — Dossier de préparation isolé (zéro modification du jeu actuel).  
> Aucun fichier du jeu, aucun script (`VFXManager`, `CombatEngine`, `GameConfig`, `GeneticsSystem`), aucun modèle 3D existant, aucun plan officiel (`PLAN_50_ETAPES`, `docs/plans/`, `SESSION_HANDOFF`) ni la place `Jardin1212` ne sont modifiés.  
> **Fichier compagnon pour générer les images :** [PROMPTS_IMAGES_15_PLANTES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/PROMPTS_IMAGES_15_PLANTES.md).

---

## 1. Objectif & Cadre Vérifié sur le Jeu Actuel

### Ce que le jeu possède déjà (à ne pas recopier ni casser)
Les **6 plantes actuelles** ont déjà chacune un style, une couleur et un rôle bien à elles :
- **Tournesol Skibidi** (jaune/vert, grand et fin) : produit des pièces solaires (**Ferme**).
- **Pisto-Sigma** (vert émeraude, baskets cyan/rose, tête carrée Mewing) : tire des pois droits (**Tireur**).
- **Noix GigaChad** (marron caramel, musclé, couronne d'or) : encaisse les morsures (**Défense / Tank**).
- **Cactus TungTung** (vert saguaro, casquette à l'envers, deux pistolets d'or et batte) : tire vite en double rafale avec bonus d'argent (**Cadence / Rafale**).
- **Champi Acide** (violet et vert fluo, grand chapeau, canons d'épaule) : tire de l'acide qui ronge les armures (**Acide / Zone courte**).
- **Bomba Brainrot** (rouge cerise, noir et or, mèche allumée, dynamite) : lance des bombes de feu en cloche (**Feu / Zone**).

**Manques importants repérés dans le jeu actuel :**
- Aucune des 6 plantes de départ n'est de l'élément **Gel** (ralentissement) ni de l'élément **Brainrot** par défaut.
- Il n'y a pas encore de plante **soigneuse**, pas de **poseuse de pièges**, pas de **sniper anti-bouclier**, pas de **plante aimant** qui désarme les zombies et ramasse les pièces, ni de **multiplicateur d'économie** qui renforce les plantes voisines.

### Règles immuables du système actuel (conservées à 100 %)
Toutes les 15 nouvelles plantes respectent exactement le système en place :
- **Style visuel :** cartoon propre, moderne, formes lisses et angles nets (*Mix Anguleux / Lisse*), couleurs franches et lumineuses, humour *Brainrot* accessible (accessoires pop, expressions drôles lisibles de loin).
- **Taille et poids mobile :** hauteur totale entre **4,2 et 5,6 studs** pour tenir confortablement dans une case (`7,6 × 7,6` studs), pieds posés au sol (`Y = 0`), regard tourné vers l'avant (`+X`), et moins de **4 500 triangles** par plante complète pour rester fluide sur téléphone.
- **Éléments naturels existants uniquement :** `Neutre`, `Feu`, `Gel`, `Acide`, `Brainrot`.
- **Raretés existantes uniquement :** `Commun`, `Rare`, `Epique`, `Legendaire`, `Mythique`, `Brainrot`.
- **Les 6 organes, leurs attaches et leur effet en greffe :**

| Organe | Rôle visuel dans le jeu actuel | Taille habituelle | Où il s'attache | Ce qu'il change en greffe (gène) |
| :--- | :--- | :--- | :--- | :--- |
| **`Base`** | Pieds, racines, baskets ou socle au sol | 20 à 25 % de la hauteur | Posé au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`) | **Rendement** (argent, orbes, récolte) |
| **`Stem`** | Tige, torse, tronc et dos | 25 à 35 % de la hauteur | Se pose sur `Base` (`Attach_Bottom`), porte les bras (`Attach_Limbs`), le visage (`Attach_Core`) et la collerette (`Attach_Top`) | **Vitalité** (points de vie, solidité) |
| **`Limbs`** | Bras, mains, feuilles latérales ou armes tenues | 35 à 55 % de la largeur | Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`). Peut porter `Muzzle_L`, `Muzzle_R` ou `Muzzle_Throw` | **Cadence** (vitesse de tir/récolte et style d'arme ; des bras armés prennent la priorité en hybride) |
| **`Core`** | Visage / tête principale expressive | 25 à 35 % de la hauteur | En haut de `Stem` (`Attach_Bottom` → `Stem.Attach_Core`). Porte `Muzzle_Core` devant si la bouche tire | **Dégâts** (puissance d'attaque et tir frontal) |
| **`Head`** | Pétales, collerette, cape ou épaulières autour du visage | 15 à 25 % du volume (encadre sans cacher le visage) | Sur `Stem.Attach_Top`, suit tous les mouvements du visage `Core`. Porte `Attach_Hat` en haut et `Orb_Top` | **Élément** (`Feu`, `Gel`, `Acide`, `Brainrot` ou `Neutre` + aura) |
| **`Hat`** | Chapeau, couronne, casque ou coiffe au sommet | 12 à 22 % de la hauteur | Sur le sommet de `Head` (`Attach_Bottom` → `Head.Attach_Hat`) | **Trait spécial** (Perforant, Double tir, Épines, Magnétique ou effet unique) |

> [!IMPORTANT]
> **Règle d'or pour les hybrides :**  
> Chaque `Head` encadre le visage par les côtés, l'arrière ou le cou (sans jamais masquer la face avant), et chaque `Hat` repose au sommet sans descendre sur les yeux. Ainsi, n'importe quel organe d'une nouvelle plante peut se greffer sur les 6 plantes actuelles ou sur les 14 autres sans flotter ni se traverser.

---

## 2. Organisation du Dossier Séparé & Préparation de la Création d'Images

> [!NOTE]
> Ce dossier est entièrement isolé du jeu, des scripts et du chantier VFX en cours : `docs/preparation_15_plantes/`.

### Arborescence prévue (100 % séparée du jeu et des VFX)
```text
docs/preparation_15_plantes/
├── PLAN_15_NOUVELLES_PLANTES.md        # Copie propre de ce plan complet validé
├── PROMPTS_IMAGES_15_PLANTES.md        # 15 fiches-prompts prêtes pour générer les images de concept
└── images/                             # Images de concept générées après ton accord
    ├── lot_01_prioritaires/            # Menthe Chill, Aloe Docteur, Bambou Sniper (validation style)
    ├── lot_02_plantes_04_a_09/         # Oignon, Trèfle, Dionée, Citrouille, Orchidée, Maïs
    └── lot_03_plantes_10_a_15/         # Ananas, Lotus, Banane, Rafflésia, Dragonfruit + Piment
```

### Stratégie de préparation d'images (zéro 3D pour l'instant)
Pour que toutes les images soient directement utilisables plus tard comme références de fabrication 3D :
1. **Un même cadre visuel pour les 15 plantes :** vue de trois-quarts face, personnage entier de la tête aux pieds, centré, posé sur un sol studio neutre bleu-ardoise sombre (comme les rendus de nos 6 plantes actuelles), éclairage cartoon propre qui met en valeur les volumes, zéro texte et zéro cadre sur l'image.
2. **Même famille esthétique que les 6 plantes actuelles :** style jouet cartoon moderne *Mix Anguleux / Lisse*, grandes expressions lisibles, accessoires pop/streetwear propres, pas d'effets lumineux flous qui cachent la silhouette.
3. **Validation en deux temps :**
   - **Étape A (test de style) :** générer d'abord les images des **3 plantes prioritaires** (`Menthe Chill`, `Aloe Docteur`, `Bambou Sniper`) + une planche comparative côte à côte pour vérifier que l'esprit colle parfaitement aux 6 plantes existantes.
   - **Étape B (reste du roster) :** une fois le style validé, générer les 12 autres images en lots propres (avec les 6 organes clairement identifiables sur chaque visuel).

---

## 3. Tableau Récapitulatif des 15 Nouvelles Plantes

| # | Nom de la plante | Rôle principal | Rareté | Élément | Silhouette | Couleurs clés |
| :-: | :--- | :--- | :---: | :---: | :--- | :--- |
| **1** | **Menthe Chill** | Ralentissement | Commun | Gel | Petite, rondelette, calme | Bleu glacier, menthe, blanc |
| **2** | **Aloe Docteur** | Soutien (Soin de zone) | Commun | Neutre | Moyenne, douce, arrondie | Vert d'eau, blanc, rouge soin |
| **3** | **Piment Turbo** | Cadence & Boost alliés | Commun | Feu | Petite, fine, nerveuse | Rouge piment, jaune, noir damier |
| **4** | **Bambou Sniper** | Dégâts précis (Perforant) | Rare | Neutre | Très grande, très fine | Vert jade, beige bambou, cyan |
| **5** | **Oignon Pleureur** | Ralentissement & Repoussement | Rare | Acide | Courte, très large, dodue | Crème nacrée, rose cuivré, bleu larme |
| **6** | **Trèfle Stonks** | Argent (Multiplicateur & Chance) | Rare | Neutre | Petite-moyenne, élégante | Vert émeraude, or, bleu marine |
| **7** | **Dionée Croqueuse** | Dégâts mêlée / Exécution | Rare | Acide | Large en haut, effrayante-drôle | Vert pomme, rose vif, noir clouté |
| **8** | **Citrouille Bunker** | Défense (Tank + Bouclier voisins) | Épique | Feu | Très large, lourde, basse | Orange citrouille, acier, jaune braise |
| **9** | **Orchidée Aimant** | Soutien (Aimant & Désarmement) | Épique | Brainrot | Moyenne-grande, large en U | Magenta, bleu électrique, argent |
| **10** | **Maïs Popcorn** | Cadence & Zone (Étourdissement) | Épique | Feu | Grande, rebondie, conique | Crème popcorn, jaune, rouge cinéma |
| **11** | **Ananas Bass** | Zone (Onde sonore 3 lignes) | Épique | Brainrot | Trapue, ovale, crête haute | Ambre doré, noir audio, cyan néon |
| **12** | **Lotus Cristal** | Ralentissement zone & Amplification | Légendaire | Gel | Moyenne, très ouverte, zen | Cyan cristal, bleu saphir, blanc perle |
| **13** | **Banane Glissade** | Contrôle / Piègeur | Légendaire | Neutre | Grande, courbée, espiègle | Jaune banane, crème, turquoise-corail |
| **14** | **Rafflésia Toxique** | Zone / Dégâts continus anti-soin | Mythique | Acide | Très large, basse, imposante | Bordeaux tacheté crème, vert fluo |
| **15** | **Dragonfruit Omega** | Hybride ultime (Dégâts + Argent + Boost) | Brainrot | Brainrot | Grande, royale, écailles pointues | Rose fuchsia, vert néon, blanc-noir, or |

*Répartition équilibrée : 3 Communes, 4 Rares, 4 Épiques, 2 Légendaires, 1 Mythique, 1 Brainrot • Éléments : 4 Neutre, 3 Feu, 2 Gel, 3 Acide, 3 Brainrot.*

---

## 4. Les 15 Fiches Complètes (10 Points + 6 Organes Détaillés)

---

### Plante 1 — Menthe Chill

1. **Nom :** Menthe Chill (`MentheChill`)
2. **Idée principale :** Une plante de menthe en grosse doudoune qui souffle des glaçons tranquilles pour ralentir les zombies pressés.
3. **Rôle dans le jeu :** Ralentissement (contrôle de ligne).
4. **Rareté proposée :** Commun.
5. **Élément naturel :** Gel.
6. **Silhouette générale :** Petite, rondelette, un peu tassée, air super détendu et drôle.
7. **Couleurs principales :** Bleu glacier (`#6AE6FF`), vert menthe clair (`#82F5C8`), blanc neige (`#F2FAFF`).
8. **Ce qui la rend différente :** C'est la première vraie plante de glace du jeu, avec un calme comique ("chill") qui contraste avec les plantes excitées ou agressives.
9. **Point fort / Point faible :**
   - *Point fort :* Freine nettement les Zombies Sprinters et laisse aux autres plantes le temps de tirer.
   - *Point faible :* Ses tirs font peu de dégâts seuls et elle est moins efficace sur les zombies avec la mutation Antigivre.
10. **Comment le joueur pourrait l'obtenir :** À débloquer tôt dans la Boutique permanente en BrainCash (juste après Noix GigaChad, autour de 260 $).

#### Découpage en 6 organes — Menthe Chill
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux grosses bottes de neige matelassées posées sur deux petites feuilles de menthe givrées.
  - *Taille :* Environ 22 % de la hauteur totale, bien stable et large au sol.
  - *Couleurs :* Blanc neige, semelles bleu glacier et feuilles vert menthe.
  - *Attache :* Posé au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un petit bonus de récolte et génère occasionnellement une petite pépite de glace qui rapporte des pièces.
  - *Animation d'attente :* Se dandine doucement de gauche à droite en tapant légèrement du pied.
  - *Animation d'attaque :* S'ancre bien au sol en se baissant légèrement pour encaisser le souffle.
  - *Effet visuel :* Petite brume froide discrète au ras des semelles.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Une grosse doudoune bouffante en feuilles de menthe zippée, toute ronde et confortable.
  - *Taille :* Environ 28 % de la hauteur, bien dodue.
  - *Couleurs :* Bleu glacier brillant, fermeture blanc neige et doublure vert menthe.
  - *Attache :* Se fixe sur `Base` (`Attach_Bottom`), porte les bras sur les côtés (`Attach_Limbs`), le visage en haut (`Attach_Core`) et l'écharpe (`Attach_Top`).
  - *Effet en hybride (Vitalité) :* Apporte des points de vie honnêtes et réduit légèrement la vitesse des zombies qui la mordent.
  - *Animation d'attente :* Respire calmement en se gonflant et en se balançant sans stress.
  - *Animation d'attaque :* Se penche en arrière pour inspirer, puis avance d'un coup sec en soufflant.
  - *Effet visuel :* Petits cristaux de givre qui scintillent sur les coutures quand un zombie la touche.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux petits bras en moufles épaisses ; une main tient un gobelet glacé avec paille, l'autre fait un geste tranquille.
  - *Taille :* Environ 40 % de la largeur totale, bras courts et ronds.
  - *Couleurs :* Moufles blanc neige et bleu clair, gobelet menthe et paille turquoise.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* Donne une cadence régulière et apaisée, plus rapide sur les récoltes pendant les météos fraîches.
  - *Animation d'attente :* Balance tranquillement le bras du gobelet comme s'il sirotait sa boisson.
  - *Animation d'attaque :* Écarte les deux moufles vers les côtés au moment du souffle glacé.
  - *Effet visuel :* Quelques gouttes de brume fraîche autour du gobelet.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage rond en feuille de menthe tendre, paupières mi-closes super zen, petit sourire serein et joues bleu clair.
  - *Taille :* Environ 30 % de la hauteur totale, bien lisible de loin.
  - *Couleurs :* Vert menthe clair, joues bleu glacier, bouche en O bleu profond.
  - *Attache :* En haut de `Stem` (`Attach_Bottom` → `Stem.Attach_Core`), avec sortie de tir devant la bouche (`Muzzle_Core`).
  - *Effet en hybride (Dégâts) :* Dégâts modestes mais garantit un tir frontal glacé facile à lire.
  - *Animation d'attente :* Hoche la tête doucement en rythme lent.
  - *Animation d'attaque :* Gonfle les joues en reculant puis projette la tête en avant pour souffler un glaçon.
  - *Effet visuel :* Petit cône de souffle bleu-blanc qui sort de la bouche à chaque tir.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une grosse écharpe tricotée épaisse entourée de 4 feuilles de menthe givrées formant un col ouvert autour du cou.
  - *Taille :* Environ 18 % du volume, encadre le bas et les côtés du visage sans le cacher.
  - *Couleurs :* Écharpe blanc/bleu ciel rayée, feuilles vert menthe bordées de givre blanc.
  - *Attache :* Sur `Stem.Attach_Top`, suit les mouvements du visage `Core` ; porte `Attach_Hat` au sommet et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Gel** (ralentit les zombies touchés).
  - *Animation d'attente :* Les pointes de l'écharpe et des feuilles ondulent légèrement.
  - *Animation d'attaque :* Se raidit et frissonne vers l'avant pendant le souffle.
  - *Effet visuel :* Flocons légers qui s'échappent autour du col.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un bonnet de ski à gros pompon avec un masque de ski posé sur le front.
  - *Taille :* Environ 18 % de la hauteur totale.
  - *Couleurs :* Bonnet bleu glacier rayé blanc, masque à verre bleu miroir et cadre menthe.
  - *Attache :* Au sommet de `Head` (`Attach_Bottom` → `Head.Attach_Hat`).
  - *Effet en hybride (Trait spécial) :* Prolonge un peu la durée du ralentissement ou renforce la résistance au froid.
  - *Animation d'attente :* Le bonnet suit la tête avec un léger rebond du pompon.
  - *Animation d'attaque :* Bascule légèrement vers l'avant puis reprend sa place.
  - *Effet visuel :* Petit éclat glacé sur la visière du masque au moment du tir.

*Préparation image :* Menthe Chill en entier vue 3/4 face, pose décontractée gobelet glacé en main, doudoune bleu glacier bouffante, gros bonnet + masque sur le front, expression zen mi-close, zéro texte.

---

### Plante 2 — Aloe Docteur

1. **Nom :** Aloe Docteur (`AloeDocteur`)
2. **Idée principale :** Une plante d'aloe vera infirmier qui vaporise du gel apaisant pour soigner toutes les plantes autour d'elle.
3. **Rôle dans le jeu :** Soutien (soin des plantes voisines).
4. **Rareté proposée :** Commun.
5. **Élément naturel :** Neutre.
6. **Silhouette générale :** Moyenne, douce, bien proportionnée, rassurante et propre.
7. **Couleurs principales :** Vert d'eau clair (`#5FE3A1`), blanc médical propre (`#F6FAFC`), rouge croix-soin (`#FF4E63`).
8. **Ce qui la rend différente :** Elle ne tire pas sur les zombies : elle garde tes murs (comme Noix GigaChad) et tes hybrides rares en vie beaucoup plus longtemps.
9. **Point fort / Point faible :**
   - *Point fort :* Soigne régulièrement les plantes sur les cases autour d'elle (avant, arrière, haut, bas) et réduit les dégâts des boss sur le long terme.
   - *Point faible :* Incapable de se défendre seule si aucun tireur ne la protège.
10. **Comment le joueur pourrait l'obtenir :** Boutique permanente dès le début de partie (~320 $) ou cadeau après avoir terminé une quête de défense.

#### Découpage en 6 organes — Aloe Docteur
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Des sabots blancs d'infirmier bien arrondis avec une petite collerette de feuilles d'aloe aux chevilles.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Blanc propre, semelles vert d'eau, petite bande rouge soin.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un petit bonus de récolte régulier et rend les plantes arrosées encore plus efficaces.
  - *Animation d'attente :* Petit sautillement calme et régulier, plein de bonne humeur.
  - *Animation d'attaque :* Se tasse un peu puis se relève en poussant pour diffuser le soin.
  - *Effet visuel :* Anneau lumineux vert doux qui s'élargit au ras du sol lors du soin.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Une blouse blanche courte sur un torse d'aloe vert tendre, avec une petite poche et un réservoir de gel vert dans le dos.
  - *Taille :* Environ 30 % de la hauteur totale.
  - *Couleurs :* Blanc blouse, vert d'eau clair, réservoir vert menthe brillant, badge rouge.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Donne de bons points de vie et une petite régénération lente sur elle-même.
  - *Animation d'attente :* Léger balancement confiant.
  - *Animation d'attaque :* Se redresse fièrement pendant la vague de soin.
  - *Effet visuel :* Le réservoir dorsal s'illumine en vert clair quand le soin est prêt.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras-feuilles ronds ; une main tient un gros spray de gel d'aloe, l'autre un mini-pansement souriant.
  - *Taille :* Environ 45 % de la largeur totale.
  - *Couleurs :* Vert d'eau, spray blanc à gâchette rouge, pansement beige clair.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`), avec point de diffusion (`Muzzle_L`).
  - *Effet en hybride (Cadence) :* Accélère le rythme du soin ou des récoltes sur les hybrides de soutien/ferme.
  - *Animation d'attente :* Agite doucement le spray de bas en haut.
  - *Animation d'attaque :* Tend les deux bras vers l'avant/côtés et presse le spray deux fois.
  - *Effet visuel :* Nuage de gouttelettes vert clair et petites croix de soin autour du spray.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage d'aloe lisse et souriant, grands yeux brillants bienveillants, petites joues roses et petit pansement collé sur la joue.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Vert d'eau lumineux, yeux blancs et noirs nets, joues rosées.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core` si un hybride s'en sert pour tirer.
  - *Effet en hybride (Dégâts) :* Transforme une partie de la puissance en soin bonus (très utile sur un Tank hybride).
  - *Animation d'attente :* Cligne joyeusement et incline légèrement la tête.
  - *Animation d'attaque :* Hoche la tête d'un air satisfait en souriant grand.
  - *Effet visuel :* Petite étincelle verte brillante au-dessus des joues.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une couronne ouverte de 6 feuilles charnues d'aloe arrondies derrière la nuque, formant un col en éventail, avec un stéthoscope autour du cou.
  - *Taille :* Environ 20 % du volume, complètement ouvert devant le visage.
  - *Couleurs :* Vert d'eau avec bords clair-jaune et stéthoscope blanc/gris clair.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Élément **Neutre** pur qui purifie légèrement les effets négatifs et renforce le soin.
  - *Animation d'attente :* Les feuilles respirent doucement en s'ouvrant et se refermant légèrement.
  - *Animation d'attaque :* S'écarte en éventail pour libérer l'aura de soin.
  - *Effet visuel :* Petits signes `+` verts qui montent doucement autour de la collerette.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un bandeau frontal d'infirmier avec une calotte blanche propre ornée d'une grosse croix verte/rouge cartoon.
  - *Taille :* Environ 15 % de la hauteur totale, posée bien haut.
  - *Couleurs :* Blanc pur, croix rouge vif, liseré vert d'eau.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Augmente légèrement la portée du soin ou donne un bonus de survie à la plante.
  - *Animation d'attente :* Suit délicatement le balancement de la tête.
  - *Animation d'attaque :* Petit saut joyeux vers le haut au moment de l'impulsion de soin.
  - *Effet visuel :* Flash lumineux propre sur l'insigne de la coiffe.

*Préparation image :* Aloe Docteur en entier vue 3/4 face, blouse courte blanche, feuilles d'aloe charnues derrière la tête, spray de gel en main, calotte médicale propre, sourire bienveillant, zéro texte.

---

### Plante 3 — Piment Turbo

1. **Nom :** Piment Turbo (`PimentTurbo`)
2. **Idée principale :** Un petit piment hyperactif en tenue de course qui crache des étincelles très vite et booste la vitesse de ses voisins.
3. **Rôle dans le jeu :** Cadence et soutien de vitesse (accélère les plantes juste devant et derrière lui).
4. **Rareté proposée :** Commun.
5. **Élément naturel :** Feu.
6. **Silhouette générale :** Petite, fine, élancée et nerveuse, légèrement penchée vers l'avant.
7. **Couleurs principales :** Rouge piment vif (`#FF2E2E`), jaune flamme (`#FFD428`), noir carbone et damier blanc (`#222630` / `#F8FAFC`).
8. **Ce qui la rend différente :** Très petite et surexcitée, elle sert autant à accélérer un gros tireur voisin qu'à brûler rapidement les petits zombies.
9. **Point fort / Point faible :**
   - *Point fort :* Peu chère, pousse très vite et rend les plantes lentes (comme Bomba Brainrot ou Bambou Sniper) beaucoup plus rapides.
   - *Point faible :* Très fragile si un zombie l'atteint et faible dégât par tir individuel.
10. **Comment le joueur pourrait l'obtenir :** Boutique permanente dès le début/milieu de partie (~400 $) ou récompense de série d'arrachage de mauvaises herbes.

#### Découpage en 6 organes — Piment Turbo
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux baskets de course aérodynamiques avec petits ailerons à l'arrière et semelles flammes.
  - *Taille :* Environ 22 % de la hauteur totale, appui sportif dynamique.
  - *Couleurs :* Noir carbone, bandes blanches damier, semelles jaune flamme et rouge.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Accélère légèrement le rythme des récoltes de la plante.
  - *Animation d'attente :* Piétine sur place comme un coureur prêt au départ.
  - *Animation d'attaque :* Pousse fort sur les appuis avant de rebondir.
  - *Effet visuel :* Petites étincelles orange qui jaillissent des talons.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Corps fin de piment rouge gainé d'une petite combinaison de pilote avec bande damier sur la poitrine et deux petits pots d'échappement dans le dos.
  - *Taille :* Environ 30 % de la hauteur, fin et tendu.
  - *Couleurs :* Rouge piment brillant, bande damier noir/blanc, échappements gris acier et jaune.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie légers mais réduit un peu le temps de pousse de la plante.
  - *Animation d'attente :* Vibre légèrement comme un moteur au ralenti.
  - *Animation d'attaque :* Se penche en avant d'un coup sec puis revient vite.
  - *Effet visuel :* Petites bouffées de flammes jaunes qui sortent des pots dorsaux.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras fins en gants de pilote agitant deux petits drapeaux à damier (ou poings flammes).
  - *Taille :* Environ 45 % de la largeur totale.
  - *Couleurs :* Gants jaune flamme, manchettes noires, mini-drapeaux damier noir et blanc.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* **Gros bonus de cadence** : fait tirer ou récolter n'importe quel hybride nettement plus vite !
  - *Animation d'attente :* Mouline légèrement des bras comme pour chauffer l'équipe.
  - *Animation d'attaque :* Secoue les bras très vite vers l'avant pour donner le top départ.
  - *Effet visuel :* Traînées jaune-orange rapides derrière les mains.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Tête de piment pointue et expressive, gros yeux brillants pleins d'énergie, sourcils en V déterminés et grand sourire enflammé.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Rouge piment lustré, yeux jaune vif/blanc, bouche orange brûlant.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), sortie de tir frontal `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Dégâts légers par coup mais vitesse de projectile très élevée.
  - *Animation d'attente :* Regarde nerveusement devant avec de petits à-coups vifs.
  - *Animation d'attaque :* Crache une petite boule de feu d'un coup sec de la tête.
  - *Effet visuel :* Petite gerbe d'étincelles rouge-jaune devant la bouche.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Un col en calice vert de piment à 5 pointes recourbées vers l'arrière, comme un aileron de voiture de course.
  - *Taille :* Environ 16 % du volume, profilé vers l'arrière sans jamais gêner la vue du visage.
  - *Couleurs :* Vert feuille piment vif et pointes jaune flamme.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Feu** (brûlure sur les zombies touchés).
  - *Animation d'attente :* Frémit vite dans le courant d'air.
  - *Animation d'attaque :* Se rabat légèrement vers l'arrière sous la poussée du tir.
  - *Effet visuel :* Aura de chaleur orange discrète autour du col.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un casque de course ouvert sur le visage avec bande damier centrale et queue de piment verte qui dépasse à l'arrière en flamme.
  - *Taille :* Environ 18 % de la hauteur totale.
  - *Couleurs :* Blanc et rouge vif, bande damier noire, tige verte.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Peut offrir un boost de cadence partagé ou le trait Double tir.
  - *Animation d'attente :* Tressaute au rythme du moteur.
  - *Animation d'attaque :* Bascule en avant comme un pilote qui accélère.
  - *Effet visuel :* Deux lignes de vitesse jaunes qui filent derrière le casque.

*Préparation image :* Piment Turbo en entier vue 3/4 face, petit corps rouge piment vif élancé, casque de course blanc à bande damier, pots d'échappement miniatures dans le dos, pose dynamique penchée en avant, sourire excité, zéro texte.

---

### Plante 4 — Bambou Sniper

1. **Nom :** Bambou Sniper (`BambouSniper`)
2. **Idée principale :** Une très grande tige de bambou calme qui tire de gros projectiles perforants capables de traverser les boucliers.
3. **Rôle dans le jeu :** Dégâts précis à longue portée (anti-bouclier et anti-cibles prioritaires).
4. **Rareté proposée :** Rare.
5. **Élément naturel :** Neutre.
6. **Silhouette générale :** Très grande, très fine et droite, posée et sérieuse.
7. **Couleurs principales :** Vert bambou jade (`#48B85C`), beige bois clair (`#E2C98A`), vert olive tactique (`#3A5A3E`), lentille cyan (`#44E8FF`).
8. **Ce qui la rend différente :** C'est la plante la plus élancée du jardin et la spécialiste des tirs lourds qui transpercent le Zombie Bouclier et visent les zombies dangereux en arrière-ligne (Invoqueur, Trésor).
9. **Point fort / Point faible :**
   - *Point fort :* Dégâts très élevés sur une cible unique et perce le bouclier frontal sans ralentir.
   - *Point faible :* Cadence de tir lente : se fait facilement déborder par une foule de petits zombies sans aide.
10. **Comment le joueur pourrait l'obtenir :** Boutique permanente dès le Palier 3 de parcelle (~650 $) ou dans une Capsule Graine Rare.

#### Découpage en 6 organes — Bambou Sniper
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Trois grosses racines de bambou stables en trépied chaussées de bottines tactiques vert olive.
  - *Taille :* Environ 20 % de la hauteur totale, base en trépied bien ancrée.
  - *Couleurs :* Vert olive foncé, beige bambou, semelles gris ardoise.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un petit bonus d'argent quand la plante élimine un zombie élite ou un Boss.
  - *Animation d'attente :* Reste très stable, avec une toute petite flexion calme.
  - *Animation d'attaque :* Se cale solidement dans le sol pour absorber le gros recul du tir.
  - *Effet visuel :* Petit rond de poussière au sol au moment du tir.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Long tronc de bambou à deux gros nœuds marqués, ceinturé d'un gilet tactique léger et d'un carquois de pousses-fléchettes dans le dos.
  - *Taille :* Environ 35 % de la hauteur totale, fin mais assez solide pour porter n'importe quel autre organe.
  - *Couleurs :* Vert bambou jade, anneaux beige clair, gilet olive.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie moyens, offre une posture haute qui donne de la prestance à l'hybride.
  - *Animation d'attente :* Oscille très doucement comme un bambou dans une brise légère.
  - *Animation d'attaque :* Se courbe franchement vers l'arrière sous le recul puis se redresse net.
  - *Effet visuel :* Petites feuilles qui vibrent autour des nœuds.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux longs bras fins en tige de bambou tenant un long tube-sarbacane de bambou avec lunette de visée cyan sur le dessus.
  - *Taille :* Environ 55 % de l'envergure avant-arrière (canon long dirigé vers `+X`), épaisseur légère.
  - *Couleurs :* Bambou vert jade et beige, sangles marron, lentille cyan brillante.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec sortie de tir dédiée au bout du tube (`Muzzle_R`). *En hybride, ce bras armé prend la priorité de tir.*
  - *Effet en hybride (Cadence) :* Cadence lente mais projette des tirs ultra-rapides à longue portée.
  - *Animation d'attente :* Maintient le tube en joue avec une respiration lente et calme.
  - *Animation d'attaque :* Fort recul du tube vers l'arrière suivi d'un petit geste de rechargement propre.
  - *Effet visuel :* Flash net et fin rayon de sillage clair au bout du canon.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Segment de bambou expressif avec un œil fermé qui vise, l'autre œil grand ouvert sous un sourcil sérieux, et un petit brin d'herbe au coin de la bouche.
  - *Taille :* Environ 24 % de la hauteur totale.
  - *Couleurs :* Vert bambou frais, blanc yeux net, brin vert clair.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core` en secours.
  - *Effet en hybride (Dégâts) :* **Gros bonus de dégâts** par tir sur n'importe quel hybride.
  - *Animation d'attente :* Plisse légèrement l'œil et guette calmement la ligne.
  - *Animation d'attaque :* Se bloque concentré puis recule sec à l'impact du tir.
  - *Effet visuel :* Petit reflet brillant sur l'œil qui vise juste avant de tirer.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une petite cape-écharpe de feuilles de bambou en camouflage léger drapée sur les épaules et l'arrière du cou.
  - *Taille :* Environ 16 % du volume, reste derrière et sur les côtés pour ne jamais boucher la visée.
  - *Couleurs :* Vert feuille jade et vert forêt.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Élément **Neutre** renforcé (ignore une partie de l'armure / Carapace des zombies).
  - *Animation d'attente :* Bruisse doucement dans le vent.
  - *Animation d'attaque :* Souffle vers l'arrière sous le recul du tir.
  - *Effet visuel :* Deux petites feuilles légères qui s'envolent lors d'un tir critique.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un chapeau conique en paille de bambou tressée incliné avec un viseur optique rabattable sur le côté.
  - *Taille :* Environ 18 % de la hauteur totale, large mais fin.
  - *Couleurs :* Beige paille dorée, cordon rouge foncé, viseur gris sombre et lentille cyan.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Perforant** (traverse 2 zombies et perce les boucliers).
  - *Animation d'attente :* Reste calme et droit, léger balancement lent.
  - *Animation d'attaque :* Se soulève d'un petit cran au recul puis retombe bien droit.
  - *Effet visuel :* Lueur cyan rapide sur le viseur au moment du verrouillage.

*Préparation image :* Bambou Sniper en entier vue 3/4 face, silhouette grande et fine en bambou jade, chapeau conique en paille avec petit viseur cyan, long tube-sarbacane en bambou tenu à deux mains, œil qui vise avec brin d'herbe à la bouche, zéro texte.

---

### Plante 5 — Oignon Pleureur

1. **Nom :** Oignon Pleureur (`OignonPleureur`)
2. **Idée principale :** Un gros oignon ultra-dramatique qui lâche des bouffées lacrymogènes pour repousser et affaiblir les zombies trop proches.
3. **Rôle dans le jeu :** Ralentissement et repoussement à courte portée (contrôle de mêlée).
4. **Rareté proposée :** Rare.
5. **Élément naturel :** Acide.
6. **Silhouette générale :** Courte, très large et dodue en forme de bulbe, comique et théâtrale.
7. **Couleurs principales :** Blanc crème nacré (`#FFF1DA`), pelure rose-cuivré (`#D96B78`), vert jeune pousse (`#7CE052`), bleu larme clair (`#72DCFF`).
8. **Ce qui la rend différente :** Au lieu d'attendre de se faire manger comme un tank classique, elle repousse les zombies qui approchent et fait baisser leurs dégâts de morsure.
9. **Point fort / Point faible :**
   - *Point fort :* Excellent contre les groupes serrés de Mini-Zombies et de Sprinters collés à la ligne avant.
   - *Point faible :* Portée très courte (2 cases devant elle) et dégâts modérés contre les Boss qui résistent au repoussement.
10. **Comment le joueur pourrait l'obtenir :** Boutique permanente (~720 $) ou récompense de quêtes journalières.

#### Découpage en 6 organes — Oignon Pleureur
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Une touffe épaisse de petites racines blanches d'oignon en jupe ronde posée sur deux chaussons confortables rose-cuivré.
  - *Taille :* Environ 20 % de la hauteur totale, assise très large.
  - *Couleurs :* Blanc crème, chaussons rose-cuivré doux.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le bulbe en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un bonus de pièces chaque fois que la plante repousse ou ralentit plusieurs zombies.
  - *Animation d'attente :* Tremblote légèrement comme s'il reniflait d'émotion.
  - *Animation d'attaque :* Écarte les appuis en gonflant avant la grosse bouffée.
  - *Effet visuel :* Petite flaque de larmes brillante qui apparaît brièvement autour des pieds.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Gros bulbe d'oignon bien rond avec couches de pelures finement dessinées, comme un manteau bouffant qui s'entrouvre.
  - *Taille :* Environ 32 % de la hauteur totale, très large.
  - *Couleurs :* Pelure rose-cuivré à reflets pêche, intérieur crème nacré.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Bonne vitalité (peaux multiples) : résiste bien en première ligne.
  - *Animation d'attente :* Se gonfle et se dégonfle en gros soupirs exagérés.
  - *Animation d'attaque :* Se gonfle au maximum puis se contracte brusquement pour expulser le gaz.
  - *Effet visuel :* Anneau de vapeur jaune-vert pâle qui s'échappe entre les couches de pelure.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux petits bras ronds tenant un grand mouchoir blanc dans une main et un flacon de vapeur d'oignon dans l'autre.
  - *Taille :* Environ 45 % de la largeur totale.
  - *Couleurs :* Crème nacré, mouchoir blanc bordé bleu ciel, flacon vert acide doux.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* Rythme de pulsations régulier qui relâche plus vite les effets de zone courte.
  - *Animation d'attente :* Tamponne doucement le coin de l'œil avec son mouchoir.
  - *Animation d'attaque :* Ouvre grand les deux bras sur les côtés en projetant la vague de vapeur.
  - *Effet visuel :* Petites gouttes de larmes projetées par le mouchoir.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Gros visage crème d'oignon avec d'immenses yeux brillants mouillés de larmes, sourcils tristes ultra-exagérés et bouche grande ouverte qui gémit.
  - *Taille :* Environ 30 % de la hauteur totale, super expressif et drôle.
  - *Couleurs :* Blanc crème nacré, grosses larmes bleu ciel, joues rosées, bouche sombre.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), sortie de souffle frontal `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Ajoute un petit effet de recul et d'affaiblissement aux attaques de la plante.
  - *Animation d'attente :* Tremble doucement en faisant la moue.
  - *Animation d'attaque :* Ouvre grand la bouche pour lâcher un gros sanglot-nuage vers l'avant.
  - *Effet visuel :* Bouffée nuageuse vert-jaune acide mêlée à des gouttes bleues.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Deux grandes écailles de pelure d'oignon entrouvertes en col relevé autour du visage, laissant passer une aura de vapeur.
  - *Taille :* Environ 18 % du volume, encadre joliment les joues et le dos.
  - *Couleurs :* Rose-cuivré à l'extérieur, crème nacré à l'intérieur.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Acide** (ronge les carapaces et réduit les dégâts ennemis).
  - *Animation d'attente :* S'entrouvre doucement à chaque soupir.
  - *Animation d'attaque :* S'écarte en grand comme une fleur qui éternue.
  - *Effet visuel :* Brume piquante vert pâle qui s'enroule autour du col.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une grosse touffe de tiges vertes d'oignon nouées comme une coiffure ébouriffée, avec un petit bandeau de sueur bleu.
  - *Taille :* Environ 20 % de la hauteur totale.
  - *Couleurs :* Vert jeune pousse frais et bandeau bleu larme.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Peut ajouter le trait **Épines** (pique les yeux des zombies qui mordent la plante).
  - *Animation d'attente :* Les tiges vertes retombent et rebondissent mollement.
  - *Animation d'attaque :* Se dressent d'un coup comme un cheveu sur la tête lors de la bouffée.
  - *Effet visuel :* Petites gouttelettes d'eau qui jaillissent du sommet.

*Préparation image :* Oignon Pleureur en entier vue 3/4 face, gros bulbe dodu crème et rose-cuivré, immenses yeux brillants pleins de larmes bleues comiques, petit mouchoir blanc en main, touffe de tiges vertes ébouriffées sur la tête, zéro texte.

---

### Plante 6 — Trèfle Stonks

1. **Nom :** Trèfle Stonks (`TrefleStonks`)
2. **Idée principale :** Un trèfle à 4 feuilles banquier en mini-costume qui fait grimper la valeur des pièces et la chance de Récolte Dorée sur sa ligne.
3. **Rôle dans le jeu :** Argent (multiplicateur de gains et chance pour les plantes voisines).
4. **Rareté proposée :** Rare.
5. **Élément naturel :** Neutre.
6. **Silhouette générale :** Petite à moyenne, élégante, propre et malicieuse, avec une grande collerette en trèfle à 4 feuilles.
7. **Couleurs principales :** Vert émeraude brillant (`#20C96A`), or pièce (`#FFD438`), bleu marine costume (`#233352`), rouge cravate (`#F04654`).
8. **Ce qui la rend différente :** Au lieu de produire simplement des orbes toute seule comme Tournesol Skibidi, elle rapporte surtout quand on la place intelligemment à côté des plantes qui éliminent des zombies ou produisent déjà de l'argent.
9. **Point fort / Point faible :**
   - *Point fort :* Booste les gains d'argent des éliminations sur sa ligne et augmente la chance de Récolte Dorée (`×2 $`) des plantes voisines.
   - *Point faible :* Aucune attaque de base et peu rentable si elle est posée seule sur une ligne vide.
10. **Comment le joueur pourrait l'obtenir :** Boutique permanente (~780 $) ou récompense du Calendrier 7 jours / Succès de ferme.

#### Découpage en 6 organes — Trèfle Stonks
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux chaussures vernies de banquier bien lustrées avec petite boucle dorée, posées sur un mini-tapis de pièces d'or plates.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Bleu marine foncé brillant, boucles et pièces or jaune.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le torse en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* **Gros bonus de rendement** : augmente les pièces reçues à chaque récolte et la chance de Récolte Dorée.
  - *Animation d'attente :* Bat fièrement la mesure du talon comme un patron ravi.
  - *Animation d'attaque :* Petit saut enthousiaste qui fait tinter les pièces au sol.
  - *Effet visuel :* Petites étoiles dorées qui brillent autour des semelles.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Une petite veste de costume bleu marine parfaitement taillée avec chemise blanche, cravate rouge qui pointe vers le haut ("flèche stonks") et bouton doré.
  - *Taille :* Environ 30 % de la hauteur totale, svelte et propre.
  - *Couleurs :* Bleu marine, blanc chemise, rouge vif cravate, boutons or.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Vitalité modeste mais réduit légèrement le coût de plantation de la graine hybride.
  - *Animation d'attente :* Se redresse fièrement en bombant le torse.
  - *Animation d'attaque :* Fait un petit mouvement vif vers le haut comme une courbe qui monte.
  - *Effet visuel :* Léger reflet doré sur les boutons de la veste.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux manches de costume ; une main tient une mallette dorée bien fermée, l'autre pointe fièrement vers le ciel avec le pouce levé.
  - *Taille :* Environ 44 % de la largeur totale.
  - *Couleurs :* Bleu marine manches, feuilles-mains vert émeraude, mallette or brillant.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* Accélère légèrement le rythme des récoltes et des bonus d'argent.
  - *Animation d'attente :* Balance la mallette d'un air confiant.
  - *Animation d'attaque :* Lève la mallette bien haut pour déclencher la pluie de bonus dorés.
  - *Effet visuel :* Quelques mini-pièces d'or qui voltigent autour de la mallette.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage vert émeraude malin et souriant, sourcils joueurs, yeux brillants en forme de petites étoiles dorées et grand sourire confiant.
  - *Taille :* Environ 26 % de la hauteur totale.
  - *Couleurs :* Vert émeraude clair, reflets dorés dans les yeux, dents blanches.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core` en secours.
  - *Effet en hybride (Dégâts) :* Ajoute un petit bonus de pièces à chaque zombie éliminé par la plante.
  - *Animation d'attente :* Fait un clin d'œil tranquille en inclinant la tête.
  - *Animation d'attaque :* Grand sourire fier en regardant vers le haut.
  - *Effet visuel :* Petite étincelle dorée qui scintille devant son sourire.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Quatre grandes feuilles de trèfle en forme de cœur disposées en croix derrière le visage comme un grand col porte-bonheur.
  - *Taille :* Environ 24 % du volume, large mais plat derrière le visage pour ne jamais cacher un autre `Core` en hybride.
  - *Couleurs :* Vert émeraude lumineux bordé d'un fin liseré doré.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Élément **Neutre** chanceux : augmente les chances de coup critique ou de bonus doré.
  - *Animation d'attente :* Les 4 feuilles tournent très légèrement et brillent doucement.
  - *Animation d'attaque :* Fait une petite impulsion rotative rapide qui projette l'orbe par `Orb_Top`.
  - *Effet visuel :* Halo doré discret et pluie légère de paillettes vertes et or.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un chapeau haut-de-forme miniature bleu marine avec ruban doré et petite flèche verte qui monte sur le côté.
  - *Taille :* Environ 20 % de la hauteur totale.
  - *Couleurs :* Bleu marine, ruban or brillant, petite flèche vert fluo.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Magnétique** (attire les orbes et pièces autour de la plante).
  - *Animation d'attente :* Incliné avec style, suit calmement la tête.
  - *Animation d'attaque :* Se soulève légèrement comme pour saluer puis retombe pile en place.
  - *Effet visuel :* Petite flèche verte lumineuse et étincelle d'or qui montent du chapeau.

*Préparation image :* Trèfle Stonks en entier vue 3/4 face, 4 grandes feuilles de trèfle émeraude bordées d'or autour du visage malicieux, petit costume bleu marine à cravate rouge, mallette dorée en main, chapeau haut-de-forme mini, zéro texte.

---

### Plante 7 — Dionée Croqueuse

1. **Nom :** Dionée Croqueuse (`DioneeCroqueuse`)
2. **Idée principale :** Une plante carnivore punk à énorme mâchoire qui croque d'un coup un zombie proche pour briser son armure.
3. **Rôle dans le jeu :** Dégâts lourds de mêlée / exécution courte portée (anti-cônes).
4. **Rareté proposée :** Rare.
5. **Élément naturel :** Acide.
6. **Silhouette générale :** Large en haut (très grosse mâchoire), trapue, un peu effrayante mais drôle façon cartoon punk.
7. **Couleurs principales :** Vert pomme saturé (`#68D836`), rose-rouge intérieur bouche (`#FF3668`), dents crème (`#FFF7E6`), noir et clous argentés (`#272B36` / `#D6E0EB`).
8. **Ce qui la rend différente :** C'est la seule plante qui attaque en mordant très fort au corps à corps (1 à 2 cases devant) : elle détruit vite les Zombies Cônes, mais elle doit mâcher quelques secondes après chaque bouchée.
9. **Point fort / Point faible :**
   - *Point fort :* Dégâts gigantesques en un seul coup sur les zombies blindés (Cône, Cône ×3, Carapace).
   - *Point faible :* Portée très courte et courte pause vulnérable pendant qu'elle digère son repas.
10. **Comment le joueur pourrait l'obtenir :** Capsule Graine Rare (drop sur zombies élites / Zombie Trésor) ou déblocage Boutique (~880 $).

#### Découpage en 6 organes — Dionée Croqueuse
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux grosses bottes punk noires à semelles épaisses vert acide et lacets rose vif.
  - *Taille :* Environ 22 % de la hauteur totale, appui large et féroce.
  - *Couleurs :* Noir mat, semelles vert acide, lacets rose-rouge.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un bonus de BrainCash quand la plante achève un zombie au corps à corps.
  - *Animation d'attente :* Gratte nerveusement le sol d'un pied comme un chien affamé.
  - *Animation d'attaque :* Prend appui fort vers l'avant pour accompagner la morsure.
  - *Effet visuel :* Petites mottes de terre et gouttes vertes qui giclent sous les bottes.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Tige épaisse et musclée gainée d'une petite veste sans manches noire avec un gros collier à clous argentés au cou.
  - *Taille :* Environ 28 % de la hauteur totale, trapue et souple.
  - *Couleurs :* Vert pomme, veste noire, clous gris argent brillant.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie solides pour tenir en première ou deuxième colonne.
  - *Animation d'attente :* Se balance d'avant en arrière, prête à bondir.
  - *Animation d'attaque :* Se tend brusquement vers l'avant (`+X`) puis se rétracte pour mâcher.
  - *Effet visuel :* Petit éclat acide autour du collier à clous.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux feuilles-bras épaisses terminées par des mitaines noires cloutées et de petits pics verts sur les avant-bras.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Vert pomme, mitaines noires, pics crème et argent.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* Réduit le temps de récupération entre deux gros coups ou tirs lourds.
  - *Animation d'attente :* Serre les poings et les frotte d'impatience.
  - *Animation d'attaque :* Ouvre les bras en grand pour attraper la cible puis les ramène au ventre en mâchant.
  - *Effet visuel :* Traits d'action cartoon rose/vert sur les côtés lors du coup.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Enorme tête-mâchoire de plante carnivore à gros cils-dents blancs arrondis, intérieur rose vif, langue gourmande et deux petits yeux malicieux posés juste au-dessus de la mâchoire.
  - *Taille :* Environ 34 % de la hauteur totale, pièce maîtresse de la plante.
  - *Couleurs :* Extérieur vert pomme, intérieur rose-rouge vif, dents blanches épaisses, yeux jaunes.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), point d'impact frontal `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* **Très gros dégâts** à l'impact, redoutable greffée sur un corps résistant !
  - *Animation d'attente :* Claque doucement des dents en ouvrant et refermant un peu la bouche.
  - *Animation d'attaque :* Ouvre la mâchoire très grand, claque d'un coup sec vers l'avant, puis mâche deux fois.
  - *Effet visuel :* Gros flash de crocs cartoon et projections de gouttes acides vert fluo.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une collerette crantée de 6 grosses feuilles pointues vert foncé bordées de rose derrière la mâchoire, comme une crinière sauvage.
  - *Taille :* Environ 18 % du volume, reste à l'arrière et sur les flancs pour laisser toute la place au visage.
  - *Couleurs :* Vert feuille foncé, pointes rose-rouge.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Acide** (dissout les cônes et les carapaces).
  - *Animation d'attente :* Les pointes frissonnent légèrement.
  - *Animation d'attaque :* Se hérisse vers l'extérieur au moment de mordre.
  - *Effet visuel :* Petites bulles acides vertes qui pétillent autour de la collerette.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une crête punk épaisse composée de 4 grosses feuilles-pics rose-rouge et vertes alignées sur le sommet du crâne.
  - *Taille :* Environ 16 % de la hauteur totale.
  - *Couleurs :* Rose-rouge punk à base vert pomme.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Épines** (blesse tout zombie qui tente de la mordre pendant qu'elle mâche).
  - *Animation d'attente :* Vibre légèrement au rythme de la tête.
  - *Animation d'attaque :* Plonge vers l'avant avec la mâchoire puis rebondit fièrement.
  - *Effet visuel :* Petite étincelle rose sur les pointes de la crête.

*Préparation image :* Dionée Croqueuse en entier vue 3/4 face, énorme tête-mâchoire verte à dents cartoon blanches et intérieur rose, crête punk rose sur le dessus, veste noire et collier à clous argentés, bottes punk, air gourmand et espiègle, zéro texte.

---

### Plante 8 — Citrouille Bunker

1. **Nom :** Citrouille Bunker (`CitrouilleBunker`)
2. **Idée principale :** Une grosse citrouille blindée comme un petit char d'assaut qui protège aussi la plante placée juste derrière elle.
3. **Rôle dans le jeu :** Défense (tank blindé + bouclier de protection pour sa voisine arrière).
4. **Rareté proposée :** Épique.
5. **Élément naturel :** Feu.
6. **Silhouette générale :** Très large, lourde, basse et massive, solide comme un fort.
7. **Couleurs principales :** Orange citrouille riche (`#FF7B1C`), acier gris foncé (`#3F4858`), jaune braise (`#FFE048`), vert tige sombre (`#3B6B28`).
8. **Ce qui la rend différente :** Noix GigaChad protège seulement sa propre case ; Citrouille Bunker donne en plus un mini-bouclier absorbant à la plante derrière elle et lâche une petite vague de feu quand elle subit de gros coups.
9. **Point fort / Point faible :**
   - *Point fort :* Sauve les plantes fragiles placées derrière elle contre les Sauteurs et les ondes du Boss.
   - *Point faible :* Coûte cher à planter et pousse plus lentement qu'une Noix GigaChad classique.
10. **Comment le joueur pourrait l'obtenir :** Boutique stock tournant (offre Épique) ou coffre de victoire sur le Méga-Zombie Boss (Vague 5+).

#### Découpage en 6 organes — Citrouille Bunker
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux grosses bottes-chenilles blindées en acier riveté posées bien à plat avec semelles crantées.
  - *Taille :* Environ 22 % de la hauteur totale, empreinte large et lourde.
  - *Couleurs :* Acier gris foncé, rivets argent, bandes orange citrouille.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le corps en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un petit remboursement d'argent si la plante encaisse jusqu'à se briser.
  - *Animation d'attente :* Quasi immobile, très lourd, juste une légère pression sur le sol.
  - *Animation d'attaque :* Frappe fermement du pied pour déclencher son onde de protection.
  - *Effet visuel :* Cercle d'étincelles orange autour de la base quand le bouclier se recharge.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Énorme corps de citrouille côtelé renforcé par une ceinture d'acier rivetée et un cœur de braise visible par une petite grille avant.
  - *Taille :* Environ 32 % de la hauteur totale, très large.
  - *Couleurs :* Orange citrouille profond, plaques acier foncé, lueur jaune braise.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* **Énorme bonus de points de vie** et résistance aux dégâts explosifs / de zone.
  - *Animation d'attente :* Respiration lourde et lente, la lueur interne palpite doucement.
  - *Animation d'attaque :* Se tasse puis gonfle d'un coup pour relâcher un souffle chaud.
  - *Effet visuel :* Halo chaud jaune-orange qui pulse derrière la grille pectorale.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux gros bras blindés portant chacun un demi-bouclier incurvé en acier et écorce de citrouille devant les flancs.
  - *Taille :* Environ 52 % de la largeur totale, épais et compacts.
  - *Couleurs :* Acier gris foncé, renforts orange citrouille et bord jaune braise.
  - *Attache :* Sur les côtés de `Stem` (`Attach_Center` → `Stem.Attach_Limbs`).
  - *Effet en hybride (Cadence) :* Réduit légèrement la vitesse de tir mais déclenche régulièrement une petite impulsion défensive.
  - *Animation d'attente :* Maintient les deux boucliers bien en garde devant lui.
  - *Animation d'attaque :* Entrechoque les deux boucliers vers l'avant pour repousser les braises.
  - *Effet visuel :* Arc lumineux orange qui claque devant les boucliers.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Tête de citrouille sculptée style chevalier cartoon : yeux en triangle lumineux jaune braise, sourcils en acier, sourire large cranté et déterminé.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Orange citrouille intense, yeux et bouche jaune braise brillant.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), point frontal `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Inflige des dégâts de riposte brûlants aux zombies collés à elle.
  - *Animation d'attente :* Regarde calmement droit devant avec une lueur régulière.
  - *Animation d'attaque :* Secoue la tête en grognant et libère un flash brûlant.
  - *Effet visuel :* Flammes courtes qui clignotent dans les yeux et la bouche.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Deux grosses épaulières en acier riveté et feuilles de citrouille épaisses formant un rempart autour du cou et du dos.
  - *Taille :* Environ 20 % du volume, protège les côtés et l'arrière sans masquer le visage.
  - *Couleurs :* Acier gris, bords orange, feuilles vert foncé.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Feu** (brûle les zombies qui frappent ou sont touchés).
  - *Animation d'attente :* Reste massif et immobile, vibre à peine.
  - *Animation d'attaque :* Se referme d'un cran vers l'avant comme une armure qui se verrouille.
  - *Effet visuel :* Petites braises qui montent doucement des épaulières.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un casque de chevalier-bunker en acier ouvert devant le visage, traversé au sommet par la grosse queue vrillée verte de la citrouille.
  - *Taille :* Environ 18 % de la hauteur totale.
  - *Couleurs :* Acier foncé, bande jaune braise, queue vert foncé.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Épines** (renvoie des dégâts brûlants à chaque morsure).
  - *Animation d'attente :* Suit le lent mouvement lourd de la tête.
  - *Animation d'attaque :* Hoche sec vers l'avant au moment du choc des boucliers.
  - *Effet visuel :* Petite étincelle dorée au bout de la queue de citrouille.

*Préparation image :* Citrouille Bunker en entier vue 3/4 face, grosse silhouette large et lourde de citrouille orange blindée en acier gris foncé, yeux triangles jaune lumineux, deux demi-boucliers aux bras, casque acier avec grosse queue verte au sommet, zéro texte.

---

### Plante 9 — Orchidée Aimant

1. **Nom :** Orchidée Aimant (`OrchideeAimant`)
2. **Idée principale :** Une orchidée high-tech qui attire tous les orbes de sa zone et arrache à distance les boucliers et casques métalliques des zombies.
3. **Rôle dans le jeu :** Soutien utilitaire (aimant à pièces + désarmement des zombies blindés).
4. **Rareté proposée :** Épique.
5. **Élément naturel :** Brainrot.
6. **Silhouette générale :** Moyenne à grande, élégante mais large au niveau des pétales en forme d'aimant, look futuriste pop.
7. **Couleurs principales :** Magenta néon (`#E645FF`), bleu électrique (`#38B6FF`), argent brossé (`#CFD9E6`), rouge et bleu pôles d'aimant (`#FF4455` / `#2E8BFF`).
8. **Ce qui la rend différente :** C'est la seule plante capable de désarmer un Zombie Bouclier, un Zombie Cône ×3 ou une Carapace à distance tout en aspirant automatiquement les pièces pour le joueur.
9. **Point fort / Point faible :**
   - *Point fort :* Rend les vagues bourrées d'armures et de boucliers beaucoup plus faciles et évite de perdre les orbes au sol.
   - *Point faible :* Faibles dégâts directs et temps de recharge de quelques secondes après avoir arraché un bouclier lourd.
10. **Comment le joueur pourrait l'obtenir :** Capsules de Zombie Bouclier / Boss ou Boutique stock tournant Épique.

#### Découpage en 6 organes — Orchidée Aimant
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Un socle de racines élégantes posées sur deux baskets chrome argenté avec anneau bleu magnétique sous la semelle.
  - *Taille :* Environ 22 % de la hauteur totale.
  - *Couleurs :* Argent brossé, semelles bleu électrique, touches magenta.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Aspire automatiquement les pièces proches et donne un petit bonus sur chaque orbe ramassé.
  - *Animation d'attente :* Léger balancement fluide et propre.
  - *Animation d'attaque :* S'ancre bien au sol pendant qu'elle tire l'objet métallique vers elle.
  - *Effet visuel :* Onde concentrique bleue et magenta qui se referme vers ses pieds.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Tige fine mais solide gainée d'anneaux argentés comme une bobine magnétique avec un noyau violet au centre.
  - *Taille :* Environ 30 % de la hauteur totale.
  - *Couleurs :* Argent brossé, magenta néon, bande bleu électrique.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie standards avec petite protection contre les effets glitch.
  - *Animation d'attente :* Légère ondulation souple en rythme musical.
  - *Animation d'attaque :* Se penche en arrière comme si elle tirait sur une corde invisible.
  - *Effet visuel :* Petits arcs électriques cyan qui courent sur les anneaux.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras-feuilles munis de gants aimants en forme de petit fer à cheval rouge/bleu aux mains.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Argent, bouts rouge vif (main gauche) et bleu vif (main droite).
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec points d'attraction `Muzzle_L` / `Muzzle_R`.
  - *Effet en hybride (Cadence) :* Accélère la vitesse de recharge des effets utilitaires et de l'aimant.
  - *Animation d'attente :* Les mains flottent doucement devant les hanches en ouvrant et fermant les doigts.
  - *Animation d'attaque :* Tend les deux mains vers l'avant puis les ramène d'un coup sec vers la poitrine pour arracher l'armure.
  - *Effet visuel :* Deux fils d'énergie bleu et magenta entre les mains et la cible.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage lisse d'orchidée rose-magenta avec visière stylée translucide-brillante, sourire malin et yeux pétillants bleu électrique.
  - *Taille :* Environ 26 % de la hauteur totale.
  - *Couleurs :* Rose-magenta doux, visière cyan clair, yeux bleu électrique.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Inflige des dégâts bonus sur les zombies qui portent une armure ou un bouclier.
  - *Animation d'attente :* Penche légèrement la tête en rythme comme si elle écoutait de la musique.
  - *Animation d'attaque :* Se concentre, plisse les yeux et fait un mouvement vif vers l'arrière en aspirant.
  - *Effet visuel :* Petit cercle lumineux magenta devant la visière.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Deux grands pétales latéraux d'orchidée courbés en forme d'aimant en U autour du visage (pôle rouge à gauche, pôle bleu à droite) plus trois petits pétales magenta derrière.
  - *Taille :* Environ 24 % du volume, super lisible de loin tout en gardant le centre ouvert pour n'importe quel visage.
  - *Couleurs :* Magenta néon, extrémités rouge pôle et bleu pôle, touches argent.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Brainrot** (chances de coups critiques glitch + pièces bonus).
  - *Animation d'attente :* Vibre doucement d'une petite énergie magnétique.
  - *Animation d'attaque :* Les pétales en U s'inclinent vers l'avant pendant l'aspiration.
  - *Effet visuel :* Mini-éclairs violets et cyan qui sautent entre les deux pointes de l'aimant.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un gros casque audio DJ chrome et magenta avec deux petites antennes en spirale au sommet.
  - *Taille :* Environ 16 % de la hauteur totale.
  - *Couleurs :* Argent chrome, coussinets magenta, antennes bleu électrique.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Magnétique** (grande portée d'aspiration d'orbes et pièces).
  - *Animation d'attente :* Hoche en rythme lent.
  - *Animation d'attaque :* Petites vibrations rapides pendant l'attraction.
  - *Effet visuel :* Ondes circulaires fines autour des antennes.

*Préparation image :* Orchidée Aimant en entier vue 3/4 face, pétales d'orchidée magenta courbés en grand aimant en U à bouts rouge et bleu autour du visage, casque audio DJ argenté, gants-aimants, baskets chrome, style cartoon pop propre, zéro texte.

---

### Plante 10 — Maïs Popcorn

1. **Nom :** Maïs Popcorn (`MaisPopcorn`)
2. **Idée principale :** Un grand épi de maïs fan de cinéma qui mitraille des grains chauds dont 1 sur 4 éclate en gros popcorn qui étourdit les zombies en zone.
3. **Rôle dans le jeu :** Cadence rapide et petite zone d'étourdissement.
4. **Rareté proposée :** Épique.
5. **Élément naturel :** Feu.
6. **Silhouette générale :** Grande, conique et rebondie, joyeuse et dynamique, habillée comme un pot de popcorn rayé.
7. **Couleurs principales :** Blanc crème popcorn (`#FFF7D6`), jaune maïs chaud (`#FFD93D`), rouge cinéma (`#E83A44`), vert feuille (`#5EC947`).
8. **Ce qui la rend différente :** Contrairement à Cactus TungTung (tirs droits purs) et Bomba Brainrot (gros coup lent), elle tire vite en petites rafales ludiques avec des popcorns qui bloquent brièvement les groupes de zombies rapides.
9. **Point fort / Point faible :**
   - *Point fort :* Contrôle très bien les Mini-Zombies, les Sprinters et les zombies qui avancent en paquet.
   - *Point faible :* Ses tirs ont un côté imprévisible (le popcorn étourdissant sort 1 fois sur 4) et ses dégâts sur un Boss seul sont moyens.
10. **Comment le joueur pourrait l'obtenir :** Succès de ferme (arracher 150 mauvaises herbes), Capsules ou Boutique stock tournant.

#### Découpage en 6 organes — Maïs Popcorn
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux baskets blanches et rouges rayées comme un seau de cinéma, avec revers de feuilles vertes aux chevilles.
  - *Taille :* Environ 21 % de la hauteur totale.
  - *Couleurs :* Rouge cinéma, blanc crème, revers vert feuille.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le tronc en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne de petites pièces bonus chaque fois qu'un popcorn éclate sur plusieurs zombies.
  - *Animation d'attente :* Sautille joyeusement d'un pied sur l'autre.
  - *Animation d'attaque :* Petit rebond vif à chaque "pop !" de tir.
  - *Effet visuel :* Petites miettes dorées qui sautent au sol.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Corps d'épi de maïs rond aux gros grains stylisés, enveloppé dans un gilet rayé rouge et blanc ouvert sur le devant comme un carton de popcorn.
  - *Taille :* Environ 31 % de la hauteur totale, bien rebondi.
  - *Couleurs :* Jaune maïs, gilet rayé rouge cinéma et blanc crème.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie corrects et bonne stabilité.
  - *Animation d'attente :* Se dandine joyeusement comme en écoutant un générique de film.
  - *Animation d'attaque :* Se gonfle puis fait un petit "pop" sec vers le haut à chaque tir.
  - *Effet visuel :* Petites bulles de chaleur jaune pâle autour du gilet.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras en feuilles vertes tenant deux mini-canons à air chaud rayés rouge et blanc prêts à mitrailler.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Vert feuille, canons rouge cinéma et blanc crème avec bouche dorée.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec sorties alternées `Muzzle_L` et `Muzzle_R`. *Prioritaire en hybride comme bras armés.*
  - *Effet en hybride (Cadence) :* **Excellente cadence alternée** avec petite chance d'étourdir sur un tir sur quatre.
  - *Animation d'attente :* Balance les deux mini-canons en rythme.
  - *Animation d'attaque :* Recul rapide gauche-droite alterné, puis double coup simultané pour le gros popcorn.
  - *Effet visuel :* Petits nuages blancs "POP" aux bouches des canons.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Haut de l'épi de maïs souriant avec lunettes 3D de cinéma (verre rouge et verre bleu) posées sur le nez, sourcils enthousiastes et bouche rieuse.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Jaune maïs chaud, lunettes blanches à verres rouge et cyan, dents blanches.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Ajoute une chance que les projectiles éclatent en petite zone à l'impact.
  - *Animation d'attente :* Regarde partout d'un air amusé.
  - *Animation d'attaque :* Ouvre la bouche en riant pendant la rafale.
  - *Effet visuel :* Petit reflet brillant alterné rouge et bleu sur les lunettes 3D.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Quatre grandes feuilles de maïs vertes recourbées vers l'extérieur comme une veste ouverte autour des épaules et de la nuque.
  - *Taille :* Environ 18 % du volume, reste sur les côtés et le dos sans cacher le visage.
  - *Couleurs :* Vert feuille lumineux avec pointes vert tendre.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Feu** (chaleur qui fait éclater les grains et brûle légèrement).
  - *Animation d'attente :* Ondule avec souplesse.
  - *Animation d'attaque :* S'ouvre légèrement à chaque éclatement de popcorn.
  - *Effet visuel :* Petite vapeur chaude dorée au niveau du col.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une grosse touffe rigolote de 5 gros popcorns blancs bien bombés et dorés au beurre empilés en coupe afro/nuage au sommet du crâne.
  - *Taille :* Environ 20 % de la hauteur totale, silhouette immédiatement reconnaissable de loin !
  - *Couleurs :* Blanc crème nacré et creux jaune beurre chaud.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Double tir** (un grain bonus par salve).
  - *Animation d'attente :* Rebondit mollement comme un gros nuage rigolo.
  - *Animation d'attaque :* Saute d'un coup sec vers le haut puis retombe à chaque popcorn tiré.
  - *Effet visuel :* Mini-éclats blanc-jaune autour de la touffe de popcorns.

*Préparation image :* Maïs Popcorn en entier vue 3/4 face, épi de maïs jaune souriant avec lunettes 3D cinéma rouge/bleu, grosse coupe de popcorns blancs gonflés sur la tête, gilet rayé rouge et blanc, feuilles vertes en col ouvert et deux mini-canons à popcorns, zéro texte.

---

### Plante 11 — Ananas Bass

1. **Nom :** Ananas Bass (`AnanasBass`)
2. **Idée principale :** Un ananas DJ-enceinte qui balance de grosses ondes musicales sur 3 lignes et empêche les Zombies VR Glitch de se téléporter.
3. **Rôle dans le jeu :** Zone large (onde sonore sur sa ligne + les deux lignes voisines) et contre anti-glitch.
4. **Rareté proposée :** Épique.
5. **Élément naturel :** Brainrot.
6. **Silhouette générale :** Trapue, ovale et robuste, avec deux gros haut-parleurs aux épaules et une haute crête de feuilles tropicales.
7. **Couleurs principales :** Ambre doré ananas (`#F5A822`), noir caisson audio (`#232734`), cyan néon enceintes (`#2EE8FF`), vert tropical (`#38C252`).
8. **Ce qui la rend différente :** C'est la seule plante à onde sonore large qui couvre 3 lignes à la fois et coupe la téléportation des Zombies VR Glitch.
9. **Point fort / Point faible :**
   - *Point fort :* Protège facilement les lignes voisines en même temps et neutralise les zombies rapides qui glitchent.
   - *Point faible :* Portée moyenne (ne couvre pas le bout droit de la ligne) et cadence lente entre deux grosses basses.
10. **Comment le joueur pourrait l'obtenir :** Boutique tournante pendant l'événement *Orage Cyberpunk* ou *Brainrot Overdrive*, ou Capsule de Zombie VR Glitch.

#### Découpage en 6 organes — Ananas Bass
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux grosses baskets streetwear noires à semelles lumineuses cyan et lacets ambre doré.
  - *Taille :* Environ 22 % de la hauteur totale, appui large et rythmique.
  - *Couleurs :* Noir audio, semelles cyan néon, détails ambre doré.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le corps en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un petit bonus de pièces quand une onde touche 3 zombies ou plus d'un coup.
  - *Animation d'attente :* Tape le rythme en alternant talon gauche et talon droit.
  - *Animation d'attaque :* S'écrase un peu au sol puis fait vibrer toute la plante sur le coup de basse.
  - *Effet visuel :* Cercle lumineux cyan qui pulse sous les semelles au rythme de la musique.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Gros corps ovale d'ananas à facettes losanges propres avec un haut-parleur caisson de basse intégré sur le ventre.
  - *Taille :* Environ 32 % de la hauteur totale, large et solide.
  - *Couleurs :* Ambre doré losangé, cercle haut-parleur noir mat et membrane cyan.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Bonne vitalité (écorce épaisse) et petite résistance aux chocs.
  - *Animation d'attente :* Le ventre pulse en douceur au rythme d'un battement musical.
  - *Animation d'attaque :* Se gonfle puis envoie une forte secousse frontale comme une grosse basse.
  - *Effet visuel :* Anneaux lumineux cyan et violets qui sortent de l'enceinte ventrale.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras trapus en mitaines noires qui tiennent une petite platine DJ portable ou des mini-enceintes portées sur les avant-bras.
  - *Taille :* Environ 50 % de la largeur totale.
  - *Couleurs :* Noir mat, boutons cyan et ambre doré, poignets vert tropical.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec sorties sonores `Muzzle_L` / `Muzzle_R`.
  - *Effet en hybride (Cadence) :* Rythme régulier puissant qui synchronise bien les attaques de zone.
  - *Animation d'attente :* Fait un petit mouvement de DJ (une main qui scratch, l'autre qui marque le tempo).
  - *Animation d'attaque :* Pousse les deux bras vers l'avant en grand "drop" musical.
  - *Effet visuel :* Mini-barres d'égaliseur cyan qui clignotent autour des avant-bras.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage ambre d'ananas ultra-cool avec lunettes visière cyan en barre, grand sourire ravi et dent brillante.
  - *Taille :* Environ 26 % de la hauteur totale.
  - *Couleurs :* Ambre doré, lunettes noir/cyan néon, dents blanc pur.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), point frontal `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Ajoute une onde de zone qui touche aussi un peu les cases au-dessus et en dessous.
  - *Animation d'attente :* Hoche la tête en rythme comme sur un gros beat.
  - *Animation d'attaque :* Rejette la tête en arrière puis la lance en avant sur le gros boom sonore.
  - *Effet visuel :* Double arc d'onde sonore cyan et magenta qui part droit devant.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Deux gros haut-parleurs latéraux posés sur les épaules reliés par un col de petites feuilles d'ananas derrière la nuque.
  - *Taille :* Environ 22 % du volume, encadre largement les épaules sans cacher le visage.
  - *Couleurs :* Noir caisson audio, anneaux cyan néon, feuilles vert tropical.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Brainrot** (effets glitch et blocage des téléportations).
  - *Animation d'attente :* Les haut-parleurs vibrent doucement sur le rythme.
  - *Animation d'attaque :* Reculent puis projettent un gros flash sonore vers l'avant.
  - *Effet visuel :* Petits cubes glitch violets et notes de musique lumineuses autour des enceintes.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une grande couronne de feuilles d'ananas bien épaisses dressées en crête punk stylisée avec un petit bandeau noir/cyan à la base.
  - *Taille :* Environ 22 % de la hauteur totale, silhouette d'ananas reconnaissable au premier coup d'œil.
  - *Couleurs :* Vert tropical vif, pointes jaune-vert, bandeau noir et cyan.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Peut offrir un effet de choc large (zone élargie ou double impulsion).
  - *Animation d'attente :* Se balance avec élasticité sur le tempo.
  - *Animation d'attaque :* S'écarte brièvement sous la vibration de la basse.
  - *Effet visuel :* Étincelles cyan qui sautillent entre les pointes des feuilles.

*Préparation image :* Ananas Bass en entier vue 3/4 face, corps d'ananas ambre doré à facettes nettes avec enceinte noire/cyan sur le ventre, deux enceintes d'épaule, lunettes visière cyan cool, grande couronne de feuilles vertes au sommet, baskets noires à semelles cyan, zéro texte.

---

### Plante 12 — Lotus Cristal

1. **Nom :** Lotus Cristal (`LotusCristal`)
2. **Idée principale :** Une fleur de lotus en cristal de glace qui crée des flaques gelées au sol pour ralentir les zombies et augmenter les dégâts de toute ton armée.
3. **Rôle dans le jeu :** Ralentissement de zone et amplification des dégâts subis par les zombies (`+20 %` sur la glace).
4. **Rareté proposée :** Légendaire.
5. **Élément naturel :** Gel.
6. **Silhouette générale :** Moyenne en hauteur, très ouverte et lumineuse en forme de coupe de pétales géométriques, élégante et zen.
7. **Couleurs principales :** Cyan cristal (`#5BE8FF`), bleu saphir (`#3B6EFF`), blanc perle (`#F0F8FF`), turquoise d'eau (`#36E2C4`).
8. **Ce qui la rend différente :** Menthe Chill ralentit un zombie à la fois ; Lotus Cristal gèle tout un morceau de chemin et fait briller les zombies touchés pour que toutes tes autres plantes leur fassent plus mal.
9. **Point fort / Point faible :**
   - *Point fort :* Rend les gros combats contre les Boss et vagues élevées beaucoup plus rapides grâce au bonus de dégâts d'équipe.
   - *Point faible :* Coût élevé à planter et nécessite d'autres tireurs à côté pour profiter vraiment de son bonus.
10. **Comment le joueur pourrait l'obtenir :** Coffres de Méga-Zombie Boss (Vague 10+), Boutique Vitrine ou événements météo *Pluie Cristal* / *Soleil Frutiger*.

#### Découpage en 6 organes — Lotus Cristal
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Une grande feuille de nénuphar bordée de cristaux posée bien à plat au sol, avec un petit socle d'eau cristallisée facettée qui porte la tige.
  - *Taille :* Environ 20 % de la hauteur totale, large et parfaitement posée au sol (`Y = 0`).
  - *Couleurs :* Turquoise d'eau, bords cyan cristal, reflets blanc perle.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne des orbes cristallins de plus grande valeur pendant les météos d'eau ou de cristal.
  - *Animation d'attente :* Très stable au sol, légère pulsation lumineuse.
  - *Animation d'attaque :* Petit éclat qui glisse du nénuphar vers l'avant.
  - *Effet visuel :* Petites bulles turquoise et reflets d'eau gelée au bord de la feuille.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Un calice-torse effilé en facettes de cristal bleu saphir et blanc perle, propre et géométrique.
  - *Taille :* Environ 28 % de la hauteur totale, élancé et élégant.
  - *Couleurs :* Bleu saphir clair, facettes blanc perle et cyan.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Vitalité solide et réduit les dégâts des brûlures / explosions sur la plante.
  - *Animation d'attente :* Léger mouvement vertical souple donnant une impression de légèreté zen.
  - *Animation d'attaque :* S'élève un peu puis s'incline avec grâce en projetant le cristal.
  - *Effet visuel :* Fins éclats glacés qui tournent lentement autour du calice.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux pétales-bras fins et courbés portant chacun un petit prisme de glace taillé au bout des mains.
  - *Taille :* Environ 46 % de la largeur totale.
  - *Couleurs :* Blanc perle et cyan cristal vif.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec sorties `Muzzle_L` / `Muzzle_R`.
  - *Effet en hybride (Cadence) :* Cadence fluide et régulière qui applique proprement les effets élémentaires.
  - *Animation d'attente :* Les bras restent ouverts en pose zen et montent/descendent lentement.
  - *Animation d'attaque :* Rejoint les deux prismes devant lui pour concentrer le tir glacé, puis ouvre grand les bras.
  - *Effet visuel :* Petit trait lumineux bleu clair entre les deux prismes au moment de charger.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Visage nacré lisse très serein avec grands yeux bleu saphir lumineux, petit cristal losange sur le front et sourire calme.
  - *Taille :* Environ 26 % de la hauteur totale.
  - *Couleurs :* Blanc perle, yeux bleu saphir et cyan lumineux.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), sortie de rayon/éclat `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Rend les cibles touchées fragiles (`+20 %` dégâts reçus pendant quelques secondes).
  - *Animation d'attente :* Respiration calme et petit clignement serein.
  - *Animation d'attaque :* Fixe droit devant avec un bref éclair du cristal frontal.
  - *Effet visuel :* Étoile de givre cyan devant le visage à l'envoi du projectile.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une superbe couronne ouverte de 8 pétales de lotus facettés en cristal disposés en coupe derrière et autour du visage.
  - *Taille :* Environ 26 % du volume, large et spectaculaire tout en laissant tout le visage dégagé.
  - *Couleurs :* Dégradé cyan cristal vers blanc perle avec arêtes bleu saphir.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Gel** supérieur (ralentit en zone autour de l'impact).
  - *Animation d'attente :* La couronne s'ouvre et se referme très doucement comme une fleur qui respire.
  - *Animation d'attaque :* S'ouvre d'un coup en grand pour libérer l'éclat de givre.
  - *Effet visuel :* Poussière de cristal brillante qui scintille autour des pétales.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un diadème de 3 pointes de cristal bleu saphir surmonté d'un petit anneau de glace facetté.
  - *Taille :* Environ 18 % de la hauteur totale.
  - *Couleurs :* Bleu saphir brillant et cyan cristal clair.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Peut offrir **Perforant** (un éclat de cristal qui traverse) ou agrandir la zone de givre.
  - *Animation d'attente :* Léger balancement aérien et propre.
  - *Animation d'attaque :* Petit sursaut lumineux au sommet lors du tir.
  - *Effet visuel :* Reflet brillant de diamant qui clignote au bout de la pointe centrale.

*Préparation image :* Lotus Cristal en entier vue 3/4 face, fleur de lotus en cristal cyan et blanc perle aux facettes propres, posée sur une feuille de nénuphar turquoise, visage zen nacré avec cristal frontal, couronne de pétales géométriques ouverte derrière la tête, diadème cristal bleu saphir, zéro texte.

---

### Plante 13 — Banane Glissade

1. **Nom :** Banane Glissade (`BananeGlissade`)
2. **Idée principale :** Une banane skateur farceuse qui lance régulièrement des peaux de banane sur le chemin pour faire glisser les zombies en arrière et stopper les Sprinters.
3. **Rôle dans le jeu :** Contrôle / Piège (pose des pièges glissants devant elle sur sa ligne).
4. **Rareté proposée :** Légendaire.
5. **Élément naturel :** Neutre.
6. **Silhouette générale :** Grande, élancée, légèrement courbée en arc joyeux, mince et pleine d'énergie espiègle.
7. **Couleurs principales :** Jaune banane pop (`#FFE438`), crème chair (`#FFF5C2`), marron pointe (`#6B4728`), turquoise et corail streetwear (`#2ED4D4` / `#FF6255`).
8. **Ce qui la rend différente :** C'est la toute première plante poseuse de pièges sur la grille : elle brise net la course des Sprinters, arrête les Sauteurs et bloque les Zombies Trésor qui tentent de fuir.
9. **Point fort / Point faible :**
   - *Point fort :* Contrôle les zombies les plus rapides et les plus pénibles (Sprinter, Sauteur, Trésor) sans effort.
   - *Point faible :* A besoin d'au moins 1 case libre devant elle pour poser ses peaux et inflige des dégâts modérés aux ennemis lents.
10. **Comment le joueur pourrait l'obtenir :** Arène *Steal a Seed* (capsule spéciale) ou récompense finale du Calendrier 7 jours.

#### Découpage en 6 organes — Banane Glissade
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux baskets de skate chunky turquoise et corail posées sur une petite planche de skateboard stylisée collée au sol.
  - *Taille :* Environ 22 % de la hauteur totale, bien plate au sol (`Y = 0`).
  - *Couleurs :* Turquoise vif, corail, semelles blanc crème, planche bois clair.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne des pièces bonus à chaque zombie qui glisse ou est repoussé.
  - *Animation d'attente :* Se balance doucement d'avant en arrière comme sur un skate.
  - *Animation d'attaque :* Petit saut "ollie" vif sur place au moment de lancer la peau.
  - *Effet visuel :* Petites étoiles jaunes et traces rapides sous la planche.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Corps souple de banane jaune épluchée à mi-hauteur, avec un sweat à capuche ouvert turquoise et la chair crème visible au milieu.
  - *Taille :* Environ 32 % de la hauteur totale, légère courbe douce qui reste bien centrée pour rester 100 % compatible en hybride.
  - *Couleurs :* Jaune banane pop, chair crème, sweat turquoise à bandes corail.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie moyens mais esquisse une petite esquive occasionnelle des morsures.
  - *Animation d'attente :* Se balance de côté avec souplesse et coolitude.
  - *Animation d'attaque :* Se penche en arrière pour prendre de l'élan, puis fouette vers l'avant pour lancer la peau.
  - *Effet visuel :* Petit éclat cartoon jaune qui suit le mouvement.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras souples ; la main gauche tient une peau de banane prête à être lancée, la main droite fait un signe de skateur confiant.
  - *Taille :* Environ 48 % de la largeur totale.
  - *Couleurs :* Crème et manches turquoise, peau de banane jaune vif.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec point de lancer en cloche `Muzzle_Throw`. *Prioritaire en hybride comme bras lanceur.*
  - *Effet en hybride (Cadence) :* Lance régulièrement un projectile ou un piège en cloche devant la plante.
  - *Animation d'attente :* Fait tourner la peau de banane dans sa main d'un air farceur.
  - *Animation d'attaque :* Grand lancer en cloche avec le bras gauche vers une case devant lui.
  - *Effet visuel :* Arc pointillé jaune rigolo qui accompagne le lancer de la peau.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Haut de la banane épluchée (chair crème) avec grand sourire moqueur, un sourcil haussé farceur et des yeux rieurs plein de malice.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Crème clair, yeux blancs et noirs nets, langue corail.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), porte `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Ajoute un petit recul glissant quand un zombie est touché.
  - *Animation d'attente :* Ricane doucement en regardant de gauche à droite.
  - *Animation d'attaque :* Grand clin d'œil moqueur en regardant tomber sa peau de banane.
  - *Effet visuel :* Petites étincelles comiques autour du sourire.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Trois grands pétales de peau de banane jaune rabattus en col ouvert autour du cou et du dos, comme une collerette ouverte.
  - *Taille :* Environ 20 % du volume, s'ouvre vers l'arrière et les côtés sans jamais gêner un autre visage en hybride.
  - *Couleurs :* Extérieur jaune banane pop, intérieur crème doux.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Élément **Neutre** agile qui accentue le recul et les effets de contrôle.
  - *Animation d'attente :* Les trois pans de peau flottent et rebondissent mollement.
  - *Animation d'attaque :* Se soulèvent d'un coup pendant le saut du lancer.
  - *Effet visuel :* Petites lignes de mouvement jaunes autour des pans de peau.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Un bonnet de skateur corail posé en arrière sur le bout marron typique de la banane, avec des lunettes de soleil turquoise posées dessus.
  - *Taille :* Environ 16 % de la hauteur totale.
  - *Couleurs :* Corail vif, pointe banane marron, lunettes turquoise.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Peut offrir **Double tir** (lance parfois une seconde peau de banane bonus) ou **Magnétique**.
  - *Animation d'attente :* Suit souplement le balancement de la tête.
  - *Animation d'attaque :* Saute un peu en l'air pendant le lancer puis se replace pile.
  - *Effet visuel :* Petite étoile brillante sur les lunettes au moment du lancer.

*Préparation image :* Banane Glissade en entier vue 3/4 face, grande banane jaune pop à demi-épluchée avec 3 pans de peau en col ouvert, visage crème farceur et souriant, sweat ouvert turquoise, peau de banane en main prête à lancer, baskets de skate turquoise et corail sur mini-planche au sol, bonnet corail, zéro texte.

---

### Plante 14 — Rafflésia Toxique

1. **Nom :** Rafflésia Toxique (`RafflesiaToxique`)
2. **Idée principale :** Une fleur géante tachetée royale qui maintient un gros nuage acide devant elle pour fondre les armures et empêcher les zombies de se régénérer.
3. **Rôle dans le jeu :** Zone persistante et dégâts sur la durée (anti-armure et anti-soin).
4. **Rareté proposée :** Mythique.
5. **Élément naturel :** Acide.
6. **Silhouette générale :** Très large, basse et imposante, un peu effrayante et majestueuse avec 5 énormes pétales tachetés.
7. **Couleurs principales :** Rouge bordeaux-corail (`#D6304C`), taches crème-jaune (`#FFEAA0`), vert fluo toxique (`#A8FF35`), brun racine (`#5C3428`).
8. **Ce qui la rend différente :** Champi Acide lance des boules précises à distance ; Rafflésia Toxique transforme les cases devant elle en zone toxique permanente qui bloque le soin des zombies *Régénérants* et fait exploser les zombies vaincus dans le nuage.
9. **Point fort / Point faible :**
   - *Point fort :* Dévastatrice contre les hordes serrées, les Carapaces et les zombies Régénérants des hautes vagues.
   - *Point faible :* Coûte très cher, temps de pousse long et portée limitée à la première moitié de la ligne.
10. **Comment le joueur pourrait l'obtenir :** Vitrine `👑 MYTHIQUE` de la Boutique tournante ou coffre de Méga-Zombie Boss (Vague 15+).

#### Découpage en 6 organes — Rafflésia Toxique
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Quatre grosses racines rampantes épaisses et solides entourées de petites bulles de gel acide au ras du sol.
  - *Taille :* Environ 20 % de la hauteur totale, assise large et très stable.
  - *Couleurs :* Brun racine sombre, reflets bordeaux et bulles vert fluo.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit la tige en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* Donne un bonus d'argent sur chaque zombie qui meurt dans un effet de poison ou d'acide.
  - *Animation d'attente :* Légère ondulation lourde des racines au sol.
  - *Animation d'attaque :* S'agrippe fort au sol quand la fleur crache son nuage.
  - *Effet visuel :* Petites bulles vert fluo qui éclatent autour des racines.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Un gros calice charnu bordeaux et brun, trapu et robuste, strié de nervures lumineuses vert fluo comme un réservoir naturel.
  - *Taille :* Environ 28 % de la hauteur totale, large et costaud.
  - *Couleurs :* Brun-bordeaux foncé, nervures vert acide vif, taches crème.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie élevés et résiste bien aux zombies acides ou empoisonnés.
  - *Animation d'attente :* Se gonfle lentement comme un gros soufflet qui charge son nuage.
  - *Animation d'attaque :* Se contracte d'un coup pour expulser la vague de spores.
  - *Effet visuel :* Les nervures vertes brillent plus fort juste avant le jet de nuage.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux grosses tiges-tentacules végétales courbées terminées par des petits bourgeons-diffuseurs à trous vert fluo.
  - *Taille :* Environ 52 % de la largeur totale.
  - *Couleurs :* Bordeaux tacheté crème, embouts vert fluo toxique.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec diffuseurs `Muzzle_L` / `Muzzle_R`.
  - *Effet en hybride (Cadence) :* Maintient les effets de zone plus longtemps et accélère leur rythme de dégâts.
  - *Animation d'attente :* Se balancent lourdement comme deux gros encensoirs de spores.
  - *Animation d'attaque :* Se projettent vers l'avant et soufflent deux jets qui fusionnent en nuage.
  - *Effet visuel :* Volutes vert fluo et gouttes acides autour des diffuseurs.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Cœur de fleur profond en cratère avec des yeux jaunes perçants sous de gros sourcils charnus, et une grande bouche ronde prête à souffler des spores.
  - *Taille :* Environ 28 % de la hauteur totale, expressif et un peu monstrueux mais bien cartoon.
  - *Couleurs :* Bordeaux foncé, intérieur vert fluo brillant, yeux jaune-crème.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), sortie principale `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* Dégâts continus élevés et bloque la régénération des zombies touchés.
  - *Animation d'attente :* Respire profondément en ouvrant et fermant un peu le cratère.
  - *Animation d'attaque :* Ouvre grand la bouche pour cracher une épaisse vague de spores vert fluo.
  - *Effet visuel :* Nuage dense de fumée verte et petites bulles qui éclatent devant la bouche.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Cinq énormes pétales charnus de Rafflésia rouge bordeaux couverts de grosses taches crème-jaune en relief, formant une immense couronne royale autour du visage.
  - *Taille :* Environ 28 % du volume, très large et immédiatement reconnaissable, tout en gardant le centre grand ouvert pour n'importe quel visage hybride.
  - *Couleurs :* Rouge bordeaux-corail, grosses taches rondes crème-jaune, bords sombres.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Acide** supérieur (fait fondre les Carapaces très vite).
  - *Animation d'attente :* Les 5 grands pétales se soulèvent et s'abaissent lentement en cadence calme.
  - *Animation d'attaque :* Se replient légèrement en arrière puis claquent vers l'avant pour pousser le nuage.
  - *Effet visuel :* Spores vertes et crème qui flottent doucement autour des pétales.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une petite couronne de 5 gros pistils charnus bordeaux à pointes vert fluo surmontés d'un halo de 3 petites bulles acides figées.
  - *Taille :* Environ 16 % de la hauteur totale.
  - *Couleurs :* Bordeaux, pointes vert fluo et crème.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Épines** acides (corrode les zombies au contact) ou élargit le nuage.
  - *Animation d'attente :* Oscille doucement comme des antennes de fleur.
  - *Animation d'attaque :* Vibre vivement en libérant un petit nuage par le sommet.
  - *Effet visuel :* Petites bulles vertes qui montent au-dessus des pistils.

*Préparation image :* Rafflésia Toxique en entier vue 3/4 face, grande fleur royale large à 5 gros pétales rouge bordeaux tachetés de crème en relief, visage cartoon impressionnant au centre vert fluo, grosses racines solides au sol, deux bras-diffuseurs tachetés, zéro texte.

---

### Plante 15 — Dragonfruit Omega

1. **Nom :** Dragonfruit Omega (`DragonfruitOmega`)
2. **Idée principale :** Le fruit du dragon roi du jardin qui tire un rayon Brainrot doré capable d'enchaîner les coups critiques, de créer des pièces bonus et de booster la plante devant lui.
3. **Rôle dans le jeu :** Hybride ultime (gros dégâts critiques + argent bonus + léger boost offensif à la plante devant lui).
4. **Rareté proposée :** Brainrot.
5. **Élément naturel :** Brainrot.
6. **Silhouette générale :** Grande, fière et royale, silhouette pointue d'écailles de fruit du dragon façon dragon cartoon moderne.
7. **Couleurs principales :** Rose fuchsia pitaya (`#FF2E88`), vert néon pointes d'écailles (`#72FF48`), blanc tacheté de graines noires (`#F7F8FC` / `#1E2028`), or cosmique (`#FFD63E`), violet énergie (`#B845FF`).
8. **Ce qui la rend différente :** C'est la plante trophée ultime du jeu : silhouette unique de dragon-fruit spectaculaire, couleurs fuchsia/or/blanc-graines uniques, et triple impact combat + économie + soutien.
9. **Point fort / Point faible :**
   - *Point fort :* Fait basculer un combat contre un Méga-Zombie Boss grâce à ses critiques Brainrot et finance le jardin en même temps.
   - *Point faible :* La plante la plus chère à planter et la plus longue à obtenir ; difficile d'en poser plusieurs avant la fin de partie.
10. **Comment le joueur pourrait l'obtenir :** Prestige (déblocable à partir du Rebirth 1), grand événement d'Arène *Steal a Seed* ou récompense de collection Codex avancée.

#### Découpage en 6 organes — Dragonfruit Omega
- **`Base` (Pieds / Racines) :**
  - *Aspect :* Deux grosses baskets royales fuchsia et or à semelles blanches tachetées de graines noires et petites griffes vert néon sur les côtés.
  - *Taille :* Environ 22 % de la hauteur totale, appui large et puissant.
  - *Couleurs :* Rose fuchsia, or cosmique, blanc à points noirs, touches vert néon.
  - *Attache :* Au sol (`Attach_Bottom`), reçoit le corps en haut (`Attach_Top`).
  - *Effet en hybride (Rendement) :* **Gros bonus économique** : chaque coup critique lâche des pièces BrainCash bonus.
  - *Animation d'attente :* Posture fière bien ancrée, léger mouvement royal.
  - *Animation d'attaque :* S'appuie fortement au sol pendant la décharge d'énergie.
  - *Effet visuel :* Onde dorée et violette au ras des baskets lors d'un critique.
- **`Stem` (Torse / Tige) :**
  - *Aspect :* Torse d'armure de fruit du dragon rose fuchsia avec plastron blanc tacheté de graines noires en forme de V et ceinture dorée royale.
  - *Taille :* Environ 30 % de la hauteur totale, athlétique et majestueux.
  - *Couleurs :* Rose fuchsia, blanc tacheté noir au centre, bordures or et vert néon.
  - *Attache :* Sur `Base.Attach_Top` (`Attach_Bottom`), porte `Attach_Limbs`, `Attach_Core` et `Attach_Top`.
  - *Effet en hybride (Vitalité) :* Points de vie élevés (armure d'écailles) et solide sur toutes les lignes.
  - *Animation d'attente :* Respiration lente et fière, le torse se redresse.
  - *Animation d'attaque :* Se cambre légèrement en chargeant puis projette l'énergie vers l'avant.
  - *Effet visuel :* Lueur violette et or qui pulse sur le plastron.
- **`Limbs` (Bras / Armes) :**
  - *Aspect :* Deux bras-écailles puissants terminés par des gantelets or et vert néon, chacun portant une petite sphère d'énergie Brainrot dans la paume.
  - *Taille :* Environ 52 % de la largeur totale.
  - *Couleurs :* Rose fuchsia, gantelets or cosmique, pointes vert néon, sphères violet/or.
  - *Attache :* Sur `Stem.Attach_Limbs` (`Attach_Center`), avec sorties `Muzzle_L` / `Muzzle_R`.
  - *Effet en hybride (Cadence) :* Cadence soutenue et ajoute une petite impulsion qui booste brièvement les alliés devant elle.
  - *Animation d'attente :* Tient les mains légèrement écartées comme un boss prêt au combat.
  - *Animation d'attaque :* Ramène les deux paumes devant la poitrine puis les pousse d'un coup vers l'avant pour libérer la salve.
  - *Effet visuel :* Étincelles or et petits cubes glitch violets qui fusent des gantelets.
- **`Core` (Visage / Cœur) :**
  - *Aspect :* Tête de dragon-fruit fière et expressive : museau court cartoon fuchsia/blanc, yeux dorés perçants, sourcils en écailles vert néon et grand sourire confiant de champion.
  - *Taille :* Environ 28 % de la hauteur totale.
  - *Couleurs :* Rose fuchsia, joues blanc tacheté noir, yeux or cosmique, sourcils vert néon.
  - *Attache :* Sur `Stem.Attach_Core` (`Attach_Bottom`), sortie principale `Muzzle_Core`.
  - *Effet en hybride (Dégâts) :* **Dégâts très élevés** avec forte chance de coup critique doré.
  - *Animation d'attente :* Regard fier, hoche légèrement la tête avec assurance.
  - *Animation d'attaque :* Ouvre la gueule en brillant puis tire un puissant rayon/boule Brainrot-or droit devant.
  - *Effet visuel :* Flash doré et halo glitch magenta autour de la bouche au moment du tir.
- **`Head` (Pétales / Collerette) :**
  - *Aspect :* Une grande crinière-collerette d'écailles pointues de fruit du dragon (rose fuchsia à pointes vert néon) formant deux petites ailes-épaulières ouvertes derrière le cou.
  - *Taille :* Environ 24 % du volume, silhouette royale spectaculaire tout en laissant le visage dégagé en hybride.
  - *Couleurs :* Rose fuchsia intense, pointes vert néon, fin liseré or.
  - *Attache :* Sur `Stem.Attach_Top` (suit `Core`), porte `Attach_Hat` et `Orb_Top`.
  - *Effet en hybride (Élément) :* Donne l'élément **Brainrot** ultime (critiques plus fréquents et bonus cash).
  - *Animation d'attente :* Les écailles-ailes ondulent majestueusement.
  - *Animation d'attaque :* S'ouvrent grand en éventail pendant le tir puissant.
  - *Effet visuel :* Paillettes dorées et petits cubes violet-magenta qui flottent derrière les écailles.
- **`Hat` (Coiffe / Chapeau) :**
  - *Aspect :* Une couronne royale de dragon en or cosmique entourée de deux cornes courbées rose fuchsia à bout vert néon.
  - *Taille :* Environ 20 % de la hauteur totale, signe immédiat de rareté ultime !
  - *Couleurs :* Or cosmique brillant, cornes fuchsia et pointes vert néon.
  - *Attache :* Sur `Head.Attach_Hat` (`Attach_Bottom`).
  - *Effet en hybride (Trait spécial) :* Donne le trait **Perforant** ou **Double tir** (version prestige très prisée en greffe).
  - *Animation d'attente :* Brille fièrement au sommet en suivant calmement la tête.
  - *Animation d'attaque :* S'incline en avant d'un geste royal au moment du rayon.
  - *Effet visuel :* Petite étoile dorée et halo glitch fin au centre de la couronne.

*Préparation image :* Dragonfruit Omega en entier vue 3/4 face, plante royale en fruit du dragon rose fuchsia à pointes d'écailles vert néon, plastron blanc à petites graines noires, couronne dorée à deux cornes fuchsia, gantelets dorés, grandes écailles en collerette-ailes derrière le cou, expression fière de boss gentil, zéro texte.

---

## 5. Les 3 Plantes Recommandées à Fabriquer en Premier (et Pourquoi)

Si l'on devait fabriquer un premier trio (d'abord en images de concept, puis plus tard en 3D), voici les **3 plantes qui apportent le plus au jeu le plus vite**, avec un risque technique très bas :

### 🥇 1. Menthe Chill (`Commun` — Gel / Ralentissement)
- **Pourquoi en premier :** C'est le **plus gros trou du jeu actuel**. Aujourd'hui, aucune des 6 plantes de base n'a l'élément `Gel` ni ne ralentit les zombies ! Dès qu'elle arrive, les vagues de Sprinters deviennent beaucoup plus intéressantes, et son organe `Head` donne enfin un moyen naturel de greffer l'élément Gel sur Pisto-Sigma ou Cactus TungTung.
- **Atout fabrication :** Formes simples, rondes et épaisses (doudoune, bonnet, bottes, écharpe) → très facile à garder légère pour téléphone et super lisible de loin grâce à sa couleur bleu glacier unique.

### 🥈 2. Aloe Docteur (`Commun` — Neutre / Soutien Soin)
- **Pourquoi en premier :** Elle crée immédiatement un **nouveau gameplay sans demander de système compliqué** : au lieu d'ajouter un autre tireur, elle soigne les plantes voisines. Elle rend `Noix GigaChad` et tous les hybrides chers du joueur encore plus précieux.
- **Atout fabrication :** Palette vert d'eau / blanc / rouge croix instantanément compréhensible en 1 seconde, géométrie très propre (feuilles charnues + blouse + spray), et ses organes s'emboîtent proprement sur n'importe quel hybride.

### 🥉 3. Bambou Sniper (`Rare` — Neutre / Dégâts précis Perforants)
- **Pourquoi en premier :** Il apporte à la fois la **silhouette la plus originale** (très grande et fine, à l'opposé de toutes les autres) et une **réponse directe aux zombies compliqués** déjà dans le jeu (`Zombie Bouclier`, `Zombie Invoqueur`, `Zombie Trésor`). De plus, son `Hat` (chapeau paille + viseur) et son `Core` sont géniaux à greffer sur des hybrides !
- **Atout fabrication :** Le bambou est fait de formes cylindriques propres et légères (très peu de triangles sur téléphone) tout en donnant une vraie personnalité mémorable.

---

## 6. Risques et Difficultés de Fabrication pour Chaque Plante

| # | Plante | Niveau de risque | Difficultés principales à anticiper (3D, hybrides, téléphone, animations) | Comment éviter le problème dès les images |
| :-: | :--- | :---: | :--- | :--- |
| **1** | **Menthe Chill** | 🟢 Faible | Risque que la grosse doudoune ou l'écharpe (`Head`) masque un petit `Core` ou fasse trop rond/simple. | Garder l'écharpe bien ouverte sous le menton et marquer des coutures nettes sur la doudoune. |
| **2** | **Aloe Docteur** | 🟢 Faible | Le spray en main (`Limbs`) peut paraître trop petit de loin ; risque de confusion vert sur herbe verte. | Rendre le blanc de la blouse, la croix rouge et le vert d'eau très clairs pour bien trancher sur la pelouse. |
| **3** | **Piment Turbo** | 🟡 Moyen | Corps très fin : en hybride, une grosse tête (`Core` de Noix ou Bomba) peut paraître trop lourde sur une tige trop maigre. | Garder un torse fin mais pas filiforme (largeur minimale propre au cou) et des pots d'échappement compacts. |
| **4** | **Bambou Sniper** | 🟡 Moyen | Très grand + long tube-sarbacane (`Limbs`) : le canon ne doit pas dépasser dans la case voisine ni heurter le visage au recul. | Borner la hauteur totale à ~5,5 studs et garder le canon proprement avancé sur le flanc droit, sans dépasser la case. |
| **5** | **Oignon Pleureur** | 🟡 Moyen | Forme très ronde et basse : risque de vide ou de croisement avec des jambes hautes en hybride ; les larmes doivent rester solides (pas de transparence lourde). | Modéliser les larmes en grosses gouttes cartoon opaques brillantes et garder les hauteurs d'attache standards. |
| **6** | **Trèfle Stonks** | 🟢 Faible | Les 4 grandes feuilles (`Head`) peuvent se mêler au `Hat` (haut-de-forme) ou masquer la silhouette de profil. | Incliner légèrement la collerette vers l'arrière et placer le haut-de-forme bien dégagé au sommet. |
| **7** | **Dionée Croqueuse** | 🟠 Moyen-Élevé | La grande mâchoire (`Core`) doit bouger de façon lisible même avec un seul bloc `Core` (sans squelette facial lourd), et ses dents peuvent vite coûter trop de triangles. | Faire 6 à 8 grosses dents cartoon épaisses (pas 20 petites pointes) et animer la morsure par un vif basculement de `Core` + `Stem`. |
| **8** | **Citrouille Bunker** | 🟡 Moyen | Très large : risque que les deux demi-boucliers (`Limbs`) rentrent dans le corps large d'un autre hybride ou cachent le visage. | Écarter légèrement les demi-boucliers sur les côtés en garde basse et ne pas dépasser la largeur de `Noix GigaChad`. |
| **9** | **Orchidée Aimant** | 🟠 Moyen-Élevé | Les grands pétales en aimant en U (`Head`) + le casque DJ (`Hat`) peuvent se chevaucher ou paraître fragiles s'ils sont trop fins. | Faire des pétales-aimants bien épais et plats en U qui encadrent les côtés, avec le casque posé au-dessus sans les toucher. |
| **10** | **Maïs Popcorn** | 🟡 Moyen | Les grains de maïs individuels et les popcorns peuvent exploser le budget de triangles téléphone s'ils sont tous sculptés en relief. | Peindre la texture des grains proprement sur un cylindre simple et ne sculpter que 5 gros popcorns bien ronds dans `Hat`. |
| **11** | **Ananas Bass** | 🟡 Moyen | Les losanges d'ananas en 3D + les grilles d'enceintes + la crête de feuilles peuvent vite alourdir le maillage mobile. | Garder le corps d'ananas simple avec motifs peints en texture propre et 6 à 8 grosses feuilles épaisses pour la crête. |
| **12** | **Lotus Cristal** | 🟠 Moyen-Élevé | L'aspect "cristal / eau" ne doit **pas** utiliser de transparence empilée (lente sur téléphone) ni flotter au-dessus du sol (`Y = 0` obligatoire). | Utiliser des facettes opaques très brillantes aux couleurs dégradées cyan/blanc perle et poser solidement le nénuphar au sol. |
| **13** | **Banane Glissade** | 🟠 Moyen-Élevé | Une banane trop courbée décalerait les points d'attache (`Attach_Core`, `Attach_Hat`) et casserait les hybrides avec les plantes droites ; la peau lancée demande un petit objet piège au sol plus tard. | Garder la courbe douce autour de l'axe vertical central pour que tous les organes restent empilables sans flotter. |
| **14** | **Rafflésia Toxique** | 🟠 Moyen-Élevé | Fleur géante très large : ses 5 grands pétales (`Head`) risquent de dépasser la case ou d'étouffer des bras (`Limbs`) d'une autre espèce en hybride ; les taches en relief peuvent coûter cher en triangles. | Garder l'envergure sous 5,5 studs, incliner les pétales en coupe haute au-dessus des bras, et peindre la majorité des taches sur la texture. |
| **15** | **Dragonfruit Omega** | 🔴 Élevé | Beaucoup de petits détails (écailles pointues, graines noires, cornes, couronne, gantelets) : gros risque de dépasser 4 500 triangles et de rendre la silhouette illisible de loin. | Regrouper les écailles en quelques grandes formes nettes et épaisses, peindre les graines noires sur le plastron blanc (zéro géométrie par graine) et garder 3 couleurs dominantes claires. |

---

## 7. Suite Préparée (Création d'Images Uniquement — Zéro 3D pour l'Instant)

Tout le nécessaire pour créer les images de concept est prêt dans [PROMPTS_IMAGES_15_PLANTES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/PROMPTS_IMAGES_15_PLANTES.md) :

1. **Lot 1 prioritaire (`images/lot_01_prioritaires/`) :** `Menthe Chill`, `Aloe Docteur`, `Bambou Sniper` (à générer en premier pour valider le style visuel face aux 6 plantes actuelles).
2. **Lot 2 (`images/lot_02_plantes_04_a_09/`) :** `Piment Turbo`, `Oignon Pleureur`, `Trèfle Stonks`, `Dionée Croqueuse`, `Citrouille Bunker`, `Orchidée Aimant`.
3. **Lot 3 (`images/lot_03_plantes_10_a_15/`) :** `Maïs Popcorn`, `Ananas Bass`, `Lotus Cristal`, `Banane Glissade`, `Rafflésia Toxique`, `Dragonfruit Omega`.
4. **Planches comparatives (5 par 5) :** 3 prompts de groupe prêts pour vérifier que les 15 silhouettes, tailles et couleurs ne se ressemblent jamais côte à côte.
