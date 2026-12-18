# Re-Audit Indépendant Post-Réparation `_v2` — Critique Zone par Zone & Verdict Juge Beauté/Fun (`F06`–`F10`)

> **Objet :** Re-audit indépendant Round 2 après corrections `_v2` des familles **`F06` à `F10`**, comparé au Round 1 (`CRITIQUE_JUGE_F06_F10.json`), à `SPEC.md` et à `CHARTE_JUICE_VFX_ANIMATIONS.md` (Niveau 4 « Abusé Contrôlé », cible mobile `800×360`).  
> **Fichiers inspectés directement sur disque :**
> - Fiches & JSON : `familles/F06_herbe_criarde.{md,json}` à `F10_meteo_frutiger_aero.{md,json}`
> - Prototypes Luau : `prototypes/F06_10_WorldVFXProto.luau` (`1329` l.) et `prototypes/F06_10_LabAndWeatherProto.luau` (`1028` l.) *(note : le nom exact sur disque pour le Labo/Météo est `F06_10_LabAndWeatherProto.luau`, tandis que le Survoltage `F09` réside dans `F06_10_WorldVFXProto.luau`)*
> - Planches visuelles re-rendues : `planches/planche_F06_herbe_criarde.png` à `planche_F10_meteo_frutiger_aero.png`

---

## 1. Vérification Globale des Correctifs Round 1 & Neutralité Gouvernance

### 1.1 Neutralité Gouvernance (`[RETENU]` prématuré)
- **Planches M3 (`planche_F06` à `planche_F10`) :** Les 5 bandeaux or affichent désormais **`NIVEAU 4 • COMPARATIF A vs B`** et les colonnes droites **`AGENT B (_v2) — Spectaculaire lisible`**. **Zéro** mention `[RETENU]`/`(RETENU)` prématurée sur aucune des 5 planches.
- **Fiches `.md` / `.json` & Prototypes :** Les 5 JSON portent `"arbitration_status": "PENDING_COORDINATOR"` sans `selected_candidate` figé ; les fiches `.md` et les prototypes sont neutres. **Conformité gouvernance : 100 % `PASS`.**

### 1.2 Élimination des Textures Fantômes (Round 1 → Round 2)
Toutes les textures inexistantes détectées au Round 1 ont été corrigées et alignées sur `textures/finales/` :
- `FB_ShockRing_4x4.png` → corrigé en **`FB_ShockRingCartoon_4x4.png`** (`F06`, `F08`, `F09`).
- `TR_EnergyRibbon.png` & `FB_CoinBurst_4x4.png` → supprimés et remplacés par **`TR_CleanStreak.png`**, **`TR_BeamTexture.png`** et **`SP_PrismaticGlint.png`** (`F07`).
- `SP_PeaCore_White.png` → remplacé par **`FB_PeaPop_4x4.png`** (`F10` catégorie `BrainrotCore`).
- **`FB_JuiceOverdrive_4x4.png`** → désormais importé et câblé dans `F06_10_WorldVFXProto.luau` (`F09`) et `F06_10_LabAndWeatherProto.luau` (`F08` secret).

### 1.3 Bilan Comparatif Round 1 vs Round 2

