# Index du Dossier Isolé & Procédure de Suppression Propre (`preparation_sons_beaux`)

> **Statut d'isolation strict :** Ce dossier (`docs/preparation_sons_beaux/`) est **100 % isolé** du jeu *Brainrot Garden* (`src/`, `assets/`, `blender/`, `docs/plans/`, place Studio `Jardin1212`).  
> **Zéro modification appliquée :** Aucun fichier de code actif, aucun asset, aucun script Rojo et aucune sauvegarde Roblox Studio n'a été touché.  
> **Usage :** Revue du matin par Victoria (écoute des prototypes `.wav`, lecture des compétitions `F01..F10`, relecture des propositions Luau non appliquées).

---

## 1. Arborescence Complète & Guide de Navigation Rapide

```text
docs/preparation_sons_beaux/
├── 00_INDEX_DOSSIER_ET_PROCEDURE_SUPPRESSION.md  ← Vous êtes ici (index + suppression en 1 commande)
├── README_MORNING_REVIEW.md                        ← Point d'entrée principal de la revue du matin
├── 01_RESUME_EXECUTIF.md                           ← Décisions clés, gains Niv. 4 & chiffres
├── 02_CANDIDATES_PAR_FAMILLE_SYNTHESE.md           ← Vue synthétique F01..F10
├── 03_PROTOTYPES_AUDIO_ET_QA.md                    ← Inventaire des .wav, mesures FFT & Nano Banana 3 (N/A)
├── 04_RAPPORTS_CRITIQUE_JUGE_TECHNIQUE.md          ← Critique, Vetos du Juge (Round 1 → Round 2) & Technique
├── 05_CANDIDATES_RETENUES.md                       ← Catalogue des candidates retenues (toutes familles)
├── 06_CANDIDATES_REJETEES_ARCHIVES.md              ← Archives des candidates rejetées & motifs exacts
├── 07_TABLE_VOLUMES_PRIORITES_VOIX.md              ← Matrice des 144 clés audio, volumes, priorités & bus
├── 08_PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md          ← Plan futur pas-à-pas (si Victoria valide)
├── 09_RISQUES_ET_POINTS_VICTORIA.md                ← Points ouverts à trancher par Victoria
├── 10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md      ← Preuve d'intégrité SHA-256 (5 763 fichiers) & inventaire 4 parties
│
├── familles/                                       ← Compétitions 6 rôles + 13 champs + tables F01..F10
│   ├── F01_Plantes.md
│   ├── F02_Pilotes_7.md
│   ├── F03_Zombies.md
│   ├── F04_Herbes_Criardes.md
│   ├── F05_Recompenses.md
│   ├── F06_Labo.md
│   ├── F07_Coup_De_Jus_4s.md
│   ├── F08_UI.md
│   ├── F09_Ambiance_Musique.md
│   └── F10_Frutiger_Aero.md
│
├── copies_reference/                               ← 7 copies EXACTES octet pour octet de l'existant
│   ├── src_shared_AudioConfig.luau
│   ├── src_client_AudioManager.luau
│   ├── src_client_SettingsUI.luau
│   ├── src_shared_JuiceConfig.luau
│   ├── src_client_VFXManager.luau
│   ├── docs_CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md
│   └── docs_CHARTE_JUICE_VFX_ANIMATIONS.md
│
├── propositions_code_non_appliquees/               ← Brouillons Luau isolés (`-- NON APPLIQUÉ`)
│   ├── AudioConfig_PropositionRefonte.luau         ← 144 SoundSpecs F01..F10 + 21 Plantes / 25 Zombies / 14 Herbes
│   ├── AudioManager_PropositionHooks.luau          ← Coup de Jus 4s (Trove), Ducking, Musique dynamique, Frutiger Aero
│   └── VFXManager_PropositionJuiceAudio.luau       ← Synchro `Juice_GaugeFull` / `Activate` / `Loop4s` / `End`
│
├── prototypes_audio/                               ← Prototypes .wav synthétisés (44.1 kHz, 16-bit PCM) + qa_report.json
├── scripts_audio/                                  ← Générateurs Python Blender 5.3 + script QA `qa_verify_wavs.py`
└── visuels_nano_banana/                            ← Prompts Nano Banana 3 prêts à relancer & journal quota HTTP 429
    └── PROMPTS_ET_STATUT_NANO_BANANA_3.md
```

