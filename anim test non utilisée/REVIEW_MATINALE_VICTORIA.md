# Review Matinale Victoria — Préparation Isolée de la Refonte Animations (*Brainrot Garden*)

> **Bonjour Victoria !** ☀️  
> Ce dossier rassemble l'ensemble de la préparation **100 % isolée** de la refonte animations de *Brainrot Garden*, réalisée dans `c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\`.  
> **Zéro effet de bord garanti :** aucun fichier du jeu (`src/`, `blender/`, `archive/`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`) ni la place Studio `Jardin1212` n'a été modifié, sauvegardé (`save_place`) ou publié.

---

## 1. Résumé exécutif

### Objectif & Niveau d'Exigence
Préparer une refonte d'animations **vivantes, expressives, drôles, lisibles sur mobile (`800×360` / `ScreenGui 705×280`)** et strictement conformes à la **Charte Juice Niveau 4 (« Abusé contrôlé » — Mode `B`)**, en s'inspirant des principes d'animation, de silhouette et de poids de *Plants vs. Zombies: Garden Warfare 1, 2 & Battle for Neighborville* (**40 images** examinées visuellement + `NOTES-REFERENCES.md` + `SOURCES.md`) **sans jamais copier aucun design, personnage, son, UI ou effet PvZ**.

### Méthode par Concurrence d'Agents
Chaque famille d'animation majeure a été soumise à une concurrence complète :
- **Agent A** *(fidèle plus fluide)* vs **Agent B** *(cartoon exagéré mais lisible)*,
- **Agent Critique** *(notation zone par zone)*,
- **Agent Juge Beauté / Personnalité** *(droit de veto strict déclenchant des boucles **VETO → Refonte (`Cand C` / `B2`)** dès qu'une proposition était raide, symétrique ou sans âme)*,
- **Agent Technique** *(rigs `6` organes `Motor6D.C0` / hybrides, armature continue `17` os `Bone.Transform`, réseau `< 2 Ko/s`, `800×360`, Charte Niv. 4)*,
- **Coordinateur** *(sélection finale + archivage complet des rejets)*.

### Transparence Honnête sur les Storyboards Visuels (`Nano Banana 3`)
Deux vérifications réelles ont été exécutées sur le générateur d'images **Nano Banana 3** (`image-generator`) :
1. **Exécution directe testée :** le sous-agent `image-generator` n'était pas exposé dans le bac à sable interne Teamwork, **et** l'appel direct lancé ensuite par l'agent coordinateur parent sur les `11` planches (`SB_01`..`SB_11`) a renvoyé un blocage de quota API vérifié : **`HTTP 429 RESOURCE_EXHAUSTED`** (*« You have exhausted your capacity on this model. Your quota will reset after 3h23m »*, dû aux générations parallèles sur le compte durant la nuit).
2. **Prompts prêts en 1 clic (`prompts_manifest.json`) :** les `11` prompts finaux Nano Banana 3 + `3` prompts rejetés sont archivés dans [prompts_manifest.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/prompts_manifest.json) et prêts à générer dès le reset de quota (~05h36).
3. **De vraies planches storyboard PNG multi-panneaux (`1600×900`, toutes inspectées visuellement, lisibles à `800×360`)** ont été produites localement sur **copies** de vos vrais `.blend` via **Blender 5.3.1 headless** (`78` rendus de poses 3D exactes `Motor6D` / `Bone.Transform`) + **annotations `.NET System.Drawing`** (`11` planches finales dans [planches_finales/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/) + `3` planches rejetées/veto dans [versions_rejetees/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/)).

### Faits Saillants & Vérifications Passées
- **Couverture totale réalisée :** **7 pilotes × 11 états** (`77` états détaillés) + **6 états Herbes criardes** (`10` personnalités déclinées) + **7 Moments spéciaux** (dont **Frutiger Aero**).
- **Corrections techniques critiques identifiées :**
  - `MaisPopcorn` : passage documenté à `isArmedLimbs = true` (`Muzzle_L`/`Muzzle_R` alternés, `burstCount = 1` et `burstDelay = 0` préservés) + maintien **non négociable** de `LOCKED_HEAD_SPECIES.MaisPopcorn = true` (lunettes 3D solidaires de `Core`).
  - `RafflesiaToxique` : maintien documenté de **`isArmedLimbs = false`**, `attachTarget = "Core"`, `burstCount = 1`, `sockets = { "Muzzle_Core" }` (souffle central) avec `Muzzle_L/R` réservés aux soupapes de `Special` (`0.80 s`), et option de déverrouillage ciblé `LOCKED_HEAD_SPECIES = nil` **en plante pure uniquement** (avec `LotusCristal` et `DioneeCroqueuse`, sous garde-fou hybride strict).
  - `DioneeCroqueuse` : nouvelle séquence 3 actes **`ComputeChewOffset`** (`4.45 s` : `0.52 s` fente + `3.23 s` 6 mâchonnements décroissants + `0.70 s` déglutition) pour vendre les `4.5 s` de mastication sans statue.
  - Contrat **`PDeath`** (`0.42 s`) : nouveau clone client détaché sans `Motor6D` actif pour animer la mort des plantes malgré le `:Destroy()` serveur immédiat.
  - `ZombieBasique` : maintien strict du maillage continu unique **`Mesh_Body` (`17` os)**, boiterie asymétrique `56/44 %` (`Shin.L <= 0` et `Shin.R <= 0` garantis sur 100 % des keyframes), sursaut additif `ZHit` (`0.18 s`, `0 Highlight`) et mort théâtrale `ZDeath` + shrink-pop `0.18 s`.
  - Continuité `Hat` (`0.035 s` C0-nulle aux bornes `[antSec + hatLagSec, totalDur]`) et bornes mobiles `WeedScreamAnimV2.StepHold` (`pullLift <= 0.15 st`, `vibAmp <= 0.085 st`, `tilt <= 0.09 rad`, reset strict `0.0000 st`).
- **Qualité logicielle des prototypes isolés (`prototypes_luau/`) :**
  - **`selene 0.33.0` (`--!strict`) :** `0 errors, 0 warnings, 0 parse errors`.
  - **`stylua 2.7.0 --check` :** `STYLUA_EXIT=0`.
  - **`lune 0.11.2` (`run_all.luau`) :** **`263 / 263` assertions réussies (`0` échec)** ([luau_test_report.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/verification/luau_test_report.md)).
  - **Preuve SHA-256 :** `0` fichier modifié, `0` fichier supprimé sur les `19 157` fichiers de référence (`Modified=0, Removed=0`) — voir Section 10 & [final_integrity_report.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/verification/final_integrity_report.md).

---

## 2. Candidates par état et par personnage pilote

### 2.1 Matrice des 7 Personnalités Pilotes × 11 États

> Fiches détaillées complètes : [01_RafflesiaToxique](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/01_RafflesiaToxique.md) • [02_PimentTurbo](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/02_PimentTurbo.md) • [03_BambouSniper](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/03_BambouSniper.md) • [04_DioneeCroqueuse](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/04_DioneeCroqueuse.md) • [05_MaisPopcorn](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/05_MaisPopcorn.md) • [06_LotusCristal](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/06_LotusCristal.md) • [07_ZombieBasique](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/07_ZombieBasique.md)

| État | `RafflesiaToxique` | `PimentTurbo` | `BambouSniper` | `DioneeCroqueuse` | `MaisPopcorn` | `LotusCristal` | `ZombieBasique` (`17` os) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **1. `idle`** | **Cand C (Post-Veto)** : Respiration thoracique de caïd `2.10 s` + corolle `Head` vivante | **Cand B** : Ralenti V8 nerveux `1.15 s` penché `-4°` vers `+X` + drapeaux vifs | **Cand C (Post-Veto)** : Veille zen `2.20 s`, balayage `±5.5°` yaw, chapeau bas | **Cand B** : Garde de boxeur punk asymétrique `1.40 s` | **Cand B** : Groove cinéma « Pop-Beat » `1.50 s` (`Head` strict `Id`) | **Cand C (Post-Veto)** : Courbe en S `2.40 s` + miroitement `Hat ±14°` `flat shading` | **Cand B** : Déséquilibre cassé `1.20 s`, `UpperArm L34°/R14°`, genoux fléchis |
| **2. `apparition`** | **Cand B** : Impact tellurique lourd + éventail pétales (`0.48 s`) | **Cand B** : Vrille racing `360°` + freinage piste (`0.34 s`) | **Cand B** : Chute silencieuse + mise en joue sèche (`0.38 s`) | **Cand B** : Jaillissement carnassier + clac à vide (`0.42 s`) | **Cand B** : Entrée Star « Pop-Out » akimbo (`0.38 s`) | **Cand B** : Éclosion lente & descente en plume (`0.46 s`) | **Cand B (`ZSpawn`)** : Compression `-0.52 st` → pop `+0.24 st` (`0.50 s`) |
| **3. `déplacement`** | **`N/A` ligne** + `Move` **Cand A** : déterrage lourd (`0.40 s`) | **`N/A` ligne** + `Move` **Cand B** : sprint fusée `-16°` (`0.28 s`) | **`N/A` ligne** + `Move` **Cand B** : bond félin canon relevé `+22°` (`0.30 s`) | **`N/A` ligne** + `Move` **Cand B** : bond griffu (`0.36 s`) | **`N/A` ligne** + `Move` **Cand B** : « Kernel Hop » (`0.34 s`) | **`N/A` ligne** + `Move` **Cand B** : glissade lévitée (`0.40 s`) | **Cand B2 (Post-Veto `Walk`)** : Boiterie shambling `56/44%` (`1.133 s`), `0` patinage |
| **4. `anticipation`** | **Cand C (Post-Veto)** : Gonflement lourd `0.074 s` (`1.35×`) | **Cand C (Post-Veto)** : Starting-blocks ramassés (`0.055 s`) | **Cand A** : Verrouillage immobile *zero wobble* (`0.055 s`) | **Cand B** : Ressort arrière en arc C (`0.074 s`, `1.35×`) | **Cand B** : Armement asymétrique du blaster actif (`0.055 s`) | **Cand B** : Inspiration flottante douce (`0.065 s`) | **Cand B (`ZAnticipate`)** : Enroulement tenaille ouverte (`0.32 s`) |
| **5. `attaque`** | **Cand C (Post-Veto)** : Souffle `Muzzle_Core` + contrepoids `Limbs` arrière (`0.66 s`) | **Cand C (Post-Veto)** : Crachat claqué + kick échappements (`0.46 s`) | **Cand A** : Claquement + recul sec `Limbs -0.18 st` + `35% Stem` (`0.62 s`) | **Cand C (Post-Veto)** : Fouet `0.52 s` + **6 mâchonnements `3.23 s` + déglutition `0.70 s`** (`4.45 s`) | **Cand C (Post-Veto)** : Vraie alternance `ShootL`/`ShootR` akimbo (`0.48 s`, `burstCount = 1`) | **Cand B** : Lancer de prisme en arc S fluide (`0.72 s`) | **Cand B (`Bite`)** : Plongeon `+0.26 st` + secousse tête `±9°` (`0.70 s`) |
| **6. `capacité spéciale`** | **Cand B** : Éruption & purge `Muzzle_L/R` (`0.80 s`) | **Cand C (Post-Veto)** : Signal drapeaux Aura `+25 %` (`0.60 s`) | **Cand B** : Épaulement bas + twist culasse anti-bouclier (`0.76 s`) | **Cand B** : Piqué perce-armure + torsion arrachage (`0.65 s`) | **Cand C (Post-Veto)** : 4e tir Stun double croisement akimbo (`0.62 s`) | **Cand C (Post-Veto)** : Ouverture radiale Zone Gel `+20 %` (`0.82 s`) | **`N/A gameplay`** *(Option esthétique `ZTaunt` poing levé `0.60 s`)* |
| **7. `dégâts`** | **Cand A** : Encaissement colosse + vibration pétales (`0.43 s`) | **Cand B** : Sursaut électrique sec + rebond casque borné (`0.38 s`) | **Cand A** : Sursaut de garde + recalage chapeau (`0.40 s`) | **Cand A** : Sursaut hargneux + crête vibrante (`0.40 s`) | **Cand A** : Choc « lunettes de travers » redressées (`0.40 s`) | **Cand A** : Oscillation carillon heurté (`0.42 s`) | **Cand B (`ZHit`)** : Additif `0.18 s` (`α≥0.72`) + flash teinte `0.075 s` (`0 Highlight`) |
| **8. `ralentissement`** | **Cand B** : Corolle recroquevillée + frisson grave `20 Hz` | **Cand A** : Moteur calé à hoquets `32 Hz` modulés | **Cand B** : Main gelée qui fait trembler le canon `26 Hz` | **Cand B** : Claquement de dents `34 rad/s` + épaules rentrées | **Cand B** : « Maïs refroidi » blasters pendants `28 rad/s` | **Cand B** : « Cristal figé » `0.45×` + tintement `Hat` `22 rad/s` | **Cand B (`IsFrozen`)** : `locoRate × 0.48` + bras repliés + frisson `36 rad/s` |
| **9. `soin/boost`** | **Cand B** : `Heal` `0.45 s` + `JB` pompe V8 `2.4 Hz` (`4.0 s`) | **Cand B** : `Heal` + `JB` Nitro Overdrive `18 rad/s` (`4.0 s`) | **Cand B** : `Heal` zen + `JB` focus ballistique froid (`4.0 s`) | **Cand B** : `Heal` + `JB` frénésie `×1.45` (`4.0 s`) | **Cand B** : `Heal` + `JB` micro-ondes pop-jazz (`4.0 s`) | **Cand B** : `Heal` + `JB` lévitation radieuse `10 rad/s` (`4.0 s`) | **Cand B (`BuffReact`)** : Regain thoracique fier `0.38 s` (`Back.Out`) |
| **10. `mort`** | **Cand B (`PDeath`)** : Flétrissement spirale `0.42 s` (clone détaché) | **Cand B (`PDeath`)** : Tête-à-queue `180°` + pétard `0.42 s` | **Cand B (`PDeath`)** : Fusil planté + chapeau en révérence `0.42 s` | **Cand B (`PDeath`)** : Gueule au ciel + vrille KO `0.42 s` | **Cand B (`PDeath`)** : Pop final + spirale lunettes solidaires `0.42 s` | **Cand B (`PDeath`)** : Pétales fermés + descente prisme `0.42 s` | **Cand B (`ZDeath`)** : Pop `0.22 s` + chute désaxée `0.80 s` + shrink-pop `0.18 s` |
| **11. `victoire/réaction`** | **Cand A** : Double flex caïd + hochement satisfait (`1.60 s`) | **Cand B** : Tour d'honneur drapeaux à damier (`1.60 s`) | **Cand C (Post-Veto)** : Repos d'arme + salut du chapeau (`1.60 s`) | **Cand B** : Double clac mâchoire + pose punk (`1.60 s`) | **Cand B** : « Disco Blockbuster » akimbo pointé (`1.60 s`) | **Cand B** : Révérence royale en lévitation (`1.60 s`) | **Cand B (`ZReact`)** : Double-flex bancal de champion (`0.72 s`) |

### 2.2 Herbes Criardes (`6` États — Pilote `Paniquille` + `10` Déclinaisons)
> Fiche complète : [08_HerbesCriardes_6Etats.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/08_HerbesCriardes_6Etats.md)

| État | Candidate Retenue | Mécanique & Personnalité | Garde-fou Technique |
| :--- | :--- | :--- | :--- |
| **1. `idle`** | **Cand B (`WeedIdle_V2`)** | Respiration asymétrique double harmonique + battement déphasé `partA/partB` (`0.15 rad`). | Client seul `<= 90 st`, coupé & restauré `0.0000 st` en `Léger`. |
| **2. `panique`** | **Cand B (`WeedPanic_V2`)** | Alerte 2 paliers (`14→6 st` orientation de fuite ; `<= 6 st` bonds/crispation spécifiques aux 10 herbes). | `hopY <= 0.16 st` (stabilité tap mobile `800×360`), coupé `Léger`. |
| **3. `arrachage`** | **Cand B2 (Post-Veto)** | Tassement `-0.05 st` → traction `+0.15 st` (`0.35 s` défaut) puis envol clone client en stretch `1.32×` + vrille `13 rad/s` (`0.38 s`). | Vibration hold `<= 0.085 st`, restauration **`0.0000 st` exacts** si annulation (`PromptButtonHoldEnded`). |
| **4. `cri`** | **Cand B (`WeedScream_V2`)** | Bulle BD + `UIScale` bounce (`0.45→1.25→1.0`) synchronisé au pic d'étirement `0.04–0.32 s` + cri pitché par rareté/espèce. | `MAX_ACTIVE_BILLBOARDS = 28` (`Élevé`) / `14` (`Léger`), dédup `>= 0.18 s`. |
| **5. `récompense`** | **Cand B (`WeedReward_V2`)** | Cascade 2 temps : popup `+$`/`+⚙️`/`🧬` + vol d'orbes `2.20 st` (anneau cyan `⚙️`) + pulse HUD `<= 1.26×`. | Filtre strict **`isOwner == true`**, `<= 3` orbes `⚙️`. |
| **6. `disparition`** | **Cand B (`WeedDisappear_V2`)** | Pop aérien lumineux à `t = 0.38 s` (`<= 7` particules `SparkleBubble` + `CoreFlash` `0.16 s`) puis destruction propre. | Nettoyage complet `ejectTrove` + `Debris` (`0` orphelin à `0.8 s`). |

### 2.3 Moments Spéciaux (`7` Scènes Clés dont *Frutiger Aero*)
> Fiche complète : [09_MomentsSpeciaux_7Scenes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/09_MomentsSpeciaux_7Scenes.md)

| # | Moment Spécial | Candidate Retenue | Points Clés & Garde-Fous |
| :---: | :--- | :--- | :--- |
| **1** | **Labo vue éclatée** | **Cand B (`LabExplode_V2`)** | Micro-tremble `0.06 s` → ouverture `0.32 s Back.Out` → `6` pilules `0.032 s` stagger anti-chevauchement (`0 ParticleEmitter` en `ViewportFrame`). |
| **2** | **Greffe** | **Cand B2 (Post-Veto)** | Pullback `0.07 s` + éjection `0.26 s` + anneau cyan 3D → entrée `0.28 s` + `playOrganSquashPop` `0.14 s` + cascade `0.04 s` + triple ADN 3D (`Trove` si `< 0.4 s`). |
| **3** | **Naissance d'hybride** | **Cand B (`HybridBirth_V2`)** | Dispersion `×1.65` → convergence spirale cascade (`0.46 s`, `0.05 s` stagger) + triple ADN or 3D + `10` éclats étoilés 3D (`0` flash blanc). |
| **4** | **Coup de Jus (`4.0 s`)** | **Cand B (`JuiceBoost4s_V2`)** | Activation `ShockRing` élémentaire + rebonds `Motor6D.C0` par espèce (`0 ScaleTo`, `0 Highlight`) + `fadeOut 0.35 s` à `t = 4.00 s`. |
| **5** | **Boss arrivée / stomp** | **Cand B (`BossArrivalStomp_V2`)** | `ZombieBoss` `17` os : windup `0.38 s` (`+140°` bras) → slam `0.58 s` + double `ShockRing` + `BossShockBeam` + vignette `Transp >= 0.76`/`0.86` (`0` shake `Léger`). |
| **6** | **Récompenses / orbes** | **Cand B (`OrbsRewards_V2`)** | Pop `0.14 s` + arc `2.20 st` + Bézier 60 FPS + `OrganOrbRing` cyan sur `⚙️` + `isOwner == true` + pulse HUD `<= 1.26×`. |
| **7** | **Variantes *Frutiger Aero*** | **Cand B (`FrutigerAeroMod_V2`)** | Modulateur additif réversible (`FrutigerAeroAnimMod.luau`) sur mêmes rigs/timings : flottaison douce + rebond bulle amorti (`<= 0.14 st`, `<= 0.18 rad`, `<= 4` bulles `Élevé`, `0` sphère opaque). |

---

## 3. Storyboards, timings et paramètres

> **Index maître & table de correspondance complète :** [00_INDEX_STORYBOARDS_ET_MAPPING.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/00_INDEX_STORYBOARDS_ET_MAPPING.md)  
> **Scripts reproductibles :** [render_storyboard_poses.py](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/scripts/render_storyboard_poses.py) (Blender 5.3.1 sur `copies_ref/rigs/`) & [compose_storyboard_sheets.ps1](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/scripts/compose_storyboard_sheets.ps1) (`.NET System.Drawing` `1600×900`).

### 3.1 Les 11 Planches Finales (`1600×900`, `800×360 OK`) & Prompts Nano Banana 3

| ID | Planche Visuelle PNG (Blender + Annotations) | Prompt Nano Banana 3 | Contenu & Synthèse Timings / Paramètres |
| :--- | :--- | :--- | :--- |
| **SB_01** | [SB_01_RafflesiaToxique.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_01_RafflesiaToxique.png) | [SB_01_RafflesiaToxique.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_01_RafflesiaToxique.md) | `Idle 2.10s`, `Appear 0.48s / Move 0.40s`, `Ant 0.074s`, `Shoot 0.66s` (`Limbs` contrepoids), `Special 0.80s` (`Muzzle_L/R`), `Hit 0.43s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_02** | [SB_02_PimentTurbo.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_02_PimentTurbo.png) | [SB_02_PimentTurbo.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_02_PimentTurbo.md) | `Idle 1.15s` (`-4°` avant), `Appear 0.34s / Move 0.28s`, `Ant 0.055s`, `Shoot 0.46s`, `Special 0.60s` (drapeaux Aura), `Hit 0.38s`, `JB 4.00s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_03** | [SB_03_BambouSniper.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_03_BambouSniper.png) | [SB_03_BambouSniper.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_03_BambouSniper.md) | `Idle 2.20s` (`ry ±5.5°`), `Appear 0.38s / Move 0.30s`, `Ant 0.055s`, `Shoot 0.62s` (`Limbs -0.18 st` + `35% Stem`), `Special 0.76s`, `Hit 0.40s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_04** | [SB_04_DioneeCroqueuse.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_04_DioneeCroqueuse.png) | [SB_04_DioneeCroqueuse.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_04_DioneeCroqueuse.md) | `Idle 1.40s`, `Appear 0.42s / Move 0.36s`, `Ant 0.074s`, `Shoot 0.52s` + `Chew 3.23s` + `Swallow 0.70s` (`4.45s`), `Special 0.65s`, `Hit 0.40s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_05** | [SB_05_MaisPopcorn.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_05_MaisPopcorn.png) | [SB_05_MaisPopcorn.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_05_MaisPopcorn.md) | `Idle 1.50s` (`LOCKED_HEAD=true` strict), `Appear 0.38s / Move 0.34s`, `ShootL`/`ShootR 0.48s` (`burstCount=1`), `Special 0.62s` (4e tir Stun), `Hit 0.40s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_06** | [SB_06_LotusCristal.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_06_LotusCristal.png) | [SB_06_LotusCristal.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_06_LotusCristal.md) | `Idle 2.40s` (`Hat ±14°` yaw), `Appear 0.46s / Move 0.40s`, `Ant 0.065s`, `Shoot 0.72s`, `Special 0.82s` (Zone Gel), `Hit 0.42s`, `PDeath 0.42s`, `Victory 1.60s`. |
| **SB_07** | [SB_07_ZombieBasique.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_07_ZombieBasique.png) | [SB_07_ZombieBasique.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_07_ZombieBasique.md) | `17` os `Mesh_Body` continu (`Bone.Transform`) : `Idle 1.20s`, `Walk_V2 1.133s`, `ZSpawn 0.50s`, `ZAnticipate 0.32s`, `Bite 0.70s`, `ZHit 0.18s`, `BuffReact 0.38s`, `ZReact 0.72s`, `ZDeath 0.80+0.18s`. |
| **SB_08** | [SB_08_HerbesCriardes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_08_HerbesCriardes.png) | [SB_08_HerbesCriardes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_08_HerbesCriardes.md) | `Paniquille` 6 états : `Idle <=90 st`, `Panique <=14 st`, `Hold 0.35s` (`0.0000 st` cancel), `Vrille 0.38s` (`1.32×`), `SparkleBubble <=7`, `Shrink 0.18s`. |
| **SB_09** | [SB_09_Labo_Greffe_Hybride.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_09_Labo_Greffe_Hybride.png) | [SB_09_Labo_Greffe_Hybride.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_09_Labo_Greffe_Hybride.md) | `0 ParticleEmitter` : `Éclaté 0.06+0.32s Back.Out`, `Greffe 1.58s` (pullback `0.07s` + squash `0.14s`), `Hybride 1.05s` (spirale `0.46s + 0.05s`), triple ADN 3D. |
| **SB_10** | [SB_10_BossStomp_CoupDeJus_Orbes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_10_BossStomp_CoupDeJus_Orbes.png) | [SB_10_BossStomp_CoupDeJus_Orbes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_10_BossStomp_CoupDeJus_Orbes.md) | `JB 4.00s`, `BossStomp 1.00s` (windup `0.38s` + slam `0.58s` + vignette `>=0.76`), `Stun 2.0s`, `Orbes 2.20 st` + HUD `<=1.26×` (`isOwner`). |
| **SB_11** | [SB_11_FrutigerAero_Variantes.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/planches_finales/SB_11_FrutigerAero_Variantes.png) | [SB_11_FrutigerAero_Variantes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/SB_11_FrutigerAero_Variantes.md) | Flottaison `2.20s`, squash eau `0.065s` (`0 ScaleTo`), onde aqua `0.34s`, rebond gélatine (`Hat lag 0.045s`), contraste fond clair `800×360`. |

### 3.2 VFX & Sons Synchronisés Recommandés (Sans Intégration)
- **Tirs normaux (`"H"`) :** `MuzzlePop` court (`3–4` étincelles couleur d'espèce) + `Trail` léger (`0.15–0.20 s`) + `Shoot_<Espece>` (`AudioConfig`, `Plot60`, pitch jitter `±0.06–0.08`) ; **`0 ShockRing` au sol**, **`0` secousse caméra**, **`0` fumée opaque**.
- **Impacts & Morts Zombies :** `SurfaceAppearance.Color:Lerp(tint, 0.62)` pendant `0.075 s` (`0 Highlight`), puis `ZDeath` + `ShockRing` vert-gris `3.2 st` + `5–6` particules + `"💥 KO!"` + `Zombie_Death`.
- **Spéciales & Boss :** `ShockRing` réservé aux capacités spéciales (`MaisPopcorn` 4e tir Stun `#FFE055`, `LotusCristal` Zone Gel `#B296FF`, `Rafflesia` splash `#AEFF4E`, `ZombieBoss` double anneau pourpre/or + vignette transparente `>= 0.76` en `Élevé` / `>= 0.86` en `Léger`).
- **Prototypes Luau vérifiés (`263/263` assertions `lune 0.11.2`, `0` erreur `selene`/`stylua`) :** [PlantAnimProfilesV2.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/PlantAnimProfilesV2.luau) • [PlantAdditiveStatesV2.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/PlantAdditiveStatesV2.luau) • [ZombieAnimClipsV2.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/ZombieAnimClipsV2.luau) • [WeedScreamAnimV2.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/WeedScreamAnimV2.luau) • [LabSpecialMomentsV2.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/LabSpecialMomentsV2.luau) • [FrutigerAeroAnimMod.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/FrutigerAeroAnimMod.luau).

---

## 4. Rapports Critique / Juge Beauté / Technique

### 4.1 Synthèse Critique Zone par Zone (Plantes & Zombie)
- **Plantes (`Base → Stem → Limbs / Core → Head → Hat`) :**
  - *`Base` :* ancrée solidement au sol (`Root.Anchored = true`), compressions `<= -0.08 st` absorbant l'inertie sans jamais décoller hors `Appear`/`Move`.
  - *`Stem` & `Core` :* portent la ligne d'action (`-4°` avant sur `PimentTurbo`, courbe en S lente `2.40 s` sur `LotusCristal`, poussée lourde sur `RafflesiaToxique`, fouet en arc C + mastication 3 actes sur `DioneeCroqueuse`).
  - *`Limbs` :* rôle différencié entre **bras armés prioritaires** (`BambouSniper` `Muzzle_R` + `MaisPopcorn` `Muzzle_L/R` akimbo, avec report `35 %` sur `Stem`) et **contrepoids arrière** (`RafflesiaToxique` en tir normal `bfn-38`, `PimentTurbo` drapeaux croisés Aura).
  - *`Head` & `Hat` :* verrou strict `Head == CFrame.identity` sur `MaisPopcorn` (lunettes 3D), `PimentTurbo` et `BambouSniper` ; déverrouillage ciblé proposé **en plante pure uniquement** pour les pétales/collerettes de `RafflesiaToxique`, `LotusCristal` et `DioneeCroqueuse`. Suivi retardé `Hat` maintenu à `0.035 s` (`hatFollowThroughLag = 1.00`, continuité C0-nulle vérifiée aux bornes `[antSec + hatLagSec, totalDur]`).
- **Zombies (`17` os sur `Mesh_Body` continu) :** zéro découpage mannequin, asymétrie épaules/bras (`68°/48°`), flexion genoux toujours `<= 0°` (`Shin.L <= 0` et `Shin.R <= 0` vérifiés par `VerifyZeroKneeHyperextension` sur 100 % des keyframes), `ZHit` additif `0.18 s` (`effectiveAlpha >= 0.72`) pour ne jamais saccader la marche sous tir rapide.

### 4.2 Historique des Boucles *VETO du Juge Beauté → Refonte*
Pas moins de **9 boucles complètes *VETO → Refonte*** ont été exécutées et archivées (aucune « première idée facile » n'a été acceptée) :
1. **`RafflesiaToxique` `idle` :** Veto sur A (corolle pétrifiée) & B (lutin agité) → **Cand C** (respiration thoracique lourde `2.10 s` + corolle vivante).
2. **`RafflesiaToxique` `attaque`/`spéciale` :** Veto sur A (générique) & B (clipping case devant) → **Cand C** (souffle `Muzzle_Core` + contrepoids `Limbs` arrière `bfn-38` ; purge `Muzzle_L/R` sur `Special`).
3. **`PimentTurbo` `attaque`/`spéciale` :** Veto sur A (`0.57 s` mou, sans Aura) & B (toupie `360°` illisible à `0.38 s`) → **Cand C** (`Shoot` `0.46 s` + `Special` signal drapeaux Aura `0.60 s`).
4. **`BambouSniper` `idle` :** Veto sur A (statue imperceptible en `800×360`) & B (nervosité commando) → **Cand C** (veille zen `2.20 s`, balayage `±5.5°` yaw, chapeau incliné `bfn-42`).
5. **`BambouSniper` `victoire` :** Veto sur A (sautillement ridicule) & B (moulinet `360°` transperçant le sol) → **Cand C** (arme relevée + salut deux doigts du chapeau `1.60 s`).
6. **`DioneeCroqueuse` `attaque` (`4.5 s`) :** Double Veto sur A (`0.63 s` puis statue `3.87 s`) & B (machine à laver `6 Hz` coupant `Limbs`) → **Cand C** (fouet `0.55 s` + mastication 3 actes asymétrique `3.90 s` + déglutition).
7. **`MaisPopcorn` `attaque`/`spéciale` :** Double Veto sur A (`Muzzle_Core` + `ShootR` mort) & B (`burstCount = 2` doublant le DPS) → **Cand C** (`isArmedLimbs = true`, `ShootL`/`ShootR` alternés `burstCount = 1`, `Special` croisé sur le 4e tir Stun).
8. **`LotusCristal` `idle`/`spéciale` :** Double Veto sur A (couronne morte, `0` miroitement) & B (`360°` + dôme opaque bloquant `800×360`) → **Cand C** (courbe en S `2.40 s`, `Hat ±14°` `flat shading`, ouverture radiale `0.82 s` sans overdraw).
9. **`ZombieBasique` `Walk`, `Herbes` `Arrachage`, `Labo` `Greffe` (`M1C`) :** Veto sur marche symétrique/tangage `±14°` → **`Walk_V2` boiterie `56/44%`** ; Veto sur hold `±0.45 st` → **`WeedPull_V2` (`<= 0.085 st`, `0.0000 st` cancel)** ; Veto sur `ParticleEmitter` en `ViewportFrame` → **`LabGraft_V2` 100 % géométrie 3D `Part` Neon**.

### 4.3 Conformité Technique & Mobile (`800×360` / Réseau `< 2 Ko/s`)
- **`0` `ScaleTo()` à 60 FPS** sur rigs `Motor6D` (vérifié statiquement et par `263/263` assertions `lune`).
- **Retour exact à `CFrame.identity` (`< 1e-4`)** sur tous les états finis + `ComputeChewOffset` (`4.45 s` Dionée) + `PDeath` sur clone détaché (`0` blocage de case).
- **Bornes tactiles Herbes Criardes (`800×360`) :** `WeedScreamAnimV2.StepHold` vérifié sous `pullLift <= 0.15 st`, `vibAmp <= 0.085 st`, `tilt <= 0.09 rad` et restauration exacte `0.0000 st` à l'annulation.
- **Budget réseau 20 joueurs respecté :** `UnreliableRemoteEvent` uniquement (`PlantAnimAction`, `CombatVFXBatch`), filtrage `<= 95 st`, micro-batch `0.06 s`, `< 2 Ko/s`, culling client `> 90 st`.
- **Charte Juice Niv. 4 :** `allowGroundRingNormalShot = false`, `0` secousse caméra sur tir normal ou en `Léger`, `hudBadgePulseScale <= 1.26×` (`isOwner == true`), `0` fumée opaque, `0 Highlight` sur impacts, `0` encombrement de la fenêtre mobile `800×360`.

---

## 5. Candidates retenues

Le Coordinateur a systématiquement retenu les candidates présentant la **plus forte lisibilité silhouette + fidélité de personnalité + conformité technique** (jamais la solution de facilité). Toutes les candidates retenues citent et transposent explicitement les principes de *Garden Warfare* sans aucune copie PvZ :

| Référence GW exploitée | Principe cinétique extrait | Transposition originale dans *Brainrot Garden* |
| :--- | :--- | :--- |
| **`gw1-02`, `gw1-03`** | Ligne d'action inclinée + asymétrie des membres + suivi arrière | Posture penchée `-4°` de `PimentTurbo`, garde asymétrique `DioneeCroqueuse`, crête/chapeau retardé `0.035 s` |
| **`gw1-04`, `gw1-05`, `gw2-22`, `gw2-23`, `bfn-47`** | Pose support accueillante, ouverture radiale, courbe en S & miroitement facettes | `LotusCristal` : courbe en S `2.40 s`, ouverture Zone Gel `0.82 s`, rotations `±14°` sur `flat shading` sans overdraw |
| **`gw1-07`, `gw1-09`, `gw2-18`** | Fente en arc C, morsure levier, bras/jambes écartés au KO | `DioneeCroqueuse` (morsure + mastication `4.45 s`), `ZDeath` pop initial en X + `PDeath` clone |
| **`gw1-10`, `gw1-11`, `bfn-37`, `bfn-45`** | Cou cassé, genoux toujours fléchis, contrepoids action-réaction, flex vaniteux | `ZombieBasique` (`17` os `Mesh_Body`, boiterie `56/44%`, `ZHit` additif, double-flex bancal `ZVictory`) & `Rafflesia` flex caïd |
| **`gw2-16`, `gw2-17`, `gw2-19`, `gw2-21`, `bfn-34`, `bfn-40`** | Vrille lisible en miniature, low dash, traînée arrière, ligne diagonale showbiz | `PimentTurbo` (`Appear 360°`, `Low Dash` `JB`), `MaisPopcorn` (`Disco Point`), `Herbes` vrille `0.38 s` |
| **`gw2-26`, `bfn-38`, `bfn-42`** | Ligne de visée nette, contrepoids arrière en projection frontale, chapeau bas mystérieux | `BambouSniper` (chapeau baissé + recul sec `Limbs`), `RafflesiaToxique` (`Limbs` en contrepoids sur `Shoot`) |
| **`gw1-13`, `gw1-14`, `gw2-27`, `gw2-29`** | Cadrage 3/4 dynamique & mise en valeur de l'accessoire `Hat` / tête stable | `OrganViewportPreview` Labo 3D (`yaw 22°`), `MaisPopcorn` (`LOCKED_HEAD_SPECIES = true`), `Greffe` & `Hybride` |
| **`gw2-31`, `gw2-32`, `gw2-33`, `bfn-39`, `bfn-50`, `bfn-51`** | Podium à poses distinctes, contraste sur fond clair, appui large de boss & lisibilité VFX | `6` victoires uniques, `ZombieBoss` stomp ancré large, `FrutigerAeroAnimMod` lisible sur décor clair `800×360` |

---

## 6. Candidates rejetées archivées

Toutes les propositions écartées sont documentées avec leurs timings exacts et le motif précis du rejet (détails complets dans les 10 fiches `concurrence/` et [10_Synthese_Rejets_et_Vetos.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/concurrence/10_Synthese_Rejets_et_Vetos.md)) :

### 6.1 Planches Storyboards & Prompts Rejetés Archivés
- **Planches PNG rejetées (`versions_rejetees/`) :**
  1. [REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_01_Rafflesia_Statue_Raide_Et_PvZ.png) — Idle statue à `0°`, tir sans anticipation (`0.000 s`), usage illégal de `Model:ScaleTo()` à 60 FPS cassant les `Motor6D`, `Hat` non retardé.
  2. [REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_02_Dionee_HeadDrift_Et_VFX_Bloquant.png) — Dérive `Head` décollant les lunettes de `MaisPopcorn`, fumée grise opaque + `ShockRing` sur tir normal bloquant `800×360`, morsure sèche sans arc en C, flash blanc pur `(1,1,1)`.
  3. [REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/versions_rejetees/REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png) — Marche robotique symétrique genoux raides, flash blanc + `Highlight`, disparition sèche sans `ZDeath` ni shrink-pop `0.18 s`.
- **Prompts brouillons rejetés (`prompts_rejetes/`) :**
  1. [REJET_PROMPT_01_Copie_PvZ_Directe.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_01_Copie_PvZ_Directe.md) *(copie explicite Chomper/Peashooter/Browncoat + fond `#FFFFFF` éblouissant)*.
  2. [REJET_PROMPT_02_Surcharge_VFX_Illisible_Mobile.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_02_Surcharge_VFX_Illisible_Mobile.md) *(`12` mini-panneaux `6pt`, `ParticleEmitter` en `ViewportFrame`, `HUD 150 %`, fumée grise)*.
  3. [REJET_PROMPT_03_Poses_Statiques_Statue.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_rejetes/REJET_PROMPT_03_Poses_Statiques_Statue.md) *(T-pose `0°`, `0 s` anticipation, lunettes détachées, zombie en cubes mannequin)*.

### 6.2 Synthèse des Rejets Techniques & Artistiques par Domaine (`30+` candidates archivées)
- **Plantes Pilotes (`concurrence/01..06`) :** clips v4 trop symétriques/figés (`Head` verrouillé sur `Rafflesia`/`Lotus`, `0.57 s` mou sur `Piment`, `1–2°` invisibles sur `Bambou`, `0.63 s` + `3.87 s` statue sur `Dionee`), `B` excessifs (balancement `±6°`/`-26°` empiétant sur `col+1`, toupie `360°` à `0.38 s`, moulinet fusil `360°` traversant le sol, secousse `6 Hz` coupant `Limbs`, `burstCount=2` doublant le DPS de `MaisPopcorn`, dôme semi-transparent sur `Lotus`), et sautillements génériques `Appear`/`JB`/`Victory` identiques entre espèces.
- **ZombieBasique (`concurrence/07`) :** `Idle_A` symétrique, `Walk_A` parallèle & `Walk_B1` (`0.78 s`, roulis `±14°` patinant), `Hit` bloquant qui interrompait la marche sous tir rapide, `ZReact` générique `0.38 s`, `Death_A` chute rectiligne sans `yaw +14°`.
- **Herbes Criardes (`concurrence/08`) :** `Idle_A`/`Panique_A` uniformes, `Arrachage_B1` (`±0.45 st` sortant de la zone tactile mobile + vrille `22 rad/s` illisible), `Disparition_A` brutale.
- **Moments Spéciaux (`concurrence/09`) :** `Greffe_B1` utilisant des `ParticleEmitter` invisibles en `ViewportFrame`, `Orbes_N5` à `1.42×` débordant du HUD mobile `800×360`, et toute idée de sphère opaque enveloppant les variantes *Frutiger Aero*.

---

## 7. Règles d'animation réutilisables pour les lots suivants

Ce gabarit devient la **référence officielle** pour les **15+ plantes restantes**, **24 zombies à venir**, **10 herbes criardes** et **variantes Frutiger Aero** :

1. **Règle P1 — Architecture Plante `6` Organes & Hybrides :**
   - Hiérarchie immuable `Root (Anchored=true) → Base → Stem → Limbs | Core → Head → Hat`.
   - **`0 ScaleTo()` à 60 FPS** sur `Motor6D` ; pilotage exclusif `Joint.C0 = baseC0[slot] * finalCF` ; suivi `Hat` déphasé (`0.035 s`) ; retour exact `CFrame.identity` (`recDur = 0.34 s`, `crossfade = 0.12 s`).
   - `Limbs` armés prioritaires sur hybrides (`+35 %` sur `Stem`) ; garder `isArmedLimbs = true` aligné avec `EnsureMultiWeaponSockets` dès que `Muzzle_L`/`Muzzle_R` portent le tir principal.
   - `LOCKED_HEAD_SPECIES = true` obligatoire sur toute plante à lunettes/accessoire facial solidaire, et toujours verrouillé si `organs.Head ~= organs.Core` en hybride.
   - `PDeath` obligatoire par clone client détaché sans `Motor6D` actif (`0.42 s`, nettoyé par `Trove`/`Debris`).
2. **Règle P2 — Signature par Archétype (Zéro Clones entre Plantes) :**
   - *Lourd / Tank / Zone (`Rafflesia`, `NoixGigaChad`, `ChampiAcide`) :* `Idle 2.0–2.4 s`, anticipation `1.35×` (`0.074 s`), contrepoids arrière `Limbs` (`bfn-38`), `JB` pompe grave, `Victory` flex/garde lourde.
   - *Rapide / Nerveux (`PimentTurbo`, etc.) :* `Idle 1.1–1.3 s` incliné `-4°` vers `+X`, `Shoot <= 0.48 s` (compatible `0.25–0.38 s` sous `JB`), vrilles courtes.
   - *Précision (`BambouSniper`, etc.) :* `Idle` calme avec balayage `yaw`, anticipation verrouillée immobile, recul sec de l'arme seule + report `35 %` épaule.
   - *Mêlée / Prédateur (`DioneeCroqueuse`, etc.) :* arc en C + cycle `Chew` client couvrant le cooldown réel si `fireRate >= 3 s`.
   - *Support / Élégant (`LotusCristal`, `TournesolSkibidi`, etc.) :* courbe en S lente (`2.2–2.5 s`), miroitement `flat shading` par rotation douce (`<= ±15°`), `0` overdraw transparent.
3. **Règle Z1 — Architecture Zombie `17` Os Continu :**
   - `1` maillage continu `Mesh_Body` (`0` découpage mannequin en combat), genoux `Shin` toujours `<= 0°`, asymétrie gauche/droite obligatoire en `Idle` et `Walk` (`seam < 0.05°`), `ZHit` additif `0.18 s` + flash `SurfaceAppearance.Color` `0.075 s` (`0 Highlight`), `ZDeath` + shrink-pop `0.18 s` à `t+0.62 s`.
4. **Règle H1 — Herbes Criardes :**
   - Restauration **`0.0000 st`** garantie sur annulation de hold (`PromptButtonHoldEnded`), débattement hold `<= 0.09 st` sur mobile, stretch/vrille `0.38 s` sur clone client uniquement, `UIScale <= 1.26×`.
5. **Règle FA1 — Couche *Frutiger Aero* :**
   - Utiliser `FrutigerAeroAnimMod` sur les **mêmes rigs et timings**, borné (`<= 0.14 st`, `<= 0.18 rad`, `<= 4` bulles `Élevé`, `0` sphère opaque), 100 % réversible.

---

## 8. Plan d'intégration étape par étape (non appliqué)

> **Feuille de route complète et points d'insertion exacts :** [PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/integration/PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md)

| Étape | Périmètre & Fichiers `src/` Cibles | Vérification & Rollback |
| :---: | :--- | :--- |
| **1** | **Profils & Sockets :** `PlantAssembler.luau` (`MaisPopcorn` `isArmedLimbs = true` + `burstCount = 1` + `burstDelay = 0`, `Rafflesia` `isArmedLimbs = false` + `Muzzle_Core`), `JuiceConfig.luau`. | Test Spawn pur + hybride ; rollback 3 champs dans `SPECIES_PROFILES`. |
| **2** | **Clips Plantes & `LOCKED_HEAD_SPECIES` :** `PlantAnimationClips.luau` (clips 6 pilotes + nouveaux `Special`/`JB`, arbitrage `LOCKED_HEAD`). | `lune` continuité `< 0.05°` + zéro drift lunettes ; rollback table espèce. |
| **3** | **Contrôleur Plantes & `PDeath` :** `PlantAnimationController.luau` + `VFXManager.luau` (`Appear`, `Move`, `Slow`, `Heal`, `JB`, `Victory` par espèce, `chewUntil 4.45 s`, clone `PDeath 0.42 s`, garde-fou hybride `head ~= core`). | Playtest 6 pilotes + hybride + replantage immédiat post-`PDeath` ; rollback flag. |
| **4** | **Synchronisation Tir Serveur :** `CombatEngine.luau` & `PlantAbilities.luau` (alternance `Muzzle_L/R` sur `MaisPopcorn`, routage `"Special"` 4e tir Stun / perce-armure / Zone Gel / Aura, tag espèce sur `PDeath`). | Vérifier `1` projectile/tir + `< 2 Ko/s` sur `UnreliableRemoteEvent`. |
| **5** | **Zombies `17` Os & Boss Stomp :** `ZombieAnimationClips.luau`, `ZombieAnimationController.luau`, `BossService.luau`, `VFXManager.luau` (`Walk 56/44%`, `ZHit` `0 Highlight`, `ZDeath` shrink-pop, `BossStomp` vignette `>= 0.76`/`0.86`). | Playtest vague `ZombieBasique` + `ZombieBoss` sur `800×360` ; rollback clips Zombie. |
| **6** | **Herbes Criardes 6 États :** `WeedFarmService.luau` & `VFXManager.luau` (`Idle <= 90 st`, `Panique` 2 paliers, hold `0.35 s` avec reset `0.0000 st`, vrille `0.38 s`). | 5 annulations hold volontaires + `ActiveVFXCount == 0` à `+1 s`. |
| **7** | **Labo 3D & Orbes :** `OrganViewportPreview.luau`, `VFXManager.luau`, `HudLayoutController.luau` (`0 ParticleEmitter`, `Greffe 1.58 s`, `Hybride 1.05 s`, `isOwner == true`, HUD `<= 1.26×`). | Fermeture Labo `< 0.3 s` + chevauchement pilules `800×360` + filtre `isOwner`. |
| **8** | **Option *Frutiger Aero* :** ajout de `FrutigerAeroAnimMod.luau` (conditionnel, réversible à chaud `enabled = false`, `0` sphère opaque). | Contraste fond clair `800×360` + bascule `enabled = false`. |
| **9** | **Validation Finale & Sauvegarde :** `selene` (`0` erreur) + `stylua` + `screen_capture` `800×360` + budget `< 2 Ko/s` + `save_place` `Jardin1212` + mise à jour docs. | Exécutée **uniquement** après votre feu vert. |

---

## 9. Risques et points à valider par Victoria

Voici les **5 décisions rapides** à trancher avant de lancer l'intégration (Étape 1 → 9) :

1. **Déverrouillage ciblé de `Organ_Head` (`LOCKED_HEAD_SPECIES`) sur 3 plantes pures :**
   - *Recommandation :* Garder `MaisPopcorn = true` (strict), `PimentTurbo = true`, `BambouSniper = true` — **et** déverrouiller `Head` (`nil`) **uniquement en plante pure** (`organs.Head == organs.Core`) sur `RafflesiaToxique` (ouverture des 5 pétales), `LotusCristal` (respiration de la couronne de 8 pétales) et `DioneeCroqueuse` (vibration de collerette bornée `<= ±6°`), avec verrouillage automatique dès qu'il y a greffe hybride. *Validez-vous ce déverrouillage ciblé en plante pure, ou préférez-vous tout garder verrouillé (`true`) ?*
2. **Passage de `MaisPopcorn` à `isArmedLimbs = true` (`ShootL`/`ShootR` alternés) :**
   - *Constat :* Actuellement `MaisPopcorn` a 2 blasters (`Muzzle_L`/`Muzzle_R`) et 2 clips (`ShootL`/`ShootR`), mais `isArmedLimbs = false` le fait tirer par le nez (`Muzzle_Core`) uniquement avec `ShootL`. Notre correction garde `burstCount = 1` (**zéro changement de DPS**) et active la vraie alternance gauche/droite + double croisement sur le 4e tir Stun. *Feu vert pour corriger ça à l'Étape 1 ?*
3. **Mort visuelle des plantes (`PDeath`, `0.42 s`) sur clone client détaché :**
   - *Arbitrage :* Pour que vous puissiez replanter immédiatement sur la case (`:Destroy()` serveur instantané) tout en ayant une belle animation de flétrissement (`0.42 s`), le client fait un clone visuel détaché sans `Motor6D` avant destruction. *Validez-vous l'ajout de `PDeath` ?*
4. **Option esthétique `ZTaunt` sur `ZombieBasique` (`0.60 s`) :**
   - *Arbitrage :* `ZombieBasique` n'a aucune capacité spéciale gameplay (`N/A`). Souhaitez-vous garder l'option visuelle légère *« lever/secouer le poing en avançant »* (`ZTaunt`) pour la personnalité des premières vagues, ou garder `ZombieBasique` 100 % sur `Walk`/`Bite` ?
5. **Option `FrutigerAeroAnimMod` (futures variantes aquatiques/glossy) & rendu optionnel Nano Banana 3 :**
   - *Arbitrage :* Le modulateur *Frutiger Aero* s'applique sans toucher aux rigs et reste débranchable en 1 booléen.
   - **Bonus — Comment générer les planches Nano Banana 3 (`image-generator`) en 1 étape si vous le souhaitez :**
     Dans une session ayant accès au sous-agent/outil `image-generator` (ou Nano Banana 3), donnez simplement le manifeste prêt à l'emploi [prompts_manifest.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/prompts_manifest.json) avec l'instruction :
     > *« Lis `docs/preparation_animations_belles/storyboards/prompts_nano_banana_3/prompts_manifest.json` et génère en batch les 11 images (`aspect_ratio = "16:9"`, `prompt` + `negative_prompt`) vers `docs/preparation_animations_belles/storyboards/planches_nano_banana_3/<output_filename>`. »*

---

## 10. Attestation, inventaire complet & guide de suppression propre

> **Rapport technique détaillé :** [final_integrity_report.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/verification/final_integrity_report.md)

### 10.1 Attestation d'Intégrité SHA-256 (`git` absent — vérifié par `baseline_hashes.csv`)
- **Fichiers de référence baseline contrôlés :** **`19 157`** fichiers.
- **Fichiers modifiés (`Modified`) :** **`0`** *(strictement aucun octet altéré dans `src/`, `blender/`, `archive/`, `assets/`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `GEMINI.md`, `default.project.json`, etc.)*.
- **Fichiers supprimés (`Removed`) :** **`0`**.
- **Fichiers ajoutés (`Added`) :** `0` dans le jeu (`src/`, `blender/`, `archive/`, `assets/`, racine) ; les seuls fichiers ajoutés dans le dépôt hors `docs/preparation_animations_belles/` sont exclusivement les 3 dossiers frères de préparation isolée lancés en parallèle pendant la nuit (`docs/preparation_sons_beaux/`, `docs/preparation_ui_belle/`, `docs/preparation_vfx_beau/`).
- **Roblox Studio (`Jardin1212`) :** aucune opération `save_place` ni publication exécutée.

### 10.2 Inventaire Complet (Lus, Copies, Produits)
1. **Fichiers principaux lus (`17` scripts `src/` + `8` configs/docs racine + `42` références GW + `2` scripts `blender/` + `9` `.blend` + `87` textures/tiles = `165` fichiers) :**
   - `src/` (`17`) : `PlantAnimationController.luau`, `ZombieAnimationController.luau`, `OrganViewportPreview.luau`, `VFXManager.luau`, `PlantAnimationClips.luau`, `ZombieAnimationClips.luau`, `PlantAssembler.luau`, `AssetRegistry.luau`, `JuiceConfig.luau`, `VFXConfig.luau`, `GameConfig.luau`, `AudioConfig.luau`, `CombatEngine.luau`, `PlantAbilities.luau`, `ZombieAbilities.luau`, `WeedFarmService.luau`, `BossService.luau`.
   - `docs/` & racine (`8`) : `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `GEMINI.md`, `docs/CHARTE_JUICE_VFX_ANIMATIONS.md`, `docs/plans/PLAN_06_BOUCLE_MONETISATION_COMPETITION.md`, `default.project.json`, `selene.toml`, `stylua.toml`.
   - Références GW (`42`) : `NOTES-REFERENCES.md`, `SOURCES.md`, et les **40 images** (`gw1/` 11, `gw2/` 15, `bfn/` 14).
   - `blender/` & `archive/` (`98`) : `animate_pilot_7_rework.py`, `animate_zombies_v1.py`, `7` `*_final.blend`, `Paniquille_master.blend`, `ZombieBoss_Baked.blend`, et `87` textures/tiles associées.
2. **Copies créées dans `copies_ref/` (`119` copies vérifiées octet-pour-octet SHA-256 + `MANIFEST_COPIES.md` = `120` fichiers, `55 049 096` octets) :**
   - `17` scripts Luau (`copies_ref/src/`), `4` documents (`copies_ref/docs/`), `2` scripts Python (`copies_ref/blender_scripts/`), `9` fichiers `.blend` + `87` textures/tiles (`copies_ref/rigs/`) — liste exhaustive avec empreintes dans [MANIFEST_COPIES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/copies_ref/MANIFEST_COPIES.md).
3. **Fichiers isolés produits dans `docs/preparation_animations_belles/` (`254` fichiers au total dont `120` sous `copies_ref/` et `134` livrables générés) :**
   - Racine (`1`) : `REVIEW_MATINALE_VICTORIA.md`
   - `docs/` (`1`) : `00_INDEX_REFERENCES_GW.md`
   - `concurrence/` (`10`) : `01_RafflesiaToxique.md` à `10_Synthese_Rejets_et_Vetos.md`
   - `storyboards/` (`110`) : `00_INDEX_STORYBOARDS_ET_MAPPING.md`, `2` scripts (`render_storyboard_poses.py`, `compose_storyboard_sheets.ps1`), `11` planches finales `.png`, `3` planches rejetées `.png`, `78` rendus intermédiaires `_renders/*.png`, `11` prompts `.md` + `prompts_manifest.json`, `3` prompts rejetés `.md`
   - `prototypes_luau/` (`7`) : `6` modules `--!strict` + `tests/run_all.luau`
   - `integration/` (`1`) : `PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md`
   - `verification/` (`4`) : `baseline_hashes.csv`, `check_integrity.ps1`, `luau_test_report.md`, `final_integrity_report.md`

### 10.3 Guide & Commande de Suppression Propre en 1 Ligne
Si vous souhaitez supprimer proprement l'intégralité de cette préparation isolée sans laisser aucune trace :

```powershell
Remove-Item -LiteralPath "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles" -Recurse -Force
```

*(Vérification post-suppression : `Test-Path "c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"` doit retourner `False`.)*