| Famille | Round 1 (A / B) | Round 2 Agent A | Round 2 Agent B (`_v2`) | Statut des VETO Round 1 |
| :--- | :---: | :---: | :---: | :--- |
| **F06 — Herbe Criarde** | `PASS` (`7.18`) / `PASS` (`8.52`) | **`7.56 / 10` — `PASS`** | **`9.06 / 10` — `PASS`** | Réserves mineures Round 1 toutes résolues |
| **F07 — Récompenses** | `PASS` (`7.72`) / `VETO` (`7.84`) | **`7.80 / 10` — `PASS`** | **`9.12 / 10` — `PASS`** | **VETO Round 1 levé** *(faisceau fin, pulse `UIScale` + debounce `0.24 s`, textures réelles)* |
| **F08 — Labo 3D** | `PASS` (`7.72`) / `PASS` (`8.76`) | **`7.80 / 10` — `PASS`** | **`9.16 / 10` — `PASS`** | Réserves Round 1 résolues (`0 ParticleEmitter`, `ExplodedLabel_*` visibles, `GraftBridge_*` cascade) |
| **F09 — Coup de Jus** | `VETO` (`7.06`) / `VETO` (`6.98`) | **`7.06 / 10` — `VETO`** | **`9.20 / 10` — `PASS`** | **VETO B levé** *(anneaux `±18°`, `FB_JuiceOverdrive_4x4`, `TR_SonicRibbon`, fin `0.25+0.14 s`)* ; A reste `VETO` |
| **F10 — Météo & Frutiger Aero** | `PASS` (`8.18`) / `VETO` (`7.32`) | **`8.18 / 10` — `PASS`** | **`9.02 / 10` — `PASS`** | **VETO Round 1 levé** *(bulles vitrées translucides `Y=6..18`, mat-velouté préservé, `Metalness=0`, clamp `34/15`)* |

---

## 2. Re-Audit Détaillé Famille par Famille

### F06 — Herbe Criarde Arrachée (`WeedZone` / `WeedScream`)
- **Preuves inspectées :** `F06_herbe_criarde.{md,json}`, `F06_10_WorldVFXProto.luau` (l.195–819), `planche_F06_herbe_criarde.png`.
- **Vérification des correctifs Round 1 :**
  - `WEED_PROFILES` (`WorldVFXProto.luau` l.210–351) est désormais **100 % synchronisé** avec `F06_herbe_criarde.md` (`CramponPousse` à `0.75 s` orange `#EE8030` + `Plant_Uproot` + palier `50 %` à `p >= 0.48`, `TruffeRoi` rareté `Brainrot` `#C05CFF`/`#FFD841`, `DivaFleur` `0.60 s`, et signatures `BurstTexture`/`TrailTexture` distinctes pour les 10 herbes).
  - Le flip couronne `360°` de `TruffeRoi` a été déplacé du Hold vers le vol client `0.38 s` à `alpha >= 0.45` (`u = 0.45`) avec `SP_PrismaticGlint` (l.768–793).
  - `FB_ShockRingCartoon_4x4` est utilisé au sol (`Transparency 0.45 -> 1`) et les popups Agent B sont fusionnés en `2` billboards (`F06_ScreamBurst` avec `IC_ScreamBurst` + `F06_RewardPill`) sous le plafond `28 / 14` (`registerBillboard`).
  - **Inspection visuelle `planche_F06_herbe_criarde.png` :** L'en-tête est neutre (`COMPARATIF A vs B`). À droite, on distingue nettement **`TruffeRoi` violette éjectée avec sa couronne dorée `3D` en rotation**, une traînée ruban magenta, `4` étoiles nettes `SP_PrismaticGlint` blanches et des anneaux jaunes propres sur le gazon sans empiéter sur le zombie.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A | Agent B (`_v2`) | Analyse critique Round 2 |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `7.4` | `9.2` | **A :** Hold propre, `LocalTransparencyModifier=1`, restauration `0.0000 st`. **B :** Anneau rétractable au sol + palier `50 %` `CramponPousse` parfaitement synchronisés (`0.75 s`, `Plant_Uproot`). |
