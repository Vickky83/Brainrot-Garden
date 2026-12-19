# Plan d'Implémentation — `PLAN_07` : Cœur Addictif avant Playtest

> **Date :** 19/12/2026  
> **Base technique vérifiée :** `Jardin1212` `version 290` (non publiée — **Étape 1 ✅ FAIT `v290`** : `selene 0/0`, `stylua 0`, `91/91 opt=0 dbg=2`, `10/10` acceptation & `EconomySimulator` `0` échec, Playtests Studio PC & `800×360` `0` erreur Lua, Jury Visuel `3/3 PASS` `9,17/10`, Gate 1 & Gate 2 PASS).  
> **Référence principale :** [PLAN_07_COEUR_ADDICTIF_TDAH_PRE_PLAYTEST.md](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_07_COEUR_ADDICTIF_TDAH_PRE_PLAYTEST.md)  
> **Règle d'avancement :** On avance **1 étape à la fois**. On teste et on vérifie chaque étape sur PC et sur téléphone (`800×360`) avant de passer à la suivante.  
> **Règle visuelle :** Tous les nouveaux boutons et effets respectent notre habillage sombre *Garden Warfare* (zéro fond blanc) et la [Charte Juice Niveau 4](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (énergique mais toujours lisible et fluide à `60 FPS`).

---

## Résumé des 3 décisions verrouillées intégrées au plan

1. **Boutons visibles à l'écran (`1B`) :** **3 gros boutons** au début (*Labo*, *Boutique*, *Album & Bonus*), puis un **4e bouton (*Quêtes*)** qui apparaît après les 2 premières vagues. Le reste va dans le petit bouton *Plus*.
2. **Enchaîner les vagues (`2A`) :** Gros bouton vert **« Vague suivante (+10 % de pièces d'or) »** dès la fin d'une vague pour repartir en 1 clic quand tu veux (rien ne se lance tout seul si tu ouvres un menu).
3. **Surprise régulière (`3A`) :** Toutes les **3 minutes**, une **Pluie de pièces d'or** tombe **directement sur ton jardin pendant 15 secondes**, annoncée par un petit chrono joyeux en haut de l'écran.

---

## Vue d'ensemble de l'ordre de travail (`5` étapes)

```mermaid
flowchart LR
    E1["Étape 1<br/>Objectif visible, barres<br/>Coup de Jus 35% & +10%"] --> E2["Étape 2<br/>Combo ×3, boules 8–10s<br/>& Pluie d'or 3 min"]
    E2 --> E3["Étape 3<br/>3+1 boutons, Labo 1 clic<br/>& Album ombres ???"]
    E3 --> E4["Étape 4<br/>Calendrier 7j doux<br/>& 4 règles honnêtes"]
    E4 --> E5["Étape 5<br/>Voisins sympas<br/>Vitrine, J'aime, Arrosoir"]
    E5 --> PT["🎯 Playtest 5 inconnus<br/>(min. 2 sur téléphone)"]
```

---

## Étape 1 — Un objectif toujours visible, des barres presque pleines, Coup de Jus à `35 %` et gros bouton vert « Vague suivante (+10 %) » ✅ **FAIT (`v290`)**

### 1. Fichiers existants à modifier (`0` fichier à créer)
- [HudLayoutController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/HudLayoutController.luau) *(gère tout ce qui reste affiché en permanence sur ton écran)*
- [BossUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/BossUI.luau) et [VisualFXController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VisualFXController.luau) *(gèrent la barre de vie du Boss et les petits messages en haut de l'écran)*
- [CombatSimulation.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatSimulation.luau), [CombatTypes.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatTypes.luau) et [CombatRemoteHandlers.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatRemoteHandlers.luau) *(gèrent les vagues, la jauge du Coup de Jus et le bonus `+10 %`)*
- [GardenServer.server.luau](file:///c:/Users/steve/Desktop/Roblox/src/GardenServer.server.luau) et [ConfigEconomyAndRetention.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/ConfigEconomyAndRetention.luau) *(transmettent les infos à l'écran et rangent les réglages `35 %` et `+10 %`)*

### 2. Ce qui va changer concrètement à l'écran et dans le jeu
- **Carte d'objectif toujours affichée :** aujourd'hui, la petite bande d'objectif (`MiniCompass`) disparaît dès qu'un Boss ou un message arrive. Elle devient une **carte d'objectif permanente** en haut, avec une **barre de progression déjà avancée** et le cadeau exact (ex. : *« 4/5 ennemis battus → +60 pièces d'or ! »* ou la quête la plus proche d'être finie). La barre du Boss et les messages glissent automatiquement *en dessous* sans jamais la cacher.
- **Mini-barre sur le bouton Labo :** la tuile *Labo* à gauche affiche une petite barre presque pleine qui te montre tout de suite où tu en es pour ta prochaine greffe (morceaux d'atelier `⚙️` et pièces d'or).
- **Coup de Jus à `35 %` :** au début de chaque vague, le super-pouvoir démarre déjà rempli à **`35 %`** au lieu de `0 %` (si ta jauge était déjà plus haute, on garde le chiffre le plus haut).
- **Gros bouton vert « Vague suivante (+10 % de pièces d'or) » (`Décision 2A`) :** dès qu'une vague se termine, un gros bouton vert apparaît bien en évidence pour relancer en **1 clic** avec **`+10 %` de pièces d'or** sur cette vague. Si tu ouvres un menu (Labo, Boutique…), rien ne démarre tout seul.

### 3. Pièges à éviter (téléphone `800×360` et 20 joueurs)
- *Empilement en haut sur petit téléphone (`800×360`) :* garder la carte d'objectif fine (`~28–30 px` sur mobile) et pousser la barre du Boss juste dessous pour qu'elle ne cache ni l'objectif ni le jardin.
- *Placement du gros bouton vert :* ne jamais le coller sur le joystick de déplacement (bas-gauche), le bouton Saut (bas-droite) ni la barre des plantes, tout en gardant une zone confortable au doigt (`>= 44 px` de haut).
- *Anti-triche à 20 joueurs :* le `+10 %` et le départ à `35 %` sont calculés uniquement par le serveur (l'ordinateur central du jeu : impossible de cliquer 2 fois vite pour cumuler `+20 %`), et envoyés via les mises à jour rapides déjà existantes (zéro ralentissement en plus).

### 4. Comment on testera avant de passer à l'étape 2
- Vérification automatique du code (`selene`, l'outil qui repère les erreurs de code, à `0` erreur ; formatage propre avec `stylua` ; simulateur économique `EconomySimulator` sans échec).
- Partie test de 5 minutes dans Roblox Studio sur **PC et simulateur téléphone `800×360`** (y compris face à un Boss) : captures d'écran à l'appui pour vérifier que :
  1. la carte d'objectif ne disparaît jamais et ne touche aucun bouton,
  2. le Coup de Jus démarre bien à **`35 %`**,
  3. la barre du Labo avance correctement,
  4. le gros bouton vert relance la vague en moins de 3 secondes avec `+10 %` de pièces d'or (et ne lance rien tout seul si un menu est ouvert).

---

## Étape 2 — Petits cadeaux toutes les 5 à 15 secondes & Pluie de pièces d'or (`3 min` / `15 s`)

### 1. Fichiers à créer et à modifier
- **[CRÉER]** `src/server/MicroRewardService.luau` *(petit module serveur dédié qui compte le combo de 3 actions, fait apparaître les boules d'or/herbes près de la maison toutes les `8–10 s`, et gère le chrono de la Pluie de pièces d'or toutes les `3 min`)*
- [CombatSimulation.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatSimulation.luau) et [WeedRewardHandler.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WeedRewardHandler.luau) *(préviennent ce service à chaque zombie battu, boule d'or ramassée ou herbe arrachée, et font tomber les pièces sur le jardin)*
- [GardenServer.server.luau](file:///c:/Users/steve/Desktop/Roblox/src/GardenServer.server.luau) et [ConfigEconomyAndRetention.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/ConfigEconomyAndRetention.luau) *(démarrent le service et rangent les chiffres : `3` actions, `+5 pièces d'or`, `8–10 s`, `3 min` / `15 s`)*
- [HudLayoutController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/HudLayoutController.luau) *(ajoute le chrono joyeux en haut : « Pluie de pièces d'or dans 02:30 »)*
- [VisualFXController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VisualFXController.luau), [VFXCombatImpacts.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VFXCombatImpacts.luau) et [AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/AudioManager.luau) *(éclat doré + son joyeux du combo ×3 et petits effets de la Pluie d'or, dans le respect strict de la Charte Juice Niveau 4)*

### 2. Ce qui va changer concrètement à l'écran et dans le jeu
- **Combo rapide toutes les 3 actions :** à chaque 3e action (3 zombies battus, 3 herbes arrachées ou 3 boules d'or ramassées), un **éclat doré + son joyeux** apparaît et donne tout de suite **`+5 pièces d'or`**.
- **Zéro vide avant la Vague 1 et entre deux vagues :** toutes les **8 à 10 secondes**, une **petite boule d'or ou une herbe rigolote** apparaît juste près de ta maison pour qu'il se passe toujours quelque chose d'amusant.
- **Pluie de pièces d'or (`Décision 3A`) :** un petit chrono joyeux descend en haut (*« Pluie de pièces d'or dans 02:30 »*). À zéro, une **Pluie de pièces d'or** tombe **directement sur ton jardin pendant 15 secondes**, avec des pièces aimantées faciles à ramasser.

### 3. Pièges à éviter (téléphone `800×360` et 20 joueurs)
- *Trop d'objets en même temps sur 20 jardins :* limiter strictement à **max `10` pièces de pluie actives** et **max `2` herbes près de la maison** par jardin, avec nettoyage automatique si elles ne sont pas ramassées.
- *Fluidité téléphone & réseau (Charte Juice Niveau 4) :* les effets de la pluie passent par le canal léger (jamais de blocage sur les achats) et ne sont visibles qu'à moins de `95` pas du jardin ; en mode téléphone *Léger*, les particules sont réduites de moitié, zéro secousse caméra, zéro flash blanc, et le rebond du compteur reste `<= 1,26×`.
- *Zéro spam de fenêtres :* le `+5 pièces d'or` du combo s'affiche en petit chiffre doré qui saute au-dessus du jardin, jamais en grosse bannière qui bloque l'écran `800×360`.

### 4. Comment on testera avant de passer à l'étape 3
- Test chronométré de **2 minutes** (pendant une vague **et** en pause avant/entre les vagues) : vérifier qu'un petit cadeau (éclat + son + gain) arrive toutes les **5 à 15 secondes**.
- Vérifier que le chrono de **3 minutes** déclenche bien tout seul la **Pluie de pièces d'or** sur le jardin pendant exactement **15 secondes**, et qu'aucun effet ne reste collé à l'écran après la fin.
- Lancer le test de charge **20 jardins simultanés** (`CombatStressBenchmark`) pour vérifier que le serveur reste rapide (`< 5 ms` par image) et le téléphone `800×360` fluide (`~60 FPS`).

---

## Étape 3 — 3 gros boutons (+ *Quêtes* ensuite), Labo en 1 clic et Album d'ombres noires `???`

### 1. Fichiers existants à modifier (`0` nouveau gros système)
- [HudLayoutController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/HudLayoutController.luau) et [GardenClient.client.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/GardenClient.client.luau) *(mettent en place la **Décision 1B** : 3 gros boutons au début — **Labo**, **Boutique**, **Album & Bonus** — puis apparition du **4e bouton Quêtes** après les 2 premières vagues ; tout le reste dans le petit bouton **Plus**)*
- [CodexUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/CodexUI.luau) et [RetentionUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/RetentionUI.luau) *(remplacent les 7 onglets du Codex par **un seul Album simple d'ombres noires `???`** avec indices de 4 mots et paliers de cadeaux, accessible avec les Bonus depuis le bouton **Album & Bonus**)*
- [MachineUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/MachineUI.luau), [MachineUIDonorPopover.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/MachineUIDonorPopover.luau) et [MachineUIHelpers.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/MachineUIHelpers.luau) *(simplifient le **Labo sur un seul écran clair en 1 clic** et ajoutent le **voyant brillant** quand un mélange va débloquer une nouvelle ombre `???`)*
- [QuestService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/QuestService.luau), [CombatSimulation.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatSimulation.luau) et [ProfileStore.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/ProfileStore.luau) *(mémorisent les zombies rencontrés pour dévoiler leurs ombres `???` et versent les cadeaux de paliers d'ombres sans jamais casser les anciennes sauvegardes)*

### 2. Ce qui va changer concrètement à l'écran et dans le jeu
- **Écran épuré (`Décision 1B`) :** au tout début, seulement **3 gros boutons** (*Labo*, *Boutique*, *Album & Bonus*) + le petit bouton *Plus*. Après tes 2 premières vagues, le **4e gros bouton Quêtes** apparaît pour voir tes défis en 1 clic.
- **Album d'ombres noires `???` :** fini les 7 onglets compliqués. Tu vois sur un seul Album clair toutes les plantes, les recettes secrètes de plantes mélangées et les zombies. Ce que tu n'as pas encore découvert est en **ombre noire `???`** avec un **indice de 4 mots** (*« Achète en Boutique »*, *« Mélange au Labo »*, *« Apparaît Vague 3 »*) et une barre de palier presque pleine en haut (*« 4/5 ombres → +2 morceaux d'atelier (⚙️) ! »*).
- **Labo en 1 clic sur 1 seul écran :** tu choisis ta plante, tu cliques sur un **morceau d'atelier (`⚙️`)** sur le même écran (sans changer d'onglet), et c'est assemblé tout de suite avec l'animation 3D. Un **petit voyant brillant** s'allume dès qu'un mélange débloque une nouvelle ombre `???`.

### 3. Pièges à éviter (téléphone `800×360` et 20 joueurs)
- *4 gros boutons sur petit écran (`800×360`) :* 4 tuiles empilées en hauteur descendraient sur le joystick tactile. Solution : sur téléphone (`hauteur < 450 px`), dès que le bouton *Quêtes* arrive, les 4 boutons se rangent automatiquement en **petit carré `2×2`** en haut-gauche (`>= 44 px` par touche, zéro contact avec le joystick).
- *Labo sur 1 écran sans coupure :* garder le bouton vert `ASSEMBLER` et la croix `X` bien à l'intérieur du cadre métallique (`marge >= 12 px`), et garder le recyclage de cartes (réutiliser les mêmes cases en défilant) pour rester à `60 FPS` avec les 21 plantes.
- *Anciennes sauvegardes protégées :* les nouveaux champs (ombres de zombies vues, paliers réclamés) s'ajoutent en douceur dans `ProfileStore`, sans rien effacer.
- *Lisibilité sombre GW2 :* les ombres noires `???` ressortent nettement sur les cartes bleu-ardoise (contour discret + badge `???` doré, jamais de grand fond blanc).

### 4. Comment on testera avant de passer à l'étape 4
- Test sur profil tout neuf (PC + téléphone `800×360`) : vérifier qu'il n'y a bien que **3 gros boutons** (+ *Plus*) au départ, puis que le **4e bouton Quêtes** apparaît proprement après la Vague 2 sans rien cacher ni toucher le joystick.
- Test chronométré « nouvelle joueuse » : acheter une plante et assembler un morceau d'atelier au Labo en **moins de 10 secondes** sur un seul écran, voir le voyant brillant `???` s'allumer, puis vérifier que l'ombre se dévoile dans l'Album et fait monter la barre de palier.

---

## Étape 4 — Un retour quotidien doux (sans jamais punir) et un jeu 100 % honnête

### 1. Fichiers existants à modifier et vérifier (`0` fichier à créer)
- [QuestService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/QuestService.luau) *(corrige le calendrier 7 jours qui remet aujourd'hui le compteur au Jour 1 si on rate une journée)*
- [RetentionUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/RetentionUI.luau) et [GardenClient.client.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/GardenClient.client.luau) *(ajoutent le mot d'accueil chaleureux au retour et suppriment tout texte qui ferait pression)*
- **Vérification complète** de [ShopUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/ShopUI.luau), [ShopService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/ShopService.luau) et [ConfigEconomyAndRetention.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/ConfigEconomyAndRetention.luau) pour les 4 règles honnêtes *(vérifié en lecture seule : aujourd'hui il y a `0` achat en Robux dans tout le code)*.

### 2. Ce qui va changer concrètement à l'écran et dans le jeu
- **Calendrier en pause douce :** si tu prends le Jour 2 puis que tu reviens 3 jours (ou 10 jours) plus tard, le jeu te propose gentiment le **Jour 3** — **jamais** de retour punitif au Jour 1. Une fois le Jour 7 récupéré, une nouvelle semaine recommence simplement au Jour 1.
- **Message de retour sympa :** en revenant, un petit message doux et non bloquant s'affiche : *« Content de te revoir ! Ton Jour X et tes pièces d'or d'absence sont prêts. »*
- **Garantie 100 % honnête :** zéro coffre hasard en *Robux*, zéro bonus de force payant, zéro chrono bloquant de 20 minutes pour jouer, zéro phrase culpabilisante.

### 3. Pièges à éviter (téléphone `800×360` et 20 joueurs)
- *Anti-abus sur la réclamation :* garder le verrou serveur « 1 seul cadeau par journée réelle (date UTC) » posé *avant* de donner les pièces, pour qu'on ne puisse pas récupérer les 7 jours en 1 minute.
- *Reprise propre après le Jour 7 :* vérifier que le lendemain du Jour 7 repart bien au Jour 1.
- *Message doux sur téléphone :* pas de grosse fenêtre qui saute au visage à la connexion — juste un petit bandeau sympa qui ne couvre pas la carte d'objectif et ne se répète pas deux fois.

### 4. Comment on testera avant de passer à l'étape 5
- Test automatisé en Studio : simuler une joueuse qui a pris le **Jour 2** il y a **3 jours** avec un coffre d'absence → vérifier qu'elle reçoit bien le **Jour 3** (jamais le Jour 1), son coffre d'absence, et le message de bienvenue chaleureux.
- Inspection de tous les menus ouverts sur PC et téléphone `800×360` : confirmer les 4 règles honnêtes (0 Robux, 0 bonus payant, 0 chrono bloquant, 0 phrase culpabilisante).

---

## Étape 5 — Des voisins sympas : Vitrine sur le porche, `👍 J'aime`, arrosoir 1 clic et comparaison d'Album

### 1. Fichiers à créer et à modifier
- **[CRÉER]** `src/server/NeighborSocialService.luau` *(gère les **2 jardins d'exemples** en solo, la **Vitrine** de plante vedette sur chaque porche, le bouton **`👍 J'aime`** `+10 pièces d'or` chacun 1 fois/jour, l'**arrosoir 1 clic** `+20 pièces d'or` + tirs accélérés `1 min` pour le voisin, et les chiffres de comparaison d'Album)*
- **[CRÉER]** `src/client/modules/NeighborCompareUI.luau` *(petit panneau sombre GW2 clair pour comparer ton Album avec celui du voisin et cliquer confortablement sur `👍 J'aime` ou `💧 Arroser` sur téléphone)*
- [WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau) et [PlotManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/PlotManager.luau) *(ajoutent le socle **Vitrine** sur chaque porche et gèrent l'apparition/retrait propre des 2 jardins d'exemples)*
- [ProfileStore.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/ProfileStore.luau) *(sauvegarde les `👍 J'aime` donnés aujourd'hui, reçus, et la plante vedette choisie)*
- [CombatSimulation.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatSimulation.luau) et [CombatTypes.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/CombatTypes.luau) *(appliquent l'accélération des tirs pendant `1 minute` quand un voisin t'arrose)*
- [GardenServer.server.luau](file:///c:/Users/steve/Desktop/Roblox/src/GardenServer.server.luau), [GardenClient.client.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/GardenClient.client.luau) et [PlotDistanceCuller.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/PlotDistanceCuller.luau) *(connectent les actions voisins, affichent les remerciements au voisin, et mettent en pause les vitrines lointaines `> 90` pas)*

### 2. Ce qui va changer concrètement à l'écran et dans le jeu
- **Quartier vivant même en solo :** quand tu joues seule, **2 jardins d'exemples** apparaissent juste à côté du tien avec leur plante vedette et leur Album.
- **Vitrine sur le porche :** devant chaque maison, ta **plante vedette** (ta plante mélangée préférée) s'expose automatiquement en 3D avec son nom.
- **3 gestes faciles devant chaque maison voisine :**
  1. **`👍 J'aime`** → `+10 pièces d'or` pour toi et `+10 pièces d'or` pour le voisin (1 fois par jour).
  2. **`💧 Arroser en 1 clic`** → `+20 pièces d'or` pour toi, un petit effet d'eau sympa et **ses plantes tirent plus vite pendant 1 minute**.
  3. **`📖 Comparer l'Album`** → petit panneau côte à côte (*« Lui : 14/21 plantes • Toi : 16/21 »*).
- **Zéro vol, zéro casse :** impossible de planter, déplacer, récolter ou utiliser la pelle dans le jardin d'un voisin.

### 3. Pièges à éviter (téléphone `800×360` et 20 joueurs)
- *Confort au doigt sur téléphone (`800×360`) :* plutôt que d'empiler 3 petits boutons 3D flottants collés au même endroit (souvent ratés au doigt sur mobile), **1 seul bouton clair devant la Vitrine** ouvre directement le mini-panneau voisin contenant la **comparaison d'Album** et les 2 gros boutons tactiles (`👍 J'aime` et `💧 Arroser`, `>= 44 px`).
- *Serveur plein à 20 joueurs :* les 2 jardins d'exemples ne bloquent jamais la place d'un vrai joueur — ils s'effacent automatiquement dès que le serveur se remplit.
- *Anti-triche sociale :* le serveur vérifie la proximité devant le porche, interdit de s'auto-liker / s'auto-arroser sur sa propre maison, et verrouille la limite `1 fois/jour` (pour `👍 J'aime`) et le délai de recharge (pour l'arrosoir).
- *Fluidité de 20 vitrines :* les plantes en vitrine coupent leur animation au-delà de `90` pas (`0 Highlight`, `60 FPS` préservés).

### 4. Comment on testera avant de lancer le Playtest 5 inconnus
- **Test solo (PC + téléphone `800×360`) :** vérifier les 2 jardins d'exemples, la plante vedette en vitrine, `👍 J'aime` (`+10 pièces d'or` puis bloqué le même jour), `💧 Arroser` (`+20 pièces d'or` + effet d'eau + boost `1 min`), la comparaison d'Album, et l'impossibilité totale de modifier ou voler chez un voisin.
- **Test à 2 joueurs (serveur local Studio 2 joueurs) :** vérifier que chacun voit la plante vedette de l'autre, que le voisin reçoit bien ses `+10 pièces d'or` + message sur `👍 J'aime`, et son accélération de tirs `1 min` sur arrosage.
- **Feu vert final `PLAN_07` :** partie complète de **10 minutes** sur PC et téléphone `800×360` validant les **6 cases de la checklist** de `PLAN_07` + test de charge 20 jardins (`0` erreur) avant d'inviter les 5 testeurs inconnus.

---

## Checklist finale avant Playtest 5 inconnus (min. 2 sur téléphone)

- [x] **Étape 1 (`✅ FAIT v290`) :** Carte d'objectif toujours visible (même face à un Boss / sur téléphone), barres presque pleines, Coup de Jus `35 %` et bouton vert **« Vague suivante (+10 % de pièces d'or) »** (refonte mobile `800×360` + PC unifiée **Candidat A** validée `3/3 PASS` par le jury visuel, Gate 1 & Gate 2 PASS).
- [ ] **Étape 2 :** Bonus gratifiant toutes les `5–15 s` (combo ×3 + boules/herbes de pause) et **Pluie de pièces d'or** `3 min` / `15 s`.
- [ ] **Étape 3 :** `3` gros boutons au début (+ *Quêtes* ensuite), Labo en 1 clic sur 1 écran et Album d'ombres noires `???`.
- [ ] **Étape 4 :** Calendrier 7j sans punition + 4 règles éthiques vérifiées (0 Robux, 0 P2W, 0 chrono bloquant, 0 culpabilisation).
- [ ] **Étape 5 :** Voisins sympas (2 jardins d'exemples en solo, vitrine vedette, `👍 J'aime`, arrosoir 1 clic, comparaison Album, zéro vol/casse).
- [ ] **Partie complète 10 min** PC + téléphone `800×360`, `0` erreur Lua, `60 FPS` stables.
