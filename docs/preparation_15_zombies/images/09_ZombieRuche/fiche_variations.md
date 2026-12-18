# Fiche des Variations — Zombie 09 : Zombie Ruche Drones (`ZombieRuche`)

> **Statut :** ⏸️ **En pause quota image (`1/17` PNG généré et validé PASS)** — `docs/preparation_15_zombies/images/09_ZombieRuche/`  
> **Image maître vérifiée :** [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/09_ZombieRuche/01_principal_3q_avant.png) (`1 334 426` octets — SHA256 : `262B2F126418F42ECDB6FE1280AF3CF2B3FDD265AE0F60EC9D2E9F62BA2826D5`, `0` doublon).  
> **Rôle & arrivée :** Invocateur d'essaim multi-lignes (lâche `3` mini-drones fragiles sur sa ligne et les 2 lignes voisines, cap `6` drones/parcelle, élément **Brainrot**), Épique — **Vague 10+**.

---

## 1. État Exact des Images (`1/17` faite — `16/17` restantes)

### Terminée & Validée (`1/17`)
- ✅ `01_principal_3q_avant.png` — Image maître validée `PASS` (style cartoon vinyle lisse *Fusion A*, fond studio bleu-ardoise `#141D2B → #24394E`, baskets bien à plat au sol, zéro texte, zéro logo, écran télécommande propre sans texte).

### Restantes à générer au retour du quota (`16/17`)
> **Règle obligatoire :** Chaque vue ci-dessous devra référencer directement `01_principal_3q_avant.png` (même personnage, proportions, couleurs, accessoires et échelle), avec **0 copie déguisée** (vérification SHA256).

- [ ] `02_vue_face.png` *(face orthogonale propre, télécommande en main gauche, parabole orange visible)*
- [ ] `03_vue_dos.png` *(dos orthogonal capital : montrer clairement la forme hexagonale jaune/noir du sac-ruche et ses 3 grosses alvéoles orange lumineuses)*
- [ ] `04_vue_profil_gauche.png` *(profil gauche 90°, télécommande tenue en avant + profil du sac-ruche)*
- [ ] `05_vue_profil_droit.png` *(profil droit 90°, évent latéral du sac-ruche + poches ceinture)*
- [ ] `06_vue_3q_arriere.png` *(trois-quarts arrière 135°, raccord harnais / sac-ruche / casque radar)*
- [ ] `07_vue_dessus.png` *(vue plongée 90° vérifiant la largeur du sac-ruche et la parabole)*
- [ ] `08_pose_attente.png` *(pianote nerveusement sur sa télécommande de drone)*
- [ ] `09_pose_marche.png` *(marche cadencée concentrée, yeux vers la télécommande)*
- [ ] `10_pose_attaque_speciale.png` *(appuie sur le bouton et pointe en avant pendant que 3 mini-drones ronds jaunes/noirs simples jaillissent au-dessus des épaules)*
- [ ] `11_pose_touche.png` *(sursaut comique en secouant la télécommande)*
- [ ] `12_pose_mort.png` *(tombe à plat, parabole radar tordue, zéro gore)*
- [ ] `13_vue_explosee_accessoires.png` *(zombie debout au centre + casque antenne radar, lunettes de pilote, sac-ruche hexagonal, 1 mini-drone abeille simple, télécommande, ceinture à piles, baskets tech séparés autour)*
- [ ] `14_variation_A_base.png` *(nouvelle image unique dédiée à la vitrine Variation A — **jamais** une copie de `01_principal_3q_avant.png`)*
- [ ] `15_variation_B_secondaire.png` *(Variation B — Ruche Guêpe-Cyan)*
- [ ] `16_variation_C_prestige.png` *(Variation C — Ruche Reine Dorée)*
- [ ] `17_planche_variations_ABC.png` *(planche A / B / C côte à côte à la même échelle)*

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (À Verrouiller)

Ces éléments observés directement sur l'image maître doivent rester **strictement constants** sur les vues `02..17` et lors de la future modélisation 3D (rig canonique **17 os**, **5 sous-meshes** `Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs`) :

