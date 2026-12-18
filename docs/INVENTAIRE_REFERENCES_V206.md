# Inventaire Complet des Images & Documents de Référence — Brainrot Garden (`v206`)

> **Point de départ :** Place `Jardin1212` (`version 206`, non publiée) — Audit de référence avant la passe qualité 3D (M1A).
> **Objectif :** Recenser **100 % des dossiers d'images de référence, concepts, moodboards, planches comparatives, captures de rework/expansion et fiches de variations**, et détailler pour chacun des **56 personnages (`21` plantes + `25` zombies + `10` herbes criardes, plus `4` alias hérités)** ses chemins exacts, son niveau de couverture visuelle et les notes `fiche_variations.md` utiles à la modélisation 3D.

---

## 1. Cartographie Globale des Dossiers de Référence

| Dossier / Pattern | Fichiers totaux | Images / Vidéos | Rôle & Contenu vérifié |
| :--- | :---: | :---: | :--- |
| `docs/concepts/` | 15 | 15 | Concepts direction artistique Zombies Étape 35 (`zombies_step35/`: 10 propositions + 3 fusions A/B/C + 2 planches comparatives) |
| `docs/plans/` | 7 | 0 | Plans directeurs & sous-plans (`PLAN_00` à `PLAN_06`, documents Markdown) |
| `docs/preparation_15_plantes/` | 347 | 330 | Dossier préparation 15 nouvelles plantes (`PLAN_15_NOUVELLES_PLANTES.md`, `PROMPTS_IMAGES_15_PLANTES.md`, 15 sous-dossiers `images/*` complets 22 PNG + `fiche_variations.md`) |
| `docs/preparation_15_zombies/` | 121 | 101 | Dossier préparation 15 nouveaux zombies (`PLAN_15`, `MECANIQUES_15`, `CATALOGUE_ACCESSOIRES`, `PROMPTS_IMAGES_15` + 3 planches comparatives + `ETAT_REPRISE_IMAGES.md` + 15 sous-dossiers `images/*`) |
| `docs/preparation_10_herbes_criardes/` | 77 | 63 | Dossier préparation 10 herbes criardes (`PLAN_10`, `CATALOGUE_PIECES`, `PROMPTS_IMAGES_10` + 3 planches comparatives + `ETAT_REPRISE_IMAGES.md` + 10 sous-dossiers `images/*`) |
| `docs/previews/` | 2778 | 2772 | Rendus & captures de vérification (`rework_3d/`, `expansion_v1/`, `step27_ab/`, `step27_final/`, `step28_ui_assets/`, `step29_*`, `step30_tutorial_ghost/`, `step31_perf_mobile/`, `step34_audio_settings/`, `step35_zombies_3d/`) *(hors `_tmp_*` : 636 médias clés)* |
| `docs/vfx_juice_test/` | 25 | 25 | Test comparatif VFX & Juice Mode A vs B Niveau 4 vs N5 (23 JPG + 2 MP4) |
| `moodboard/` | 8 | 6 | Moodboard DA initial (`MOODBOARD_DA_BRAINROT_GARDEN.{html,pdf}` + 6 JPG) |
| `moodboard_fusion/` | 14 | 12 | Bible DA Fusion (`BIBLE_DA_BRAINROT_GARDEN_FUSION.{html,pdf}` + 12 JPG v1+v2) |
| `moodboard_v2/` | 8 | 6 | Moodboard DA V2 Modulaire (`MOODBOARD_DA_V2_BRAINROT_MODULAIRE.{html,pdf}` + 6 JPG) |
| `blender/refs/` | 2 | 2 | Références crop individuelles Base 6 (`TournesolSkibidi_ref.png`, `PistoSigma_ref.png`) |
| `blender/assets/zombies_v1/ref/` | 4 | 4 | Références Fusion A Zombies Base 10 (`fusion_A_vinyl_chaos_pop.png`, `basique_ref.png`, `cone_ref.png`, `sprinter_ref.png`) |
| `blender/assets/brainrot_v4/review/` | 40 | 37 | Rendus review Blender v4 Base 6 + lineups/hybrides |
| `blender/assets/zombies_v1/review/` | 43 | 43 | Rendus review Blender Fusion A Base 10 (4 vues par zombie + lineup) |
| `docs/ui_ref_*.jpg` | 4 | 4 | `docs/ui_ref_gw2_hud.jpg`, `docs/ui_ref_gw2_labo.jpg`, `docs/ui_ref_organ_lab_badges.jpg`, `docs/ui_ref_pop_arcade_v2.jpg` |

### 1.1 Inventaire Détaillé des Dossiers Transverses

- **`docs/concepts/zombies_step35/` (15 PNG) :**
  - `docs/concepts/zombies_step35/Zombies_10_Proposals_Overview.png`
  - `docs/concepts/zombies_step35/Zombies_Fusion_5_6_9_Compare.png`
  - `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`
  - `docs/concepts/zombies_step35/fusion_B_derp_glitch_toy.png`
  - `docs/concepts/zombies_step35/fusion_C_brainrot_vinyl_deluxe.png`
  - `docs/concepts/zombies_step35/prop_01_streetwear_blockyv4.png`
  - `docs/concepts/zombies_step35/prop_02_skater_urbandecay.png`
  - `docs/concepts/zombies_step35/prop_03_drip_hypebeast.png`
  - `docs/concepts/zombies_step35/prop_04_sigma_mewing_squad.png`
  - `docs/concepts/zombies_step35/prop_05_ohio_glitch_chaos.png`
  - `docs/concepts/zombies_step35/prop_06_cartoon_derp_brainrot.png`
  - `docs/concepts/zombies_step35/prop_07_gw2_tactical_comic.png`
  - `docs/concepts/zombies_step35/prop_08_gw2_scifi_ztech.png`
  - `docs/concepts/zombies_step35/prop_09_vinyl_designer_toy.png`
  - `docs/concepts/zombies_step35/prop_10_cyber_frutiger_neon.png`
- **`docs/plans/` (7 MD) :**
  - `docs/plans/PLAN_00_ARCHIVE_ETAPES_01_26.md`
  - `docs/plans/PLAN_01_PLAYTEST_VIVANT_ETAPES_27_31.md`
  - `docs/plans/PLAN_02_VFX_AUDIO_POLISH_ETAPES_32_34.md`
  - `docs/plans/PLAN_03_USINE_3D_BLENDER_ETAPES_35_40.md`
  - `docs/plans/PLAN_04_SOCIAL_LIVEOPS_LANCEMENT_ETAPES_41_50.md`
  - `docs/plans/PLAN_05_EXPANSION_PLANTES_ZOMBIES_BOUCLE.md`
  - `docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md`
- **`docs/ui_ref_*.jpg` (4 JPG) :**
  - `docs/ui_ref_gw2_hud.jpg`
  - `docs/ui_ref_gw2_labo.jpg`
  - `docs/ui_ref_organ_lab_badges.jpg`
  - `docs/ui_ref_pop_arcade_v2.jpg`
- **`moodboard/` (6 JPG + HTML/PDF) :**
  - `moodboard/images/01_monde_jardin_vs_cimetiere.jpg`
  - `moodboard/images/02_plantes_3d_roster.jpg`
  - `moodboard/images/03_zombies_mutations_3d.jpg`
  - `moodboard/images/04_hub_herbes_machine_adn.jpg`
  - `moodboard/images/05_vfx_elements_mutations.jpg`
  - `moodboard/images/06_ui_hud_da_palette.jpg`
- **`moodboard_v2/` (6 JPG + HTML/PDF) :**
  - `moodboard_v2/images/01_brainrot_max_overdrive.jpg`
  - `moodboard_v2/images/02_anatomie_modulaire_organes.jpg`
  - `moodboard_v2/images/03_categories_01_a_05.jpg`
  - `moodboard_v2/images/04_categories_06_a_10.jpg`
  - `moodboard_v2/images/05_frutiger_aero_biome_focus.jpg`
  - `moodboard_v2/images/06_ui_greffe_organes_categories.jpg`
- **`moodboard_fusion/` (12 JPG + HTML/PDF) :**
  - `moodboard_fusion/images/v1_01_monde_jardin_vs_cimetiere.jpg`
  - `moodboard_fusion/images/v1_02_plantes_3d_roster.jpg`
  - `moodboard_fusion/images/v1_03_zombies_mutations_3d.jpg`
  - `moodboard_fusion/images/v1_04_hub_herbes_machine_adn.jpg`
  - `moodboard_fusion/images/v1_05_vfx_elements_mutations.jpg`
  - `moodboard_fusion/images/v1_06_ui_hud_da_palette.jpg`
  - `moodboard_fusion/images/v2_01_brainrot_max_overdrive.jpg`
  - `moodboard_fusion/images/v2_02_anatomie_modulaire_organes.jpg`
  - `moodboard_fusion/images/v2_03_categories_01_a_05.jpg`
  - `moodboard_fusion/images/v2_04_categories_06_a_10.jpg`
  - `moodboard_fusion/images/v2_05_frutiger_aero_biome_focus.jpg`
  - `moodboard_fusion/images/v2_06_ui_greffe_organes_categories.jpg`
- **`blender/refs/` & `blender/assets/zombies_v1/ref/` :**
  - `blender/refs/PistoSigma_ref.png`
  - `blender/refs/TournesolSkibidi_ref.png`
  - `blender/assets/zombies_v1/ref/basique_ref.png`
  - `blender/assets/zombies_v1/ref/cone_ref.png`
  - `blender/assets/zombies_v1/ref/fusion_A_vinyl_chaos_pop.png`
  - `blender/assets/zombies_v1/ref/sprinter_ref.png`
- **`docs/vfx_juice_test/` (23 JPG + 2 MP4) :**
  - `docs/vfx_juice_test/01_Desktop_HUD_Mode_A.jpg`
  - `docs/vfx_juice_test/02_Desktop_HUD_Mode_B_F8.jpg`
  - `docs/vfx_juice_test/03_Desktop_Garden_20Plants_Mode_B.jpg`
  - `docs/vfx_juice_test/04_Desktop_Combat_Mode_B_Wave4.jpg`
  - `docs/vfx_juice_test/05_Desktop_Boss_Mode_B_Wave5.jpg`
  - `docs/vfx_juice_test/06_Desktop_Boss_Mode_L5_Wave5.jpg`
  - `docs/vfx_juice_test/07_Desktop_Weed_OrganOrb_Mode_B.jpg`
  - `docs/vfx_juice_test/08_Desktop_WeedScream_Mode_L5.jpg`
  - `docs/vfx_juice_test/09_Desktop_WeedScream_Mode_A.jpg`
  - `docs/vfx_juice_test/10_Desktop_WeedScream_Mode_B.jpg`
  - `docs/vfx_juice_test/11_Desktop_Labo_Exploded_Mode_B.jpg`
  - `docs/vfx_juice_test/12_Desktop_Labo_HybridBirth_Mode_B.jpg`
  - `docs/vfx_juice_test/13_Desktop_Labo_Graft_Mode_B.jpg`
  - `docs/vfx_juice_test/14_Desktop_Combat_Mode_A_Close.jpg`
  - `docs/vfx_juice_test/15_Desktop_Combat_Mode_B_Close.jpg`
  - `docs/vfx_juice_test/16_Desktop_Combat_Mode_L5_Close.jpg`
  - `docs/vfx_juice_test/17_Desktop_Combat_BombaX_Mode_B.jpg`
  - `docs/vfx_juice_test/18_Mobile_800x360_HUD_Mode_A.jpg`
  - `docs/vfx_juice_test/19_Mobile_800x360_Labo_Mode_B.jpg`
  - `docs/vfx_juice_test/20_Mobile_800x360_HUD_Mode_B.jpg`
  - `docs/vfx_juice_test/21_Mobile_800x360_Settings_Mode_B.jpg`
  - `docs/vfx_juice_test/22_Mobile_800x360_Combat_OrbBurst_B_Eleve.jpg`
  - `docs/vfx_juice_test/23_Mobile_800x360_Combat_B_Leger.jpg`
  - `docs/vfx_juice_test/Juice_Compare_Boss_B_vs_N5.mp4`
  - `docs/vfx_juice_test/Juice_Compare_Combat_A_B_N5.mp4`
- **`docs/previews/` (sous-dossiers) :**
  - `docs/previews/expansion_v1/` : `260` fichiers principaux (`260` avec caches `_tmp_*`)
  - `docs/previews/quality_pass_v206/` : `8` fichiers principaux (`8` avec caches `_tmp_*`)
  - `docs/previews/rework_3d/` : `289` fichiers principaux (`2425` avec caches `_tmp_*`)
  - `docs/previews/step27_ab/` : `12` fichiers principaux (`12` avec caches `_tmp_*`)
  - `docs/previews/step27_final/` : `12` fichiers principaux (`12` avec caches `_tmp_*`)
  - `docs/previews/step28_ui_assets/` : `3` fichiers principaux (`3` avec caches `_tmp_*`)
  - `docs/previews/step29_gw2_moderne/` : `12` fichiers principaux (`12` avec caches `_tmp_*`)
  - `docs/previews/step29_pop_arcade/` : `10` fichiers principaux (`10` avec caches `_tmp_*`)
  - `docs/previews/step29_ui_brut/` : `11` fichiers principaux (`11` avec caches `_tmp_*`)
  - `docs/previews/step30_tutorial_ghost/` : `7` fichiers principaux (`7` avec caches `_tmp_*`)
  - `docs/previews/step31_perf_mobile/` : `6` fichiers principaux (`6` avec caches `_tmp_*`)
  - `docs/previews/step34_audio_settings/` : `6` fichiers principaux (`6` avec caches `_tmp_*`)
  - `docs/previews/step35_zombies_3d/` : `6` fichiers principaux (`6` avec caches `_tmp_*`)

---

## 2. Synthèse de Couverture des 56 Personnages (+ 4 Alias Hérités)

| Catégorie | Total | Vues Multi-Angles + Explosée + A/B/C complètes | Couverture Partielle (4 angles / concept) | Vue Maître 3/4 Avant uniquement (+ planche comp. / lineup) |
| :--- | :---: | :---: | :---: | :---: |
| **Plantes (Base 6 + Expansion 15)** | **21** | **15** (`01_MentheChill` → `15_DragonfruitOmega`, `22` PNG/plante) | **2** (`TournesolSkibidi`, `PistoSigma` : crop ref + moodboard + rework 4 vues) | **4** (`NoixGigaChad`, `CactusTungTung`, `ChampiAcide`, `BombaBrainrot` : moodboard `02`/`v2_01` + rework 4 vues) |
| **Zombies (Base 10 + Expansion 15)** | **25** | **5** (`01_ZombieInfirmier` → `05_ZombieChefMetal`, `17` PNG/zombie) | **4** (`ZombieBasique`, `ZombieCone`, `ZombieSprinter` crops Fusion A + `06_ZombieBarilTox` `4/17` vues) | **16** (`ZombieBoss`..`ZombieMini` sur `fusion_A` / lineup + `07_ZombieCryo` → `15_ZombieTitanChantier` `1/17` maître + 3 planches) |
| **Herbes Criardes (10 Évoluées)** | **10** | **2** (`01_Paniquille`, `02_PitiePousse`, `19/19` PNG) | **1** (`03_RonflHerbe`, `15/19` PNG : manque `15,16,17,19`) | **7** (`04_RougiPousse` → `10_TruffeRoi`, `1/19` maître + 3 planches comparatives) |
| **Alias Herbes Héritées (compatibilité)** | *(4)* | — | — | **4** (`HerbeHurlante`, `RonceBrainrot`, `MandragoreDoree`, `TruffeSkibidi` : moodboard `04_hub_herbes_machine_adn.jpg` + rework 4 vues) |
| **TOTAL ACTIF** | **56** *(+4)* | **22** | **7** | **27** *(+4 alias)* |

---

## 3. Inventaire Détaillé — Les 21 Plantes

### 3.1 Plantes Base 6 (`v4` / `v4.5` Rework)

Documents généraux : `moodboard/images/02_plantes_3d_roster.jpg`, `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard_v2/images/02_anatomie_modulaire_organes.jpg`, `moodboard_fusion/images/v1_02_plantes_3d_roster.jpg`, `moodboard_fusion/images/v2_01_brainrot_max_overdrive.jpg`, `moodboard_fusion/images/v2_02_anatomie_modulaire_organes.jpg`, `docs/REWORK_3D_MASTER_REPORT.md`.

