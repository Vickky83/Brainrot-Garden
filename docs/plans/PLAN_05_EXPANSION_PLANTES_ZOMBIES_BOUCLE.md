# Sous-Plan 05 — Expansion Roster (15 Plantes & Nouveaux Zombies), Vie du Monde & Finalisation Boucle B → C (Étapes E1 à E5)

> **Retour au Master Index :** [PLAN_50_ETAPES_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/PLAN_50_ETAPES_BRAINROT_GARDEN.md)  
> **Origine :** Créé suite à l'**Audit Complet du 16/12/2026** (lecture seule, `Jardin1212` `v152`) afin d'aligner les 15 nouvelles plantes, les futurs zombies miroirs, les animations d'ambiance et l'équilibrage final de la boucle de gameplay **avant** le social avancé (`42–44`), la monétisation (`45`) et la publication (`50`).  
> **Statut :** ⏳ **En attente de Phase 1 (Mini-polish Boucle A) + 🎯 Jalon Bêta 1 (Playtest 5 Inconnus) & du retour quota Nano Banana**  
> **Alignement Plan Directeur (`PLAN_06`, `6/6` décisions validées le 16/12/2026) :** [PLAN_06_BOUCLE_MONETISATION_COMPETITION.md](file:///c:/Users/steve/Desktop/Roblox/docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md) — **Décision #5** (Pouvoir Actif *« Coup de Jus / Survoltage »* `4 s` mobile-first) & **Décision #6 Option B** (roster complet **`21` plantes + `25` zombies + `10` herbes qui crient** intégré par lots propres et équilibré **avant** la V1.0).  
> **Dossiers de préparation sources (isolés du jeu) :**  
> - **15 Nouvelles Plantes :** [PLAN_15_NOUVELLES_PLANTES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/PLAN_15_NOUVELLES_PLANTES.md) • [PROMPTS_IMAGES_15_PLANTES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_plantes/PROMPTS_IMAGES_15_PLANTES.md) *(en pause quota : `176` uniques / `228` PNG)*  
> - **15 Nouveaux Zombies *(zéro mutation, préparation prête)* :** [PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md) • [MECANIQUES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md) • [CATALOGUE_ACCESSOIRES_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md) • [PROMPTS_IMAGES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PROMPTS_IMAGES_15_ZOMBIES.md) *(`0` image / `0` 3D générés à ce stade)*  
> - **10 Herbes qui Crient *(préparation prête)* :** [PLAN_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PLAN_10_HERBES_CRIARDES.md) • [CATALOGUE_PIECES_10_HERBES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/CATALOGUE_PIECES_10_HERBES.md) • [PROMPTS_IMAGES_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PROMPTS_IMAGES_10_HERBES_CRIARDES.md)

---

## 🎯 Principe Directeur (Règle de Boucle)

> **Le but n'est jamais d'ajouter du contenu pour ajouter du contenu.**  
> Chaque nouvelle plante et chaque nouveau zombie doit créer **une nouvelle décision tactique**, **une contre-stratégie lisible** ou **une vraie raison de revenir jouer** (J+1 / J+3 / J+7) au service de la promesse centrale :  
> ***« Fabrique ta plante monstre pièce par pièce et elle se bat pour toi. »***
>
> **Règle Obligatoire « Juice, VFX, Animations & Audio » ([CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md)) :**  
> Avant chaque nouveau modèle (`E2`, `E3`), chaque nouvelle animation, chaque VFX et chaque son (`E4`), relire obligatoirement la charte officielle **Niveau 4 (« Abusé contrôlé » — Version B)** et compléter ses **3 checklists obligatoires** (15 plantes, 15 zombies, 10 herbes). *Si un futur effet ne respecte pas la charte, il doit être corrigé ou justifié clairement dans le rapport.*

### Évolution de la Boucle en 3 Temps (A → B → C)
- **Boucle A *(corrigée en Étapes 33–34, validée au Playtest 1 — 5 inconnus)* :** 6 plantes corrigées, vraie greffe 6 organes chiffrée (`ComputeStats` + aperçu `Avant → Après`), récolte douce + orbes aimantés, Audio 3D + `SettingsUI` (`Élevé`/`Léger`), courbe V1–V5 juste (Boss V5 corrigé), `GameOver` pédagogique.
- **Boucle B *(ce sous-plan `E1 → E4`, validée au Playtest 2)* :** montée progressive de `6` à `11` puis `21` plantes + nouveaux zombies miroirs → composition stratégique sur la grille `5×9` (Tank + Soigneur + Buff + Contrôle + Sniper) et vraies contre-stratégies.
- **Boucle C *(ce sous-plan `E5`, finalisée avant Social `42–44` / Monétisation `45` / V1.0 `50`)* :** Micro (`1–5 min` : planter/défendre/greffer) + Méso (`15–30 min` : Boss, Météo Globale + Restock synchronisé, Arène ou entraide) + Macro (`J+1 → J+30` : Calendrier 7j, Hors-ligne calculé sur l'armée réelle, Quêtes, Codex `21` espèces, Rebirth `1–10`).

### Tri Strict en 4 Temps (pour ne jamais équilibrer trop tôt)
1. **Dès maintenant *(Étapes 33–34, avant Playtest 1)* :** greffe 6 organes réelle, collecte douce + orbes aimantés, Audio 3D + `SettingsUI`, nerf Boss V5 / lissage V3, fixes mobile HUD `800×360`, `GameOver` pédagogique, rééquilibrage `WeedZone` vs Boutique.
2. **À l'arrivée des 15 nouvelles plantes *(E4)* :** moteur modulaire de capacités/auras dans `CombatEngine`, virtualisation UI (`CodexUI`/`MachineUI`), conseils tactiques dans `WavePreviewUI`.
3. **À l'arrivée des nouveaux zombies *(E3–E4)* :** vagues `6–20+`, zombies miroirs (soigneurs, sauteurs longue portée, lanceurs, briseurs d'armure) et mutations adaptatives V2.
4. **À équilibrer à la fin *(E5, quand tout est réuni)* :** tous les prix, dégâts, cadences, PV, temps de pousse, fréquence des Boss, valeur des `⚙️ Organes`, courbe `BrainCash` V1–V20+, Rebirth `1–10` et récompenses sociales.

---

## 📊 Vue d'Ensemble du Sous-Plan 05

| Étape | Chantier | Livrable clé | Gate de Validation | Statut |
| :---: | :--- | :--- | :--- | :---: |
| **E1** | **Fin des Images des 15 Nouvelles Plantes** *(retour quota Nano Banana)* | 3 vues refaites (`01`, `08`, `09`) + `~102` vues manquantes (`09..15`) + `3` planches comparatives 5×5 + verrouillage A/B/C | 100 % des vues exploitables pour la 3D, 0 doublon bloquant | ⏳ Pause quota |
| **E2** | **Fabrication 3D Isolée des 15 Plantes (`/swarm` Blender 5.3)** | 3 lots isolés (`< 4 500` tris/plante, `6` organes, `Head` enfant de `Core`, pivots & sockets prêts, archétypes d'anim) — *sans intégration prod* | 15/15 `.glb` `10/10` QA PASS, rendus 4 vues + turntable + test hybrides Blender | ⏳ À faire |
| **E3** | **Images & Fabrication 3D Isolée des 15 Nouveaux Zombies (`docs/preparation_15_zombies/`)** | Kit `7` accessoires réutilisables (`zombie_kit.py`) + 15 espèces distinctes sans mutation (`17` os Fusion A lisse, 5 sous-meshes + `Equip_*`, dont Mini-Boss `ZombieTitanChantier` V8/12/16+) — **Trio #1 d'abord** (`ZombieInfirmier`, `ZombieCatapulte`, `ZombieParkour`) | `17` vues/zombie + `3` planches 5×5 validées puis `.glb` `10/10` QA PASS + `6` clips Slerp partagés vérifiés | ⏳ Prépa ✅ / 0 image |
| **E4** | **Intégration par Vagues + `PlantAbilities` / `ZombieAbilities` + Vue Explosée & Passe « Vie du Monde »** | Intégration Vague 1 (`+5` plantes → `11` + Trio Zombie #1 `Infirmier`/`Catapulte`/`Parkour` → `13` zombies), puis Lots 2–4, virtualisation UI, vue explosée Labo/Codex + animations environnement/mauvaises herbes/`SpinDNA`/`PorchMachine` | `60 FPS` 20 parcelles & mobile, `Highlight <= 5`, `0` erreur console/selene | ⏳ À faire |
| **🎯** | **Jalon Bêta 2 — Playtest Boucle Phase 2 (Itération Post-Bêta)** | Session testeurs sur **Boucle B (`11–21` plantes + nouveaux zombies)** + patch d'ajustements issus des retours terrain | Rapport retours joueurs + correctifs synergies/lisibilité validés | 🎯 Jalon |
| **E5** | **Finalisation & Équilibrage Complet (Boucle C)** | Calibrage final prix/DPS/PV/vagues/boss/organes/hors-ligne/Rebirth `1–10` sur l'ensemble réuni | `EconomySimulator` étendu `0` échec + courbe V1–V20+ fluide sans mur injuste | ⏳ À faire |

---

## Étape E1 — Fin des Images des 15 Nouvelles Plantes *(dès retour quota Nano Banana)*
- **État exact vérifié par SHA256 le 16/12/2026 :** `228/330` PNG sur disque (`69,1 %`) = **`176` images uniques réelles** + `52` copies exactes (`15/15` `fiche_variations.md` présentes, `0` image maître globale).
- **Checklists obligatoires :**
  - [ ] **Refaire les 3 vues défectueuses :**
    1. `09_OrchideeAimant/vue_trois_quarts_arriere.png` *(aimant U inversé + casque coupé)*,
    2. `08_CitrouilleBunker/vue_trois_quarts_arriere.png` *(angle dos pur ne montrant pas le bouclier)*,
    3. `01_MentheChill/vue_profil_gauche.png` *(gobelet manquant)*.
  - [ ] **Générer les `~102` vues manquantes (`~65–85` appels API) :**
    - `09_OrchideeAimant` (`2` vues : `variation_C_explosee`, `planche_variations`),
    - `10_MaisPopcorn` (`11` vues),
    - `12_LotusCristal` (`13` vues),
    - `11_AnanasBass`, `13_BananeGlissade`, `14_RafflesiaToxique`, `15_DragonfruitOmega` (`19` vues chacune — leurs 3 PNG actuels sont 1 seule image dupliquée 3×).
  - [ ] **Générer `3` planches comparatives de 5 plantes** pour vérifier l'échelle, la lisibilité de loin et la cohérence palette avec les 6 plantes actuelles.
  - [ ] **Règle Variations A / B / C verrouillée *(Décision 3B très encadrée — validée par le créateur)* :**
    - **Même maillage de base** pour A, B et C (**jamais** de nouveau corps complet ni de modèle séparé entier).
    - Couleurs, textures PBR `512×512` et VFX différents selon la variation.
    - **Petits accessoires 3D optionnels autorisés sur `Hat` / `Core` / `Stem`** uniquement quand ils renforcent vraiment l'identité de la variation (ex. peignoir/serviette/concombre `02_AloeDocteur`, visière/langue `03_PimentTurbo`, ruban `04_BambouSniper`, lunettes `05_OignonPleureur`, nœud papillon `06_TrefleStonks`).
    - **Contraintes strictes :** accessoires légers (budget mobile respecté), lisibles de loin, zéro clipping, avec petite animation ou mouvement lié à la plante.

---

## Étape E2 — Fabrication 3D Isolée des 15 Nouvelles Plantes (`/swarm` Blender 5.3)
- **Principe :** Fabrication 100 % isolée dans Blender (`blender/assets/plants_v2/`) + export/QA vérifiés **sans toucher encore à la prod `Jardin1212`** tant que chaque lot n'est pas validé visuellement.
- **Règles techniques & Style 3D verrouillés (alignés avec [CHARTE_3D_PIPELINE.md](file:///c:/Users/steve/Desktop/Roblox/blender/CHARTE_3D_PIPELINE.md) et [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md)) :**
  - **Style 3D des nouvelles plantes :** rendu **plus lisse, cartoon propre** (`Shade Smooth`, volumes doux et nets — **pas de low-poly facetté**), **vraiment fidèle aux images de référence** (`plante_complete`, vues tous côtés, vue explosée/découpe des organes et variations). **Grosses formes et silhouette en 3D, micro-détails en texture PBR `512×512`** (écailles, grains, taches peints en texture).
  - **Budget mobile & découpe greffe :** **`< 4 500` tris par plante complète si possible**, `6` organes **bien séparés** (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) pour la greffe et la vue explosée, orientation **`+X`**, socle **`minY = 0`**, échelle `1 / 0.28` (`3.5714x`).
  - **Variations A / B / C (`3B` très encadré) :** même maillage de base + textures `512×512`/couleurs/VFX + **petits accessoires 3D optionnels légers sur `Hat`/`Core`/`Stem`** (ex. peignoir/serviette/concombre `02`, visière/langue `03`, ruban `04`, lunettes `05`, nœud papillon `06`), lisibles de loin, sans clipping, avec petit mouvement lié à la plante (**jamais** de nouveau corps complet ni de modèle séparé entier).
  - **Hiérarchie rig verrouillée :** `Root → Base → Stem → Limbs / Core → Head → Hat` (**`Head` enfant de `Core`**), pivots et points d'attache `Attach_*` / `Muzzle_*` / `Orb_Top` propres préparés en Blender ; animations finalisées dans Roblox Slerp après intégration en **mutualisant par archétypes** (Tireur, Tank, Soigneur, Lancer/Zone, Soutien) pour ne pas faire exploser `PlantAnimationClips.luau` (`123 Ko` déjà pour 6 plantes).
  - **Sous-objets mobiles à séparer dès la 3D :** mâchoire (`07`), chapeau/dôme (`05`, `10`, `12`, `15`), bras/enceintes/aimant (`02`, `03`, `04`, `09`, `11`), anneau/roues (`13`), ainsi que les petits accessoires mobiles de variations `B/C` (`ruban`, `visière`, `serviette`, etc.).
  - **Pièges anatomiques à corriger dès la modélisation :** relier par l'arrière les `Head` en 2 moitiés (`05`, `07`, `11`), résoudre le conflit casque `Hat` vs aimant `Head` (`09`) et diadème `Hat` devant `Head` (`12`), garder l'axe vertical droit malgré la courbe (`13`), raccourcir la sarbacane (`04`), limiter à `6–8` dents propres (`07`), borner la largeur `<= 5,5` studs (`08`, `14`), et garantir des faces fermées propres sur les coupes d'organes pour la **vue explosée 3D en jeu**.
- **Ordre de fabrication 3D en 3 lots :**
  - [ ] **Lot 1 — Prioritaire & Prêt dès validation *(plus fort impact gameplay)* :**
    1. `01_MentheChill` *(Gel)* → 2. `02_AloeDocteur` *(Soin)* → 3. `03_PimentTurbo` *(Boost cadence)* → 4. `06_TrefleStonks` *(Économie/Aimant)* → 5. `04_BambouSniper` *(Anti-bouclier)*.
  - [ ] **Lot 2 — Mécaniques moyennes *(après retouche vue `08`)* :**
    6. `05_OignonPleureur` → 7. `08_CitrouilleBunker` → 8. `07_DioneeCroqueuse`.
  - [ ] **Lot 3 — Plantes complexes *(après fin quota `09..15`)* :**
    9. `10_MaisPopcorn` → 10. `11_AnanasBass` → 11. `12_LotusCristal` → 12. `09_OrchideeAimant` → 13. `13_BananeGlissade` → 14. `14_RafflesiaToxique` → 15. `15_DragonfruitOmega`.

---

## Étape E3 — Images & Fabrication 3D Isolée des 15 Nouveaux Zombies (`docs/preparation_15_zombies/`)
- **Objectif :** Empêcher que les 15 nouvelles plantes écrasent les vagues existantes en introduisant **15 espèces distinctes de zombies (zéro nouvelle mutation)** pensées en contre-stratégies exactes face aux 21 plantes (6 actuelles + 15 nouvelles).
- **État actuel vérifié :** les **4 fichiers de préparation** sont terminés dans `docs/preparation_15_zombies/` ([PLAN_15_NOUVEAUX_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PLAN_15_NOUVEAUX_ZOMBIES.md), [MECANIQUES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md), [CATALOGUE_ACCESSOIRES_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md), [PROMPTS_IMAGES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/PROMPTS_IMAGES_15_ZOMBIES.md)), avec **`0` image générée et `0` modèle 3D fabriqué** à ce stade.
- **Pipeline strict (conforme à [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md)) :** style **lisse cartoon propre** (Fusion A moderne, jamais low-poly facetté), **rig canonique `17` os** (`Root` + `16` deform bones), **5 sous-meshes séparables** (`Mesh_Head`, `Mesh_Hat`, `Mesh_Torso`, `Mesh_Arms`, `Mesh_Legs` — Hook V1.1 Bio-Lab) + 6e objet séparable optionnel `Equip_*` (`Equip_FridgeDoor`, `Equip_PotHat`, `Equip_MirrorShield`, `Equip_VaultPole`), `4 200–5 400` tris (`< 6 500` Mini-Boss), face `-X`, `minY = 0`, `0` transparence empilée, `SurfaceAppearance` compatible flash teinte `0 Highlight`, variations A/B/C façon `3B` sur le même corps/rig, `17` vues/poses/vue explosée/variations par zombie + `3` planches comparatives 5×5, et **6 nouveaux clips Slerp partagés** (`ZHealCast`, `ZLobThrow`, `ZPoleVault`, `ZRamCharge`, `ZSlamDrill`, `ZSpecialCast`).
- **Ordre d'exécution en 4 lots (Images 17 vues + 3 planches 5×5, puis Kit 7 accessoires + 3D isolée) :**
  - [ ] **Étape 0 (3D, 1 fois pour tous) :** Modéliser les **7 familles d'accessoires réutilisables** de [CATALOGUE_ACCESSOIRES_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/CATALOGUE_ACCESSOIRES_ZOMBIES.md) sur `zombie_kit.py` (`Kit_BackHarness`, `Kit_SportSneaker`, `Kit_HeavyBoot`, `Kit_UtilityBelt`, `Kit_FrontPanel`, `Kit_HelmetMount`, `Kit_GoggleMount`).
  - [ ] **Lot 1 — Trio Prioritaire #1 *(miroir direct de la Vague 1 des 5 nouvelles plantes)* :**
    1. **`01_ZombieInfirmier`** *(Soigneur — Vague 6+, contré par `BambouSniper` / `RafflesiaToxique`)*,
    2. **`02_ZombieCatapulte`** *(Lanceur arrière Feu — Vague 7+, contré par `AloeDocteur` / `CitrouilleBunker` / `BambouSniper` / `MentheChill`)*,
    3. **`03_ZombieParkour`** *(Sauteur à la perche — Vague 6+, contré par `MentheChill` / `BananeGlissade` / `CitrouilleBunker`)*.
  - [ ] **Lot 2 — Blindés, Chargeur & Élémentaires :** `05_ZombieChefMetal` *(V6+)* → `04_ZombieBelier` *(V8+)* → `06_ZombieBarilTox` *(V9+, anti-soin)* → `07_ZombieCryo` *(V9+, gel)*.
  - [ ] **Lot 3 — Mobilité, Économie & Soutien :** `08_ZombieRoller` *(V7+, change de ligne)* → `10_ZombieAspiCash` *(V7+, pilleur d'orbes)* → `12_ZombieTambour` *(V8+, aura vitesse non cumulable)* → `09_ZombieRuche` *(V10+, essaim 3 lignes, cap `6` drones/parcelle)*.
  - [ ] **Lot 4 — Spéciaux de Fin de Vague & Mini-Boss Intermédiaire :** `11_ZombieMiroir` *(V10+, renvoie tirs droits)* → `13_ZombieFumee` *(V11+, halo léger sans brouillard opaque)* → `14_ZombieGigogne` *(V11+, division 1→2 sans boucle)* → **`15_ZombieTitanChantier`** *(Mini-Boss Vagues `8 / 12 / 16+`, `6,2` studs, `< 6 500` tris)*.

---

## Étape E4 — Intégration Incrémentale par Vagues + Moteur Capacités + Passe « Vie du Monde »

### 1. Architecture Propre & Règle Organe vs Espèce *(anti-casse)*
- **Séparation stricte :**
  - **Compétence signature d'espèce** portée par **`Core`** (ou `primaryId`).
  - **Effets simples en greffe :** `Base` = rendement, `Stem` = PV, `Limbs` = cadence + type de tir, `Core` = dégâts + passif espèce, `Head` = élément simple, `Hat` = trait simple. **Un organe greffé ne copie jamais toute la mécanique complexe d'une autre espèce.**
- **Refactorisation légère avant injection des 15 plantes + 15 zombies :**
  - [ ] Extraire les capacités spéciales des plantes de `CombatEngine.luau` (`3 435` L) vers un registre modulaire **`src/server/modules/PlantAbilities.luau`** (auras bornées, cooldowns serveur, anti-cumul infini).
  - [ ] Créer son module miroir **`src/server/modules/ZombieAbilities.luau`** (selon [MECANIQUES_15_ZOMBIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/MECANIQUES_15_ZOMBIES.md) : réutilisation `shieldHp`/`Equip_*`, `stunTimer`, `summonCount` + briques simples `HealAlly`, `ZombieLob`, `PoleVault`, `RamCharge`, `AntiHealSplash`, `LaneSwitch`, `StealOrb`, `ReflectShot`, `HypeAura`, `SmokeDodge`, `DrillSlam`, ticks serveur `0,25–0,35 s`, cap `6` mini-drones/parcelle, `0` nouveau `Highlight`, `UnreliableRemoteEvent` `<= 95` st).
  - [ ] Ajouter la **virtualisation UI / pooling** dans `CodexUI.luau` (`21 × 11 = 231` cases) et `MachineUI.luau` (limiter les `ViewportFrame` à la vue active pour éviter OOM/freezes mobile).

### 2. Tableau des 15 Mécaniques & Garde-Fous d'Équilibre
| Vague d'intég. | Plante | Catégorie mécanique | Garde-fou d'équilibre obligatoire |
| :---: | :--- | :--- | :--- |
| **Vague 1 *(Pré-V1.0)*** | `01_MentheChill` | Existante (`SHOOTER` + `Gel`) | Dégâts faibles compensés par le ralentissement ; contré par `Antigivre`. |
| **Vague 1 *(Pré-V1.0)*** | `04_BambouSniper` | Variante facile (`Perforant` existant) | Cadence lente, cible prioritairement boucliers/soigneurs. |
| **Vague 1 *(Pré-V1.0)*** | `06_TrefleStonks` | Variante + aura | Cap **`1` aura par ligne** (anti-inflation BrainCash). |
| **Vague 1 *(Pré-V1.0)*** | `02_AloeDocteur` | Nouvelle simple (soin zone) | Soin borné **`15–25 PV / 4 s`** (évite les Tanks immortels). |
| **Vague 1 *(Pré-V1.0)*** | `03_PimentTurbo` | Variante + buff voisins | Non cumulable, plancher cadence **`>= 0,25 s`**. |
| **Vague 2** | `05_OignonPleureur` | Nouvelle moyenne (recul) | Cooldown `5–6 s` + immunité Boss au recul. |
| **Vague 2** | `08_CitrouilleBunker` | Nouvelle moyenne (bouclier arrière) | Bouclier sur plante derrière avec cooldown `12–15 s`. |
| **Vague 2** | `07_DioneeCroqueuse` | Nouvelle moyenne (mêlée) | Gros burst perce-armure + `4–5 s` mastication, ne one-shot pas les Boss. |
| **Vague 2** | `10_MaisPopcorn` | Nouvelle moyenne (stun zone) | Stun `1` tir sur `4` + immunité `3 s` anti-perma-stun. |
| **Vague 2** | `11_AnanasBass` | Nouvelle moyenne (onde 3 lignes) | Cadence lente `~2,5 s`, dégâts modérés. |
| **Vague 3** | `12_LotusCristal` | Nouvelle moyenne (amplif. zone) | Vulnérabilité **`+20 %` non cumulable**. |
| **Vague 3** | `09_OrchideeAimant` | **Simplifiée** | Gros burst anti-`shieldHp`/armure (`CD 7–8 s`) au lieu d'arracher les sous-meshes riggés. |
| **Vague 3** | `13_BananeGlissade` | **Simplifiée** | Flaque glissante temporaire (`6 s`, `1` max/plante) au lieu de pièges persistants complexes. |
| **Vague 3** | `14_RafflesiaToxique` | **Simplifiée** | Souffle court (`4 s` max) anti-soin `Regenerant`, **sans nuage opaque ni explosion en chaîne**. |
| **Vague 3** | `15_DragonfruitOmega` | **Simplifiée** | Buff avant plafonné `+15 %` non cumulable, débloqué fin de jeu / Rebirth 1. |

> **Objectif verrouillé avant lancement public V1.0 (`Étape 50`, Décision #6 Option B ✅) :** Intégrer le **roster complet (`21` plantes + `25` zombies dont le Mini-Boss `ZombieTitanChantier` + `10` herbes qui crient)** ainsi que le **Pouvoir Actif « Coup de Jus / Survoltage » (`4 s`, mobile-first — Décision #5 ✅)** et les **6 à 8 Synergies d'Organes** *avant* le lancement V1.0. L'intégration reste strictement **incrémentale par lots** : **Lot 1** (`+5` plantes → `11`, `+3` zombies → `13`, `10` herbes + Coup de Jus) → **🎯 Playtest Phase 2 intermédiaire** → **Lots 2–3 complets** (`21` plantes / `25` zombies) → **Équilibrage complet `Étape E5`** (`EconomySimulator` V1–V20+ + `Offline Harvest` lié à l'armée réelle).

### 3. Objectif Visuel Clé — Effet 3D « Plante en Découpe / Vue Explosée » en Jeu *(Labo + Codex + Naissance Hybride)*
- [ ] **Labo 3D (`OrganViewportPreview` / `MachineUI`) :** bouton / mode permettant d'ouvrir la plante en **6 organes séparés** (vue explosée lisible, chaque organe annoté/associé à son rôle : `Base` Rendement, `Stem` Vitalité, `Limbs` Cadence, `Core` Dégâts, `Head` Élément, `Hat` Trait spécial). *(Base à amorcer dès le polish Labo de l'Étape 33, puis généralisée aux `11–21` plantes en `E4`.)*
- [ ] **Séquence de Greffe Animée :** lors d'une greffe, **l'ancien organe sort**, **le nouveau arrive**, puis **la plante se réassemble** proprement avec flash ADN (`TweenService` client, 0 surcharge réseau).
- [ ] **Codex 3D (`CodexUI`) :** vue interactive permettant de basculer entre la **plante complète** et sa **version découpée / explosée** (avec virtualisation/recyclage du `ViewportFrame` pour rester fluide sur mobile).
- [ ] **Naissance d'une Hybride :** quand une nouvelle hybride naît (fusion ou 1re greffe majeure), **ses 6 pièces se rassemblent visiblement** dans une courte animation satisfaisante.

### 4. Passe « Vie du Monde » *(Animations Environnement, Mauvaises Herbes & ADN — Charte [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) obligatoire)*
- [ ] **10 Nouvelles Herbes + 4 Actuelles (`Assets.Weeds`) :** valider la checklist Herbe de `CHARTE_JUICE_VFX_ANIMATIONS.md` (anticipation hold `0.35 s` avec reset pivot strict si annulé, clone vrille squash-stretch compatible Hold + `ClickDetector`, profils `AudioConfig.WeedProfiles`) + ajouter côté client (`<= 90` studs, coupé en mode `Léger`) les personnalités d'attente légères (`HerbeHurlante`, `RonceBrainrot`, `MandragoreDoree`, `TruffeSkibidi` et futures herbes) + anim de pousse fluide.
- [ ] **Réaction ADN (`GeneticsMachine` Hub + `PorchMachine` parcelle) :** accélérer/illuminer brièvement l'hélice `SpinDNA` lors d'une greffe + léger feedback écran/pulsation sur `Mesh_PorchMachine`.
- [ ] **Ambiance légère Hub & Parcelles (budget mobile strict) :** balancement subtil herbes/fleurs proches (`<= 60` studs), lanternes du cimetière avec faible lueur sans explosion de `PointLight` (toujours `<= 5` `Highlight`, `60 FPS` mobile vérifié).

---

## 🎯 Jalon Bêta 2 — Playtest Boucle Phase 2 *(Itération Post-Bêta sur Boucle B)*
- **Quand :** immédiatement après l'intégration de la Vague 1 (ou des 3 vagues) de `E4`, **avant** le social avancé (`42–44`) et la monétisation (`45`).
- **Ce qu'on observe :**
  - Les joueurs comprennent-ils vite le rôle de chaque nouvelle plante et ses contre-stratégies ?
  - Les hybrides à `11–21` plantes créent-ils de vrais choix tactiques ou un déséquilibre évident ?
  - La lisibilité visuelle (VFX + 21 plantes + nouveaux zombies) reste-t-elle propre sur smartphone `800×360` ?
- **Sortie :** patch d'itération de boucle avant de verrouiller les chiffres définitifs en `E5`.

---

## Étape E5 — Finalisation & Équilibrage Complet de la Boucle C
- **Objectif :** Maintenant que plantes, zombies, boss, mutations, météo, arène et récompenses sont **tous ensemble**, calibrer les chiffres définitifs :
  - [ ] Courbe de prix, dégâts, cadences, PV, temps de pousse (`growTime` utilisé ou nettoyé), difficulté des vagues `1–20+` et fréquence des Boss.
  - [ ] Équilibre `BrainCash` + `⚙️ Organes` (`WeedZone`, Quêtes, Boss, Boutique vs Labo) et `Offline Harvest` calculé sur l'armée réelle du joueur.
  - [ ] Progression **Rebirth `1–10`** + objectifs courts (`1–5 min`), moyens (`15–30 min`) et longs (`J+1`, `J+3`, `J+7`).
  - [ ] Étendre `EconomySimulator.luau` pour simuler les mutations zombies, les nouvelles plantes et les vagues `1–20` (`0` échec).

---

## 📚 Références Meilleures Pratiques Retenues (Audit 16/12/2026)
- **Onboarding & lien visuel ↔ mécanique :** [Roblox Onboarding](https://create.roblox.com/docs/production/game-design/onboarding), [Onboarding Techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques), [Funnel Events](https://create.roblox.com/docs/production/analytics/funnel-events), [George Fan PvZ (GDC)](https://www.gamedeveloper.com/design/video-how-i-got-my-mom-to-play-through-i-plants-vs-zombies-i-).
- **Rétention `D1/D7` (`20–25%+` D1 / `8–11%+` D7) & Core Loops :** [Roblox Retention](https://create.roblox.com/docs/production/analytics/retention), [Benchmarks API](https://create.roblox.com/docs/cloud/guides/analytics/benchmarks), [Core Loops](https://create.roblox.com/docs/production/game-design/core-loops), [Design for Roblox](https://create.roblox.com/docs/production/game-design/design-for-roblox), [GameAnalytics 2025 Roblox Report](https://www.gameanalytics.com/reports/2025-roblox-report).
- **Comparables (*Grow a Garden*, *Plants vs Brainrots*, TD) & Monétisation tardive :** [RoCode Grow a Garden](https://www.rocode.app/guides/how-to-make-a-grow-a-garden-game), [GAG.gg Weather](https://gag.gg/guides/mutations-and-weather/), [RoCode Tower Defense](https://www.rocode.app/guides/how-to-make-a-tower-defense-game), [Roblox Monetization](https://create.roblox.com/docs/fr-fr/production/analytics/monetization).
