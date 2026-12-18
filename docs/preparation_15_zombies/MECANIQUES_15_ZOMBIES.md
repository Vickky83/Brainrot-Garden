# Mécaniques de Gameplay à Créer — Les 15 Prochains Zombies de Brainrot Garden

> **Dossier isolé :** `docs/preparation_15_zombies/` (zéro modification du jeu actuel, ni de `CombatEngine.luau`, ni de `VFXManager.luau`, ni de `Jardin1212`).  
> **Plan maître associé :** [PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md)  
> **Règle absolue :** **Aucune mutation zombie.** Chaque mécanique ci-dessous appartient directement à son espèce de zombie. Les chiffres définitifs seront équilibrés plus tard en `Étape E5` de `PLAN_05`, une fois les 21 plantes et les nouveaux zombies réunis.

---

## 1. Architecture Propre Prévue (Plus Tard, Lors de l'Intégration)

Pour ne pas alourdir `src/server/CombatEngine.luau` (qui est déjà grand), toutes les capacités spéciales des 15 nouveaux zombies seront placées dans un futur module dédié :

- **`src/server/modules/ZombieAbilities.luau`** *(en miroir du futur `PlantAbilities.luau` de `PLAN_05`)* :
  - Gère les minuteurs de capacités (soin, lancer en cloche, gel, fumée, essaim, forage Mini-Boss).
  - Applique des **garde-fous anti-abus** (non cumul d'auras, immunité courte après un gel, plafond de mini-drones par parcelle, lignes verrouillées respectées).
  - Envoie uniquement des paquets courts via les canaux déjà protégés (`UnreliableRemoteEvent` `PlantAnimAction` et `CombatVFXBatch`, proximité `<= 95` studs, micro-batch `0,06 s`).
- **`src/shared/ZombieAnimationClips.luau` & `src/client/modules/ZombieAnimationController.luau`** :
  - Conservent le **rig canonique 17 os** (`Root` + 16 os de déformation).
  - Ajoutent seulement **6 nouveaux clips partagés** (au lieu de 15 jeux d'animations séparés) : `ZHealCast`, `ZLobThrow`, `ZPoleVault`, `ZRamCharge`, `ZSlamDrill`, `ZSpecialCast` (réutilisé par Gel, Fumée, Tambour, Ruche, Aspiration).

---

## 2. Ce Qui Existe Déjà vs Ce Qu'il Faudra Créer

| Statut | Brique mécanique | Zombies qui l'utilisent | Ce qu'il y a à faire plus tard |
| :---: | :--- | :--- | :--- |
| ✅ **Existe déjà** | Bouclier / équipement cassable (`shieldHp` + sous-mesh séparable `FrontShield` / `Equip_*`) | Bélier Frigo, Casserole Chef, Disco Miroir | Ajouter le drapeau `isMetal = true` pour `Orchidée Aimant` et un mode `reflectStraight = true` pour Miroir. |
| ✅ **Existe déjà** | Blocage temporaire d'une plante (`plant.stunTimer`) | Frigo-Gel DJ | Réutiliser `stunTimer` + ajouter `freezeImmunityTimer` (4 s) et le visuel de givre bleu. |
| ✅ **Existe déjà** | Apparition de petits ennemis (`summonCount` / `summonType`) | Ruche Drones, Poupée Gigogne | Ajouter option « 3 lignes débloquées » (Ruche) et déclenchement « à 0 PV » (Gigogne). |
| 🆕 **Nouveau (simple)** | `PoleVault` — Saut unique par-dessus la 1re plante | Perche Parkour | 1 saut en arc `0,6 s`, retrait visuel de la perche, bloqué devant la maison (col. 1). |
| 🆕 **Nouveau (simple)** | `HealAlly` — Soin d'un allié devant sur la ligne | Infirmier Patch | Soin périodique plafonné, jamais sur lui-même, coupé par l'anti-soin de `Rafflésia Toxique`. |
| 🆕 **Nouveau (simple)** | `ZombieLob` — Projectile zombie en cloche | Catapulte Pizza | Arrêt col. 6–7 + projectile en arc vers la plante la plus à gauche de sa ligne. |
| 🆕 **Nouveau (simple)** | `RamCharge` — Accélération + gros coup brise-mur | Bélier Frigo | Accélération après 2,5 s de course libre, 1 seul gros choc, interrompu par contrôle/glissade. |
| 🆕 **Nouveau (simple)** | `AntiHealSplash` — État anti-soin sur plante (`antiHealTimer`) | Baril Toxique | Empêche `Aloe Docteur` de soigner la plante touchée pendant 5 s. |
| 🆕 **Nouveau (simple)** | `LaneSwitch` — Changement de ligne unique | Roller Slalom | 1 seul glissement latéral (`0,45 s`) sous 70 % PV vers une ligne voisine débloquée. |
| 🆕 **Nouveau (simple)** | `StealOrb` — Aspiration d'orbes au sol | Aspirateur Cash | Aspire 1 à 3 orbes proches, accélère, et rend tout (+30 % bonus) à sa mort. |
| 🆕 **Nouveau (simple)** | `ReflectShot` — Renvoi partiel des tirs droits | Disco Miroir | Renvoie 1 tir droit simple sur 2 tant que le panneau tient (jamais cloche/mêlée/onde/aimant). |
| 🆕 **Nouveau (simple)** | `HypeAura` — Aura de vitesse 3 lignes | Tambour Hype | +25 % vitesse / +20 % morsure autour de lui, **strictement non cumulable**. |
| 🆕 **Nouveau (simple)** | `SmokeDodge` — Esquive partielle tirs lointains | Fumée Ninja | 40 % esquive contre tirs droits `> 3` cases pendant 4 s ; 0 % contre zone/mêlée/onde. |
| 🆕 **Nouveau (simple)** | `DrillSlam` — Secousse Mini-Boss 2 cases | Titan Chantier | Arrêt 1 s (gyrophare) + dégâts de zone sur les 2 cases devant lui toutes les 6 s. |

---

## 3. Fiches Mécaniques Détaillées (Les 15 Zombies + Garde-Fous)

### 1. Zombie Infirmier Patch (`HealAlly`)
- **Déclencheur :** toutes les `4,5 s` tant qu'un zombie allié blessé se trouve devant lui sur la même ligne (distance `<= 2,5` cases).
- **Effet :** rend environ `18 %` des PV max à cet allié (avec plafond fixe pour éviter de rendre un gros tank immortel).
- **Garde-fous anti-abus :**
  - Ne peut jamais se soigner lui-même.
  - Soin divisé par `3` sur un Boss ou Mini-Boss.
  - Totalement bloqué si la cible porte l'effet anti-soin de **`Rafflésia Toxique`**.
- **Contre clair :** `Rafflésia Toxique` (anti-soin), `Bambou Sniper` (le tue à travers les tanks), `Bomba Brainrot` (zone).
- **VFX & Anim :** clip `ZHealCast` + particules `+` vert clair (flipbook `FB_SparkleBubble` teinté vert).

### 2. Zombie Catapulte Pizza (`ZombieLob`)
- **Déclencheur :** s'arrête vers les colonnes `6` à `7` dès qu'au moins une plante est présente sur sa ligne ; charge `1,0 s` puis tire toutes les `4,2 s`.
- **Effet :** lance une boîte de pizza en cloche qui atterrit sur la plante la plus en arrière (priorité aux plantes de ferme/soutien) et inflige des dégâts modérés + légère brûlure.
- **Garde-fous anti-abus :**
  - Ne tue jamais une plante de départ (`Tournesol Skibidi`, `Aloe Docteur`) en 1 seul tir.
  - Temps de chargement de `1,0 s` bien visible avant chaque départ.
  - Si plus aucune plante n'est derrière sa portée ou si la ligne est vide, il reprend sa marche normalement.
- **Contre clair :** `Citrouille Bunker` (bouclier arrière), `Aloe Docteur` (soigne la plante touchée), `Bambou Sniper`, `Menthe Chill` (ralentit sa recharge).
- **VFX & Anim :** clip `ZLobThrow` + mini-projectile boîte pizza en cloche + flipbook `FB_CartoonFireBlast` léger.

### 3. Zombie Perche Parkour (`PoleVault`)
- **Déclencheur :** arrive en course rapide ; au contact de la première plante devant lui, lance son saut unique.
- **Effet :** saute en arc (`~0,6 s`) par-dessus la plante pour atterrir sur la case juste derrière, lâche sa perche et passe en marche normale.
- **Garde-fous anti-abus :**
  - **1 seul saut** par zombie (perche détachée/supprimée dès la réception).
  - Si **`Banane Glissade`** le fait glisser avant le contact ou si un fort gel/étourdissement le coupe, le saut est annulé.
  - Ne peut jamais sauter directement dans la maison si la plante est en colonne `1` (il atterrit devant la maison et doit encore avancer).
- **Contre clair :** `Banane Glissade`, `Menthe Chill`, `Citrouille Bunker`, `Oignon Pleureur`.
- **VFX & Anim :** clip `ZPoleVault` + étincelle bleue au sol + retrait de la perche.

### 4. Zombie Bélier Frigo (`RamCharge` + `Equip_FridgeDoor`)
- **Déclencheur :** après `2,5 s` d'avance libre sans obstacle et tant que sa porte de frigo (`shieldHp`, `isMetal = true`) est intacte, il passe en charge rapide (`×1,65` vitesse).
- **Effet :** son premier impact contre une plante ou un bouclier inflige un gros coup unique (détruit instantanément le bouclier de protection arrière d'une `Citrouille Bunker`), puis la charge s'arrête.
- **Garde-fous anti-abus :**
  - **1 seule charge** par zombie.
  - Tout recul (`Oignon Pleureur`), glissade (`Banane Glissade`), étourdissement (`Maïs Popcorn`) ou arrachage de porte (`Orchidée Aimant`) annule la charge.
- **Contre clair :** `Oignon Pleureur`, `Banane Glissade`, `Orchidée Aimant`, `Maïs Popcorn`, `Menthe Chill`.
- **VFX & Anim :** clip `ZRamCharge` + poussière sous les bottes + `FB_CartoonImpact` jaune à l'impact.

### 5. Zombie Casserole Chef (`MetalArmor` + `Equip_PotHat`)
- **Déclencheur :** passif permanent tant que sa marmite métallique (`shieldHp`, `isMetal = true`) est sur sa tête.
- **Effet :** réduit de `50 %` les dégâts des projectiles Neutres classiques.
- **Garde-fous anti-abus :**
  - **`Orchidée Aimant`** arrache/brise sa marmite en un coup (visuel immédiat : il se retrouve tête nue).
  - L'élément **Acide** (`Champi Acide`, `Dionée Croqueuse`, `Rafflésia Toxique`) et le trait **Perforant** (`Bambou Sniper`) traversent son métal sans malus.
- **Contre clair :** `Orchidée Aimant`, `Champi Acide`, `Dionée Croqueuse`, `Bambou Sniper`.
- **VFX & Anim :** animation marche lourde + étincelles argentées quand un tir normal ricoche.

### 6. Zombie Baril Toxique (`AntiHealSplash`)
- **Déclencheur :** à chaque attaque au corps à corps (et s'il meurt à moins d'une case d'une plante).
- **Effet :** pose `antiHealTimer = 5,0 s` sur la plante touchée (empêche `Aloe Docteur` et la régénération interne de la soigner) + petits dégâts acides.
- **Garde-fous anti-abus :**
  - Ne bloque jamais les tirs ni les boucliers.
  - Subit **`+40 %` de dégâts contre l'élément Feu** (`Bomba Brainrot`, `Piment Turbo`, `Maïs Popcorn`).
  - S'il est tué à distance (`> 1` case), son baril s'effondre sans toucher aucune plante.
- **Contre clair :** `Bomba Brainrot`, `Piment Turbo`, `Bambou Sniper`, `Oignon Pleureur`.
- **VFX & Anim :** clip `ZSpecialCast` + flipbook `FB_AcidSplash` déjà existant.

### 7. Zombie Frigo-Gel DJ (`FreezePlant`)
- **Déclencheur :** dès qu'une plante se trouve à `<= 2` cases devant lui (recharge `6,5 s`).
- **Effet :** s'arrête `0,8 s` pour souffler un cône glacé qui bloque la première plante devant lui pendant `2,5 s` (`stunTimer`).
- **Garde-fous anti-abus :**
  - La plante gagne ensuite **`4,0 s` d'immunité au gel** (impossible de la bloquer en continu avec 2 zombies).
  - Résiste au ralentissement de Gel, mais subit **`+50 %` de dégâts contre l'élément Feu**.
- **Contre clair :** `Bomba Brainrot`, `Piment Turbo`, `Maïs Popcorn`, `Citrouille Bunker`.
- **VFX & Anim :** clip `ZSpecialCast` + flipbook `FB_IceShatter` déjà existant.

### 8. Zombie Roller Slalom (`LaneSwitch`)
- **Déclencheur :** une seule fois, dès que ses PV tombent sous `70 %`.
- **Effet :** dérape en `0,45 s` vers une ligne voisine (`row - 1` ou `row + 1`) et continue son sprint.
- **Garde-fous anti-abus :**
  - **1 seul changement de ligne** par zombie.
  - Vérifie toujours `GameConfig.GRID.IsRowUnlocked(targetRow, unlockedTier)` pour ne jamais glisser dans une ligne verrouillée.
- **Contre clair :** `Ananas Bass` (3 lignes), `Lotus Cristal`, `Banane Glissade`, `Menthe Chill`.
- **VFX & Anim :** clip `Run` + inclinaison latérale fluide pendant `0,45 s` + traînée cyan/rose.

### 9. Zombie Ruche Drones (`MultiLaneSwarm`)
- **Déclencheur :** toutes les `7,0 s` (maximum **`2` lâchers** par zombie).
- **Effet :** lâche `3` petits mini-drones fragiles (1 sur sa ligne, 1 sur la ligne du haut, 1 sur la ligne du bas si ces lignes sont débloquées).
- **Garde-fous anti-abus :**
  - Plafond strict de **`6` mini-drones actifs simultanés** par parcelle (budget téléphone garanti).
  - Chaque mini-drone a très peu de PV (détruit en 1 seul coup d'`Ananas Bass`, `Maïs Popcorn` ou `Bomba Brainrot`) et ne donne qu'une mini-récompense fixe (pas de farm infini).
- **Contre clair :** `Ananas Bass` (nettoie 3 lignes d'un coup), `Maïs Popcorn`, `Bomba Brainrot`, `Bambou Sniper`.
- **VFX & Anim :** clip `ZSpecialCast` + `FB_GlitchPixel` orange au départ des drones.

### 10. Zombie Aspirateur Cash (`StealOrb`)
- **Déclencheur :** vérifié toutes les `0,30 s` ; si un orbe de BrainCash non collecté se trouve à `<= 1,5` case sur sa ligne.
- **Effet :** aspire l'orbe dans son sac (jusqu'à `3` orbes max) et gagne `+25 %` de vitesse pour tenter de filer.
- **Garde-fous anti-abus :**
  - Ne touche jamais au BrainCash déjà dans le portefeuille du joueur.
  - S'il est abattu, il relâche **100 % des pièces volées + un bonus de `+30 %`** sous forme d'orbe aimanté !
- **Contre clair :** `Trèfle Stonks`, `Orchidée Aimant` (aspirent les pièces avant lui), `Cactus TungTung`, `Menthe Chill`.
- **VFX & Anim :** clip `ZSpecialCast` bref + `FB_SparkleBubble` doré.

### 11. Zombie Disco Miroir (`ReflectShot` + `Equip_MirrorShield`)
- **Déclencheur :** passif tant que son panneau miroir (`shieldHp`, `isMetal = true`) est intact.
- **Effet :** renvoie `1` projectile droit simple sur `2` vers la première plante devant lui (à `35 %` des dégâts du tir).
- **Garde-fous anti-abus :**
  - Ne renvoie **jamais** les tirs en cloche (`Bomba Brainrot`), la mêlée (`Dionée Croqueuse`), les ondes (`Ananas Bass`, `Oignon Pleureur`), les zones continues (`Rafflésia Toxique`, `Lotus Cristal`), les tirs `Perforant` (`Bambou Sniper`) ni **`Orchidée Aimant`** (qui détruit son cadre métal).
- **Contre clair :** `Bomba Brainrot`, `Dionée Croqueuse`, `Ananas Bass`, `Orchidée Aimant`, `Bambou Sniper`.
- **VFX & Anim :** flash `FB_ShockRing` blanc-violet à chaque renvoi.

### 12. Zombie Tambour Hype (`HypeAura`)
- **Déclencheur :** recalculé toutes les `0,35 s` côté serveur sur les zombies alliés dans un rayon de `1,5` case (inclut les lignes voisines).
- **Effet :** donne `+25 %` vitesse de marche et `+20 %` vitesse de morsure aux alliés dans sa zone.
- **Garde-fous anti-abus :**
  - **Strictement non cumulable** : un zombie à portée de 2 Tambours reçoit exactement le même bonus (`+25 %`).
  - Ne s'applique pas à lui-même et disparaît immédiatement quand le Tambour meurt ou est étourdi.
- **Contre clair :** `Bambou Sniper` (cible prioritaire), `Lotus Cristal`, `Menthe Chill`, `Maïs Popcorn`.
- **VFX & Anim :** clip `ZSpecialCast` rythmé + anneau `VFXMesh_ShockRing` doré.

### 13. Zombie Fumée Ninja (`SmokeDodge`)
- **Déclencheur :** toutes les `8,0 s`, lâche son écran de fumée pendant `4,0 s` (rayon `1,5` case autour de lui).
- **Effet :** donne `40 %` de chance aux projectiles droits tirés de loin (`> 3` cases) de passer à côté des zombies dans le nuage.
- **Garde-fous anti-abus :**
  - **0 % d'esquive** contre les attaques à courte portée (`<= 3` cases), toutes les zones (`Bomba Brainrot`, `Rafflésia Toxique`, `Lotus Cristal`), les ondes (`Ananas Bass`, `Oignon Pleureur`) et la mêlée (`Dionée Croqueuse`).
  - Visuel volontairement léger et bas pour ne jamais cacher le jeu sur mobile.
- **Contre clair :** `Oignon Pleureur`, `Ananas Bass`, `Bomba Brainrot`, `Rafflésia Toxique`, `Dionée Croqueuse`.
- **VFX & Anim :** clip `ZSpecialCast` + léger halo violet `FB_GlitchPixel`.

### 14. Zombie Poupée Gigogne (`SplitOnDeath`)
- **Déclencheur :** au moment exact où ses PV atteignent `0`.
- **Effet :** sa coque s'ouvre et fait apparaître `2` petites poupées zombies rapides sur la même ligne (décalées de `-1,5` et `+1,5` stud).
- **Garde-fous anti-abus :**
  - Les `2` petites poupées n'ont **jamais** `SplitOnDeath` (pas de boucle infinie).
  - Elles subissent immédiatement les flaques/pièges déjà posés sur la case (`Lotus Cristal`, `Banane Glissade`, `Rafflésia Toxique`).
- **Contre clair :** `Bomba Brainrot`, `Maïs Popcorn`, `Rafflésia Toxique`, `Lotus Cristal`.
- **VFX & Anim :** `FB_CartoonImpact` + confettis dorés `FB_SparkleBubble`.

### 15. Zombie Titan Chantier (`DrillSlam` — Mini-Boss Intermédiaire)
- **Déclencheur :** toutes les `6,0 s` dès qu'une plante se trouve dans les `2` cases devant lui (ou en fin d'approche).
- **Effet :** s'arrête `1,0 s` (gyrophare orange qui clignote fort) puis martèle le sol pour infliger des dégâts de zone aux plantes sur les `2` cases devant lui.
- **Garde-fous anti-abus :**
  - N'étourdit **pas** toute la ligne (contrairement au Méga-Zombie Boss), pour garder son rôle distinct de Mini-Boss intermédiaire (Vagues `8`, `12`, `16+`).
  - Légère résistance (`-20 %`) aux tout petits tirs sans élément, mais vulnérable à `Acide`, `Lotus Cristal` (`+20 %` dégâts) et coups critiques `Brainrot`.
  - Donne une belle récompense BrainCash + `⚙️ Organes` + forte chance de Capsule Rare sans ouvrir le coffre géant réservé au Méga-Boss.
- **Contre clair :** duo `Noix GigaChad` / `Citrouille Bunker` + `Aloe Docteur` devant, et `Lotus Cristal` + `Champi Acide` / `Bambou Sniper` / `Dragonfruit Omega` derrière.
- **VFX & Anim :** clip `ZSlamDrill` + `VFXMesh_ShockRing` orange + `FB_CartoonImpact`.

---

## 4. Règles de Performance 20 Joueurs & Mobile (Obligatoires à l'Intégration)

1. **Cadence serveur légère :** toutes les auras et détections (`HypeAura`, `SmokeDodge`, `StealOrb`, `HealAlly`) s'exécutent toutes les `0,25–0,35 s`, jamais 60 fois par seconde.
2. **Zéro surcharge réseau :** tous les signaux d'animation et VFX passent par les `UnreliableRemoteEvent` déjà en place (`<= 95` studs, micro-batch `0,06 s`).
3. **Zéro nouveau `Highlight` :** plafond moteur respecté (`<= 5` `Highlight` max sur toute la carte) ; tous les statuts passent par les flipbooks/anneaux déjà présents dans `VFXManager.luau`.
4. **Capping des entités :** maximum `6` mini-drones actifs par parcelle (`Zombie Ruche Drones`) pour rester à **60 FPS** sur smartphone (`800×360`) avec 20 parcelles actives.
