# Rapport Final — Expansion Pré-V1.0 Brainrot Garden (`Jardin1212`)

> **Place Roblox Studio :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`)  
> **Version sauvegardée :** **`version 206`** (**Non publiée**, conforme R5)  
> **Verdict Final Gate 1 & Gate 2 :** **PASS** (`GATE_RESULT.md` PASS • `Shard A` PASS • `Shard B` CLEAN PASS • `Challenger` PASS avec `3` remarques mineures non bloquantes)  
> **Date :** 17/12/2026

---

## 1. Résumé Exécutif & Verdict Global

L'expansion pré-V1.0 de **Brainrot Garden (`Jardin1212`)** a été menée de bout en bout sur les jalons **`M0` → `M5`** (versions Studio **`v179` → `v184` → `v190` → `v200` → `v204` → `v206`**) :

- **Roster complet actif en Studio & sur disque :** **`21` Plantes** (6 base `v4.5` + 15 nouvelles, toutes dotées de `6` organes séparés dans `PlantParts`), **`25` Zombies** (10 base `v2` + 15 nouveaux, dont le Mini-Boss `ZombieTitanChantier`, avec strictly **`6` mutations canoniques** et `0` mutation inventée) et **`10` Herbes Criardes Évoluées** (plus **`4` alias hérités** pour rétrocompatibilité des sauvegardes).
- **Systèmes Boucle A/B complets :** Phase 1 Mini-polish Boucle A (`0.80 s` pousse/cooldown, `+1 ⚙️` Vague 1, `MiniCompass`, `MovePlant`, recyclage `+1 ⚙️`), **Coup de Jus `4 s`** (`×2.2` cadence / `×1.5` dégâts), **`8` Synergies d'organes** (avec garde strict `>= 2` espèces distinctes), **Récolte hors-ligne liée à l'armée réelle** (`savedPlotArmy` cap `45`), **`GameOverUI` Contre conseillé** vers `MachineUI.OpenWithCounter`, et adaptation complète Desktop + Mobile `800×360` (`ShopUI` 21 plantes, `CodexUI` virtualisé + Vue Explosée 3D, `Hotbar` horizontale 21 plantes).
- **Verdict technique :** **`0` erreur / `0` warning `selene`**, **`stylua --check` exit `0`**, **`57/57` parité Studio↔Disque** (`0` diff, `0` erreur de compilation), **`EconomySimulator.RunAll()` `0` échec**, **stress 20 parcelles `3.793 ms` avg**, réseau visuel `UnreliableRemoteEvent` à **`124.4 B/s`**, **`0` erreur Luau de gameplay** en Playtest Desktop & Mobile `800×360`.

---

## 2. État Initial Vérifié (`Jardin1212` `v176`/`v177` & Drift Studio/Disque)

Avant le premier patch `M0`, l'audit du socle de départ (`v176`/`v177`, non publié) a mis en évidence :
- **Dérive Studio ↔ Disque :** `src/client/modules/VFXManager.luau` présentait un écart de `154` octets aux lignes `974–978` (`restoreZombieFlashColors` sur disque disposait de la garde `state.timerThread ~= coroutine.running()`), et `JuiceConfig.luau` / `JuiceSwitcherUI.luau` différaient de `-1` octet (fin de ligne). Les 3 fichiers ont été réconciliés dès `M0` (`v179`), aboutissant à **`57/57` scripts identiques** (vérifiés par hash FNV-1a + taille en octets au `GATE_RESULT.md`).
- **Warnings `selene` préexistants :** `8` warnings dans `src/client/modules/LeaderboardUI.luau` (`UDim2.new` et `Enum.Font.GothamSemibold`). Corrigés en `M0` → `selene src/` à `0` erreur et `0` warning.
- **`JuiceSwitcherUI` :** `JuiceConfig.DEFAULT_MODE = "B"` était déjà actif par défaut, mais `JuiceSwitcherUI` démarrait visible (`Root.Visible = true`). Verrouillé à `isVisible = false`, `Root.Visible = false` par défaut même en Studio, accessible uniquement si `RunService:IsStudio() == true and ReplicatedStorage:GetAttribute("DevToolsEnabled") == true` (`F8` inerte sinon).

---

## 3. Audit & Bilan Phase 1 Mini-Polish Boucle A (`M0`, `v179`)

Toutes les exigences `10 ter` de `PLAN_06` ont été implémentées et vérifiées en Studio Playtest (`GATE_M0.md`, `v179`) :
1. **Pousse visuelle `0.80 s` + Cooldown Hotbar :** `CombatEngine.animatePlantGrow` porté à `0.80 s` (`PLANT_GROW_DURATION_SEC = 0.80`), rejet serveur `< 0.80 s` vérifié (`plantCount == 1` sur double pose à `+0.05 s`), et `CooldownOverlay` actif sur la Hotbar.
2. **Vague 1 (`+1 ⚙️` & `2.40 s`) :** `GameConfig.GetWaveOrganPartsReward(1) == 1` même hors tutoriel (vérifié en Playtest `ORG 2 -> 3` à `V1`), et `spawnInterval V1 = 2.40 s` (intervalles mesurés `[2.40, 2.42, 2.40, 2.42] s`).
3. **`MiniCompass` 1 ligne & `LaboBadge` :** `MiniCompass` (`26 px`) visible sur Desktop (`929,90-1139,116`) et Mobile `800×360` (`279,68-426,87`), auto-masqué à l'ouverture de modales/Boss/Steal/Tuto, et pastille `LaboBadge` visible dès `organParts >= 1`.
4. **Déplacement gratuit inter-vagues (`MovePlant`) :** flux 2 étapes `PlotInteraction` préservant niveau, PV max, ADN, organes et `GrowDone = true` ; 2e déplacement et déplacement en vague active bloqués par le serveur.
5. **Recyclage Labo → `+1 ⚙️` :** `RecycleSeedBtn` (`♻️ +85 $ & +1 ⚙️`) crédite simultanément Cash et `+1 ⚙️`.
6. **Projectiles hybrides :** `CombatEngine` renseigne `projPart:SetAttribute("Species", profile.sourceSpecies)` (`Limbs` armé prioritaire sur `Core`) et `Element`.

---

## 4. Inventaire Complet des Références (`INVENTAIRE_COMPLET_REFERENCES.md`)

L'audit binaire SHA256 + inspection pixel-à-pixel sur `docs/`, `moodboard*`, `blender/`, `assets/` a contrôlé **`4 611` fichiers** (`4 050` PNG/JPG hors `.gif`/`.webp` + `121` GIFs) :
- **`0` fichier corrompu** (headers PNG/JPEG valides) et **`0` copie déguisée inter-personnages** (pixels décompressés distincts).
- **`76` images RGB unies vérifiées légitimes :** `6` flipbooks `#FFFFFF` tintables à canal Alpha variable (`ct=6`), `54` cartes PBR Metallic `0.0`, `10` props et `6` renders clay/alpha.
- **Couverture réelle exploitée :**
  - **`15` Nouvelles Plantes :** `330` PNG (`15/15` complètes à `100 %`, toutes vues + vue explosée + A/B/C).
  - **`15` Nouveaux Zombies :** `101 / 258` PNG uniques (`01..05` à `17/17`, `06` à `4/17`, `07..15` à `1/17` vue maître `01_principal_3q_avant.png` + `3` planches comparatives + `15` fiches).
  - **`10` Nouvelles Herbes :** `63 / 193` PNG uniques (`01` & `02` à `19/19`, `03` à `15/19`, `04..10` à `1/19` vue maître + `3` planches comparatives + `10` fiches).
  - **Portraits `512×512` :** les `40` nouveaux personnages disposent chacun d'un portrait transparent `512×512` rendu dans Blender et uploadé/approuvé Open Cloud (`UIThemeAssets.Portraits` : `21/21` plantes, `10/10` herbes, `15/25` nouveaux zombies + fallback `ViewportFrame`/emblèmes pour les `10` zombies historiques).

