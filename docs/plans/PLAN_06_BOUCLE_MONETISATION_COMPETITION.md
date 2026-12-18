# Sous-Plan 06 — Refonte Boucle de Gameplay, Monétisation Éthique & Compétition Multijoueur (*Brainrot Garden*)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Statut :** ✅ **Plan Directeur Validé (`6 / 6` décisions créateur verrouillées le 16/12/2026)** — *En attente de feu vert pour démarrer la Phase 1 (Mini-polish Boucle A).*  
> **Base vérifiée :** `Jardin1212` **`version 176`** *(non publiée — `55` scripts Luau, `30/30` modèles 3D, VFX Flipbooks/`MaterialVariant`, Audio API 3D `67` IDs, Labo Vue Explosée, Tuto `60 s`, Stress 20 parcelles `2,65–4,72 ms` / `60 FPS`, **Charte Juice Niveau 4 « Abusé contrôlé »** verrouillée dans [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md))*.  
> **Dossiers sources alignés :** [PLAN_05](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_05_EXPANSION_PLANTES_ZOMBIES_BOUCLE.md) • [PLAN_04](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_04_SOCIAL_LIVEOPS_LANCEMENT_ETAPES_41_50.md) • [PLAN_15_NOUVELLES_PLANTES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/PLAN_15_NOUVELLES_PLANTES.md) • [PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md) • [PLAN_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md).  
> **Règle Sensorielle Obligatoire :** Chaque future mécanique de ce plan (*Coup de Jus `4 s`*, *Boss Mondial*, *Prêt d'Hybride*, *Duel `3 min`*, *Concours d'Hybrides*, *Variations B/C*, *15 Plantes*, *15 Zombies*, *10 Herbes*) doit respecter intégralement [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (**Version B — Niveau 4 « Abusé contrôlé »**, budgets mobile `800×360` et checklists obligatoires ; tout écart doit être corrigé ou justifié dans le rapport).  
> **Promesse cœur à ne jamais perdre :** *« Fabrique ta plante monstre pièce par pièce, regarde-la tout casser dans ton jardin, vole/gagne des organes et prouve au serveur que ton armée d'hybrides est la meilleure. »*

---

## 0. Diagnostic de l'État Réel (`v176`) & Enseignements du Marché Roblox (Sources Citées)

### Ce qui est déjà solide dans `Jardin1212` (`v176`)
- **Socle technique prêt pour 20 joueurs :** `20` parcelles alignées en 2 colonnes face à l'avenue centrale (`X = -114` et `X = +114`, espacées de `60` studs sur `Z`), Hub central (`WeedZone`, `GeneticsMachine`, `SeedShop`, `StealArena`, `HubLeaderboard`), `Heartbeat 3,16 ms` en stress 20 parcelles (`134` plantes + `76` zombies), `60,0 FPS` mobile `800×360` (`59,9 FPS` en mode `Léger`), triple protection réseau (`UnreliableRemoteEvent`, culling `<= 95` st, micro-batch `0,06 s`, `< 0,1 Ko/s` mesuré).
- **Cœur créatif & sensoriel validé :** greffe 6 organes cumulative (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) avec aperçu `Avant → Après`, Vue Explosée 3D au Labo, **Juice Niveau 4 (`Version B`)** validé sur les 8 moments clés × 12 dimensions (`JuiceConfig.luau` + `JuiceSwitcherUI.luau`), orbes aimantés (`26` st), récolte douce (`1,5 s`), `GameOverUI` pédagogique (`RetryWave` `50 %` remboursement), Audio API 3D (`Plot60` isolé `> 62` st), `ProfileStore` `v3` avec hooks V1.1 prêts (`organInventory`, `zombieDna`, `bioLabQueue`).

### Les 5 vrais défauts qui empêchent aujourd'hui le jeu de « coller »
1. **Un jeu solo avec des voisins décoratifs :** à part `StealArena` (1 capsule toutes les `180 s`, souvent ignorée en pleine vague) et `WeedZone` (arrachage côte à côte sans vraie interaction), les 19 autres joueurs ne changent rien à ta partie.
2. **Temps morts entre vagues et pendant les vagues :** une fois tes plantes posées, tu regardes surtout les projectiles partir. Il manque un geste actif fun pendant la vague (**Coup de Jus `4 s`**) et un vrai confort tactique entre deux vagues (pousse rapide `~0,8 s`, déplacement gratuit d'une plante).
3. **Signature sensorielle des greffes encore perfectible :** greffer `Limbs` de `CactusTungTung` ou `Head` de `MentheChill` doit immédiatement changer le **son de tir** (selon l'organe arme `Limbs` > `Core`), la **couche sonore élémentaire** (`Head`), le **VFX de bouche/traînée** et débloquer de **vrais combos d'organes** (sets / synergies).
4. **Hors-ligne déconnecté de ton armée :** `GameConfig.ComputeOfflineHarvest` calcule tes gains sur ton `parcelTier` et ton nombre d'espèces débloquées — pas sur les plantes hybrides que tu as pris soin de poser sur ta pelouse !
5. **Endgame et compétition quasi absents (`J+3` → `J+30`) :** `LeaderboardService` se limite à 2 classements plats (`BestWave` et `BrainCash`) où les débutants n'ont aucune chance, et `Rebirth` donne surtout un multiplicateur passif.

### Synthèse des meilleures pratiques Roblox & jeux proches (adaptées, non copiées)

| Domaine | Ce qui marche vraiment aujourd'hui | Adaptation propre à *Brainrot Garden* | Sources vérifiées |
| :--- | :--- | :--- | :--- |
| **Onboarding & Core Loop** | Promesse comprise en `< 60 s`, 1re victoire rapide, boucle courte (`1–5 min`) imbriquée dans une boucle moyenne (`15–30 min`) et longue (`J+1/J+7/J+30`). Cibles benchmarks Roblox : **D1 `35–45 %+`**, **D7 `10–15 %+`**, **D30 `3–5 %+`**. | Tuto `60 s` → 1re greffe visible en **Vue Explosée** avant `90 s` → 1re hybride posée immédiatement sur la grille `5×9` → premier mini-objectif multijoueur dès `5 min`. | [Roblox Core Loops](https://create.roblox.com/docs/production/game-design/core-loops) • [Roblox Onboarding](https://create.roblox.com/docs/production/game-design/onboarding) • [Roblox Retention & Benchmarks](https://create.roblox.com/docs/production/analytics/retention) • [GameAnalytics 2025 Roblox Report](https://www.gameanalytics.com/reports/2025-roblox-report) |
| **Tower Defense** | Chaque vague force une nouvelle réponse (anti-soin, anti-sauteur, anti-bouclier) ; les modes compétitifs les plus addictifs sont courts (`3–5 min`) : **Boss Events à phases** (*Bloons TD 6*), **Arènes à scores** (*PvZ 2*), **défenses fantômes asynchrones** et **envois de pression** (*BTD Battles*). | 15 plantes × 15 zombies en contre-stratégies miroirs + **Boss Mondial coopératif à phases** au Hub + **Duel de Vague `3 min`** (`V1.0B`) + **Défense Fantôme** (`V1.1`). | [RoCode TD Guide](https://www.rocode.app/guides/how-to-make-a-tower-defense-game) • [George Fan PvZ GDC](https://www.gamedeveloper.com/design/video-how-i-got-my-mom-to-play-through-i-plants-vs-zombies-i-) • Analyses *Bloons TD 6* Co-op/Boss & *Tower Defense Simulator* |
| **Farming / Parcelles** | Progression **hors-ligne visible**, **météos serveur** créant des rendez-vous communs et des mutations rares (*Grow a Garden*), **présence ambiante** et buffs de proximité (*Bee Swarm Simulator*). | **Récolte hors-ligne liée à ton armée réelle**, **Météos Mondiales avec objectif collectif serveur**, **Entraide directe entre parcelles voisines** (`60` st d'écart) et **10 Herbes qui crient** servant de mini-respiration drôle reliée au Labo. | [RoCode Grow a Garden](https://www.rocode.app/guides/how-to-make-a-grow-a-garden-game) • [GAG.gg Mutations & Weather](https://gag.gg/guides/mutations-and-weather/) • Analyses *Grow a Garden* & *Bee Swarm Simulator* |
| **Collection, Fusion & Social** | Plaisir visuel de montrer ses créations uniques (*flexing*), événements réguliers à durée limitée, clans/ligues qui réinitialisent les chances chaque semaine (*Pet Simulator 99*, *Brawl Stars*). | **Vitrine d'Hybrides sur le porche**, **Concours d'Hybrides du serveur**, **Ligues hebdomadaires par palier** (débutants protégés) et **Clubs de Jardiniers** (`V1.2`). | Analyses *Pet Simulator 99* Clans/Events & *Steal a Brainrot* (sans le vol destructeur de base) |
| **Monétisation propre** | Les joueurs Roblox sanctionnent (dislikes, abandon) le P2W dur et les paywalls. Ce qui convertit durablement : **cosmétiques visibles en public**, **confort (QoL)**, **Passes de Saison (piste gratuite + payante)**, **prix d'entrée `49–199` Robux**, **conformité `PolicyService`** (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) et `ProcessReceipt` idempotent. | **0 % stats payantes en PvP/Classement**, **100 % contenu jouable gratuitement**, **zéro lootbox Robux**. Monétisation centrée sur **Passe de Saison**, **Variations B/C**, **Skins de Parcelles/Maison/Labo**, **Confort** et **Cadeaux Météo Serveur**. | [Roblox Monetization Guidelines](https://create.roblox.com/docs/fr-fr/production/analytics/monetization) • [Roblox PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService) • [Roblox Product Intelligence](https://create.roblox.com/docs/production/monetization/product-intelligence) |

---

# PARTIE 1 — BOUCLE DE GAMEPLAY

## 1.1 Schéma de la Boucle Cible (Imbrication Micro → Méso → Macro)

```mermaid
flowchart LR
    subgraph MICRO["Micro-Boucle (1 à 5 min) — Action & Création"]
        P["1. Planter Vite (1 clic, pousse 0,8 s + Fantôme 3D)"] --> D["2. Défendre Spectaculaire (Vague + Coup de Jus 4 s)"]
        D --> L["3. Ramasser Orbes & Organes (Aimantés, Juice Niv. 4)"]
        L --> G["4. Greffer au Labo 3D (Vue Explosée + Delta Stats/Sons/VFX)"]
        G --> P
    end
    subgraph MESO["Méso-Boucle (15 à 30 min) — Monde & Multijoueur"]
        H["10 Herbes qui Crient (Respiration + ADN/Rosée/Compost)"]
        E["Événement Serveur (Boss Mondial / Météo / Arène v2 / Concours / Duel)"]
        B["Boss de Vague (V5/V8/V10) & Choix 1 parmi 3"]
        MICRO --> H
        MICRO --> B
        MICRO --> E
        H --> MICRO
        B --> MICRO
        E --> MICRO
    end
    subgraph MACRO["Macro-Boucle (J+1 à J+30) — Raison de Revenir"]
        Q["Quêtes Jour/Semaine + Défi du Jour + Calendrier 7j + Hors-Ligne Armée"]
        S["Saison & Passe + Ligues Hebdo + Rebirth/Codex (+ V1.1 Fantômes/Clubs)"]
        MESO --> Q
        Q --> S
        S --> MICRO
    end
```

---

## 1.2 Les 8 Piliers Non-Négociables de la Boucle

1. **Planter est rapide :** `1` clic/tap sur une case = pose immédiate avec animation de pousse courte (`~0,8 s` visuelle au lieu de `4–6 s` d'attente morte — `growTime` devient un mini-cooldown de rechargement sur la carte Hotbar façon *PvZ*). Option **« Déplacer 1 plante »** gratuitement entre deux vagues pour tester des formations sans perdre `50 %` à la pelle.
2. **Défendre est spectaculaire et actif :**
   - **Pouvoir Actif « Coup de Jus / Survoltage » (`4 s`, mobile-first ✅ Validé) :** jauge unique `0→100 %` chargée en éliminant des zombies → `1` tap sur une plante de son choix → `4 s` de super-attaque spectaculaire (VFX Niveau 4 + son + anim dédiée, zéro surcharge HUD `800×360`).
   - Orbes et `⚙️ Organes` aimantés avec combo sonore montant et pulse HUD `<= 1,26×`.
   - Signaux clairs d'alerte (`ZombieCatapulte` vise l'arrière, `ZombieParkour` s'élance, `ZombieInfirmier` soigne).
3. **Gagner des organes donne envie de greffer tout de suite :**
   - `+1 ⚙️ Organe` garanti dès la **Vague 1** (même si le joueur passe le tuto), plus des **Fragments/Coupons d'Organes ciblés** stockés dans `organInventory` (`ProfileStore v3`) en Boucle B.
   - Badge discret sur `Labo` : **`1 greffe prête !`** dès `65 $` + `1 ⚙️`.
   - **Recyclage rapide** d'une graine custom inutile en **`+1 ⚙️ Organe`** au Labo.
4. **Greffer change VRAIMENT tout (6 dimensions visibles) :**
   - **Apparence 3D :** organe échangé + Vue Explosée + animation de greffe.
   - **Stats :** cumul réel des 6 organes (`Base`/`Stem`/`Limbs`/`Core`/`Head`/`Hat`) + **6 à 8 Synergies d'Organes** (ex. *Feu + Rafale* = `Embrasement Rapide`, *Gel + Perforant* = `Éclat de Glace`, *Tank + Soin* = `Forteresse Vivante`).
   - **Animations :** les bras armés changent l'anim de tir (`Deagles` alternés, `Sarbacane` recul long, `Spray` soin, `Dynamite` lancer).
   - **VFX :** `Head` teinte automatiquement le flash de bouche, la traînée de projectile et l'impact (`Feu`/`Gel`/`Acide`/`Brainrot`).
   - **Sons :** `AudioManager` joue le **son de l'organe arme** (`Limbs` armés > `Core`) + une **couche sonore élémentaire** (`sizzle` Acide, `crackle` Feu, `chime` Gel, `glitch` Brainrot) liée à `Head`.
   - **Identité :** nom automatique rigolo de l'hybride + renommage possible.
5. **Chaque nouvelle plante et chaque nouveau zombie crée une décision :** chaque espèce répond à une contre-stratégie lisible (`ZombieInfirmier` → `BambouSniper`/`RafflesiaToxique` ; `ZombieCatapulte` → `CitrouilleBunker`/`AloeDocteur` ; `ZombieParkour` → `BananeGlissade`/`MentheChill`).
6. **Les 10 herbes qui crient aident la boucle sans remplacer le combat :** garde-fous de [PLAN_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md) (`8,50 $` moy., cap `12 ⚙️/15 min`, `1` capsule/h) + coups de pouce drôles (`💧 Rosée`, `🌱 Compost`, `🧬 ADN -50 % cash Labo`, `😡 Rage Verte +10 % cadence`) + **Courses aux Herbes** multijoueurs.
7. **La défaite apprend quelque chose et donne envie de réessayer :** `GameOverUI` pédagogique (`RetryWave` `50 %` refund + survivantes soignées) + bouton direct **« Contre conseillé au Labo »** pré-sélectionnant l'organe adapté au zombie fautif.
8. **Toujours un prochain objectif clair :** **Mini-Boussole d'Objectif** (1 seule ligne discrète sous la TopBar après le tuto) proposant toujours le prochain palier à `2 min`.

---

## 1.3 Chronologie Détaillée : Des 30 Premières Secondes à J+30

### 1. Les 30 premières secondes (`0 s → 30 s`)
- **Action :** Arrive sur sa parcelle (`Plot_X`), voit `TournesolSkibidi` et `PistoSigma` dans sa Hotbar, le faisceau doré et l'Aperçu Fantôme 3D. Pose 1 Tournesol puis 1 Pisto-Sigma en 2 clics.
- **Gain :** `+60 $` bonus immédiat dès la 1re pose + premier orbe solaire aimanté.
- **Décision :** Placer son Tournesol à l'arrière en sécurité vs son Pisto-Sigma devant pour défendre la ligne.
- **Plaisir sensoriel :** Pop rapide (`~0,8 s`), anim `Idle` veloutée GW2, `Music_GardenChill`, aspiration brillante de l'orbe (Juice Niv. 4).
- **Risque d'ennui :** Tuto verbeux, pousse longue de `5 s`, HUD surchargé.
- **Anti-temps mort :** `SetTutorialHudStage` (boutons secondaires masqués), pousse visuelle `~0,8 s`, 1er orbe solaire dès `3 s`.

### 2. La première minute (`30 s → 60 s`)
- **Action :** Lance la **Vague 1** (`5` Zombies Basiques), voit ses Pisto-Sigma tirer, pose une 3e plante en combat et termine V1.
- **Gain :** `~110 $` + **`+1 ⚙️ Organe` garanti en Vague 1** (même si le tuto est sauté) + badge `Labo Prêt !`.
- **Décision :** Dépenser en cours de vague pour sauver une ligne ou garder `65 $` pour sa 1re greffe juste après.
- **Plaisir sensoriel :** Anticipation/recul `Motor6D.C0`, flash teinté corail `0,075 s`, pop dégâts, shrink-pop de mort `0,18 s`, pluie d'orbes avec gamme ascendante.
- **Risque d'ennui :** `spawnInterval` V1 trop lent (`3,35 s`).
- **Anti-temps mort :** Resserrer `spawnInterval` V1 (`3,35 s → 2,4 s`) et déclencher la récompense de fin de vague en `<= 0,5 s`.

### 3. Les 5 premières minutes (`1 min → 5 min`)
- **Action :** Ouvre le **Labo 3D**, clique sur **`🧩 Éclater`**, fait sa **1re greffe**, plante son 1er hybride, joue Vagues `2` et `3`, débloque `NoixGigaChad` / `MentheChill` et arrache 3–5 herbes qui crient en `WeedZone`.
- **Gain :** 1er hybride nommé, `250–450 $`, `2–4 ⚙️ Organes`, 1re quête presque terminée, 1re Météo Locale (V2+), 1er Zombie Trésor (V3 → Capsule Rare).
- **Décision :** Quel organe greffer en premier (`Base` Tournesol sur tireur vs `Core` tireur sur Tank) + Palier 2 parcelle (`175 $`) vs 3e espèce (`180 $`).
- **Plaisir sensoriel :** Animation de greffe Vue Explosée + cascade ADN, premier tir hybride qui combine son d'arme + couche élémentaire, rire garanti devant `Paniquille` / `Pitié-Pousse` en vrille squash-stretch.
- **Risque d'ennui :** Ne pas savoir quoi faire après V2 ou ne pas sentir la présence des autres joueurs.
- **Anti-temps mort :** Mini-Boussole 1 ligne + annonce d'un **Événement Serveur imminent** à `t = 4 min`.

### 4. Une session de 15 minutes (`5 min → 15 min`)
- **Action :** Pousse jusqu'à la **Vague 5 (1er Méga-Boss)**, active son **Coup de Jus `4 s`**, ouvre son **Coffre de Boss (1 parmi 3)**, participe à **1 événement serveur** (Boss Mondial, Objectif Météo, Course Herbes, Arène v2 ou Concours d'Hybrides) et aide 1 voisin.
- **Gain :** Graine Épique/Légendaire du Coffre de Boss, `3` quêtes journalières finies, `+5–8 ⚙️`, `1–2` espèces débloquées, premiers points de Passe de Saison et de Ligue Hebdomadaire.
- **Décision :** Choix du Coffre 1 parmi 3 (puissance directe vs organe `Head`/`Hat` rare) + adaptation contre les nouveaux zombies dès V6 (`Infirmier`, `Parkour`, `Catapulte`).
- **Plaisir sensoriel :** Combat Boss V5 (stomp, micro-shake `Élevé`, vignette pourpre douce, 5 sons Boss), déclenchement explosif du Coup de Jus `4 s`, spectacle collectif au Hub.
- **Risque d'ennui :** Mur brutal V5/V6 ou sensation de répétition solo.
- **Anti-temps mort :** Bonus `+10 %` cash « Vague Suivante Rapide (`< 8 s`) », événements Hub toutes les `10 min` avec pause propre de parcelle, Défi Express de Vague optionnel.

### 5. Une session de 30 minutes (`15 min → 30 min`)
- **Action :** Enchaîne Vagues `6 → 10` (Mini-Boss `ZombieTitanChantier` en V8, 2e Boss en V10), forge un **hybride signature 3–4 espèces** avec Synergie d'Organes, joue un **Défi du Jour** (ou **Duel `3 min`** en V1.0B), étend sa parcelle Paliers 3–4 et règle sa formation active avant de quitter.
- **Gain :** Progression Codex (vue complète + explosée), `2–3` paliers Passe de Saison, montée en Ligue Hebdomadaire, déco/titre de porche, préparation du 1er `Rebirth`.
- **Décision :** Placement complet `5×9` (contre `Catapulte`/`Infirmier`/`Bélier`), investir ses `⚙️` dans 1 hybride star vs diversifier son armée, choisir quelle hybride exposer en vitrine de porche.
- **Plaisir sensoriel :** Chaînes de réactions VFX Niveau 4 sur la grille `5×9` (Gel + Acide + Explosions + Ondes `AnanasBass`), fierté de son hybride star sur le piédestal.
- **Risque d'ennui :** Inventaire custom plein (`12` slots) ou gestion répétitive des doublons.
- **Anti-temps mort :** Recyclage rapide en `+1 ⚙️`, Presets de Formation, cycle Météo Globale + Restock synchronisé toutes les `10–15 min`.

### 6. Pourquoi le joueur revient le lendemain (`J+1`)
- **Action :** Récupère son **Coffre Hors-Ligne généré par son armée réelle** (*« Tes 6 hybrides ont produit `420 $` et `1 ⚙️` ! »*), réclame le **Jour 2** du Calendrier 7j, consulte les `3` nouvelles Quêtes Journalières et joue le **Défi du Jour (`2 min`)**.
- **Gain :** Cash + Organes dès les `10` premières secondes, streak `7j`, récompense Défi du Jour, votes `👍` reçus sur son hybride star (puis bilan Défense Fantôme en V1.1).
- **Décision :** Débloquer la prochaine espèce vs greffer son organe matinal.
- **Plaisir sensoriel :** Cascade d'orbes au retour + notifications positives des voisins.
- **Risque d'ennui :** Arrivée vide ou quêtes identiques.
- **Anti-temps mort :** Réclamation `J+1` en 1 clic + raccourci direct vers le Défi du Jour.

### 7. Pourquoi le joueur revient après 7 jours (`J+7`)
- **Action :** Réclame le **Jour 7 : Coffre Mythique** (`500 $` + `5 ⚙️` + graine Mythique), encaisse son coffre de **Ligue Hebdomadaire** (promotion Bronze → Argent → Or), complète les **Quêtes de la Semaine**, participe au **Concours d'Hybrides** et franchit ses premiers **Rebirths `1–3`** (débloquant `DragonfruitOmega` et des slots bonus).
- **Gain :** Graine Mythique J7, coffre/trophée de Ligue, `5–10` paliers Passe de Saison, Variations B/C gratuites.
- **Décision :** Déclencher un Rebirth maintenant vs finir son sprint de Ligue avant dimanche soir.
- **Plaisir sensoriel :** Cérémonie de promotion de Ligue + badge/aura sur la pancarte de parcelle.
- **Risque d'ennui :** Contenu épuisé ou classement écrasé par des vétérans.
- **Anti-temps mort :** Les **`21` plantes + `25` zombies + `10` herbes** nourrissent des semaines de combinaisons, et les **poules de `20` par niveau** garantissent une lutte jouable pour le Top 5.

### 8. Pourquoi le joueur revient après 30 jours (`J+30`)
- **Action :** Découvre une **nouvelle Saison** (tous les `45` jours : thème, Passe 30 paliers, reset saisonnier), collectionne **Variations B/C**, **Recettes Secrètes** et **Codex `21` plantes**, profite des **Événements Week-End** (et en V1.1–V1.2 : **Bio-Lab Plantes-Zombies**, **Défense Fantôme**, **Clubs**).
- **Gain :** Cosmétiques millésimés de Saison, rang de prestige permanent, maîtrise Codex, nouveaux hybrides méta.
- **Décision :** Adapter son build à la méta saisonnière et optimiser sa vitrine/parcelle.
- **Plaisir sensoriel :** Parcelle personnalisée (biome, trophées de saisons, hybrides prestige), reconnaissance sociale dans le Hub.
- **Risque d'ennui :** Stagnation post-Rebirth.
- **Anti-temps mort :** Rotation hebdomadaire automatique (Défi de la Semaine, Thème Concours, Modificateur Boss Mondial) + 1 Saison tous les `45` jours.

---

## 1.4 Les 3 Versions de Boucle (A → B → C)

### Boucle A — Mini-Polish Immédiat *(avant Playtest 5 Inconnus — ✅ Décision #1 Validée)*
- **Contenu exact (`1–2` jours, zéro nouvelle 3D) :**
  1. Animation de pousse rapide (`~0,8 s`) + `growTime` reconverti en léger cooldown Hotbar.
  2. **`+1 ⚙️ Organe` garanti en Vague 1** même hors tuto + `spawnInterval` V1 `3,35 s → 2,4 s`.
  3. **Mini-Boussole d'Objectif** (1 ligne sous la TopBar après le tuto) + badge `Labo Prêt !`.
  4. **Déplacer 1 plante gratuitement entre deux vagues** + **Recyclage graine custom → `+1 ⚙️`** au Labo.
  5. **Lien audio/VFX organe renforcé** (`Limbs`/`Core` pour le son d'arme, `Head` pour couche élémentaire et traînée).
- **Avantages :** Fort impact sur les 5 premières minutes, faible risque, prépare un Playtest 5 Inconnus fiable.
- **Inconvénients :** Profondeur limitée à `6` plantes avant la Boucle B.
- **Difficulté :** Faible (`1–2` jours Luau).
- **Risques :** Surplus de `⚙️` → valider avec `EconomySimulator.luau`.

### Boucle B — Expansion Complète (`21` Plantes, `25` Zombies, `10` Herbes) & Coup de Jus *(✅ Décisions #5 & #6 Option B Validées)*
- **Contenu exact (`PLAN_05` `E1–E5`) :**
  1. Intégration par lots propres jusqu'au **roster complet avant V1.0 (`21` plantes + `25` zombies + `10` herbes qui crient)** : **Lot 1** (`+5` plantes / `+3` zombies + `10` herbes) → **Playtest Phase 2 intermédiaire** → **Lots 2–3** (`+10` plantes / `+12` zombies dont `ZombieTitanChantier`) → équilibrage global `E5`.
  2. **Pouvoir Actif « Coup de Jus / Survoltage » (`4 s`, mobile-first) :** jauge `0→100 %` claire → `1` tap sur 1 plante → `4 s` de super-attaque conforme Charte Juice Niveau 4.
  3. **6 à 8 Synergies d'Organes** au Labo + **Récolte Hors-Ligne calculée sur l'armée réelle** + **Vue Explosée 3D dans le Codex** + bouton **« Contre conseillé »** dans `GameOverUI`.
  4. **Virtualisation UI** (`CodexUI`/`MachineUI`) pour rester à `60 FPS` sur `800×360`.
- **Avantages :** Profondeur tactique massive (`21^6` hybrides), forte rétention `J+1` → `J+7`, combat actif fun sur téléphone.
- **Inconvénients :** Charge de production 3D/images `E1–E3` plus longue avant le lancement public.
- **Difficulté :** Moyenne à Élevée (`PlantAbilities` + `ZombieAbilities` + lots 3D + virtualisation).
- **Risques :** Cumul de pouvoirs cassant la courbe (d'où les garde-fous `PLAN_05`), charge visuelle mobile (d'où les budgets `CHARTE_JUICE_VFX_ANIMATIONS.md`).

### Boucle C — Multijoueur Réel, Compétition Saine & Monétisation Propre *(avant V1.0 — ✅ Décisions #2, #3, #4 Validées)*
- **Contenu exact (`PLAN_04` `41–50` séquencé en 2 paliers) :**
  1. **Palier V1.0A (Noyau prioritaire) :** Entraide/Arrosage/Prêt d'Hybride Mercenaire + Cycle Hub `10 min` (**Boss Mondial Coopératif**, **Objectif Commun Météo**, **Course aux Herbes Criardes**, **Arène *Steal a Seed* v2**, **Concours d'Hybrides `90 s`**) + **Défi du Jour** + **Ligues Hebdomadaires par niveau** + Classements Hebdo/Saison/Rebirth.
  2. **Palier V1.0B (juste après V1.0A si stabilité & planning verts, sinon V1.05) :** **Duel de Défense Express `3 min`** volontaire, budget égalisé, avec **Envoi de Zombies exclusivement dans le Duel** (zéro « Rival Ouvert » sur parcelles normales).
  3. **Monétisation 100 % Achats Directs & Passe de Saison (`PolicyService` + `ProcessReceipt`, zéro lootbox Robux).**
- **Avantages :** Les 20 joueurs transforment réellement la partie, forte rétention `J+7`/`J+30`, monétisation propre et durable.
- **Inconvénients :** Surface réseau/DataStore plus large, exige un séquençage strict (`V1.0A` puis `V1.0B`).
- **Difficulté :** Élevée (découpée en modules isolés).
- **Risques :** Serveurs peu peuplés (parade : scaling dynamique `min 1 joueur` sur Boss/Météo + Défi du Jour solo), perf Boss Mondial mobile (parade : cap `20–24` emplacements plantes au Hub + Charte Juice Niv. 4).

---

# PARTIE 2 — MONÉTISATION (100 % ACHATS DIRECTS, ZÉRO LOOTBOX ROBUX ✅)

## 2.1 Règles d'Or & Conformité Technique (`PolicyService` + Anti-P2W)

- **Zéro Pay-to-Win :** aucun achat Robux ne donne de bonus de dégâts, PV, cadence ou avantage en Duel, Défi du Jour ou Classement de Vague. **100 % des espèces, organes et vagues sont gagnables gratuitement.**
- **Zéro Lootbox Robux (✅ Décision #4 Validée) :** **100 % d'achats directs transparents** (aucune capsule aléatoire ni roue payable en Robux) → image saine, zéro blocage régional, tout en implémentant **`PolicyService:GetPolicyInfoForPlayerAsync`** (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) par conformité stricte.
- **Sécurité serveur (`MarketplaceService`) :** `ProcessReceipt` strictement idempotent avec DataStore `PurchaseHistory` ; Game Passes vérifiés serveur via `UserOwnsGamePassAsync`.

## 2.2 Classement des 20 Idées de Monétisation (de la Meilleure à la Moins Bonne)

| Rang | Nom simple | Famille | Ce que le joueur achète | Prix conseillé | Pourquoi il a envie d'acheter | Risque P2W | Difficulté | Priorité |
| :---: | :--- | :--- | :--- | :---: | :--- | :---: | :---: | :---: |
| **1** | **Passe de Saison « Jardins du Chaos »** *(Premium)* | Passe de saison | Piste Premium (`30` paliers / `45` j) : `3` Variations C, `1` Skin Parcelle/Maison, `2` Emotes/Poses, `2` Auras/VFX de tir, Titre, décos + `Cash`/`⚙️` modérés. *(Piste gratuite généreuse incluse).* | **399 R$** *(699 R$ +10 paliers)* | Meilleure valeur du jeu ; rythme quotidien + statut visible partout. | **Nul** | Moyenne | **Avant lancement** |
| **2** | **Pack de Démarrage « Jeune Généticien »** *(unique)* | Pack démarrage | `1` Skin Labo néon, `1` Variation B `PistoSigma`, `+2` slots graines permanents, titre « Pionnier », `250 $` + `3 ⚙️` *(jusqu'à V5 / 48 h)*. | **99 R$** | Prix d'impulsion bas (`< 100 R$`), récompense immédiate dès l'accroche au Labo. | **Très faible** | Faible | **Avant lancement** |
| **3** | **Pass « Mega-Labo » (+12 Slots & 3 Formations)** | Confort (QoL) | `12 → 24` slots graines custom (jusqu'à `36` avec Rebirth) + `3` Presets de Formation `1` clic + favoris illimités. | **249 R$** *(Game Pass)* | Confort indispensable pour les fans d'hybrides sans toucher aux stats. | **Nul** | Faible-Moy. | **Avant lancement** |
| **4** | **Pass « Club Jardinier VIP »** | Confort + Prestige | Badge/Titre `[VIP]`, `+20 %` BrainCash hors-ligne *(hors scores compétitifs)*, TP direct toutes parcelles/zones, `+1` piédestal d'exposition porche, pancarte dorée. | **399 R$** *(Game Pass)* | Prestige visible en permanence sur la maison et le Hub + confort. | **Très faible** | Faible | **Avant lancement** |
| **5** | **Skins de Parcelle & Maison (Biomes 3D)** | Cosmétiques parcelle | Ambiance complète maison/clôture/sol : *Frutiger Aero* (`39B`), *Cyberpunk Néon*, *Jardin Cristal*, *Manoir Halloween*, *Plage*. | **199–299 R$** *(par biome)* | Flex ultime visible par les 19 voisins sur l'avenue centrale. | **Nul** | Moyenne | **Avant lancement** *(1er biome)* / **Après** |
| **6** | **Boutique « Variations B & C » (Looks `3B`)** | Variations A/B/C | Achat direct de Variations B (couleurs + petit accessoire) ou C Prestige (visibles aussi quand l'organe est greffé sur un hybride !). *(Partie gagnable gratuitement).* | **79 R$** *(B)* / **149 R$** *(C)* | Personnalise ses hybrides stars dans le Labo, les Boss et les Concours. | **Nul** | Moyenne | **Avant lancement** *(dès Boucle B)* |
| **7** | **Pass « Aimant Turbo & Auto-Récolte Confort »** | Confort (QoL) | Rayon d'aimantation `26 → 45` st sur ta parcelle + auto-collecte même dans le Labo + arrosage d'une ligne en `1` clic. | **149 R$** *(Game Pass)* | Confort mobile massif en vagues `V10+`, zéro bonus de combat. | **Nul** | Faible | **Avant lancement** |
| **8** | **Skins de Labo 3D & Effets de Greffe** | Cosmétiques Labo | Skin `PorchMachine` + VFX/son spécial d'assemblage (*Foudre Cyber*, *Bulles Frutiger*, *Cristal*, *Galactique*). | **129–179 R$** | Sublime le moment signature (Vue Explosée & greffe). | **Nul** | Faible | **Avant lancement** |
| **9** | **Packs VFX Projectiles & Auras d'Hybrides** | Cosmétiques VFX | Traînées cosmétiques (arc-en-ciel, confettis, étoiles, éclairs) + anim de victoire d'hybride *(strictement dans le budget Charte Juice Niv. 4)*. | **99–149 R$** | Rend son hybride star reconnaissable entre mille au Hub. | **Nul** | Faible-Moy. | **Après lancement** |
| **10** | **Cadeaux de Serveur (« Météo / Ruée Partagée »)** | Social / Événements | Déclenche pour **les 20 joueurs** une Météo Globale Rare ou Ruée de Truffes-Rois (`3 min`) avec annonce géante au nom de l'acheteur. | **99–149 R$** *(Dev Product)* | Effet « héros du serveur » ultra rentable et adoré des joueurs gratuits ! | **Nul** | Faible | **Avant lancement** |
| **11** | **Décorations de Parcelle & Trophées de Porche** | Décorations | Packs de 3 décors hors-grille (fontaine, néon, banc, statue herbe criarde, podium 3 hybrides). | **49–129 R$** | Petits achats fun pour personnaliser sa maison lors des visites. | **Nul** | Moyenne | **Après lancement** |
| **12** | **Emotes, Poses de Victoire & Bannières** | Titres / Emotes | Emotes Hub, poses d'intro Duel/Boss, cadres de pseudo et titres spéciaux. | **49–99 R$** | Fort attrait social en Boss Mondial, Concours et Duels. | **Nul** | Faible-Moy. | **Après lancement** |
| **13** | **Offres Thématiques d'Expansion** | Offres contenu | Pack cosmétique lié aux grosses updates (`3` Var. B + `1` Skin VFX + `1` Déco + `1` Emote ; jamais l'espèce de base bloquée). | **199–299 R$** | Pic de revenus propre à chaque sortie de contenu. | **Nul** | Faible | **Avant / Après lancement** |
| **14** | **Boost XP Passe de Saison (`+50 %` / `24 h`)** | Accélération douce | Accélère uniquement la piste du Passe de Saison, zéro impact combat/classement. | **79 R$** | Aide les joueurs du week-end à finir leur Saison sereinement. | **Nul** | Faible | **Après lancement** |
| **15** | **Packs Événements Limités** | Événements limités | Cosmétiques millésimés (*Halloween*, *Hiver*, *Été*) : skin maison, Var. C, badge. | **149–299 R$** | Rareté cosmétique positive (FOMO sain). | **Nul** | Moyenne | **Après lancement** |
| **16** | **Abonnement « Jardinier Élite »** *(Subscriptions)* | Confort mensuel | `1` déco/skin par mois, `+5` slots actifs, badge évolutif, `+1` relance quête/jour. | **~2,99 €/mois** | Revenu récurrent prévisible une fois la cadence mensuelle stabilisée. | **Très faible** | Moyenne | **Après lancement** |
| **17** | **Boost Doux « Pluie d'Orbes Solo (`30 min`) »** | Accélération douce | `+35 %` BrainCash en solo `30 min` *(désactivé en Duel/Défi du Jour et hors classements)*. | **49 R$** | Coup de pouce optionnel doux. | **Faible** | Faible | **Après playtest** *(optionnel)* |
| **18** | **Pass « Renommage Coloré & Étiquettes »** | Cosmétique texte | Couleurs/icônes sur les noms d'hybrides (filtrés `TextService`). | **59 R$** | Sympa pour les collectionneurs, volume modéré. | **Nul** | Très faible | **Après lancement** |
| **19** | **Achat Palier `+1` Fin de Saison** | Passe de saison | Débloque 1 palier manquant en fin de saison. | **49 R$ / palier** | Sauve les joueurs proches du palier 30. | **Nul** | Faible | **Après lancement** |
| **20** | **Lootboxes Robux / Plantes P2W / Packs Cash massifs** | ❌ Interdit | Coffres aléatoires Robux, stats exclusives payantes, gros packs cash. | **INTERDIT** | Détruit la confiance, déclenche `PolicyService`, tue la note du jeu. | **CRITIQUE** | — | **JAMAIS** |

**Top 5 revenus propres sans dégoûter les joueurs gratuits :** `1.` Passe de Saison (`399 R$`) • `2.` Pack de Démarrage (`99 R$`) • `3.` Cadeaux Météo Serveur (`99–149 R$`) • `4.` Pass Confort Mega-Labo (`249 R$`) & Aimant Turbo (`149 R$`) • `5.` Skins de Parcelle (`199–299 R$`) & Variations B/C (`79–149 R$`).

---

# PARTIE 3 — COMPÉTITION ENTRE JOUEURS & VRAI MULTIJOUEUR

> **But :** Que les 19 autres joueurs changent vraiment ta partie, sans griefing et en protégeant les débutants.

```mermaid
flowchart TB
    P1["Ta Parcelle (5x9) + Vitrine Porche"]
    V["Parcelles Voisines (60 studs) — Arrosage, Synergie & Prêt d'Hybride"]
    HUB["Hub Central — Cycle Vivant (10 min)"]
    BOSS["Boss Mondial Coopératif (Jauge commune + Top Dégâts)"]
    WEED["Courses aux Herbes Criardes (90 s + Arrachage Coop)"]
    ARENA["Arène Steal a Seed v2 (3 Capsules + Prime Escorte)"]
    CONC["Podium Concours d'Hybrides (Votes 45 s)"]
    COMP["Borne Compétition — Défi du Jour & Ligues (V1.0A) | Duel 3 min (V1.0B)"]

    P1 <-->|"Arrosage + Prêt 1 Hybride"| V
    P1 <-->|"Pause auto parcelle"| HUB
    HUB --> BOSS
    HUB --> WEED
    HUB --> ARENA
    HUB --> CONC
    HUB --> COMP
```

## 3.1 Les 15 Systèmes de Compétition, Classements & Méta

| # | Système | Règle (1 phrase) | Pourquoi c'est fun | Pourquoi ça fait revenir | Triche | Frustration débutants | Diff. | Priorité verrouillée |
| :-: | :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **1** | **Ligues Hebdomadaires par Niveau** *(poules de 20)* | Poules de `20` joueurs de niveau proche (*Graine → Brainrot*), Top 5 promu chaque lundi. | Tout le monde joue le Top 5 à niveau égal. | Reset lundi + coffre/trophée de ligue. | Moyen *(vérif serveur)* | **Très faible** | Moy. | **V1.0A** |
| **2** | **Boss Mondial Coopératif (Hub)** | Toutes les `15–20 min`, les joueurs déploient leurs hybrides autour d'un colosse commun à 3 phases. | 20+ hybrides fous bombardent ensemble un géant. | Récompense de base pour tous + prestige Top 3 dégâts. | Faible | **Nul** | Moy.-Él. | **V1.0A** |
| **3** | **Défi du Jour & de la Semaine** | Même vague à budget égal pour tout le monde, classée au temps / PV restants. | Égalité totale : pur talent de greffe/placement. | Nouveau casse-tête `2 min` chaque jour. | Faible | **Très faible** | Moy. | **V1.0A** |
| **4** | **Objectif Commun de Météo Mondiale** | Pendant une Météo Globale (`3 min`), tout le serveur remplit une jauge commune pour déclencher un jackpot collectif. | Transforme la météo en ruée collective. | Donne envie de rester jusqu'à la prochaine météo. | Faible | **Nul** | Faible | **V1.0A** |
| **5** | **Arène *Steal a Seed* v2** | `3` capsules simultanées (1 Mythique + 2 Rares) + tremplins + **Prime d'Escorte (`+1 ⚙️`)** pour alliés. | Poursuites comiques et alliances spontanées sans perte privée. | Rendez-vous adrénaline toutes les `5–6 min`. | Moyen *(anti-TP déjà là)* | **Faible** | Faible-Moy. | **V1.0A** |
| **6** | **Visites de Parcelles & Votes Hybrides** | Bouton `Visiter` + `👍 J'aime` sur l'hybride star en vitrine de porche (`+10 $` visiteur, `+1` prestige proprio). | Montrer ses créations absurdes et s'inspirer. | Classement « Jardins les plus aimés » de la semaine. | Moyen *(cap 1/jour)* | **Nul** | Faible | **V1.0A** |
| **7** | **Concours d'Hybrides du Serveur (`90 s`)** | 6 volontaires exposent 1 hybride sur un thème drôle ; le serveur vote en `30 s`. | Comédie sociale façon *Dress to Impress* des plantes monstres. | Valorise créativité & Variations B/C (même pour débutants). | Faible | **Nul** | Moy. | **V1.0A** |
| **8** | **Courses d'Arrachage d'Herbes (`90 s`)** | `24` herbes criardes poppent en `WeedZone` à points + **Arrachage Coop à 2** sur les rares. | Chaos comique sonore, 100 % réflexes égaux. | Podium instantané + `⚙️` & fragments pour tous. | Moyen *(vérif serveur)* | **Nul** | Faible | **V1.0A** |
| **9** | **Classements Hebdo, Saison & Tranches Rebirth** | Tableaux *Semaine*, *Saison*, *Amis* et *Tranches `R0`/`R1–R3`/`R4+`*. | Toujours une cible réaliste à doubler. | Reset régulier + rivalité amis. | Faible | **Faible** | Faible | **V1.0A** |
| **10** | **Récompenses de Prestige** | Statues 3D porche, cadres pancarte, titres et auras cosmétiques. | Fierté visible sans snowball de stats. | Collection durable d'une saison à l'autre. | Nul | **Nul** | Faible | **V1.0A** |
| **11** | **Duel de Défense `3 min` + Envoi de Zombies** | Match volontaire `3 min`, même vague, budget égal, option d'envoyer des zombies au rival contre `+15 %` revenu. | Tension pure et contre-stratégie en direct. | Streak de victoires + points de Ligue. | Faible | **Faible** *(budget égal + ligue)* | Moy. | **V1.0B** *(juste après V1.0A)* |
| **12** | **Défense Fantôme Asynchrone** | Enregistre ta formation `5×9` ; d'autres joueurs l'attaquent avec un budget de zombies de leur ligue. | Jouer stratège zombie + ton jardin bosse hors-ligne. | Bilan de défenses réussies chaque matin (`J+1`). | Faible | **Faible** *(cap ligue)* | Élevée | **V1.1** *(avec Bio-Lab)* |
| **13** | **Défense en Équipe (Duo / 2v2)** | Parcelles voisines liées en coop ou 2v2 sur vagues synchronisées avec partage d'orbes/auras. | Vrai jeu d'équipe entre amis. | Levier viral pour inviter ses amis Roblox. | Faible | **Très faible** | Élevée | **V1.2** |
| **14** | **Clubs / Guildes de Jardiniers (`5–20`)** | Blason, objectif hebdomadaire commun et coffres partagés. | Appartenance et entraide entre amis/Discord. | Forte rétention `J+7` → `J+30`. | Faible | **Faible** | Élevée | **V1.2** |
| **15** | **Tournois Courts (`8` joueurs, `10 min`)** | 3 manches express d'élimination au Hub avec gradins et votes gratuits de fans. | Spectacle et trophée champion du serveur. | Grand moment communautaire / streams. | Faible | **Moyen** *(division Junior)* | Élevée | **V1.2** |

## 3.2 Détail des Vraies Interactions Multijoueurs (Coop & Rivalité Saine)

1. **Prêt d'Hybride Mercenaire entre Voisins *(V1.0A)* :** Tu poses un hologramme-clone de ton Hybride Star sur la « Case Invité » d'un voisin (ou sur alerte `🆘 Boss !`) pour `1` vague (`CD 5 min`). Anti-grief : opt-in proprio, zéro perte de plante, puissance plafonnée `+40 %` au palier hôte pour aider sans tout trivialiser. Gains : hôte sauvé ; aidant `+40 $` + `+1 ⚙️` (`cap 3/h`) + point Bon Voisin.
2. **Arrosage Croisé & Synergie de Quartier *(V1.0A)* :** Borne d'arrosage mutuel sur les parcelles voisines (`60` st) + bonus `+10 %` BrainCash si 2 voisins lancent une vague en même temps. 100 % positif, `CD 10 min/voisin`, `+25 $` + arrosage `60 s` + quête sociale.
3. **Boss Mondial Coopératif au Hub *(V1.0A)* :** Toutes les `15–20 min`, Colosse 3 phases au centre ; cap mobile `20–24` emplacements hybrides (1–2 clones/joueur, parcelle perso mise en pause propre), esquive des ondes de choc + noyaux d'énergie. PV scalés sur les joueurs actifs (`min 1`). Tout participant actif gagne `150 $` + `2 ⚙️` + Fragment Capsule ; Top 3 Dégâts gagne `+1 ⚙️` + Titre/Ligue.
4. **Objectif Commun de Météo Serveur *(V1.0A)* :** Jauge partagée sur `WeatherEventService` pendant `3 min` (ex. `120` zombies / `200` orbes) → déclenche `60 s` de Pluie d'Orbes ×2 + `+2 ⚙️` / Capsule pour tous les contributeurs actifs (toute élimination compte autant pour un débutant que pour un vétéran).
5. **Arène *Steal a Seed* v2 + Course aux Herbes (`90 s`) *(V1.0A)* :** `3` capsules (1 Mythique + 2 Rares) + Prime d'Escorte (`+1 ⚙️`), zéro vol sur parcelle privée ; Course `WeedZone` avec **Arrachage Coop à 2** sur `Crampon-Pousse` / `Truffe-Roi` (`×1,5` pour les deux).
6. **Concours d'Hybrides Esthétique (`90 s`) *(V1.0A)* :** 6 hybrides sur le podium du Hub sur thème aléatoire, vote serveur `30 s` (anti-auto-vote, réactions par icônes, `+30 $` aux votants, `200 $` + `3 ⚙️` + statue temporaire au gagnant).
7. **Duel de Défense `3 min` + Envoi de Zombies *(V1.0B — ✅ Décision #3 : Duel uniquement, zéro « Rival Ouvert »)* :** Opt-in volontaire, même séquence RNG de zombies, budget égalisé par ligue, possibilité d'envoyer un zombie spécial au rival (`Parkour`, `Infirmier`, `Catapulte`, `Roller`) contre `+15 %` d'orbes de match. **Strictement interdit sur les parcelles normales.** Gagnant : `120 $` + `2 ⚙️` + `+25` pts Ligue ; Perdant : `50 $` + `1 ⚙️` (`>= 60 s`) + conseil de contre.
8. **Défense Fantôme Asynchrone *(V1.1 avec Bio-Lab)* :** Snapshot validé serveur (`<= 12` plantes dans un budget de ligue) ; un challenger compose une escouade de zombies pour percer le jardin enregistré. Zéro perte réelle ; récompenses attaquant + rapport matinal du défenseur (`+30 $/défense`, cap `150 $/j`).
9. **Défense Duo / 2v2, Clubs & Tournois `8` Joueurs *(V1.2)* :** Vraie couche communautaire post-lancement une fois la base V1.0 solide.

---

# PARTIE 4 — ORDRE EXACT D'IMPLÉMENTATION & 6 DÉCISIONS VERROUILLÉES

## 4.1 Les 6 Décisions Créateur Verrouillées (16/12/2026)

| # | Décision | Statut | Choix verrouillé |
| :-: | :--- | :---: | :--- |
| **1** | **Mini-polish Boucle A avant Playtest 5 Inconnus** | ✅ **VALIDÉ** | **Oui :** pousse `~0,8 s`, `+1 ⚙️` garanti V1, Mini-Boussole, déplacer plante entre vagues, recyclage graine → `+1 ⚙️`, sons/VFX d'organes → **puis** Playtest 5 Inconnus **après**. |
| **2** | **Noyau Multijoueur V1.0 (séquencé)** | ✅ **VALIDÉ** | **V1.0A :** Boss Mondial coop, Objectif Météo, Entraide/Prêt d'hybride, Arène v2, Course Herbes, Concours d'Hybrides, Défi du Jour, Ligues hebdo. **V1.0B (juste après V1.0A selon temps/stabilité) :** Duel `3 min`. **Post-lancement (V1.1+) :** Défense Fantôme, Clubs, 2v2. |
| **3** | **Envoi de Zombies chez un Rival** | ✅ **VALIDÉ** | **Duel `3 min` uniquement au début** (aucun « Rival Ouvert » entre voisins). |
| **4** | **Zéro Lootbox Robux** | ✅ **VALIDÉ** | **100 % achats directs** (Passe de Saison, Skins, Variations B/C, Confort, Cadeau Météo Serveur) + `PolicyService` + `ProcessReceipt` idempotent. |
| **5** | **Pouvoir Actif « Coup de Jus / Survoltage »** | ✅ **VALIDÉ** | **Oui, mobile-first :** jauge claire `0→100 %` → `1` tap sur 1 plante → gros effet `4 s` (conforme Charte Juice Niv. 4). |
| **6** | **Seuil d'Expansion pré-V1.0** | ✅ **VALIDÉ (Option B)** | **Roster complet avant V1.0 :** **`21` plantes + `25` zombies + `10` herbes qui crient** intégrés par lots propres (`Lot 1` → Playtest 2 intermédiaire → `Lots 2–3` → équilibrage global `E5`), **puis** V1.0A → V1.0B → Monétisation `45` → Publication V1.0. |

## 4.2 Séquence Exacte en 5 Temps
1. **Phase 1 — Mini-Polish Boucle A *(prochaine étape, avant Playtest 5 Inconnus)*** → `6` petits correctifs première impression (`~0,8 s` pousse, `+1 ⚙️` V1, Mini-Boussole, déplacer plante, recyclage `+1 ⚙️`, sons/VFX organes) → **🎯 Jalon Bêta 1 (Playtest 5 Inconnus)**.
2. **Phase 2 — Expansion Complète Boucle B (`PLAN_05` `E1–E5`)** → `15` nouvelles plantes (`→ 21`), `15` nouveaux zombies (`→ 25`), `10` herbes qui crient, **Coup de Jus `4 s`**, Synergies d'Organes, Hors-Ligne lié à l'armée réelle, Vue Explosée Codex, Contre conseillé `GameOverUI`, virtualisation UI, **🎯 Jalon Bêta 2** après Lot 1, puis Lots 2–3 & équilibrage final `E5` (en respectant strictement `CHARTE_JUICE_VFX_ANIMATIONS.md`).
3. **Phase 3 — Boucle C Pré-Lancement (`PLAN_04` `41–50`)** → **V1.0A** (Entraide/Prêt d'hybride, Boss Mondial, Objectif Météo, Arène v2, Course Herbes, Concours d'Hybrides, Défi du Jour, Ligues Hebdo) → **V1.0B** (Duel `3 min` + Envoi de zombies uniquement en Duel) → **Monétisation `45`** (`PolicyService`, `ProcessReceipt`, 100 % achats directs, Passe de Saison) → QA `46–49` → **Publication V1.0 (`50`)**.
4. **Phase 4 — Post-Lancement (`V1.1 → V1.3`)** → `V1.1` Bio-Lab Plantes-Zombies + Défense Fantôme asynchrone • `V1.2` Clubs/Guildes + Défense Duo/2v2 + Tournoi `8` joueurs • `V1.3` Trade sécurisé + Abonnement mensuel + Décos/Emotes/Saisons 2–4.
5. **Phase 5 — Interdits Absolus (Jamais)** → Jamais de vol sur parcelle privée • Jamais d'invasion forcée hors Duel • Jamais de stats payantes en PvP/Classement • Jamais de lootbox Robux • Jamais de paywall/attente bloquante `10–30 min` • Jamais de classement plat sans ligues • Jamais de Social/Monétisation avant le Playtest 5 Inconnus.

## 4.3 Sélections Clés & Parades Risques
- **Top 3 à coder en premier :** `1.` Mini-polish Boucle A (`avant Playtest 1`) • `2.` Lot 1 Expansion + `10` Herbes + Coup de Jus `4 s` • `3.` Cycle Hub Vivant (Boss Mondial + Objectif Météo + Prêt d'Hybride + Arène v2).
- **Top 3 les plus rentables (propres) :** `1.` Passe de Saison (`399 R$`) • `2.` Cadeaux Météo Serveur (`99–149 R$`) • `3.` Pack Démarrage (`99 R$`) + Pass Mega-Labo (`249 R$`) + Skins/Variations B–C (`79–299 R$`).
- **Top 3 les plus fun en compétition :** `1.` Duel `3 min` + Envoi de Zombies • `2.` Boss Mondial Coop + Concours d'Hybrides `90 s` • `3.` Ligues Hebdomadaires + Défense Fantôme (`V1.1`).
- **Risques critiques maîtrisés :** Scope creep (séquençage `Boucle A → B → V1.0A → V1.0B → V1.1`), Perf Boss Mondial mobile (cap `20–24` emplacements + Charte Juice Niv. 4 `Élevé`/`Léger`), Serveurs peu peuplés (scaling dynamique `min 1` + Défi du Jour solo), Conformité Roblox (`0` lootbox Robux + `PolicyService` + `ProcessReceipt` idempotent).
