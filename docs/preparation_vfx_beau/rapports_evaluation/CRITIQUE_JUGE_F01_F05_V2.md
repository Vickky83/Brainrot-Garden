# Rapport Re-Audit Round 2 (`_v2`/`_v3`) — Critique Zone par Zone & Juge Beauté/Fun (F01–F05)

> **Rôle :** Agent Critique Zone par Zone + Agent Juge Beauté/Fun (Droit de VETO) — **Re-audit indépendant post-réparation `_v2`/`_v3`**  
> **Périmètre vérifié sur disque :** `familles/F01_*`..`F05_*.{md,json}`, `prototypes/F01_05_VFXProfiles.luau`, `prototypes/F01_05_CombatVFXProto.luau`, et inspection visuelle directe des **6 planches re-rendues** (`planches/planche_F01_*`..`planche_F05_*`).  
> **Référentiels :** `docs/CHARTE_JUICE_VFX_ANIMATIONS.md`, `SPEC.md`, `CRITIQUE_JUGE_F01_F05.json` (Round 1).

---

## 1. Vérification Globale des Réparations Round 1 & Neutralité Gouvernance

### 1.1 Absence de pré-sélection prématurée `[RETENU]`
- **6 planches visuelles :** **`0` label `(RETENU)` ou `[RETENU]`** détecté sur les en-têtes/sous-titres des 6 PNGs (`AGENT A : FIDELE AMELIORE` vs `AGENT B : ...`, `(A | B)`). *(Note mineure : la barre inférieure gauche de `planche_F05` indique `0 TELEGRAPHE SOL (VETO A)`, ce qui reflète le verdict Juge Round 1 sur A et non une sélection Coordinateur).*
- **5 fiches `.md` et 5 `.json` :** tous les blocs finaux indiquent explicitement `arbitrage Coordinateur en attente` / `"coordinator_recommendation": "PENDING_ARBITRAGE"`.
- **Prototypes Luau (`F01_05_*`) :** aucune mention de pré-sélection. **Conformité gouvernance : VALIDÉE.**

### 1.2 Vérification des correctifs critiques sur code Luau & textures
1. **`F01_05_CombatVFXProto.luau` (1271 lignes) :**
   - `emitBurst` (l.375–382) assigne systématiquement `emitter.Texture = resolveTexturePath(textureKey)` et `FlipbookLayout = Grid4x4` sur tous les `FB_*` → **`0` carré blanc Roblox**.
   - `ProtoF02Beam`, `BossArrivalBeam` et `BossShockBeam` assignent `beam.Texture = resolveTexturePath(...)` (`TR_BeamTexture` / `TR_SonicRibbon`).
   - `F01`..`F05` différencient désormais explicitement `currentCandidate == "A"` vs `"B"`.
   - Fuite mémoire `Trove` corrigée : `createAnchor` (l.230–250) laisse `Debris:AddItem` purger les ancres éphémères sans polluer `rootTrove._items`, `trackTimer` se retire de `activeTimers`, et `zombieModel.Destroying:Once` nettoie `flashOriginals` / `flashThreads`.
2. **`F01_05_VFXProfiles.luau` (720 lignes) :**
   - `SP_ChompBiteArc` (l.280–304 & l.678–679) corrigé à **`emitCount = 1` strict** (`orientation = "horizontal_+X"`, `squashClosing = true`), cohérent avec `SP_ChompBiteArc.png` qui contient déjà les deux mâchoires.
   - `Toxique` (l.435) et `BioToxique` (l.453, `isSynergyHealOnly = true`) strictement séparés.
   - `OignonPleureur` (l.526) doté de son propre profil (`#E4AEF5` / `#91E1FF` + `SP_WaterDroplet_Clean`).
   - `MaisPopcorn` (l.637) doté de son rythme 4 tirs (`everyNShots = 4`, `shot4Scale = 1.25`, `chargeGlowShots = 3`) distinct de `Popcorn` (l.544).