---

## 5. Bilan Pilote (`M1`, `v184` — `MentheChill`, `ZombieInfirmier`, `Paniquille`)

Validé en `GATE_M1.md` (`v184`, `manifest_pilote.json`) :
- **`MentheChill` (Plante Gel) :** `3 816` tris (`< 4 500`), `6` organes `PlantParts`, `6/6 Motor6D Active = true`, `CoreIdleDeltaDeg = 2.140°`, `0 ScaleTo`, ralentissement Gel (`3.15 -> 1.60 st/s`, respect `immuneSlow`), greffes croisées avec `PistoSigma` et `TournesolSkibidi` à **`0` partie flottante** (`Hat-Core = -0.117 / -0.351 st`), audio `Shoot_MentheChill` (`109909070520493`, `0.433 s` ready).
- **`ZombieInfirmier` (Zombie Soigneur) :** `5 386` tris, `17` os, `5` sous-meshes + `Equip_MedicalPack` (`Chest`) + `Muzzle_Heal`, `ZWalk` (`9.42°`) & `ZHealCast` avec `InfirmierHealBeam` + `HealPlusSparkles` (`<= 5` part.), flash teinte `SurfaceAppearance.Color` (`0 Highlight`), audio `Zombie_InfirmierHeal` (`108172050370484`, `0.633 s` ready).
- **`Paniquille` (Herbe Criarde) :** `2 200` tris (`< 2 400`), posée au sol (`deltaY = 0.0442 st`), réaction client `<= 14 st` active en `Élevé` (`6.715`) et coupée en `Léger` (`0.0000`), restauration exacte `0.0000 st` après annulation de hold, éjection vrille + `+5 $` + `+0.5 s` combo, audio `Weed_PaniquilleScream` (`103262218811001`, `0.700 s` ready).

