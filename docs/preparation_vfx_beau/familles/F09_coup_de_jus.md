# Famille VFX F09 — Coup de Jus / Survoltage (`4.0 s`, `"JB"`)

> **Statut :** Dossier préparatoire isolé (`M3`) • **Cible :** Charte Juice Niveau 4 (« Abusé Contrôlé » — Profil `"B"`) • **Compatibilité :** Mobile `800×360` (`ScreenGui 705×280`), modes `Élevé` & `Léger`.  
> **Garde-fous impératifs :** **`0 Highlight`** strict sur toute la famille `F09`. Son existant utilisé : **`Plant_Fertilize`** (`AudioConfig.luau` l.603) ; la clé **`Juice_Activate`** reste marquée **`[RECOMMANDATION FUTURE NON APPLIQUÉE]`**. **`0` modification** du gameplay, des multiplicateurs (`JUICE_BOOST_CONFIG`), de l'UI ou des rigs.

---

## 1. Diagnostic des Écarts Actuels (Ancré dans `copies_travail/`)

1. **Effet `"JB"` trop pauvre (`VFXManager.luau` l.3422–3476) :** réduit à 1 `VFXShockRing` au sol, 1 `CoreFlash` et 1 `ParticleEmitter` `SparkleBubble` (`Rate = 9` / `4`) sans texture dédiée d'éclairs/survoltage (`FB_JuiceOverdrive_4x4` non encore câblé).
2. **Aucune différenciation visuelle des 4 phases :**
   - Phase 1 (`Jauge pleine 100/100`) : `JuiceBoostBtn` (`HudLayoutController.luau` l.2402–2407) passe en vert sans pulsation subtile ni télégraphe visuel prêt.
   - Phase 2 (`Activation 0.00..0.35 s`) : manque une onde d'activation électro-prismatique montante + burst d'éclairs `FB_JuiceOverdrive_4x4`.
   - Phase 3 (`4 s spectaculaires 0.35..3.75 s`) : aucun double anneau orbital léger autour de la plante survoltée, et les projectiles tirés pendant `IsJuiceBoosted == true` ne reçoivent pas de surbrillance de traînée (`TR_SonicRibbon` / `TR_CleanStreak`).
   - Phase 4 (`Fin propre 3.75..4.00+ s`) : coupure sèche de `aura.Enabled = false` à `dur - 0.2 s` sans petit flash de clôture ni décélération harmonisée avec `PlantAnimationController.juiceBoostUntil` (`l.584–601`).
3. **Audio (`VFXManager.luau` l.3430–3434) :** tente `AudioConfig.GetSound("Juice_Activate")` (inexistant dans `AudioConfig.luau`) avant de retomber sur `Plant_Fertilize`.

---

## 2. Références Garden Warfare Exploitées (Zéro Copie)

- **`gw1/gw1-07-plants-vs-zombies-garden-warfare-sunflower-he.jpg`** *(provenance `SOURCES.md` : `s1.dmcdn.net`, `1280×720`)* — Principe observé : **rayons radiaux dorés centrés sur la silhouette** pour signaler une surcharge d'énergie positive. Transposition : cœur doré `#FFFA D2` + teinte élémentaire à l'activation.
- **`gw2/gw2-x3` *(effet électrique/gel GW2)* & `gw2/gw2-04`** *(provenance `SOURCES.md` : `gravenoisemedia.com` `1800×1013`, `wallpapercave.com` `1920×1080`)* — Principe observé : **arcs électriques nerveux de contour à fort contraste** qui laissent la plante 100 % reconnaissable derrière l'effet. Transposition : `FB_JuiceOverdrive_4x4` (`Transparency 0.12 -> 1`, `LightEmission = 0.88`) + étincelles courtes.
- **`gw2/gw2-12` *(anneaux orbitaux GW2)* & `bfn/bfn-04` / `bfn/bfn-11`** *(provenance `SOURCES.md` : `content.pulse.ea.com` `1920×1080`, `i.ytimg.com`, `cdn.allware.com`)* — Principe observé : **anneaux orbitaux légers + lecture immédiate d'état boosté** sans encombrer la parcelle voisine. Transposition : 2 anneaux orbitaux fins inclinés (`±16°`, épaisseur `0.08 st`) qui respirent avec `Motor6D.C0` sans `Highlight` ni `ScaleTo`.

---

## 3. Propositions Concurrentes (Agent A vs Agent B_v2 après Veto v1)

