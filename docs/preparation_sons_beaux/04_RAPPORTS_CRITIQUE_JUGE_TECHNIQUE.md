# 04 — Rapports Consolidés : Critique, Juge Beauté/Fun (Vetos R1 → R2), Technique & Coordinateur

> Ce rapport consolide les 4 rôles d'audit indépendants qui ont arbitré les propositions des **Agents A** (*Fidèle Brainrot Garden*) et **Agents B** (*Cartoon / Brainrot Exagéré*) sur les **10 familles** (`F01..F10`).

---

## 1. Rapport de l'Agent Critique (*Audit Zone par Zone*)

Chaque prototype a été noté sur **6 axes** (`Attaque`, `Corps`, `Queue`, `Identité Brainrot`, `Lisibilité mobile`, `Anti-fatigue`) :

- **Attaque (`0–80 ms`) :**
  - Les tirs de plantes et pilotes respectent désormais la phase d'anticipation (`0.055 s` pour `Shoot_Pea_V2_R2`, `0.065 s` visée optique pour `BambouSniper`, `0.075 s` mèche grésillante pour `BombaBrainrot`, `0.11 s` levée d'air pour `Boss_Stomp_R2`, `0.06 s` frémissement pour `Lab_Explode_R2`).
  - Les événements de récompense majeure (`UI_CapsuleRare_R2`) introduisent une micro-pause de `70 ms` avant l'éclosion afin de capter l'attention sans bloquer l'action.
- **Corps (`80–350 ms`) :**
  - Les textures synthétiques plates (`Shoot_Pea_V2_A`, `Mais_Popcorn_R1`, `HybridBirth_A`) ont été écartées au profit de timbres organiques (marimba, bois creux Karplus-Strong, formants vocaux non-verbaux, bulles FM).
  - La distinction entre impacts standards (`Impact_Hit_V2`), critiques (`Impact_Crit_V2` à tierce dorée) et armures (`Impact_ShieldBlock_V2` vs `Equip_MetalClang_B`) est audible les yeux fermés.
- **Queue (`> 350 ms`) :**
  - Aucune réverbération boueuse ni queue supérieure à `0.55 s` sur les tirs en rafale, garantissant le retour au calme strict `5 s` après la fin de vague (`CHARTE §3.12`).
- **Identité Brainrot & Humour :**
  - Les 7 pilotes (`DioneeCroqueuse` avec son burp punk, `MaisPopcorn` avec le 4e gros pop beurré + lunettes 3D, `ZombieBasique` avec sa langue pendante à `18 Hz` et son pop vinyle) ainsi que les 10 herbes (`TruffeRoi` en 2 actes, `DivaFleur` soprano, `RonflHerbe` bâillant) portent un véritable caractère comique sans mots copiés.

---

## 2. Rapport de l'Agent Juge Beauté/Fun — Tous les Vetos Round 1 → Refontes Round 2

L'Agent Juge disposait d'un **droit de VETO strict** contre tout son jugé fade (Niveau 1–2), agressif au casque (Niveau 5) ou incohérent avec le design du jeu. **14 vetos / recadrages** ont déclenché une refonte **Round 2 (`R2`)** ou une réorientation nette :