#### P01. `TournesolSkibidi` (Base 6 (`v4.5`))
- **Couverture :** Partielle (Crop ref dédié + Moodboard v1/v2 + Rework 4 vues + GIFs)
- **Références concept :** `blender/refs/TournesolSkibidi_ref.png`, `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/brainrot_v4/review/tournesol_v4/ts4_3q.png`
  - `blender/assets/brainrot_v4/review/tournesol_v4/ts4_back.png`
  - `blender/assets/brainrot_v4/review/tournesol_v4/ts4_front.png`
  - `blender/assets/brainrot_v4/review/tournesol_v4/ts4_side.png`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_3q.png`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_4views.png`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_LiveGame.jpg`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_BEFORE_3q.png`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_BEFORE_4views.png`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_harvest.gif`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_hit.gif`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_anim_idle.gif`
  - `docs/previews/rework_3d/01_TournesolSkibidi/TournesolSkibidi_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_TournesolSkibidi.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

#### P02. `PistoSigma` (Base 6 (`v4.5`))
- **Couverture :** Partielle (Crop ref dédié + Moodboard v1/v2 + Rework 4 vues + GIFs)
- **Références concept :** `blender/refs/PistoSigma_ref.png`, `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/brainrot_v4/review/pistosigma_v4/ps4_3q.png`
  - `blender/assets/brainrot_v4/review/pistosigma_v4/ps4_back.png`
  - `blender/assets/brainrot_v4/review/pistosigma_v4/ps4_front.png`
  - `blender/assets/brainrot_v4/review/pistosigma_v4/ps4_side.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_3q.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_4views.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_BEFORE_3q.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_BEFORE_4views.png`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_hit.gif`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_idle.gif`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_anim_shoot.gif`
  - `docs/previews/rework_3d/02_PistoSigma/PistoSigma_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_PistoSigma.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

#### P03. `NoixGigaChad` (Base 6 (`v4.5`))
- **Couverture :** Lineup / Moodboard v1/v2 uniquement (+ Rework 4 vues + GIFs)
- **Références concept :** `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/brainrot_v4/review/noix_v4/nx4_3q.png`
  - `blender/assets/brainrot_v4/review/noix_v4/nx4_back.png`
  - `blender/assets/brainrot_v4/review/noix_v4/nx4_front.png`
  - `blender/assets/brainrot_v4/review/noix_v4/nx4_side.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_3q.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_4views.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_BEFORE_3q.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_BEFORE_4views.png`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_flex.gif`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_hit.gif`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_anim_idle.gif`
  - `docs/previews/rework_3d/03_NoixGigaChad/NoixGigaChad_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_NoixGigaChad.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

#### P04. `CactusTungTung` (Base 6 (`v4.5`))
- **Couverture :** Lineup / Moodboard v1/v2 uniquement (+ Rework 4 vues + GIFs)
- **Références concept :** `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`20` fichiers) :**
  - `blender/assets/brainrot_v4/review/cactus_v4/cac4_3q.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cac4_back.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cac4_front.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cac4_side.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cc4_3q.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cc4_back.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cc4_front.png`
  - `blender/assets/brainrot_v4/review/cactus_v4/cc4_side.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_3q.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_4views.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_BEFORE_3q.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_BEFORE_4views.png`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_hit.gif`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_idle.gif`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_shootl.gif`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_anim_shootr.gif`
  - `docs/previews/rework_3d/04_CactusTungTung/CactusTungTung_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_CactusTungTung.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

#### P05. `ChampiAcide` (Base 6 (`v4.5`))
- **Couverture :** Lineup / Moodboard v1/v2 uniquement (+ Rework 4 vues + GIFs)
- **Références concept :** `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/brainrot_v4/review/champi_v4/ch4_3q.png`
  - `blender/assets/brainrot_v4/review/champi_v4/ch4_back.png`
  - `blender/assets/brainrot_v4/review/champi_v4/ch4_front.png`
  - `blender/assets/brainrot_v4/review/champi_v4/ch4_side.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_3q.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_4views.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_BEFORE_3q.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_BEFORE_4views.png`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_hit.gif`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_idle.gif`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_anim_shoot.gif`
  - `docs/previews/rework_3d/05_ChampiAcide/ChampiAcide_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_ChampiAcide.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

#### P06. `BombaBrainrot` (Base 6 (`v4.5`))
- **Couverture :** Lineup / Moodboard v1/v2 uniquement (+ Rework 4 vues + GIFs)
- **Références concept :** `moodboard_v2/images/01_brainrot_max_overdrive.jpg`, `moodboard/images/02_plantes_3d_roster.jpg`
- **Rendus v4 / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/brainrot_v4/review/bomba_v4/bb4_3q.png`
  - `blender/assets/brainrot_v4/review/bomba_v4/bb4_back.png`
  - `blender/assets/brainrot_v4/review/bomba_v4/bb4_front.png`
  - `blender/assets/brainrot_v4/review/bomba_v4/bb4_side.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_3q.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_4views.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_BEFORE_3q.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_BEFORE_4views.png`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_hit.gif`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_idle.gif`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_anim_shoot.gif`
  - `docs/previews/rework_3d/06_BombaBrainrot/BombaBrainrot_turntable.gif`
- **Portrait UI v206 :** `assets/ui_v1/lot3_portraits/Portrait_BombaBrainrot.png`
- **Notes fiche / Rework :** Pas de `fiche_variations.md` dédiée (modèle Base 6 historique) ; voir fiche détaillée dans `docs/REWORK_3D_MASTER_REPORT.md` + captures `step27_final/` (`Blender_6Species_ContactSheet.png`).

### 3.2 Nouvelles Plantes Expansion (`01_MentheChill` → `15_DragonfruitOmega`)

Documents généraux : `docs/preparation_15_plantes/PLAN_15_NOUVELLES_PLANTES.md`, `docs/preparation_15_plantes/PROMPTS_IMAGES_15_PLANTES.md`.

#### `01_MentheChill` (`MentheChill` — Pilote M1)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/01_MentheChill/fiche_variations.md` (`81` lignes)
- **Variation recommandée (fiche) :** **Pour la plante de base du jeu (V1) : Variation A — Menthe Glacier.** C'est la plus lisible sur téléphone : son code couleur bleu glacier + menthe + blanc crie immédiatement « Gel / Ralentissement » et s'intègre naturellement à côté des 6 plantes existantes.
- **Points/défauts notés dans la fiche :**
  - **`vue_profil_gauche.png`** : la silhouette, les proportions et les couleurs sont impeccables, mais **le gobelet glacé a été omis** dans la main gauche sur cet angle précis (alors qu'il est bien présent sur les 8 autres vues : 3/4 avant, face, dos, profil droit, 3/4 arrière, dessus, attaque et vue explosée). Pour la modélisation 3D, il faut bien conserver le gobelet dans la main gauche comme montré sur `vue_profil_droit.png`, `vue_dos.png` et `vue_dessus.png`.
  - **`vue_trois_quarts_arriere.png`** : l'angle est légèrement proche d'une vue de dos (~160° au lieu de 135°), mais reste cohérent et lisible avec le gobelet, la sangle arrière et le volume de la doudoune.
- **Risques & consignes 3D (fiche) :**
  - 1. **Maille tricotée du bonnet, du pompon et de l'écharpe :** ne pas modéliser les brins de laine ni les boules du pompon en 3D (trop lourd pour mobile) — utiliser une forme lisse bien bombée et garder tout le relief tricoté dans la texture peinte (`ColorMap` + `NormalMap`).
  - 2. **Détails fins (fermeture éclair, lacets, paille du gobelet) :** la paille pliée et la tirette de zip sont assez fines sur les images ; en 3D, il faudra les épaissir légèrement (style jouet robuste) et peindre les dents de la fermeture éclair ainsi que les coutures directement sur la texture de la doudoune.
  - 3. **Gobelet semi-transparent & visière prismatique (Variation C) :** sur Roblox mobile, éviter la vraie transparence lourde empilée ; utiliser un gobelet opaque satiné peint (effet dégradé glacé) et un reflet peint/brillant (`Metalness`/`Roughness`) sur le verre du masque pour rester fluide à 60 FPS.
  - 4. **Raccord `Head` (écharpe + 4 feuilles) en greffe hybride :** sur les images, les 4 feuilles dépassent sur les côtés du visage (`Core`) tout en faisant partie du bloc `Head` avec l'écharpe. En 3D, il faudra bien les ancrer légèrement en retrait derrière la ligne des joues pour ne jamais traverser un visage plus large (comme Noix GigaChad ou Citrouille Bunker) lors d'une greffe.
  - 5. **Raccord `Base` (bottes) et `Stem` (doudoune) :** la jonction se fait par deux petites jambes vertes entre les bottes et le bas de la doudoune ; garder les deux chevilles suffisamment centrées et solides dans `Base` (ou un petit bassin court dans `Stem`) pour qu'aucun trou n'apparaisse quand la plante se dandine ou se greffe sur une autre tige.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/01_MentheChill/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/pilote/blender/`) :** `docs/previews/expansion_v1/pilote/blender/MentheChill_3q.png`, `docs/previews/expansion_v1/pilote/blender/MentheChill_4views.png`, `docs/previews/expansion_v1/pilote/blender/MentheChill_anim_shoot.gif`, `docs/previews/expansion_v1/pilote/blender/MentheChill_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/pilote/MentheChill/Portrait_MentheChill.png`

#### `02_AloeDocteur` (`AloeDocteur` — Lot 1)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/02_AloeDocteur/fiche_variations.md` (`84` lignes)
- **Variation recommandée (fiche) :** **En plante principale du jeu (V1) :** **Variation A — Aloe Infirmier**. C'est la plus lisible instantanément en partie (blouse blanche + croix rouge = soin évident), parfaitement dans la famille visuelle des 6 plantes actuelles.
- **Points/défauts notés dans la fiche :**
  - 1. **`variation_B_explosee.png` (détail mineur)** : le stéthoscope apparaît en double (une fois posé sur la collerette `Head` et une seconde fois autour du col de la blouse `Stem`). Cela ne gêne pas la lecture des 6 organes, mais pour la fabrication 3D il faudra n'en modéliser qu'un seul (attaché à `Head` comme sur les Variations A et C).
  - 2. **`vue_trois_quarts_arriere.png` (angle discret)** : l'angle est assez proche de `vue_dos.png` (tourné d'environ 15° au lieu d'un grand 3/4 dos à 45°), même si le volume arrière reste parfaitement lisible et cohérent.
  - 3. **`variation_B_face.png` et `variation_C_face.png` (angle discret)** : l'écart de rotation entre les vues `complete` (3/4 avant léger) et `face` (0°) des Variations B et C est subtil ; les deux vues restent toutefois très propres et fidèles.
  - 4. **Détail de la fiche initiale :** les petites feuilles d'aloe aux chevilles sur `Base` ont été simplifiées en tiges propres entrant dans les sabots, ce qui est finalement un avantage pour garder `Base` solide et propre en greffe hybride.
- **Risques & consignes 3D (fiche) :**
  - **Collerette de feuilles d'aloe (`Head`) :** sur les images, les bords des feuilles ont de petites dents fines. En 3D mobile, il faudra les regrouper en **3 à 4 dents épaisses et arrondies** par feuille (voire peintes en texture) pour ne pas gaspiller des centaines de triangles et éviter les pics qui traversent le réservoir dorsal.
  - **Stéthoscope (`Head`) :** sur `plante_complete.png`, le tube du stéthoscope fait une boucle un peu asymétrique sur la poitrine. En 3D, le simplifier en **un seul collier propre et symétrique** (peu de segments) bien collé au col de `Head` pour éviter qu'il traverse la blouse `Stem` lors des animations Slerp.
  - **Réservoir dorsal (`Stem`) :** les profils montrent bien qu'il dépasse franchement derrière le dos. Attention lors des greffes hybrides à garder le réservoir compact pour qu'il ne traverse pas les grandes collerettes arrière (`Head`) d'autres plantes (comme Rafflésia ou Orchidée).
  - **Effet verre-eau de la Variation C (`Aloe Frutiger Aqua`) :** éviter la vraie transparence coûteuse sur Roblox mobile ; obtenir cet effet avec un **matériau opaque brillant/satiné turquoise** + reflets clairs et bulles peints directement sur la texture (ou `MaterialVariant` verni) et une petite couche émissive discrète sur la croix et le réservoir.
  - **Tissu lin / serviette de la Variation B (`Aloe Spa Zen`) :** reproduire le grain du lin et de la serviette uniquement via la **texture peinte / normal map `512×512`**, jamais en géométrie lourde.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/02_AloeDocteur/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/AloeDocteur_3q.png`, `docs/previews/expansion_v1/lot1/blender/AloeDocteur_4views.png`, `docs/previews/expansion_v1/lot1/blender/AloeDocteur_anim_shoot.gif`, `docs/previews/expansion_v1/lot1/blender/AloeDocteur_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/AloeDocteur/Portrait_AloeDocteur.png`

#### `03_PimentTurbo` (`PimentTurbo` — Lot 1)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/03_PimentTurbo/fiche_variations.md` (`82` lignes)
- **Risques & consignes 3D (fiche) :**
  - 1. **Largeur des deux drapeaux (`Limbs`) :** Sur `vue_dessus.png`, les drapeaux dépassent un peu les côtés du repère de case. En 3D, il faudra garder des mâts courts et des drapeaux compacts (simple plaque courbée épaisse) pour éviter qu'ils ne touchent les plantes des cases voisines (`7,6 × 7,6` studs).
  - 2. **Doubles pots d'échappement dorsaux (`Stem`) :** `vue_dos.png` montre deux paires de tuyaux chromés (4 sorties au total). Pour rester largement sous le budget mobile (`< 4 500` triangles), modéliser chaque tuyau avec des cylindres simples à 6–8 facettes et un coude propre, en vérifiant qu'ils ne traversent pas une grande collerette `Head` lors des greffes hybrides.
  - 3. **Jambes fines et petite queue de piment (`Stem` / `Base`) :** Sur les vues éclatées, la coupure se fait nettement aux chevilles (au-dessus des baskets). En 3D, bien garder des chevilles assez épaisses et centrées et une petite queue de piment compacte à l'arrière pour que le torse `Stem` s'emboîte proprement sur n'importe quelle autre `Base` au Labo.
  - 4. **Visière lumineuse de la Variation C (`Core` vs `Hat`) :** Sur `variation_C_explosee.png`, la visière bleu lumineux fait partie de `Core` (et non de `Hat`). C'est le bon choix à conserver en 3D : ainsi le casque `Hat` reste 100 % compatible avec les visages d'autres plantes sans traverser leurs yeux.
  - 5. **Motifs damiers et flammes (texture uniquement) :** Tous les damiers (casque, veste, baskets, drapeaux) et les flammes de la Variation C doivent être faits en texture peinte (jamais découpés en géométrie 3D) afin d'économiser les triangles tout en gardant des bords ultra-nets.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/03_PimentTurbo/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/PimentTurbo_3q.png`, `docs/previews/expansion_v1/lot1/blender/PimentTurbo_4views.png`, `docs/previews/expansion_v1/lot1/blender/PimentTurbo_anim_shoot.gif`, `docs/previews/expansion_v1/lot1/blender/PimentTurbo_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/PimentTurbo/Portrait_PimentTurbo.png`

#### `04_BambouSniper` (`BambouSniper` — Lot 1)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/04_BambouSniper/fiche_variations.md` (`80` lignes)
- **Variation recommandée (fiche) :** **Version principale conseillée pour le jeu de base : Variation A (Bambou Jade).** C'est la plus naturelle, la plus vite comprise par un nouveau joueur (« c'est un bambou sniper ») et celle qui s'intègre le mieux à côté des 6 plantes actuelles.
- **Points/défauts notés dans la fiche :**
  - **Troisième jambe masquée sur `vue_profil_gauche.png` :** on ne voit que 2 jambes bien écartées sous cet angle (alors que les 3 jambes en trépied sont bien visibles sur toutes les autres vues : face, dos, profil droit, 3/4, dessus, attaque et explosée). En 3D, il faudra bien garder le trépied à 3 pieds répartis à 120°.
  - **Angle de `vue_trois_quarts_arriere.png` proche de `vue_dos.png` :** la plante est peu tournée par rapport au dos strict (~10–15°), même si le volume arrière reste parfaitement clair.
  - **Angles proches sur Variation B :** `variation_B_complete.png` et `variation_B_face.png` sont presque sous le même angle de face ; les couleurs, l'expression calme et les détails restent néanmoins 100 % fidèles.
  - **Intérieur des coupes sur `variation_C_explosee.png` :** la tranche intérieure du bambou coupé reste beige bois clair (joli contraste de bambou laqué noir, mais à assombrir en gris foncé en 3D si l'on veut un effet 100 % sombre).
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/04_BambouSniper/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/BambouSniper_3q.png`, `docs/previews/expansion_v1/lot1/blender/BambouSniper_4views.png`, `docs/previews/expansion_v1/lot1/blender/BambouSniper_anim_shoot.gif`, `docs/previews/expansion_v1/lot1/blender/BambouSniper_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/BambouSniper/Portrait_BambouSniper.png`

#### `05_OignonPleureur` (`OignonPleureur` — Lot 2)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/05_OignonPleureur/fiche_variations.md` (`80` lignes)
- **Variation recommandée (fiche) :** **Pour la plante principale de base :** **Variation A — Oignon Nacré**. C'est la plus naturelle, la plus chaleureuse et celle qui enrichit le mieux la palette globale du jardin (aucune autre plante du roster n'utilise ce duo crème nacré + rose-cuivré + larmes bleu ciel).
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/05_OignonPleureur/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/OignonPleureur_3q.png`, `docs/previews/expansion_v1/lot2/blender/OignonPleureur_4views.png`, `docs/previews/expansion_v1/lot2/blender/OignonPleureur_anim_shoot.gif`, `docs/previews/expansion_v1/lot2/blender/OignonPleureur_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/OignonPleureur/Portrait_OignonPleureur.png`

#### `06_TrefleStonks` (`TrefleStonks` — Lot 1)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/06_TrefleStonks/fiche_variations.md` (`83` lignes)
- **Variation recommandée (fiche) :** **En plante de base du jeu :** **Variation A (Trèfle Banquier)** — c'est la plus immédiate et la plus drôle pour les joueurs (vert trèfle + costume bleu marine + cravate rouge *Stonks* + mallette or = message compris en 1 seconde).
- **Points/défauts notés dans la fiche :**
  - Sur `variation_B_face.png` et `variation_C_face.png`, l'angle est très proche de leurs vues 3/4 `variation_B_complete.png` et `variation_C_complete.png` (la vue `vue_face.png` de Variation A reste la référence stricte 0° pour la modélisation).
  - Sur les 3 vues explosées, le bord d'une feuille supérieure droite de `Head` passe très légèrement derrière la joue gauche de `Core` (~5 % de recouvrement visuel), sans gêner la lecture du point d'attache cyan ni des 6 organes.
  - Sur Variation B (`Trèfle Casino Velours`), la petite flèche du chapeau reste vert vif (comme Variation A) sur le ruban rouge — cela reste très lisible, mais on pourra la passer en doré en 3D si on préfère une harmonie 100 % rouge/or/vert sapin.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/06_TrefleStonks/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/TrefleStonks_3q.png`, `docs/previews/expansion_v1/lot1/blender/TrefleStonks_4views.png`, `docs/previews/expansion_v1/lot1/blender/TrefleStonks_anim_shoot.gif`, `docs/previews/expansion_v1/lot1/blender/TrefleStonks_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/TrefleStonks/Portrait_TrefleStonks.png`

#### `07_DioneeCroqueuse` (`DioneeCroqueuse` — Lot 2)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/07_DioneeCroqueuse/fiche_variations.md` (`82` lignes)
- **Variation recommandée (fiche) :** **Pour la plante de base du jeu :** **Variation A (Dionée Punk)** — c'est la plus lisible immédiatement en « plante carnivore punk », fidèle au rôle Rare / Acide et instantanément cohérente avec le reste du jardin.
- **Risques & consignes 3D (fiche) :**
  - 1. **Relier les 2 côtés de `Head` en une seule pièce :** sur les vues explosées, les 6 feuilles de collerette apparaissent en 2 groupes séparés (gauche et droite). En 3D, les relier par un petit arc discret derrière la nuque (caché derrière `Core`) pour que `Head` reste un seul objet solide centré lors des greffes.
  - 2. **Largeur de la collerette dans la case :** sur `vue_dessus.png`, les pointes extrêmes des feuilles latérales frôlent le bord du carré de case. En 3D, garder la collerette un peu plus compacte ou légèrement rabattue vers l'arrière pour tenir confortablement dans la case (`7,6 × 7,6` studs) sans toucher les plantes voisines.
  - 3. **Garder `Hat` compact (4 pics au sommet) :** ne pas faire descendre la crête jusqu'au milieu de la nuque (comme sur les profils), afin qu'elle se pose proprement au sommet de n'importe quel autre hybride.
  - 4. **Point d'attache unique entre `Base` et `Stem` :** sur les vues explosées, la coupure se fait proprement au niveau des deux chevilles/bottes. En 3D, regrouper les deux bottes dans `Base` avec un seul socle/point de connexion centré entre les jambes pour éviter tout vide si on greffe une tige fine dessus.
  - 5. **Rester léger sur téléphone (`< 4 500` triangles) :** peindre en texture les lacets croisés des bottes, les coutures/fermetures éclair de la veste (variations B et C) et les nervures fines des feuilles ; garder les clous et les 7 dents en formes simples et épaisses.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/07_DioneeCroqueuse/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/DioneeCroqueuse_3q.png`, `docs/previews/expansion_v1/lot2/blender/DioneeCroqueuse_4views.png`, `docs/previews/expansion_v1/lot2/blender/DioneeCroqueuse_anim_shoot.gif`, `docs/previews/expansion_v1/lot2/blender/DioneeCroqueuse_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/DioneeCroqueuse/Portrait_DioneeCroqueuse.png`

#### `08_CitrouilleBunker` (`CitrouilleBunker` — Lot 2)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/08_CitrouilleBunker/fiche_variations.md` (`81` lignes)
- **Points/défauts notés dans la fiche :**
  - 1. **`variation_B_face.png` et `variation_C_face.png` :** léger angle 3/4 avant très proche de leurs vues `complete` respectives (biais fréquent de la génération 2×2). Pour la symétrie frontale stricte à 0°, se baser sur `vue_face.png`.
  - 2. **`variation_C_explosee.png` :** un tout petit départ de queue apparaît au sommet du `Core` en plus de la grande queue sur le `Hat` ; détail mineur à ignorer en 3D (la queue appartient uniquement au `Hat`).
  - 3. **Expression de la Variation B :** le visage garde le même sourire déterminé que la Variation A plutôt qu'une expression plus stoïque/neutre ; en contrepartie, cela permet de réutiliser exactement le même maillage 3D pour `Core` sans variante de géométrie.
