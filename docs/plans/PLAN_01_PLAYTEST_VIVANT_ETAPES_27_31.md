# Sous-Plan 01 — Cœur « Playtest Vivant » : Animations GW2, UI Définitive, Tuto 60 s & 5 Inconnus (Étapes 27 à 31)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Statut :** ✅ **TERMINÉ (`5 / 5` — Étapes 27 à 31 ✅ FAIT • Prochain Sprint : Sprint 1 — Zombies 3D + Boss + Anims `Étapes 35–37`)**  
> **Promesse Nord :** *« Fabrique ta plante monstre pièce par pièce et elle se bat pour toi ».*  
> **Références UI :** [ui_ref_gw2_hud.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/ui_ref_gw2_hud.jpg) & [ui_ref_gw2_labo.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/ui_ref_gw2_labo.jpg) *(« PvZ Garden Warfare Moderne 2026 »)*

---

## 📊 Vue d'ensemble du Sous-Plan 01

| Étape | Chantier | Prérequis | Livrable clé | Statut |
| :--- | :--- | :--- | :--- | :--- |
| **Étape 27** | Benchmark A/B + Généralisation Blender Slerp GW2 (6 Espèces + Hybrides) | Étapes 24–26 ✅ | `PlantAnimationClips` (6 espèces Blender 5.3) + `PlantAnimationController` (Slerp 60 FPS) + Auto-Fit `PlantAssembler` + MP4/GIFs `step27_final/` | ✅ **FAIT (`v50`)** |
| **Étape 28** | Usine Assets UI Définitifs (`/swarm` PNG RGBA) | Référence UI ✅ | 44 PNG RGBA (4 lots + 4 Éléments) uploadés Open Cloud (`44/44 Approved`) + `UIThemeAssets.luau` (`USE_SKIN_ASSETS`) + `UISkinHelper.luau` + captures `SkinOn/SkinOff` | ✅ **FAIT (`v59`)** |
| **Étape 29** | Intégration UI Définitive (« GW2 Moderne 2026 ») | Étape 28 ✅ | 26 PNG GW2 (`14` cadres acier-menthe/ardoise/bois/sunburst/feuilles + `12` icônes HUD/Menu dessinées, `26/26 Approved`) + HUD unifié + Labo 2 colonnes *Promotions* + 4 panneaux sombres alignés | ✅ **FAIT (`v70`)** |
| **Étape 30** | Tutoriel 60 s (1re Greffe) & Aperçu Fantôme 3D | Étape 29 ✅ | `TutorialController.luau` (4 étapes éclair GW2 + poutre 3D + skip) + persistance `ProfileStore` + Fantôme 3D pur/hybride (`PlotInteraction`) + vidéo MP4 `step30_tutorial_ghost/` | ✅ **FAIT (`v73`)** |
| **Étape 31** | Perf Mobile/20 Parcelles + Kit Playtest 5 Inconnus & Économie | Étapes 27–30 ✅ | `PlotDistanceCuller` (`> 96 st`) + `CombatVFXBatch` (`UnreliableRemoteEvent`) + `PlaytestTelemetryService` + Stress 20 parcelles (`4.72 ms` Heartbeat / `60 FPS`) + QA Android/iPhone 17 Pro/iPad Pro + `PLAYTEST_5_INCONNUS_GUIDE.md` | ✅ **FAIT (`v75`)** |

---

## Étape 27 — Test A/B Animations (Roblox `Motor6D` vs Blender Armature/Keyframes) & Tirs Signatures

### Objectif
Donner vie aux **6 espèces v4** et à leurs **46 656 hybrides** avec une expressivité inspirée de *Plants vs. Zombies: Garden Warfare 2* (anticipation par *squash*, *stretch* directionnel, recul élastique sur tige, action secondaire sur pétales/coiffe), puis trancher entre animation procédurale Roblox et armature Blender avant généralisation.

