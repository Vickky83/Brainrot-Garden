# Pack de Prompts Nano Banana 3 (`image-generator`) — Refonte VFX Brainrot Garden

> **Total d'appels API Nano Banana 3 :** **20 appels** (`12` flipbooks `4×4`, `5` traînées/faisceaux seamless, `3` grilles `2×2` découpées en `12` sprites/icônes unitaires + variantes `#FFFFFF`).
> **Style imposé :** Cartoon Premium (*PvZ Garden Warfare* / *Mix Anguleux-Lisse*), traits francs lisibles à `800×360` mobile, zéro bouillie procédurale ni fumée grise photoréaliste.
> **Extraction RGBA :**
> - `luma_black` : fond `#000000` pur + formes `#FFFFFF` tintables -> extraction luminance anti-aliasée + RGB forcé à `(255, 255, 255)`.
> - `magenta_key` : fond `#FF00FF` pur -> floodfill BFS depuis bords + despill magenta + variante `#FFFFFF` générée automatiquement pour les assets Frutiger Aero.

---

## 1. Flipbooks 4×4 (12 appels)

| # | ID | Résolution Finale | Mode Chroma | Fichier Brut (`sources/`) | Fichiers Finaux (`finales/flipbooks/`) | Usage Familles |
|---:|:---|:---|:---|:---|:---|:---|
| 1 | `FB_PeaPop_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_PeaPop_4x4.png` | `FB_PeaPop_4x4.png` (`#FFFFFF`) | `F01`, `F03` |
| 2 | `FB_MuzzleStar_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_MuzzleStar_4x4.png` | `FB_MuzzleStar_4x4.png` (`#FFFFFF`) | `F01`, `F02` |
| 3 | `FB_CartoonFireBlast_4x4` | `1024×1024` (`256`/cell) | `luma_black` | `raw_FB_CartoonFireBlast_4x4.png` | `FB_CartoonFireBlast_4x4.png` (`#FFFFFF`) | `F02`, `F05` |
| 4 | `FB_IceCristalShatter_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_IceCristalShatter_4x4.png` | `FB_IceCristalShatter_4x4.png` (`#FFFFFF`) | `F02`, `F03`, `F10` |
| 5 | `FB_AcidToxicBubble_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_AcidToxicBubble_4x4.png` | `FB_AcidToxicBubble_4x4.png` (`#FFFFFF`) | `F02`, `F04` |
| 6 | `FB_HealLeafCross_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_HealLeafCross_4x4.png` | `FB_HealLeafCross_4x4.png` (`#FFFFFF`) | `F02`, `F07` |
| 7 | `FB_PopcornBurst_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_PopcornBurst_4x4.png` | `FB_PopcornBurst_4x4.png` (`#FFFFFF`) | `F02` |
| 8 | `FB_SonicPulseRing_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_SonicPulseRing_4x4.png` | `FB_SonicPulseRing_4x4.png` (`#FFFFFF`) | `F02`, `F05`, `F09` |
| 9 | `FB_MagnetGlitchArc_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_MagnetGlitchArc_4x4.png` | `FB_MagnetGlitchArc_4x4.png` (`#FFFFFF`) | `F02`, `F09`, `F10` |
| 10 | `FB_ShockRingCartoon_4x4` | `512×512` (`128`/cell) | `luma_black` | `raw_FB_ShockRingCartoon_4x4.png` | `FB_ShockRingCartoon_4x4.png` (`#FFFFFF`) | `F02`, `F04`, `F05`, `F06`, `F09` |
| 11 | `FB_JuiceOverdrive_4x4` | `1024×1024` (`256`/cell) | `luma_black` | `raw_FB_JuiceOverdrive_4x4.png` | `FB_JuiceOverdrive_4x4.png` (`#FFFFFF`) | `F09` |
| 12 | `FB_FrutigerBubbles_4x4` | `512×512` (`128`/cell) | `magenta_key` | `raw_FB_FrutigerBubbles_4x4.png` | `FB_FrutigerBubbles_4x4.png` (Irisé) + `FB_FrutigerBubbles_White_4x4.png` (`#FFFFFF`) | `F10`, `F07` |

---

## 2. Traînées & Faisceaux Seamless U (5 appels)

| # | ID | Résolution Finale | Aspect Ratio Appel | Mode Chroma | Fichier Brut (`sources/`) | Fichier Final (`finales/trails/`) |
|---:|:---|:---|:---|:---|:---|:---|
| 13 | `TR_CleanStreak` | `256×256` | `1:1` | `luma_black` | `raw_TR_CleanStreak.png` | `TR_CleanStreak.png` (`#FFFFFF`) |
| 14 | `TR_BeamTexture` | `512×256` | `16:9` | `luma_black` | `raw_TR_BeamTexture.png` | `TR_BeamTexture.png` (`#FFFFFF`) |
| 15 | `TR_AcidTrail` | `256×256` | `1:1` | `luma_black` | `raw_TR_AcidTrail.png` | `TR_AcidTrail.png` (`#FFFFFF`) |
| 16 | `TR_GelTrail` | `256×256` | `1:1` | `luma_black` | `raw_TR_GelTrail.png` | `TR_GelTrail.png` (`#FFFFFF`) |
| 17 | `TR_SonicRibbon` | `256×256` | `1:1` | `luma_black` | `raw_TR_SonicRibbon.png` | `TR_SonicRibbon.png` (`#FFFFFF`) |

