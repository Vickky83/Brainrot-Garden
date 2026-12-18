# Fiche des Variations & Cohérence 3D — Herbe #08 : Choc-Racine (`08_ChocRacine`)

> **Statut :** 🔄 Maître `01_principal_3q_avant.png` validé (`1/19` PNG natif, `1024×1024`, SHA256 `349F2F5A606B13A95650F8E4391F9925583395C61D3A7BE9A49ABD5190B9A3EF`) — en attente des vues `02..19`.  
> **Rareté & Rôle :** **Épique (`2,5 %`)** — Pont direct entre la `WeedZone` et le **Labo 3D** (`22 $` BrainCash + `1 🧬 Fragment ADN` garanti + `70 %` de chance de `1 ⚙️ Organe`).  
> **Dimensions cibles (Roblox) :** **`2,9` studs** de haut × **`2,1` studs** de large (`minY = 0.000`, face avant **`+X`**).  
> **Budget 3D cible (mobile 60 FPS) :** **`~2 400` triangles** total, **1 seul atlas PBR `512×512`**, **0 map Emissive GLTF**, **0 pièce flottante**, **0 transparence verre**.

---

## 1. Ce qui ne change pas entre les 3 variations (Règle `3B` — 100 % Modulaire)

Sur les variations **A**, **B** et **C**, la silhouette élancée en « pétard électrisé », les proportions compactes (`2,9 × 2,1` studs), le mini-rig et le découpage en **6 sous-parties propres** restent strictement identiques (même maillage de base, **aucun nouveau corps complet**) :

| # | Pièce 3D (`Mesh` / Os) | Parent Rig | Rôle visuel & animation | Points d'attention 3D |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **`Roots_ChargedMound`** | `Root` (`Anchored = true`) | Tertre ardoise sombre craquelé, traversé de racines-veines lumineuses peintes (`minY = 0.000`). | Face inférieure fermée proprement ; reste `0,35 s` au sol quand le bulbe jaillit façon fusée ; `gap = 0.000` sur `WeedFloor`. |
| **2** | **`Body_Shock`** | `Root` (pivot bas-centre) | Bulbe élancé en goutte lisse (`Shade Smooth`), gros yeux soucoupes ronds en relief sur `+X`, sourcils haut perchés. | Yeux bien avancés en `+X` (jamais enfoncés dans le bulbe) ; anneaux concentriques de choc et veines peints dans la texture `512×512`. |
| **3** | **`Jaw_Drop`** | `Body_Shock` | Mâchoire inférieure articulée décrochée ouvrant une grande bouche béante de stupéfaction. | Charnière propre sous les joues permettant une bascule nette `-25°` à l'approche et des claquements rapides en vibration électrique. |
| **4** | **`Lightning_Crown`** | `Body_Shock` (`Attach_Top`) | Couronne de **6 grosses feuilles-éclairs** épaisses (`>= 3 cm` réels) dressées tout droit comme des cheveux électrocutés. | Zéro feuille papier 2D ; volume bombé/chanfreiné lisse (`Shade Smooth`), jamais facetté low-poly, lisible à `50` studs sur smartphone `800×360`. |
| **5** | **`DNA_Antenna`** | `Lightning_Crown` (`Accessory_Top`) | Mini-ornement anneau/double-hélice ADN stylisé au sommet de la couronne. | **ZÉRO pièce flottante :** solidement ancré au sommet de `Lightning_Crown` par **2 tiges courtes et épaisses** pour encaisser l'étirement et les vibrations sans se détacher. |
| **6** | **`Arms_Stiff`** (`Arm.L` / `Arm.R`) | `Body_Shock` (flancs) | Deux petits bras-feuilles raides tendus sur les côtés en réflexe de choc. | Pivots latéraux dégagés pour vibrer à haute fréquence sans clipping avec `Body_Shock` ni `Jaw_Drop`. |

---

## 2. Les 3 Variations A / B / C (Règle `3B` Très Encadrée)

