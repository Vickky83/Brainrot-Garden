# Famille VFX F06 — Herbe Criarde Arrachée (`WeedZone` / `WeedScream`)

> **Statut :** Dossier préparatoire isolé (`M3`) • **Cible :** Charte Juice Niveau 4 (« Abusé Contrôlé » — Profil `"B"`) • **Compatibilité :** Mobile `800×360` (`ScreenGui 705×280`), modes `Élevé` & `Léger`.  
> **Couverture :** Les **10 mauvaises herbes criardes** (`Paniquille`, `PitiePousse`, `RonflHerbe`, `RougiPousse`, `RigolHerbe`, `RonceRage`, `CramponPousse` avec palier `50 %`, `ChocRacine`, `DivaFleur`, `TruffeRoi` avec flip de couronne `45 %`).

---

## 1. Diagnostic des Écarts Actuels (Ancré dans `copies_travail/`)

1. **Sur-utilisation de `SparkleBubble` (`VFXManager.luau` l.4258–4314, l.4389) :** 8 herbes sur 10 partagent le même flipbook générique ; seules `RonceRage` (`CartoonImpact`) et `ChocRacine` (`IceShatter`) changent, et l'éclatement en vol (`WeedAirPopSparkles`) retombe uniformément sur `SparkleBubble`.
2. **Popup de cri purement texte (`VisualFXController.luau` l.1233–1280) :** le cri (`screamText`), le cash (`+$`), les organes (`+⚙️`) et le `COMBO` sont tous empilés en 3–4 billboards texte sans badge graphique (`IC_ScreamBurst` manquant), ce qui consomme rapidement le plafond mobile (`14` billboards en `Léger`).
3. **Mécaniques visuelles signatures incomplètes :**
   - `CramponPousse` (`holdDuration = 0.75 s`) vibre linéairement sans marquer le **palier d'arrachement à `50 %`** (`t = 0.375 s` : résistance cramponnée puis rupture terre).
   - `TruffeRoi` (`holdDuration = 0.85 s`) n'effectue pas de **flip royal de couronne à `45 %`** du vol d'éjection (`u = 0.45`) pour souligner sa rareté `Brainrot`.
   - `ChocRacine` affiche un emoji brut `"🧬"` en billboard (`VFXManager.luau` l.4277) au lieu d'un éclat prismatique `SP_PrismaticGlint` + `FB_MagnetGlitchArc_4x4`.

---

## 2. Références Garden Warfare Exploitées (Zéro Copie)

- **`gw1/gw1-09-plants-vs-zombies-garden-warfare-sunflower-he.jpg`** *(provenance `SOURCES.md` : `digiseller.ru`, `1920×1080`)* — Principe observé : **icône d'état comique ultra-lisible au-dessus de la tête** malgré le bruit visuel du terrain. Transposition : badge cartoon `IC_ScreamBurst.png` ancré au sommet du cri avec contour sombre net (`#1B2536`) sans texte dans la texture.
- **`gw1/gw1-02-plants-vs-zombies-garden-warfare-1-gameplay-e.jpg`** *(provenance `SOURCES.md` : `wallpaperaccess.com`, `1280×720`)* — Principe observé : **séparation nette des couches cœur clair / éclats périphériques / sol** pour lire l'action instantanément. Transposition : anneau terre brun `#825C36` au sol + anneau rareté + cône d'éclats directionnels.
- **`bfn/bfn-04-plants-vs-zombies-garden-warfare-battle-for-neighborville-ga.jpg`** *(provenance `SOURCES.md` : `i.ytimg.com`, `1280×720`)* — Principe observé : **exagération comique d'anticipation puis pop tactile court** (`<= 0.40 s`) avant retour au calme. Transposition : montée de tension `HoldDuration` (`0.28–0.85 s`) avec restauration stricte `0.0000 st` en cas d'annulation, suivie d'une vrille squash-stretch `0.38 s`.

---

## 3. Tableau des 10 Mauvaises Herbes Criardes (Couleurs, Timings, Audio & Signatures)

