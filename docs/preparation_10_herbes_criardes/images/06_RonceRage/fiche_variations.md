# Fiche des Variations & Cohérence 3D — Herbe #06 : Ronce-Rage (`06_RonceRage`)

> **Statut :** 🟡 Image maître `01_principal_3q_avant.png` validée (`1/19` PNG unique, `02..19` en attente).  
> **Passerelle jeu existant :** Évolution officielle de `RonceBrainrot` (**Rare** — poids `5 %`, `2,7` studs de haut, `2,2` studs de large).  
> **Dossier isolé :** `docs/preparation_10_herbes_criardes/images/06_RonceRage/` (aucune modification du jeu, de `src/`, de `blender/` ni de `Jardin1212`).

---

## 1. Identité & Règle de Cohérence 3D (Invariants A / B / C)

Sur les **19 vues** (`01..19`) et les **3 variations (A / B / C)**, le maillage de base, les proportions trapues à épaules larges en V (`2,7 st` de haut × `2,2 st` de large), le pivot au sol (`minY = 0.000`, face avant **`+X`**) et la découpe en **6 pièces séparables** restent strictement identiques (Règle `3B` très encadrée, **zéro nouveau corps**, **`1` seul atlas PBR `512×512`**, **`0` Emissive GLTF**, **`0` transparence empilée**, budget cible **`~2 350` tris**).

### Les 6 Pièces Séparables (Mini-Rig `5–7` os / `Motor6D`)

| Pièce | Rôle visuel & mécanique | Pivot / Ancrage & Points d'attention 3D |
| :--- | :--- | :--- |
| **`Roots_BriarBase`** | Socle de ronces sombres enroulées en collerette serrée posée à plat sur le sol (tertre racinaire ornementé). | Enfant de **`Root`** (seule pièce `Anchored = true`, `minY = 0.000`). Face inférieure fermée proprement. Reste `0,35 s` au sol au moment où Ronce-Rage décolle. |
| **`Body_Angry`** | Bulbe-torse trapu en V musclé, visage furieux (`+X`), bouche rectangulaire à **4 gros crocs arrondis blancs** + langue cyan, **6 à 8 grosses épines coniques lisses** vert acide sur les flancs. | Pivot bas-centre sur `Roots_BriarBase`. `Shade Smooth`, transitions propres (jamais de low-poly facetté). La veine cartoon en croix sur le front est **peinte en texture `512×512`** (0 micro-mesh). |
| **`Brow_Angry`** | Gros bloc de sourcils obliques épais en `\ /` écrasant les yeux jaunes furieux. | Enfant de `Body_Angry` (face `+X`), légèrement avancé pour ne jamais traverser les yeux en animation de colère (`±12°`) ou de secousses (`±18°`). |
| **`Arms_Fists_L`** | Bras-ronce gauche épais et musclé terminé par un **poing de boxe épineux** (2–3 petites épines bombées épaisses). | Enfant flanc gauche de `Body_Angry` (`Arm.L`). Articulation propre pour la garde de boxe à l'approche et les coups dans le vide en *Idle*. |
| **`Arms_Fists_R`** | Bras-ronce droit épais et musclé terminé par un **poing de boxe épineux** symétrique. | Enfant flanc droit de `Body_Angry` (`Arm.R`). Vérifier une marge de `>= 4 cm` devant la bouche/les joues en garde de boxe (zéro clipping). |
| **`Crown_SpikesCrystal`** | Couronne de **5 griffes épineuses sombres** sertissant solidement un **gros cristal taillé brillant** (ancré dans le calice, zéro pièce flottante). | Enfant sommet de `Body_Angry` (`Attach_Top` / `Leaves_Crown`). Rendu cristal obtenu par PBR satiné/brillant (`Roughness ~0,15–0,20`, zéro transparence verre ni map Emissive cassée). |

---

## 2. Les 3 Variations Officielles (Règle `3B` — Même Maillage de Base)

### Variation A (Base officielle) — Ronce-Rage Classique
- **Palette principale :** Bulbe violet-bordeaux intense (`#9C28B8`) avec dégradé front rouge colère (`#FF3B5C`), socle de ronces violet sombre (`#3D1C4A`), **6 grosses épines vert acide néon (`#A6FF38`)**, yeux jaunes furieux, 4 crocs blancs + langue cyan, **cristal jaune-or (`#FFD840`)**.
- **Rareté & Rôle en jeu :** **Rare (`5 %`)** — première herbe Rare à forte présence dans la `WeedZone` (`14 $` BrainCash + `45 %` ⚙️ Organe + Boost **« Rage Verte »** `+10 %` cadence `20 s` prochaine vague OU `20 %` Engrais).
- **Lisibilité mobile :** Contraste maximal violet/rouge + épines vert acide + cristal doré immédiatement repérable au milieu des herbes communes vertes.

### Variation B (Secondaire) — Ronce-Rage Volcanique
- **Palette & micro-détail léger :** Bulbe **rouge magma profond** et **charbon ardoise**, socle de ronces basalte sombre, **épines orange lave vif**, **cristal ambre brûlant** au sommet, et **1 petite fissure lumineuse peinte** (texture PBR uniquement, `0` géométrie en plus) sur le front à la place/en complément de la veine de colère.
- **Invariants respectés :** Exactement le même maillage de base, les mêmes 6 pièces séparables, la même silhouette en V, la même échelle (`2,7 st`) et le même mini-rig.
- **Usage conseillé :** Variante météo chaude / événement volcanique ou collection Herbier.

