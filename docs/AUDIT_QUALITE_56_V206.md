# Audit Qualité Complet des 56 Personnages — Brainrot Garden (`Jardin1212` v206)

> **Baseline auditée :** Place `Jardin1212` (`placeId: 134785016459221`, `version 206`, strictement non publiée)  
> **Sources vérifiées :** Inspection live Studio (`archive/v206_baseline/studio_snapshot_v206.json`), inspection live Blender 5.3.1 GUI (`60` fichiers `*_gameready.blend`), Playtest Studio (`WeedZone` + `Plot_1`), et croisement avec `docs/INVENTAIRE_REFERENCES_V206.md` (`22/56` couvertures multi-angles complètes, `7/56` partielles, `27/56` vue maître + planches/fiches).  
> **Captures "Avant" :** `archive/v206_baseline/captures_avant/{studio,blender}/` et `docs/previews/quality_pass_v206/before/`.

---

## 1. Synthèse Exécutive & 4 Anomalies Critiques Découvertes en v206

L'audit comparatif croisé (références 2D vs scènes Blender GUI vs Studio Edit/Play) met en évidence un **fossé net de qualité** entre les images de référence (style jouet vinyle cartoon *GW2 / Brainrot*, volumes dodus, visages ultra-expressifs, textures riches) et une grande partie des modèles 3D v206 (particulièrement **Lots 2–3 Plantes/Herbes/Zombies**), ainsi que **4 défauts techniques majeurs** :

1. **Bug critique d'échelle des 8/10 nouvelles Herbes en Playtest (`0.44–1.06 st` au lieu de `1.82–3.53 st`) :**
   - Dans `ReplicatedStorage.Assets.Weeds`, 8 des 10 nouvelles herbes (`RougiPousse`, `RigolHerbe`, `CramponPousse`, `RonceRage`, `Paniquille`, `ChocRacine`, `DivaFleur`, `TruffeRoi`) possèdent `Model:GetScale() == 3.5714` (`1 / 0.28`), tandis que `PitiePousse`, `RonflHerbe` et les 4 anciennes herbes ont leurs maillages cuits à `Scale = 1.0`.
   - Or `src/server/WeedFarmService.luau:374` appelle `weedInstance:ScaleTo(randomScale)` (`0.85..1.25`), ce qui **écrase l'échelle `3.5714` et rétrécit ces 8 herbes par `3.57×`** en jeu ! Mesure réelle en Playtest : `RougiPousse` tombe à **`0.44` stud** de haut (`0.49 × 0.44 × 0.49 st`), `Paniquille` à `0.56 st`, `RigolHerbe` à `0.59 st`, `ChocRacine` à `0.96 st`, `TruffeRoi` à `1.06 st` — de minuscules points sur l'herbe à côté du joueur (`6.11 st`) !
2. **`CanQuery = false` sur `7/10` nouvelles Herbes (`RougiPousse`, `CramponPousse`, `RigolHerbe`, `RonceRage`, `ChocRacine`, `DivaFleur`, `TruffeRoi`) :**
   - Toutes les `BasePart`/`MeshPart` de ces 7 modèles ont `CanQuery = false` dans `ReplicatedStorage.Assets.Weeds` (contrairement aux 4 anciennes herbes, `PitiePousse` et `RonflHerbe`), nuisant au raycast/clic/tap mobile dans la `WeedZone`.