| **(b) Projectile / Vol** | `7.6` | `9.1` | **A :** Vrille `0.38 s` avec flip couronne `u=0.45` corrigé dans le proto. **B :** `TR_CleanStreak`/`TR_SonicRibbon`/`TR_GelTrail` + éclatement par espèce + couronne 3D `TruffeRoi` très lisible sur `planche_F06`. |
| **(c) Sol / Anneau** | `7.4` | `8.7` | **A :** Anneau lisse propre mais sobre. **B :** `FB_ShockRingCartoon_4x4` + anneaux contenus côté pelouse sans gêner la ligne zombie. |
| **(d) Popups / HUD (`800×360`)** | `7.0` | `9.3` | **A :** `3` billboards texte. **B :** `2` billboards fusionnés (`IC_ScreamBurst` + pill gains/combo) sous quota `28 / 14`, zéro occlusion. |
| **(e) Ambiance / Retour au calme** | `8.4` | `9.0` | Retour au calme `< 1.45 s`, `0 Highlight`, `0.0000 st` strict si annulation, terrain mat-velouté intact. |
| **Moyenne** | **`7.56 / 10`** | **`9.06 / 10`** | |

- **Verdicts Juge Beauté/Fun (`F06`) :** **Agent A : `PASS`** • **Agent B (`_v2`) : `PASS`** *(remarque mineure non bloquante : mettre à jour les cellules A/B du tableau §6.1 dans `F06_herbe_criarde.md` qui affichent encore les anciennes sous-notes auteur alors que la ligne moyenne affiche déjà `7.18 / 8.52`)*.

---

### F07 — Récompenses (`BrainCash`, `GoldenHarvest`, Orbes `⚙️`, `LootCapsule`)
- **Preuves inspectées :** `F07_recompenses.{md,json}`, `F06_10_WorldVFXProto.luau` (l.822–1088), `planche_F07_recompenses.png`.
- **Vérification du VETO Round 1 :**
  - **Faisceau `LootCapsule` (corrigé sur planche & proto) :** Sur `planche_F07_recompenses.png`, le gros pilier jaune opaque du Round 1 a été remplacé par un **cône fin et élancé (`Width0 = 1.90 -> 0.65`)** avec étincelles `SP_PrismaticGlint` et anneau au sol net ; le zombie à droite reste **100 % visible et lisible**. Dans `WorldVFXProto.luau` (l.1040–1049), `Width0 = 1.90 / 1.65`, `Width1 = 0.65 / 0.55` et `Transparency = 0.28 -> 0.85 -> 1.0` dès `35 %` de hauteur.
  - **Orbe Organe `⚙️` :** `WorldVFXProto.luau` (l.909–931, 971–976) crée bien un **double anneau gyroscopique cyan** (`F07_OrganCyanOuter` + `F07_OrganCyanInner` contre-rotatifs à `6.0 / -8.5 rad/s`) + traînée `TR_BeamTexture`, fidèlement visibles sur `planche_F07`.
  - **Pulse HUD `<= 1.26×` sécurisé :** `triggerSafeHudBadgePulse` (l.826–869) utilise un `UIScale` mis en cache (`F07_HudPulseScale`), un debounce `HUD_PULSE_DEBOUNCE_SEC = 0.24 s` et `math.min(1.26, ...)` — zéro composition cumulative possible sur `hudBadge.Size`.
  - **Textures :** `TR_EnergyRibbon` et `FB_CoinBurst_4x4` totalement supprimés.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A | Agent B (`_v2`) | Analyse critique Round 2 |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `7.6` | `9.2` | **A :** Propre (`isOwner == true`), mais orbes identiques sur planche A. **B :** Distinction immédiate `BrainCash` vert, `GoldenHarvest` or et `OrganOrb` cyan à double anneau gyroscopique. |
| **(b) Trajectoire / Faisceau** | `7.9` | `9.1` | **A :** `TR_BeamTexture` corrige le `nil`, capsule non illustrée. **B :** Faisceau fin `1.90 -> 0.65` (`0.28..0.85..1.0`) + traînées `TR_CleanStreak` / `TR_BeamTexture`, 0 occultation zombie. |
| **(c) Sol / Anneau** | `7.5` | `8.8` | **A :** Anneau `0.52 s`. **B :** Anneau net sous capsule + arcs propres sur la planche sans masquer la voie. |
| **(d) Popups / HUD (`800×360`)** | `7.7` | `9.4` | **A :** `<= 1.26×` mais `Frame` bruts. **B :** `UIScale` caché + debounce `0.24 s` strict `<= 1.26×` + `IC_CashSpark` sous quota `28 / 14`. |
| **(e) Ambiance / Retour au calme** | `8.3` | `9.1` | Capsule éteinte proprement à `2.5 s`, `<= 5 Highlight` respecté (`0` sur orbes/faisceau). |
| **Moyenne** | **`7.80 / 10`** | **`9.12 / 10`** | |