3. **Écart documentaire mineur résiduel (non bloquant) :**
   - Dans `F01_tir_normal.md` §5.1–5.2 (l.181, l.189), le texte d'auto-évaluation résiduel mentionne encore des `MuzzleSparks` sans texture sur A alors que le proto Luau (`l.587–632`) et `planche_F01` ont bien corrigé A avec `SP_ShardDiamond` et `FB_MuzzleStar_4x4`.
   - Dans `F05_boss_miniboss.md` §5.2 (l.169), la fiche indique `A (PASS)` malgré l'absence persistante de télégraphe sol Titan sur A (`CombatVFXProto` l.1095) ; le Juge maintient donc **`VETO` sur F05 Candidate A**.

---

## 2. Traçabilité Complète des 9 VETOs / Polishes Round 1 → Statut Round 2

| Cible Round 1 | Problème bloquant Round 1 | Vérification disque + planche Round 2 | Statut Round 2 |
| :--- | :--- | :--- | :---: |
| **`F01` Candidate A** | Particules `MuzzleSparks`/`ImpactSparks` sans texture (carrés blancs) + traînée tubulaire sur planche. | `CombatVFXProto` (l.587–632) câble `FB_MuzzleStar_4x4`, `SP_ShardDiamond` et `FB_PeaPop_4x4` pour A ; `planche_F01` montre une traînée `TR_CleanStreak` effilée propre pour A et B. | **RÉSOLU (`PASS`)** |
| **`F02.4` Toxique (`_v3`)** | `B_v1` brouillard opaque ; `B_v2` anneau beige invisible + mélange `FB_HealLeafCross_4x4` (`BioToxique`). | `VFXProfiles` sépare `Toxique` pur et `BioToxique` (`isSynergyHealOnly`) ; `planche_F02 (1/2)` col 4 affiche bulles `#AEFF4E`/`#AE44E2` + anneau double lime/violet + `"ANTI-SOIN"`, `0` brouillard. | **RÉSOLU (`PASS`)** |
| **`F02.7` OignonPleureur (`_v2`)** | Simple alias vers `Sonic` doré (`AnanasBass`), larmes absentes. | Profil dédié `OignonPleureur` (`#E4AEF5`, `SP_WaterDroplet_Clean`) dans `VFXProfiles` l.526, `CombatVFXProto` l.841, et `planche_F02 (2/2)` (`3` gouttes cyan-bleu + arcs). | **RÉSOLU (`PASS`)** |
| **`F02.9` Rafflésia (`_v3`)** | Cône plat beige-olive terne identique A/B + anneau coupant le label. | `planche_F02 (2/2)` affiche un éventail de bulles `FB_AcidToxicBubble_4x4` + filets `TR_AcidTrail` sans cône opaque, et l'anneau violet ne touche plus le bandeau titre. | **RÉSOLU (`PASS`)** |
| **`F02.10` Lotus (`_v2`)** | Indiscernable de `F02.6 Cristal` (simple anneau gris-blanc). | `CombatVFXProto` `spawnHexPetalRing` + `3` `SP_PrismaticGlint` lévitants + `+20% ZONE` ; `planche_F02 (2/2)` montre l'anneau hexagonal cyan-lavande et les éclats distincts de `Cristal` (2 zombies ricochet). | **RÉSOLU (`PASS`)** |
| **`F02.11` Piment (`_v2`)** | A & B identiques sur planche sans lecture des 4 voisins `N/S/E/O`. | `CombatVFXProto` l.767–776 pose 4 anneaux cardinaux `(±6, 0, ±6)` ; `planche_F02 (2/2)` montre clairement les 4 anneaux cardinaux + `+25% NSEO` + teinte rouge `#FF3E2E`. | **RÉSOLU (`PASS`)** |
| **`F02.13` Maïs Popcorn (`_v2`)** | Doublon exact de `2.8 Popcorn` sur planche et dans `VFXProfiles`. | `VFXProfiles` l.637 + `CombatVFXProto` l.649–665 (`CHARGE 1/3..3/3`, tir 4 `1.25×` + 3 étoiles stun) ; `planche_F02 (2/2)` affiche projectile grossi + starburst + 3 étoiles jaunes. | **RÉSOLU (`PASS`)** |
| **`F02.14` Dionée (`_v2`)** | Bug `SP_ChompBiteArc` `emitCount=2` à `±180°` (sprite déjà double-mâchoire) + pétales verticaux. | `VFXProfiles` l.285/678 (`emitCount=1`, horizontal `+X`, `squashClosing=true`) + `CombatVFXProto` l.668 ; `planche_F02 (2/2)` montre 1 mâchoire horizontale + crocs verts + `4.5s`. | **RÉSOLU (`PASS`)** |
| **`F05` Labels / Vignette / A** | Contraste blanc/beige du télégraphe Titan, 2 hexagones stun, 0 preview vignette ; A sans télégraphe. | **B :** `planche_F05` montre la vignette bordure pourpre `>=0.76`, le bandeau sombre lisible `TELEGRAPHE 2 CASES (1.0s)`, 3 étoiles + `IC_CritStarBadge` sur `ETOURDIE!`. **A :** conserve intentionnellement `0` télégraphe Titan (`VETO` maintenu sur A). | **B RÉSOLU (`PASS`) / A MAINTENU (`VETO`)** |

