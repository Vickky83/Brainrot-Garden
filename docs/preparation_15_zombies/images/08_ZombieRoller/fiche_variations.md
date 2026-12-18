# Fiche des Variations — Zombie 08 : Zombie Roller Slalom (`ZombieRoller`)

> **Statut :** ⏸️ **En pause quota image (`1/17` PNG généré et validé PASS)** — `docs/preparation_15_zombies/images/08_ZombieRoller/`  
> **Image maître vérifiée :** [01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/08_ZombieRoller/01_principal_3q_avant.png) (`1 478 425` octets — SHA256 : `E9404B6ABA651DF31B0B5D8B4EAC07B9C593149F816225273671BE8C3FD6DDBA`, `0` doublon).  
> **Rôle & arrivée :** Rapide / Changeur de ligne (dérape sur une ligne voisine sous `70 %` PV, élément **Neutre**, très fragile), Rare — **Vague 7+**.

---

## 1. État Exact des Images (`1/17` faite — `16/17` restantes)

### Terminée & Validée (`1/17`)
- ✅ `01_principal_3q_avant.png` — Image maître validée `PASS` (style cartoon vinyle lisse *Fusion A*, fond studio bleu-ardoise `#141D2B → #24394E`, les 8 roues jaunes bien posées à plat au sol, zéro texte, zéro logo).

### Restantes à générer au retour du quota (`16/17`)
> **Règle obligatoire :** Chaque vue ci-dessous devra référencer directement `01_principal_3q_avant.png` (même personnage, proportions, couleurs, accessoires et échelle), avec **0 copie déguisée** (vérification SHA256).

