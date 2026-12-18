# Charte Graphique 3D & Pipeline Modulaire (Blender 5.3 → Roblox Studio)

> **Référentiel officiel (mis à jour post-audit 16/12/2026 — convention v4.5 & futures 15 plantes)** pour toutes les plantes modulaires à 6 organes, les zombies, les mauvaises herbes et les props de *Brainrot Garden*.  
> **Lecture croisée obligatoire :** avant toute modélisation, rig, animation, VFX ou son, consulter également la charte sensorielle officielle [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (cible **Version B — Niveau 4 « Abusé contrôlé »**, règles `Motor6D.C0` / `SurfaceAppearance.Color` `0 Highlight` / budgets mobile `800×360` et checklists obligatoires).

---

## 1. Échelle & Repère Officiels

- **Ratio d'échelle Roblox :** `1 stud = 0.28 m` (`1 m = 3.5714 studs`).
- **Case de jardin :** `7.6 × 7.6 studs` (`2.128 m × 2.128 m`), dessus de dalle à **`Y = 1.0 stud`**.
- **Emprise cible d'une plante :** `3.0 – 4.6 studs` de large (`0.84 – 1.29 m`).
- **Hauteur assemblée cible :** `3.8 – 5.0 studs` (`1.06 – 1.40 m`).
- **Origine & Orientation :**
  - Origine `(0, 0, 0)` exactement au **centre-bas sous les racines** (`minY = 0` dans Roblox, `minZ = 0` dans Blender).
  - Avant de la plante orienté vers **`+X`** (les zombies arrivent de `+X` vers `-X`).
  - Export glTF `.glb` avec **`+Y Up` activé (`export_yup = True`)** :
    - Blender `(X, Y, Z)` → Roblox `(X, Z, -Y)`
    - Blender `+X` → Roblox `+X` (avant / canon)
    - Blender `+Z` → Roblox `+Y` (haut)
    - Blender `-Y` / `+Y` → Roblox `+Z` (droite) / `-Z` (gauche)

---

## 2. Direction Artistique 3D, Budgets Triangles & Variations A / B / C (Verrouillé 16/12/2026)

- **Style 3D des nouvelles plantes :** rendu **plus lisse, cartoon propre** (`Shade Smooth`, transitions propres, **pas de low-poly facetté**), fidèle aux images de référence (`plante_complete`, vues tous côtés, vue explosée/découpe des organes et variations).
- **Répartition Géométrie vs Texture :** **grosses formes et silhouette en 3D**, **micro-détails en texture PBR `512×512`** (écailles, taches, grains, coutures).
- **Budget mobile :** **`400 – 900` triangles par organe**, **`< 4 500` triangles par plante complète si possible** (maillage propre, sans géométrie interne inutile, mais faces de jonction fermées proprement pour rester belles en **vue explosée 3D**).
- **Organes séparés & vue explosée :** les **6 organes** (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) sont toujours exportés proprement séparés avec pivots et points d'attache nets pour permettre en jeu : l'ouverture en 6 organes dans le **Labo**, l'animation de **greffe** (*sortie ancien organe → arrivée nouveau → réassemblage*), la bascule **complète ↔ découpée dans le Codex**, et le **rassemblement des 6 pièces** à la naissance d'une hybride.
- **Variations A / B / C — Règle `3B` très encadrée :**
  - **Même maillage de base** pour A, B et C (**interdiction** de créer un nouveau corps complet ou un modèle entier séparé).
  - Couleurs, textures PBR `512×512` et VFX dédiés à chaque variation.
  - **Petits accessoires 3D optionnels autorisés sur `Hat` / `Core` / `Stem`** uniquement quand ils renforcent vraiment l'identité de la variation (ex. peignoir/serviette/concombre `AloeDocteur`, visière/langue `PimentTurbo`, ruban `BambouSniper`, lunettes `OignonPleureur`, nœud papillon `TrefleStonks`).
  - **Exigences strictes sur ces accessoires :** maillage léger respectant le budget mobile, lisible de loin, **zéro clipping**, et doté d'une petite animation ou mouvement lié à la plante.
- **Matériaux :** Principled BSDF avec noms uniques (`Mat_<EspaceNom>_<Organe>`). Toujours tester la couleur sans texture (la convertir de linéaire Blender → sRGB si l'importeur Studio la réinitialise à gris neutre).

---

## 3. Arborescence `ReplicatedStorage.Assets.PlantParts` & Stratégie V1.0

```text
ReplicatedStorage/Assets/PlantParts/
├── Bases/    -> Base_...    (Kit partagé + Default + CalibrationWitness)
├── Stems/    -> Stem_...    (Kit partagé + Default + CalibrationWitness)
├── Cores/    -> Core_...    (Priorité Blender unique par espèce)
├── Heads/    -> Head_...    (Priorité Blender unique par espèce)
├── Limbs/    -> Limbs_...   (Kit partagé + Default + CalibrationWitness)
└── Hats/     -> Hat_...     (Priorité Blender unique par espèce)
```

- **Sculptures par espèce & Variations A / B / C (`3B` très encadré) :** chaque espèce possède ses **6 organes uniques** (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) bien séparés sous `< 4 500` tris totaux si possible. Pour les **15 futures plantes**, les variations **A / B / C** partagent **le même maillage de base** (couleurs, textures PBR `512×512` et VFX différents) avec **petits accessoires 3D optionnels légers autorisés sur `Hat`/`Core`/`Stem`** (sans jamais refaire un corps complet ni un modèle entier séparé, sans clipping, avec petit mouvement lié à la plante).
- **Repli automatique (`PlantAssembler`) :** si un organe spécifique à une espèce n'est pas encore présent dans `PlantParts`, l'assembleur utilise automatiquement `Default` ou bascule proprement sur `Assets.Plants.<Espece>`. Les anciennes graines sans champ `organs` restent 100 % compatibles.

---

## 4. Spécification Exacte des 6 Organes, Hiérarchie Rig & Sockets (`Attachment`)

> **Hiérarchie Rig Verrouillée (`PlantAssembler.luau` & `PlantAnimationController.luau`) :**  
> `Root → Base → Stem → Limbs / Core → Head → Hat` (**`Head` est enfant de `Core`** pour que pétales/lunettes/coiffes suivent le visage sans drift).

Chaque organe possède son origine locale sur son socket d'ancrage bas/centre :

| Organe | Rôle visuel réel (v4.5+) | Gène lié en greffe | Sockets obligatoires (coordonnées locales en **studs** dans Roblox) |
| :--- | :--- | :--- | :--- |
| **`Base`** | Pieds / Racines / Baskets / Socle au sol | `Rendement` | `Attach_Bottom` `(0, 0, 0)` · `Attach_Top` `(0, 0.80, 0)` |
| **`Stem`** | Tige / Torse / Tronc porteur | `Vitalite` | `Attach_Bottom` `(0, 0, 0)` · `Attach_Core` `(0.35, 0.90, 0)` · `Attach_Limbs` `(0, 0.95, 0)` · `Attach_Top` `(0, 1.70, 0)` |
| **`Limbs`** | Bras / Feuilles latérales / Armes tenues | `Cadence` *(+ priorité tir si armé)* | `Attach_Center` `(0, 0, 0)` · optionnels `Muzzle_L`, `Muzzle_R`, `Muzzle_Throw` |
| **`Core`** | **Visage / Tête principale expressive** | **`Degats`** *(+ compétence espèce)* | `Attach_Bottom` `(0, 0, 0)` (sur `Stem.Attach_Core`) · `Muzzle_Core` `(face +X)` si tir frontal |
| **`Head`** | **Pétales / Collerette / Épaulières encadrant le visage** *(enfant de `Core`)* | **`Element`** (`Neutre`, `Feu`, `Gel`, `Acide`, `Brainrot`) | `Attach_Bottom` `(0, 0, 0)` · `Attach_Hat` `(sommet)` · optionnel `Orb_Top` |
| **`Hat`** | Chapeau / Couronne / Casque / Coiffe | `TraitSpecial` | `Attach_Bottom` `(0, 0, 0)` (sur `Head.Attach_Hat`) |

---

## 5. Checklist d'Import dans Roblox Studio (`rbx-import-asset`)

1. Exécuter `blender/scripts/verify_glb_budget.py` avant tout upload (vérifie tris, échelle, orientation `+X` et matériaux).
2. Importer via Open Cloud (`assetType = "Model"`), insérer dans Studio, puis contrôler :
   - **Échelle :** si le `.glb` est arrivé à `1 m = 1 stud`, appliquer `ScaleTo(currentScale / 0.28)` (`×3.5714`).
   - **Couleurs / Textures :** vérifier `MeshPart.Color` (linéaire → sRGB) ou `SurfaceAppearance`.
   - **Physique (`Motor6D` critique) :** `CanCollide = false`, `CanTouch = false`. Sur un modèle **riggé (`IsMotor6DRigged == true`)**, seul `Root` reste `Anchored = true` ; tous les organes `Organ_*` doivent rester **`Anchored = false, Massless = true`** (sinon les `Motor6D` tombent à `Active = false`). Sur un modèle statique pur (`PlantParts` catalogue avant assemblage), `Anchored = true` reste OK.
   - **Sockets :** vérifier la présence des `Attachment` aux noms exacts ci-dessus (y compris `Muzzle_Core` sur `Core`, `Muzzle_L`/`Muzzle_R`/`Muzzle_Throw` sur `Limbs` armés, et `Attach_Hat`/`Orb_Top` sur `Head`), puis ranger l'organe dans `ReplicatedStorage.Assets.PlantParts.<Dossier>/<Espece>`.
