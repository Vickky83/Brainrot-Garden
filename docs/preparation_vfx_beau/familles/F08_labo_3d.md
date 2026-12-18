# Famille VFX F08 — Labo 3D (`OrganViewportPreview` & `LabFusion` Monde)

> **Statut :** Dossier préparatoire isolé (`M3`) • **Cible :** Charte Juice Niveau 4 (« Abusé Contrôlé » — Profil `"B"`) • **Compatibilité :** Mobile `800×360` (`ScreenGui 705×280`), modes `Élevé` & `Léger`.  
> **Règle moteur impérative :** **`0 ParticleEmitter` dans `ViewportFrame`** (non rendu par le moteur Roblox). Tout effet intra-Viewport repose exclusivement sur de la géométrie 3D (`Part` / `MeshPart` low-poly dans `WorldModel`, `TweenService`, squash 3D, colliers `GraftBridge_*`, `SelectionBox`) et sur l'UI projetée (`ExplodedLabel_*`). **`0` modification UI, gameplay ou rig dans ce dossier préparatoire.**

---

## 1. Diagnostic des Écarts Actuels (Ancré dans `copies_travail/`)

1. **Éclats 3D intra-Viewport cubiques (`OrganViewportPreview.luau` l.843–870) :** `spawn3DBurstShards` instancie des `Part` `Block` rectangulaires (`LabBurstShard3D_*`) tournés à 45°, et `spawnDnaRingFlash` (`l.946–1001`) utilise de simples cylindres pleins `LabDnaRingFlash_*` au lieu de vrais anneaux évidés / étoiles facettées 3D (`VFXMesh_ShockRing` / `VFXMesh_ImpactBurst` / étoile à facettes).
2. **`GraftBridge_*` statiques à l'emboîtement (`PlantAssembler.luau` l.872–909, `OrganViewportPreview.luau` l.408–415, l.1425) :** les ponts `GraftBridge_*` passent brutalement de `Transparency = 1` à `0` en couleur tige unie à la fin du réassemblage, sans lueur de soudure ADN transitoire (`#27D7FF` cyan -> couleur tige).
3. **`LabFusion` monde sur-utilisant `SparkleBubble` (`VFXManager.luau` l.3946–3997) :** la double spirale cyan/magenta (`LabSpiralCyan`, `LabSpiralMagenta`) et l'explosion dorée secrète (`SecretRecipeGoldBurst`) utilisent toutes `SparkleBubble` au lieu de mélanger `SP_PrismaticGlint` et `FB_JuiceOverdrive_4x4` / `FB_ShockRingCartoon_4x4`.

---

## 2. Références Garden Warfare Exploitées (Zéro Copie)

- **`gw2/gw2-12-plants-vs-zombies-garden-warfare-2-rose-arcan.png`** *(provenance `SOURCES.md` : `content.pulse.ea.com`, `1920×1080`)* — Principe observé : **anneaux lumineux orbitaux nets autour des membres** qui lisent immédiatement l'état magique/techno sans masquer la silhouette. Transposition : colliers de socket 3D (`LabSocketRing3D`) et triple anneau ADN incliné (`18° / -18° / 24°`) dans `PreviewWorld`.
- **`gw2/gw2-13` & `gw2-14` *(Rose Arcane)* ** *(provenance `SOURCES.md` : `images.gamewatcherstatic.com` `1280×720`, `file.hstatic.net` `1024×576`)* — Principe observé : **noyau concentré contrastant avec un halo périphérique léger**. Transposition : convergence spirale des 6 organes vers le centre suivi d'un squash-pop d'emboîtement et d'un anneau ADN.
- **`bfn/bfn-05` & `bfn/bfn-11`** *(provenance `SOURCES.md` : `static0.srcdn.com` `1400×700`, `cdn.allware.com` `1920×1080`)* — Principe observé : **faisceaux de révélation et étincelles prismatiques nettes** au point d'impact/apparition. Transposition : en monde 3D uniquement (`LabFusion` sur `GeneticsMachine` / `PorchMachine`), double hélice `VFXMesh_DNAHelix` + spirale cyan `#27D7FF` / magenta `#FF3AA8` + burst or `#FFE036` sur recette secrète.

---

## 3. Propositions Concurrentes (Agent A vs Agent B)