### Variation A (Base officielle) — Choc-Racine Électro-ADN
- **Palette principale :** Bleu indigo électrique (`#3A46C8`), marquages & veines cyan vif propre (`#36EEFF`), couronne de 6 feuilles-éclairs jaune éclair (`#FFE838`) et cyan (`#36EEFF`), tertre ardoise foncé veiné cyan (`#3B4C5E`), anneau ADN cyan & or.
- **Ce qui la caractérise :** Version officielle du jeu. Contraste froid/électrique immédiatement lisible sur la pelouse verte de la `WeedZone`, annonçant sans texte le lien direct avec le **Labo ADN** (`+1 🧬 Fragment ADN` garanti).
- **Finition PBR :** Effet « brillant électrique » obtenu par saturation vive et `Roughness ~0.18` (aucune map `EmissiveMaskContent` cassée dans Roblox Studio).

### Variation B (Secondaire — Météo / Saisonnier) — Choc-Racine Plasma Rose
- **Palette secondaire :** Bleu marine profond (`#1B2454`), marquages & veines magenta électrique (`#FF3ED4`), feuilles-éclairs cyan-blanc (`#7AF5FF` / `#F2FAFF`), tertre ardoise sombre veiné magenta.
- **Micro-détail léger autorisé (`<= 1`) :** Petites lunettes de labo cassées/fêlées peintes de travers sur le front (ou posées finement en micro-accessoire sans masquer les yeux soucoupes ni créer de clipping).
- **Ce qui ne change pas :** Exactement le même maillage de base (`Body_Shock`, `Jaw_Drop`, `Lightning_Crown`, `DNA_Antenna`, `Arms_Stiff`, `Roots_ChargedMound`), même silhouette et même échelle `2,9` studs.

### Variation C (Prestige / Shiny de Collection) — Choc-Racine Bio-Or
- **Palette prestige :** Noir carbone satiné (`#1F2430`), veines & anneaux or métallique (`#FFD644`) et cyan cristal (`#36EEFF`), couronne des 6 feuilles-éclairs dorées à pointes cyan, tertre obsidienne veiné d'or.
- **Ornement prestige léger (`Accessory_Top`) :** Anneau ADN or brillant enrichi d'un petit noyau cristal-cyan central (toujours solidement relié par les 2 tiges courtes, zéro pièce flottante).
- **Ce qui ne change pas :** Même maillage de base, même mini-rig 6 pièces, même budget mobile `< 2 400` tris.

---

## 3. Variation la Plus Recommandée

1. **Pour la version de base du jeu (V1) : Variation A — Choc-Racine Électro-ADN.** Son trio indigo + cyan + jaune éclair est ultra-lisible à `50` studs sur téléphone et évoque instantanément la décharge statique et l'énergie du Labo 3D.
2. **Pour la collection / événement rare : Variation C — Choc-Racine Bio-Or**, dont le contraste noir carbone + or/cyan donne un rendu « Shiny Épique » spectaculaire sans alourdir la géométrie.

---

## 4. Points d'Attention & Risques 3D (Blender 5.3 → Roblox Studio)

1. **Ancrage solide de `DNA_Antenna` (critique) :** L'ornement ADN au sommet ne doit **jamais flotter** dans le vide. Modéliser systématiquement **2 petites tiges cylindriques épaisses** reliant la base de l'anneau ADN au sommet de `Lightning_Crown` (fusion propre ou contact profond).
2. **Épaisseur des 6 feuilles-éclairs (`Lightning_Crown`) :** Les pointes en zigzag peuvent devenir trop fines ou crénelées sur mobile si elles sont aplaties. Garder des sections épaisses (`>= 3–4 cm` réels), des arêtes doucement biseautées et `Shade Smooth` intégral (zéro look low-poly cassé).
3. **Articulation de la mâchoire (`Jaw_Drop`) :** Prévoir une cavité buccale fermée et propre à l'intérieur de `Body_Shock` (fond sombre + langue stylisée) afin qu'à `-25°` ou `-40°` d'ouverture (approche, arrachage, cri-fusée) aucun trou ni face inversée n'apparaisse.
4. **Zéro `Emissive` GLTF & Zéro transparence :** Reproduire la sensation de charge électrique par un fort contraste albedo (indigo sombre vs cyan `#36EEFF` et jaune `#FFE838`) + `Roughness` basse (`0.18`) sur les éclairs et l'anneau ADN ; réserver les étincelles dynamiques au `VFXManager` client (`FB_GlitchPixel`, `FB_ShockRing`).
5. **Compatibilité Animation Procédurale (`WeedAnimationClips`) :**
   - *Attente* : micro-tic électrique toutes les `2 s` (léger sursaut de `Lightning_Crown` + `Arms_Stiff`).
   - *Approche (`<= 16` st)* : figée net, `Jaw_Drop` tombe d'un coup à `-25°`.
   - *Arrachage (`0,55 s`)* : vibration haute fréquence X/Z + étirement saccadé `Scale Y`.
   - *Sortie* : décollage vertical droit façon fusée hors de `Roots_ChargedMound`.

