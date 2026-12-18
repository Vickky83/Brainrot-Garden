# Revue du Matin — Refonte Sonore Isolée (*Brainrot Garden*)

> **Bonjour Victoria !** Tout ce dossier (`docs/preparation_sons_beaux/`) est une **préparation 100 % isolée** pour votre écoute et votre validation du matin.  
> **Zéro modification appliquée au jeu :** Aucun fichier dans `src/`, `assets/`, `blender/`, `docs/plans/`, `PLAN_50_ETAPES`, `SESSION_HANDOFF`, ni dans la place Roblox Studio `Jardin1212` n'a été modifié, sauvegardé ou publié (`5 763 / 5 763` fichiers protégés intacts vérifiés par SHA-256).

---

## 1. Résumé en 2 Minutes (TL;DR)

- **L'objectif :** Remplacer les sons temporaires actuels (`v172`) par une identité sonore **Cartoon Premium / Charte Juice Niveau 4 (« Abusé contrôlé »)**, inspirée du niveau d'exigence de *Plants vs. Zombies: Garden Warfare 1, 2 & BFN* (`44` références analysées dans `SOURCES.md`), **avec `0` copie** de sons, mélodies ou noms PvZ.
- **Ce qui est prêt à écouter dès maintenant :**
  - **`77` prototypes `.wav` synthétisés** (`44.1 kHz / 16-bit PCM`) dans [prototypes_audio/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/), dont `64` pistes `.wav` retenues/comparatives et `13` pistes rejetées (incluant **`11` paires complètes « Veto Round 1 (`*_Rejete.wav` / `*_Veto.wav`) vs Round 2 (`*_R2*.wav`) »**) pour entendre concrètement l'amélioration.
  - **`10` dossiers de compétition multi-agents** complets ([familles/F01..F10](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F01_Plantes.md)), chacun avec 6 rôles (Agent A, Agent B, Critique, Juge Beauté/Fun avec pouvoir de Veto, Technique, Coordinateur) et fiches à 13 champs.
  - **`144` clés sonores unifiées** (nouvelles clés `*_V2`, `Pilot_*`, Coup de Jus `4 s`, Frutiger Aero + alias rétrocompatibles) prêtes dans **3 propositions Luau non appliquées** (`-- NON APPLIQUÉ`) sous [propositions_code_non_appliquees/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/).
  - **`7` copies exactes** octet pour octet des fichiers actuels dans [copies_reference/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/).

---

## 2. Top 10 des Fichiers `.wav` à Écouter en Premier (3 Minutes)

