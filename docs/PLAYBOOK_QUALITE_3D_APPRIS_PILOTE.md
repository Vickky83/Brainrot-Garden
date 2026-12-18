# Playbook Qualité 3D & Pipeline Rapide — Capitalisation du Pilote (`7/7`)

> **Objectif :** Capitaliser **tout ce qui a été appris et validé** sur les **7 personnages du Pilote** (`RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique` — `v239`) et les **10 plantes du Lot 1** (`v242` / commit `79e3b27`) pour que les personnages restants atteignent le standard **PvZ Garden Warfare 2 / Vinyl Chaos Pop** en **Mode Artisan strict : maximum `2` personnages en même temps**.  
> **Règle permanente associée :** [regles-3d-artisan.md](file:///c:/Users/steve/Desktop/Roblox/.agents/rules/regles-3d-artisan.md) *(toujours active — priorité absolue).*

---

## 1. Rythme Obligatoire Mode Artisan : Maximum `2` Personnages en Même Temps

- **Acquis validé et intouchable (`17 / 56`) :** les **7 Pilotes (`v239`)** + les **10 plantes du Lot 1 (`v242` / commit `79e3b27`)** (`AnanasBass`, `BananeGlissade`, `OrchideeAimant`, `TrefleStonks`, `AloeDocteur`, `CitrouilleBunker`, `OignonPleureur`, `DragonfruitOmega`, `MentheChill`, `CactusTungTung`). Ne jamais les casser ni les écraser sans demande explicite.
- **❌ Fin du rythme « 10 par 10 » :** le Lot 2 (`v246` et `v248`) lancé en gros lot a été **REJETÉ visuellement par Victoria**. Il est désormais **STRICTEMENT INTERDIT de lancer plus de `2` personnages en même temps**.
- **Prochaine étape immédiate (2 étalons uniquement) :** refaire proprement **`PistoSigma`** et **`ZombieParkour`** en Mode Artisan strict, et obtenir le **feu vert visuel explicite de Victoria** avant toute sauvegarde Studio et avant d'enchaîner 2 par 2.

| Groupe de personnages restants | Contenu | Focus Qualité Principal |
| :--- | :--- | :--- |
| **Étalons prioritaires (`2` max)** | **`PistoSigma`** + **`ZombieParkour`** | Prouver la qualité Mode Artisan sur 1 plante + 1 zombie avant la suite |
| **Plantes Base restantes (par `2` max)** | `NoixGigaChad`, `ChampiAcide`, `BombaBrainrot`, `TournesolSkibidi` | 6 organes séparables, fidélité totale aux sets `docs/preparation_5_plantes_base/images/`, zéro `_CategorySocle` |
| **Zombies restants (par `2` max)** | `ZombieGigogne`, `ZombieTambour`, `ZombieTitanChantier`, `ZombieCone`, `ZombieInfirmier`, `ZombieCatapulte`, `ZombieRoller`, `ZombieChefMetal`, `ZombieBelier`, `ZombieConeTriple`, `ZombieBouclier`, `ZombieSprinter`, `ZombieVRGlitch`, `ZombieInvoqueur`, `ZombieTresor`, `ZombieMini`, `ZombieCryo`, `ZombieBoss`, `ZombieBarilTox`, `ZombieAspiCash`, `ZombieRuche`, `ZombieFumee`, `ZombieMiroir` | `Mesh_Body` continu sans découpe mannequin, `17` os, dents 100 % verticales (§16), seuls les équipements gameplay séparables |
| **Herbes Criardes finalisées (`2` uniquement, §11)** | `Paniquille`, `PitiePousse` *(ne PAS toucher aux 8 autres herbes sans PNG finalisés)* | Grande lisibilité mobile, visages expressifs drôles, zéro palette carrée |

*Règle : chaque duo de **maximum `2` personnages** fait l'objet d'un brief Nano Banana dédié, de 2 artistes séparés écrivant 2 scripts 100 % indépendants (`CandA` fidèle vs `CandB` stylisé), d'un passage par le **Juge Beauté visuel pur** (4 gros plans + comparaison avec un des 7 Pilotes, veto total), d'un **Vérificateur Technique séparé**, puis d'une présentation honnête à Victoria avant toute sauvegarde Studio.*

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
1. **Tuiles peintes Nano Banana (`image-generator`) :** préparées pour **maximum `2` personnages en même temps**, 100 % flat albedo seamless, converties en `.png` sous `blender/assets/rework_v228/nano_banana_tiles/<Perso>/`.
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

## 3. Workflow Mode Artisan Strict (Maximum `2` Personnages en Même Temps)
1. **Préparation (max `2` personnages) :** ouvrir les images des **7 Pilotes** et les références exactes, préparer les tuiles Nano Banana dédiées.
2. **2 Artistes Indépendants (`CandA` fidèle vs `CandB` stylisé) :**
   - **2 scripts 100 % indépendants** écrits par **2 artistes séparés** (interdiction absolue de fichiers `*_common.py` / `*_builder.py` partagés ou d'interrupteurs `stylized_b` / `variant` / `CFG`).
   - Passage obligatoire du **script cadenas** bloquant toutes les interdictions (§17) **avant tout rendu**.
   - Éclairage `AgX` 3-points unifié, cadrage ~75 %, planche comparative + vue éclatée / `rig_stress` + **4 gros plans obligatoires (visage, mains, torse, pieds)**.
3. **2 Vérificateurs Strictement Séparés (JAMAIS fusionnés) :**
   - **Juge Beauté (visuel pur) :** ne regarde **QUE les images** (zéro lecture de code ni JSON), inspecte les **4 gros plans obligatoires** + compare à un des **7 Pilotes**, avec **pouvoir de veto total**. Si la base est ratée, on reconstruit proprement (interdiction des rustines `if retouch` / `build_retouch.py`).
   - **Vérificateur Technique séparé :** `qa_check(profile="roblox")`, `self_check_atlas`, `verify_glb_budget`, vérification sockets GLB / armature 17 os / dents verticales §16.
4. **Présentation honnête à Victoria AVANT toute sauvegarde Studio :**
   - Ne jamais déposer de rendus non vérifiés dans `docs/previews/`.
   - Présenter les rendus validés en français simple et **attendre le feu vert visuel explicite de Victoria** avant d'intégrer ou sauvegarder dans Roblox Studio (`save_place`). Ne jamais publier le jeu.
5. **Intégration Studio Automatisée & Règle Anti-Régression `PlantParts` (uniquement après feu vert de Victoria) :**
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

### 14. Enseignements Lot 1 (`10/10` Plantes) : Standard « GW2 Rich Painted V2 » pour la Suite
*(Capitalisation verrouillée sur le Lot 1 validé `v242` — à appliquer d'office sur tous les personnages restants, 2 par 2 en Mode Artisan.)*

1. **Gate technique strict `verify_recipe_richness` (« GW2 Rich Painted V2 ») :**
   - `0` tuile Nano Banana oubliée (`unused_tiles == []`), `0` aplat hex nu sur vêtements/cuirs/tissus/accessoires.
   - `tile_opacity` **`0.82 – 1.0`**, `tile_scale` **`1.4 – 3.0`** max (jamais `6–24×`), `tint_strength` **`<= 0.20`**, `tile_height_strength` **`0.22 – 0.42`**.
   - **Bake Cycles Warm AO + Pointiness Cavity/Edge + gradient vertical Z** obligatoire avec **ombre AO chaude et saturée** `(0.82, 0.56, 0.44)` (jamais grisâtre ni pastel délavé) + protection des blancs neutres.
2. **Bibliothèque Partagée `_shared_lot1/` (`6` tuiles utilitaires réutilisables pour la suite) :**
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
7. **Source de Référence Prioritaire pour les `5 Plantes de Base Restantes` :**
   - Pour les **5 plantes de base restantes** (`PistoSigma`, `TournesolSkibidi`, `NoixGigaChad`, `BombaBrainrot`, `ChampiAcide` — `CactusTungTung` étant déjà fait et verrouillé en Lot 1), utiliser en **priorité absolue** les nouveaux sets multi-vues modernes dans :
     - **`C:\Users\steve\Desktop\Roblox\docs\preparation_5_plantes_base\images\`** (`01_PistoSigma`, `02_TournesolSkibidi`, `04_NoixGigaChad`, `05_BombaBrainrot`, `06_ChampiAcide` — sets complets `plante_complete.png`, `vue_face/dos/profils/dessus/3q`, `vue_explosee_organes.png`, `variation_A/B/C`, `attaque.png`), en remplacement des anciennes références `v206`.


---

## §15 — Rejet Visuel du Lot 2 (`v246` & `v248`) & Retour aux Réglages Doux du Lot 1

> **⚠️ Le Lot 2 (`v246` et `v248`) a été REJETÉ visuellement par Victoria.** Les réglages agressifs testés pendant le Lot 2 (`ao_strength = 0.48–0.62`, `normal_strength = 3.2–4.2`) sont **officiellement supprimés** car ils salissaient les modèles et cassaient le rendu doux validé sur les 7 Pilotes et le Lot 1.

1. **Retour obligatoire aux réglages doux du Lot 1 (`uv_atlas_compositor.py` & `blender_pilot_common.py`) :**
   - **`ao_strength = 0.28`** (teinte chaude douce `(0.82, 0.56, 0.44)` — jamais d'ombres noires ou gris sale),
   - **`cavity_strength = 0.14`**, **`edge_strength = 0.12`**, **`grad_strength = 0.07`**,
   - **`normal_strength = 2.0`** (relief propre sans écraser les visages),
   - **`Roughness` Mat-Velouté §10 conservé (`0.72 – 0.92`)**.
2. **Reconstruction propre plutôt que rustines :** si un modèle a une mauvaise base, on le reconstruit proprement depuis zéro ; les rustines `if retouch` / `build_retouch.py` sont interdites.
3. **Notes techniques neutres de calibration Roblox Studio / Blender 5.3 :**
   - Plantes : `Root` fait `0.5` stud de haut (`center.Y = 0.25`) ; verrouiller `baseBottomY = 0.0000` et `bbMinY = 0.0000` et gérer les noms `_Mesh` pour préserver `PreserveAuthoredSockets = true` sur `Core`/`Limbs`/`Head`.
   - Zombies : si un `.glb` importe avec `Bone:Root` surélevé, recaler `Mesh_Body`, `Equip_*` et `Root` de `-meshMinY` pour verrouiller `bbMinY = 0.000` et face `-X`.
   - Blender 5.3 : `bpy.ops.import_scene.gltf` via MCP exige `temp_override`, et le rendu vidéo utilise `scene.render.image_settings.media_type = 'VIDEO'`.


---

## §16 — Loi Absolue Dentition Zombies, Yeux 3D & Orientation d'Équipements (Retours Lot 2)

1. **Dents 100 % Verticales sur TOUS les Zombies (Zéro Exception) :**
   - **Dents supérieures :** poussent **vers le bas (`-Z`)** depuis la gencive supérieure (inclinaison organique maximale `<= 8°`).
   - **Dents inférieures :** poussent **vers le haut (`+Z`)** depuis la gencive inférieure (inclinaison organique maximale `<= 8°`).
   - **INTERDICTION ABSOLUE** des dents horizontales / pointant vers l'avant (`+Y` / `+X`).
   - **Cavité buccale creusée & lèvres sculptées :** chaque zombie doit posséder une vraie cavité buccale sombre entourée de lèvres supérieure et inférieure sculptées ; toutes les dents restent en retrait derrière la lèvre (`tooth_front <= lip_front - 0.01`), avec langue rose posée au fond de la bouche.
   - **Veto Jury & QA automatique :** toute dent pointant vers l'avant ou dépassant hors des lèvres entraîne un **rejet automatique immédiat**.

2. **Yeux 3D Globuleux dans Orbites Sculptées (Zombies) :**
   - Toujours sculpter de **vrais globes oculaires sphériques 3D** enfoncés dans des orbites creusées (arcade sourcilière, paupières, plis/rides autour), avec pupilles orientées droit devant (jamais de disques/stickers plats ni d'yeux louches).

3. **Orientation Fonctionnelle des Équipements (`Equip_*`) :**
   - Vérifier physiquement la pose de jeu : un tambour (`Equip_BassDrum`) doit être posé **à l'horizontale légèrement incliné vers l'avant (`~25°`)** devant la taille, **peau blanche vers le haut / les mailloches** (jamais posé sur le flanc).

---

## §17 — Interdictions Absolues & Organisation Mode Artisan (Verrouillées dans `.agents/rules/regles-3d-artisan.md`)

1. **Beauté et fidélité avant tout :** aucun modèle n'est validé s'il ne ressemble pas clairement à son image de référence. Zéro excuse « simplifié pour téléphone » ou « invisible à distance de jeu ».
2. **Interdictions absolues (à bloquer automatiquement par script cadenas avant tout rendu) :**
   - **INTERDIT :** fichiers `*_common.py` / `*_builder.py` partagés ou interrupteurs `stylized_b` / `variant` / `CFG` pour faire de faux candidats A et B.
   - **INTERDIT :** `Voxel Remesh`, `Boolean`, `Decimate` et `QuadriFlow` sur les visages et corps organiques.
   - **INTERDIT :** boudins anguleux de 10 côtés ou moins (`segs <= 10`) pour des paupières, lèvres, sourcils, yeux ou doigts.
   - **INTERDIT :** rustines `if retouch` ou `build_retouch.py` sur un modèle raté (si la base est mauvaise, on reconstruit proprement).
   - **INTERDIT :** lancer plus de **`2` personnages en même temps**.
   - **INTERDIT :** fusionner le **Juge Beauté** et le **Vérificateur Technique** dans un seul agent.
   - **INTERDIT :** mettre des rendus non vérifiés dans `docs/previews/`, sauvegarder Roblox Studio avant le feu vert visuel de Victoria, ou publier le jeu.
3. **Organisation obligatoire :**
   - **2 artistes séparés** écrivant **2 scripts 100 % indépendants** (`CandA` fidèle, `CandB` stylisé).
   - **1 Juge Beauté** qui ne regarde **QUE les images** (zéro lecture de code ni JSON), avec **4 gros plans obligatoires** (visage, mains, torse, pieds) + **comparaison avec un des 7 Pilotes**, et **pouvoir de veto total**.
   - **1 Vérificateur Technique séparé**.
4. **Reprise après crash ou changement de chef d'équipe :** le nouveau chef **DOIT** relire [regles-3d-artisan.md](file:///c:/Users/steve/Desktop/Roblox/.agents/rules/regles-3d-artisan.md) et ouvrir les images des **7 Pilotes** avant de lancer quoi que ce soit.
5. **Communication avec Victoria :** français simple (niveau étudiante de 22 ans en DAEU A, pas dev), phrases courtes, exemples concrets, zéro jargon sans explication, honnêteté totale sur ce qui est beau et ce qui est raté.