---

## 5. Auto-Évaluation des 19 Images (`01..19`) & Verrouillage Visuel (`02..19`)

### Image maître validée : `01_principal_3q_avant.png` (`9,5 / 10` — ✅ Référence absolue)
- **Format vérifié :** PNG natif (`89 50 4E 47`), `1024×1024`, `1 387 368` octets, SHA256 `349F2F5A606B13A95650F8E4391F9925583395C61D3A7BE9A49ABD5190B9A3EF`.
- **Verdict visuel :** Rendu vinyle cartoon lisse parfaitement aligné sur `01_MentheChill` et `fusion_A_vinyl_chaos_pop` (zéro low-poly facetté, fond studio bleu-ardoise `#141D2B → #24394E`, zéro texte/logo).
- **Détails visuels verrouillés pour les futures vues `02..19` :**
  - **Bulbe (`Body_Shock`) :** ovoïde bleu indigo lisse traversé de veines-éclairs cyan lumineuses (2 sur le front, 1 sur chaque flanc, branches vers la base).
  - **Visage :** deux grands yeux ronds en soucoupes blanches à minuscules pupilles noires, entourés d'un **double anneau concentrique jaune interne + cyan externe**, surmontés de deux épais sourcils bombés bleu-ardoise foncé ; bouche ovale-poire grande ouverte à cavité sombre, barre de dents supérieure/inférieure blanche et petite langue violette.
  - **Couronne 6 feuilles-éclairs (`Lightning_Crown`) :** symétrie exacte `3 + 3` de l'intérieur vers l'extérieur (**jaune grande → cyan moyenne → jaune courte** de chaque côté), toutes épaisses et lisses.
  - **Antenne ADN (`DNA_Antenna`) :** anneau en double hélice torsadée **cyan & or**, solidement fixé au sommet du crâne par **2 tiges courtes épaisses cyan/jaune** (zéro pièce flottante).
  - **Bras (`Arms_Stiff`) :** 2 petits bras indigo tendus raides de chaque côté, mains à 3 doigts arrondis avec fine veine cyan sur le dessus.
  - **Tertre (`Roots_ChargedMound`) :** socle ardoise gris-foncé en gros blocs craquelés bien posés à plat au sol, sillonnés de fissures/racines cyan vif.
- **Points 3D à anticiper d'après le maître :**
  1. Sur `DNA_Antenna`, garder les 2 tiges d'ancrage bien épaisses et simplifier les barreaux internes de la double hélice (`~8` barreaux épais) pour rester sous `~2 400` tris.
  2. Découper proprement `Jaw_Drop` sous les joues en conservant la cavité sombre fermée, la barre de dents inférieure et la langue pour l'animation de décrochage (`-25°`).
  3. **Difficulté 3D estimée :** **Moyenne (`3/5`)** — silhouette très propre et symétrique, seul l'anneau ADN torsadé + les 6 feuilles-éclairs demandent un maillage soigné sous budget mobile.

### Vues `02..19`
- **Restantes à générer / inspecter :** `02_vue_face.png` à `19_planche_variations_ABC.png` (`18` PNG manquants).
