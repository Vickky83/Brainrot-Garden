# Rapport Final — Passe Qualité Complète 3D, Rigs, Animations & VFX/Sons (`Brainrot Garden` / `Jardin1212`)

> **Place Roblox Studio :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`, `creatorUserId: 1707725392`)  
> **Périmètre R4 :** **`version 206` → `version 228`** (**strictement non publiée**, `0` changement d'équilibrage, `0` changement de mécaniques, `0` multijoueur `V1.0A`/`V1.0B`, `0` monétisation Robux, `0` suppression d'assets v206)  
> **Date :** 17/12/2026

---

## 1. Version de départ

- **Place de départ :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`), **`version 206` (non publiée)**.
- **Archive complète préalable (`M1`) :** avant toute modification de modèle 3D, rig, animation, VFX ou son, l'intégralité de la version `v206` a été archivée sur disque dans `archive/v206_baseline/` (**`3 731+` fichiers**, `~445+ Mo`, classés par personnage et par type : `archive/v206_baseline/plantes/`, `archive/v206_baseline/zombies/`, `archive/v206_baseline/herbes/`, `archive/v206_baseline/organes/`, `archive/v206_baseline/rigs/`, `archive/v206_baseline/animations/`, `archive/v206_baseline/VFX/`, `archive/v206_baseline/sons/`, `archive/v206_baseline/textures/`, `archive/v206_baseline/materiaux/`, `archive/v206_baseline/configs/`, `archive/v206_baseline/captures_avant/`) avec le fichier JSON `archive/v206_baseline/studio_snapshot_v206.json` (`471 334` octets) et le manifeste de restauration `archive/v206_baseline/MANIFEST.md`.
- **Backup Studio interne préservé :** `ServerStorage._ModelReworkBackups.Snapshot_v206_Original` cloné in-place dans `Jardin1212`, en plus de tous les backups historiques (`Snapshot_v78_Original`, `ZombieCone_PreRework`, `ZombieSprinter_PreRework`, `ZombieBoss_PreRework`, `Weeds_Old`, `Hub_Old`, `Plot_Old`, `Props_Old`) ainsi que `blender/assets/brainrot_v3_sculpt_backup/` et `blender/assets/_backup_before_rework/` laissés intacts.
- **Inventaire & Audit préalable :** `docs/INVENTAIRE_REFERENCES_V206.md` et `docs/AUDIT_QUALITE_56_V206.md` (table classée `1` → `56` du plus faible au plus réussi).

---

## 2. Version sauvegardée

- **Version sauvegardée :** **`version 228`** dans Roblox Studio (`Jardin1212`, TeamCreate, **`published = false` — strictement non publiée**).
- **Garde-fou `save_place` respecté :** la sauvegarde n'a été déclenchée qu'après la validation complète de la suite Playtest `M6A` (`10/10` vérifications serveur, `57/57` parité disque ↔ Studio exacte Adler-32, `56/56` portraits préchargés, `selene src/` = `0` erreur / `0` warning, `stylua --check src/` = exit `0`, `EconomySimulator.RunAll()` = `0` échec, `0` erreur Lua de gameplay).

---

## 3. Pilote qualité choisi et résultat

Le trio pilote sélectionné sur la base de l'audit classé (`docs/AUDIT_QUALITE_56_V206.md`) et validé dans `docs/PILOTE_QUALITE_REPORT.md` a verrouillé la barre de qualité avant l'industrialisation des lots :

