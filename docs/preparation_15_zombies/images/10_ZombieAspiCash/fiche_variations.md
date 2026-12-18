# Fiche des Variations — Zombie 10 : Zombie Aspirateur Cash (`ZombieAspiCash`)

> **Statut :** ⏸️ **En pause quota image (`1/17` PNG générée et validée `PASS`)** — reset quota API attendu (`RESOURCE_EXHAUSTED`, ~2h39).  
> **Dossier :** `docs/preparation_15_zombies/images/10_ZombieAspiCash/`  
> **Rôle gameplay :** Rapide / Pilleur économique (Vague 7+, Rare, Neutre — aspire les orbes de `BrainCash` au sol puis accélère ; explose en pluie de pièces + bonus s'il est abattu avant de s'échapper). Contres clés : `Trèfle Stonks`, `Orchidée Aimant`, `Cactus TungTung`, `Menthe Chill`.  
> **Zéro mutation :** Ennemi à part entière, rig canonique `17` os *Fusion A Vinyl Chaos Pop* lisse moderne.

---

## 1. État Exact des Images (Vérifié sur Disque — 0 Doublon)

| Statut | Quantité | Fichiers exacts |
| :--- | :---: | :--- |
| ✅ **Validée (`PASS`)** | **1 / 17** | `01_principal_3q_avant.png` (`1 380 250` octets • SHA256 `3A284C10806F52B4…`) — également intégrée et validée sur [planche_comparative_06_a_10.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/planche_comparative_06_a_10.png). |
| ⏳ **Restantes (au retour du quota)** | **16 / 17** | `02_vue_face.png`, `03_vue_dos.png`, `04_vue_profil_gauche.png`, `05_vue_profil_droit.png`, `06_vue_3q_arriere.png`, `07_vue_dessus.png`, `08_pose_attente.png`, `09_pose_marche.png`, `10_pose_attaque_speciale.png`, `11_pose_touche.png`, `12_pose_mort.png`, `13_vue_explosee_accessoires.png`, `14_variation_A_base.png` *(DOIT être une nouvelle génération unique dédiée, jamais une copie de `01_principal_3q_avant.png`)*, `15_variation_B_secondaire.png`, `16_variation_C_prestige.png`, `17_planche_variations_ABC.png`. |

> **Règle de reprise stricte :** Toujours passer [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/10_ZombieAspiCash/01_principal_3q_avant.png) comme référence visuelle obligatoire pour générer les 16 vues manquantes (`02..17`) et vérifier `17/17` SHA256 uniques (`0` copie déguisée).

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (À Verrouiller pour `02..17` et la 3D)

Inspection visuelle directe de [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/10_ZombieAspiCash/01_principal_3q_avant.png) : **10/10** — style vinyle lisse *Fusion A* impeccable, zéro texte, zéro signe `$`, pieds parfaitement posés à plat au sol, silhouette nerveuse immédiatement lisible.

### Éléments anatomiques et accessoires verrouillés (invariants des 3 variations A / B / C)
- **Gabarit & posture :** taille petit-moyen (`~4,4` studs), buste légèrement penché en avant en posture de chapardeur hyperactif, jambes campées bien écartées.
- **`Mesh_Head` (`Neck`, `Head`) :**
  - Peau vinyle olive claire (`#80AA4D`), petites rides frontales et fine craquelure stylisée sur la tempe gauche.
  - Deux grands yeux blancs ronds asymétriques (œil gauche du zombie légèrement plus grand que le droit), pupilles noires pointées vers l'avant-bas (air gourmand concentré sur les pièces au sol).
  - Sourire malicieux ouvert avec 4 dents supérieures et 3 dents inférieures carrées décalées + langue rose.
- **`Mesh_Hat` (`Hat`) :**
  - Casquette de concierge bleu pétrole (`#2B6E7D`) avec large visière + bande frontale orange-corail (`#FF6B35`) et petit bouton corail au sommet.
  - Posée proprement au-dessus des sourcils (yeux 100 % dégagés), légèrement penchée.