| # | Famille & Cible | Prototype R1 Vetoé | Motif Exact du VETO | Refonte Round 2 (`R2`) Validée | Preuve Mesurée (`Avant R1 → Après R2`) |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | **F01** `Shoot_Pea_V2` | [F01_Shoot_Pea_V2_A.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_A.wav) & `Shoot_Pea_V2_B_R1` | Agent A trop sec (« pew » générique interdit) ; Agent B R1 avec zing `2.25 kHz` trop vif à `0.65` en rafale. | [F01_Shoot_Pea_V2_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Shoot_Pea_V2_R2.wav) : pré-souffle `55 ms` + corps `620→185 Hz` + zing abaissé à `0.28`. | Durée `0.20→0.26 s`, `98.3 %` mid mobile, `0.4 %` dureté `2.5–5 kHz` |
| **2** | **F01** `Plant_Victory` | `Plant_Victory_R1` *(design B)* | Fanfare cuivrée `1.80 s` qui écrase et doublonne avec `Wave_Cleared`. | [F01_Plant_Victory_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F01_Plant_Victory_R2.wav) : `4` notes marimba légères + court « wouhou ! » végétal (`0.55 s`). | Durée `1.80→0.55 s`, `100.0 %` mid mobile, `0.1 %` dureté |
| **3** | **F02** `PimentTurbo` | [F02_Pilot_Piment_Turbo_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Piment_Turbo_R1_Veto.wav) | Moteur strident bloqué à `2.8 kHz`, intenable au casque quand `2+` piments accélèrent. | [F02_Pilot_Piment_Turbo_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Piment_Turbo_R2.wav) : moteur chaud `195→420 Hz` + 2 drapeaux damier + 2 pops d'échappement. | Dureté `2.5–5 kHz` : **`72.0 % → 0.6 %`**, centroïde `2809→614 Hz` |
| **4** | **F02** `MaisPopcorn` | [F02_Pilot_Mais_Popcorn_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R1_Veto.wav) | Rafale mécanique régulière `1.6 kHz` (machine à écrire synthétique). | [F02_Pilot_Mais_Popcorn_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Mais_Popcorn_R2.wav) : `3` pops irréguliers + `4e` gros pop beurré + glissando lunettes 3D. | Centroïde `1600→512 Hz`, rythme organique `0.48 s` |
| **5** | **F02** `LotusCristal` | `Pilot_Lotus_Laser_A` *(design A)* | Rayon laser générique continu (interdit explicite `NOTES-REFERENCES.md §2`). | [F02_Pilot_Lotus_Cristal_B.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F02_Pilot_Lotus_Cristal_B.wav) : cloche FM cristal (`1:2.76`) + goutte d'eau + halo `+20 %`. | `99.9 %` mid mobile, `0.9 %` dureté, zéro fatigue |
| **6** | **F03** `Boss_Stomp` | `Boss_Stomp_B_R1` *(design B)* | Infra-basse pure `55–80 Hz`, `< 12 %` dans `300 Hz–4 kHz` (inaudible sur smartphone). | [F03_Boss_Stomp_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F03_Boss_Stomp_R2.wav) : levée `0.11 s` + sub `240→82 Hz` + punch `680/1020 Hz` + queue pourpre `622 Hz`. | Mid mobile **`< 12 % → 61.8 %`**, `2.4 %` dureté |
| **7** | **F04** `ChocRacine` | [F04_Weed_ChocRacine_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R1_Veto.wav) | Buzz électrique `3.9 kHz` Q=4 douloureux au casque. | [F04_Weed_ChocRacine_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F04_Weed_ChocRacine_R2.wav) : zap chaud `1600→420 Hz` + cri trémolo `24 Hz` + étincelle ADN `1568 Hz`. | Dureté `2.5–5 kHz` : **`79.2 % → 0.3 %`**, mid mobile `53.8→99.8 %` |
| **8** | **F05** `UI_CapsuleRare` | [F05_CapsuleRare_R1_Veto.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R1_Veto.wav) | `3` notes directes sans pause dramatique ni sensation de pack rare. | [F05_CapsuleRare_R2.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F05_CapsuleRare_R2.wav) : micro-silence `70 ms` + spirale `5` notes + éclosion festive `0.88 s`. | Durée `0.45→0.88 s`, `99.2 %` mid mobile, `0.8 %` dureté |
| **9** | **F06** `Lab_Explode` | [F06_Lab_Explode_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R1_Rejete.wav) | Clang métallique industriel strident (`3.75 / 4.32 kHz`). | [F06_Lab_Explode_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_Explode_R2_Retenu.wav) : frémissement `60 ms` + pop pneumatique + éventail stéréo `6` notes. | Dureté `2.5–5 kHz` : **`79.8 % → 0.1 %`**, mid mobile `67.4→81.1 %` |
| **10** | **F06** `Lab_HybridBirth` | [F06_Lab_HybridBirth_A_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_HybridBirth_A_Rejete.wav) | Cloche unique plate (Niveau 1–2), indigne de la naissance d'un hybride. | [F06_Lab_HybridBirth_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F06_Lab_HybridBirth_R2_Retenu.wav) : spirale ADN `7` notes + bloom `130.8 Hz` + accord + gouttes cristal (`1.40 s`). | Durée `0.75→1.40 s`, richesse stéréo `7` notes, `0.1 %` dureté |
| **11** | **F07** `Juice_Activate` | [F07_Juice_Activate_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Activate_R1_Rejete.wav) | Sirène laser `2.8–3.7 kHz` + sub saturé `75 Hz` (Niveau 5 chaotique). | [F07_Juice_Activate_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Activate_R2_Retenu.wav) : pop bouteille jus + surge `D3→D4` + accord `D5-F#5-A5` + agrumes. | Mid mobile **`18.4 % → 69.5 %`**, dureté `12.2 % → 0.6 %` |
| **12** | **F07** `Juice_Loop4s` | [F07_Juice_Loop4s_A_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Loop4s_A_Rejete.wav) | Bourdonnement statique `220/440 Hz` quasi inaudible sur smartphone. | [F07_Juice_Loop4s_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F07_Juice_Loop4s_R2_Retenu.wav) : groove `16` pas à `4 Hz` + arpège `D4-F#4-A4-D5` + étincelles. | Mid mobile **`11.3 % → 70.9 %`**, `4.0000 s`, `loop_disc = 0.00000` |
| **13** | **F08** `UI_Error` | [F08_UI_Error_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Error_R1_Rejete.wav) | Buzzer carré punitif et agressif (`240 Hz + 3.1 kHz`). | [F08_UI_Error_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F08_UI_Error_R2_Retenu.wav) : double toc marimba feutré `G4 → Eb4` (`220–2200 Hz`). | Mid mobile **`38.4 % → 96.3 %`**, dureté **`28.3 % → 0.0 %`** |
| **14** | **F09** `Game_Over` & **F10** `Aero_Crystal` | [F09_Game_Over_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Game_Over_R1_Rejete.wav) & [F10_Aero_Crystal_Harmonic_R1_Rejete.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_Crystal_Harmonic_R1_Rejete.wav) | `Game_Over_R1` : trombone funèbre déprimant (contresens `GameOverUI`) ; `Crystal_R1` : verre strident `4.8 kHz` (`0.0 %` bande mobile). | [F09_Game_Over_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F09_Game_Over_R2_Retenu.wav) (`G4→E4→D4` puis `G4→C5+G5`) & [F10_Aero_Crystal_Harmonic_R2_Retenu.wav](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/prototypes_audio/F10_Aero_Crystal_Harmonic_R2_Retenu.wav) (`Cmaj9` soyeux). | `GameOver` mid **`12.1→86.0 %`** ; `Crystal` mid **`0.0→100.0 %`**, dureté **`67.6→0.0 %`** |

