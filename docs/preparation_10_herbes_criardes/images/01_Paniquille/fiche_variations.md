# Fiche des Variations & Cohérence 3D — Herbe 01 : Paniquille (`01_Paniquille`)

> **Statut :** ✅ Complet et inspecté visuellement (**`19/19` PNG uniques**, `19/19` SHA256 distincts, `0` copie déguisée, `0` image à refaire).  
> **Évolution de :** `HerbeHurlante` (Commun, `26 %`, `5 $` BrainCash, `8 %` ⚙️, `+0,5 s` grâce combo).  
> **Taille cible Roblox :** **`2,3` studs** de haut × **`1,7` studs** de large (`minY = 0.000`, face avant `+X`, style cartoon moderne lisse vinyle — zéro low-poly facetté).  
> **Budget cible 3D :** **`~1 750` triangles** total (`1` seul atlas PBR `512×512`, `0` Emissive, `0` transparence verre).

---

## 1. Ce qui ne change pas entre les 3 variations (100 % même maillage & mini-rig)

Conformément à la règle **`3B` très encadrée** (`CATALOGUE_PIECES_10_HERBES.md` & `blender/CHARTE_3D_PIPELINE.md`), les variations **A**, **B** et **C** partagent **strictement le même maillage de base, les mêmes proportions (`2,3` st × `1,7` st) et les mêmes `5` groupes de pièces séparables** (pilotés par mini-rig `Motor6D` / armature légère côté client, seul `Root` ancré) :

