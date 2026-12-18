# 08 — Plan d'Intégration Futur Étape par Étape (**Non Appliqué**)

> **Rappel important :** Ce plan est fourni **uniquement pour exécution future après validation par Victoria**. Aucune de ces étapes n'a été lancée dans le dépôt ni dans Roblox Studio `Jardin1212`.

---

## Phase 1 — Préparation & Upload des Assets Audio (`.wav → .ogg`)

1. **Découpage des pistes multi-moments :**
   - `F06_Lab_Graft_Sequence_Retenu.wav` (`1.45 s`) → extraire les `4` segments unitaires (`Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_GraftSuccess`) en `.ogg` Vorbis (`44.1 kHz`, qualité `q6`).
   - `F09_Wave_Start_Cleared_Retenu.wav` (`1.65 s`) → séparer `Wave_Start_V2` et `Wave_Cleared_V2` / `Rebirth_Fanfare_V2`.
   - `F02_Pilot_ZombieBasique_Groan_B.wav` → extraire la couche pas `0..0.14 s` pour `Zombie_Move_Step`.
2. **Conversion `.wav → .ogg` & Upload Open Cloud :**
   - Encoder uniquement les pistes **retenues** (`~50` fichiers finaux, jamais les `*_Rejete.wav` / `*_Veto.wav`) sous le compte créateur `1707725392`.
   - Relever chaque `rbxassetid://...` retourné par l'API Open Cloud Assets et vérifier `IsReady == true` + `TimeLength > 0` dans Studio (zéro asset bloqué).

---

## Phase 2 — Intégration Config & Moteur Audio (`src/shared/` & `src/client/modules/`)

| Ordre | Fichier Cible Futur | Référence Brouillon Isolé | Modifications Exactes à Reporter |
| :---: | :--- | :--- | :--- |
| **1** | `src/shared/AudioConfig.luau` | [AudioConfig_PropositionRefonte.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/AudioConfig_PropositionRefonte.luau) | Injecter les `144` `SoundSpec` avec leurs vrais `rbxassetid://` (y compris `Juice_GaugeFull`, `Juice_Activate`, `Juice_Loop4s`, `Juice_End`, `UI_Close`, `UI_Notify_Soft`, `Lab_SynergyReveal`, `Music_WaveTension`, `Music_BossTheme`, `Amb_Danger_Layer`, et les `5` clés `F10_Frutiger_Aero`) ; mettre à jour `PlantProfiles` (`21`), `ZombieProfiles` (`25`), `WeedProfiles` (`10` finies + `4` alias) et `LegacyAliases`. |
| **2** | `src/client/modules/AudioManager.luau` | [AudioManager_PropositionHooks.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/AudioManager_PropositionHooks.luau) | Ajouter : (a) `StartJuiceBoostLoop` / `StopJuiceBoostLoop` / `StopAllJuiceBoostLoops` sous `Trove` + `generation` + `AncestryChanged` — **note importante :** `AudioManager.Play3D` retourne actuellement `()`, il faudra donc lors de l'intégration lui faire retourner un jeton de voix (`slotToken`) ou exposer `Stop3DSoundByKey` afin que `Stop3DSoundByToken` puisse couper `Juice_Loop4s` prématurément si la plante meurt ou est arrachée ; (b) `ApplyDynamicDucking` / `ReleaseDynamicDucking` / `StepDynamicDucking` dans `Heartbeat` ; (c) `SetCombatMusicState("Calm"\|"Wave"\|"Danger"\|"Boss")` ; (d) routage `"UI_Close"`, `"UI_Notify_Soft"`, `"SynergyReveal"`, `"FrutigerAero"`, et filtre `ShouldPlayDecorativeAudio` en `Léger`. |
| **3** | `src/client/modules/SettingsUI.luau` | [src_client_SettingsUI.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_client_SettingsUI.luau) | Relier l'état `vfxQuality` (`"Eleve" \| "Leger"`) à `AudioManager.ShouldPlayDecorativeAudio` et vérifier que les 3 curseurs (`musicVolume = 0.50`, `sfxVolume = 0.80`, `uiVolume = 0.80`) pilotent bien les nouveaux bus et le multiplicateur de ducking. |

---

## Phase 3 — Raccordement VFX, Animations & Interfaces Client (`src/client/modules/`)