---

## 3. Tableau Synthétique des Scores & Verdicts Round 2 (F01–F05)

| Famille / Sous-cas | Moy. A (`/10`) | Moy. B (`/10`) | Verdict Juge A | Verdict Juge B | Recommandation argumentée pour le Coordinateur |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **F01 — Tir normal** | `7.96` | **`9.10`** | `PASS` | `PASS` | **Recommander B :** ajoute les aiguilles `VelocityParallel` `SP_ShardDiamond` + flash comic `SP_ShockStarburst` qui rendent le tir nerveux à `800×360` tout en respectant `0 ShockRing` sur `"H"`. |
| **F02.1 — Feu (`Bomba "X"`)** | `8.00` | **`9.04`** | `PASS` | `PASS` | **Recommander B :** la couronne `FB_ShockRingCartoon_4x4` + 6 traits de vitesse `SP_ShardDiamond` autour du cœur `#FFF0A8` donnent une explosion de niveau `gw2-01` sans opacité bloquante. |
| **F02.2 — Gel (`MentheChill`)** | `7.96` | **`9.12`** | `PASS` | `PASS` | **Recommander B :** `SP_CrystalFacet_White` + micro-anneau givre à l'entrée en `IsFrozen` assurent une lecture instantanée (`gw1-x1`/`gw2-x1`). |
| **F02.3 — Acide (`ChampiAcide`)** | `7.80` | **`8.84`** | `PASS` | `PASS` | **Recommander B :** gouttelettes gravitaires + anneau cranté autour de la flaque translucide (`0.56->1`), très lisible sur gazon. |
| **F02.4 — Toxique (`_v3`)** | `7.72` | **`8.80`** | `PASS` | `PASS` | **Recommander B (`_v3`) :** séparation stricte `Toxique` / `BioToxique`, anneau double lime/violet + bulles `#A5FF37`/`#AE44E2` (`Transparency >= 0.45`) sans brouillard. |
| **F02.5 — Aimant (`Orchidee`)** | `7.76` | **`9.10`** | `PASS` | `PASS` | **Recommander B :** double `Beam` sinusoïdal (`±1.4`, `TextureSpeed = -4.0`) + `IC_ShieldBreak` visualise immédiatement l'aspiration du bouclier. |
| **F02.6 — Cristal (`AimantCristal`)** | `7.56` | **`8.86`** | `PASS` | `PASS` | **Recommander B :** ricochet anguleux net + `SP_PrismaticGlint` irisé + `SP_CrystalFacet_Prism` bien distinct de `F02.10 Lotus`. |
| **F02.7 — Sonic (`Ananas`/`Oignon`)** | `7.56` | **`8.94`** | `PASS` | `PASS` | **Recommander B :** triple arc `TR_SonicRibbon` sur 3 lignes (`AnanasBass`) + sous-profil lavande dédié `OignonPleureur` avec `5` larmes `SP_WaterDroplet_Clean`. |
| **F02.8 — Popcorn (AoE stun)** | `7.64` | **`8.72`** | `PASS` | `PASS` | **Recommander B :** `FB_PopcornBurst_4x4` + `SP_ShockStarburst` + `FB_ShockRingCartoon_4x4` donne le meilleur punch comic AoE (`0` shake). |
| **F02.9 — Rafflésia (`_v3`)** | `7.54` | **`8.76`** | `PASS` | `PASS` | **Recommander B (`_v3`) :** cône étagé de bulles + filets `TR_AcidTrail` sans aucun triangle opaque, fidèle à `bfn-13`. |
| **F02.10 — Lotus (`_v2`)** | `7.50` | **`8.86`** | `PASS` | `PASS` | **Recommander B (`_v2`) :** anneau hexagonal prismatique + `3` `SP_PrismaticGlint` lévitants + `+20% ZONE` immédiatement reconnaissables. |
| **F02.11 — Piment (`_v2`)** | `7.46` | **`8.84`** | `PASS` | `PASS` | **Recommander B (`_v2`) :** seul B matérialise visuellement le buff cardinal `+25%` sur les `4` voisins `N/S/E/O` + rouge turbo `#FF3E2E`. |
| **F02.12 — Bambou Sniper** | `7.90` | **`9.00`** | `PASS` | `PASS` | **Recommander B :** laser `TR_BeamTexture` serré (`0.16 st`) + éclats perce-armure `SP_ShardDiamond` sur double traversée (`pierce=2`). |
| **F02.13 — Maïs Popcorn (`_v2`)** | `7.62` | **`8.74`** | `PASS` | `PASS` | **Recommander B (`_v2`) :** rythme `4` tirs (`CHARGE 1/3..3/3` + grain `1.25×` + `3` étoiles stun) éliminant le doublon avec `F02.8`. |
| **F02.14 — Dionée (`_v2`)** | `7.64` | **`8.90`** | `PASS` | `PASS` | **Recommander B (`_v2`) :** `1` sprite horizontal `SP_ChompBiteArc` squash fermeture + `4` crocs `#A5FF37` + `SP_ShockStarburst` + `MASTICATION 4.5s`. |
| **F03 — Zombie touché** | `8.44` | **`9.24`** | `PASS` | `PASS` | **Recommander B :** `6` réactions visuelles différenciées (`H`, `Crit`, `S` bloqué/brisé, `ChefMetal`, `Miroir`, `Fumee`) + badges PNG nets sans emoji, `0 Highlight`. |
| **F04 — Zombie mort** | `8.32` | **`9.22`** | `PASS` | `PASS` | **Recommander B :** `IC_CashSpark` + `SP_PrismaticGlint` sur `ZombieTresor`, double teinte lime/violet sur `BarilTox`, scission lisible `Gigogne 1->2`. |
| **F05 — Boss & Mini-Boss** | `6.50` | **`9.18`** | **`VETO`** | `PASS` | **Recommander B (seule éligible) :** A est vetoée pour absence de télégraphe sol Titan (`1.0 s` injuste sur mobile). B offre colonne arrivée, télégraphe 2 cases contrasté, 3 étoiles + badge, et vignette conforme `>=0.76/0.86`. |

