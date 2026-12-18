# Rapport Maître — Refonte Complète des Modèles 3D (*Brainrot Garden* / `Jardin1212`)

> **Date de démarrage :** 15/12/2026  
> **Sauvegardes sécurisées avant toute modification :**
> - Disque Blender : `blender/assets/_backup_before_rework/{brainrot_v4_backup, zombies_v1_backup}` (+ `brainrot_v3_sculpt_backup` intouché)
> - Studio : `ServerStorage._ModelReworkBackups.Snapshot_v78_Original` (`Assets_v78` + `Hub_v78`)
> **Règle d'exécution :** Strictement **1 modèle à la fois**, capture AVANT → diagnostic → rework + optimisation mobile → 4 vues (face/dos/côté/dessus) → rig + tests de mouvements → intégration Roblox Studio → correction code si nécessaire → Playtest live (0 erreur console + perf mobile) → captures APRÈS (lumière réelle du jeu) → GIFs (turntable + animations) → inspection visuelle → `save_place`.

---

## 📋 Inventaire Complet des 30 Modèles 3D Existants

| # | Modèle | Catégorie | Source initiale (`v78`) | Statut |
| :-: | :--- | :--- | :--- | :---: |
| 1 | `TournesolSkibidi` (6 organes) | Plante modulaire | Blender v4 (`12 388` tris) → **v4.5 (`4 336` tris, `-65 %`)** | ✅ **FAIT (`v81`)** |
| 2 | `PistoSigma` (6 organes) | Plante modulaire | Blender v4 (`11 248` tris) → **v4.5 (`4 268` tris, `-62 %`)** | ✅ **FAIT (`v84`)** |
| 3 | `NoixGigaChad` (6 organes) | Plante modulaire | Blender v4 (`9 920` tris) → **v4.5 (`4 260` tris, `-57 %`)** | ✅ **FAIT (`v87`)** |
| 4 | `CactusTungTung` (6 organes) | Plante modulaire | Blender v4 (`9 800` tris) → **v4.5 (`4 256` tris, `-57 %`)** | ✅ **FAIT (`v90`)** |
| 5 | `ChampiAcide` (6 organes) | Plante modulaire | Blender v4 (`10 468` tris) → **v4.5 (`4 504` tris, `-57 %`)** | ✅ **FAIT (`v92`)** |
| 6 | `BombaBrainrot` (6 organes) | Plante modulaire | Blender v4 (`10 284` tris) → **v4.5 (`4 434` tris, `-57 %`)** | ✅ **FAIT (`v95`)** |
| 7 | `ZombieBasique` | Zombie riggé | Blender Fusion A (`9 284` tris, 0 anim) → **v2 (`5 140` tris, `-45 %`, anim 17 os live)** | ✅ **FAIT (`v97`)** |
| 8 | `ZombieCone` | Zombie riggé | Blender Fusion A (`9 564` tris, 0 anim live) → **v2 (`4 956` tris, `-48 %`, `10/10` QA, anim 17 os live)** | ✅ **FAIT (`v100`)** |
| 9 | `ZombieSprinter` | Zombie riggé | Blender Fusion A (`10 036` tris, 0 anim live) → **v2 (`5 280` tris, `-47 %`, `10/10` QA, anim Run 17 os live)** | ✅ **FAIT (`v102`)** |
| 10 | `ZombieBoss` | Boss | Procedural Studio (`11` blocs) → **Roi Couronné Fusion A (`6 224` tris, `10/10` QA, `17` os, `ZBossStomp` live)** | ✅ **FAIT (`v104`)** |
| 11 | `ZombieConeTriple` | Zombie élite | Fallback Studio (`6` blocs) → **Fusion A 3 cônes blindé (`4 800` tris, `10/10` QA, `17` os live)** | ✅ **FAIT (`v106`)** |
| 12 | `ZombieBouclier` | Zombie élite | Fallback Studio (`4` blocs + `FrontShield`) → **SWAT Fusion A + `FrontShield` 3D destructible (`5 212` tris, `10/10` QA, `17` os live)** | ✅ **FAIT (`v108`)** |
| 13 | `ZombieVRGlitch` | Zombie élite | Fallback Studio (`6` blocs) → **Cyber-VR Fusion A (`4 988` tris, `10/10` QA, `17` os live)** | ✅ **FAIT (`v110`)** |
| 14 | `ZombieInvoqueur` | Zombie élite | Fallback Studio (`5` blocs) → **Mage Nécromancien Fusion A (`4 648` tris, `10/10` QA, `17` os live)** | ✅ **FAIT (`v112`)** |
| 15 | `ZombieTresor` | Zombie spécial | Fallback Studio (`5` blocs) → **Coureur au Trésor Fusion A (`5 016` tris, `10/10` QA, `17` os `Run` live)** | ✅ **FAIT (`v114`)** |
| 16 | `ZombieMini` | Zombie invoqué | Fallback Studio (`3` blocs) → **Diablotin Chibi Fusion A (`4 232` tris, `10/10` QA, `17` os `Run` live)** | ✅ **FAIT (`v116`)** |
| 17 | `HerbeHurlante` | Mauvaise herbe | Procedural Studio (`7` blocs) → **Blender PBR `1` draw call (`119543689906014`, `gap = 0.0000`)** | ✅ **FAIT (`v119`)** |
| 18 | `RonceBrainrot` | Mauvaise herbe | Procedural Studio (`7` blocs) → **Blender PBR `1` draw call (`97539198308311`, `gap = 0.0000`)** | ✅ **FAIT (`v121`)** |
| 19 | `MandragoreDoree` | Mauvaise herbe | Procedural Studio (`7` blocs) → **Blender PBR `1` draw call (`128435385306868`, `gap = 0.0000`)** | ✅ **FAIT (`v123`)** |
| 20 | `TruffeSkibidi` | Mauvaise herbe | Procedural Studio (`8` blocs) → **Blender PBR `1` draw call (`90609608474428`, `gap = 0.0000`)** | ✅ **FAIT (`v125`)** |
| 21 | `GeneticsMachine` | Bâtiment Hub | Procedural Studio (`11` blocs) → **Blender PBR + hélice `SpinDNA` (`85108146897290`)** | ✅ **FAIT (`v126`)** |
| 22 | `SeedShop` | Bâtiment Hub | Procedural Studio (`15` blocs) → **Blender PBR `1` draw call (`122330088444795`)** | ✅ **FAIT (`v128`)** |
| 23 | `StealArena` | Bâtiment Hub | Procedural Studio (`28` blocs) → **Blender PBR `1` draw call (`75715535933227`)** | ✅ **FAIT (`v130`)** |
| 24 | `HubLeaderboard` | Décor Hub | Procedural Studio (`6` blocs) → **Blender PBR + `SurfaceGui` `+Z` (`118844779123086`)** | ✅ **FAIT (`v131`)** |
| 25 | `WeedZone` | Décor Hub | Procedural Studio (`8` blocs) → **Blender PBR pergola Sud + accessoires (`84329874608922`)** | ✅ **FAIT (`v133`)** |
| 26 | `PlotHouse` & `PorchMachine` | Décor Parcelle | Procedural Studio (`29` blocs) → **Blender PBR (`122849467293304` + `139159279289929`)** | ✅ **FAIT (`v135`)** |
| 27 | `PlotFenceAndBushes` | Décor Parcelle | Procedural Studio (`62` blocs) → **Blender `PlotFenceStrip` (`136872843357675`, `2` MeshParts)** | ✅ **FAIT (`v136`)** |
| 28 | `PlotGraveyard` | Décor Parcelle | Procedural Studio (`28` blocs) → **Blender `PlotGraveyard` (`95903258395127`, `1` MeshPart → `64` parts/parcelle)** | ✅ **FAIT (`v137`)** |
| 29 | `PropsPack` (Orbes, Projectiles, Capsule Arène) | Objets / Props | Procedural Studio (`1–2` blocs) → **6 Props 3D Blender (`SunOrb`, 4 Projectiles, `StealArenaCapsule`)** | ✅ **FAIT (`v138`)** |
| 30 | `ZombieMutationAccessories` (6 mutations) | Accessoires 3D | Overlays sphères Neon + `Highlight` → **6 Accessoires 3D soudés `WeldConstraint` (`0` spam `Highlight`)** | ✅ **FAIT (`v140`)** |

---

## 📝 Fiches Détaillées (Modèle par Modèle)

