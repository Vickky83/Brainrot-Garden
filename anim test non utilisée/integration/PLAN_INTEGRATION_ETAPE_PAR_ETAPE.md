# Plan d'Intégration Étape par Étape — Refonte Animations (*NON APPLIQUÉ*)

> **Statut :** 🔒 **FEUILLE DE ROUTE STRICTEMENT NON APPLIQUÉE**  
> Ce document planifie l'intégration future dans `src/` après validation matinale de Victoria. **Aucun fichier de production (`src/`, `blender/`, `SESSION_HANDOFF.md`, `default.project.json`, place Studio `Jardin1212`) n'a été touché.**  
> **Sources de vérité préparées :** prototypes vérifiés (`263/263` assertions sous `lune 0.11.2`, `0` erreur `selene`/`stylua`) dans `docs/preparation_animations_belles/prototypes_luau/`, fiches `concurrence/01..10`, et index `storyboards/00_INDEX_STORYBOARDS_ET_MAPPING.md`.

---

## 0. Règles Préalables, Garde-Fous & Checkpoints Transverses

### 0.1 Budget Réseau 20 Joueurs & Performance Mobile (`800×360`)
1. **Canal réseau unique :** Toutes les actions visuelles transitent exclusivement par **`UnreliableRemoteEvent`** (`PlantAnimAction` et `CombatVFXBatch` dans `CombatEngine.luau:518-722`). **Zéro nouveau `RemoteEvent` fiable** pour le visuel.
2. **Filtrage de proximité & micro-batch :** Filtrage serveur **`<= 95 st`**, micro-batch **`0.06 s`**, budget **`< 2 Ko/s`** (`2 048 o/s`) par joueur avec 20 parcelles actives, culling client **`> 90 st`** (`VFXConfig.CULL_DISTANCE_STUDS`).
3. **Invariants moteur critiques :**
   - **Plantes (`6` organes `Motor6D.C0`) :** seul `Root` a `Anchored = true` ; tous les `Organ_*` ont `Anchored = false, Massless = true` ; pilotage exclusif par `Joint.C0 = baseC0[slot] * finalCF` (`Joint.Transform = CFrame.identity`) ; **`0` appel à `Model:ScaleTo()` à 60 FPS** ; retour strict à `CFrame.identity` (`recDur = 0.34 s`, crossfade `0.12 s`).
   - **Zombies (`17` os `Bone.Transform`) :** `1` maillage continu skinné `Mesh_Body` (`0` découpage mannequin), genoux toujours fléchis (`pitch <= 0`), **`0 Highlight`** sur flashs d'impact (`SurfaceAppearance.Color:Lerp(tint, 0.62)` `0.075 s`).
   - **Labo (`ViewportFrame`) :** **`0 ParticleEmitter`** (uniquement géométries 3D `Part` Neon gérées par `Trove`).
   - **Charte Juice Niveau 4 (Mode `"B"`) :** `allowGroundRingNormalShot = false`, `0` secousse caméra sur tir normal `"H"` ni en mode `Léger`, `hudBadgePulseScale <= 1.26×` (`isOwner == true`), vignette Boss `Transparency >= 0.76` (`Élevé`) / `>= 0.86` (`Léger`).

### 0.2 Protocole de Checkpoint Obligatoire à Chaque Étape
À l'issue de **chacune** des 9 étapes ci-dessous (lors de l'intégration future) :
1. **Lint & Formatage CLI :**
   ```powershell
   $env:Path = "$env:USERPROFILE\.rokit\bin;$env:Path"
   selene --config c:\Users\steve\Desktop\Roblox\selene.toml c:\Users\steve\Desktop\Roblox\src
   stylua --check c:\Users\steve\Desktop\Roblox\src
   ```
   *(Exigence : `0` erreur `selene`, `0` diff `stylua`.)*
2. **Synchronisation Studio & Vérification Visuelle :**
   - Sync Rojo (`default.project.json`, `$ignoreUnknownInstances: true`).
   - `start_stop_play` (Run/Playtest dans `Jardin1212`) + `get_console_output` (`0` erreur Lua gameplay).
   - `screen_capture` inspectée visuellement en fenêtre/ratio mobile **`800×360` (`ScreenGui 705×280`)**.