---

## 3. Rapport de l'Agent Technique (*Mobile, Casque, Courbes 3D, Pool & Boucles*)

1. **Double écoute Smartphone (`800×360`) vs Casque :**
   - Tous les sons retenus placent entre **`55.2 %` et `100.0 %`** de leur énergie spectrale dans la bande **`300 Hz–4 kHz`** (y compris le Boss grâce aux harmoniques `2x–4x` et un passe-haut `95 Hz`).
   - La zone critique **`2.5–5 kHz`** reste sous **`8.3 %`** sur les tirs/explosions (`<= 2.4 %` sur la quasi-totalité des sons UI/Labo/Musique), à l'exception volontaire d'un court accent brillant sur la bascule de couronne de `TruffeRoi` (`11.8 %` sur un événement `0.8 %` rare).
   - La réallocation de crête est strictement normalisée entre **`-2.20` et `-1.40 dBFS`** (`0` sample écrêté sur `77/77`).
2. **Isolation 3D & Budget 20 Joueurs (`MAX_3D_VOICES = 24`, `MAX_2D_UI_VOICES = 8`) :**
   - `F01..F05` et `F07` sont strictement **Mono (`1` ch)** pour un positionnement 3D fiable via `AudioEmitter` + courbes `Plot60` (`0.0` à `58` st / hard cull `62` st) et `Boss80` (`0.0` à `76` st / hard cull `78` st).
   - Les sons d'ornement (`Impact_*` élémentaires, `Bomb_Fuse`, `Zombie_Move_Step`, `Weed_Idle_Whisper`, `Orb_Magnet`, `Reward_NumberPop`) restent en **`priority = 1`** pour être écartés automatiquement dès `activePoolCount >= 18`.
   - En mode **Qualité `Léger`**, `AudioManager_PropositionHooks.ShouldPlayDecorativeAudio` coupe `Zombie_Move_Step` et `Weed_Idle_Whisper` et atténue l'ambiance calme (`×0.65`) tout en conservant `Amb_Danger_Layer` (critique gameplay).
3. **Sécurité de la boucle Coup de Jus `4.000 s` (`SOURCES.md #44`) :**
   - `F07_Juice_Loop4s_R2_Retenu.wav` boucle exactement sur `4.0000 s` (`176 400` samples) avec discontinuité `0.00000`.
   - Côté code (`AudioManager_PropositionHooks.luau` + `VFXManager_PropositionJuiceAudio.luau`), chaque boucle est isolée par `Trove` + compteur monotone `generation` + écoute de `plantModel.AncestryChanged` + coupure globale sur `OnWaveCleared` et `OnGameOverOpened`.
4. **Ducking dynamique & Musique par couches :**
   - `StepDynamicDucking` lisse le multiplicateur musical entre `0.40` (`-8.0 dB` sous `GameOverUI`, jamais silence mort) et `0.66` (`-3.5 dB` sous `Lab_HybridBirth`), avec attaque rapide (`4.5`) et relâchement doux (`1.8`).

---

## 4. Arbitrage Final du Coordinateur

- **Principe directeur appliqué :** ne jamais choisir par facilité ni empiler deux couches redondantes. Ainsi, `Agent A` a remporté les sons nécessitant retenue et propreté (`Impact_ShieldBlock`, `Plant_Death`, `Zombie_Spawn`, `Zombie_Move_Step`, `Orb_Magnet`, `RonflHerbe`, `Lab_Open`, `Lab_Error`, `UI_Tab/Click/Close/Sell/Notify`), `Agent B` a remporté les signatures expressives Niveau 4 (`Bomba`, `Champi`, `Crit`, `5` pilotes, `Herbes` comiques, `Orb/Organ`, `Lab_Graft`, `WaveTension`, `BossTheme`), et **`11` synthèses dédiées ont été refaites en Round 2** dès qu'un défaut de lisibilité mobile ou de fatigue casque apparaissait.