---

## 4. Détail Critique Zone par Zone (Round 2)

### 4.1 Famille F01 — Tir normal (`PistoSigma`, `CactusTungTung`, `TournesolSkibidi`, `NoixGigaChad`)
- **(a) Cœur/Source :** A `7.8` (`FB_MuzzleStar_4x4` + 2 `SP_ShardDiamond` dans proto & planche) | B `9.2` (`FB_MuzzleStar_4x4` + 3 aiguilles `VelocityParallel` cône `22°`).
- **(b) Projectile/Traînée :** A `8.0` (`TR_CleanStreak` effilée visible sur `planche_F01`) | B `9.1` (`TR_CleanStreak` bicolore cœur `#FFFFFF` étendu + douille Cactus coupée en `Léger`).
- **(c) Sol/Anneau :** A `9.2` | B `9.4` (`0 ShockRing` sur `"H"`, gazon intact).
- **(d) Popups/HUD :** A `7.5` | B `8.9` (`SP_ShockStarburst` + `FB_PeaPop_4x4` + `0` collision HUD `800×360` ; bandeau texte inférieur désormais propre et détaché des dalles).
- **(e) Ambiance/Retour calme :** A `7.3` | B `8.9` (`0.40 s`, `CombatVFXProto` sans fuite `Trove`). *(Note doc : mettre à jour la phrase obsolète §5.1 de `F01_tir_normal.md` sur `MuzzleSparks`).*

