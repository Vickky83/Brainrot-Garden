# Dossier Complet de Validation Humaine — Pilote 7 Personnages (`v228 → v237`)

> **Statut :** **PRÊT POUR VALIDATION HUMAINE EXPLICITE (`HUMAN_VALIDATION_PAUSE`)**  
> **Jeu / Place :** `Brainrot Garden` / `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`)  
> **Version de départ :** **`v228`** (non publiée) → **Version sauvegardée :** **`v237`** (non publiée, `save_place` effectué)  
> **Règle de périmètre respectée :** `0` publication, `0` modification de gameplay/équilibrage/stats, `0` lancement V1.0A/V1.0B ou monétisation.  
> **Gates indépendants :** **Gate 1 (`PASS`)** ([GATE_RESULT.md](file:///C:/Users/steve/.gemini/antigravity/scratch/teamwork/eff2dd9a-71cc-4e80-8932-22462582f626/.agents/teamwork/teamwork_orchestrator_1/GATE_RESULT.md)) + **Gate 2 Cold-Start Review (`PASS`, 0 blocker)**.

---

## 1. Archive `v228`, Conservation des Anciennes Versions & Audit `56/56`

- **Archive complète `v228` sur disque :** [archive/v228_baseline/MANIFEST.md](file:///c:/Users/steve/Desktop/Roblox/archive/v228_baseline/MANIFEST.md) — `4 216` fichiers classés par catégorie (`plantes/`, `zombies/`, `herbes/`, `organes/`, `rigs/`, `animations/`, `VFX/`, `sons/`, `textures/`, `captures_avant/` + `studio_snapshot_v228.json` de `634 470` octets).
- **Backup Studio `v228` in-place :** `ServerStorage._ModelReworkBackups.Snapshot_v228_Original` (`Assets` + `MaterialService_BG`).
- **Anciennes versions conservées strictement intactes :**
  - `archive/v206_baseline/` (`3 802` fichiers), `blender/assets/brainrot_v3_sculpt_backup/` (`46` fichiers), `blender/assets/_backup_before_rework/` (`422` fichiers), et les `9` sauvegardes Studio antérieures dans `ServerStorage._ModelReworkBackups`.
- **Candidates rejetées & anciennes textures du Pilote archivées :** [archive/rework_v228_rejected/](file:///c:/Users/steve/Desktop/Roblox/archive/rework_v228_rejected/) (`306` fichiers répartis sur les `7` personnages : rounds précédents, rendus rejetés et textures antérieures).
- **Audit visuel complet `56/56` :** [docs/AUDIT_VISUEL_COMPLET_V228.md](file:///c:/Users/steve/Desktop/Roblox/docs/AUDIT_VISUEL_COMPLET_V228.md) — classement du plus faible (`#1 ZombieGigogne`, `1.5/10`) au plus réussi (`#56 Paniquille`, `6.2/10`), planches `docs/previews/audit_v228/`, et stratégie `v206` vs `Référence` pour `30/56` personnages.

---

## 2. Synthèse Concours & Tableau Triangles / IDs des 7 Pilotes

Tous les matériaux utilisent des **tuiles peintes Nano Banana `1024×1024` seamless** ([blender/assets/rework_v228/nano_banana_tiles/](file:///c:/Users/steve/Desktop/Roblox/blender/assets/rework_v228/nano_banana_tiles/)) composées sans chevauchement (`0.0 %` UV overlap, `0` Emissive).

| # | Personnage | Type | Version Choisie & Itérations | Tris `v206` → `v228` → **`v6_Rework228`** | Open Cloud Asset ID (`Jardin1212`) | Hauteur Studio (st) | Comparatif & Captures |
| :-: | :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| **1/7** | **`RafflesiaToxique`** | Plante | `CandA` R5 (`APPROVE_CAND_A` + polish visage/veines/canons/bouche) | `2 314` → `5 604` → **`11 840`** | `115651536507925` | `5.025` | [compare_polish_RafflesiaToxique.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/RafflesiaToxique/compare_polish_RafflesiaToxique.png) |
| **2/7** | **`PimentTurbo`** | Plante | `CandA` R4 (R2 rejeté → REDO R3 + polish R4 sans barre cou) | `2 388` → `6 268` → **`11 132`** | `136018748963712` | `4.578` | [compare_polish_PimentTurbo.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/PimentTurbo/compare_polish_PimentTurbo.png) |
| **3/7** | **`BambouSniper`** | Plante | `CandA` R3 (`APPROVE_CAND_A` + bottes/gilet/mains/Muzzle_R `0.000 m`) | `2 020` → `5 052` → **`11 392`** | `122810849233220` | `4.450` | [compare_polish_BambouSniper.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/BambouSniper/compare_polish_BambouSniper.png) |
| **4/7** | **`DioneeCroqueuse`** | Plante | `CandB` Hybride + Micro-Polish torse/gilet biker | `2 524` → `7 718` → **`11 764`** | `96370825010214` | `4.585` | [compare_polish_DioneeCroqueuse.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/DioneeCroqueuse/compare_polish_DioneeCroqueuse.png) |
| **5/7** | **`MaisPopcorn`** | Plante | **Fusion A+B** (`APPROVE` — grains A + popcorn/dos/chaussures B) | `1 862` → `7 724` → **`11 982`** | `106500282142981` | `4.068` | [compare_polish_MaisPopcorn.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/MaisPopcorn/compare_polish_MaisPopcorn.png) |
| **6/7** | **`LotusCristal`** | Plante | `CandA` + Micro-Polish **Prisme / Cristal facetté arêtes vives** | `1 764` → `5 704` → **`8 860`** | `80803391884552` | `3.798` | [compare_polish_LotusCristal.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/LotusCristal/compare_polish_LotusCristal.png) |
| **7/7** | **`ZombieBasique`** | Zombie | `CandA` R3 (`Mesh_Body` continu + **`17` os** dont `Hat` + `rig_stress`) | `5 140` → `6 872` → **`13 052`** | `114809751046818` | `4.491` | [compare_polish_ZombieBasique.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/ZombieBasique/compare_polish_ZombieBasique.png) |

---

## 3. Verdicts Zone par Zone des 7 Pilotes

*(Dossiers complets `critic_report.md`, `judge_report.md` et `tech_gate_report.json` archivés sous `docs/previews/rework_v228/pilot/<Personnage>/`.)*

1. **`RafflesiaToxique` (`11 840` tris, `16` sockets — ✅ VALIDÉ)**
   - **Silhouette & Pétales :** 5 énormes pétales charnus rouge corail à taches blanches/jaunes nettes ; visage centré remplissant la collerette affinée (effet « donut » supprimé).
   - **Visage & Couleurs :** grands yeux jaunes lumineux enfoncés sous sourcils en V, bouche large avec crocs 3D et intérieur toxique ; canons/poings vert toxique profond saturé ; veines organiques sinueuses sur le torse ; 4 grosses racines au sol (`minY = 0`).
   - **Organes & Animation :** `6` `Organ_*` séparables + clips `Idle`, `Shoot`, `Special`, `Hit` injectés dans `PlantAnimationClips`.
2. **`PimentTurbo` (`11 132` tris, `18` sockets — ✅ VALIDÉ)**
   - **Casque & Visage :** casque jet moto enveloppant les tempes et joues avec coques blanches latérales, bande damier SSAA nette, arcades en V sur yeux or enfoncés et grande bouche sculptée à dents séparées.
   - **Corps, Bras & Base :** blouson biker noir cintré à bande damier et 2 gros pots d'échappement chromés dans le dos, vraies feuilles de calice recourbées (zéro barre horizontale au cou), gros gants jaunes à doigts tenant les 2 drapeaux à damiers, jambes dynamiques et baskets montantes à ailes latérales.
   - **Organes & Animation :** `6` `Organ_*` séparés proprement (`Limbs` écartés en vue éclatée) + clips `Idle`, `Shoot`, `Hit`.
3. **`BambouSniper` (`11 392` tris, `17` sockets — ✅ VALIDÉ)**
   - **Silhouette & Coiffe :** grand chapeau conique tressé détaillé (`Hat`), visage bambou subtilement galbé (non cylindrique) avec nœuds et regard concentré.
   - **Armes & Jonctions :** vraies mains articulées tenant fermement le fusil sniper devant le gilet tactique sculpté (`0` clipping), carquois dorsal, bottes robustes et ancrées ; **`Limbs_Muzzle_R` aligné à `0.000 m`**.
   - **Organes & Animation :** `6` `Organ_*` + clips `Idle`, `Shoot`, `Hit`.
4. **`DioneeCroqueuse` (`11 764` tris, `17` sockets — ✅ VALIDÉ)**
   - **Visage & Crête :** immense mâchoire carnassière ouverte à dents coniques individuelles, crête punk rose agressive, regard plissé sous sourcils en V, feuilles latérales massives à nervures nettes.
   - **Micro-polish Torse/Gilet Biker :** pectoraux et abdos végétaux sculptés en continu dans le volume (zéro boule collée), gilet ouvert à revers épais, coutures et clous métalliques lisibles, bordures/poches déchirées et dos cintré non cylindrique, bottes à lacets roses.
   - **Organes & Animation :** `6` `Organ_*` séparables proprement + clips `Idle`, `Shoot`, `Hit`.
5. **`MaisPopcorn` (`11 982` tris, `19` sockets — ✅ VALIDÉ)**
   - **Fusion A + B :** épi à grains de maïs sculptés et peints (finie la texture lisse), dôme de popcorns volumineux et irréguliers, lunettes 3D rouge/bleu ajustées, gilet rayé rouge/blanc cintré avec logo popcorn dorsal.
   - **Armes & Base :** doubles pistolets popcorn sculptés tenus en main, feuilles charnues, jambes solides et baskets massives.
   - **Organes & Animation :** `6` `Organ_*` + clips `Idle`, `ShootL`, `ShootR`, `Hit`.
6. **`LotusCristal` (`8 860` tris, `21` sockets — ✅ VALIDÉ)**
   - **Micro-polish Prisme / Cristal :** toutes les zones cristal (couronne, halo, cristaux portés en main, plastron, piédestal et bordure prismatique du nénuphar) taillées en **vrais prismes polyédriques à facettes planes (`flat shading` + contraste cyan/saphir)** — zéro rendu savon/jade mou.
   - **Visage & Base :** visage délicat et porcelaine douce, collerette multi-pétales, bras élégants, nénuphar continu à la base (`minY = 0`).
   - **Organes & Animation :** `6` `Organ_*` + clips `Idle`, `Shoot`, `Harvest`, `Hit`.
7. **`ZombieBasique` (`13 052` tris, `17` os — ✅ VALIDÉ)**
   - **Visage & Look :** lunettes MLG pixelisées, yeux globuleux asymétriques dans orbites sombres, narines sculptées, bouche ouverte avec dents et langue rose courbée naturelle.
   - **Corps Continu & Rig :** costume marron à revers + cravate rouge, manches et genoux déchirés en relief, vraies mains à doigts, grosses chaussures bleues ; **`Mesh_Body` continu sans découpe mannequin**, **`17` os exacts** (os `Hat` rétabli, `Root` à `0` poids), `rig_stress` validé sans déchirure ni torsion anormale.

---

## 4. Intégration Studio `Jardin1212`, Suppression `_CategorySocle`, Animations & Correctif `PlantParts`

- **Suppression complète de `_CategorySocle` :**
  - `ReplicatedStorage.Assets.VFX.VFXMesh_CategorySocle` supprimé (record archivé dans [archive/v228_baseline/VFX/VFXMesh_CategorySocle_record.json](file:///c:/Users/steve/Desktop/Roblox/archive/v228_baseline/VFX/VFXMesh_CategorySocle_record.json)).
  - Nettoyage synchronisé disque + Studio (`VFXAssets.luau`, `VFXConfig.luau`, `PlantAssembler.luau`, `OrganViewportPreview.luau`, `VFXManager.luau`), tout en conservant `VFXConfig.GetCategorySpec` et les `4` `MaterialVariant` (`BG_*`). Scan `src/` et Studio : **`0` référence active**.
- **Correctif Double Synchronisation `Assets.Plants` + `Assets.PlantParts` :**
  - Lors du premier test Play, les 6 plantes sur pelouse affichaient encore les anciens organes car `PlantAssembler.AssemblePlant` lit `ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Heads,Limbs,Hats}` qui contenait encore `v5_M3*`.
  - Les `36` organes (`6×6`) ont été synchronisés vers `Assets.PlantParts` (avec `Motor6D` internes purgés, `Anchored = true` sur templates, `PreserveAuthoredSockets = true`, `ReworkVersion = "v6_Rework228"`), et la règle + code de double synchro ont été verrouillés dans [PLAYBOOK_QUALITE_3D_APPRIS_PILOTE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYBOOK_QUALITE_3D_APPRIS_PILOTE.md) et [studio_calibrate_batch.luau](file:///c:/Users/steve/Desktop/Roblox/blender/assets/rework_v228/pilot/studio_calibrate_batch.luau).
- **Animations Blender 5.3 :**
  - Nouveaux clips Slerp 60 FPS injectés dans `ReplicatedStorage.Shared.PlantAnimationClips` (`589 312` octets, `21` espèces, compilé sans erreur) et synchronisés sur disque (`src/shared/PlantAnimationClips.luau`) ; `ZombieAnimationClips` vérifié complet (`16` clips dont `Hat`).

---

## 5. Preuves Visuelles, Tests Playtest & Performance Mobile `800×360`

- **Vitrine Live Blender 5.3 (`MATERIAL`, `AgX`) :**
  - Lineup 7 Pilotes : [Blender_Pilot7_Lineup.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/Blender_Pilot7_Lineup.png)
  - Vidéo animée Blender 5.3 : [Blender_Pilot7_Preview.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot/Blender_Pilot7_Preview.mp4)
- **Captures & Vidéos Playtest `Jardin1212` (`docs/previews/rework_v228/pilot_ingame/`) :**
  - Début de partie : [01_start_plot1.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/01_start_plot1.jpg)
  - Boutique (portraits `BambouSniper` & `RafflesiaToxique` `v6`) : [02_boutique_v6.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/02_boutique_v6.jpg)
  - Labo 3D (greffes & vue éclatée) : [03_labo_3d.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/03_labo_3d.jpg)
  - Codex (Plantes / Zombies `ZombieBasique v6` / Herbier) : [04_codex_plantes.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/04_codex_plantes.jpg), [05_codex_zombies_v6.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/05_codex_zombies_v6.jpg), [06_codex_herbier.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/06_codex_herbier.jpg)
  - Zone Herbes (référence `v228` avant Lots 4–5) : [07_weeds_zone_v228_baseline.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/07_weeds_zone_v228_baseline.jpg)
  - **7 Pilotes + Hybride multi-greffes en plein jour sur la pelouse (`0` `_CategorySocle`) :** [09_pilot7_hybrid_daylight.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/09_pilot7_hybrid_daylight.jpg)
  - **Gros plan 6 Plantes Pilotes `v6` :** [11_pilot6_plants_closeup.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/11_pilot6_plants_closeup.jpg)
  - **Gros plan `ZombieBasique` `v6` animé :** [10_zombie_basique_v6_closeup.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/10_zombie_basique_v6_closeup.jpg)
  - **Vue Mobile `800×360` :** [12_mobile_800x360.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/12_mobile_800x360.jpg)
  - **Vidéos Playtest :** [14_pilot_playtest_v6_daylight.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/14_pilot_playtest_v6_daylight.mp4) (+ capture vague combat [13_wave1_zombie_combat_v228clip.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_v228/pilot_ingame/13_wave1_zombie_combat_v228clip.mp4))
- **Benchmarks, Lint & Console (`Jardin1212` `v237`) :**
  - **Mobile `800×360` VFX `Eleve` :** **`60.0 FPS`** (`83` frames, viewport exact `[800, 360]`, `0` modèle invisible, `0` texture cassée).
  - **Mobile `800×360` VFX `Leger` :** **`59.9 FPS`** (`83` frames).
  - **Animation Slerp (`_Step27Benchmark`, 20 plantes) :** **`60 FPS`** (`avgMs = 16.65 ms`, `p95Ms = 18.36 ms`).
  - **Stress 20 Parcelles (`_Step31ServerBench`, `114` plantes, `76` zombies) :** `ok = true`, `heartbeatAvgMs = 4.119 ms`, `heartbeatP95Ms = 5.485 ms`, `heartbeatMaxMs = 7.433 ms`.
  - **Console Studio :** `0` erreur Lua de gameplay.
  - **`selene src/` :** `0 errors, 0 warnings, 0 parse errors` (`SELENE_EXIT=0`).
  - **`stylua --check src/` :** `STYLUA_ALL_SRC_EXIT=0`.

---

## 6. Playbook Capitalisé & Plan des 5 Lots Restants (`10 + 10 + 10 + 10 + 9`)

Tous les enseignements du Pilote (orbites oculaires, dents 3D, coiffes enveloppantes, cristaux facettés `flat shading`, coutures UV cachées à l'arrière, zéro barre au cou, `PreserveAuthoredSockets`, double synchro `Plants` + `PlantParts`, `WorldPivot` zombie avant `ScaleTo`, mode Hybride Parallèle Blender + Nano Banana par lot de 10) sont consignés dans :
- **[docs/PLAYBOOK_QUALITE_3D_APPRIS_PILOTE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYBOOK_QUALITE_3D_APPRIS_PILOTE.md)**

**Découpage proposé des 49 personnages restants :**
1. **Lot 1 (10 Plantes P0/P1) :** `AnanasBass`, `BananeGlissade`, `OrchideeAimant`, `TrefleStonks`, `AloeDocteur`, `CitrouilleBunker`, `OignonPleureur`, `DragonfruitOmega`, `MentheChill`, `CactusTungTung`.
2. **Lot 2 (5 Plantes restantes + 5 Zombies P0) :** `PistoSigma`, `NoixGigaChad`, `ChampiAcide`, `BombaBrainrot`, `TournesolSkibidi` + `ZombieGigogne`, `ZombieTambour`, `ZombieTitanChantier`, `ZombieParkour`, `ZombieCone`.
3. **Lot 3 (10 Zombies) :** `ZombieInfirmier`, `ZombieCatapulte`, `ZombieRoller`, `ZombieChefMetal`, `ZombieBelier`, `ZombieConeTriple`, `ZombieBouclier`, `ZombieSprinter`, `ZombieVRGlitch`, `ZombieInvoqueur`.
4. **Lot 4 (9 Zombies restants + 1 Herbe) :** `ZombieTresor`, `ZombieMini`, `ZombieCryo`, `ZombieBoss`, `ZombieBarilTox`, `ZombieAspiCash`, `ZombieRuche`, `ZombieFumee`, `ZombieMiroir` + `CramponPousse`.
5. **Lot 5 (9 Herbes Criardes restantes + 4 alias) :** `ChocRacine`, `DivaFleur`, `RougiPousse`, `RigolHerbe`, `TruffeRoi`, `RonceRage`, `RonflHerbe`, `PitiePousse`, `Paniquille`.

---

**En attente de votre validation humaine explicite (`GO Lot 1` ou retours ciblés) avant de lancer la suite.**
