# Inventaire & Manifeste des Assets Nano Banana 3 (`assets_nano_banana_3/`)

> **Total extrait & vérifié :** **`83` PNG RGBA finaux** dans `finaux/` + **`6` planches contact** dans `finaux/contact_sheets/` (`sheet_frames.png`, `sheet_icons.png`, `sheet_cards_badges.png`, `sheet_frutiger_aero.png`, `sheet_portraits_plants.png`, `sheet_portraits_zombies_weeds.png`).  
> **Origine :** **`77 / 83`** issus directement des **`14` planches Nano Banana 3** générées (`sources_raw/nb3_*.png`) • **`6 / 83`** en fallback temporaire suite à l'erreur quota `HTTP 429 RESOURCE_EXHAUSTED` sur la planche #14 (`nb3_grid_portraits_plants_4.png`, reset annoncé ~05h36).

---

## 1. Structure du Dossier Isolé
- `prompts/PROMPTS_NB3.md` & `prompts/prompts_manifest.json` : les `15` prompts complets Nano Banana 3 archivés.
- `sources_raw/` : `14` planches sources brutes générées par Nano Banana 3 (`1024×1024` et `1248×832`).
- `rejetes/` : `9` versions initiales rejetées après inspection visuelle des planches contact (poche magenta dans fenêtre étal `Icon_Hud_Shop`, poches intérieures `ZombieCatapulte`/`ZombieTitanChantier`, sol studio gris sur v1 des 3 plantes fallback et dégradé sombre sur v1 des 3 herbes).
- `finaux/` : `83` PNG RGBA détourés, déspillés et normalisés (`assets_manifest.json`).

## 2. Remplacement Quota `HTTP 429` sur Planche #14 (`nb3_grid_portraits_plants_4.png`)
- **Portraits temporaires propres (`film_transparent = True` ou détourage studio propre) :**
  - `Portrait_BananeGlissade.png`, `Portrait_RafflesiaToxique.png`, `Portrait_DragonfruitOmega.png` (rendus transparents Blender 5.3 de nos kits 3D réels).
  - `Portrait_Weed_Paniquille.png`, `Portrait_Weed_PitiePousse.png`, `Portrait_Weed_TruffeRoi.png` (issus des maîtres Nano Banana 3 déjà présents dans `docs/preparation_10_herbes_criardes/`).
- **Prompt prêt à relancer dès réinitialisation quota (`~05h36`) :** archivé dans `prompts/PROMPTS_NB3.md` (Planche #14) et `prompts/prompts_manifest.json` (`id: nb3_14_portraits_plants_4_and_weeds`).

## 3. Répartition par Catégorie (`finaux/`)
- `finaux/frames/` (`13` PNG) : `Panel_GW2_Steel`, `Panel_GW2_Inset`, `Slot_GW2_Gold`, `WoodPlank_GW2`, `Btn_GW2_Green`, `Btn_GW2_Gold`, `Btn_GW2_Slate`, `Btn_GW2_Red`, `Btn_GW2_Close`, `HoloPedestal_GW2`, `Deco_LeafSprig_GW2`, `Deco_Sunburst_GW2`, `Deco_Ribbon_Badge`.
- `finaux/icons/` (`14` PNG) : `Icon_BrainCash`, `Icon_OrganParts`, `Icon_VieJardin`, `Icon_Vague`, `Icon_CoupDeJus`, `Icon_CapsuleRare`, `Icon_Hud_Labo`, `Icon_Hud_Shop`, `Icon_Hud_Bonus`, `Icon_Hud_Quetes_Codex`, `Icon_Tool_Pelle`, `Icon_Tool_Arrosoir`, `Icon_OrbeSolaire`, `Icon_Lock_Padlock`.
- `finaux/cards_badges/` (`22` PNG) : `Icon_Organ_{Hat,Head,Stem,Limbs,Core,Base}`, `Icon_Elem_{Feu,Gel,Acide,Brainrot,Neutre}`, `Badge_Rarity_{Commun,Rare,Epique,Legendaire,Mythique,Brainrot}`, `Icon_Boss_Mondial`, `Badge_League_{Graine,Or,Brainrot}`, `Icon_Trophy_HybridContest`.
- `finaux/frutiger_aero/` (`4` PNG) : `Panel_Frutiger_Glass`, `Deco_Frutiger_Bubbles`, `Btn_Frutiger_AquaPill`, `Bg_Frutiger_CausticWater`.
- `finaux/portraits/plants/` (`21` PNG) : les `21` plantes complètes (`TournesolSkibidi` → `DragonfruitOmega`).
- `finaux/portraits/zombies/` (`6` PNG) & `finaux/portraits/weeds/` (`3` PNG).