Ouvrez le dossier [prototypes_audio/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/) et écoutez ces pistes représentatives (les paires `R1` vs `R2` montrent immédiatement l'effet des vetos) :

1. **Tir de base comparé (F01) :** [F01_Shoot_Pea_V2_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_A.wav) *(trop sage, rejeté)* → [F01_Shoot_Pea_V2_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_R2.wav) *(retenu : aspiration 55 ms + pop + zing maîtrisé)*.
2. **Pilotes Signatures (F02) :** [F02_Pilot_Bambou_Sniper_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Bambou_Sniper_B.wav) *(ping optique + « THWACK » bambou)*, [F02_Pilot_Dionee_Chomp_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Dionee_Chomp_B.wav) *(mâchoire + gulp + burp punk)*, [F02_Pilot_Lotus_Cristal_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Lotus_Cristal_B.wav) *(cristal FM + goutte d'eau)*.
3. **Pilote R1 Veto vs R2 (F02) :** [F02_Pilot_Mais_Popcorn_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R1_Veto.wav) *(bips robotiques)* → [F02_Pilot_Mais_Popcorn_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R2.wav) *(3 pops jouets + 4e gros pop beurré + glissando 3D)*.
4. **Boss & Mini-Boss (F03) :** [F03_Boss_Stomp_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Boss_Stomp_R2.wav) *(levée d'air + stomp lisible sur téléphone + résonance pourpre)* & [F03_Titan_DrillSlam_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Titan_DrillSlam_B.wav) *(double bip gyrophare + rafale marteau-piqueur)*.
5. **Herbe Criarde R1 vs R2 & Jackpot 2 Actes (F04) :** [F04_Weed_ChocRacine_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R1_Veto.wav) *(buzz 3.9 kHz)* → [F04_Weed_ChocRacine_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R2.wav), plus [F04_Weed_TruffeRoi_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_TruffeRoi_B.wav) *(« Hmph ! » snob puis couronne qui tombe)*.
6. **Capsule Rare R1 vs R2 (F05) :** [F05_CapsuleRare_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R1_Veto.wav) → [F05_CapsuleRare_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R2.wav) *(pause 70 ms + spirale ascendante + éclosion)*.
7. **Labo ADN 3D R1 vs R2 (F06) :** [F06_Lab_Explode_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R1_Rejete.wav) → [F06_Lab_Explode_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R2_Retenu.wav) et [F06_Lab_HybridBirth_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_HybridBirth_R2_Retenu.wav).
8. **Coup de Jus 4 Secondes Complet (F07) :** [F07_Juice_GaugeFull_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_GaugeFull_Retenu.wav) → [F07_Juice_Activate_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Activate_R2_Retenu.wav) → [F07_Juice_Loop4s_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Loop4s_R2_Retenu.wav) *(4.0000 s exactes)* → [F07_Juice_End_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_End_Retenu.wav).
9. **UI & Défaite Pédagogique R1 vs R2 (F08 & F09) :** [F08_UI_Error_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Error_R2_Retenu.wav) *(toc bois doux)* & [F09_Game_Over_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Game_Over_R2_Retenu.wav) *(empathique puis motivant vs trombone triste R1)*.
10. **Frutiger Aero Biome 39B (F10) :** [F10_Aero_WaterDrop_Chime_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_WaterDrop_Chime_Retenu.wav) & [F10_Music_FrutigerAero_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Music_FrutigerAero_Loop_Retenu.wav).

---

## 3. Sommaire Cliquable de la Revue (Sections 00 à 10 & Familles F01..F10)

### Rapports Principaux
| Section | Titre | Contenu |
| :-: | :--- | :--- |
| **00** | [00_INDEX_DOSSIER_ET_PROCEDURE_SUPPRESSION.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/00_INDEX_DOSSIER_ET_PROCEDURE_SUPPRESSION.md) | Arborescence complète, 7 copies SHA-256 et suppression en 1 commande |
| **01** | [01_RESUME_EXECUTIF.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/01_RESUME_EXECUTIF.md) | Diagnostic `v172` vs Refonte Niveau 4, principes GW sans copie, périmètre exact |
| **02** | [02_CANDIDATES_PAR_FAMILLE_SYNTHESE.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/02_CANDIDATES_PAR_FAMILLE_SYNTHESE.md) | Synthèse claire des 10 familles (`Agent A` vs `Agent B` vs `Round 2`) |
| **03** | [03_PROTOTYPES_AUDIO_ET_QA.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/03_PROTOTYPES_AUDIO_ET_QA.md) | Tableau complet des `77` `.wav`, mesures spectrales FFT & statut Nano Banana 3 (4 prompts prêts / quota HTTP 429) |
| **04** | [04_RAPPORTS_CRITIQUE_JUGE_TECHNIQUE.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/04_RAPPORTS_CRITIQUE_JUGE_TECHNIQUE.md) | Rapports Critique, Juge Beauté/Fun (Vetos R1 → R2), Technique & Coordinateur |
| **05** | [05_CANDIDATES_RETENUES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/05_CANDIDATES_RETENUES.md) | Catalogue maître des retenues avec citations exactes `SOURCES.md #1..#44` |
| **06** | [06_CANDIDATES_REJETEES_ARCHIVES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/06_CANDIDATES_REJETEES_ARCHIVES.md) | Archives complètes de toutes les candidates rejetées / vetoées et raisons |
| **07** | [07_TABLE_VOLUMES_PRIORITES_VOIX.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/07_TABLE_VOLUMES_PRIORITES_VOIX.md) | Matrice de mixage complète des `144` clés retenues (`bus`, `priority`, `Plot60`/`Boss80`, ducking) |
| **08** | [08_PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/08_PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md) | Plan futur fichier par fichier (`.ogg`, Open Cloud, Luau, QA Studio) — non appliqué |
| **09** | [09_RISQUES_ET_POINTS_VICTORIA.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/09_RISQUES_ET_POINTS_VICTORIA.md) | Risques, compromis artistiques et checklist Oui/Non/Choix à trancher |
| **10** | [10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md) | Preuve vérifiable 4 parties + `5 763/5 763` SHA-256 + suppression propre |

### Dossiers Détaillés par Famille (Fiches 13 Champs)
- [F01_Plantes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F01_Plantes.md) — Plantes de combat & hybrides (8 sous-états)
- [F02_Pilotes_7.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F02_Pilotes_7.md) — Les 7 pilotes obligatoires (`RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique`)
- [F03_Zombies.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F03_Zombies.md) — Zombies, équipements, `ZombieBoss` & `ZombieTitanChantier`
- [F04_Herbes_Criardes.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F04_Herbes_Criardes.md) — Les 10 herbes criardes finies + 4 alias legacy
- [F05_Recompenses.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F05_Recompenses.md) — `BrainCash`, `⚙️ Organes`, Capsule rare, Pop chiffres, Aimantation HUD
- [F06_Labo.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F06_Labo.md) — Labo ADN 3D, vue explosée, greffe 4 temps, naissance hybride, synergie, erreur douce
- [F07_Coup_De_Jus_4s.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F07_Coup_De_Jus_4s.md) — Cycle complet Coup de Jus `4.000 s` + correctif `VFXManager:3430`
- [F08_UI.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F08_UI.md) — UI bois-marimba sans fatigue mobile/casque
- [F09_Ambiance_Musique.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F09_Ambiance_Musique.md) — Musique dynamique par couches, ducking, danger & défaite pédagogique
- [F10_Frutiger_Aero.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F10_Frutiger_Aero.md) — Biome `39B`, météos Aqua/Cristal & Skin Labo Frutiger Aero

---

## 4. Rappel d'Isolation & Prochaine Action

1. **Aucune action irréversible n'a été prise** : le jeu `Jardin1212` reste exactement dans son état `v172` / `v177` d'avant cette session.
2. **Pour valider ou ajuster :** parcourez les pistes dans `prototypes_audio/` et cochez vos décisions dans [09_RISQUES_ET_POINTS_VICTORIA.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/09_RISQUES_ET_POINTS_VICTORIA.md).
3. **Pour tout annuler d'un coup :** exécutez la commande PowerShell documentée dans [10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md) (`Remove-Item ... -Recurse -Force`).
