# 🎬 `anim test non utilisée` — Prototypes & Vidéos Animations V2 (*Brainrot Garden*)

> ⚠️ **DOSSIER DE TEST ISOLÉ — NON UTILISÉ PAR LE JEU**  
> Aucun fichier de ce dossier n'est chargé par Rojo (`default.project.json`), Roblox Studio (`Jardin1212`), `src/` ni `blender/`. Ce dossier sert uniquement à **visionner, reviewer et archiver** les prototypes d'animations V2 avant décision d'intégration ou suppression.

---

## 1. Vidéos d'aperçu 30 FPS (`previews_video/`)
- **Showcase 8 personnages ensemble (`1280×640`) :** [`previews_video/00_TOUS_LES_8_PERSONNAGES_SHOWCASE.mp4`](previews_video/00_TOUS_LES_8_PERSONNAGES_SHOWCASE.mp4)
- **6 Plantes pilotes (`768×512` — *Idle → Attaque → Spéciale → Coup de Jus → Dégâts → Mort → Victoire*) :**
  1. [`previews_video/01_RafflesiaToxique.mp4`](previews_video/01_RafflesiaToxique.mp4)
  2. [`previews_video/02_PimentTurbo.mp4`](previews_video/02_PimentTurbo.mp4)
  3. [`previews_video/03_BambouSniper.mp4`](previews_video/03_BambouSniper.mp4)
  4. [`previews_video/04_DioneeCroqueuse.mp4`](previews_video/04_DioneeCroqueuse.mp4)
  5. [`previews_video/05_MaisPopcorn.mp4`](previews_video/05_MaisPopcorn.mp4)
  6. [`previews_video/06_LotusCristal.mp4`](previews_video/06_LotusCristal.mp4)
- **Zombie 17 os continu & Herbe Criarde :**
  7. [`previews_video/07_ZombieBasique.mp4`](previews_video/07_ZombieBasique.mp4)
  8. [`previews_video/08_Paniquille_HerbeCriarde.mp4`](previews_video/08_Paniquille_HerbeCriarde.mp4)

## 2. Clips Roblox Bakés 30 FPS & Prototypes Luau (`prototypes_luau/`)
- [`prototypes_luau/PlantAnimationClips_V2.luau`](prototypes_luau/PlantAnimationClips_V2.luau) — clips 30 FPS bakés depuis Blender (`0.0°` seam de boucle, `0` erreur `selene`)
- [`prototypes_luau/PlantAnimProfilesV2.luau`](prototypes_luau/PlantAnimProfilesV2.luau) & [`prototypes_luau/PlantAdditiveStatesV2.luau`](prototypes_luau/PlantAdditiveStatesV2.luau)
- [`prototypes_luau/ZombieAnimClipsV2.luau`](prototypes_luau/ZombieAnimClipsV2.luau) (`17` os continu, boiterie 56/44 %, `Shin <= 0`)
- [`prototypes_luau/WeedScreamAnimV2.luau`](prototypes_luau/WeedScreamAnimV2.luau) (`6` états Herbes criardes)
- [`prototypes_luau/LabSpecialMomentsV2.luau`](prototypes_luau/LabSpecialMomentsV2.luau) & [`prototypes_luau/FrutigerAeroAnimMod.luau`](prototypes_luau/FrutigerAeroAnimMod.luau)
- Rapport de tests (`263/263` assertions `lune`, `0` erreur `selene`/`stylua`) : [`verification/luau_test_report.md`](verification/luau_test_report.md)

## 3. Storyboards, Scènes `.blend` Animées & Documentation
- **Review complète en 10 sections :** [`REVIEW_MATINALE_VICTORIA.md`](REVIEW_MATINALE_VICTORIA.md)
- **Plan d'intégration non appliqué :** [`integration/PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md`](integration/PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md)
- **11 planches storyboards + 3 rejets + prompts Nano Banana 3 :** [`storyboards/00_INDEX_STORYBOARDS_ET_MAPPING.md`](storyboards/00_INDEX_STORYBOARDS_ET_MAPPING.md)
- **8 scènes `.blend` animées + script de bake :** `blender_bake_v2/`
- **Fiches de concurrence d'agents (Agent A / B / Critique / Juge / Technique / Coordinateur) :** `concurrence/`
- **Références Garden Warfare analysées (0 copie PvZ) :** [`docs/00_INDEX_REFERENCES_GW.md`](docs/00_INDEX_REFERENCES_GW.md)