### 3.1 Palette Élémentaire du Survoltage (`VFXConfig.ELEMENT_COLORS`)
- **`Neutre` :** Primaire `#FFDA48` `(255, 218, 72)` / Cœur `#FFFAD2` `(255, 250, 210)`
- **`Feu` :** Primaire `#FF6928` `(255, 105, 40)` / Cœur `#FFF0A8` `(255, 240, 168)`
- **`Gel` :** Primaire `#73E1FF` `(115, 225, 255)` / Cœur `#FFFFFF` `(255, 255, 255)`
- **`Acide` :** Primaire `#A5FF37` `(165, 255, 55)` / Cœur `#F5FFAA` `(245, 255, 170)`
- **`Brainrot` :** Primaire `#D24BFF` `(210, 75, 255)` / Cœur `#27D7FF` `(39, 215, 255)`

### 3.2 Candidate Agent A — « Fidèle Amélioré »
- **Description :** Conserve l'architecture exacte de `playJuiceBoostAuraFX` (`VFXManager.luau` l.3422–3476), remplace `SparkleBubble` par `FB_JuiceOverdrive_4x4` et `FB_ShockRingCartoon_4x4`, structure explicitement les 4 phases sur `4.0 s` et utilise `Plant_Fertilize` (`0 Highlight`).
- **Phasage exact (4 phases sur `4.0 s`) :**
  1. **Jauge pleine (`100/100`) :** `JuiceBoostBtn` passe en variante `Green` + bordure pulse `UIScale` doux `1.00 -> 1.08` (`1.2 s` boucle lente, `<= 1.26×`).
  2. **Activation (`t = 0.00 .. 0.35 s`) :** `AudioManager.Play3D("Plant_Fertilize", worldPos)` (note : `Juice_Activate` = `[RECOMMANDATION FUTURE NON APPLIQUÉE]`) + `VFXShockRing` sol (`0.85 -> 4.8 st`, `0.35 s`) + `CoreFlash` (`0.40 -> 1.65 st`, `0.18 s`) + burst `FB_JuiceOverdrive_4x4` (`6` / `3` part.) + rebond `PlantAnimationController.TriggerJuiceBoostAt` (`Motor6D.C0`).
  3. **4 secondes spectaculaires (`t = 0.35 .. 3.75 s`) :** émetteur continu `FB_JuiceOverdrive_4x4` (`Rate = 9` `Élevé` / `4` `Léger`, taille `0.42 -> 0.05`, `LightEmission = 0.85`) teinté par l'élément de la plante.
  4. **Fin propre (`t = 3.75 .. 4.00+ s`) :** `aura.Enabled = false` à `3.75 s` ; à `4.00 s`, `fadeOut` `Motor6D.C0` terminé + `GetActiveVFXCount() == 0` à `4.35 s`.

### 3.3 Candidate Agent B (Itération `_v2` complète post-double-VETO — prête pour arbitrage)
- **Historique VETO :** Le Juge Beauté/Fun et l'Auditeur Technique ont posé un double **VETO** sur les itérations initiales (`Agent A` jugée trop timide, et `Agent B` initiale dont le visuel montrait des confettis rectangulaires sans anneaux orbitaux `±18°`, sans `FB_JuiceOverdrive_4x4`, sans traînées `TR_SonicRibbon`, ni contraction de fin `0.25 s + 0.14 s`, et avec un taux `14/s` incohérent pour 15–20 plantes).
- **Description Agent B_v2 (redesign complet, spectaculaire et lisible) :**
  1. **Phase 1 — Jauge pleine (`100/100`) :** `JuiceBoostBtn` affiche un léger balayage/pulse `UIScale` **`1.00 -> 1.12 -> 1.00`** (`<= 1.26×`) + anneau prêt discret au sol et la `MiniCompass` indique `"⚡ Coup de Jus 100 % prêt !"`. Aucun effet monde invasif avant le clic.
  2. **Phase 2 — Activation (`t = 0.00 .. 0.35 s`) :**
     - Audio existant **`Plant_Fertilize`** (`AudioConfig` l.603 ; `Juice_Activate` = `[RECOMMANDATION FUTURE NON APPLIQUÉE]`).
     - Double onde sol synchronisée : `FB_ShockRingCartoon_4x4` cranté + `VFXMesh_ShockRing` (`0.85 -> 5.0 st`, `0.35 s`, `Transparency 0.18 -> 1`), + starburst `FB_JuiceOverdrive_4x4` (`burst <= 6` en `Élevé` / `3` en `Léger`).
     - Rebond `Motor6D.C0` (`PlantAnimationController.juiceBoostUntil`) : **`0 ScaleTo`, `0 Highlight`**.
  3. **Phase 3 — 4 secondes spectaculaires (`t = 0.35 .. 3.75 s`) :**
     - **Double anneau orbital fin (`VFXMesh_ShockRing` ×2, `Élevé` / ×1 `Léger`) :** 2 anneaux évidés fins (`épaisseur 0.08 st`, rayon `2.1 st` et `1.75 st`, `Transparency = 0.32`, inclinés **`+18°` et `-18°`**) tournant en sens inverse (`+4.2` et `-3.6 rad/s`) autour de la plante — **jamais de dôme plein**, plante et zombies 100 % visibles !
     - **Étincelles électro-prismatiques (`FB_JuiceOverdrive_4x4` + `SP_PrismaticGlint`) :** plafonnées à **`Rate = 6/s` (`Élevé`) / `3/s` (`Léger`)** par plante (avec lissage parcelle `<= 45/s` quand `15–20` plantes sont boostées simultanément pour rester largement sous `MAX_CONCURRENT_VFX = 120 / 60`), teinte primaire + cœur élémentaire.
     - **Traînées projectiles boostées (`attachProjectileTrail` si `IsJuiceBoosted`) :** bascule vers **`TR_SonicRibbon`** (`WidthScale 1.25 -> 0`, `LightEmission = 0.88`) pour rendre la cadence `×2.2` immédiatement lisible en ligne vers les zombies.
  4. **Phase 4 — Fin propre (`t = 3.75 .. 4.00+ s`) :**
     - À `3.75 s` : `aura.Enabled = false`, les anneaux orbitaux se contractent (`Size -> 0.25 st`, `Transparency -> 1` sur **`0.25 s`** `Quad.Out`).
     - À `4.00 s` : micro-flash de clôture discret (`0.35 -> 1.15 st`, **`0.14 s`**, `Transparency 0.35 -> 1`) + retour exact `Motor6D.C0` à `Idle` + destruction complète (`GetActiveVFXCount() == 0` à `4.25 s`).