### 1. Règles Verrouillées (Animations, Sockets & Réseau)
- **Ne pas retoucher les meshes v4 existants** (`TournesolSkibidi` → `BombaBrainrot`).
- **Règle d'héritage hybride (`Limbs` > `Core`) :**
  1. Si `Organ_Limbs` provient d'une espèce armée (`CactusTungTung`, `ChampiAcide`, `BombaBrainrot`) → le tir sort des sockets de `Organ_Limbs` avec sa trajectoire et son animation de bras.
  2. Sinon (`TournesolSkibidi`, `PistoSigma`, `NoixGigaChad`) → repli sur `Organ_Core` (`Muzzle_Core`, tir droit + coup de tête/tige GW2).
  3. Orbes solaires → toujours éjectés en cloche depuis `Orb_Top` sur `Organ_Head` (ou sommet `Core`).
- **Synchronisation & Projectiles légers :**
  - Départ projectile **immédiat côté serveur** (réactivité DPS maximale) + **snap/recul instantané côté client** (`~0.04 s` snap + rebond ressort).
  - Pour `BombaBrainrot` : trajectoire en **cloche dynamique** calculée vers le **1er zombie de la ligne** (temps de vol `~0.45 s`, explosion zone garantie même face aux Sprinters).
  - **Mini-projectiles signatures (`1–2` parts max) :** pois lumineux (`PistoSigma`), balle dorée rapide (`CactusTungTung`), globule acide brillant (`ChampiAcide`), bâton de dynamite rouge rotatif en vol (`BombaBrainrot`).
- **Triple Protection Réseau 20 Joueurs (`< 2 Ko/s` / joueur) :**
  1. Utiliser **`UnreliableRemoteEvent`** (`PlantAnimAction`) — jamais de `RemoteEvent` fiable pour du visuel pur.
  2. **Filtrage de proximité serveur (`<= 95` studs)** autour de la parcelle source (interdit de faire `FireAllClients()`).
  3. **Regroupement par salve / micro-batch (`~0.06 s` / `burstCount`)** : ex. la rafale `2×` de `CactusTungTung` envoie 1 seul paquet et le client joue localement le 2e recul à `+0.10 s`.

### 2. Fiche d'Animation & Sorties par Espèce

| Espèce | Socket(s) | Trajectoire | Idle (Boucle) | Tir / Action / Recul (GW2) | Secondaire & Morsure |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`TournesolSkibidi`** | `Orb_Top` (`Head`) | Cloche courte + rebond au sol | Balancement S-wave `Stem`, respiration pétales, lévitation `Hat` | *Squash* → pétales s'écartent/brillent → détente & éjection d'orbe | Halo en retard de phase ; morsure : pétales crispés + secousse |
| **`PistoSigma`** | `Muzzle_Core` (`Core`) | Ligne droite + flash bouche/mâchoire | Rebond élastique `Stem`, hochement confiant `Core`, feuille `Hat` | Anticipation arrière `-15°` → *Snap* avant `+22°` → recul élastique `Stem`+`Core` | Feuille fouette en retard ; bras croisés s'écartent sur l'effort |
| **`NoixGigaChad`** | *(Hérité si greffé)* | Tank / Épines *(ou tir hérité)* | Gonflement lent torse `Stem` + micro-flex `Limbs` | *Flex/Guard* périodique (contraction bras + menton haut) | Morsure : **encaissement rigide** (recul lourd + secousse couronne) |
| **`CactusTungTung`** | `Muzzle_L` + `Muzzle_R` (`Limbs`) | Double rafale alternée G → D | Posture sniper nerveuse, micro-balayage tête, sursauts batte | Recul mécanique sec alterné Deagle G → Deagle D (`+0.10 s`) + *swing* batte | Casquette tressaute ; morsure : parade rapide de la batte |
| **`ChampiAcide`** | `Muzzle_L` + `Muzzle_R` (`Limbs`) | Double globule acide (arc tendu) | Posture basse sournoise, pulsation respiratoire du chapeau | *Squash* net du chapeau vers le bas → rebond + tir double épaule | Chapeau rebondit 2× ; visage secoué vers l'avant |
| **`BombaBrainrot`** | `Muzzle_Throw` (`Limbs`) | Cloche parabolique dynamique `~0.45 s` + zone | Trépignement nerveux `Base`, oscillation `Core`, étincelle `Hat` | Bras + torse en arrière → fouetté avant lâchant la dynamite rotative | Mèche `Hat` suit l'inertie ; morsure : tremblement « prêt à péter » |