### 4.2 Famille F02 — Tir spécial / explosif / zone (14 sous-cas)
- **2.1 Feu :** A `(7.8 / 8.0 / 8.1 / 8.0 / 8.1 = 8.00)` | B `(9.1 / 9.0 / 9.1 / 8.9 / 9.1 = 9.04)` — Flammes `FB_CartoonFireBlast_4x4` et cœur `#FFF0A8` désormais bien rendus sur `planche_F02 (1/2)`.
- **2.2 Gel :** A `(7.8 / 8.2 / 7.9 / 8.0 / 7.9 = 7.96)` | B `(9.1 / 9.2 / 9.2 / 9.0 / 9.1 = 9.12)`.
- **2.3 Acide :** A `(7.8 / 8.0 / 7.5 / 7.8 / 7.9 = 7.80)` | B `(8.9 / 9.0 / 8.6 / 8.8 / 8.9 = 8.84)` — Flaque désormais translucide sur `planche_F02 (1/2)`.
- **2.4 Toxique (`_v3`) :** A `(7.7 / 7.8 / 7.6 / 7.7 / 7.8 = 7.72)` | B `(8.9 / 8.8 / 8.8 / 8.6 / 8.9 = 8.80)` — Dual lime/violet + bulles + `"ANTI-SOIN"` net sur `planche_F02 (1/2)`, séparation complète de `BioToxique`.
- **2.5 Aimant :** A `(7.6 / 7.8 / 7.9 / 7.7 / 7.8 = 7.76)` | B `(9.0 / 9.4 / 8.9 / 9.1 / 9.1 = 9.10)` — Double arc sinusoïdal visible sur `planche_F02 (1/2)`.
- **2.6 Cristal :** A `(7.5 / 7.7 / 7.4 / 7.5 / 7.7 = 7.56)` | B `(8.8 / 9.1 / 8.6 / 8.8 / 9.0 = 8.86)` — Ricochet entre 2 zombies bien lisible sur `planche_F02 (2/2)`.
- **2.7 Sonic (`AnanasBass` & `OignonPleureur`) :** A `(7.6 / 7.4 / 7.6 / 7.6 / 7.6 = 7.56)` | B `(8.9 / 9.2 / 8.8 / 8.8 / 9.0 = 8.94)` — Larmes `SP_WaterDroplet_Clean` + lavande `#E4AEF5` propres sur `planche_F02 (2/2)` et `VFXProfiles`.
- **2.8 Popcorn :** A `(7.5 / 7.6 / 7.8 / 7.6 / 7.7 = 7.64)` | B `(8.7 / 8.7 / 8.8 / 8.6 / 8.8 = 8.72)`.
- **2.9 Rafflésia (`_v3`) :** A `(7.5 / 7.6 / 7.4 / 7.6 / 7.6 = 7.54)` | B `(8.8 / 8.9 / 8.6 / 8.6 / 8.9 = 8.76)` — Éventail propre de bulles + anneau recalibré hors du label.
- **2.10 Lotus (`_v2`) :** A `(7.4 / 7.6 / 7.4 / 7.5 / 7.6 = 7.50)` | B `(8.9 / 8.8 / 9.0 / 8.7 / 8.9 = 8.86)` — Hexagone prismatique + 3 `SP_PrismaticGlint` + `+20%` parfaitement distinct de `Cristal`.
- **2.11 Piment (`_v2`) :** A `(7.4 / 7.6 / 7.1 / 7.5 / 7.7 = 7.46)` | B `(8.8 / 8.8 / 9.1 / 8.7 / 8.8 = 8.84)` — 4 anneaux cardinaux `N/S/E/O` + `+25% NSEO` bien visibles.
- **2.12 BambouSniper :** A `(7.8 / 7.9 / 8.1 / 7.8 / 7.9 = 7.90)` | B `(9.1 / 9.2 / 8.9 / 8.9 / 8.9 = 9.00)` — Double cible traversée (`pierce=2`) visible.
- **2.13 MaisPopcorn (`_v2`) :** A `(7.5 / 7.6 / 7.6 / 7.7 / 7.7 = 7.62)` | B `(8.7 / 8.8 / 8.7 / 8.8 / 8.7 = 8.74)` — Rythme 4 tirs (`CHARGE 1/3..3/3`) + `1.25×` + 3 étoiles stun.
- **2.14 DioneeCroqueuse (`_v2`) :** A `(7.6 / 7.5 / 7.8 / 7.6 / 7.7 = 7.64)` | B `(9.0 / 8.8 / 9.0 / 8.8 / 8.9 = 8.90)` — `1` seul sprite horizontal `SP_ChompBiteArc` avec squash fermeture + 4 crocs `#A5FF37` + `4.5s`.