---

## 4. Paramètres Roblox & Métadonnées Textures

| Paramètre Roblox | Agent A (`Élevé` / `Léger`) | Agent B_v2 (`Élevé` / `Léger`) |
| :--- | :--- | :--- |
| **`Highlight` global** | **`0` (interdit)** | **`0` (strictement interdit)** |
| **Son existant (`AudioConfig`)** | `Plant_Fertilize` (`Juice_Activate` = `[RECOMMANDATION FUTURE NON APPLIQUÉE]`) | **`Plant_Fertilize`** (`Juice_Activate` = `[RECOMMANDATION FUTURE NON APPLIQUÉE]`) |
| **Anneaux orbitaux (3.4 s)** | Aucun | **`2` `VFXMesh_ShockRing` évidés (`1` en `Léger`)**, `Transp = 0.32`, `0` dôme plein |
| **Émetteur survoltage** | `FB_JuiceOverdrive_4x4`, `Rate = 9 / 4` | `FB_JuiceOverdrive_4x4` (`Rate = 6 / 3`, `burst <= 6`) + `SP_PrismaticGlint` (`Rate = 2 / 0`, cap parcelle `<= 45/s`) |
| **Traînées projectiles boostées** | Standard | **`TR_SonicRibbon`** (`WidthScale 1.25 -> 0`, `LightEmission 0.88`) |
| **Fin propre (`3.75..4.00+ s`)** | Coupure `Enabled = false` | Décélération + contraction anneaux `0.25 s` + micro-flash clôture `0.14 s` |

### Blocs Métadonnées Textures (`NANO_BANANA_3_PROMPTS.json`)
```json
[
  {
    "texture_key": "FB_JuiceOverdrive_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_JuiceOverdrive_4x4.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Flipbooks.JuiceOverdrive (remplace SparkleBubble sur JB)",
    "size": "1024x1024 (4x4, 256x256/cellule)",
    "alpha_mode": "Straight RGBA, bords nets anti-aliasés, #FFFFFF tintable",
    "eleve_settings": { "emitCountActivation": 6, "rateSustain": 6, "size": "0.52 -> 0.06", "lifetime": "0.28..0.46", "lightEmission": 0.88 },
    "leger_settings": { "emitCountActivation": 3, "rateSustain": 3, "size": "0.47 -> 0.05", "lifetime": "0.24..0.38", "lightEmission": 0.85 }
  },
  {
    "texture_key": "FB_ShockRingCartoon_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
    "existing_vfxassets_ref": "VFXAssets.Flipbooks.ShockRing (activation 0..0.35s)",
    "size": "512x512 (4x4, 128x128/cellule)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "1.6 -> 5.0", "lifetime": "0.26..0.35", "lightEmission": 0.84 },
    "leger_settings": { "emitCount": 1, "size": "1.44 -> 4.5", "lifetime": "0.22..0.30", "lightEmission": 0.80 }
  },
  {
    "texture_key": "SP_PrismaticGlint",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Sprites.PrismaticGlint",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, irisé + variante _White #FFFFFF",
    "eleve_settings": { "rateSustain": 2, "size": "0.38 -> 0.04", "lifetime": "0.24..0.40", "lightEmission": 0.90 },
    "leger_settings": { "rateSustain": 0, "emitCountActivation": 2, "size": "0.34 -> 0.04", "lifetime": "0.22..0.32" }
  },
  {
    "texture_key": "TR_SonicRibbon",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_SonicRibbon.png",
    "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Trails.SonicRibbon (projectiles sous Coup de Jus)",
    "size": "256x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "lifetime": 0.20, "widthScale": "1.25 -> 0", "lightEmission": 0.88 },
    "leger_settings": { "lifetime": 0.16, "widthScale": "1.10 -> 0", "lightEmission": 0.80 }
  }
]
```