---

## 3. Grilles 2×2 — Sprites Unitaires & Icônes Pop/UI (3 appels → 16 fichiers finaux)

| # | ID Grille | Mode Chroma | Fichier Brut (`sources/`) | Quadrants → Fichiers Finaux |
|---:|:---|:---|:---|:---|
| 18 | `SP_FrutigerAero_2x2` | `magenta_key` | `raw_SP_FrutigerAero_2x2.png` | • TL : `SP_FrutigerBubble_Prism.png` (`512×512`) + `SP_FrutigerBubble_White.png`<br>• TR : `SP_WaterDroplet_Clean.png` (`256×256`) + `SP_WaterDroplet_White.png`<br>• BL : `SP_PrismaticGlint.png` (`256×256`) + `SP_PrismaticGlint_White.png`<br>• BR : `SP_CrystalFacet_Prism.png` (`256×256`) + `SP_CrystalFacet_White.png` |
| 19 | `SP_CombatSprites_2x2` | `luma_black` | `raw_SP_CombatSprites_2x2.png` | • TL : `SP_ShardDiamond.png` (`256×256`, `#FFFFFF`)<br>• TR : `SP_ChompBiteArc.png` (`256×256`, `#FFFFFF`)<br>• BL : `SP_ShockStarburst.png` (`256×256`, `#FFFFFF`)<br>• BR : `SP_HealingLeaf.png` (`256×256`, `#FFFFFF`) |
| 20 | `IC_PopBadges_2x2` | `magenta_key` | `raw_IC_PopBadges_2x2.png` | • TL : `IC_CritStarBadge.png` (`256×256`)<br>• TR : `IC_ShieldBreak.png` (`256×256`)<br>• BL : `IC_ScreamBurst.png` (`256×256`)<br>• BR : `IC_CashSpark.png` (`256×256`) |

---

## 4. Rappel des Prompts complets

Les prompts exacts et complets prêts pour `image-generator` sont stockés dans [NANO_BANANA_3_PROMPTS.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/textures/prompts/NANO_BANANA_3_PROMPTS.json).
Pour lancer le post-traitement dès que les 20 images brutes sont déposées dans `textures/sources/` :
```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\5.3\python\bin\python.exe" "c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau\textures\scripts\process_vfx_textures.py"
```

---

## 5. Archive Reroll Optionnel Post-Quota (`optional_reroll_after_quota` — `SP_FrutigerAero_2x2_v2`)

> **Note de transparence (Quota HTTP 429 & Récupération Déterministe) :**
> Lors de la vague de génération, `Nano Banana 3` a atteint son plafond de quota HTTP 429 (`3h38m35s` après 32 générations). L'ancienne source `raw_SP_FrutigerAero_2x2.png` (sauvegardée dans `rejetees/rej_SP_FrutigerAero_2x2_v1.png`) souffrait d'une dominante rose/magenta `#FF00FF` dans le verre translucide de la bulle et sur les franges de l'éclat prismatique.
> Plutôt que d'attendre 3h38m, `process_vfx_textures.py` applique une **récupération Straight RGBA déterministe** (despill cyan `#68EEFF`, alpha verre creux `0.22–0.45` / reflets `0.85–1.0`, feathering radial `r <= g` sur `SP_PrismaticGlint` et neutralisation totale des halos lavande sur `FB_FrutigerBubbles_4x4`).
> Le prompt `#000000` ci-dessous (identique à la clé JSON `optional_reroll_after_quota`) reste archivé prêt à l'emploi si un reroll optionnel est souhaité après réinitialisation du quota :

- **ID :** `SP_FrutigerAero_2x2_v2` (remplace optionnellement `SP_FrutigerAero_2x2`)
- **Statut :** `archived_pending_quota` • **Aspect Ratio :** `1:1` • **Fond :** `#000000` noir pur (supprime toute pollution magenta)
- **Prompt prêt à lancer :**
```text
2D game VFX sprite sheet, strict 2x2 grid (2 columns by 2 rows, 4 equal square quadrants), ONE standalone glossy 2000s Frutiger Aero stylized sprite centered cleanly inside each quadrant with generous empty #000000 black margin around each sprite. Top-Left quadrant: glossy translucent crystal aqua-cyan (#68EEFF) Frutiger Aero glass sphere bubble with bright pure #FFFFFF curved window specular highlight, luminous aqua-cyan rim and subtle mint-ice-rainbow sheen (ZERO pink/magenta cast inside glass). Top-Right quadrant: crisp stylized cartoon water droplet teardrop in bright clear aqua-cyan glass (#68EEFF) with pure #FFFFFF specular highlight. Bottom-Left quadrant: razor-sharp 4-point diamond prismatic star glint with pure #FFFFFF bright core and soft ice-cyan-aqua flare rays (ZERO purple/magenta fringe). Bottom-Right quadrant: stylized faceted crystal diamond shard with crisp geometric bevels, pure #FFFFFF specular edge and bright aqua-cyan prism facets. Pure flat solid #000000 pitch-black background (completely uniform #000000, NO magenta, NO pink background, NO grid lines, NO borders, NO text, NO numbers).
```