| Ordre | Fichier Cible Futur | Raccordement Exact |
| :---: | :--- | :--- |
| **4** | `src/client/modules/VFXManager.luau` (`:3430`) | Intégrer [VFXManager_PropositionJuiceAudio.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/VFXManager_PropositionJuiceAudio.luau) : synchroniser `Juice_Activate` (suppression du fallback `Plant_Fertilize`), `Juice_Loop4s` (`+0.12 s`), `Juice_End` (`dur - 0.15 s` avec `aura.Enabled = false`), et arrêt net sur `AncestryChanged`. |
| **5** | `src/client/modules/HudLayoutController.luau` (`:2595`) | Mémoriser `prevJuiceGauge` et appeler `NotifyGaugeTransition` → `AudioManager.Play2D("Juice_GaugeFull", "SFX")` uniquement sur front montant `< 100 → >= 100`. |
| **6** | `src/client/modules/VisualFXController.luau` | Déclencher `Reward_NumberPop` uniquement sur `kind == "Reward" \| isJackpot == true` (jamais sur les `28` billboards dégâts/s) ; appeler `ApplyDynamicDucking("Reward" \| "Capsule")` et `UI_Notify_Soft` sur les toasts doux. |
| **7** | `src/client/modules/PlantAnimationController.luau` | Aligner l'anticipation sonore (`0.055 s` normal / `0.075 s` spécial) sur `Motor6D.C0` et déclencher `Plant_Victory` (1× par vague, `+0.22 s` après `WaveCleared`). |
| **8** | `src/client/modules/ZombieAnimationController.luau` | Déclencher `Zombie_Move_Step` (`ShouldPlayDecorativeAudio`, `> 90` st coupé, `pitchMult = 1.25` sur `Sprinter`/`Roller`), `Boss_TitanChantier_Warning` pendant l'arrêt `1.0 s`, et `Pilot_ZombieBasique_DeathPop` calé sur le shrink-pop `0.18 s`. |
| **9** | `src/client/modules/MachineUI.luau` & `OrganViewportPreview.luau` | Vérifier les `4` temps distincts de `playGraftSequence` (`OldOrganOut` → `NewOrganIn` → `Reassemble` `42 ms` → `GraftSuccess`), ajouter `Lab_SynergyReveal` (`+0.45 s` si synergie active), appeler `ApplyDynamicDucking("Labo")` sur `HybridBirth`, et garantir le nettoyage `sequenceTrove` si fermeture `< 0.4 s`. |
| **10** | `src/client/modules/GameOverUI.luau` & `WeatherVisuals.luau` | Sur `GameOverUI`, appeler `AudioManagerHooks.OnGameOverOpened(true)` à l'ouverture et `false` au clic `RetryWave` (musique maintenue à `-8 dB`) ; dans `WeatherVisuals.luau:718`, router `PluieFrutigerAero` / `PluieCristal` / `SoleilFrutiger` et le futur Biome `39B` vers `SetBiomeAudioProfile("FrutigerAero")`. |

---

## Phase 4 — Vérification Serveur & QA Studio (`Jardin1212`)

| Ordre | Fichier / Étape QA | Vérification Exigée |
| :---: | :--- | :--- |
| **11** | `src/server/CombatEngine.luau` & `WeedFarmService.luau` | Vérifier la cohérence des paquets `CombatVFXBatch` (`"JB"` pour Coup de Jus `4.0 s`, `"Crit"`, `"S"`, `"X"`, `"P"`, `"D"`) et des prompts `WeedFarmService` (`HoldDuration = 0.35 s`, `CramponPousse` `0.75 s` cran `50 %`, `TruffeRoi` `0.85 s` cran `45 %`) — **aucun trafic réseau supplémentaire** (`< 2 Ko/s`). |
| **12** | **Lint & Formatage CLI** | Exécuter `selene` (`0` erreur) et `stylua` sur tous les `.luau` modifiés avant sync Rojo. |
| **13** | **Playtest Studio + Stress 20 Parcelles + Mobile `800×360`** | Vérifier : (a) `active3D <= 24` et `active2D <= 8` en vague Boss `20` parcelles ; (b) `0` son collé après arrachage plante en plein Coup de Jus `4 s` ou fermeture rapide du Labo ; (c) retour au calme strict `5 s` après fin de vague ; (d) écoute comparative smartphone vs casque ; (e) `save_place` en nouvelle version Studio après validation finale. |
