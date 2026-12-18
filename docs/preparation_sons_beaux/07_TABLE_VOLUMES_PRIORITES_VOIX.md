# 07 — Matrice Maîtresse : Volumes, Priorités, Voix, Bus & Ducking (`144` Clés)

> **Parité stricte `100 %` :** Ce tableau recense **l'intégralité des `144` clés sonores retenues** dans [familles/F01..F10](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/familles/F01_Plantes.md) et [AudioConfig_PropositionRefonte.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/propositions_code_non_appliquees/AudioConfig_PropositionRefonte.luau) (clés principales + alias rétrocompatibles).

---

## 1. Architecture des Bus, Pools & Courbes d'Atténuation

| Bus Audio | Pool / Limite Voix | Rôle & Plage de Gain | Comportement Qualité `Léger` & Mobile |
| :--- | :---: | :--- | :--- |
| **`3D`** | `MAX_3D_VOICES = 24` | Tirs, impacts, capacités, zombies, herbes, Coup de Jus `4 s` | Culling dur `> 62` st (`Plot60`) / `> 78` st (`Boss80`). Si `activePoolCount >= 18`, priorité `<= 2` freinée ; `Zombie_Move_Step` & `Weed_Idle_Whisper` coupés en `Léger`. |
| **`Ambient3D`** | `2` couches fondu `0.8 s` | Ambiances Hub, Parcelles, WeedZone, Cimetière, Danger, Frutiger Aero | Courbe `AmbientZone` (`0.0` à `65` st, hard cull `72` st). En `Léger` : tapis calmes réduits à `×0.65`, mais `Amb_Danger_Layer` **conservé**. |
| **`UI`** | `MAX_2D_UI_VOICES = 8` | Navigation UI, Labo ADN 3D, Capsule Rare, Rebirth, Aero UI | `uiVolume = 0.80` par défaut (`SettingsUI.luau`). Priorité `4` protégée contre tout vol de voix. |
| **`SFX`** | Partagé pool `2D` (`8` voix) | Alertes 2D (`Boss_Arrival`, `Wave_Start/Cleared`, `House_Hit`, `Game_Over`, `Juice_GaugeFull`, `Orb/Organ_Collect`) | `sfxVolume = 0.80`. Orbes strictement filtrés `isOwner == true` (combo `+0.035`, cap `1.38`). |
| **`Music`** | `2` slots crossfade `0.8 s` | `Music_GardenChill_V2`, `Music_WaveTension`, `Music_BossTheme`, `Music_FrutigerAero_Loop` | `musicVolume = 0.50`. Jamais coupée brutalement : ducking automatique lissé (`StepDynamicDucking`). |

### Courbes d'Atténuation (`AudioConfig.AttenuationCurves`)
| Courbe | Distance `0` | Paliers Intermédiaires | Zéro Absolu (`0.0`) | Hard Cull Client (`AudioManager`) |
| :--- | :---: | :--- | :---: | :---: |
| **`Plot60`** *(parcelles espacées de `60` st)* | `1.00` | `14 st: 0.85` • `28 st: 0.45` • `44 st: 0.14` • `54 st: 0.03` | **`58 st`** | **`> 62 st`** |
| **`AmbientZone`** | `1.00` | `20 st: 0.75` • `45 st: 0.30` | **`65 st`** | **`> 72 st`** |
| **`Boss80`** | `1.00` | `20 st: 0.88` • `45 st: 0.55` • `65 st: 0.22` | **`76 st`** | **`> 78 st`** |

---

## 2. Règles de Ducking Musical & Équilibre Mobile vs Casque

| Contexte Déclencheur | Facteur Linéaire | Atténuation (`dB`) | Durée | Note Mobile (`800×360`) vs Casque |
| :--- | :---: | :---: | :---: | :--- |
| **`Boss`** (`Boss_Arrival` / `Stomp` / `Death`) | `0.50` | **`-6.0 dB`** | `1.80 s` | Laisse passer les harmoniques `2x–4x` du Boss sur haut-parleur mobile sans écraser au casque. |
| **`Capsule`** (`UI_CapsuleRare_V2`) | `0.50` | **`-6.0 dB`** | `0.90 s` | Dégage le micro-silence `70 ms` avant l'éclosion scintillante. |
| **`Wave`** (`Wave_Start_V2`, `House_Hit_V2`) | `0.60` | **`-4.5 dB`** | `1.00 s` | Garantit la perception immédiate des alertes de vague/maison. |
| **`Reward`** (`Wave_Cleared_V2`, `Plant_Victory`) | `0.63` | **`-4.0 dB`** | `1.00 s` | Met en valeur le jingle de victoire et la pluie d'orbes. |
| **`Labo`** (`Lab_HybridBirth`, `Lab_SynergyReveal`) | `0.66` | **`-3.5 dB`** | `1.20 s` | Permet à la spirale ADN `7` notes de briller même si une vague est active. |
| **`GameOver`** (`GameOverUI` ouvert) | `0.40` | **`-8.0 dB`** | Maintenu jusqu'à `RetryWave` | Évite le silence mort dépressif (`SOURCES.md #37`) tout en laissant le motif optimiste devant. |

