# Famille VFX F07 — Récompenses (`BrainCash`, `GoldenHarvest`, Orbes `⚙️`, `LootCapsule`)

> **Statut :** Dossier préparatoire isolé (`M3`) • **Cible :** Charte Juice Niveau 4 (« Abusé Contrôlé » — Profil `"B"`) • **Compatibilité :** Mobile `800×360` (`ScreenGui 705×280`), modes `Élevé` & `Léger`.

---

## 1. Diagnostic des Écarts Actuels (Ancré dans `copies_travail/`)

1. **`TR_BeamTexture` absent (`VFXManager.luau` l.4624 & l.1371) :** `LootCapsuleBeam` (`2.5 s`) et la traînée des orbes d'organes `⚙️` utilisent `VFXAssets.Trails.EnergyRibbon` / `AcidDrip` au lieu d'un vrai faisceau énergétique sans couture `TR_BeamTexture`.
2. **Sur-utilisation de `SparkleBubble` (`VFXManager.luau` l.1389, l.1600, l.1694, l.4452, l.4522, l.4646) :** apparition d'orbe, vol aimanté, `GoldenHarvest`, `CashPop` et `LootCapsule` utilisent tous `SparkleBubble`, sans icône dédiée `IC_CashSpark` ni reflet prismatique `SP_PrismaticGlint` pour distinguer une capsule rare ou une récolte dorée `×2`.
3. **Popups 2D purement texte (`VisualFXController.luau` l.979–988, l.1146–1155, l.1361) :** `+16 $`, `🌟 DORÉE ! +32 $` et `💊 CAPSULE !` reposent sur des emojis système dont le rendu varie selon iOS/Android/Windows au lieu du badge vectoriel/peint `IC_CashSpark.png`.
4. **Pulse HUD & propriétaire (`HudLayoutController.luau` l.2344–2384, `VFXManager.luau` l.1461–1464) :** le plafond `<= 1.26×` et le filtre `isOwner == true` sont déjà en place dans le code de référence, mais le burst 2D `playOrbHudBurst` (`VisualFXController.luau` l.215–303) dessine des losanges `Frame` bruts au lieu de `IC_CashSpark` / `SP_PrismaticGlint`.

---

## 2. Références Garden Warfare Exploitées (Zéro Copie)

- **`gw1/gw1-07-plants-vs-zombies-garden-warfare-sunflower-he.jpg`** *(provenance `SOURCES.md` : `s1.dmcdn.net`, `1280×720`)* — Principe observé : **rayons dorés solaires propres autour de l'entité émettrice** sans éblouir le centre d'action. Transposition : `GoldenHarvest` rayonne avec `SP_PrismaticGlint` or chaud `#FFE036` et anneau plat translucide.
- **`gw1/gw1-10`, `gw1-11`, `gw1-12` *(Sunflower / récompenses & HUD GW1)* & `gw2/gw2-05`** *(provenance `SOURCES.md` : `i.ytimg.com`, `cdn.vox-cdn.com`, `images.steamusercontent.com`)* — Principe observé : **trajectoire claire vers le joueur/HUD et croix/étoiles lumineuses nettes** lisibles sur herbe verte. Transposition : arc initial `orbArcPopHeight = 2.20 st` avec squash-stretch puis courbe aimantée vers `HumanoidRootPart` (uniquement si `isOwner == true` pour le pulse HUD `<= 1.26×`).
- **`bfn/bfn-11-plants-vs-zombies-battle-for-neighborville-ni.jpg`** *(provenance `SOURCES.md` : `cdn.allware.com`, `1920×1080`)* — Principe observé : **colonne verticale de repérage lisible de loin** sans masquer les combattants sur la ligne. Transposition : faisceau ciel `LootCapsuleBeam` (`2.5 s`, largeur `2.0 -> 0.75 st`, `Transparency 0.18 -> 1`) texturé par `TR_BeamTexture.png`.

---

## 3. Propositions Concurrentes (Agent A vs Agent B_v2 après Veto)

