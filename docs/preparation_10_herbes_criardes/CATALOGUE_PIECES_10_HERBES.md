# Catalogue des Pièces & Accessoires Réutilisables — Les 10 Herbes qui Crient

> **Dossier isolé :** `docs/preparation_10_herbes_criardes/` (aucune modification du jeu, ni de `blender/`, ni des modèles existants).  
> **Plan maître associé :** [PLAN_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md)  
> **Prompts images associés :** [PROMPTS_IMAGES_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PROMPTS_IMAGES_10_HERBES_CRIARDES.md)  
> **Objectif :** Accélérer la future fabrication Blender 5.3 (`weed_kit.py`), assurer une **cohérence visuelle lisse cartoon** sur les 10 herbes et tenir **60 FPS sur téléphone** avec `16` herbes vivantes simultanées dans la `WeedZone`.

---

## 1. Architecture Modulaire Légère & Mini-Rig Commun

Contrairement aux 4 herbes actuelles en 1 seul `MeshPart` statique, chaque nouvelle herbe est découpée en **`4 à 6` sous-parties propres** (pilotées côté client par `Motor6D` ou une mini-armature légère `5–7` os, `0` physique serveur, **`1` seul atlas PBR `512×512` par herbe**, **`0` Emissive**, **`0` transparence empilée**).