### Ordre de lecture conseillé pour la revue du matin (10–15 min)
1. [README_MORNING_REVIEW.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/README_MORNING_REVIEW.md) puis [01_RESUME_EXECUTIF.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/01_RESUME_EXECUTIF.md).
2. Écouter les fichiers `.wav` dans [prototypes_audio/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/) en parallèle de [05_CANDIDATES_RETENUES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/05_CANDIDATES_RETENUES.md) (et comparer les paires `_R1_Veto` / `_Rejete` vs `_R2` / `_Retenu`).
3. Parcourir les 10 fiches détaillées dans `familles/F01..F10.md` selon les besoins.
4. Consulter les 3 brouillons Luau non appliqués dans [propositions_code_non_appliquees/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/).
5. Trancher les questions ouvertes listées dans [09_RISQUES_ET_POINTS_VICTORIA.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/09_RISQUES_ET_POINTS_VICTORIA.md).

---

## 2. Les 7 Copies de Référence Exactes (`copies_reference/`) — Preuve SHA-256

Les 7 fichiers ci-dessous ont été copiés par PowerShell `Copy-Item` sans aucune altération. Chaque copie est **strictement identique octet pour octet** à son fichier source d'origine (vérifié par `Get-FileHash -Algorithm SHA256`).

| # | Fichier Source (intact dans le dépôt) | Copie de Référence (`copies_reference/`) | Taille (octets) | SHA-256 Vérifié (Source == Copie) | Parité |
| :-: | :--- | :--- | :---: | :--- | :---: |
| 1 | [src/shared/AudioConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AudioConfig.luau) | [src_shared_AudioConfig.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_shared_AudioConfig.luau) | `67 390` | `110D3A3F9694146E29E6EE7152FCCE7393DC4588D41FAD1B6C80FBB9C6D6206F` | `✅ 100 %` |
| 2 | [src/client/modules/AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/AudioManager.luau) | [src_client_AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_client_AudioManager.luau) | `54 605` | `00870698F64E5A60E52D396E632DD22F692A3DF8806386D71A01A6442680F2FA` | `✅ 100 %` |
| 3 | [src/client/modules/SettingsUI.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/SettingsUI.luau) | [src_client_SettingsUI.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_client_SettingsUI.luau) | `41 758` | `A1278AF1FD538319AD6662E191F10D735373B1D8ADCD5E0D100F9167230E33FC` | `✅ 100 %` |
| 4 | [src/shared/JuiceConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/JuiceConfig.luau) | [src_shared_JuiceConfig.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_shared_JuiceConfig.luau) | `8 190` | `597086302D58F6028B080803D9289F66E41EC7B3048D0A79EAC48A4E291B560A` | `✅ 100 %` |
| 5 | [src/client/modules/VFXManager.luau](file:///c:/Users/steve/Desktop/Roblox/src/client/modules/VFXManager.luau) | [src_client_VFXManager.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_client_VFXManager.luau) | `199 437` | `2E918C21266BA4744453D3DAE240EE12A68B8F44156B43E5870E1247F26AB7D6` | `✅ 100 %` |
| 6 | [docs/CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/docs/CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md) | [docs_CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/docs_CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md) | `20 737` | `6C22D3B5FCD8C5504087B61F29C5970ADA7269E98FCD0ECCF22A5579E63680EA` | `✅ 100 %` |
| 7 | [docs/CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) | [docs_CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/docs_CHARTE_JUICE_VFX_ANIMATIONS.md) | `22 371` | `2A5015E42534305BAEDA1D5864702D7EBC4E1AB850FC931E594C8EDE426705A5` | `✅ 100 %` |

---

## 3. Propositions de Code Non Appliquées (`propositions_code_non_appliquees/`)

Chaque fichier `.luau` ci-dessous porte en ligne 1 la bannière obligatoire `-- NON APPLIQUÉ — PROPOSITION ISOLÉE (Ne pas intégrer sans validation de Victoria)` et passe `selene` avec `0` erreur et `0` avertissement :

1. [AudioConfig_PropositionRefonte.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/AudioConfig_PropositionRefonte.luau) :
   - Contient **100 % des 144 clés audio retenues** (`Statut = Retenu`) extraites de `familles/F01..F10.md` (clés principales `*_V2`, 7 pilotes `Pilot_*`, nouvelles clés Coup de Jus `Juice_GaugeFull` / `Juice_Activate` / `Juice_Loop4s` / `Juice_End`, nouvelles clés Labo/UI/Musique/Frutiger Aero, et alias rétrocompatibles).
   - Inclut `placeholderWav = "prototypes_audio/..."`, `pendingAssetId = "rbxassetid://A_UPLOADER"`, les 21 `PlantProfiles`, les 25 `ZombieProfiles`, les 14 `WeedProfiles` (10 designs finis + 4 alias legacy `HerbeHurlante`, `RonceBrainrot`, `MandragoreDoree`, `TruffeSkibidi`), `ElementImpactKeys` et `FrutigerAeroTheme`.
2. [AudioManager_PropositionHooks.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/AudioManager_PropositionHooks.luau) :
   - `StartJuiceBoostLoop` / `StopJuiceBoostLoop` / `StopAllJuiceBoostLoops` (cycle `4.000 s` nettoyé par `Trove` + `generation` + `AncestryChanged` anti-bug `SOURCES.md #44`).
   - `ApplyDynamicDucking` / `ReleaseDynamicDucking` / `StepDynamicDucking` (atténuation `-3.5` à `-8 dB`, défaut `-4 dB`, sous `Boss`, `Reward`/`Capsule`, `Labo`, `Wave`, `GameOver` sans jamais couper la musique).
   - `SetCombatMusicState` (`"Calm" | "Wave" | "Danger" | "Boss"`) + `OnWaveCleared` + `OnGameOverOpened`.
   - `SetBiomeAudioProfile` (`"Classic" | "FrutigerAero"`) + `ResolveThemedUIKey` + `ShouldPlayDecorativeAudio` (`Leger`).
3. [VFXManager_PropositionJuiceAudio.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/VFXManager_PropositionJuiceAudio.luau) :
   - Synchronisation exacte de `Juice_GaugeFull`, `Juice_Activate` (correctif de `VFXManager.luau:3430` qui retombait sur `Plant_Fertilize`), `Juice_Loop4s` (`4.000 s`) et `Juice_End` dans `playJuiceBoostAuraFX` et le routage `CombatVFXBatch` `"JB"`.

---

## 4. Procédure de Suppression Propre (Zéro Résidu dans le Jeu)

Si vous souhaitez supprimer entièrement ce dossier préparatoire à tout moment (avant ou après intégration), **aucun fichier du jeu ni de Roblox Studio ne sera affecté**, car `default.project.json` ignore `docs/` et aucun script ne référence `docs/preparation_sons_beaux/`.

### Option A — Suppression en 1 commande PowerShell (recommandée)
```powershell
Remove-Item -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_sons_beaux" -Recurse -Force
```

Vérification facultative après suppression (doit retourner `False`) :
```powershell
Test-Path "c:\Users\steve\Desktop\Roblox\docs\preparation_sons_beaux"
```

### Option B — Suppression en 1 commande CMD (Invite de commandes Windows)
```bat
rmdir /s /q "c:\Users\steve\Desktop\Roblox\docs\preparation_sons_beaux"
```

### Option C — Suppression manuelle via l'Explorateur Windows
1. Ouvrir le dossier `c:\Users\steve\Desktop\Roblox\docs\`.
2. Faire un clic droit sur le dossier **`preparation_sons_beaux`**.
3. Cliquer sur **Supprimer** (ou `Maj + Suppr` pour suppression définitive).
4. Aucune autre action requise : `src/`, `assets/`, `blender/`, `default.project.json` et la place `Jardin1212` restent intactes à 100 %.
