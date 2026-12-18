# 01 — Résumé Exécutif : Diagnostic Actuel vs Refonte Sonore Niveau 4

> **Périmètre :** Diagnostic complet basé sur les **7 copies exactes de référence** ([copies_reference/](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/)) et les **44 références Garden Warfare / BFN** ([SOURCES.md](file:///c:/Users/steve/Desktop/Roblox/PvZ-Garden-Warfare-references-sons-Brainrot-Garden/sons/SOURCES.md)).  
> **Cible officielle :** [CHARTE_JUICE_VFX_ANIMATIONS.md](file:///c:/Users/steve/Desktop/Roblox/docs/CHARTE_JUICE_VFX_ANIMATIONS.md) — **Niveau 4 « Abusé contrôlé » (Mode B)**.

---

## 1. Diagnostic Honnête de l'Existant (`v172` / Étape 34)

Le moteur audio actuel ([src_client_AudioManager.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_client_AudioManager.luau) et [src_shared_AudioConfig.luau](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_sons_beaux/copies_reference/src_shared_AudioConfig.luau)) possède déjà **une excellente base technique** :
- Pile Audio API Roblox 2026 propre (`AudioPlayer`, `Wire`, `AudioEmitter`, `AudioDeviceOutput`, `0` instance legacy `Sound`).
- Isolation inter-parcelles rigoureuse (`Plot60` tombe à `0.0` dès `58` studs, culling client `62 / 72 / 78` st).
- Pool borné (`MAX_3D_VOICES = 24`, `MAX_2D_UI_VOICES = 8`), priorités `1..4`, combo pitch croissant des orbes (`+0.035`, cap `1.38`).

En revanche, l'audit des assets et du routage révèle **7 lacunes sensorielles majeures** qui empêchent aujourd'hui le jeu d'atteindre le Niveau 4 :

| # | Lacune constatée dans le jeu actuel | Preuve exacte dans les sources lues | Impact joueur actuel | Correction apportée par la refonte |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Trou sonore sur le Coup de Jus `4 s`** | `VFXManager.luau:3430` appelle `AudioConfig.GetSound("Juice_Activate")` qui **n'existe pas** dans `AudioConfig.luau`, retombant silencieusement sur `Plant_Fertilize`. | Le pouvoir actif phare sonne comme un simple engrais calme sans boucle ni sortie. | Cycle complet `F07` : `Juice_GaugeFull` → `Juice_Activate` → `Juice_Loop4s` (`4.0000 s`) → `Juice_End` avec sécurité `Trove`. |
| **2** | **Doublons & partages d'assets dans le Labo et l'UI** | `Lab_Reassemble == Lab_GraftSuccess` (`73779967088414`), `UI_Tab == Lab_SelectOrgan` (`138104035028198`), `UI_Error == Lab_Error` (`88329698686819`), `UI_QuestDone == UI_Reward` (`82270513113226`), `UI_Close` réutilise `UI_Click` à `0.90×`. | Les étapes clés du Labo ADN et de l'UI manquent de relief et se confondent. | Sons distincts et hiérarchisés (`F06` & `F08`) : cascade `42 ms`, spirale hybride `7` notes, `Lab_SynergyReveal`, `Lab_Error` doux, `UI_Close` dédié. |
| **3** | **Musique statique sans couche combat ni ducking** | `AudioManager.luau` possède 2 pistes calmes (`Music_GardenChill`, `Music_Meadows`) sans bascule vague/Boss, sans couche danger maison et sans ducking. | Les vagues, arrivées de Boss et ouvertures de capsules rares manquent de dramaturgie et de respiration. | `F09` : 3 états musicaux (`Calm` / `Wave` / `Boss`) en crossfade `0.8 s`, couche `Amb_Danger_Layer`, ducking dynamique `-3.5` à `-8 dB`. |
| **4** | **Défaite (`Game_Over`) trop abrupte sans élan pédagogique** | `GameOverUI` garde les plantes à `100 % PV` et invite à `Réessayer` / `Labo`, mais le son actuel n'accompagne pas cette psychologie. | Sensation de punition sèche au lieu d'une invitation à retenter. | `Game_Over_V2` (`R2`) empathique puis motivant + maintien de musique duckée à `-8 dB` (zéro silence mort). |
| **5** | **Signatures génériques sur les 7 Pilotes & 10 Herbes** | Les 15 futures plantes / 15 zombies reçoivent des `fallbackKey` communs ; les herbes n'ont que 3 cris génériques (`Base/Alt1/Alt2`) malgré `10` designs finis. | Perte d'identité comique sur `DioneeCroqueuse`, `BambouSniper`, `MaisPopcorn`, `LotusCristal`, `TruffeRoi`, `DivaFleur`, etc. | `F02` (7 pilotes sur mesure) et `F04` (`10` voix distinctes + `4` alias legacy + cran `50 %` `CramponPousse`). |
| **6** | **Sous-basses mal calibrées pour haut-parleur mobile** | Certains impacts graves disparaissent sous `200 Hz` sur téléphone `800×360` ou saturent à `2.5–5 kHz` au casque. | Fatigue au casque ou perte de punch sur haut-parleur de smartphone. | Audit FFT systématique : `61–100 %` d'énergie utile dans `300 Hz–4 kHz` sur les pistes retenues, pics `2.5–5 kHz` écrêtés (`<= 8.3 %`). |
| **7** | **Météos *Frutiger Aero* routées vers pluie générique** | `AudioManager.luau:1591` mappe `PluieFrutigerAero`, `PluieCristal` et `SoleilFrutiger` sur `Amb_Rain`. | Aucune identité aquatique/cristalline pour le futur Biome `39B` et les météos dédiées. | `F10` complète : `Aero_UI_Pop`, `Aero_WaterDrop_Chime`, `Aero_Crystal_Harmonic`, `Amb_FrutigerAero_Loop`, `Music_FrutigerAero_Loop`. |

---

## 2. Principes Garden Warfare Transposés (Zéro Copie)

L'étude des **44 références** de [SOURCES.md](file:///c:/Users/steve/Desktop/Roblox/PvZ-Garden-Warfare-references-sons-Brainrot-Garden/sons/SOURCES.md) et [NOTES-REFERENCES.md](file:///c:/Users/steve/Desktop/Roblox/PvZ-Garden-Warfare-references-sons-Brainrot-Garden/sons/NOTES-REFERENCES.md) a servi de cahier d'exigence, **jamais de banque d'assets** :

- **Architecture en couches par événement (`#3`, `#10`, `#18`) :** Un grand son n'est pas « plus fort », il est structuré en **Anticipation → Attaque/Corps → Signature/Queue** (ex. `F01_Shoot_Pea_V2_R2` : souffle `55 ms` + pop pneumatique + zing `0.28` ; `F03_Boss_Stomp_R2` : levée `0.11 s` + sub/punch/gravier + queue pourpre).
- **Lisibilité avant volume (`#28` Garlic Drone, `#34` BFN Switch) :** Lorsqu'un prototype était agressif ou flou en Round 1 (`PimentTurbo`, `ChocRacine`, `Lab_Explode`, `Aero_Crystal_Harmonic`, `Boss_Stomp`), l'Agent Juge a posé un **VETO strict** pour refaire la synthèse en Round 2 plutôt que de simplement baisser le gain.
- **Zéro silence étrange & zéro son collé (`#37`, `#38`, `#44`) :** Contrairement aux critiques de BFN (silences involontaires, tirs trop humbles, bug *Torchwood* d'audio collé), Brainrot Garden maintient un tapis vivant, du punch Niveau 4 et un nettoyage strict par `Trove` + jeton `generation`.
- **Personnages mémorables sans langage copié (`#11`, `#21`, `#22`, `#41`) :** Humour exprimé par formants non-verbaux, instruments acoustiques (marimba, bambou Karplus-Strong, verre/célesta) et bruitages cartoon sur mesure.

---

## 3. Chiffres Clés du Livrable Préparatoire

| Indicateur | Valeur vérifiée | Détail |
| :--- | :---: | :--- |
| **Familles sonores couvertes** | **`10 / 10`** | `F01_Plantes` à `F10_Frutiger_Aero` |
| **Clés sonores retenues** | **`144`** | `100 %` synchronisées entre `familles/F01..F10.md`, Section `07` et `AudioConfig_PropositionRefonte.luau` |
| **Prototypes `.wav` synthétisés** | **`77`** | `40` (`F01..F05`, Mono `1` ch) + `37` (`F06..F10`, Mono sur `F07`, Stéréo sur `F06/08/09/10`) |
| **Cycles Veto Round 1 → Round 2** | **`11` paires `.wav`** *(+ `3` design)* | `14` recadrages complets documentés par l'Agent Juge Beauté/Fun |
| **Pilotes obligatoires (`F02`)** | **`7 / 7`** | `RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique` |
| **Herbes criardes (`F04`)** | **`10` finies + `4` alias** | `0` herbe inventée ; conformité totale `PLAN_10_HERBES_CRIARDES.md` |
| **Boucle Coup de Jus (`F07`)** | **`4.0000 s` exactes** | `176 400` échantillons, discontinuité `0.00000`, `4` phases synchronisées |
| **Intégrité dépôt principal** | **`5 763 / 5 763` intacts** | `0` fichier jeu modifié, `0` sauvegarde Studio, `master_sha256` inchangé |
