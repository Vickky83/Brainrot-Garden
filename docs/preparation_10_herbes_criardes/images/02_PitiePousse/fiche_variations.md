# Fiche des Variations — Herbe #02 : Pitié-Pousse (`02_PitiePousse`)

> **Statut :** ✅ **19/19 PNG uniques validés visuellement + SHA256** (`0` doublon, `0` vue à refaire) dans `docs/preparation_10_herbes_criardes/images/02_PitiePousse/`.  
> **Rareté & Rôle :** **Commun (`22 %`)** • Suppliante • `2,2` studs de haut (`1,8` st de large) • Récompense : **`6 $`** BrainCash (`8 %` ⚙️) + **`35 %` de `1 💧 Goutte de Rosée`** (arrose `20 s` / soigne `+10 %` hors combat 1 plante).

---

## 1. Ce qui ne change pas entre les 3 variations (Cohérence 3D & Règle `3B`)

Sur les variations **A**, **B** et **C**, le maillage de base, les proportions compactes (`2,2` studs de haut, `1,8` st de large, pivot sol `minY = 0.000`, face avant `+X`), le mini-rig et la découpe en **6 pièces séparables** restent strictement identiques (budget cible **`~1 800` triangles**, `1` seul atlas PBR `512×512`, `0` Emissive, `0` transparence verre) :

