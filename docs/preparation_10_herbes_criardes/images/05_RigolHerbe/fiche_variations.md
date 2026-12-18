# Fiche de Cohérence 3D & Variations — Herbe #05 : Rigol'Herbe (`05_RigolHerbe`)

> **Statut :** 🚧 En cours (`1/19` PNG validé — maître `01_principal_3q_avant.png` ✅ `10/10`, `02..19` en attente).  
> **Rareté & Rôle :** **Peu Commun** (`9 %`) — Accélérateur de rythme et de combos dans la `WeedZone` (`10 $` BrainCash, `20 %` ⚙️ Organe, Boost « Fou Rire Turbo » `15 s` : `+18 %` vitesse Hub + fenêtre combo `6 s`).  
> **Gabarit cible Roblox :** **`2,5` studs de haut** × `1,7` studs de large (`minY = 0.000`, face avant `+X`, style cartoon moderne vinyle lisse, zéro low-poly facetté).  
> **Budget 3D mobile cible :** **`~2 050` triangles** total, `1` seul atlas PBR `512×512`, `0` Emissive GLTF, `0` transparence empilée.

---

## 1. Ce qui ne change pas entre les 3 variations (Règle `3B` — Même maillage & même mini-rig)

Les variations **A**, **B** et **C** partagent strictement **le même maillage de base**, la même silhouette haute/bondissante (`2,5` studs) et la même découpe en **6 pièces séparables propres** (`Motor6D` / mini-armature 6 os, seul `Root` est `Anchored = true`) :

| Pièce / Os | Rôle 3D & Animation | Points d'ancrage & Géométrie verrouillée |
| :--- | :--- | :--- |
| **`Roots_Mound`** *(sur `Root`)* | Tertre de terre brun chaud + `4` racines souples visibles posées à plat au sol (`minY = 0`). | Reste fixe `0,35 s` au sol au décollage puis disparaît ; dessous fermé proprement. |
| **`Spring_Stem`** *(enfant de `Root`)* | **Tige ressort stylisée composée de `3` gros bourrelets/anneaux empilés lisses** (jaune-vert rayé). | Remplace toute spirale fine par `3` anneaux bombés solides (`~260` tris) qui s'étirent proprement en `Scale Y ×1,45` et oscillent en zig-zag sans artefacts sur mobile. |
| **`Head_Laugh`** *(enfant de `Spring_Stem`)* | Grosse tête ronde hilare jaune citron / vert pomme, visage 100 % lisible de loin sur téléphone (`800×360`). | Grands yeux plissés en `> <` avec micro-larmes de rire peintes aux coins (texture PBR, zéro verre transparent), volume sphérique lisse (`Shade Smooth`). |
| **`Jaw_Smile`** *(enfant de `Head_Laugh`)* | Mâchoire inférieure mobile + énorme bouche en croissant, barre de dents blanches propre et langue rouge corail (`#FF5468`). | Claque en rythme pendant le gloussement et s'ouvre au maximum en crise de fou rire à l'arrachage. |
| **`Jester_Leaves`** *(enfant de `Head_Laugh`)* | `2` feuilles épaisses (`>= 3 cm`) courbées en boucles de bouffon de part et d'autre du sommet du crâne, terminées par `2` petites baies rondes brillantes. | Rebondissent en décalé (`secondary motion`) lors des sauts « boing ! » et des crises de rire. |
| **`Arms_Belly`** *(enfant de `Spring_Stem` / bas de `Head_Laugh`)* | `2` petits bras-feuilles charnus posés sur le ventre / les flancs. | Se serrent sur le ventre quand elle glousse à l'approche, puis s'écartent joyeusement au décollage. |

---

## 2. Les 3 Variations Officielles (`A / B / C`)

### Variation A (Base officielle) — Rigol'Herbe Citron-Pomme
- **Palette :** Jaune citron électrique (`#FFE042`), vert pomme vif (`#6BE63B`), intérieur bouche / langue rouge corail (`#FF5468`), dents blanc pur, baies jaune brillant, terreau brun chaud (`#6E492B`).
- **Rôle en jeu :** Version principale de la `WeedZone` (contraste jaune citron immédiatement repérable au milieu de la pelouse verte et des 3 herbes communes).
- **Spécificité :** Aucune surcharge ; silhouette pure à 3 anneaux-ressorts + 2 boucles de bouffon + grand sourire dentu.

### Variation B (Secondaire) — Rigol'Herbe Agrume Pop
- **Palette :** Orange mandarine vif (`#FF8A2B`), vert citron acide (`#9CF035`), tige-ressort à rayures alternées orange/vert citron bien nettes, baies **turquoise brillant (`#2EE6D6`)** au bout des 2 boucles de bouffon.
- **Ce qui change :** Recoloration vibrante agrume + micro-détail peint (rayures pop contrastées sur les 3 anneaux de la tige et petites taches de rousseur orangées peintes sur les joues).
- **Ce qui ne change pas :** Maillage 100 % identique, mêmes 6 pièces, même hauteur `2,5` studs, même tertre racinaire.
- **Rôle en jeu :** Variante saisonnière / météo ou collection secondaire très dynamique.