3. **Diagnostic de l'anomalie BBox `Z ~ 78.57–80.04 st` des Zombies Base 10 (`9/10` modèles) :**
   - Dans `ReplicatedStorage.Assets.Zombies`, `ZombieBasique`, `ZombieSprinter`, `ZombieBoss`, `ZombieConeTriple`, `ZombieBouclier`, `ZombieVRGlitch`, `ZombieInvoqueur`, `ZombieTresor` et `ZombieMini` (seul `ZombieCone` est centré) ont leur `RootPart` à `(0, 0, 0)` mais leurs `5` `Mesh_*_Mesh` (+ `FrontShield`) décalés à **`Position ≈ (5.3, 1.78..7.85, 76.0)`** avec `Orientation = (0, -166.7, 0)` et `visMinY = 1.0`. Cela étire `GetBoundingBox()` à **`[9.7–10.2, 7.9–12.1, 78.6–80.0]` studs** (au lieu de `~[1.5, 4.5, 2.0]`).
   - De plus, **les 25 zombies** portent un `RootPart` invisible de taille `[7.143, 7.143, 3.571]` centré à `(0, 0, 0)` (descendant jusqu'à `Y = -3.571`), qui gonfle artificiellement la BBox de tous les zombies même après normalisation (`[7.14, 8.0–9.7, 3.57]`).
4. **Sous-consommation polygonale & géométrie primitive des Lots 1–3 + `_CategorySocle` :**
   - Les plantes Lots 1–3 tombent jusqu'à **`1 764–2 862` tris** (`LotusCristal` `1 764`, `MaisPopcorn` `1 862`, `DragonfruitOmega` `1 916`, `BananeGlissade` `2 038`), très loin des références (formes cylindriques/cubiques, absence d'écailles/grains/plis, collerettes réduites à des bâtons ou octogones plats, visages simplistes).
   - Les herbes tombent à **`1 078–1 654` tris** (`RonceRage` `1 078`, `CramponPousse` `1 092`, `ChocRacine` `1 232`, `RougiPousse` `1 252`) avec facettes visibles (`Shade Flat` partiel), bras à `24–48` tris et accessoires flottants (`CramponPousse` bandeau torus).
   - Les plantes Base 6 (`v4.5`) sont à `4 256–4 504` tris mais **`PistoSigma`** (`4 268` tris) diverge totalement de sa référence `blender/refs/PistoSigma_ref.png` (corps humanoïde GigaChad carré avec baskets au lieu d'un pisto-pois lisse à canon facial).
   - Enfin, `_CategorySocle` (`AssetRegistry.ApplyGeneVisuals`) ajoute un grand disque violet/PBR artificiel sous les plantes non-communes/élémentaires/catégorisées (à supprimer dès M1B).

---

## 2. Section Dédiée — Comparaison Chiffrée des Tailles (`WeedZone` vs Herbes vs Plantes vs Zombies vs Joueur)

Mesures exactes relevées dans `studio_snapshot_v206.json` (Edit) et en Playtest live (`steps/92` & `steps/98`) :

| Catégorie / Modèle | Hauteur Template Studio (`Y`, st) | Emprise Template (`X × Z`, st) | Hauteur Réelle Playtest (`Y`, st) | `GetScale()` | `CanQuery` | Diagnostic Taille & Lisibilité Mobile `800×360` |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Personnage Joueur (R15)** | — | — | **`6.11` st** *(~5.2 st debout)* | `1.0` | `true` | Référence taille joueur dans le Hub (`3.18 × 6.11 × 4.82 st`). |
| **`WeedZone` (décor / aire spawn)** | `12.55` (arche) | `46.73 × 48.21` *(aire utile `36 × 28` st)* | `36 × 28` st (`MAX_WEEDS = 16`) | `1.0` | — | Espacement actuel `4.8 st` (`16` tentatives puis repli aléatoire sans max-min). |
| **Anciennes Herbes (4 alias)** | **`2.51 – 2.88` st** | `2.08×2.34` à `2.67×2.66` | **`~2.13 – 3.59` st** | `1.0` | `true` | Lisibles et cliquables (`HerbeHurlante` `2.63`, `RonceBrainrot` `2.51`, `MandragoreDoree` `2.57`, `TruffeSkibidi` `2.88`). |
| `PitiePousse` (Lot 1, nouvelle) | `2.19` st | `2.00 × 2.00` | **`1.86 – 2.50` st** | `1.0` | `true` | Seule avec `RonflHerbe` à garder sa taille en jeu, mais reste un peu petite (`2.19` vs `2.63` st). |
| `RonflHerbe` (Lot 1, nouvelle) | `2.00` st | `2.04 × 2.39` | **`~2.33` st** | `1.0` | `true` | Trapue et lisible de près, mais basse au ras du sol (`2.00 st`). |
| `Paniquille` (Pilote, nouvelle) | `2.30` st | `2.00 × 2.16` | **`0.56 – 0.65` st** ⚠️ | `3.5714` | `true` | **Cassée par `ScaleTo(randomScale)` : 4× plus petite qu'en template !** |
| `RougiPousse` (Lot 2, nouvelle) | **`1.82` st** | `2.00 × 2.00` | **`0.44 – 0.57` st** ❌ | `3.5714` | **`false`** | **La pire du jeu : invisible sur téléphone (`0.44 st` = 7 % du joueur) + `CanQuery=false`.** |
| `CramponPousse` (Lot 2, nouvelle) | `2.06` st | `2.00 × 2.41` | **`~0.50 – 0.72` st** ❌ | `3.5714` | **`false`** | Minuscule en jeu + `CanQuery=false` + silhouette peu lisible. |
| `RigolHerbe` (Lot 2, nouvelle) | `2.16` st | `2.00 × 2.00` | **`0.59` st** ❌ | `3.5714` | **`false`** | Minuscule en jeu + `CanQuery=false`. |
| `RonceRage` (Lot 2, nouvelle) | `2.27` st | `2.00 × 2.29` | **`~0.55 – 0.79` st** ❌ | `3.5714` | **`false`** | Minuscule en jeu + `CanQuery=false`. |
| `ChocRacine` (Lot 3, nouvelle) | `2.90` st | `2.00 × 2.26` | **`0.96` st** ❌ | `3.5714` | **`false`** | Rare pourtant < 1 stud en jeu + `CanQuery=false`. |
| `DivaFleur` (Lot 3, nouvelle) | `3.25` st | `2.00 × 2.21` | **`~0.77 – 1.14` st** ❌ | `3.5714` | **`false`** | Rare pourtant ~0.9 st en jeu + `CanQuery=false`. |
| `TruffeRoi` (Lot 3, nouvelle) | `3.54` st | `2.46 × 2.32` | **`1.06` st** ❌ | `3.5714` | **`false`** | Légendaire pourtant ~1.0 st en jeu + `CanQuery=false`. |
| **Plantes (21 espèces)** | **`2.73 – 4.69` st** | `1.80×1.83` à `2.66×3.67` | `2.73 – 4.69` st | `1.0` | — | Base 6 (`2.73–3.65 st`) plus petites que Lots 1–3 (`3.90–4.69 st`). |
| **Zombies (25 espèces, visible)** | **`3.30 – 7.51` st** | `1.23×1.43` à `3.51×4.29` | `3.30 – 7.51` st | `3.5714` | — | Standard `~4.4–5.5 st`, `ZombieTitanChantier` `6.16 st`, `ZombieBoss` `7.51 st`. |

> **Cibles M5 recommandées :** Cuire la calibration à `Scale = 1.0` (`CanQuery = true` sur hitbox/maillages), relever les communes/peu communes à **`2.7–3.4 st`** et les rares/légendaires (`ChocRacine`, `DivaFleur`, `TruffeRoi`) à **`3.6–4.3 st`** (emprise `X/Z` bornée à `2.4–3.4 st`), `MIN_WEED_SPACING = 5.0–5.2 st` avec repli max-min sur `64` essais.

---

## 3. Audit Détaillé par Famille (Critères R1)

### 3.1 Les 21 Plantes (6 Organes Séparables)
- **Base 6 (`v4.5`, `4 256 – 4 504` tris) :**
  - `TournesolSkibidi` (`4 336`, note `7.0/10`) et `BombaBrainrot` (`4 434`, `6.0/10`) ont une identité claire mais souffrent d'un maillage un peu anguleux (`Core` carré/facettes sur `ChampiAcide` `4 504`, muscles facettés sur `NoixGigaChad` `4 260`, `CactusTungTung` `4 256` très allongé/tige simple).
  - **`PistoSigma` (`4 268`, `3.5/10`)** : **non conforme à sa référence** (`blender/refs/PistoSigma_ref.png`) — c'est un bonhomme vert carré avec baskets roses/cyan au lieu d'un pisto-pois à canon frontal et feuilles croisées !
- **Pilote & Lot 1 (`2 020 – 3 816` tris) :**
  - `MentheChill` (`3 816`, `7.0/10`) est le meilleur modèle expansion v206 (fidèle au concept doudoune/bonnet/gobelet), mais ses feuilles d'écharpe restent anguleuses et ses bottes/gobelet gagneraient en rondeur.
  - `AloeDocteur` (`2 834`, `4.8/10`), `PimentTurbo` (`2 388`, `4.5/10`), `TrefleStonks` (`2 280`, `4.2/10`), `BambouSniper` (`2 020`, `4.0/10`) ont de bons codes couleur mais des volumes trop tubulaires/cubiques et des détails manquants (plis de blouse, lunettes, dents/sourires, canon bambou).
- **Lots 2 & 3 (`1 764 – 3 562` tris) :**
  - Qualité insuffisante généralisée (`2.5 – 4.0/10`) : **`DragonfruitOmega`** (`1 916`, `2.5/10` — cube rose sans écailles ni collerette), **`LotusCristal`** (`1 764`, `2.6/10` — tube sans pétales de collerette ni visage expressif), **`MaisPopcorn`** (`1 862`, `2.7/10` — cylindre lisse sans grains ni sourire), **`BananeGlissade`** (`2 038`, `2.8/10` — veste en dalles plates, peau en bâtons), **`OignonPleureur`** (`2 516`, `3.2/10`), **`DioneeCroqueuse`** (`2 524`, `3.3/10`), **`CitrouilleBunker`** (`2 516`, `3.4/10`), **`AnanasBass`** (`2 862`, `3.6/10`), **`RafflesiaToxique`** (`2 314`, `3.5/10`), **`OrchideeAimant`** (`3 562`, `3.8/10`).
  - **Cible M3 :** `~5 000 – 9 000` tris (`6` organes fermés beaux en vue explosée Labo + greffe hybride sans clipping), `Shade Smooth` cartoon propre, visages sculptés expressifs, textures PBR `<= 512×512`.

### 3.2 Les 25 Zombies (Armature 17 os + 5 Sous-Meshes + `Equip_*`)
- **Base 10 (`4 232 – 6 224` tris) :**
  - Tous ont un rig `17` os fonctionnel et des têtes à `~2 068` tris mais des **torses ultra-boxy (`176–656` tris)**, des crânes trop sphériques (manque le modelé arcade sourcilière / pommettes / mâchoire de `basique_ref.png`), et **`9/10` présentent l'anomalie BBox Studio `Z ~ 78.6–80.0 st`** (`Mesh_*_Mesh` décalés en `Z = 76`).
  - `ZombieBoss` (`6 224`, `5.8/10`) et `ZombieCone` (`4 956`, `5.6/10`) restent les plus lisibles de loin, tandis que `ZombieBasique` (`5 140`, `4.4/10`), `ZombieMini` (`4 232`, `4.0/10`), `ZombieSprinter` (`5 280`, `4.6/10`), `ZombieTresor` (`5 016`, `4.5/10`), `ZombieInvoqueur` (`4 648`, `4.8/10`) manquent de relief textile et de proportions Fusion A.
- **Pilote & Lots 1–3 (`4 312 – 5 552` tris) :**
  - `ZombieInfirmier` (`5 386`, `6.2/10`) et `ZombieBarilTox` (`5 396`, `5.5/10`) sont les mieux réussis de l'expansion.
  - Les modèles Lots 1–3 partagent un corps cylindrique générique trop fin (`Mesh_Torso` `132–972` tris, jambes recyclées `1 420` tris), donnant un aspect « jouet tubulaire » très éloigné des références : **`ZombieMiroir`** (`5 228`, `2.8/10` — afro champignon + bouclier carré), **`ZombieGigogne`** (`5 202`, `2.9/10` — œuf rouge uni sans motifs folk ni nœud), **`ZombieParkour`** (`4 388`, `3.1/10` — torse tube `132` tris), **`ZombieTitanChantier`** (`5 552`, `3.4/10` — silhouette mince au lieu de colosse massif), **`ZombieCatapulte`** (`4 312`, `3.5/10`), **`ZombieTambour`** (`5 360`, `3.7/10`), **`ZombieRuche`** (`5 358`, `3.8/10`), **`ZombieFumee`** (`5 362`, `3.8/10`), **`ZombieAspiCash`** (`5 028`, `3.9/10`), **`ZombieCryo`** (`4 978`, `4.1/10`), **`ZombieRoller`** (`5 196`, `4.2/10`), **`ZombieBelier`** (`5 196`, `4.3/10`), **`ZombieChefMetal`** (`5 304`, `4.7/10`).
  - **Cible M4 :** `~6 000 – 11 000` tris (`ZombieBoss` / `ZombieTitanChantier` jusqu'à `12 000–14 000` si fluide mobile), correction BBox Base 10 (`RootPart` compact + `Mesh_*` centrés à `minY = 0`), animations `Ralenti/Gel`, `Soin/Boost`, `Victoire/Esquive` complètes.

### 3.3 Les 10 Herbes Criardes (+ 4 Alias)
- **Qualité actuelle critique (`2.0 – 5.8/10`)** : toutes les herbes Lots 2–3 sont à `1 078–1 654` tris avec des géométries facettées, des visages collés/plats, et **8/10 sont écrasées à `0.44–1.06 st` en jeu** (`ScaleTo` bug) + **7/10 `CanQuery = false`**.
- **Pires cas :** `RougiPousse` (`2.0/10`, `0.44 st` en jeu, `CanQuery=false`, `Arms_Blush` `24` tris, facettes), `CramponPousse` (`2.2/10`, bandeau torus flottant, 0 bouche, `CanQuery=false`), `DivaFleur` (`2.4/10`, cylindre doré + 7 hexagones plats, `CanQuery=false`), `RonceRage` (`2.5/10`, `1 078` tris, `CanQuery=false`), `RigolHerbe` (`2.6/10`, bouche marron plate, `0.59 st` en jeu), `ChocRacine` (`2.9/10`), `TruffeRoi` (`3.2/10`).
- **Meilleures herbes actuelles :** `Paniquille` (`5.2/10` visuellement mais `0.56 st` en jeu !), `RonflHerbe` (`5.4/10`), `PitiePousse` (`5.8/10`).

---

## 4. Table d'Audit Classée des 56 Personnages (du Plus Faible `#1` au Plus Réussi `#56`)

| Rang | Personnage | Type | Lot | Qualité actuelle (/10) | Défauts principaux | Triangles actuels | Triangles cible | Animations à améliorer | Priorité |
| :---: | :--- | :--- | :--- | :---: | :--- | :---: | :---: | :--- | :---: |
| **1** | `RougiPousse` | Herbe | Lot 2 | **2.0** | **`0.44 st` en jeu** (`ScaleTo` bug), `CanQuery=false`, pétales/tertre facettés, bras `24` tris, yeux cubiques | 1 252 | 4 200 | `idle`, `panique` (feuilles devant joues sans clipping), `cri`, `arrachage`, `récompense`, `disparition` | **P0 (Pilote)** |
| **2** | `CramponPousse` | Herbe | Lot 2 | **2.2** | **`~0.58 st` en jeu**, `CanQuery=false`, bandeau torus flottant, 0 bouche/sourcils, bras-cylindres 3 bâtons | 1 092 | 4 600 | `idle`, `panique` (cramponnement au sol), `cri`, `arrachage`, `disparition` | **P0** |
| **3** | `DivaFleur` | Herbe | Lot 3 | **2.4** | **`~0.90 st` en jeu**, `CanQuery=false`, tige cylindrique facettée, 7 pétales en hexagones plats, lunettes papillon absentes | 1 654 | 5 400 | `idle` (pose diva), `panique` (main au front sans clipping), `cri` (aigu), `arrachage` | **P0** |
| **4** | `RonceRage` | Herbe | Lot 2 | **2.5** | **`~0.65 st` en jeu**, `CanQuery=false`, œuf violet simple, épines/poings cubes (`78` tris), bouche plate sans crocs | 1 078 | 4 800 | `idle` (garde boxe), `panique`, `cri`, `arrachage` (secousses poings), `disparition` | **P0** |
| **5** | `DragonfruitOmega` | Plante | Lot 3 | **2.5** | Cube rose sans écailles ni sourire, 4 bâtons au dos au lieu de la collerette, bottes blocs, pas de texture dragonfruit | 1 916 | 7 800 | `apparition`, `idle`, `anticipation`, `attaque`, `capacité spéciale` (aura/orbe), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P0 (Pilote)** |
| **6** | `LotusCristal` | Plante | Lot 3 | **2.6** | Torse tube étroit, 0 collerette lotus autour de la tête, bras tubes fins, base disque à cailloux, visage plat | 1 764 | 7 200 | `apparition`, `idle`, `attaque`, `capacité spéciale` (cristaux lévitants), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P0** |
| **7** | `RigolHerbe` | Herbe | Lot 2 | **2.6** | **`0.59 st` en jeu**, `CanQuery=false`, sphère facettée, bouche marron plate sans langue, antennes cassées, bras `48` tris | 1 312 | 4 400 | `idle` (rebond ressort), `panique` (fou rire), `cri`, `arrachage` (stretch ressort) | **P0** |
| **8** | `MaisPopcorn` | Plante | Lot 2 | **2.7** | Cylindre jaune lisse sans texture grains, bouche marron sans dents, veste en dalles carrées, 6 boules simples | 1 862 | 6 800 | `apparition`, `idle`, `anticipation`, `attaque` (double tir), `capacité spéciale`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P0** |
| **9** | `ZombieMiroir` | Zombie | Lot 3 | **2.8** | **Afro champignon à 6 boules collées**, `Equip_MirrorShield` carré plat (`136` tris), torse tube blanc nu, lunettes épaisses | 5 228 | 8 200 | `apparition`, `idle`, `Walk`, `anticipation`, `Bite`, `ZSpecialCast` (reflet bouclier), `Hit`, `ralentissement`, `soin/boost`, `Death`, `victoire` | **P0 (Pilote)** |
| **10** | `BananeGlissade` | Plante | Lot 3 | **2.8** | Corps tube + dalles rouges plates en guise de hoodie, peau de banane en bâtons, skateboard basique, bonnet facetté | 2 038 | 6 400 | `apparition`, `idle` (équilibre skate), `déplacement`, `capacité spéciale` (lancer peau), `dégâts`, `ralentissement`, `mort`, `victoire` | **P0** |
| **11** | `ChocRacine` | Herbe | Lot 3 | **2.9** | **`0.96 st` en jeu**, `CanQuery=false`, antenne ADN flottante/anguleuse, éclairs en cônes droits, mâchoire sombre plate | 1 232 | 5 000 | `idle` (grésillement), `panique` (mâchoire -40°), `cri`, `arrachage` (fusée électrique) | **P0** |
| **12** | `ZombieGigogne` | Zombie | Lot 3 | **2.9** | Œuf rouge lisse sans motifs floraux peints ni nœud cyan sur capuche, bras tubes verts `384` tris, joint central sans relief | 5 202 | 7 600 | `apparition`, `idle`, `Walk`, `Bite`, `ZSpecialCast` (fissure/split), `Hit`, `ralentissement`, `Death`, `victoire` | **P0** |
| **13** | `ZombieParkour` | Zombie | Lot 1 | **3.1** | Torse tube `132` tris trop mince, coiffure 4 pointes collées, short/genouillères plats, perche fine (`80` tris) | 4 388 | 7 200 | `apparition`, `idle`, `Run`, `anticipation`, `ZPoleVault` (prise 2 mains sans clipping), `Hit`, `ralentissement`, `Death` | **P0** |
| **14** | `TruffeRoi` | Herbe | Lot 3 | **3.2** | **`1.06 st` en jeu**, `CanQuery=false`, chapeau lisse sans pépites/lamelles cyan marquées, cape plate `80` tris, bras `44` tris | 1 438 | 5 200 | `idle` (bras croisés hautains), `panique` (couronne bascule), `cri`, `arrachage` | **P0** |
| **15** | `OignonPleureur` | Plante | Lot 2 | **3.2** | Corps oignon trop lisse/petit, lunettes carrées, larmes géométriques rigides, 0 texture pelure nacrée | 2 516 | 6 200 | `apparition`, `idle` (sanglots), `capacité spéciale` (onde repoussante), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P1** |
| **16** | `DioneeCroqueuse` | Plante | Lot 2 | **3.3** | Mâchoire/visage plat sans profondeur buccale ni crocs sculptés, veste punk sans reliefs, feuilles latérales fines | 2 524 | 6 800 | `apparition`, `idle`, `anticipation`, `attaque` (morsure), `capacité spéciale`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P1** |
| **17** | `CitrouilleBunker` | Plante | Lot 2 | **3.4** | Citrouille sphérique peu côtelée, blindage/bouclier carré simpliste, bottes plates | 2 516 | 6 600 | `apparition`, `idle`, `capacité spéciale` (bouclier arrière), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P1** |
| **18** | `ZombieTitanChantier` | Zombie | Lot 3 | **3.4** | Silhouette beaucoup trop fine pour un Mini-Boss (corps identique aux normaux), rayures simples, épaulières collées | 5 552 | 10 500 | `apparition`, `idle`, `Walk`, `anticipation` (levée), `ZSlamDrill` (forage), `Hit`, `ralentissement`, `Death`, `victoire` | **P0** |
| **19** | `PistoSigma` | Plante | Base 6 | **3.5** | **Hors-référence `PistoSigma_ref.png`** (corps GigaChad carré + baskets au lieu du pisto-pois iconique à canon et feuilles) | 4 268 | 6 800 | `apparition`, `idle`, `anticipation`, `Shoot` (recul canon), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P0** |
| **20** | `RafflesiaToxique` | Plante | Lot 3 | **3.5** | Pétales rigides sans ondulation charnue, visage simple, manque les verrues/textures tachetées de la référence | 2 314 | 7 000 | `apparition`, `idle`, `anticipation`, `attaque` (nuage toxique), `capacité spéciale`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P1** |
| **21** | `ZombieCatapulte` | Zombie | Lot 1 | **3.5** | Torse tube `284` tris, casque/tablier plats, catapulte-pizza (`380` tris) simpliste et peu lisible, part pizza main gauche plate | 4 312 | 7 600 | `apparition`, `idle`, `Walk`, `anticipation`, `ZLobThrow`, `Bite`, `Hit`, `ralentissement`, `Death` | **P1** |
| **22** | `AnanasBass` | Plante | Lot 3 | **3.6** | Ananas trop lisse (0 losanges/texture ananas marqués), enceintes/casque audio blocs simples | 2 862 | 6 800 | `apparition`, `idle` (groove), `attaque` (onde sonore), `capacité spéciale`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P1** |
| **23** | `ZombieTambour` | Zombie | Lot 3 | **3.7** | Veste fanfare tubulaire sans épaulettes/franges sculptées, grosse caisse `188` tris simpliste, sifflet peu visible | 5 360 | 8 000 | `apparition`, `idle`, `Walk` (défilé), `ZSpecialCast` (frappe tambour), `Hit`, `ralentissement`, `soin/boost`, `Death` | **P1** |
| **24** | `OrchideeAimant` | Plante | Lot 2 | **3.8** | Pétales arrière trop petits, ressorts/aimants cubiques aux pieds, bras tubes minces, visor plat | 3 562 | 7 200 | `apparition`, `idle`, `capacité spéciale` (attraction aimant), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P1** |
| **25** | `ZombieRuche` | Zombie | Lot 3 | **3.8** | Sac-ruche petit (`214` tris) peu visible devant, veste utilitaire sans ceinture détaillée, antenne/parabole fine | 5 358 | 8 000 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (télécommande drones), `Hit`, `ralentissement`, `Death` | **P1** |
| **26** | `ZombieFumee` | Zombie | Lot 3 | **3.8** | Cagoule/tunique ninja trop lisse, 0 texture plis/bandages nets, bombes fumigènes basiques | 5 362 | 7 600 | `apparition`, `idle`, `Run` (course ninja), `ZSpecialCast` (lancer fumée), `victoire/esquive`, `Hit`, `ralentissement`, `Death` | **P1** |
| **27** | `ZombieAspiCash` | Zombie | Lot 2 | **3.9** | Réservoir sac sans relief pièces, tuyau rigide/fin, tenue uniforme plate | 5 028 | 7 800 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (aspiration orbes), `Hit`, `ralentissement`, `Death` | **P1** |
| **28** | `BambouSniper` | Plante | Lot 1 | **4.0** | Chapeau conique simple, tige bambou peu segmentée, fusil-sarbacane fin, trépied simpliste | 2 020 | 6 000 | `apparition`, `idle`, `anticipation`, `Shoot` (tir sniper), `dégâts`, `ralentissement`, `mort`, `victoire` | **P1** |
| **29** | `ZombieMini` | Zombie | Base 10 | **4.0** | **BBox Studio `Z=78.57 st`**, torse `176` tris minimaliste, crâne sphérique générique | 4 232 | 6 400 | `apparition`, `idle`, `Run`, `Bite`, `Hit`, `ralentissement`, `Death` | **P1** |
| **30** | `ZombieCryo` | Zombie | Lot 2 | **4.1** | Parka sans volumes matelassés/fourrure lisse, bonbonne cryo simple, canon court peu lisible | 4 978 | 7 800 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (souffle gel), `Hit`, `ralentissement`, `Death` | **P1** |
| **31** | `TrefleStonks` | Plante | Lot 1 | **4.2** | Costume en bloc droit, feuilles trèfle fines, mallette or cubique, visage peu expressif | 2 280 | 6 200 | `apparition`, `idle`, `capacité spéciale` (aura stonks), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P1** |
| **32** | `ZombieRoller` | Zombie | Lot 2 | **4.2** | Casque/lunettes épais, patins simplistes, torse gilet plat `248` tris, posture raide | 5 196 | 7 600 | `apparition`, `idle`, `Run` (glisse roller), `ZSpecialCast` (changement ligne), `Hit`, `ralentissement`, `Death` | **P1** |
| **33** | `ZombieBelier` | Zombie | Lot 2 | **4.3** | Porte de frigo rectangulaire trop petite (`376` tris), blouson cuir sans volume/col, casque basique | 5 196 | 7 800 | `apparition`, `idle`, `Walk`, `anticipation`, `ZRamCharge` (charge), `Hit`, `ralentissement`, `Death` | **P1** |
| **34** | `ZombieBasique` | Zombie | Base 10 | **4.4** | **BBox Studio `Z=78.76 st`**, tête sphérique lisse loin de `basique_ref.png` (pommettes/mâchoire), veste boxy (`572` tris) | 5 140 | 7 400 | `apparition`, `idle`, `Walk`, `anticipation`, `Bite`, `Hit`, `ralentissement`, `Death`, `victoire` | **P0** |
| **35** | `PimentTurbo` | Plante | Lot 1 | **4.5** | Veste moto cubique, pots d'échappement simples, piment peu galbé, drapeaux raides | 2 388 | 6 400 | `apparition`, `idle`, `capacité spéciale` (boost vitesse), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P1** |
| **36** | `ZombieTresor` | Zombie | Base 10 | **4.5** | **BBox Studio `Z=78.76 st`**, coffre posé sur un corps basique générique, tête lisse sans expression avide | 5 016 | 7 600 | `apparition`, `idle`, `Walk`, `Bite`, `Hit`, `ralentissement`, `Death` | **P1** |
| **37** | `ZombieSprinter` | Zombie | Base 10 | **4.6** | **BBox Studio `Z=78.70 st`**, torse débardeur `344` tris plat, bandeau/tête loin de `sprinter_ref.png` | 5 280 | 7 400 | `apparition`, `idle`, `Run`, `Bite`, `Hit`, `ralentissement`, `Death` | **P1** |
| **38** | `ZombieChefMetal` | Zombie | Lot 2 | **4.7** | Tablier rigide devant les cuisses, marmite simple, pantalon à carreaux texturé basique, louche fine | 5 304 | 7 800 | `apparition`, `idle`, `Walk`, `Bite` (poêle), `Hit`, `ralentissement`, `Death` | **P1** |
| **39** | `AloeDocteur` | Plante | Lot 1 | **4.8** | Blouse blanche anguleuse, collerette feuilles d'aloe peu galbée, croix/stéthoscope très géométriques | 2 834 | 6 400 | `apparition`, `idle`, `capacité spéciale` / `soin/boost` (pulsation soin), `dégâts`, `ralentissement`, `mort`, `victoire` | **P1** |
| **40** | `ZombieInvoqueur` | Zombie | Base 10 | **4.8** | **BBox Studio `Z=79.00 st`**, robe de sorcier tubulaire `300` tris sans plis, chapeau simple | 4 648 | 7 800 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (invocation), `Hit`, `ralentissement`, `Death` | **P1** |
| **41** | `ZombieVRGlitch` | Zombie | Base 10 | **4.9** | **BBox Studio `Z=78.82 st`**, torse `308` tris plat, casque VR épais mais corps générique | 4 988 | 7 400 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (téléport glitch), `Hit`, `ralentissement`, `Death` | **P1** |
| **42** | `ZombieBouclier` | Zombie | Base 10 | **5.0** | **BBox Studio `Z=78.86 st`**, torse `308` tris boxy, `FrontShield` simple, casque basique | 5 212 | 7 600 | `apparition`, `idle`, `Walk`, `Bite`, `Hit`, `ralentissement`, `Death` | **P1** |
| **43** | `ChampiAcide` | Plante | Base 6 | **5.0** | Core carré avec facettes marquées, taches chapeau trop anguleuses, bonbonnes/canons un peu bruts | 4 504 | 6 800 | `apparition`, `idle`, `anticipation`, `ShootL`/`ShootR`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P2** |
| **44** | `ZombieConeTriple` | Zombie | Base 10 | **5.1** | **BBox Studio `Z=78.87 st`**, torse `352` tris plat, empilement 3 cônes sympa mais rigide | 4 800 | 7 200 | `apparition`, `idle`, `Walk`, `Bite`, `Hit`, `ralentissement`, `Death` | **P2** |
| **45** | `Paniquille` | Herbe | Pilote | **5.2** | **`0.56 st` en jeu** (`ScaleTo` bug !), feuilles du sommet un peu fines/plates, silhouette Blender correcte | 2 200 | 4 800 | `idle`, `panique` (yeux asymétriques), `cri`, `arrachage` (stretch), `récompense`, `disparition` | **P1** |
| **46** | `NoixGigaChad` | Plante | Base 6 | **5.3** | Facettes low-poly très visibles sur les pectoraux, bras et mâchoire (manque `Shade Smooth` / bevels propres) | 4 260 | 6 800 | `apparition`, `idle`, `capacité spéciale` (flex bouclier), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P2** |
| **47** | `RonflHerbe` | Herbe | Lot 1 | **5.4** | Bonnet un peu anguleux aux plis, tertre hexagone plat, bulle simple (`2.00 st` un peu basse) | 1 574 | 4 400 | `idle` (ronflement + bulle), `panique` (sursaut réveil), `cri`, `arrachage` | **P2** |
| **48** | `CactusTungTung` | Plante | Base 6 | **5.4** | Silhouette un peu maigre/cylindrique, épines minuscules peu visibles, batte/Deagles un peu carrés | 4 256 | 6 800 | `apparition`, `idle`, `anticipation`, `ShootL`/`ShootR`, `dégâts`, `ralentissement`, `mort`, `victoire` | **P2** |
| **49** | `ZombieBarilTox` | Zombie | Lot 2 | **5.5** | Baril jaune bien lisible mais tenue ouvrier tubulaire et masque à gaz simplifié | 5 396 | 8 000 | `apparition`, `idle`, `Walk`, `ZSpecialCast` (jet acide), `Hit`, `ralentissement`, `Death` | **P2** |
| **50** | `ZombieCone` | Zombie | Base 10 | **5.6** | Seul Base 10 centré à `(0,0,0)`, cône lisible mais torse `512` tris boxy et tête sphérique | 4 956 | 7 200 | `apparition`, `idle`, `Walk`, `Bite`, `Hit`, `ralentissement`, `Death` | **P2** |
| **51** | `ZombieBoss` | Zombie | Base 10 | **5.8** | **BBox Studio `Z=80.04 st`**, présence forte (`2.1 m`) mais dents en grille plate, jambes tubes et veste boxy | 6 224 | 11 000 | `apparition` (BossArrival), `idle`, `Walk`, `anticipation`, `BossStomp`, `Hit`, `ralentissement`, `Death` | **P1** |
| **52** | `PitiePousse` | Herbe | Lot 1 | **5.8** | Exprime bien l'émotion et garde sa taille (`2.19 st`), mais facettes visibles sur les yeux/tertre et oreilles fines | 1 516 | 4 400 | `idle` (tremblement), `panique` (supplication), `cri`, `arrachage`, `disparition` | **P2** |
| **53** | `BombaBrainrot` | Plante | Base 6 | **6.0** | Bon style général et canon/dynamites fun, mais Core/Limbs anguleux et étincelles en pics rigides | 4 434 | 6 800 | `apparition`, `idle`, `anticipation`, `Shoot` (lancer dynamite), `dégâts`, `ralentissement`, `mort`, `victoire` | **P2** |
| **54** | `ZombieInfirmier` | Zombie | Pilote | **6.2** | Meilleur zombie actuel (blouse, sac médical, seringue, pansement), mais tête sphérique simple et jambes tubulaires | 5 386 | 8 200 | `apparition`, `idle`, `Walk`, `ZHealCast`, `Bite`, `Hit`, `ralentissement`, `soin/boost`, `Death` | **P2** |
| **55** | `MentheChill` | Plante | Pilote | **7.0** | Modèle expansion le plus fidèle, mais feuilles d'écharpe encore facettées, gobelet/paille simples et bottes anguleuses | 3 816 | 6 600 | `apparition`, `idle`, `anticipation`, `Shoot`, `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P2** |
| **56** | `TournesolSkibidi` | Plante | Base 6 | **7.0** | Meilleur modèle actuel (visage fun, lunettes MLG, pétales riches, auréole), mérite un lissage joues/tige et pétales plus charnus | 4 336 | 6 800 | `apparition`, `idle`, `capacité spéciale` (éjection orbe), `dégâts`, `ralentissement`, `soin/boost`, `mort`, `victoire` | **P2** |

### 4.1 Alias Hérités (`Weeds` Legacy `v119–v125` — Compatibilité)
| Alias Studio | Pointe vers | Triangles actuels | Hauteur Studio (`Y`, st) | `CanQuery` | Statut |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `HerbeHurlante` | `Paniquille` | 2 134 | 2.63 | `true` | Préservé ; taille correcte en jeu (`Scale = 1.0`). |
| `RonceBrainrot` | `RonceRage` | 1 686 | 2.51 | `true` | Préservé ; taille correcte en jeu (`Scale = 1.0`). |
| `MandragoreDoree` | `DivaFleur` | 2 294 | 2.57 | `true` | Préservé ; taille correcte en jeu (`Scale = 1.0`). |
| `TruffeSkibidi` | `TruffeRoi` | 2 236 | 2.88 | `true` | Préservé ; taille correcte en jeu (`Scale = 1.0`). |

---

## 5. Recommandation du Trio Pilote pour Milestone M2

Pour verrouiller la barre de qualité sur les 3 types de personnages avant de traiter les lots M3–M5, le trio pilote recommandé est :

1. **Plante Pilote : `DragonfruitOmega`** *(Rang #5, `2.5/10`, `1 916` tris → cible `~7 800` tris)*
   - **Pourquoi :** C'est la plante la plus faible de l'expansion avec un énorme écart visuel par rapport à sa magnifique référence (`22/22` PNG + `fiche_variations.md`), elle possède des organes très riches (`Base` sneakers, `Stem` torse écailles blanches/or, `Limbs` bras à manchettes or, `Core` visage dragon, `Head` large collerette feuilles pointues, `Hat` cornes + couronne or) qui prouveront la robustesse de la vue explosée du Labo, des greffes hybrides et du lissage cartoon à `~7 800` tris.
   - *(Alternative possible : `MaisPopcorn` `1 862` tris si l'on veut tester un tireur double-canon dès M2.)*
2. **Zombie Pilote : `ZombieMiroir`** *(Rang #9, `2.8/10`, `5 228` tris → cible `~8 200` tris)* — *ou **`ZombieBasique`** (`4.4/10`, Base 10)*
   - **Pourquoi `ZombieMiroir` :** C'est le zombie le plus faible visuellement (`afro champignon`, `bouclier miroir carré plat`, `torse nu sans costume disco`), représentant parfaitement les défis des Lots 1–3 (chevelure afro sculptée optimisée `< 700` tris, lunettes étoile sans transparence empilée, costume disco + médaillon, `Equip_MirrorShield` courbé détachable sur rig `17` os + `5` sous-meshes).
   - *(Note : si l'équipe préfère assainir le rig canonique Base 10 dès M2, `ZombieBasique` reste l'alternative idéale.)*
3. **Herbe Pilote : `RougiPousse`** *(Rang #1, `2.0/10`, `1 252` tris → cible `~4 200` tris, `0.44 st` en jeu → `~2.8–3.0 st`)*
   - **Pourquoi :** Classée **#1 la plus faible des 56 personnages**, elle cumule tous les défauts critiques de la famille Herbes (`0.44 st` en Playtest, `CanQuery = false`, facettes, bras `24` tris). Réussir `RougiPousse` (taille lisible `~2.9 st`, `Scale = 1.0`, `CanQuery = true`, joues/yeux anime lisses, feuilles-mains sans clipping + animation d'arrachage et cri sur mobile `800×360`) verrouillera immédiatement le standard M5.