3. **Sauvegarde incrémentale :** `save_place` sur `Jardin1212` (`placeId: 134785016459221`) uniquement après validation verte du checkpoint, avec note de version.

---

## 1. Étape 1 — Alignement Profils & Sockets (`PlantAssembler.luau` + `JuiceConfig.luau`)

### Fichiers cibles exacts
- `src/shared/PlantAssembler.luau`
- `src/shared/JuiceConfig.luau`

### Points d'insertion exacts
1. **`PlantAssembler.luau:246-257` (`SPECIES_PROFILES.MaisPopcorn`) :**
   - Corriger le désalignement constaté (`isArmedLimbs = false` alors que `EnsureMultiWeaponSockets` à `:562-573` crée `Muzzle_L` / `Muzzle_R` et que `PlantAnimationClips` fournit `ShootL` / `ShootR`) :
     - Passer `isArmedLimbs = true`, `attachTarget = "Limbs"`, `sockets = { MUZZLE_L, MUZZLE_R }`.
     - **Maintenir strictement `burstCount = 1` et `burstDelay = 0`** (conservation absolue du DPS : `1` projectile par tir, `fireRate = 1.50 s`).
   - Vérifier que la table auto-générée `ARMED_LIMBS_SPECIES` (`PlantAssembler.luau:319-324`) inclut désormais `MaisPopcorn = true` pour les plantes pures et les hybrides greffés avec `Limbs = "MaisPopcorn"`.
2. **`PlantAssembler.luau:293-304` (`SPECIES_PROFILES.RafflesiaToxique`) :**
   - **Conserver `isArmedLimbs = false`**, `attachTarget = "Core"`, `burstCount = 1`, `sockets = { MUZZLE_CORE }`, `style = "toxic_breath"` : le tir normal `Shoot` continue de partir de la gueule centrale `Muzzle_Core` (`AcidGlob`), tandis que `EnsureMultiWeaponSockets` (`:586-597`) garde `Muzzle_L` / `Muzzle_R` (`specialSockets`) sur `Organ_Limbs` comme soupapes visuelles pour l'état `Special`.
3. **`JuiceConfig.luau` :**
   - Vérifier que `DEFAULT_MODE = "B"` conserve exactement les bornes Niveau 4 (`plantAnticipationSec = 0.055`, `heavyAnticipationMult = 1.35`, `hatFollowThroughLag = 1.00`, `allowGroundRingNormalShot = false`, `hudBadgePulseScale = 1.26`, `orbArcPopHeight = 2.20`, `zombieHitFlashAlpha = 0.62`, `zombieHitFlashSec = 0.075`).

### Source prototype de référence
- `prototypes_luau/PlantAnimProfilesV2.luau` (`PILOT_SPECIES`, `ResolveHybridActionSource`).

### Checkpoint & Rollback Étape 1
- **Test Studio :** Spawn d'un `MaisPopcorn` pur + hybride `Core = BambouSniper / Limbs = MaisPopcorn` + `RafflesiaToxique` : vérifier `Muzzle_L`/`Muzzle_R` actifs sur `MaisPopcorn` sans doubler le nombre de projectiles, et `Muzzle_Core` actif sur `RafflesiaToxique`.
- **Rollback :** Restaurer les 3 champs (`isArmedLimbs = false`, `attachTarget = "Core"`, `sockets = { MUZZLE_CORE }`) dans `SPECIES_PROFILES.MaisPopcorn`.

---

## 2. Étape 2 — Clips Plantes Pilotes & Arbitrage `LOCKED_HEAD_SPECIES` (`PlantAnimationClips.luau`)

### Fichier cible exact
- `src/shared/PlantAnimationClips.luau`