| Pièce séparée | Os / Pivot | Rôle visuel & mécanique | Points de couture / propreté 3D |
| :--- | :--- | :--- | :--- |
| **`Roots_Mound`** | `Root` (`minY = 0.000`, seule pièce `Anchored = true`) | Tertre de terreau chaud + **5 racines brunes charnues et courbées** bien agrippées au sol. | Face inférieure fermée proprement (`gap = 0.000` sur `WeedFloor`). Reste `0,35 s` au sol au décollage puis s'efface. |
| **`Body_Core`** | `Body_Core` (pivot bas-centre sur le tertre) | Bulbe lisse en **goutte verticale élancée** + visage frontal (`+X`) : deux énormes yeux asymétriques (un plus grand que l'autre) à pupilles minuscules et sourcils en `^ ^`. | `Shade Smooth` intégral sans facettes dures. Yeux et cavité buccale bien avancés en `+X` (aucun enfoncement dans le bulbe). |
| **`Mouth_Jaw`** | `Mouth_Jaw` (enfant de `Body_Core`) | Mâchoire / bouche géante en **O vertical** avec **2 petites dents blanches arrondies** et **langue rose**. | Fermeture arrière propre pour la vue explosée ; grande amplitude d'ouverture pendant l'étirement et le cri. |
| **`Leaves_Crown`** | `Leaves_Crown` (`Attach_Top` au sommet de `Body_Core`) | Couronne hérissée de **5 feuilles pointues épaisses et bombées** (`>= 3 cm` réels) entourant le **gros bourgeon tulipe** central. | Aucune feuille papier 2D ; raccord bombé propre au sommet du bulbe pour le hérissement de panique. |
| **`Arms_Leaves_L/R`** | `Arm.L` / `Arm.R` (flancs gauche/droit de `Body_Core`) | **2 petits bras-feuilles charnus** levés en panique (`\o/`) ou rentrés près du corps en attente. | Pivots d'épaules dégagés du bulbe pour agiter les bras librement sans clipping. |

---

## 2. Les 3 Variations Officielles (A / B / C)

### Variation A (Base officielle) — Paniquille Prairie
- **Couleurs :** Vert prairie vif (`#4ED144`) vers vert tendre (`#86F068`), bourgeon tulipe rose vif (`#FF4E9E`), yeux blancs brillants, langue rose, terreau brun chaud (`#6E492B`).
- **Ce qui change :** Palette principale officielle du jeu (`WeedZone`), contraste immédiat entre le vert lime saturé et le bourgeon tulipe rose vif très lisible sur téléphone (`800×360`).
- **Ce qui ne change pas :** Maillage exact, proportions `2,3 st`, 5 feuilles pointues, 5 racines souples, visage hyper-paniqué.
- **Rareté & usage :** **Commun (`26 %`)** — herbe nerveuse d'entrée de jeu qui lance et prolonge les combos rapides (`0,28 s`, `+0,5 s` grâce combo).

### Variation B (Secondaire) — Paniquille Automne
- **Couleurs :** Vert olive-doré, pointes des 5 feuilles dégradées orange citrouille, bourgeon tulipe jaune vif, terreau ambré chaud.
- **Ce qui change :** Nouvelle texture PBR `512×512` chaude automnale + **1 micro-détail peint léger** : de petites taches de rousseur peintes sur les joues (zéro géométrie lourde ajoutée).
- **Ce qui ne change pas :** Exactement le même maillage de base, les mêmes 5 pièces séparées et le même mini-rig.
- **Rareté & usage :** Variante saisonnière / météo ou collection secondaire.

### Variation C (Prestige / Shiny) — Paniquille Néon-Étoile
- **Couleurs :** Vert menthe éclatant à reflets cyan satinés (`Roughness` bas propre, **0 Emissive GLTF cassé**), bourgeon tulipe magenta brillant, terreau sombre parsemé de minuscules éclats dorés peints.
- **Ce qui change :** Finition brillante collector + **1 seul petit ornement prestige léger** solidement ancré au sommet du bourgeon : un **petit pistil étoile dorée** (`Accessory_Top` intégré dans le budget `< 1 900` tris, zéro pièce flottante).
- **Ce qui ne change pas :** Exactement la même silhouette goutte, le même visage paniqué, le même tertre à 5 racines et les 5 pièces séparées.
- **Rareté & usage :** Variante Shiny / Collection Prestige de l'Herbier.

---

## 3. Points d'Attention pour la Future Fabrication 3D (Blender 5.3 → Roblox)

1. **Épaisseur des 5 feuilles & 2 bras-feuilles :** conserver une épaisseur minimale `>= 3 cm` réels (style figurine vinyle dodue) — jamais de plans minces qui disparaissent à distance sur téléphone.
2. **Asymétrie contrôlée des yeux :** garder un œil nettement plus grand que l'autre (`~1,20×`) pour l'identité comique paniquée, tout en gardant les globes oculaires bien proéminents en `+X` et collés proprement sur le bulbe (`0` Z-fighting).
3. **Élastique d'arrachage (`Pull_Stretch`) :** prévoir 3 à 4 boucles d'arêtes horizontales propres sur `Body_Core` pour supporter l'étirement `Scale Y ×1,35` sans pincement, et garder la base du bulbe fermée dessous pour la pose `12_pose_cri_sortie_terre` (racines exposées au décollage).
4. **Raccord du bourgeon rose & du pistil étoile (Variation C) :** le bourgeon tulipe est fermement enfoncé au cœur des 5 feuilles (aucun vide) ; le petit pistil étoile dorée de la Variation C est ancré directement dans le haut du bourgeon (aucune pièce flottante).
5. **Zéro transparence verre / zéro Emissive :** les gouttes de sueur (`10_pose_approche_reaction`), mottes de terre et étincelles (`12`, `13`) seront rendues côté client Roblox via `ParticleEmitter`, jamais en géométrie transparente lourde sur le mesh de l'herbe.

---

## 4. Verrouillage Visuel de l'Image Maître (`01_principal_3q_avant.png`) pour `02..19` & 3D

- **Verdict visuel : ✅ 10/10 (zéro défaut)** — rendu vinyle cartoon lisse parfaitement aligné sur `01_MentheChill` et `04_RougiPousse`, zéro low-poly facetté, zéro texte/logo, fond studio bleu-ardoise `#141D2B → #24394E`.
- **Format & empreinte vérifiés :** PNG natif (`89 50 4E 47`), `1024×1024`, `1 324 849` octets, SHA256 `6E1D2F5044B662542F599A2B95D8C291F123787A041F8474D4B66E0B3A2E84B0`.
- **Repères exacts verrouillés à conserver sur `02..19` et en Blender 3D :**
  - **Bulbe (`Body_Core`) :** goutte vert prairie satiné (`#4ED144 → #86F068`) avec légères nervures verticales douces se rejoignant en pointe-collerette sous les feuilles du sommet.
  - **Visage asymétrique (`+X`) :** œil droit du personnage (gauche écran) **nettement plus grand** que l'œil gauche (droite écran), pupilles noires minuscules, deux gros sourcils brun-charbon obliques en panique, bouche géante ouverte en arche/O bordeaux sombre avec **2 grosses dents supérieures blanches arrondies** et **langue rose bombée**.
  - **Couronne (`Leaves_Crown`) :** **5 feuilles vertes épaisses recourbées vers l'extérieur** entourant un **gros bourgeon tulipe rose vif fermé** (`#FF4E9E`, 3–4 pétales charnus).
  - **Bras-feuilles (`Arms_Leaves_L/R`) :** deux bras verts charnus levés en `\o/`, terminés chacun par une **main-feuille moufle** (lame ovale épaisse + petit pouce-bourgeon côté intérieur).
  - **Tertre & racines (`Roots_Mound`) :** tertre brun chaud parsemé de petits cailloux doux + **5 grosses racines brunes ondulées** posées bien à plat au sol (`minY = 0.000`).
- **Difficulté 3D estimée :** **Facile (`1,5 / 5`)** — formes rondes lisses très propres (`~1 750` tris), seul point d'attention : garder la main-feuille à pouce épaisse (`>= 3 cm`) et les 5 racines radiales propres sans fourche fine.

## 5. Suivi Qualité & Auto-Évaluation des 19 Images (`01..19`)

- **`01_principal_3q_avant.png`** : ✅ **10/10** — référence maître verrouillée (`6E1D2F50…84B0`).
- **`02_vue_face.png`** : ✅ **9,5/10** — vue de face orthogonale identique en proportions/couleurs/expression (`295C9923…B88D`, légèrement proche en angle du maître `01`).
- **`03_vue_dos.png`** : ✅ **10/10** — vue de dos impeccable, nervures verticales arrière, couronne 5 feuilles + bourgeon, bras-moufles et tertre parfaitement cohérents (`FCF8B415…D44C`).
- **`04_vue_profil_gauche.png`** : ✅ **10/10** — profil gauche 90° exact (miroir propre de `05`), relief des yeux asymétriques, bouche ouverte et bras-moufle impeccables (`DF6A27EE…A42B`).
- **`05_vue_profil_droit.png`** : ✅ **10/10** — profil droit 90° parfait, relief des yeux globuleux, profondeur bouche/dents/langue et courbure des feuilles ultra-clairs (`753394FA…225C`).
- **`06_vue_3q_arriere.png`** : ✅ **9/10** — 3/4 arrière propre avec bord de l'œil/sourcil visible à gauche (`~150°`, légèrement proche du dos mais 100 % exploitable pour la 3D, `A2BD4C40…F122`).
- **`07_vue_dessus.png`** : ✅ **9,5/10** — vue plongeante 90° superbe montrant l'étoile des 5 feuilles autour du bourgeon rose, les pouces orientés vers l'avant et l'emprise circulaire au sol (`4D35D11C…C2B0` ; note mineure : 8 racines radiales vues du dessus → garder 5–6 racines propres en 3D).
- **`08_pose_attente.png`** : ✅ **10/10** — attente nerveuse ultra-expressive : regard inquiet de côté, bras-feuilles repliés sur le ventre, cohérence parfaite avec `01` (`D0511E92…8CFF`).
- **`09_pose_croissance.png`** : ✅ **10/10** — bourgeon rose, 5 feuilles et haut des yeux terrifiés émergeant à moitié du tertre frais (`EC716DF2…3570`).
- **`10_pose_approche_reaction.png`** : ✅ **10/10** — sursaut d'approche très lisible, bras levés `\o/` + 3 gouttes de sueur bleues opaques cartoon en l'air (`3EE56CA8…48CD`).
- **`11_pose_arrachage_etirement.png`** : ✅ **10/10** — étirement élastique vertical `×1,35` ultra-lisible, racines tendues craquelant le tertre + mottes volantes (`E5DF70FD…07F9`).
- **`12_pose_cri_sortie_terre.png`** : ✅ **10/10** — superbe sortie de terre : bulbe décollé au-dessus du tertre fissuré/creusé, 5 racines pendantes dans le vide, 3 feuilles + mottes volantes (`974C4007…E51B`).
- **`13_pose_disparition.png`** : ✅ **10/10** — tourbillon comique ascendant au-dessus du tertre creusé avec 5 feuilles volantes, mini-nuages blancs et étincelles sans aucun aspect gore (`9DB9B940…5B6F`).
- **`14_pose_reapparition.png`** : ✅ **10/10** — jaillissement brusque hors d'un tertre frais fissuré avec éclats de terre projetés et expression de sursaut (`E7E91602…FDF6`).
- **`15_vue_explosee_pieces.png`** : ✅ **10/10** — découpe 3D chirurgicale en **6 pièces flottantes** strictement séparées sans chevauchement (`Leaves_Crown`, `Body_Core`, `Arms_Leaves_L`, `Arms_Leaves_R`, `Mouth_Jaw`, `Roots_Mound`), tenons/emboîtements propres et fermés, zéro texte/flèche (`2553968A…5C38`).
- **`16_variation_A_base.png`** : ✅ **10/10** — rendu dédié 3/4 avant officiel Variation A (SHA256 distinct de `01`, zéro copie déguisée, `CCC8C82D…7E54`).
- **`17_variation_B_secondaire.png`** : ✅ **10/10** — **Paniquille Automne** : maillage 100 % identique à `01` (règle `3B` parfaite), vert olive-doré, pointes de feuilles orange citrouille, bourgeon jaune-or et petites taches de rousseur peintes sur les joues (`32279EF0…F7B7`).
- **`18_variation_C_prestige.png`** : ✅ **10/10** — **Paniquille Néon-Étoile** : maillage 100 % identique à `01`, vert menthe-cyan satiné, bourgeon magenta brillant, petit pistil étoile dorée ancré sur tige courte au sommet (zéro flottement) et terreau sombre pailleté d'éclats dorés peints (`2FE62D58…BCD2`).
- **`19_planche_variations_ABC.png`** : ✅ **10/10** — planche comparative `2400×980` assemblée à partir de `16`, `17` et `18` à échelle strictement identique, fond studio `#141D2B→#24394E` et libellés français accentués propres (`6CC6664B…2F67`).

### Synthèse honnête des micro-points à retenir pour la 3D (aucune vue à refaire)
1. **`06_vue_3q_arriere.png`** : angle légèrement proche du dos (`~150°` au lieu de `135°`), œil/sourcil gauche visibles en bordure — totalement exploitable.
2. **`07_vue_dessus.png`** : montre `8` racines radiales vues du dessus contre `5–6` en vues frontales → en modélisation Blender, uniformiser sur **`5` grosses racines radiales propres** (conformément à `01`, `12` et `15`).
3. **Variation recommandée V1 :** **Variation A (Base — vert prairie + bourgeon rose)** pour sa lisibilité maximale sur la pelouse `WeedZone`, avec **Variation C (Néon-Étoile)** en variante collector Shiny la plus marquante.
