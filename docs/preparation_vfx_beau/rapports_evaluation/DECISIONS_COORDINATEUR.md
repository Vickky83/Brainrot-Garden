# Décisions d'Arbitrage du Coordinateur — Préparation VFX Isolée (Milestone M4)

> **Rôle :** Coordinateur & Rédacteur Livrable Matin (`M4`) • **Date :** `2026-12-18`  
> **Référentiels :** `CHARTE_JUICE_VFX_ANIMATIONS.md` (Niveau 4 « Abusé Contrôlé », Profil `"B"`), `CRITIQUE_JUGE_F01_F05_V2.md`, `CRITIQUE_JUGE_F06_F10_V2.md`, `AUDIT_TECHNIQUE_F01_F10_V2.md`.  
> **Périmètre :** Arbitrage final `A vs B` sur **`10/10` familles (`F01`–`F10`)** et **`14/14` sous-cas `F02`**, après vérification de neutralité (zéro `[RETENU]` prématuré avant M4) et intégration des **5 correctifs techniques V2**.

---

## 1. Décision Globale d'Arbitrage

Après examen comparatif complet des fiches (`familles/F01..F10.{md,json}`), des 4 prototypes Luau (`prototypes/*.luau`), des 11 planches visuelles re-rendues (`planches/planche_*.png`), des 34 textures finales (`textures/TEXTURES_MANIFEST.json`) et des audits Round 1 → Round 2 :

- **Décision unanime : `Agent B` (`_v2` / `_v3`) est retenue sur `10/10` familles (`F01` à `F10`) et `14/14` sous-cas `F02`.**
- **Scores Round 2 des candidates retenues :** **`8.72` à `9.24 / 10`** (contre `6.50` à `8.44 / 10` pour Agent A).
- **Candidates rejetées pour VETO maintenu :** **`F05 A`** (`6.50/10`, absence de télégraphe sol Titan `1.0 s`) et **`F09 A`** (`7.06/10`, effet plat/sobre sans anneaux orbitaux ni traînée boostée sur 4 s).
- **Candidates A saines mais non retenues :** `F01 A`, `F02 A (14/14)`, `F03 A`, `F04 A`, `F06 A`, `F07 A`, `F08 A`, `F10 A` — archivées intégralement dans `candidates_rejetees/` avec les itérations Round 1 vetoées (`B_v1`, `B_v2` pré-refonte) et les 13 sources Nano Banana 3 rejetées.

---

## 2. Tableau Récapitulatif des Verdicts & Décisions (`F01`–`F10`)

