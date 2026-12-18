# F10 — Météo, Ambiance, Catégories & Frutiger Aero

- **Statut** : `PRÉPARATION & SPÉCIFICATION (en attente arbitrage Coordinateur — non appliqué en production)`
- **Cible** : Charte Juice Niveau 4 (`JuiceConfig.DEFAULT_MODE = "B"`), Mobile `800×360` (`ScreenGui 705×280`), modes `Élevé` & `Léger`
- **Références Garden Warfare** : `gw1-08` (lumière volumétrique et contraste chromatique de carte), `gw1-11` (brume lisible sans voiler la ligne de combat), `gw1-12` (lignes de pluie directionnelles fines), `gw2-x2` (reflets prismatiques néon sur surface propre), `gw2-x3` (aura de catégorie sur silhouette), `bfn-05` (halo atmosphérique d'événement global non bloquant)
- **Principe transposé (sans copier PvZ)** : séparer strictement la **couche atmosphérique périphérique** (ciel, brume haute `FogStart >= 140`, gouttes/bulles glossy translucides) du **plancher tactique mat-velouté** (`roughness 0.72–0.92` conservé sur terrain et plantes), pour que les 10 météos et 4 catégories enrichissent la signature Frutiger Aero / Brainrot sans jamais réduire le contraste des projectiles ou zombies.

---

## 1. État Actuel Constaté (`WeatherVisuals.luau`, `VFXConfig.luau`, `VFXAssets.luau`)

1. **Bug de texture dans `WeatherVisuals.luau` (lignes 491–576)** :
   - `configureParticles()` initialise `particleEmitter.Texture = ""` (ligne 509).
   - Seul le type `"Mist"` reçoit un asset existant (`SparkleBubble`), laissant **`Rain`, `Gold`, `Glitch`, `Wind` et `Sun` sur la particule carrée blanche par défaut du moteur**.
   - Les ancres `emitterAnchor` (`46×1×46 st` à `+20Y`) et `groundAnchor` (`42×0.5×42 st` à `-1.5Y`) émettent sans différenciation fine entre goutte propre, bulle Frutiger Aero prismatique, fragment cristal ou étincelle glitch.
2. **Les 10 Météos (`GameConfig.LOCAL_WEATHERS` & `GLOBAL_WEATHERS`)** :
   - **6 Locales** : `PluieFrutigerAero` (`Rain`, `#41D7FF`, `Boost FrutigerAero`, arrosage gratuit), `PluieOrbes` (`Gold`, `#FFD43A`, `orbMultiplier = 2.0`), `BrouillardViolet` (`Mist`, `#AF5FFF`, `Boost Cristal`), `SprintZombie` (`Wind`, `#FF5F48`, vitesse zombie `×1.25`), `BoostSolaire` (`Sun`, `#FFC341`, récolte `×1.5`), `BrainrotOverdrive` (`Glitch`, `#EB41FF`, `Boost BrainrotCore`).
   - **4 Globales** : `OrageCyberpunk` (`Glitch`, `#FF41A5`, `Boost Cyberpunk`, flash éclair toutes les `3.8 s`), `EclipseBrainrot` (`Mist`, `#CD4BFF`, `Boost BrainrotCore`), `PluieCristal` (`Rain`, `#91EBFF`, `Boost Cristal`), `SoleilFrutiger` (`Sun`, `#41D2FF`, `Boost FrutigerAero`).
3. **Les 4 Catégories Esthétiques (`VFXConfig.CATEGORIES` & `VFXAssets.Materials`)** :
   - `BrainrotCore` (`MaterialVariant = BG_BrainrotCore`, base `SmoothPlastic`, `#5AFF50`), `FrutigerAero` (`BG_FrutigerAero`, base `Plastic`, `#62E87A`), `Cyberpunk` (`BG_Cyberpunk`, base `Metal`, `#00F0FF`), `Cristal` (`BG_Cristal`, base `Ice`, `#FFFFFF`).
   - Règle matériaux verrouillée : le terrain et la base organique des plantes conservent un rendu **mat-velouté (`roughness 0.72–0.92`)**, tandis que les **bulles Frutiger Aero, gouttes d'eau et reflets prismatiques** sont **glossy/iridescents et translucides (`Transparency 0.35..0.75`)** sans bloquer les 4 catégories.

---

## 2. Comparatif des Candidats : Agent A vs Agent B

### Candidat A — *Fidèle Amélioré (« Textures Propres & Bulles Classiques »)*
- **Intention** : Remplacer immédiatement `Texture = ""` dans `WeatherVisuals.luau` avec les sprites dédiés (`SP_WaterDroplet_Clean`, `SP_FrutigerBubble_Prism`, `SP_PrismaticGlint`, `FB_MagnetGlitchArc_4x4`, `FB_IceCristalShatter_4x4`), garder les volumes d'ancres actuels (`46×1×46` et `42×0.5×42`), et calibrer des `NumberSequence` translucides sans changer l'éclairage global.
- **Chronologie (cycle continu)** :
  - `0.00–0.45 s` : Apparition `Atmosphere` (`Density 0.24..0.48`) + fade-in émetteurs ciel/sol.
  - `0.45 s+` : Émission régulière selon `particleKind` (`Rain`, `Gold`, `Mist`, `Wind`, `Sun`, `Glitch`). Pour `OrageCyberpunk`, flash contrôlé toutes les `3.80 s` (`0.12 s` montant, `0.28 s` descendant).
  - Transition fin : extinction `Enabled = false`, vidage naturel `<= 1.40 s`, retour calme `< 1.80 s`.
- **Limites constatées** : En `800×360`, les gouttes restent parfois trop uniformes entre `PluieFrutigerAero` et `PluieCristal`, et les 4 catégories `MaterialVariant` manquent de glints signature pour différencier visuellement `FrutigerAero` de `BrainrotCore` au premier coup d'œil.

### Candidat B — *Spectaculaire & Lisibilité Maximale (« Frutiger Aero Prismatique + Velours Tactique »)*
- **Intention** : Conserver intact le contraste mat-velouté du terrain et des organes de plantes (`roughness 0.72–0.92`, **`Metalness = 0` strictement verrouillé sur tous les `MaterialVariant`**, `0` reflet plastique/métal gras sur le sol) tout en superposant des **bulles Frutiger Aero glossy translucides** (`SP_FrutigerBubble_Prism` + `FB_FrutigerBubbles_4x4`, `Transparency 0.38..0.72`) dans la bande haute `Y = 6..18` (ancre `Y = +12.5`), des **gouttes aquatiques propres** (`SP_WaterDroplet_Clean`, étirement directionnel `VelocityInheritance = 0.08`, `Squash -0.25..0`), des **éclats prismatiques** (`SP_PrismaticGlint`, rotation douce) et des **halos de catégorie par `MaterialVariant` + micro-particules de parcelle** (`<= 2.0/s` en `Élevé`, **désactivés `catEm.Enabled = false` en `Léger`** selon `VFXConfig.QUALITY_PRESETS.Leger.allowAmbientCategoryParticles = false`).
- **Chronologie (cycle météo complet)** :
  - **Phase 1 — Annonce & Bascule Douce (`0.00–0.65 s`)** :
    - Son `AudioConfig` : `Weather_Alert` (`85820233393380`, volume `0.48`) sur transition globale ou locale majeure ; boucle `Amb_Rain` / `Amb_Storm` crossfadée sur `0.55 s` selon la météo (`Amb_Plot` au calme).
    - Bandeau atmosphérique haut hors zone gameplay + montée `Atmosphere` (`0.55 s`, `Quad.Out`) + onde de rosée sol `42×42` (`Transparency 0.65 → 1.0`).
  - **Phase 2 — Régime Établi par Famille Météo (boucle continue, `0.65 s+`)** :
    - **Pluies (`PluieFrutigerAero`, `PluieCristal`)** : Ciel `SP_WaterDroplet_Clean` (`#41D7FF` / `#91EBFF`, `Transparency 0.38..0.72`, `Speed 26..34`, `Squash -0.30`) + sol `FB_FrutigerBubbles_4x4` (micro-éclaboussures et bulles montantes glossy `SP_FrutigerBubble_Prism`, `Rate 6` en `Élevé` / `2.5` en `Léger`).
    - **Solaires & Or (`BoostSolaire`, `SoleilFrutiger`, `PluieOrbes`)** : Bulles irisées montantes `SP_FrutigerBubble_Prism` (`Transparency 0.42..0.75`) + scintillements `SP_PrismaticGlint` (`#FFC341`, `#41D2FF`, `#FFD43A`) + rubans solaires doux (`SP_HealingLeaf` / éclats or).
    - **Brumes (`BrouillardViolet`, `EclipseBrainrot`)** : Nappes basses hors ligne de vue (`Y = 2.0..9.0` en périphérie, `Y = 14.0+` au-dessus) avec `FB_FrutigerBubbles_4x4` + `SP_PrismaticGlint` (`#AF5FFF` / `#CD4BFF`), `FogStart >= 145` pour préserver la lecture à `90 st`.
    - **Vent & Glitch (`SprintZombie`, `BrainrotOverdrive`, `OrageCyberpunk`)** : Rubans de vent / arcs `FB_MagnetGlitchArc_4x4` (`#FF5F48`, `#EB41FF`, `#FF41A5`) + `SP_CrystalFacet_Prism` ; flash `OrageCyberpunk` plafonné à `ExposureCompensation +0.18` max pendant `0.10 s` toutes les `3.80 s` (jamais d'écran blanc aveuglant).
  - **Phase 3 — Accentuation Catégorie (`MaterialVariant` + Micro-émanation)** :
    - `BrainrotCore` (`BG_BrainrotCore`, `#5AFF50`, `roughness 0.82`, `Metalness = 0`) : spores vertes douces `FB_PeaPop_4x4` (`1.6/s` `Élevé` / `0` `Léger`).
    - `FrutigerAero` (`BG_FrutigerAero`, `#62E87A` + `#41D7FF`, `roughness 0.78`, `Metalness = 0` sur base, bulles `Transparency 0.40..0.72`) : `SP_FrutigerBubble_Prism` + `SP_PrismaticGlint` (`2.0/s` `Élevé` / `0` `Léger`).
    - `Cyberpunk` (`BG_Cyberpunk`, `#00F0FF`, `roughness 0.72`, **`Metalness = 0` verrouillé** sur `MaterialVariant`) : micro-arcs `FB_MagnetGlitchArc_4x4` (`1.8/s` `Élevé` / `0` `Léger`).
    - `Cristal` (`BG_Cristal`, `#FFFFFF` + `#91EBFF`, `roughness 0.74`, `Metalness = 0` sur base) : éclats `SP_CrystalFacet_Prism` (`1.6/s` `Élevé` / `0` `Léger`).
  - **Phase 4 — Sortie Propre (`<= 1.60 s`)** :
    - Coupure `Enabled = false` sur tous les `ParticleEmitter`, retour `Atmosphere` vers `Amb_Plot` en `0.85 s`, `0` particule résiduelle après `1.60 s` (bien en deçà du plafond `5.0 s`).

### Critique, Juge & Audit Technique (A vs B)
- **Critique (lisibilité & cohérence DA)** : Sur `Agent B_v1`, les bulles `SP_FrutigerBubble_Prism` au centre de l'allée de zombies pouvaient masquer les petits zombies rapides pendant `SprintZombie` ou `OrageCyberpunk`.
- **Correction (`Agent B_v2`)** : Zone d'exclusion verticale sur la voie tactique (`Y = 1.2..6.5` libre), ancre de bulles glossy positionnée dans la bande haute `Y = 6..18` (`bubbleBandAnchor` à `Y = +12.5`, jamais à `+20` vers le haut), taille écran plafonnée à `<= 3.8 %` de hauteur mobile (`360 px`), `Metalness = 0` verrouillé (y compris sur `Cyberpunk` `Metal 0.72`), `catEm.Enabled = false` en `Léger`, et clamp strict du cumul météo Locale + Globale à `<= 34/s` (`Élevé`) / `<= 15/s` (`Léger`).
- **Verdict du Juge** : **Agent A (`PASS`) vs Agent B (`v2` corrigée, prête pour arbitrage Coordinateur)** — respecte la charte Juice Niveau 4, corrige intégralement `Texture = ""` sur les 10 météos, et préserve à 100 % le rendu mat-velouté du terrain (`roughness 0.72–0.92`, `Metalness = 0`).

---

## 3. Matrice Complète des 10 Météos & 4 Catégories (Paramètres Roblox Exactes)

| Cible | Type / Kind | Couleurs Hex (`RGB`) | Textures (`textures/finales/...`) | `LightEmission` | `Transparency` (`NumberSequence`) | `Rate` `Élevé` / `Léger` |
|---|---|---|---|---:|---|---|
| `PluieFrutigerAero` | Local `Rain` | `#41D7FF` `(65,215,255)` + `#FFFFFF` | `SP_WaterDroplet_Clean` + `SP_FrutigerBubble_Prism` + `FB_FrutigerBubbles_4x4` | `0.35` / `0.55` | `0.38 → 0.55 → 0.85` | `28 + 6` / `12 + 2.5` |
| `PluieOrbes` | Local `Gold` | `#FFD43A` `(255,212,58)` + `#FFF2B2` | `SP_PrismaticGlint_White` + `SP_FrutigerBubble_White` | `0.70` | `0.35 → 0.50 → 0.85` | `18 + 5` / `8 + 2` |
| `BrouillardViolet` | Local `Mist` | `#AF5FFF` `(175,95,255)` + `#D8B4FF` | `FB_FrutigerBubbles_White_4x4` + `SP_PrismaticGlint_White` | `0.45` | `0.62 → 0.74 → 0.95` | `10 + 4` / `4 + 1.5` |
| `SprintZombie` | Local `Wind` | `#FF5F48` `(255,95,72)` + `#FFD199` | `FB_MagnetGlitchArc_4x4` + `SP_WaterDroplet_White` | `0.55` | `0.45 → 0.65 → 0.95` | `16` / `7` |
| `BoostSolaire` | Local `Sun` | `#FFC341` `(255,195,65)` + `#FFF8DC` | `SP_PrismaticGlint` + `SP_FrutigerBubble_Prism` | `0.72` | `0.40 → 0.60 → 0.90` | `14 + 5` / `6 + 2` |
| `BrainrotOverdrive` | Local `Glitch` | `#EB41FF` `(235,65,255)` + `#5AFF50` | `FB_MagnetGlitchArc_4x4` + `FB_PeaPop_4x4` | `0.85` | `0.35 → 0.55 → 0.90` | `18` / `8` |
| `OrageCyberpunk` | Global `Glitch` | `#FF41A5` `(255,65,165)` + `#00F0FF` | `FB_MagnetGlitchArc_4x4` + `SP_WaterDroplet_White` | `0.88` | `0.35 → 0.58 → 0.92` | `20 + 6` / `9 + 2.5` |
| `EclipseBrainrot` | Global `Mist` | `#CD4BFF` `(205,75,255)` + `#3A1C5A` | `FB_FrutigerBubbles_White_4x4` + `SP_PrismaticGlint_White` | `0.50` | `0.60 → 0.72 → 0.95` | `12 + 4` / `5 + 1.5` |
| `PluieCristal` | Global `Rain` | `#91EBFF` `(145,235,255)` + `#FFFFFF` | `SP_CrystalFacet_Prism` + `FB_IceCristalShatter_4x4` + `SP_WaterDroplet_Clean` | `0.72` | `0.35 → 0.52 → 0.88` | `24 + 6` / `10 + 2` |
| `SoleilFrutiger` | Global `Sun` | `#41D2FF` `(65,210,255)` + `#88FFB3` | `SP_FrutigerBubble_Prism` + `SP_PrismaticGlint` + `FB_FrutigerBubbles_4x4` | `0.62` | `0.38 → 0.56 → 0.88` | `16 + 7` / `7 + 3` |
| Cat. `BrainrotCore` | `BG_BrainrotCore` | `#5AFF50` `(90,255,80)` | Base `roughness 0.82, Metalness=0` + `FB_PeaPop_4x4` | `0.55` | `0.45 → 0.75 → 1.00` | `1.6` / `0 (off)` |
| Cat. `FrutigerAero` | `BG_FrutigerAero` | `#62E87A` `(98,232,122)` + `#41D7FF` | Base `roughness 0.78, Metalness=0` + `SP_FrutigerBubble_Prism` | `0.58` | `0.40 → 0.68 → 1.00` | `2.0` / `0 (off)` |
| Cat. `Cyberpunk` | `BG_Cyberpunk` | `#00F0FF` `(0,240,255)` + `#FF41A5` | Base `roughness 0.72, Metalness=0` + `FB_MagnetGlitchArc_4x4` | `0.82` | `0.38 → 0.65 → 1.00` | `1.8` / `0 (off)` |
| Cat. `Cristal` | `BG_Cristal` | `#FFFFFF` `(255,255,255)` + `#91EBFF` | Base `roughness 0.74, Metalness=0` + `SP_CrystalFacet_Prism` | `0.76` | `0.36 → 0.62 → 1.00` | `1.6` / `0 (off)` |

---

## 4. Métadonnées Exactes des Textures (`NANO_BANANA_3_PROMPTS.json`)

Toutes les textures ci-dessous appartiennent au jeu de sortie `docs/preparation_vfx_beau/textures/finales/...` (et leurs variantes `#FFFFFF` tintables sous `ColorSequence`) :

1. `docs/preparation_vfx_beau/textures/finales/sprites/SP_FrutigerBubble_Prism.png` (+ `SP_FrutigerBubble_White.png`)
   - `size`: `512x512` (1×1), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `Rate=6, Size=0.55..1.10, Transparency=0.38..0.75, LightEmission=0.55, RotSpeed=-25..25`, `leger_settings`: `Rate=2.5, Size=0.50..0.95, Transparency=0.45..0.80, LightEmission=0.48`.
2. `docs/preparation_vfx_beau/textures/finales/flipbooks/FB_FrutigerBubbles_4x4.png` (+ `FB_FrutigerBubbles_White_4x4.png`)
   - `size`: `512x512` (grille `4x4`, `128x128`/cellule), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `FlipbookLayout=Grid4x4, FlipbookMode=OneShot, FlipbookFramerate=18, Rate=8, Transparency=0.42..0.82`, `leger_settings`: `FlipbookLayout=Grid4x4, FlipbookMode=OneShot, FlipbookFramerate=14, Rate=3, Transparency=0.50..0.88`.
3. `docs/preparation_vfx_beau/textures/finales/sprites/SP_WaterDroplet_Clean.png` (+ `SP_WaterDroplet_White.png`)
   - `size`: `256x256` (1×1), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `Rate=28, Speed=26..34, Squash=-0.30, Transparency=0.38..0.72, LightEmission=0.35`, `leger_settings`: `Rate=12, Speed=26..32, Squash=-0.25, Transparency=0.45..0.78`.
4. `docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png` (+ `SP_PrismaticGlint_White.png`)
   - `size`: `256x256` (1×1), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `Rate=12, Size=0.28..0.68, LightEmission=0.72, Transparency=0.35..0.75`, `leger_settings`: `Rate=5, Size=0.25..0.58, LightEmission=0.60`.
5. `docs/preparation_vfx_beau/textures/finales/sprites/SP_CrystalFacet_Prism.png` (+ `SP_CrystalFacet_White.png`)
   - `size`: `256x256` (1×1), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `Rate=14, Size=0.30..0.72, LightEmission=0.72, Transparency=0.36..0.78`, `leger_settings`: `Rate=6, Size=0.28..0.60, LightEmission=0.62`.
6. `docs/preparation_vfx_beau/textures/finales/flipbooks/FB_IceCristalShatter_4x4.png`
   - `size`: `512x512` (grille `4x4`, `#FFFFFF`), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `FlipbookLayout=Grid4x4, FlipbookMode=OneShot, Rate=6, LightEmission=0.70`, `leger_settings`: `FlipbookLayout=Grid4x4, Rate=2, LightEmission=0.58`.
7. `docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MagnetGlitchArc_4x4.png`
   - `size`: `512x512` (grille `4x4`, `#FFFFFF`), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `FlipbookLayout=Grid4x4, FlipbookMode=Loop, FlipbookFramerate=24, Rate=18, LightEmission=0.85`, `leger_settings`: `FlipbookLayout=Grid4x4, FlipbookFramerate=16, Rate=8, LightEmission=0.72`.
8. `docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png`
   - `size`: `512x512` (grille `4x4`, `#FFFFFF`), `alpha_mode`: `RGBA transparent`, `eleve_settings`: `FlipbookLayout=Grid4x4, FlipbookMode=OneShot, Rate=6` (accent `BrainrotOverdrive`), `leger_settings`: `Rate=2`.

---

## 5. Audio, Budgets `800×360` & Risques

- **Audio (`AudioConfig.luau`)** :
  - `Weather_Alert` (`85820233393380`, transition météo).
  - `Amb_Rain`, `Amb_Storm`, `Amb_Plot`, `Amb_Hub` (ambiances bouclées selon type).
  - `FutureEvents.Weather_SolarOverdrive` (déjà déclaré avec `fallbackKey = "Weather_Alert"`).
- **Budget `800×360` & Plafonds** :
  - `Élevé` : max `34` particules/s cumulées sur la parcelle active, distance culling strict `90 / 95 st`, `0 Highlight` météo, `<= 1` lumière dynamique temporaire (`OrageCyberpunk` `3.8 s`), recouvrement central caméra `<= 8 %` (transparence `0.38..0.75`).
  - `Léger` : max `15` particules/s (`~0.44×`), zéro flash caméra, `Distance Culling 68 st`, respect strict du plafond `VFXConfig.MAX_CONCURRENT_VFX.Leger = 60` sur serveur 20 joueurs.
- **Risques identifiés & Mitigations** :
  1. *Perte d'aspect mat-velouté du jardin* → Verrouiller `roughness 0.72–0.92` et **`Metalness = 0`** sur les 4 `MaterialVariant` (`BG_BrainrotCore`, `BG_FrutigerAero`, `BG_Cyberpunk`, `BG_Cristal`) ; réserver l'aspect glossy irisé uniquement aux particules de bulles/gouttes/glints.
  2. *Surcharge visuelle sur mobile `800×360` lors de double météo (Locale + Globale)* → Pondérer le `Rate` à `0.65×` ET **plafonner strictement la somme combinée (primaire + bulles + globale) à `<= 34/s` (`Élevé`) / `<= 15/s` (`Léger`)**.
  3. *Flash épileptique sur `OrageCyberpunk`* → Durée impulsion max `0.10 s`, plafond `ExposureCompensation +0.18`, désactivé en mode `Léger`.

---

## 6. Plan d'Intégration Futur (Non Appliqué — Ciblé Fichier par Fichier)

1. **`src/shared/VFXAssets.luau`** : Ajouter les entrées `SP_FrutigerBubble_Prism`, `SP_FrutigerBubble_White`, `FB_FrutigerBubbles_4x4`, `SP_WaterDroplet_Clean`, `SP_PrismaticGlint`, `SP_CrystalFacet_Prism`, `FB_MagnetGlitchArc_4x4`, `FB_IceCristalShatter_4x4` avec leurs `rbxassetid://` une fois les PNG M1 uploadés sur Roblox Creator Hub.
2. **`src/client/modules/WeatherVisuals.luau`** : Remplacer `particleEmitter.Texture = ""` (ligne 509) par une table `WEATHER_TEXTURE_PROFILES` indexée par `[weatherId]` et `[particleKind]` + couche secondaire `FrutigerBubbleLayer` pour les météos `Rain`/`Sun`/`Gold` et pondération automatique `Élevé` / `Léger` via `JuiceConfig.GetEffectiveProfile`.
3. **`src/shared/VFXConfig.luau`** : Exposer la table `CATEGORY_MATERIAL_PROFILES` confirmant les bornes `RoughnessRange = {0.72, 0.92}` et les micro-émetteurs de parcelle bornés à `<= 2.2/s`.
4. **`src/client/modules/VFXManager.luau`** : Connecter le nettoyage via `Trove` sur changement de météo et appliquer la règle `VFX_GLOBAL_OVERLAP_SCALE = 0.65` lorsque météo locale + globale coexistent.