### 3. Protocole du Benchmark A/B (Gate Décisionnel)
- **Duo témoin :** `PistoSigma` pur + Hybride armé (`TournesolSkibidi` avec Bras `CactusTungTung` ou `BombaBrainrot`).
- **Option A — Roblox `Motor6D` Procédural (`PlantAnimationController.luau`) :** chaîne `Motor6D` hiérarchique (`Root → Base → Stem → Core / Limbs / Head → Hat`) pilotée par ressorts amortis sur `Motor6D.Transform`. Natif avec 100 % des hybrides + futurs organes `Zombie_*` V1.1.
- **Option B — Blender Armature Canonique 6 Os + Keyframes (`blender/scripts/rig_benchmark_a_b.py`) :** montée via `.agents/skills/blender-character-rigging`, `blender-animation` (`channelbag`, `loop_check`) et `blender-export-pipelines` (`preset=roblox`), export `.fbx` + `Animator`.
- **Gate (Revue asynchrone par Vidéo / GIF obligatoire) :** pendant le Playtest Studio (`video_capture` sur `Client`), enregistrer des **vidéos MP4 et/ou GIF bouclés** côte à côte dans `docs/previews/step27_ab/` montrant clairement Option A vs Option B sur **Idle**, **Tir/Recul** et **Morsure** (+ mesure frame-time client sur 20 plantes), afin que le créateur puisse juger plus tard sans surveiller en direct → **pause & validation créateur (A, B ou Mix)** avant déploiement aux 6 espèces.

### 4. Checklist Fichiers & Validation Étape 27
- [x] `src/shared/PlantAssembler.luau` : sockets multi-armes (`Muzzle_Core`, `Muzzle_L`, `Muzzle_R`, `Muzzle_Throw`, `Orb_Top`) + `ResolveFireProfile` (`Limbs` > `Core`) + rig `Motor6D` à 6 organes + **Connexion Procédurale Hybrides** (`isPureOrganMap` guard, Auto-Fit BBox `[0.82, 1.22]`, `GraftBridge_*`, `SocketPos_*`, hiérarchie `Head -> Core`).
- [x] `src/shared/AssetRegistry.luau` : `GetFireSocketWorldPosition(model, socketTag, fallbackCFrame)`.
- [x] `src/shared/PlantAnimationClips.luau` + `blender/scripts/animate_all_6_species.py` + `blender/assets/brainrot_v4/animations/Brainrot_6Species_Animated_v4.blend` : armature unifiée `Root -> Base -> Stem -> Limbs / Core -> Head -> Hat`, **0 sommet sans poids sur 36/36 organes**, boucle `Idle` veloutée `seam_deg = 0.0` sur les 6 espèces (`1.8–2.0 s`, 30 FPS `BEZIER AUTO_CLAMPED`), `clips_6species_veloute.json`. *(Remplace `OptionBKeyframeClips.luau` supprimé pour fonctionner dans tout jeu publié.)*
- [x] `src/server/WorldBuilder.luau` & `src/server/GardenServer.luau` : `UnreliableRemoteEvent` nommé `PlantAnimAction` assuré au runtime (`exists = true`, `isUnreliable = true`).
- [x] `src/server/CombatEngine.luau` : détection `Limbs > Core`, cloche dynamique `~0.45 s`, projectiles signatures `1–2` parts, envoi `PlantAnimAction` filtré `<= 95` st et regroupé par salve `0.06 s`.
- [x] `src/client/modules/PlantAnimationController.luau` *(commenté FR)* : lecteur **Slerp 60 FPS** (`CFrame:Lerp`) sur 6 `Motor6D.Transform`, crossfade `0.12 s`, `Distance Culling > 90 st` + hook `_Step27Benchmark`.
- [x] **Livrables média A/B (`docs/previews/step27_ab/`) & Finale (`docs/previews/step27_final/`) :**
  - Vidéo Studio finale (6 espèces + 2 hybrides) : `docs/previews/step27_final/Step27_Final_6Species_Showcase.mp4` (`4 564 091` octets)
  - 3 GIFs bouclés (`docs/previews/step27_final/`) : `Step27_Final_Idle.gif` (`27` fr), `Step27_Final_Shoot_Actions.gif` (`30` fr), `Step27_Final_Hit.gif` (`19` fr)
  - Stills Studio (`docs/previews/step27_final/`) : `Step27_Final_Idle.jpg`, `Step27_Final_Shoot.jpg`, `Step27_Final_Hit.jpg`, `Step27_Final_LiveCombat.jpg` (combat réel Parcelle 1), `Step27_Final_Labo3D.jpg` (`OrganViewportPreview` hybride OK)
  - Aperçu Blender 6 espèces : `docs/previews/step27_final/Blender_6Species_Preview.mp4` + `Blender_6Species_ContactSheet.png`