### 1. `TournesolSkibidi` (6 organes `PlantParts`) — ✅ TERMINÉ (`v81`)
- **Asset ID Open Cloud :** `103036752391348` (`BG_Rework_01_TournesolSkibidi_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `12 388` tris (2.75× au-dessus du budget mobile `< 4 500` tris de la Bible DA) avec subsurf + décimation destructive sur `Base` et `Head`, faible couverture UV sur `Stem` (`8.8 %`).
  - Chaîne cubaine et médaillon soleil flottant loin devant la tige en vue de profil tout en traversant les pétales inférieurs.
  - Halo doré terne en Studio (bug `EmissiveMaskContent` causé par `emit_strength > 0` dans le bake GLB).
  - Visage en « boîte plate » collée devant le disque de pétales en vue de côté/dessus ; feuilles `Limbs` trop fines.
  - Bug de greffe dans `PlantAssembler.luau` : sur un hybride, `Hat` (lunettes MLG) était poussé `+0.68 st` au-dessus du visage.
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 336` tris** (`Base 880`, `Stem 840`, `Limbs 388`, `Core 544`, `Head 1 120`, `Hat 564`, **`-65 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `Stem` UV `37.8 %`).
  - Chaîne cubaine (10 maillons) & médaillon soleil replaqués proprement sous les pétales ; profil de visage bombé unifié aux 2 couronnes de pétales ; sourire enrichi (dents blanches + langue rose) ; feuilles `Limbs` charnues ; lunettes MLG noir satiné anti-reflet ; halo doré métallique brillant (`0` map Emissive cassée → PBR natif complet en Studio).
- **Rig & Animations :** 6 `Motor6D` (`Root→Base→Stem→Limbs/Core→Head→Hat`) vérifiés `6/6 Active = true` en Playtest (`Idle` `2.45°` live, `Harvest` & `Hit` sans aucune séparation ni déchirure).
- **Code corrigé :**
  - `blender/assets/brainrot_v4/build/bake_export_v4.py` : désactivation de la map `Emission` GLTF cassée dans Roblox Open Cloud + `uv.pack_islands`.
  - `src/shared/PlantAssembler.luau` (`selene` = `0/0`) : préserve `Hat` aligné sur `Head`/`Core` quand `organMap.Hat == organMap.Head/Core` (corrige les lunettes MLG sur tous les hybrides !).
- **Test dans le jeu (`Jardin1212` `v81`) :** ✅ **RÉUSSI** — Planté en live sur `Plot_1` (`minY = 0.997`, `maxY = 5.721`), testé en pur + hybride (`Base=PistoSigma, Limbs=CactusTungTung`), Vague 1 lancée, **`0` erreur console**, budget mobile `< 4 500` tris respecté.
- **Captures Avant / Après :**
  - Avant : [TournesolSkibidi_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_BEFORE_4views.png) • [TournesolSkibidi_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_BEFORE_Studio.jpg)
  - Après : [TournesolSkibidi_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_4views.png) • [TournesolSkibidi_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_Studio_Edit.jpg) • [TournesolSkibidi_AFTER_LiveGame.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_LiveGame.jpg)
- **GIFs créés :**
  - Turntable 360° : [TournesolSkibidi_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_turntable.gif)
  - Animation principale (`Idle` en lumière réelle du jeu) : [TournesolSkibidi_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_idle.gif)
  - Animations secondaires (`Harvest` & `Hit`) : [TournesolSkibidi_anim_harvest.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_harvest.gif) • [TournesolSkibidi_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_hit.gif)

---

### 2. `PistoSigma` (6 organes `PlantParts`) — ✅ TERMINÉ (`v84`)
- **Asset ID Open Cloud :** `92751594869238` (`BG_Rework_02_PistoSigma_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `13 816` tris évalués (`11 248` tris bakés — 2.5× à 3.1× au-dessus du budget mobile `< 4 500` tris) à cause du `subsurf=1` sur `Head` (`5 368` tris) et `Hat` (`1 592` tris), et des sphères oculaires haute densité (`Core 3 748` tris).
  - Bras croisés formant une seule barre horizontale épaisse peu lisible ; cape dorsale de 4 feuilles rigides en ailes d'avion ; visage trop pincé en sablier avec front plat et teinte `Base`/`Stem` trop sombre et boueuse en lumière Roblox ; bout de sneakers tout rose au lieu de l'empeigne cyan + lacets roses de la Bible DA (`v2_01_brainrot_max_overdrive.jpg`).
  - Bug de greffe hybride détecté en test Studio (`Base=TournesolSkibidi` + `Stem=PistoSigma`) : un vide vertical de `0.6 st` apparaissait entre une rosette basse et un torse à jambes hautes.
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 268` tris** (`Base 1 048`, `Stem 360`, `Limbs 488`, `Core 1 476`, `Head 644`, `Hat 252`, **`-69 %` vs évalué**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` map Emissive cassée).
  - Palette vert émeraude-lime unifiée lumineuse en lumière Studio ; vrais bras croisés en X à 2 niveaux distincts + mains sur les biceps ; baskets chunky fidèles `v2_01` (empeigne cyan, midsole blanche épaisse, semelle + col arrière + lacets rose-magenta) ; cape dorsale drapée de 3 feuilles superposées ; pousse supérieure arquée fluide ; tête Mewing GigaChad plus massive et expressive.
- **Rig & Animations :** 6 `Motor6D` vérifiés `6/6 Active = true` en Playtest live (`GrowDone = true`, oscillation `Idle` `0.98°`, `Shoot` et `Hit` fluides sans aucune déchirure ni flottement).
- **Code corrigé :**
  - `src/shared/PlantAssembler.luau` (`selene` = `0/0`, synchronisé Studio) : recalage vertical automatique `Base ↔ Stem` sur hybrides lorsque les hauteurs de socle diffèrent (`Base=TournesolSkibidi` + `Stem=PistoSigma` désormais soudés sans espace vide, et lunettes MLG parfaitement alignées).
- **Test dans le jeu (`Jardin1212` `v84`) :** ✅ **RÉUSSI** — Planté en live sur `Plot_1` (`minY = 0.999`, `maxY = 5.402`), Vague 1 lancée avec **tirs réels de pois lumineux** contre 4 zombies (`projSeen = 1`, `zombSeen = 4`), **`0` erreur gameplay console**, budget mobile `< 4 500` tris respecté.
- **Captures Avant / Après :**
  - Avant : [PistoSigma_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_BEFORE_4views.png) • [PistoSigma_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_BEFORE_Studio.jpg)
  - Après : [PistoSigma_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_4views.png) • [PistoSigma_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_Studio_Edit.jpg) • [PistoSigma_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [PistoSigma_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_turntable.gif)
  - Animation principale (`Idle` + tir en combat réel Studio) : [PistoSigma_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_idle.gif)
  - Animations secondaires (`Shoot` & `Hit`) : [PistoSigma_anim_shoot.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_shoot.gif) • [PistoSigma_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_hit.gif)

---

### 3. `NoixGigaChad` (6 organes `PlantParts`) — ✅ TERMINÉ (`v87`)
- **Asset ID Open Cloud :** `74076963590078` (`BG_Rework_03_NoixGigaChad_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `9 920` tris (2.2× budget mobile `< 4 500` tris) dont `Core 3 352` tris (yeux haute densité + 12 cubes dents individuels), `Base 2 416` tris et `Hat 1 584` tris (5 petites perles `14×10`).
  - Couronne royale trop petite et fine aux pointes sombres en lumière Studio ; trous triangulaires aux hanches entre le bassin étroit et les cuisses ; fente visible derrière le cou (trapèze décollé) ; ligne noire dure sous les pectoraux ; dents trop petites et `emit_strength = 0.65` sur les reflets oculaires (bug Emissive Roblox).
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 260` tris** (`Base 1 196`, `Stem 468`, `Limbs 512`, `Core 1 280`, `Head 340`, `Hat 464`, **`-57 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` back-to-back, `0` map Emissive cassée).
  - Couronne royale dorée plus large, épaisse et lumineuse (`#FFD445` + rubis rouge) ; palette noix-caramel doré chaleureuse fidèle à `v2_01_brainrot_max_overdrive.jpg` ; double rangée de dents blanches serrées très lisible ; hanches et cuisses bodybuilder soudées sans trou ; trapèzes collés au dos ; poings massifs stylisés ; baskets blanches chunky avec col arrière bien orienté.
- **Rig & Animations :** 6 `Motor6D` vérifiés `6/6 Active = true` en Playtest live (`GrowDone = true`, `Joint_Limbs 0.81°`, `Joint_Stem 0.26°`, `Joint_Core 0.09°`, clips `Idle`, `Flex` et `Hit` fluides sans séparation).
- **Code corrigé :** Aucune modification nécessaire — 100 % compatible `PlantAssembler` (pur + hybride `Base=PistoSigma` vérifié sans aucun vide), `PlantAnimationController`, `CombatEngine` (`tank_melee`).
- **Test dans le jeu (`Jardin1212` `v87`) :** ✅ **RÉUSSI** — Spawné et animé en live sur `Plot_1` (`minY = 1.000`, `maxY = 5.381`), **`0` erreur gameplay console**, budget mobile `< 4 500` tris respecté.
- **Captures Avant / Après :**
  - Avant : [NoixGigaChad_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_BEFORE_4views.png) • [NoixGigaChad_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_BEFORE_Studio.jpg)
  - Après : [NoixGigaChad_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_4views.png) • [NoixGigaChad_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_Studio_Edit.jpg) • [NoixGigaChad_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [NoixGigaChad_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_turntable.gif)
  - Animation principale (`Idle` + `Flex` en lumière réelle Studio) : [NoixGigaChad_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_idle.gif)
  - Animations secondaires (`Flex` & `Hit`) : [NoixGigaChad_anim_flex.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_flex.gif) • [NoixGigaChad_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_hit.gif)

---

### 4. `CactusTungTung` (6 organes `PlantParts`) — ✅ TERMINÉ (`v90`)
- **Asset ID Open Cloud :** `76746636713567` (`BG_Rework_04_CactusTungTung_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `9 800` tris (2.2× budget mobile `< 4 500` tris) avec `60` segments de révolution sur `Stem`/`Core` (`4 920` tris à eux seuls) et `12` boîtes par pistolet (`Head 1 408` tris).
  - 10 fines rainures donnant un aspect tuyau ondulé au lieu des grosses côtes charnues de `v2_01_brainrot_max_overdrive.jpg` ; batte géante verticale disproportionnée (`5.22 st`) ; Desert-Eagles trop petits et dorure sombre en jeu ; casquette posée haut en « béret » ; `emit_strength = 0.45` sur reflets oculaires (bug Emissive).
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 256` tris** (`Base 432`, `Stem 564`, `Limbs 680`, `Core 1 340`, `Head 792`, `Hat 448`, **`-57 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` map Emissive cassée, UV `54.8 %`).
  - Passage à 8 grosses côtes saguaro charnues + touffes d'épines low-poly nettes ; doubles Desert-Eagle **+18 % plus massifs** en or lumineux `#FFD03B` fermement empoignés par les bras ; batte en chêne proportionnée en diagonale (`4.62 st`) ; casquette 6 panneaux noire bien emboîtée + visière rouge courbée et patch affleurant.
- **Rig & Animations :** 6 `Motor6D` vérifiés `6/6 Active = true` + sockets `Muzzle_L`/`Muzzle_R` présents en Playtest live (`Joint_Core 1.48°`, `Joint_Stem 1.23°`, `Joint_Limbs 0.72°`, clips `Idle`, `ShootL`, `ShootR` et `Hit` propres sans séparation).
- **Code corrigé :** Aucune modification nécessaire — 100 % compatible `PlantAssembler` (pur + hybride `Forteresse Épines` `Base=NoixGigaChad` vérifié sans aucun vide), `PlantAnimationController`, `CombatEngine` (`burst_dual`).
- **Test dans le jeu (`Jardin1212` `v90`) :** ✅ **RÉUSSI** — Spawné et animé en live sur `Plot_1` (`minY = 1.000`, `maxY = 5.620`), **`0` erreur gameplay console**, budget mobile `< 4 500` tris respecté.
- **Captures Avant / Après :**
  - Avant : [CactusTungTung_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_BEFORE_4views.png) • [CactusTungTung_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_BEFORE_Studio.jpg)
  - Après : [CactusTungTung_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_4views.png) • [CactusTungTung_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_Studio_Edit.jpg) • [CactusTungTung_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [CactusTungTung_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_turntable.gif)
  - Animation principale (`Idle` + `ShootL`/`ShootR` en lumière réelle Studio) : [CactusTungTung_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_idle.gif)
  - Animations secondaires (`ShootL`, `ShootR` & `Hit`) : [CactusTungTung_anim_shootl.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_shootl.gif) • [CactusTungTung_anim_shootr.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_shootr.gif) • [CactusTungTung_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_hit.gif)

---

### 5. `ChampiAcide` (6 organes `PlantParts`) — ✅ TERMINÉ (`v92`)
- **Asset ID Open Cloud :** `70472646517045` (`BG_Rework_05_ChampiAcide_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `10 468` tris (2.3× budget mobile `< 4 500` tris) avec `126` paires back-to-back, 10 pustules haute densité (`Hat 2 088` tris), 16 lamelles fines séparées (`Head 1 664` tris) et `4` matériaux émissifs (`emit_strength` `0.36–1.15`) cassant `EmissiveMaskContent` sur Roblox Open Cloud.
  - Grand vide disgracieux entre le chapeau flottant et le front cylindrique ; canons d'épaule décollés du cou ; torse trop cylindrique et raide ; col arrière de baskets inversé.
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 504` tris** (`Base 776`, `Stem 664`, `Limbs 668`, `Core 1 064`, `Head 592`, `Hat 740`, **`-57 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` map Emissive cassée, UV `45.8 %`).
  - Chapeau géant ultraviolet abaissé (`-26 mm`) encadrant férocement les sourcils ; collerette bioluminescente unifiée à 8 lobes + doubles canons d'épaule solidement fixés par des bras charbon ; torse galbé en V + bi-réservoirs dorsaux néon-lime `#BEFF32` lumineux sans émissif cassé ; pulvérisateur bio-acide & fiole toxique allégés ; baskets dark-violet/néon-lime propres.
- **Rig & Animations :** 6 `Motor6D` vérifiés `6/6 Active = true` + sockets `Muzzle_L`/`Muzzle_R` présents en Playtest live (`Joint_Hat 1.67°` écrasement du chapeau, `Joint_Stem 1.20°`, `Joint_Core 0.43°`, clips `Idle`, `Shoot` et `Hit` propres sans séparation).
- **Code corrigé :** Aucune modification nécessaire — 100 % compatible `PlantAssembler` (pur + hybride `Base=TournesolSkibidi` vérifié soudé sans vide), `PlantAnimationController`, `CombatEngine` (`acid_dual_arc`).
- **Test dans le jeu (`Jardin1212` `v92`) :** ✅ **RÉUSSI** — Spawné et animé en live sur `Plot_1` (`minY = 1.000`, `maxY = 5.616`), **`0` erreur gameplay console**, budget mobile respecté.
- **Captures Avant / Après :**
  - Avant : [ChampiAcide_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_BEFORE_4views.png) • [ChampiAcide_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_BEFORE_Studio.jpg)
  - Après : [ChampiAcide_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_4views.png) • [ChampiAcide_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_Studio_Edit.jpg) • [ChampiAcide_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ChampiAcide_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_turntable.gif)
  - Animation principale (`Idle` + `Shoot`/`Hit` en lumière réelle Studio) : [ChampiAcide_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_idle.gif)
  - Animations secondaires (`Shoot` & `Hit`) : [ChampiAcide_anim_shoot.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_shoot.gif) • [ChampiAcide_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_hit.gif)

---

### 6. `BombaBrainrot` (6 organes `PlantParts`) — ✅ TERMINÉ (`v95`)
- **Asset ID Open Cloud :** `107858797033774` (`BG_Rework_06_BombaBrainrot_v45`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `10 284` tris (2.3× budget mobile `< 4 500` tris) avec `Base 2 380` tris, `Limbs 2 608` tris, `Core 1 796` tris et `5` matériaux émissifs cassant `EmissiveMaskContent` dans Roblox Open Cloud.
  - Fagot de TNT géant vertical disproportionné en main gauche ; mini-bombe noire en main droite traversant le mortier d'épaule droit ; étincelles peu lisibles ; col arrière des baskets inversé.
- **Ce qui a été amélioré :**
  - Remodélisation propre sans décimation à **`4 434` tris** (`Base 900`, `Stem 668`, `Limbs 900`, `Core 1 178`, `Head 352`, `Hat 436`, **`-57 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` floating, `0` map Emissive cassée).
  - Fagot TNT compact et légèrement incliné avec doubles mèches convergentes ; mini-bombe noire dégagée devant le mortier d'épaule (`0` clipping) ; étoiles d'étincelles cartoon 6 pointes nettes ; doubles mortiers hexagonaux or-orange bien ancrés ; baskets Flame-Hype propres ; tête-bombe rouge vive et sourire expressif fidèles à la Bible DA.
- **Rig & Animations :** 6 `Motor6D` vérifiés `6/6 Active = true` + socket `Muzzle_Throw` présent en Playtest live (`Joint_Hat 4.25°`, `Joint_Stem 3.58°`, `Joint_Limbs 2.99°`, `Joint_Core 2.75°`, `Joint_Base 2.67°` ; clips `Idle`, `Shoot` et `Hit` fluides sans séparation).
- **Code corrigé :** Aucune modification nécessaire — 100 % compatible `PlantAssembler` (pur + hybride `Base=TournesolSkibidi` vérifié soudé sans vide grâce au correctif `#2`), `PlantAnimationController`, `CombatEngine` (`lob_parabolic`).
- **Test dans le jeu (`Jardin1212` `v95`) :** ✅ **RÉUSSI** — Spawné et animé en live sur `Plot_1` (`minY = 1.000`, `maxY = 5.783`), **`0` erreur gameplay console**, budget mobile `< 4 500` tris respecté.
- **Captures Avant / Après :**
  - Avant : [BombaBrainrot_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_BEFORE_4views.png) • [BombaBrainrot_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_BEFORE_Studio.jpg)
  - Après : [BombaBrainrot_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_4views.png) • [BombaBrainrot_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_Studio_Edit.jpg) • [BombaBrainrot_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [BombaBrainrot_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_turntable.gif)
  - Animation principale (`Idle` + `Shoot`/`Hit` en lumière réelle Studio) : [BombaBrainrot_anim_idle.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_idle.gif)
  - Animations secondaires (`Shoot` & `Hit`) : [BombaBrainrot_anim_shoot.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_shoot.gif) • [BombaBrainrot_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_hit.gif)

---

### 7. `ZombieBasique` (Armature 17 os + 5 sous-meshes) — ✅ TERMINÉ (`v97`)
- **Asset ID Open Cloud :** `96989046807990` (`BG_Rework_07_ZombieBasique_v2`, Approved)
- **Ce qui n'allait pas (Avant) :**
  - `9 284` tris (presque 2× le budget mobile pour un zombie de masse, dont `Mesh_Head 4 452` tris) et `eye_glint` émissif.
  - Énorme bosse marron « sac à dos » dépassant derrière la veste en vue de profil et de dos ; couture dorsale visible ; épaules pincées ; col arrière de baskets inversé ; genoux déchirés peu lisibles.
  - **Aucune animation live dans Roblox Studio** : les zombies glissaient de manière totalement statique.
- **Ce qui a été amélioré :**
  - Remodélisation propre à **`5 140` tris** (`Mesh_Head 2 068`, `Mesh_Hat 660`, `Mesh_Torso 572`, `Mesh_Arms 760`, `Mesh_Legs 1 080`, **`-45 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive).
  - Suppression complète de la bosse dorsale : dos de blazer ajusté et lisse ; épaules fondues ; teinte blazer marron-chaud plus lisible ; 2 patchs genoux déchirés vert olive fidèles à Fusion A ; nouvelles baskets vinyle cyan/blanches (`add_zombie_sneaker`) avec col arrière correctement orienté (`55°..305°`) et semelles posées à `minY = 0.000`.
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`0` sommet sans poids, `<= 4` influences) + création de la chaîne complète d'animations squelettiques Blender 5.3 → Roblox (`Idle`, `Walk`, `Run`, `Bite`, `Hit`, `Death`, `BossStomp`) pilotant `Bone.Transform` en Slerp 60 FPS (`Q^-1 * R_model * Q`, indépendant du roll d'os).
- **Code corrigé :**
  - Nouveau [ZombieAnimationClips.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/ZombieAnimationClips.luau) (`selene 0/0`, synchronisé Studio).
  - Nouveau [ZombieAnimationController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/ZombieAnimationController.luau) (`Trove`, Distance Culling `> 96 st`, `selene 0/0`, synchronisé Studio).
  - [GardenClient.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/GardenClient.luau), [PlantAnimationController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/PlantAnimationController.luau) & [CombatEngine.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatEngine.luau) (`selene 0/0`, synchronisés Studio) : câblage `ZBite`/`ZHit`/`ZDeath` sur l'`UnreliableRemoteEvent` existant (`<= 95 st`, micro-batch `0.06 s`) + chute de mort `0.85 s` `Debris`.
- **Test dans le jeu (`Jardin1212` `v97`) :** ✅ **RÉUSSI** — Vague 1 lancée en live sur `Plot_1` avec 4 `ZombieBasique` marchant bras tendus (`Thigh 28.8°`, `Shin 23.2°`, `UpperArm 13.0°`, `Head 7.9°`, `legsMinY = 1.000`), **`0` erreur gameplay console**, aucune déchirure de jointure.
- **Captures Avant / Après :**
  - Avant : [ZombieBasique_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_BEFORE_4views.png) • [ZombieBasique_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_BEFORE_Studio.jpg)
  - Après : [ZombieBasique_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_4views.png) • [ZombieBasique_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_Studio_Edit.jpg) • [ZombieBasique_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieBasique_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_turntable.gif)
  - Animation principale (`Walk` en lumière réelle Vague 1 Studio + Blender) : [ZombieBasique_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_live_walk.gif) • [ZombieBasique_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieBasique_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_bite.gif) • [ZombieBasique_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_hit.gif) • [ZombieBasique_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_death.gif)

---

### 8. `ZombieCone` (Zombie Cône Biker Fusion A, riggé 17 os) — ✅ TERMINÉ (`v100`)
- **Open Cloud Asset ID :** `126681390574993` (`ZombieCone_Rework_v2`)
- **Ce qui n'allait pas (Avant) :**
  - `9 564` tris (presque 2× le budget mobile pour un zombie de vague fréquent, dont `Mesh_Head 4 452` tris) et `emit_strength` sur le cône/reflets oculaires.
  - Énorme bosse dorsale carrée dépassant derrière le blouson biker ; col de bottes inversé ; chevauchement coplanaire dans `Mesh_Arms` (sphère d'épaule tangente à la manche + doigts coplanaires).
  - **Aucune animation live dans Roblox Studio** : le zombie glissait de façon figée.
- **Ce qui a été amélioré :**
  - Remodélisation propre à **`4 956` tris** (`Mesh_Head 2 076`, `Mesh_Hat 512`, `Mesh_Torso 512`, `Mesh_Arms 800`, `Mesh_Legs 1 056`, **`-48 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive).
  - Suppression complète de la bosse dorsale : blouson cuir biker ajusté avec revers cloutés chrome, fermeture éclair asymétrique et tee-shirt intérieur gris-ardoise ; manchettes chrome propres ; doigts étagés naturellement (`zombie_kit.py`) ; bottes biker massives `add_zombie_sneaker` (`minY = 0.000`) ; cône orange vif à bandes diagonales cyan/magenta sans émissif cassé.
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 664` sommets, `0` sans poids, `<= 4` influences) + `Walk`, `Bite`, `Hit`, `Death` vérifiées sans déchirure en Blender et en live Slerp 60 FPS dans Studio.
- **Code corrigé :** Aucun changement Luau supplémentaire requis (`ZombieAnimationController.luau`, `CombatEngine.luau` et `AssetRegistry.luau` prennent automatiquement en charge `ZombieCone` via `IsArmatureRigged = true`).
- **Test dans le jeu (`Jardin1212` `v100`) :** ✅ **RÉUSSI** — 2 `ZombieCone` en marche + `ZBite`/`ZHit` sur `Plot_1` aux côtés de la Vague 1 (`legsMinY = 1.000`, `UpperArm.L 34.5°`, `UpperArm.R 25.3°`, `Shin.L 10.0°`, `Head 7.9°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieCone_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_BEFORE_4views.png) • [ZombieCone_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_BEFORE_Studio.jpg)
  - Après : [ZombieCone_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_4views.png) • [ZombieCone_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_Studio_Edit.jpg) • [ZombieCone_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieCone_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_turntable.gif)
  - Animation principale (`Walk` en lumière réelle Studio + Blender) : [ZombieCone_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_live_walk.gif) • [ZombieCone_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieCone_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_bite.gif) • [ZombieCone_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_hit.gif) • [ZombieCone_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_death.gif)

---

### 9. `ZombieSprinter` (Zombie Sprinter Ressorts Fusion A, riggé 17 os) — ✅ TERMINÉ (`v102`)
- **Open Cloud Asset ID :** `92295981937497` (`ZombieSprinter_Rework_v2`)
- **Ce qui n'allait pas (Avant) :**
  - `10 036` tris (~2× le budget mobile pour un ennemi rapide de vague), ressorts chrome sur-subdivisés, `emit_strength` sur semelles néon cyan et reflets oculaires.
  - Bandes blanches latérales des cuisses **flottant dans le vide** à côté du pantalon en vues face et dos ; ceinture blanche rigide dépassant des hanches ; anciennes baskets `add_faceted_sneaker` au col inversé.
  - **Aucune animation live `Run` dans Roblox Studio.**
- **Ce qui a été amélioré :**
  - Remodélisation propre à **`5 280` tris** (`Mesh_Head 2 068`, `Mesh_Hat 492`, `Mesh_Torso 344`, `Mesh_Arms 808`, `Mesh_Legs 1 568`, **`-47.4 %` tris**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive).
  - Bandes blanches de course désormais **encastrées le long des cuisses et manches** (`0` flottement) ; ceinture blanche ajustée au bassin ; col sport rouge à bordure blanche ; ressorts chrome 3 tours optimisés (`⅓` des tris, silhouette plus nette) ; nouvelles baskets `add_zombie_sneaker` noires/blanches à semelle cyan vif posées à `minY = 0.000`.
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 812` sommets, `0` sans poids, `<= 4` influences) + détection automatique **`RUNNER_TYPES["ZombieSprinter"]`** jouant le clip nerveux **`Run`** en live Slerp 60 FPS (+ `Bite`, `Hit`, `Death`).
- **Code corrigé :** Aucun changement Luau supplémentaire requis (`ZombieAnimationController.luau` déclenche déjà `Run` automatiquement pour `ZombieSprinter`).
- **Test dans le jeu (`Jardin1212` `v102`) :** ✅ **RÉUSSI** — 2 `ZombieSprinter` en sprint `-6.8 st/s` + `ZBite`/`ZHit` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.L 28.7°`, `LowerArm.R 23.2°`, `Shin.R 7.3°`, `Neck 5.3°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieSprinter_BEFORE_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_BEFORE_4views.png) • [ZombieSprinter_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_BEFORE_Studio.jpg)
  - Après : [ZombieSprinter_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_4views.png) • [ZombieSprinter_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_Studio_Edit.jpg) • [ZombieSprinter_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieSprinter_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_turntable.gif)
  - Animation principale (`Run` en lumière réelle Studio + Blender) : [ZombieSprinter_anim_live_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_live_run.gif) • [ZombieSprinter_anim_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_run.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieSprinter_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_bite.gif) • [ZombieSprinter_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_hit.gif) • [ZombieSprinter_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_death.gif)

---

### 10. `ZombieBoss` (Méga-Zombie Boss Roi Couronné Fusion A — Étape 36, riggé 17 os) — ✅ TERMINÉ (`v104`)
- **Open Cloud Asset ID :** `80725282962386` (`ZombieBoss_FusionA_King_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Simple empilement procédural de **11 blocs violets/roses** (`WorldBuilder.luau`), aucune géométrie sculptée, aucun rig ni animation d'onde de choc.
- **Ce qui a été amélioré :**
  - Création intégrale dans Blender 5.3 fidèle au personnage de droite de `fusion_A_vinyl_chaos_pop.png` (**`6 224` tris** — sous le budget Boss `7 500`, **`7.51` studs de haut**, **`4.29` studs de large**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) :
    - `Mesh_Head` (`2 032` tris) : mâchoire carrée massive peau vinyle olive, arcade sourcilière froncée, yeux néon magenta lumineux (`0` Emissive cassé), cavités nasales sombres, large rictus 12 dents ivoire.
    - `Mesh_Hat` (`936` tris) : couronne royale dorée métallique inclinée à 6 pointes boules et gemmes magenta/rubis.
    - `Mesh_Torso` (`952` tris) : pectoraux carrés et abdos sculptés sous un gilet royal violet bordé d'or, 2 boutons dorés, revers en V et déchirure latérale.
    - `Mesh_Arms` (`1 160` tris) : énormes épaulières blindées acier gunmetal à 4 pointes + gemme magenta, bras colossaux fluides se terminant par de gros poings fermés (`0` espace poignet).
    - `Mesh_Legs` (`1 144` tris) : pantalon tactique sombre à genouillères gunmetal + baskets hautes blanches & or (`add_zombie_sneaker`, `minY = 0.000`).
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** mise à l'échelle Boss (`3 352` sommets, `0` sans poids, `<= 4` influences, `PASS`) + `Walk`, **`BossStomp`** (onde de choc Boss!), `Bite`, `Hit`, `Death`.
- **Code corrigé :**
  - [BossService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/BossService.luau) (`selene 0/0`, synchronisé Studio) : `TickBossShockwave` renvoie désormais `boolean` (`true` quand une onde de choc part).
  - [CombatEngine.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatEngine.luau) (`selene 0/0`, synchronisé Studio) : déclenche `queueZombieAnimAction(state, zombie.model, "ZBossStomp")` en synchronisation avec l'onde de choc du Boss.
- **Test dans le jeu (`Jardin1212` `v104`) :** ✅ **RÉUSSI** — `ZombieBoss` en marche + `ZBossStomp` + VFX `BossShockwave` + barre de PV `BossBarUpdate` sur `Plot_1` (`legsMinY = 1.000`, `visibleH = 7.51 st`, `UpperArm.R 25.3°`, `LowerArm.L 22.8°`, `Shin.L 8.3°`, `Spine 7.0°`, `Head 6.2°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieBoss_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_BEFORE_Studio.jpg)
  - Après : [ZombieBoss_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_4views.png) • [ZombieBoss_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_Studio_Edit.jpg) • [ZombieBoss_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieBoss_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_turntable.gif)
  - Animation principale (`BossStomp` en jeu réel Studio + Blender) : [ZombieBoss_anim_live_stomp.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_live_stomp.gif) • [ZombieBoss_anim_bossstomp.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_bossstomp.gif)
  - Animations secondaires (`Walk`, `Bite`, `Hit`, `Death`) : [ZombieBoss_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_walk.gif) • [ZombieBoss_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_bite.gif) • [ZombieBoss_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_hit.gif) • [ZombieBoss_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_death.gif)

---

### 11. `ZombieConeTriple` (Zombie Triple-Cône Blindé Fusion A, riggé 17 os) — ✅ TERMINÉ (`v106`)
- **Open Cloud Asset ID :** `139232262042565` (`ZombieConeTriple_FusionA_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **6 blocs rectangulaires empilés** (orange/vert), aucun modèle dans `Assets.Zombies`, aucune animation.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 fidèle au style Fusion A (**`4 800` tris**, **`6.65` studs**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : 3 cônes empilés inclinés (orange/cyan, rouge/or, sommet or VIP), visage vinyle vert goguenard, plastron blindé gunmetal à bandes chantier orange/or, épaulettes métal, genouillères et bottes lourdes (`minY = 0.000`).
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 570` sommets, `0` sans poids) + `Walk`, `Bite`, `Hit`, `Death` animées à 60 FPS en live.
- **Code corrigé :** Aucun changement Luau requis (`AssetRegistry.CloneZombie` + `WorldBuilder.buildAssets()` chargent et préservent automatiquement `Assets.Zombies.ZombieConeTriple` via `IsCustomBlenderAsset = true`).
- **Test dans le jeu (`Jardin1212` `v106`) :** ✅ **RÉUSSI** — 2 `ZombieConeTriple` en marche + `ZBite`/`ZHit` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.L 29.9°`, `LowerArm.L 24.8°`, `Shin.L 9.1°`, `Head 7.3°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieConeTriple_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_BEFORE_Studio.jpg)
  - Après : [ZombieConeTriple_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_4views.png) • [ZombieConeTriple_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_Studio_Edit.jpg) • [ZombieConeTriple_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieConeTriple_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_turntable.gif)
  - Animation principale (`Walk` en jeu réel Studio + Blender) : [ZombieConeTriple_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_live_walk.gif) • [ZombieConeTriple_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieConeTriple_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_bite.gif) • [ZombieConeTriple_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_hit.gif) • [ZombieConeTriple_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_death.gif)

---

### 12. `ZombieBouclier` (Zombie Anti-Émeute SWAT Fusion A + `FrontShield` 3D destructible, riggé 17 os) — ✅ TERMINÉ (`v108`)
- **Open Cloud Asset ID :** `86169949860177` (`ZombieBouclier_FusionA_v2`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **4 blocs bleus/cyan**, aucune géométrie sculptée ni rig.
  - Premier jet Blender corrigé après inspection 4 vues : le bouclier flottait de 12 cm devant les mains → bras avancés + barre de prise arrière en U reliée aux deux mains (`0` flottement).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 SWAT Fusion A (**`5 212` tris**, **`6` sous-meshes** incluant le 6e mesh **`FrontShield`** `440` tris, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : casque SWAT gunmetal à visière cyan, plastron balistique gunmetal/charcoal, protège-tibias, bottes lourdes (`minY = 0.000`) et grand bouclier énergétique cyan à cadre acier & emblème chrome tenu directement en main.
- **Rig & Animations :** Armature **`17` os (`Root` `0` poids + `16` deform bones)** (`2 784` sommets, `PASS`), `FrontShield` pondéré `100 %` sur `Chest` et renommé en enfant direct `FrontShield` sous le `Model` pour une destruction propre par `CombatEngine.luau:1763` (`hitZombie.model:FindFirstChild("FrontShield"):Destroy()`).
- **Code corrigé :** Aucun changement Luau requis (contrat `FrontShield` respecté à l'identique).
- **Test dans le jeu (`Jardin1212` `v108`) :** ✅ **RÉUSSI** — 2 `ZombieBouclier` en marche sur `Plot_1`, destruction live de `FrontShield` sur le #1 (`FrontShieldDestroyed = true`) tandis que le zombie continue de marcher et d'animer ses 16 os sans rupture (`UpperArm.L 22.5°`, `LowerArm.R 23.9°`, `Shin.R 7.5°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieBouclier_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_BEFORE_Studio.jpg)
  - Après : [ZombieBouclier_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_4views.png) • [ZombieBouclier_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_Studio_Edit.jpg) • [ZombieBouclier_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieBouclier_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_turntable.gif)
  - Animation principale (`Walk` + destruction `FrontShield` en jeu réel Studio + Blender) : [ZombieBouclier_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_live_walk.gif) • [ZombieBouclier_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieBouclier_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_bite.gif) • [ZombieBouclier_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_hit.gif) • [ZombieBouclier_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_death.gif)

---

### 13. `ZombieVRGlitch` (Zombie Cyber-VR Glitch Fusion A, riggé 17 os) — ✅ TERMINÉ (`v110`)
- **Open Cloud Asset ID :** `77134619120684` (`ZombieVRGlitch_FusionA_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **6 blocs violets/cyan** (dont 2 petits cubes flottant dans le vide), aucune géométrie sculptée ni animation.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Cyber-VR Fusion A (**`4 988` tris**, **`5.02` studs**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : casque VR noir à visière bicolore néon magenta/cyan, écouteurs gamer chrome, 3 voxels glitch solidement fixés sur antennes métalliques (`0` flottement), hoodie streetwear violet à motif glitch & capuche repliée, baskets néon dépareillées magenta/cyan (`minY = 0.000`).
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 666` sommets) + `Walk`, `Bite`, `Hit`, `Death` animées à 60 FPS en live.
- **Code corrigé :** Aucun changement Luau requis.
- **Test dans le jeu (`Jardin1212` `v110`) :** ✅ **RÉUSSI** — 2 `ZombieVRGlitch` en marche + `ZBite`/`ZHit` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.R 25.3°`, `LowerArm.L 22.2°`, `Shin.L 8.1°`, `Head 5.9°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieVRGlitch_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_BEFORE_Studio.jpg)
  - Après : [ZombieVRGlitch_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_4views.png) • [ZombieVRGlitch_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_Studio_Edit.jpg) • [ZombieVRGlitch_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieVRGlitch_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_turntable.gif)
  - Animation principale (`Walk` en jeu réel Studio + Blender) : [ZombieVRGlitch_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_live_walk.gif) • [ZombieVRGlitch_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieVRGlitch_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_bite.gif) • [ZombieVRGlitch_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_hit.gif) • [ZombieVRGlitch_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_death.gif)

---

### 14. `ZombieInvoqueur` (Zombie Mage Invoqueur Fusion A, riggé 17 os) — ✅ TERMINÉ (`v112`)
- **Open Cloud Asset ID :** `128213910484407` (`ZombieInvoqueur_FusionA_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **5 blocs violets/roses**, aucune silhouette de mage ni animation.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Mage Nécromancien Fusion A (**`4 648` tris**, **`5.45` studs**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : chapeau de sorcier pointu violet bordé d'or surmonté d'un orbe d'invocation magenta ceinturé d'or (`0` flottement), yeux magenta mystiques, tunique violette à étole dorée & médaillon runique, sceptre doré à orbe magenta tenu en main droite et bottes violettes & or (`minY = 0.000`).
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 474` sommets) + `Walk`, `Bite`, `Hit`, `Death` animées à 60 FPS en live.
- **Code corrigé :** Aucun changement Luau requis.
- **Test dans le jeu (`Jardin1212` `v112`) :** ✅ **RÉUSSI** — 2 `ZombieInvoqueur` en marche + `ZBite`/`ZHit` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.R 24.9°`, `LowerArm.L 24.1°`, `Shin.L 8.8°`, `Head 6.8°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieInvoqueur_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_BEFORE_Studio.jpg)
  - Après : [ZombieInvoqueur_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_4views.png) • [ZombieInvoqueur_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_Studio_Edit.jpg) • [ZombieInvoqueur_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieInvoqueur_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_turntable.gif)
  - Animation principale (`Walk` en jeu réel Studio + Blender) : [ZombieInvoqueur_anim_live_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_live_walk.gif) • [ZombieInvoqueur_anim_walk.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_walk.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieInvoqueur_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_bite.gif) • [ZombieInvoqueur_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_hit.gif) • [ZombieInvoqueur_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_death.gif)

---

### 15. `ZombieTresor` (Zombie Coureur au Trésor Fusion A, riggé 17 os) — ✅ TERMINÉ (`v114`)
- **Open Cloud Asset ID :** `110155757364164` (`ZombieTresor_FusionA_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **5 blocs jaunes/verts**, aucune silhouette de porteur de trésor ni animation.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Coureur au Trésor Fusion A (**`5 016` tris**, **`4.96` studs**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : couronne royale dorée penchée sertie de rubis & gemmes cyan, yeux fous & langue rose tirée, gilet bandit cramoisi/or à sangles cuir portant un **coffre au trésor entrouvert débordant d'or, rubis et cristal cyan**, et baskets dorées & blanches (`minY = 0.000`).
- **Rig & Animations :** Armature canonique **`17` os (`Root` `0` poids + `16` deform bones)** vérifiée `PASS` (`2 692` sommets) + animation **`Run`** automatique (`RUNNER_TYPES["ZombieTresor"]`) + `Bite`, `Hit`, `Death` à 60 FPS en live.
- **Code corrigé :** Aucun changement Luau requis.
- **Test dans le jeu (`Jardin1212` `v114`) :** ✅ **RÉUSSI** — 2 `ZombieTresor` en sprint `-6.2 st/s` + `ZHit`/`ZBite` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.L 26.6°`, `LowerArm.L 26.2°`, `Shin.L 9.7°`, `Head 7.9°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieTresor_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_BEFORE_Studio.jpg)
  - Après : [ZombieTresor_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_4views.png) • [ZombieTresor_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_Studio_Edit.jpg) • [ZombieTresor_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieTresor_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_turntable.gif)
  - Animation principale (`Run` en jeu réel Studio + Blender) : [ZombieTresor_anim_live_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_live_run.gif) • [ZombieTresor_anim_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_run.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieTresor_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_bite.gif) • [ZombieTresor_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_hit.gif) • [ZombieTresor_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_death.gif)

---

### 16. `ZombieMini` (Zombie Diablotin Chibi Invoqué Fusion A, riggé 17 os) — ✅ TERMINÉ (`v116`)
- **Open Cloud Asset ID :** `74016613606407` (`ZombieMini_FusionA_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Fallback procédural `AssetRegistry` de **3 petits blocs verts**, aucune silhouette chibi ni animation.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Diablotin Chibi Fusion A (**`4 232` tris** — ultra-léger pour essaims invoqués, **`3.30` studs**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive) : grosse tête chibi expressive à langue rose tirée, bonnet skater rayé noir/magenta à pompon cyan, mini-hoodie streetwear sombre à bande cyan/magenta et grosses baskets skater surdimensionnées (`minY = 0.000`).
- **Rig & Animations :** Armature **`17` os (`Root` `0` poids + `16` deform bones)** adaptée à la taille chibi (`2 252` sommets, `PASS`) + animation **`Run`** automatique (`RUNNER_TYPES["ZombieMini"]`) + `Bite`, `Hit`, `Death` à 60 FPS en live.
- **Code corrigé :** Aucun changement Luau requis.
- **Test dans le jeu (`Jardin1212` `v116`) :** ✅ **RÉUSSI** — essaim de 3 `ZombieMini` en sprint `-6.5 st/s` + `ZBite`/`ZHit` sur `Plot_1` (`legsMinY = 1.000`, `UpperArm.L 30.6°`, `LowerArm.L 21.0°`, `Shin.L 7.6°`, `Head 5.3°`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [ZombieMini_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_BEFORE_Studio.jpg)
  - Après : [ZombieMini_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_4views.png) • [ZombieMini_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_Studio_Edit.jpg) • [ZombieMini_AFTER_LiveGame.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_LiveGame.png)
- **GIFs créés :**
  - Turntable 360° : [ZombieMini_turntable.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_turntable.gif)
  - Animation principale (`Run` en jeu réel Studio + Blender) : [ZombieMini_anim_live_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_live_run.gif) • [ZombieMini_anim_run.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_run.gif)
  - Animations secondaires (`Bite`, `Hit`, `Death`) : [ZombieMini_anim_bite.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_bite.gif) • [ZombieMini_anim_hit.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_hit.gif) • [ZombieMini_anim_death.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_death.gif)


---

### 17. `HerbeHurlante` (Mauvaise Herbe Hurlante — Style Vinyl Chaos Pop, `1` draw call) — ✅ TERMINÉ (`v119`)
- **Open Cloud Asset ID :** `119543689906014` (`BG_HerbeHurlante_v2`)
- **Ce qui n'allait pas (Avant) :**
  - Placeholder procédural de **7 blocs bruts** (cube vert, 4 lamelles plates, sphère néon rose) sans visage ni racines.
  - Bug serveur `WeedFarmService.luau` : `WEED_Y_OFFSET = 1` sur `WeedFloor` (`Size.Y = 1, Y = 0.5`) faisait flotter toutes les herbes **`+0.5 stud` au-dessus du sol**.
  - Premier jet Blender corrigé après inspection des rendus : bouche enfoncée dans le bulbe, plateau plat en haut et budget `2 804` tris → bouche avancée dans un creux facial sculpté, profil goutte fuselé, feuilles largement déployées, bourgeon tulipe relevé et optimisé à **`2 134` tris**.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 *Mix Anguleux / Lisse* Vinyl Chaos Pop (**`2 134` tris**, **`1` seul `MeshPart` = `1` draw call mobile**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : bulbe mandragore vert émeraude côtelé posé sur un tertre à 5 racines noueuses, grands yeux paniqués asymétriques, sourcils inquiets en `^ ^`, bouche géante hurlante en O avec 2 petites dents et langue rose, couronne de 5 feuilles nervurées et bourgeon tulipe rose vif.
- **Rig & Animation :** Pivot calibré `Root` (`minY = 0.000`) compatible avec `ScaleTo(0.85..1.25)` et l'animation d'arrachage (`PivotTo` secousse + cri audio + popup BrainCash).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildAssets()` préserve désormais automatiquement les assets 3D Blender calibrés dans **tous** les dossiers (`Zombies`, `Weeds`, `Props`, `Structures`, `MutationAccessories`).
  - [WeedFarmService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WeedFarmService.luau) (`selene 0/0`, synchronisé Studio) : `getSpawnCFrame()` aligne exactement les herbes sur `weedFloor.Size.Y * 0.5` (`gap = 0.0000 st` au lieu de `+0.5 st` de flottement).
- **Test dans le jeu (`Jardin1212` `v119`) :** ✅ **RÉUSSI** — 8/16 `HerbeHurlante` spawnées au ras de l'herbe (`gapBefore = 0.0000`, `gapAfter = 0.0000`), arrachage live réussi via `PullWeedPrompt` (`E`, `+8 BrainCash`, cri + secousse + respawn automatique à 16/16), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [HerbeHurlante_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_BEFORE_Studio.jpg)
  - Après : [HerbeHurlante_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_4views.png) • [HerbeHurlante_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_3q.png) • [HerbeHurlante_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [HerbeHurlante_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_turntable_360.gif)
  - Arrachage & vie en jeu réel Studio : [HerbeHurlante_pull_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_pull_live.gif)


---

### 18. `RonceBrainrot` (Mauvaise Herbe Rare — Ronce Violette Épineuse Vinyl Chaos Pop, `1` draw call) — ✅ TERMINÉ (`v121`)
- **Open Cloud Asset ID :** `97539198308311` (`BG_RonceBrainrot_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Placeholder procédural de **7 blocs bruts** (cube néon magenta éblouissant, 4 lamelles violettes qui traversaient les côtés en clipping, sphère néon jaune).
  - Premier jet Blender corrigé après inspection visuelle : un petit écart de `1.5 cm` sous le cristal jaune → ajout d'un calice sombre d'ancrage et descente du cristal (`0` flottement).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 *Mix Anguleux / Lisse* Vinyl Chaos Pop (**`1 686` tris**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : socle de ronces enroulées et 5 lianes épineuses posées au sol, bulbe violet-magenta à arêtes ciselées et 4 épines vert acide latérales, sourcils furieux froncés `\ /`, yeux fous jaune-acide, bouche hurlante à 4 crocs pointus + langue cyan néon, couronne de 5 griffes épineuses enserrant un cristal jaune-or facetté solidement ancré dans son calice.
- **Rig & Animation :** Pivot calibré `Root` (`minY = 0.000`) compatible avec `ScaleTo(0.85..1.25)` et l'animation d'arrachage (`PivotTo` secousse + cri audio + popup BrainCash).
- **Code corrigé :** Aucun changement supplémentaire requis (`WorldBuilder.luau` et `WeedFarmService.luau` déjà corrigés à l'étape #17).
- **Test dans le jeu (`Jardin1212` `v121`) :** ✅ **RÉUSSI** — 5/16 `RonceBrainrot` spawnées au ras du sol (`gapBefore = 0.0000`, `gapAfter = 0.0000`, `PullWeedPrompt` actif, arrachage live + respawn à 16/16), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [RonceBrainrot_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_BEFORE_Studio.jpg)
  - Après : [RonceBrainrot_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_4views.png) • [RonceBrainrot_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_3q.png) • [RonceBrainrot_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_Studio_Edit.jpg) • [RonceBrainrot_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [RonceBrainrot_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_turntable_360.gif)
  - Arrachage & vie en jeu réel Studio : [RonceBrainrot_pull_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_pull_live.gif)


---

### 19. `MandragoreDoree` (Mauvaise Herbe Épique — Mandragore Royale Dorée Vinyl Chaos Pop, `1` draw call) — ✅ TERMINÉ (`v123`)
- **Open Cloud Asset ID :** `128435385306868` (`BG_MandragoreDoree_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Placeholder procédural de **7 blocs bruts** (cube néon jaune ultra-aveuglant, 4 lamelles qui traversaient les côtés en clipping, sphère blanche).
  - Premier jet Blender corrigé après inspection QA & rendus : les feuilles masquaient la base de la couronne et 4 paires coplanaires existaient sur le piédestal → couronne rehaussée au-dessus de la collerette de feuilles décalées de `3 mm`, socle sphérique organique (`0` z-fighting, **`10/10` gates PASS**).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 *Mix Anguleux / Lisse* Vinyl Chaos Pop (**`2 294` tris**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : mandragore dorée satinée à 4 grosses racines dodues posées au sol, 2 petits bras levés en panique `\o/`, grands yeux brillants + joues roses + bouche hurlante en O, collerette de 5 feuilles vert-or nervurées surmontée d'une **couronne royale en or métallique** à 5 pointes, coussin rubis et 5 joyaux rubis/cyan.
- **Rig & Animation :** Pivot calibré `Root` (`minY = 0.000`) compatible avec `ScaleTo(0.85..1.25)` et l'animation d'arrachage (`PivotTo` secousse + cri audio + popup BrainCash).
- **Code corrigé :** Aucun changement supplémentaire requis.
- **Test dans le jeu (`Jardin1212` `v123`) :** ✅ **RÉUSSI** — clone `AssetRegistry.CloneWeed("MandragoreDoree")` calibré sur `WeedFloor` (`gapA = 0.0000`, `size = (2.18, 2.70, 2.46)`), secousse d'arrachage testée en live à la lumière réelle du Hub, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [MandragoreDoree_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_BEFORE_Studio.jpg)
  - Après : [MandragoreDoree_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_4views.png) • [MandragoreDoree_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_3q.png) • [MandragoreDoree_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_Studio_Edit.jpg) • [MandragoreDoree_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [MandragoreDoree_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_turntable_360.gif)
  - Secousse & rendu live Studio : [MandragoreDoree_pull_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_pull_live.gif)


---

### 20. `TruffeSkibidi` (Mauvaise Herbe Légendaire Brainrot — Truffe Cosmique MLG & Couronne Or, `1` draw call) — ✅ TERMINÉ (`v125`)
- **Open Cloud Asset ID :** `90609608474428` (`BG_TruffeSkibidi_v2`)
- **Ce qui n'allait pas (Avant) :**
  - Placeholder procédural de **8 blocs bruts** (cube néon rose ultra-aveuglant, 4 lamelles en clipping, cylindre néon jaune orienté verticalement comme un poteau).
  - Premier jet Blender corrigé après inspection 4 vues : disque cyan trop fin sous le chapeau et légère coupure latérale sur l'anneau d'or → lamelles cyan bombées nichées sous un vrai dôme de champignon épais, pépites d'or remontées sur le haut du dôme, et 2 fermoirs d'or scellant parfaitement l'anneau-couronne (`0` coupure, `0` flottement).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 *Mix Anguleux / Lisse* Vinyl Chaos Pop (**`2 236` tris**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : socle cosmique sombre à 4 pépites-racines d'or, pied de truffe violet chaussé de **lunettes MLG pixelisées Deal-With-It**, sourire gouailleur à **1 dent en or massif**, gros dôme champignon magenta/violet constellé de pépites d'or à lamelles cyan, surmonté d'un **anneau-couronne métallique en or** serti d'une gemme cyan et soutenu par 2 arches solidement ancrées. Halo `PointLight` doré doux (`Brightness = 0.85, Range = 8`) sur `Root` pour repérer la rareté Légendaire sans aucun halo Neon aveuglant.
- **Rig & Animation :** Pivot calibré `Root` (`minY = 0.000`) compatible `ScaleTo(0.85..1.25)` + secousse d'arrachage (`PivotTo`).
- **Code corrigé :** Aucun changement supplémentaire requis.
- **Test dans le jeu (`Jardin1212` `v125`) :** ✅ **RÉUSSI** — **16/16** herbes live dans `WeedZone` sont désormais des modèles Blender calibrés (`gapA = 0.0000`, `size = (2.80, 3.02, 2.80)`), secousse d'arrachage vérifiée en live, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [TruffeSkibidi_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_BEFORE_Studio.jpg)
  - Après : [TruffeSkibidi_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_4views.png) • [TruffeSkibidi_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_3q.png) • [TruffeSkibidi_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_Studio_Edit.jpg) • [TruffeSkibidi_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [TruffeSkibidi_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_turntable_360.gif)
  - Secousse & rendu live Studio : [TruffeSkibidi_pull_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_pull_live.gif)


---

### 21. `GeneticsMachine` (Machine Génétique / Labo ADN du Hub — Style GW2 Moderne 2026 + Hélice ADN 3D rotative) — ✅ TERMINÉ (`v126`)
- **Open Cloud Asset ID :** `85108146897290` (`BG_GeneticsMachine_GW2_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Construction procédurale de **10 blocs bruts + cylindres Neon aveuglants**, un cube bleu semi-transparent disgracieux pour `PromptPart` et les poteaux du panneau `MachineSign` qui traversaient le toit.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 fidèle à la direction artistique **GW2 Moderne 2026** (**`2 344` tris au total**, **`2` MeshParts** : `Mesh_GeneticsLabBody` `1 912` tris + `Mesh_DNAHelix` `432` tris, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : socle acier-menthe brossé (`#A9BDC4`) & ardoise (`#26384B`) avec rampe avant et bandes or, 2 réacteurs bio-mutagènes latéraux (cyan & magenta) à cerclages acier, tuyaux coudés et vannes or, chambre centrale ouverte à 4 arches d'acier encadrant une **double hélice ADN 3D** à barreaux dorés, pupitre opérateur avant incliné (écran radar cyan + gros bouton vert `GREFFER` + bouton or), coupole acier à balise verte & 2 antennes télémétriques. `PromptPart` rendu proprement invisible (`Transparency = 1`, `CanCollide = false`).
- **Rig & Animation :** `Mesh_DNAHelix_Mesh` tagué `"SpinDNA"` (`CollectionService`) et animé en rotation continue `58°/s` à 60 FPS côté client (`VisualFXController.luau`, distance-culled `<= 95` studs, `0` trafic réseau serveur).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildHub()` clone désormais `ReplicatedStorage.Assets.Structures.GeneticsMachine` orienté vers `+Z`, tout en préservant `PromptPart.MachinePrompt` et `MachineSign`.
  - [VisualFXController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VisualFXController.luau) (`selene 0/0`, synchronisé Studio) : boucle `RunService.Heartbeat` locale pour faire tourner les éléments tagués `"SpinDNA"` dans un rayon `<= 95` studs.
- **Test dans le jeu (`Jardin1212` `v126`) :** ✅ **RÉUSSI** — `Hub.GeneticsMachine.BlenderShell` généré automatiquement par `WorldBuilder`, posé à `minY = 0.0000`, `Mesh_DNAHelix_Mesh` en rotation réelle mesurée (`+34.9°` en `0.6 s`), ouverture du labo via `MachinePrompt` (`E`) fonctionnelle, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [GeneticsMachine_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_BEFORE_Studio.jpg)
  - Après : [GeneticsMachine_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_AFTER_4views.png) • [GeneticsMachine_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_AFTER_3q.png) • [GeneticsMachine_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_AFTER_Studio_Edit.jpg) • [GeneticsMachine_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [GeneticsMachine_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_turntable_360.gif)
  - Rotation ADN 3D live + ouverture UI en jeu Studio : [GeneticsMachine_dna_spin_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/21_GeneticsMachine/GeneticsMachine_dna_spin_live.gif)


---

### 22. `SeedShop` (Boutique Brainrot du Hub — Étal de Jardin Stylisé PvZ/GW2, `1` draw call) — ✅ TERMINÉ (`v127`)
- **Open Cloud Asset ID :** `122330088444795` (`BG_SeedShop_PvZ_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Stand procédural de **15 blocs bruts** (mur blanc nu, comptoir marron plat, cube jaune semi-transparent pour `PromptPart`, lamelles rectangulaires plates en guise d'auvent).
  - Premier jet Blender corrigé après QA `qa_check` : 11 paires coplanaires entre bocaux/étagères, poutres arrière et bases de caisses → décalage vertical propre (`>= 2 cm`) et ancrage net dans le plancher (`0` z-fighting, **`10/10` gates PASS**).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Étal de Jardin PvZ/GW2 (**`2 548` tris**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : socle ardoise + terrasse plancher bois avec marche avant, 4 piliers en chêne massif sur socles pierre, mur arrière à colombages garni de 2 étagères et 10 bocaux colorés à bouchon d'or, comptoir mouluré avec pot terre cuite + jeune pousse verte + caisse enregistreuse dorée rétro, 2 caisses débordantes de graines or & vertes, auvent incliné à 6 bandes rouge cramoisi & crème à festons arrondis et 2 lanternes dorées suspendues. `PromptPart` rendu invisible (`Transparency = 1`).
- **Rig & Animation :** Structure statique ancrée (`minY = 0.0000`, `CanCollide = true`).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildHub()` clone désormais `ReplicatedStorage.Assets.Structures.SeedShop` orienté vers `+Z`, tout en préservant `PromptPart.ShopPrompt` et `ShopSign`.
- **Test dans le jeu (`Jardin1212` `v127`) :** ✅ **RÉUSSI** — `Hub.SeedShop.BlenderShell` généré automatiquement (`minY = 0.0000`), interaction `ShopPrompt` (`E`) fonctionnelle, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [SeedShop_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_BEFORE_Studio.jpg)
  - Après : [SeedShop_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_AFTER_4views.png) • [SeedShop_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_AFTER_3q.png) • [SeedShop_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_AFTER_Studio_Edit.jpg) • [SeedShop_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [SeedShop_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_turntable_360.gif)
  - Visite & interaction live Studio : [SeedShop_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/22_SeedShop/SeedShop_live.gif)


---

### 23. `StealArena` (Arène PvP-Lite « Steal a Seed » du Hub — Style Obsidienne, Violet Royal & Or GW2, `1` draw call) — ✅ TERMINÉ (`v129`)
- **Open Cloud Asset ID :** `75715535933227` (`BG_StealArena_GW2_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Dalle carrée grise plate avec 4 poteaux rectangulaires nus, bandes Neon magenta/jaune aveuglantes et un disque jaune plat au centre.
  - Double défaut détecté et corrigé en cours de validation : (1) espacement vertical initial `< 2 cm` causant 10 paires coplanaires sur la grande arène de `10 m` → décalage net `>= 4.5 cm` (`0` z-fighting, **`10/10` gates PASS**) ; (2) `insert_asset` injectait un yaw caméra parasite (`-166.7°`) sur `GeneticsMachine`, `SeedShop` et `StealArena` → normalisation rigoureuse à `rot = (0, 0, 0)` (et flip `+180°` face `+X` pour `GeneticsMachine`/`SeedShop`) garantissant un alignement laser **`0.000°`** sur l'avenue centrale du Hub !
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Arène Royale Obsidienne & Or (**`2 516` tris**, texture PBR **`1024×1024`**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : plateforme `35×35` studs avec anneau de combat octogonal violet royal bordé d'or, 4 tapis d'accès acier/or N/S/E/O, piédestal central à 4 gradins serti de 4 griffes acier et disque cyan, 4 pylônes obélisques d'angle surmontés de cristaux facettés or/magenta et 4 colonnes d'arche à chapiteaux dorés soutenant exactement `StatusBoard` (Sud) et `StealArenaSign` (Nord). Enveloppe décorative `CanCollide = false` + dalle plate invisible & 4 colliders d'angle pour une course PvP 100 % fluide.
- **Rig & Animation :** Structure statique ancrée (`minY = 0.0000`) compatible avec `PedestalAnchor`, `BeaconBeam`, `StatusBoard.StatusLabel` et `StealSeedService`.
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `BuildStealArena()` clone désormais `ReplicatedStorage.Assets.Structures.StealArena`, crée les colliders invisibles propres et aligne `StatusBoard` et `StealArenaSign` (`Y = 8.9`) sur les chapiteaux dorés.
- **Test dans le jeu (`Jardin1212` `v129`) :** ✅ **RÉUSSI** — `Hub.StealArena.BlenderShell` aligné au degré près sur l'avenue (`minY = 0.0000`), sprint joueur fluide à travers l'arche Sud jusqu'au piédestal central (`WALKED_POS = (0.0, 3.4, -57.1)`, `0` blocage convexe), compte à rebours `StatusLabel` actif (`Prochaine Capsule : 02:40`), **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [StealArena_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_BEFORE_Studio.jpg)
  - Après : [StealArena_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_AFTER_4views.png) • [StealArena_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_AFTER_3q.png) • [StealArena_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_AFTER_Studio_Edit.jpg) • [StealArena_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [StealArena_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_turntable_360.gif)
  - Sprint & traversée live en jeu Studio : [StealArena_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/23_StealArena/StealArena_live.gif)


---

### 24. `HubLeaderboard` (Monument Tableau des Records du Hub — Style Billboard GW1/GW2 Bois, Acier Riveté & Trophée Or, `1` draw call) — ✅ TERMINÉ (`v131`)
- **Open Cloud Asset ID :** `118844779123086` (`BG_HubLeaderboard_GW2_v1`)
- **Ce qui n'allait pas (Avant) :**
  - Structure brute de **6 blocs gris sombres**, un cube Neon jaune disgracieux pour `PromptPart`, et un **bug d'orientation `SurfaceGui`** (`Face = Enum.NormalId.Front` pointait vers `-Z` Nord, affichant une face noire vide aux joueurs venant du Spawn & `WeedZone` !).
- **Ce qui a été amélioré :**
  - Création Blender 5.3 Billboard Trophée PvZ GW1/GW2 (**`1 596` tris**, texture PBR **`1024×1024`**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : deux grands piliers ardoise/acier brossé sur socles pierre laissant l'avenue de `16` studs 100 % libre dessous (`passage 5.8 st`), cadre chêne chaud mouluré à 4 coins acier riveté + petites feuilles PvZ vertes aux coins bas, **coupe trophée royale en or massif** à 2 anses au sommet, **2 projecteurs Billboard rétro courbés** inspirés de la référence GW1, et borne trophée bois/or intégrée au pilier droit (`PromptPart` invisible).
- **Rig & Animation :** Structure statique ancrée (`minY = 0.0000`, `CanCollide = false` + 2 colliders piliers invisibles pour traversée libre).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `BuildHubLeaderboard()` clone désormais `ReplicatedStorage.Assets.Structures.HubLeaderboard`, corrige **`gui.Face = Enum.NormalId.Back`** (orienté vers `+Z` Sud face aux joueurs !), centre `BoardPart` dans le cadre (`Y = 10.6, Z = +0.85`) et place `PromptPart` invisible (`LeaderboardPrompt`) sur la borne droite (`X = +9.7`).
- **Test dans le jeu (`Jardin1212` `v131`) :** ✅ **RÉUSSI** — tableau `🏆 CLASSEMENTS BRAINROT GARDEN` (`TOP MEILLEURE VAGUE` & `TOP PLUS RICHE JARDINIER`) parfaitement lisible de face depuis `WeedZone`, passage libre sous l'arche, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [HubLeaderboard_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_BEFORE_Studio.jpg)
  - Après : [HubLeaderboard_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_AFTER_4views.png) • [HubLeaderboard_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_AFTER_3q.png) • [HubLeaderboard_AFTER_Studio_Edit.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_AFTER_Studio_Edit.jpg) • [HubLeaderboard_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [HubLeaderboard_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_turntable_360.gif)
  - Visite & traversée live Studio : [HubLeaderboard_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/24_HubLeaderboard/HubLeaderboard_live.gif)


### 25. `WeedZone` (Bordure Potager Rustique, Arche Pergola Sud & Accessoires Jardin PvZ — `1` draw call) — ✅ TERMINÉ (`v133`)
- **Open Cloud Asset ID :** `84329874608922` (`WeedZone` / `ReplicatedStorage.Assets.Structures.WeedZone`)
- **Ce qui n'allait pas (Avant) :**
  - Simple rectangle fermé de **4 poutres brutes (`BorderLog1..4`)** qui forçaient à sauter par-dessus pour entrer, panneau `WeedZoneSign` planté sur 2 poteaux génériques au milieu du passage Sud, aucun habillage jardinier.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 encadrant exactement `WeedFloor` (`44×36` studs) tout en ouvrant **deux grandes allées de passage libre Nord & Sud** (**`3 202` tris**, texture PBR **`1024×1024`**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates `qa_check(roblox)` PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : bordures chêne/cèdre chaud chanfreinées avec bagues en pierre, **4 piliers d'angle pierre & bois avec lanternes dorées**, **grande arche pergola Sud à chevrons et équerres à 45°** soutenant directement `WeedZoneSign` (`Y = 10.95`), poteaux d'entrée Nord coordonnés, brouette rouge à terreau + pots terre cuite, tonneau à outils + pelle + arrosoir doré et massifs de buissons PvZ ronds aux angles.
  - Correction visuelle effectuée avant upload : inversion d'angle des deux équerres diagonales sous la pergola (`-sy * 0.785`) repérée sur la planche 4 vues v1.
- **Rig & Animation :** Structure statique ancrée (`minY = 0.0000`, `CanCollide = false` pour passage fluide sans blocage convex-hull, `WeedFloor` et `WeedsContainer` 100 % intacts).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildHub()` clone désormais `ReplicatedStorage.Assets.Structures.WeedZone` dans `Hub.WeedZone.BlenderShell` (`-90° Y` face `+Z` Sud), préserve `WeedFloor` & `WeedsContainer`, et fixe `WeedZoneSign` directement sur la pergola (`Y = 10.95, Z = 18.8, postHeight = 0`).
- **Test dans le jeu (`Jardin1212` `v133`) :** ✅ **RÉUSSI** — `hasShell=true`, `16/16` mauvaises herbes Blender custom posées à `maxGap = 0.0000`, traversée fluide sous l'arche Sud face aux 4 autres bâtiments du Hub, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [WeedZone_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_BEFORE_Studio.jpg)
  - Après : [WeedZone_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_AFTER_4views.png) • [WeedZone_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_AFTER_3q.png) • [WeedZone_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_AFTER_Studio.jpg) • [WeedZone_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [WeedZone_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_turntable_360.gif)
  - Visite live Studio : [WeedZone_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/25_WeedZone/WeedZone_live.gif)


### 26. `PlotHouse` & `PorchMachine` (Cottage PvZ Parcelle + Mini-Borne ADN GW2 de Porche) — ✅ TERMINÉ (`v135`)
- **Open Cloud Asset IDs :**
  - `PlotHouse` : `122849467293304` (`BG_PlotHouse_PvZ_v1` / `ReplicatedStorage.Assets.Structures.PlotHouse`)
  - `PorchMachine` : `139159279289929` (`BG_PorchMachine_GW2_v1` / `ReplicatedStorage.Assets.Structures.PorchMachine`)
- **Ce qui n'allait pas (Avant) :**
  - `House` était un bloc rectangulaire blanc plat (**29 parts brutes**) avec deux `WedgePart`s rouges, des fenêtres Neon plates et zéro relief architectural ; `PorchMachine` se résumait à **2 cubes empilés** dont un bloc Neon cyan éblouissant.
- **Ce qui a été amélioré :**
  - **`PlotHouse`** (**`3 520` tris**, PBR **`1024×1024`**, **`1` draw call**, **`10/10` gates QA PASS**, `0` Emissive, `0` z-fighting, `minY = 0.0000`) : vrai cottage PvZ chaleureux à socle pierre biseauté, murs crème à chaînages d'angle en bois, **toit rouge terre cuite à tuiles en relief + pignon lucarne avant**, cheminée en briques + pot terre cuite, porte d'entrée sculptée avec auvent et appliques dorées, **4 fenêtres à volets vert jardin + jardinières fleuries** (rose & or), et bandeau crème libre accueillant `HouseSign` / `HouseSignBack` sans découpe.
  - **`PorchMachine`** (**`1 214` tris**, PBR **`512×512`**, **`1` draw call**, **`10/10` gates QA PASS**, `0` Emissive, `0` z-fighting, `minY = 1.0000` sur `PorchDeck`) : mini-borne ADN GW2 coordonnée avec `GeneticsMachine` du Hub (châssis acier-menthe riveté & ardoise, pupitre incliné avec bouton vert `GREFFER` + molette or, cuve cylindrique cyan entourée d'une double hélice rose & or, twin antennes biotech).
  - Correction visuelle avant upload : inversion d'angle du toit de lucarne v1 (passé d'un `V` à un pignon `^` pointu avec faîtière bois).
- **Rig & Animation :** Structures statiques ancrées (`House` avec `CanCollide = false` + `HouseCollider` propre ; `PorchMachine` avec `Screen` invisible hébergeant `MachinePrompt` intact).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildPlot()` clone `Structures.PlotHouse` et `Structures.PorchMachine` avec secours géométrique, préserve `HouseSign`/`SignLabel`, `HouseSignBack`/`SignLabelBack`, `PorchSpawn` et `PorchMachine.Screen.MachinePrompt`, faisant passer la parcelle de `170` à **`147` parts** dès cette étape.
- **Test dans le jeu (`Jardin1212` `v135`) :** ✅ **RÉUSSI** — `Plot_1` générée avec `houseShell=true`, `porchShell=true`, `prompt=true`, panneau dynamique `🏡 Parcelle #1 — BLACKARKD` parfaitement lisible sur la façade, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [PlotHouse_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_BEFORE_Studio.jpg)
  - Après : [PlotHouse_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_AFTER_4views.png) • [PorchMachine_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PorchMachine_AFTER_4views.png) • [PlotHouse_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_AFTER_Studio.jpg) • [PlotHouse_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntables 360° : [PlotHouse_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_turntable_360.gif) • [PorchMachine_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PorchMachine_turntable_360.gif)
  - Visite live Studio : [PlotHouse_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/26_PlotHouse_PorchMachine/PlotHouse_live.gif)


### 27. `PlotFenceAndBushes` (Kit Modulaire Clôture Piquets PvZ & Haies Fleuries Sculptées — `62` Parts → `2` MeshParts/parcelle) — ✅ TERMINÉ (`v136`)
- **Open Cloud Asset ID :** `136872843357675` (`BG_PlotFenceStrip_PvZ_v1` / `ReplicatedStorage.Assets.Structures.PlotFenceStrip`)
- **Ce qui n'allait pas (Avant) :**
  - **62 parts brutes par parcelle** (`42` lamelles rectangulaires fines + `20` sphères vertes basiques) soit `1 240` parts sur 20 parcelles, rendu répétitif et peu lisible sur mobile.
- **Ce qui a été amélioré :**
  - Kit modulaire unique Blender 5.3 **`PlotFenceStrip`** (**`3 548` tris**, PBR **`1024×1024`**, **`1` seul `MeshPart` cloné en miroir 180° des deux côtés**, **`10/10` gates QA PASS**, `0` z-fighting, `0` Emissive, `minY = 0.0000`) : 7 poteaux chêne/crème sur socles en pierre avec chapeaux diamant, 24 larges piquets pointus PvZ aux hauteurs subtilement variées, 2 traverses bois, et **6 massifs de haies émeraude multi-lobes fleuries** (fleurs rose/or + galets de bordure) côté extérieur.
  - Correction QA effectuée avant upload : séparation de tous les plans Y parallèles de `>= 5 cm` entre poteaux, traverses et piquets (résolvant les `8` paires coplanaires v1 -> **`0` z-fighting**).
- **Rig & Animation :** Kit statique ancré (`CanCollide = false` + 2 fins colliders sautables `FenceCollider_1/2` sur `localZ = ±21.2` pour ne jamais accrocher sur les buissons).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildPlot()` clone `Structures.PlotFenceStrip` sur les deux côtés (`zCenter = ±23.37`, symétrie `180°`), réduisant la parcelle de `147` à **`89` parts** (`-81` parts/parcelle depuis l'état initial !).
- **Test dans le jeu (`Jardin1212` `v136`) :** ✅ **RÉUSSI** — `Plot_1` générée avec `parts=89`, `f1=true`, `f2=true`, alignement parfait sur les 2 bords de la pelouse avec haies orientées vers l'extérieur, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [PlotFence_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_BEFORE_Studio.jpg)
  - Après : [PlotFence_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_AFTER_4views.png) • [PlotFence_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_AFTER_3q.png) • [PlotFence_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_AFTER_Studio.jpg) • [PlotFence_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [PlotFence_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_turntable_360.gif)
  - Visite live Studio : [PlotFence_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/27_PlotFenceAndBushes/PlotFence_live.gif)


### 28. `PlotGraveyard` (Kit Cimetière PvZ Atmosphérique — Arche Fer Forgé, Tombes, Arbres Morts & Cristaux Améthyste — `28` Parts → `1` MeshPart/parcelle) — ✅ TERMINÉ (`v137`)
- **Open Cloud Asset ID :** `95903258395127` (`BG_PlotGraveyard_PvZ_v1` / `ReplicatedStorage.Assets.Structures.PlotGraveyard`)
- **Ce qui n'allait pas (Avant) :**
  - **28 parts brutes par parcelle** : 6 rectangles gris empilés, 2 cylindres marron faisant office d'arbres, **6 blocs Neon rose fluo aveuglants**, et panneau `ZombieZoneSign` caché sur le bord derrière un bloc rose.
- **Ce qui a été amélioré :**
  - Kit complet Blender 5.3 **`PlotGraveyard`** (**`2 936` tris**, PBR **`1024×1024`**, **`1` seul `MeshPart` = `1` draw call**, **`10/10` gates QA PASS**, `0` z-fighting, `0` Emissive, `minY = 1.0000` sur `GraveyardGround`) : **grande arche de cimetière en pierre et fer forgé** à lanternes ambre et **médaillon crâne PvZ aux yeux violets** (ouverture libre de `17.5` studs de large × `10.5` studs de haut pour laisser passer tous les zombies et le Méga-Boss), ailes de grille fer forgé, **6 pierres tombales variées penchées** (arches, croix, stèles avec mousse verte), **2 arbres morts tordus** aux branches organiques, et **3 grappes de cristaux améthyste facettés** (PBR brillant sans Neon aveuglant).
- **Rig & Animation :** Kit statique ancré (`CanCollide = false` sur `BlenderShell` pour traversée 100 % fluide des vagues de zombies).
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildPlot()` clone `Structures.PlotGraveyard` orienté `-X` face à la pelouse et fixe `ZombieZoneSign` directement au centre de l'arche fer forgé (`localX = 39.1, localY = 10.6, postHeight = 0`), abaissant le budget parcelle de **`170` à `64` parts/parcelle (-62.4 %, soit `-2 120` parts économisées sur 20 joueurs !)**.
- **Test dans le jeu (`Jardin1212` `v137`) :** ✅ **RÉUSSI** — Vague 1 lancée en direct : **`5` zombies Fusion A** sortent directement par l'arche sous `🧟 ZONE ZOMBIES`, `parts=64`, `graveShell=true`, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [PlotGraveyard_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_BEFORE_Studio.jpg)
  - Après : [PlotGraveyard_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_AFTER_4views.png) • [PlotGraveyard_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_AFTER_3q.png) • [PlotGraveyard_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_AFTER_Studio.jpg) • [PlotGraveyard_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [PlotGraveyard_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_turntable_360.gif)
  - Vague 1 live Studio (zombies sortant du cimetière) : [PlotGraveyard_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/28_PlotGraveyard/PlotGraveyard_live.gif)


### 29. `PropsPack` (6 Props 3D Gameplay : Médaillon Soleil, 4 Projectiles Signatures & Capsule Prix ADN GW2) — ✅ TERMINÉ (`v138`)
- **Open Cloud Asset IDs (`ReplicatedStorage.Assets.Props.*`) :**
  - `SunOrbTemplate` : `124976896378133` (`BG_SunOrb_PvZ_v1`, `292` tris)
  - `Projectile_Pea` : `117112147448954` (`BG_ProjPea_PvZ_v1`, `250` tris)
  - `Projectile_DeagleBullet` : `72059107049923` (`BG_ProjDeagle_PvZ_v1`, `128` tris)
  - `Projectile_AcidGlob` : `139206035530774` (`BG_ProjAcid_PvZ_v1`, `244` tris)
  - `Projectile_Dynamite` : `72287858056167` (`BG_ProjDynamite_PvZ_v1`, `310` tris)
  - `StealArenaCapsule` : `99848169644276` (`BG_StealCapsule_GW2_v1`, `680` tris)
- **Ce qui n'allait pas (Avant) :**
  - Les orbes de BrainCash, les projectiles et la capsule Steal a Seed étaient de simples **sphères, bâtons et cylindres Neon aveuglants** sans aucune silhouette PvZ ni détail 3D.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 de **6 props low-poly PBR (`512×512`, `128–680` tris chacun, `1` draw call chacun, `10/10` gates QA PASS sur les 6, `0` z-fighting, `0` Emissive)** :
    1. **`SunOrbTemplate`** : médaillon soleil doré à 8 rayons facettés & cœur ambre brillant.
    2. **`Projectile_Pea`** : pois plasma émeraude comète à 3 ailettes vert citron.
    3. **`Projectile_DeagleBullet`** : ogive lourde laiton & cuivre Desert Eagle.
    4. **`Projectile_AcidGlob`** : goutte d'acide pétillante à 4 bulles satellites.
    5. **`Projectile_Dynamite`** : fagot 3 bâtons TNT rouges sanglés de fer + mèche courbée + étoile d'étincelle.
    6. **`StealArenaCapsule`** : capsule prix ADN GW2 or/acier/cristal cyan + billes ADN magenta + anneau orbital doré.
- **Rig & Animation :** `MeshPart`s uniques ultra-légers (`CanCollide = false, CanQuery = false, CanTouch = false`), orientés `+X` en vol (`CFrame.Angles(0, math.pi, 0)` compensant l'axe glTF), rotation en vol conservée pour `Projectile_Dynamite`.
- **Code corrigé :**
  - [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) (`selene 0/0`, synchronisé Studio) : `buildProps()` préserve désormais les 6 props Blender custom sans les écraser.
  - [CombatEngine.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatEngine.luau) (`selene 0/0`, synchronisé Studio) : `spawnCashOrb()` clone `SunOrbTemplate` (`×1.4` pour gros orbes trésor) et `createSignatureProjectilePart()` clone `Projectile_<kind>` avec orientation nez vers `+X`.
  - [StealSeedService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/StealSeedService.luau) (`selene 0/0`, synchronisé Studio) : `spawnWorldCapsuleAt()` et `attachCarrierVisuals()` clonent la nouvelle `StealArenaCapsule` 3D Blender avec secours propre.
- **Test dans le jeu (`Jardin1212` `v138`) :** ✅ **RÉUSSI** — combat live sur `Plot_1` avec `PistoSigma` & `TournesolSkibidi` : `projs=[Projectile_Pea:MeshPart:custom=true]`, `orbs=[BrainCashOrb:MeshPart:custom=true]`, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [PropsPack_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_BEFORE_Studio.jpg)
  - Après : [PropsPack_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_AFTER_4views.png) • [PropsPack_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_AFTER_3q.png) • [PropsPack_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_AFTER_Studio.jpg) • [PropsPack_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [PropsPack_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_turntable_360.gif)
  - Combat live Studio : [PropsPack_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/29_PropsPack/PropsPack_live.gif)


### 30. `ZombieMutationAccessories` (6 Accessoires 3D Attachables de Mutations Adaptatives — Zéro Spam `Highlight` / Sphères Neon) — ✅ TERMINÉ (`v140`)
- **Open Cloud Asset IDs (`ReplicatedStorage.Assets.MutationAccessories.*`) :**
  - `Carapace` : `91802895531609` (`BG_MutAcc_Carapace_v1`, `264` tris)
  - `SurchargeBrainrot` : `119548650625797` (`BG_MutAcc_Surcharge_v1`, `264` tris)
  - `Regenerant` : `72053489195358` (`BG_MutAcc_Regenerant_v1`, `324` tris)
  - `Ignifuge` : `115326178787388` (`BG_MutAcc_Ignifuge_v1`, `252` tris)
  - `Antigivre` : `95353878058974` (`BG_MutAcc_Antigivre_v1`, `440` tris)
  - `Sauteur` : `109703322036461` (`BG_MutAcc_Sauteur_v1`, `308` tris)
- **Ce qui n'allait pas (Avant) :**
  - Chaque zombie muté créait un `Highlight` global (saturant la limite moteur Roblox de **31 `Highlight`s**) + de petites boules Neon flottantes au-dessus de la tête, visuellement cheap et peu lisible dans une horde.
- **Ce qui a été amélioré :**
  - Création Blender 5.3 de **6 accessoires 3D low-poly PBR (`512×512`, `252–440` tris chacun, `1` draw call chacun, `10/10` gates QA PASS sur les 6, `0` z-fighting, `0` Emissive)** couvrant des zones distinctes de la silhouette pour rester lisibles même en double mutation :
    1. **`Carapace`** : carapace dorsale blindée acier/ardoise à 5 pointes dorées.
    2. **`SurchargeBrainrot`** : couronne d'énergie à cornes cristallines magenta & cyan sur la tête.
    3. **`Regenerant`** : pack dorsal de 2 fioles bio-soin émeraude avec croix dorée.
    4. **`Ignifuge`** : twin épaulières pare-flammes obsidienne & pointes de lave orange.
    5. **`Antigivre`** : collier thermique cuivre/ambre à ailettes radiateurs givre-cyan autour du cou.
    6. **`Sauteur`** : twin propulseurs jump-jet chrome/or à buses cyan sur le dos.
  - Correction d'ajustement effectuée avant validation : calcul de la hauteur visible réelle (`computeVisibleZombieHeightAndFoot` excluant le conteneur `RootPart` invisible qui descendait à `-3.57` st) et échelles/offsets sur-mesure par accessoire -> ajustement millimétré sur le dos, les épaules, le cou et la tête des zombies Fusion A, Mini et Boss !
- **Rig & Animation :** Soudés proprement au `RootPart` via `WeldConstraint` (`Massless = true, CanCollide = false, CanQuery = false, CanTouch = false`), suivent fluidement la marche 17 os sans aucune déformation ni gêne physique.
- **Code corrigé :**
  - [AssetRegistry.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AssetRegistry.luau) (`selene 0/0`, synchronisé Studio) : `ApplyZombieMutationVisuals()` attache les accessoires 3D Blender avec mise à l'échelle automatique (`ZombieMini` → `ZombieBoss`), décalage anti-chevauchement si `Carapace` + second pack dorsal, et suppression totale du spam `Highlight` & sphères Neon dès que les accessoires 3D sont présents.
- **Test dans le jeu (`Jardin1212` `v140`) :** ✅ **RÉUSSI** — Audit live complet Vague 1 : **`5` zombies mutés portant `6` accessoires 3D soudés** (dont combo `Carapace + SurchargeBrainrot`), **`hlSpam = 0`**, **`hubShells = 5/5`**, **`customWeeds = 16/16`**, **`plotParts = 64` statiques**, **`0` erreur gameplay console**.
- **Captures Avant / Après :**
  - Avant : [MutationAcc_BEFORE_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_BEFORE_Studio.jpg)
  - Après : [MutationAcc_AFTER_4views.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_AFTER_4views.png) • [MutationAcc_AFTER_3q.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_AFTER_3q.png) • [MutationAcc_AFTER_Studio.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_AFTER_Studio.jpg) • [MutationAcc_AFTER_Studio_Live.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_AFTER_Studio_Live.png)
- **GIFs créés :**
  - Turntable 360° : [MutationAcc_turntable_360.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_turntable_360.gif)
  - Vague mutée live Studio : [MutationAcc_live.gif](file:///c:/Users/steve/Desktop/Roblox/docs/previews/rework_3d/30_ZombieMutationAccessories/MutationAcc_live.gif)

---

## Bilan Final de la Campagne Rework 3D (`30 / 30` — 100 % Terminé — `Jardin1212` `v140`)
- **Modèles retravaillés & validés en jeu :** **30 / 30** (6 plantes modulaires 6 organes, 10 zombies & Boss Fusion A 17 os, 4 mauvaises herbes hurlantes, 5 bâtiments du Hub, 3 kits décor de parcelle, 1 pack de 6 props gameplay, 1 pack de 6 accessoires 3D de mutations = **40+ assets Open Cloud calibrés**).
- **Modèles non terminés :** **0** (`30 / 30` complets).
- **Performances & Mobile :**
  - Parcelles réduites de **`170` → `64` parts statiques/parcelle (-62.4 %, soit `-2 120` parts économisées sur 20 joueurs !)**.
  - Bâtiments Hub, mauvaises herbes, props et accessoires en **`1` draw call** (`0` Emissive, `0` z-fighting, `10/10` gates QA Blender).
  - Élimination complète du spam `Highlight` sur zombies mutés (limite moteur 31 préservée).
- **Sauvegardes préservées :** Toutes les anciennes versions restent intactes dans `ServerStorage._ModelReworkBackups` (Studio) et `blender/assets/_backup_before_rework/` (disque), **aucune publication effectuée**, place sauvegardée en **`version 140`**.