- [ ] `02_vue_face.png` *(face orthogonale propre, bras en équilibre, patins alignés)*
- [ ] `03_vue_dos.png` *(dos orthogonal montrant l'arrière du casque turquoise à bande jaune, l'arceau du casque audio, le gilet corail et la sangle du sac banane)*
- [ ] `04_vue_profil_gauche.png` *(profil gauche 90°, profil des patins 4 roues et de l'écouteur rose)*
- [ ] `05_vue_profil_droit.png` *(profil droit 90°, symétrie des patins et des coudières)*
- [ ] `06_vue_3q_arriere.png` *(trois-quarts arrière 135°, raccord casque/dos/short/patins)*
- [ ] `07_vue_dessus.png` *(vue plongée 90° vérifiant l'envergure des bras ouverts et l'empattement des patins)*
- [ ] `08_pose_attente.png` *(se balance souplement sur ses patins en rythme)*
- [ ] `09_pose_marche.png` *(patinage croisé fluide penché en avant, bras balancés)*
- [ ] `10_pose_attaque_speciale.png` *(grand dérapage latéral incliné de changement de ligne avec lignes néon rose/turquoise propres)*
- [ ] `11_pose_touche.png` *(perte d'équilibre comique en moulinant des bras)*
- [ ] `12_pose_mort.png` *(glisse sur le dos patins 4 roues en l'air, zéro gore)*
- [ ] `13_vue_explosee_accessoires.png` *(zombie debout au centre + casque skate avec écouteurs, lunettes rétro triangulaires, sac banane, coudières turquoise, patins 4 roues séparés autour)*
- [ ] `14_variation_A_base.png` *(nouvelle image unique dédiée à la vitrine Variation A — **jamais** une copie de `01_principal_3q_avant.png`)*
- [ ] `15_variation_B_secondaire.png` *(Variation B — Roller Citron-Lime)*
- [ ] `16_variation_C_prestige.png` *(Variation C — Roller Synthwave Chrome)*
- [ ] `17_planche_variations_ABC.png` *(planche A / B / C côte à côte à la même échelle)*

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (À Verrouiller)

Ces éléments observés directement sur l'image maître doivent rester **strictement constants** sur les vues `02..17` et lors de la future modélisation 3D (rig canonique **17 os**, **5 sous-meshes** `Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs`) :

- **Tête / visage (`Mesh_Head`) :**
  - Peau vert menthe (`#64B084` / `#72B68E`), silhouette de tête fine et expressive.
  - Deux grands yeux blancs bien ouverts à petites pupilles noires, narines marquées, grand sourire espiègle ouvert (dents irrégulières) avec **grosse langue rose tirée sur la droite** (côté gauche du zombie).
  - **Lunettes de soleil rétro triangulaires 80s** (`Kit_GoggleMount` sur `Head`) : monture pointue **rose corail sur le dessus / jaune soleil sur le dessous**, posées bas sur le nez de façon à laisser les grands yeux blancs parfaitement visibles au-dessus.
- **Casque & audio (`Mesh_Hat` — `Kit_HelmetMount`) :**
  - **Casque rond brillant turquoise** (`#2CB8BE`) à large **bande centrale jaune soleil** (`#F5DA4A`), 2 trous d'aération frontaux arrondis, jugulaire gris foncé sous le menton.
  - **Casque audio rétro rose corail** par-dessus le casque skate (arceau rose continu au sommet, gros écouteurs ronds rose corail à coussinets gris foncé sur les oreilles).
- **Torse (`Mesh_Torso`) :**
  - **Gilet sans manches rose corail** (`#EC5E7A`) ouvert à fermeture éclair argentée, 2 petites poches poitrine et bord côte rose en bas, porté sur un **t-shirt jaune soleil** uni.
  - **Sac banane turquoise** zippé porté devant à la taille (`Pelvis`).
- **Bras (`Mesh_Arms`) :**
  - Bras fins vert menthe écartés sur les côtés en équilibre de patineur, manches courtes jaunes du t-shirt, **coudières rigides turquoise** à sangles, **poignets éponge jaune soleil**, mains ouvertes.
- **Jambes & patins 4 roues (`Mesh_Legs` — `Kit_SportSneaker` + platines 4 roues sur `Foot.L/R`) :**
  - **Short en jean bleu clair** à ourlets retroussés, genoux vert menthe visibles, **hautes chaussettes blanches à 2 rayures rose corail**.
  - **Patins rétro quad :** bottines montantes turquoise à **lacets blancs** et semelle marron, montées sur platines métalliques à **4 grosses roues jaune soleil** par pied (`8` roues au total), posées bien à plat au sol (`Y = 0`).

### Remarques honnêtes sur l'image maître
- **Points forts (10/10) :** palette rétro 80s corail/turquoise/jaune unique dans tout le roster zombie, posture ouverte idéale pour la future 3D, expression moqueuse ultra-charismatique, zéro texte/logo, les 8 roues touchent proprement le sol.
- **Point de vigilance mineur :** les verres des lunettes triangulaires sont légèrement translucides et les mécanismes sous les patins (essieux/ressorts) sont très détaillés façon figurine de collection ; il faudra les simplifier proprement en 3D mobile tout en gardant exactement la même silhouette extérieure.

---

## 3. Les 3 Variations (A / B / C) & Recommandation

> **Règle commune (3B) :** Exactement le même corps svelte, le même rig `17` os, la même silhouette et les 5 mêmes sous-meshes sur A, B et C ; seuls la palette/texture `512×512` et au plus un petit détail léger sur `Hat` ou les lunettes changent.

### Variation A (Base Officielle) — Roller Rétro Corail
- **Couleurs :** Gilet rose corail (`#FF5488`), casque & patins turquoise (`#2EE8D6`), t-shirt & roues jaune soleil (`#FFE042`), jean bleu clair (`#6FA4E8`), peau vert menthe (`#64B084`).
- **Détails :** Identique à l'image maître `01_principal_3q_avant.png` (casque skate + écouteurs rose corail, lunettes triangulaires rose/jaune, sac banane turquoise, patins quad turquoise à roues jaunes).
- **Intérêt en jeu :** Contraste maximal sur l'herbe verte et signal visuel immédiat de rapidité / slalom.

### Variation B (Secondaire) — Roller Citron-Lime
- **Couleurs :** Gilet vert lime vif, t-shirt blanc crème, casque blanc à bande orange mandarine, patins orange mandarine à roues blanches, chaussettes blanc/orange, sac banane jaune citron.
- **Petit changement léger :** Remplacement des lunettes triangulaires par une **visière sport peinte brillante orange/blanc** posée sur le front (en gardant le même casque skate sans écouteurs ou écouteurs compacts orange).
- **Intérêt en jeu :** Look estival hyper énergique, très lisible pour les variantes de vagues rapides.

### Variation C (Spéciale / Prestige) — Roller Synthwave Chrome
- **Couleurs :** Gilet violet profond irisé, t-shirt noir carbone à bande néon magenta, casque noir satiné à bande cyan néon et écouteurs magenta brillant, patins **chrome argenté** à **roues magenta et cyan brillantes** (alternées), lunettes triangulaires chrome/magenta.
- **Petit ornement prestige léger :** Finitions métalliques/chrome + petit aileron arrière léger sur le casque skate (`Hat`).
- **Intérêt en jeu :** Variante collector rétro-futuriste très populaire sans alourdir la géométrie.

### Variation recommandée
1. **Pour le jeu de base (Vague 7+) : Variation A — Roller Rétro Corail.** Son trio corail / turquoise / jaune soleil est instantanément reconnaissable même en mouvement rapide et ne chevauche aucun autre zombie du jeu.
2. **En variante collector / prestige : Variation C — Roller Synthwave Chrome**, qui pousse l'identité 80s au maximum avec ses patins chrome et roues bicolores néon.

---

## 4. Risques 3D Précis Observés sur l'Image Maître (Blender 5.3 / Roblox Mobile)

1. **Platines, trucks et 8 roues des patins (`Foot.L/R`) :** sur `01_principal_3q_avant.png`, les essieux, gommes et vis sous chaque patin sont très fins. En 3D mobile (`4 200 – 5 400` tris max), simplifier chaque train roulant en **1 bloc platine propre + 2 axes cylindriques + 4 roues cylindriques chanfreinées (`10–12` faces)** (`~180` tris par patin hors chaussure), avec `minY = 0.000` garanti exactement sous les 8 roues.
2. **Verres semi-transparents des lunettes triangulaires :** sur l'image maître, les verres sont légèrement translucides. En Roblox mobile, **interdiction de la transparence empilée** : utiliser des verres **opaques brillants peints** (teinte rose-violet dégradée, faible `Roughness`), ce qui préserve 100 % la lisibilité des grands yeux blancs situés juste au-dessus.
3. **Micro-détails textiles (fermetures éclair, coutures du short, lacets croisés) :** ne jamais modéliser les dents de zip du gilet/sac banane ni les brins de lacets séparés ; tout peindre proprement dans la texture `512×512` (en ne gardant qu'un volume chunky propre pour le sac banane et la chaussure `Kit_SportSneaker`).
4. **Jugulaire du casque skate (`Mesh_Hat` vs `Mesh_Head`) :** la fine sangle gris foncé sous le menton risque de traverser la mâchoire ou le cou (`Neck`/`Head`) pendant les rotations de tête. En 3D, **supprimer la partie basse flottante** ou la plaquer courte sur les côtés du casque dans `Mesh_Hat`, et souder l'arceau + les 2 écouteurs roses en un seul volume `Mesh_Hat` pondéré `100 %` sur `Hat`.
5. **Mains ouvertes à 5 doigts fins & langue tirée :** les doigts très écartés et fins consomment beaucoup de triangles et paraissent fragiles sur mobile ; les styliser en mains cartoon plus compactes/chunky (comme `zombie_kit.py`) et garder la langue rose bien épaisse et solidement ancrée dans la bouche (`Mesh_Head`).
6. **Envergure des bras écartés :** veiller à ce que la largeur totale en pose `Idle`/`Walk` reste dans les limites d'une ligne (`<= 4,5` studs de large) pour ne pas empiéter visuellement sur les lignes voisines avant son vrai changement de ligne.