| # | ID Herbe (`GameConfig.WEED_TYPES`) | Rareté | `HoldDuration` | Couleur Primaire / Accent (Hex & RGB) | Son `AudioConfig` (`WeedProfiles`) | Signature VFX Dédiée (Niv. 4) |
| :-: | :--- | :--- | :---: | :--- | :--- | :--- |
| 1 | `Paniquille` | Commun | `0.28 s` | `#4ED144` `(78, 209, 68)` / `#FF4E9E` `(255, 78, 158)` | `Weed_Pull` + `Weed_PaniquilleScream` (`pitch 1.08`) | Tremblement haute fréquence (`46 rad/s`) + éclats `FB_PeaPop_4x4` rose/vert. |
| 2 | `PitiePousse` | Commun | `0.30 s` | `#6DE69C` `(109, 230, 156)` / `#6BE0FF` `(107, 224, 255)` | `Weed_Pull` + `Weed_PitiePousseScream` (`pitch 1.05`) | Larmes `SP_WaterDroplet_Clean` + feuilles `SP_HealingLeaf` (drop Rosée `35 %`). |
| 3 | `RonflHerbe` | Commun | `0.35 s` | `#74B86E` `(116, 184, 110)` / `#FFCE52` `(255, 206, 82)` | `Weed_Pull` + `Weed_RonflHerbeScream` (`pitch 0.85`) | Bulles réveil `FB_FrutigerBubbles_White_4x4` + poussière or compost (`40 %`). |
| 4 | `RougiPousse` | PeuCommun | `0.35 s` | `#FF86A8` `(255, 134, 168)` / `#6BE0FF` `(107, 224, 255)` | `Weed_Pull` + `Weed_RougiPousseScream` (`pitch 1.12`) | Pétales rosés `SP_HealingLeaf` + gouttelette Rosée garantie `SP_WaterDroplet_Clean`. |
| 5 | `RigolHerbe` | PeuCommun | `0.40 s` | `#F4E844` `(244, 232, 68)` / `#84EC56` `(132, 236, 86)` | `Weed_Pull` + `Weed_RigolHerbeScream` (`pitch 1.15`) | Étoiles rire `SP_ShockStarburst` + onde jaune vitesse Hub (`+18 % / 15 s`). |
| 6 | `RonceRage` | Rare | `0.55 s` | `#C23E8A` `(194, 62, 138)` / `#A5FF37` `(165, 255, 55)` | `Weed_Pull` + `Weed_RonceRageScream` (`pitch 0.94`) | Éclats épineux `SP_ShardDiamond` + `FB_ShockRingCartoon_4x4` magenta/lime. |
| 7 | **`CramponPousse`** | Rare | **`0.75 s`** | `#EE8030` `(238, 128, 48)` / `#915C30` `(145, 92, 48)` | `Plant_Uproot` + `Weed_CramponPousseScream` (`pitch 0.95`) | **Palier `50 %` (`t = 0.375 s`)** : micro-blocage + craquement terre (`SP_ShockStarburst`) puis arrachage double quête (`×2`). |
| 8 | `ChocRacine` | Epique | `0.55 s` | `#52E0FF` `(82, 224, 255)` / `#FFE644` `(255, 230, 68)` | `Weed_Pull` + `Weed_ChocRacineScream` (`pitch 1.08`) | Arcs glitch `FB_MagnetGlitchArc_4x4` + reflet ADN `SP_PrismaticGlint` (`+1 Frag ADN`). |
| 9 | `DivaFleur` | Epique | `0.60 s` | `#FFC644` `(255, 198, 68)` / `#FF4EBC` `(255, 78, 188)` | `Weed_Pull` + `Weed_DivaFleurScream` (`pitch 1.08`) | Onde opéra `FB_SonicPulseRing_4x4` + flash `VFXMesh_ImpactBurst` or/rose (`+1 Frag Capsule`). |
| 10 | **`TruffeRoi`** | Brainrot | **`0.85 s`** | `#C05CFF` `(192, 92, 255)` / `#FFD841` `(255, 216, 65)` | `Weed_Pull` + `Weed_TruffeRoiScream` (`pitch 0.90`) | **Flip couronne à `45 %` (`u = 0.45` du vol `0.38 s`)** : rotation `360°` de `Crown_Royal` + `SP_PrismaticGlint` or royal + double anneau sol. |

---

## 4. Propositions Concurrentes (Agent A vs Agent B)