- [x] **Télémétrie FPS 20 plantes (`docs/previews/step27_final/benchmark_metrics_final.json`) & Sauvegarde (`version 50`) :**
  - **Baseline 0 plante :** `60.0 FPS` (`avgMs = 16.68 ms`, `p95Ms = 17.68 ms`, `91` frames)
  - **Blender Slerp 60 FPS (20 plantes pures + hybrides) :** **`59.9 FPS`** (`avgMs = 16.66 ms`, `p95Ms = 17.75 ms`, `150` frames)
  - **Coût CPU Lua pur Slerp (120 fr × 20 plantes × 6 os = 14 400 poses) :** `9.32 ms` total = **`0.078 ms/frame`** pour 20 plantes
  - **Vérifications finales :** `InspectModelAlignment` (`organCount=6, localMinY=0` sur pures & `Hybride_NoixCactus` avec `Joint_Head.Part0=Core`), combat réel Parcelle 1 (`BombaBrainrot`, `TournesolSkibidi`, `CactusTungTung`, `PistoSigma` + `TournesolBomba`), `OrganViewportPreview` intact, `0` erreur Lua de jeu en Playtest, Place sauvegardée **`version 50`**.
- [x] **Décision créateur validée & généralisée :** Architecture **Blender 5.3 « GW2 Velouté » + Slerp 60 FPS client + Connexion Procédurale Hybrides** déployée sur l'ensemble des **6 espèces + 46 656 hybrides** ✅.
- [x] **Patch Qualité & Sécurité pré-Étape 28 (Audit complet 38 fichiers — Lots A + B) ✅ (`version 57`) :**
  - DataStore & Leaderboard durcis (session lock `UpdateAsync`, hash autosave propre, `BindToClose` drain complet, suppression du wipe BrainCash à `0` au leave, cache amis TTL 5 min + backoff 502).
  - Exploits & bugs critiques corrigés (`GeneticsService` cross-slot/auto-hybridation/favoris, `StealSeedService` anti-TP + `CharacterRemoving`, `CombatEngine` Brûlure vrai DPS + AoE cloche + garde `gameOver` + batch Wave Clear, `BossService` file FIFO multi-boss + probas, `LootCapsuleService`, `GameConfig` hash 32-bit quêtes + `ChampiAcide` `2×17` + parité `"Mythique"`, `GeneticsSystem` `MortierToxique` Acide, `PlantAssembler` `Attachment.Parent` avant `WorldPosition` + `GraftBridge` `det=+1` + `math.clamp`).
  - Client & UI stabilisés (`PlotInteraction` anti-double-clic/modale/drag mobile, `PlantAnimationController` `GrowDone` + perf 20 parcelles, `OrganViewportPreview`, `GardenClient` `_partial` clear, `ShopUI`/`BossUI`/`RetentionUI`/`QuestsUI`/`CodexUI`), **`selene src/` = 0 erreur**, **`13/13` tests PASS**, Playtest live `0` erreur Lua, sauvegardé **`version 57`**.

