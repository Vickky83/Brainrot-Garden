# Sous-Plan 04 — Manette, Social, Live-Ops, Monétisation, QA Finale & Lancement V1.0 (Étapes 41 à 50)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Statut :** ⏳ **Phases 9 & 10 — 10 étapes séparées (`41` à `50`, 1 validation par étape)** (`0 / 10`)  
> **Prérequis stricts (Post-Audit & Plan Directeur [PLAN_06](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md) — `6/6` décisions validées le 16/12/2026) :**  
> 1. **Phase 1 (Mini-polish Boucle A)** + **🎯 Jalon Bêta 1 (Playtest 5 Inconnus)** validés,  
> 2. **Sous-Plan 05 ([PLAN_05](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_05_EXPANSION_PLANTES_ZOMBIES_BOUCLE.md))** validé en **roster complet (Décision #6 Option B ✅)** : **`21` plantes + `25` zombies + `10` herbes qui crient** + **Coup de Jus `4 s` (Décision #5 ✅)** + **🎯 Jalon Bêta 2** + **Équilibrage Complet (`E5`)**.  
> 3. **Charte Sensorielle Obligatoire :** Chaque nouveau VFX, animation, son ou effet de ce sous-plan (Boss Mondial, Prêt d'Hybride, Concours, Duel, Skins) respecte [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) (**Version B — Niveau 4 « Abusé contrôlé »**).  
> *(Règle d'audit : ne jamais lancer le social avancé `42–44` ni la monétisation `45` tant que la boucle de gameplay complète n'est pas validée par des joueurs.)*

---

## 📊 Vue d'Ensemble du Sous-Plan 04

| Phase | Étapes | Contenu | Statut |
| :--- | :--- | :--- | :---: |
| **Phase 9 — Manette, Multijoueur (`V1.0A → V1.0B`) & Monétisation Propre** | **41–45** | `41` Manette • `42–43` Entraide, Arrosage & **Prêt d'Hybride** • `44A` **Noyau V1.0A** (Boss Mondial Coop, Objectif Météo, Arène v2, Course Herbes, Concours d'Hybrides, Défi du Jour, Ligues hebdo) • `44B` **Palier V1.0B** (**Duel `3 min` + Envoi de zombies uniquement en Duel**) • `45` **Monétisation 100 % achats directs** (`0` lootbox Robux, Passe de Saison, `PolicyService`, `ProcessReceipt`) | ⏳ À faire |
| **Phase 10 — QA Finale & Lancement V1.0** | **46–50** | `MicroProfiler` + 3G/4G 200 ms, Analytics + `ConfigService` + Codes Promo, Unit Tests `21` plantes + Stress 15 min, Storefront, Publication V1.0 & **Playtest Phase 3 (Post-Lancement)** | ⏳ À faire |
| **Post-Lancement V1.1–V1.3** | **V1.1+** | `V1.1` **Bio-Lab Plantes-Zombies & Défense Fantôme asynchrone** • `V1.2` **Clubs/Guildes, Défense Duo/2v2 & Tournoi 8 joueurs** • `V1.3` **Trade sécurisé (`IsPaidItemTradingAllowed`), Abonnement & Saisons 2–4** | 🧊 Post-V1.0 |

---

## Phase 9 — Manette, Social, Live-Ops & Monétisation (Étapes 41 à 45)

### Étape 41 — Passe Finale Manette (`PreferredInput`) & QA Multi-Écrans
- **Objectif :** Finaliser la jouabilité Manette / Console avec toutes les plantes intégrées (`11–21` espèces), les décors Blender et le Labo Radial.
- **Livrables :** Mapping complet `InputAction` / `InputBinding` (navigation radiale du Labo d'Organes, placement par case au joystick, boutique/menu/paramètres) + audit multi-résolutions Smartphone `800×360` / iPhone / iPad / PC / Console.
- **Validation :** Parcours complet manette de la parcelle au Labo sans aucune zone bloquée ni chevauchement UI.

### Étape 42 — Visite de Parcelles Voisines, Arrosage Croisé & Votes Vitrine Porche *(V1.0A)*
- **Objectif :** Transformer les 20 parcelles voisines (`60` st d'écart) en vrai quartier vivant où les joueurs interagissent positivement.
- **Livrables :** Téléporteur / panneau rapide vers les parcelles voisines, **Borne d'Arrosage Mutuel** (`+25 $` + `60 s` arrosage, `CD 10 min`), **Synergie de Quartier** (`+10 %` cash quand 2 voisins combattent en même temps), **Vitrine d'Hybride Star** sur le porche + bouton `👍 J'aime` (`+10 $` visiteur, cap `1/jour`, plantation strictement verrouillée au propriétaire).
- **Validation :** Joueur B arrose et vote chez A avec bonus mutuel sans jamais pouvoir modifier les plantes de A.

### Étape 43 — Prêt d'Hybride Mercenaire & Coup de Pouce Voisin *(V1.0A — Trade reporté V1.3)*
- **Objectif :** Permettre une entraide spectaculaire en plein combat sans aucun risque de vol ni de duplication.
- **Livrables :** **Prêt d'Hybride Mercenaire** (hologramme-clone de son Hybride Star posé sur la « Case Invité » d'un voisin pour `1` vague sur demande `🆘 Boss !`, opt-in propriétaire, cap puissance `+40 %`, `+40 $` + `+1 ⚙️` cap `3/h` pour l'aidant) + Coup de Pouce quotidien serveur.
- **Validation :** Prêt testé en vague Boss sans transfert/duplication de graine et opt-in/retrait fonctionnel.

### Étape 44A — Noyau Multijoueur & Compétition Saine *(Palier V1.0A — Décision #2 ✅)*
- **Objectif :** Rassembler les 20 joueurs autour d'un cycle d'événements Hub toutes les `10 min` et d'une compétition juste qui protège les débutants.
- **Livrables (détails dans [PLAN_06](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md)) :**
  - **Boss Mondial Coopératif** au Hub (scaling dynamique `min 1` joueur, cap mobile `20–24` emplacements plantes, récompense garantie à tous les participants + Top 3 dégâts) ;
  - **Objectif Commun de Météo Globale** + **Restock Boutique synchronisé** ;
  - **Arène *Steal a Seed* v2** (`3` capsules + Prime d'Escorte `+1 ⚙️`, zéro vol privé) & **Course aux Herbes Criardes (`90 s` + Arrachage Coop à 2)** ;
  - **Concours d'Hybrides Esthétique (`90 s`, podium Hub + vote serveur)** ;
  - **Défi du Jour** (même vague, budget égalisé) & **Ligues Hebdomadaires par niveau** (poules de `20`) + Classements Hebdo/Saison/Tranches Rebirth.
- **Validation :** `60 FPS` mobile `800×360` sur Boss Mondial (`Highlight <= 5`, `< 2 Ko/s`), scaling 1–20 joueurs vérifié, récompenses distribuées sans exploit.

### Étape 44B — Duel de Défense Express `3 min` & Envoi de Zombies *(Palier V1.0B — Décisions #2 & #3 ✅)*
- **Objectif :** Ajouter une compétition directe fun et propre juste après la stabilisation du noyau `V1.0A` *(ou en patch V1.05 si le planning/bugs le demandent)*.
- **Livrables :** Match volontaire `3 min` sur seed RNG identique à budget égalisé par ligue, avec **Envoi de Zombies spéciaux exclusivement réservé au Duel** (contre `+15 %` d'orbes de match ; **aucun mode « Rival Ouvert » entre parcelles normales** pour zéro harcèlement).
- **Validation :** Deux joueurs complètent un Duel `3 min` synchronisé sans perte sur parcelle personnelle ni désynchronisation.

### Étape 45 — Monétisation Responsable (`100 %` Achats Directs, Zéro Lootbox Robux & `PolicyService` — Décision #4 ✅)
- **Objectif :** Intégrer une monétisation cosmétique/confort forte mais propre, sans pay-to-win ni aucune lootbox Robux.
- **Livrables (catalogue classé dans [PLAN_06](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md)) :**
  - **`PolicyService:GetPolicyInfoForPlayerAsync`** obligatoire au join (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) + **`ProcessReceipt`** strictement idempotent (`PurchaseHistory` DataStore) ;
  - **Zéro capsule/roue aléatoire en Robux** : uniquement **Passe de Saison** (`399 R$`, piste gratuite + Premium 30 paliers), **Pack de Démarrage** (`99 R$`), **Pass Mega-Labo** (`249 R$`), **Pass Aimant Turbo** (`149 R$`), **Pass VIP** (`399 R$`), **Cadeaux Météo Serveur** (`99–149 R$`), **Skins de Parcelle/Labo** (`129–299 R$`) et **Variations B/C** (`79–149 R$`) créés via Open Cloud.
- **Validation :** Simulation `MarketplaceService` idempotente, vérification `PolicyService` et `0` bonus de combat en PvP/Classement confirmés.

---

## Phase 10 — QA Finale 20 Joueurs, Analytics & Lancement V1.0 (Étapes 46 à 50)

### Étape 46 — Profilage Final Mémoire/CPU (`MicroProfiler`) & Tests Réseau/Latence 3G/4G (`rbx-network-simulator`)
- **Objectif :** Vérifier la tenue à `58–60 FPS` clients / `Heartbeat < 8 ms` et la tolérance aux pings `200 ms` avec `11–21` plantes, les nouveaux zombies, les VFX, les animations « Vie du Monde » et 20 parcelles pleines.
- **Livrables :** Audit `rbx-scene-analysis` + `MicroProfiler` sur 20 parcelles pleines (en `Élevé` puis `Léger`), vérification virtualisation UI (`CodexUI`/`MachineUI`), et tests latence `4G/LTE` / `3G`.
- **Validation :** `Heartbeat < 8 ms`, `< 2 Ko/s` réseau visuel, `Highlight <= 5`, zéro blocage UI sous `200 ms`.

### Étape 47 — Analytics, Live-Ops (`ConfigService`) & Codes Promo (`🎁 Codes`)
- **Objectif :** Suivre précisément les taux de rétention (`D1 >= 20–25 %`, `D7 >= 8–11 %`) et ajuster l'équilibrage en direct sans republication.
- **Livrables :** Entonnoir complet `LogOnboardingFunnelStepEvent` (*60 s → 1re plante → 1re vague → 1re greffe → Boss V5 → Rebirth*), constantes équilibrées via `ConfigService`, et **Codes Promo (`🎁 Codes`)** sécurisés à usage unique côté serveur.
- **Validation :** Événements propres dans Studio et activation d'un code promo vérifiée une seule fois.

### Étape 48 — Tests Unitaires Luau (`21` Plantes) & Stress-Test 15 min 20 Parcelles
- **Objectif :** Verrouiller par tests automatisés toute la logique cœur (incluant la greffe 6 organes et les nouvelles capacités modulaires) et valider la stabilité prolongée.
- **Livrables :** Suite `rbx-unit-test` (`GeneticsSystem`, `PlantAbilities`, `ZombieMutationEngine`, `GameConfig`, `PlantAssembler`, `UIThemeAssets`, `VFXConfig`) + session QA de 15 minutes simulant reconnexions en pleine vague, `UpdateAsync`, greffes concurrentes et changements de biome.
- **Validation :** `100 %` des tests unitaires verts, `selene` & `stylua` à `0` erreur, zéro fuite mémoire/instances (`VFXManager.GetActiveVFXCount() == 0`).

### Étape 49 — Préparation Storefront (Icône, Miniatures, Description FR, Max Players = 20, Sauvegarde Finale)
- **Objectif :** Préparer la vitrine publique centrée sur la promesse *« Fabrique ta plante monstre pièce par pièce et elle se bat pour toi »*.
- **Livrables :** Icône + captures vitrine (rendus Blender + scènes Studio + Labo Radial + hybrides spectaculaires), description française claire, vérification finale *Max Players = 20*, sauvegarde de version Roblox Studio propre.
- **Validation :** Fiche de jeu complète prête et validée dans les paramètres Roblox.

### Étape 50 — Publication Publique V1.0 & 🎯 Playtest Boucle Phase 3 (Itérations Post-Lancement)
- **Objectif :** Lancer **Brainrot Garden V1.0** publiquement, valider l'expérience réelle en ligne et piloter les ajustements post-lancement par les vraies métriques.
- **Livrables :** Publication sur Roblox, test d'entrée depuis le client Roblox réel avec deux comptes (tutoriel 60 s + vague complète + greffe 6 organes + entraide voisine), suivi `D1 / D7` / entonnoir onboarding, et calendrier d'équilibrage live (`ConfigService`) + sortie des éventuelles Vagues 2–3 restantes de plantes.
- **Validation :** Session complète en serveur public validée sans erreur + tableau de bord Analytics actif.

---

## 🚀 Annexe Post-Lancement V1.1 → V1.3 (Hooks déjà prêts dans le code — Décision #2 ✅)
- **V1.1 — Bio-Lab Plantes-Zombies & Défense Fantôme Asynchrone :**
  - **Découpeuse / Four Bio-Chimique & Mixeur Chimique 3 Slots :** extraire des organes précis vers `organInventory` et créer des hybrides **Plantes-Zombies** (`zombieDna`, `bioLabQueue` déjà prêts en `schemaVersion = 3` + 5 sous-meshes séparables sur tous les zombies Fusion A).
  - **Défense Fantôme Asynchrone :** publier un snapshot validé de sa formation `5×9` (cap budget par ligue) et attaquer les jardins enregistrés d'autres joueurs avec une escouade de zombies.
- **V1.2 — Clubs / Guildes, Défense Équipe & Tournois :**
  - **Clubs de Jardiniers (`5–20` membres)** avec objectifs hebdomadaires communs, **Défense en Équipe (Duo / 2v2)** sur parcelles jumelées et **Tournois Courts `8` joueurs** au Hub.
- **V1.3 — Trade Sécurisé, Abonnement & Saisons 2–4 :**
  - **Échange / Trade sécurisé** (conditionné par `PolicyService.IsPaidItemTradingAllowed`), **Abonnement Mensuel « Jardinier Élite »**, Décorations de parcelle, Emotes/Poses & **+7 Catégories Esthétiques V1.1+** (*Vaporwave, Y2K, Kawaii, Steampunk…* bannières déjà prêtes depuis l'Étape 28).