- **Tête / visage (`Mesh_Head`) :**
  - Peau vert olive (`#709A40` / `#7EA355`), sourire excité grand ouvert (dents carrées irrégulières, langue rosée), nez zombie court.
  - **Grosses lunettes rondes de pilote de drone** (`Kit_GoggleMount` sur `Head`) : cerclages épais gris chrome, pont marron, contour interne orange lumineux encadrant deux grands yeux ronds blancs/crème concentrés à petites pupilles marron.
- **Casque & radar (`Mesh_Hat` — `Kit_HelmetMount`) :**
  - **Casque rond technique noir satiné** (`#232730`) à couture centrale, 2 gros écouteurs/boîtiers latéraux noirs avec fente lumineuse orange.
  - Surmonté d'une **grosse parabole radar ronde orange vif** (`#FF8824`) inclinée vers l'avant sur un pied court épais.
- **Torse & ceinture (`Mesh_Torso` — `Kit_UtilityBelt` + `Kit_BackHarness`) :**
  - **Gilet tactique noir mat** à **bandes latérales jaune abeille** (`#FFD026`) en chevron, petit rectangle jaune poitrine (zéro texte), manches courtes noires à bande jaune.
  - Bretelles marron-gris foncé à boucles métalliques sur les épaules.
  - **Ceinture utilitaire** (`Pelvis`) avec boucle centrale gris argent, poches latérales marron-gris et **blocs-piles jaune abeille** sur la hanche.
- **Sac-ruche hexagonal dorsal (`Chest` — `Kit_BackHarness`) :**
  - Gros sac à dos **jaune abeille et noir** aux arêtes biseautées, grilles d'aération noires sur les flancs, et **3 grosses alvéoles/dômes lumineux orange néon** alignés sur le sommet du sac (bien visibles au-dessus de l'épaule).