---

## Étape 28 — Production des Assets Visuels UI Définitifs via `/swarm` (PNG RGBA & Habillage Débranchable)

### Objectif
Produire toute la charte graphique UI définitive d'après [ui_ref_organ_lab_badges.jpg](file:///c:/Users/steve/Desktop/Roblox/docs/ui_ref_organ_lab_badges.jpg) en **PNG transparents (`RGBA`) découpés par calques animables** (Roblox ne lit pas le `.svg`), avec séparation stricte permettant de retirer/réactiver l'habillage en un clic.

### 1. Les 4 Lots `/swarm` + Open Cloud (`creatorUserId: 1707725392`)
- **Lot 1 — Cadres & Boutons 9-Slice (`SliceCenter`) :** `PanelFrame_DarkTech.png`, `HeaderRibbon_Metal.png`, `SlotFrame_Default.png`, `SlotFrame_ActiveGlow.png`, `Btn_GreenGlossy.png` (`FUSE / GREFFER`), `Btn_BlueGlossy.png`, `Btn_PurpleGlossy.png`, `Btn_RedClose.png` (`X`), `HoloPedestal_Ring.png` (socle holo séparé rotatif).
- **Lot 2 — 6 Icônes d'Organes (`RGBA`) :** `Icon_Organ_Hat`, `Icon_Organ_Head`, `Icon_Organ_Stem`, `Icon_Organ_Limbs`, `Icon_Organ_Core`, `Icon_Organ_Base`.
- **Lot 3 — Portraits des 6 Espèces & Icônes Outils/Ressources (fin des emojis cassés `🫛`) :** portraits PNG `256×256` issus de nos rendus v4 + `BrainCash`, `OrganParts`, `Engrais`, `Arrosoir`, `Pelle`, `Inspecter`, `Vague`, `Labo`, `Boutique`, `Bonus`, `Menu`.
- **Lot 4 — Bannières de Thèmes (`THEME BADGES`) :** 4 V1.0 (**Brainrot Core**, **Frutiger Aero**, **Cyberpunk**, **Cristal**) + 4 bonus prêtes pour V1.1 (**Vaporwave**, **Y2K**, **Kawaii**, **Steampunk**).

### 2. Habillage Débranchable (`USE_SKIN_ASSETS`) — ✅ FAIT (`version 59`)
- [x] **44 PNG RGBA produits via `/swarm` (Pipeline Hybride Pro, 100 % vierges de texte sauf `X` sur `Btn_RedClose`) & uploadés sur Roblox Open Cloud (`creatorUserId: 1707725392`, `44/44 Approved`) :**
  - Lot 1 (`assets/ui_v1/lot1_frames/`, 9 PNG SDF 4× SSAA) + Lot 2 & Éléments (`lot2_organs/` + `lot3_elements/`, 10 PNG Nano Banana détourés RGBA) + Lot 3A (`lot3_portraits/`, 6 portraits 3D rendus depuis nos vrais `.blend` Blender 5.3 v4 sur `film_transparent = True`) + Lot 3B (`lot3_tools/`, 11 icônes Ressources/Outils/HUD) + Lot 4 (`lot4_themes/`, 8 bannières pilules 512×128 vierges de texte : 4 V1.0 + 4 bonus V1.1).
  - Manifeste complet des 44 `rbxassetid://` + `SliceCenter` : `assets/ui_v1/manifest.json`.