| Os / Pivot | Rôle mécanique & visuel | Règle d'ancrage Roblox |
| :--- | :--- | :--- |
| **`Root`** | Base exacte sous le tertre de terre (`0, 0, 0`, `minY = 0.000`). | Seule pièce **`Anchored = true`** (`CanCollide = false`), garantit `gap = 0.000` sur `WeedFloor`. |
| **`Roots_Mound`** | Tertre de terre, fissures et racines au ras du sol. | Fixe au sol (vibre/se fissure au tirage ; reste un instant au sol quand l'herbe sort de terre !). |
| **`Body_Core`** | Bulbe / torse + visage principal (pointant vers **`+X`**). | Pivot bas-centre sur le tertre : gère la respiration, le suivi du joueur (`±45°`), la descente (`Rougi-Pousse`) et l'étirement (`Scale Y`) à l'arrachage. |
| **`Mouth_Jaw`** *(ou `Brow_Angry`)* | Mâchoire inférieure mobile, bouche criarde ou bloc sourcils. | Enfant de `Body_Core` : s'ouvre en grand au cri, claque (`Rigol'Herbe`), tombe (`Choc-Racine`) ou fronce (`Ronce-Rage`). |
| **`Leaves_Crown`** | Couronne de feuilles, pétales, bonnet, chapeau truffe ou éclairs. | Pivot sommet de `Body_Core` (`Attach_Top`) : se hérisse, s'ouvre en éventail (`Diva-Fleur`) ou rebondit (`Ronfl'Herbe`). |
| **`Arm.L` / `Arm.R`** *(optionnel)* | Bras-feuilles, feuilles-oreilles, feuilles-mains ou bras-lianes. | Enfants latéraux de `Body_Core` : s'agitent en panique (`\o/`), prient, se referment devant le visage (`Rougi-Pousse`), boxent (`Ronce-Rage`) ou se cramponnent au sol (`Crampon-Pousse`). |
| **`Accessory_Top`** *(optionnel)* | Couronne royale (`Truffe-Roi`), diadème (`Diva-Fleur`), antenne ADN (`Choc-Racine`), bandeau (`Crampon-Pousse`). | Enfant de `Leaves_Crown` (ou `Body_Core`) : permet la bascule comique de la couronne de `Truffe-Roi` à `45 %` d'arrachage ! |

---

## 2. Les 7 Familles de Pièces & Accessoires Partagés (`weed_kit.py`)

### Famille 1 — Tertre de Terre & Racines (`Kit_RootsMound`)
- **Attache :** `Root` (`minY = 0.000`, face inférieure fermée proprement).
- **Budget cible :** `220 – 360` tris.
- **Herbes qui la partagent (10 / 10) :**
  1. **Gabarit Standard (4–5 racines souples) :** `Paniquille`, `Pitié-Pousse`, `Rigol'Herbe`, `Diva-Fleur` *(racines dorées)*.
  2. **Gabarit Large / Fissuré (terreau dodu) :** `Ronfl'Herbe` *(gros coussin chocolat)*, `Crampon-Pousse` *(tertre fissuré large + 5 griffes)*, `Choc-Racine` *(tertre ardoise veiné cyan)*.
  3. **Gabarit Nid Creusé :** `Rougi-Pousse` *(petit creux central propre pour laisser coulisser `Body_Core` de `35 %` sans clipping)*.
  4. **Gabarit Ornementé :** `Ronce-Rage` *(collerette de ronces enroulées)*, `Truffe-Roi` *(socle sombre + 4 grosses pépites-racines d'or)*.

### Famille 2 — Bulbe / Corps Organique Lisse (`Kit_BulbBody`)
- **Attache :** `Body_Core` (pivot au bas du bulbe, `Shade Smooth`, `0` facette anguleuse dure).
- **Budget cible :** `420 – 680` tris.
- **Herbes qui la partagent (8 / 10) :**
  1. **Profil Goutte Élancée :** `Paniquille`, `Choc-Racine`, `Diva-Fleur` *(plus haute et fine à la taille)*.
  2. **Profil Rond Dodu :** `Pitié-Pousse`, `Ronfl'Herbe` *(aplati et large)*, `Rougi-Pousse` *(bouton arrondi)*.
  3. **Profil Carré Musclé :** `Ronce-Rage` *(épaules en V)*, `Crampon-Pousse` *(trapu et large)*.
  *(Exceptions dédiées : `Rigol'Herbe` utilise un bulbe-tête rond posé sur sa tige à 3 bourrelets-ressorts ; `Truffe-Roi` utilise un pied de truffe galbé sous son gros dôme).*

### Famille 3 — Kit Yeux & Bouche Expressive (`Kit_FaceParts`)
- **Attache :** Face `+X` de `Body_Core` (bien avancés pour ne jamais s'enfoncer dans le bulbe).
- **Budget cible :** `280 – 480` tris (toute micro-expression comme cernes, joues striées, anneaux de choc ou veine de colère est peinte dans la texture `512×512`).
- **Herbes qui la partagent (10 / 10) :**
  - **Paire d'yeux bombés lisses + paupières :** asymétriques paniqués (`Paniquille`), géants aqueux (`Pitié-Pousse`), lourds mi-clos (`Ronfl'Herbe`, `Truffe-Roi`), en amande fuyants (`Rougi-Pousse`), plissés `> <` (`Rigol'Herbe`), furieux (`Ronce-Rage`, `Crampon-Pousse`), soucoupes rondes (`Choc-Racine`), grands yeux à 2 cils-virgules épais (`Diva-Fleur`).
  - **3 bouches modulaires :** *O criard avec langue* (`Paniquille`, `Rougi-Pousse`, `Diva-Fleur`), *Mâchoire articulée / Crocs / Sourire* (`Rigol'Herbe`, `Ronce-Rage`, `Crampon-Pousse`, `Choc-Racine`), *Bouche expressive compacte* (`Pitié-Pousse`, `Ronfl'Herbe`, `Truffe-Roi` avec dent en or).

### Famille 4 — Feuilles Charnues & Pétales Lisses (`Kit_FoliageLeaves`)
- **Attache :** `Leaves_Crown` (épaisseur minimale `>= 3 cm` réels pour rester lisibles sur écran `800×360` — **jamais de feuilles papier 2D**).
- **Budget cible :** `240 – 450` tris.
- **Herbes qui la partagent (10 / 10) :**
  1. **Feuille Pointue Bombée :** couronne hérissée (`Paniquille`), brosse punk (`Crampon-Pousse`), 6 feuilles-éclairs lisses (`Choc-Racine`).
  2. **Feuille Large Arrondie Souple :** oreilles de chiot (`Pitié-Pousse`), bonnet de nuit + feuilles-couette (`Ronfl'Herbe`), collerette de 3 pétales (`Rougi-Pousse`), boucles de bouffon (`Rigol'Herbe`).
  3. **Feuille / Pétale Majestueux :** griffes épineuses (`Ronce-Rage`), éventail de 7 gros pétales-boa (`Diva-Fleur`), cape-feuille pourpre épaisse + collerette royale (`Truffe-Roi`).

### Famille 5 — Bras-Feuilles & Membres Expressifs (`Kit_LeafArms`)
- **Attache :** `Arm.L` / `Arm.R` sur les flancs de `Body_Core`.
- **Budget cible :** `180 – 340` tris la paire.
- **Herbes qui la partagent (8 / 10) :**
  - **Petits bras-feuilles souples :** `Paniquille` (levés en panique), `Pitié-Pousse` (joints en prière), `Rigol'Herbe` (se tiennent le ventre), `Diva-Fleur` (pose tragique), `Truffe-Roi` (croisés fiers puis battants), `Choc-Racine` (courts et raides).
  - **Larges feuilles-mains boucliers :** `Rougi-Pousse` (arc de rotation calculé avec `4 cm` de marge devant les joues).
  - **Gros bras musclés :** `Ronce-Rage` (poings épineux de boxe), `Crampon-Pousse` (gros bras-lianes plantés au sol).
  *(Non utilisé sur `Ronfl'Herbe`, dont les 2 feuilles-couette reposent au sol).*

### Famille 6 — Coiffes & Couronnes Sommitales (`Kit_CrownTop`)
- **Attache :** `Accessory_Top` (sommet de `Leaves_Crown` ou de la tête, solide sans pièce flottante).
- **Budget cible :** `180 – 420` tris.
- **Herbes qui la partagent (7 / 10) :**
  1. `Paniquille` : gros bourgeon tulipe rose vif.
  2. `Pitié-Pousse` : petite pousse-goutte bleutée.
  3. `Ronfl'Herbe` : pompon-fleur crème au bout du bonnet de nuit.
  4. `Ronce-Rage` : gros cristal jaune-or serti dans un calice sombre.
  5. `Choc-Racine` : petit anneau-antenne ADN cyan/or relié par 2 tiges courtes solides.
  6. `Diva-Fleur` : diadème doré à gemme rubis.
  7. `Truffe-Roi` : grande couronne royale en or à 5 pointes + gemme cyan *(articulée pour basculer !)*.

### Famille 7 — Ornements Faciaux & Bandeaux (`Kit_FaceProps`)
- **Attache :** Front / nez de `Body_Core` (plaqués proprement sans flottement).
- **Budget cible :** `90 – 180` tris.
- **Herbes qui la partagent (4 / 10) :**
  1. `Crampon-Pousse` : bandeau de rebelle noué à 2 pans courts épais à l'arrière.
  2. `Ronce-Rage` : gros sourcils obliques mobiles en relief.
  3. `Diva-Fleur` : lunettes papillon dorées relevées sur le front/nez.
  4. `Truffe-Roi` : monocle doré (ou lunettes de star MLG or) qui saute à `45 %` d'arrachage.

---

## 3. Matrice Rapide : Qui Réutilise Quoi ?

| # | Herbe | Tertre/Racines | Bulbe lisse | Yeux/Bouche | Feuilles | Bras-feuilles | Coiffe/Sommet | Ornement facial | Pièce unique signature | Budget cible |
| :-: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: |
| **1** | **Paniquille** | Standard | Goutte | O criard | Pointues | Souples `\o/` | Bourgeon rose | — | Bourgeon tulipe + grands yeux asymétriques | `1 750` tris |
| **2** | **Pitié-Pousse** | Standard | Rond dodu | Yeux géants | Oreilles | Prière joints | Pousse goutte | — | Grandes feuilles-oreilles tombantes | `1 800` tris |
| **3** | **Ronfl'Herbe** | Large dodu | Rond aplati | Mi-clos/Bâille | Bonnet+Couette | — | Pompon crème | — | Feuille-bonnet de nuit + couette au sol | `1 700` tris |
| **4** | **Rougi-Pousse** | Nid creusé | Bouton rond | Fuyants+Joues | 3 pétales | Feuilles-mains | — | — | Grandes feuilles-mains cache-visage | `1 950` tris |
| **5** | **Rigol'Herbe** | Standard | Tête ronde | Plissés+Dents | Boucles bouffon | Souples | — | — | Tige épaisse 3 bourrelets-ressorts | `2 050` tris |
| **6** | **Ronce-Rage** | Ronces | Carré V | Crocs furieux | 5 griffes | Poings boxe | Cristal or | Gros sourcils | 6–8 grosses épines vert acide + cristal | `2 350` tris |
| **7** | **Crampon-Pousse** | Fissuré+Griffes | Carré trapu | Défi/Effort | Brosse punk | Bras-lianes | — | Bandeau noué | Bras-lianes plantés au sol + 5 griffes | `2 450` tris |
| **8** | **Choc-Racine** | Fissuré cyan | Goutte | Soucoupes+Jaw | 6 éclairs | Courts raides | Antenne ADN | — | Mâchoire décrochée + couronne 6 éclairs | `2 400` tris |
| **9** | **Diva-Fleur** | Standard or | Élancé | Cils+Opéra | 7 pétales-boa | Pose drama | Diadème or | Lunettes papillon | Collerette-boa 7 pétales or/magenta | `2 550` tris |
| **10** | **Truffe-Roi** | Socle pépites | Pied truffe | Snob+Dent or | Cape+Collerette | Croisés fiers | Couronne or | Monocle/MLG | Dôme truffe 6–8 pépites + couronne basculante | `2 850` tris |

---

## 4. Règle des 3 Variations (A / B / C — Règle `3B` Très Encadrée)

Exactement comme pour les 15 plantes et les 15 zombies :
- **Même maillage de base et même mini-rig** sur A, B et C (**jamais** de nouveau corps complet).
- **Variation A (Base officielle) :** palette principale du plan, la plus lisible et contrastée sur la pelouse verte de la `WeedZone`.
- **Variation B (Secondaire / Saisonnier ou Météo) :** nouvelle palette de couleurs/textures `512×512` + **au plus 1 micro-détail léger** (ex. motif sur le bandeau, lunettes teintées, fleur secondaire, petites taches).
- **Variation C (Prestige / Shiny de Collection ou Événement) :** finitions riches (or, cristal, pastel irisé ou néon propre sans Emissive cassé) + **1 petit ornement prestige léger** sur `Accessory_Top` (ex. mini-étoile, double gemme, nœud doré) — respect strict du budget mobile et zéro clipping.

---

## 5. Mutualisation des Animations Client (`WeedAnimationClips` — Budget Mobile `60 FPS`)

Pour animer les 10 herbes fluidement à `60 FPS` sans alourdir le code client, on mutualise **6 briques d'animation procédurales/Slerp paramétrées** :
1. **`Idle_Breath` (3 rythmes) :** *Nerveux* (`Paniquille`, `Choc`), *Doux/Lent* (`Pitié`, `Ronfl'`, `Rougi`), *Rebond/Fier* (`Rigol'`, `Ronce`, `Crampon`, `Diva`, `Truffe`).
2. **`LookAtPlayer` (`<= 16` st) :** rotation douce Y (`±45°`) + légère inclinaison X de `Body_Core` vers le joueur local.
3. **`Approach_React` (4 archétypes) :** *Tremblement & Bras levés*, *Enfoncement & Feuilles fermées* (`Rougi`), *Garde / Cramponnage* (`Ronce`, `Crampon`), *Pose Royale / Drame* (`Diva`, `Truffe`).
4. **`Pull_Stretch` :** étirement vertical `Scale Y` + compression `X/Z` + ouverture `Mouth_Jaw` + secousses progressives (avec cran `50 %` pour `Crampon-Pousse` et bascule `Crown_Royal` à `45 %` pour `Truffe-Roi`).
5. **`PopOut_Vanish` :** saut vertical/arc hors du tertre `Roots_Mound` (le tertre reste `0,35 s` avant de disparaître) + rotation comique + rétrécissement dans un burst de particules.
6. **`Regrow_Spawn` :** apparition du tertre puis surgissement élastique (`EaseOutBack`) adapté à la personnalité (`0,30–0,65 s`).
