# Charte Officielle — Juice, VFX, Animations & Audio (« Niveau 4 : Abusé Contrôlé »)

> **Statut :** Référentiel officiel verrouillé suite au Test Comparatif A vs B (Niveau 4) + Aperçu Niveau 5 sur `Jardin1212` (`version 176`, non publiée).  
> **Application obligatoire :** À relire **impérativement avant chaque nouveau modèle 3D, chaque nouvelle animation, chaque VFX et chaque son**, notamment pour les **15 nouvelles plantes**, **15 nouveaux zombies** et **10 mauvaises herbes** (`PLAN_05`).  
> **Règle d'application stricte :** *Si un futur effet ne respecte pas la charte, il doit être corrigé ou justifié clairement dans le rapport.*

---

## 1. Niveau Final Choisi sur l'Échelle 1 à 5 & Preuves Chiffrées

### Échelle d'intensité retenue
| Niveau | Nom | Description | Statut projet |
| :---: | :--- | :--- | :---: |
| **1** | **Calme** | Animations minimales, peu d'impacts, faible feedback. | ❌ Trop plat |
| **2** | **Propre** | Lisible mais timide (pas de flash corps ni chiffres dégâts). | ❌ Insuffisant |
| **3** | **Vivant** | Bon ressenti de base (*Version A améliorée*). | 🟡 Baseline comparatif |
| **4** | **Abusé contrôlé** | **Version B retenue (CIBLE OFFICIELLE)** — Tout réagit avec énergie, humour et rythme (anticipation, squash, recul, flash teinté, pop dégâts, herbes en vrille, Labo 3D), **tout en gardant 100 % de lisibilité mobile et 60 FPS**. | ✅ **CIBLE OFFICIELLE** |
| **5** | **Chaos total** | *Aperçu N5* (`L5`) — Saturation des lignes, pulse HUD `1.42×` trop large, `ShockRing` sur tirs normaux, shakes lourds. | ⛔ **Borne haute à ne jamais dépasser** |

### Preuves chiffrées du test comparatif (`v176`)
- **Desktop Combat (`2067×1124`, Mode B, `Élevé`) :** `59.9 FPS` (`16.67 ms` avg / `19.03 ms` p95), Boss V5 + Stomp `60.0 FPS` (`16.66 ms` avg / `18.48 ms` p95).
- **Stress Test 20 Parcelles (`stress20`, `134` plantes + `76` zombies) :** `60.0 FPS` client (`16.66 ms` avg), **`3.158 ms` avg / `4.315 ms` p95** Heartbeat serveur, `0 o/s` côté client distant (culling serveur `<= 95` studs).
- **Mobile `800×360` (`ScreenGui 705×280`, Mode B) :**
  - **`Élevé` :** **`60.0 FPS`** (`16.66 ms` avg / `19.18 ms` p95), `Highlight = 1 <= 5`, `CombatVFXBatch = 72.4 o/s` (`0.07 Ko/s`).
  - **`Léger` :** **`59.9 FPS`** (`16.66 ms` avg / `18.95 ms` p95), `Highlight = 1 <= 5`, `< 0.1 Ko/s`, **`0` secousse caméra (`maxCamOffset = 0`)**.