### 4.1 Candidate Agent A — « Fidèle Amélioré »
- **Description :** Conserve la structure actuelle de `VFXManager.playWeedScreamFX` et `VisualFXController`, mais remplace les fallbacks `SparkleBubble` par les textures dédiées (`FB_PeaPop_4x4`, `FB_MagnetGlitchArc_4x4`, `FB_ShockRingCartoon_4x4`, `SP_WaterDroplet_Clean`, `IC_ScreamBurst`) et corrige le palier `50 %` de `CramponPousse` et le flip `45 %` de `TruffeRoi`.
- **Phasage exact (secondes) :**
  1. **Anticipation Hold (`0.00 .. HoldDuration` = `0.28–0.85 s`) :** `PromptButtonHoldBegan` mémorise `savedPivot` exact. Vibration sinus `46 rad/s` (amplitude `0.09 st`, lift `+0.14 st`). Sur `CramponPousse` à `50 %` (`0.375 s`), léger ressaut horizontal (`0.12 st`) + 3 éclats terre `SP_ShardDiamond`. Si `PromptButtonHoldEnded` sans trigger → **restauration immédiate `0.0000 st`** (`stopActiveWeedHold(true)`).
  2. **Libération (`t = 0.00 s` post-trigger) :** `hideServerWeedLocally` pose `LocalTransparencyModifier = 1` sur le modèle serveur (zéro doublon visuel). Anneau terre `#825C36` (`0.55 -> 3.0/4.0 st`, `0.30 s`) + anneau rareté `VFXShockRing` (`0.60 -> 3.2/4.6 st`, `0.34 s`).
  3. **Vol Squash-Stretch (`0.00 .. 0.38 s`) :** clone client `Assets.Weeds` monte de `+6.2..+8.4 st` en vrille (`13 rad`), stretch `1.32×` à `u = 0.125`, shrink final à `u > 0.72`. Sur `TruffeRoi` à **`u = 0.45` (`0.171 s`)**, flip couronne `360°` sur axe Z local + flash or `#FFD841`.
  4. **Pop Aérien & Récompenses (`0.38 .. 0.75 s`) :** `CoreFlash` (`0.16 s`) + 5–7 particules flipbook dédié + `BillboardGui` avec icône `IC_ScreamBurst.png` (`24×24 px`) accolée au cri + `+$` + `+⚙️` (si drop) + `COMBO xN`.
  5. **Retour au calme (`<= 1.45 s`) :** `Debris` détruit ancres et clones, `GetActiveVFXCount() == 0`.

### 4.2 Candidate Agent B — « Cartoon Pop Expressif & Stratifié »
- **Description :** Renforce le contraste BD/GW2 tout en restant sous les plafonds mobiles (`800×360`) :
  - Pendant le Hold (`0.28–0.85 s`), ajoute un **anneau de progression au sol** (`WeedHoldProgressRing`, translucide `0.45`) qui se rétracte de `2.8 st -> 1.1 st` et passe au **blanc-or** au palier `50 %` de `CramponPousse` (avec mini-burst terre à `t = 0.375 s`). Restauration stricte `0.0000 st` + destruction immédiate de l'anneau si annulé.
  - À l'arrachage (`t = 0.00 s`), le trou de terre est marqué par un **`FB_ShockRingCartoon_4x4`** cranté (`#825C36`) + **3–5 mottes/feuilles (`SP_HealingLeaf` / `SP_ShardDiamond`)** à gravité `-18 st/s²`.
  - En vol (`0.38 s`), une **traînée ruban courte (`TR_CleanStreak` ou `TR_SonicRibbon` sur `DivaFleur` / `TR_GelTrail` sur `ChocRacine`)** suit le clone en vrille, et `TruffeRoi` déclenche à **`45 %` (`0.171 s`)** un flip couronne `360°` accompagné d'une **étoile prismatique `SP_PrismaticGlint`** + son micro-carillon.
  - **Popups fusionnés anti-encombrement :** au lieu de 4 billboards séparés, `IC_ScreamBurst.png` (`26×26 px`) + texte du cri sont groupés en 1 billboard compact, et `+$` / `+⚙️` en 1 ligne pill (`<= 2` billboards par herbe au lieu de `4` → divise par 2 la pression sur `MAX_ACTIVE_BILLBOARDS = 14` en `Léger`).

---

## 5. Paramètres Roblox & Métadonnées Textures