### Variation C (Prestige / Shiny) — Rigol'Herbe Bouffon d'Or
- **Palette :** Jaune or lumineux satiné (`#FFD84A`), vert émeraude brillant (`#1FC472`), tige anneaux émeraude cerclés d'or métallique propre, intérieur bouche rubis, terreau sombre parsemé de micro-paillettes dorées peintes.
- **Ce qui change :** Finitions prestige satinées/métalliques (PBR `Metallic/Roughness`, zéro `Emissive` GLTF) + **1 petit ornement prestige léger** sur `Jester_Leaves` : les 2 baies au bout des boucles de bouffon deviennent **2 petits grelots dorés brillants** (sphères fendues stylisées low-poly lisses, zéro clipping).
- **Ce qui ne change pas :** Même maillage de base, même rig, même budget mobile `< 2 200` tris.
- **Rôle en jeu :** Variante Shiny / Collection Prestige de l'Herbier.

---

## 3. Points d'Attention 3D & Risques à Anticiper (Blender 5.3 → Roblox Studio)

1. **Tige ressort `Spring_Stem` (règle critique mobile) :** ne **jamais** sculpter une hélice mince en spirale creuse (trop de triangles, aliasing sur écran `800×360` et déformation instable). Utiliser **3 gros bourrelets/anneaux empilés bien fermés** avec légère inclinaison alternée ; à l'animation `Pull_Stretch`, étirer `Scale Y` + léger décalage latéral alterné pour un effet « diable à ressort » ultra propre.
2. **Raccord `Spring_Stem` ↔ `Head_Laugh` et `Roots_Mound` :** fermer proprement les faces de jonction haut/bas de chaque pièce (`Vue explosée 15`) et conserver un léger chevauchement interne (`~3–4 cm`) en pose assemblée pour éviter tout jour visible quand la tête se renverse en arrière pendant le fou rire.
3. **Mâchoire `Jaw_Smile` et dents :** modéliser la barre de dents comme un bloc arrondi lisse unique (pas 12 dents séparées) pour garder une lecture cartoon nette de loin et économiser les triangles.
4. **Micro-larmes de rire & rayures :** tout peindre directement dans la texture PBR `512×512` (`ColorMap`), sans aucune transparence verre sur les yeux ni pièces flottantes.
5. **Épaisseur des `Jester_Leaves` et `Arms_Belly` :** maintenir une épaisseur charnue (`>= 3–4 cm` réels) et bien ancrer les 2 baies/grelots dans les pointes des boucles (zéro objet flottant).
6. **Difficulté 3D estimée :** **Moyenne-Facile (`2/5`)** — formes très géométriques et organiques lisses (sphère, 3 anneaux empilés, 2 boucles symétriques, tertre standard partagé `Kit_RootsMound`), mais demande un soin particulier au pivot de la mâchoire `Jaw_Smile` et au rigging d'étirement de `Spring_Stem`.

---

## 4. Verrouillage visuel de référence (`01_principal_3q_avant.png` — pour `02..19`)

- **Fichier validé :** `01_principal_3q_avant.png` — PNG natif (`89 50 4E 47`), `1024×1024`, `1 432 804` octets, SHA256 `05598E1565C58B370B47288916C0036B9F6176D47D52E5A08CF46C4BDEE96942`.
- **Verdict visuel : ✅ 10/10 (zéro défaut)** — finition vinyle cartoon lisse parfaitement alignée sur `01_MentheChill` et `04_RougiPousse`, fond studio bleu-ardoise sombre (`#141D2B → #24394E`), zéro texte/logo, zéro facette low-poly.
- **Repères exacts à conserver sur toutes les vues `02..19` :**
  1. **Tête (`Head_Laugh`) :** grosse sphère vinyle lisse jaune citron sur le visage avec dégradé vert pomme vers le haut du crâne et les côtés, sourcils vert pomme épais arqués, **yeux rieurs fermés en arcs joyeux `^ ^`** (très lisibles), **2 petites larmes bleu ciel opaques brillantes** plaquées aux coins externes des yeux.
  2. **Bouche (`Jaw_Smile`) :** immense sourire en croissant ouvert sombre, **1 barre de dents blanches supérieures lisse et continue** + **langue rose-corail bombée** en bas.
  3. **Feuilles de bouffon (`Jester_Leaves`) :** 2 feuilles épaisses vert pomme en double courbe (S symétrique) partant ensemble du sommet central du crâne et se terminant par **2 grosses baies rondes jaune brillant** (bien ancrées, zéro pièce flottante).
  4. **Tige ressort (`Spring_Stem`) :** exactement **3 gros bourrelets/anneaux empilés lisses** (dégradé vert pomme / jaune citron) entre la tête et le tertre.
  5. **Bras-feuilles (`Arms_Belly`) :** 2 bras verts épais partant du haut de la tige et se terminant en **2 feuilles charnues à nervure centrale** qui se croisent devant le ventre/les anneaux.
  6. **Tertre & Racines (`Roots_Mound`) :** tertre brun chocolat lisse avec petits grains modelés et **5 racines épaisses arrondies** posées bien à plat au sol (`minY = 0`).

## 5. Auto-évaluation honnête des 19 images

- **`01_principal_3q_avant.png` :** ✅ **10/10** — référence maître irréprochable, lisible immédiatement à petite taille mobile, 6 pièces clairement identifiables pour le futur rig Blender.
- **`02..19` :** *(À compléter au fur et à mesure de la génération et de l'inspection visuelle.)*