---

## 6. Production 3D & Rigs des 21 Plantes (6 Organes)

- **6 Plantes Base `v4.5` (`REWORK_3D_MASTER_REPORT.md`) :** `TournesolSkibidi` (`4 336` tris), `PistoSigma` (`4 268`), `NoixGigaChad` (`4 260`), `CactusTungTung` (`4 256`), `ChampiAcide` (`4 504`), `BombaBrainrot` (`4 434`).
- **15 Nouvelles Plantes (`M1–M3`, `1 764` à `3 816` tris, toutes `< 4 500` tris & `10/10` QA Blender) :**
  - *Pilote :* `MentheChill` (`3 816`).
  - *Lot 1 :* `AloeDocteur` (`2 834`), `PimentTurbo` (`2 388`), `TrefleStonks` (`2 280`), `BambouSniper` (`2 020`).
  - *Lot 2 :* `OignonPleureur` (`2 516`), `DioneeCroqueuse` (`2 524`), `CitrouilleBunker` (`2 516`), `OrchideeAimant` (`3 562`, embouts/supports ressoudés en M3), `MaisPopcorn` (`1 862`).
  - *Lot 3 :* `AnanasBass` (`2 862`), `LotusCristal` (`1 764`), `BananeGlissade` (`2 038`), `RafflesiaToxique` (`2 314`, largeur Studio `3.67 <= 5.5 st`), `DragonfruitOmega` (`1 916`, verrouillée Rebirth 1).
- **Calibration Studio :** échelle `1/0.28` (`3.5714x`), orientation `+X`, `minY = 0`, `Root` seul ancré, `Organ_*` désancrés/massless, `Head` enfant de `Core`, `PlantParts/{Bases,Stems,Limbs,Cores,Heads,Hats}` peuplés pour toutes les espèces (`23` entrées/dossier avec `Default` & `CalibrationWitness`), et sockets exacts (`Muzzle_Core`, `Muzzle_L`/`R`, `Muzzle_Throw`, `Orb_Top`) complets dans `PlantAssembler.EnsureMultiWeaponSockets`.

---

## 7. Production 3D & Rigs des 25 Zombies (17 Os, `0` Mutation Inventée)