- **`Mesh_Torso` (`Pelvis`, `Spine`, `Chest`) :**
  - Combinaison d'entretien bleu pétrole ouverte au col sur un t-shirt blanc, **poche poitrine orange-corail côté gauche** (côté cœur) et petite poche ton sur ton bleu pétrole côté droit.
  - **Harnais dorsal universel (`Kit_BackHarness`)** : deux épaisses sangles gris anthracite sur les épaules retenant un **gros réservoir cylindrique arrondi orange-corail** dans le dos.
  - **Fenêtre à pièces d'or :** fenêtre rectangulaire à coins arrondis cerclée d'or sur le flanc/dos du réservoir, remplie de **grosses pièces d'or rondes lisses empilées** (sans aucun symbole `$` ni lettre).
  - Petit tuyau annelé gris foncé formant une courte boucle en haut du réservoir derrière le col.
- **`Mesh_Arms` (`UpperArm.L/R`, `LowerArm.L/R`) :**
  - Manches courtes bleu pétrole retroussées avec **revers épais orange-corail**, avant-bras olive clair visibles.
  - Gros **gants de ménage jaune-orangé** à large manchette tenant le manche de l'aspirateur devant le bassin (main droite vers l'entonnoir, main gauche vers la poignée gris foncé).
  - **Buse aspirateur :** gros entonnoir conique chromé brillant + manche tubulaire chromé + poignée gris foncé, prolongé vers l'arrière par un tuyau annelé gris foncé qui rejoint la base gauche du réservoir dorsal.
- **`Mesh_Legs` (`Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`) :**
  - Bas de combinaison bleu pétrole à **revers épais orange-corail** aux chevilles.
  - **Baskets sport chunky partagées (`Kit_SportSneaker`)** : bout rond gris clair, corps orange-corail, lacets gris clair et semelles épaisses gris clair crantées posées bien à plat (`minY = 0`).

---

## 3. Les 3 Variations Prévues (Règle `3B` — Même Corps & Rig `17` Os)

### Variation A (Base) — Aspirateur Corail (`14_variation_A_base.png` à générer)
- **Nom :** Aspirateur Corail
- **Couleurs :** Combinaison bleu pétrole (`#2B6E7D`), réservoir & revers orange-corail (`#FF6B35`), gants jaune-orangé (`#F5A623`), buse chrome (`#C7D2DE`), pièces or (`#FFD638`), peau olive claire (`#80AA4D`).
- **Ce qui change :** Version officielle de base correspondant exactement à `01_principal_3q_avant.png` (présentée en nouvelle pose vitrine unique sur `14_variation_A_base.png`).
- **Rareté / Usage conseillé :** **Standard V1 (Vague 7+)** — apparaît sur les lignes équipées de plantes de ferme (`Tournesol Skibidi`, `Trèfle Stonks`).
- **Intérêt en jeu :** Le contraste complémentaire **orange-corail / bleu pétrole + or** saute immédiatement aux yeux sur l'herbe verte et déclenche le réflexe « abats-le vite pour récupérer le jackpot ! ».

### Variation B (Secondaire) — Aspirateur Citron (`15_variation_B_secondaire.png` à générer)
- **Nom :** Aspirateur Citron
- **Couleurs :** Combinaison vert menthe sombre (`#24665A`), réservoir & revers jaune citron vif (`#F7E031`), gants turquoise clair, baskets gris/jaune, pièces or.
- **Ce qui change :** Recoloration fraîche et nerveuse de la tenue et du réservoir + **1 petit changement léger sur `Hat`** : **casquette portée retournée vers l'arrière** (même base géométrique de casquette, visière pivotée derrière la nuque pour accentuer son côté petit voyou pressé).
- **Ce qui ne change pas :** Exactement le même corps, le même visage, les mêmes proportions, le même rig `17` os, la même buse chromée et les mêmes `Kit_BackHarness` / `Kit_SportSneaker`.
- **Rareté / Usage conseillé :** **Variante Élite / Vagues avancées (V12+)** — pilleur rapide plus facile à repérer dans les vagues denses.