- **Risques & consignes 3D (fiche) :**
  - 1. **Rivets et fissures volcaniques en texture uniquement :** ne pas modéliser en 3D les dizaines de rivets métalliques (bottes, ceinture, épaulières, boucliers, casque) ni creuser les fissures de lave (Variation C) — tout peindre dans la texture couleur / normale / émissive pour rester largement sous le budget mobile.
  - 2. **Largeur des boucliers dans la case (`vue_dessus.png`) :** les pointes extérieures des deux demi-boucliers dépassent légèrement du repère carré au sol. En 3D, rapprocher un peu les demi-boucliers du corps (ou les incurver davantage autour des avant-bras) pour tenir à l'aise dans la case `7,6 × 7,6` studs sans toucher les plantes voisines.
  - 3. **Découpe du casque (`Hat`) pour la compatibilité hybride :** sur les rendus, les protège-joues du casque descendent le long du visage `Core`. En 3D modulaire, garder le bas du casque bien dégagé au-dessus du front/tempes (ou suffisamment évasé) pour qu'il ne traverse pas les têtes plus larges d'autres plantes lors des greffes.
  - 4. **Jeu d'articulation épaulières (`Head`) / bras (`Limbs`) :** les grosses épaulières rivetées et les feuilles descendent près du haut des bras. Laisser une petite marge autour des rotules `Stem.Attach_Limbs` afin que les bras et boucliers ne percent pas les épaulières pendant l'animation de frappe (`attaque.png`).
  - 5. **Simplification des feuilles de collerette (`Head`) :** regrouper le feuillage de citrouille derrière le cou en 6 à 8 grosses feuilles épaisses aux bords stylisés (plutôt que des dents fines individuelles) pour garder un maillage propre et léger.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/08_CitrouilleBunker/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/CitrouilleBunker_3q.png`, `docs/previews/expansion_v1/lot2/blender/CitrouilleBunker_4views.png`, `docs/previews/expansion_v1/lot2/blender/CitrouilleBunker_anim_shoot.gif`, `docs/previews/expansion_v1/lot2/blender/CitrouilleBunker_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/CitrouilleBunker/Portrait_CitrouilleBunker.png`

#### `09_OrchideeAimant` (`OrchideeAimant` — Lot 2)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/09_OrchideeAimant/fiche_variations.md` (`72` lignes)
- **Risques & consignes 3D (fiche) :**
  - **Toutes les 22 images PNG exigées** sont présentes, propres, sans texte parasite sur les vues complètes, et assemblées à la même échelle dans `complete_et_explosee.png`, `planche_complete.png` et `planche_variations.png`.
  - **`planche_variations.png` (A / B / C complètes + 3 vues explosées) :** alignement exemplaire au pixel près sur les 3 variations ; les 6 organes (`Hat`, `Head`, `Core`, `Limbs`, `Stem`, `Base`) sont strictement séparés sans chevauchement et sans aucune faute d'étiquette sur A, B et C.
  - **`plante_complete.png` & `complete_et_explosee.png` :** silhouette immédiatement iconique avec le grand aimant en U, le casque bien dégagé au-dessus des yeux, zéro texte parasite et fond `#182433` impeccable.
  - **Turnaround 360° (`vue_face.png`, `vue_dos.png`, `vue_profil_gauche.png`, `vue_profil_droit.png`, `vue_trois_quarts_arriere.png` v2) :** cohérence anatomique à 100 % après la retouche v2 de `vue_trois_quarts_arriere.png` (les 5 pétales couvrent bien l'arrière, l'aimant en U passe bien devant les pétales et les pôles rouge/bleu correspondent sur chaque angle).
  - **`attaque.png` :** pose dynamique très lisible montrant exactement le pouvoir magnétique (éclairs bleu/magenta + boulons/écrous attirés vers les gants aimants sans jamais cacher le personnage).
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/09_OrchideeAimant/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/OrchideeAimant_3q.png`, `docs/previews/expansion_v1/lot2/blender/OrchideeAimant_4views.png`, `docs/previews/expansion_v1/lot2/blender/OrchideeAimant_anim_shoot.gif`, `docs/previews/expansion_v1/lot2/blender/OrchideeAimant_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/OrchideeAimant/Portrait_OrchideeAimant.png`

#### `10_MaisPopcorn` (`MaisPopcorn` — Lot 2)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/10_MaisPopcorn/fiche_variations.md` (`84` lignes)
- **Variation recommandée (fiche) :** **En plante principale de base :** **Variation A (Maïs Cinéma)** — la plus drôle, universelle et lisible en une fraction de seconde.
- **Risques & consignes 3D (fiche) :**
  - 1. **Grains de maïs bombés (`Stem` + `Core`) :** sur les images, chaque grain est en relief. En 3D mobile, utiliser un cylindre conique lisse + texture peinte et relief normal (jamais sculpter des dizaines de grains en géométrie).
  - 2. **Touffe de popcorns (`Hat`) :** simplifier les creux organiques en 5 à 7 grosses boules lobées douces façon nuages arrondis.
  - 3. **Fermeture éclair du gilet (`Stem`) :** remplacer les petites dents fines du zip par une bande lisse contrastée peinte + une simple tirette stylisée.
  - 4. **Jonction `Stem` / `Core` / `Head` :** prévoir une coupe horizontale nette sous le menton, masquée par l'anneau des 4 feuilles vertes épaisses (`Head`, sans anneau de maïs à l'intérieur), pour que toute greffe hybride s'emboîte sans trou.
  - 5. **Encombrement et orientation des mini-canons (`Limbs`) :** rapprocher légèrement les bras et pointer les deux canons droit vers l'avant (`+X`) pour tenir confortablement dans la case `7,6 × 7,6` studs ; les grains et le gros popcorn d'`attaque.png` seront générés en VFX/projectiles côté jeu.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/10_MaisPopcorn/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/MaisPopcorn_3q.png`, `docs/previews/expansion_v1/lot2/blender/MaisPopcorn_4views.png`, `docs/previews/expansion_v1/lot2/blender/MaisPopcorn_anim_shoot.gif`, `docs/previews/expansion_v1/lot2/blender/MaisPopcorn_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/MaisPopcorn/Portrait_MaisPopcorn.png`

#### `11_AnanasBass` (`AnanasBass` — Lot 3)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/11_AnanasBass/fiche_variations.md` (`81` lignes)
- **Risques & consignes 3D (fiche) :**
  - **`planche_complete.png` (cohérence 9/9 exemplaire) :** Chaque angle correspond fidèlement aux autres, y compris le détail malin du dos (`vue_dos.png` et `vue_trois_quarts_arriere.png` à ~140° montrant le port bass-reflex + prise jack audio), la vraie plongée `vue_dessus.png` (la plante tient entièrement dans le carré de case avec de la marge) et `attaque.png` (posture énergique bouche ouverte + 3 anneaux d'onde cyan bien nets qui ne cachent pas la silhouette).
  - **`planche_variations.png` et les 3 vues explosées (`vue_explosee_organes.png`, `variation_B_explosee.png`, `variation_C_explosee.png`) :** Alignement au pixel près entre A, B et C, 6 organes strictement séparés avec raccords pointillés cyan propres et 6 étiquettes exactes sans faute (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`). Zéro texte parasite sur toutes les vues complètes.
  - **`variation_B_face.png` et `variation_C_face.png` :** L'angle reste un léger 3/4 avant proche de `variation_B_complete.png` et `variation_C_complete.png` (les palettes, matériaux et proportions restent 100 % propres et sans texte ; `vue_face.png` fait foi pour la vue frontale symétrique stricte 0°).
  - **Pont arrière de `Head` sur les 3 vues explosées :** Vu de face en éclaté, `Head` montre les deux groupes enceinte + feuilles de part et d'autre de `Core` sans montrer le col de feuilles qui les relie derrière la nuque (ce pont arrière est en revanche très clairement visible sur `vue_dos.png` et `vue_trois_quarts_arriere.png`).
  - 1. **Relief des losanges d'ananas (`Stem`, `Core`, `Limbs`, chevilles) :** Les facettes losanges apparaissent sculptées en 3D sur les rendus. En modélisation Blender, il faudra absolument **utiliser des volumes simples lisses + texture peinte / normal map** (jamais des centaines de losanges en géométrie) pour rester sous le budget mobile.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/11_AnanasBass/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/AnanasBass_3q.png`, `docs/previews/expansion_v1/lot3/blender/AnanasBass_4views.png`, `docs/previews/expansion_v1/lot3/blender/AnanasBass_anim_shoot.gif`, `docs/previews/expansion_v1/lot3/blender/AnanasBass_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/AnanasBass/Portrait_AnanasBass.png`

#### `12_LotusCristal` (`LotusCristal` — Lot 3)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/12_LotusCristal/fiche_variations.md` (`79` lignes)
- **Variation recommandée (fiche) :** **Version de base recommandée pour le jeu :** **Variation A — Lotus Glace** — lecture immédiate de son pouvoir Gel / ralentissement de zone, contraste maximal sur le gazon vert et identité élémentaire limpide au premier regard.
- **Risques & consignes 3D (fiche) :**
  - **`plante_complete.png`**, **`vue_explosee_organes.png`** et **`complete_et_explosee.png`** : rendu studio propre, zéro texte parasite, 6 organes parfaitement séparés avec étiquettes exactes (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`).
  - **`planche_complete.png` (9/9 vues)** : cohérence exemplaire sur tous les angles — face 0° symétrique, dos 180°, vrais profils gauche et droit, vrai 3/4 arrière ~135°, vraie plongée dessus 90° avec repère de case carrée au sol, et `attaque.png` très dynamique (anneaux et éclats de givre autour des deux mains sans cacher le visage ni la silhouette).
  - **`planche_variations.png` (A / B / C complètes + 3 vues explosées)** : les 3 variations sont alignées au pixel près, tant sur les vues complètes que sur les 3 vues explosées 6 organes, avec 6 étiquettes impeccables sur A, B et C.
  - Sur **`vue_trois_quarts_arriere.png`**, la rangée arrière de pétales monte un peu plus haut derrière le crâne que sur `vue_dos.png` (où l'arrière du crâne et le bandeau du diadème sont plus dégagés). En fabrication 3D, on prendra **`vue_dos.png`** comme référence principale pour le dégagement de l'arrière de la tête et **`vue_trois_quarts_arriere.png`** pour le volume global des pétales.
  - Sur **`vue_dessus.png`**, le bout des doigts ouverts frôle l'intérieur du carré de case : l'encombrement reste bien contenu dans la case, mais il faudra éviter d'allonger davantage les bras en 3D.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/12_LotusCristal/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/LotusCristal_3q.png`, `docs/previews/expansion_v1/lot3/blender/LotusCristal_4views.png`, `docs/previews/expansion_v1/lot3/blender/LotusCristal_anim_shoot.gif`, `docs/previews/expansion_v1/lot3/blender/LotusCristal_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/LotusCristal/Portrait_LotusCristal.png`

#### `13_BananeGlissade` (`BananeGlissade` — Lot 3)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/13_BananeGlissade/fiche_variations.md` (`81` lignes)
- **Variation recommandée (fiche) :** **En plante principale du jeu (V1) :** **Variation A — Banane Skate** : la plus immédiate à lire de loin sur le gazon grâce au trio jaune pop / turquoise / corail, et l'expression farceuse correspond à 100 % au gameplay piègeur de la peau de banane.
- **Risques & consignes 3D (fiche) :**
  - **`planche_variations.png` (3×2) :** alignement quasi parfait entre A, B et C aussi bien sur les 3 poses complètes que sur les 3 vues explosées ; les 6 étiquettes (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) et les raccords cyan sont propres et lisibles sans aucun chevauchement.
  - **`planche_complete.png` (3×3 — 9/9 vues) :** cohérence remarquable sur tout le tour à 360° (`vue_face.png`, `vue_dos.png`, `vue_profil_gauche.png`, `vue_profil_droit.png`, vrai `vue_trois_quarts_arriere.png` ~135° nettement distinct du dos, `vue_dessus.png` sur repère de case, `attaque.png` dynamique, `vue_explosee_organes.png`). Zéro texte parasite sur toutes les vues complètes.
  - **`variation_B_face.png` et `variation_C_face.png` :** vraies vues de face strictes à 0° parfaitement alignées avec `vue_face.png`.
  - **Cohérence gauche / droite 100 % exacte :** la peau de banane est toujours dans la main gauche du personnage et le signe *shaka* dans sa main droite sur `vue_face.png`, `vue_dos.png`, `vue_trois_quarts_arriere.png`, `vue_dessus.png` et les deux profils.
  - 1. **Main droite sur les 3 vues explosées :** dans `vue_explosee_organes.png` (et B/C explosées), la main droite (côté gauche de l'image) pointe vers le bas au lieu de garder le signe *shaka* relevé des vues complètes ; le volume du bras reste identique et les deux bras sont correctement nommés `Limbs`.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/13_BananeGlissade/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/BananeGlissade_3q.png`, `docs/previews/expansion_v1/lot3/blender/BananeGlissade_4views.png`, `docs/previews/expansion_v1/lot3/blender/BananeGlissade_anim_shoot.gif`, `docs/previews/expansion_v1/lot3/blender/BananeGlissade_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/BananeGlissade/Portrait_BananeGlissade.png`

#### `14_RafflesiaToxique` (`RafflesiaToxique` — Lot 3)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/14_RafflesiaToxique/fiche_variations.md` (`68` lignes)
- **Points/défauts notés dans la fiche :**
  - 1. **`vue_trois_quarts_arriere.png` :** angle trois-quarts arrière assez doux (~155° plutôt qu'un large 135°), mais bien distinct de `vue_dos.png` (180°) grâce au décalage du diffuseur droit de profil, des bulles de la couronne et des nervures dorsales.
  - 2. **`variation_B_complete.png` :** angle très proche de la vue de face (`0°`), presque symétrique comme `variation_B_face.png`, alors que les Variations A et C sont en vrai 3/4 avant. La cohérence visuelle reste parfaite et `variation_B_face.png` ainsi que `variation_C_face.png` sont de vraies faces strictes `0°`.
  - 3. **`vue_dessus.png` :** vraie plongée verticale 90° sur repère carré de case, qui révèle honnêtement que les 5 grands pétales tiennent bien dans la case, mais que les embouts des 2 bras-diffuseurs dépassent légèrement sur les côtés gauche et droit du repère (point très utile à corriger dès la modélisation 3D).
- **Risques & consignes 3D (fiche) :**
  - 1. **Taches en relief sur les pétales (`Head`), facettes améthyste (Variation C) et picots sur les bras (`Limbs`) :** on compte ~40 à 45 pastilles sur les 5 pétales + une vingtaine de petits picots sur les bras. Les modéliser tous en 3D exploserait le budget mobile. **Solution :** garder des pétales et bras lisses low-poly et peindre les taches, picots et facettes améthyste dans la texture (`ColorMap` + `NormalMap`).
  - 2. **Envergure latérale des 2 bras-diffuseurs (`Limbs`) sur `vue_dessus.png` :** leurs embouts dépassent légèrement le carré de case à gauche et à droite. **Solution :** rapprocher légèrement les bras du corps et orienter davantage les embouts vers l'avant (`+X`) en 3D pour que toute la plante tienne confortablement dans la case `7,6 × 7,6` studs (envergure visée `<= 5,5` studs).
  - 3. **Proximité des 2 pétales inférieurs (`Head`) avec les bras (`Limbs`) et le torse (`Stem`) :** sur les vues de face et de profil, les 2 grands pétales du bas descendent très près du dessus des bras. **Solution :** incliner légèrement la couronne de pétales vers l'arrière et remonter un peu les 2 pétales du bas pour éviter tout croisement avec d'autres bras ou torses en greffe hybride ; conserver le bourrelet circulaire ouvert au centre de `Head` (comme sur la vue explosée) pour accueillir proprement n'importe quel `Core` hybride.
  - 4. **Dégagement de la couronne (`Hat`) devant le pétale supérieur :** sur les vues de profil et de face, `Hat` repose sur le haut du bourrelet central juste devant le pétale supérieur. **Solution :** placer `Head.Attach_Hat` bien dégagé au sommet pour qu'un chapeau hybride plus large (casque, haut-de-forme) ne rentre pas dans le pétale arrière.
  - 5. **Racines sinueuses et bulles multiples (`Base`) :** les 4 racines comportent de petites pointes fines et ~6 bulles autour. **Solution :** simplifier en **4 gros troncs de racines épais bien plats au sol (`Y = 0`)** sans petites pointes fines, accompagnés de 3 ou 4 bulles demi-sphériques simples.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/14_RafflesiaToxique/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/RafflesiaToxique_3q.png`, `docs/previews/expansion_v1/lot3/blender/RafflesiaToxique_4views.png`, `docs/previews/expansion_v1/lot3/blender/RafflesiaToxique_anim_shoot.gif`, `docs/previews/expansion_v1/lot3/blender/RafflesiaToxique_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/RafflesiaToxique/Portrait_RafflesiaToxique.png`

#### `15_DragonfruitOmega` (`DragonfruitOmega` — Lot 3)
- **Couverture :** **Complète (`22/22` PNG)** — vue maître 3/4 avant, face, dos, profil G/D, 3/4 arrière, dessus, attaque, vue explosée 6 organes, `complete_et_explosee`, `planche_complete`, variations A/B/C (`complete`, `face`, `explosee`) et `planche_variations`.
- **Fiche :** `docs/preparation_15_plantes/images/15_DragonfruitOmega/fiche_variations.md` (`76` lignes)
- **Variation recommandée (fiche) :** **Pour la sortie principale du jeu :** **Variation A (Dragonfruit Fuchsia)** — c'est celle qui raconte « fruit du dragon royal » en une demi-seconde même sur petit écran de téléphone, avec une lisibilité parfaite et zéro confusion avec les autres plantes.
- **Points/défauts notés dans la fiche :**
  - 1. **`vue_dessus.png` légèrement inclinée (~75–80° au lieu d'un 90° vertical strict) :** on devine un peu l'avant de la couronne, des yeux et des baskets, mais l'empreinte au sol reste parfaitement centrée à l'intérieur du carré de case avec de la marge autour (y compris les mains ouvertes).
  - 2. **Angles proches sur Variation B :** `variation_B_complete.png` et `variation_B_face.png` sont toutes deux quasi de face (0°), très propres mais peu différenciées en angle (`plante_complete.png` et `vue_face.png` servent de référence d'angle exacte).
  - 3. **Léger écart de sourire sur `variation_C_face.png` :** la bouche y montre un sourire ouvert à dents blanches, alors que `variation_C_complete.png` garde le sourire fermé de champion (les deux restent très expressifs et cohérents).
  - 4. **Petite queue & ailettes de hanches sur les vues explosées :** la petite queue dorsale (bien visible de dos, de profil et en 3/4 arrière) et les deux petites ailettes de hanches sous la ceinture n'apparaissent pas de face sur les 3 vues explosées ; en 3D, les rattacher clairement sous la ceinture (`Stem` ou bassin `Base`) pour garder une jonction propre.
- **Risques & consignes 3D (fiche) :**
  - 1. **Mains à 5 doigts repliés :** trop coûteuses en triangles si chaque doigt est sculpté séparément → simplifier en mains cartoon épaisses (pouce + bloc doigts / 3 doigts) et gérer les sphères d'énergie et le rayon d'`attaque.png` via `VFXManager` (et petites billes simples).
  - 2. **Détails de surface (graines noires, lacets de baskets, quadrillage d'écailles du corps) :** ne jamais les sculpter en volume 3D → tout peindre proprement sur la texture/normal map et réserver le vrai relief 3D aux grosses écailles de la collerette, des épaulières, de la petite queue et des côtés de baskets.
  - 3. **Épaisseur de la crinière dorsale (`Head`) :** `vue_dos.png` montre une quinzaine de pointes superposées → en 3D, simplifier en **7 à 9 grosses écailles épaisses regroupées** en un seul bloc ouvert derrière le cou (incluant les 2 épaulières) pour rester sous 4 500 triangles et ne pas bloquer `Limbs` sur les hybrides.
  - 4. **Regroupement des cornes dans `Hat` :** suivre exactement les vues explosées en reliant la couronne et les 2 cornes en un seul bloc `Hat` (fin arceau commun) plutôt que de les coller aux tempes de `Core`, pour que n'importe quel autre visage puisse porter `Hat` en greffe.
  - 5. **Matériaux de Variation C (`Void Cosmique`) :** reproduire le noir-violet brillant, les pointes cyan-blanc et le prisme or/magenta en matériaux PBR opaques brillants (sans transparence lourde sur téléphone) et confier les éclats lumineux à `VFXManager`.
- **Chemins exacts des `22` images de référence (`docs/preparation_15_plantes/images/15_DragonfruitOmega/`) :**
  - `attaque.png`, `complete_et_explosee.png`, `planche_complete.png`, `planche_variations.png`, `plante_complete.png`, `variation_A_complete.png`, `variation_A_explosee.png`, `variation_A_face.png`, `variation_B_complete.png`, `variation_B_explosee.png`, `variation_B_face.png`, `variation_C_complete.png`, `variation_C_explosee.png`, `variation_C_face.png`, `vue_dessus.png`, `vue_dos.png`, `vue_explosee_organes.png`, `vue_face.png`, `vue_profil_droit.png`, `vue_profil_gauche.png`, `vue_trois_quarts_arriere.png`, `vue_trois_quarts_avant.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/DragonfruitOmega_3q.png`, `docs/previews/expansion_v1/lot3/blender/DragonfruitOmega_4views.png`, `docs/previews/expansion_v1/lot3/blender/DragonfruitOmega_anim_shoot.gif`, `docs/previews/expansion_v1/lot3/blender/DragonfruitOmega_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/DragonfruitOmega/Portrait_DragonfruitOmega.png`

---

## 4. Inventaire Détaillé — Les 25 Zombies

### 4.1 Zombies Base 10 (`v2` Rework Fusion A)

Documents généraux : `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `docs/concepts/zombies_step35/Zombies_10_Proposals_Overview.png`, `docs/concepts/zombies_step35/Zombies_Fusion_5_6_9_Compare.png`, `moodboard/images/03_zombies_mutations_3d.jpg`, `blender/assets/zombies_v1/asset-brief.md`, `docs/REWORK_3D_MASTER_REPORT.md`.

#### Z01. `ZombieBasique` (Base 10 `v2` Fusion A)
- **Couverture :** Partielle (Crop `basique_ref.png` + `fusion_A` + Rework 4 vues + GIFs)
- **Références concept :** `blender/assets/zombies_v1/ref/basique_ref.png`, `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`17` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_basique/ZombieBasique_3q.png`
  - `blender/assets/zombies_v1/review/zombie_basique/ZombieBasique_back.png`
  - `blender/assets/zombies_v1/review/zombie_basique/ZombieBasique_front.png`
  - `blender/assets/zombies_v1/review/zombie_basique/ZombieBasique_side.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_3q.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_4views.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_BEFORE_3q.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_BEFORE_4views.png`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_bite.gif`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_death.gif`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_hit.gif`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_live_walk.gif`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_anim_walk.gif`
  - `docs/previews/rework_3d/07_ZombieBasique/ZombieBasique_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z02. `ZombieCone` (Base 10 `v2` Fusion A)
- **Couverture :** Partielle (Crop `cone_ref.png` + `fusion_A` + Rework 4 vues + GIFs)
- **Références concept :** `blender/assets/zombies_v1/ref/cone_ref.png`, `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`17` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_cone/ZombieCone_3q.png`
  - `blender/assets/zombies_v1/review/zombie_cone/ZombieCone_back.png`
  - `blender/assets/zombies_v1/review/zombie_cone/ZombieCone_front.png`
  - `blender/assets/zombies_v1/review/zombie_cone/ZombieCone_side.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_3q.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_4views.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_BEFORE_3q.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_BEFORE_4views.png`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_bite.gif`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_death.gif`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_hit.gif`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_live_walk.gif`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_anim_walk.gif`
  - `docs/previews/rework_3d/08_ZombieCone/ZombieCone_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z03. `ZombieSprinter` (Base 10 `v2` Fusion A)
- **Couverture :** Partielle (Crop `sprinter_ref.png` + `fusion_A` + Rework 4 vues + GIFs)
- **Références concept :** `blender/assets/zombies_v1/ref/sprinter_ref.png`, `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`18` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_sprinter/ZombieSprinter_3q.png`
  - `blender/assets/zombies_v1/review/zombie_sprinter/ZombieSprinter_back.png`
  - `blender/assets/zombies_v1/review/zombie_sprinter/ZombieSprinter_front.png`
  - `blender/assets/zombies_v1/review/zombie_sprinter/ZombieSprinter_side.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_3q.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_4views.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_BEFORE_3q.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_BEFORE_4views.png`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_bite.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_death.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_hit.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_live_run.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_anim_run.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/ZombieSprinter_turntable.gif`
  - `docs/previews/rework_3d/09_ZombieSprinter/_check_run_frame.png`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z04. `ZombieBoss` (Base 10 `v2` Fusion A)
- **Couverture :** Concept lineup (`fusion_A_vinyl_chaos_pop.png` perso droite + `03_zombies_mutations_3d.jpg` + Rework 4 vues)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`17` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_boss/ZombieBoss_3q.png`
  - `blender/assets/zombies_v1/review/zombie_boss/ZombieBoss_back.png`
  - `blender/assets/zombies_v1/review/zombie_boss/ZombieBoss_front.png`
  - `blender/assets/zombies_v1/review/zombie_boss/ZombieBoss_side.png`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_3q.png`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_4views.png`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_bite.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_bossstomp.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_death.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_hit.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_live_stomp.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_anim_walk.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/ZombieBoss_turntable.gif`
  - `docs/previews/rework_3d/10_ZombieBoss/_check_stomp_frame.png`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z05. `ZombieConeTriple` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_cone_triple/ZombieConeTriple_3q.png`
  - `blender/assets/zombies_v1/review/zombie_cone_triple/ZombieConeTriple_back.png`
  - `blender/assets/zombies_v1/review/zombie_cone_triple/ZombieConeTriple_front.png`
  - `blender/assets/zombies_v1/review/zombie_cone_triple/ZombieConeTriple_side.png`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_3q.png`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_4views.png`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_bite.gif`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_death.gif`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_hit.gif`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_live_walk.gif`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_anim_walk.gif`
  - `docs/previews/rework_3d/11_ZombieConeTriple/ZombieConeTriple_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z06. `ZombieBouclier` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_bouclier/ZombieBouclier_3q.png`
  - `blender/assets/zombies_v1/review/zombie_bouclier/ZombieBouclier_back.png`
  - `blender/assets/zombies_v1/review/zombie_bouclier/ZombieBouclier_front.png`
  - `blender/assets/zombies_v1/review/zombie_bouclier/ZombieBouclier_side.png`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_3q.png`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_4views.png`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_bite.gif`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_death.gif`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_hit.gif`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_live_walk.gif`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_anim_walk.gif`
  - `docs/previews/rework_3d/12_ZombieBouclier/ZombieBouclier_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z07. `ZombieVRGlitch` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_vr_glitch/ZombieVRGlitch_3q.png`
  - `blender/assets/zombies_v1/review/zombie_vr_glitch/ZombieVRGlitch_back.png`
  - `blender/assets/zombies_v1/review/zombie_vr_glitch/ZombieVRGlitch_front.png`
  - `blender/assets/zombies_v1/review/zombie_vr_glitch/ZombieVRGlitch_side.png`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_3q.png`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_4views.png`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_bite.gif`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_death.gif`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_hit.gif`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_live_walk.gif`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_anim_walk.gif`
  - `docs/previews/rework_3d/13_ZombieVRGlitch/ZombieVRGlitch_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z08. `ZombieInvoqueur` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_invoqueur/ZombieInvoqueur_3q.png`
  - `blender/assets/zombies_v1/review/zombie_invoqueur/ZombieInvoqueur_back.png`
  - `blender/assets/zombies_v1/review/zombie_invoqueur/ZombieInvoqueur_front.png`
  - `blender/assets/zombies_v1/review/zombie_invoqueur/ZombieInvoqueur_side.png`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_3q.png`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_4views.png`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_bite.gif`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_death.gif`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_hit.gif`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_live_walk.gif`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_anim_walk.gif`
  - `docs/previews/rework_3d/14_ZombieInvoqueur/ZombieInvoqueur_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z09. `ZombieTresor` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_tresor/ZombieTresor_3q.png`
  - `blender/assets/zombies_v1/review/zombie_tresor/ZombieTresor_back.png`
  - `blender/assets/zombies_v1/review/zombie_tresor/ZombieTresor_front.png`
  - `blender/assets/zombies_v1/review/zombie_tresor/ZombieTresor_side.png`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_3q.png`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_4views.png`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_bite.gif`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_death.gif`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_hit.gif`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_live_run.gif`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_anim_run.gif`
  - `docs/previews/rework_3d/15_ZombieTresor/ZombieTresor_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

#### Z10. `ZombieMini` (Base 10 `v2` Fusion A)
- **Couverture :** Concept moodboard + Rework Fusion A 4 vues + GIFs (pas d'image 2D isolée)
- **Références concept :** `docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png`, `moodboard/images/03_zombies_mutations_3d.jpg`
- **Rendus Blender / Rework 3D v206 (`15` fichiers) :**
  - `blender/assets/zombies_v1/review/zombie_mini/ZombieMini_3q.png`
  - `blender/assets/zombies_v1/review/zombie_mini/ZombieMini_back.png`
  - `blender/assets/zombies_v1/review/zombie_mini/ZombieMini_front.png`
  - `blender/assets/zombies_v1/review/zombie_mini/ZombieMini_side.png`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_3q.png`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_4views.png`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_LiveGame.png`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_AFTER_Studio_Edit.jpg`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_BEFORE_Studio.jpg`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_bite.gif`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_death.gif`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_hit.gif`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_live_run.gif`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_anim_run.gif`
  - `docs/previews/rework_3d/16_ZombieMini/ZombieMini_turntable.gif`
- **Notes :** Modèle historique Base 10 (`0` `fiche_variations.md`) ; **anomalie BBox Studio `Z ~ 78.5–80 st` à auditer** en M1B.

### 4.2 Nouveaux Zombies Expansion (`01_ZombieInfirmier` → `15_ZombieTitanChantier`)

Documents & planches comparatives : `docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md`, `MECANIQUES_15_ZOMBIES.md`, `CATALOGUE_ACCESSOIRES_ZOMBIES.md`, `PROMPTS_IMAGES_15_ZOMBIES.md`, `images/ETAT_REPRISE_IMAGES.md`, et les 3 planches comparatives :
- `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`

#### `01_ZombieInfirmier` (`ZombieInfirmier` — Pilote M1)
- **Couverture :** **Complète (`17/17` PNG)** — multi-angles complets + poses + vue explosée + variations A/B/C + planche comparative
- **Fiche :** `docs/preparation_15_zombies/images/01_ZombieInfirmier/fiche_variations.md` (`87` lignes)
- **Variation recommandée (fiche) :** **Pour la version de base en jeu (V1) : Variation A — Infirmier Patch Classique.** C'est le meilleur contraste visuel face au sol vert du jardin et aux autres zombies : sa blouse blanche et son gel vert soin attirent l'œil en moins d'une seconde pour inciter le joueur à le cibler avec `Bambou Sniper` ou `Rafflésia Toxique`.
- **Remarques / défauts mineurs (fiche) :**
  - 1. **`07_vue_dessus.png`** : l'angle est une forte plongée (`~65°`) plutôt qu'une vue zénithale stricte à `90°`, mais l'encombrement horizontal, la largeur des bras et le dessus de la calotte restent parfaitement lisibles.
  - 2. **Volume du bocal dorsal (`03_vue_dos.png` & `13_vue_explosee_accessoires.png`)** : sur `03_vue_dos.png`, le bocal vert apparaît un peu plus petit/centré, et sur `13_vue_explosee_accessoires.png`, le sac montre deux petits réservoirs latéraux ; **pour la 3D, conserver le grand bocal cylindrique unique** visible sur `01`, `04`, `05` et `06` (plus lisible de loin et plus léger en triangles).
  - 3. **Mains nues vs gants latex** : la fiche texte initiale mentionnait des gants en latex turquoise, mais les 17 rendus utilisent les **mains vert olive nues** (cohérentes avec les autres zombies *Fusion A* et plus lisibles contre le pantalon turquoise) — à conserver tel quel en 3D.
  - 4. **Légers écarts sur `17_planche_variations_ABC.png`** : la planche comparative montre un très bon alignement d'échelle et de contraste entre A, B et C, mais la Variation B y porte une casquette bleu marine + baskets bleu marine, et la Variation C une casquette d'officier + seringue blanche/or. **En 3D, s'appuyer strictement sur `15_variation_B_secondaire.png` et `16_variation_C_prestige.png`** qui conservent exactement la même géométrie de base (`Hat` calotte + `Kit_SportSneaker`).
- **Risques & consignes 3D (fiche) :**
  - 1. **Bocal de gel vert fluo (zéro transparence empilée mobile) :** ne jamais utiliser de double paroi transparente (`Glass`/`AlphaBlend`) coûteuse sur téléphone ; modéliser un **cylindre opaque peint brillant** (`Roughness ~0.22`) avec dégradé lumineux vert menthe et reflets peints dans la texture `512×512` (idem pour le réservoir de la seringue).
  - 2. **Tuyau dorsal vers le sac / bras :** sur `06_vue_3q_arriere.png`, un petit tuyau court relie le bocal au boîtier du sac (`Chest`). **Ne pas faire un long tuyau déformable entre `Chest` et `LowerArm.R`** (risque de stretching/clipping à l'animation) : garder la petite boucle de tuyau 100 % rigide sur le sac dorsal (`Chest`) pour zéro artefact.
  - 3. **Masque chirurgical sous le menton (`Mesh_Head`) :** ses deux élastiques blancs vers les oreilles sont très fins sur les images ; en 3D, les épaissir légèrement et les plaquer directement sur les joues (`Mesh_Head`) pour éviter tout flottement ou polygone filiforme invisible.
  - 4. **Accessoires tenus en main (`LowerArm.R` et `LowerArm.L`) :** souder le pistolet-seringue à `LowerArm.R` (avec un `Attachment` `Muzzle_Heal` au bout de l'embout gris) et le gros pansement souriant à `LowerArm.L` ; arrondir l'embout de la seringue (style jouet épais, jamais une aiguille fine).
  - 5. **Budget triangles & micro-détails en texture `512×512` :** viser **`4 400 – 5 000` tris** au total en gardant les volumes principaux en 3D et en peignant en texture : graduations de la seringue, perforations + sourire du pansement, boutons/coutures de la blouse, taches de gel, micro-cratères de peau et lacets fins des baskets.
- **Chemins exacts des `17` images de référence (`docs/preparation_15_zombies/images/01_ZombieInfirmier/`) :**
  - `docs/preparation_15_zombies/images/01_ZombieInfirmier/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/02_vue_face.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/03_vue_dos.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/06_vue_3q_arriere.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/07_vue_dessus.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/08_pose_attente.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/09_pose_marche.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/10_pose_attaque_speciale.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/11_pose_touche.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/12_pose_mort.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/13_vue_explosee_accessoires.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/14_variation_A_base.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/15_variation_B_secondaire.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/16_variation_C_prestige.png`, `docs/preparation_15_zombies/images/01_ZombieInfirmier/17_planche_variations_ABC.png`, `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/pilote/blender/`) :** `docs/previews/expansion_v1/pilote/blender/ZombieInfirmier_3q.png`, `docs/previews/expansion_v1/pilote/blender/ZombieInfirmier_4views.png`, `docs/previews/expansion_v1/pilote/blender/ZombieInfirmier_anim_walk.gif`, `docs/previews/expansion_v1/pilote/blender/ZombieInfirmier_anim_zhealcast.gif`, `docs/previews/expansion_v1/pilote/blender/ZombieInfirmier_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/pilote/ZombieInfirmier/Portrait_ZombieInfirmier.png`

#### `02_ZombieCatapulte` (`ZombieCatapulte` — Lot 1)
- **Couverture :** **Complète (`17/17` PNG)** — multi-angles complets + poses + vue explosée + variations A/B/C + planche comparative
- **Fiche :** `docs/preparation_15_zombies/images/02_ZombieCatapulte/fiche_variations.md` (`85` lignes)
- **Variation recommandée (fiche) :** **Pour la version de base en jeu (V1) : Variation A — Livreur Pizza Classique.** C'est le design le plus drôle, instantanément lisible sur smartphone et le plus cohérent avec le reste du roster *Brainrot Garden* (rouge pizzeria + fromage jaune = élément Feu immédiat).
- **Risques & consignes 3D (fiche) :**
  - 1. **Mécanisme de levier articulé (`LowerArm.R` ↔ caisse sur `Chest`) :** sur toutes les vues, la tringle métallique relie le flanc droit de la caisse (`Chest`) à la main droite (`LowerArm.R`). Avec le rig `17` os, une pièce rigide ne doit pas ponter deux chaînes d'os différentes (risque d'étirement ou de décrochage en animation). **Solution propre :** fixer le support/bras court sur le flanc de la caisse (`Chest`) et la poignée courte dans `LowerArm.R` (ou laisser le levier solidaire de `Chest` avec la main droite animée en proximité) pour garantir zéro déformation pendant `Walk` et `ZLobThrow`.
  - 2. **Hauteur hors-tout du bras-cuillère + boîte pizza :** la boîte surélevée ajoute environ `30 %` de hauteur au-dessus de la casquette (`~5,8–6,0` studs visuels). Garder la hitbox standard d'un zombie normal et attacher la cuillère + boîte sur `Chest` (avec bascule du buste en `ZLobThrow`, la boîte lancée devenant un projectile indépendant côté serveur).
  - 3. **Épaisseur de la boîte entrouverte & fromage fondu :** donner une vraie épaisseur cartoon aux rabats du carton (éviter les plans simples face sans épaisseur) et sculpter le fromage fondu en 3–4 grosses coulures opaques arrondies, jamais en filaments fins fragiles.
  - 4. **Budget triangles (`4 400 – 5 200` tris) & textures `512×512` :** garder les gros volumes lisses en 3D (caisse, cuillère, gants, casquette) et transférer le matelassage en losanges des gants de four, les rayures du polo, les coutures du jean, les tranches de pepperoni et le grain kraft dans la texture PBR `512×512`.
  - 5. **Ancrage au sol :** semelles blanches de `Kit_SportSneaker` strictement posées à `minY = 0.000` (`Root` au sol, `0` poids).
- **Chemins exacts des `17` images de référence (`docs/preparation_15_zombies/images/02_ZombieCatapulte/`) :**
  - `docs/preparation_15_zombies/images/02_ZombieCatapulte/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/02_vue_face.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/03_vue_dos.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/06_vue_3q_arriere.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/07_vue_dessus.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/08_pose_attente.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/09_pose_marche.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/10_pose_attaque_speciale.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/11_pose_touche.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/12_pose_mort.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/13_vue_explosee_accessoires.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/14_variation_A_base.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/15_variation_B_secondaire.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/16_variation_C_prestige.png`, `docs/preparation_15_zombies/images/02_ZombieCatapulte/17_planche_variations_ABC.png`, `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/ZombieCatapulte_3q.png`, `docs/previews/expansion_v1/lot1/blender/ZombieCatapulte_4views.png`, `docs/previews/expansion_v1/lot1/blender/ZombieCatapulte_anim_zlobthrow.gif`, `docs/previews/expansion_v1/lot1/blender/ZombieCatapulte_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/ZombieCatapulte/Portrait_ZombieCatapulte.png`

#### `03_ZombieParkour` (`ZombieParkour` — Lot 1)
- **Couverture :** **Complète (`17/17` PNG)** — multi-angles complets + poses + vue explosée + variations A/B/C + planche comparative
- **Fiche :** `docs/preparation_15_zombies/images/03_ZombieParkour/fiche_variations.md` (`86` lignes)
- **Variation recommandée (fiche) :** **Pour la version de base en jeu (V1) : Variation A — Parkour Fluo.** C'est le meilleur contraste de gameplay sur smartphone : le jaune fluo + rayures noires + embout bleu se repère à l'instant même où il entre sur la ligne, donnant au joueur le temps de poser `Banane Glissade` ou `Menthe Chill`.
- **Risques & consignes 3D (fiche) :**
  - 1. **Perche séparable (`Equip_VaultPole`) tenue à 2 mains sur rig `17` os :** pondérer `Equip_VaultPole` à **100 % sur un seul os (`LowerArm.R`)** pour pouvoir la masquer/éjecter proprement juste après le saut sans affecter le reste du rig. Dans les clips Slerp (`Idle`, `Walk`, `ZPoleVault`), caler `UpperArm.L`/`LowerArm.L` pour accompagner la barre sans clipping visible.
  - 2. **Épaisseur & longueur de la perche sur mobile :** garder un diamètre généreux (style jouet robuste, bien lisible sur écran téléphone) et plafonner la longueur autour de `4,8 – 5,2` studs (`~1,1×` la hauteur du zombie) pour éviter tout débordement gênant sur les lignes voisines.
  - 3. **Coiffure hérissée (`Mesh_Hat`) :** regrouper les mèches visibles sur `04`/`05`/`07` en **5 à 7 gros volumes lisses arrondis** fusionnés au-dessus du bandeau (`< 350` tris pour `Mesh_Hat`) au lieu de dizaines de petites pointes fines.
  - 4. **Lunettes sport de la Variation B (`15`/`17`) :** modéliser la monture en bloc léger solide posé sur le bandeau (`Hat`) avec verres **opaques teintés brillants** (zéro transparence empilée mobile).
  - 5. **Budget triangles & textures `512×512` :** silhouette épurée idéale pour tenir entre **`4 000 et 4 500` tris** au total (perche incluse), en peignant en texture les bandes diagonales du débardeur, les coutures du short, les lacets jaune fluo, les doigts/mitaines et les motifs néon de la Variation C. Semelles de `Kit_SportSneaker` strictement à plat à `minY = 0.000`.
- **Chemins exacts des `17` images de référence (`docs/preparation_15_zombies/images/03_ZombieParkour/`) :**
  - `docs/preparation_15_zombies/images/03_ZombieParkour/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/02_vue_face.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/03_vue_dos.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/06_vue_3q_arriere.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/07_vue_dessus.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/08_pose_attente.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/09_pose_marche.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/10_pose_attaque_speciale.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/11_pose_touche.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/12_pose_mort.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/13_vue_explosee_accessoires.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/14_variation_A_base.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/15_variation_B_secondaire.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/16_variation_C_prestige.png`, `docs/preparation_15_zombies/images/03_ZombieParkour/17_planche_variations_ABC.png`, `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/ZombieParkour_3q.png`, `docs/previews/expansion_v1/lot1/blender/ZombieParkour_4views.png`, `docs/previews/expansion_v1/lot1/blender/ZombieParkour_anim_zpolevault.gif`, `docs/previews/expansion_v1/lot1/blender/ZombieParkour_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/ZombieParkour/Portrait_ZombieParkour.png`

#### `04_ZombieBelier` (`ZombieBelier` — Lot 2)
- **Couverture :** **Complète (`17/17` PNG)** — multi-angles complets + poses + vue explosée + variations A/B/C + planche comparative
- **Fiche :** `docs/preparation_15_zombies/images/04_ZombieBelier/fiche_variations.md` (`89` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (V1) : Variation A — Bélier Frigo Rétro.** C'est la plus drôle, la plus lisible sur smartphone et la plus cohérente avec l'humour *Brainrot Garden*.
- **Risques & consignes 3D (fiche) :**
  - 1. **Prise des mains sur `Equip_FridgeDoor` après arrachage/destruction :** la porte est pondérée à `100 %` sur `Chest` (contrat `FrontShield`) pour pouvoir être brisée ou arrachée par `Orchidée Aimant`. Caler les bras avec un léger dégagement pour éviter tout clipping des doigts verts sur les bords de la porte pendant `ZRamCharge` tout en gardant une posture crédible une fois la porte détruite.
  - 2. **Torse complet sous la porte :** grâce à `07`, `12`, `13` et `14`, le devant complet du blouson (fermeture zippée centrale, 2 poches poitrine à rabats, boucle de ceinture) est entièrement défini — bien le modéliser et le texturer sur `Mesh_Torso` pour la phase « sans porte ».
  - 3. **Séparation propre `Mesh_Hat` / `Mesh_Head` :** modéliser le crâne complet et fermé comme sur `13_vue_explosee_accessoires.png` et garder la jugulaire entièrement dans `Mesh_Hat` (légèrement décollée des joues, jamais soudée au menton).
  - 4. **Budget mobile (`4 200 – 5 200` tris) :** garder les 4 aimants en blocs simples (`12–24` tris pièce), modéliser la porte en coque propre à coins biseautés (`~320` tris), et reporter plis du blouson, coutures, lacets, rivets et micro-rayures dans la texture PBR `512×512`.
  - 5. **Hauteur de la porte & lecture caméra haute :** maintenir le bord supérieur strictement sous le menton (`01`, `02`, `09`) afin que les yeux furieux et le casque restent 100 % visibles sur smartphone.
- **Chemins exacts des `17` images de référence (`docs/preparation_15_zombies/images/04_ZombieBelier/`) :**
  - `docs/preparation_15_zombies/images/04_ZombieBelier/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/02_vue_face.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/03_vue_dos.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/06_vue_3q_arriere.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/07_vue_dessus.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/08_pose_attente.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/09_pose_marche.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/10_pose_attaque_speciale.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/11_pose_touche.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/12_pose_mort.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/13_vue_explosee_accessoires.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/14_variation_A_base.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/15_variation_B_secondaire.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/16_variation_C_prestige.png`, `docs/preparation_15_zombies/images/04_ZombieBelier/17_planche_variations_ABC.png`, `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieBelier_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieBelier_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieBelier_anim_zramcharge.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieBelier_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieBelier/Portrait_ZombieBelier.png`

#### `05_ZombieChefMetal` (`ZombieChefMetal` — Lot 2)
- **Couverture :** **Complète (`17/17` PNG)** — multi-angles complets + poses + vue explosée + variations A/B/C + planche comparative
- **Fiche :** `docs/preparation_15_zombies/images/05_ZombieChefMetal/fiche_variations.md` (`88` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (V1) : Variation A — Chef Inox Classique.** L'acier inox argenté + carreaux noir/blanc + foulard rouge se lit instantanément sur smartphone comme un cuistot blindé métal.
- **Risques & consignes 3D (fiche) :**
  - 1. **Haut du crâne fermé obligatoire sous `Equip_PotHat` :** comme `Orchidée Aimant` peut arracher la marmite en combat, modéliser et texturer entièrement le dôme crânien vert comme montré sur `12_pose_mort.png` et `13_vue_explosee_accessoires.png`.
  - 2. **Bas du tablier vs hanches (`Pelvis` / `Thigh.L/R`) :** le tablier blanc descend bas sur les cuisses ; évaser légèrement son bas et le couper juste au-dessus des genoux (avec pondération douce sur `Thigh.L/R`) pour éviter tout clipping des carreaux pendant la marche dandinante (`09`).
  - 3. **Épaisseur du manche de la louche & prise de la poêle :** épaissir légèrement le manche de la louche (un peu fin sur `01`/`02`) pour rester bien lisible sur smartphone et verrouiller la poêle dans la paume droite (`100 %` `LowerArm.R`, zéro flottement).
  - 4. **Carreaux du pantalon & brossage inox en texture `512×512` :** peindre intégralement les carreaux noir/blanc (ou bleu/crème / rayures or) sur des UVs propres sans géométrie supplémentaire pour tenir le budget `4 200 – 5 000` tris.
  - 5. **Calibration PBR métal mobile :** régler `Metalness` (`~0.75–0.85`) et `Roughness` (`~0.25–0.35`) dans `SurfaceAppearance` (sans `EmissiveMaskContent` cassé) avec légers reflets peints dans la `ColorMap` pour garder l'éclat inox/cuivre/or sur smartphone.
- **Chemins exacts des `17` images de référence (`docs/preparation_15_zombies/images/05_ZombieChefMetal/`) :**
  - `docs/preparation_15_zombies/images/05_ZombieChefMetal/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/02_vue_face.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/03_vue_dos.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/06_vue_3q_arriere.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/07_vue_dessus.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/08_pose_attente.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/09_pose_marche.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/10_pose_attaque_speciale.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/11_pose_touche.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/12_pose_mort.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/13_vue_explosee_accessoires.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/14_variation_A_base.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/15_variation_B_secondaire.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/16_variation_C_prestige.png`, `docs/preparation_15_zombies/images/05_ZombieChefMetal/17_planche_variations_ABC.png`, `docs/preparation_15_zombies/images/planche_comparative_01_a_05.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieChefMetal_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieChefMetal_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieChefMetal_anim_zwalk.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieChefMetal_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieChefMetal/Portrait_ZombieChefMetal.png`

#### `06_ZombieBarilTox` (`ZombieBarilTox` — Lot 2)
- **Couverture :** **Partielle (`4/17` PNG)** — maître `01` + angles partiels (`01_principal_3q_avant.png, 03_vue_dos.png, 04_vue_profil_gauche.png, 05_vue_profil_droit.png`) + `planche_comparative_06_a_10.png`
- **Fiche :** `docs/preparation_15_zombies/images/06_ZombieBarilTox/fiche_variations.md` (`75` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (V1) : Variation A — Ouvrier Baril Jaune.** C'est le code visuel « toxique / acide » le plus universel et le plus lisible instantanément pour prévenir le joueur que son `Aloe Docteur` est en danger.
- **Risques & consignes 3D (fiche) :**
  - 1. **Zéro transparence empilée sur les 2 fioles de ceinture :** sur `01` et `04`, les 2 fioles ont un rendu vitré semi-transparent. Pour respecter la règle stricte mobile Roblox (`0` transparence empilée), modéliser chaque fiole en **cylindre opaque brillant** peint en dégradé vert acide lumineux (`Roughness` bas) coiffé d'un bouchon liège simple (`~40` tris pièce).
  - 2. **Synchronisation Baril ↔ Épaule droite ↔ Main droite (`Chest` vs `LowerArm.R`) :** `03_vue_dos` confirme la prise solide de la main droite sous la partie avant/basse du baril. Pondérer le baril à `100 %` sur `Chest` et caler précisément `UpperArm.R`/`LowerArm.R` dans `Walk`/`Idle` pour maintenir le contact sans clipping ; lors de `ZSpecialCast`, basculer `Chest` et `UpperArm.R` ensemble.
  - 3. **Gouttes détachées & coulées de boue :** sur `01` et `03`, une petite goutte verte isolée apparaît sous la coulée principale. En 3D, **ne jamais créer de goutte flottante** : fusionner la boue en un seul volume lisse épais collé à l'ouverture du baril et peindre les gouttes isolées dans la texture `512×512`.
  - 4. **Sangle arrière du masque à gaz (`Mesh_Head` vs `Mesh_Hat`) :** visible sur `03` et `04` juste sous le casque ; la garder plaquée dans `Mesh_Head` (ou peinte en texture/relief très fin) afin que `Mesh_Hat` reste 100 % séparable sans trou ni clipping.
  - 5. **Encombrement latéral & marge filtre droit / baril :** sur `04_vue_profil_gauche`, le visage est 100 % dégagé ; vérifier sur la future `05_vue_profil_droit` et `07_vue_dessus` que l'envergure reste `<= 4,8` studs et garder `~0,10–0,15` stud entre le filtre droit du masque et le baril pour éviter tout clipping lors des rotations de `Neck`/`Head`.
- **Chemins exacts des `4` images de référence (`docs/preparation_15_zombies/images/06_ZombieBarilTox/`) :**
  - `docs/preparation_15_zombies/images/06_ZombieBarilTox/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/06_ZombieBarilTox/03_vue_dos.png`, `docs/preparation_15_zombies/images/06_ZombieBarilTox/04_vue_profil_gauche.png`, `docs/preparation_15_zombies/images/06_ZombieBarilTox/05_vue_profil_droit.png`, `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieBarilTox_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieBarilTox_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieBarilTox_anim_zwalk.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieBarilTox_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieBarilTox/Portrait_ZombieBarilTox.png`

#### `07_ZombieCryo` (`ZombieCryo` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png`
- **Fiche :** `docs/preparation_15_zombies/images/07_ZombieCryo/fiche_variations.md` (`95` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (Vague 9+) : Variation A — Frigo-Gel Classique.** Son triptyque bleu glacier / blanc neige / bleu nuit est le plus lisible sur l'herbe verte et sur écran mobile.
- **Remarques / défauts mineurs (fiche) :**
  - **Points forts (10/10) :** silhouette trapue chaleureuse et immédiatement lisible en « Gel », zéro texte/logo, proportions 17 os très propres, contraste fort entre la parka bleu glacier, la fourrure blanche et les moufles/pantalon bleu nuit.
  - **Point de vigilance mineur :** la buse du canon affiche `4–5` pics de glace d'aspect légèrement translucide (contre `3` pics opaques brillants dans la fiche) ; sur les vues suivantes et en 3D, garder une grappe compacte et lisible de `3–4` pics épais **opaques brillants** pour éviter toute transparence coûteuse sur mobile.
- **Risques & consignes 3D (fiche) :**
  - 1. **Fourrure moutonnée (chapka, col, poignets, haut des bottes) :** ne pas modéliser de flocons ou de touffes 3D (explosion de triangles). Utiliser des bourrelets lisses (`Shade Smooth`) et peindre tout le grain bouclé dans la texture PBR `512×512` (`ColorMap` + `NormalMap`).
  - 2. **Cristaux de glace au bout du canon & verre miroir des lunettes :** sur `01_principal_3q_avant.png`, les cristaux paraissent translucides. Sur Roblox mobile, **zéro transparence empilée** (`AlphaMode.Opaque`) : utiliser `3–4` prismes opaques brillants (`< 120` tris) à dégradé cyan peint et faible `Roughness`, idem pour le verre miroir des lunettes.
  - 3. **Micro-détails mécaniques (valves en T, cadrans à aiguilles, petites boucles de chapka et sangles) :** les tiges de valves au sommet des bonbonnes et les boucles métalliques pendantes sont fines ; en 3D, les épaissir légèrement (style jouet robuste) et peindre les cadrans/aiguilles directement dans la texture des bonbonnes (`0` aiguille en géométrie).
  - 4. **Encombrement canon vs parka bouffante (`LowerArm.L/R` sur `Chest`) :** le canon tenu à deux mains frôle les boudins de la doudoune. Dans le rig `17` os (`LowerArm.R` porte le canon, `LowerArm.L` l'accompagne), décaler légèrement la prise vers l'avant pour éviter tout clipping pendant `Walk` et `ZSpecialCast`.
  - 5. **Séparation propre `Mesh_Hat` vs `Mesh_Head` autour des lunettes :** sur l'image maître, la sangle blanche des lunettes passe autour de la chapka. Pour éviter tout chevauchement lors du découpage en `5` sous-meshes (Hook V1.1 Bio-Lab), **intégrer les lunettes relevées dans `Mesh_Hat`** (solidaires de la chapka sur l'os `Hat`) afin de garder `Mesh_Head` 100 % propre et réutilisable sans trou.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/07_ZombieCryo/`) :**
  - `docs/preparation_15_zombies/images/07_ZombieCryo/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieCryo_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieCryo_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieCryo_anim_zwalk.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieCryo_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieCryo/Portrait_ZombieCryo.png`

#### `08_ZombieRoller` (`ZombieRoller` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png`
- **Fiche :** `docs/preparation_15_zombies/images/08_ZombieRoller/fiche_variations.md` (`94` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (Vague 7+) : Variation A — Roller Rétro Corail.** Son trio corail / turquoise / jaune soleil est instantanément reconnaissable même en mouvement rapide et ne chevauche aucun autre zombie du jeu.
- **Remarques / défauts mineurs (fiche) :**
  - **Points forts (10/10) :** palette rétro 80s corail/turquoise/jaune unique dans tout le roster zombie, posture ouverte idéale pour la future 3D, expression moqueuse ultra-charismatique, zéro texte/logo, les 8 roues touchent proprement le sol.
  - **Point de vigilance mineur :** les verres des lunettes triangulaires sont légèrement translucides et les mécanismes sous les patins (essieux/ressorts) sont très détaillés façon figurine de collection ; il faudra les simplifier proprement en 3D mobile tout en gardant exactement la même silhouette extérieure.
- **Risques & consignes 3D (fiche) :**
  - 1. **Platines, trucks et 8 roues des patins (`Foot.L/R`) :** sur `01_principal_3q_avant.png`, les essieux, gommes et vis sous chaque patin sont très fins. En 3D mobile (`4 200 – 5 400` tris max), simplifier chaque train roulant en **1 bloc platine propre + 2 axes cylindriques + 4 roues cylindriques chanfreinées (`10–12` faces)** (`~180` tris par patin hors chaussure), avec `minY = 0.000` garanti exactement sous les 8 roues.
  - 2. **Verres semi-transparents des lunettes triangulaires :** sur l'image maître, les verres sont légèrement translucides. En Roblox mobile, **interdiction de la transparence empilée** : utiliser des verres **opaques brillants peints** (teinte rose-violet dégradée, faible `Roughness`), ce qui préserve 100 % la lisibilité des grands yeux blancs situés juste au-dessus.
  - 3. **Micro-détails textiles (fermetures éclair, coutures du short, lacets croisés) :** ne jamais modéliser les dents de zip du gilet/sac banane ni les brins de lacets séparés ; tout peindre proprement dans la texture `512×512` (en ne gardant qu'un volume chunky propre pour le sac banane et la chaussure `Kit_SportSneaker`).
  - 4. **Jugulaire du casque skate (`Mesh_Hat` vs `Mesh_Head`) :** la fine sangle gris foncé sous le menton risque de traverser la mâchoire ou le cou (`Neck`/`Head`) pendant les rotations de tête. En 3D, **supprimer la partie basse flottante** ou la plaquer courte sur les côtés du casque dans `Mesh_Hat`, et souder l'arceau + les 2 écouteurs roses en un seul volume `Mesh_Hat` pondéré `100 %` sur `Hat`.
  - 5. **Mains ouvertes à 5 doigts fins & langue tirée :** les doigts très écartés et fins consomment beaucoup de triangles et paraissent fragiles sur mobile ; les styliser en mains cartoon plus compactes/chunky (comme `zombie_kit.py`) et garder la langue rose bien épaisse et solidement ancrée dans la bouche (`Mesh_Head`).
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/08_ZombieRoller/`) :**
  - `docs/preparation_15_zombies/images/08_ZombieRoller/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieRoller_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieRoller_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieRoller_anim_zwalk.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieRoller_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieRoller/Portrait_ZombieRoller.png`

#### `09_ZombieRuche` (`ZombieRuche` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png`
- **Fiche :** `docs/preparation_15_zombies/images/09_ZombieRuche/fiche_variations.md` (`99` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (Vague 10+) : Variation A — Ruche Abeille-Tech.** Le contraste jaune abeille / noir mat / orange néon est inimitable sur la pelouse et raconte le thème « ruche » en moins d'une demi-seconde.
- **Remarques / défauts mineurs (fiche) :**
  - **Points forts (10/10) :** identité visuelle « tech-abeille » (noir mat + jaune abeille + orange néon) unique dans tout le jeu, lecture immédiate du rôle d'opérateur de drones, zéro texte/logo même sur l'écran de la télécommande, pieds très stables au sol.
  - **Points de vigilance mineurs à corriger dès les vues `02..17` :**
  - 1. Sur `01_principal_3q_avant.png`, la main droite porte un gant-mitaine laissant dépasser le bout des doigts vert olive, alors que la main gauche (sur la télécommande) porte un gant jaune complet. **Verrouiller des gants tech jaunes pleins des deux côtés** sur les vues suivantes et en 3D pour la symétrie et la propreté mobile.
  - 2. La vue 3/4 avant ne montre qu'un côté du sac-ruche ; **`03_vue_dos.png`** devra montrer sans ambiguïté la face hexagonale symétrique du sac-ruche et ses `3` alvéoles de sortie des mini-drones.
- **Risques & consignes 3D (fiche) :**
  - 1. **Surcharge de petits modules sur la ceinture (`Kit_UtilityBelt`) :** l'image maître montre de nombreuses pochettes, piles, passants et boucles. En 3D mobile (`4 200 – 5 400` tris max), condenser la ceinture en **4–5 volumes chunky propres** (`<= 220` tris) et reporter coutures, rivets et encoches dans la texture PBR `512×512`.
  - 2. **Pied de la parabole radar & hauteur totale (`Mesh_Hat`) :** la tige qui relie la parabole orange au casque est assez fine sur l'image. En 3D, **épaissir le mât** (cylindre court robuste) et vérifier que la hauteur totale reste dans le gabarit zombie normal (`<= 5,5` studs) afin de ne pas rivaliser avec la taille du Mini-Boss `ZombieTitanChantier` (`6,2` studs).
  - 3. **Verres des lunettes de pilote (`Mesh_Head`) :** ne pas superposer une lentille transparente devant des yeux modélisés dessous (interdiction transparence empilée sur mobile). Peindre les deux grands yeux ronds et le halo orange directement sur une surface **opaque brillante** (effet loupe cartoon net) ou encadrer les yeux opaques d'un anneau orange solide.
  - 4. **Encombrement du sac-ruche dorsal vs épaules (`Chest` vs `UpperArm.L/R`) :** le sac-ruche est massif derrière le dos. En 3D, le recentrer proprement entre les omoplates (pas trop large latéralement) pour éviter tout clipping avec les bras pendant `Walk` et `ZSpecialCast`, tout en laissant les `3` dômes orange dépasser nettement au-dessus de la ligne d'épaules.
  - 5. **Télécommande (`LowerArm.L`) & Mini-drones abeilles séparés :** souder la télécommande sur `LowerArm.L` dans `Mesh_Arms` avec écran orange opaque lumineux peint (`0` transparence) et joystick/boutons épaissis ; modéliser les futurs mini-drones en entités ultra-légères (`< 250` tris chacun, cap `6` drones/parcelle) en réutilisant le même matériau jaune/noir/orange.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/09_ZombieRuche/`) :**
  - `docs/preparation_15_zombies/images/09_ZombieRuche/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieRuche_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieRuche_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieRuche_anim_zspecialcast.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieRuche_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieRuche/Portrait_ZombieRuche.png`

#### `10_ZombieAspiCash` (`ZombieAspiCash` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png`
- **Fiche :** `docs/preparation_15_zombies/images/10_ZombieAspiCash/fiche_variations.md` (`88` lignes)
- **Risques & consignes 3D (fiche) :**
  - 1. **Fenêtre du réservoir remplie de pièces d'or (0 transparence empilée mobile) :** sur `01_principal_3q_avant.png`, la vitre courbe montre une pile de pièces brillante très riche. En 3D mobile (`< 5 400` tris), **ne jamais modéliser des dizaines de pièces derrière une vitre transparente (`Glass`/`AlphaBlend`)** : créer une **seule surface légèrement bombée opaque** à l'intérieur du cadre doré, avec les pièces empilées + faux reflet brillant peints dans la texture `512×512` (`Roughness ~0.18`, `Metalness ~0.65` sur les pièces).
  - 2. **Tuyau annelé reliant le sac (`Chest`) à la buse tenue à deux mains (`LowerArm.L/R`) :** c'est le principal point d'attention rig `17` os ! Un long tuyau skinné entre `Chest` et les mains risque de s'étirer ou traverser la hanche pendant `Walk` / `SpecialCast`.
  - **Recommandation 3D :** modéliser un tube lisse `8–10` faces (les annelures sont peintes en `ColorMap` + `NormalMap` `512×512`, **jamais** 35 anneaux en géométrie !), ancrer la buse sur **`LowerArm.R`** (avec `Attachment` `Muzzle_Vacuum` au centre de l'entonnoir) et soit rattacher la boucle courte du tuyau rigidement à `Chest` avec jonction souple près de la main gauche, soit limiter l'amplitude avant/arrière du poignet gauche dans les clips Slerp.
  - 3. **Boucle supérieure de tuyau derrière la nuque (`Chest` vs `Head`/`Hat`) :** sur l'image maître, un petit tuyau annelé courbe relie le sommet du réservoir au haut du dos. Bien le garder compact et collé au dos de `Chest` avec une marge franche derrière le crâne pour éviter tout clipping quand la tête tourne ou bascule en arrière (`Hit`/`Death`).
  - 4. **Tenue de la buse à deux mains sans IK :** souder l'ensemble buse + manche + poignée sur `LowerArm.R` (ou `LowerArm.L`) et placer l'autre main en accompagnement visuel dans les poses Slerp afin de garder 100 % de compatibilité avec le rig `17` os standard.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/10_ZombieAspiCash/`) :**
  - `docs/preparation_15_zombies/images/10_ZombieAspiCash/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_06_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/ZombieAspiCash_3q.png`, `docs/previews/expansion_v1/lot2/blender/ZombieAspiCash_4views.png`, `docs/previews/expansion_v1/lot2/blender/ZombieAspiCash_anim_zwalk.gif`, `docs/previews/expansion_v1/lot2/blender/ZombieAspiCash_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/ZombieAspiCash/Portrait_ZombieAspiCash.png`

#### `11_ZombieMiroir` (`ZombieMiroir` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_11_a_15.png`
- **Fiche :** `docs/preparation_15_zombies/images/11_ZombieMiroir/fiche_variations.md` (`88` lignes)
- **Risques & consignes 3D (fiche) :**
  - 1. **Coupe afro à boucles (`Mesh_Hat`) — piège #1 de triangle count :** sur `01_principal_3q_avant.png`, l'afro montre une multitude de petites boules serrées. **Interdiction en 3D mobile de modéliser 80–120 sphères séparées** (exploserait le budget `> 10 000` tris !).
  - **Recommandation 3D :** modéliser une **silhouette nuageuse propre à 12–18 gros lobes fusionnés** (`~450–650` tris max) et peindre le relief/ombrage des petites boucles dans la **`ColorMap` + `NormalMap` `512×512`**.
  - 2. **Surface à facettes du bouclier (`Equip_MirrorShield`) :** ne jamais créer des dizaines de petits carreaux en géométrie 3D ; modéliser **un seul écusson bombé propre** (`~320–420` tris, bordure violette + rivets simplifiés) et tout faire via une **texture miroir quadrillée très contrastée** (`Metalness ~0.85`, `Roughness ~0.18`). Bien conserver une poignée arrière simple et pondérer à `100 %` sur `LowerArm.L` (ou `Chest`) pour le casser/arracher proprement en combat.
  - 3. **Verres des lunettes étoile (`Mesh_Head`) — zéro transparence empilée :** sur l'image maître, les verres sont légèrement translucides devant les yeux. Sur Roblox mobile, **ne pas empiler un matériau `Glass`/`AlphaBlend` devant les globes oculaires** : laisser les **montures étoiles dorées évidées (sans vitre)** pour que les yeux expressifs restent 100 % nets à toute distance, zéro coût alpha.
  - 4. **Chaîne et médaillon boule à facettes (`Mesh_Torso`) :** ne pas modéliser maillon par maillon ; utiliser un **collier tubulaire lisse** collé au torse (`Chest`) avec texture maillons + une sphère low-poly (`~64–96` tris) à texture boule à facettes pour le médaillon (zéro ballottement physique inutile).
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/11_ZombieMiroir/`) :**
  - `docs/preparation_15_zombies/images/11_ZombieMiroir/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieMiroir_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieMiroir_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieMiroir_anim_zspecialcast.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieMiroir_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieMiroir/Portrait_ZombieMiroir.png`

#### `12_ZombieTambour` (`ZombieTambour` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_11_a_15.png`
- **Fiche :** `docs/preparation_15_zombies/images/12_ZombieTambour/fiche_variations.md` (`86` lignes)
- **Risques & consignes 3D (fiche) :**
  - 1. **Franges des épaulettes & cordon tressé du shako (`Mesh_Torso` / `Mesh_Hat`) :** sur `01_principal_3q_avant.png`, chaque frange dorée et chaque torsion de corde est très détaillée. En 3D mobile (`4 200 – 5 400` tris), **ne jamais modéliser des dizaines de franges individuelles** : utiliser des **épaulettes en blocs pleins bombés** (légèrement cannelés) et un **tube simple courbe** pour la guirlande du shako, en peignant le relief des franges et tresses dans la `ColorMap` + `NormalMap` `512×512`.
  - 2. **Position de la grosse caisse (`Chest`) vs marche militaire genoux hauts (`Walk`) :** sur l'image maître, la grosse caisse descend assez bas devant la cuisse gauche. En 3D, la **remonter et la centrer légèrement plus haut sur `Chest`** (au-dessus de la ligne des hanches) pour garantir **zéro clipping** lorsque `Thigh.L/R` lèvent haut les genoux en marche de défilé, tout en permettant aux deux mailloches (`LowerArm.L/R`) de frapper proprement la caisse pendant `ZSpecialCast`.
  - 3. **Tirants du tambour & double boutonnage de veste (`Mesh_Torso`) :** limiter le tambour à **`6` tirants cylindriques épais** bien propres (plutôt que 12–16 tiges fines) et peindre les triangles rouges/or, les brandebourgs et les petits boutons en texture `512×512` (ou garder seulement 4 gros boutons simples en relief).
  - 4. **Jugulaire du shako (`Mesh_Hat` vs `Mesh_Head`) :** sur l'image maître, une jugulaire passe du chapeau jusqu'au bas de la mâchoire. Comme `Mesh_Hat` (`Hat`) doit pouvoir rebondir librement (anim `Hit` / `Death` / échange Bio-Lab), **ne pas attacher une longue sangle rigide sous le menton à l'os `Hat`** (elle traverserait les joues dès que le chapeau penche) : arrêter proprement l'attache sur les boutons latéraux du shako (ou peindre un léger détail sur `Mesh_Head` si souhaité, idéalement omis pour un `Mesh_Hat` 100 % propre).
  - 5. **Sifflet doré dans la bouche (`Mesh_Head`) :** souder rigidement le sifflet dans `Mesh_Head` (`~60–80` tris, volume épais style jouet bien lisible de loin), jamais détaché ni trop fin.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/12_ZombieTambour/`) :**
  - `docs/preparation_15_zombies/images/12_ZombieTambour/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieTambour_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieTambour_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieTambour_anim_zspecialcast.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieTambour_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieTambour/Portrait_ZombieTambour.png`

#### `13_ZombieFumee` (`ZombieFumee` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_11_a_15.png`
- **Fiche :** `docs/preparation_15_zombies/images/13_ZombieFumee/fiche_variations.md` (`78` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (V1) : Variation A — Ninja Fumée Indigo**, qui marie parfaitement le code visuel « ninja furtif » et la couleur **Brainrot** (violet néon) tout en gardant un fort point d'accroche rouge lisible sur smartphone.
- **Risques & consignes 3D (fiche) :**
  - 1. **Fine lanière diagonale reliant l'épaule aux 2 fioles de la ceinture :** sur l'image maître, une fine sangle grise traverse le buste jusqu'aux deux fioles violettes à la hanche gauche. En 3D, **ne pas modéliser cette sangle en géométrie flottante** (elle s'étirerait entre `Chest` et `Pelvis`) : peindre la sangle directement dans la texture `512×512` du torse (`Mesh_Torso`) et ancrer les 2 fioles directement sur la ceinture rigide (`Pelvis`).
  - 2. **Effet lumineux / translucide des 3 boules fumigènes :** éviter la vraie transparence verre empilée (interdite sur mobile). Utiliser des sphères **opaques satinées** à dégradé peint violet/blanc brillant (plus un éclat léger `ParticleEmitter` en jeu uniquement au lancer), et garder des bouchons suffisamment épais pour ne pas disparaître à distance.
  - 3. **Découpe buccale de la cagoule (`Mesh_Head`) :** la cagoule ouverte sur les yeux ET la bouche donne énormément de personnalité. En Blender, modéliser cette cagoule en une seule surface propre raccordée au visage sans double épaisseur proche, pour éviter tout Z-fighting autour de la mâchoire.
  - 4. **Pans courts du bandeau rouge (`Mesh_Hat`) :** conserver les 2 pans courts, épais et groupés sur l'os `Hat` (`100 %` pondérés) — ne pas les allonger ni les affiner, afin qu'ils ne traversent jamais les épaules pendant la course ninja bras en arrière.
  - 5. **Contraste sur fond sombre (cimetière / météo sombre) :** la tunique indigo étant sombre, préserver une saturation franche sur le bandeau rouge, la plaque chrome brillante, les bandages gris clair et les 3 boules violet néon afin que la silhouette reste nette sur écran `800×360`.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/13_ZombieFumee/`) :**
  - `docs/preparation_15_zombies/images/13_ZombieFumee/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieFumee_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieFumee_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieFumee_anim_zspecialcast.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieFumee_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieFumee/Portrait_ZombieFumee.png`

#### `14_ZombieGigogne` (`ZombieGigogne` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_11_a_15.png`
- **Fiche :** `docs/preparation_15_zombies/images/14_ZombieGigogne/fiche_variations.md` (`78` lignes)
- **Variation recommandée (fiche) :** **Pour le jeu de base (V1) : Variation A — Gigogne Laque Rouge**, imbattable en visibilité sur le gazon vert du jardin et universellement compréhensible dès la première rencontre en Vague 11.
- **Risques & consignes 3D (fiche) :**
  - 1. **Motifs folk floraux riches sur la coque (`Mesh_Torso` & `Mesh_Hat`) :** toutes les fleurs, volutes et frises dorées/cyan doivent être **100 % peintes en texture PBR `512×512`** (`ColorMap` + `RoughnessMap` vernie brillante) — **zéro micro-relief 3D** sur ces motifs pour rester confortablement sous le budget de `4 200–5 400` triangles. Ne garder en 3D que le gros cerclage central doré (avec ses 2 pattes rivetées) et les 4 rebords dorés d'emmanchures/hanches.
  - 2. **Déformation de la coque rigide sur le rig 17 os :** une poupée en bois verni ne doit pas se tordre mollement au ventre ! Pondérer la coque rigide majoritairement sur `Chest`/`Spine` avec très peu de déformation interne, et laisser les bras (`UpperArm.L/R`) et les jambes (`Thigh.L/R`) pivoter librement depuis l'intérieur des cerclages dorés.
  - 3. **Découpe propre entre `Mesh_Hat` et `Mesh_Torso` :** sur l'image maître, la capuche laquée prolonge en continu le haut de l'œuf. Pour respecter le découpage canonique en 5 sous-meshes séparables sans fissure visible quand la tête incline, prévoir une jonction nette dissimulée sous la frise du cou / le nœud cyan avec léger chevauchement propre.
  - 4. **Animation d'ouverture en deux (`SplitOnDeath`) :** la rainure dorée centrale de l'image maître est idéalement placée à l'horizontale ; prévoir dès la modélisation un joint net (avec bouchon interne simple) si l'on souhaite déclencher un petit effet de coque qui s'écarte avant l'apparition des 2 mini-gigognes.
  - 5. **Amplitude de marche des toutes petites jambes (`Mesh_Legs`) :** les jambes étant volontairement très courtes et trapues, garder un dégagement propre sous la base de la coque pour éviter que les baskets ne traversent le bord inférieur lors du dandinement.
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/14_ZombieGigogne/`) :**
  - `docs/preparation_15_zombies/images/14_ZombieGigogne/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieGigogne_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieGigogne_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieGigogne_anim_zspecialcast.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieGigogne_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieGigogne/Portrait_ZombieGigogne.png`

#### `15_ZombieTitanChantier` (`ZombieTitanChantier` — Lot 3 (Mini-Boss))
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/17` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_11_a_15.png`
- **Fiche :** `docs/preparation_15_zombies/images/15_ZombieTitanChantier/fiche_variations.md` (`78` lignes)
- **Variation recommandée (fiche) :** **Pour le Mini-Boss officiel (V1) : Variation A — Titan Chantier Jaune**, la plus lisible sur le gazon vert et la plus complémentaire face au Méga-Zombie Boss violet/or (zéro confusion entre les deux boss !).
- **Risques & consignes 3D (fiche) :**
  - 1. **Marteau-piqueur tenu à deux mains (`LowerArm.L/R`) & dégagement du sol :** sur l'image maître, la pointe repose exactement au sol entre les bottes. Pendant la marche (`Walk`), il faudra le porter légèrement relevé pour ne pas racler le sol ni traverser les genoux. Côté rig, **attacher le marteau-piqueur à `100 %` sur `LowerArm.R`** et animer `LowerArm.L` en appui visuel sur la poignée gauche (même technique éprouvée que le bouclier/sceptre), pour garantir 0 décalage en Slerp.
  - 2. **Budget triangles Mini-Boss (`< 6 500` tris) & petits flexibles du marteau-piqueur :** l'image maître montre deux petits tuyaux fins sur le flanc du marteau-piqueur ainsi que des lacets, coutures et micro-boulons. En 3D mobile, **peindre lacets, barbe, rayures, coutures et rivets secondaires en texture PBR `512×512`**, et remplacer les deux tuyaux fins par **un seul arceau robuste ou un relief simplifié** collé au carter.
  - 3. **Gyrophare orange translucide au sommet du casque (`Hat`) :** ne jamais utiliser de double coque en verre transparent (coûteux et risqué sur mobile). Modéliser un dôme **opaque brillant** jaune-orange saturé (faible roughness + teinte lumineuse) et gérer le flash d'alerte avant `DrillSlam` via un léger pulse VFX.
  - 4. **Épaulières géantes à 3 pics (`Chest` vs `UpperArm.L/R`) :** les épaulières gunmetal sont très volumineuses. Les pondérer proprement sur `UpperArm.L/R` (ou `Chest` avec léger décalage latéral) et tester en Blender les poses de marche et de forage (`ZSlamDrill`) pour garantir **zéro clipping** contre le casque jaune et la mâchoire.
  - 5. **Respect exact du saut d'échelle (`~6,2` studs / `1,35×`) :** calibrer rigoureusement la hauteur finale dans Blender (`minZ = 0` sous les semelles orange, avant orienté `-X` en jeu) pour qu'il domine nettement les 14 autres zombies tout en restant clairement plus petit que le Méga-Zombie Boss (`7,5` studs).
- **Chemins exacts des `1` images de référence (`docs/preparation_15_zombies/images/15_ZombieTitanChantier/`) :**
  - `docs/preparation_15_zombies/images/15_ZombieTitanChantier/01_principal_3q_avant.png`, `docs/preparation_15_zombies/images/planche_comparative_11_a_15.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ZombieTitanChantier_3q.png`, `docs/previews/expansion_v1/lot3/blender/ZombieTitanChantier_4views.png`, `docs/previews/expansion_v1/lot3/blender/ZombieTitanChantier_anim_zslamdrill.gif`, `docs/previews/expansion_v1/lot3/blender/ZombieTitanChantier_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ZombieTitanChantier/Portrait_ZombieTitanChantier.png`

---

## 5. Inventaire Détaillé — Les 10 Herbes Criardes (+ 4 Alias Hérités)

Documents & planches comparatives : `docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md`, `CATALOGUE_PIECES_10_HERBES.md`, `PROMPTS_IMAGES_10_HERBES_CRIARDES.md`, `images/ETAT_REPRISE_IMAGES.md`, et les 3 planches comparatives :
- `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`
- `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`
- `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`

#### `01_Paniquille` (`Paniquille` — Pilote M1 (alias `HerbeHurlante`))
- **Couverture :** **Complète (`19/19` PNG)** — multi-angles complets + 7 poses arrachage/cri/panique + vue explosée + A/B/C + planches comparatives
- **Fiche :** `docs/preparation_10_herbes_criardes/images/01_Paniquille/fiche_variations.md` (`93` lignes)
- **Variation A (fiche) :** **Couleurs :** Vert prairie vif (`#4ED144`) vers vert tendre (`#86F068`), bourgeon tulipe rose vif (`#FF4E9E`), yeux blancs brillants, langue rose, terreau brun chaud (`#6E492B`).
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Épaisseur des 5 feuilles & 2 bras-feuilles :** conserver une épaisseur minimale `>= 3 cm` réels (style figurine vinyle dodue) — jamais de plans minces qui disparaissent à distance sur téléphone.
  - 2. **Asymétrie contrôlée des yeux :** garder un œil nettement plus grand que l'autre (`~1,20×`) pour l'identité comique paniquée, tout en gardant les globes oculaires bien proéminents en `+X` et collés proprement sur le bulbe (`0` Z-fighting).
  - 3. **Élastique d'arrachage (`Pull_Stretch`) :** prévoir 3 à 4 boucles d'arêtes horizontales propres sur `Body_Core` pour supporter l'étirement `Scale Y ×1,35` sans pincement, et garder la base du bulbe fermée dessous pour la pose `12_pose_cri_sortie_terre` (racines exposées au décollage).
  - 4. **Raccord du bourgeon rose & du pistil étoile (Variation C) :** le bourgeon tulipe est fermement enfoncé au cœur des 5 feuilles (aucun vide) ; le petit pistil étoile dorée de la Variation C est ancré directement dans le haut du bourgeon (aucune pièce flottante).
  - 5. **Zéro transparence verre / zéro Emissive :** les gouttes de sueur (`10_pose_approche_reaction`), mottes de terre et étincelles (`12`, `13`) seront rendues côté client Roblox via `ParticleEmitter`, jamais en géométrie transparente lourde sur le mesh de l'herbe.
- **Chemins exacts des `19` images de référence (`docs/preparation_10_herbes_criardes/images/01_Paniquille/`) :**
  - `docs/preparation_10_herbes_criardes/images/01_Paniquille/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/02_vue_face.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/03_vue_dos.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/04_vue_profil_gauche.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/05_vue_profil_droit.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/06_vue_3q_arriere.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/07_vue_dessus.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/08_pose_attente.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/09_pose_croissance.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/10_pose_approche_reaction.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/11_pose_arrachage_etirement.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/12_pose_cri_sortie_terre.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/13_pose_disparition.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/14_pose_reapparition.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/15_vue_explosee_pieces.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/16_variation_A_base.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/17_variation_B_secondaire.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/18_variation_C_prestige.png`, `docs/preparation_10_herbes_criardes/images/01_Paniquille/19_planche_variations_ABC.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/pilote/blender/`) :** `docs/previews/expansion_v1/pilote/blender/Paniquille_3q.png`, `docs/previews/expansion_v1/pilote/blender/Paniquille_4views.png`, `docs/previews/expansion_v1/pilote/blender/Paniquille_anim_panic.gif`, `docs/previews/expansion_v1/pilote/blender/Paniquille_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/pilote/Paniquille/Portrait_Paniquille.png`

#### `02_PitiePousse` (`PitiePousse` — Lot 1)
- **Couverture :** **Complète (`19/19` PNG)** — multi-angles complets + 7 poses arrachage/cri/panique + vue explosée + A/B/C + planches comparatives
- **Fiche :** `docs/preparation_10_herbes_criardes/images/02_PitiePousse/fiche_variations.md` (`89` lignes)
- **Variation A (fiche) :** **Couleurs :** Vert menthe tendre (`#6DE69C`), vert pâle (`#B2F7C8`), bleu larme cristal (`#6BE0FF`), joues rose pêche (`#FF9EBA`), terreau doux (`#755236`).
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Zéro transparence verre sur les yeux et les larmes :** ne jamais utiliser de matériau `Glass` ni de sphère transparente superposée. L'effet « yeux mouillés prêts à pleurer » est 100 % obtenu via un **bord aqueux bleu ciel (`#6BE0FF`) peint opaque et brillant** (`Roughness 0.15`) + gros reflets blancs peints dans l'atlas `512×512`. Les fontaines de larmes en arrachage sont rendues côté client par `ParticleEmitter` (`SparkleBubble` teinté bleu).
  - 2. **Épaisseur des feuilles-oreilles (`Ears_Leaves_L/R`) :** sculpter des volumes souples, charnus et bombés (`>= 3 cm` d'épaisseur) — jamais de plans minces — pour rester lisibles à `35` studs sur téléphone.
  - 3. **Lisibilité de la pose suppliante (`Arms_Pray`) :** garder les deux petits bras-feuilles légèrement sous la ligne du menton afin qu'ils ne couvrent jamais la petite bouche tremblante en `⌒` ni le sanglot ouvert.
  - 4. **Visage avancé en `+X` :** les deux immenses yeux ronds et les sourcils en `/ \` doivent être légèrement en relief propre devant la courbure du bulbe pour rester lisibles en profil gauche/droit et éviter tout enfoncement Z-fighting.
  - 5. **Ancrage solide de `Top_Sprout` :** tige courte et épaisse bien enfoncée dans le crâne (zéro goutte flottante), même sur les variations B (feuille-cœur) et C (perle dorée).
- **Chemins exacts des `19` images de référence (`docs/preparation_10_herbes_criardes/images/02_PitiePousse/`) :**
  - `docs/preparation_10_herbes_criardes/images/02_PitiePousse/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/02_vue_face.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/03_vue_dos.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/04_vue_profil_gauche.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/05_vue_profil_droit.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/06_vue_3q_arriere.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/07_vue_dessus.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/08_pose_attente.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/09_pose_croissance.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/10_pose_approche_reaction.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/11_pose_arrachage_etirement.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/12_pose_cri_sortie_terre.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/13_pose_disparition.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/14_pose_reapparition.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/15_vue_explosee_pieces.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/16_variation_A_base.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/17_variation_B_secondaire.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/18_variation_C_prestige.png`, `docs/preparation_10_herbes_criardes/images/02_PitiePousse/19_planche_variations_ABC.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/PitiePousse_3q.png`, `docs/previews/expansion_v1/lot1/blender/PitiePousse_4views.png`, `docs/previews/expansion_v1/lot1/blender/PitiePousse_anim_panic.gif`, `docs/previews/expansion_v1/lot1/blender/PitiePousse_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/PitiePousse/Portrait_PitiePousse.png`

#### `03_RonflHerbe` (`RonflHerbe` — Lot 1)
- **Couverture :** **Partielle avancée (`15/19` PNG)** (`01..14` + `18`, manque `15, 16, 17, 19`) + `planche_comparative_01_a_05.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/fiche_variations.md` (`94` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Bulle de sommeil (`SleepBubble`) :** ne jamais utiliser de matériau verre ou `Transparency` empilée sur mobile ; conserver une petite sphère **opaque brillante bleu pastel** facilement masquable (`Scale → 0`) au réveil.
  - 2. **Raccord `Nightcap_Leaf` / `Body_Squish` :** fermer proprement le dessus du crâne sous le bonnet et le dessous de la feuille-bonnet pour que la vue explosée et la bascule arrière lors du réveil brutal (`11_pose_arrachage_etirement`) n'exposent aucun trou.
  - 3. **Épaisseur des feuilles-couette (`Side_PillowLeaves`) :** modéliser des feuilles épaisses et bombées (`>= 3 cm` réels) épousant la pente du tertre de compost, avec un léger décalage au sol (`+1 cm` au-dessus de `Y = 0`) pour éviter tout Z-fighting avec `WeedFloor`.
  - 4. **Visage bas & lisible en caméra 3/4 haute :** incliner légèrement le visage (`+8°` vers le haut) sur `Body_Squish` afin que les paupières lourdes, les cernes lavande et le gros bâillement furieux restent parfaitement lisibles depuis la caméra joueur sur smartphone `800×360`.
  - 5. **Micro-détails en texture `512×512` uniquement :** cernes violets sous les yeux, grain du terreau chocolat, rayures crème (Var. B) et étoiles dorées du bonnet (Var. C) doivent vivre dans la `ColorMap` / `NormalMap`, jamais en sur-géométrie.
- **Chemins exacts des `15` images de référence (`docs/preparation_10_herbes_criardes/images/03_RonflHerbe/`) :**
  - `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/02_vue_face.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/03_vue_dos.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/04_vue_profil_gauche.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/05_vue_profil_droit.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/06_vue_3q_arriere.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/07_vue_dessus.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/08_pose_attente.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/09_pose_croissance.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/10_pose_approche_reaction.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/11_pose_arrachage_etirement.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/12_pose_cri_sortie_terre.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/13_pose_disparition.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/14_pose_reapparition.png`, `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/18_variation_C_prestige.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot1/blender/`) :** `docs/previews/expansion_v1/lot1/blender/RonflHerbe_3q.png`, `docs/previews/expansion_v1/lot1/blender/RonflHerbe_4views.png`, `docs/previews/expansion_v1/lot1/blender/RonflHerbe_anim_snore.gif`, `docs/previews/expansion_v1/lot1/blender/RonflHerbe_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot1/RonflHerbe/Portrait_RonflHerbe.png`

#### `04_RougiPousse` (`RougiPousse` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_01_a_05.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/04_RougiPousse/fiche_variations.md` (`102` lignes)
- **Variation A (fiche) :** **Couleurs clés :** Vert tendre pastel (`#6BE078`), joues et pétales rose pivoine vif (`#FF5D8F`), cœur/pointes crème (`#FFF3E6`), terreau chaud (`#6E4A2E`).
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Zéro clipping en pose cachée (`LeafShield_L/R` vs `Body_Bulb`) :** Le mouvement de fermeture des deux grandes feuilles-mains devant les joues est l'animation signature de `Rougi-Pousse`. Il faut impérativement placer les pivots d'épaules légèrement décalés en `+X` et donner une courbure concave propre aux feuilles avec **`>= 4 cm` de marge** devant le visage fermé (et ne pas faire se traverser les bords internes des deux feuilles au centre).
  - 2. **Coulissement vertical propre dans `Roots_Nest` :** Lorsque `Body_Bulb` descend de `-0,5` stud (`-35 %`) en réaction d'approche, le bas du bulbe ne doit jamais traverser la paroi avant/arrière du tertre ni dépasser sous `Y = 0`. Le tertre-nid doit donc être sculpté comme une vraie coupe/cuvette épaisse suffisamment large autour du bulbe.
  - 3. **Épaisseur des feuilles & pétales (lisibilité mobile `800×360`) :** `LeafShield_L/R` et les 3 pétales de `Flower_Hood` doivent rester charnus, bombés et doux (`>= 3 cm` réels) pour garder un bel éclairage studio et éviter tout effet papier tranchant.
  - 4. **Joues rougissantes & expression :** Les stries roses des joues et les reflets des yeux sont **peints sur l'atlas `512×512`** (pas de géométrie flottante sur les joues). En jeu, le rougissement supplémentaire se fait via un léger décalage de teinte ou une bouffée VFX discrète sans `Highlight` permanent.
  - 5. **Bouche ondulée → « O » de honte :** Garder le visage bien avancé sur la face `+X` du bulbe pour que la petite bouche `﹏` reste parfaitement lisible de trois-quarts avant et de profil, sans s'enfoncer dans le volume rond.
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/04_RougiPousse/`) :**
  - `docs/preparation_10_herbes_criardes/images/04_RougiPousse/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/RougiPousse_3q.png`, `docs/previews/expansion_v1/lot2/blender/RougiPousse_4views.png`, `docs/previews/expansion_v1/lot2/blender/RougiPousse_anim_panic.gif`, `docs/previews/expansion_v1/lot2/blender/RougiPousse_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/RougiPousse/Portrait_RougiPousse.png`

#### `05_RigolHerbe` (`RigolHerbe` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_01_a_05.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/05_RigolHerbe/fiche_variations.md` (`72` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Tige ressort `Spring_Stem` (règle critique mobile) :** ne **jamais** sculpter une hélice mince en spirale creuse (trop de triangles, aliasing sur écran `800×360` et déformation instable). Utiliser **3 gros bourrelets/anneaux empilés bien fermés** avec légère inclinaison alternée ; à l'animation `Pull_Stretch`, étirer `Scale Y` + léger décalage latéral alterné pour un effet « diable à ressort » ultra propre.
  - 2. **Raccord `Spring_Stem` ↔ `Head_Laugh` et `Roots_Mound` :** fermer proprement les faces de jonction haut/bas de chaque pièce (`Vue explosée 15`) et conserver un léger chevauchement interne (`~3–4 cm`) en pose assemblée pour éviter tout jour visible quand la tête se renverse en arrière pendant le fou rire.
  - 3. **Mâchoire `Jaw_Smile` et dents :** modéliser la barre de dents comme un bloc arrondi lisse unique (pas 12 dents séparées) pour garder une lecture cartoon nette de loin et économiser les triangles.
  - 4. **Micro-larmes de rire & rayures :** tout peindre directement dans la texture PBR `512×512` (`ColorMap`), sans aucune transparence verre sur les yeux ni pièces flottantes.
  - 5. **Épaisseur des `Jester_Leaves` et `Arms_Belly` :** maintenir une épaisseur charnue (`>= 3–4 cm` réels) et bien ancrer les 2 baies/grelots dans les pointes des boucles (zéro objet flottant).
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/05_RigolHerbe/`) :**
  - `docs/preparation_10_herbes_criardes/images/05_RigolHerbe/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_05.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/RigolHerbe_3q.png`, `docs/previews/expansion_v1/lot2/blender/RigolHerbe_4views.png`, `docs/previews/expansion_v1/lot2/blender/RigolHerbe_anim_panic.gif`, `docs/previews/expansion_v1/lot2/blender/RigolHerbe_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/RigolHerbe/Portrait_RigolHerbe.png`

#### `06_RonceRage` (`RonceRage` — Lot 2 (alias `RonceBrainrot`))
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/06_RonceRage/fiche_variations.md` (`71` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Épines épaisses et lisses (`6 à 8` max) :** ne jamais sculpter d'aiguilles fines ni de ronces filiformes (illisibles sur écran `800×360` et coûteuses en triangles). Toutes les épines vert acide doivent être des **cônes arrondis/bombés épais** (`>= 3–4 cm` réels à la base), bien ancrés dans `Body_Angry` et `Arms_Fists_L/R`.
  - 2. **Ancrage strict du cristal sommital (`Crown_SpikesCrystal`) :** le cristal jaune-or doit être **physiquement enfoncé et enserré** par les 5 griffes sombres du calice — zéro flottement autorisé.
  - 3. **Zéro transparence verre & zéro map Emissive GLTF :** la brillance du cristal (`#FFD840`) et des épines acides (`#A6FF38`) vient uniquement de couleurs saturées + `Roughness` basse (`~0,18`) dans le PBR `512×512`, pour éviter tout bug `SurfaceAppearance` ou surcharge mobile.
  - 4. **Dégagement en garde de boxe (`Arms_Fists_L/R`) :** lors du rigging, placer les pivots d'épaules légèrement vers l'extérieur en V pour que les poings levés ne traversent ni les crocs de la bouche ni les 6 épines latérales pendant les secousses d'arrachage (`±18°`).
  - 5. **Bouche & sourcils avancés en `+X` :** les yeux jaunes, les sourcils `Brow_Angry` et les 4 crocs blancs doivent ressortir nettement en avant du bulbe (faces de jonction fermées proprement) pour rester expressifs même à `40–50` studs dans la `WeedZone`.
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/06_RonceRage/`) :**
  - `docs/preparation_10_herbes_criardes/images/06_RonceRage/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/RonceRage_3q.png`, `docs/previews/expansion_v1/lot2/blender/RonceRage_4views.png`, `docs/previews/expansion_v1/lot2/blender/RonceRage_anim_panic.gif`, `docs/previews/expansion_v1/lot2/blender/RonceRage_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/RonceRage/Portrait_RonceRage.png`

#### `07_CramponPousse` (`CramponPousse` — Lot 2)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/07_CramponPousse/fiche_variations.md` (`80` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Pans du bandeau à l'arrière (`Bandana_Crest`) :** Garder les 2 pans courts, épais et rigides (jamais de ruban plat/fin qui risque de traverser le dos ou la crête en animation).
  - 2. **Ancrage des bras-lianes au sol (`Arms_Grip_L/R`) :** Les avant-bras doivent arriver proprement dans le tertre fissuré à `Y = 0` en pose neutre/défi tout en possédant des extrémités fermées propres (`poings-racines`) pour la pose `12_pose_cri_sortie_terre` et la vue explosée `15`.
  - 3. **5 racines-griffes (`Roots_Claws`) :** Fusionner proprement les 5 griffes sous la base de `Body_Sturdy` avec une face de raccord nette, afin que le décollage hors de `Roots_CrackedMound` soit ultra-propre à `100 %`.
  - 4. **Fissures du tertre (`Roots_CrackedMound`) :** Sculpter uniquement 3–4 grosses failles lisibles en silhouette + renforcer le contraste des fissures dans la texture PBR `512×512` (ne pas surcharger en micro-cailloux géométriques).
  - 5. **Expressions faciales (`Body_Sturdy`) :** Yeux et bouche bien avancés sur la face `+X` (zéro enfoncement dans le bulbe), lisibles de loin sur écran téléphone `800×360`.
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/07_CramponPousse/`) :**
  - `docs/preparation_10_herbes_criardes/images/07_CramponPousse/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot2/blender/`) :** `docs/previews/expansion_v1/lot2/blender/CramponPousse_3q.png`, `docs/previews/expansion_v1/lot2/blender/CramponPousse_4views.png`, `docs/previews/expansion_v1/lot2/blender/CramponPousse_anim_panic.gif`, `docs/previews/expansion_v1/lot2/blender/CramponPousse_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot2/CramponPousse/Portrait_CramponPousse.png`

#### `08_ChocRacine` (`ChocRacine` — Lot 3)
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/08_ChocRacine/fiche_variations.md` (`83` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Ancrage solide de `DNA_Antenna` (critique) :** L'ornement ADN au sommet ne doit **jamais flotter** dans le vide. Modéliser systématiquement **2 petites tiges cylindriques épaisses** reliant la base de l'anneau ADN au sommet de `Lightning_Crown` (fusion propre ou contact profond).
  - 2. **Épaisseur des 6 feuilles-éclairs (`Lightning_Crown`) :** Les pointes en zigzag peuvent devenir trop fines ou crénelées sur mobile si elles sont aplaties. Garder des sections épaisses (`>= 3–4 cm` réels), des arêtes doucement biseautées et `Shade Smooth` intégral (zéro look low-poly cassé).
  - 3. **Articulation de la mâchoire (`Jaw_Drop`) :** Prévoir une cavité buccale fermée et propre à l'intérieur de `Body_Shock` (fond sombre + langue stylisée) afin qu'à `-25°` ou `-40°` d'ouverture (approche, arrachage, cri-fusée) aucun trou ni face inversée n'apparaisse.
  - 4. **Zéro `Emissive` GLTF & Zéro transparence :** Reproduire la sensation de charge électrique par un fort contraste albedo (indigo sombre vs cyan `#36EEFF` et jaune `#FFE838`) + `Roughness` basse (`0.18`) sur les éclairs et l'anneau ADN ; réserver les étincelles dynamiques au `VFXManager` client (`FB_GlitchPixel`, `FB_ShockRing`).
  - 5. **Compatibilité Animation Procédurale (`WeedAnimationClips`) :**
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/08_ChocRacine/`) :**
  - `docs/preparation_10_herbes_criardes/images/08_ChocRacine/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/ChocRacine_3q.png`, `docs/previews/expansion_v1/lot3/blender/ChocRacine_4views.png`, `docs/previews/expansion_v1/lot3/blender/ChocRacine_anim_panic.gif`, `docs/previews/expansion_v1/lot3/blender/ChocRacine_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/ChocRacine/Portrait_ChocRacine.png`

#### `09_DivaFleur` (`DivaFleur` — Lot 3 (alias `MandragoreDoree`))
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/09_DivaFleur/fiche_variations.md` (`70` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Cils & lunettes papillon :** ne jamais faire de cils fins en alpha ou filaires → sculpter **2 virgules épaisses propres** par œil ; les lunettes papillon doivent être épaisses (`>= 3 cm` réels), opaques brillantes (reflet peint, zéro transparence verre) et plaquées sans flottement au-dessus des yeux.
  - 2. **Collerette-boa 7 pétales (`Petal_Boa`) :** garder **7 gros pétales charnus bombés** (`>= 4 cm` d'épaisseur, `~450` tris au total) avec dégradé or/magenta/crème peint dans l'atlas `512×512`. Bien dégager la face `+X` pour que le visage reste lisible de face et de 3/4.
  - 3. **Diadème or & rubis (`Crown_Tiara`) :** pointes épaisses arrondies (style figurine vinyle robuste), serti solide sur le crâne sans tige fragile.
  - 4. **Pose des bras & zéro clipping :** lors de la pose tragique « main au front » (`10_pose_approche_reaction`), garder une marge de `4–5 cm` devant les lunettes/cils pour éviter toute pénétration de maillage dans le visage ou le diadème.
  - 5. **Tertre + 4 racines dorées (`Roots_GoldMound`) :** les 4 racines dorées doivent sortir nettement de la terre et poser à plat (`minY = 0.000`) avec face inférieure fermée proprement (visible lors de la pirouette `12_pose_cri_sortie_terre` et sur `15_vue_explosee_pieces`).
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/09_DivaFleur/`) :**
  - `docs/preparation_10_herbes_criardes/images/09_DivaFleur/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/DivaFleur_3q.png`, `docs/previews/expansion_v1/lot3/blender/DivaFleur_4views.png`, `docs/previews/expansion_v1/lot3/blender/DivaFleur_anim_panic.gif`, `docs/previews/expansion_v1/lot3/blender/DivaFleur_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/DivaFleur/Portrait_DivaFleur.png`

#### `10_TruffeRoi` (`TruffeRoi` — Lot 3 (alias `TruffeSkibidi`))
- **Couverture :** **Vue Maître 3/4 Avant uniquement (`1/19` PNG)** (`01_principal_3q_avant.png`) + `planche_comparative_06_a_10.png` & `planche_comparative_01_a_10.png`
- **Fiche :** `docs/preparation_10_herbes_criardes/images/10_TruffeRoi/fiche_variations.md` (`85` lignes)
- **Points d'attention 3D & échelle (fiche) :**
  - 1. **Pépites d'or du dôme (`Mushroom_Dome`) :** limiter la géométrie 3D à **6–8 grosses pépites bombées lisses** bien incrustées dans le dôme (jamais de dizaines de micro-cailloux qui exploseraient le budget triangles) ; peindre les micro-éclats dorés et la texture truffe dans l'atlas `512×512`.
  - 2. **Lamelles cyan sous le dôme :** ne pas sculpter 40 lamelles fines (aliasing mobile et surcoût tris) ; utiliser un anneau inférieur galbé lisse avec **12 à 16 légères ondulations radiales douces** + contraste peint `ColorMap`/`NormalMap` cyan lumineux (`Roughness 0,20`, zéro map Emissive).
  - 3. **Cape-feuille (`Cape_Leaf`) :** sculpter comme **1 seul volume épais incurvé** (`~220` tris, épaisseur `>= 3 cm` réels) avec léger décalage arrière (`-X`) pour éviter tout clipping dans `Body_Stem` lors de l'étirement `Scale Y` ou de la rotation `LookAtPlayer`.
  - 4. **Couronne basculante (`Crown_Royal`) :** placer son pivot exactement au centre-bas de la base de la couronne sur le sommet du dôme (`Attach_Crown`), en fermant la calotte du dôme sous la couronne afin qu'aucun trou n'apparaisse quand la couronne bascule de `30–40°` à `45 %` d'arrachage ou vole au-dessus de la tête dans `12_pose_cri_sortie_terre`.
  - 5. **Monocle sans transparence lourde (`Monocle_Shades`) :** zéro `Glass` ou transparence empilée mobile ; modéliser un anneau doré épais proprement plaqué devant l'œil droit (`+X`, zéro chaîne fine pendante qui traverse le visage) avec un disque opaque brillant bleu-glace/reflet diagonal peint (`Roughness 0,12`).
- **Chemins exacts des `1` images de référence (`docs/preparation_10_herbes_criardes/images/10_TruffeRoi/`) :**
  - `docs/preparation_10_herbes_criardes/images/10_TruffeRoi/01_principal_3q_avant.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_06_a_10.png`, `docs/preparation_10_herbes_criardes/images/planche_comparative_01_a_10.png`
- **Previews Blender v206 (`docs/previews/expansion_v1/lot3/blender/`) :** `docs/previews/expansion_v1/lot3/blender/TruffeRoi_3q.png`, `docs/previews/expansion_v1/lot3/blender/TruffeRoi_4views.png`, `docs/previews/expansion_v1/lot3/blender/TruffeRoi_anim_panic.gif`, `docs/previews/expansion_v1/lot3/blender/TruffeRoi_exploded.png`
- **Portrait UI v206 :** `blender/assets/expansion_v1/lot3/TruffeRoi/Portrait_TruffeRoi.png`

### 5.1 Alias Hérités (`GameConfig.WEED_LEGACY_ALIASES`, Rework `v119–v125`)

- **`HerbeHurlante` → `Paniquille` :** Réf concept `moodboard/images/04_hub_herbes_machine_adn.jpg` • Previews Rework 3D (`7` fichiers) : `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_3q.png`, `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_4views.png`, `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_AFTER_Studio_Live.png`, `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_BEFORE_Studio.jpg`, `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_pull_live.gif`, `docs/previews/rework_3d/17_HerbeHurlante/HerbeHurlante_turntable_360.gif`, `docs/previews/rework_3d/17_HerbeHurlante/_chk_pull_mid.png`
- **`RonceBrainrot` → `RonceRage` :** Réf concept `moodboard/images/04_hub_herbes_machine_adn.jpg` • Previews Rework 3D (`7` fichiers) : `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_3q.png`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_4views.png`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_Studio_Edit.jpg`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_AFTER_Studio_Live.png`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_BEFORE_Studio.jpg`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_pull_live.gif`, `docs/previews/rework_3d/18_RonceBrainrot/RonceBrainrot_turntable_360.gif`
- **`MandragoreDoree` → `DivaFleur` :** Réf concept `moodboard/images/04_hub_herbes_machine_adn.jpg` • Previews Rework 3D (`7` fichiers) : `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_3q.png`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_4views.png`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_Studio_Edit.jpg`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_AFTER_Studio_Live.png`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_BEFORE_Studio.jpg`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_pull_live.gif`, `docs/previews/rework_3d/19_MandragoreDoree/MandragoreDoree_turntable_360.gif`
- **`TruffeSkibidi` → `TruffeRoi` :** Réf concept `moodboard/images/04_hub_herbes_machine_adn.jpg` • Previews Rework 3D (`7` fichiers) : `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_3q.png`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_4views.png`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_Studio_Edit.jpg`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_AFTER_Studio_Live.png`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_BEFORE_Studio.jpg`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_pull_live.gif`, `docs/previews/rework_3d/20_TruffeSkibidi/TruffeSkibidi_turntable_360.gif`

---

## 6. Note de Synthèse pour l'Audit M1B & la Passe Qualité (M2–M5)

1. **Complétude de référence :** `22/56` personnages disposent d'une couverture photographique 2D complète (`15` plantes expansion + `5` zombies expansion + `2` herbes expansion). Les `27` personnages à vue maître unique ou moodboard (`4` Base 6 plantes, `7` Base 10 zombies, `9` zombies expansion `07..15`, `7` herbes expansion `04..10`) s'appuient sur leur vue maître `01_principal_3q_avant.png` / `fusion_A` + leurs planches comparatives + leurs fiches détaillées `fiche_variations.md` (qui verrouillent déjà proportions, dos/côtés, risques 3D et palettes A/B/C).
2. **Point d'attention critique Herbes Criardes :** `ETAT_REPRISE_IMAGES.md` + `PLAN_10_HERBES_CRIARDES.md` prévoyaient déjà des tailles de `2.0–3.5 st`, mais les modèles v206 ont atterri entre **`1.82` et `3.53 st`** (`RougiPousse` `1.82 st` -> `1.55 st` avec `randomScale=0.85`). En M5, relever les tailles des petites herbes et vérifier la lisibilité mobile `800×360` face aux anciennes herbes (`2.50–2.87 st`) et au joueur (`~5.2 st`).
3. **Point d'attention critique Zombies Base 10 :** Auditer en M1B le BBox Studio `Z ~ 78.5–80 st` des 10 zombies Base 10 (absente sur les 15 zombies expansion).
