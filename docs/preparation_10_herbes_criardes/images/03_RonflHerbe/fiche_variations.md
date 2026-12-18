# Fiche des Variations & Cohérence 3D — Herbe 03 : Ronfl'Herbe (`03_RonflHerbe`)

> **Statut :** ⏸️ Pause quota propre (`16/12/2026 à 17h48`) — **`15 / 19` PNG uniques validées** (`01..14` + `18`, `0` doublon, `0` défaut à refaire) dans `docs/preparation_10_herbes_criardes/images/03_RonflHerbe/` ; restent **`4` images (`15, 16, 17, 19`)** à générer après reset quota (`~22h31`).  
> **Rareté & Rôle :** **Commun (`18 %`)** — Herbe paresseuse / endormie au profil bas très large qui alimente l'Engrais Brainrot (`7 $` BrainCash, `10 %` ⚙️, `40 %` Éclat de Compost `4/4 → +1 Engrais`).  
> **Échelle Roblox verrouillée :** **`2,0` studs de haut × `2,2` studs de large** (la plus basse et la plus trapue-molle des 10 herbes), pivot au sol `minY = 0.000`, face avant orientée **`+X`**, style **cartoon moderne propre et lisse** (*zéro* low-poly facetté).

---

## 1. Architecture 3D & Pièces Séparées (`5` blocs modulaires, budget cible `~1 700` tris)

Pour rester fluide à **60 FPS mobile** avec `16` herbes simultanées dans la `WeedZone` (`1` seul atlas PBR `512×512`, `0` map Emissive, `0` transparence verre) :