### 4.3 Famille F03 — Zombie touché
- **(a) Corps Zombie :** A `8.5` | B `9.3` (`SurfaceAppearance.Color` `0.075 s`, `0 Highlight`, `Bone.Transform` additif).
- **(b) Éclats d'impact :** A `8.2` | B `9.4` (`SP_ShardDiamond`, `SP_CrystalFacet_White` sur `S BRISE`, `SP_PrismaticGlint` sur `MIROIR`, volutes `>= 0.56` sur `FUMEE`, étincelles acier `CHEF METAL` tous implémentés & visibles sur `planche_F03`).
- **(c) Sol/Anneau :** A `8.8` | B `9.2` (`0 ShockRing` sur `"H"`).
- **(d) Popups/HUD :** A `8.4` | B `9.2` (badges PNG `IC_CritStarBadge` & `IC_ShieldBreak` nets rendus sur `planche_F03` et `CombatVFXProto`).
- **(e) Ambiance/Retour calme :** A `8.3` | B `9.1`.

### 4.4 Famille F04 — Zombie mort
- **(a) Corps KO :** A `8.3` | B `9.3` (shrink-pop `0.18 s`, `Gigogne 1->2` très expressif sur `planche_F04`).
- **(b) Particules :** A `8.2` | B `9.4` (`IC_CashSpark` + `SP_PrismaticGlint` sur `ZombieTresor`, `FB_PopcornBurst_4x4` rose sur `Gigogne`).
- **(c) Sol/Anneau :** A `8.4` | B `9.1` (double teinte lime/violet `#732DB9` sur `BarilTox`, zéro double événement).
- **(d) Popups/HUD :** A `8.2` | B `9.1` (`IC_CashSpark` à côté de `+$`, `"KO!"` sans emoji).
- **(e) Ambiance/Retour calme :** A `8.5` | B `9.2`.

### 4.5 Famille F05 — Boss & Mini-Boss
- **(a) Silhouette Boss :** A `7.0` | B `9.3` (`BossArrivalBeam` vertical + `FB_CartoonFireBlast_4x4` + `SP_PrismaticGlint`).
- **(b) Faisceau/Gravats :** A `7.2` | B `9.2` (gravats paraboliques `SP_ShardDiamond` + `BossShockBeam`).
- **(c) Sol/Télégraphe :** A `4.5` (**VETO :** `0` télégraphe sol Titan pendant `1.0 s`) | B `9.2` (télégraphe `2` cases bien visible + barre sombre lisible `TELEGRAPHE 2 CASES (1.0s)`).
- **(d) Popups/Vignette HUD :** A `7.0` (2 étoiles sans icône, pas de vignette montrée pour A) | B `9.1` (3 étoiles + `IC_CritStarBadge` sur `ETOURDIE!`, `BossVignetteOverlay` `>= 0.76 / >= 0.86` validée sans cacher aucun bouton `800×360`).
- **(e) Ambiance/Retour calme :** A `6.8` | B `9.1`.