---

## 5. Évaluation Multi-Agents (Protocole de Concurrence)

### 5.1 Critique Zone par Zone (`/10`)

| Zone évaluée | Agent A | Agent B v1 *(Veto)* | Agent B_v2 | Analyse critique |
| :--- | :---: | :---: | :---: | :--- |
| **(a) Cœur / Plante** | `7.6` | `5.8` *(Veto)* | **`9.3`** | Les 2 anneaux évidés fins à `±18°` de B_v2 préservent 100 % de la silhouette de la plante contrairement au dôme de v1. |
| **(b) Projectiles boostés** | `7.2` | `8.5` | **`9.1`** | `TR_SonicRibbon` sur les projectiles pendant `4 s` rend la cadence `×2.2` spectaculaire en combat. |
| **(c) Sol / Activation** | `8.0` | `8.4` | **`9.2`** | Double onde `0..0.35 s` puis disparition propre sans encombrer le gazon. |
| **(d) Jauge & HUD** | `7.8` | `6.0` *(Veto)* | **`9.0`** | Pulse `1.00 -> 1.12` (`<= 1.26×` respecté) sur `JuiceBoostBtn` à `100/100`. |
| **(e) Fin propre (`4 s`)** | `7.9` | `7.5` | **`9.4`** | Contraction `0.25 s` + micro-flash clôture `0.14 s` → arrêt net et retour au calme à `0` résidu. |
| **Moyenne globale** | **`7.06 / 10`** *(audit A)* | *`7.2 (VETO)`* | **`_v2` redessiné** | **Redesign complet prêt pour arbitrage Coordinateur : anneaux `±18°`, `FB_JuiceOverdrive_4x4` (`6/s` / `3/s`), `TR_SonicRibbon`, `0.25 s + 0.14 s`.** |

### 5.2 Verdict Juge Beauté / Fun & Audit Technique
- **Juge Beauté/Fun :** `VETO` initial (A trop timide, B confettis plats) → **Proposition `_v2` redessinée soumise à ré-évaluation / arbitrage Coordinateur** (`0 Highlight`, `Plant_Fertilize`, `MAX_CONCURRENT_VFX = 120 / 60` respecté même avec 15–20 plantes boostées).
- **Auditeur Technique :**
  - **`0 Highlight`** vérifié.
  - Son existant **`Plant_Fertilize`** utilisé ; `Juice_Activate` noté `[RECOMMANDATION FUTURE NON APPLIQUÉE]`.
  - **`0` changement gameplay/stats/UI/rigs**.
  - En `Léger` : `1` seul anneau orbital, `Rate = 3/s` (`burst <= 3`), `0` camera shake, culling `<= 90 st`.
  - Budget 15–20 plantes : plafonnement parcelle `<= 45/s` + `MAX_CONCURRENT_VFX = 120 / 60`.
  - Réseau : utilise le paquet `CombatVFXBatch` `"JB"` existant (`UnreliableRemoteEvent <= 95 st`), `0` octet supplémentaire.

---

## 6. Plan d'Intégration Futur (Non Appliqué — Fichier par Fichier)

1. **`src/shared/VFXAssets.luau`** : enregistrer `VFXAssets.Flipbooks.JuiceOverdrive`, `VFXAssets.Sprites.PrismaticGlint`, `VFXAssets.Trails.SonicRibbon`.
2. **`src/shared/AudioConfig.luau`** *(optionnel futur)* : **`[RECOMMANDATION FUTURE NON APPLIQUÉE]`** ajouter `Juice_Activate` dans `AudioConfig.Sounds` (en attendant, conserver le repli actif sur `Plant_Fertilize`).
3. **`src/client/modules/VFXManager.luau`** :
   - Dans `playJuiceBoostAuraFX` (`l.3422–3476`), implémenter la chorégraphie 4 phases de B_v2 (double anneau orbital fin `VFXMesh_ShockRing`, `FB_JuiceOverdrive_4x4`, contraction propre à `3.75..4.00 s`, `0 Highlight`).
   - Dans `attachProjectileTrail` (`l.887`), si la plante source porte `IsJuiceBoosted == true`, appliquer `TR_SonicRibbon` (`WidthScale 1.25`).
4. **`src/client/modules/HudLayoutController.luau`** : dans `refreshJuiceBoostButtonStyle` (`l.2386`), ajouter une pulsation douce `<= 1.12×` lorsque `isReady == true`.
