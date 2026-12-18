# Fiche des Variations — Zombie 06 : Zombie Baril Toxique (`ZombieBarilTox`)

> **Statut :** ⏸️ **En attente retour quota image (`HTTP 429`)** — `4/17` PNG générés et inspectés (`4/4` uniques SHA256), `13/17` vues restantes à générer au retour du quota (**0 copie PNG, 0 doublon**).  
> **Dossier :** `docs/preparation_15_zombies/images/06_ZombieBarilTox/`  
> **Rôle gameplay :** Pollueur Anti-Soin / Zone courte corrosive (Vague 9+, Épique — élément **Acide**, résiste à l'Acide, **faible au Feu**).

---

## 1. État Exact des Images (`4/17` faites — `13/17` restantes)

### Images générées et inspectées (`4/17` — `4/4` uniques SHA256, `0` doublon)
| # | Fichier | Catégorie | Statut visuel | Taille | SHA256 (début) |
| :-: | :--- | :--- | :---: | :---: | :--- |
| **01** | [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/01_principal_3q_avant.png) | Maître 3/4 avant | ✅ PASS 10/10 | `1 485 687` o | `26577DDA6E1D…` |
| **03** | [03_vue_dos.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/03_vue_dos.png) | Dos orthogonal | ✅ PASS 10/10 | `1 488 495` o | `8CE766C2F3C9…` |
| **04** | [04_vue_profil_gauche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/04_vue_profil_gauche.png) | Profil gauche 90° | ✅ PASS 10/10 | `1 384 760` o | `BCF7FDBE5337…` |
| **05** | [05_vue_profil_droit.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/05_vue_profil_droit.png) | Profil droit *(angle ~45°–50°)* | ✅ PASS 8/10 *(retouche 90° optionnelle)* | `1 448 328` o | `DD4B4727918C…` |

> **Note honnête sur `05_vue_profil_droit.png` :** image 100 % unique et très propre (montre clairement la tranche avant du baril, la prise de la main droite et les 2 fioles sur la hanche droite), mais orientée en **3/4 avant droit (~45°–50°)** plutôt qu'en profil droit strict 90°. Non bloquant pour la 3D (complété par `03` et `04`), retouche optionnelle de priorité basse après les 13 vues manquantes.

### Images restantes à générer au retour du quota (`13/17`)
Toutes devront utiliser `01_principal_3q_avant.png` comme **référence stricte unique** (même masque à gaz, même casque noir à bande jaune, même baril rayé jaune/noir sur l'épaule droite avec coulée vert fluo, mêmes 2 fioles à bouchons liège, zéro texte/logo) :
- **Vues tournantes restantes (3) :** `02_vue_face.png`, `06_vue_3q_arriere.png`, `07_vue_dessus.png`
- **Poses d'animation (5) :** `08_pose_attente.png` (penchement sous le baril en le tapotant), `09_pose_marche.png` (démarche asymétrique lourde), `10_pose_attaque_speciale.png` (bascule le baril devant pour projeter une gerbe de boue verte brillante), `11_pose_touche.png` (vacille sous le poids du baril), `12_pose_mort.png` (s'effondre à côté du baril couché)
- **Vue découpée 3D (1) :** `13_vue_explosee_accessoires.png` (casque sécurité, masque à gaz, gros baril toxique, ceinture à 2 fioles, bottes caoutchouc)
- **Variations & Planche (4) :** `14_variation_A_base.png` *(nouvelle vue vitrine dédiée, jamais une copie de `01`)*, `15_variation_B_secondaire.png`, `16_variation_C_prestige.png`, `17_planche_variations_ABC.png`

---

## 2. Détails Réels Observés sur `01`, `03`, `04` et `05` (À Verrouiller pour les 13 Vues Restantes et la 3D)

Inspection visuelle réalisée sur [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/01_principal_3q_avant.png), [03_vue_dos.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/03_vue_dos.png), [04_vue_profil_gauche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/04_vue_profil_gauche.png) et [05_vue_profil_droit.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/06_ZombieBarilTox/05_vue_profil_droit.png) — rendu propre sur les 4 vues, cohérence parfaite, pieds à plat au sol, zéro texte, zéro symbole avec lettres :

- **Silhouette & gabarit :** Compact, légèrement voûté et **fortement asymétrique** grâce au gros baril posé sur son épaule droite (`~4,7–5,1` studs). Compatible **rig canonique 17 os**.
- **Tête / visage (`Mesh_Head`) :** Peau vert olive sombre, sourcils épais froncés, **deux grands yeux jaunes globuleux asymétriques** bien visibles au-dessus du masque. **Gros masque à gaz cartoon noir mat** à grille frontale ronde, **deux gros filtres latéraux ronds vert-jaune** à nervures radiales et **sangle arrière noire à boucle** passant sous le rebord du casque (`03`, `04`).
- **Casque sécurité (`Mesh_Hat` — base `Kit_HelmetMount`) :** Casque industriel de chantier **noir mat/satiné** avec **large bande centrale jaune vif** et petite visière frontale propre.
- **Torse (`Mesh_Torso`) :** Combinaison étanche **jaune danger industriel** avec **bandes noires en « H »** à l'avant et dans le dos (`01`, `03` : 2 bretelles verticales reliées par 2 barres horizontales dorsales). **Ceinture utilitaire noire (`Kit_UtilityBelt`)** à boucle avant carrée, **2 poches noires à l'arrière/côtés** (`03`), et sur la hanche avant-droite **2 petites fioles cylindriques de liquide vert fluo fermées par des bouchons en liège** (`01`, `04`).
- **Bras & mains (`Mesh_Arms`) :** Manches jaunes à bande noire sur le haut du bras, **gros gants caoutchouc noirs épais** montant à mi-avant-bras. **Bras droit levé** soutenant fermement le dessous/avant du baril posé sur l'épaule droite (`01`, `03`, `04`) ; **bras gauche pendant/tendu sur le côté** pour l'équilibre.
- **Jambes & bottes (`Mesh_Legs` — base `Kit_HeavyBoot`) :** Pantalon jaune à **genouillères noires sanglées** (sangles noires continues derrière les genoux sur `03`), grosses **bottes étanches caoutchouc noires** à semelles crantées avec **éclaboussures et dégoulinures de boue vert fluo** sur les pointes et les bords de semelles (`01`, `03`, `04`).
- **Gros baril toxique (sur `Chest` / épaule droite) :** Baril cylindrique cabossé à **rayures diagonales jaunes et noires danger** (petites éraflures peintes), fond arrière jaune usé uni (`03`), porté **couché/en biais sur l'épaule droite**, avec bord fissuré d'où dégouline une **grosse coulée épaisse, lisse et brillante de boue vert acide fluo (`#98FF2E`)**. En profil gauche (`04`), le baril reste bien derrière/à côté du casque sans jamais masquer le visage.

---

## 3. Les 3 Variations A / B / C (Même Corps, Même Rig 17 Os, Même Découpage)

Sur les 3 variations, le corps voûté, le masque à gaz, le baril sur l'épaule droite, le rig 17 os et les 5 sous-meshes (`Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs`) restent **strictement identiques** (règle `3B`).

### Variation A (Base) — Ouvrier Baril Jaune
- **Couleurs :** Combinaison jaune danger (`#F5C428`), bandes et bottes noir caoutchouc (`#242933`), boue et fioles vert acide fluo (`#98FF2E`), casque noir à bande jaune, baril rayé jaune/noir.
- **Ce qui change :** Version de base officielle (identique à la charte de `01`/`03`/`04`).
- **Intérêt en jeu :** Lecture instantanée « Acide / Anti-soin » grâce au duo jaune industriel + vert fluo.

### Variation B (Secondaire) — Ouvrier Baril Orange & Boue Violette
- **Couleurs :** Combinaison **gris anthracite et orange chantier**, baril gris sombre/orange, **boue, fioles et filtres violet toxique fluo**, casque **blanc** à bande orange, éclaboussures violettes sur les bottes.
- **Petit détail léger autorisé :** Bandeau/visière orange chantier peint sur le bord du casque blanc.
- **Intérêt en jeu :** Variante contrastée (orange + violet fluo) évoquant les déchets « Brainrot » de fin de vague sans modifier le rig.

### Variation C (Prestige) — Chimiste Bio-Néon
- **Couleurs :** Combinaison **blanc labo et noir carbone**, gants et bottes noir brillant, **baril chrome/acier à anneaux néon lime**, boue et fioles vert émeraude-néon ultra lumineux, casque blanc/carbone.
- **Petit détail léger autorisé :** Petite **lampe frontale brillante** clipsée à l'avant du casque (`Mesh_Hat`, géométrie légère `< 80` tris).
- **Intérêt en jeu :** Aspect « laboratoire hazmat haute technologie » hyper valorisant pour les vagues avancées ou variantes prestige.

### Variation la plus recommandée
1. **Pour le jeu de base (V1) : Variation A — Ouvrier Baril Jaune.** C'est le code visuel « toxique / acide » le plus universel et le plus lisible instantanément pour prévenir le joueur que son `Aloe Docteur` est en danger.
2. **En variante prestige / fin de vague : Variation C — Chimiste Bio-Néon**, très spectaculaire grâce au baril chrome + lampe frontale sur le même maillage.

---

## 4. Risques 3D Précis Observés sur `01`, `03` et `04`

1. **Zéro transparence empilée sur les 2 fioles de ceinture :** sur `01` et `04`, les 2 fioles ont un rendu vitré semi-transparent. Pour respecter la règle stricte mobile Roblox (`0` transparence empilée), modéliser chaque fiole en **cylindre opaque brillant** peint en dégradé vert acide lumineux (`Roughness` bas) coiffé d'un bouchon liège simple (`~40` tris pièce).
2. **Synchronisation Baril ↔ Épaule droite ↔ Main droite (`Chest` vs `LowerArm.R`) :** `03_vue_dos` confirme la prise solide de la main droite sous la partie avant/basse du baril. Pondérer le baril à `100 %` sur `Chest` et caler précisément `UpperArm.R`/`LowerArm.R` dans `Walk`/`Idle` pour maintenir le contact sans clipping ; lors de `ZSpecialCast`, basculer `Chest` et `UpperArm.R` ensemble.
3. **Gouttes détachées & coulées de boue :** sur `01` et `03`, une petite goutte verte isolée apparaît sous la coulée principale. En 3D, **ne jamais créer de goutte flottante** : fusionner la boue en un seul volume lisse épais collé à l'ouverture du baril et peindre les gouttes isolées dans la texture `512×512`.
4. **Sangle arrière du masque à gaz (`Mesh_Head` vs `Mesh_Hat`) :** visible sur `03` et `04` juste sous le casque ; la garder plaquée dans `Mesh_Head` (ou peinte en texture/relief très fin) afin que `Mesh_Hat` reste 100 % séparable sans trou ni clipping.
5. **Encombrement latéral & marge filtre droit / baril :** sur `04_vue_profil_gauche`, le visage est 100 % dégagé ; vérifier sur la future `05_vue_profil_droit` et `07_vue_dessus` que l'envergure reste `<= 4,8` studs et garder `~0,10–0,15` stud entre le filtre droit du masque et le baril pour éviter tout clipping lors des rotations de `Neck`/`Head`.