- **Réseau & Switch comparatif :** `< 0.1 Ko/s` sur `CombatVFXBatch` (`UnreliableRemoteEvent`), **`0` octet** émis lors du basculement `A / B ★ / N5` (`JuiceSwitcherUI.luau` / touche `F8`).
- **Preuves visuelles inspectées (`23` captures) :** archivées dans [docs/vfx_juice_test/](file:///c:/Users/steve/Desktop/Roblox/docs/vfx_juice_test/) (Desktop, Mobile `800×360` HUD/Labo/Paramètres, Combat `A`/`B`/`N5`, Boss, Herbes, Orbes, Labo 3D).

---

## 2. Différenciation Claire des 8 Moments Clés

Chaque moment possède sa propre hiérarchie visuelle et sonore afin qu'un tir normal ne vole jamais la vedette à une capacité spéciale ou à un Boss :

| # | Moment | Signature visuelle & animation retenue (Mode B — Niv. 4) | Audio associé | Interdit spécifique |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **Tir normal** (`PistoSigma`, `Cactus` simple, etc.) | Anticipation courte `0.055 s` → claquement + recul élastique `Motor6D.C0` + suivi retardé `Hat` ; `MuzzlePop` + `3–4` étincelles cartoon ; projectile avec `Trail` net. | `PlayPlantShoot` (`Plot60`, pitch `±0.08`) | **`0` anneau sol (`ShockRing` interdit sur `"H"`)**, **`0` secousse caméra**. |
| **2** | **Capacité spéciale / explosive** (`BombaBrainrot` `"X"`, `ChampiAcide`, `Cactus` double) | Anticipation marquée `~0.074–0.08 s` (`Champi` écrase chapeau, `Bomba` incline/gonfle, `Cactus` alterne avec contre-torsion `Stem`) ; `ChampiAcide` pose une flaque/anneau acide translucide (`0.38 s`) ; `"X"` déclenche double `ShockRing` + `VFXMesh_ImpactBurst` + `CartoonFireBlast` (`<= 5` part.) + **micro-shake léger `0.28 / 0.18 s`** (`0` en `Léger`) + popup dégâts AoE cumulés. | `Bomb_Fuse` / `Bomb_Explode` / `Shoot_AcidBubble` / `Shoot_DoubleSnap` | **Zéro fumée opaque grise/noire**, jamais `ShockRing` spam à chaque tir simple. |
| **3** | **Zombie reçoit des dégâts** (`"H"`, `"Crit"`, `"S"`) | **Sursaut additif immédiat** sur `Pelvis` / `Spine` / `Head` / `Hat` (`Bone.Transform`, même en rafale) ; **flash teinte vif `0.075 s` sur `SurfaceAppearance.Color`** (corail `255,105,90` sur `H`, or `255,215,85` sur `Crit`, cyan `95,225,255` sur `S`, **`0 Highlight`**) ; chiffres dégâts pop (`UIScale` bounce) ; `3–5` particules cartoon ; anneau cyan uniquement sur bris de bouclier `"S"`. | `Impact_Hit` / `Impact_Crit` / `Impact_ShieldBlock` + accent élémentaire | **Jamais `Highlight`**, jamais lerp vers blanc `(1,1,1)`, **`0` `ShockRing` sur `"H"`**. |
| **4** | **Zombie meurt** (`"D"`) | Pop final sur `Pelvis`/`Head` + **shrink-pop progressif sur les dernières `0.18 s`** (zéro disparition sèche) + `ShockRing` sol + `5–7` `CartoonImpact`/`SparkleBubble` (ou gerbe or `ZombieTresor`) + mini popup `"💥 KO!"` / `"+$"` . | `Zombie_Death` (ou `Boss_Death`) | Zéro disparition instantanée sans shrink, pas de pluie `> 7` particules hors Trésor/Boss. |
| **5** | **Boss arrive ou tape le sol** (`BossArrival`, `ZBossStomp`, `BossShockwave`) | **Arrivée 3D :** tassement lourd + double anneau sol pourpre/or + `ImpactBurst` + micro-shake `0.38 / 0.22 s`. **Stomp :** anticipation levée + double `ShockRing` + `BossShockBeam` + **vignette bordure pourpre brève `0.18 s` (`Transparency >= 0.76`)** + micro-shake `0.40 / 0.22 s` (`0` en `Léger`) + **tremblement `Motor6D` de la plante étourdie** (`TriggerStunAt`) sous 3 étoiles + `"⚡ ÉTOURDIE !"`. | `Boss_Arrival` (2D SFX), `Boss_Attack`, `Boss_Stomp` (`Boss80`), `Boss_Death` | Vignette jamais blanche ni opaque (`Transparency >= 0.76` en `Élevé`, `>= 0.86` en `Léger`). |
| **6** | **Herbe qui crie** (`WeedZone` / `WeedScream`) | **Anticipation pendant le hold `0.35 s`** (`PromptButtonHoldBegan`, restauration exacte `0.0000 st` si annulé) → masquage serveur (`LocalTransparencyModifier = 1`) + anneau terre + **clone client `Assets.Weeds` qui jaillit en vrille squash-stretch (`0.38 s`)** avant d'éclater en `SparkleBubble` + bulles cri/`+$`/`+⚙️`/`COMBO` avec bounce `UIScale`. | `Weed_Pull` + `Weed_Scream_*` (pitch selon rareté) | Jamais de pivot herbe laissé décalé après annulation de hold. |
| **7** | **Récompense `BrainCash` ou `⚙️` vers HUD** | Pop initial squash-stretch (`0.14 s`) + arc `2.20 st` + courbe aimantée accélérée (+ anneau cyan rotatif sur `⚙️`) + **filtre strict `isOwner == true`** + éclat 2D sur `CashBadge`/`OrganPartsBadge` + **pulse HUD unifié `<= 1.26×`** (anti-double-pulse). | `Orb_Collect` / `Organ_Collect` (pitch combo croissant) | **Jamais de pulse HUD `> 1.26×`**, jamais de pulse déclenché par l'orbe d'un autre joueur. |
| **8** | **Labo 3D** (`OrganViewportPreview` & `MachineUI`) | **Vue explosée :** micro-frémissement `0.06 s` → ouverture élastique (`Back.Out`) + 6 pilules `ExplodedLabel_*`. **Sortie/Entrée organe :** éjection tournoyante / entrée overshoot avec squash 3D + anneau `WorldModel`. **Réassemblage :** cascade (`0.04 s` d'écart) + triple anneau ADN 3D. **Naissance hybride :** convergence spirale + éclats géométriques 3D étoilés + pulse bordure or GW2 & `GraftSuccessFlash` `GoldBg`. | `Lab_Open`, `Lab_Explode`, `Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`, `Lab_HybridBirth` | **`0` `ParticleEmitter` dans `ViewportFrame`** (non rendu par le moteur), `0` flash blanc, reset strict si fermeture `< 0.4 s`. |

---

## 3. Règles d'Or des 12 Dimensions

1. **Anticipation :** `0.055 s` sur tir normal, `~0.074–0.08 s` sur attaque spéciale/Labo, `0.35 s` pendant le hold `PullWeedPrompt` (avec restauration stricte du pivot sur `PromptButtonHoldEnded`). Jamais bloquante sur le gameplay.
2. ***Squash and stretch* :** **interdiction absolue d'appeler `Model:ScaleTo()` à 60 FPS sur une plante `Motor6D`** — simuler le squash via tassement `Base`/`Stem`/`Core`/`Hat` dans `Motor6D.C0`. Le vrai squash/stretch (`Size`/`UIScale`) s'applique aux orbes, projectiles, clones d'herbes éjectés, organes `WorldModel` du Labo et popups 2D.
3. **Recul de la plante :** pilotage exclusif par `Motor6D.C0 = baseC0 * finalCF` (`Joint.Transform = CFrame.identity`), retour amorti strict à `CFrame.identity` en `0.34 s`, avec **suivi retardé du `Hat`** (`hatFollowThroughLag = 1.00`, lissage déphasé `0.035 s`) et verrouillage **`Head` enfant de `Core`** (`lockHeadToCore = true`).
4. **Sursaut du zombie :** offset additif dans `ZombieAnimationController.luau` (`Bone.Transform` sur `Pelvis`, `Spine`, `Head`, `Hat`) avec décroissance exponentielle sur `0.18 s`, réactif à chaque impact même en rafale rapide (`effectiveAlpha >= 0.72`).
5. **Flash d'impact court (`0 Highlight`) :** `SurfaceAppearance.Color:Lerp(vividImpactTint, 0.62)` pendant `0.075 s` (repli `MeshPart.Color` si absent). **Jamais** de lerp vers blanc pur `(1,1,1)` (car `SurfaceAppearance.Color` vaut déjà blanc par défaut). Cache des couleurs d'origine + restauration garantie par `Trove`.
6. **Particules cartoon propres :** uniquement via les flipbooks `#FFFFFF` tintables de `VFXAssets.Flipbooks` + `VFXAssets.Trails`, transparence montante vers `1` en `<= 0.42 s`. **Zéro fumée opaque grise ou noire.**
7. **Anneaux au sol (`ShockRing`) :** `allowGroundRingNormalShot = false` **obligatoire**. Aucun `ShockRing` sur un tir normal `"H"`. Réservés aux flaques acides (`ChampiAcide`), bris de bouclier (`S`), `Crit`, explosions (`X`), morts (`D`), Boss (`Arrival`/`Shockwave`), herbes (`WeedScream`) et évolutions.
8. **Chiffres qui pop :** `VisualFXController.SpawnDamageNumber` avec animation `UIScale` (`0.45 → 1.25 → 1.0`) et plafond actif (`28` en `Élevé`, `14` en `Léger`) pour préserver la lisibilité sur `800×360`.
9. **Trajectoires d'orbes :** pop initial squash-stretch (`0.14 s`), arc `2.20` studs, courbe aimantée vers le joueur propriétaire uniquement (`isOwner == true`), anneau cyan rotatif sur `⚙️`, suivi du pulse HUD unifié **`<= 1.26×`**.
10. **Micro-secousses caméra :** réservées **exclusivement** au **Boss** (`Arrival`, `Stomp`, `Death`) et à **`BombaBrainrot` (`"X"`)** en qualité `Élevé`. Coupées automatiquement (`0`) en mode `Léger`.
11. **Sons synchronisés (Étape 34) :** via [AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/AudioManager.luau) (`AudioPlayer`/`Wire`/`AudioEmitter`, `0` `Sound` legacy), variation `audioPitchJitter = 0.08`, gain `audioJuiceGainMult = 1.05`, culling dur `> 62` st (`Plot60` à `0.0` dès `58` st), dans le pool `24` voix 3D / `8` voix 2D.
12. **Retour au calme strict :** `5 s` après la fin de vague ou d'action : `VFXManager.GetActiveVFXCount() == 0`, `Humanoid.CameraOffset == Vector3.zero`, `DamageFlash.BackgroundTransparency == 1`, `BossVignetteOverlay.Visible == false`, couleurs `SurfaceAppearance.Color`, pivots d'herbes et `Motor6D.C0` / `Bone.Transform` exactement restaurés.

---

## 4. Budgets Téléphone (`800×360` / `ScreenGui 705×280` & Faible Perf)

| Ressource / Limite | Mode `Élevé` (Cible B) | Mode `Léger` (Téléphone faible perf) | Règle d'implémentation |
| :--- | :---: | :---: | :--- |
| **Particules par événement** | `<= 5–7` particules/burst | **`× 0.48`** (`~2–3` part./burst) | `particleCountMult = 1.00` (`Élevé`) / `0.48` (`Léger`) ; `burstScale = 1.0` / `0.5` |
| **Taille des particules** | `particleSizeMult = 1.05` | **`× 0.90`** (`0.945`) | Lisibles sans couvrir les zombies ni les cases |
| **VFX actifs simultanés (`MAX_CONCURRENT_VFX`)** | **`120`** (`90` events/s max) | **`60`** (`42` events/s max) | `VFXConfig.MAX_CONCURRENT_VFX` & `QUALITY_PRESETS` |
| **Billboards flottants (`MAX_ACTIVE_BILLBOARDS`)** | **`28`** | **`14`** | Pool/recyclage dans `VisualFXController.luau` |
| **Particules ambiantes / poussière course** | Actives (`<= 90` st) | **Désactivées** | `allowAmbientCategoryParticles = false`, `allowSprintJumpDust = false` |
| **Sons simultanés (`AudioManager`)** | `24` voix 3D + `8` voix 2D | `24` voix 3D + `8` voix 2D | Priorités `1..4`, `minIntervalSec`, culling `> 62` st (`Plot60`) |
| **Flashs & Vignette Boss** | `0.075 s` corps / Vignette `Transparency >= 0.76` | `0.075 s` corps / Vignette **`Transparency >= 0.86`** | `bossVignettePeakAlpha = 0.24` (`Élevé`) / `<= 0.14` (`Léger`) |
| **Micro-secousses caméra** | Boss & `"X"` uniquement (`0.28–0.40`) | **`0` (coupées)** | `allowCameraShake = false`, `bossShakeMult = 0` |
| **`Highlight` globaux** | **`<= 5`** (`0` VFX) | **`<= 5`** (`0` VFX) | `Highlight` réservés à sélection/capsules/Boss ; `0` pour impacts |
| **Réseau visuel 20 joueurs** | `< 2 Ko/s` (`~0.09 Ko/s` mesuré) | `< 2 Ko/s` | `UnreliableRemoteEvent`, portée serveur `<= 95` st, batch `0.06 s`, **`0` trafic client→serveur** |
| **Cibles tactiles UI (`800×360`)** | `>= 44 px` HUD / `>= 26 px` en-tête Labo | Idem | Zéro chevauchement HUD / Labo / Paramètres |

---

## 5. Interdits Absolus

1. **Interdiction de cacher les zombies** (pas d'éclats géants, pas de billes/dômes opaques persistants devant les lignes).
2. **Interdiction de cacher le terrain** (les flaques/anneaux au sol restent translucides et courts `<= 0.42 s`).
3. **Interdiction de cacher ou bloquer les boutons tactiles** sur Desktop et Mobile `800×360` (`ScreenGui 705×280`), y compris quand le Labo ou Paramètres sont ouverts.
4. **Interdiction de toute fumée opaque grise ou noire** (utiliser uniquement des flipbooks cartoon `#FFFFFF` tintés avec transparence montante).
5. **Interdiction de tout flash blanc pur ou opaque fatigant** sur l'écran, le Labo (`GraftSuccessFlash` reste modulé `GoldBg`/`GreenBg`) ou le corps des zombies (`SurfaceAppearance.Color` ne lerp jamais vers `(1,1,1)`).
6. **Interdiction de tout effet qui reste collé à l'écran** après la fin d'une action, vague, coupure réseau ou fermeture prématurée du Labo (`< 0.4 s`).
7. **Interdiction qu'un tir normal soit aussi spectaculaire qu'un Boss** (`ShockRing` et micro-shake bannis sur `"H"`).
8. **Interdiction de dépasser `1.26×` sur le pulse des badges HUD** (l'aperçu `1.42×` du N5 déborde) et d'utiliser `ParticleEmitter` dans un `ViewportFrame`.

---

## 6. Checklists Obligatoires Avant Livraison (Expansion `PLAN_05`)

> **Règle impérative :** *Si un futur effet ne respecte pas la charte, il doit être corrigé ou justifié clairement dans le rapport.*

### 6.1 Checklist — Chaque Nouvelle Plante (15 à venir)
- [ ] **Sockets & Hiérarchie :** `Root` seul ancré (`Organ_*` `Anchored = false, Massless = true`), `Head` enfant de `Core` (`lockHeadToCore`), sockets exacts (`Muzzle_Core`, `Muzzle_L`/`Muzzle_R`, `Muzzle_Throw`, `Orb_Top`) renseignés dans `VFXConfig.MUZZLE_SOCKETS` / `PlantAssembler`.
- [ ] **Couleur & Flipbook :** espèce enregistrée dans `VFXConfig.SPECIES_COLORS` et `AudioConfig.PlantProfiles` (`shootKey`, `abilityKey`, `impactKey`, `fallbackKey`).
- [ ] **Anticipation & Recul :** utilise l'enveloppe `Motor6D.C0` du profil **B (Niveau 4)** (`0.055 s` normal / `~0.074–0.08 s` spéciale + suivi `Hat`, **0 `ScaleTo`** 60 FPS), retour strict à `CFrame.identity`.
- [ ] **Hiérarchie tir vs spéciale :** tir normal `"H"` sans `ShockRing` ni shake caméra ; capacité spéciale respectant `<= 5–7` particules, `0` fumée opaque, `0` `Highlight`.
- [ ] **Compatibilité Mobile & `Léger` :** testée en `800×360` (`Élevé` et `Léger`), vue explosée Labo (`6` organes séparés propres), retour au calme vérifié (`GetActiveVFXCount() == 0`).

### 6.2 Checklist — Chaque Nouveau Zombie (15 à venir)
- [ ] **Rig & Matériaux :** armature `17` os (`Root` + `16` deform bones) + `5` sous-meshes séparables (`Mesh_Head/Hat/Torso/Arms/Legs`) + `Equip_*` optionnel, `SurfaceAppearance` compatible flash teinte `SurfaceAppearance.Color` (`0.075 s`, **`0 Highlight`**).
- [ ] **Sursaut & Mort :** utilise `ZombieAnimationController` (sursaut additif `Bone.Transform` sur `ZHit` + shrink-pop `0.18 s` sur `ZDeath`).
- [ ] **Audio & Capacités :** profil enregistré dans `AudioConfig.ZombieProfiles` (`spawnKey`, `attackKey`, `specialKey`, `deathKey`), poussière de course coupée en `Léger` et `> 90` st.
- [ ] **Lisibilité & Mini-Boss :** aucune capacité (`ZombieFumee`, `ZombieBarilTox`, `ZombieTitanChantier`) ne produit de brouillard opaque ni ne cache les plantes/zombies voisins ; micro-shake & vignette réservés aux Mini-Boss/Boss et coupés en `Léger`.

### 6.3 Checklist — Chaque Nouvelle Herbe Criarde (10 à venir)
- [ ] **Anticipation & Annulation :** compatible `ProximityPrompt` (`HoldDuration = 0.35 s`) ET `ClickDetector` ; vibration client pendant le hold avec **restauration exacte (`0.0000 st`) du pivot** en cas d'annulation.
- [ ] **Éjection & Audio :** clone client `Assets.Weeds` en vrille squash-stretch (`0.38 s`) + anneau terre + `<= 6–10` `SparkleBubble`, bulles cri/`+$`/`+⚙️` avec `UIScale` bounce (bornées par `MAX_ACTIVE_BILLBOARDS`), et profil enregistré dans `AudioConfig.WeedProfiles` (`pullKey`, `screamKey`, `pitchMult`).
- [ ] **Idle « Vie du Monde » (`E4`) :** animation d'attente éventuelle purement client, désactivée `> 90` st et en mode `Léger`, `0` trafic réseau supplémentaire.

---

## 7. Réglages par Défaut Exacts Retenus (Source de Vérité)

### 7.1 `src/shared/JuiceConfig.luau` — Profil Cible Officiel `"B"` (*Niveau 4 : Abusé Contrôlé*) & Composition `"Leger"`
> *(Note : `JuiceConfig.DEFAULT_MODE = "B"` est désormais activé par défaut en production suite à la validation utilisateur du **Niveau 4 : Abusé Contrôlé** ; le basculeur comparatif `A / B ★ / N5` + `F8` reste optionnel pour vérification.)*

| Paramètre (`JuiceProfile`) | Valeur Profil `"B"` (`Élevé`) | Effet de `GetEffectiveProfile("B", "Leger")` | Module consommateur principal |
| :--- | :---: | :---: | :--- |
| `plantAnticipationSec` | `0.055` *(×1.35 Bomba/Champi)* | `0.055` *(identité préservée)* | [PlantAnimationController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/PlantAnimationController.luau) |
| `plantSquashIntensity` | `1.00` | `1.00` | `PlantAnimationController.luau` |
| `plantRecoilIntensity` | `1.00` | `1.00` | `PlantAnimationController.luau` |
| `hatFollowThroughLag` | `1.00` | `1.00` | `PlantAnimationController.luau` |
| `zombieFlinchIntensity` | `1.00` | `1.00` | [ZombieAnimationController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/ZombieAnimationController.luau) |
| `zombieHitFlashAlpha` / `Sec` | `0.62` / `0.075 s` | `0.62` / `0.075 s` | [VFXManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VFXManager.luau) |
| `zombieDeathPopScale` | `1.00` | `1.00` | `ZombieAnimationController.luau` / `VFXManager.luau` |
| `particleCountMult` | `1.00` | **`0.48`** (`× 0.48`) | `VFXManager.luau` |
| `particleSizeMult` | `1.05` | **`0.945`** (`× 0.90`) | `VFXManager.luau` |
| `allowGroundRingNormalShot` | **`false`** | **`false`** | `VFXManager.luau` |
| `damagePopScale` | `1.00` | `1.00` | [VisualFXController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VisualFXController.luau) |
| `rewardPopBounceMult` | `1.00` | `1.00` | `VisualFXController.luau` |
| `orbArcPopHeight` | `2.20 st` | `2.20 st` | `VFXManager.luau` |
| `hudBadgePulseScale` | **`1.26`** | **`1.26`** | [HudLayoutController.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/HudLayoutController.luau) |
| `maxConcurrentVFX` | `120` | **`60`** | `VFXManager.luau` / [VFXConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/VFXConfig.luau) |
| `maxFloatingBillboards` | `28` | **`14`** | `VisualFXController.luau` / `VFXConfig.luau` |
| `bossShakeMult` | `1.00` | **`0`** | `VFXManager.luau` |
| `allowBigExplosionShake` | `true` | **`false`** | `VFXManager.luau` |
| `bossVignettePeakAlpha` | `0.24` (`Transp >= 0.76`) | **`0.14`** (`Transp >= 0.86`) | `VisualFXController.luau` |
| `weedHoldAnticipation` | `true` | `true` | `VFXManager.luau` |
| `weedEjectSpinIntensity` | `1.00` | `1.00` | `VFXManager.luau` |
| `labSquashAndBurst` | `1.00` | `1.00` | [OrganViewportPreview.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/OrganViewportPreview.luau) / [MachineUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/MachineUI.luau) |
| `audioPitchJitter` / `GainMult` | `0.08` / `1.05` | `0.08` / `1.05` | [AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/AudioManager.luau) |

### 7.2 `VFXConfig.luau`, `AudioConfig.luau` & Contrôleurs d'Animation
- **`VFXConfig.luau` :** `CULL_DISTANCE_STUDS = 90`, `CULL_OFF_DISTANCE_STUDS = 95`, `NETWORK_PROXIMITY_STUDS = 95`, `DEFAULT_QUALITY = "Eleve"`, `QUALITY_PRESETS.Eleve` (`burstScale = 1.0, maxEffectsPerSec = 90, allowCameraShake = true`), `QUALITY_PRESETS.Leger` (`burstScale = 0.5, maxEffectsPerSec = 42, allowCameraShake = false, allowAmbientCategoryParticles = false, allowSprintJumpDust = false`), `MAX_CONCURRENT_VFX = { Eleve = 120, Leger = 60 }`, `MAX_ACTIVE_BILLBOARDS = { Eleve = 28, Leger = 14 }`, `IMPACT_TINT_COLORS` (`Normal = 255,105,90`, `Crit = 255,215,85`, `Shield = 95,225,255`), `BOSS_VIGNETTE_COLORS` (`Shockwave = 165,75,255`, `Arrival = 255,215,85`).
- **`AudioConfig.luau` & `AudioManager.luau` :** `MAX_3D_VOICES = 24`, `MAX_2D_UI_VOICES = 8`, culling dur `CULL_PLOT_STUDS = 62` (`Plot60` à `0.0` dès `58` st), `CULL_AMBIENT_STUDS = 72`, `CULL_BOSS_STUDS = 78`, `CROSSFADE_DURATION_SEC = 0.8`, `ORB_COMBO_STEP = 0.035` (`max 1.38`), `10` catégories audio & profils pré-enregistrés `15` plantes / `15` zombies / `10` herbes.
- **`PlantAnimationController.luau` :** `CROSSFADE_SEC = 0.12`, `CULL_DISTANCE_STUDS = 95`, `PLOT_SCAN_RADIUS_STUDS = 115`, recul `recDur = 0.34 s`, `hatTr` déphasé `0.035 s`, `lockHeadToCore = true`.
- **`ZombieAnimationController.luau` :** `CROSSFADE_SEC = 0.12`, `CULL_DISTANCE_STUDS = 95`, `PLOT_SCAN_RADIUS_STUDS = 120`, `flinchDuration = 0.18 s`, `deathPopDuration = 0.22 s`, poussière de course `0.28 s` (`smoothSpeed > 3.8`).