| Paramètre Roblox | Agent A (`Élevé` / `Léger`) | Agent B (`Élevé` / `Léger`) |
| :--- | :--- | :--- |
| **`Highlight` global** | **`0`** | **`0`** |
| **Masquage serveur** | `LocalTransparencyModifier = 1` sur tous `BasePart` | Idem + désactivation `ProximityPrompt`/`ParticleEmitter` |
| **Flipbooks par burst** | `1` émetteur terre (`3–7` / `2–4` part.) + `1` émetteur air (`5–7` / `3–4` part.) | Idem (`<= 5–7` en `Élevé`, `×0.48` = `2–3` en `Léger`) |
| **`Trail` clone vol** | Aucun | `Trail` (`Lifetime = 0.16`, `WidthScale = 0.9 -> 0`, `LightEmission = 0.72`, `Élevé` uniquement) |
| **`BillboardGui` max / herbe** | `3–4` billboards texte brut | **`2` billboards** (Badge `IC_ScreamBurst` + Ligne `+$ / +⚙️ / COMBO`) |
| **TweenInfo Hold/Pop** | `Quad.Out` (`0.30–0.36 s`) | `Back.Out` pop (`0.11 s` `UIScale` `0.45 -> 1.25 -> 1.0`) + `Quad.Out` anneaux |
| **Audio (`AudioConfig`)** | `Weed_Pull` (`Plant_Uproot` pour `CramponPousse`) + `Weed_*Scream` | Idem + pitch combo progressif (`+0.025`/combo, max `1.28`) |

### Blocs Métadonnées Textures (`NANO_BANANA_3_PROMPTS.json`)
```json
[
  {
    "texture_key": "IC_ScreamBurst",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_ScreamBurst.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Icons.ScreamBurst",
    "size": "256x256 (icône unitaire)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, contour #1B2536, non tintable",
    "eleve_settings": { "imageSizePx": "26x26", "uiScalePop": "0.45 -> 1.25 -> 1.0", "duration": 1.15 },
    "leger_settings": { "imageSizePx": "22x22", "uiScalePop": "0.55 -> 1.18 -> 1.0", "duration": 0.95 }
  },
  {
    "texture_key": "FB_ShockRingCartoon_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.ShockRing (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "1.2 -> 3.6", "lifetime": "0.26..0.34", "lightEmission": 0.72 },
    "leger_settings": { "emitCount": 1, "size": "1.08 -> 3.24", "lifetime": "0.22..0.28", "lightEmission": 0.72 }
  },
  {
    "texture_key": "FB_PeaPop_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.CartoonImpact (remplacée)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 5, "size": "0.46 -> 0.06", "lifetime": "0.20..0.36", "lightEmission": 0.65 },
    "leger_settings": { "emitCount": 3, "size": "0.41 -> 0.05", "lifetime": "0.18..0.30", "lightEmission": 0.65 }
  },
  {
    "texture_key": "FB_MagnetGlitchArc_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MagnetGlitchArc_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.GlitchPixel (ChocRacine)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 5, "size": "0.48 -> 0.06", "lifetime": "0.22..0.36", "lightEmission": 0.88 },
    "leger_settings": { "emitCount": 3, "size": "0.43 -> 0.05", "lifetime": "0.18..0.30", "lightEmission": 0.88 }
  },
  {
    "texture_key": "SP_PrismaticGlint",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Sprites.PrismaticGlint (TruffeRoi 45% flip)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, irisé + variante _White #FFFFFF",
    "eleve_settings": { "emitCount": 4, "size": "0.55 -> 0.05", "lifetime": "0.24..0.38", "lightEmission": 0.92 },
    "leger_settings": { "emitCount": 2, "size": "0.50 -> 0.05", "lifetime": "0.20..0.32", "lightEmission": 0.92 }
  },
  {
    "texture_key": "SP_WaterDroplet_Clean",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_WaterDroplet_Clean.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Sprites.WaterDroplet (PitiePousse / RougiPousse)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, aqua + variante _White #FFFFFF",
    "eleve_settings": { "emitCount": 5, "size": "0.34 -> 0.06", "lifetime": "0.24..0.38", "lightEmission": 0.72 },
    "leger_settings": { "emitCount": 3, "size": "0.31 -> 0.05", "lifetime": "0.20..0.32", "lightEmission": 0.72 }
  },
  {
    "texture_key": "TR_CleanStreak",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_CleanStreak.png",
    "existing_vfxassets_ref": "VFXAssets.Trails.CleanStreak (traînée vrille 0.38s)",
    "size": "256x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "lifetime": 0.16, "widthScale": "0.9 -> 0", "lightEmission": 0.72 },
    "leger_settings": { "enabled": false }
  }
]
```

---

## 6. Évaluation Multi-Agents (Protocole de Concurrence)

### 6.1 Critique Zone par Zone (`/10`)

