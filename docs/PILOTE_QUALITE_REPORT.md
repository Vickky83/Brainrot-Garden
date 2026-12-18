# Rapport Pilote Qualité M2 — `DragonfruitOmega`, `ZombieMiroir`, `RougiPousse` & Gate Mobile `800×360`

**Date :** 2026-12-17  
**Place :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`, base `v206` non publiée)  
**Workflow 3D :** 100 % exécuté en direct dans l'application GUI **Blender 5.3** via `Blender_Official` MCP (`execute_blender_code`, `qa_check(profile="roblox")`, `verify_glb_budget.py --profile quality_pass`).  
**Règle de sécurité :** aucune suppression/écrasement de `archive/v206_baseline/`, `blender/assets/brainrot_v3_sculpt_backup/`, `blender/assets/_backup_before_rework/` ni `ServerStorage._ModelReworkBackups` (`9` sauvegardes intactes) ; aucune publication ni altération de l'équilibrage gameplay.

---

## 1. Synthèse Chiffrée Avant / Après & IDs Open Cloud

| Personnage | Famille | Tris Avant (`v206`) | Tris Après (M2) | Gain / Détail maillage | Taille Studio (`Scale=1.0` sauf Zombie `3.5714x`) | Open Cloud Model ID | Open Cloud Portrait ID |
| :--- | :--- | :---: | :---: | :--- | :--- | :---: | :---: |
| **`DragonfruitOmega`** | Plante (6 organes séparables) | `1 916` | **`6 900`** | `Base 1340` + `Stem 1300` + `Core 1208` + `Head 1188` + `Limbs 1000` + `Hat 864` (`+260 %`) | `2.29 × 4.65 × 2.98` st (`minY = 0.000`, `+X`) | `104331208804769` | `119273622558780` |
| **`ZombieMiroir`** | Zombie (`Armature` 17 os) | `5 228` | **`7 724`** | **`Mesh_Body` continu `6 836`** + `Equip_MirrorShield` `888` (`+47.7 %`, 0 coupe mannequin) | `2.29 × 5.40 × 2.99` st (`minY = 0.000`, `-X`) | `105520445410401` | `130098145705453` |
| **`RougiPousse`** | Herbe (`WeedZone`) | `1 252` (`0.44 st` en jeu) | **`5 628`** | `Body_Core 2428` + `PetalCap 1428` + `Roots_Mound 1364` + `Arms_Blush_L/R 204×2` (`+350 %`) | `2.70 × 2.95 × 2.70` st (`Scale=1.0`, `minY = 0.000`, `CanQuery=true`) | `132707631410086` | `104419021655995` |

---

## 2. Comparatif Zone par Zone (Avant `v206` vs Références vs Pilote M2)

### 2.1 `DragonfruitOmega` (Plante — 6 organes modulaires + cross-greffes)
- **Références :** `docs/preparation_15_plantes/images/15_DragonfruitOmega/{plante_complete,vue_face,vue_dos,vue_profil_droit,vue_explosee_organes,attaque,planche_variations}.png`
- **Avant (`v206`) :** [DragonfruitOmega_avant_blender.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/quality_pass_v206/before/blender/plants/DragonfruitOmega_avant_blender.png) (`1 916` tris, cube rose sans écailles, 4 bâtons au dos, bottes blocs).

| Zone | Avant `v206` | Après M2 (`6 900` tris) | Verdict |
| :--- | :--- | :--- | :---: |
| **Visage (`Core`)** | Cube lisse sans expression | Mâchoire dragon sculptée, arcade sourcilière, yeux dorés lumineux (iris/pupille/reflet), narines, large sourire avec crocs blancs, `Muzzle_Core` | ✅ Fidèle |
| **Corps (`Stem`)** | Cylindre/bloc uni | Torse pitaya à écailles sculptées (`Shade Smooth`), motif chair blanche tachetée de graines noires, collerette/ceinture dorée, queue arrière | ✅ Fidèle |
| **Membres (`Limbs`)** | Bras tubes rigides | Bras musclés à coudes/poignets, gantelets dorés, griffes sculptées (`Muzzle_L`/`Muzzle_R`) | ✅ Fidèle |
| **Pieds / Base (`Base`)** | Blocs rectangulaires | Baskets de dragon stylisées à semelles crantées, lacets/sangles, collerette de griffes vertes au sol (`minY = 0.000`) | ✅ Fidèle |
| **Collerette (`Head`)** | 4 bâtons droits | Couronne multi-couches de feuilles de pitaya lime à pointes dorées encadrant la tête (enfant de `Core`, `Attach_Hat`) | ✅ Fidèle |
| **Accessoire (`Hat`)** | Cornes basiques | Cornes de dragon galbées + couronne d'or ornée avec joyau central | ✅ Fidèle |
| **Modularité & Greffes** | Assemblage rigide | 6 organes fermés autonomes, vue éclatée Labo vérifiée (`DragonfruitOmega_exploded.png`, `Playtest_Labo_Exploded.png`), cross-greffes `DragonfruitOmega × PistoSigma` & `MentheChill × DragonfruitOmega` sans écart ni `_CategorySocle` (`Studio_Edit_Showcase.png`) | ✅ Fidèle |

### 2.2 `ZombieMiroir` (Zombie — Maillage organique continu `Mesh_Body` + `Equip_MirrorShield`)
- **Références :** `docs/preparation_15_zombies/images/12_ZombieMiroir/*`
- **Avant (`v206`) :** [ZombieMiroir_avant_blender.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/quality_pass_v206/before/blender/zombies/ZombieMiroir_avant_blender.png) (`5 228` tris, afro champignon à 6 boules collées, torse tube nu, épaules boules mannequin, bouclier carré plat `136` tris).

| Zone | Avant `v206` | Après M2 (`7 724` tris) | Verdict |
| :--- | :--- | :--- | :---: |
| **Corps & Silhouette (`Mesh_Body`)** | Coupes mannequin (`Torso`/`Arms`/`Legs` séparés avec boules aux épaules) | **Maillage organique continu unique (`6 836` tris)** ponté sans couture : veste disco ouverte à revers violets pointus, médaillon or, pantalon pattes d'éléphant évasé, bottes plateformes | ✅ Zéro coupe mannequin |
| **Bras, Coudes & Mains** | Tubes droits sans doigts | Épaules anatomiques continues -> biceps -> coudes -> avant-bras fuselés -> mains à 5 doigts sculptés (index droit pointé disco, main gauche serrée autour de la poignée du bouclier) | ✅ Fidèle |
| **Visage & Cheveux** | Lunettes épaisses + 6 boules collées | Joues/mâchoire/nez sculptés, dent en or, lunettes étoiles dorées évidées, afro disco organique harmonique volumineuse + peigne or | ✅ Fidèle |
| **Équipement (`Equip_MirrorShield`)** | Carré plat `136` tris | Bouclier miroir disco facetté biseauté (`888` tris) avec poignée arrière logée dans la main gauche, monté proprement sur `LowerArm.L` | ✅ Fidèle |
| **Rig 17 os & Poses de stress** | — | `17` os (`Root` 0 poids + `16` deform bones), `4 062` sommets, `0` non pondérés, `0` > 4 influences, `0` déchirure en `Walk`/`Bite`/`ZSpecialCast`/`Death` (`ZombieMiroir_rig_stress.png`) | ✅ QA 10/10 PASS |

### 2.3 `RougiPousse` (Herbe criarde — Échelle `1.0` à `2.95` st + `CanQuery=true`)
- **Références :** `docs/preparation_10_herbes_criardes/images/04_RougiPousse/*`
- **Avant (`v206`) :** [RougiPousse_avant_blender.png](file:///c:/Users/steve/Desktop/Roblox/docs/previews/quality_pass_v206/before/blender/weeds/RougiPousse_avant_blender.png) (`1 252` tris, `0.44` stud en Playtest à cause du bug `ScaleTo`, `CanQuery=false`, bras `24` tris, facettes).

| Zone | Avant `v206` | Après M2 (`5 628` tris) | Verdict |
| :--- | :--- | :--- | :---: |
| **Échelle & Hitbox en jeu** | `0.44 st` (invisible) + `CanQuery=false` | **`2.70 × 2.95 × 2.70` st** à `Scale=1.0` (`2.30 × 2.51 × 2.30` st à `randomScale=0.85` en Playtest), `CanQuery=true` (raycast `PetalCap` + prompt arrachage vérifiés) | ✅ Corrigé |
| **Visage & Joues** | Yeux cubiques, joues plates collées | Bulbe dodu lisse (`Body_Core 2428` tris), grands yeux anime brillants à double reflet, sourcils inquiets, bouche ondulée, joues rouge-corail cuites dans la texture (`0` z-fighting) | ✅ Fidèle |
| **Coiffe & Feuilles-Mains** | Pétales facettés, bras `24` tris | Coiffe `PetalCap` (`1 428` tris) à 4 pétales crème -> rose, `Arms_Blush_L/R` (`204` tris chacun) moufles arrondies devant les joues sans clipping (`Playtest_RougiPousse_WeedZone.png`) | ✅ Fidèle |
| **Base & Tertre** | Tertre anguleux | `Roots_Mound` (`1 364` tris) organique à 4 racines dodues posé à `minY = 0.000` | ✅ Fidèle |

---

## 3. Benchmarks Performance (`Élevé` & `Léger`) & Gate Mobile `800×360`

### 3.1 Mesures FPS réelles en Playtest (`Jardin1212`)
- **Mode `Élevé` (combat actif `Plot_1` avec `DragonfruitOmega` + `MentheChill` + `ZombieMiroir`) :**
  - `avg = 60.0 FPS`, `p95_low = 55.8 FPS`, `min = 54.5 FPS` (`132` frames).
- **Mode `Léger` (combat actif + benchmark 20 plantes Blender Slerp) :**
  - Combat live : `avg = 60.0 FPS`, `min = 52.6 FPS` (`121` frames).
  - Benchmark `_Step27Benchmark("fps")` 20 plantes : `avg = 59.9 FPS` (`16.66 ms/frame`, `p95 = 18.23 ms`, `150` frames).
- **Budget `Highlight` :** `0` sur les plantes et zombies en combat (`1` seul `Highlight` actif au Hub sur `StealArenaCapsule.CapsuleHighlight`, conforme à la règle `< 31`).
- **Console Playtest (`get_console_output`) :** **`0` erreur Lua de gameplay** (seuls les warnings attendus `StudioAccessToApisNotAllowed` DataStore sur place non publiée).

### 3.2 Vérification Gate Mobile `800×360`
Validation des règles `vpY < 450` (`HudLayoutController.luau`, `MachineUI.luau`, `CodexUI.luau`, `BossUI.luau`, `GameOverUI.luau`) avec `ResponsiveScale = 0.72` et simulation `Playtest_Mobile_800x360_Leger.png` :
- `TopBar` : `438 × 40 px` (`<= 800`, centré sans toucher `LeftNavColumn` ni `MenuButton`).
- `WaveBadge` : `88 × 19 px` sous `TopBar`.
- `LeftNavColumn` : `99 × 230 px` ancré à `(10, 10)` (libère entièrement le `DynamicThumbstick` bas-gauche).
- `MenuButton` : `36 × 36 px` en haut-droite `(754, 12)`.
- `HotbarWrapper` : largeur bornée `636` non-scalée -> `458 px` effectifs (`<= 800 × 0.66 = 528 px`, dégage Thumbstick et JumpButton).
- `MachinePanel` & `CodexPanel` : `Size = (0.84, 0, 0.80, 0)` -> **`672 × 288 px` sur `800×360`** (`0` rognage, `0` dépassement).
- Simulateur & Client restaurés en configuration Desktop / `Eleve` par défaut après test.

---

## 4. Lint, Budgets GLB & Preuves Archivées

- **`selene src/` :** `0 errors`, `0 warnings`, `0 parse errors` (exit `0`).
- **`stylua --check src/` :** conforme (exit `0`).
- **`verify_glb_budget.py --profile quality_pass` :** `rc = 0`, `errors = []` sur `DragonfruitOmega_GameReady.glb`, `ZombieMiroir_GameReady_Rigged.glb` et `RougiPousse_GameReady.glb`.
- **Fichiers modifiés (code & config) :**
  - `blender/scripts/verify_glb_budget.py`
  - `blender/assets/quality_pass/pilote/{DragonfruitOmega,ZombieMiroir,RougiPousse}/**`
  - `src/shared/AssetRegistry.luau`, `src/client/modules/VFXManager.luau`, `src/server/WeedFarmService.luau`, `src/shared/UIThemeAssets.luau`, `src/shared/PlantAnimationClips.luau`, `src/shared/ZombieAnimationClips.luau` (synchronisés sur disque et dans `Jardin1212`).
- **Preuves visuelles (bandeau permanent HUD apposé) :**
  - `docs/previews/quality_pass_v206/pilote/Studio_Edit_Showcase.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_ZombieMiroir_Reflect.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_Combat_Eleve.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_DragonfruitOmega_Garden.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_Labo_Exploded.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_RougiPousse_WeedZone.png`
  - `docs/previews/quality_pass_v206/pilote/Playtest_Mobile_800x360_Leger.png`
  - Dossiers individuels `DragonfruitOmega/`, `ZombieMiroir/`, `RougiPousse/` (`_4views.png`, `_3q.png`, `_exploded.png`, `_rig_stress.png`, `_BlenderGUI.png`, `.gif`).

---

## 5. Verdict Gate M2

**VERDICT GATE M2 : PASS ✅**  
Tous les critères du Pilote Qualité (maillage continu `Mesh_Body` sur `ZombieMiroir`, 6 organes modulaires sur `DragonfruitOmega`, échelle `2.95 st` & `CanQuery=true` sur `RougiPousse`, textures `<= 512×512`, `qa_check` `10/10`, budgets GLB `quality_pass`, `60 FPS` `Élevé`/`Léger`, gate `800×360`, `0` erreur Lua, `selene=0/0`, `stylua=0`) sont validés. Prêt pour l'industrialisation M3/M4/M5.