### 3.1 Les 4 séquences couvertes par `F08`
1. **Vue Explosée (`SetExploded`) :** micro-frémissement `0.06 s` (3 pas de `0.02 s`, amplitude `0.055 st`) → séparation élastique `Back.Out` (`0.32 s`) des 6 organes (`Base`, `Stem`, `Core`, `Limbs`, `Head`, `Hat`) → révélation échelonnée (`0.032 s`) des 6 pilules projetées `ExplodedLabel_*` (`Camera:WorldToViewportPoint` + passe anti-chevauchement `0.068`).
2. **Séquence de Greffe (`PlayGraftSequence`) :** micro-tremble `0.05 s` → éclatement `0.28 s` → pullback (`0.07 s`) + anneau socket 3D cyan `#5AE4FF` + éjection tournoyante `0.26 s` (`Back.In`) → entrée overshoot `0.28 s` (`Back.Out`) + anneau socket doré `#FFD856` + squash-pop 3D `0.14 s` (`playOrganSquashPop`) → réassemblage cascade (`0.04 s` d'écart) + triple anneau ADN + soudure `GraftBridge_*`.
3. **Naissance d'Hybride (`PlayHybridBirthSequence`) :** 6 organes écartés (`×1.65`) → convergence spirale en cascade (`0.46 s` par organe, décalage `0.05 s`, rotation `±115°`) → activation `GraftBridge_*` → triple anneau ADN doré (`#FFD856` / `#FFF0A5` / `#FFE478`) + éclats géométriques 3D facettés (`10` en B) + `GraftSuccessFlash` `GoldBg` (zéro flash blanc).
4. **Effet Monde `LabFusion` (sur `GeneticsMachine` / `PorchMachine`) :** anneau sol cyan + flash cœur magenta/or + hélice 3D `VFXMesh_DNAHelix` montante et rotative (`0.85 s` normal / `1.05 s` secret) + double spirale particulaire + explosion or sur `isSecretRecipe == true`.

### 3.2 Candidate Agent A — « Fidèle Amélioré »
- **Description :** Conserve les `Part` cylindriques et cubes actuels de `OrganViewportPreview.luau`, ajoute un léger fondu lumineux sur les colliers `GraftBridge_*` à l'emboîtement (transition `Neon` `#27D7FF` `0.18 s` → `SmoothPlastic` couleur tige), et améliore `LabFusion` monde en remplaçant `SparkleBubble` par `SP_PrismaticGlint` + `FB_ShockRingCartoon_4x4`.
- **Phasage exact (secondes) :**
  - **Vue Explosée :** `0.00..0.06 s` micro-tremble → `0.06..0.38 s` `Back.Out` → `0.38..0.58 s` pop `ExplodedLabel_*` (`0.62 -> 1.0`).
  - **Greffe :** `0.00..0.05 s` tremble → `0.05..0.33 s` éclatement → `0.33..0.66 s` pullback + anneau cyan + sortie → `0.66..1.08 s` entrée + anneau or + squash `0.14 s` → `1.08..1.58 s` cascade `0.04 s` + triple anneau ADN + colliers `GraftBridge_*` (`0.18 s`).
  - **Naissance Hybride :** `0.00..0.71 s` spirale 6 organes → `0.71..1.16 s` triple anneau or + `10` éclats 3D (`Block`) + squash `0.18 s`.
  - **Monde `LabFusion` :** `0.00..0.85 s` (`1.05 s` secret) + retour au calme `<= 1.15 s`.

### 3.3 Candidate Agent B — « Atelier Holo-DNA Facetté (0 ParticleEmitter en Viewport) »
- **Description :** Sublime le rendu 3D du `ViewportFrame` **uniquement avec de la géométrie 3D / `MeshPart` (`0 ParticleEmitter`)** et enrichit `LabFusion` monde :
  - **Anneaux évidés 3D (`VFXMesh_ShockRing`) :** remplace les cylindres pleins `LabSocketRing3D` et `LabDnaRingFlash_*` dans `PreviewWorld` par des clones de `VFXMesh_ShockRing` (anneau tore/cranté évidé `<= 180` tris, `0` disque plein qui coupe la plante).
  - **Éclats étoilés facettés 3D :** remplace les cubes `Block` `LabBurstShard3D_*` par des **clones `VFXMesh_ImpactBurst` / prismes losanges 3D** (`8` pour greffe, `12` or/cyan pour naissance hybride, rotation multi-axes `Back.Out`, taille `0.24 -> 0.02`, `0 ParticleEmitter`).
  - **Colliers ADN pulsants (`GraftBridge_*`) :** à la fin de la phase de réassemblage (cascade `0.04 s`), chaque `GraftBridge_*` présent s'allume brièvement en **anneau de soudure ADN double-ton** (pulse `Neon` `#27D7FF` → `#FFD856` → couleur tige `SmoothPlastic` en `0.26 s`), rendant la connexion hybride visuellement logique et gratifiante.
  - **Mode `Léger` intra-Viewport :** conserve l'intégralité de la chorégraphie (anticipation `0.06 s`, squash, cascade `0.04 s`, triple anneau) mais réduit les éclats 3D de `10–12` à `5–6` pièces pour soulager les GPU mobiles.
  - **Monde `LabFusion` :** ajoute un faisceau court `TR_BeamTexture` vertical (`H = 9 st`, `0.55 s`, cyan/magenta ou or secret) autour de `VFXMesh_DNAHelix` + `SP_PrismaticGlint` + `FB_JuiceOverdrive_4x4` sur recette secrète (`8` / `4` particules en `Élevé` / `Léger`).
- **Garde-fou strict :** `0` modification des `Motor6D`, des modèles de plantes, ni des layouts/boutons de `MachineUI.luau`. Reset strict via `cancelSequences()` si le Labo est fermé `< 0.4 s`.

---

## 4. Paramètres Roblox & Métadonnées Textures

| Paramètre Roblox | Agent A | Agent B |
| :--- | :--- | :--- |
| **`ParticleEmitter` dans `ViewportFrame`** | **`0` (strictement interdit)** | **`0` (strictement interdit)** |
| **Géométrie 3D dans `PreviewWorld`** | `Cylinder` plein + `Block` (`10` éclats) | **`VFXMesh_ShockRing` évidé + `VFXMesh_ImpactBurst` facetté** (`10–12` `Élevé`, `5–6` `Léger`) |
| **Colliers `GraftBridge_*`** | Transition `Neon` `#27D7FF` `0.18 s` | Pulse double-ton `#27D7FF -> #FFD856 -> tige` (`0.26 s`) |
| **Cascade réassemblage** | `0.04 s` entre les 6 organes (`Back.Out` `0.30 s`) | Idem + micro-ring socket à chaque organe posé (`Core`, `Limbs`, `Head`) |
| **6 pilules `ExplodedLabel_*`** | `WorldToViewportPoint` + anti-chevauchement (`0.032 s` stagger) | Idem (`Back.Out`, `UIScale` `0.62 -> 1.0`) |
| **Audio (`AudioConfig`)** | `Lab_Open`, `Lab_Explode`, `Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`, `Lab_HybridBirth` | Idem |

### Blocs Métadonnées Textures
> **Règle explicite F08 :** Tous les effets intra-`ViewportFrame` (`ExplodedView`, `GraftSequence`, `HybridBirthSequence`) utilisent `"texture_meta": "N/A — 0 ParticleEmitter in ViewportFrame (3D mesh/Tween only)"`. Les textures ci-dessous concernent exclusivement **`LabFusion` en monde 3D** (`GeneticsMachine` / `PorchMachine`).

```json
{
  "viewport_frame_layers": {
    "ExplodedView_3D": { "texture_meta": "N/A — 0 ParticleEmitter in ViewportFrame (3D mesh/Tween only)" },
    "GraftSequence_3D": { "texture_meta": "N/A — 0 ParticleEmitter in ViewportFrame (3D mesh/Tween only)" },
    "HybridBirth_3D": { "texture_meta": "N/A — 0 ParticleEmitter in ViewportFrame (3D mesh/Tween only)" }
  },
  "world_labfusion_textures": [
    {
      "texture_key": "SP_PrismaticGlint",
      "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
      "existing_vfxassets_ref": "VFXAssets.Sprites.PrismaticGlint (remplace SparkleBubble sur LabSpiralCyan/Magenta)",
      "size": "256x256",
      "alpha_mode": "Straight RGBA, irisé + variante _White #FFFFFF",
      "eleve_settings": { "emitCount": 8, "size": "0.48 -> 0.06", "lifetime": "0.35..0.58", "lightEmission": 0.88 },
      "leger_settings": { "emitCount": 4, "size": "0.43 -> 0.05", "lifetime": "0.30..0.48", "lightEmission": 0.85 }
    },
    {
      "texture_key": "TR_BeamTexture",
      "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
      "existing_vfxassets_ref": "VFXAssets.Trails.BeamTexture (faisceau vertical LabFusion)",
      "size": "512x256 seamless U",
      "alpha_mode": "Straight RGBA, #FFFFFF tintable",
      "eleve_settings": { "beamWidth0": 1.6, "beamWidth1": 0.9, "textureSpeed": 2.2, "lightEmission": 0.88 },
      "leger_settings": { "enabled": false }
    },
    {
      "texture_key": "FB_JuiceOverdrive_4x4",
      "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_JuiceOverdrive_4x4.png",
      "existing_vfxassets_ref": "Nouvelle clé VFXAssets.Flipbooks.JuiceOverdrive (Recette Secrète)",
      "size": "1024x1024 (4x4, 256x256/cellule)",
      "alpha_mode": "Straight RGBA, #FFFFFF tintable",
      "eleve_settings": { "emitCount": 6, "size": "0.72 -> 0.08", "lifetime": "0.38..0.62", "lightEmission": 0.90 },
      "leger_settings": { "emitCount": 3, "size": "0.65 -> 0.07", "lifetime": "0.32..0.50", "lightEmission": 0.85 }
    },
    {
      "texture_key": "FB_ShockRingCartoon_4x4",
      "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
      "existing_vfxassets_ref": "VFXAssets.Flipbooks.ShockRing",
      "size": "512x512 (4x4, 128x128/cellule)",
      "alpha_mode": "Straight RGBA, #FFFFFF tintable",
      "eleve_settings": { "emitCount": 1, "size": "1.5 -> 5.2", "lifetime": "0.35..0.45", "lightEmission": 0.82 },
      "leger_settings": { "emitCount": 1, "size": "1.35 -> 4.68", "lifetime": "0.30..0.38", "lightEmission": 0.78 }
    }
  ]
}
```

---

## 5. Évaluation Multi-Agents (Protocole de Concurrence)

### 5.1 Critique Zone par Zone (`/10`)

| Zone évaluée | Agent A | Agent B | Analyse critique |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Plante Preview** | `8.2` | **`9.3`** | Les anneaux évidés `VFXMesh_ShockRing` en B évitent le disque cylindrique plein qui traversait le torse. |
| **(b) Éjection / Convergence** | `8.3` | **`9.2`** | Pullback + rotation overshoot + éclats facettés `VFXMesh_ImpactBurst` offrent une silhouette premium en capture figée. |
| **(c) Colliers / Socle** | `7.8` | **`9.1`** | Le pulse de soudure ADN sur `GraftBridge_*` justifie visuellement la greffe d'espèces différentes. |
| **(d) Pilules & `MachineUI`** | `8.6` | **`9.0`** | Les 6 `ExplodedLabel_*` restent 100 % lisibles à `800×360` sans chevaucher le CTA `GREFFER / FUSER`. |
| **(e) Monde `LabFusion`** | `8.0` | **`9.2`** | Faisceau `TR_BeamTexture` + `VFXMesh_DNAHelix` + `SP_PrismaticGlint` créent un repère fort dans le Hub/Porche. |
| **Moyenne globale** | **`7.72 / 10`** | **`8.76 / 10`** | **Comparatif neutre prêt pour arbitrage du Coordinateur (0 ParticleEmitter en ViewportFrame).** |

### 5.2 Verdict Juge Beauté / Fun & Audit Technique
- **Juge Beauté/Fun :** `PASS` sur A et B — **Candidats prêts pour arbitrage Coordinateur** (anneaux évidés + étoiles facettées 3D + soudure `GraftBridge_*` + 6 pilules `ExplodedLabel_*` sans aucune particule Viewport).
- **Auditeur Technique :**
  - `0 ParticleEmitter` dans `ViewportFrame` vérifié.
  - `0` modification de modèle, rig ou UI.
  - `CancelSequences()` nettoie `transitionTrove`, `sequenceTrove`, `fxTrove` si fermeture `< 0.4 s`.
  - `LabFusion` monde sous `MAX_CONCURRENT_VFX <= 120 / 60`, `Highlight = 0`, culling `<= 90 st`.

---

## 6. Plan d'Intégration Futur (Non Appliqué — Fichier par Fichier)

1. **`src/client/modules/OrganViewportPreview.luau`** :
   - Dans `spawnSocketRing3D` (`l.792`) et `spawnDnaRingFlash` (`l.946`), privilégier `VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ShockRing)` (clones `MeshPart` évidés dans `WorldModel`) avec repli cylindre.
   - Dans `spawn3DBurstShards` (`l.823`), privilégier `VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ImpactBurst)` avec échelle réduite en `Léger`.
   - Dans `setBridgesVisible(true)` à la fin de `playGraftSequence` (`l.1425`) et `playHybridBirthSequence` (`l.1554`), jouer un pulse de soudure `#27D7FF -> couleur tige` de `0.26 s` via `sequenceTrove`.
2. **`src/client/modules/VFXManager.luau`** : dans `playLabFusionFX` (`l.3861`), remplacer `SparkleBubble` par `SP_PrismaticGlint` + `FB_JuiceOverdrive_4x4` (secret) et ajouter le faisceau `TR_BeamTexture` (`Eleve` uniquement).