- [x] `[NEW]` `src/shared/UIThemeAssets.luau` *(commenté FR, `--!strict`, `0` erreur / `0` warning Selene)* : registre central des 44 `rbxassetid://`, `SliceCenter` / `SliceScale` affinés (`BtnRedClose` en `Fit`, slots `0.35`, boutons `0.38`, bannières `0.35`) + interrupteur maître **`UIThemeAssets.USE_SKIN_ASSETS = true`** (`SetSkinEnabled` / `OnSkinToggleChanged` / `GetAllAssetIds`).
- [x] `[NEW]` `src/client/modules/UISkinHelper.luau` *(commenté FR, `--!strict`, `Trove`, `0` erreur / `0` warning Selene)* : `ApplyPanelSkin`, `ApplyHeaderSkin`, `ApplyButtonSkin`, `ApplySlotSkin`, `CreateIcon`, `ApplyThemeBanner`, `ApplyHoloPedestal` (rotation 60 FPS nettoyée par `Trove`), `RefreshAll` avec fallback plat propre instantané quand `USE_SKIN_ASSETS == false`.
- [x] **Validation Studio (`Jardin1212` `version 59`) :** `74/74 ImageLabel` chargés (`PreloadOk=74 Fail=0 IsLoaded=74`), `0` erreur Lua, `0` `Asset not approved`, captures inspectées dans `docs/previews/step28_ui_assets/` (`Step28_Master_ContactSheet.png`, `Step28_Studio_SkinOn.jpg`, `Step28_Studio_SkinOff.jpg`).

---

## Étape 29 — Intégration UI « Brut » Définitive (Labo Radial, HUD Mobile-First & Panneaux Unifiés)

### Objectif
Monter l'architecture exacte et jouable (« brute », sans perdre de temps sur les tweens/particules complexes réservés à l'Étape 33) de toute la nouvelle UI pour valider la vraie ergonomie auprès des testeurs.

