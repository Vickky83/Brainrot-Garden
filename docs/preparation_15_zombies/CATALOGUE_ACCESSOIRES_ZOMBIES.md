# Catalogue des Accessoires Réutilisables — Les 15 Prochains Zombies

> **Dossier isolé :** `docs/preparation_15_zombies/` (aucune modification du jeu, ni de `blender/`, ni des modèles existants).  
> **Plan maître associé :** [PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md)  
> **Objectif :** Gagner un maximum de temps en fabrication 3D, garder un style 100 % homogène entre les 15 zombies et rester léger sur téléphone en partageant **7 familles d'accessoires de base** sur le **rig canonique 17 os**.

---

## 1. Rappel du Rig Canonique 17 Os & des 5 Sous-Meshes (Inchangés)

Tous les nouveaux zombies reprennent exactement l'architecture de `blender/assets/zombies_v1/build/zombie_kit.py` :
- **17 os :** `Root` (`0` poids, au sol `0,0,0`) + `Pelvis`, `Spine`, `Chest`, `Neck`, `Head`, `Hat`, `UpperArm.L`, `LowerArm.L`, `UpperArm.R`, `LowerArm.R`, `Thigh.L`, `Shin.L`, `Foot.L`, `Thigh.R`, `Shin.R`, `Foot.R`.
- **5 sous-meshes séparables :** `Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs`.
- **6e sous-mesh séparable optionnel (`Equip_*`) :** uniquement si un accessoire peut être cassé, arraché par `Orchidée Aimant` ou lâché en combat (`Equip_FridgeDoor`, `Equip_PotHat`, `Equip_MirrorShield`, `Equip_VaultPole`), pondéré à `100 %` sur son os porteur (`Chest`, `Hat` ou `LowerArm.R`).

---

## 2. Les 7 Familles d'Accessoires Partagés

### Famille 1 — Harnais & Sac Dorsal Universel (`Kit_BackHarness`)
- **Os d'attache :** `Chest` (100 % rigide sur le dos du torse, 0 flottement).
- **Budget cible :** `220 – 450` tris (bretelles collées au torse + bloc dorsal propre).
- **Zombies qui le partagent (5) :**
  1. **Zombie Infirmier Patch** : sac médical arrondi blanc/turquoise + bocal vert soin.
  2. **Zombie Catapulte Pizza** : caisse isotherme rouge + bras-cuillère compact.
  3. **Zombie Frigo-Gel DJ** : doubles bonbonnes de givre bleu/blanc.
  4. **Zombie Ruche Drones** : sac-ruche hexagonal jaune/noir à 3 alvéoles.
  5. **Zombie Aspirateur Cash** : coque d'aspirateur rétro orange-corail à fenêtre dorée peinte.

### Famille 2 — Baskets Sport Chunky (`Kit_SportSneaker`)
- **Os d'attache :** `Foot.L` / `Foot.R` (semelles strictement à plat à `minY = 0.000`).
- **Budget cible :** `~210` tris par chaussure (base directe de `add_zombie_sneaker` déjà optimisée !).
- **Zombies qui le partagent (6) :**
  1. **Zombie Infirmier Patch** : chaussures médicales blanches à semelles vert fluo.
  2. **Zombie Catapulte Pizza** : baskets rouges et blanches de livreur.
  3. **Zombie Perche Parkour** : baskets sport noires à semelles jaune fluo.
  4. **Zombie Roller Slalom** : même chaussure clipsée sur une platine simple à 4 roues jaunes (`Y = 0` sous les roues).
  5. **Zombie Aspirateur Cash** : baskets grises et orange.
  6. **Zombie Poupée Gigogne** : baskets courtes rouge laqué et or.
  *(+ variante affinée noire/violette pour **Zombie Fumée Ninja**).*

### Famille 3 — Bottes Lourdes de Chantier (`Kit_HeavyBoot`)
- **Os d'attache :** `Foot.L` / `Foot.R` (`minY = 0.000`).
- **Budget cible :** `~220` tris par botte.
- **Zombies qui le partagent (6) :**
  1. **Zombie Bélier Frigo** : bottes noires à coques acier.
  2. **Zombie Casserole Chef** : bottes de cuisine noires à rebord gris.
  3. **Zombie Baril Toxique** : bottes caoutchouc noires éclaboussées vert fluo.
  4. **Zombie Frigo-Gel DJ** : bottes de neige blanches à semelles bleu glacier.
  5. **Zombie Tambour Hype** : bottes de parade noires à revers doré.
  6. **Zombie Titan Chantier** : même botte agrandie (`1,35×`) à semelles orange chantier.

### Famille 4 — Ceinture Utilitaire à Poches (`Kit_UtilityBelt`)
- **Os d'attache :** `Pelvis` (suit les hanches proprement sans casser le pantalon).
- **Budget cible :** `140 – 240` tris.
- **Zombies qui le partagent (6) :**
  1. **Zombie Infirmier Patch** : poches médicales blanc/rouge.
  2. **Zombie Bélier Frigo** : ceinture de force lombaire large.
  3. **Zombie Casserole Chef** : boucle simple + accroche ustensiles.
  4. **Zombie Baril Toxique** : 2 petites fioles vertes accrochées sur les hanches.
  5. **Zombie Ruche Drones** : mini-piles jaunes/noires sur la ceinture.
  6. **Zombie Fumée Ninja** : ceinture rouge portant 2 grosses boules fumigènes violettes.
  *(+ version agrandie porte-outils sur **Zombie Titan Chantier**).*

