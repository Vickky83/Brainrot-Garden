# Rapport Matin — Préparation VFX Isolée de Brainrot Garden (M1 → M4)

> **Destinataire :** Victoria • **Statut d'isolation :** **100 % ISOLÉ** (`0` fichier du jeu modifié, `Jardin1212` jamais ouvert/sauvé/publié)  
> **Cible artistique & technique :** [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (**Niveau 4 : « Abusé Contrôlé » — Profil `"B"`**) • Mobile **`800×360`** (`ScreenGui 705×280`) • Qualités **`Élevé`** & **`Léger`**  
> **Arbitrage final Coordinateur (`M4`) :** **[DECISIONS_COORDINATEUR.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/DECISIONS_COORDINATEUR.md)** (`Agent B` `_v2`/`_v3` retenue sur `10/10` familles et `14/14` sous-cas `F02`).

---

## Section 1 — Résumé exécutif

Cette préparation nocturne isolée a conçu, généré, prototypé, rendu visuellement et audité de bout en bout la **refonte complète des VFX de Brainrot Garden** sur **`10` familles (`F01` à `F10`)** et **`14` sous-cas `F02`**, **sans toucher à un seul fichier de production ni à `Jardin1212`**.

### Faits marquants & livrables vérifiés
1. **Usine de textures 100 % Straight RGBA (`34` PNG finaux) :**
   - `20` appels pack Nano Banana 3 (`12` flipbooks `4×4`, `5` traînées/faisceaux seamless `U`, `3` grilles `2×2` découpées + variantes `#FFFFFF` tintables) → **`34` PNG finaux** dans [textures/finales/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/finales/) avec `edge_alpha_max = 0`, `cell_bleed = 0` et `magenta_halo_pixels = 0` sur l'ensemble des 34 fichiers.
   - Suppression totale des particules carrées blanches sans texture (`MuzzleSparks`, `ImpactSparks`, `ShieldSparks`, `ChefClangSparks`, `WeatherVisuals.luau` l.509 `Texture = ""`) et des clés cassées (`TR_BeamTexture`, `TR_AcidTrail`, `TR_GelTrail`, `TR_SonicRibbon`).
2. **Concurrence multi-agents & re-audit indépendant Round 1 → Round 2 :**
   - Chaque famille a opposé **Agent A (« Fidèle amélioré »)** à **Agent B (« Spectaculaire / stylisé mais lisible »)** sous le contrôle d'un **Critique Zone par Zone**, d'un **Juge Beauté/Fun (droit de VETO)** et d'un **Auditeur Technique (`800×360`, budgets, réseau 20 joueurs)**.
   - Toutes les objections Round 1 (`9` vetos/polishes `F01–F05` + `4` vetos/réserves `F06–F10`, ainsi que les labels `[RETENU]` prématurés) ont été réparées en `_v2`/`_v3` et re-validées au Round 2 (**scores retenus : `8.72` à `9.24 / 10`**).
3. **Arbitrage Coordinateur (`M4`) & 5 correctifs techniques V2 intégrés :**
   - **`Agent B` (`_v2` / `_v3`) est retenue sur `10/10` familles (`F01`–`F10`) et `14/14` sous-cas `F02`** (`F05 A` et `F09 A` maintenues en `VETO`).
   - Les **5 avertissements mineurs V2** ont été résolus dans [VFX_PARAMETRES_COMPLETS.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_PARAMETRES_COMPLETS.json) et [VFX_TABLE_LUAU_PRETE.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_TABLE_LUAU_PRETE.luau) (`selene`: `0` erreur/warning, `stylua --check`: `0` diff).
4. **Intégrité absolue du jeu prouvée par SHA-256 :** `0` fichier du jeu ajouté, modifié ou supprimé ; `25/25` copies de travail identiques octet-pour-octet.

---

## Section 2 — Candidates par famille VFX (`F01` à `F10` + `14` sous-cas `F02`)

> **Règles transversales appliquées sur `10/10` familles :**
> - **Non-occultation mobile `800×360` :** `0` fumée grise/noire opaque, `0` dôme bloquant devant les zombies ou boutons tactiles, `0` flash blanc `(1,1,1)`.
> - **Budgets globaux :** `MAX_CONCURRENT_VFX = 120` (`Élevé`) / `60` (`Léger`), `MAX_ACTIVE_BILLBOARDS = 28` (`Élevé`) / `14` (`Léger`), `Highlight = 0` sur tous les VFX de combat (`<= 5` global réservé Boss/Capsules), culling client `<= 90 st`, réseau `CombatVFXBatch` `UnreliableRemoteEvent` `<= 95 st` (`< 2 Ko/s` sur 20 joueurs).
> - **Retour au calme strict :** `0.28 s` à `4.22 s` (`< 5.0 s`), `GetActiveVFXCount() == 0`, pivots herbes à `0.0000 st`.

### 2.1 Famille `F01` — Tir normal de plante (`PistoSigma`, `CactusTungTung`, `TournesolSkibidi`, `NoixGigaChad`)
- **Agent A (`7.96/10` `PASS`) vs Agent B (`9.10/10` `PASS` — RETENUE) :** A corrige les textures (`FB_MuzzleStar_4x4`, `TR_CleanStreak`, `FB_PeaPop_4x4`) mais B ajoute des aiguilles directionnelles `VelocityParallel` `SP_ShardDiamond` (cône `22°`) et le flash comic `SP_ShockStarburst` à l'impact, rendant le tir nerveux à `800×360` tout en gardant **`0 ShockRing`** sur `"H"` et **`0` secousse caméra**.
- **Timing (secondes) :** Anticipation `0.000→0.055 s` (compression `Motor6D.C0`) → Libération `0.055→0.200 s` (`CoreFlash` `0.10 s`, `FB_MuzzleStar_4x4` `0.11..0.15 s`, `SP_ShardDiamond` `0.09..0.15 s`, `Trail` `0.17 s`, suivi `Hat` `+0.035 s`) → Impact `0.000→0.280 s` (`CoreFlash` `0.15 s` + `SP_ShockStarburst` `0.11 s` + `FB_PeaPop_4x4` + `SP_ShardDiamond`) → Retour au calme `0.280→0.400 s` (`Motor6D.C0 = Idle` à `0.395 s`).
- **Couleurs :** `PistoSigma` `#FFFFFF`/`#5AFF50`, `CactusTungTung` `#FFF5C8`/`#FFD73C`, `TournesolSkibidi` `#FFF8B4`/`#FFD741`, `NoixGigaChad` `#FFE5C4`/`#AF8255`.
- **Sons recommandés (`AudioConfig`) :** `Shoot_Pea`, `Shoot_DoubleSnap`, `Shoot_Sun`, `Plant_TankFlex`, `Impact_Hit`.
- **Paramètres & Budgets (`Élevé` / `Léger`) :** `FB_MuzzleStar_4x4` (`Emit 2/1`, `0.72->1.28`), `SP_ShardDiamond` (`Emit 3 muzzle + 4 impact` / `1 + 2`), `TR_CleanStreak` (`Lifetime 0.17/0.13 s`, `Width 1.0->0` / `0.9->0`), `FB_PeaPop_4x4` (`Emit 2/1`, `1.05->1.90`), `SP_ShockStarburst` (`Emit 1/1`, `0.95->1.45->0`), `0` shake, `0` anneau sol, `0` occlusion HUD.

### 2.2 Famille `F02` — Tir spécial / explosif / zone (`14/14` sous-cas — Agent B `_v2`/`_v3` RETENUE)

| # | Sous-cas (`A` vs `B`) | Timings (`Antic / Vol-Imp / Calme`) | Couleurs Hex | Textures (`Élevé` / `Léger`) | Paramètres Roblox & Audio |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **2.1** | **Feu (`Bomba "X"`)** <br> A `8.00` vs **B `9.04`** | `0.074 s` / cloche `0.45 s` + impact `0.38 s` / **`0.40 s`** | `#FFF0A8` / `#FF6928` / `#FFD859` | `FB_CartoonFireBlast_4x4` (`1024`, `4/2`), `FB_ShockRingCartoon_4x4` (`1/1`), `SP_ShardDiamond` (`6/3`), `SP_ShockStarburst` (`1/1`) | `arcHeight=5.8 st`, double `ShockRing` `9.0 st`, **`shake=0.28` `Élevé` / `0` `Léger`**. Sons : `Shoot_ThrowWhoosh`, `Bomb_Fuse`, `Bomb_Explode`, `Impact_Fire`. |
| **2.2** | **Gel (`MentheChill`)** <br> A `7.96` vs **B `9.12`** | `0.055 s` / `0.18 + 0.28 s` / **`0.34 s`** | `#FFFFFF` / `#6AE6FF` / `#82F5C8` | `TR_GelTrail` (`0.18/0.14 s`), `FB_IceCristalShatter_4x4` (`3/2`), `SP_CrystalFacet_White` (`4/2`, `IsFrozen` `Rate 6/3`) | Micro-anneau givre (`Transp 0.45->1`) **uniquement** à l'entrée en `IsFrozen`, `0` shake. Sons : `Shoot_MentheChill`, `Impact_Ice`, `Zombie_CryoFreeze`. |
| **2.3** | **Acide (`ChampiAcide`)** <br> A `7.80` vs **B `8.84`** | `0.074 s` / `0.28 + 0.38 s` / **`0.42 s`** | `#F5FFAA` / `#A5FF37` | `TR_AcidTrail` (`0.20/0.16 s`), `FB_AcidToxicBubble_4x4` (`3/2`), `FB_ShockRingCartoon_4x4` (`1/1`) | Flaque translucide (`0.56->1`, `0.38 s`, `4.4 st`) + gouttelettes gravitaires (`-12 Y`), `0` opaque. Sons : `Shoot_AcidBubble`, `Impact_Acid`. |
| **2.4** | **Toxique (`_v3`)** <br> A `7.72` vs **B `8.80`** | `0.055 s` / `0.24 + 0.34 s` / **`0.38 s`** | `#EBFFC3` / `#AEFF4E` / `#AE44E2` | `FB_AcidToxicBubble_4x4` (`4/2`, `Transp 0.45->1`), `TR_AcidTrail` (`0.18/0.14 s`), `FB_ShockRingCartoon_4x4` (`0.58->1`), `FB_HealLeafCross_4x4` (**`BioToxique` soin uniquement**) | Séparation stricte `Toxique` pur (anti-soin `4.0 s`, `0` brouillard) vs `BioToxique`. Sons : `Impact_Acid`, `Shoot_RafflesiaToxique`, `Plant_Fertilize`. |
| **2.5** | **Aimant (`Orchidee`)** <br> A `7.76` vs **B `9.10`** | `0.060 s` / `0.24 + 0.28 s` / **`0.34 s`** | `#FFE1FF` / `#EE48B2` / `#78EBFF` | `TR_BeamTexture` (`0.26->0.02`), `FB_MagnetGlitchArc_4x4` (`4/2`), `IC_ShieldBreak` (`UIScale <= 1.25`) | Double `Beam` sinusoïdal (`CurveSize ±1.4`, `TextureSpeed = -4.0` vers `Orb_Top`). Sons : `Shoot_OrchideeAimant`, `Orb_Magnet`, `Impact_Brainrot`. |
| **2.6** | **Cristal (`AimantCristal`)** <br> A `7.56` vs **B `8.86`** | `0.055 s` / `0.22 + 0.28 s` / **`0.35 s`** | `#FFFFFF` / `#84E8FF` / `#B296FF` | `TR_BeamTexture` (`0.24->0.10`), `SP_PrismaticGlint` (`2/1`), `SP_CrystalFacet_Prism` (`3/1`) | Ricochet anguleux (`<= 10 st`) entre 2 zombies, distinct de `Lotus`. Sons : `Shoot_LotusCristal`, `Impact_Ice`. |
| **2.7** | **Sonic (`Ananas` & `Oignon`)** <br> A `7.56` vs **B `8.94`** | `0.075 s` / `0.34 + 0.30 s` / **`0.40 s`** | Or `#FFC426`/`#4EEAFF` ; Oignon `#E4AEF5`/`#91E1FF` | `FB_SonicPulseRing_4x4` (`3/2`), `TR_SonicRibbon` (`0.55->0.05`, `Speed 4.0`), `SP_WaterDroplet_Clean` (`5/2` Oignon) | Triple arc `Beam` 3 lignes (`AnanasBass`) + sous-profil lavande dédié (`OignonPleureur`). Sons : `Shoot_AnanasBass`, `Shoot_OignonPleureur`, `Impact_Brainrot`. |
| **2.8** | **Popcorn (`AoE`)** <br> A `7.64` vs **B `8.72`** | `0.055 s` / `0.22 + 0.30 s` / **`0.36 s`** | `#FFFCDB` / `#FFCE34` / `#FF6928` | `FB_PopcornBurst_4x4` (`5/2`), `FB_ShockRingCartoon_4x4` (`1/1`), `SP_ShockStarburst` (`1/1`) | Rayon `4.5 st`, `stun = 1.5 s`, flocons gravitaires (`-14 Y`), **`0` shake**. Sons : `Bomb_Explode`, `Impact_Fire`. |
| **2.9** | **Rafflésia (`_v3`)** <br> A `7.54` vs **B `8.76`** | `0.060 s` / `0.32 + 0.35 s` / **`0.38 s`** | `#EBFFC3` / `#AEFF4E` / `#AE44E2` | `FB_AcidToxicBubble_4x4` (`4/2`, `0.46->1`), `TR_AcidTrail` (`0.18/0.14 s`), `FB_ShockRingCartoon_4x4` (`0.58->1`) | Cône `+X` `28°` de bulles + `3` filets `TR_AcidTrail`, **`0` triangle opaque**. Sons : `Shoot_RafflesiaToxique`, `Impact_Acid`. |
| **2.10** | **Lotus (`_v2`)** <br> A `7.50` vs **B `8.86`** | `0.055 s` / `0.24 + 0.42 s` / **`0.45 s`** | `#E0F8FF` / `#84E8FF` / `#B296FF` | `SP_PrismaticGlint` (`3/1` lévitants), `FB_IceCristalShatter_4x4` (`3/2`), `TR_GelTrail` | Anneau hexagonal pétales (`7.5 st`, `Transp 0.58->1`), `+20% ZONE` (`UIScale <= 1.25`). Sons : `Shoot_LotusCristal`, `Plant_Fertilize`, `Impact_Ice`. |
| **2.11** | **Piment (`_v2`)** <br> A `7.46` vs **B `8.84`** | `0.055 s` / `0.16 + 0.26 s` / **`0.36 s`** | `#FFF0AF` / `#FF3E2E` / `#FFD428` | `FB_CartoonFireBlast_4x4` (`Rate 8/3`), `TR_CleanStreak` (`0.15/0.12 s`), `SP_ShardDiamond` (`3/1`) | `4` anneaux cardinaux `N/S/E/O` (`Transp 0.64->1`) + tag `+25% NSEO`. Sons : `Shoot_PimentTurbo`, `Bomb_Fuse`, `Impact_Fire`. |
| **2.12** | **BambouSniper** <br> A `7.90` vs **B `9.00`** | `0.055 s` / `0.16 + 0.22 s` / **`0.28 s`** | `#E6FCFF` / `#44E8FF` / `#48B85C` | `TR_BeamTexture` (`0.16->0.06`, `0.16/0.13 s`), `SP_ShardDiamond` (`4/2`), `FB_MuzzleStar_4x4` (`1/1`) | Laser serré (`speed 82`, `pierce=2`) avec éclats à chaque traversée. Sons : `Shoot_BambouSniper`, `Impact_Crit`. |
| **2.13** | **Maïs Popcorn (`_v2`)** <br> A `7.62` vs **B `8.74`** | `0.055 s` / `0.24 + 0.30 s` / **`0.36 s`** | `#FFFCD7` / `#FFCE34` / `#FF6928` | `FB_PopcornBurst_4x4` (`5/2`), `FB_PeaPop_4x4` (`2/1` tirs 1..3), `SP_ShockStarburst`, `FB_ShockRingCartoon_4x4`, `TR_CleanStreak` (`1.25×`) | Rythme `4` tirs (`CHARGE 1/3..3/3`), tir 4 `1.25×` + `3` étoiles stun (`1.5 s`, immunité `3.2 s`). Sons : `Shoot_MaisPopcorn`, `Bomb_Explode`, `Impact_Fire`. |
| **2.14** | **Dionée (`_v2`)** <br> A `7.64` vs **B `8.90`** | `0.075 s` / `0.14 + 0.26 s` (mâche `4.5 s`) / **`0.34 s`** | `#FF82A0` / `#EB4480` / `#A5FF37` | **`SP_ChompBiteArc` (`emitCount=1` strict, horizontal `+X`)**, `SP_ShardDiamond` (`4/2`), `SP_ShockStarburst` (`1/1`) | Tween squash fermeture `0.14 s` + `4` crocs `#A5FF37` + `MASTICATION 4.5s`. Sons : `Shoot_DioneeCroqueuse`, `Impact_Crit`. |

### 2.3 Famille `F03` — Zombie touché (`H`, `Crit`, `S`, `ChefMetal`, `Miroir`, `Fumee`)
- **Agent A (`8.44/10`) vs Agent B (`9.24/10` — RETENUE) :** B différencie nettement les 6 impacts tout en respectant **`0 Highlight`** et **`0` lerp vers `(1,1,1)`**.
- **Timing :** Impact immédiat `0.000→0.075 s` (flash `SurfaceAppearance.Color:Lerp(tint, 0.62)`, `SP_ShockStarburst`, flinch additif `Bone.Transform`) → Dissipation `0.075→0.280 s` (restauration couleur exacte à `0.075 s` protégée `Destroying`, fin flinch à `0.18 s`, éclats `Drag 4.5`) → Retour au calme `0.280→0.420 s`.
- **Couleurs & Détails :** `Normal` `#FF695A`, `Crit` `#FFD755` / `#FF5FEB`, `Shield` `#5FE1FF`, `Miroir` `#A4F4FF`, `Fumee` `#A896D2` (`Transparency >= 0.56`). `"S"` bloqué = arc frontal `FB_ShockRingCartoon_4x4` + `SP_ShardDiamond` ; `"S"` brisé = `8/4` `SP_CrystalFacet_White` + `FB_IceCristalShatter_4x4` + `IC_ShieldBreak`.
- **Correctif V2 `(a)` intégré :** Popups `BillboardGui` monde prioritaires (`IC_CritStarBadge`, `IC_ShieldBreak`) bornés à **`UIScale <= 1.25`** (`0.45 -> 1.25 -> 1.0`, `22×22 px` `Élevé` / `18×18 px` `Léger`, pool `28 / 14`).
- **Sons :** `Impact_Hit`, `Impact_Crit`, `Impact_ShieldBlock`, `Zombie_ChefMetalClang`, `Zombie_MiroirSparkle`, `Zombie_FumeePoof`.

### 2.4 Famille `F04` — Zombie mort (`Standard D`, `ZombieTresor`, `ZombieBarilTox`, `ZombieGigogne`)
- **Agent A (`8.32/10`) vs Agent B (`9.22/10` — RETENUE) :** Vanquish GW2 cartoon sans gore avec libération rapide du champ de tir.
- **Timing :** Pop initial `0.000→0.220 s` (`ZDeath` + `FB_ShockRingCartoon_4x4` + `SP_ShockStarburst`) → Gerbe & tag `"KO!"` sans emoji `0.020→0.360 s` (`FB_PeaPop_4x4` `6/3`, `IC_CashSpark` `8/4` + `SP_PrismaticGlint` sur `ZombieTresor`, `FB_AcidToxicBubble_4x4` `6/3` sur `BarilTox` dédupliqué, `FB_PopcornBurst_4x4` `5/2` + vecteurs G/D sur `Gigogne`) → Shrink-pop `0.620→0.800 s` (`0.18 s`, rebond `1.14× -> 0.05×`) → Retour au calme `0.850 s`.
- **Correctif V2 `(a)` :** `UIScale <= 1.25` sur popups `"KO!"` / `"+$"`. **`0 Highlight`**.
- **Sons :** `Zombie_Death`, `UI_CapsuleRare`, `Zombie_BarilToxSplash`, `Zombie_GigognePop`.

### 2.5 Famille `F05` — Boss & Mini-Boss (`ZombieBoss` & `ZombieTitanChantier`)
- **Agent A (`6.50/10` `VETO`) vs Agent B `_v2` (`9.18/10` `PASS` — SEULE ÉLIGIBLE & RETENUE) :** A est vetoée faute de télégraphe sol Titan (`1.0 s`).
- **Timing :** Télégraphe Titan `-1.000→0.000 s` (`TitanWarningZone` `2` cases `16×0.06×6 st`, `Transparency 0.68..0.82`, nettoyage `Trove` si mort en charge) / levée `BossStomp` `0.38 s` → Impact majeur `0.000→0.550 s` (`BossArrivalBeam` `TR_BeamTexture` `0.42 s`, double `ShockRing` + `FB_ShockRingCartoon_4x4`, `BossShockBeam`, gravats `SP_ShardDiamond` `5/2` `Accel (0,-24,0)`, `FB_CartoonFireBlast_4x4` `6/3` + `SP_PrismaticGlint` `6/3` sur `BossDeath`, vignette bordure pourpre/ambre `0.18 s` `Transparency >= 0.76` `Élevé` / `>= 0.86` `Léger`, shake `0.38–0.40` `Élevé` / **`0` `Léger`**) → Stun plante `0.240→2.240 s` (`3` étoiles + `IC_CritStarBadge` `UIScale <= 1.25` sur `ETOURDIE!`) → Retour au calme `<= 2.240 s`.
- **Sons :** `Boss_Arrival`, `Boss_Attack`, `Boss_Stomp`, `Boss_Stun`, `Boss_Death`, `Zombie_TitanChantierSlam`.

### 2.6 Famille `F06` — Herbe criarde arrachée (`10/10` herbes synchronisées)
- **Agent A (`7.56/10`) vs Agent B `_v2` (`9.06/10` — RETENUE) :** Divise par 2 la saturation billboards mobile (`2` fusionnés avec `IC_ScreamBurst` `26×26 / 22×22 px`) tout en conservant `0 Highlight` et restauration stricte `0.0000 st`.
- **Timing :** Hold anticipation `0.28..0.85 s` (`WeedHoldProgressRing` `2.8->1.1 st` + palier `50 %` à `0.375 s` sur `CramponPousse` `0.75 s`) → Arrachage sol `0.00..0.34 s` (`LocalTransparencyModifier = 1` + `FB_ShockRingCartoon_4x4` `#825C36` + mottes) → Vol squash-stretch `0.00..0.38 s` (vrille `13 rad`, `TR_CleanStreak`/`TR_GelTrail`/`TR_SonicRibbon` en `Élevé`, flip couronne `360°` à `u = 0.45` sur `TruffeRoi` `0.85 s`) → Pop aérien & calme `0.38..1.25 s` (`<= 1.45 s`).
- **10 herbes exactes :** `Paniquille` (`0.28s`, `FB_PeaPop`), `PitiePousse` (`0.30s`, `SP_WaterDroplet_Clean`), `RonflHerbe` (`0.35s`, `FB_FrutigerBubbles_White_4x4` tintable), `RougiPousse` (`0.35s`, `SP_HealingLeaf`), `RigolHerbe` (`0.40s`, `SP_ShockStarburst`), `RonceRage` (`0.55s`, `SP_ShardDiamond`), `CramponPousse` (`0.75s`, `Plant_Uproot`), `ChocRacine` (`0.55s`, `FB_MagnetGlitchArc_4x4`), `DivaFleur` (`0.60s`, `FB_SonicPulseRing_4x4`), `TruffeRoi` (`0.85s`, `SP_PrismaticGlint`).

### 2.7 Famille `F07` — Récompenses (`BrainCash`, `GoldenHarvest ×2`, Orbes `⚙️`, `LootCapsule`)
- **Agent A (`7.80/10`) vs Agent B `_v2` (`9.12/10` — RETENUE) :**
  - Pop `0.00..0.24 s` (`CoreFlash` + mini-anneau décollage `0.18 s` `Élevé`) → Vol aimanté `0.00..0.58 s` (arc `2.20 st`, double anneau gyroscopique cyan `+6.0 / -8.5 rad/s` + `TR_BeamTexture` sur `⚙️`, `TR_CleanStreak` sur `BrainCash`) → Arrivée HUD `isOwner == true` strict (`UIScale` en cache + debounce `0.24 s` **`<= 1.26×`** + `IC_CashSpark` `20×20` + `3` `SP_PrismaticGlint`) → `LootCapsule` `0.00..2.50 s` (faisceau fin translucide `TR_BeamTexture` **`Width0 = 1.90 -> Width1 = 0.65`, `H = 22 st`, `Transparency 0.28 -> 0.85 -> 1.0` dès `35 %`** + `6/3` `SP_PrismaticGlint`, `0` occultation zombie, `0` VFX `Highlight`).
- **Sons :** `Orb_Magnet`, `Orb_Collect`, `Organ_Collect`, `UI_CapsuleRare`.

### 2.8 Famille `F08` — Labo 3D (`OrganViewportPreview` & `LabFusion` Monde)
- **Agent A (`7.80/10`) vs Agent B `_v2` (`9.16/10` — RETENUE) :** **`0 ParticleEmitter` strict dans `ViewportFrame`**.
- **Timing :** Vue explosée `0.00..0.06 s` micro-tremble → `0.06..0.38 s` `Back.Out` 6 organes → `0.38..0.58 s` 6 pilules `ExplodedLabel_*` (`0.032 s` stagger, `UIScale 0.62->1.0`) ; Greffe `0.00..1.58 s` (`VFXMesh_ShockRing` cyan/or, cascade `0.04 s`, pulse `GraftBridge_*` double-ton `#27D7FF->#FFD856->tige` `0.26 s`) ; Naissance hybride `0.00..1.16 s` (`12` `VFXMesh_ImpactBurst` `Élevé` / `6` `Léger`, triple anneau ADN) ; `LabFusion` monde `0.00..0.85 s` (`1.05 s` secret : `VFXMesh_DNAHelix`, `TR_BeamTexture` `Élevé`, `FB_ShockRingCartoon_4x4`, `SP_PrismaticGlint`, `FB_JuiceOverdrive_4x4` secret). Nettoyage `Trove` si fermeture `< 0.4 s`.
- **Sons :** `Lab_Open`, `Lab_Explode`, `Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`, `Lab_HybridBirth`.

### 2.9 Famille `F09` — Coup de Jus / Survoltage (`4.0 s`, `"JB"`)
- **Agent A (`7.06/10` `VETO`) vs Agent B `_v2` (`9.20/10` `PASS` — SEULE ÉLIGIBLE & RETENUE) :**
  - **Phase 1 (`100/100`) :** `JuiceBoostBtn` vert + pulse `UIScale <= 1.12×` + `MiniCompass`.
  - **Phase 2 (`0.00..0.35 s`) :** Son existant **`Plant_Fertilize`** (`Juice_Activate` = `[RECOMMANDATION FUTURE NON APPLIQUÉE]`), double onde `FB_ShockRingCartoon_4x4` + `VFXMesh_ShockRing` (`0.85->5.0 st`), burst `FB_JuiceOverdrive_4x4` (`6/3`), rebond `Motor6D.C0` (`0 ScaleTo`, `0 Highlight`).
  - **Phase 3 (`0.35..3.75 s`) :** **`2` anneaux évidés `VFXMesh_ShockRing` inclinés `±18°`** (`+4.2 / -3.6 rad/s`, `1` en `Léger`) + `FB_JuiceOverdrive_4x4` (`Rate 6/3`, **cap parcelle `<= 45/s` `Élevé` / `<= 22/s` `Léger`**, `15` frames actives `0..14`, `empty_frames = [15]`) + projectiles boostés sous **`TR_SonicRibbon`** (`WidthScale 1.25->0`). **Correctif V2 `(d)` :** `Trove` orbital lié obligatoirement à `plantModel.Destroying`.
  - **Phase 4 (`3.75..4.22 s`) :** `Enabled = false` à `3.75 s`, contraction anneaux `0.25 s`, micro-flash clôture `0.14 s` à `4.00 s`, `trove:Destroy()` à `4.22 s` (`0` résidu).

### 2.10 Famille `F10` — Météo (`10`), Catégories (`4`) & Frutiger Aero
- **Agent A (`8.18/10`) vs Agent B `_v2` (`9.02/10` — RETENUE) :** Corrige `Texture = ""` sur les **6 météos locales** (`PluieFrutigerAero`, `PluieOrbes`, `BrouillardViolet`, `SprintZombie`, `BoostSolaire`, `BrainrotOverdrive`) et **4 globales** (`OrageCyberpunk`, `EclipseBrainrot`, `PluieCristal`, `SoleilFrutiger`).
- **Timing :** Annonce `0.00..0.65 s` (`Weather_Alert`, `Amb_Rain`/`Amb_Storm`, `Atmosphere` `0.55 s`) → Régime établi (couche primaire ciel `+20 Y` + bulles Frutiger Aero glossy translucides `Y = 6..18` ancrées à `+12.5` avec `FB_FrutigerBubbles_White_4x4` pour toute bulle tintable, flash `OrageCyberpunk` `<= +0.18` toutes les `3.8 s` coupé en `Léger`, `overlapScale = 0.65` `Élevé` / **`0.55` `Léger`** avant clamp combiné **`<= 34/s` `Élevé` / `<= 15/s` `Léger`**) → Sortie propre `<= 1.60 s` (`Atmosphere` `0.85 s`).
- **Préservation mat-velouté (`4` catégories) :** `BG_BrainrotCore` (`SmoothPlastic`, `0.82`), `BG_FrutigerAero` (`Plastic`, `0.78`), `BG_Cyberpunk` (`Metal`, `0.72`), `BG_Cristal` (`Ice`, `0.74`) — **`Metalness = 0` verrouillé** et `catEm.Enabled = false` en `Léger`.
- **Sons :** `Weather_Alert`, `Amb_Hub`, `Amb_Plot`, `Amb_Rain`, `Amb_Storm` (`Weather_SolarOverdrive` déjà prêt dans `AudioConfig.FutureEvents`).

---

## Section 3 — Captures et planches visuelles

Toutes les textures finales et les 11 planches comparatives (rendues en Blender 5.3 Cycles/Workbench sous angle caméra parcelle `800×360` avec en-têtes neutres `AGENT A` vs `AGENT B`) sont inspectables via les liens suivants :

1. **Planche contact des 34 textures finales :** [TEXTURES_CONTACT_SHEET.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/TEXTURES_CONTACT_SHEET.png) — *Vérification directe : 13 flipbooks `4×4` blancs/irisés sans bleed, 5 traînées seamless `U`, 12 sprites unitaires + variantes `#FFFFFF` (bulle verre cyan glossy, goutte, glint 4 branches, cristal, éclat losange, mâchoire double complète `SP_ChompBiteArc`, starburst, feuille) et 4 badges cartoon cerclés `#1B2536` sans texte.*
2. **`F01` Tir normal :** [planche_F01_tir_normal.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F01_tir_normal.png) — *Comparatif A vs B (`PistoSigma`, `CactusTungTung`), traînée `TR_CleanStreak` effilée, `0` carré blanc, aiguilles `VelocityParallel` et `0 ShockRing` sur `"H"`.*
3. **`F02` (1/2) Éléments (`Feu`, `Gel`, `Acide`, `Toxique _v3`, `Aimant`) :** [planche_F02_elements_feu_gel_acide_tox_aimant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F02_elements_feu_gel_acide_tox_aimant.png) — *Flammes `FB_CartoonFireBlast_4x4` + cœur `#FFF0A8`, cristaux `Gel`, flaque `Acide` translucide, bulles lime/violet `Toxique` `"ANTI-SOIN"` sans brouillard, double arc sinusoïdal `±1.4` `Aimant`.*
4. **`F02` (2/2) Plantes (`Cristal`, `Sonic`, `Popcorn`, `Rafflésia _v3`, `Lotus _v2`, `Piment _v2`, `BambouSniper`, `Maïs Popcorn _v2`, `Dionée _v2`) :** [planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png) — *Ricochet 2 zombies `Cristal`, larmes lavande `OignonPleureur`, éventail `Rafflésia` sans cône opaque, hexagone `+20%` `Lotus`, 4 anneaux `N/S/E/O` `Piment`, double traversée `BambouSniper`, rythme 4 tirs `Maïs Popcorn`, `1` mâchoire horizontale `SP_ChompBiteArc` `Dionée`.*
5. **`F03` Zombie touché :** [planche_F03_zombie_touche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F03_zombie_touche.png) — *6 réactions (`H`, `Crit`, `S` bloqué/brisé, `ChefMetal`, `Miroir`, `Fumee >= 0.56`), badges PNG `IC_CritStarBadge` / `IC_ShieldBreak` nets, `0 Highlight`.*
6. **`F04` Zombie mort :** [planche_F04_zombie_mort.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F04_zombie_mort.png) — *Shrink-pop `0.18 s`, `IC_CashSpark` + `SP_PrismaticGlint` sur `ZombieTresor`, double teinte lime/violet sur `BarilTox`, scission `Gigogne 1->2`.*
7. **`F05` Boss & Mini-Boss :** [planche_F05_boss_miniboss.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F05_boss_miniboss.png) — *Bandeau contrasté `TELEGRAPHE 2 CASES (1.0s)` sur B (`VETO A` visible en barre inférieure faute de télégraphe), colonne d'arrivée, 3 étoiles + `IC_CritStarBadge` sur `ETOURDIE!`, vignette bordure `>= 0.76/0.86` sur cadre `800×360`.*
8. **`F06` Herbe criarde :** [planche_F06_herbe_criarde.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F06_herbe_criarde.png) — *`TruffeRoi` violette en vrille avec couronne dorée `3D` en rotation (`u=0.45`), ruban magenta, `4` `SP_PrismaticGlint`, `2` billboards fusionnés `IC_ScreamBurst`, anneaux contenus côté pelouse.*
9. **`F07` Récompenses :** [planche_F07_recompenses.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F07_recompenses.png) — *Faisceau `LootCapsule` fin translucide (`1.90->0.65`) laissant le zombie à droite 100 % visible, double anneau gyroscopique cyan sur `⚙️`, distinction `BrainCash` / `GoldenHarvest` / `OrganOrb`.*
10. **`F08` Labo 3D :** [planche_F08_labo_3d.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F08_labo_3d.png) — *Cadre GW2 acier-ardoise, `0 ParticleEmitter` en `ViewportFrame`, 6 pilules `ExplodedLabel_*` nettes sans collision à `800×360`, anneaux évidés `VFXMesh_ShockRing`, éclats `VFXMesh_ImpactBurst`, `LabFusion` monde.*
11. **`F09` Coup de Jus (`4.0 s`) :** [planche_F09_coup_de_jus.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F09_coup_de_jus.png) — *`2` anneaux orbitaux inclinés `±18°` par élément (`Neutre`, `Feu`, `Gel`), étoiles/éclairs `FB_JuiceOverdrive_4x4`, traînées `TR_SonicRibbon` sur projectiles boostés, `0 Highlight` (vs A rejetée à gauche).*
12. **`F10` Météo & Frutiger Aero :** [planche_F10_meteo_frutiger_aero.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F10_meteo_frutiger_aero.png) — *Bulles vitrées Frutiger Aero translucides à reflets fenêtre blancs nets (`Y=6..18`), pelouse et plante mat-veloutées préservées (`Roughness 0.72..0.92`, `Metalness = 0`), bordures catégories périphériques.*

---

## Section 4 — Rapports Critique zone par zone, Juge Beauté/Fun et Technique

### 4.1 Cycle Round 1 → Réparations `_v2`/`_v3` → Verdicts Round 2
- **Round 1 :** [CRITIQUE_JUGE_F01_F05.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/CRITIQUE_JUGE_F01_F05.md), [CRITIQUE_JUGE_F06_F10.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/CRITIQUE_JUGE_F06_F10.md), [AUDIT_TECHNIQUE_F01_F10.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/AUDIT_TECHNIQUE_F01_F10.md) ont posé **`13` vetos/réserves** (carrés blancs `F01 A`, brouillard puis invisibilité `Toxique B_v1/v2`, alias `OignonPleureur`, cône plat `Rafflesia`, doublons `Lotus`/`Cristal` et `MaisPopcorn`/`Popcorn`, bug `emitCount=2` `Dionee`, contraste/vignette `F05`, pilier opaque/pulse `1.34×` `F07`, confettis/dôme `F09`, dalles plastiques/`Y=+20`/`SP_PeaCore_White` `F10`, labels `[RETENU]` prématurés et anomalies proto `+8` / `.Texture`).
- **Round 2 (post-réparation `_v2`/`_v3`) :** [CRITIQUE_JUGE_F01_F05_V2.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/CRITIQUE_JUGE_F01_F05_V2.md), [CRITIQUE_JUGE_F06_F10_V2.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/CRITIQUE_JUGE_F06_F10_V2.md) et [AUDIT_TECHNIQUE_F01_F10_V2.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/AUDIT_TECHNIQUE_F01_F10_V2.md) confirment **`0` label `[RETENU]` prématuré**, **`0` texture manquante**, `selene` (`0` erreur) & `stylua --check` (`0` diff) sur `prototypes/*.luau`, `10/10` herbes `GameConfig`, `10/10` météos `GameConfig`, `56/56` clés `AudioConfig` et les verdicts suivants :

| Famille | Moy. A (`/10`) | Moy. B (`/10`) | Juge A (R2) | Juge B (R2) | Audit Tech V2 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **`F01` — Tir normal** | `7.96` | **`9.10`** | `PASS` | `PASS` | `PASS` |
| **`F02` — Tir spécial (`14` cas)** | `7.46–8.00` | **`8.72–9.12`** | `PASS` | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |
| **`F03` — Zombie touché** | `8.44` | **`9.24`** | `PASS` | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |
| **`F04` — Zombie mort** | `8.32` | **`9.22`** | `PASS` | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |
| **`F05` — Boss & Mini-Boss** | `6.50` | **`9.18`** | **`VETO`** | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |
| **`F06` — Herbe criarde** | `7.56` | **`9.06`** | `PASS` | `PASS` | `PASS` |
| **`F07` — Récompenses** | `7.80` | **`9.12`** | `PASS` | `PASS` | `PASS` |
| **`F08` — Labo 3D** | `7.80` | **`9.16`** | `PASS` | `PASS` | `PASS` |
| **`F09` — Coup de Jus `4 s`** | `7.06` | **`9.20`** | **`VETO`** | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |
| **`F10` — Météo & Frutiger** | `8.18` | **`9.02`** | `PASS` | `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** |

---

## Section 5 — Candidates retenues et justifications (+ références Garden Warfare transposées)

Le Coordinateur retient officiellement **`Agent B` (`_v2` / `_v3`) sur `10/10` familles (`F01`–`F10`) et `14/14` sous-cas `F02`** ([DECISIONS_COORDINATEUR.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/rapports_evaluation/DECISIONS_COORDINATEUR.md)). Les principes observés dans [PvZ-Garden-Warfare-references-vfx-Brainrot-Garden/vfx/](file:///c:/Users/steve/Desktop/Roblox/PvZ-Garden-Warfare-references-vfx-Brainrot-Garden/vfx/NOTES-REFERENCES.md) (`32/33` images exploitables inspectées, **zéro copie de personnage, d'UI, de son ou d'asset PvZ**) ont été transposés ainsi :

| Références GW / BfN inspectées | Principe observé | Transposition dans Brainrot Garden (Agent B retenue) |
| :--- | :--- | :--- |
| **`gw1-02`**, **`gw1-03`**, **`gw1-04`**, **`gw1-06`**, **`bfn-01`** | Cœur clair + bord saturé, cône de bouche bref, traînée fuselée, tirs de base compacts ne volant pas la vedette aux explosions. | **`F01` :** `FB_MuzzleStar_4x4` + aiguilles `SP_ShardDiamond` (`22°`), `TR_CleanStreak` effilée, `SP_ShockStarburst`, **`0 ShockRing`** sur `"H"`. |
| **`gw2-01`**, **`gw2-02`**, **`bfn-02`**, **`bfn-03`** | Explosion 3 couches sans fumée grise bloquante, traits de vitesse radiaux, alternance gauche/droite, anneaux de portée translucides au ras du sol. | **`F02.1 Feu` / `F02.11 Piment` / `F02.12 BambouSniper` / `F05` :** `FB_CartoonFireBlast_4x4` + `SP_ShardDiamond` + `FB_ShockRingCartoon_4x4`, alternance `Muzzle_L/R`, télégraphe sol Titan `2` cases (`Transparency >= 0.68`). |
| **`gw1-x1`**, **`gw2-x1`**, **`gw2-x2`**, **`gw2-x3`** | Cristaux bleus facettés au sol et sur cible, éclats losanges nets, arcs électriques/magnétiques lisibles laissant la silhouette visible. | **`F02.2 Gel` / `F02.5 Aimant` / `F02.6 Cristal` / `F03 "S"` / `F10` :** `TR_GelTrail`, `SP_CrystalFacet_White` (bris bouclier & gel), double `Beam` sinusoïdal `±1.4` (`Aimant`), reflets `SP_PrismaticGlint`. |
| **`gw1-13`**, **`bfn-08`**, **`bfn-13`** | Vert acide saturé et gouttes nettes sans brouillard opaque ; souffle directionnel court avant les lignes voisines. | **`F02.3 Acide` / `F02.4 Toxique _v3` / `F02.9 Rafflésia _v3` :** `TR_AcidTrail` + `FB_AcidToxicBubble_4x4` (`Transparency >= 0.45`), cône `+X` `28°` sans polygone opaque, anneau anti-soin lime/violet. |
| **`gw1-05`**, **`gw1-10`**, **`bfn-04`**, **`bfn-05`**, **`bfn-11`** | Pop numérique net sans masquer le Boss, flash corps bref + sursaut, vanquish cartoon joyeux sans gore, faisceaux verticaux de repérage fins. | **`F03` / `F04` / `F05` / `F07` :** Flash `SurfaceAppearance` `0.075 s` (`0 Highlight`), flinch `0.18 s`, shrink-pop `0.18 s`, badges PNG `IC_CritStarBadge`/`IC_ShieldBreak`/`IC_CashSpark`, faisceaux fins `TR_BeamTexture` (`LootCapsule` `1.90->0.65`, `BossArrivalBeam`). |
| **`gw1-07`**, **`gw1-09`**, **`gw2-04`**, **`gw2-05`**, **`gw2-12`**, **`gw2-13`**, **`gw2-14`** | Icônes d'état ultra-lisibles sans texte, rayons dorés solaires, anneaux orbitaux fins autour du personnage boosté / en convergence. | **`F06` / `F07` / `F08` / `F09` :** Badge `IC_ScreamBurst` (`2` billboards fusionnés), arc `2.20 st` + double anneau cyan `⚙️`, anneaux `VFXMesh_ShockRing` en `ViewportFrame` (`0 ParticleEmitter`), **`2` anneaux orbitaux `±18°` + `FB_JuiceOverdrive_4x4`** sur `F09`. |
| **`gw1-08`**, **`gw1-11`**, **`gw1-12`** | Contraste atmosphérique haut et lignes de pluie fines gardant le couloir tactique et le sol 100 % lisibles. | **`F10` :** Pluies fines `SP_WaterDroplet_Clean` (`Squash -0.3`), bulles Frutiger Aero glossy translucides en bande haute `Y=6..18`, sol mat-velouté intact (`0.72..0.92`, `Metalness=0`). |

---

## Section 6 — Candidates rejetées archivées

L'intégralité des éléments écartés est conservée dans **[candidates_rejetees/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/candidates_rejetees/INDEX_CANDIDATES_REJETEES.md)** et **[textures/rejetees/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/rejetees/)** :
1. **Candidates Agent A non retenues (`10` familles + `14` sous-cas `F02`) :** archivées avec paramètres complets dans [REJET_CANDIDATES_A_F01_F10.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/candidates_rejetees/REJET_CANDIDATES_A_F01_F10.md) et [candidates_rejetees.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/candidates_rejetees/candidates_rejetees.json) — incluant les **`2` `VETO` maintenus sur `F05 A`** (`6.50/10`, absence de télégraphe Titan) et **`F09 A`** (`7.06/10`, effet plat sans anneaux orbitaux ni traînée boostée) et les `8` baselines `PASS` (`7.46–8.44/10`) surpassées par `Agent B`.
2. **Itérations Round 1 vetoées (`_v1` / `_v2`) :** archivées dans [REJET_ROUND1_VETOES_F01_F10.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/candidates_rejetees/REJET_ROUND1_VETOES_F01_F10.md) (brouillard `F02.4 B_v1`, cône plat `F02.9`, doublons `F02.10`/`F02.13`, `emitCount=2` `F02.14`, pilier opaque & `1.34×` `F07 B_v1`, confettis/dôme `F09 B_v1`, dalles plastiques & `Y=+20` `F10 B_v1`).
3. **`13` brouillons/sources Nano Banana 3 rejetés (`textures/rejetees/`) :** `rej_FB_FrutigerBubbles_4x4_v1/v2`, `rej_FB_HealLeafCross_4x4_v1`, `rej_FB_JuiceOverdrive_4x4_v1/v2`, `rej_FB_MagnetGlitchArc_4x4_v1`, `rej_SP_CombatSprites_2x2_v1`, `rej_SP_FrutigerAero_2x2_v1`, `rej_TR_AcidTrail_v1`, `rej_TR_CleanStreak_v1/v2`, `rej_TR_SonicRibbon_v1/v2`.

---

## Section 7 — Paramètres prêts à intégrer

Les fichiers prêts à intégrer (avec les **5 correctifs V2** déjà appliqués) se trouvent dans **`parametres_prets_a_integrer/`** :
- **[VFX_PARAMETRES_COMPLETS.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_PARAMETRES_COMPLETS.json)** — Spécification JSON complète (`F01`–`F10`, `14/14` sous-cas `F02`, `10/10` herbes `F06`, `10/10` météos & `4/4` catégories `F10`).
- **[VFX_TABLE_LUAU_PRETE.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/VFX_TABLE_LUAU_PRETE.luau)** — Module `--!strict` commenté en français (`selene` = `0` erreur/warning, `stylua --check` = `0` diff).
- **[RESUME_BUDGETS_ELEVE_LEGER.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/parametres_prets_a_integrer/RESUME_BUDGETS_ELEVE_LEGER.md)** — Tableau comparatif `Élevé` vs `Léger`.

### Récapitulatif des `34` textures finales (`Straight RGBA`, `0` halo magenta, `0` bleed)
- **Flipbooks `4×4` (`13` fichiers dans `textures/finales/flipbooks/`) :** `FB_PeaPop_4x4.png` (`512×512`, `#FFFFFF`), `FB_MuzzleStar_4x4.png` (`512×512`, `#FFFFFF`), `FB_CartoonFireBlast_4x4.png` (`1024×1024`, `#FFFFFF`), `FB_IceCristalShatter_4x4.png` (`512×512`, `#FFFFFF`), `FB_AcidToxicBubble_4x4.png` (`512×512`, `#FFFFFF`), `FB_HealLeafCross_4x4.png` (`512×512`, `#FFFFFF`), `FB_PopcornBurst_4x4.png` (`512×512`, `#FFFFFF`), `FB_SonicPulseRing_4x4.png` (`512×512`, `#FFFFFF`), `FB_MagnetGlitchArc_4x4.png` (`512×512`, `#FFFFFF`), `FB_ShockRingCartoon_4x4.png` (`512×512`, `#FFFFFF`), `FB_JuiceOverdrive_4x4.png` (`1024×1024`, `#FFFFFF`, frames `0..14` actives + `[15]` vide), `FB_FrutigerBubbles_4x4.png` (`512×512`, irisé), `FB_FrutigerBubbles_White_4x4.png` (`512×512`, `#FFFFFF` tintable pour tout émetteur coloré).
- **Traînées & Beams seamless `U` (`5` fichiers dans `textures/finales/trails/`) :** `TR_CleanStreak.png` (`256×256`), `TR_BeamTexture.png` (`512×256`), `TR_AcidTrail.png` (`256×256`), `TR_GelTrail.png` (`256×256`), `TR_SonicRibbon.png` (`256×256`), tous `#FFFFFF` tintables.
- **Sprites unitaires (`12` fichiers dans `textures/finales/sprites/`) :** `SP_FrutigerBubble_Prism.png` + `_White.png` (`512×512`), `SP_WaterDroplet_Clean.png` + `_White.png` (`256×256`), `SP_PrismaticGlint.png` + `_White.png` (`256×256`), `SP_CrystalFacet_Prism.png` + `_White.png` (`256×256`), `SP_ShardDiamond.png` (`256×256`), `SP_ChompBiteArc.png` (`256×256`), `SP_ShockStarburst.png` (`256×256`), `SP_HealingLeaf.png` (`256×256`).
- **Icônes badges (`4` fichiers dans `textures/finales/icons/`) :** `IC_CritStarBadge.png`, `IC_ShieldBreak.png`, `IC_ScreamBurst.png`, `IC_CashSpark.png` (`256×256`, contour `#1B2536`).

---

## Section 8 — Plan d'intégration étape par étape (non appliqué)

Le plan détaillé fichier par fichier est fourni dans **[PLAN_INTEGRATION_FUTUR.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/PLAN_INTEGRATION_FUTUR.md)** :
1. **Étape 1 :** Upload des `34` PNG de `textures/finales/` sur Roblox Open Cloud (`rbxassetid://`).
2. **Étape 2 (`src/shared/`) :** Enregistrement dans `VFXAssets.luau`, unification dans `VFXConfig.luau` (fin de la dérive `SPECIES_VFX_STYLES`), vérification `JuiceConfig.luau`, et recommandation future `Juice_Activate` dans `AudioConfig.luau` (repli actif sur `Plant_Fertilize`).
3. **Étape 3 (`src/client/modules/`) :** Mise à jour de `VFXManager.luau` (suppression `SPECIES_VFX_STYLES`, plafond strict `120/60`, `14` sous-cas `F02`, `F05` Titan télégraphe, `F06` anneau hold + flip couronne `TruffeRoi`, `F07` `LootCapsule` `1.90->0.65`, `F09` `±18°` + `Trove` lié à `plantModel.Destroying`), `VisualFXController.luau` (badges PNG sans emoji, `UIScale <= 1.25` monde / `<= 1.26` HUD, `<= 2` billboards/herbe), `OrganViewportPreview.luau` (`0 ParticleEmitter`, `VFXMesh_ShockRing`/`ImpactBurst`, soudure `GraftBridge_*`) et `WeatherVisuals.luau` (`10` météos, bulles `Y=6..18`, `overlapScale 0.65/0.55`, clamp `<= 34/15`, `Metalness=0`).
4. **Étape 4 (`src/server/`) :** Ajustements mineurs dans `ZombieAbilities.luau` (`ZAnticipate` Titan + déduplication `ZombieBarilTox`) et vérification des attributs `PlantAbilities.luau`, `CombatEngine.luau`, `WeedFarmService.luau`, `WeatherEventService.luau`.
5. **Étape 5 (Validation Studio `Jardin1212`) :** `selene`, `stylua --check`, captures `800×360` `Élevé`/`Léger`, stress 20 parcelles (`>= 59 FPS`, `< 2 Ko/s`), puis `save_place`.

---

## Section 9 — Risques et points à valider par Victoria

1. **Bilan transparent Nano Banana 3 (Quota HTTP 429 & Récupération Déterministe) :**
   - **`19/20`** appels du pack final ont été validés bruts du 1er coup (après `12` brouillons itératifs écartés) ; **`1/20`** (`SP_FrutigerAero_2x2`) a présenté une contamination rose/magenta dans le verre translucide lorsque **Nano Banana 3 a atteint le plafond quota HTTP 429 (`cooldown 3h38m35s` après `32` générations)**.
   - Plutôt que d'attendre, `process_vfx_textures.py` a appliqué une **récupération Straight RGBA déterministe** (despill cyan `#68EEFF`, alpha verre creux `0.22–0.45` / reflets `#FFFFFF` `0.85–1.0`, zéro frange sur `SP_PrismaticGlint`, `magenta_halo_pixels == 0` sur les `34/34` PNG finaux). Le prompt fond noir `#000000` **`SP_FrutigerAero_2x2_v2`** est archivé prêt à re-roller si Victoria souhaite une passe supplémentaire après réinitialisation du quota ([NANO_BANANA_3_PROMPTS.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/prompts/NANO_BANANA_3_PROMPTS.md)).
2. **Pack de référence Garden Warfare (`32/33` images exploitables) :**
   - Le fichier `gw1/gw1-01-plants-vs-zombies-garden-warfare-1-gameplay-e.jpg` (`42 329` octets) est corrompu/illisible dans le pack source ; les **`32` autres références (`gw1`, `gw2`, `bfn`)** ont été inspectées et exploitées.
3. **Recommandation audio `Juice_Activate` (`F09`) :**
   - `AudioConfig.luau` ne contient pas encore `Juice_Activate` (l'effet `"JB"` utilise `Plant_Fertilize`). À valider par Victoria lors de l'étape d'intégration : conserver `Plant_Fertilize` ou générer/uploader un son dédié `Juice_Activate` (`[RECOMMANDATION FUTURE NON APPLIQUÉE]`).
4. **Résolution des warnings techniques V2 & drift historique :**
   - Les 5 warnings de `AUDIT_TECHNIQUE_F01_F10_V2.md` (`UIScale <= 1.25` popups monde, `FB_FrutigerBubbles_White_4x4` tintable + `overlapScale = 0.55` `Léger`, `empty_frames = [15]` sur `FB_JuiceOverdrive_4x4`, `Trove` orbital `F09` lié à `plantModel.Destroying`, sync doc) sont **déjà résolus** dans `parametres_prets_a_integrer/`.
   - Points d'attention lors de l'intégration future : supprimer `SPECIES_VFX_STYLES` local dans `VFXManager.luau` (l.153–226), vérifier `Metalness = 0` directement sur les `MaterialVariant` `BG_*` dans Studio (notamment `BG_Cyberpunk` sur `Enum.Material.Metal`), et uploader les `34` textures finales vers Open Cloud avant de brancher `VFXAssets.luau`.

---

## Section 10 — Preuve d'aucune modification du jeu

### 10.1 Vérification SHA-256 contre `BASELINE_SHA256.json`
Commande exécutée après la génération de tous les livrables M4 :
```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\5.3\python\bin\python.exe" "c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau\textures\scripts\verify_sha256_integrity.py" --allow-sibling-prep
```
Sortie exacte observée :
```text
=== VERIFICATION INTEGRITE SHA-256 ===
Baseline file_count     : 19082
Current  file_count     : 19648
Ajoutes (total)         : 566
  dont prep paralleles  : 566
  dont hors prep (jeu)  : 0
Supprimes               : 0
Modifies                : 1
Erreurs copies (25)     : 0
  ! Modifies: ['docs/preparation_sons_beaux/prototypes_audio/qa_report.json']
```
- **Preuve formelle :** **`0` fichier du jeu ajouté, `0` supprimé, `0` fichier du jeu modifié, `25/25` copies dans `copies_travail/` identiques octet-pour-octet**, et `Jardin1212` n'a jamais été ouvert, modifié, sauvé ni publié. *(Note : le seul fichier modifié hors dossier VFX est `docs/preparation_sons_beaux/prototypes_audio/qa_report.json` dans un dossier de préparation parallèle frère déjà présent avant M4 ; `0` impact sur le jeu.)*

### 10.2 Liste des fichiers principaux lus
- **Documentation & chartes :** `docs/CHARTE_JUICE_VFX_ANIMATIONS.md`, `PvZ-Garden-Warfare-references-vfx-Brainrot-Garden/vfx/NOTES-REFERENCES.md`, `PvZ-Garden-Warfare-references-vfx-Brainrot-Garden/vfx/SOURCES.md`
- **Configs & Code (lus via `copies_travail/`) :** `src/shared/VFXConfig.luau`, `src/shared/VFXAssets.luau`, `src/shared/JuiceConfig.luau`, `src/shared/AudioConfig.luau`, `src/shared/GameConfig.luau`, `src/client/modules/VFXManager.luau`, `src/client/modules/VisualFXController.luau`, `src/client/modules/OrganViewportPreview.luau`, `src/client/modules/WeatherVisuals.luau`, `src/server/PlantAbilities.luau`, `src/server/CombatEngine.luau`, `src/server/WeedFarmService.luau`, `src/server/WeatherEventService.luau`, `selene.toml`, `stylua.toml`
- **Artefacts internes `preparation_vfx_beau/` :** `familles/F01..F10.{md,json}`, `prototypes/*.luau`, `textures/TEXTURES_MANIFEST.json`, `textures/TEXTURES_CATALOGUE.md`, `textures/TEXTURES_CONTACT_SHEET.png`, `textures/prompts/NANO_BANANA_3_PROMPTS.{json,md}`, `textures/scripts/{compute_sha256_baseline,process_vfx_textures,verify_sha256_integrity}.py`, `rapports_evaluation/{CRITIQUE_JUGE_F01_F05,CRITIQUE_JUGE_F06_F10,AUDIT_TECHNIQUE_F01_F10}.{md,json}` (Round 1) et `*_V2.{md,json}` (Round 2).

### 10.3 Liste exhaustive des `25` copies créées dans `copies_travail/`
1. `docs/preparation_vfx_beau/copies_travail/default.project.json`
2. `docs/preparation_vfx_beau/copies_travail/docs/CHARTE_JUICE_VFX_ANIMATIONS.md`
3. `docs/preparation_vfx_beau/copies_travail/src/client/GardenClient.client.luau`
4. `docs/preparation_vfx_beau/copies_travail/src/client/modules/HudLayoutController.luau`
5. `docs/preparation_vfx_beau/copies_travail/src/client/modules/MachineUI.luau`
6. `docs/preparation_vfx_beau/copies_travail/src/client/modules/OrganViewportPreview.luau`
7. `docs/preparation_vfx_beau/copies_travail/src/client/modules/PlantAnimationController.luau`
8. `docs/preparation_vfx_beau/copies_travail/src/client/modules/VFXManager.luau`
9. `docs/preparation_vfx_beau/copies_travail/src/client/modules/VisualFXController.luau`
10. `docs/preparation_vfx_beau/copies_travail/src/client/modules/WeatherVisuals.luau`
11. `docs/preparation_vfx_beau/copies_travail/src/client/modules/ZombieAnimationController.luau`
12. `docs/preparation_vfx_beau/copies_travail/src/server/CombatEngine.luau`
13. `docs/preparation_vfx_beau/copies_travail/src/server/PlantAbilities.luau`
14. `docs/preparation_vfx_beau/copies_travail/src/server/StealSeedService.luau`
15. `docs/preparation_vfx_beau/copies_travail/src/server/WeatherEventService.luau`
16. `docs/preparation_vfx_beau/copies_travail/src/server/WeedFarmService.luau`
17. `docs/preparation_vfx_beau/copies_travail/src/server/ZombieAbilities.luau`
18. `docs/preparation_vfx_beau/copies_travail/src/shared/AssetRegistry.luau`
19. `docs/preparation_vfx_beau/copies_travail/src/shared/AudioConfig.luau`
20. `docs/preparation_vfx_beau/copies_travail/src/shared/GameConfig.luau`
21. `docs/preparation_vfx_beau/copies_travail/src/shared/JuiceConfig.luau`
22. `docs/preparation_vfx_beau/copies_travail/src/shared/PlantAssembler.luau`
23. `docs/preparation_vfx_beau/copies_travail/src/shared/Trove.luau`
24. `docs/preparation_vfx_beau/copies_travail/src/shared/VFXAssets.luau`
25. `docs/preparation_vfx_beau/copies_travail/src/shared/VFXConfig.luau`

### 10.4 Inventaire complet des `161` fichiers isolés produits sous `docs/preparation_vfx_beau/`
*(Inventaire exact généré depuis le disque hors cache Python `__pycache__/`)* :
- **Racine & intégrité (`3`) :** `BASELINE_SHA256.json`, `PLAN_INTEGRATION_FUTUR.md`, `RAPPORT_MATIN_VFX_BRAINROT_GARDEN.md`
- **`candidates_rejetees/` (`4`) :** `INDEX_CANDIDATES_REJETEES.md`, `REJET_CANDIDATES_A_F01_F10.md`, `REJET_ROUND1_VETOES_F01_F10.md`, `candidates_rejetees.json`
- **`copies_travail/` (`25`) :** les 25 copies listées au §10.3
- **`familles/` (`20`) :** `F01_tir_normal.{md,json}`, `F02_tir_special_zone.{md,json}`, `F03_zombie_touche.{md,json}`, `F04_zombie_mort.{md,json}`, `F05_boss_miniboss.{md,json}`, `F06_herbe_criarde.{md,json}`, `F07_recompenses.{md,json}`, `F08_labo_3d.{md,json}`, `F09_coup_de_jus.{md,json}`, `F10_meteo_frutiger_aero.{md,json}`
- **`parametres_prets_a_integrer/` (`3`) :** `RESUME_BUDGETS_ELEVE_LEGER.md`, `VFX_PARAMETRES_COMPLETS.json`, `VFX_TABLE_LUAU_PRETE.luau`
- **`planches/` (`13`) :** `planche_F01_tir_normal.png`, `planche_F02_elements_feu_gel_acide_tox_aimant.png`, `planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png`, `planche_F03_zombie_touche.png`, `planche_F04_zombie_mort.png`, `planche_F05_boss_miniboss.png`, `planche_F06_herbe_criarde.png`, `planche_F07_recompenses.png`, `planche_F08_labo_3d.png`, `planche_F09_coup_de_jus.png`, `planche_F10_meteo_frutiger_aero.png`, `scripts_F01_05/render_planches_F01_05.py`, `scripts_F06_10/render_planches_F06_10.py`
- **`prototypes/` (`4`) :** `F01_05_CombatVFXProto.luau`, `F01_05_VFXProfiles.luau`, `F06_10_LabAndWeatherProto.luau`, `F06_10_WorldVFXProto.luau`
- **`rapports_evaluation/` (`14`) :** `AUDIT_TECHNIQUE_F01_F10.{md,json}`, `AUDIT_TECHNIQUE_F01_F10_V2.{md,json}`, `CRITIQUE_JUGE_F01_F05.{md,json}`, `CRITIQUE_JUGE_F01_F05_V2.{md,json}`, `CRITIQUE_JUGE_F06_F10.{md,json}`, `CRITIQUE_JUGE_F06_F10_V2.{md,json}`, `DECISIONS_COORDINATEUR.{md,json}`
- **`textures/` (`75`) :**
  - `TEXTURES_CATALOGUE.md`, `TEXTURES_CONTACT_SHEET.png`, `TEXTURES_MANIFEST.json` (`3`)
  - `prompts/NANO_BANANA_3_PROMPTS.{json,md}` (`2`)
  - `scripts/{compute_sha256_baseline,process_vfx_textures,verify_sha256_integrity}.py` (`3`)
  - `sources/raw_*.png` (`20`)
  - `rejetees/rej_*.png` (`13`)
  - `finales/flipbooks/` (`13`), `finales/trails/` (`5`), `finales/sprites/` (`12`), `finales/icons/` (`4`) (`34`)

### 10.5 Procédure de suppression propre (si besoin)
Pour supprimer intégralement ce dossier préparatoire sans laisser la moindre trace sur le dépôt :
```powershell
Remove-Item -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau" -Recurse -Force
```