| Famille | Moy. A (`/10`) | Moy. B (`/10`) | Verdict Juge (A / B) | Audit Tech V2 | Décision M4 | Justification synthétique |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **F01 — Tir normal** | `7.96` | **`9.10`** | `PASS` / `PASS` | `PASS` | **Retenir `B`** | Aiguilles `VelocityParallel` `SP_ShardDiamond` + flash `SP_ShockStarburst` ; `0 ShockRing` sur `"H"`, `0` shake, `0` carré blanc. |
| **F02 — Tir spécial (`14` sous-cas)** | `7.46–8.00` | **`8.72–9.12`** | `PASS` / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B` (`14/14`)** | `Toxique`/`BioToxique` isolés (`_v3`), `OignonPleureur` dédié, `4` anneaux `Piment`, hexagone `+20 %` `Lotus`, rythme 4 tirs `MaisPopcorn`, `SP_ChompBiteArc` `emitCount=1` horizontal `Dionee`. |
| **F03 — Zombie touché** | `8.44` | **`9.24`** | `PASS` / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B`** | `6` impacts distincts (`H`, `Crit`, `S` bloqué/brisé, `ChefMetal`, `Miroir`, `Fumee >= 0.56`), badges PNG nets sans emoji, `0 Highlight`, flash `0.075 s`. |
| **F04 — Zombie mort** | `8.32` | **`9.22`** | `PASS` / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B`** | Shrink-pop `0.18 s`, `IC_CashSpark` + `SP_PrismaticGlint` sur `ZombieTresor`, `BarilTox` dédupliqué lime/violet, scission `Gigogne 1->2`. |
| **F05 — Boss & Mini-Boss** | `6.50` | **`9.18`** | **`VETO`** / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B_v2`** | **Seule éligible** (`A` vetoée). Colonne arrivée `0.42 s`, télégraphe Titan `2` cases lisible, `3` étoiles + `IC_CritStarBadge`, vignette `>= 0.76/0.86`. |
| **F06 — Herbe criarde** | `7.56` | **`9.06`** | `PASS` / `PASS` | `PASS` | **Retenir `B_v2`** | `2` billboards fusionnés (`-50 %` charge mobile), `10/10` herbes synchronisées (`CramponPousse 50 %`, `TruffeRoi` flip `45 %` en vol, restore `0.0000 st`). |
| **F07 — Récompenses** | `7.80` | **`9.12`** | `PASS` / `PASS` | `PASS` | **Retenir `B_v2`** | Faisceau `LootCapsule` fin translucide `1.90->0.65`, double anneau gyroscopique cyan `⚙️`, pulse HUD `UIScale` caché + debounce `0.24 s` `<= 1.26×`, `isOwner==true`. |
| **F08 — Labo 3D** | `7.80` | **`9.16`** | `PASS` / `PASS` | `PASS` | **Retenir `B_v2`** | `0 ParticleEmitter` en `ViewportFrame`, anneaux évidés `VFXMesh_ShockRing`, éclats `VFXMesh_ImpactBurst`, soudure `GraftBridge_*`, `6` pilules `800×360`. |
| **F09 — Coup de Jus `4.0 s`** | `7.06` | **`9.20`** | **`VETO`** / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B_v2`** | **Seule éligible** (`A` vetoée). `2` anneaux orbitaux `±18°`, `FB_JuiceOverdrive_4x4` `<= 45/s` parcelle, `TR_SonicRibbon`, fin `0.25+0.14 s`, `0 Highlight`, `Plant_Fertilize`. |
| **F10 — Météo & Frutiger Aero** | `8.18` | **`9.02`** | `PASS` / `PASS` | `PASS_WITH_WARNINGS` → **Corrigé M4** | **Retenir `B_v2`** | `0 Texture=""`, bulles glossy translucides `Y=6..18`, terrain mat-velouté `0.72..0.92` (`Metalness=0`), `catEm` coupé en `Léger`, clamp `<= 34/15`. |

---

## 3. Résolution des 5 Correctifs Mineurs V2 (Intégrés dans `parametres_prets_a_integrer/`)

Conformément à `AUDIT_TECHNIQUE_F01_F10_V2.md`, `CRITIQUE_JUGE_F01_F05_V2.md` et `CRITIQUE_JUGE_F06_F10_V2.md`, les 5 points résiduels sont **intégralement résolus** dans `VFX_PARAMETRES_COMPLETS.json` et `VFX_TABLE_LUAU_PRETE.luau` sans altérer les fichiers Round 1/2 :

1. **`(a)` `UIScale` Popups Monde & HUD (`F02`, `F03`, `F04`, `F05`) :**
   - Tout `BillboardGui` monde prioritaire (Crit, Bris de bouclier, KO!, Étourdie!) est désormais plafonné à **`UIScale <= 1.25`** (pic `1.25×` au lieu de `1.32×`, conforme à Charte §3.8).
   - Tout pulse de badge HUD (`F07`, `F09`) reste strictement **`<= 1.26×`** via `UIScale` mis en cache et debounce `0.24 s`.
2. **`(b)` Bulles Frutiger Aero Tintables & `overlapScale` (`F10`) :**
   - Tout émetteur tintable sous `ColorSequence` utilise **`FB_FrutigerBubbles_White_4x4.png`** (`magenta_halo_pixels = 0`, `#FFFFFF` pur) — tout en notant que `FB_FrutigerBubbles_4x4.png` irisé a lui aussi été ramené à `magenta_halo_pixels = 0` dans `TEXTURES_MANIFEST.json` final.
   - En qualité `Leger`, `overlapScale` en double météo (Locale + Globale) est strictement aligné sur **`0.55`** avant le clamp final `<= 15/s` (et `0.65` en `Eleve` avant le clamp `<= 34/s`).
3. **`(c)` Manifeste `FB_JuiceOverdrive_4x4.png` (`F09`, `F08`) :**
   - Documenté explicitement dans les tables finales : grille `4×4` `1024×1024` comportant **`15` frames actives (`0..14`) et `empty_frames = [15]`** (la dernière cellule est volontairement vide en fin de `OneShot` pour une extinction nette sans coupure sèche).
4. **`(d)` Nettoyage Orbital `F09` :**
   - Le `Trove` portant les 2 anneaux orbitaux `VFXMesh_ShockRing` (`±18°`) et l'aura `FB_JuiceOverdrive_4x4` doit être explicitement lié à **`plantModel.Destroying`** (en plus du nettoyage normal à `4.22 s`) afin d'éviter tout anneau orphelin si une plante est détruite ou déracinée pendant les `4.0 s`.
5. **`(e)` Corrections Documentaires des Fiches Sources (sans réécriture destructive des fichiers Round 2) :**
   - *`F01_tir_normal.md` §5.1–5.2 (l.181, l.189) :* la mention résiduelle de `MuzzleSparks` sans texture sur A est obsolète ; le prototype `F01_05_CombatVFXProto.luau` (l.587–632) et `planche_F01` utilisent bien `SP_ShardDiamond` et `FB_MuzzleStar_4x4`.
   - *`F05_boss_miniboss.md` §5.2 (l.169) :* la mention `A (PASS)` est obsolète ; l'arbitrage officiel entérine **`F05 A : VETO`** (absence persistante de télégraphe sol Titan `1.0 s`).
   - *Notes mineures complémentaires (`F06`, `F07`, `F09`) :* dans `F06 §6.1` les moyennes officielles Round 2 sont `7.56 / 9.06` ; dans `F07` le faisceau retenu est unifié à **`Width0 = 1.90 -> Width1 = 0.65`**, hauteur **`22 st`** ; dans `F09` le `SP_PrismaticGlint` secondaire à `2/s` en sustain est volontairement omis en production (conservé uniquement en micro-accent activation si budget disponible) pour garantir le plafond parcelle **`<= 45/s` (`Eleve`) / `<= 22/s` (`Leger`)**.