- **10 Zombies & Boss Base `v2` (`4 232` à `6 224` tris) :** `ZombieBasique` (`5 140`), `ZombieCone` (`4 956`), `ZombieSprinter` (`5 280`), `ZombieBoss` (`6 224`), `ZombieConeTriple` (`4 800`), `ZombieBouclier` (`5 212`), `ZombieVRGlitch` (`4 988`), `ZombieInvoqueur` (`4 648`), `ZombieTresor` (`5 016`), `ZombieMini` (`4 232`).
- **15 Nouveaux Zombies (`M1–M3`, `4 312` à `5 552` tris, `10/10` QA Blender) :**
  - *Pilote :* `ZombieInfirmier` (`5 386`, `Equip_MedicalPack`).
  - *Lot 1 :* `ZombieCatapulte` (`4 312`, `Equip_PizzaCatapult`), `ZombieParkour` (`4 388`, `Equip_VaultPole`).
  - *Lot 2 :* `ZombieBelier` (`5 196`, `Equip_FridgeDoor`), `ZombieChefMetal` (`5 304`, `Equip_PotHat`), `ZombieBarilTox` (`5 396`, `Equip_Barrel`), `ZombieCryo` (`4 978`, `Equip_CryoTank`), `ZombieRoller` (`5 196`, `Equip_RollerSkates`), `ZombieAspiCash` (`5 028`, `Equip_VacuumPack`).
  - *Lot 3 :* `ZombieTambour` (`5 360`, `Equip_BassDrum`), `ZombieRuche` (`5 358`, `Equip_HivePack`, cap `<= 6` drones/parcelle), `ZombieMiroir` (`5 228`, `Equip_MirrorShield`, os `LowerArm.R` restauré en import Studio pour garantir `17/17` os), `ZombieFumee` (`5 362`, `Equip_SmokeBelt`), `ZombieGigogne` (`5 202`, `Equip_MatryoshkaShell`, split unique `< 35 %` en 2 mini-gigognes `0.55x`), et Mini-Boss **`ZombieTitanChantier`** (`5 552` tris `< 6 500`, `6.16 st`, `Equip_Jackhammer`, V8/12/16+).
- **Mutations :** strictement **`6`** (`Carapace`, `Sauteur`, `Ignifuge`, `Antigivre`, `Regenerant`, `SurchargeBrainrot`) — **`0` mutation inventée**.

---

## 8. Production 3D & Mécaniques des 10 Herbes Criardes (`PLAN_10`)

- **10 Herbes Évoluées (`1 078` à `2 200` tris, `< 2 400` tris, `10/10` QA) :** `Paniquille` (`2 200`, `26 %`), `PitiePousse` (`1 516`, `22 %`), `RonflHerbe` (`1 574`, `18 %`), `RougiPousse` (`1 252`, `11 %`), `RigolHerbe` (`1 312`, `9 %`), `RonceRage` (`1 078`, `5 %`), `CramponPousse` (`1 092`, `4 %`, `×2` quêtes), `ChocRacine` (`1 232`, `2.5 %`, Fragment ADN), `DivaFleur` (`1 654`, `1.7 %`, Fragment Capsule), `TruffeRoi` (`1 438`, `0.8 %`, `+1 ⚙️` + `Crown_Royal`). Poids total = **`100.0`**, gain cash moyen = **`8.50 $`**.
- **4 Alias Hérités conservés (`WEED_LEGACY_ALIASES`) :** `HerbeHurlante -> Paniquille`, `RonceBrainrot -> RonceRage`, `MandragoreDoree -> DivaFleur`, `TruffeSkibidi -> TruffeRoi` (`ReplicatedStorage.Assets.Weeds` = `14` modèles).
- **Mécaniques & Caps `PLAN_10` :** `16` emplacements (`MinSpacing = 4.808 >= 4.8 st`), Rosée (`3` cap), Compost (`4/4 -> +1 Engrais`, cap `3/15 min`), Fragments ADN (`4/4 -> Bon Labo -50 %` **cash uniquement**), Fragments Capsule (`5/5 -> Capsule Rare`, cap `1/h`), boosts non cumulables (`Fou Rire` `15 s` Hub, `Rage Verte` `20 s`), et **`WeedZoneMiniPill`** contextuelle visible uniquement dans la `WeedZone` sur Desktop & `800×360`.

---

## 9. Animations & Conformité Charte Juice Niveau 4