### 3.1 Sous-cas couverts par la famille `F07`
1. **Orbes `BrainCash` (`#FFE048` / `#FFF5A5`) :** apparition (`OrbSpawnPop`), aimantation (`Magnetizing == true`), vol courbe 60 FPS (`arc >= 2.20 st`), arrivée sur `isOwner == true` + pulse `CashBadge` `<= 1.26×`.
2. **`GoldenHarvest` (`×2 $`, `#FFE036` / `#FFF8B4`) :** double anneau or, `VFXMesh_ImpactBurst`, `SP_PrismaticGlint`, pop `IC_CashSpark` + `DORÉE +$`.
3. **Orbes d'organes `⚙️` (`SpawnOrganOrbFlight`, `#46E4FF` / `#DCFCFF`) :** max `3` orbes cyan avec anneau cyan rotatif `OrganOrbRing`, traînée `TR_BeamTexture`, arrivée sur `isOwner == true` + pulse `OrganPartsBadge` `<= 1.26×`.
4. **`LootCapsule` rare (`2.5 s`, `#FFD741` ou couleur rareté/catégorie) :** `VFXShockRing`, `VFXMesh_ImpactBurst`, colonne `Beam` `TR_BeamTexture` (`26 st` de haut), étincelles `SP_PrismaticGlint`, **`<= 5 Highlight` globaux** (0 `Highlight` VFX sur le faisceau, `Highlight` réservé au plus aux capsules rares/sélection).

### 3.2 Candidate Agent A — « Fidèle Amélioré »
- **Description :** Met à niveau `VFXAssets` et `VFXManager` sans changer la chorégraphie existante : remplace `EnergyRibbon`/`AcidDrip` par `TR_BeamTexture` sur `LootCapsuleBeam` et orbes `⚙️`, remplace `SparkleBubble` sur `GoldenHarvest` / `LootCapsule` par `SP_PrismaticGlint`, et ajoute `IC_CashSpark` sur le popup `CashPop` / `GoldenHarvest`.
- **Phasage exact (secondes) :**
  1. **Pop d'apparition (`0.00 .. 0.24 s`) :** `CoreFlash` (`0.6 -> 2.2 st`) + `4` (`2` en `Léger`) particules `FB_PeaPop_4x4` or.
  2. **Vol aimanté (`0.00 .. 0.32–0.58 s`) :** `u < 0.24` : pop vertical `orbArcPopHeight = 2.20 st` + squash-stretch `1.38×` en Y ; `u >= 0.24` : courbe quadratique accélérée vers `HumanoidRootPart`. Orbes `⚙️` accompagnés de `OrganOrbRing` rotatif (`6.0 / 8.5 rad/s`) + traînée `TR_BeamTexture`.
  3. **Impact arrivée & HUD (`t = fin de vol .. +0.28 s`) :** si `isOwner == true`, `HudLayoutController.PulseBadge` (`1.26×`, durée `0.24 s`, anti-double-pulse `0.24 s`) + `OrbHudBurst` (`3` losanges + cercle `44 px`).
  4. **`LootCapsule` (`0.00 .. 2.50 s`) :** anneau sol (`0.52 s`) + faisceau `TR_BeamTexture` (`Width0 = 2.3 -> Width1 = 0.85`, `2.5 s`, extinction douce à `2.15 s`).
  5. **Retour au calme :** `<= 2.50 s` (capsules) / `<= 0.85 s` (orbes).

### 3.3 Candidate Agent B (Itération `_v2` corrigée après VETO — prête pour arbitrage)
- **Historique VETO sur Agent B v1 / rendu initial :** Le Juge Beauté/Fun et l'Auditeur Technique ont posé un **VETO** car v1 utilisait un pulse HUD à `1.34×` (hors Charte `<= 1.26×`), `8` étincelles HUD à chaque orbe, une planche montrant un pilier jaune épais et opaque devant le zombie, deux chemins inexistants (`TR_EnergyRibbon`, `FB_CoinBurst_4x4`), et un tween `hudBadge.Size` sans cache/debounce.
- **Description Agent B_v2 (corrigée et conforme) :**
  - **Orbes `BrainCash` & `⚙️` :** pendant l'impulsion d'envol (`u < 0.24`), un **mini-anneau de décollage (`0.4 -> 1.3 st`, `0.18 s`)** marque l'éjection ; l'orbe `⚙️` possède un **double mini-anneau gyroscopique cyan (`#46E4FF` + `#DCFCFF`)** et une traînée `TR_BeamTexture` affinée. L'arc `2.20 st` intègre un léger *overshoot* élastique avant d'accélérer vers le joueur.
  - **Arrivée HUD (`isOwner == true` strict) :** `OrbHudBurst` remplace les losanges `Frame` par l'icône **`IC_CashSpark.png` (`20×20 px`)** qui fait un micro-pop (`0.6 -> 1.15 -> 0`) + **`3` éclats `SP_PrismaticGlint`**, tandis que `CashBadge` / `OrganPartsBadge` pulse via un **`UIScale` dédié mis en cache + anti-double-pulse `0.24 s`** plafonné strictement à **`<= 1.26×`** (`Back.Out`, jamais de composition sur `hudBadge.Size`).
  - **`GoldenHarvest` (`×2`) :** ajoute un **cône de rayons solaires léger** (2 plans croisés ou `TR_BeamTexture` vertical court `6 st`, `0.45 s`, `Transparency >= 0.45`) + `SP_PrismaticGlint` or `#FFE036` + badge `IC_CashSpark` sur le billboard.
  - **`LootCapsule` (`2.5 s`) :** faisceau vertical élancé et translucide (`Width0 = 1.90 -> Width1 = 0.65 st`, `Transparency 0.28 -> 0.85 -> 1.0` dès `35 %` de hauteur pour laisser les zombies 100 % visibles derrière) avec `TR_BeamTexture` défilant (`TextureSpeed = 2.0`), double anneau au sol (`0.45 s`) et `6` étincelles montantes `SP_PrismaticGlint` (`3` en `Léger`). **`Highlight` VFX = `0`** (`<= 5` réservé à la capsule rare elle-même si sélectionnée).