### Variation C (Prestige) — Aspirateur Turbo-Or (`16_variation_C_prestige.png` à générer)
- **Nom :** Aspirateur Turbo-Or
- **Couleurs :** Combinaison bleu nuit satiné (`#1E2C47`) à revers et bandes dorés (`#FFD638`), réservoir finition **chrome poli & or métallisé**, gants noir carbone à poignets or, buse or/chrome, baskets noir/or.
- **Ce qui change :** Finition grand luxe « jackpot ambulant » + **1 petit ornement prestige léger sur `Hat`** : **mini-antenne éclair dorée** clipsée sur le bouton supérieur de la casquette bleu nuit/or.
- **Ce qui ne change pas :** Exactement la même silhouette, le même rig `17` os et les mêmes 5 sous-meshes canoniques.
- **Rareté / Usage conseillé :** **Variante Prestige / Vague Bonus ou Codex Collector** — signale un butin exceptionnel en cas d'élimination rapide.

---

## 4. Variation la Plus Recommandée

1. **Pour la version de base en jeu (V1) : Variation A — Aspirateur Corail.** Sa palette orange-corail + bleu pétrole + or a été validée sur `planche_comparative_06_a_10.png` : elle tranche parfaitement avec le jaune toxique de `06`, le bleu glacier de `07`, le rose/turquoise de `08` et le noir/jaune de `09`.
2. **Pour une variante spéciale / jackpot : Variation C — Aspirateur Turbo-Or**, qui rend la promesse « gros bonus de BrainCash » instantanément évidente dès son apparition sur la ligne (la Variation B *Citron* à casquette retournée reste très fun pour varier les vagues intermédiaires).

---

## 5. Risques 3D Précis Observés sur l'Image Maître (À Anticiper en Blender / Roblox)

1. **Fenêtre du réservoir remplie de pièces d'or (0 transparence empilée mobile) :** sur `01_principal_3q_avant.png`, la vitre courbe montre une pile de pièces brillante très riche. En 3D mobile (`< 5 400` tris), **ne jamais modéliser des dizaines de pièces derrière une vitre transparente (`Glass`/`AlphaBlend`)** : créer une **seule surface légèrement bombée opaque** à l'intérieur du cadre doré, avec les pièces empilées + faux reflet brillant peints dans la texture `512×512` (`Roughness ~0.18`, `Metalness ~0.65` sur les pièces).
2. **Tuyau annelé reliant le sac (`Chest`) à la buse tenue à deux mains (`LowerArm.L/R`) :** c'est le principal point d'attention rig `17` os ! Un long tuyau skinné entre `Chest` et les mains risque de s'étirer ou traverser la hanche pendant `Walk` / `SpecialCast`.
   - **Recommandation 3D :** modéliser un tube lisse `8–10` faces (les annelures sont peintes en `ColorMap` + `NormalMap` `512×512`, **jamais** 35 anneaux en géométrie !), ancrer la buse sur **`LowerArm.R`** (avec `Attachment` `Muzzle_Vacuum` au centre de l'entonnoir) et soit rattacher la boucle courte du tuyau rigidement à `Chest` avec jonction souple près de la main gauche, soit limiter l'amplitude avant/arrière du poignet gauche dans les clips Slerp.
3. **Boucle supérieure de tuyau derrière la nuque (`Chest` vs `Head`/`Hat`) :** sur l'image maître, un petit tuyau annelé courbe relie le sommet du réservoir au haut du dos. Bien le garder compact et collé au dos de `Chest` avec une marge franche derrière le crâne pour éviter tout clipping quand la tête tourne ou bascule en arrière (`Hit`/`Death`).
4. **Tenue de la buse à deux mains sans IK :** souder l'ensemble buse + manche + poignée sur `LowerArm.R` (ou `LowerArm.L`) et placer l'autre main en accompagnement visuel dans les poses Slerp afin de garder 100 % de compatibilité avec le rig `17` os standard.
5. **Revers de combinaison & lacets (`Mesh_Legs` / `Mesh_Arms`) :** conserver les revers corail en volumes simples épaissis (propres pour le profil silhouette) et peindre coutures, boutons-pression, lacets et crans de semelles en texture `512×512` pour tenir facilement le budget **`4 300 – 4 900` tris** avec `Kit_SportSneaker` à plat sur `Y = 0.000`.
