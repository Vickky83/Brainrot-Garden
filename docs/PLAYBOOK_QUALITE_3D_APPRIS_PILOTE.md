# Playbook Qualité 3D & Pipeline Rapide — Capitalisation du Pilote (`7/7`)

> **Objectif :** Capitaliser **tout ce qui a été appris et validé** sur les 7 personnages du Pilote (`RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique`) pour que **les 49 personnages restants** atteignent le standard **PvZ Garden Warfare 2 / Vinyl Chaos Pop** dès le Round 1/2, en lots maîtrisés de **`<= 10` personnages**.

---

## 1. Découpage Obligatoire des 49 Personnages Restants en 5 Lots (`10 + 10 + 10 + 10 + 9`)

| Lot | Composition (`<= 10`) | Focus Qualité Principal |
| :--- | :--- | :--- |
| **Lot 1 (10 Plantes — Priorité P0/P1)** | `AnanasBass`, `BananeGlissade`, `OrchideeAimant`, `TrefleStonks`, `AloeDocteur`, `CitrouilleBunker`, `OignonPleureur`, `DragonfruitOmega`, `MentheChill`, `CactusTungTung` | 6 organes séparables, zéro barre au cou, mains tenant les armes/accessoires, visages sculptés, zéro `_CategorySocle` |
| **Lot 2 (10 Plantes/Zombies — Plantes Restantes + Zombies P0)** | **5 Plantes restantes :** `PistoSigma`, `NoixGigaChad`, `ChampiAcide`, `BombaBrainrot`, `TournesolSkibidi` + **5 Zombies P0 :** `ZombieGigogne`, `ZombieTambour`, `ZombieTitanChantier`, `ZombieParkour`, `ZombieCone` | Finition des 21/21 Plantes + refonte totale `Mesh_Body` continu 17 os des 5 premiers Zombies (repartir de `v206` + Réf, zéro tête clonée) |
| **Lot 3 (10 Zombies — Vague Spéciaux & Équipements)** | `ZombieInfirmier`, `ZombieCatapulte`, `ZombieRoller`, `ZombieChefMetal`, `ZombieBelier`, `ZombieConeTriple`, `ZombieBouclier`, `ZombieSprinter`, `ZombieVRGlitch`, `ZombieInvoqueur` | `Mesh_Body` continu, jonctions invisibles, `17` os (`Hat` inclus), équipements gameplay séparables propres |
| **Lot 4 (9 Zombies + 1 Herbe — Bouclage 25/25 Zombies)** | **9 Zombies restants :** `ZombieTresor`, `ZombieMini`, `ZombieCryo`, `ZombieBoss`, `ZombieBarilTox`, `ZombieAspiCash`, `ZombieRuche`, `ZombieFumee`, `ZombieMiroir` + **1 Herbe :** `CramponPousse` | Finition des 25/25 Zombies (Boss imposant + armures/équipements nets) + lancement des Herbes Criardes |
| **Lot 5 (9 Herbes Criardes — Bouclage 10/10 Herbes)** | `ChocRacine`, `DivaFleur`, `RougiPousse`, `RigolHerbe`, `TruffeRoi`, `RonceRage`, `RonflHerbe`, `PitiePousse`, `Paniquille` *(+ synchro 4 alias legacy `HerbeHurlante`, `RonceBrainrot`, `MandragoreDoree`, `TruffeSkibidi`)* | Grande lisibilité mobile (`3.2–4.6` st selon rareté), hitbox/clic confortables téléphone, visages expressifs drôles, zéro palette carrée |

*Règle : Chaque lot de `<= 10` fait l'objet d'un brief Nano Banana groupé avant lancement, de builds hybrides parallèles (`3–4` CLI + vitrine live Blender), d'audits zone par zone et d'une présentation claire à l'utilisateur.*

---

## 2. Règles d'Or 3D, Matériaux & UV Apprises sur le Pilote (À Appliquer Dès le Round 1)