### Famille 5 — Panneau / Bouclier Frontal Séparable (`Kit_FrontPanel`)
- **Os d'attache :** `Chest` (100 % rigide, poignée arrière reliée aux mains `LowerArm.L/R`, contrat identique à `FrontShield` de `ZombieBouclier`).
- **Budget cible :** `300 – 450` tris.
- **Zombies qui le partagent (2 nouveaux + 1 existant) :**
  1. **Zombie Bélier Frigo** (`Equip_FridgeDoor`) : porte de frigo émaillée blanche + poignée chrome + aimants.
  2. **Zombie Disco Miroir** (`Equip_MirrorShield`) : panneau miroir arrondi à texture facettes argent/violet.
  *(Partage la même logique technique que `FrontShield` du `ZombieBouclier` actuel).*

### Famille 6 — Base Casque / Coiffe Emboîtée (`Kit_HelmetMount`)
- **Os d'attache :** `Hat` (100 % pondéré sur `Hat`, posé au-dessus de l'arcade sourcilière sans jamais boucher les yeux).
- **Budget cible :** `220 – 420` tris.
- **Zombies qui le partagent (7) :**
  1. **Zombie Bélier Frigo** : casque football gris/jaune.
  2. **Zombie Casserole Chef** : marmite inox inversée (`Equip_PotHat` séparable).
  3. **Zombie Baril Toxique** : casque de sécurité noir à bande jaune.
  4. **Zombie Roller Slalom** : casque rond de roller turquoise + écouteurs rose corail.
  5. **Zombie Ruche Drones** : casque technique noir + antenne radar orange.
  6. **Zombie Titan Chantier** : casque chantier jaune agrandi + gros gyrophare orange.
  *(+ 2 bases casquette partagées pour **Zombie Catapulte Pizza** et **Zombie Aspirateur Cash**).*

### Famille 7 — Visière / Lunettes Frontales (`Kit_GoggleMount`)
- **Os d'attache :** `Head` (plaqué proprement sur le nez ou relevé sur le front, zéro flottement).
- **Budget cible :** `120 – 220` tris.
- **Zombies qui le partagent (4) :**
  1. **Zombie Frigo-Gel DJ** : lunettes de ski bleu miroir relevées sur le front.
  2. **Zombie Roller Slalom** : lunettes rétro triangulaires rose/jaune.
  3. **Zombie Ruche Drones** : lunettes rondes de pilote de drone orange.
  4. **Zombie Disco Miroir** : lunettes étoile dorées.

---

## 3. Matrice Rapide : Qui Réutilise Quoi ?

| # | Zombie | Harnais dorsal | Baskets sport | Bottes lourdes | Ceinture | Panneau frontal | Casque / Casquette | Lunettes / Visière | Accessoire unique signature |
| :-: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| 1 | **Infirmier Patch** | ✅ | ✅ | — | ✅ | — | Calotte | — | Pistolet-seringue cartoon |
| 2 | **Catapulte Pizza** | ✅ | ✅ | — | — | — | Casquette | — | Boîte pizza + gants de four |
| 3 | **Perche Parkour** | — | ✅ | — | — | — | Bandeau | — | Perche de saut détachable |
| 4 | **Bélier Frigo** | — | — | ✅ | ✅ | ✅ | ✅ | — | Aimants colorés sur porte |
| 5 | **Casserole Chef** | — | — | ✅ | ✅ | — | ✅ *(Marmite)* | — | Poêle + couvercle-plastron |
| 6 | **Baril Toxique** | — | — | ✅ | ✅ | — | ✅ | — | Gros baril percé + masque gaz |
| 7 | **Frigo-Gel DJ** | ✅ | — | ✅ | — | — | Chapka | ✅ | Canon souffleur à neige |
| 8 | **Roller Slalom** | — | ✅ *(+roues)* | — | — | — | ✅ | ✅ | Platines 4 roues fluo |
| 9 | **Ruche Drones** | ✅ | ✅ | — | ✅ | — | ✅ | ✅ | Télécommande + mini-drone |
| 10 | **Aspirateur Cash** | ✅ | ✅ | — | — | — | Casquette | — | Buse aspirateur + fenêtre or |
| 11 | **Disco Miroir** | — | Compensées | — | — | ✅ | Afro | ✅ | Médaillon boule à facettes |
| 12 | **Tambour Hype** | — | — | ✅ | — | — | Chapeau haut | — | Grosse caisse + mailloches |
| 13 | **Fumée Ninja** | — | ✅ *(affiné)* | — | ✅ | — | Bandeau | — | Boules fumigènes violettes |
| 14 | **Poupée Gigogne** | — | ✅ | — | — | — | Capuche | — | Coque ronde à joint doré |
| 15 | **Titan Chantier** | — | — | ✅ *(1,35×)* | ✅ *(1,35×)* | — | ✅ *(+gyro)* | — | Gros marteau-piqueur |

---

## 4. Règle Commune des 3 Variations (A / B / C) sur les Accessoires

Pour respecter le budget mobile et la cohérence visuelle :
- **Variation A (Base) :** couleurs principales du tableau ci-dessus, accessoires standards les plus lisibles en combat.
- **Variation B (Secondaire) :** nouvelle palette de couleurs/textures `512×512` + **au plus 1 petit changement léger** sur un accessoire (ex. casquette retournée, forme de lunettes, petit badge/bandeau).
- **Variation C (Prestige) :** finitions premium (noir satiné, chrome, or, accents néon propres) + **1 petit ornement prestige léger** sur `Hat` ou l'accessoire principal (ex. visière dorée, double plume, mini-couronne d'antenne, double gyrophare) — **jamais de nouveau corps complet ni de nouveau rig**.