---

## 4. Paramètres Roblox & Métadonnées Textures

| Paramètre Roblox | Agent A (`Élevé` / `Léger`) | Agent B_v2 (`Élevé` / `Léger`) |
| :--- | :--- | :--- |
| **`Highlight` global** | `0` sur orbes (`<= 5` cap globale capsule) | **`0` sur orbes/faisceau** (`<= 5` cap globale) |
| **Arc vol aimanté** | `orbArcPopHeight = 2.20 st`, dur `0.32–0.58 s` | Idem + mini-anneau décollage (`0.18 s`, `Élevé`) |
| **Pulse HUD (`isOwner == true`)** | `1.26×` (`0.24 s Back.Out`), `3` losanges `Frame` | **`1.26×` strict** + `IC_CashSpark` (`20×20`) + `3` glints |
| **Trail orbe Cash / Organe** | `TR_AcidTrail` (Cash) / `TR_BeamTexture` (Organe `⚙️`) | `TR_CleanStreak` or (Cash) / `TR_BeamTexture` cyan (`⚙️`) |
| **Beam `LootCapsule` (`2.5 s`)** | `Width0 = 2.3`, `Width1 = 0.85`, `H = 26 st` | **`Width0 = 1.90`, `Width1 = 0.65`, `H = 22 st`**, transpa `0.28 -> 0.85 -> 1.0` |
| **Audio (`AudioConfig`)** | `Orb_Magnet`, `Orb_Collect`, `Organ_Collect`, `UI_CapsuleRare` | Idem + combo pitch `ORB_COMBO_STEP = 0.035` (`max 1.38`) |

### Blocs Métadonnées Textures (`NANO_BANANA_3_PROMPTS.json`)
```json
[
  {
    "texture_key": "IC_CashSpark",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_CashSpark.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Icons.CashSpark",
    "size": "256x256 (icône unitaire)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, contour #1B2536, non tintable",
    "eleve_settings": { "billboardIconPx": "24x24", "hudBurstIconPx": "20x20", "uiScalePop": "0.5 -> 1.24 -> 1.0" },
    "leger_settings": { "billboardIconPx": "20x20", "hudBurstIconPx": "18x18", "uiScalePop": "0.6 -> 1.18 -> 1.0" }
  },
  {
    "texture_key": "TR_BeamTexture",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
    "existing_vfxassets_ref": "VFXAssets.Trails.BeamTexture (nouvelle clé corrigeant l'existant nil)",
    "size": "512x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "beamWidth0": 1.90, "beamWidth1": 0.65, "textureSpeed": 2.0, "textureLength": 7.0, "lightEmission": 0.88 },
    "leger_settings": { "beamWidth0": 1.65, "beamWidth1": 0.55, "textureSpeed": 1.6, "textureLength": 7.0, "lightEmission": 0.82 }
  },
  {
    "texture_key": "SP_PrismaticGlint",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Sprites.PrismaticGlint (GoldenHarvest & LootCapsule)",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, irisé + variante _White #FFFFFF",
    "eleve_settings": { "emitCount": 6, "size": "0.52 -> 0.06", "lifetime": "0.35..0.65", "lightEmission": 0.90 },
    "leger_settings": { "emitCount": 3, "size": "0.46 -> 0.05", "lifetime": "0.30..0.55", "lightEmission": 0.85 }
  },
  {
    "texture_key": "TR_CleanStreak",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_CleanStreak.png",
    "existing_vfxassets_ref": "VFXAssets.Trails.CleanStreak (orbes BrainCash)",
    "size": "256x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "lifetime": 0.22, "widthScale": "1.0 -> 0", "lightEmission": 0.82 },
    "leger_settings": { "lifetime": 0.16, "widthScale": "0.85 -> 0", "lightEmission": 0.75 }
  }
]
```

