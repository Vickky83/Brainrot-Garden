# 03 — Prototypes Audio (`.wav`), Audit Spectral QA & Mention Nano Banana 3

> **Source de vérité empirique :** [qa_report.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/qa_report.json) généré par [qa_verify_wavs.py](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/scripts_audio/qa_verify_wavs.py) sous **Python 3.13 (Blender 5.3)** avec `numpy` & `wave`.

---

## 1. Mention Honnête — Nano Banana 3 (Visuels d'Appui) : Quota `HTTP 429` & 4 Prompts Archivés

- **Statut Nano Banana 3 :** **`0` image générée** *(les 4 appels parallèles à `image-generator` / Nano Banana 3 ont tous retourné `RESOURCE_EXHAUSTED (HTTP 429) — quota reset ~3h34m`, vers `05:35` heure locale ; aucune image n'a été simulée ou fabriquée).*
- **Prompts prêts à relancer archivés :** les **4 prompts complets** (grille des 10 icônes de familles sonores, Boss/Danger + Coup de Jus 4 s, Récompenses + Labo ADN, Frutiger Aero Biome 39B) et la convention d'archivage (`visuels_sources/`, `versions_rejetees/`, `visuels_finaux/`) sont prêts dans [visuels_nano_banana/PROMPTS_ET_STATUT_NANO_BANANA_3.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/visuels_nano_banana/PROMPTS_ET_STATUT_NANO_BANANA_3.md).
- Conformément aux consignes, les **sons restent le livrable principal** : la validation objective repose **à 100 % sur les `77` fichiers audio `.wav` réels** dans [prototypes_audio/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/) et sur leur **audit acoustique & spectral FFT** automatisé ci-dessous.

---

## 2. Synthèse Globale de l'Audit Audio (`77 / 77` PASS)

| Critère QA Automatisé | Seuil Exigé (`SPEC.md §3`) | Mesure Réelle (`qa_report.json`) | Statut |
| :--- | :---: | :---: | :---: |
| **Nombre total de `.wav`** | `>= 48` (`>= 26` F01–F05, `>= 22` F06–F10) | **`77`** (`40` F01–F05 + `37` F06–F10) | ✅ **PASS** |
| **Format RIFF / PCM** | `44 100 Hz`, `16-bit` signé, Mono (`1` ch) sur `F01..F05` & `F07` | `77 / 77` conformes (`46` Mono + `31` Stéréo) | ✅ **PASS** |
| **Plage de crête (*Headroom*)** | `[-3.05, -0.95] dBFS` | `[-2.20, -1.40] dBFS` | ✅ **PASS** |
| **Écrêtage & Offset DC** | `0` sample `>= 32767`, `\|DC\| < 0.002` | `0` clip sur `77/77`, `DC max = 0.000004` | ✅ **PASS** |
| **Unicité SHA-256 (fichier & PCM)** | `100 %` uniques (`0` doublon) | `77` SHA-256 fichier & `77` PCM SHA-256 uniques | ✅ **PASS** |
| **Boucles sans couture (`*Loop*.wav`)** | `\|end - start\| < 0.01` | **`0.00000`** sur les `8` boucles (`F07`, `F09`, `F10`) | ✅ **PASS** |
| **Durée boucle Coup de Jus (`F07`)** | `4.000 s ± 0.005 s` | **`4.0000 s`** (`176 400` échantillons) | ✅ **PASS** |
| **Parité disques ↔ `familles/F01..F10`** | `0` manquant, `0` orphelin | `77` référencés = `77` sur disque | ✅ **PASS** |

> **Avertissements attendus sur `3` prototypes R1 rejetés (lisibilité mobile `< 15 %`) :**  
> `qa_verify_wavs.py` a détecté avec précision la faiblesse spectrale des 3 prototypes R1 rejetés (`F07_Juice_Loop4s_A_Rejete.wav` à `11.3 %`, `F09_Game_Over_R1_Rejete.wav` à `12.1 %`, `F10_Aero_Crystal_Harmonic_R1_Rejete.wav` à `0.0 %`). Leurs remplaçants **Round 2 retenus** affichent respectivement **`70.9 %`**, **`86.0 %`** et **`100.0 %`** dans `300 Hz–4 kHz`.

---

## 3. Inventaire Complet & Mesures FFT des 77 Prototypes `.wav`

> Légende : **Mid Mobile** = % d'énergie dans `300 Hz–4 kHz` (lisibilité haut-parleur téléphone) ; **Dur `2.5–5k`** = % d'énergie dans `2.5–5 kHz` (risque de stridence casque) ; **Centroïde** = centre de gravité spectral en Hz ; **Disc. Boucle** = discontinuité `|fin - début|`.

| # | Fichier `.wav` (`prototypes_audio/`) | Fam. | Ch | Durée | Crête | Mid Mobile | Dur 2.5–5k | Centroïde | Disc. Boucle | SHA-256 (12c) |
| :-: | :--- | :---: | :-: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| 1 | [F01_Impact_Crit_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Impact_Crit_B.wav) | F01 | 1 | `0.3200 s` | `-1.60 dBFS` | `97.8 %` | `4.7 %` | `1084.1 Hz` | — | `8d7da8242c6c` |
| 2 | [F01_Impact_Shield_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Impact_Shield_A.wav) | F01 | 1 | `0.2800 s` | `-1.90 dBFS` | `99.6 %` | `0.7 %` | `780.6 Hz` | — | `eb981a4fbf03` |
| 3 | [F01_Plant_Death_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Plant_Death_A.wav) | F01 | 1 | `0.4800 s` | `-1.90 dBFS` | `99.5 %` | `0.1 %` | `514.7 Hz` | — | `8b1d9d6b60d7` |
| 4 | [F01_Plant_TankFlex_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Plant_TankFlex_B.wav) | F01 | 1 | `0.4200 s` | `-1.80 dBFS` | `72.5 %` | `2.1 %` | `798.1 Hz` | — | `4e6bb9ef32b7` |
| 5 | [F01_Plant_Victory_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Plant_Victory_R2.wav) | F01 | 1 | `0.5500 s` | `-1.70 dBFS` | `100.0 %` | `0.1 %` | `797.5 Hz` | — | `6e39294e2bd0` |
| 6 | [F01_Shoot_Bomba_Lob_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Bomba_Lob_B.wav) | F01 | 1 | `0.4600 s` | `-1.60 dBFS` | `91.5 %` | `8.3 %` | `1182.9 Hz` | — | `3560c8020dca` |
| 7 | [F01_Shoot_Champi_Acid_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Champi_Acid_B.wav) | F01 | 1 | `0.3800 s` | `-1.80 dBFS` | `99.2 %` | `1.1 %` | `516.0 Hz` | — | `91822bc4f698` |
| 8 | [F01_Shoot_Pea_V2_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_A.wav) | F01 | 1 | `0.2000 s` | `-2.20 dBFS` | `98.4 %` | `0.0 %` | `390.4 Hz` | — | `bd2924ea4f62` |
| 9 | [F01_Shoot_Pea_V2_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_R2.wav) | F01 | 1 | `0.2600 s` | `-1.70 dBFS` | `98.3 %` | `0.4 %` | `592.0 Hz` | — | `51fc5018e64f` |
| 10 | [F02_Pilot_Bambou_Sniper_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Bambou_Sniper_B.wav) | F02 | 1 | `0.4200 s` | `-1.60 dBFS` | `95.0 %` | `2.8 %` | `1051.9 Hz` | — | `5f8cd1aeb2d3` |
| 11 | [F02_Pilot_Dionee_Chomp_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Dionee_Chomp_B.wav) | F02 | 1 | `0.5800 s` | `-1.60 dBFS` | `72.2 %` | `0.4 %` | `393.8 Hz` | — | `a09ed7ba6bcc` |
| 12 | [F02_Pilot_Lotus_Cristal_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Lotus_Cristal_B.wav) | F02 | 1 | `0.5500 s` | `-1.80 dBFS` | `99.9 %` | `0.9 %` | `1038.4 Hz` | — | `b3ec76eb204d` |
| 13 | [F02_Pilot_Mais_Popcorn_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R1_Veto.wav) | F02 | 1 | `0.3600 s` | `-2.10 dBFS` | `100.0 %` | `0.0 %` | `1600.1 Hz` | — | `b4b6ac16d8ad` |
| 14 | [F02_Pilot_Mais_Popcorn_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R2.wav) | F02 | 1 | `0.4800 s` | `-1.70 dBFS` | `86.1 %` | `0.3 %` | `512.5 Hz` | — | `a8d1a6911fce` |
| 15 | [F02_Pilot_Piment_Turbo_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Piment_Turbo_R1_Veto.wav) | F02 | 1 | `0.3200 s` | `-2.00 dBFS` | `95.6 %` | **`72.0 %`** | `2809.2 Hz` | — | `b246ae0c9b94` |
| 16 | [F02_Pilot_Piment_Turbo_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Piment_Turbo_R2.wav) | F02 | 1 | `0.3800 s` | `-1.60 dBFS` | `87.9 %` | `0.6 %` | `613.9 Hz` | — | `de5835ef8370` |
| 17 | [F02_Pilot_Rafflesia_Toxic_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Rafflesia_Toxic_B.wav) | F02 | 1 | `0.4400 s` | `-1.70 dBFS` | `97.0 %` | `1.2 %` | `663.2 Hz` | — | `4617e384bb5b` |
| 18 | [F02_Pilot_ZombieBasique_DeathPop_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_ZombieBasique_DeathPop_B.wav) | F02 | 1 | `0.3600 s` | `-1.70 dBFS` | `95.5 %` | `0.3 %` | `470.0 Hz` | — | `9e417e3cb7b8` |
| 19 | [F02_Pilot_ZombieBasique_Groan_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_ZombieBasique_Groan_A.wav) | F02 | 1 | `0.4500 s` | `-2.00 dBFS` | `72.4 %` | `0.0 %` | `363.9 Hz` | — | `cc6fde1a2b68` |
| 20 | [F02_Pilot_ZombieBasique_Groan_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_ZombieBasique_Groan_B.wav) | F02 | 1 | `0.7200 s` | `-1.70 dBFS` | `84.3 %` | `2.4 %` | `720.4 Hz` | — | `9b5140b1db46` |
| 21 | [F03_Boss_Arrival_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Boss_Arrival_B.wav) | F03 | 1 | `0.9500 s` | `-1.50 dBFS` | `64.3 %` | `0.3 %` | `439.6 Hz` | — | `4ff253e40ad5` |
| 22 | [F03_Boss_Stomp_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Boss_Stomp_R2.wav) | F03 | 1 | `0.7000 s` | `-1.40 dBFS` | `61.8 %` | `2.4 %` | `697.7 Hz` | — | `b2cd144c7eea` |
| 23 | [F03_Equip_MetalClang_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Equip_MetalClang_B.wav) | F03 | 1 | `0.3800 s` | `-1.70 dBFS` | `99.6 %` | `0.6 %` | `788.9 Hz` | — | `319655eea2e5` |
| 24 | [F03_Titan_DrillSlam_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Titan_DrillSlam_B.wav) | F03 | 1 | `0.6800 s` | `-1.50 dBFS` | `91.4 %` | `4.0 %` | `1076.4 Hz` | — | `949b1cd91d38` |
| 25 | [F03_Zombie_Bite_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Zombie_Bite_B.wav) | F03 | 1 | `0.2800 s` | `-1.70 dBFS` | `72.4 %` | `1.7 %` | `471.4 Hz` | — | `764825fe0af3` |
| 26 | [F03_Zombie_RucheBuzz_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Zombie_RucheBuzz_B.wav) | F03 | 1 | `0.5000 s` | `-1.80 dBFS` | `55.2 %` | `0.0 %` | `495.6 Hz` | — | `f4fc81e5f1d5` |
| 27 | [F03_Zombie_Spawn_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Zombie_Spawn_A.wav) | F03 | 1 | `0.4600 s` | `-1.90 dBFS` | `86.4 %` | `2.7 %` | `784.8 Hz` | — | `d6c4d44c57ea` |
| 28 | [F04_Weed_ChocRacine_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R1_Veto.wav) | F04 | 1 | `0.3600 s` | `-2.00 dBFS` | `53.8 %` | **`79.2 %`** | `4340.0 Hz` | — | `b622c915d02a` |
| 29 | [F04_Weed_ChocRacine_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R2.wav) | F04 | 1 | `0.4600 s` | `-1.70 dBFS` | `99.8 %` | `0.3 %` | `1142.1 Hz` | — | `d072859d1e05` |
| 30 | [F04_Weed_Crampon_50PctSnap_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_Crampon_50PctSnap_B.wav) | F04 | 1 | `0.6400 s` | `-1.60 dBFS` | `60.3 %` | `1.1 %` | `495.5 Hz` | — | `f88dd8afd471` |
| 31 | [F04_Weed_DivaFleur_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_DivaFleur_B.wav) | F04 | 1 | `0.6200 s` | `-1.80 dBFS` | `100.0 %` | `0.5 %` | `1027.7 Hz` | — | `1fb2d7c96da0` |
| 32 | [F04_Weed_Paniquille_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_Paniquille_B.wav) | F04 | 1 | `0.4800 s` | `-1.80 dBFS` | `99.9 %` | `1.3 %` | `765.7 Hz` | — | `8f2ae1fbbe04` |
| 33 | [F04_Weed_Pull_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_Pull_B.wav) | F04 | 1 | `0.4200 s` | `-1.70 dBFS` | `97.1 %` | `0.9 %` | `583.6 Hz` | — | `c4e92ce689c9` |
| 34 | [F04_Weed_RonflHerbe_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_RonflHerbe_A.wav) | F04 | 1 | `0.6200 s` | `-1.80 dBFS` | `76.9 %` | `0.1 %` | `503.2 Hz` | — | `86d38a8b28d2` |
| 35 | [F04_Weed_TruffeRoi_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_TruffeRoi_B.wav) | F04 | 1 | `0.7200 s` | `-1.70 dBFS` | `96.4 %` | `11.8 %` | `1119.7 Hz` | — | `edc7d645d069` |
| 36 | [F05_CapsuleRare_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R1_Veto.wav) | F05 | 1 | `0.4500 s` | `-2.10 dBFS` | `100.0 %` | `0.0 %` | `980.7 Hz` | — | `38338326eda6` |
| 37 | [F05_CapsuleRare_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R2.wav) | F05 | 1 | `0.8800 s` | `-1.60 dBFS` | `99.2 %` | `0.8 %` | `1220.9 Hz` | — | `38f3e5892113` |
| 38 | [F05_Orb_Collect_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_Orb_Collect_B.wav) | F05 | 1 | `0.2800 s` | `-1.80 dBFS` | `99.7 %` | `3.9 %` | `1424.1 Hz` | — | `daab4a686676` |
| 39 | [F05_Orb_Magnet_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_Orb_Magnet_A.wav) | F05 | 1 | `0.2800 s` | `-2.00 dBFS` | `94.1 %` | `0.4 %` | `459.9 Hz` | — | `3de877c4181f` |
| 40 | [F05_Organ_Collect_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_Organ_Collect_B.wav) | F05 | 1 | `0.3400 s` | `-1.70 dBFS` | `99.8 %` | `0.3 %` | `1238.6 Hz` | — | `1d8badc0967d` |
| 41 | [F06_Lab_Error_Soft_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Error_Soft_Retenu.wav) | F06 | 2 | `0.2800 s` | `-1.80 dBFS` | `98.9 %` | `0.0 %` | `399.6 Hz` | — | `8d4f60365981` |
| 42 | [F06_Lab_Explode_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R1_Rejete.wav) | F06 | 2 | `0.4800 s` | `-1.80 dBFS` | `67.4 %` | **`79.8 %`** | `3442.1 Hz` | — | `16e33dc95534` |
| 43 | [F06_Lab_Explode_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R2_Retenu.wav) | F06 | 2 | `0.5600 s` | `-1.80 dBFS` | `81.1 %` | `0.1 %` | `469.8 Hz` | — | `879350c8805b` |
| 44 | [F06_Lab_Graft_Sequence_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Graft_Sequence_Retenu.wav) | F06 | 2 | `1.4500 s` | `-1.80 dBFS` | `92.3 %` | `0.1 %` | `565.9 Hz` | — | `8ef44f5f65e6` |
| 45 | [F06_Lab_HybridBirth_A_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_HybridBirth_A_Rejete.wav) | F06 | 2 | `0.7500 s` | `-1.80 dBFS` | `100.0 %` | `0.0 %` | `529.5 Hz` | — | `da44ce435b0d` |
| 46 | [F06_Lab_HybridBirth_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_HybridBirth_R2_Retenu.wav) | F06 | 2 | `1.4000 s` | `-1.80 dBFS` | `76.6 %` | `0.1 %` | `641.6 Hz` | — | `cc7e6e05b139` |
| 47 | [F06_Lab_Open_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Open_Retenu.wav) | F06 | 2 | `0.4200 s` | `-1.80 dBFS` | `84.5 %` | `0.0 %` | `634.7 Hz` | — | `c777408e4a2f` |
| 48 | [F06_Lab_SelectOrgan_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_SelectOrgan_Retenu.wav) | F06 | 2 | `0.1500 s` | `-1.80 dBFS` | `100.0 %` | `2.4 %` | `784.6 Hz` | — | `b57e015a6833` |
| 49 | [F07_Juice_Activate_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Activate_R1_Rejete.wav) | F07 | 1 | `0.8000 s` | `-1.80 dBFS` | `18.4 %` | **`12.2 %`** | `3210.1 Hz` | — | `b2eb55d3b802` |
| 50 | [F07_Juice_Activate_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Activate_R2_Retenu.wav) | F07 | 1 | `0.8500 s` | `-1.80 dBFS` | `69.5 %` | `0.6 %` | `584.2 Hz` | — | `e24229915cc8` |
| 51 | [F07_Juice_End_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_End_Retenu.wav) | F07 | 1 | `0.5500 s` | `-1.80 dBFS` | `83.2 %` | `0.0 %` | `441.2 Hz` | — | `647b9831b054` |
| 52 | [F07_Juice_GaugeFull_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_GaugeFull_Retenu.wav) | F07 | 1 | `0.6500 s` | `-1.80 dBFS` | `100.0 %` | `0.1 %` | `786.4 Hz` | — | `0d19adfd3c2c` |
| 53 | [F07_Juice_Loop4s_A_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Loop4s_A_Rejete.wav) | F07 | 1 | `4.0000 s` | `-1.80 dBFS` | **`11.3 %`** | `0.0 %` | `244.9 Hz` | `0.00000` | `7b7ce2ff1c83` |
| 54 | [F07_Juice_Loop4s_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Loop4s_R2_Retenu.wav) | F07 | 1 | **`4.0000 s`** | `-1.80 dBFS` | `70.9 %` | `0.2 %` | `489.5 Hz` | **`0.00000`** | `5204f7b650dc` |
| 55 | [F08_UI_Buy_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Buy_Retenu.wav) | F08 | 2 | `0.4400 s` | `-1.80 dBFS` | `100.0 %` | `1.3 %` | `857.0 Hz` | — | `c5d2df9158a1` |
| 56 | [F08_UI_Click_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Click_Retenu.wav) | F08 | 2 | `0.1000 s` | `-1.80 dBFS` | `100.0 %` | `0.0 %` | `725.8 Hz` | — | `2a8a777f3ccd` |
| 57 | [F08_UI_Close_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Close_Retenu.wav) | F08 | 2 | `0.1250 s` | `-1.80 dBFS` | `99.8 %` | `0.0 %` | `524.5 Hz` | — | `f7d86f907013` |
| 58 | [F08_UI_Error_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Error_R1_Rejete.wav) | F08 | 2 | `0.3000 s` | `-1.80 dBFS` | `38.4 %` | **`28.3 %`** | `1960.5 Hz` | — | `4eaec7e23b95` |
| 59 | [F08_UI_Error_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Error_R2_Retenu.wav) | F08 | 2 | `0.2600 s` | `-1.80 dBFS` | `96.3 %` | `0.0 %` | `394.3 Hz` | — | `6b82be3d73eb` |
| 60 | [F08_UI_Notify_Soft_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Notify_Soft_Retenu.wav) | F08 | 2 | `0.4800 s` | `-1.80 dBFS` | `100.0 %` | `0.1 %` | `782.9 Hz` | — | `7351b365bf92` |
| 61 | [F08_UI_Sell_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Sell_Retenu.wav) | F08 | 2 | `0.3600 s` | `-1.80 dBFS` | `99.9 %` | `0.3 %` | `743.5 Hz` | — | `5b02a6f77ae3` |
| 62 | [F08_UI_Tab_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Tab_Retenu.wav) | F08 | 2 | `0.0720 s` | `-1.80 dBFS` | `100.0 %` | `1.4 %` | `818.9 Hz` | — | `d5d6123be5c4` |
| 63 | [F09_Amb_Danger_Layer_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Amb_Danger_Layer_Loop_Retenu.wav) | F09 | 2 | `4.0000 s` | `-1.80 dBFS` | `74.1 %` | `0.1 %` | `502.0 Hz` | `0.00000` | `97bd26a94219` |
| 64 | [F09_Amb_Garden_Hub_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Amb_Garden_Hub_Loop_Retenu.wav) | F09 | 2 | `6.0000 s` | `-1.80 dBFS` | `96.7 %` | `5.1 %` | `1169.7 Hz` | `0.00000` | `be9604d56322` |
| 65 | [F09_Game_Over_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Game_Over_R1_Rejete.wav) | F09 | 2 | `1.3000 s` | `-1.80 dBFS` | **`12.1 %`** | `0.0 %` | `212.4 Hz` | — | `a355a71216b5` |
| 66 | [F09_Game_Over_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Game_Over_R2_Retenu.wav) | F09 | 2 | `1.2500 s` | `-1.80 dBFS` | `86.0 %` | `0.0 %` | `449.7 Hz` | — | `1625d180d173` |
| 67 | [F09_House_Hit_V2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_House_Hit_V2_Retenu.wav) | F09 | 2 | `0.6200 s` | `-1.80 dBFS` | `92.9 %` | `0.0 %` | `406.5 Hz` | — | `175dec6d9cb1` |
| 68 | [F09_Music_BossTheme_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Music_BossTheme_Loop_Retenu.wav) | F09 | 2 | `6.0000 s` | `-1.80 dBFS` | `68.2 %` | `0.0 %` | `375.1 Hz` | `0.00000` | `ec13422fc820` |
| 69 | [F09_Music_GardenChill_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Music_GardenChill_Loop_Retenu.wav) | F09 | 2 | `8.0000 s` | `-1.80 dBFS` | `89.8 %` | `0.1 %` | `592.8 Hz` | `0.00000` | `37ad3595b001` |
| 70 | [F09_Music_WaveTension_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Music_WaveTension_Loop_Retenu.wav) | F09 | 2 | `6.0000 s` | `-1.80 dBFS` | `82.4 %` | `0.3 %` | `490.5 Hz` | `0.00000` | `b9de6020bf05` |
| 71 | [F09_Wave_Start_Cleared_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Wave_Start_Cleared_Retenu.wav) | F09 | 2 | `1.6500 s` | `-1.80 dBFS` | `90.4 %` | `0.3 %` | `625.8 Hz` | — | `7816eced4c1b` |
| 72 | [F10_Aero_Crystal_Harmonic_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_Crystal_Harmonic_R1_Rejete.wav) | F10 | 2 | `0.7500 s` | `-1.80 dBFS` | **`0.0 %`** | **`67.6 %`** | `4821.7 Hz` | — | `2dcad325a139` |
| 73 | [F10_Aero_Crystal_Harmonic_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_Crystal_Harmonic_R2_Retenu.wav) | F10 | 2 | `0.8500 s` | `-1.80 dBFS` | `100.0 %` | `0.0 %` | `832.2 Hz` | — | `67f36fa4c80d` |
| 74 | [F10_Aero_UI_Pop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_UI_Pop_Retenu.wav) | F10 | 2 | `0.1600 s` | `-1.80 dBFS` | `99.8 %` | `0.0 %` | `768.8 Hz` | — | `f25befee3612` |
| 75 | [F10_Aero_WaterDrop_Chime_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_WaterDrop_Chime_Retenu.wav) | F10 | 2 | `0.6400 s` | `-1.80 dBFS` | `99.9 %` | `0.1 %` | `852.8 Hz` | — | `2d1dd01211ea` |
| 76 | [F10_Amb_FrutigerAero_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Amb_FrutigerAero_Loop_Retenu.wav) | F10 | 2 | `6.0000 s` | `-1.80 dBFS` | `99.6 %` | `1.7 %` | `953.0 Hz` | `0.00000` | `57b634f52743` |
| 77 | [F10_Music_FrutigerAero_Loop_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Music_FrutigerAero_Loop_Retenu.wav) | F10 | 2 | `8.0000 s` | `-1.80 dBFS` | `92.2 %` | `0.0 %` | `620.9 Hz` | `0.00000` | `ec8224d31d9d` |