- **Plantes (`PlantAnimationClips.luau` + `PlantAnimationController.luau`) :** `21/21` espèces dotées de clips Slerp `60 FPS` (`Idle`, `Shoot`/`ShootL`/`ShootR`, `Hit`, et `JB` sur les `15` nouvelles) pilotés par `Motor6D.C0 = baseC0 * finalCF`, **`0 ScaleTo`** (`Scale = 1.000` vérifié), anticipation `0.055 s` (`0.074 s` spéciale), recul `0.34 s`, suivi `Hat` `0.035 s` avec `Head` enfant de `Core`.
- **Zombies (`ZombieAnimationClips.luau` + `ZombieAnimationController.luau`) :** `13` clips (`Idle`, `Walk`, `Run`, `Bite`, `Hit`, `Death`, `BossStomp` + **`6` nouveaux** `ZHealCast`, `ZLobThrow`, `ZPoleVault`, `ZRamCharge`, `ZSlamDrill`, `ZSpecialCast`) via `Bone.Transform`, sursaut additif `ZHit` `0.18 s`, shrink-pop `ZDeath` `0.22 s` (`minScale = 0.10–0.18`).
- **Conformité Niveau 4 (« Abusé Contrôlé ») :** `JuiceConfig.DEFAULT_MODE = "B"` actif par défaut, `JuiceSwitcherUI` masqué hors `Studio + DevToolsEnabled`, `56/56` fiches vérifiées dans `CHECKLISTS_CHARTE_JUICE_56.md`.

---

## 10. VFX & Budgets Mobile `Élevé` / `Léger`

- **Flipbooks `#FFFFFF` tintables & zéro pollution visuelle :** `allowGroundRingNormalShot = false` (`0 ShockRing` sur tirs normaux `"H"`), flash zombie par `SurfaceAppearance.Color` `0.075 s` (**`0 Highlight`** hors Boss/Mini-Boss/Capsules/Sélection), **`0` fumée opaque** (y compris `ZombieFumee` et `RafflesiaToxique`), **`0` flash blanc plein écran**.
- **Budgets `VFXConfig` / `JuiceConfig` :**
  - `Élevé` (`Mode B`) : `120` VFX max, `28` billboards, `burstScale = 1.0`, secousse uniquement Boss & `BombaBrainrot` `"X"`.
  - `Léger` (téléphone faible perf) : `60` VFX max (`particleCountMult = 0.48`), `14` billboards, `allowCameraShake = false` (`CamOffset = 0.0000` vérifié en Playtest), `WeatherVisuals` réduit (`0.35×` sans éclaboussures sol), poussière course & réactions herbes coupées.
- **Retour au calme strict :** `GetActiveVFXCount() == 0`, `CamOffset == Vector3.zero` vérifiés `5 s` après combat.

---

## 11. Audio R5 & Anti-Saturation `20+` Plantes

- **`113` `SoundSpec` configurés dans `AudioConfig.luau` :** `67` IDs historiques (`58` `.ogg` + `Weed_Scream_Base` + `8` ambiances Creator Store) + **`40` nouveaux sons `.ogg` Vorbis synthétisés sur mesure dans Blender** (`15` plantes + `15` zombies + `10` herbes, `100 %` libres de droits R5) + compléments UI/Boss.
- **Vérification Studio :** `PROFILES(P=21 Z=25 W=14) UniqueSounds=78 Ready=78 Failed=0 MissingId=0` — **100 % `IsReady == true` et `TimeLength > 0`** (`0.40–0.70 s`).
- **Moteur `AudioManager.luau` :** `AudioPlayer`/`Wire`/`AudioEmitter`, pool **`24` voix 3D + `8` voix 2D**, pitch jitter `±0.08`, gain `1.05`, culling dur **`Plot60` `> 62 st`** (`0.0` dès `58 st`), `minIntervalSec` anti-saturation sous `PimentTurbo` + `Coup de Jus`, et routage `PlantAnimationController` sur `limbsAudioSpecies` vérifié (`MAJOR-1` fixé au Gate 1).

---

## 12. Hybridation Labo, Vue Explosée & `8` Synergies d'Organes