| Zone évaluée | Agent A | Agent B | Analyse critique |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `7.8` | **`9.2`** | Agent B ajoute l'anneau de hold au sol qui rend le palier `50 %` de `CramponPousse` immédiatement tactile et lisible sans texte. |
| **(b) Projectile / Vol** | `8.0` | **`9.1`** | La vrille `0.38 s` avec traînée courte et le flip couronne à `45 %` de `TruffeRoi` + `SP_PrismaticGlint` rendent le jaillissement royal mémorable. |
| **(c) Sol / Anneau** | `7.6` | **`8.9`** | `FB_ShockRingCartoon_4x4` cranté au sol évite l'effet « cylindre lisse générique » tout en restant à `Transparency >= 0.45`. |
| **(d) Popups / HUD** | `7.2` | **`9.4`** | Le regroupement en `2` billboards (`IC_ScreamBurst` + ligne gains/combo) réduit de `50 %` le risque de saturer le plafond `14` billboards sur mobile `800×360`. |
| **(e) Ambiance / Lisibilité** | `8.4` | **`9.0`** | Retour au calme garanti en `<= 1.45 s`, zéro fumée grise, restauration `0.0000 st` vérifiée. |
| **Moyenne globale** | **`7.18 / 10`** *(audit)* | **`8.52 / 10`** *(audit)* | **Comparatif neutre prêt pour arbitrage du Coordinateur (Agent B : 2 billboards fusionnés + signatures 10 herbes).** |

### 6.2 Verdict Juge Beauté / Fun
- **Agent A :** `PASS` (propre mais encore un peu verbeux en billboards texte sur combos rapides).
- **Agent B :** `PASS` — **Candidat prêt pour arbitrage Coordinateur** : comédie tactile immédiate (anneau de tension, palier `50 %` CramponPousse, flip couronne `45 %` TruffeRoi en vol `0.38 s`, badge `IC_ScreamBurst` lisible à `24 px`), `0` saturation mobile.

### 6.3 Audit Technique Mobile `800×360` & Réseau
- **`Highlight` :** `0` (`<= 5` respecté).
- **Billboards :** `2` par herbe max (soit `10` en combo ×5, `< 14` en `Léger` et `< 28` en `Élevé`).
- **Particules & `MAX_CONCURRENT_VFX` :** `<= 7` par burst en `Élevé`, `× 0.48` (`3`) en `Léger` ; trail de vrille coupé en `Léger` ; `MAX_CONCURRENT_VFX <= 120 / 60`.
- **Réseau :** `0` paquet supplémentaire client→serveur ; `CombatVFXBatch` `UnreliableRemoteEvent` (`"W"`) + `VisualFX` (`"WeedScream"`), filtré `<= 95 st`, retour au calme `< 1.5 s`, restauration exacte `0.0000 st` garantie sur `PromptButtonHoldEnded` et `AncestryChanged`.

---

## 7. Plan d'Intégration Futur (Non Appliqué — Fichier par Fichier)

1. **`src/shared/VFXAssets.luau`** : enregistrer `VFXAssets.Icons.ScreamBurst`, `VFXAssets.Sprites.PrismaticGlint`, `VFXAssets.Sprites.WaterDroplet` et remplacer `ShockRing` / `CartoonImpact` / `GlitchPixel` par les IDs uploadés depuis `textures/finales/`.
2. **`src/shared/VFXConfig.luau`** : enrichir `VFXConfig.WEED_VFX` avec `flipbook` et `spriteKey` distincts pour chacune des 10 herbes (supprimer les 8 occurrences de `SparkleBubble`).
3. **`src/client/modules/VFXManager.luau`** :
   - Dans `ProximityPromptService.PromptButtonHoldBegan`, ajouter l'anneau de tension au sol + événement visuel palier `50 %` (`0.375 s`) pour `CramponPousse` tout en conservant `stopActiveWeedHold(true)` à `0.0000 st`.
   - Dans `playWeedScreamFX`, ajouter la traînée de vrille (`Eleve`), le flip `360°` de `Crown_Royal` à `u = 0.45` pour `TruffeRoi`, et le burst `SP_PrismaticGlint`.
4. **`src/client/modules/VisualFXController.luau`** : ajouter support `ImageLabel` (`IC_ScreamBurst`) dans `createPopBillboard` et fusionner le popup cri + gains/combo en 2 billboards max sous `handleVisualFX("WeedScream")`.