- **Verdicts Juge Beauté/Fun (`F07`) :** **Agent A : `PASS`** • **Agent B (`_v2`) : `PASS` (VETO Round 1 levé)** *(micro-note doc : uniformiser `Width1 = 0.70` → `0.65` dans la ligne `risks` de `F07_recompenses.json` et `26 st` → `22 st` au §3.1 de `F07_recompenses.md`)*.

---

### F08 — Labo 3D (`OrganViewportPreview` & `LabFusion` Monde)
- **Preuves inspectées :** `F08_labo_3d.{md,json}`, `F06_10_LabAndWeatherProto.luau` (l.156–596), `planche_F08_labo_3d.png`.
- **Vérification des correctifs Round 1 :**
  - **`0 ParticleEmitter` dans `ViewportFrame` :** Purge défensive active dans `LabAndWeatherProto.luau` (l.245–249), et 100 % géométrie 3D + `TweenService` + UI projetée.
  - **Alignement complet de `LabAndWeatherProto.luau` :** Utilise `getMeshTemplate("VFXMesh_ShockRing")`, `VFXMesh_ImpactBurst`, `VFXMesh_DNAHelix`, supporte les organes `BasePart` ET `Model` multi-parts (`tweenOrganPivot`, `ScaleTo`), déclenche `pulseGraftBridges` à la fin de `PlayCascadeReassemble` (l.414–418), et câble `FB_ShockRingCartoon_4x4`, `TR_BeamTexture`, `SP_PrismaticGlint` et `FB_JuiceOverdrive_4x4` sur `LabFusion` monde.
  - **Inspection visuelle `planche_F08_labo_3d.png` :** Les **6 pilules `ExplodedLabel_*` (`Hat`, `Head`, `Core`, `Stem`, `Base`, `Limbs`)** sont désormais rendues proprement dans le cadre GW2 sans aucune collision avec le bas/droite de l'écran, aux côtés des anneaux évidés, éclats étoilés 3D, et du piédestal `LabFusion` monde avec faisceau `TR_BeamTexture` conique translucide.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A | Agent B (`_v2`) | Analyse critique Round 2 |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Preview** | `7.5` | `9.3` | **A :** `0 ParticleEmitter` mais pile statique 4 boules. **B :** Cadre GW2 acier-ardoise, 6 organes éclatés nets, anneaux évidés `VFXMesh_ShockRing` respectant la silhouette. |
| **(b) Mouvement `WorldModel`** | `7.8` | `9.2` | **A :** `Block`/`Cylinder` simples. **B :** `VFXMesh_ImpactBurst` (`12` `Élevé` / `6` `Léger`), `tweenOrganPivot` + squash `BasePart`/`Model` propre. |
| **(c) Colliers `GraftBridge_*`** | `7.5` | `9.0` | **A :** Flash unie `0.18 s`. **B :** `pulseGraftBridges` double-ton (`#27D7FF` → accent → tige en `0.26 s`) câblé sur greffe, cascade et naissance hybride. |
| **(d) Pilules & HUD (`800×360`)** | `8.4` | `9.2` | **B :** Les 6 pilules `ExplodedLabel_*` apparaissent clairement sur `planche_F08` avec `UIScale` `0.62 -> 1.0`, `0` modif `MachineUI`. |
| **(e) Monde `LabFusion` / Calme** | `7.8` | `9.1` | `FB_ShockRingCartoon_4x4`, `VFXMesh_DNAHelix`, `TR_BeamTexture`, `FB_JuiceOverdrive_4x4` (secret) et `Trove` anti-fermeture `< 0.4 s`. |
| **Moyenne** | **`7.80 / 10`** | **`9.16 / 10`** | |