### Variation C (Prestige / Shiny) — Ronce-Rage Améthyste Royale
- **Palette & petit ornement prestige léger :** Bulbe **violet royal sombre satiné** à reflets métalliques propres, socle de ronces noir-améthyste bordé d'or peint, **épines cyan-or métalliques**, et **gros cristal magenta-or taillé** légèrement plus facetté/orné sur `Crown_SpikesCrystal` (sans modifier le corps ni dépasser le budget triangles).
- **Invariants respectés :** Même silhouette, même socle de ronces, même posture boxe et même rig `Motor6D`.
- **Usage conseillé :** Variante Shiny / Prestige rare de l'Herbier (`0` pay-to-win, fort effet collection).

---

## 3. Points d'Attention 3D & Risques à Anticiper (Blender 5.3 → Roblox Mobile)

1. **Épines épaisses et lisses (`6 à 8` max) :** ne jamais sculpter d'aiguilles fines ni de ronces filiformes (illisibles sur écran `800×360` et coûteuses en triangles). Toutes les épines vert acide doivent être des **cônes arrondis/bombés épais** (`>= 3–4 cm` réels à la base), bien ancrés dans `Body_Angry` et `Arms_Fists_L/R`.
2. **Ancrage strict du cristal sommital (`Crown_SpikesCrystal`) :** le cristal jaune-or doit être **physiquement enfoncé et enserré** par les 5 griffes sombres du calice — zéro flottement autorisé.
3. **Zéro transparence verre & zéro map Emissive GLTF :** la brillance du cristal (`#FFD840`) et des épines acides (`#A6FF38`) vient uniquement de couleurs saturées + `Roughness` basse (`~0,18`) dans le PBR `512×512`, pour éviter tout bug `SurfaceAppearance` ou surcharge mobile.
4. **Dégagement en garde de boxe (`Arms_Fists_L/R`) :** lors du rigging, placer les pivots d'épaules légèrement vers l'extérieur en V pour que les poings levés ne traversent ni les crocs de la bouche ni les 6 épines latérales pendant les secousses d'arrachage (`±18°`).
5. **Bouche & sourcils avancés en `+X` :** les yeux jaunes, les sourcils `Brow_Angry` et les 4 crocs blancs doivent ressortir nettement en avant du bulbe (faces de jonction fermées proprement) pour rester expressifs même à `40–50` studs dans la `WeedZone`.
6. **Budget triangles & performance `WeedZone` :** viser **`~2 350` tris** (`Roots_BriarBase ~320`, `Body_Angry ~650`, `Brow_Angry ~140`, `Arms_Fists_L/R ~340`, `Crown_SpikesCrystal ~420`, visage/crocs `~480`), `1` atlas `512×512`, `0` physique serveur.

---

## 4. Auto-Évaluation & Verrouillage Visuel (Étalon `01_principal_3q_avant.png`)

### Image Maître Validée (`1/19`)
- **`01_principal_3q_avant.png` — ✅ 10/10 (aucun défaut, validée comme référence absolue pour `02..19`)**
  - **Fichier :** PNG natif (`89 50 4E 47`), `1024×1024`, `1 483 891` octets, SHA256 `798E62B3902CD8E5C43F0C42B34EC8573E0B8DB59A0D6E84DFC11234F2AA4C21`.
  - **Style & rendu :** vinyle cartoon lisse moderne parfaitement aligné sur `01_MentheChill` et `fusion_A_vinyl_chaos_pop`, zéro low-poly facetté, fond studio bleu-ardoise `#141D2B → #24394E`, zéro texte/logo.
  - **Détails visuels verrouillés pour `02..19` et la future 3D :**
    1. **Socle double-niveau (`Roots_BriarBase`) :** tertre de terre brun-chaud à cailloux/racines ramifiées posé bien à plat au sol, surmonté d'une **collerette serrée de ronces violet sombre enroulées** portant de petites épines violettes.
    2. **Corps (`Body_Angry`) :** bulbe ovale-trapu violet intense (`#9C28B8`) avec dégradé **front rouge colère (`#FF3B5C`)**, veine cartoon en croix (`💢`) placée sur la **tempe droite** (haut droit côté spectateur), et **grosses épines coniques lisses vert acide (`#A6FF38`)** réparties symétriquement sur les flancs (dont 2 plus basses de part et d'autre du ventre).
    3. **Visage & sourcils (`Brow_Angry`) :** gros sourcils obliques épais violet sombre en `\ /` écrasant deux yeux jaune vif aux pupilles serrées ; grande bouche rectangulaire ouverte à **4 gros crocs arrondis blancs** (2 en haut, 2 en bas) + petite rangée de dents arrière et **langue cyan brillante**.
    4. **Bras-poings (`Arms_Fists_L/R`) :** deux bras musclés violets bien écartés latéralement (zéro clipping visage), avant-bras parcourus de **lignes de liane verte peintes** et garnis de petites épines coniques vert acide, poings fermés en garde de boxe.
    5. **Coiffe (`Crown_SpikesCrystal`) :** calice de **5 feuilles-griffes violet sombre** recourbées serrant solidement à sa base un **gros cristal jaune-or facetté satiné (`#FFD840`)** (zéro flottement).
  - **Difficulté 3D estimée :** **Moyenne (`3/5`)** — silhouettes propres et symétriques (`~2 350` tris), seul point d'attention : garder les épines en gros cônes simples (`6–8` corps + `3–4` par bras) et les stries vertes des avant-bras peintes dans la texture `512×512`.

### Vues en Attente (`02..19`)
- `02_vue_face.png` à `19_planche_variations_ABC.png` : à générer en référençant strictement `01_principal_3q_avant.png`.