- **Labo 3D (`MachineUI.luau` + `OrganViewportPreview.luau`) :** vue explosée 6 organes (`ExplodedLabel_*`), séquence d'éjection/insertion/réassemblage, naissance hybride, **aperçu numérique + badge `Synergies` Avant→Après** (`Piment→Menthe : 🔥❄️ +Pyro-Cryo (+18 % Dégâts vs Bouclier)`), badge **`🎟️ BON -50% CASH`** (réduit uniquement le cash, jamais `-⚙️`), blocage duplication `HybridizeSeeds` même espèce, confirmation 2 étapes recyclage.
- **Codex 3D (`CodexUI.luau`) :** `21` plantes, `25` zombies, Herbier `10` herbes, `8` synergies, virtualisation scroll (`8` enfants matérialisés) et bascule Complète ↔ Vue Explosée intégrée (`DetailExplodeBtn`).
- **`8` Synergies déterministes (`GeneticsSystem.EvaluateSynergies`) :** `PyroCryo`, `BioToxique`, `SniperCrit`, `BunkerEpineux`, `EcoJackpot`, `ControleSonique`, `AimantCristal`, `ChaosBrainrot` — **garde strict `distinctCount >= 2`** (`0` synergie déclenchée sur `105` sondes mono-espèces pures), plafonds `<= 1.30` / `<= 0.30`.

---

## 13. Coup de Jus / Survoltage (`4 s`)

- **Jauge serveur `juiceGauge` (`0..100`) :** remplie par les kills/dégâts/fins de vague ; bouton `JuiceBoostBtn` actif uniquement en vague (`⚡ Coup de Jus PRÊT !`, désactivé entre vagues) + bouton secours dans `PlantInspectUI`.
- **Effet `TriggerJuiceBoost` :** durée **`4.0 s`**, cadence **`×2.2`**, dégâts **`×1.5`**, animation `"JB"` `Motor6D.C0` + aura/étincelles conformes Niveau 4 (`0` flash plein écran, `0` `Highlight`), réinitialisation atomique sur `UprootPlant`/`GameOver`/`RestartPlot`/`RetryWave` (`BoostOn=true -> BoostOffAfter4s=true` vérifié sur `DragonfruitOmega` au `GATE_RESULT.md`).

---

## 14. Récolte Hors-Ligne Liée à l'Armée Réelle

- **Persistance (`ProfileStore.luau`) :** `savedPlotArmy` (cap **`45` entrées** compactes `{ p, s, o, r, e, c, u }`, sanitizées) rafraîchi à chaque plantation/arrachage/déplacement/amélioration/greffe/fin de vague/Rebirth/`PlayerRemoving`/`BindToClose`.
- **Calcul rétrocompatible (`GameConfig.ComputeOfflineHarvest`) :** conserve sa signature 4-args et ajoute le 5e argument optionnel `armyEntries` (`OFFLINE_RARITY_BONUS.Brainrot = 0.40`). Sur `4 h` hors-ligne, calcul vérifié en Studio (`OffCash = 1014`, `OffOrg = 1`, `ArmyRoundTrip = true`) et affiché dans `RetentionUI.OfflineArmyCard` (`Plantes : 5 • Hybrides : 1 • Bonus : ×2.14`).

---

## 15. Adaptations UI PC & Mobile `800×360` + `GameOverUI` Contre Conseillé