### Points d'insertion exacts
1. **Contrat `LOCKED_HEAD_SPECIES` (`PlantAnimationClips.luau:19-37`) :**
   - **Verrouillage obligatoire non négociable :** `MaisPopcorn = true` (lunettes 3D solidaires de `Core`, `0` drift), `PimentTurbo = true` (collerette basse sous casque), `BambouSniper = true` (col tactique sous visage).
   - **Déverrouillage ciblé conditionnel (soumis à validation Victoria, Section 9 de `REVIEW_MATINALE_VICTORIA.md`) :**
     - Option A (recommandée après revue) : passer à `nil` uniquement sur **plante pure** (`organs.Head == organs.Core`) pour `RafflesiaToxique` (ouverture des 5 pétales `±4.5°` / `+10°`), `LotusCristal` (respiration douce de la couronne de 8 pétales `py ±0.032 st`, `±3.5°`), et `DioneeCroqueuse` (vibration de collerette bornée `<= ±6°` roll / `±7°` pitch, zéro clipping avec `Limbs`).
     - Option B (repli conservateur) : conserver `true` pour toutes et appliquer les offsets de tête sur `Core` (`PlantAnimProfilesV2` supporte les deux modes).
2. **Remplacement / Ajout des clips des 6 pilotes (`30 FPS`, format `{ fps, loop, duration, frames = { [1..6] = { px, py, pz, qx, qy, qz, qw } } }`) :**
   - `RafflesiaToxique` : `Idle` (`2.10 s`, 63 fr), `Shoot` (`0.66 s`, contrepoids arrière `Limbs` `bfn-38`), `Special` (`0.80 s`, purge `Muzzle_L/R`), `Hit` (`0.43 s`).
   - `PimentTurbo` : `Idle` (`1.15 s`, 35 fr, posture inclinée `-4°`), `Shoot` (`0.46 s`, compatible cadence `0.38 s` sous `JB`), **nouveau `Special`** (`0.60 s`, signal drapeaux Aura `+25 %`), `Hit` (`0.38 s`), **nouveau `JB`** (`0.42 s` boucle Nitro).
   - `BambouSniper` : `Idle` (`2.20 s`, 66 fr, balayage `±5.5°` yaw), `Shoot` (`0.62 s`, recul sec `Limbs px = -0.18 st`), **nouveau `Special`** (`0.76 s`, épaulement bas + twist culasse), `Hit` (`0.40 s`), **nouveau `JB`** (`0.76 s` focus froid).
   - `DioneeCroqueuse` : `Idle` (`1.40 s`, 42 fr, garde asymétrique), `Shoot` (`0.52 s` morsure fouet en arc C + séquence 3 actes `ComputeChewOffset` `4.45 s` en Étape 3 : `0.52 s` fente + `3.23 s` 6 mâchonnements + `0.70 s` déglutition), `Special` (`0.65 s` broyeur perce-armure), `Hit` (`0.40 s`).
   - `MaisPopcorn` : `Idle` (`1.50 s`, 45 fr, `Head = CFrame.identity`), `ShootL` (`0.48 s`) & `ShootR` (`0.48 s` miroir exact), **nouveau `Special`** (`0.62 s`, double croisement akimbo 4e tir Stun), `Hit` (`0.40 s`).
   - `LotusCristal` : `Idle` (`2.40 s`, 72 fr, courbe en S + miroitement `Hat ±14°` `flat shading`), `Shoot` (`0.72 s`), `Special` / `Harvest` (`0.82 s`, ouverture radiale Zone Gel `+20 %`), `Hit` (`0.42 s`).

### Checkpoint & Rollback Étape 2
- **Vérification :** `lune` continuité `Idle` (`seam < 0.05°`) + Playtest Studio : vérifier `0` glissement des lunettes 3D sur `MaisPopcorn` et `0` clipping `Head`/`Limbs` sur `DioneeCroqueuse`.
- **Rollback :** Restaurer les tables d'espèces concernées dans `PlantAnimationClips.luau`.

---

## 3. Étape 3 — Contrôleur Plantes, Additifs par Espèce, `Chew` 4,5 s & Contrat `PDeath` (`PlantAnimationController.luau`)

### Fichiers cibles exacts
- `src/client/modules/PlantAnimationController.luau`
- `src/client/modules/VFXManager.luau` (hook `kind == "P"` pour `PDeath`)