- **Bras & télécommande (`Mesh_Arms`, télécommande sur `LowerArm.L`) :**
  - Avant-bras olive musclés, **gants tactiques jaune abeille** à renfort noir sur le dos de la main.
  - **Main gauche** (à droite de l'image) tenant levée une **grosse télécommande gris anthracite** à **grand écran orange lumineux uni** (zéro texte), petit joystick noir et 2 boutons dessous. Main droite libre le long du corps.
- **Jambes & baskets tech (`Mesh_Legs` — `Kit_SportSneaker` sur `Foot.L/R`) :**
  - Pantalon cargo noir à poches latérales, **genouillères hexagonales jaune abeille** très lisibles.
  - Grosses baskets techniques noires à **semelles épaisses orange néon**, bande latérale orange et lacets orange, posées **parfaitement à plat au sol (`Y = 0`)**.

### Remarques honnêtes sur l'image maître
- **Points forts (10/10) :** identité visuelle « tech-abeille » (noir mat + jaune abeille + orange néon) unique dans tout le jeu, lecture immédiate du rôle d'opérateur de drones, zéro texte/logo même sur l'écran de la télécommande, pieds très stables au sol.
- **Points de vigilance mineurs à corriger dès les vues `02..17` :**
  1. Sur `01_principal_3q_avant.png`, la main droite porte un gant-mitaine laissant dépasser le bout des doigts vert olive, alors que la main gauche (sur la télécommande) porte un gant jaune complet. **Verrouiller des gants tech jaunes pleins des deux côtés** sur les vues suivantes et en 3D pour la symétrie et la propreté mobile.
  2. La vue 3/4 avant ne montre qu'un côté du sac-ruche ; **`03_vue_dos.png`** devra montrer sans ambiguïté la face hexagonale symétrique du sac-ruche et ses `3` alvéoles de sortie des mini-drones.

---

## 3. Les 3 Variations (A / B / C) & Recommandation

> **Règle commune (3B) :** Exactement le même corps, le même rig `17` os, la même silhouette et les 5 mêmes sous-meshes sur A, B et C ; seuls la palette/texture `512×512` et au plus un petit détail léger sur `Hat` changent.

### Variation A (Base Officielle) — Ruche Abeille-Tech
- **Couleurs :** Noir mat (`#1E222B`), jaune abeille (`#FFD026`), orange néon (`#FF7824`), gris chrome (`#B8C4D4`), peau olive (`#709A40`).
- **Détails :** Identique à l'image maître `01_principal_3q_avant.png` (casque noir à parabole orange, gilet noir/jaune, sac-ruche jaune/noir à 3 alvéoles orange, télécommande à écran orange, baskets noir/orange).
- **Intérêt en jeu :** Code couleur « abeille / danger tech » ultra-lisible qui prévient tout de suite le joueur qu'un essaim va sortir sur 3 lignes.

### Variation B (Secondaire) — Ruche Guêpe-Cyan
- **Couleurs :** Gilet & pantalon gris acier froid, bandes et genouillères **cyan électrique**, sac-ruche gris/cyan à alvéoles bleu fluo, écran de télécommande cyan, baskets gris/cyan.
- **Petit changement léger :** Remplacement de la parabole ronde unique par une **double petite antenne radar cyan** en V sur le sommet du casque (`Hat`).
- **Intérêt en jeu :** Variante high-tech très propre qui se distingue facilement sur les vagues avancées ou en arène.

### Variation C (Spéciale / Prestige) — Ruche Reine Dorée
- **Couleurs :** Armure & casque noir satiné, plaques et sac-ruche **or métallisé** brillant, alvéoles & écran de télécommande **magenta-or lumineux**, baskets noir/or.
- **Petit ornement prestige léger :** **Petite couronne d'antenne dorée** autour de la parabole sur le sommet du casque (`Hat`).
- **Intérêt en jeu :** Look « Reine des drones » immédiatement désirable en version élite / prestige sans aucune surcharge de maillage.

### Variation recommandée
1. **Pour le jeu de base (Vague 10+) : Variation A — Ruche Abeille-Tech.** Le contraste jaune abeille / noir mat / orange néon est inimitable sur la pelouse et raconte le thème « ruche » en moins d'une demi-seconde.
2. **En variante élite / prestige : Variation C — Ruche Reine Dorée**, qui élève superbement la silhouette avec son thème or + magenta lumineux.

---

## 4. Risques 3D Précis Observés sur l'Image Maître (Blender 5.3 / Roblox Mobile)

1. **Surcharge de petits modules sur la ceinture (`Kit_UtilityBelt`) :** l'image maître montre de nombreuses pochettes, piles, passants et boucles. En 3D mobile (`4 200 – 5 400` tris max), condenser la ceinture en **4–5 volumes chunky propres** (`<= 220` tris) et reporter coutures, rivets et encoches dans la texture PBR `512×512`.
2. **Pied de la parabole radar & hauteur totale (`Mesh_Hat`) :** la tige qui relie la parabole orange au casque est assez fine sur l'image. En 3D, **épaissir le mât** (cylindre court robuste) et vérifier que la hauteur totale reste dans le gabarit zombie normal (`<= 5,5` studs) afin de ne pas rivaliser avec la taille du Mini-Boss `ZombieTitanChantier` (`6,2` studs).
3. **Verres des lunettes de pilote (`Mesh_Head`) :** ne pas superposer une lentille transparente devant des yeux modélisés dessous (interdiction transparence empilée sur mobile). Peindre les deux grands yeux ronds et le halo orange directement sur une surface **opaque brillante** (effet loupe cartoon net) ou encadrer les yeux opaques d'un anneau orange solide.
4. **Encombrement du sac-ruche dorsal vs épaules (`Chest` vs `UpperArm.L/R`) :** le sac-ruche est massif derrière le dos. En 3D, le recentrer proprement entre les omoplates (pas trop large latéralement) pour éviter tout clipping avec les bras pendant `Walk` et `ZSpecialCast`, tout en laissant les `3` dômes orange dépasser nettement au-dessus de la ligne d'épaules.
5. **Télécommande (`LowerArm.L`) & Mini-drones abeilles séparés :** souder la télécommande sur `LowerArm.L` dans `Mesh_Arms` avec écran orange opaque lumineux peint (`0` transparence) et joystick/boutons épaissis ; modéliser les futurs mini-drones en entités ultra-légères (`< 250` tris chacun, cap `6` drones/parcelle) en réutilisant le même matériau jaune/noir/orange.
6. **Symétrie des gants (`Mesh_Arms`) :** harmoniser les deux mains en **gants tactiques jaunes pleins** (sans doigts olive qui dépassent sur une seule main) pour un maillage propre, symétrique et plus léger en UV/textures.