| Pièce 3D (`weed_kit.py`) | Os / Pivot | Rôle visuel & animation | Points de raccord & marge |
| :--- | :--- | :--- | :--- |
| **`Roots_Mound`** | `Root` (seul `Anchored = true`) | Tertre de terreau doux brun chaud (`#755236`) + **4 racines dodues arrondies** posées à plat sur `WeedFloor`. | Face inférieure fermée (`minY = 0.000`). Reste `0,35 s` au sol quand le bulbe sort de terre. |
| **`Body_Head`** | `Body_Core` | Bulbe rond dodu lisse façon peluche vinyle (`Shade Smooth`, zéro facette low-poly) portant le visage géant (grands yeux brillants à bord aqueux bleu peint opaque, sourcils en `/ \`, joues pêche, petite bouche tremblante en `⌒`). | Pivot bas-centre sur le tertre ; gère soupirs lents, suivi du joueur (`±45°`), inclinaison `15°` en supplique et étirement `Scale Y` à l'arrachage. |
| **`Ears_Leaves_L`** | `Arm.L` / pivot oreille G | Grande feuille épaisse (`>= 3 cm` réels) tombante sur le flanc gauche comme une oreille de chiot. | Jointure latérale haute propre et fermée ; s'affaisse au soupir, s'étire vers le bas à l'arrachage, bat à la sortie de terre. |
| **`Ears_Leaves_R`** | `Arm.R` / pivot oreille D | Grande feuille épaisse (`>= 3 cm` réels) tombante sur le flanc droit (symétrique). | Symétrique à `Ears_Leaves_L` ; garder un léger écart avec les joues pour éviter tout clipping lors du balancement. |
| **`Arms_Pray`** | Pivot poitrine / menton (`Body_Core`) | Deux petits bras-feuilles dodus joints poliment sous le menton en pose suppliante / prière. | Positionnés juste devant le bas du bulbe avec `>= 2 cm` de dégagement devant la bouche pour ne jamais masquer le sanglot. |
| **`Top_Sprout`** | `Accessory_Top` (sommet `Body_Core`) | Petite tige courte solide surmontée d'une pousse en forme de goutte bleutée brillante (zéro pièce flottante). | Base élargie ancrée dans le sommet du crâne ; porte les micro-variantes B et C. |

---

## 2. Les 3 Variations (A / B / C)

### Variation A (Base officielle) — Pitié-Pousse Menthe Rosée
- **Couleurs :** Vert menthe tendre (`#6DE69C`), vert pâle (`#B2F7C8`), bleu larme cristal (`#6BE0FF`), joues rose pêche (`#FF9EBA`), terreau doux (`#755236`).
- **Ce qui caractérise A :** Version officielle de base de la `WeedZone`. Contraste frais menthe/bleu eau immédiatement lisible sur la pelouse verte et lié visuellement à son bonus **`💧 Goutte de Rosée`**.
- **Ce qui ne change pas :** Maillage de base, 6 pièces modulaires, expression suppliante géante.

### Variation B (Secondaire) — Pitié-Pousse Rosée Pêche
- **Couleurs :** Vert pistache crème doux, pointes des feuilles-oreilles dégradées abricot/pêche pastel, reflets oculaires turquoise clair, joues corail tendre, terreau ocre doux.
- **Micro-détail léger autorisé (`3B`) :** Petite **feuille-cœur** discrète accolée à la pousse-goutte sommitale (`Top_Sprout`).
- **Ce qui ne change pas :** Exactement le même bulbe rond, le même tertre à 4 racines, les mêmes oreilles-feuilles et les mêmes petits bras joints.

### Variation C (Prestige / Shiny) — Pitié-Pousse Perle d'Eau
- **Couleurs :** Vert lagon nacré brillant (finition satinée `Roughness ~0.22`, zéro Emissive GLTF), reflets bleu saphir-cyan profonds sur les yeux et le contour des feuilles-oreilles, joues rose nacré, terreau sombre ardoise-brun avec fines touches nacrées peintes.
- **Ornement prestige léger autorisé (`3B`) :** Petite **perle dorée brillante** sertie au sommet de la pousse-goutte (`Top_Sprout`), solide sans pièce flottante.
- **Ce qui ne change pas :** Silhouette compacte `2,2` studs, maillage et mini-rig identiques à A et B.

---

## 3. Points d'Attention 3D & Contraintes Mobile (`800×360` / `60 FPS`)

1. **Zéro transparence verre sur les yeux et les larmes :** ne jamais utiliser de matériau `Glass` ni de sphère transparente superposée. L'effet « yeux mouillés prêts à pleurer » est 100 % obtenu via un **bord aqueux bleu ciel (`#6BE0FF`) peint opaque et brillant** (`Roughness 0.15`) + gros reflets blancs peints dans l'atlas `512×512`. Les fontaines de larmes en arrachage sont rendues côté client par `ParticleEmitter` (`SparkleBubble` teinté bleu).
2. **Épaisseur des feuilles-oreilles (`Ears_Leaves_L/R`) :** sculpter des volumes souples, charnus et bombés (`>= 3 cm` d'épaisseur) — jamais de plans minces — pour rester lisibles à `35` studs sur téléphone.
3. **Lisibilité de la pose suppliante (`Arms_Pray`) :** garder les deux petits bras-feuilles légèrement sous la ligne du menton afin qu'ils ne couvrent jamais la petite bouche tremblante en `⌒` ni le sanglot ouvert.
4. **Visage avancé en `+X` :** les deux immenses yeux ronds et les sourcils en `/ \` doivent être légèrement en relief propre devant la courbure du bulbe pour rester lisibles en profil gauche/droit et éviter tout enfoncement Z-fighting.
5. **Ancrage solide de `Top_Sprout` :** tige courte et épaisse bien enfoncée dans le crâne (zéro goutte flottante), même sur les variations B (feuille-cœur) et C (perle dorée).

---

## 4. Audit Visuel & Verrouillage de Référence (`01_principal_3q_avant.png` → `02..19`)

### Image maître validée : `01_principal_3q_avant.png` — **Verdict : ✅ 10/10 (aucun défaut)**
- **Fichier :** PNG natif (`89 50 4E 47`), `1024×1024`, `1 365 176` octets, SHA256 `1B05025E092DEA20C5BEBD36A83375ED9751D0468F27DC667315A3A6F01B7B0D`.
- **Conformité charte :** rendu vinyle cartoon lisse parfaitement aligné sur `01_MentheChill`, zéro low-poly facetté, fond studio bleu-ardoise `#141D2B → #24394E`, zéro texte/logo, zéro transparence verre.
- **Éléments visuels verrouillés pour toutes les vues `02..19` :**
  1. **Silhouette 2 volumes doux :** grosse tête sphérique vert menthe posée sur un petit torse dodu légèrement plus étroit avec un ovale ventral vert menthe pâle.
  2. **Tertre & 4 racines (`Roots_Mound`) :** bordure de terreau brun chaud lisse à rebord arrondi enveloppant le bas du torse, prolongée par **4 racines dodues** bien ancrées à plat au sol (`minY = 0`).
  3. **Visage géant hyper-lisible :** deux immenses yeux ronds noirs brillants avec 3 reflets blancs nets chacun, croissant bleu ciel peint en bas de l'iris et **gros rebord de larme bleu ciel opaque brillant** sous chaque œil (zéro verre transparent) ; sourcils épais vert foncé en `/ \`, joues rose pêche diffuses, petite bouche triste en `⌒` 100 % dégagée.
  4. **Feuilles-oreilles (`Ears_Leaves_L/R`) :** 2 grandes feuilles vert menthe charnues tombantes de chaque côté du crâne, légèrement nervurées, évasées doucement vers l'extérieur aux pointes.
  5. **Petits bras suppliants (`Arms_Pray`) :** 2 petits bras-pattes vert menthe dodus aux doigts arrondis joints poliment juste sous le menton, bien en dessous de la bouche.
  6. **Pousse-goutte sommitale (`Top_Sprout`) :** 1 pousse-goutte bleu ciel brillante opaque, courbée vers le haut et légèrement vers la gauche du personnage (droite de l'image), solidement ancrée au sommet du crâne (zéro flottement).
- **Difficulté 3D estimée :** **Facile (`1,5 / 5`)**, budget cible `~1 800` tris — formes sphériques/organiques très propres et symétriques ; le seul point d'attention est la peinture PBR opaque brillante des rebords de larmes bleus et le léger dégagement des 2 petits bras sous le menton.

### Journal d'inspection des vues `02..19`
- **`02_vue_face.png` — ✅ 10/10** (`1024×1024`, `1 436 098` o, SHA256 `A465CDFA1B2D7BE7ECC2C4A8DDF5939762B642E7D8B2F9A31B59FAF44625AF9C`) : vue strictement orthogonale de face, symétrie impeccable des feuilles-oreilles, bras joints et 4 racines ; fidélité parfaite au maître `01` (couleurs, yeux brillants à rebord bleu opaque, pousse-goutte courbée à droite, zéro texte).
- **`03_vue_dos.png` — ✅ 10/10** (`1024×1024`, `1 309 351` o, SHA256 `3CA82274119F5551E6E7B583D2659B06BC1C0933F382A3DDC517399DAFB17DF3`) : dos strictement orthogonal, cohérence 3D remarquable (la pousse-goutte se courbe logiquement à gauche de dos, coudes légèrement visibles sur les flancs, feuilles-oreilles nervurées symétriques, tertre + 4 racines propres).
- **`04_vue_profil_gauche.png` — ✅ 9,5/10** (`1024×1024`, `1 368 784` o, SHA256 `25DEB9574D93513832C3D849D540CD4D85F942EE8A3175CD651EA28904DAAE65`) : profil gauche très propre (~85°), montre idéalement la largeur, l'épaisseur charnue et la nervure centrale de la feuille-oreille, l'avancée des yeux/rebord de larme opaque et le dégagement net des bras joints sous le menton (zéro texte).
- **`05_vue_profil_droit.png` — ✅ 9,5/10** (`1024×1024`, `1 366 842` o, SHA256 `49C3392201A48319121B6D3ACBFC654241819A8134A7899A3F3DB7CEF1719777`) : pendant symétrique exact de `04` (~85° face à droite), cohérence parfaite des volumes, de l'oreille-feuille droite nervurée, des yeux brillants à rebord bleu opaque et des mains jointes.
- **`06_vue_3q_arriere.png` — ✅ 10/10** (`1024×1024`, `1 318 652` o, SHA256 `A228E00908A81818F0AFBE04C72EAC1FA9A142C324A54185CCCC762D0C072B43`) : 3/4 arrière exact (~135°), raccord ultra-propre entre arrière du crâne, bras droit qui passe devant, feuilles-oreilles tombantes, pousse-goutte et 4 racines.
- **`07_vue_dessus.png` — ✅ 10/10** (`1024×1024`, `1 190 310` o, SHA256 `E2686EC26045BCA77DF111EE29E2AA9703A77B0702875F72274D35BDB06A143D`) : plongée 90° parfaite pour la 3D et l'espacement `WeedZone` ; 4 racines symétriques en diagonale, encombrement circulaire lisse et symétrie nette des 2 oreilles-feuilles.
- **`08_pose_attente.png` — ✅ 10/10** (`1024×1024`, `1 456 020` o, SHA256 `ACE801D428CC3BDA5C7475E3A22B605273D30FE7FFB8CE01AB4F2C47153A75DA`) : pose d'attente/soupir parfaitement distincte de `01` (petits bras abaissés calmement posés sur le ventre clair, bouche légèrement entrouverte en petit soupir, oreilles doucement affaissées, zéro texte).
- **`09_pose_croissance.png` — ✅ 10/10** (`1024×1024`, `1 537 108` o, SHA256 `D40A7FB28FEAF83D85297D052BEEECB02ED2B5191EB95BDD2E52581DAF802A7E`) : haut de la tête menthe, yeux géants, oreilles et pousse-goutte sortant doucement du tertre frais.
- **`10_pose_approche_reaction.png` — ✅ 10/10** (`1024×1024`, `1 464 588` o, SHA256 `F41923D953E3AFB9A4FECC1C6AD9AE5B65A9827F7A6E37D1638CF527E4C20674`) : tête penchée à `15°` ultra-suppliante, yeux géants brillants, mains jointes sous le menton, fidélité totale au maître `01`.
- **`11_pose_arrachage_etirement.png` — ✅ 10/10** (`1024×1024`, `1 378 793` o, SHA256 `2ED14BD377FAF00BC8F9B99A654B598C18BDD33AF0A24F4EDDFD1578BE3FFB68`) : étirement élastique vers le haut, racines tendues qui fissurent le tertre, bouche ouverte en sanglot + deux jets de larmes bleu ciel opaques brillants (zéro verre transparent).
- **`12_pose_cri_sortie_terre.png` — ✅ 10/10** (`1024×1024`, `1 396 638` o, SHA256 `D6AEDC3832D74D12163D9FC521F302D2DA9DDE59501BF4948E1D796EA43348DB`) : décollée hors du tertre creusé/fissuré, 4 petites racines brunes visibles en dessous, oreilles battantes écartées, bras ouverts en panique, mottes + gouttelettes bleues opaques.
- **`13_pose_disparition.png` — ✅ 10/10** (`1024×1024`, `1 449 542` o, SHA256 `1312F9BEEF8D6F9C0FA49B263281EBA67F78D4AE0546DD8726BBD7F4C0616484`) : envol cartoon comique au-dessus du tertre vide, dissolution douce en gouttelettes bleu cristal opaques, pétales menthe et étincelles blanches (zéro gore).
- **`14_pose_reapparition.png` — ✅ 10/10** (`1024×1024`, `1 484 003` o, SHA256 `92F303C944B7ED7F16FC6B3C505AE1640FCA674D5B37052F36E6076790E66067`) : bien distincte de `09`, s'appuie timidement des deux petites pattes sur le bord du tertre en secouant quelques mottes de ses oreilles.
- **`15_vue_explosee_pieces.png` — ✅ 10/10** (`1024×1024`, `1 328 470` o, SHA256 `B68467BF3274E50F8B8A4C09578EA518498672436DF22FAF81EC508CD4D1E591`) : découpe chirurgicale des **6 pièces modulaires** (`Top_Sprout`, `Ears_Leaves_L`, `Ears_Leaves_R`, `Body_Head`, `Arms_Pray`, `Roots_Mound`) sans chevauchement, surfaces d'emboîtement fermées propres, zéro texte ni flèche.
- **`16_variation_A_base.png` — ✅ 10/10** (`1024×1024`, `1 430 726` o, SHA256 `55D0850462A0A2CE4CC2F2616B61236B021E651721F56B1920444D6691B21F5E`) : rendu dédié 3/4 avant de la *Variation A (Menthe Rosée)* (SHA256 totalement distinct de `01`), fidélité parfaite.
- **`17_variation_B_secondaire.png` — ✅ 10/10** (`1024×1024`, `1 431 206` o, SHA256 `1512904148CCC26DF60A158819CDAEA0CFE4FCDCA02A46198DA9659ED53076D5`) : *Pitié-Pousse Rosée Pêche* — respect absolu de la règle `3B` (même maillage/pose/tertre que `01`, palette pistache crème + pointes abricot pastel sur les feuilles-oreilles + petit cœur pêche solidement ancré sur `Top_Sprout`, zéro texte).
- **`18_variation_C_prestige.png` — ✅ 10/10** (`1024×1024`, `1 485 363` o, SHA256 `7C15576A0B0A82937A7B3C59059FEC0E49B085FF9FA198F94ACE5F82A62F6676`) : *Pitié-Pousse Perle d'Eau* — respect absolu de la règle `3B` (vert lagon nacré brillant, pointes/sourcils bleu saphir-cyan, terreau sombre constellé de micro-touches dorées peintes, perle dorée brillante solidement sertie au bout de la pousse-goutte, zéro flottement, zéro texte).
- **`19_planche_variations_ABC.png` — ✅ 10/10** (`2400×980`, `2 881 293` o, SHA256 `8F3AFDDB2EB4455DA0B527CC003FE17DAC5A913A5B8B59D1C412AB22A820188F`) : planche comparative `A / B / C` côte à côte à échelle identique sur fond studio `#141D2B → #24394E`, libellés français nets avec accents propres.

### Bilan & Recommandation
- **Variations recommandées :** **A (`Menthe Rosée`)** comme herbe commune de base (contraste instantané sur la pelouse et signal visuel évident pour le drop `💧 Goutte de Rosée`) ; **C (`Perle d'Eau`)** en variante prestige/shiny de collection (finition nacrée + perle dorée très lisible sans alourdir la géométrie).
- **Défauts mineurs repérés (`0` image à refaire) :** sur `04_vue_profil_gauche` et `05_vue_profil_droit`, l'angle est un profil doux `~85°` (laissant légèrement voir l'œil opposé) qui reste ultra-exploitable pour la modélisation 3D ; sur `16_variation_A_base`, l'orientation 3/4 regarde légèrement vers la droite (vs gauche sur `01`), ce qui garantit un rendu dédié distinct et met superbement en valeur la symétrie sur `19_planche_variations_ABC`.
- **Difficulté 3D estimée :** **Facile (`1,5 / 5`)** — ~`1 800` tris, 6 pièces très propres et symétriques, zéro transparence verre (rebord de larme bleu ciel peint opaque brillant + particules `ParticleEmitter` en jeu).