### Points d'insertion exacts
1. **Garde-fou `lockHeadToCore` pour hybrides (`PlantAnimationController.luau:318-320` & `701, 730, 767`) :**
   - Remplacer la vérification statique par : `lockHeadToCore = (LOCKED_HEAD_SPECIES[headSpecies] == true) or (headSpecies ~= coreSpecies)` — garantit que même si `RafflesiaToxique`/`LotusCristal`/`DioneeCroqueuse` est déverrouillée en plante pure, **tout hybride hétérogène conserve `Head == CFrame.identity`**.
2. **Spécialisation des offsets additifs (`PlantAnimationController.luau:495-605`, `computeJuiceAdditiveOffset`) :**
   - Brancher la logique de `prototypes_luau/PlantAdditiveStatesV2.luau` & `PlantAnimProfilesV2.luau` :
     - **`AppearPlayed` (`appearUntil`) :** durées et courbes par espèce (`0.48 s` tellurique `Rafflesia`, `0.34 s` vrille `Piment`, `0.38 s` mise en joue `Bambou`, `0.42 s` jaillissement `Dionee`, `0.38 s` pop `MaisPopcorn`, `0.46 s` éclosion `Lotus`).
     - **`Move` (`moveUntil`) :** `0.40 s` lourd `Rafflesia`, `0.28 s` dash `Piment`, `0.30 s` canon relevé `Bambou`, `0.36 s` bond félin `Dionee`, `0.34 s` hop `MaisPopcorn`, `0.40 s` lévitation `Lotus`.
     - **`IsSlowed` (`handle.isSlowed`) :** rythme grave `20 Hz` `Rafflesia`, hoquets moteur `32 Hz` `Piment`, tremblement de canon `26 Hz` `Bambou`, claquement de dents `34 rad/s` `Dionee`, bras pendants `MaisPopcorn`, cristal figé `0.45×` `Lotus`.
     - **`Heal` (`0.45 s`) & `JB` (`4.00 s`) :** remplacer le sautillement uniforme (`abs(sin(now * 16))`) par les signatures par espèce (pompe V8 `2.4 Hz` `Rafflesia`, Nitro `18 rad/s` `Piment`, focus froid `Bambou`, frénésie `Dionee`, micro-ondes `MaisPopcorn`, lévitation `10 rad/s` `Lotus`).
     - **`Victory` (`1.60 s` sur `WaveCleared`) :** 6 célébrations uniques (Double flex, Tour d'honneur drapeaux, Salut du chapeau, Grand bâillement punk, Disco-Point akimbo, Révérence royale).
3. **Canal `chewUntil = 4.45 s` pour `DioneeCroqueuse` (`PlantAnimationController.luau:470-490`) :**
   - Lors de la réception d'un `Shoot` ou `Special` sur `DioneeCroqueuse`, activer `handle.chewUntil = now + 4.45` et appliquer la séquence 3 actes (`ComputeChewOffset` : `0.52 s` fente + `3.23 s` 6 mâchonnements asymétriques décroissants + `0.70 s` déglutition) via `Motor6D.C0` (`0` octet réseau supplémentaire, retour exact à `CFrame.identity`, interruption propre si `Hit`, `Stun`, `Victory` ou destruction).
4. **Suivi `Hat` & `Limbs > Core` (`PlantAnimationController.luau:738-783`) :**
   - Conserver `hatFollowThroughLag = 1.00` (`0.035 s` déphasé, continuité C0-nulle vérifiée aux bornes `[antSec + hatLagSec, totalDur]`), report `35 %` sur `Stem`, retour strict à `CFrame.identity` (`recDur = 0.34 s`), et vérifier l'absence totale de `Model:ScaleTo()` dans la boucle `RenderStepped`.
5. **Nouveau contrat client détaché `PDeath` (`0.42 s`) :**
   - Avant `PlantAnimationController:1681` (destruction rig serveur `:Destroy()`), ou lors de `CombatVFXBatch` `kind == "P"` dans `VFXManager.luau`, cloner visuellement les organes (ou récupérer un snapshot léger en cache si le modèle n'est pas encore GC), supprimer/désactiver tous les `Motor6D` actifs et animer sur `0.42 s` le flétrissement propre par espèce (`PlayPlantDeathClone`), nettoyé impérativement par **`Trove` + `Debris:AddItem(clone, 0.48)`** pour ne jamais bloquer le replantage immédiat sur la case.

### Checkpoint & Rollback Étape 3
- **Test Studio :** Tester les 6 espèces + 1 hybride `BambouSniper × MaisPopcorn` : vérifier `GrowDone`, `Move`, `JB` 4 s, `IsSlowed`, `WaveCleared`, mastication `4.5 s` de Dionée, et destruction/mort `PDeath` avec replantage immédiat à `t+0.1 s` sans blocage.
- **Rollback :** Flag booléen `USE_V2_PLANT_ADDITIVE` ou restauration `PlantAnimationController.luau` + suppression du hook `PDeath`.

---

## 4. Étape 4 — Synchronisation Tir Serveur (`CombatEngine.luau` & `PlantAbilities.luau`)

### Fichiers cibles exacts
- `src/server/CombatEngine.luau`
- `src/server/PlantAbilities.luau`

### Points d'insertion exacts
1. **`MaisPopcorn` — Alternance `Muzzle_L`/`ShootL` ↔ `Muzzle_R`/`ShootR` & 4e tir `Special` (`PlantAbilities.luau:379-385`, `CombatEngine.luau:518-722`) :**
   - Passer `shotIndex = plant.popcornShotCount` à `firePlantProjectile` afin que `ResolveFireProfile` alterne `Muzzle_L` et `Muzzle_R` sur `burstCount = 1`.
   - Quand `isPopcornStun == true` (4e tir), router `actionKind = "Special"` dans le micro-batch `PlantAnimAction` (`UnreliableRemoteEvent`, `<= 95 st`, `0.06 s`) au lieu de `"Shoot"`.
   - Côté `PlantAnimationController.luau:479-480`, lire la parité sur `s` (ou incrémenter un compteur local `handle.altShotIdx` si `shotIndex == 1`) pour alterner `ShootL` et `ShootR`.
2. **Routage `"Special"` des autres pilotes (`PlantAbilities.luau` & `CombatEngine.luau`) :**
   - `RafflesiaToxique` : `"Special"` sur salve splash amplifiée / sous `JB`.
   - `BambouSniper` : `"Special"` lorsque la cible prioritaire possède un bouclier ou est `ZombieInfirmier`.
   - `DioneeCroqueuse` : `"Special"` lorsque la cible mordue a `shieldHp > 0` ou `isBossUnit == true`.
   - `LotusCristal` : `"Special"` lors du déclenchement/rafraîchissement `gelAmplifyUntil` (`8 st`).
   - `PimentTurbo` : émission périodique légère (`>= 5 s` cooldown visuel) de `"Special"` en aura active si aucune autre action n'est en cours.
3. **`PDeath` (`CombatEngine.luau` `removePlantFromPlot`) :**
   - S'assurer que le batch `CombatVFXBatch` `kind == "P"` inclut l'identifiant d'espèce (`sp` / tag court) dans le paquet existant (`<= 95 st`, `0` nouvel événement).

### Checkpoint & Rollback Étape 4
- **Test Studio :** Vérifier que `MaisPopcorn` tire 1 projectile alterné gauche/droite puis déclenche `Special` + `PopStun` au 4e coup sans aucune hausse de DPS ni dépassement réseau (`< 2 Ko/s`).
- **Rollback :** Revenir à `actionKind = "Shoot"` dans `PlantAbilities.luau` / `CombatEngine.luau`.

---

## 5. Étape 5 — Zombies `17` Os & Boss Stomp (`ZombieAnimationClips.luau`, `ZombieAnimationController.luau`, `BossService.luau`, `VFXManager.luau`)

### Fichiers cibles exacts
- `src/shared/ZombieAnimationClips.luau`
- `src/client/modules/ZombieAnimationController.luau`
- `src/server/BossService.luau` (vérification tags uniquement)
- `src/client/modules/VFXManager.luau`

### Points d'insertion exacts
1. **`ZombieAnimationClips.luau` :**
   - Intégrer les pistes `Bone.Transform` Model-Space issues de `prototypes_luau/ZombieAnimClipsV2.luau` pour `ZombieBasique` (sur maillage continu unique **`Mesh_Body` `17` os**, `0` découpage mannequin) :
     - `Idle` (`1.20 s`, asymétrie `Pelvis ±5.5°`, `UpperArm L 34° / R 14°`, `Head +10°` roll / `+9°` yaw).
     - `Walk` (`1.1333 s`, boiterie asymétrique `56%/44%`, `Shin.L <= 0` et `Shin.R <= 0` garantis sur 100 % des keyframes, zéro patinage).
     - `ZSpawn` (`0.50 s`, anticipation `-0.52 st` → jaillissement `+0.24 st` → atterrissage).
     - `ZAnticipate` (`0.32 s`, enroulement tenaille) & `Bite` (`0.70 s`, plongeon `+0.26 st` + secousse tête `±9°`).
     - `ZTaunt` (`0.60 s`, option esthétique pure *grognement de poing* — statut gameplay **`N/A`**).
     - `Death` (`0.80 s`, `hold = true`, chute désaxée `yaw +14°`, pédalage asymétrique).
     - `ZReact` / `ZVictory` (`0.72 s`, double-flex bancal inspiré `bfn-45`).
2. **`ZombieAnimationController.luau` :**
   - Vérifier les couches additives sans couper `Walk` (`ZHit` `0.18 s` avec `effectiveAlpha >= 0.72` et alternance `flinchSeed` ; `IsFrozen` `locoRate *= 0.48` + posture recroquevillée + claquement `36 rad/s` ; `BuffReactTick` `0.38 s` regain thoracique).
   - Conserver la déduplication audio `ZBossStomp` (`>= 0.5 s` à `:610-620`) et l'accentuation `stompBoost` sur `BossStomp` (`1.00 s`).
3. **`VFXManager.luau` (`ZHit`, `ZDeath`, `BossStomp`) :**
   - `ZHit` (`:1107-1169`) : flash teinte `SurfaceAppearance.Color:Lerp(tintColor, 0.62)` pendant `0.075 s`, **`0 Highlight`**, jamais de lerp `(1,1,1)`.
   - `ZDeath` (`:2057-2106`) : pop initial `0.22 s` + `restoreZombieFlashColors` + shrink-pop `0.18 s` à `t+0.62 s`.
   - `BossStomp` : double `ShockRing` pourpre/magenta + `BossShockBeam` + `BossVignetteOverlay` (`0.18 s`, `Transparency >= 0.76` en `Élevé`, **`>= 0.86` en `Léger`**) + shake **`0` en `Léger`**.

### Checkpoint & Rollback Étape 5
- **Test Studio :** `VerifyLoopContinuity` (`seam < 0.05°`) + Playtest vague `ZombieBasique` + vague Boss : vérifier `0` cassure de mesh sur `Mesh_Body`, `0 Highlight` sur impacts, `0` disparition sèche à la mort, et terrain `800×360` 100 % lisible pendant `BossStomp`.
- **Rollback :** Restaurer les entrées `ZombieBasique` dans `ZombieAnimationClips.luau` et `ZombieAnimationController.luau`.

---

## 6. Étape 6 — Herbes Criardes 6 États (`WeedFarmService.luau` & `VFXManager.luau`)

### Fichiers cibles exacts
- `src/server/WeedFarmService.luau`
- `src/client/modules/VFXManager.luau:4000-4399, 4931-5299`

### Points d'insertion exacts
1. **États `Idle` (`<= 90 st`) & `Panique` 2 paliers (`14 → 6 st` et `<= 6 st`) :**
   - Appliquer les déclinaisons personnalisées par rareté/espèce (`prototypes_luau/WeedScreamAnimV2.luau`), avec orientation légère vers le joueur à `<= 6 st`, `hopY <= 0.16 st` (stabilité du tap mobile), et **coupure nette + restauration à `0.0000 st`** si `dist > 90 st` ou en Qualité `Léger`.
2. **Invariant Hold `Arrachage` (`PullWeedPrompt`, `0.28–0.85 s`, défaut `0.35 s`) :**
   - Amplitude bornée pendant la saisie (`WeedScreamAnimV2.StepHold` : `pullLift <= 0.15 st`, `vibAmp <= 0.085 st`, `tilt <= 0.09 rad`) pour ne jamais faire sortir le modèle du doigt sur `800×360`.
   - Sur `PromptButtonHoldEnded` ou `AncestryChanged`, `stopActiveWeedHold(true)` restaure pivot et sous-parties (`partA`, `partB`) à **`0.0000 st` exacts**.
3. **Éjection, `Cri`, `Recompense` & `Disparition` :**
   - Masquage serveur local (`LocalTransparencyModifier = 1`), clone client `Assets.Weeds` en stretch (`u < 0.25`, `1.32×`) + vrille lisible `13 rad/s` (`0.38 s`) + shrink final (`u > 0.72`).
   - Cri synchrone (`t = 0.04–0.32 s`) avec `UIScale` bounce (`0.45 → 1.25 → 1.0`) et `AudioConfig.WeedProfiles` dédupliqué `>= 0.18 s`.
   - Pop `SparkleBubble` (`<= 7` part., plafonné `MAX_ACTIVE_BILLBOARDS = 28/14`) et nettoyage strict `ejectTrove` + `Debris`.

### Checkpoint & Rollback Étape 6
- **Test Studio :** Annuler volontairement `PullWeedPrompt` à mi-course 5 fois de suite sur `Paniquille` et vérifier `pivot == basePivot` (`0.0000 st`) ; arracher en mobile `800×360` et vérifier `GetActiveVFXCount() == 0` après `1 s`.
- **Rollback :** Restaurer les constantes `WeedFarmService` / bloc `VFXManager:4000-5299`.

---

## 7. Étape 7 — Moments Spéciaux : Labo 3D (`OrganViewportPreview.luau`) & Orbes (`VFXManager.luau`)

### Fichiers cibles exacts
- `src/client/modules/OrganViewportPreview.luau`
- `src/client/modules/VFXManager.luau`
- `src/client/modules/HudLayoutController.luau`

### Points d'insertion exacts
1. **Labo 3D (`OrganViewportPreview.luau`) :**
   - Maintenir **`0 ParticleEmitter`** dans `ViewportFrame` (`WorldModel` avec `skipRig = true`).
   - Aligner les séquences sur `prototypes_luau/LabSpecialMomentsV2.luau` :
     - *Vue éclatée :* micro-tremble `0.06 s` → `Back.Out 0.32 s` → `6` pilules `ExplodedLabel_*` (`0.032 s` stagger + passe anti-chevauchement 2D `800×360`).
     - *Greffe (`1.58 s`) :* éclatement `0.28 s` → pullback `0.07 s` + éjection `0.26 s` + anneau cyan 3D → entrée `0.28 s` + `playOrganSquashPop` `0.14 s` + anneau or 3D → réassemblage cascade (`0.04 s` stagger) + triple ADN 3D Neon.
     - *Naissance hybride (`1.05 s`) :* dispersion `×1.65` → convergence spirale cascade (`0.46 s`, `0.05 s` stagger) + triple ADN or 3D + `10` éclats étoilés 3D.
   - Garantir l'interruption propre via `transitionTrove:Clean()` / `sequenceTrove:Clean()` et restauration `Vector3.one` si fermeture `< 0.4 s`.
2. **Orbes `BrainCash` & `⚙️ Organes` (`VFXManager.luau` + `HudLayoutController.luau`) :**
   - Pop élastique initial `0.14 s`, hauteur d'impulsion `2.20 st` (`JuiceConfig` Mode B), anneau rotatif cyan `OrganOrbRing` sur `⚙️`, **filtre strict `isOwner == true`** avant d'émettre `OnOrbHudCollect`, et pulse unifié **`<= 1.26×`** sur `CashBadge` / `OrganPartsBadge`.

### Checkpoint & Rollback Étape 7
- **Test Studio :** Ouvrir/fermer le Labo à `< 0.3 s` pendant une greffe, vérifier `0` organe déformé au ré-ouverture, `0` chevauchement des pilules à `800×360`, et vérifier en multi-joueurs simulé qu'un orbe ramassé par un voisin ne fait pas pulser mon HUD.
- **Rollback :** Restaurer `OrganViewportPreview.luau` et les timings d'orbe dans `VFXManager.luau`.

---

## 8. Étape 8 — Couche Optionnelle *Frutiger Aero* (`FrutigerAeroAnimMod.luau`)

### Fichiers cibles exacts
- Nouveau module optionnel : `src/client/modules/FrutigerAeroAnimMod.luau` (copié/adapté depuis `prototypes_luau/FrutigerAeroAnimMod.luau`)
- Hooks légers dans `PlantAnimationController.luau`, `ZombieAnimationController.luau` et `VFXManager.luau`

### Points d'insertion exacts
1. **Déclenchement strictement conditionnel :** Activé uniquement pour les plantes/variantes portant la catégorie esthétique `"FrutigerAero"` (ou `MaterialVariant = "BG_FrutigerAero"`, future `MentheChill`, `AloeDocteur`), avec option `enabled = true/false` et `blendWeight = 0..1`.
2. **Contraintes respectées :**
   - Mêmes rigs (`6` organes `Motor6D.C0`, `17` os `Bone.Transform`), mêmes durées de base (`0.055 s`, `0.34 s`, `0.035 s` `Hat`).
   - Offsets additifs bornés (`<= 0.14 st`, `<= 0.18 rad`), `Head == CFrame.identity` si `lockHeadToCore`, `0 ScaleTo()`, micro-bulles translucides `<= 4` (`Élevé`) / `<= 2` (`Léger`, coupées si `allowAmbientCategoryParticles == false`), **`0` sphère opaque** autour des personnages, pulse HUD `<= 1.26×`.
3. **Réversibilité instantanée :** Passer `enabled = false` ou `blendWeight = 0` restitue au tick suivant la pose exacte d'origine (`< 1e-6` d'écart).

### Checkpoint & Rollback Étape 8
- **Test Studio :** Tester sur fond clair/lumineux (`800×360`) pour vérifier le contraste des silhouettes ; basculer `enabled = false` à chaud pour confirmer le retour instantané.
- **Rollback :** Supprimer le module `FrutigerAeroAnimMod.luau` et l'appel additif de 3 lignes dans `PlantAnimationController.luau`.

---

## 9. Étape 9 — Validation Globale 20 Joueurs, Mobile `800×360` & Sauvegarde Studio

1. **Checklist finale avant `save_place` :**
   - `selene --config selene.toml src/` → `0 errors, 0 warnings`.
   - `stylua --check src/` → exit code `0`.
   - Playtest Studio complet (`6` pilotes + `2` hybrides + `ZombieBasique` + `ZombieBoss` + `Paniquille` + Labo Greffe/Hybride + `JB 4 s` + `WaveCleared`) → `0` erreur Lua dans `get_console_output`.
   - Vérification visuelle `screen_capture` à `800×360` (`ScreenGui 705×280`) en modes `Élevé` et `Léger` (`JuiceSwitcherUI` sur Mode `B`).
   - Contrôle du budget réseau simulé (`< 2 Ko/s` sur `UnreliableRemoteEvent`, `0` paquet `> 95 st`).
   - Vérification `+5 s` après `WaveCleared` : `ActiveVFXCount == 0`, `CameraOffset == 0`, tous les `Motor6D.C0` revenus à leur pose `Idle` propre.
2. **Clôture :** `save_place` sur `Jardin1212`, puis mise à jour de `SESSION_HANDOFF.md` et du Master Index `PLAN_50_ETAPES_BRAINROT_GARDEN.md`.