- **Verdicts Juge Beauté/Fun (`F08`) :** **Agent A : `PASS`** • **Agent B (`_v2`) : `PASS`**.

---

### F09 — Coup de Jus / Survoltage (`4.0 s`, `"JB"`)
- **Preuves inspectées :** `F09_coup_de_jus.{md,json}`, `F06_10_WorldVFXProto.luau` (l.1091–1327), `planche_F09_coup_de_jus.png`.
- **Vérification du double VETO Round 1 :**
  - **Agent A :** Non refondu (planche gauche toujours limitée à 1 anneau vert au sol, sans anneaux orbitaux ni projectiles boostés). **Le `VETO` sur Agent A est maintenu.**
  - **Agent B (`_v2`) — Transformation complète vérifiée :**
    - **`planche_F09_coup_de_jus.png` (droite) :** Montre désormais **les 2 anneaux orbitaux inclinés `±18°`** autour des plantes survoltées (`Neutre` or, `Feu` orange, `Gel` cyan), **les projectiles boostés filant dans la voie avec leurs traînées rubans `TR_SonicRibbon`**, des **étoiles cartoon de survoltage `FB_JuiceOverdrive_4x4`** (fini les confettis rectangulaires plats !) et l'onde double au sol — **le tout avec `0 Highlight` et un zombie 100 % lisible !**
    - **`F06_10_WorldVFXProto.luau` (l.1096–1327) :**
      - Contraintes strictes respectées : **`0 Highlight`**, son existant **`Plant_Fertilize`** (`Juice_Activate` noté `[RECOMMANDATION FUTURE NON APPLIQUÉE]`), `0` changement gameplay/stats.
      - `AttachBoostedProjectileTrail` câble `TR_SonicRibbon` (`WidthScale 1.25 -> 0` `Eleve` / `1.10 -> 0` `Leger`).
      - `PlayJuiceSurgeSequence` implémente `FB_ShockRingCartoon_4x4` + `FB_JuiceOverdrive_4x4` (`Rate 6/3`, `burst <= 6`, **lissage parcelle `<= 45/s` `Eleve` / `<= 22/s` `Leger`** pour 15–20 plantes), les **2 anneaux orbitaux `±18°`** (`+4.2 / -3.6 rad/s`, `1` en `Léger`), et la **Phase 4 (`3.75 s` `Enabled = false` + `0.25 s` contraction anneaux + `4.00 s` micro-flash clôture `0.14 s` + `4.22 s` `trove:Destroy()`)**.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A | Agent B (`_v2`) | Analyse critique Round 2 |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Plante** | `6.5` | `9.3` | **A :** Trop passif/sobre. **B (`_v2`) :** Double anneau orbital `±18°` par élément + `FB_JuiceOverdrive_4x4` (`6/3`, cap parcelle `45/22`), `0 Highlight`, silhouette nette. |
| **(b) Projectiles boostés** | `6.0` | `9.2` | **A :** Traînée standard. **B (`_v2`) :** `TR_SonicRibbon` visible sur `planche_F09` et codé dans `AttachBoostedProjectileTrail` (`WidthScale 1.25`). |
| **(c) Sol / Activation (`0..0.35 s`)** | `7.5` | `9.1` | **A :** Simple anneau vert. **B (`_v2`) :** `FB_ShockRingCartoon_4x4` + double onde or/cyan propre au sol. |
| **(d) Jauge & HUD (`<= 1.26×`)** | `7.5` | `9.0` | Pulse `JuiceBoostBtn` `1.12× <= 1.26×` + `MiniCompass`, zéro modification UI. |
| **(e) Fin propre (`3.75..4.00+ s`)** | `7.8` | `9.4` | **A :** Coupure sèche. **B (`_v2`) :** Contraction `0.25 s` + micro-flash `0.14 s` + destruction totale à `4.22 s`, parfaitement implémentés. |
| **Moyenne** | **`7.06 / 10`** | **`9.20 / 10`** | |