- **Mobile-first `Samsung Galaxy A06` (`800×360`, `Viewport = 705×338`) :**
  - `HudLayoutController` : `Hotbar` horizontale scrollable **`21` plantes** (`CanvasX = 1245`) + outils épinglés (`0` chevauchement avec joystick/saut), `selectHotbarSlot` normalisé par `currentHudScale`.
  - `LeftActionColumn` (`MovePlantButton` + `JuiceBoostBtn`), `MiniCompass`, `WavePreviewCard` (Vague 8 Mini-Boss), `StealHudBanner` (`92 px` d'écart avec `WavePreviewCard`), `RetentionUI`, `QuestsUI`, `BossUI` (`CardInfoScroll`), `ShopUI` (`21` plantes + filtres/recherche/tri + verrou Rebirth 1 `DragonfruitOmega`) et `UISkinHelper` (`USE_SKIN_ASSETS = true / false`) tous vérifiés sans coupe ni collision.
- **`GameOverUI` « Contre conseillé » :** affiche `CounterCard` dynamique ciblé sur le zombie tueur (`GameConfig.ZOMBIE_COUNTER_ADVICE` pour `25` zombies) avec portrait + explication tactique et CTA `🧬 Greffer le contre au Labo` ouvrant directement `MachineUI.OpenWithCounter(counterSpec)`.

---

## 16. Équilibrage & Résultats `EconomySimulator`

- **`EconomySimulator.RunAll()` (exécuté via `lune 0.11.2` ET dans Studio Edit `v206`) :** **`RESULTAT: SUCCES (0 echec)`**, `ok = true`, `failed = 0`.
- **Métriques validées :** `Roster 21P / 25Z / 10H (6 Mut)`, `8 Synergies OK (0 pure)`, `CoupDeJus 4s`, `Offline Army 2022$ -> 3675$ (x2.49)`, `V1 = 2.40 s` (+`1 ⚙️`), courbe 10 min (`t = 331 s`, `1re Greffe` à `t = 64 s`), vagues `V1–V25` valides (`ZombieTitanChantier` V8/12/16/20/24, `ZombieBoss` V5/10/15/20/25, `V20 ×3.28 HP`).

---

## 17. Conformité R5 (`0` Publication, `0` Robux/Paywall, `0` Mutation Inventée)

- **Place `Jardin1212` :** sauvegardée à **`version 206`**, **strictement non publiée**.
- **Monétisation / Paywall :** **`0`** `MarketplaceService`, **`0`** `PromptProductPurchase`/`GamePass`, **`0`** lootbox Robux. Seules des structures de données neutres sans statistique combat (`COSMETIC_SLOTS`, `ProfileStore.{cosmeticInventory, equippedCosmetics, comfortSettings, seasonPassProgress, giftFlags}`) préparent V1.0+.
- **Périmètre pré-V1.0 :** **`0` mutation zombie inventée** (`6` conservées), **`0` code duel V1.0B / invasion forcée V1.0A** (`StealSeedService` limité à l'arène capsules existante).

---

## 18. Résultats Playtest Studio Complet (`selene` / `stylua` / Perf / Gate 2)

- **Outils CLI (`v206`) :** `selene src/` = **`0` erreur, `0` warning, `0` parse error** • `stylua --check src/` = **exit `0`** • Parité Studio ↔ Disque = **`57/57` (`0` diff, `0` erreur de compilation)**.
- **Stress 20 parcelles (`114` plantes synthétiques + `76` zombies synthétiques, `207` frames) :** **`heartbeatAvgMs = 3.793 ms`**, **`heartbeatP95Ms = 5.074 ms`**, `heartbeatMaxMs = 7.176 ms` (`< 8 ms` ✅).
- **Réseau visuel 20 joueurs :** `CombatVFXBatch` et `PlantAnimAction` en `UnreliableRemoteEvent` (`<= 95 st`, batch `0.06 s`), mesuré à **`124.4 B/s`** en combat actif (`<< 2 048 B/s`).
- **Console Playtest (`Desktop` & `Mobile 800×360` `Élevé`/`Léger`) :** **`0` erreur Luau de gameplay**.
- **Gate 2 Review :** `Shard A` (`src/shared` + `src/server`) **PASS**, `Shard B` (`src/client`) **CLEAN PASS**, `Challenger` **PASS avec `3` observations mineures non bloquantes** (à garder en référence pour le prochain cycle) :
  1. `AudioConfig.Sounds.Zombie_TitanChantierSlam.attenuationCurve` écrit `"Plot80"` au lieu de `"Boss80"` (repli silencieux sur `"Plot60"` `62 st`).
  2. `VFXConfig` référence `"ShockwaveRing"` sur `5` entrées alors que `VFXAssets.Flipbooks` définit `"ShockRing"` (contourné sans erreur dans `VFXManager.luau`).
  3. Durcissement défensif optionnel : plafond `MAX_ANIM_BATCH_PER_PLOT` sur `queuePlantAnimAction` et vérification `GameConfig.PLANTS[plantId]` dans `evaluateOfflineArmySummary` / `sanitizePlotArmyList`.

---

## 19. Index Vidéo Récapitulative, Timecodes & Chemins Bruts

- **Vidéo récapitulative chapitrée (Blender 5.3 VSE, `1280×720`, `30 fps`, H264 + AAC, `04:41` / `281 s` / `8 430` frames, `86 704 076` octets, bandeau permanent R6 `Nom | Type | Étape | Lot | MM:SS` sur chaque frame) :**
  - [docs/previews/expansion_v1/BrainrotGarden_Expansion_Recap_Final.mp4](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/BrainrotGarden_Expansion_Recap_Final.mp4)
- **Index complet des timecodes (43 segments / 7 chapitres) :**
  - [docs/previews/expansion_v1/INDEX_TIMECODES.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/INDEX_TIMECODES.md) (`00:00-00:04` Intro • `00:04-00:34` Ch.01 M0 • `00:34-01:22` Ch.02 Pilote • `01:22-01:58` Ch.03 Lot 1 & Coup de Jus • `01:58-02:36` Ch.04 Lot 2 (15) • `02:36-03:34` Ch.05 Lot 3 & Titan (14) • `03:34-04:16` Ch.06 Labo/Codex/Contre • `04:16-04:41` Ch.07 Boutique 21P / Mobile `800×360` / Bilan `21/25/10`)
- **Checklists Charte Juice Niveau 4 (`56/56` + `4` alias) :**
  - [docs/previews/expansion_v1/CHECKLISTS_CHARTE_JUICE_56.md](file:///c:/Users/steve/Desktop/Roblox/docs/previews/expansion_v1/CHECKLISTS_CHARTE_JUICE_56.md)
- **Dossiers bruts de preuves & manifestes :**
  - `docs/previews/expansion_v1/m0_phase1/{before,after,annotated}/`
  - `docs/previews/expansion_v1/pilote/{blender,studio_edit,studio_playtest}/` + `blender/assets/expansion_v1/pilote/manifest_pilote.json`
  - `docs/previews/expansion_v1/lot1/{blender,studio_edit,studio_playtest}/` + `blender/assets/expansion_v1/lot1/manifest_lot1.json`
  - `docs/previews/expansion_v1/lot2/{blender,studio_edit}/`, `lot3/{blender,studio_edit}/`, `lot2_3/studio_playtest/` + `blender/assets/expansion_v1/lot2/manifest_lot2.json` & `lot3/manifest_lot3.json`
  - `docs/previews/expansion_v1/m4_ui_balance/{before,after}/`
  - `docs/previews/expansion_v1/recap_clips/` (`clip_01`..`clip_06` + `clips_manifest.json`)
  - `docs/SUIVI_EXPANSION_PRE_V1.md`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`.

---

## 20. Reste à Faire Humain (`Jalon Bêta 1` & `Jalon Bêta 2`)

Les chantiers techniques pré-V1.0 (`M0–M5`) étant achevés et sauvegardés en **`version 206` (non publiée)**, les étapes suivantes nécessitent l'intervention humaine du créateur :
1. **🎯 Jalon Bêta 1 — Playtest 5 Inconnus (Phase 1 Boucle A) :** tester avec `5` joueurs externes sans guidage via [PLAYTEST_5_INCONNUS_GUIDE.md](file:///c:/Users/steve/Desktop/Roblox/docs/PLAYTEST_5_INCONNUS_GUIDE.md) pour valider le FTUE 60 s, la compréhension du Labo (`+1 ⚙️` V1, recyclage, déplacement inter-vagues) et le fun.
2. **🎯 Jalon Bêta 2 — Playtest Humain Phase 2 (Boucle B `21/25/10`) :** observer les joueurs sur les synergies d'organes, le bouton **Coup de Jus `4 s`** sur mobile `800×360`, le Contre conseillé `GameOverUI -> Labo` et les `10` herbes criardes, puis appliquer les `3` micro-durcissements mineurs du Challenger si souhaité.
3. **Suite Roadmap (`PLAN_04` / `PLAN_06`) & Synchro Drive :** une fois la Boucle B validée humainement, engager `39B` (Biome *Frutiger Aero*), `41` (Manette), `V1.0A` (Coop/Événements), `V1.0B` (Duel `3 min`), `45` (Monétisation directe `PolicyService`) et décider manuellement de la publication publique ; synchroniser les fichiers Markdown mis à jour sur Google Drive via `gdrive` si souhaité.
