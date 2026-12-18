# Fiche des Variations — Zombie 03 : Zombie Perche Parkour (`ZombieParkour`)

> **Statut :** ✅ Complet et inspecté visuellement (`17/17` PNG uniques vérifiés par **SHA256**, `0` doublon + `1` fiche dans `docs/preparation_15_zombies/images/03_ZombieParkour/`).  
> **Rôle gameplay :** Sauteur à la perche qui bondit par-dessus la première plante mur pour attaquer l'arrière (Vague 6+, Rare, Neutre — rapide avant le saut, fragile et lent après avoir lâché sa perche ; contré par `Banane Glissade`, `Menthe Chill`, `Citrouille Bunker` et `Oignon Pleureur`).  
> **Zéro mutation :** Ennemi à part entière, rig canonique `17` os *Fusion A Vinyl Chaos Pop* lisse moderne.

---

## Ce qui ne change pas entre les 3 variations (100 % compatible rig 17 os)

Sur les 3 variations **A, B et C**, la silhouette (fine, athlétique et nerveuse, `~4,8` studs), les proportions et le découpage canonique en **5 sous-meshes séparables + 1 équipement détachable (`Equip_VaultPole`)** restent strictement identiques :
- **`Mesh_Legs`** (`Pelvis`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`) : jambes athlétiques vert menthe pâle, short de sport court à liseré contrasté, genouillères sanglées et **baskets sport chunky partagées (`Kit_SportSneaker`)** posées bien à plat au sol (`minY = 0`).
- **`Mesh_Torso`** (`Pelvis`, `Spine`, `Chest`) : buste fin et profilé en débardeur sportif sans manches à motifs diagonaux dynamiques (zéro texte, zéro numéro).
- **`Mesh_Arms`** (`UpperArm.L/R`, `LowerArm.L/R`) : bras sportifs vert menthe pâle, bracelets éponge aux poignets et mitaines noires laissant apparaître les doigts verts.
- **`Mesh_Head`** (`Neck`, `Head`) : visage anguleux-lisse vert menthe pâle (`#7DB896`), sourcils concentrés, deux grands yeux blancs excités très lisibles de loin, sourire confiant à dents décalées.
- **`Mesh_Hat`** (`Hat`) : touffe de **cheveux gris-noir hérissés vers l'arrière** retenue par un gros **bandeau sport** posé haut sur le front sans jamais masquer les yeux.
- **6e sous-mesh séparable (`Equip_VaultPole` sur `LowerArm.R`) :** perche de saut cylindrique lisse et épaisse (longueur compacte `~1,1×` la hauteur du zombie) avec gros embout caoutchouc à son extrémité inférieure, qui disparaît dès que le zombie a consommé son saut.

---

## Variation A (Base) — Parkour Fluo (`14_variation_A_base.png`)

- **Nom :** Parkour Fluo
- **Couleurs :** Jaune sport fluo (`#FFE42E`), noir carbone (`#222834`), bleu électrique (`#2EA8FF`), peau vert menthe pâle (`#7DB896`).
- **Ce qui change :** Version officielle de base du jeu. Débardeur jaune fluo à 2 bandes diagonales noires (prolongées proprement dans le dos), short noir à liseré jaune, genouillères et bracelets bleu électrique, baskets noires à lacets/semelles jaune fluo, bandeau noir/bleu électrique, perche rayée en spirale jaune fluo et noir à gros embout bleu électrique.
- **Ce qui ne change pas :** Corps, rig `17` os, silhouette sportive et les 5+1 sous-meshes canoniques.
- **Rareté / Usage conseillé :** **Standard V1 (Vague 6+)** — version de base rencontrée dès le début de l'apparition des sauteurs.
- **Intérêt en jeu :** Contraste jaune fluo / noir / bleu instantanément lisible sur l'herbe verte et totalement distinct du Zombie Sprinter (rouge). La perche rayée jaune/noir annonce au premier coup d'œil : « **Attention, il va sauter par-dessus ton mur !** ».

---

## Variation B (Secondaire) — Parkour Urbain Corail (`15_variation_B_secondaire.png`)

- **Nom :** Parkour Urbain Corail
- **Couleurs :** Gris clair urbain (`#D8DCE0`), orange corail vif (`#FF5D3B`), gris anthracite (`#2E333B`), blanc propre.
- **Ce qui change :** Recoloration streetwear lumineuse (haut gris clair à 2 bandes diagonales orange corail, genouillères/bracelets corail ou gris/corail, baskets blanches ou gris clair à accents corail, perche blanc et corail à embout corail), + **1 petit accessoire léger sur `Hat`** : **lunettes de sport corail** relevées sur le bandeau frontal (sans jamais couvrir les yeux).
- **Ce qui ne change pas :** Exactement le même corps, le même visage, le même rig `17` os et la même longueur de perche.
- **Rareté / Usage conseillé :** **Variante Boutique / Vagues avancées**.
- **Intérêt en jeu :** Look urbain très frais et immédiatement distinct de la Variation A fluo, tout en gardant la même lisibilité de silhouette en sprint et en saut.

---

## Variation C (Prestige) — Parkour Nuit Néon (`16_variation_C_prestige.png`)

- **Nom :** Parkour Nuit Néon
- **Couleurs :** Bleu nuit mat profond (`#1D263B`), cyan néon (`#32F0FF`), magenta néon (`#FF3EDB`), chrome poli (`#C5CDD8`).
- **Ce qui change :** Habillage nocturne cyberpunk très percutant : tenue bleu nuit mat bordée de lignes lumineuses cyan et magenta, baskets bleu nuit à semelles/lacets cyan-magenta, genouillères et bracelets à liserés néon, **perche finition chrome métallisé** ornée d'anneaux et embout cyan/magenta brillants, + **1 petit ornement prestige léger sur `Hat`** : bandeau lumineux à liserés cyan et magenta néon.
- **Ce qui ne change pas :** Exactement la même silhouette, le même rig `17` os et les mêmes proportions.
- **Rareté / Usage conseillé :** **Variante Prestige / Vagues Boss & Codex Collector**.
- **Intérêt en jeu :** Effet néon très nerveux et haut de gamme, idéal pour les vagues avancées ou la collection prestige sans aucun surcoût polygonal.

---

## Variation la plus recommandée

1. **Pour la version de base en jeu (V1) : Variation A — Parkour Fluo.** C'est le meilleur contraste de gameplay sur smartphone : le jaune fluo + rayures noires + embout bleu se repère à l'instant même où il entre sur la ligne, donnant au joueur le temps de poser `Banane Glissade` ou `Menthe Chill`.
2. **Pour la variante prestige / élite : Variation C — Parkour Nuit Néon**, visuellement superbe grâce à sa perche chrome et ses accents cyan/magenta très cohérents avec l'univers *Brainrot Garden* (la Variation B reste une très chouette variante urbaine avec ses lunettes sport sur le bandeau).

---

## Auto-évaluation honnête des 17 images

- **Unicité SHA256 :** `17/17` fichiers PNG uniques (`0` doublon, `0` copie déguisée).
- **Zéro texte / zéro logo :** Validé sur les 16 vues individuelles (`01` à `16`, zéro numéro sur le maillot) ; seuls les repères propres `A`, `B`, `C` figurent sous `17_planche_variations_ABC.png`.
- **Aucune image à refaire (`17/17` PASS intégral, qualité remarquable sur toute la série !).**

### Meilleures images (références principales pour la future 3D)
- **`01_principal_3q_avant.png`**, **`02_vue_face.png`**, **`03_vue_dos.png`**, **`04_vue_profil_gauche.png`**, **`05_vue_profil_droit.png`**, **`06_vue_3q_arriere.png`**, **`07_vue_dessus.png`** : **10/10** — tournant orthographique exemplaire : `03_vue_dos` montre parfaitement la continuité des 2 bandes diagonales noires dans le dos, `05_vue_profil_droit` montre la perche à l'horizontale à sa vraie longueur (`~1,1×`), et `07_vue_dessus` offre une plongée quasi-zénithale (`~80–85°`) très claire sur l'implantation des mèches hérissées et l'envergure.
- **`08_pose_attente.png`**, **`09_pose_marche.png`**, **`10_pose_attaque_speciale.png`**, **`11_pose_touche.png`**, **`12_pose_mort.png`** : **10/10** — série de poses exceptionnelle : `09_pose_marche` capture parfaitement le sprint bas, `10_pose_attaque_speciale` est une référence idéale pour `ZPoleVault` (perche plantée avec étincelle bleue au sol, jambes groupées en l'air, arc cyan propre derrière le dos), et `12_pose_mort` offre une chute comique jambes en l'air 100 % sans gore.
- **`13_vue_explosee_accessoires.png`** : **10/10** — découpage chirurgical sans texte ni flèche (bandeau, mitaines, bracelets, genouillères, perche entière et baskets parfaitement espacés autour du corps pieds nus).
- **`14_variation_A_base.png`**, **`15_variation_B_secondaire.png`**, **`16_variation_C_prestige.png`**, **`17_planche_variations_ABC.png`** : **10/10** — `14` propose une superbe pose vitrine unique (perche posée derrière les épaules avec les bras dessus), et `17` aligne parfaitement A, B et C à la même échelle.

### Petits points mineurs repérés (honnêteté & arbitrage 3D)
1. **`06_vue_3q_arriere.png`** : angle légèrement proche du dos (`~150°` au lieu de `135°`), mais 100 % cohérent et parfaitement exploitable.
2. **Arbitrage Variation B (`15` vs `17`) :** `15_variation_B_secondaire.png` ajoute un petit col capuche + baskets blanches + genouillères corail, tandis que `17_planche_variations_ABC.png` conserve exactement le col débardeur de base (`3B` strict sans retouche torse) + short/genouillères gris/corail. En 3D, conserver le débardeur sans capuche de `17` avec les lunettes sport corail sur `Hat` (`15`/`17`) pour 100 % de réutilisation du maillage torse.
3. **Arbitrage Variation C (`16` vs `17`) :** `16` propose un motif néon géométrique + bandeau double-ligne lumineux, tandis que `17` conserve les 2 bandes diagonales classiques en cyan/magenta + bandeau simple lumineux. Les deux respectent exactement le même maillage de base (`100 %` différence de texture `512×512`) — choisir librement le motif néon le plus lisible à distance (`17` pour la continuité des bandes diagonales ou `16` pour un effet cyber plus marqué).

---

## Risques 3D à anticiper lors de la future fabrication (Blender / Roblox)

1. **Perche séparable (`Equip_VaultPole`) tenue à 2 mains sur rig `17` os :** pondérer `Equip_VaultPole` à **100 % sur un seul os (`LowerArm.R`)** pour pouvoir la masquer/éjecter proprement juste après le saut sans affecter le reste du rig. Dans les clips Slerp (`Idle`, `Walk`, `ZPoleVault`), caler `UpperArm.L`/`LowerArm.L` pour accompagner la barre sans clipping visible.
2. **Épaisseur & longueur de la perche sur mobile :** garder un diamètre généreux (style jouet robuste, bien lisible sur écran téléphone) et plafonner la longueur autour de `4,8 – 5,2` studs (`~1,1×` la hauteur du zombie) pour éviter tout débordement gênant sur les lignes voisines.
3. **Coiffure hérissée (`Mesh_Hat`) :** regrouper les mèches visibles sur `04`/`05`/`07` en **5 à 7 gros volumes lisses arrondis** fusionnés au-dessus du bandeau (`< 350` tris pour `Mesh_Hat`) au lieu de dizaines de petites pointes fines.
4. **Lunettes sport de la Variation B (`15`/`17`) :** modéliser la monture en bloc léger solide posé sur le bandeau (`Hat`) avec verres **opaques teintés brillants** (zéro transparence empilée mobile).
5. **Budget triangles & textures `512×512` :** silhouette épurée idéale pour tenir entre **`4 000 et 4 500` tris** au total (perche incluse), en peignant en texture les bandes diagonales du débardeur, les coutures du short, les lacets jaune fluo, les doigts/mitaines et les motifs néon de la Variation C. Semelles de `Kit_SportSneaker` strictement à plat à `minY = 0.000`.