---

## 3. Matrice Complète des `144` Clés Sonores Retenues

| # | SoundKey | Famille & Statut | Bus | Catégorie | Prio | Vol | Pitch | Jitter | MinInt (s) | MaxVoix | Courbe | Loop | Repli | Prototype `.wav` |
| :-: | :--- | :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| 1 | `Shoot_Pea_V2` | F01_Plantes (Principale) | `3D` | `tir` | `2` | `0.58` | `0.94–1.08` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 2 | `Shoot_Pea` | F01_Plantes (Alias) | `3D` | `tir` | `2` | `0.58` | `0.94–1.08` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 3 | `Shoot_DoubleSnap_V2` | F01_Plantes (Principale) | `3D` | `tir` | `2` | `0.60` | `0.95–1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 4 | `Shoot_DoubleSnap` | F01_Plantes (Alias) | `3D` | `tir` | `2` | `0.60` | `0.95–1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 5 | `Shoot_AcidBubble_V2` | F01_Plantes (Principale) | `3D` | `tir` | `2` | `0.60` | `0.92–1.10` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Champi_Acid_B.wav` |
| 6 | `Shoot_AcidBubble` | F01_Plantes (Alias) | `3D` | `tir` | `2` | `0.60` | `0.92–1.10` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Champi_Acid_B.wav` |
| 7 | `Shoot_ThrowWhoosh_V2` | F01_Plantes (Principale) | `3D` | `tir` | `2` | `0.62` | `0.93–1.07` | `0.06` | `0.070` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 8 | `Shoot_ThrowWhoosh` | F01_Plantes (Alias) | `3D` | `tir` | `2` | `0.62` | `0.93–1.07` | `0.06` | `0.070` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 9 | `Bomb_Fuse_V2` | F01_Plantes (Principale) | `3D` | `capacite_speciale` | `1` | `0.48` | `0.95–1.08` | `0.05` | `0.120` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 10 | `Bomb_Fuse` | F01_Plantes (Alias) | `3D` | `capacite_speciale` | `1` | `0.48` | `0.95–1.08` | `0.05` | `0.120` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 11 | `Bomb_Explode_V2` | F01_Plantes (Principale) | `3D` | `impact` | `3` | `0.80` | `0.90–1.08` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 12 | `Bomb_Explode` | F01_Plantes (Alias) | `3D` | `impact` | `3` | `0.80` | `0.90–1.08` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 13 | `Impact_Hit_V2` | F01_Plantes (Principale) | `3D` | `impact` | `2` | `0.54` | `0.90–1.14` | `0.06` | `0.050` | `4` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 14 | `Impact_Hit` | F01_Plantes (Alias) | `3D` | `impact` | `2` | `0.54` | `0.90–1.14` | `0.06` | `0.050` | `4` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Pea_V2_R2.wav` |
| 15 | `Impact_Crit_V2` | F01_Plantes (Principale) | `3D` | `impact` | `3` | `0.74` | `0.96–1.10` | `0.05` | `0.055` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Crit_B.wav` |
| 16 | `Impact_Crit` | F01_Plantes (Alias) | `3D` | `impact` | `3` | `0.74` | `0.96–1.10` | `0.05` | `0.055` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Crit_B.wav` |
| 17 | `Impact_ShieldBlock_V2` | F01_Plantes (Principale) | `3D` | `impact` | `2` | `0.65` | `0.92–1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Shield_A.wav` |
| 18 | `Impact_ShieldBlock` | F01_Plantes (Alias) | `3D` | `impact` | `2` | `0.65` | `0.92–1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Shield_A.wav` |
| 19 | `Impact_Fire_V2` | F01_Plantes (Principale) | `3D` | `impact` | `1` | `0.44` | `0.92–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 20 | `Impact_Fire` | F01_Plantes (Alias) | `3D` | `impact` | `1` | `0.44` | `0.92–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Bomba_Lob_B.wav` |
| 21 | `Impact_Ice_V2` | F01_Plantes (Principale) | `3D` | `impact` | `1` | `0.44` | `0.94–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F02_Pilot_Lotus_Cristal_B.wav` |
| 22 | `Impact_Ice` | F01_Plantes (Alias) | `3D` | `impact` | `1` | `0.44` | `0.94–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F02_Pilot_Lotus_Cristal_B.wav` |
| 23 | `Impact_Acid_V2` | F01_Plantes (Principale) | `3D` | `impact` | `1` | `0.46` | `0.92–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Champi_Acid_B.wav` |
| 24 | `Impact_Acid` | F01_Plantes (Alias) | `3D` | `impact` | `1` | `0.46` | `0.92–1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Shoot_Champi_Acid_B.wav` |
| 25 | `Impact_Brainrot_V2` | F01_Plantes (Principale) | `3D` | `impact` | `1` | `0.46` | `0.94–1.12` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Crit_B.wav` |
| 26 | `Impact_Brainrot` | F01_Plantes (Alias) | `3D` | `impact` | `1` | `0.46` | `0.94–1.12` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Crit_B.wav` |
| 27 | `Plant_TankFlex_V2` | F01_Plantes (Principale) | `3D` | `capacite_speciale` | `2` | `0.62` | `0.92–1.06` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Plant_TankFlex_B.wav` |
| 28 | `Plant_TankFlex` | F01_Plantes (Alias) | `3D` | `capacite_speciale` | `2` | `0.62` | `0.92–1.06` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F01_Plant_TankFlex_B.wav` |
| 29 | `Shoot_Sun_V2` | F01_Plantes (Principale) | `3D` | `recompense` | `2` | `0.56` | `0.96–1.06` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Orb_Collect_V2` | `F05_Orb_Collect_B.wav` |
| 30 | `Shoot_Sun` | F01_Plantes (Alias) | `3D` | `recompense` | `2` | `0.56` | `0.96–1.06` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Orb_Collect_V2` | `F05_Orb_Collect_B.wav` |
| 31 | `Plant_Bitten` | F01_Plantes (Principale) | `3D` | `degats` | `2` | `0.56` | `0.92–1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Zombie_Bite_V2` | `F01_Plant_Death_A.wav` |
| 32 | `Plant_Death_V2` | F01_Plantes (Principale) | `3D` | `mort` | `3` | `0.72` | `0.92–1.06` | `0.04` | `0.090` | `2` | `Plot60` | `false` | `Plant_Death_V2` | `F01_Plant_Death_A.wav` |
| 33 | `Plant_Death` | F01_Plantes (Alias) | `3D` | `mort` | `3` | `0.72` | `0.92–1.06` | `0.04` | `0.090` | `2` | `Plot60` | `false` | `Plant_Death_V2` | `F01_Plant_Death_A.wav` |
| 34 | `Plant_Victory` | F01_Plantes (Principale) | `3D` | `recompense` | `3` | `0.64` | `0.96–1.05` | `0.03` | `1.200` | `1` | `Plot60` | `false` | `Orb_Collect_V2` | `F01_Plant_Victory_R2.wav` |
| 35 | `Pilot_Rafflesia_Toxic` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `2` | `0.66` | `0.93–1.06` | `0.04` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Rafflesia_Toxic_B.wav` |
| 36 | `Shoot_RafflesiaToxique` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `2` | `0.66` | `0.93–1.06` | `0.04` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Rafflesia_Toxic_B.wav` |
| 37 | `Pilot_Piment_Turbo` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `2` | `0.58` | `0.94–1.12` | `0.05` | `0.180` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Piment_Turbo_R2.wav` |
| 38 | `Shoot_PimentTurbo` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `2` | `0.58` | `0.94–1.12` | `0.05` | `0.180` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Piment_Turbo_R2.wav` |
| 39 | `Pilot_Bambou_Sniper` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `3` | `0.66` | `0.95–1.05` | `0.04` | `0.180` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Bambou_Sniper_B.wav` |
| 40 | `Shoot_BambouSniper` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `3` | `0.66` | `0.95–1.05` | `0.04` | `0.180` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Bambou_Sniper_B.wav` |
| 41 | `Pilot_Dionee_Chomp` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `3` | `0.68` | `0.93–1.07` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Dionee_Chomp_B.wav` |
| 42 | `Shoot_DioneeCroqueuse` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `3` | `0.68` | `0.93–1.07` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Dionee_Chomp_B.wav` |
| 43 | `Pilot_Mais_Popcorn` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `2` | `0.66` | `0.94–1.08` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Mais_Popcorn_R2.wav` |
| 44 | `Shoot_MaisPopcorn` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `2` | `0.66` | `0.94–1.08` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Mais_Popcorn_R2.wav` |
| 45 | `Pilot_Lotus_Cristal` | F02_Pilotes_7 (Principale) | `3D` | `tir` | `2` | `0.64` | `0.95–1.07` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Lotus_Cristal_B.wav` |
| 46 | `Shoot_LotusCristal` | F02_Pilotes_7 (Alias) | `3D` | `tir` | `2` | `0.64` | `0.95–1.07` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_Lotus_Cristal_B.wav` |
| 47 | `Pilot_ZombieBasique_Groan` | F02_Pilotes_7 (Principale) | `3D` | `apparition` | `2` | `0.54` | `0.90–1.12` | `0.06` | `1.400` | `2` | `Plot60` | `false` | `Zombie_Spawn_V2` | `F02_Pilot_ZombieBasique_Groan_B.wav` |
| 48 | `Pilot_ZombieBasique_DeathPop` | F02_Pilotes_7 (Principale) | `3D` | `mort` | `3` | `0.68` | `0.90–1.12` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `Zombie_Death_V2` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` |
| 49 | `Zombie_Spawn_V2` | F03_Zombies (Principale) | `3D` | `apparition` | `2` | `0.52` | `0.90–1.12` | `0.06` | `1.600` | `2` | `Plot60` | `false` | `Zombie_Spawn_V2` | `F03_Zombie_Spawn_A.wav` |
| 50 | `Zombie_Spawn` | F03_Zombies (Alias) | `3D` | `apparition` | `2` | `0.52` | `0.90–1.12` | `0.06` | `1.600` | `2` | `Plot60` | `false` | `Zombie_Spawn_V2` | `F03_Zombie_Spawn_A.wav` |
| 51 | `Zombie_Move_Step` | F03_Zombies (Principale) | `3D` | `apparition` | `1` | `0.34` | `0.88–1.15` | `0.08` | `0.280` | `2` | `Plot60` | `false` | `Zombie_Spawn_V2` | `F02_Pilot_ZombieBasique_Groan_B.wav` |
| 52 | `Zombie_Bite_V2` | F03_Zombies (Principale) | `3D` | `degats` | `2` | `0.60` | `0.90–1.12` | `0.06` | `0.080` | `3` | `Plot60` | `false` | `Zombie_Bite_V2` | `F03_Zombie_Bite_B.wav` |
| 53 | `Zombie_Bite` | F03_Zombies (Alias) | `3D` | `degats` | `2` | `0.60` | `0.90–1.12` | `0.06` | `0.080` | `3` | `Plot60` | `false` | `Zombie_Bite_V2` | `F03_Zombie_Bite_B.wav` |
| 54 | `Zombie_Death_V2` | F03_Zombies (Principale) | `3D` | `mort` | `3` | `0.68` | `0.90–1.12` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `Zombie_Death_V2` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` |
| 55 | `Zombie_Death` | F03_Zombies (Alias) | `3D` | `mort` | `3` | `0.68` | `0.90–1.12` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `Zombie_Death_V2` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` |
| 56 | `Boss_Arrival_V2` | F03_Zombies (Principale) | `SFX` | `apparition` | `4` | `0.82` | `0.98–1.02` | `0.02` | `0.800` | `1` | `Boss80` | `false` | `Zombie_Spawn_V2` | `F03_Boss_Arrival_B.wav` |
| 57 | `Boss_Arrival` | F03_Zombies (Alias) | `SFX` | `apparition` | `4` | `0.82` | `0.98–1.02` | `0.02` | `0.800` | `1` | `Boss80` | `false` | `Zombie_Spawn_V2` | `F03_Boss_Arrival_B.wav` |
| 58 | `Boss_Stomp_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `4` | `0.86` | `0.94–1.04` | `0.04` | `0.450` | `2` | `Boss80` | `false` | `Boss_Stomp_V2` | `F03_Boss_Stomp_R2.wav` |
| 59 | `Boss_Stomp` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `4` | `0.86` | `0.94–1.04` | `0.04` | `0.450` | `2` | `Boss80` | `false` | `Boss_Stomp_V2` | `F03_Boss_Stomp_R2.wav` |
| 60 | `Boss_Stun_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `4` | `0.78` | `0.96–1.06` | `0.04` | `0.350` | `2` | `Boss80` | `false` | `Boss_Stomp_V2` | `F03_Boss_Stomp_R2.wav` |
| 61 | `Boss_Stun` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `4` | `0.78` | `0.96–1.06` | `0.04` | `0.350` | `2` | `Boss80` | `false` | `Boss_Stomp_V2` | `F03_Boss_Stomp_R2.wav` |
| 62 | `Boss_Attack_V2` | F03_Zombies (Principale) | `3D` | `degats` | `4` | `0.78` | `0.93–1.05` | `0.04` | `0.250` | `2` | `Boss80` | `false` | `Zombie_Bite_V2` | `F03_Boss_Arrival_B.wav` |
| 63 | `Boss_Attack` | F03_Zombies (Alias) | `3D` | `degats` | `4` | `0.78` | `0.93–1.05` | `0.04` | `0.250` | `2` | `Boss80` | `false` | `Zombie_Bite_V2` | `F03_Boss_Arrival_B.wav` |
| 64 | `Boss_Death_V2` | F03_Zombies (Principale) | `3D` | `mort` | `4` | `0.88` | `0.96–1.02` | `0.02` | `0.500` | `1` | `Boss80` | `false` | `Zombie_Death_V2` | `F03_Boss_Stomp_R2.wav` |
| 65 | `Boss_Death` | F03_Zombies (Alias) | `3D` | `mort` | `4` | `0.88` | `0.96–1.02` | `0.02` | `0.500` | `1` | `Boss80` | `false` | `Zombie_Death_V2` | `F03_Boss_Stomp_R2.wav` |
| 66 | `Zombie_TitanChantierSlam_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `4` | `0.80` | `0.92–1.04` | `0.04` | `0.300` | `2` | `Boss80` | `false` | `Shoot_Pea_V2` | `F03_Titan_DrillSlam_B.wav` |
| 67 | `Zombie_TitanChantierSlam` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `4` | `0.80` | `0.92–1.04` | `0.04` | `0.300` | `2` | `Boss80` | `false` | `Shoot_Pea_V2` | `F03_Titan_DrillSlam_B.wav` |
| 68 | `Boss_TitanChantier_Warning` | F03_Zombies (Principale) | `SFX` | `apparition` | `4` | `0.78` | `0.97–1.03` | `0.02` | `0.800` | `1` | `Boss80` | `false` | `Zombie_Spawn_V2` | `F03_Titan_DrillSlam_B.wav` |
| 69 | `Zombie_ChefMetalClang_V2` | F03_Zombies (Principale) | `3D` | `impact` | `2` | `0.66` | `0.92–1.10` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F03_Equip_MetalClang_B.wav` |
| 70 | `Zombie_ChefMetalClang` | F03_Zombies (Alias) | `3D` | `impact` | `2` | `0.66` | `0.92–1.10` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F03_Equip_MetalClang_B.wav` |
| 71 | `Zombie_BelierCharge_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `3` | `0.72` | `0.93–1.06` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F03_Equip_MetalClang_B.wav` |
| 72 | `Zombie_BelierCharge` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `3` | `0.72` | `0.93–1.06` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F03_Equip_MetalClang_B.wav` |
| 73 | `Zombie_MiroirSparkle_V2` | F03_Zombies (Principale) | `3D` | `impact` | `2` | `0.66` | `0.96–1.08` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Shield_A.wav` |
| 74 | `Zombie_MiroirSparkle` | F03_Zombies (Alias) | `3D` | `impact` | `2` | `0.66` | `0.96–1.08` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Impact_Hit_V2` | `F01_Impact_Shield_A.wav` |
| 75 | `Zombie_RucheBuzz_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `2` | `0.66` | `0.94–1.08` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F03_Zombie_RucheBuzz_B.wav` |
| 76 | `Zombie_RucheBuzz` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `2` | `0.66` | `0.94–1.08` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F03_Zombie_RucheBuzz_B.wav` |
| 77 | `Zombie_GigognePop_V2` | F03_Zombies (Principale) | `3D` | `capacite_speciale` | `3` | `0.72` | `0.94–1.08` | `0.04` | `0.200` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` |
| 78 | `Zombie_GigognePop` | F03_Zombies (Alias) | `3D` | `capacite_speciale` | `3` | `0.72` | `0.94–1.08` | `0.04` | `0.200` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` |
| 79 | `Weed_Idle_Whisper` | F04_Herbes_Criardes (Principale) | `3D` | `ambiance` | `1` | `0.22` | `0.94–1.10` | `0.05` | `1.800` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F04_Weed_RonflHerbe_A.wav` |
| 80 | `Weed_Panic_Approach` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `2` | `0.48` | `0.95–1.12` | `0.05` | `0.900` | `2` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Paniquille_B.wav` |
| 81 | `Weed_Pull_V2` | F04_Herbes_Criardes (Principale) | `3D` | `arrachage` | `3` | `0.72` | `0.94–1.10` | `0.05` | `0.080` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Pull_B.wav` |
| 82 | `Weed_Pull` | F04_Herbes_Criardes (Alias) | `3D` | `arrachage` | `3` | `0.72` | `0.94–1.10` | `0.05` | `0.080` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Pull_B.wav` |
| 83 | `Weed_PaniquilleScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.76` | `0.96–1.14` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Paniquille_B.wav` |
| 84 | `Weed_PitiePousseScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.74` | `0.95–1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Paniquille_B.wav` |
| 85 | `Weed_RonflHerbeScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.74` | `0.90–1.05` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_RonflHerbe_A.wav` |
| 86 | `Weed_RougiPousseScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.74` | `0.96–1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Paniquille_B.wav` |
| 87 | `Weed_RigolHerbeScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.74` | `0.96–1.14` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Paniquille_B.wav` |
| 88 | `Weed_RonceRageScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.76` | `0.92–1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Crampon_50PctSnap_B.wav` |
| 89 | `Weed_CramponPousseScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.76` | `0.92–1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Crampon_50PctSnap_B.wav` |
| 90 | `Weed_ChocRacineScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.78` | `0.95–1.12` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_ChocRacine_R2.wav` |
| 91 | `Weed_DivaFleurScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `3` | `0.80` | `0.95–1.10` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_DivaFleur_B.wav` |
| 92 | `Weed_TruffeRoiScream_V2` | F04_Herbes_Criardes (Principale) | `3D` | `cri` | `4` | `0.84` | `0.90–1.05` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_TruffeRoi_B.wav` |
| 93 | `Weed_Reward_Drop` | F04_Herbes_Criardes (Principale) | `SFX` | `recompense` | `3` | `0.66` | `0.97–1.06` | `0.03` | `0.100` | `3` | `2D` | `false` | `Orb_Collect_V2` | `F05_Orb_Collect_B.wav` |
| 94 | `Weed_Vanish_Poof` | F04_Herbes_Criardes (Principale) | `3D` | `arrachage` | `2` | `0.54` | `0.94–1.10` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `Weed_Pull_V2` | `F04_Weed_Pull_B.wav` |
| 95 | `Orb_Collect_V2` | F05_Recompenses (Principale) | `SFX` | `recompense` | `3` | `0.66` | `0.98–1.04` | `0.04` | `0.040` | `4` | `2D` | `false` | `Orb_Collect_V2` | `F05_Orb_Collect_B.wav` |
| 96 | `Orb_Collect` | F05_Recompenses (Alias) | `SFX` | `recompense` | `3` | `0.66` | `0.98–1.04` | `0.04` | `0.040` | `4` | `2D` | `false` | `Orb_Collect_V2` | `F05_Orb_Collect_B.wav` |
| 97 | `Organ_Collect_V2` | F05_Recompenses (Principale) | `SFX` | `recompense` | `3` | `0.74` | `0.96–1.06` | `0.04` | `0.060` | `3` | `2D` | `false` | `Orb_Collect_V2` | `F05_Organ_Collect_B.wav` |
| 98 | `Organ_Collect` | F05_Recompenses (Alias) | `SFX` | `recompense` | `3` | `0.74` | `0.96–1.06` | `0.04` | `0.060` | `3` | `2D` | `false` | `Orb_Collect_V2` | `F05_Organ_Collect_B.wav` |
| 99 | `Orb_Magnet_V2` | F05_Recompenses (Principale) | `3D` | `capacite_speciale` | `1` | `0.42` | `0.95–1.08` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F05_Orb_Magnet_A.wav` |
| 100 | `Orb_Magnet` | F05_Recompenses (Alias) | `3D` | `capacite_speciale` | `1` | `0.42` | `0.95–1.08` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `Shoot_Pea_V2` | `F05_Orb_Magnet_A.wav` |
| 101 | `UI_CapsuleRare_V2` | F05_Recompenses (Principale) | `UI` | `recompense` | `4` | `0.80` | `0.99–1.03` | `0.02` | `0.250` | `2` | `2D` | `false` | `UI_Click` | `F05_CapsuleRare_R2.wav` |
| 102 | `UI_CapsuleRare` | F05_Recompenses (Alias) | `UI` | `recompense` | `4` | `0.80` | `0.99–1.03` | `0.02` | `0.250` | `2` | `2D` | `false` | `UI_Click` | `F05_CapsuleRare_R2.wav` |
| 103 | `Reward_NumberPop` | F05_Recompenses (Principale) | `UI` | `recompense` | `1` | `0.36` | `0.96–1.12` | `0.04` | `0.120` | `2` | `2D` | `false` | `UI_Click` | `F05_Orb_Collect_B.wav` |
| 104 | `Lab_Open` | F06_Labo (Principale) | `UI` | `apparition` | `4` | `0.64` | `0.98–1.03` | `0.02` | `0.120` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Open_Retenu.wav` |
| 105 | `Lab_Explode` | F06_Labo (Principale) | `UI` | `capacite_speciale` | `4` | `0.72` | `0.97–1.04` | `0.03` | `0.120` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Explode_R2_Retenu.wav` |
| 106 | `Lab_SelectOrgan` | F06_Labo (Principale) | `UI` | `capacite_speciale` | `4` | `0.58` | `1.04–1.14` | `0.03` | `0.050` | `3` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_SelectOrgan_Retenu.wav` |
| 107 | `Lab_OldOrganOut` | F06_Labo (Principale) | `UI` | `arrachage` | `4` | `0.66` | `0.97–1.03` | `0.02` | `0.080` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Graft_Sequence_Retenu.wav` |
| 108 | `Lab_NewOrganIn` | F06_Labo (Principale) | `UI` | `apparition` | `4` | `0.72` | `0.98–1.04` | `0.02` | `0.080` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Graft_Sequence_Retenu.wav` |
| 109 | `Lab_Reassemble` | F06_Labo (Principale) | `UI` | `capacite_speciale` | `4` | `0.74` | `0.98–1.03` | `0.02` | `0.120` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Graft_Sequence_Retenu.wav` |
| 110 | `Lab_GraftSuccess` | F06_Labo (Principale) | `UI` | `recompense` | `4` | `0.76` | `1.00–1.05` | `0.02` | `0.150` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_Graft_Sequence_Retenu.wav` |
| 111 | `Lab_HybridBirth` | F06_Labo (Principale) | `UI` | `recompense` | `4` | `0.80` | `0.99–1.02` | `0.02` | `0.250` | `1` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_HybridBirth_R2_Retenu.wav` |
| 112 | `Lab_SynergyReveal` | F06_Labo (Principale) | `UI` | `recompense` | `4` | `0.78` | `1.00–1.05` | `0.02` | `0.180` | `2` | `2D` | `false` | `Lab_SelectOrgan` | `F06_Lab_HybridBirth_R2_Retenu.wav` |
| 113 | `Lab_Error` | F06_Labo (Principale) | `UI` | `degats` | `4` | `0.60` | `0.96–1.02` | `0.02` | `0.120` | `2` | `2D` | `false` | `UI_Error` | `F06_Lab_Error_Soft_Retenu.wav` |
| 114 | `Juice_GaugeFull` | F07_Coup_De_Jus_4s (Principale) | `SFX` | `recompense` | `4` | `0.72` | `0.99–1.03` | `0.02` | `1.500` | `1` | `2D` | `false` | `Orb_Collect_V2` | `F07_Juice_GaugeFull_Retenu.wav` |
| 115 | `Juice_Activate` | F07_Coup_De_Jus_4s (Principale) | `3D` | `capacite_speciale` | `4` | `0.78` | `0.97–1.05` | `0.03` | `0.250` | `2` | `Plot60` | `false` | `Juice_Activate` | `F07_Juice_Activate_R2_Retenu.wav` |
| 116 | `Juice_Loop4s` | F07_Coup_De_Jus_4s (Principale) | `3D` | `capacite_speciale` | `3` | `0.56` | `1.00–1.00` | `0.00` | `0.500` | `1` | `Plot60` | `true` | `Juice_Activate` | `F07_Juice_Loop4s_R2_Retenu.wav` |
| 117 | `Juice_End` | F07_Coup_De_Jus_4s (Principale) | `3D` | `capacite_speciale` | `3` | `0.62` | `0.97–1.03` | `0.02` | `0.250` | `2` | `Plot60` | `false` | `Juice_Activate` | `F07_Juice_End_Retenu.wav` |
| 118 | `UI_Tab` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.48` | `0.97–1.05` | `0.03` | `0.040` | `3` | `2D` | `false` | `UI_Click` | `F08_UI_Tab_Retenu.wav` |
| 119 | `UI_Click` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.54` | `0.96–1.06` | `0.03` | `0.035` | `4` | `2D` | `false` | `UI_Click` | `F08_UI_Click_Retenu.wav` |
| 120 | `UI_Close` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.50` | `0.97–1.02` | `0.02` | `0.060` | `2` | `2D` | `false` | `UI_Click` | `F08_UI_Close_Retenu.wav` |
| 121 | `UI_Buy` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.68` | `0.98–1.04` | `0.02` | `0.080` | `2` | `2D` | `false` | `UI_Click` | `F08_UI_Buy_Retenu.wav` |
| 122 | `UI_Sell` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.64` | `0.97–1.05` | `0.03` | `0.080` | `2` | `2D` | `false` | `UI_Click` | `F08_UI_Sell_Retenu.wav` |
| 123 | `UI_Error` | F08_UI (Principale) | `UI` | `degats` | `4` | `0.56` | `0.97–1.03` | `0.02` | `0.120` | `2` | `2D` | `false` | `UI_Error` | `F08_UI_Error_R2_Retenu.wav` |
| 124 | `UI_Notify_Soft` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.58` | `0.98–1.04` | `0.02` | `0.180` | `2` | `2D` | `false` | `UI_Click` | `F08_UI_Notify_Soft_Retenu.wav` |
| 125 | `UI_QuestDone` | F08_UI (Principale) | `UI` | `recompense` | `4` | `0.72` | `1.04–1.08` | `0.02` | `0.150` | `2` | `2D` | `false` | `UI_Click` | `F08_UI_Notify_Soft_Retenu.wav` |
| 126 | `Music_GardenChill_V2` | F09_Ambiance_Musique (Principale) | `Music` | `ambiance` | `4` | `0.34` | `1.00–1.00` | `0.00` | `1.000` | `2` | `2D` | `true` | `Music_GardenChill_V2` | `F09_Music_GardenChill_Loop_Retenu.wav` |
| 127 | `Music_WaveTension` | F09_Ambiance_Musique (Principale) | `Music` | `ambiance` | `4` | `0.38` | `1.00–1.00` | `0.00` | `1.000` | `2` | `2D` | `true` | `Music_GardenChill_V2` | `F09_Music_WaveTension_Loop_Retenu.wav` |
| 128 | `Music_BossTheme` | F09_Ambiance_Musique (Principale) | `Music` | `ambiance` | `4` | `0.42` | `1.00–1.00` | `0.00` | `1.000` | `2` | `2D` | `true` | `Music_GardenChill_V2` | `F09_Music_BossTheme_Loop_Retenu.wav` |
| 129 | `Amb_Hub_V2` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.22` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` |
| 130 | `Amb_Plot_V2` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.20` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` |
| 131 | `Amb_WeedZone_V2` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Amb_Garden_Hub_Loop_Retenu.wav` |
| 132 | `Amb_Danger_Layer` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.26` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Amb_Danger_Layer_Loop_Retenu.wav` |
| 133 | `Amb_Graveyard_V2` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Amb_Danger_Layer_Loop_Retenu.wav` |
| 134 | `Amb_Arena_V2` | F09_Ambiance_Musique (Principale) | `Ambient3D` | `ambiance` | `4` | `0.22` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F09_Music_BossTheme_Loop_Retenu.wav` |
| 135 | `Wave_Start_V2` | F09_Ambiance_Musique (Principale) | `SFX` | `apparition` | `4` | `0.74` | `0.98–1.03` | `0.02` | `0.600` | `1` | `2D` | `false` | `Zombie_Spawn_V2` | `F09_Wave_Start_Cleared_Retenu.wav` |
| 136 | `Wave_Cleared_V2` | F09_Ambiance_Musique (Principale) | `SFX` | `recompense` | `4` | `0.78` | `0.99–1.02` | `0.02` | `0.600` | `1` | `2D` | `false` | `Orb_Collect_V2` | `F09_Wave_Start_Cleared_Retenu.wav` |
| 137 | `Rebirth_Fanfare_V2` | F09_Ambiance_Musique (Principale) | `UI` | `recompense` | `4` | `0.82` | `0.99–1.01` | `0.01` | `1.000` | `1` | `2D` | `false` | `UI_Click` | `F09_Wave_Start_Cleared_Retenu.wav` |
| 138 | `House_Hit_V2` | F09_Ambiance_Musique (Principale) | `SFX` | `degats` | `4` | `0.80` | `0.96–1.04` | `0.03` | `0.250` | `2` | `2D` | `false` | `Zombie_Bite_V2` | `F09_House_Hit_V2_Retenu.wav` |
| 139 | `Game_Over_V2` | F09_Ambiance_Musique (Principale) | `SFX` | `mort` | `4` | `0.72` | `0.99–1.01` | `0.01` | `1.000` | `1` | `2D` | `false` | `Zombie_Death_V2` | `F09_Game_Over_R2_Retenu.wav` |
| 140 | `Aero_UI_Pop` | F10_Frutiger_Aero (Principale) | `UI` | `recompense` | `4` | `0.54` | `0.97–1.07` | `0.03` | `0.045` | `3` | `2D` | `false` | `UI_Click` | `F10_Aero_UI_Pop_Retenu.wav` |
| 141 | `Aero_WaterDrop_Chime` | F10_Frutiger_Aero (Principale) | `UI` | `capacite_speciale` | `4` | `0.66` | `0.98–1.05` | `0.02` | `0.140` | `2` | `2D` | `false` | `UI_Click` | `F10_Aero_WaterDrop_Chime_Retenu.wav` |
| 142 | `Aero_Crystal_Harmonic` | F10_Frutiger_Aero (Principale) | `UI` | `recompense` | `4` | `0.70` | `0.98–1.03` | `0.02` | `0.250` | `2` | `2D` | `false` | `UI_Click` | `F10_Aero_Crystal_Harmonic_R2_Retenu.wav` |
| 143 | `Amb_FrutigerAero_Loop` | F10_Frutiger_Aero (Principale) | `Ambient3D` | `ambiance` | `4` | `0.24` | `1.00–1.00` | `0.00` | `0.500` | `2` | `AmbientZone` | `true` | `Amb_Hub_V2` | `F10_Amb_FrutigerAero_Loop_Retenu.wav` |
| 144 | `Music_FrutigerAero_Loop` | F10_Frutiger_Aero (Principale) | `Music` | `ambiance` | `4` | `0.34` | `1.00–1.00` | `0.00` | `1.000` | `2` | `2D` | `true` | `Music_GardenChill_V2` | `F10_Music_FrutigerAero_Loop_Retenu.wav` |