| Pièce / Os | Rôle 3D & Animation | Points d'ancrage & géométrie propre |
| :--- | :--- | :--- |
| **`Roots_CompostMound`** *(enfant de `Root` `Anchored = true`)* | Gros tertre-coussin de terreau chocolat sombre (`#543720`) + **4 racines épaisses** bien apparentes au sol. | Face inférieure fermée proprement à `Y = 0.000` (`gap = 0.000`). Reste un bref instant au sol (`0,35 s`) lors du décollage. |
| **`Body_Squish`** *(enfant de `Root`)* | Bulbe organique vert sauge (`#74B86E`) très large, rond et aplati, portant le visage en **`+X`** (paupières lourdes tombantes, cernes lavande peints en texture, petite bouche ronde qui ronfle puis s'ouvre en grand bâillement furieux). | Pivot bas-centre sur le tertre : gère la respiration ample et lente (`2,6 s`), le suivi léger du joueur, le sursaut d'arrachage et l'étirement mou (`Scale Y ×1,28`). |
| **`Nightcap_Leaf`** *(enfant de `Body_Squish`)* | Grande feuille charnue repliée façon **bonnet de nuit lavande-indigo (`#7C72D6`)** terminée par un **pompon-fleur crème (`#FFF0A6`)**. | Épaisseur `>= 3 cm` réels (jamais papier fin). Pivot au sommet arrière du crâne pour basculer net en arrière lors du réveil brutal à l'arrachage. |
| **`Side_PillowLeaves`** *(enfant de `Body_Squish` ou `Roots_CompostMound`)* | **2 larges feuilles souples vert sauge** posées à plat sur les flancs du terreau façon couette/oreiller *(pas de bras `Kit_LeafArms` sur cette herbe)*. | Formes bombées lisses qui s'affaissent au sol au repos et battent lourdement vers le bas quand l'herbe sort de terre. |
| **`SleepBubble`** *(optionnelle, enfant de `Body_Squish`)* | Petite sphère **opaque brillante bleu pastel** collée au coin de la bouche (bulle de ronflement cartoon). | **Zéro verre transparent** : sphère opaque satinée (`Roughness ~0,15`) qui gonfle/dégonfle avec la respiration en `Idle` et disparaît instantanément dès l'approche ou l'arrachage. |

---

## 2. Ce qui ne change JAMAIS entre les Variations A / B / C (Règle `3B`)

- **Même maillage de base, même mini-rig et même échelle (`2,0 × 2,2` studs)** sur les 3 variations (aucun corps supplémentaire ni nouvelle topologie lourde).
- **Même découpe modulaire en 5 pièces propres** (`Roots_CompostMound`, `Body_Squish`, `Nightcap_Leaf`, `Side_PillowLeaves`, `SleepBubble`).
- **Même silhouette ultra-basse et douillette** : gros coussin de compost sombre, bulbe écrasé, bonnet de nuit penché à pompon, deux larges feuilles-couette au ras du sol.
- **Zéro lettre « Z » flottante en 3D** (les « Z » restent des particules 2D client désactivables en mode Qualité Léger).

---

## 3. Les 3 Variations Officielles (A / B / C)

### Variation A (Base officielle) — Ronfl'Herbe Compost Classique
- **Palette :** Bulbe vert sauge doux (`#74B86E`), bonnet-feuille lavande-indigo (`#7C72D6`), pompon-fleur crème (`#FFF0A6`), gros tertre terreau chocolat (`#543720`), cernes lavande peints, petite bulle opaque bleu pastel.
- **Intérêt en jeu :** Excellente lisibilité immédiate sur la pelouse verte de la `WeedZone` grâce au trio **terreau chocolat large + bonnet lavande + pompon crème**. Son profil écrasé la distingue au premier coup d'œil de `Paniquille` et `Pitié-Pousse`.

### Variation B (Secondaire) — Ronfl'Herbe Matin Brumeux
- **Palette :** Bulbe vert tilleul clair (`#9CD87E`), bonnet bleu ciel doux rayé crème, pompon blanc-crème, terreau brun moyen légèrement brumeux.
- **Micro-détail autorisé (`3B`) :** Petit **masque de sommeil peint / très faible relief** relevé sur le front (sans masquer les paupières ni casser la silhouette du bonnet).
- **Intérêt en jeu :** Variante douce et comique parfaite pour les ambiances météo matin/brume ou récompense saisonnière.

### Variation C (Prestige / Shiny) — Ronfl'Herbe Compost Royal
- **Palette :** Bulbe vert émeraude velours (`#2E9E6E`), bonnet violet nuit profond (`#3B2678`) constellé de **petits points/étoiles dorés peints** dans l'atlas `512×512`, terreau sombre riche parsemé de micro-éclats dorés peints.
- **Ornement prestige léger (`3B`) :** Le pompon crème est remplacé sur `Accessory_Top` par un **pompon étoile en or brillant** (`Roughness ~0,22`, `Metalness ~0,85`, zéro map Emissive).
- **Intérêt en jeu :** Finition nuit étoilée immédiatement valorisante en collection sans jamais alourdir le budget mobile ni ajouter de `Highlight` permanent.

---

## 4. Points d'Attention 3D & Risques à Anticiper (Blender 5.3 → Roblox Studio)

1. **Bulle de sommeil (`SleepBubble`) :** ne jamais utiliser de matériau verre ou `Transparency` empilée sur mobile ; conserver une petite sphère **opaque brillante bleu pastel** facilement masquable (`Scale → 0`) au réveil.
2. **Raccord `Nightcap_Leaf` / `Body_Squish` :** fermer proprement le dessus du crâne sous le bonnet et le dessous de la feuille-bonnet pour que la vue explosée et la bascule arrière lors du réveil brutal (`11_pose_arrachage_etirement`) n'exposent aucun trou.
3. **Épaisseur des feuilles-couette (`Side_PillowLeaves`) :** modéliser des feuilles épaisses et bombées (`>= 3 cm` réels) épousant la pente du tertre de compost, avec un léger décalage au sol (`+1 cm` au-dessus de `Y = 0`) pour éviter tout Z-fighting avec `WeedFloor`.
4. **Visage bas & lisible en caméra 3/4 haute :** incliner légèrement le visage (`+8°` vers le haut) sur `Body_Squish` afin que les paupières lourdes, les cernes lavande et le gros bâillement furieux restent parfaitement lisibles depuis la caméra joueur sur smartphone `800×360`.
5. **Micro-détails en texture `512×512` uniquement :** cernes violets sous les yeux, grain du terreau chocolat, rayures crème (Var. B) et étoiles dorées du bonnet (Var. C) doivent vivre dans la `ColorMap` / `NormalMap`, jamais en sur-géométrie.
6. **Pompon-fleur crème (`Nightcap_Leaf`) :** sur l'image maître, le pompon a un aspect de grappe moelleuse de petites boules crème ; en 3D mobile, le simplifier en 1 volume sphérique bosselé propre (`~140–180` tris, `Shade Smooth`) + relief peint en `NormalMap` pour rester sous `1 700` tris totaux.

---

## 5. Suivi, Verrouillage Visuel & Auto-évaluation des Visuels (`15 / 19` PNG)

### Repères visuels verrouillés (issus de `01_principal_3q_avant.png` & vues tournantes `02..07`)
- **Bonnet-feuille lavande (`Nightcap_Leaf`) :** nervures douces centrales, large rebord ourlé avec 2 encoches discrètes sur le front, pointe tombante côté gauche du personnage (droite de l'image de face, gauche de dos) terminée par un pompon-fleur crème en grappe moelleuse.
- **Bulbe (`Body_Squish`) :** goutte très large et affaissée vert sauge doux, visage centré bien dégagé, paupières lourdes mi-closes, cernes lavande peints, petite bulle opaque bleu pastel au coin gauche de la bouche (droite image).
- **Feuilles-couette (`Side_PillowLeaves`) :** 2 larges feuilles vert sauge nervurées posées à plat à gauche et à droite du bulbe sur le tertre.
- **Tertre & Racines (`Roots_CompostMound`) :** gros coussin aplati de compost chocolat avec petites mottes rondes lisses + **4 grosses racines épaisses vert-olive/brun agrippant le tertre en pattes bifides** (2 devant, 2 derrière, disposées en X sur `07_vue_dessus.png`).

### Inventaire complet & verdict visuel (`15/19` faites, `4/19` manquantes)

| # | Fichier | Statut | Note | Notes visuelles & SHA256 (8 premiers car.) |
| :-: | :--- | :---: | :---: | :--- |
| **01** | `01_principal_3q_avant.png` | ✅ | `10/10` | Image maître vinyle lisse, zéro texte/Z, `CB2CEB9C` |
| **02** | `02_vue_face.png` | ✅ | `10/10` | Face orthogonale centrée, fidélité exacte à `01`, `417BDE75` |
| **03** | `03_vue_dos.png` | ✅ | `10/10` | Dos orthogonal exact, miroir 3D du bonnet à gauche, `92928D28` |
| **04** | `04_vue_profil_gauche.png` | ✅ | `9,5/10` | Profil gauche ~75°, feuille-couette & bulle lisibles, `203AC87B` |
| **05** | `05_vue_profil_droit.png` | ✅ | `9,5/10` | Profil droit ~75° symétrique de `04` (note mineure : bonnet penche vers l'arrière sur les 2 profils ; calage latéral verrouillé sur `02`/`03`/`07`), `5663A9D7` |
| **06** | `06_vue_3q_arriere.png` | ✅ | `10/10` | 3/4 arrière 135° exact, raccord dos/feuille-couette/3 racines nickel, `039E97BF` |
| **07** | `07_vue_dessus.png` | ✅ | `10/10` | Plongée 90° parfaite : emprise circulaire, 4 racines en X, orientation `+X` claire, `7EC15E27` |
| **08** | `08_pose_attente.png` | ✅ | `10/10` | Yeux clos, corps plus écrasé, grosse bulle opaque gonflée (distinct de `01`), `8DAAA290` |
| **09** | `09_pose_croissance.png` | ✅ | `10/10` | Bonnet + haut du visage endormi sortant du gros monticule de compost + mottes, `BF2DD2CB` |
| **10** | `10_pose_approche_reaction.png` | ✅ | `10/10` | 1 seul œil mi-clos hyper agacé + l'autre fermé, sourcils froncés, moue boudeuse, `9172B148` |
| **11** | `11_pose_arrachage_etirement.png` | ✅ | `10/10` | Réveil brutal : corps étiré `×1,28`, 2 yeux écarquillés furieux, grand bâillement/cri, tertre fissuré, `3DAC32C7` |
| **12** | `12_pose_cri_sortie_terre.png` | ✅ | `10/10` | Décollée au-dessus du cratère, 4 racines pendantes, bonnet soulevé, bouche grande ouverte, mottes, `EE406B87` |
| **13** | `13_pose_disparition.png` | ✅ | `10/10` | Envol mou dans un nuage de poussière de compost doré + 4 feuilles + étincelles (zéro gore), `5AE95F80` |
| **14** | `14_pose_reapparition.png` | ✅ | `10/10` | Se réinstalle confortablement dans le terreau frais avec petit sourire paresseux, `64B88E98` |
| **15** | `15_vue_explosee_pieces.png` | ⏸️ | — | Manquante (pause quota — 5 pièces : `Roots_CompostMound`, `Body_Squish`, `Nightcap_Leaf`, `Side_PillowLeaves`, `SleepBubble`) |
| **16** | `16_variation_A_base.png` | ⏸️ | — | Manquante (pause quota — rendu dédié Variation A Base) |
| **17** | `17_variation_B_secondaire.png` | ⏸️ | — | Manquante (pause quota — *Matin Brumeux* : vert tilleul, bonnet bleu ciel rayé crème, masque sommeil peint) |
| **18** | `18_variation_C_prestige.png` | ✅ | `10/10` | *Compost Royal* — maillage `3B` identique à `01`, vert émeraude velours, bonnet violet nuit constellé d'étoiles dorées peintes, pompon étoile en or massif bien ancré, micro-éclats dorés peints sur le tertre, zéro texte, `0EA8E081` |
| **19** | `19_planche_variations_ABC.png` | ⏸️ | — | Manquante (pause quota — assemblage Pillow A / B / C dès que `16..18` sont prêtes) |

- **Défauts repérés (`0` image à refaire) :** seule note mineure sur `04`/`05` où la pointe du bonnet penche plutôt vers l'arrière ; les vues `01`, `02`, `03`, `06` et `07` verrouillent parfaitement le tombé latéral gauche pour Blender.
- **Difficulté 3D estimée :** **Très facile (`1 / 5`, `~1 700` tris)** — silhouette massive et fermée, 5 pièces très propres, aucun bras fin ni transparence verre. Seuls points d'attention : fermer le haut du crâne sous `Nightcap_Leaf` (confirmé par `12_pose_cri_sortie_terre.png`) et simplifier le pompon-fleur crème en volume bosselé lisse + `NormalMap`.