- **Verdicts Juge Beauté/Fun (`F09`) :** **Agent A : `VETO`** *(trop sobre/fade pour 4 s de survoltage)* • **Agent B (`_v2`) : `PASS` (VETO Round 1 levé)** *(remarque mineure non bloquante : `WorldVFXProto` n'émet plus le `SP_PrismaticGlint` secondaire à `2/s` cité dans `F09_coup_de_jus.md` §4 pour rester plus léger sous le plafond parcelle `45/s` — choix technique judicieux à aligner dans la doc au passage en M4)*.

---

### F10 — Météo, Ambiance, Catégories & Frutiger Aero
- **Preuves inspectées :** `F10_meteo_frutiger_aero.{md,json}`, `F06_10_LabAndWeatherProto.luau` (l.599–1028), `planche_F10_meteo_frutiger_aero.png`.
- **Vérification du VETO Round 1 :**
  - **Bulles Frutiger Aero glossy translucides (`planche_F10` & proto) :** Sur `planche_F10_meteo_frutiger_aero.png` (droite), les grosses boules pastel opaques ont disparu au profit de **bulles vitrées translucides à reflets spéculaires blancs nets** (`cyan`, `menthe`, `lavande`) à travers lesquelles on voit les filets de pluie et les étoiles `SP_PrismaticGlint` ! Dans `LabAndWeatherProto.luau` (l.903–936), `bubbleLayer` est désormais ancré sur `F10_FrutigerBubbleBand_*` à **`Y = +12.5`** (bande visible `Y = 6..18`, jamais hors-écran à `+20`).
  - **Préservation du Mat-Velouté (`roughness 0.72–0.92` & `Metalness = 0`) :** Sur `planche_F10`, les 4 grandes dalles plastiques qui recouvraient le gazon ont été remplacées par **4 fines bordures périphériques** sur le bord du gazon ; le terrain central, le pot et la tête de la plante sont propres et mat-veloutés (sans bruit d'ombrage). Dans `LabAndWeatherProto.luau` (l.761–814, 985, 1000), `MetalnessLock = 0` est verrouillé sur les 4 `CATEGORY_PROFILES` (y compris `Cyberpunk`), `SP_PeaCore_White` a été remplacé par `FB_PeaPop_4x4`, et `catEm.Enabled = (qual == "Eleve")` coupe les particules ambiantes de catégorie en `Léger`.
  - **Clamp double-météo (`<= 34/s` `Eleve` / `<= 15/s` `Leger`) & `Atmosphere` :** Implémenté exactement dans `LabAndWeatherProto.luau` (l.841–898, `clampScale`) avec montée `Atmosphere` `0.55 s`, retour `0.85 s`, et extinction propre `Enabled = false`.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A | Agent B (`_v2`) | Analyse critique Round 2 |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / `Atmosphere`** | `7.8` | `9.1` | Corrige `Texture = ""` sur les 10 météos (`FB_PeaPop_4x4` remplace `SP_PeaCore_White`, fade `Atmosphere` `0.55/0.85 s`, flash `OrageCyberpunk` `<= +0.18`). |
| **(b) Bulles / Gouttes / Glints** | `7.6` | `9.0` | **A :** Pluie nette sans bulles. **B (`_v2`) :** Bulles vitrées translucides à reflets nets sur `planche_F10`, placées à `Y = +12.5` (`6..18`) avec `SP_PrismaticGlint`. |
| **(c) Sol / Mat-Velouté (`0.72–0.92`)** | `9.0` | `8.9` | **A :** Mat-velouté pur. **B (`_v2`) :** Dalles invasives retirées de la pelouse sur `planche_F10`, `Metalness = 0` verrouillé sur les 4 `MaterialVariant`, `catEm` coupé en `Léger`. |
| **(d) HUD & Budgets (`800×360`)** | `8.5` | `9.1` | Exclusion `Y = 1.2..6.5` libre devant les zombies, clamp double-météo strict `<= 34/s` (`Élevé`) / `<= 15/s` (`Léger`), `0 Highlight`. |
| **(e) Ambiance / Retour au calme** | `8.0` | `9.0` | `Enabled = false` + retour `Atmosphere` `0.85 s` (`<= 1.60 s < 5.0 s`), zéro résidu. |
| **Moyenne** | **`8.18 / 10`** | **`9.02 / 10`** | |

- **Verdicts Juge Beauté/Fun (`F10`) :** **Agent A : `PASS`** • **Agent B (`_v2`) : `PASS` (VETO Round 1 levé)** *(note d'intégration future : lors de la création des `MaterialVariant` dans Studio, veiller à bien appliquer `Metalness = 0` / `Roughness 0.72–0.92` dans les propriétés de l'asset `MaterialVariant` lui-même, en particulier pour `BG_Cyberpunk` basé sur `Metal`)*.

---

## 3. Recommandation Argumentée pour le Coordinateur (`M4`)

1. **Toutes les familles `F06`–`F10` disposent désormais d'une candidate `Agent B (_v2)` validée `PASS` par le Critique Zone par Zone et le Juge Beauté/Fun (moyennes `9.02` à `9.20 / 10`), sans aucun `[RETENU]` prématuré.**
2. **Recommandation de sélection pour l'arbitrage final du Coordinateur :**
   - **`F06` → `Agent B (_v2)` (`9.06` vs `7.56`) :** Seule option réduisant de 50 % la charge billboards mobile (`2` fusionnés avec `IC_ScreamBurst`) tout en gardant les signatures des 10 herbes (`CramponPousse 50 %`, `TruffeRoi` flip `45 %` en vol).
   - **`F07` → `Agent B (_v2)` (`9.12` vs `7.80`) :** Faisceau `LootCapsule` fin translucide (`1.90 -> 0.65`) sans aucune occultation zombie, double anneau gyroscopique cyan sur `⚙️`, et pulse `UIScale` sécurisé (`<= 1.26×`, debounce `0.24 s`).
   - **`F08` → `Agent B (_v2)` (`9.16` vs `7.80`) :** `0 ParticleEmitter` en `ViewportFrame`, anneaux évidés `VFXMesh_ShockRing`, éclats facettés, soudure `GraftBridge_*` en cascade et 6 pilules `ExplodedLabel_*` nettes à `800×360`.
   - **`F09` → `Agent B (_v2)` (`9.20` vs `7.06 VETO`) :** Seule candidate conforme au Niveau 4 pour les 4 s de survoltage (`±18°` orbites, `FB_JuiceOverdrive_4x4`, `TR_SonicRibbon`, fin `0.25+0.14 s`, `0 Highlight`, `Plant_Fertilize`, cap parcelle `<= 45/s`).
   - **`F10` → `Agent B (_v2)` (`9.02` vs `8.18`) :** Corrige `Texture = ""` sur les 10 météos avec de vraies bulles Frutiger Aero glossy translucides (`Y = 6..18`), préserve le terrain mat-velouté (`0.72–0.92`, `Metalness = 0`) et garantit `<= 34/15` en double météo.
3. **Archivage obligatoire (`M4`) :** Archiver toutes les candidates `Agent A` non retenues (dont `F09 A` en `VETO`) ainsi que les itérations `B v1` rejetées au Round 1 dans `docs/preparation_vfx_beau/candidates_rejetees/`.