---

## 5. Évaluation Multi-Agents (Protocole de Concurrence)

### 5.1 Critique Zone par Zone (`/10`)

| Zone évaluée | Agent A | Agent B v1 *(Veto)* | Agent B_v2 | Analyse critique |
| :--- | :---: | :---: | :---: | :--- |
| **(a) Cœur / Orbe** | `8.0` | `8.4` | **`9.2`** | Double anneau gyroscopique cyan sur `⚙️` + `SP_PrismaticGlint` distinguent immédiatement les organes des pièces d'or. |
| **(b) Trajectoire / Faisceau** | `8.2` | `6.8` | **`9.3`** | `TR_BeamTexture` résout le trou d'asset ; l'affinage `1.90 -> 0.70 st` sur `LootCapsule` en B_v2 garantit 0 occultation des zombies. |
| **(c) Sol / Anneau** | `7.9` | `8.2` | **`8.8`** | Mini-anneau de décollage court (`0.18 s`) + anneau doré `GoldenHarvest` transparent. |
| **(d) Popups / HUD** | `7.7` | `5.5` *(Veto)* | **`9.4`** | Pulse HUD strict `<= 1.26×` (`isOwner == true`), `IC_CashSpark` net, zéro débordement sur `TopBar` à `800×360`. |
| **(e) Ambiance / Lisibilité** | `8.4` | `7.0` | **`9.1`** | Hiérarchie claire : orbe normal < `GoldenHarvest` < `⚙️` < `LootCapsule` (`2.5 s`). |
| **Moyenne globale** | **`7.72 / 10`** | *`7.2 (VETO)`* | **`_v2` corrigé** | **Comparatif neutre prêt pour arbitrage Coordinateur après correction du faisceau capsule et du pulse `UIScale`.** |

### 5.2 Verdict Juge Beauté / Fun
- **Agent A :** `PASS` (repli sain).
- **Agent B v1 :** `VETO` (pulse `1.34×` interdit par Charte §5.8 + `8` sparks HUD saturants + pilier capsule opaque bloquant la voie zombie + textures fantômes `TR_EnergyRibbon`/`FB_CoinBurst_4x4`).
- **Agent B (`_v2` corrigé) :** `PASS` — **Candidat prêt pour arbitrage Coordinateur** : récompenses généreuses et ultra-lisibles sur `800×360`, faisceau fin translucide `1.90 -> 0.65`, pulse `UIScale` strict `<= 1.26×` avec debounce `0.24 s`.

### 5.3 Audit Technique Mobile `800×360` & Réseau
- **`Highlight` :** `0` VFX (`<= 5` global respecté).
- **HUD `isOwner == true` :** `PulseBadge` et `OrbHudBurst` ne s'exécutent jamais sur les orbes des autres joueurs.
- **Budgets :** `<= 6` particules/burst en `Élevé`, `3` (`× 0.48`) en `Léger` ; `1` billboard par `CashPop`/`GoldenHarvest`/`LootCapsule` (`<= 28 / 14`).
- **Réseau :** `0` nouveau RemoteEvent ; vol 100 % client déclenché par l'attribut `Magnetizing` existant et `VisualFX` existant (`<= 95 st`), retour au calme `<= 2.5 s`.

---

## 6. Plan d'Intégration Futur (Non Appliqué — Fichier par Fichier)

1. **`src/shared/VFXAssets.luau`** : ajouter `VFXAssets.Trails.BeamTexture`, `VFXAssets.Icons.CashSpark`, `VFXAssets.Sprites.PrismaticGlint` et remplacer `SparkleBubble` / `CleanStreak` par les textures finales.
2. **`src/client/modules/VFXManager.luau`** :
   - Dans `launchOrbFlightToPlayer` (`l.1320–1390`), passer `orbKind == "Organ"` sur `TR_BeamTexture` + double anneau gyroscopique (`Eleve`) et utiliser `SP_PrismaticGlint` pour `GoldenHarvest` et `LootCapsule`.
   - Dans `playWorldEvent("LootCapsule")` (`l.4600–4666`), utiliser `VFXAssets.Trails.BeamTexture` avec `Width0 = 1.90, Width1 = 0.70` et hauteur `22 st`.
3. **`src/client/modules/VisualFXController.luau`** : dans `playOrbHudBurst` (`l.215–303`) et `CashPop`/`GoldenHarvest`/`LootCapsule`, intégrer `IC_CashSpark.png` (`20×20` HUD / `24×24` billboard) tout en conservant `hudBadgePulseScale <= 1.26`.