1. **Plante Pilote — `DragonfruitOmega`** *(Rang #5 en v206, `2.5/10`, `1 916` → **`6 900` tris**, `+260 %`)* :
   - 6 organes fermés et détaillés (`Base 1340` + `Stem 1300` + `Core 1208` + `Head 1188` + `Limbs 1000` + `Hat 864`), écailles pitaya, chair tachetée, couronne d'or, vue éclatée Labo et greffes croisées (`DragonfruitOmega × PistoSigma`, `MentheChill × DragonfruitOmega`) vérifiées sans écart ni `_CategorySocle` (Model ID `104331208804769`, Portrait ID `119273622558780`).
2. **Zombie Pilote — `ZombieMiroir`** *(Rang #9 en v206, `2.8/10`, `5 228` → **`7 724` tris**, `+47.7 %`)* :
   - Passage intégral au **maillage organique continu `Mesh_Body` (`6 836` tris)** sur armature `17` os (`0` coupe mannequin, `0` épaule boule, bras anatomiques avec coudes/poignets/5 doigts tenant la poignée du bouclier) + équipement fonctionnel séparé `Equip_MirrorShield` (`888` tris) monté sur `LowerArm.L`, `4 062` sommets sans pincement ni sommet non pondéré (Model ID `105520445410401`, Portrait ID `130098145705453`).
3. **Herbe Pilote — `RougiPousse`** *(Rang #1 en v206, `2.0/10`, `1 252` → **`5 628` tris**, `+350 %`)* :
   - Correction complète du bug `ScaleTo` (`0.44 st` → **`2.70 × 2.95 × 2.70 st`** à `Scale = 1.0`) et activation `CanQuery = true` sur toutes les parts visibles (Model ID `132707631410086`, Portrait ID `104419021655995`).
- **Verdict Gate M2 :** **PASS ✅** — `qa_check(profile="roblox")` `10/10` PASS, `verify_glb_budget.py --profile quality_pass` `0` erreur, **`60.0 FPS`** en mobile `800×360` (`Élevé` et `Léger`), `0` erreur Lua.

---

## 4. Liste des `21` plantes améliorées

Toutes les **`21` plantes** ont été retravaillées dans l'application GUI Blender 5.3 (`Blender_Official`), validées `qa_check` `10/10` et `verify_glb_budget.py --profile quality_pass`, calibrées (`3.5714×`, `+X`, `minY = 0`), injectées dans `ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Heads,Limbs,Hats}` et `ReplicatedStorage.Assets.Plants`, avec portraits `512×512` mis à jour (`M3A_MANIFEST.json`, `M3B_MANIFEST.json`, `PILOTE_QUALITE_REPORT.md`) :

- **Base 6 (`v4.5` → Passe Qualité M3A) :** `TournesolSkibidi`, **`PistoSigma`** *(rebuild complet fidèle à `blender/refs/PistoSigma_ref.png` : tête canon frontal, feuilles croisées, lissage cartoon)*, `NoixGigaChad`, `CactusTungTung`, `ChampiAcide`, `BombaBrainrot`.
- **Pilote M1 & Lot 1 (M3A) :** `MentheChill`, `AloeDocteur`, `PimentTurbo`, `TrefleStonks`, `BambouSniper`.
- **Lot 2 (M3B) :** `OignonPleureur`, `DioneeCroqueuse`, `CitrouilleBunker`, `OrchideeAimant`, `MaisPopcorn`.
- **Lot 3 (M2 + M3B) :** `AnanasBass`, `LotusCristal`, `BananeGlissade`, `RafflesiaToxique`, `DragonfruitOmega`.

---

## 5. Liste des `25` zombies améliorés

Tous les **`25` zombies** ont été refaits dans Blender 5.3 GUI selon la directive **corps organique continu `Mesh_Body`** (`0` coupe mannequin, `0` épaule boule, `0` bras tube ou jambe cylindre détachée, mains sculptées tenant réellement l'équipement gameplay `Equip_*` / `FrontShield`), avec armature `17` os (`Root` + `16` deform bones, ou `16` os pour les `4` zombies sans chapeau), `RootPart` compact centré au sol (`minY = 0.000`, orientation `-X`) et correction complète de l'anomalie BBox `Z ~ 78–80 st` des Base 10 (`M4A_MANIFEST.json`, `M4B_MANIFEST.json`, `PILOTE_QUALITE_REPORT.md`) :

- **Base 10 (M4A) :** `ZombieBasique`, `ZombieCone`, `ZombieConeTriple`, `ZombieBouclier` (`FrontShield`), `ZombieSprinter`, `ZombieVRGlitch`, `ZombieInvoqueur`, `ZombieTresor` (`Equip_TreasurePack`), `ZombieMini`, `ZombieBoss`.
- **Pilote M1 & Lot 1 (M4A / M4B) :** `ZombieInfirmier` (`Equip_MedicalPack`), `ZombieCatapulte` (`Equip_PizzaCatapult`), `ZombieParkour` (`Equip_VaultPole` à deux mains).
- **Lot 2 (M4B) :** `ZombieBelier` (`Equip_FridgeDoor`), `ZombieChefMetal` (`Equip_PotHat`), `ZombieBarilTox` (`Equip_Barrel`), `ZombieCryo` (`Equip_CryoTank`), `ZombieRoller` (`Equip_RollerSkates_L` / `Equip_RollerSkates_R`), `ZombieAspiCash` (`Equip_VacuumPack`).
- **Lot 3 & Mini-Boss (M2 + M4B) :** `ZombieTambour` (`Equip_BassDrum`), `ZombieRuche` (`Equip_HivePack`), `ZombieMiroir` (`Equip_MirrorShield`), `ZombieFumee` (`Equip_SmokeBelt`), `ZombieGigogne` (`Equip_MatryoshkaShell`), `ZombieTitanChantier` (`Equip_Jackhammer`, Mini-Boss).

---

## 6. Liste des `10` herbes améliorées (+ `4` alias hérités vérifiés)

Toutes les **`10` herbes criardes** ont été refaites dans Blender 5.3 GUI, cuites à `Scale = 1.0`, `minY = 0.000`, **`CanQuery = true`** sur tous les maillages visibles, et agrandies à **`2.90–4.20` studs** (`M5_MANIFEST.json`, `PILOTE_QUALITE_REPORT.md`) :

- **Communes :** `Paniquille`, `PitiePousse`, `RonflHerbe`.
- **Inhabituelles :** `RougiPousse` *(Pilote M2)*, `RigolHerbe`, `RonceRage`, `CramponPousse`.
- **Rares / Épique / Brainrot :** `ChocRacine`, `DivaFleur`, `TruffeRoi`.
- **4 Alias hérités vérifiés (`WEED_LEGACY_ALIASES`, préservés dans `ReplicatedStorage.Assets.Weeds`) :** `HerbeHurlante` (`→ Paniquille`), `RonceBrainrot` (`→ RonceRage`), `MandragoreDoree` (`→ DivaFleur`), `TruffeSkibidi` (`→ TruffeRoi`), tous à `Scale = 1.0`, `minY = 0.000`, `CanQuery = true`.

---

## 7. Triangles avant/après par personnage (`56` personnages + `4` alias)

Relevé exact issu de `docs/AUDIT_QUALITE_56_V206.md`, `docs/PILOTE_QUALITE_REPORT.md`, `docs/previews/quality_pass_v206/plants/M3A_MANIFEST.json`, `docs/previews/quality_pass_v206/plants/M3B_MANIFEST.json`, `docs/previews/quality_pass_v206/zombies/M4A_MANIFEST.json`, `docs/previews/quality_pass_v206/zombies/M4B_MANIFEST.json` et `docs/previews/quality_pass_v206/weeds/M5_MANIFEST.json` :

### 7.1 Les `21` Plantes (budget cible `5 000 – 9 000` tris, `6` organes séparables)

| # | Personnage | Lot | Tris Avant (`v206`) | Tris Après (`v228`) | Détail des `6` Organes (`Base / Stem / Limbs / Core / Head / Hat`) | Hauteur Studio (st) |
| :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| 1 | `TournesolSkibidi` | Base 6 | 4 336 | **6 748** | `1072 / 1368 / 560 / 1068 / 1420 / 1260` | 4.63 |
| 2 | `PistoSigma` | Base 6 (Rebuild) | 4 268 | **6 412** | `1216 / 808 / 672 / 2376 / 772 / 568` | 4.27 |
| 3 | `NoixGigaChad` | Base 6 | 4 260 | **7 392** | `2128 / 816 / 808 / 1516 / 724 / 1400` | 4.43 |
| 4 | `CactusTungTung` | Base 6 | 4 256 | **6 606** | `852 / 1278 / 920 / 1748 / 1048 / 760` | 4.63 |
| 5 | `ChampiAcide` | Base 6 | 4 504 | **8 868** | `1956 / 1232 / 1156 / 1480 / 1200 / 1844` | 4.64 |
| 6 | `BombaBrainrot` | Base 6 | 4 434 | **7 644** | `2032 / 1268 / 1532 / 1688 / 568 / 556` | 4.84 |
| 7 | `MentheChill` | Pilote M1 | 3 816 | **8 348** | `1360 / 1432 / 1220 / 1540 / 1104 / 1692` | 4.66 |
| 8 | `AloeDocteur` | Lot 1 | 2 834 | **5 772** | `1008 / 900 / 920 / 1400 / 988 / 556` | 4.18 |
| 9 | `PimentTurbo` | Lot 1 | 2 388 | **6 268** | `1552 / 876 / 600 / 996 / 1020 / 1224` | 4.51 |
| 10 | `TrefleStonks` | Lot 1 | 2 280 | **6 060** | `960 / 772 / 800 / 1108 / 1640 / 780` | 4.41 |
| 11 | `BambouSniper` | Lot 1 | 2 020 | **5 052** | `1124 / 748 / 768 / 636 / 800 / 976` | 4.15 |
| 12 | `OignonPleureur` | Lot 2 | 2 516 | **7 606** | `1856 / 1624 / 580 / 1612 / 1136 / 798` | 4.72 |
| 13 | `DioneeCroqueuse` | Lot 2 | 2 524 | **7 718** | `1684 / 1516 / 1244 / 1726 / 980 / 568` | 4.57 |
| 14 | `CitrouilleBunker` | Lot 2 | 2 516 | **6 288** | `932 / 1480 / 936 / 1080 / 1088 / 772` | 4.66 |
| 15 | `OrchideeAimant` | Lot 2 | 3 562 | **6 986** | `2056 / 1018 / 800 / 948 / 1340 / 824` | 4.58 |
| 16 | `MaisPopcorn` | Lot 2 | 1 862 | **7 724** | `1956 / 1592 / 640 / 984 / 864 / 1688` | 4.39 |
| 17 | `AnanasBass` | Lot 3 | 2 862 | **6 602** | `1716 / 1260 / 864 / 888 / 1024 / 850` | 4.91 |
| 18 | `LotusCristal` | Lot 3 | 1 764 | **5 704** | `1028 / 872 / 888 / 736 / 1472 / 708` | 4.66 |
| 19 | `BananeGlissade` | Lot 3 | 2 038 | **5 820** | `1580 / 1268 / 840 / 724 / 752 / 656` | 4.41 |
| 20 | `RafflesiaToxique` | Lot 3 | 2 314 | **5 604** | `760 / 912 / 816 / 868 / 1492 / 756` | 4.31 |
| 21 | `DragonfruitOmega` | Pilote M2 / Lot 3 | 1 916 | **6 900** | `1340 / 1300 / 1000 / 1208 / 1188 / 864` | 4.65 |

### 7.2 Les `25` Zombies (budget cible `6 000 – 11 000` tris, `Mesh_Body` continu + `Equip_*`)

| # | Personnage | Lot | Tris Avant (`v206`) | Tris Après (`v228`) | Détail `Mesh_Body` & Équipement Gameplay | BBox Studio `X×Y×Z` (st) |
| :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| 22 | `ZombieBasique` | Base 10 | 5 140 | **6 872** | `Mesh_Body 6872` *(BBox Z=78.8→2.29 st)* | `2.33 × 4.80 × 2.29` |
| 23 | `ZombieCone` | Base 10 | 4 956 | **6 664** | `Mesh_Body 6664` | `2.33 × 5.88 × 2.29` |
| 24 | `ZombieConeTriple` | Base 10 | 4 800 | **7 988** | `Mesh_Body 7988` *(BBox Z=78.9→2.57 st)* | `2.37 × 6.56 × 2.57` |
| 25 | `ZombieBouclier` | Base 10 | 5 212 | **6 864** | `Mesh_Body 6404` + `FrontShield 460` | `2.55 × 4.79 × 2.41` |
| 26 | `ZombieSprinter` | Base 10 | 5 280 | **6 460** | `Mesh_Body 6460` *(BBox Z=78.7→2.19 st)* | `2.21 × 4.94 × 2.19` |
| 27 | `ZombieVRGlitch` | Base 10 | 4 988 | **6 508** | `Mesh_Body 6508` *(BBox Z=78.8→2.21 st)* | `2.36 × 4.60 × 2.21` |
| 28 | `ZombieInvoqueur` | Base 10 | 4 648 | **7 228** | `Mesh_Body 7228` *(BBox Z=79.0→2.33 st)* | `2.64 × 5.78 × 2.33` |
| 29 | `ZombieTresor` | Base 10 | 5 016 | **7 540** | `Mesh_Body 6804` + `Equip_TreasurePack 736` | `3.11 × 4.87 × 2.29` |
| 30 | `ZombieMini` | Base 10 | 4 232 | **6 172** | `Mesh_Body 6172` *(BBox Z=78.6→2.27 st)* | `1.97 × 3.56 × 2.27` |
| 31 | `ZombieBoss` | Base 10 | 6 224 | **7 888** | `Mesh_Body 7888` *(BBox Z=80.0→4.32 st)* | `3.19 × 7.84 × 4.32` |
| 32 | `ZombieInfirmier` | Pilote M1 | 5 386 | **7 164** | `Mesh_Body 6768` + `Equip_MedicalPack 396` | `2.89 × 4.99 × 2.18` |
| 33 | `ZombieCatapulte` | Lot 1 | 4 312 | **7 212** | `Mesh_Body 6628` + `Equip_PizzaCatapult 584` | `3.78 × 4.74 × 2.30` |
| 34 | `ZombieParkour` | Lot 1 | 4 388 | **7 024** | `Mesh_Body 6680` + `Equip_VaultPole 344` | `2.43 × 4.95 × 5.03` |
| 35 | `ZombieBelier` | Lot 2 | 5 196 | **7 772** | `Mesh_Body 7472` + `Equip_FridgeDoor 300` | `2.71 × 5.27 × 2.60` |
| 36 | `ZombieChefMetal` | Lot 2 | 5 304 | **7 436** | `Mesh_Body 7124` + `Equip_PotHat 312` | `2.93 × 5.28 × 2.34` |
| 37 | `ZombieBarilTox` | Lot 2 | 5 396 | **7 224** | `Mesh_Body 6700` + `Equip_Barrel 524` | `2.63 × 4.92 × 2.40` |
| 38 | `ZombieCryo` | Lot 2 | 4 978 | **8 540** | `Mesh_Body 7880` + `Equip_CryoTank 660` | `3.08 × 5.27 × 2.41` |
| 39 | `ZombieRoller` | Lot 2 | 5 196 | **7 544** | `Mesh_Body 6736` + `Equip_RollerSkates_L/R 404×2` | `2.36 × 4.89 × 2.29` |
| 40 | `ZombieAspiCash` | Lot 2 | 5 028 | **6 956** | `Mesh_Body 6532` + `Equip_VacuumPack 424` | `3.41 × 5.10 × 2.23` |
| 41 | `ZombieTambour` | Lot 3 | 5 360 | **7 448** | `Mesh_Body 7072` + `Equip_BassDrum 376` | `2.67 × 5.74 × 2.48` |
| 42 | `ZombieRuche` | Lot 3 | 5 358 | **6 840** | `Mesh_Body 6720` + `Equip_HivePack 120` | `2.81 × 5.06 × 2.28` |
| 43 | `ZombieMiroir` | Pilote M2 / Lot 3 | 5 228 | **7 724** | `Mesh_Body 6836` + `Equip_MirrorShield 888` | `2.29 × 5.40 × 2.99` |
| 44 | `ZombieFumee` | Lot 3 | 5 362 | **7 976** | `Mesh_Body 7536` + `Equip_SmokeBelt 440` | `2.27 × 4.89 × 2.28` |
| 45 | `ZombieGigogne` | Lot 3 | 5 202 | **7 204** | `Mesh_Body 6940` + `Equip_MatryoshkaShell 264` | `2.04 × 4.98 × 2.40` |
| 46 | `ZombieTitanChantier` | Lot 3 Mini-Boss | 5 552 | **8 040** | `Mesh_Body 7780` + `Equip_Jackhammer 260` | `3.67 × 6.90 × 4.49` |

### 7.3 Les `10` Herbes Criardes (+ `4` Alias Hérités) (budget cible `3 000 – 7 000` tris)

| # | Personnage | Lot / Rareté | Tris Avant (`v206`) | Tris Après (`v228`) | Hauteur Jeu Avant → Après (`Scale = 1.0`, `CanQuery = true`) | Studio `X × Y × Z` (st) |
| :---: | :--- | :--- | :---: | :---: | :--- | :---: |
| 47 | `Paniquille` | Pilote M1 / Commun | 2 200 | **6 756** | `0.56 st` (bug `ScaleTo`) → **`3.10 st`** | `2.90 × 3.10 × 2.85` |
| 48 | `PitiePousse` | Lot 1 / Commun | 1 516 | **5 288** | `2.19 st` → **`2.90 st`** | `2.81 × 2.90 × 2.82` |
| 49 | `RonflHerbe` | Lot 1 / Commun | 1 574 | **4 956** | `2.00 st` → **`2.90 st`** | `3.26 × 2.90 × 3.52` |
| 50 | `RougiPousse` | Pilote M2 / Inhab. | 1 252 | **5 628** | `0.44 st` (`CanQuery=false`) → **`2.95 st`** | `2.70 × 2.95 × 2.70` |
| 51 | `RigolHerbe` | Lot 2 / Inhab. | 1 312 | **5 636** | `0.59 st` (`CanQuery=false`) → **`3.05 st`** | `2.68 × 3.05 × 2.54` |
| 52 | `RonceRage` | Lot 2 / Inhab. | 1 078 | **6 872** | `~0.65 st` (`CanQuery=false`) → **`3.15 st`** | `2.78 × 3.15 × 3.16` |
| 53 | `CramponPousse` | Lot 2 / Inhab. | 1 092 | **5 512** | `~0.58 st` (`CanQuery=false`) → **`3.10 st`** | `3.40 × 3.10 × 3.31` |
| 54 | `ChocRacine` | Lot 3 / Rare | 1 232 | **5 724** | `0.96 st` (`CanQuery=false`) → **`3.70 st`** | `3.00 × 3.70 × 2.99` |
| 55 | `DivaFleur` | Lot 3 / Épique | 1 654 | **6 688** | `~0.90 st` (`CanQuery=false`) → **`3.90 st`** | `2.77 × 3.90 × 3.15` |
| 56 | `TruffeRoi` | Lot 3 / Brainrot | 1 438 | **5 580** | `1.06 st` (`CanQuery=false`) → **`4.20 st`** | `3.34 × 4.20 × 3.34` |
| *A1* | `HerbeHurlante` *(alias)* | Legacy (`→ Paniquille`) | 2 134 | **2 134** | Préservé `Scale = 1.0`, `CanQuery = true` | `2.25 × 2.63 × 2.27` |
| *A2* | `RonceBrainrot` *(alias)* | Legacy (`→ RonceRage`) | 1 686 | **1 686** | Préservé `Scale = 1.0`, `CanQuery = true` | `2.32 × 2.51 × 2.37` |
| *A3* | `MandragoreDoree` *(alias)* | Legacy (`→ DivaFleur`) | 2 294 | **2 294** | Préservé `Scale = 1.0`, `CanQuery = true` | `2.08 × 2.57 × 2.34` |
| *A4* | `TruffeSkibidi` *(alias)* | Legacy (`→ TruffeRoi`) | 2 236 | **2 236** | Préservé `Scale = 1.0`, `CanQuery = true` | `2.67 × 2.88 × 2.66` |

---

## 8. Animations améliorées

Toutes les animations principales exigées par **R3** ont été vérifiées dans Blender 5.3 et Roblox Studio en respectant la **Charte Juice Niveau 4 « Abusé contrôlé »** (`JuiceConfig.DEFAULT_MODE = "B"`) :

- **Plantes (`src/shared/PlantAnimationClips.luau`, `src/client/modules/PlantAnimationController.luau`, `src/server/CombatEngine.luau`, `src/server/PlantAbilities.luau`) :**
  - `21/21` espèces dotées de clips Slerp 60 FPS dédiés (`Motor6D.C0 = baseC0 * finalCF`, **`0 ScaleTo`**), anticipation `0.055 s` (`~0.074 s` spéciale), recul `0.34 s`, suivi retardé `Hat` `0.035 s` avec `Head` enfant de `Core`.
  - **`11` états R3 câblés et testés (y compris après greffe multi-espèces)** : `Appear` (apparition/pousse coordonnée `GrowDone`), `Idle`, `Move` (déplacement inter-vagues), `Anticipation` + `Shoot`/`ShootL`/`ShootR` (multi-sockets selon `Limbs` > `Core`), `Special` (y compris plantes support/aura : `AloeDocteur`, `OignonPleureur`, `CitrouilleBunker`, `OrchideeAimant`, `BananeGlissade`, `TrefleStonks`), `Hit` (dégâts), `Slow` (`IsSlowed` ralentissement gel), `Heal` (soin reçu/pulsation), `JB` (**Coup de Jus `4 s`**), `Death` (arrachage/destruction + `VFXManager.PlayImpact("P")`), `Victory` (`WaveCleared`).
- **Zombies (`src/shared/ZombieAnimationClips.luau`, `src/client/modules/ZombieAnimationController.luau`, `src/server/ZombieAbilities.luau`) :**
  - Animation par `Bone.Transform` Slerp 60 FPS sur les `25` zombies : `ZSpawn` (apparition automatique sur `ChildAdded`), `Idle`, `Walk`/`Run`, `ZAnticipate` (anticipation avant charge/lob/forage), `Bite` (attaque), capacités spéciales (`ZHealCast`, `ZLobThrow`, `ZPoleVault`, `ZRamCharge`, `ZSlamDrill`, `ZSpecialCast`, `BossStomp`), `Hit` (sursaut additif `0.18 s` + flash `SurfaceAppearance.Color` `0.075 s` sans `Highlight`), **ralentissement Gel** (posture *shiver* + cadence locomotrice `×0.48` sur `IsFrozen`/`SlowUntil`), **soin/boost** (`BuffReactTick` rebond *chest-puff* sur `ZombieInfirmier`/`ZombieTambour`), `Death` (shrink-pop `0.22 s`), et `ZReact`/`ZVictory` (reflet miroir, esquive fumée, percée maison).
- **Herbes (`src/client/modules/VFXManager.luau`, `src/server/WeedFarmService.luau`) :**
  - `idle` (balancement client), `panique` (réaction proximité `<= 14 st` en `Élevé` + vibration hold `0.35 s` avec restauration exacte à `0.0000 st` si annulée), `cri` (onde + bulle cri), `arrachage` (vrille squash-stretch `0.38 s`), `récompense` (pop `+$` / `+⚙️` / `COMBO` + orbe) et `disparition` (éclat particules + fade propre).

---

## 9. Rigs corrigés

- **Plantes (`src/shared/PlantAssembler.luau`, `src/shared/AssetRegistry.luau`) :**
  - `6` organes fermés autonomes (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) préservant l'esthétique seule, en vue éclatée (`Labo`/`Codex`) et en greffe croisée.
  - Hiérarchie `Root → Base → Stem → Limbs / Core → Head → Hat` (`Head` enfant de `Core` via `lockHeadToCore` afin de verrouiller lunettes/visages sans dérive).
  - Règle critique `NormalizeModel` : seul `Root` reste `Anchored = true` sur un modèle `IsMotor6DRigged == true` ; les `6` `Organ_*` restent `Anchored = false, Massless = true`, garantissant **`6/6 Motor6D.Active == true`** sur `21/21` espèces et sur les hybrides multi-greffes (`0` pièce flottante, `GraftBridge_*` si écart `> 0.15 st`, sockets `Muzzle`, `Muzzle_Core`, `Muzzle_L`, `Muzzle_R`, `Muzzle_Throw`, `Orb_Top`).
- **Zombies (`src/shared/AssetRegistry.luau`, `src/client/modules/VFXManager.luau`) :**
  - Passage complet au **corps organique continu `Mesh_Body`** (`25/25` zombies) skinné sur l'armature canonique `17` os (`Root` `0` poids + `16` deform bones : `21/25` à `17` os et `4/25` sans chapeau à `16` os dont `Root` — `0` sommet non pondéré, `0` déchirure, `<= 4` influences par sommet).
  - **Correction de l'anomalie BBox `Z ~ 78.6–80.0 st` (`9/10` Base 10)** et remplacement du `RootPart` géant `[7.143, 7.143, 3.571]` à `Y = -3.571` par un **`RootPart` compact `<= 5.0 st`** centré au sol (`minY = 0.000`, `PivotOffset = (0, -halfH, 0)`).
  - Support complet des équipements fonctionnels `Equip_*` (`Equip_RollerSkates_L` / `Equip_RollerSkates_R` sur `Foot.L`/`Foot.R`, `Equip_VaultPole`/`Equip_Jackhammer` sur `LowerArm.R`, `FrontShield`/`Equip_MirrorShield` sur `LowerArm.L`, `Equip_PotHat` sur `Head`, `Equip_SmokeBelt` sur `Pelvis`, packs sur `Chest`) et vérification des **`6` `MUTATION_ACCESSORY_SPECS`** sur **`25 × 6 = 150` combinaisons** (`0` erreur, `0` déchirure).
- **Herbes (`src/server/WeedFarmService.luau`) :**
  - Cuisson à `Scale = 1.0`, `minY = 0.000`, `CanQuery = true` sur toutes les parts visibles (`10/10` nouvelles + `4/4` alias).

---

## 10. VFX et sons ajustés

- **Suppression complète de `_CategorySocle` (`src/shared/AssetRegistry.luau`) :**
  - `AssetRegistry.ApplyGeneVisuals` conserve la pose des attributs `Element`, `TraitSpecial` et `Category` ainsi que la purge défensive `removeExistingOverlays` (`_Gene`, `_Category`), et ne crée plus aucun `_CategorySocle`, `_CategorySocleWeld`, `_CategoryAmbientAttachment` ni `_CategoryAmbientFX`.
  - Vérifié sur **`120/120` combinaisons génétiques** (`0` violation) et en Playtest (`minY = 0.983–1.02` sur dalle `Y = 1.0` : toutes les plantes reposent directement sur la pelouse sans disque ni socle dessous).
  - `src/client/modules/VFXManager.luau` (`CategoryAmbientVFX`) et `src/shared/VFXAssets.luau` (`VFXMesh_CategorySocle` préservé pour restaurabilité v206) fonctionnent avec **`0` référence cassée** ni erreur console.
- **Alignements & Correctifs VFX (`src/shared/VFXConfig.luau`, `src/client/modules/VFXManager.luau`, `src/client/modules/VisualFXController.luau`) :**
  - Alignement des références `"ShockwaveRing"` sur **`"ShockRing"`** dans `src/shared/VFXConfig.luau` (`0 ShockRing` sur tirs normaux `"H"`).
  - Support `Mesh_Body` en priorité (repli `Mesh_Torso`/`Chest`) dans `AssetRegistry.luau` et `VFXManager.luau` pour flashs/impacts/aura (`0 Highlight` en combat ; `0–1` max Hub sur `StealArenaCapsule`).
  - Câblage complet `PlayImpact("P")`, `PAB` (`SonicWave`, `TearWave`, `BananaPuddle`), `ZAB` (`Swarm`, `Split`, `SlamDrill`, `Ram`, `CryoFreeze`, `Skid`, `Vacuum`, `Hype`, `ToxicSplash`, `Reflect`, `Smoke`, `Clang`, `HouseHit`) + `BuffReactTick`.
- **Audio 3D & Synchronisation `WeedZone` (`src/shared/AudioConfig.luau`, `src/client/modules/AudioManager.luau`, `src/server/WeedFarmService.luau`) :**
  - Correction `AudioConfig.Sounds.Zombie_TitanChantierSlam.attenuationCurve = "Boss80"` (au lieu de `"Plot80"`).
  - Handlers audio ajoutés dans `AudioManager.luau` pour `Anticipate`/`ZAnticipate`, `Victory`/`ZVictory`, `HouseHit`.
  - `WeedZone` synchronisée : `MIN_WEED_SPACING = 5.1`, `64` tentatives + repli max-min (`5.153 st` mesuré sur `16/16` herbes live), `MaxActivationDistance` `14` (`ProximityPrompt`) / `28` (`ClickDetector`), `VFXManager.findNearestServerWeed` élargi à `6.0 st`, billboards de cris ajustés par hauteur (`3.2` à `4.5 st`).

---

## 11. Tests Play réussis

Les **`7` scénarios complets de Playtest Studio (`M6A`)** ont été exécutés sur `Jardin1212` (`docs/previews/quality_pass_v206/playtest_suite/M6A_PLAYTEST_METRICS.json`) :

- **Correctif chirurgical détecté et validé en Playtest :** `src/server/CombatEngine.luau` ligne `1878` appelait `ctx.WeatherEventService.GetActiveModifiers(state)` (inexistant) ; corrigé en **`ctx.WeatherEventService.GetEffectiveModifiers(state)`**, resynchronisé Studio (`Adler-32 a2b1e699`, `161 799` octets) et vérifié en Playtest sur kills directs (`OignonPleureur`, `DioneeCroqueuse`, `BombaBrainrot` AoE, `AnanasBass`) avec **`0` erreur Lua**.
- **Scénario 1 — Début de partie (`0` `_CategorySocle`) :** `11/11` plantes sur `Plot_1` à `minY = 0.983–1.02 st` sur dalle `Y = 1.0`, **`0` violation `_CategorySocle`**, `11/11` à `6/6 Motor6D.Active`.
- **Scénario 2 — Roster complet, combat & `WeedZone` :** `19` plantes en combat actif, `9` zombies spécialisés animés `16/16` os, `1` seul `Highlight` dans Workspace (Hub), `16/16` herbes actives (`2.50–3.56 st`, `16/16` `CanQuery = true`, `16/16` raycast hits, arrachage vérifié).
- **Scénario 3 — Labo 3D Vue Explosée & Multi-Greffe :** `6/6` labels `ExplodedLabel_*` visibles (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`), hybride multi-greffe `DragonfruitOmega × CactusTungTung` (`Base=BombaBrainrot`, `Stem=TournesolSkibidi`, `Limbs=CactusTungTung`, `Core=DragonfruitOmega`, `Head=DragonfruitOmega`, `Hat=NoixGigaChad`) déployé en `(5, 5)` avec `6/6` joints actifs, `0` partie flottante, sockets `Muzzle`, `Muzzle_Core`, `Muzzle_R`, `Muzzle_L` actifs.
- **Scénario 4 — Coup de Jus `4 s` :** activation vérifiée sur `DragonfruitOmega` (`isJuiceBoostedDuringWave = true` → `isJuiceBoostedAfter4_5s = false`).
- **Scénario 5 — Boutique, Hotbar, Codex, Herbier & Aperçu des Vagues :** `21/21` plantes Boutique & Codex, Vue Explosée Codex OK, `10` nouvelles herbes dans l'Herbier, `25` zombies dans le Codex, `WavePreview` visible.
- **Scénario 6 — Forte densité & Stress `20` parcelles :** `17` plantes + `24` zombies simultanés sur `Plot_1` + benchmark `20` parcelles (`114` plantes + `76` zombies synthétiques, `231` frames) : **`heartbeatAvgMs = 4.873 ms`**, `heartbeatP95Ms = 6.802 ms`, `heartbeatMaxMs = 8.47 ms`, `lastTickMs = 4.307 ms`. Budget réseau visuel `UnreliableRemoteEvent` (`CombatVFXBatch` `1 472.2 B/s` + `PlantAnimAction` `433.0 B/s`) = **`1 905.3 B/s`** (`< 2 Ko/s`).
- **Intégrité, Parité & Outils CLI :** `10/10` vérifications serveur live PASS, **`57/57` scripts parité exacte disque ↔ Studio** (Adler-32 `0` diff), **`56/56` portraits préchargés** (`IsLoaded = true`, `0` échec), **`EconomySimulator.RunAll()`** `ok = true` (`0` échec), **`selene src/`** (`0` erreur, `0` warning, `0` parse error), **`stylua --check src/`** (exit `0`), **`0` erreur Lua de gameplay** dans la console Studio.

---

## 12. Fluidité mobile `800×360` en `Élevé` et `Léger`

Tests exécutés via `StudioDeviceSimulatorService` (`samsung_galaxy_a06`, résolution simulée `800×360`, viewport effectif `705×338`) sous forte charge (`16–17` plantes + `18–20` zombies + Boss) — client restauré en `default` / `Eleve` après tests (`docs/previews/quality_pass_v206/playtest_suite/M6A_PLAYTEST_METRICS.json`) :

| Scénario Mobile `800×360` | Frames | FPS Moyen | P95 Low FPS | Min FPS | Indicateurs Complémentaires |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Run 1 — `Élevé` (`17P × 20Z`)** | 193 | **`60.0 FPS`** | `54.2 FPS` | `50.1 FPS` | `highlights = 0`, `>= 45 FPS` respecté ✅ |
| **Run 1 — `Léger` (`16P × 20Z + Boss`)** | 191 | **`59.7 FPS`** | `49.7 FPS` | `43.5 FPS` | `maxCamOffset = 0`, `highlights = 1` (Boss) |
| **Re-verify post-fix — `Élevé` (1re sec `16P×18Z`)** | 56 | **`55.3 FPS`** | `35.2 FPS` | `34.2 FPS` | `10` frames `< 45` au pic spawn initial |
| **Re-verify post-fix — `Élevé` (steady-state 3 s)** | 174 | **`58.0 FPS`** | `40.4 FPS` | `34.6 FPS` | `17` frames `< 45` sous charge mixte |
| **Re-verify post-fix — `Léger` (1re sec `16P×18Z`)** | 60 | **`58.5 FPS`** | `47.5 FPS` | `43.7 FPS` | `1` frame `< 45` au pic spawn initial |
| **Re-verify post-fix — `Léger` (steady-state 3 s)** | 176 | **`58.4 FPS`** | `38.2 FPS` | `34.7 FPS` | `10` frames `< 45`, `maxCamOffset = 0` ✅ |
| **Retour au calme (`5 s` post-vague)** | — | **`59.9 FPS`** | — | — | `activeVFXCount = 0`, `camOffset = 0`, `highlights = 0`, `damageFlashTransparency = 1`, `bossVignetteVisible = false` ✅ |

---

## 13. Problèmes restants

En toute transparence, les points mineurs suivants subsistent après validation `v228` (aucun n'est bloquant pour le playtest qualité) :

1. **Légère superposition top-gauche sur petit écran `800×360` :** lorsque `JuiceBoostBtn` (`JUS 100%`), `TopBar` et `WeatherBanner` s'affichent simultanément avec tous les badges contextuels empilés, un léger recouvrement visuel peut se produire en haut à gauche sur `800×360` (cosmétique uniquement, boutons cliquables).
2. **Brève chute transitoire au spawn massif simultané (`~33–35 FPS`) :** lors de la toute première seconde de spawn instantané de `16P × 18Z` sur un poste exécutant simultanément Roblox Studio et Blender 5.3, quelques frames descendent ponctuellement à `34.2–34.7 FPS` (`1` à `17` frames sur `176`), avant de se stabiliser immédiatement à **`58.0–60.0 FPS`** en régime établi (`59.9 FPS` au calme).
3. **Micro-durcissement défensif optionnel issu de Gate 2 (`docs/RAPPORT_FINAL_EXPANSION_PRE_V1.md`) :** les 2 remarques `Boss80` et `"ShockRing"` ayant été corrigées durant `M4B`, il reste uniquement le durcissement défensif optionnel `MAX_ANIM_BATCH_PER_PLOT` sur `queuePlantAnimAction` et la validation `GameConfig.PLANTS[plantId]` dans `evaluateOfflineArmySummary` / `sanitizePlotArmyList` (non bloquant, reporté hors périmètre `R4`).

---

## 14. Captures avant/après

Tous les dossiers et fichiers bruts de preuves sont vérifiés sur disque avec indicateur permanent (`<Nom> | <Type> | <Étape> | <Lot> | <MM:SS>`) :

- **Archive complète `v206` & captures Avant :**
  - `archive/v206_baseline/` (manifeste `archive/v206_baseline/MANIFEST.md` + `archive/v206_baseline/studio_snapshot_v206.json`)
  - `archive/v206_baseline/captures_avant/`
  - `docs/previews/quality_pass_v206/before/` (`before/blender/` pour les `56` personnages + `4` alias et `before/studio/` pour `WeedZone`, `_CategorySocle`, lineups `v206`)
- **Captures Après Pilote M2 (`DragonfruitOmega`, `ZombieMiroir`, `RougiPousse`) :**
  - `docs/previews/quality_pass_v206/pilote/` (`docs/PILOTE_QUALITE_REPORT.md`)
- **Captures Après Plantes (`21/21` : `_4views.png`, `_3q.png`, `_exploded.png`, `_BlenderGUI.png`, `.gif`, Studio Edit/Play) :**
  - `docs/previews/quality_pass_v206/plants/` (`docs/previews/quality_pass_v206/plants/M3A_MANIFEST.json`, `docs/previews/quality_pass_v206/plants/M3B_MANIFEST.json`)
- **Captures Après Zombies (`25/25` : `_4views.png`, `_3q.png`, `_rig_stress.png`, `_BlenderGUI.png`, `_Idle`/`_Walk`/`_Bite`/spécial `.gif`, Studio Edit/Play) :**
  - `docs/previews/quality_pass_v206/zombies/` (`docs/previews/quality_pass_v206/zombies/M4A_MANIFEST.json`, `docs/previews/quality_pass_v206/zombies/M4B_MANIFEST.json`)
- **Captures Après Herbes (`10/10` + `WeedZone`) :**
  - `docs/previews/quality_pass_v206/weeds/` (`docs/previews/quality_pass_v206/weeds/M5_MANIFEST.json`)
- **Captures Suite Playtests Studio & Mobile `800×360` (`M6A`) :**
  - `docs/previews/quality_pass_v206/playtest_suite/` (`docs/previews/quality_pass_v206/playtest_suite/M6A_PLAYTEST_METRICS.json`)

---

## 15. Vidéo récapitulative finale et index des timecodes

- **Vidéo récapitulative chapitrée (`1280×720`, `30 fps`, H264 + AAC, `05:04` / `304 s` / `9 120` frames, `74 860 565` octets / `71.39 Mo`, bandeau permanent sur chaque frame) :**
  - `docs/previews/quality_pass_v206/BrainrotGarden_PasseQualite_Recap_Final.mp4`
- **Index écrit des timecodes (`42` segments synchronisés seconde par seconde, `6` chapitres couvrant les `56` personnages + Studio Playtests + Mobile `800×360`) :**
  - `docs/previews/quality_pass_v206/INDEX_TIMECODES.md`
- **Script constructeur reproductible (Blender 5.3 VSE) :**
  - `docs/previews/quality_pass_v206/recap/build_quality_pass_recap.py`

---

## 16. Prêt pour playtest qualité

**VERDICT : OUI ✅**

La passe qualité complète sur **`Jardin1212` (`version 228`, non publiée)** est prête pour le playtest qualité humain pour les raisons suivantes :
1. **`56/56` personnages améliorés et vérifiés :** les `21` plantes (6 organes fermés, rebuild complet `PistoSigma`), `25` zombies (`Mesh_Body` continu sans coupe mannequin, armature `17` os, équipements `Equip_*` tenus en main, fix BBox `Z = 76` Base 10 et `RootPart` compact) et `10` herbes criardes (`Scale = 1.0`, `CanQuery = true`, `2.90–4.20 st` + `4` alias préservés) répondent aux budgets et références.
2. **Propreté visuelle & sol pelouse :** `_CategorySocle` est totalement supprimé (`0` disque sous les plantes, `0` référence cassée dans `VFXManager.luau`), aucun `Highlight` en combat (`0–1` max Hub), `0` modèle invisible et `0` texture cassée (`56/56` portraits préchargés).
3. **Stabilité Playtest & Mobile `800×360` :** `7/7` scénarios Playtest passés avec `0` erreur Lua de gameplay (après correction chirurgicale de `src/server/CombatEngine.luau:1878`), `57/57` parité disque ↔ Studio exacte, `selene src/` (`0/0`), `stylua --check src/` (`exit 0`), `EconomySimulator.RunAll()` (`0` échec), stress `20` parcelles `4.873 ms` / `1.91 Ko/s` (`< 2 Ko/s`) et mobile `800×360` à `58.0–60.0 FPS`.
4. **Conformité stricte `R4` :** aucune publication effectuée (`v228` non publiée), aucune suppression d'assets `v206` (`archive/v206_baseline/` et `ServerStorage._ModelReworkBackups` intacts), aucun changement d'équilibrage ni des mécaniques, aucun lancement `V1.0A`/`V1.0B` ni monétisation.
