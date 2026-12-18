# Audit Complet des 36 Références UI — *Garden Warfare 1 / 2 / Battle for Neighborville*

> **Rôle du document (Jalon M1) :** Étalon d'exigence visuelle, ergonomique et émotionnelle pour la refonte UI préparatoire isolée de **Brainrot Garden**.  
> **Règle absolue (R2) :** Ces 36 captures servent uniquement à calibrer le niveau de finition (lisibilité, hiérarchie, contraste, théâtralité, ergonomie `800×360` et desktop). **Interdiction totale** de copier les personnages, icônes, cadres, sons ou designs *Plants vs. Zombies*. Tout principe retenu est transposé dans l'univers **Brainrot Garden** (*jardin cartoon vivant, plantes monstres 6 organes, humour brainrot, récompenses juteuses, compatibilité Frutiger Aero*).

---

## 1. Synthèse des 9 Principes Transposés pour *Brainrot Garden*

Avant l'audit détaillé capture par capture, voici les **9 principes directeurs** tirés de l'observation des 36 écrans et alignés sur les contraintes `800×360` (tactile, pouces libres, zéro troncature, zéro fond blanc `#FFFFFF` éblouissant) :

| # | Principe GW1 / GW2 / BFN | Preuves visuelles clés | Transposition directe *Brainrot Garden* |
| :-: | :--- | :--- | :--- |
| **1** | **HUD en 4 coins + centre 100 % libre** | `gw1/02`, `gw1/04`, `gw2/01`, `bfn/02`, `bfn/04` | Pelouse `5×9` totalement dégagée au centre. Haut centre : `BrainCash`, `Vie Jardin`, `LANCER VAGUE`, `⚙️ Organes`, `Vague` + `Mini-Boussole` sur 1 ligne compacte. Coins bas-gauche/bas-droite réservés aux zones sûres hors `DynamicThumbstick` et `JumpButton` sur `800×360`. |
| **2** | **Nombres géants & zéro troncature** | `gw1/05`, `gw2/03`, `bfn/03`, `bfn/06` | `BrainCash`, `Vie X/5`, `Vague`, prix, cooldowns (`s`) et PV en typographie grasse contrastée (`GothamBlack` + contour sombre), `TextTruncate = None`, corps `>= 10–12 px` sur `800×360`. |
| **3** | **Redondance d'information (zéro couleur seule)** | `gw2/06`, `gw2/10`, `bfn/12` | Toute rareté combine **couleur + cadre/bordure + forme/gemme distincte + mot** (`Commun`, `Rare`, `Épique`, `Légendaire`, `Mythique`, `Brainrot`, `Hybride`). Tout élément combine **icône dédiée + pastille + couleur + mot** (`Feu`, `Gel`, `Acide`, `Brainrot`, `Neutre`). |
| **4** | **Master-Detail : liste claire + grand aperçu 3D** | `gw1/06`, `gw2/09`, `gw2/11`, `bfn/07`, `bfn/08`, `bfn/09` | **Labo, Codex, Boutique (détail) :** liste ou grille d'un côté, grand aperçu 3D / portrait haute netteté de l'autre avec **avant/après immédiat** des stats, synergies et effets. Aucun tableau dense. |
| **5** | **Cartes illustrées & silhouettes mystère `???`** | `gw1/07`, `gw1/08`, `gw1/09`, `gw2/07`, `bfn/12` | Portrait fort dans une cuve sombre encadrée, monnaies alignées en haut, progression fractionnée (`14/21`, `3/6 recettes`), silhouette `???` pour les éléments non découverts, verrouillage explicite (`🔒 Rebirth 1` ou coût). |
| **6** | **Récompenses théâtrales courtes et skippables** | `gw2/08`, `bfn/05` | Fond rayonnant (*sunburst*), grande carte/capsule, nom + rareté + catégorie bien lisibles, puis trajectoire aimantée vers la TopBar (pulse `<= 1.26×`). Toujours skippable en 1 tap. |
| **7** | **Une action principale évidente par écran** | `gw1/10`, `gw1/11`, `gw2/12` | Un CTA dominant vert jardin ou or chaud (`LANCER VAGUE`, `GREFFER / FUSER`, `ACHETER`, `RÉCLAMER`, `RÉESSAYER`), `6–7` choix max visibles sans regroupement. |
| **8** | **Tactile `800×360` & zéro troncature d'organes** | Contrainte mobile + leçons `bfn/03`, `gw2/09` | Zones tactiles `>= 44–48 px` espacées de `>= 6 px`, `X` et CTA strictement encastrés à l'intérieur du cadre (`>= 12 px`), libellés complets sur les 6 organes (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`). |
| **9** | **Zéro blanc éblouissant & bascule Frutiger Aero** | `gw2/06..11`, `bfn/07..12` | Surfaces ardoise/océan profondes (`#182533`–`#26384B`) bordées d'acier-menthe ou de verre aqua dépoli, garantissant un contraste fort sur pelouse lumineuse comme en menu sombre, avec tokens commutables *GW2 Premium* ↔ *Frutiger Aero*. |

---

## 2. Audit Individuel des 12 Références *Garden Warfare 1* (`gw1/`)

### `gw1/01-hud-vague-equipe.webp` — HUD Vague, Santé Jardin & Escouade
- **Ce qui marche :** Le bandeau supérieur centré `SALUD DEL JARDÍN` + barre segmentée `OLEADA 7` avec icône de crâne violet donne immédiatement la progression de vague sans encombrer le centre. En bas à gauche, le cœur rouge vif + chiffre géant `125` sur badge biseauté gris-bleu reste parfaitement lisible sur un sol poussiéreux.
- **Ce qui est daté / trop console :** La colonne complète de 4 coéquipiers avec barres de PV et scores en haut à gauche mange près de 18 % de la largeur sur un petit écran ; les labels `L1 / △ / R1` et la police étroite `Cañón de guisantes` sont calibrés pour une TV console, pas pour les pouces d'un mobile `800×360`.
- **Transposition Brainrot Garden :** Conserver la **barre de vague segmentée avec marqueur d'élite/boss** en haut centre et le duo **gros cœur illustré + chiffre gras** pour `Vie Jardin X/5`, tout en supprimant les listes d'escouade permanentes sur la vue parcelle solo.

### `gw1/02-hud-combat.jpg` — HUD Combat & Défi Secondaire
- **Ce qui marche :** Les 4 coins sont proprement occupés et le centre reste 100 % ouvert sur le champ de bataille. Le petit fanion bleu replié en haut à droite (`No Knockouts 0/1`) attire l'œil sur un objectif secondaire sans bloquer l'action. L'aura blanche radiale derrière la capacité prête en bas à droite signale instantanément l'état disponible.
- **Ce qui est daté / trop console :** Les cartes de capacités bas-droite portent des vignettes petites avec un texte blanc/contour fin (`2`, `1`) et des touches manette (`LB / Y / RB`) trop serrées pour du tactile. L'indicateur 3D `DEFEND` translucide se fond un peu dans le mur clair.
- **Transposition Brainrot Garden :** Transposer le **fanion latéral repliable** en haut à droite pour `WavePreviewCard` (aperçu prochaine vague) et l'**éclat radial derrière une carte/jauge prête** pour `Coup de Jus 100 %` et la sélection d'une plante.

### `gw1/03-hud-score-capacites.jpg` — HUD Score Duel, XP & Capacités
- **Ce qui marche :** La barre supérieure symétrique (camp gauche vert vs camp droit violet autour d'un compteur central `50`) est un modèle d'équilibre visuel immédiat. La barre XP jaune segmentée avec multiplicateur `x1.50` posée juste au-dessus du cœur crée un bloc d'état compact et lisible.
- **Ce qui est daté / trop console :** Les icônes de capacités carrées très saturées (`1 / 2 / Q`) manquent d'espace entre elles et le texte gris clair `Sun Pulse` sur fond métallique pale manque de contraste en extérieur.
- **Transposition Brainrot Garden :** Réutiliser le modèle de **score bipolaire symétrique autour d'une coupe centrale** pour la maquette future **Duel / Arène** et **Boss Mondial** (écran 10), et regrouper les jauges liées (ex. `Coup de Jus` + `BrainCash`) dans des blocs compacts à fort contraste.

### `gw1/04-hud-objectif.jpg` — HUD Objectif Flottant & Flux de Gains
- **Ce qui marche :** Le compteur d'urgence central (`LEAVING IN :44`) utilise un chiffre monumental qui se lit en 0,2 seconde. La liste des gains éphémères (`+10 Multi-vanquish`, `+5 Vanquished Zombie`) au-dessus de la santé montre le feedback positif sans popup bloquant.
- **Ce qui est daté / trop console :** Le gros titre blanc `4/4 Players in the Landing Zone` avec ombre portée simple flotte sans fond protecteur sur le ciel clair, réduisant sa netteté. Les marqueurs 3D flottants sont très nombreux.
- **Transposition Brainrot Garden :** Encapsuler toute notification de gain ou bannière d'événement (`Vague terminée`, `+80 $ Trésor`, `Coup de Jus prêt`) dans une **pilule sombre translucide bordée** (jamais de texte blanc nu sur ciel ou pelouse).

### `gw1/05-hud-vie-arme.jpg` — HUD Vie & Munitions Lisibles
- **Ce qui marche :** Démonstration parfaite de la hiérarchie typographique : `75` (PV) et `60` (munitions) dominent visuellement leurs blocs respectifs avec un contour épais et un cœur rouge/rose bien découpé, même au milieu d'une grosse explosion de fumée et de flammes.
- **Ce qui est daté / trop console :** Le bandeau d'escouade gauche reste chargé avec 4 avatars + micro + scores ; la zone bas-droite sépare inutilement les icônes d'action du libellé `Dark Energy` avec beaucoup de bordure perdue.
- **Transposition Brainrot Garden :** Appliquer cette **échelle de chiffres monumentale** aux prix sur les cartes de la Hotbar (`50 $`, `160 $`, `×0.65`) et aux compteurs `BrainCash` / `Vague`, pour rester 100 % lisible malgré les particules VFX de Niveau 4.

### `gw1/06-selection-personnage.jpg` — Sélection de Personnage / Atelier 3D
- **Ce qui marche :** Composition Master-Detail lumineuse : **liste verticale simple à gauche** (5 items, item actif surligné en **jaune-or vif** avec flèche latérale et badge d'action `GO!`), **modèle 3D vivant au centre** sur la vraie pelouse, et **panneau de progression/quêtes à droite** coiffé d'une **pancarte bois** chaleureuse. TopBar épurée (`Rang` à gauche, `Monnaie` à droite).
- **Ce qui est daté / trop console :** Le texte d'aide gris sur fond très sombre en bas à gauche est petit ; les raccourcis manette (`L1 / R1 / ▢ / ◯`) dispersés en bas ne conviennent pas au tactile mobile.
- **Transposition Brainrot Garden :** C'est une **référence fondatrice pour le Labo 3D (`04_labo`), le Codex (`05_codex`) et la charte GW2 Moderne** : liste neutre ardoise + item sélectionné **jaune-or `#FFD859`** + **pancarte bois** pour le nom de plante/recette + scène 3D vivante au centre.

### `gw1/07-boutique-packs.jpg` — Boutique Carrousel & Mystère `?`
- **Ce qui marche :** Le cadre métallique à onglets supérieurs (`Leaderboard | Sticker Shop | Cool Stats`), la pile de paquets en perspective qui met en valeur le pack actif au centre, la **silhouette mystère avec gros `?` lumineux** sur fond bleu et la zone de description dédiée juste en dessous du nom + prix sont immédiatement compréhensibles.
- **Ce qui est daté / trop console :** Les onglets texte manquent d'icônes, le carrousel horizontal à chevauchement oblige à défiler un par un (lent pour 21 plantes sur mobile) et les boutons d'action sont de minuscules légendes manette (`A / Y / LB / RB`) au lieu de vrais boutons cliquables.
- **Transposition Brainrot Garden :** Reprendre le **cadre métallique riveté à onglets nets**, l'alignement **TopBar monnaies + timer** (`Stock Tournant 180 s`), et la **carte mystère `?`** pour les recettes secrètes / plantes non débloquées, mais remplacer le carrousel lent par une **grille tactile de cartes + fiche détail ou CTA direct**.

### `gw1/08-boutique-pack-selection.jpg` — Boutique Comparaison Visuelle de Packs
- **Ce qui marche :** Le contraste chromatique entre les offres (vert, orange, blanc-glace, noir-or, mystère cyan) permet d'identifier le palier/rareté au premier coup d'œil avant même de lire le texte. Le pack sélectionné est clairement agrandi (+15 % environ) par rapport aux voisins.
- **Ce qui est daté / trop console :** Le texte descriptif centré sur 2 lignes en bas est trop petit pour du `800×360` et la palette blanche du pack central deviendrait aveuglante si on l'utilisait en grand fond de panneau.
- **Transposition Brainrot Garden :** Utiliser le **grossissement d'échelle + lueur de sélection** pour la carte active en Boutique et Hotbar, et utiliser des **fonds de cartes sombres teintés par rareté** (jamais de grand fond blanc).

### `gw1/09-boutique-cartes.jpg` — Ouverture de Cartes & Raretés Encadrées
- **Ce qui marche :** Présentation immédiate de la carte gagnée au centre (agrandie, bordure épaisse colorée selon la rareté, nom calligraphié en bandeau bois/étiquette en bas) entourée des autres cartes tirées. Le portrait occupe 80 % de la carte.
- **Ce qui est daté / trop console :** Les polices stylisées condensées (`Feathered Horns`, `Skip Challenge Star`) deviennent difficiles à déchiffrer en petite taille, et les icônes de rareté minuscules dans le coin sont peu visibles.
- **Transposition Brainrot Garden :** Alimenter directement l'écran **Récompenses (`07_recompenses`)** et le **Coffre Boss (`1 parmi 3`)** : grande carte centrale à portrait géant, bordure épaisse + badge géométrique de rareté, titre net en `GothamBlack` lisible sur `800×360`.

### `gw1/10-menu-principal.jpg` — Menu Principal Diégétique & Panneau Jardin
- **Ce qui marche :** Le menu tient en **7 boutons clairs à gauche**, avec l'élément actif en **jaune-or éclatant** et un **badge `OPEN ME!` vif** qui attire l'œil sur une opportunité (Boutique/Bonus). Le grand panneau d'affichage en bois à droite ancre l'UI dans un jardin vivant (ciel bleu, herbe, flamant rose) sans écran noir mort.
- **Ce qui est daté / trop console :** L'encadré d'explication en bas à gauche a une police condensée sombre peu lisible ; sur `800×360`, un panneau décoratif aussi large laisserait trop peu de hauteur tactile pour 7 gros boutons.
- **Transposition Brainrot Garden :** Inspirer le **tiroir `☰ Menu`**, le **badge d'alerte/notification (`Labo Prêt`, `Bonus !`)** sur les boutons latéraux, et la **pancarte bois** comme élément signature de titre ou d'info rapide (`SeedInfoCard`).

### `gw1/11-menu-modes.webp` — Menu Modes & État Actif
- **Ce qui marche :** Confirme la lisibilité exemplaire de la règle **« ardoise mat neutre + jaune-or pour l'actif »** : le bouton `Multiplayer` saute littéralement aux yeux face aux 6 autres boutons ardoise homogènes.
- **Ce qui est daté / trop console :** Trop de texte technique en bas à gauche (jusqu'à un identifiant brut `GLOBAL-MATCHMAKING-ENABLED`), et absence d'icônes à côté des libellés qui ralentit le repérage visuel sur mobile.
- **Transposition Brainrot Garden :** Appliquer strictement la hiérarchie **3 rôles chromatiques max** (`Ardoise #33495F` neutre, `Jaune-Or #FFD859` actif, `Vert Jardin #49C652` CTA) et ajouter une **icône Cartoon NB3 devant chaque entrée** de menu/onglet.

### `gw1/12-menu-matchmaking.jpg` — Modale Centrée & Sélecteur Visuel
- **Ce qui marche :** Modale compacte encadrée d'acier brossé sur fond de jardin flouté/vivant, avec une **vignette illustrée centrale encadrée d'or**, deux grosses **flèches latérales dorées**, 2 boutons d'action nets et un bloc texte concis.
- **Ce qui est daté / trop console :** La description en 4 lignes serrées est trop longue pour un joueur mobile ; pas de bouton `X` visible en haut à droite (navigation console).
- **Transposition Brainrot Garden :** Gabarit idéal pour les **modales compactes** (`GameOverUI`, `BossChestPanel`, `Coffre de Ligue`) en y intégrant obligatoirement un **bouton `X` rouge encastré** dans le coin supérieur droit (`marge >= 12 px`) et en réduisant le texte à 1–2 lignes percutantes.

---

## 3. Audit Individuel des 12 Références *Garden Warfare 2* (`gw2/`)

### `gw2/01-hud-combat.jpg` — HUD Combat GW2 Modernisé
- **Ce qui marche :** La finition des plaques métalliques inclinées avec **rivets d'acier et petites vrilles/feuilles vertes aux coins** donne un style *jardin technologique cartoon* unique et ultra propre. La barre XP + cœur en bas gauche et les 3 cartes capacités en bas droite forment deux îlots équilibrés qui laissent 85 % de l'écran libre.
- **Ce qui est daté / trop console :** Le bloc bas-droite reste conçu pour gâchettes (`L1 / △ / R1`) et le petit badge joueur en haut gauche est superflu en solo.
- **Transposition Brainrot Garden :** **Référence visuelle mère de la direction « GW2 Moderne 2026 »** : adopter les **plaques acier-menthe rivetées** accompagnées de **petites feuilles organiques aux coins**, tout en agrandissant les cibles tactiles (`>= 48 px`) pour le pouce mobile.

### `gw2/02-hud-objectif.webp` — HUD Objectif & Compacité
- **Ce qui marche :** Le contraste entre les panneaux gris-acier biseautés et l'environnement neigeux très lumineux (quasi blanc) prouve l'efficacité d'une bordure sombre + plaque ardoise/acier : rien ne disparaît sur fond clair. Le marqueur `CAPTURAR ▸` en bord droit est ultra léger.
- **Ce qui est daté / trop console :** Le texte `TIEMPO RESTANTE` sous la barre verte est tout petit sans fond propre ; la barre de munitions bas-droite (`Supresores Z-11`) prend beaucoup de largeur pour peu d'info.
- **Transposition Brainrot Garden :** Prouve que notre **contour sombre `#121E2A` + plaque ardoise `#203042`** reste lisible même sur un thème lumineux **Frutiger Aero** ou sous des éclats VFX intenses.

### `gw2/03-hud-vague.jpg` — HUD Duel, Killfeed & Prompt Contextuel
- **Ce qui marche :** Le prompt contextuel radial en plein milieu (`(B) REVIVE` avec anneau de progression doré) est ultra lisible quand le joueur interagit avec une cible précise. La barre de score en haut centre (`0` vs `1` avec icônes de camps) est compacte et lisible.
- **Ce qui est daté / trop console :** Le killfeed texte en haut à droite (`4` lignes superposées) et la superposition de marqueurs 3D polluent la lecture sur petit écran.
- **Transposition Brainrot Garden :** Transposer l'**anneau circulaire doré de maintien** pour l'arrachage d'herbes criardes (`holdDuration`) et l'inspection contextuelle d'une plante (`PlantInspectCard`), tout en bannissant le killfeed textuel multi-lignes.

### `gw2/04-hud-capacites.jpg` — HUD Capacités & Compteur d'Objectif
- **Ce qui marche :** Excellente lisibilité des **3 cartes de capacités illustrées** avec codes couleurs distincts (jaune, cyan, orange) et du petit compteur d'objectif `Tombs Destroyed 2/3` en haut à droite sur drapeau bleu incliné.
- **Ce qui est daté / trop console :** Les cartes sont un peu serrées horizontalement et le libellé blanc `OBJECTIVE` dans le décor 3D a besoin d'un badge plus marqué.
- **Transposition Brainrot Garden :** Utiliser des **cartes carrées illustrées et contrastées** pour les outils (`Arrosoir`, `Engrais`, `Inspecter`, `Pelle`) et les plantes en Hotbar, ainsi qu'un **badge de suivi d'étape compact** (`2/3`) pour le Tutoriel (`MiniCompass`) et les Quêtes.

### `gw2/05-hud-equipe.webp` — HUD Vague Boss / Tombe & Progression
- **Ce qui marche :** La barre violette `TOMBSTONE HEALTH` + `WAVE 5` avec icônes de têtes vertes alignées montre en un regard à la fois les PV de l'objectif/boss et l'avancée de la vague. Les chiffres de dégâts pop (`6`, `2`, `2`) et les pièces/orbes dorés au sol attirent naturellement l'œil.
- **Ce qui est daté / trop console :** La colonne de 4 alliés à gauche mange beaucoup d'espace et la police `Swap Character` est minuscule.
- **Transposition Brainrot Garden :** Inspirateur direct de **`BossBarFrame`** (barre de PV Boss dédiée juste sous la TopBar, contrastée en violet/rouge avec icône Boss) et du suivi visuel des vagues.

### `gw2/06-boutique-stickers.jpg` — Collection de Stickers & Silhouette Mystère `4/5`
- **Ce qui marche :** **Chef-d'œuvre d'ergonomie collection :** à gauche, un **grand portrait vertical dans un cadre incliné avec silhouette blanche partielle (`4/5`)** sur fond bleu ; au centre/droite, la rangée de cartes tirées montrant **plusieurs codes visuels de rareté** (cadre bleu à circuit = *Superraro*, cadre rouge brique = *Raro*, cadre blanc dentelé = *Común*, badge quantité `×5` en étoile dorée). En haut, **toutes les monnaies alignées** sur une barre unique propre.
- **Ce qui est daté / trop console :** Le chevauchement des cartes en éventail masque 70 % de l'illustration des cartes arrière ; les boutons `Continuar / Atrás` en bas sont minuscules.
- **Transposition Brainrot Garden :** Référence n°1 pour **la redondance des raretés** (chaque rareté a sa propre **géométrie de cadre + couleur + mot**), l'**alignement des ressources en TopBar** et la **silhouette mystère à progression fractionnée** dans le Codex (`Recettes ???`, `Fragments ADN 3/4`, `Fragments Capsule 4/5`).

### `gw2/07-boutique-packs.webp` — Vitrine Boutique Encadrée & Monnaies
- **Ce qui marche :** La barre supérieure unifiée regroupe proprement rang, étoiles arc-en-ciel `50/50`, étoiles or `170/200`, pièces `45.456` et chrono `Próxima ronda :30`. Le cadre intérieur sombre `#1C2B3A` fait ressortir les visuels colorés sans aucune fatigue visuelle.
- **Ce qui est daté / trop console :** Les flèches de carrousel sur les côtés impliquent une navigation lente une page à la fois et la description en bas est trop petite sur téléphone.
- **Transposition Brainrot Garden :** Adopter la **barre supérieure multi-ressources alignée** (`BrainCash $`, `Organes ⚙️`, `Vies`, `Vague` / `Stock 180 s`) et le **fond intérieur ardoise profond `#1C2B3A`** pour faire « popper » les portraits colorés des 21 plantes.

### `gw2/08-recompense-sticker.webp` — Écran Récompense Sticker & Mystère
- **Ce qui marche :** Mise en scène limpide en 2 zones : **carte révélée à gauche** (grande taille, bordure dorée, étiquette `Peashooter ?????`, badge `Sticker 4/5`) et **tas de cartes à droite** dans un grand plateau ardoise sombre aéré, sans texte parasite.
- **Ce qui est daté / trop console :** Le côté droit contient beaucoup de vide gris inutile quand il n'y a qu'une pile de cartes, et aucun gros bouton tactile `RÉCLAMER / CONTINUER` n'apparaît à l'écran.
- **Transposition Brainrot Garden :** Pour l'écran **Récompenses (`07_recompenses`)**, centrer la **grande carte/capsule révélée sur fond *sunburst***, afficher la jauge/progression en dessous et proposer un **gros CTA tactile `RÉCLAMER` + tap partout pour passer**.

### `gw2/09-personnalisation.jpg` — Atelier de Personnalisation (Cabine 3D)
- **Ce qui marche :** **Structure exacte du Labo d'Organes 3D :** à gauche, 2 colonnes simples (colonne 1 = catégories/organes `Hats`, `Accessories`, etc. avec icône + nom + badge `New!` rouge ; colonne 2 = pièces disponibles avec vignette) ; à droite, **grand modèle 3D vivant** dans un décor fun et éclairé. On voit immédiatement ce qu'on greffe sur le modèle.
- **Ce qui est daté / trop console :** Les libellés blancs sous les vignettes sombres (`Facial Hair`, `Projecto Brainz`) sont très petits et peu lisibles ; la liste à 2 colonnes serait trop serrée si on y mettait un tableau de chiffres.
- **Transposition Brainrot Garden :** **Modèle direct de `04_labo` (`MachineUI`)** : les **6 organes** (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`) d'un côté, le **modèle 3D éclaté au centre/droite** sur socle holo, et un **pop-over donneur avec avant/après clair** pour éviter les micro-textes.

### `gw2/10-personnalisation-carte.jpg` — Fiche Détail & Sélecteur de Variantes
- **Ce qui marche :** Triangulation visuelle parfaite : **bande de sélection verticale à gauche**, **modèle 3D majestueux au centre** sur tapis/socle contrasté, et **colonne d'identité à droite** (grand titre flèche ardoise `Marigold`, barre de niveau, description courte, 3 vignettes de capacités en bas).
- **Ce qui est daté / trop console :** La colonne verticale de vignettes à gauche est sombre/peu contrastée pour les items non sélectionnés ; les 3 petits boutons texte en bas (`Customization`, `Quest Info`, `Back`) manquent de hiérarchie.
- **Transposition Brainrot Garden :** **Référence maîtresse pour la fiche détail du Codex (`05_codex`) et du Labo (`04_labo`)** : portrait/modèle 3D central sur socle, panneau nom + rareté + rôle + description concise à droite, et 3–4 vignettes de synergies/traits/stats en bas.

### `gw2/11-personnalisation-details.jpg` — Variantes Verrouillées `?` & Progression
- **Ce qui marche :** Les emplacements non débloqués utilisent des **tuiles sombres sobres avec gros `?` net**, tandis que les variantes possédées s'illuminent et peuvent afficher un indicateur d'état (sablier/verrou). La séparation nette entre variantes connues et inconnues donne immédiatement envie de collectionner.
- **Transposition Brainrot Garden :**
- **Ce qui est daté / trop console :** Pas d'indication de la condition de déblocage sur le `?` (il faut cliquer pour savoir comment l'obtenir), et texte descriptif trop fin à droite.
- **Transposition Brainrot Garden :** Dans **Boutique (`03_boutique`)** et **Codex (`05_codex`)**, combiner la **tuile mystère `?` sombre** avec une **condition courte explicite** (`🔒 650 $`, `🔒 Rebirth 1`, `🔒 Fusion ???`) directement lisible.

### `gw2/12-menu-options-hub.webp` — Menu Hub Plage & Pancartes Bois
- **Ce qui marche :** Mélange très réussi de **bois chaleureux** (pancartes suspendues en haut pour `Player` et `7000` monnaies), de **pierre/ardoise gravée** à gauche avec icônes devant chaque option (`Jugar`, `Multijugador`, `Personajes`, `Tienda`), et de **panneau d'actu/événement à droite**. Le bouton `OPCIONES` est immédiatement identifiable grâce à son gros engrenage.
- **Ce qui est daté / trop console :** Trop de styles hétérogènes mélangés (pierre tombale, bois plage, bouée, panneau toit) qui créeraient du bruit sur un petit écran `800×360`.
- **Transposition Brainrot Garden :** Retenir l'idée des **icônes claires devant chaque ligne de menu** (notre `☰ Menu`), la **pancarte bois** uniquement pour les en-têtes/étiquettes jardin (`SeedInfoCard` / titres d'événements), et un **gros engrenage net** pour le bouton Paramètres (`08_parametres`).

---

## 4. Audit Individuel des 12 Références *Battle for Neighborville* (`bfn/`)

### `bfn/01-carte.jpg` — Carte Tactique & Légende par Icônes
- **Ce qui marche :** Palette bleu-marine profonde très reposante et premium (`#14273D`), barre de navigation supérieure ultra nette avec **onglet actif souligné en jaune-or** (`TOWN CENTER`, `MAP`), et légende à gauche avec **icônes colorées immédiatement distinctes** + compteurs `29/57`, `1/27`, `0/10`.
- **Ce qui est daté / trop console :** La carte regorge de dizaines de petites icônes trop rapprochées pour un doigt mobile, et les raccourcis clavier (`Q / E / Z / X / R / G`) saturent les en-têtes.
- **Transposition Brainrot Garden :** Adopter la **barre d'onglets plate sur fond marine profond avec soulignement jaune-or actif** (idéale pour les 7 onglets du Codex et les 3 onglets du Labo) et les **compteurs fractionnés par icône** (`21/21 Plantes`, `6/6 Recettes`, `10/10 Herbes`, `0/3 · 0/4` WeedZone).

### `bfn/02-hud-combat.webp` — HUD Combat BFN Épuré & Barre de Boss
- **Ce qui marche :** **Le HUD le plus léger et moderne des 36 captures.** En haut centre : **barre de Boss rouge-acier nette** (`Baron von Bats`) qui ne cache rien. En bas gauche : cœur + gros nombre `118` + barre segmentée compacte, avec flux de récompenses (`+15 Coins Collected`, `+5 XP`) juste au-dessus. En bas droite : **3 cercles de capacités ultra propres et colorés** + bouton engrenage compact.
- **Ce qui est daté / trop console :** Touches manette `L / X / R` collées sous les cercles ; le nom `Baron von Bats` est un peu petit sur une capture réduite.
- **Transposition Brainrot Garden :** **Modèle exact de `BossBarFrame`** (barre PV Boss en haut centre sous TopBar) et preuve qu'on peut afficher **beaucoup de feedback (`Coins`, `XP`, `Boss`, `3 capacités`) en occupant moins de 12 % de l'écran** sur mobile `800×360`.

### `bfn/03-hud-capacites.jpg` — HUD Cooldowns Ronds Chiffrés
- **Ce qui marche :** **Lisibilité absolue des cooldowns :** les compétences en recharge passent en cercle sombre avec un **chiffre géant centré (`6`, `15`, `15`)** impossible à rater même en plein chaos visuel, tandis que la capacité prête reste lumineuse en magenta vif. Barre d'objectif supérieure (`11%`, `3:58`) mince et propre.
- **Ce qui est daté / trop console :** Absence de bordure externe épaisse autour de la barre de PV rouge bas-gauche sur sol ocre, et micro-texte d'info au-dessus.
- **Transposition Brainrot Garden :** Appliquer cette **règle d'or du cooldown** sur les cartes de la **Hotbar (`02_barre_plantes`)** et sur **Coup de Jus (`01_hud_combat`)** : voile sombre semi-opaque + **gros chiffre de secondes centré** (`4s`, `12s`) impossible à confondre avec le prix.

### `bfn/04-hud-objectifs.png` — HUD Marqueurs & Timer Central
- **Ce qui marche :** Les marqueurs d'interaction/direction (`The Library`, `Interact ▸`, `Dining Hall ▸`) utilisent de simples chevrons cyan + texte court net, guidant le joueur dans l'espace 3D sans flèche géante envahissante.
- **Ce qui est daté / trop console :** Le contraste des plaques métalliques classiques de ce screen est plus proche de GW2 que de BFN ; certains labels sans fond sombre se confondent avec les pierres grises.
- **Transposition Brainrot Garden :** Alimenter **`MiniCompass`** et le **Tutoriel (`09_tutoriel`)** : un indicateur directionnel simple, court et contrasté sur fond pilule sombre pour guider vers `Labo`, `Parcelle` ou `Zone d'Herbes` sans masquer la pelouse.

### `bfn/05-reward-o-tron.webp` — Machine à Récompenses Diégétique
- **Ce qui marche :** La machine à capsules colorées (`Reward-O-Tron 9000`) avec dôme transparent, bulles colorées et bouton rouge lumineux crée une **anticipation tactile irrésistible**. Le HUD de combat reste minimaliste pendant l'exploration du hub.
- **Ce qui est daté / trop console :** Le gros titre en 3D flotte au-dessus de la machine sans carte explicative ; le joueur ne sait pas le coût ou le taux avant d'interagir.
- **Transposition Brainrot Garden :** Inspiration esthétique directe pour les **Capsules Rares**, les **orbes/bulles brillantes Frutiger Aero** (`07_recompenses`, `10_ecrans_futurs`) et la mise en scène 3D joyeuse du **Labo / Distributeur de Récompenses**.

### `bfn/06-hud-niveau.jpg` — HUD Objectif Latéral & Contraste Nocturne
- **Ce qui marche :** En environnement très sombre (nuit), les cercles de capacités bas-droite avec icônes blanches et contour lumineux restent 100 % identifiables. Le compteur de quête latéral droite (`3/20` avec petite flèche icône) se fait oublier quand on combat tout en restant lisible d'un coup d'œil.
- **Ce qui est daté / trop console :** La police du défi à droite (`Vanquish Multiple Enemies... 3/20`) manque de carte de fond et deviendrait illisible à `800×360` si le décor derrière était texturé.
- **Transposition Brainrot Garden :** Confirme l'obligation de poser **toute carte latérale (`WavePreviewCard`, `MiniCompass`, `PlantInspectCard`) sur un panneau ardoise/verre opaque à 88–92 %** avec texte synthétique court (`3–5` mots max par ligne).

### `bfn/07-selection-personnage-plante.jpg` — Sélection Plante Master-Detail Moderne
- **Ce qui marche :** **Étalon maître absolu pour nos écrans Master-Detail (`03_boutique`, `04_labo`, `05_codex`) !** À gauche (35 %), panneau vertical mat avec titre, niveau, barre XP, liste d'améliorations à icônes nettes. À droite (65 %), **portrait géant sur fond sombre à lignes néon** qui fait exploser le personnage. En bas, **bande horizontale de portraits** regroupés par rôle (`ATTACK`, `DEFEND`, `SUPPORT`), avec **carte active agrandie, inclinée et encadrée d'or**, et carte verrouillée en **silhouette noire + gros cadenas blanc**.
- **Ce qui est daté / trop console :** Les onglets `L / R` et le bandeau de touches en bas (`A / Y / - / L / X`) sont purement console ; la bande de portraits inférieure de BFN serait trop petite si on ne l'adaptait pas aux doigts sur `800×360`.
- **Transposition Brainrot Garden :** Transposer l'**asymétrie 35 % infos / 65 % héros**, le **fond sombre profond à rayons dynamiques** pour faire ressortir nos plantes colorées, la **sélection par cadre or + légère surélévation/inclinaison**, le **cadenas blanc sur silhouette sombre** et le **regroupement par rôles** (`FERME`, `TIREUR`, `TANK`, `SUPPORT`, `RAPID`, `AURA`).

### `bfn/08-selection-personnage-citron.jpg` — Sélection Défense & Badge Rôle
- **Ce qui marche :** Montre l'efficacité du **badge d'état/nouveauté doré `!`** dans le coin supérieur droit des portraits, ainsi que la ligne de soulignement épaisse jaune-or qui passe sous le groupe `DEFEND` actif dans la bande inférieure.
- **Ce qui est daté / trop console :** Même limite de taille des vignettes si portées brutes sur mobile sans scroll horizontal ou pagination.
- **Transposition Brainrot Garden :** Utiliser le **soulignement épais jaune-or sous le filtre de rôle/catégorie actif** (`Tout`, `Graines`, `Hybrides`, `Outils` dans la Hotbar ; `Plantes`, `Zombies`, `Herbes`, `Synergies`, `Recettes`, `Gènes`, `Thèmes` dans le Codex) et le **badge `!` or** pour signaler les nouveautés débloquées.

### `bfn/09-selection-personnage-zombie.webp` — Sélection Zombie & Gros CTA Or
- **Ce qui marche :** Le **gros bouton CTA jaune-or `ADD UPGRADES`** en plein milieu de la colonne gauche contraste magnifiquement sur le panneau violet sombre. Le portrait Zombie à droite avec fond néon cyan-magenta prouve que les zombies ressortent tout aussi bien sur ce fond sombre.
- **Ce qui est daté / trop console :** Les textes secondaires (`747 XP to Next Level`, `No Upgrades Equipped`) deviennent trop discrets ; le violet foncé du panneau gauche doit garder une luminosité contrôlée pour les daltoniens.
- **Transposition Brainrot Garden :** Utiliser cette exacte **composition colonne info + gros CTA Or/Vert + grand portrait Zombie/Boss à droite** pour les fiches **Zombies du Codex (`05_codex`)**, le **Game Over pédagogique (`06_game_over`)** (tueur affiché vs contre conseillé) et le **Concours Hybride / Boss Mondial (`10_ecrans_futurs`)**.

### `bfn/10-selection-personnage-sportif.jpg` — Sélection Localisée & Lisibilité FR
- **Ce qui marche :** Capture en français (`Choix du personnage`, `AMÉLIORATIONS`, `ATTAQUE | DÉFENSE | SOUTIEN`) : prouve que **les libellés français sont souvent plus longs que l'anglais** (`Améliorations` vs `Upgrades`, `Détails du personnage` vs `Details`) et imposent des conteneurs plus larges et des labels courts soignés.
- **Ce qui est daté / trop console :** En bas, les textes longs en français se tassent les uns contre les autres ; sur `800×360`, ces libellés seraient illisibles.
- **Transposition Brainrot Garden :** Imposer une **règle stricte de libellés français courts, jamais tronqués** (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`, `Labo`, `Shop`, `Bonus`, `Lancer Vague`, `Greffer`, `Fuser`), vérifiée sur la largeur `800×360`.

### `bfn/11-selection-personnage-chomper.jpg` — Sélection Action & Contraste Couleur Complémentaire
- **Ce qui marche :** Le vert lime + violet de la plante carnivore ressort avec une puissance folle devant le fond bleu nuit + traits néon, grâce aux **couleurs franches et bords nets**. La notification `1 New` juste au-dessus du bouton aide à guider le joueur sans popup.
- **Ce qui est daté / trop console :** Le badge `1 New` flottant en bas à gauche est minuscule.
- **Transposition Brainrot Garden :** Inspirer la palette de contraste pour nos plantes saturées (`ChampiAcide`, `DioneeCroqueuse`, `DragonfruitOmega`) et les **badges numériques de notification (`1`, `3`, `NEW`)** ancrés directement dans le coin supérieur droit des boutons `Labo`, `Bonus` et `Codex`.

### `bfn/12-boutique-legendaire.jpg` — Boutique Rux / Vitrine Rare & Légendaire
- **Ce qui marche :** **Modèle absolu de notre onglet `Stock Tournant` (`03_boutique`) !** Cinq grandes cartes verticales côte à côte sur fond sombre propre : la **première carte (Légendaire/Mythique)** est encadrée d'un **or épais avec fond rayonnant (*sunburst*)**, les suivantes ont des fonds colorés distincts selon leur palier (violet épique, turquoise rare). Chaque carte affiche en haut son **compte à rebours (`1w 0d`, `14h 28m`)**, en bas un **bandeau de prix net avec promo barrée**, et sous la rangée une **zone de détail claire (`LEGENDARY` + titre + description)**.
- **Ce qui est daté / trop console :** Les polices blanches de timer sur fond jaune rayonnant manquent parfois de contour sombre ; sur `800×360`, 5 cartes côte à côte en plein écran peuvent devenir étroites si on ne passe pas à 3 cartes larges + scroll fluide ou grille `3×2` compacte.
- **Transposition Brainrot Garden :** **Structure directe du `Stock Tournant` (6 cartes dont 1 Vitrine Mythique dorée avec *sunburst* + timer `180 s`)**, en ajoutant un **contour sombre `#121E2A`** sous chaque texte/timer et en combinant **bordure + losange/gemme + mot de rareté** (zéro rareté par couleur seule).

---

## 5. Matrice de Liaison : Les 10 Écrans *Brainrot Garden* ↔ Références GW Exactes

| Écran | Nom & Périmètre | Références GW1 / GW2 / BFN exactes | Règles concrètes transposées (sans copie PvZ) |
| :---: | :--- | :--- | :--- |
| **1** | **`01_hud_combat`**<br>TopBar, Coup de Jus, actions, `WavePreviewCard`, `PlantInspectCard`, `BossBarFrame` | `gw1/01`, `gw1/02`, `gw1/05`, `gw2/01`, `gw2/02`, `gw2/03`, `gw2/05`, `bfn/02`, `bfn/03`, `bfn/06` | HUD 4 coins + centre pelouse `5×9` 100 % libre ; TopBar 1 ligne (`BrainCash`, `⚙️ Organes`, `Vies`, `Vague`, `LANCER VAGUE`, `Mini-Boussole`) ; gros chiffres gras contourés ; `WavePreviewCard` en fanion repliable haut-droite ; `BossBarFrame` mince sous TopBar ; `PlantInspectCard` hors centre avec 4 paliers `55/120/240/420 $` ; jauge `Coup de Jus 4 s` à halo radial prêt. |
| **2** | **`02_barre_plantes`**<br>Hotbar cartes plantes, prix, cooldown voile+sec, rareté & élément redondants, sélection, `HotbarFilterBar`, `SeedInfoCard`, outils épinglés | `gw1/02`, `gw1/05`, `gw2/04`, `gw2/06`, `bfn/03`, `bfn/07`, `bfn/08` | Cartes portraits géants lisibles en `48×48` sur `800×360` ; prix gras (`$` / `×0.65`) ; cooldown en voile sombre + chiffre géant centré ; rareté redondante (cadre + gemme/losange + mot) ; élément redondant (icône + pastille) ; carte sélectionnée surélevée `-8 px` + cadre or ; `HotbarFilterBar` soulignée or ; `SeedInfoCard` en pancarte bois ; 4 outils épinglés `>= 44 px` hors `JumpButton`. |
| **3** | **`03_boutique`**<br>21 plantes, `Stock Tournant` (`180 s`), `Permanent`, 18 filtres, recherche, 5 tris, verrouillages, prix | `gw1/07`, `gw1/08`, `gw2/06`, `gw2/07`, `gw2/11`, `bfn/07`, `bfn/12` | Onglets nets (`Stock Tournant` avec Vitrine Mythique *sunburst* + timer `180 s` ; `Permanent` avec Parcelle + Outils + 21 Plantes) ; barres de filtres/tris compactes mobile ; cartes sombres teintées par rareté avec redondance complète ; verrouillage explicite (`🔒 650 $`, `🔒 Rebirth 1`) ; grand CTA vert/or encastré dans le cadre (`>= 12 px`). |
| **4** | **`04_labo`**<br>6 organes, vue éclatée 3D, avant/après, greffe + pop-over donneur, `Greffer` / `Gènes` / `Fusion ???`, 8 synergies, validation | `gw1/06`, `gw2/09`, `gw2/10`, `gw2/11`, `bfn/07`, `bfn/09`, `bfn/10` | Master-Detail : 3 onglets soulignés or (`Greffer`, `Gènes`, `Fusion ???`), **6 organes jamais tronqués** (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`) avec code/icône + niveau/gène ; scène 3D centrale sur `HoloPedestal` avec bouton `🧩 Éclater` ; pop-over donneur comparant **avant/après** (stats, rareté, coût `65 $ + 1 ⚙️` / `30 $ + 1 ⚙️`) ; vignettes des **8 synergies** ; gros CTA vert `GREFFER / FUSER`. |
| **5** | **`05_codex`**<br>Jauge collection + bonus `%`, fiches détail 3D + vue éclatée organes, raretés, thèmes V1.0+V1.1, 7 onglets (`21` plantes, `25` zombies, `10` herbes, `8` synergies, `6` recettes, `Gènes`, `Thèmes`) | `gw1/07`, `gw2/06`, `gw2/10`, `gw2/11`, `bfn/01`, `bfn/07`, `bfn/08`, `bfn/09`, `bfn/11` | Barre d'en-tête avec jauge globale + bonus passif `+% BrainCash` ; 7 onglets clairs à icône + soulignement or ; grille tactile à gauche + fiche détail 3D à droite (avec bascule vue éclatée) ; silhouettes `???` sur recettes/entités non découvertes ; badges mutations & thèmes (`BrainrotCore`, `FrutigerAero`, `Cyberpunk`, `Cristal`, etc.). |
| **6** | **`06_game_over`**<br>Game Over pédagogique : cause + mutations, contre conseillé + `"Aller au Labo"`, retry `"Réessayer cette vague"`, bilan non punitif | `gw1/12`, `gw2/08`, `bfn/07`, `bfn/09` | Ton bienveillant sur fond ardoise profond (zéro écran punitif rouge criard) ; cause claire (`Vague X` + portrait tueur + badges mutations) ; carte **Contre conseillé** (`CounterSpec` : portrait plante + organe + élément + conseil court) avec bouton secondaire `"🧬 Aller au Labo"` ; bilan rassurant (`Plantes 100 % conservées`, `50 % remboursé`, plancher `>= 75 $`) ; CTA principal dominant vert/or `"🔄 Réessayer cette vague"`. |
| **7** | **`07_recompenses`**<br>Orbes `$`/`⚙️`, Capsule Rare, Coffre Boss `1 parmi 3`, Calendrier `7 jours`, Hors-Ligne `8 h`, popups skippables, trajectoires HUD | `gw1/09`, `gw2/06`, `gw2/08`, `bfn/02`, `bfn/05`, `bfn/12` | Moment théâtral court : fond *sunburst* doré-cyan, grande carte/capsule illustrée centrée, nom + rareté redondante + quantité, trajectoire courbe des orbes vers `BrainCash` / `Organes` (pulse `<= 1.26×`) ; sélection Coffre Boss `1 parmi 3` inspirée `gw1/09` ; Calendrier 7j avec J7 Mythique ; **skippable en 1 tap**. |
| **8** | **`08_parametres`**<br>Audio 3D (`Musique 50 %`, `Effets 3D 80 %`, `UI 80 %`), `muted`, `VFX Élevé/Léger`, `LowPerfBanner`, Accessibilité | `gw1/12`, `gw2/12`, `bfn/01`, `bfn/06` | Modale compacte encadrée acier-menthe ; bouton engrenage net ; gros interrupteur `Son Activé / Coupé` + 3 curseurs tactiles larges (`>= 44 px` de hauteur de piste) ; sélecteur segmenté `VFX Élevé | Léger` + bannière conseil mobile douce ; bloc **Accessibilité** (symboles daltonisme, texte agrandi `>= 12 px`, réduction secousses/flashs) ; bouton secondaire `Réinitialiser`. |
| **9** | **`09_tutoriel`**<br>Tuto 4 étapes (`1/4` → `4/4`), bouton `Passer`, `Mini-Boussole`, badge `Labo Prêt`, indications courtes | `gw1/02`, `gw1/10`, `gw2/03`, `gw2/04`, `bfn/04`, `bfn/06` | Déblocage progressif du HUD (`SetTutorialHudStage`) sans submerger le joueur ; bulle guide courte (`1–2` lignes max) avec progression `1/4` et bouton discret `Passer` ; badge `OPEN ME! / PRÊT!` doré pulsant doucement sur `Labo` ; hors tuto, `MiniCompass` sur 1 ligne nette indiquant la prochaine cible (`Labo`, `Herbes`, `Parcelle`). |
| **10** | **`10_ecrans_futurs`**<br>Maquettes uniquement : Boss Mondial Coopératif, Ligues Hebdomadaires, Concours d'Hybrides `90 s`, Variantes **Frutiger Aero** | `gw1/03`, `gw1/06`, `gw2/05`, `gw2/07`, `bfn/02`, `bfn/05`, `bfn/07`, `bfn/12` | **Boss Mondial :** barre PV colosse commune + Top 3 dégâts + `20–24` emplacements + gains `150 $ + 2 ⚙️ + Frag. Capsule`. **Ligues :** classement 20 joueurs, paliers *Graine → Or → Brainrot*, zone promotion Top 5, chrono lundi. **Concours Hybrides :** podium/vote rapide 6 hybrides par icônes (`30 s`). **Frutiger Aero :** déclinaison complète verre dépoli aqua + bulles spéculaires + reflets d'eau caustiques sur HUD & Labo/Boutique tout en conservant `>= 4.5:1` de contraste. |