### Spécifications & Checklists — ✅ FAIT (`version 70`, « PvZ Garden Warfare Moderne 2026 »)
- [x] **26 nouveaux PNG RGBA GW2 (`assets/ui_v3_gw2/`, `26/26 Approved` Open Cloud, registre `manifest_gw2.json`) :** 14 cadres/boutons/décors 4× SSAA (`Panel_GW2_Steel`, `Panel_GW2_Inset`, `Header_GW2_Slate`, `Slot_GW2_Slate`, `Slot_GW2_Gold`, `Btn_GW2_Green`, `Btn_GW2_Slate`, `Btn_GW2_Gold`, `Btn_GW2_Red`, `Btn_GW2_Close`, `WoodPlank_GW2`, `Sunburst_GW2`, `LeafSprig_GW2`, `HoloPedestal_GW2`) + 12 icônes HUD/Menu dessinées (`Labo`, `Shop`, `Bonus`, `Heart`, `Quetes`, `Codex`, `Top`, `Arene`, `Herbes`, `Jardin`, `AutoWave`, `Menu`). Portraits 3D v4, organes, éléments, outils et bannières Thèmes conservés.
- [x] **`UIThemeAssets.luau` + `UISkinHelper.luau` :** palette `GW2_COLORS` (acier-menthe + ardoise mat + or chaud + vert jardin, **zéro fond blanc**), `ApplyInsetSkin`, `ApplyWoodPlankSkin`, `AttachSunburst`, `AttachCornerLeaves`, `HoloPedestal_GW2` statique, bascule `USE_SKIN_ASSETS` intacte avec fallback sombre GW2.
- [x] **`MachineUI.luau` → Architecture GW2 *PROMOTIONS* stricte :** cadre acier-menthe `0.84×0.80` (`X` et `GREFFER / FUSER` 100 % à l'intérieur, jamais coupés), barre sous-en-tête alignée (`Cash/Organes` | `Greffer/Gènes/Fusion ???`), liste verticale de plantes à gauche (`>` sans tofu), scène 3D ardoise *sunburst* + 6 slots sobres ardoise/or responsives (`MinSize 30×30` iPhone 7) à droite.
- [x] **`HudLayoutController.luau` + `WavePreviewUI.luau` + `StealSeedUI.luau` :** TopBar acier-menthe unifiée (`Cash` | barre verte `VIE JARDIN 5/5` | `LANCER VAGUE` | `Organes` + onglet `VAGUE` dessous + petites feuilles), 3 tuiles ardoise sobres à gauche, tiroir `☰ Menu` ardoise unifiée façon *Garden Ops* sans arc-en-ciel ni emojis, Hotbar ardoise avec carte active surélevée en or + pancarte bois `SeedInfoCard`.
- [x] **4 Panneaux sombres unifiés (`ShopUI` grille 3 col PC / 2 mobile, `RetentionUI` grille 4×2 7j + Hors-Ligne + Prestige, `CodexUI`, `QuestsUI`) :** `LeaderboardUI`, `BossUI`, `PlantInspectUI` préservés intacts.
- [x] **Validation (`Jardin1212` `version 70`) :** `selene` = **`0` erreur / `0` warning** sur les 9 fichiers GW2, `stylua` OK, Playtest PC (`1920×1080`) + iPhone 7 (`667×375`) + `Skin: OFF` avec **12 captures inspectées** dans `docs/previews/step29_gw2_moderne/` (`0` fond blanc, `0` coupe, `0` chevauchement, `0` tofu `▯`, `0` erreur Lua), règles `/learn` gravées dans `GEMINI.md` + `roblox-ui/SKILL.md`, `save_place` **`version 70`**.

---

## Étape 30 — Tutoriel Interactif de 60 Secondes (1re Greffe Guidée) & Aperçu Fantôme 3D

### Objectif
Garantir qu'un joueur qui arrive sans explication comprenne le but et réalise **sa 1re greffe en moins de 60–90 secondes**.

### Spécifications & Checklists — ✅ FAIT (`version 73`)
- [x] `[NEW]` `src/client/modules/TutorialController.luau` *(commenté FR, `--!strict`, `Trove`, `0` erreur Selene)* : bandeau compact GW2 Moderne 1 ligne (`1/4`..`4/4` + `Passer`, responsive iPhone 7 sous `450 px`), halo doré pulsant sur les boutons ciblés, masquage progressif via `SetTutorialHudStage`, poutre 3D dorée (`Beam`) + anneau au sol vers une case libre (`0 Highlight`), et `GetRecommendedTile()` :
  1. *Étape 1/4 :* Planter 1 `TournesolSkibidi` (`+60 $` one-shot serveur) puis 1 `PistoSigma` → HUD réduit au minimum (`Labo`/`Shop`/`Bonus`/`Menu` masqués).
  2. *Étape 2/4 :* Vaincre la **Vague 1** (`+50 $` one-shot + `organParts >= 1` garanti) → déverrouillage exclusif de **`Labo`**.
  3. *Étape 3/4 :* Ouvrir `ORGAN LAB` et effectuer la **1re greffe** (`+45 $` one-shot) → passage à l'étape 4.
  4. *Étape 4/4 :* Planter sa **plante hybride** (`+50 $` bonus final, détection serveur via `ResolveSeedSpec(..., isCustomSeed == true)`) → `tutorial.completed = true` et déverrouillage complet du HUD (`Shop`, `Bonus`, `☰ Menu`).
- [x] Persistance tutoriel serveur dans `ProfileStore.luau` (`tutorial` typé dans défaut/sérialisation/hash + auto-complétion anciens profils `bestWave >= 1` / `hybridsCreated >= 1` / `rebirthCount >= 1`), Remote `TutorialAction` (`Skip` + `Reset` Studio-only, rate-limit `0.45 s`) dans `WorldBuilder.luau`/`GardenServer.luau`, hooks dans `CombatEngine.luau` & `GeneticsService.luau`, et masquage auto de `StealHudBanner` pendant le tuto (`StealSeedUI.luau`).
- [x] `src/client/modules/PlotInteraction.luau` : **Aperçu Fantôme 3D** client-only (`Workspace.__ClientGhostPreview`, `0 Highlight`, `SmoothPlastic`, `Transparency = 0.46`, orienté `+X`, `minY = tileTopY`) utilisant `PlantAssembler.AssemblePlant` pour reproduire aussi bien les espèces pures que les hybrides 6 organes exacts (vert si posable/abordable, rouge sinon ; survol PC live + maintien tactile & prévisualisation auto sur la case tutoriel en mobile).
- [x] **Validation (`Jardin1212` `version 73`) :** `selene` = **`0` erreur / `0` warning** sur les 8 fichiers, `stylua` OK, Playtest end-to-end complet profil vierge (`75 $ → 85 $ → 5 $ → 92 $ → 147 $ → 112 $`, `Skip` & `Reset` OK, `0` erreur Lua) + Mobile `iPhone 7 (667×375)` (`MobileGhost=1`), vidéo MP4 + 6 captures archivées dans [docs/previews/step30_tutorial_ghost/](file:///c:/Users/steve/Desktop/Roblox/docs/previews/step30_tutorial_ghost/), `save_place` **`version 73`**.

---

## Étape 31 — Audit Perf Mobile / 20 Parcelles (`Distance Culling`) + Playtest 5 Inconnus & Économie Réelle

### Objectif
Valider la fluidité mobile/20 joueurs et **observer 5 joueurs inconnus sans rien leur expliquer** avant d'investir dans le polish VFX/Audio (Phase 7) et la grande production 3D Blender (Phase 8).

### Spécifications & Checklists — ✅ FAIT (`version 75`)
- [x] **Perf Mobile, Distance Culling (`> 90` studs) & Budget Réseau 20 Joueurs :**
  - `[NEW]` `src/client/modules/PlotDistanceCuller.luau` *(commenté FR, `--!strict`, `Trove`, `0` erreur Selene)* : hystérésis `90 / 96 st`, désactive `BillboardGui` / `ParticleEmitter` / `Beam` / `Trail` sur les parcelles éloignées (`18/20` parcelles coupées, `108` billboards désactivés en pic).
  - `PlantAnimationController.luau` : scan rattrapage restreint `<= 115 st` + `GetCullingStats()` (`108/113` rigs en pause au-delà de `96 st`).
  - `VisualFXController.luau` + `WorldBuilder.luau` + `CombatEngine.luau` : ajout de **`CombatVFXBatch` (`UnreliableRemoteEvent`, `<= 95 st`, micro-batch `0.06 s`)** pour `HitSpark`/`ShieldBlock`, Distance Culling `> 95 st` sur effets monde, `PlantStatusGui` passé de `0.25 s` à `0.50 s` avec diff anti-réplication, et `ToastContainer` décalé à `Y = 134` sous `TutorialBanner`.
  - **Stress-Test Réel 20 Parcelles (`CombatEngine.Run20PlotStressBenchmark`, `120` plantes + `80` zombies actifs) :** Serveur `Heartbeat` = **`4.719 ms` moy.** / `6.312 ms` p95 (`< 8 ms` ✅) • Client `RenderStepped` = **`59.1–60.0 FPS`** • `SceneAnalysisService` = `25` draw calls / `23 036` tris (Opaque), `5.15 MB` Luau VM, `11` unparented.
  - **QA Multi-Écrans (`StudioDeviceSimulatorService` + réinitialisation PC Desktop) :** **Samsung Galaxy A06 (`800×360`)**, **iPhone 17 Pro (`874×402`)**, **iPad Pro M5 13" (`1376×1032`)** et **PC (`1920×1080`)** validés par captures + MP4 dans [docs/previews/step31_perf_mobile/](file:///c:/Users/steve/Desktop/Roblox/docs/previews/step31_perf_mobile/).
- [x] **Télémétrie Entonnoir & Kit Playtest Muet (5 Inconnus) :** `[NEW]` `src/server/PlaytestTelemetryService.luau` (`AnalyticsService:LogOnboardingFunnelStepEvent` 7 étapes + rapport session vérifié en Playtest `Joined → FirstSunflower → FirstShooter → Wave1Cleared`) + `[NEW]` [docs/PLAYTEST_5_INCONNUS_GUIDE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYTEST_5_INCONNUS_GUIDE.md).
- [x] **Audit Économie Réelle (`EconomySimulator.AuditTutorialAndOrganCurve` + `RunAll`) :** **`1re Greffe à t = 67 s`** (`< 90 s` ✅), solde post-tuto `154 $`, cumul `7 ⚙️` de V1 à V5, `RESULTAT: SUCCES (0 echec)` (`0` mur détecté avant retours humains), `selene` = **`0` erreur / `0` warning** sur les 9 fichiers, `save_place` **`version 75`**.