### A. Visages, Yeux, Bouches & Coiffes (Ce qui fait qu'un modèle est « beau »)
1. **Yeux enfoncés sous arcades sculptées (`Head`/`Core`) :** **INTERDICTION** des demi-sphères posées/collées façon « balles de ping-pong ». Toujours creuser des **orbites propres** surmontées d'arcades sourcilières en V ou galbées sculptées dans le volume.
2. **Bouches larges + Dents 3D individuelles :** jamais d'autocollant plat blanc ni de tiret `—` inexpressif. Toujours creuser une cavité buccale sombre + **vraies dents 3D séparées** avec sillons interdentaires + langue courbée naturelle.
3. **Coiffes & Casques enveloppants (`Hat`) :** les casques, capuches et chapeaux doivent **descendre bas sur les tempes/joues** et épouser le crâne (zéro « coquille d'œuf » ou calotte perchée tout en haut).

### B. Matériaux par Famille (Zéro Plastique Terne, Zéro Jade Mou sur Cristal)
1. **Cristaux, Gemmes & Glace (`LotusCristal`, `ZombieCryo`, `ChocRacine`, etc.) :**
   - Toujours en **vrais prismes polyédriques à facettes planes nettes** (`flat shading` / `face.smooth = False` + split edges pour conserver les normales dures dans `.glb` et Roblox !).
   - **Jamais lisses comme du jade/savon**. Fort contraste chromatique entre facettes lumineuses (cyan/glace) et facettes ombrées (saphir profond), `roughness 0.04–0.06`, **`0` Emissive**.
2. **Organes végétaux & Porcelaine :** `smooth shading` propre, couleurs **franches et saturées** (vert toxique profond, corail lumineux, maïs doré — jamais vert pastel pâle), peintes avec des tuiles Nano Banana + gradients doux.
3. **Vêtements, Cuirs & Vestes Biker (`DioneeCroqueuse`, `PimentTurbo`, `Zombie*`) :**
   - Silhouettes **cintrées à la taille et carrées aux épaules** (jamais un cylindre ou tonneau vu de face comme de dos).
   - **Revers épais, poches décollées, plis doux, coutures et clous métalliques lisibles**, ourlets/bordures crantées ou déchirées selon la référence.
4. **Torse nu / Musculature végétale (`DioneeCroqueuse`, `NoixGigaChad`) :**
   - Reliefs pectoraux/abdos **sculptés en continu** dans la surface du torse (zéro boule ou sphère collée sur le ventre).

### C. UV, Atlas PBR & Tuiles Nano Banana
1. **Tuiles peintes Nano Banana (`image-generator`) :** demandées en **lots groupés de 10 personnages**, 100 % flat albedo seamless, converties en `.png` sous `blender/assets/rework_v228/nano_banana_tiles/<Perso>/`.
2. **Coutures UV (`seam_offset`) :** **TOUJOURS placées à l'arrière ou côté caché** (`theta = pi` ou face interne), jamais au milieu du visage, du front ni du dos visible avec gradient cassant.
3. **Atlas `1024×1024` (`uv_atlas_compositor.py` + `self_check_atlas`) :** **`0.0%` UV overlap**, **`0.0%` OOB**, **`>= 6 px` margin / `100%` dilation**, **`0` Emissive texture (`hasEmissiveTexture = false`)**, décals SSAA 2× nets.

### D. Contrats Techniques Stricts par Catégorie
1. **Plantes (`6` organes `Organ_{Base,Stem,Limbs,Core,Head,Hat}`) :**
   - **ZÉRO barre ou anneau horizontal** traversant le cou ou donnant l'impression que les organes sont embrochés (`PimentTurbo` R3 → R4). Utiliser de vraies feuilles séparées ou collerettes organiques nettes.
   - **Mains à doigts sculptés** tenant réellement l'arme/outil sans traverser le torse (`BambouSniper`, `MaisPopcorn`).
   - **Sockets GLB exacts** exportés (`export_extras=True`), `Muzzle_*` centré au millimètre (`<= 0.001 m`), `Organ_Core/Limbs/Head` marqués `PreserveAuthoredSockets = true` dans Studio.
   - **Vue éclatée propre :** bras `Organ_Limbs` franchement écartés (`±0.46 m`) et les 6 organes lisibles individuellement.
   - **Zéro `_CategorySocle`** (repos direct sur la pelouse `minY = 0.0`).
2. **Zombies (`Mesh_Body` continu + Armature `17` os exacts avec `Hat`) :**
   - **Toujours repartir du design `v206` + Référence** (ne jamais cloner le gabarit `v228`), avec **`Mesh_Body` continu sans découpe mannequin** (jonctions cou, épaules, poignets, taille, chevilles lisses et naturelles) + test **`rig_stress` sans déformation/déchirure**.
   - Seuls les équipements gameplay restent séparables.
   - Calibration Studio `RootPart` + `ScaleTo(1/0.28)` avec `WorldPivot` aligné sur `(Thigh.L - Thigh.R)` AVANT `ScaleTo` (sinon `Root` dérive en `Y` !).
3. **Herbes qui crient :**
   - Taille agrandie et lisible sur mobile (`800×360`), bras/feuilles arrondies et texturées (zéro palette carrée), `CanQuery = true` sur visibles.

---

## 3. Workflow Rapide Validé (Mode Hybride Parallèle + Studio)
1. **Préparation Lot (`<= 10`) :** Brief groupé des tuiles Nano Banana + liste des références exactes (`Référence` + `v206` si meilleur).
2. **Compétition Parallèle (`3–4` Blender CLI `--background`) :**
   - Génération `CandA` (fidèle) vs `CandB` (stylisé) avec éclairage `AgX` 3-points unifié, cadrage ~75 %, planche 5 colonnes + vue éclatée / `rig_stress`.
   - Tech Gate automatique (`qa_check(profile="roblox")`, `self_check_atlas`, `verify_glb_budget`, vérification sockets GLB).
   - Juge Beauté + Critique Zone par Zone → Polish immédiat ou fusion A+B si nécessaire.
3. **Vitrine Live Blender (`Blender_Official` MCP) :** chargement en mode `MATERIAL` (`read_homefile(use_empty=True, use_factory_startup=True)`) + capture/vidéo devant l'utilisateur.
4. **Intégration Studio Automatisée & Règle Anti-Régression `PlantParts` :**
   - Extraction JSON des sockets depuis `*_winner.blend` (`Organ_` retiré avant `<Slot>_`) → Upload Open Cloud `/assets/v1/assets` → Calibration automatique dans `Jardin1212` (`studio_calibrate_batch.luau`).
   - **Synchronisation DOUBLE OBLIGATOIRE pour chaque plante modulaire :** mettre à jour **`ReplicatedStorage.Assets.Plants.<Espece>`** ET copier chacun des 6 `Organ_<Slot>` (en détruisant tout `Motor6D` interne résiduel, avec `Anchored=true, CanCollide=false, Massless=false`, `ReworkVersion`, `OpenCloudAssetId` et sockets conservés) vers **`ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Heads,Limbs,Hats}/<Espece>`** — car `PlantAssembler.AssemblePlant` (parcelles en jeu, Labo, hybrides) lit exclusivement `Assets.PlantParts` !
   - Vérification automatique des portraits **Boutique** / **Codex** (`ViewportFrame`s sans texture cassée) + contrôle visuel **en Playtest sur la pelouse** (plantes pures, hybride + `ZombieBasique`/zombies) avant toute sauvegarde (`save_place`).
   - Sync des modules Luau modifiés (`PlantAnimationClips`, etc.) via `ScriptEditorService:UpdateSourceAsync` → Playtest + `800×360` FPS + `selene`/`stylua`.


---

## Règles Complémentaires Validées Post-Pilote (`2026-12-17`)

### 10. Grille Officielle de Rugosité **Mat-Velouté *PvZ GW2* pour Roblox PBR**
*(Objectif : supprimer définitivement l'aspect plastique brillant en plein jour tout en gardant un éclat ciblé sur les matériaux qui doivent briller.)*

- **`default_roughness` par défaut** (`uv_atlas_compositor.py` & `blender_pilot_common.py`) : **`0.78`**.
- **Barème strict par famille de matériau (`tex_recipe_*.json`) :**
  1. **Tissu, costume, pantalon, paille tressée, bois, racines, écorce, popcorn, toile mate :** **`0.82 – 0.92`** (vrai mat cartoon feutré).
  2. **Peau végétale, peau zombie, pétales, feuilles, grains de maïs, toile baskets :** **`0.72 – 0.84`** (velouté doux, zéro reflet plastique).
  3. **Casques, cuir biker semi-satiné, caoutchouc semelles :** **`0.55 – 0.68`** (satiné contrôlé).
  4. **Brillant UNIQUEMENT là où c'est justifié :** cristaux prismatiques (`LotusCristal`), verres/lentilles/lunettes et métal chromé (échappements, clous, zips, visières) : **`0.12 – 0.28`**.

### 11. Périmètre Réduit — Herbes Qui Crient (`2 / 10` uniquement)
- **Seules 2 herbes** possèdent un design PNG finalisé dans `docs/preparation_10_herbes_criardes/images/ETAT_REPRISE_IMAGES.md` :
  1. **`01_Paniquille`** (`19/19` PNG complets)
  2. **`02_PitiePousse`** (`19/19` PNG complets)
- **Les 8 autres herbes** (`03_RonflHerbe` à `10_*`) **ne doivent PAS être refaites ni inventées** tant que leur PNG de référence n'est pas finalisé : conserver leur modèle existant tel quel.

### 12. Archivage Obligatoire des Kits Sources « Prêts pour Variantes » (`archive/v6_production_kits/`)
Pour chaque personnage validé (Pilotes + Lots 1 à 5), créer systématiquement un dossier `archive/v6_production_kits/<lot>/<Personnage>/` contenant :
- `build_<Personnage>.py` + historique écrit des étapes ayant mené au design final,
- `<Personnage>_final.blend` (6 organes ou armature 17 os + sockets intacts),
- `uv_layout.json` + `tex_recipe.json` (clonables en `tex_recipe_frutiger_aero.json` ou autre thème),
- toutes les tuiles Nano Banana sources (`nano_banana_tiles/`) + décals SSAA 2× + `albedo_cartoon.png`, `roughness_map.png`, `normal_map.png`,
- `<Personnage>_final.glb` + `sockets.json` + `asset_id.txt` (ID Open Cloud) + `README_VARIANTES.md`.

---

### 13. Standard « GW2 Rich Painted V2 » (Règles Chiffrées Anti-Aplat & Bake Cycles Warm AO)
*(Objectif : éliminer définitivement les textures trop diluées, sur-tilées ou en aplats hex nus, et donner à chaque modèle un relief peint *PvZ Garden Warfare 2* riche et lisible dès le premier coup d'œil.)*

1. **Aucune tuile Nano Banana oubliée (`0` orpheline) :**
   - Chaque fichier `tile_*.png` présent dans `blender/assets/rework_v228/nano_banana_tiles/<Perso>/` **DOIT être référencé au moins une fois** dans `tex_recipe_*.json` (`verify_recipe_richness(..., tiles_dir=...)` -> `unused_tiles == []`).
2. **Zéro aplat hex nu sur surfaces & accessoires :**
   - Tout vêtement, écorce, pierre, cuir, métal brossé, bois, tissu ou accessoire utilise soit une tuile espèce, soit une tuile partagée de `nano_banana_tiles/_shared_lot1/` (ou équivalent de lot) + décals SSAA 2× (`vector_decal_helper.ps1`).
3. **Paramètres chiffrés obligatoires des régions héroïques (`> 4 %` d'aire UV ou non-décal) :**
   - **`tile_opacity`** : **`0.82 – 1.0`** *(interdit `< 0.78` qui lave le coup de pinceau)*
   - **`tile_scale`** : **`1.4 – 3.0`** *(interdit `> 3.5` qui transforme la peinture en micro-bruit répété)*
   - **`tint_strength`** : **`<= 0.20`** *(interdit `> 0.25` qui écrase les nuances chaud/froid de la tuile)*
   - **`tile_height_strength`** : **`0.22 – 0.42`** *(pour un `normal_map.png` Sobel net et sculptural ; interdit `< 0.20` hors verre/yeux/métal lisse)*
   - **Exceptions autorisées** : yeux/sclères, pupilles, verres/lentilles, chrome/métal poli (`roughness <= 0.30`) et décals vectoriels SSAA 2× purs.
4. **Passe automatique `Baked Cycles Warm AO + Pointiness Cavity/Edge + gradient vertical Z` :**
   - Exécuter systématiquement juste après l'assemblage des 6 organes (ou du `Mesh_Body` zombie) et **avant** l'export `.glb` final et `render_pilot_views` :
     ```python
     pilot.apply_gw2_rich_baked_polish(
         organ_objs,
         albedo_png=albedo_path,
         recipe_path=recipe_path,
         tiles_dir=tiles_dir,
         uv_layout_path=uv_layout_path,
     )
     ```
     *(ou `uac.bake_warm_ao_and_cavity_into_albedo(albedo_path, samples=32, distance=0.40, margin=8, ao_strength=0.28, warm_ao_tint=(0.82, 0.56, 0.44), cavity_strength=0.14, edge_strength=0.12, grad_strength=0.07)`).*
   - **Effet garanti (~3–6 s CPU Cycles)** :
     - **Warm AO Multiply (`24–32 %`)** teinté chaud `(0.82, 0.56, 0.44)` — jamais gris sale ni noir charbon, avec protection automatique des blancs neutres (yeux/dents restent nets).
     - **Cavity darkening (`10–16 %`)** + **Convex Edge Highlight (`+8–14 %`)** via `Geometry -> Pointiness`.
     - **Gradient vertical `Z` subtil (`~7 %`)** : haut plus chaud et lumineux, base mieux ancrée.
     - **Aucune altération** des UVs, de `roughness_map.png` (**Mat-Velouté §10 conservé strictement à `0.72–0.92`**), ni `Metallic`, et **`0` map Emissive**.

---

### 14. Enseignements Lot 1 (`10/10` Plantes) : Standard « GW2 Rich Painted V2 » & Préparation Lot 2
*(Capitalisation verrouillée avant la pause de validation du Lot 1 — à appliquer d'office dès le Round 1 sur les Lots 2 à 5.)*

1. **Gate technique strict `verify_recipe_richness` (« GW2 Rich Painted V2 ») :**
   - `0` tuile Nano Banana oubliée (`unused_tiles == []`), `0` aplat hex nu sur vêtements/cuirs/tissus/accessoires.
   - `tile_opacity` **`0.82 – 1.0`**, `tile_scale` **`1.4 – 3.0`** max (jamais `6–24×`), `tint_strength` **`<= 0.20`**, `tile_height_strength` **`0.22 – 0.42`**.
   - **Bake Cycles Warm AO + Pointiness Cavity/Edge + gradient vertical Z** obligatoire avec **ombre AO chaude et saturée** `(0.82, 0.56, 0.44)` (jamais grisâtre ni pastel délavé) + protection des blancs neutres.
2. **Bibliothèque Partagée `_shared_lot1/` (`6` tuiles utilitaires réutilisables Lots 2–5) :**
   - Stockée sous `blender/assets/rework_v228/nano_banana_tiles/_shared_lot1/` :
     - `tile_streetwear_cap_denim.png` (sergé/toile streetwear anthracite)
     - `tile_worn_saddle_leather.png` (cuir châtaigne peint GW2)
     - `tile_plush_pastel_felt.png` (feutre/peluche ivoire teintable)
     - `tile_brushed_gold_engraved.png` (or brossé gravé antique)
     - `tile_medical_ceramic_glass.png` (émail céramique / verre givré teintable)
     - `tile_cotton_dress_shirt.png` (popeline coton tissé blanc)
3. **Règle Peau du Visage vs Feuilles (apprise sur `TrefleStonks`) :**
   - **Ne jamais appliquer un motif répété/chargé** (ex. petits trèfles, écailles denses) sur la peau du visage (`Organ_Core`) : garder une peau peinte douce veloutée + Warm AO + pommettes sculptées pour que l'expression et le regard restent 100 % lisibles à distance.
4. **Règle Regard & Paupières 3D (apprise sur `TrefleStonks`, `MentheChill`, `CitrouilleBunker`) :**
   - Ne jamais laisser de simples billes rondes tout ouvertes sans volume autour : sculpter de **vraies paupières supérieures/inférieures 3D + arcades sourcilières basses/inclinées + pommettes** fidèles à l'attitude exacte de la référence (regard malicieux *Wolf of Wall Street* de `TrefleStonks`, paupières lourdes blasées de `MentheChill`, orbites triangulaires incandescents biseautés sombres de `CitrouilleBunker`).
5. **Workflow Fusion `CandA + CandB` (confirmé sur `MaisPopcorn` et `CitrouilleBunker`) :**
   - Lorsque deux candidates ont des forces complémentaires (ex. côtes 3D profondes de `A` + armure Juggernaut de `B`), fusionner explicitement le meilleur des deux plutôt que forcer un choix binaire sous-optimal.
6. **Contrôles Systématiques Non Négociables avant Studio :**
   - `0.0 %` UV overlap sur toutes les zones héroïques (`6/6` organes), Mat-Velouté Roblox PBR (`0` Emissive, `AlphaMode.Opaque`), `verify_glb_budget.py` `0` erreur, **double-synchro Studio obligatoire** (`ReplicatedStorage.Assets.Plants` + `ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Limbs,Heads,Hats}`), `0` `_CategorySocle`, **`6` organes séparables + sockets exacts**, et **Kit Source Variante complet** archivé sous `archive/v6_production_kits/<lot>/<Espece>/`.
7. **Nouvelle Source de Référence Prioritaire pour le Lot 2 (`5 Plantes de Base Restantes` + Premiers Zombies) :**
   - Pour les **5 plantes de base restantes** (`PistoSigma`, `TournesolSkibidi`, `NoixGigaChad`, `BombaBrainrot`, `ChampiAcide` — `CactusTungTung` étant déjà fait et verrouillé en Lot 1), utiliser en **priorité absolue** les nouveaux sets multi-vues modernes dans :
     - **`C:\Users\steve\Desktop\Roblox\docs\preparation_5_plantes_base\images\`** (`01_PistoSigma`, `02_TournesolSkibidi`, `04_NoixGigaChad`, `05_BombaBrainrot`, `06_ChampiAcide` — sets complets `plante_complete.png`, `vue_face/dos/profils/dessus/3q`, `vue_explosee_organes.png`, `variation_A/B/C`, `attaque.png`), en remplacement des anciennes références `v206`.


---

## §15 — Leçons Capitalisées du Lot 2 (`5 Plantes Base` Vague A + `5 Zombies P0` Vague B — `v246`)

1. **Standard « Profondeur Sculptée + AO Fort » (suite au veto R1 sur Vague A) :**
   - `uv_atlas_compositor.py` & `blender_pilot_common.py` : utiliser `ao_strength = 0.48–0.62` avec teinte sombre saturée (jamais un gris délavé), `normal_strength = 3.2–4.2`, éclairage 3-points contrasté avec rim light sur toutes les vues Jury, et `verify_recipe_richness` obligatoire.
   - **NoixGigaChad R4 (reconstruction complète) :** ne jamais rafistoler un modèle R1 jugé hideux ; repartir sur une anatomie musculeuse sculptée en 3D (pectoraux, abdos, biceps, arcades sourcilières GigaChad, couronne royale).
2. **Qualité AO sur Zombies `Mesh_Body` & Équipements (`distance = 0.45` + isolation des membres) :**
   - Pour les zombies multi-membres ou portant des accessoires larges (`ZombieParkour`, `ZombieTambour`, `ZombieGigogne`, `ZombieTitanChantier`), baker l'AO Cycles avec `distance = 0.45` (et isoler provisoirement les pièces/membres qui projettent de faux noirs sous les coudes ou l'entrejambe) afin d'obtenir un `mean_ao` propre (`0.74–0.77`) sans taches noires artificielles aux articulations.
3. **Calibration Roblox Studio des Plantes (`PivotTo(0, 0.25, 0)`) & Noms `_Mesh` :**
   - `Root` fait `0.5` stud de haut (`center.Y = 0.25`), donc `PivotTo(CFrame.new(0, 0.25, 0))` avant de cloner vers `Assets.PlantParts` verrouille strictement `baseBottomY = 0.0000` et `bbMinY = 0.0000`.
   - Gérer les variantes de nommage Open Cloud (`Organ_*_Mesh`, ex. `ChampiAcide`) via `findMeshPart` pour préserver `PreserveAuthoredSockets = true` sur `Core`/`Limbs`/`Head`.
4. **Calibration Roblox Studio des Armatures Zombies (`ZombieTitanChantier` floor-snap) :**
   - Si un `.glb` zombie importe avec son `Bone:Root` surélevé (ex. `Y = 1.0 m`), décaler explicitement `Mesh_Body`, `Equip_*` et `Root` de `-meshMinY` et ajuster `Motor6D.C0` pour verrouiller `bbMinY = 0.000` et `meshMinY = 0.000`, face `-X` (`Thigh.L` `+Z`, `Thigh.R` `-Z`).
5. **Rendu Showcase Blender 5.3 sans Viewport Actif MCP :**
   - `bpy.ops.import_scene.gltf` sur armatures via MCP exige `with bpy.context.temp_override(window=win, area=area3d, region=reg3d):`, et le rendu vidéo Blender 5.3 utilise `scene.render.image_settings.media_type = 'VIDEO'` (en remplacement de `file_format = 'FFMPEG'`).


---

## §16 — Loi Absolue Dentition Zombies, Yeux 3D & Orientation d'Équipements (Retours Lot 2)

1. **Dents 100 % Verticales sur TOUS les Zombies (Lot 2, Lot 3, Lot 4 — Zéro Exception) :**
   - **Dents supérieures :** poussent **vers le bas (`-Z`)** depuis la gencive supérieure (inclinaison organique maximale `<= 8°`).
   - **Dents inférieures :** poussent **vers le haut (`+Z`)** depuis la gencive inférieure (inclinaison organique maximale `<= 8°`).
   - **INTERDICTION ABSOLUE** des dents horizontales / pointant vers l'avant (`+Y` / `+X`).
   - **Cavité buccale creusée & lèvres sculptées :** chaque zombie doit posséder une vraie cavité buccale sombre entourée de lèvres supérieure et inférieure sculptées ; toutes les dents restent en retrait derrière la lèvre (`tooth_front <= lip_front - 0.01`), avec langue rose posée au fond de la bouche.
   - **Veto Jury & QA automatique :** toute dent pointant vers l'avant ou dépassant hors des lèvres entraîne un **rejet automatique immédiat**.

2. **Yeux 3D Globuleux dans Orbites Sculptées (Zombies) :**
   - Toujours sculpter de **vrais globes oculaires sphériques 3D** enfoncés dans des orbites creusées (arcade sourcilière, paupières, plis/rides autour), avec pupilles orientées droit devant (jamais de disques/stickers plats ni d'yeux louches).

3. **Orientation Fonctionnelle des Équipements (`Equip_*`) :**
   - Vérifier physiquement la pose de jeu : un tambour (`Equip_BassDrum`) doit être posé **à l'horizontale légèrement incliné vers l'avant (`~25°`)** devant la taille, **peau blanche vers le haut / les mailloches** (jamais posé sur le flanc).
