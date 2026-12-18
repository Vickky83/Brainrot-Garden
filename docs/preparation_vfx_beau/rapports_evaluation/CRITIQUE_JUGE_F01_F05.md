# Rapport Critique Zone par Zone & Juge Beauté/Fun (avec Droit de VETO) — Familles F01–F05

> **Rôle :** Agent Critique Zone par Zone + Agent Juge Beauté/Fun (Droit de VETO) — **Audit indépendant *cold-start***  
> **Périmètre :** Familles `F01`, `F02` (14 sous-cas complets), `F03`, `F04`, `F05` — Candidates **A** & **B**, planches M2 (`planche_F01`..`planche_F05`), prototypes Luau (`F01_05_VFXProfiles.luau`, `F01_05_CombatVFXProto.luau`) et textures finales associées.  
> **Posture d'audit :** Aucun label provisoire `[RETENU]` figurant dans les titres des planches ou les fiches n'a été accepté comme acquis.

---

## 0. Alertes Critiques Transversales (Gouvernance, Planches, Code & Textures)

### 0.1 Biais prématuré `[RETENU]` sur les planches M2 (Alerte Gouvernance)
Cinq des six planches visuelles M2 affichent un verdict **`RETENU`** avant l'arbitrage officiel du Coordinateur :
1. `planche_F01_tir_normal.png` → En-tête droite : `AGENT B (RETENU) : DIRECTIONNEL GW2`
2. `planche_F02_elements_feu_gel_acide_tox_aimant.png` → Sous-titre : `Agent A (haut) vs Agent B Retenu (bas, incluant Toxique B_v2 sans brouillard)`
3. `planche_F03_zombie_touche.png` → En-tête droite : `AGENT B (RETENU) : CONTRASTE GW2`
4. `planche_F04_zombie_mort.png` → En-tête droite : `AGENT B (RETENU) : VANQUISH GW2`
5. `planche_F05_boss_miniboss.png` → En-tête droite : `AGENT B (RETENU) : BOSS & TELEGRAPHE TITAN`
- Seule `planche_F02_plantes_...png` reste neutre (`A | B`). **Action exigée :** retirer toute mention `(RETENU)` des maquettes avant validation finale par le Coordinateur et par Victoria.

### 0.2 Défauts de lisibilité & fidélité observés sur les 6 planches (`800×360`)
- **`planche_F01_tir_normal.png` :** Le projectile + `TR_CleanStreak` est représenté comme un gros tube cylindrique vert pâle opaque reliant plante et zombie (sans effilement `WidthScale 1 -> 0`) ; le texte inférieur `0 ShockRing sur H | ...` chevauche la bordure des dalles vertes.
- **`planche_F02_elements_feu_gel_acide_tox_aimant.png` :**
  - `1. FEU` n'affiche aucune flamme `FB_CartoonFireBlast_4x4` ni cœur blanc-jaune (`gw2-01`), seulement un anneau pêche/blanc et 3 petits éclats gris-pêche.
  - `3. ACIDE` affiche un disque plein pâle presque identique en A et B (risque visuel d'occultation du gazon si rendu trop opaque), sans gouttes ni anneau cranté.
  - `4. TOXIQUE (B_v2)` est **quasi invisible/fade** : un anneau beige pâle sans bulle lime `#AEFF4E` ni spore violette `#AE44E2`, indiscernable entre A et B.
  - `5. AIMANT` dessine un ruban droit rigide en B au lieu du double arc sinusoïdal (`CurveSize ±1.4`).
- **`planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png` :**
  - `CRISTAL` et `LOTUS` sont visuellement **indiscernables** (simple anneau gris-blanc autour du zombie, 0 prisme/glint visible).
  - `POPCORN` et `MAIS POPCORN` sont **pixel-pour-pixel identiques** (même plante jaune, même anneau, même mini burst 3 pétales, 0 étoile de stun, 0 projectile `1.25×` au 4e tir).
  - `RAFFLESIA` montre un triangle horizontal jaune-gris plat identique en A et B, et l'anneau violet coupe le bandeau `RAFFLESIA (A | B)`.
  - `PIMENT` est identique en A et B (barre saumon plate + anneau jaune autour du Piment sans visualiser le buff cardinal des 4 voisins `N/S/E/O`).
  - `DIONEE` montre des losanges roses verticaux au lieu de mâchoires courbes.
- **`planche_F03_zombie_touche.png` :** Aucune icône PNG `IC_CritStarBadge` / `IC_ShieldBreak` n'est affichée à côté de `CRIT 72!` et `BRISE!` ; les archétypes `ChefMetal`, `Miroir` et `Fumee` sont absents ; les labels inférieurs mordent sur les anneaux.
- **`planche_F04_zombie_mort.png` :** `+$` n'affiche pas `IC_CashSpark` (les pièces sont des sphères beiges) ; `BarilTox` n'a pas sa teinte secondaire violette `#732DB9`.
- **`planche_F05_boss_miniboss.png` :** Le label `TELEGRAPHE 2 CASES (1.0s)` est **blanc sur beige pâle** (contraste insuffisant sur `800×360`) et coupé par l'anneau du Titan ; `ETOURDIE!` n'affiche que 2 hexagones beiges (au lieu de 3 étoiles + badge) et ne diffère pas entre A et B ; aucune simulation de `BossVignetteOverlay` (`Transparency >= 0.76`) sur le cadre HUD.

### 0.3 Écarts critiques dans les prototypes Luau & Textures
1. **`F01_05_CombatVFXProto.luau` (décalage prototype vs fiches) :**
   - `emitBurst` (l.244–271) ne définit **aucune `Texture`**, **aucun `FlipbookLayout`**, ni `VelocityParallel` → le prototype émet des carrés blancs Roblox génériques !
   - `ProtoF02Beam` (l.443–452) n'assigne **aucune `beam.Texture`** (reproduisant l'oubli diagnostiqué dans `VFXManager.luau`).
   - `PlayF03ZombieHit`, `PlayF04ZombieDeath` et `PlayF05BossEvent` ignorent complètement `currentCandidate` (`A` vs `B`) et omettent `IC_CritStarBadge`/`IC_ShieldBreak` (`ImageLabel`), `ChefMetal`/`Miroir`/`Fumee`, `BossArrivalBeam`, `BossVignetteOverlay` et les 3 étoiles de stun.
   - **Fuite mémoire `Trove` :** `rootTrove:AddInstance(part)` + `Debris:AddItem(part)` (l.188–189, l.209–216, l.235–241) et `rootTrove:AddThread(newThread)` (l.377) accumulent indéfiniment des entrées dans `rootTrove._items` si `ResetToCalm()` n'est pas appelé, et `flashOriginals[zombieModel]` n'est pas nettoyé sur `zombieModel.Destroying`.
2. **Contradiction texture/spec sur `SP_ChompBiteArc.png` (`DioneeCroqueuse`) :**
   - L'inspection visuelle de `textures/finales/sprites/SP_ChompBiteArc.png` prouve que le sprite contient **déjà les deux mâchoires (supérieure et inférieure)** formant une gueule ouverte vers la droite.
   - La fiche `F02_tir_special_zone.md` (l.210) et `F01_05_VFXProfiles.luau` (`TEXTURE_CATALOG.SP_ChompBiteArc`, `emitCount = 2`) demandent d'émettre **2** sprites pivotés à `±180°`, ce qui superposerait deux doubles-mâchoires en croix incohérente !
3. **Doublon `Popcorn` (2.8) vs `MaisPopcorn` (2.13) & `Toxique` (2.4) vs `Rafflesia` (2.9) :**
   - Dans `F01_05_VFXProfiles.luau`, `Popcorn` et `MaisPopcorn` sont quasi identiques (seul `coreColor` varie de `219` à `215` sur le canal bleu).
   - `Toxique` (l.381) référence `FB_HealLeafCross_4x4` (réservé à la synergie `BioToxique`) au lieu d'un marqueur propre d'anti-soin.

---

## 1. Synthèse des Scores, Verdicts & VETOs (F01–F05)

| Famille / Sous-cas | Moy. A (`/10`) | Moy. B (`/10`) | Verdict Juge A | Verdict Juge B | Action / Polish `_v2` avant sélection Coordinateur |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **F01 — Tir normal** | `6.70` | `8.70` | **VETO** | **PASS** | A : carrés blancs non texturés + plat. B : corriger `CombatVFXProto` (vraies textures) + planche trail effilé. |
| **F02.1 — Feu (`Bomba "X"`)** | `7.90` | `8.90` | **PASS** | **PASS** | Refaire vignette planche B avec flammes `FB_CartoonFireBlast_4x4` + cœur `#FFF0A8` visibles. |
| **F02.2 — Gel (`MentheChill`)** | `7.90` | `9.10` | **PASS** | **PASS** | Solide (`gw1-x1`/`gw2-x1`), aucune fuite ni occlusion. |
| **F02.3 — Acide (`ChampiAcide`)** | `7.70` | `8.70` | **PASS** | **PASS** | Rendre la flaque translucide sur la planche (éviter l'aspect disque plein). |
| **F02.4 — Toxique (`BioToxique`/DoT)** | `6.00` | `6.90` *(B_v2)* | **VETO** | **VETO** | **Polish `_v3` requis** : B_v1 VETO (brouillard), B_v2 trop fade/invisible sur planche & confondu avec `BioToxique`. Ajouter signature anti-soin lisible. |
| **F02.5 — Aimant (`OrchideeAimant`)** | `7.70` | `8.90` | **PASS** | **PASS** | Planche B : montrer le double arc sinusoïdal `±1.4` (pas une barre droite). |
| **F02.6 — Cristal (`LotusCristal`/ricochet)** | `7.40` | `8.50` | **PASS** | **PASS** | Planche B : montrer le ricochet anguleux `TR_BeamTexture` + `SP_PrismaticGlint`. |
| **F02.7 — Sonic (`AnanasBass`/`Oignon`)** | `6.50` | `8.50` | **VETO** | **PASS** *(polish `_v2`)* | A trop générique. B très bon pour `AnanasBass` 3 lignes ; expliciter paramètres dédiés `OignonPleureur` (larmes `#E4AEF5` + `SP_WaterDroplet_Clean`). |
| **F02.8 — Popcorn (AoE stun)** | `7.60` | `8.60` | **PASS** | **PASS** | Bon punch comic ; conserver exclusivement pour l'AoE générique. |
| **F02.9 — Rafflésia (`RafflesiaToxique`)** | `5.80` | `6.80` *(B_v2)* | **VETO** | **VETO** | **Polish `_v3` requis** : triangle plat jaune-gris moche sur planche A/B et anneau qui coupe le texte. Remplacer par cône de bulles `FB_AcidToxicBubble_4x4` + `TR_AcidTrail`. |
| **F02.10 — Lotus (`LotusCristal` zone)** | `5.90` | `6.70` *(B)* | **VETO** | **VETO** | **Polish `_v2` requis** : indiscernable de Cristal/Gel sur planche. Ajouter anneau pétales/hexagone prismatique + signe `+20 %` dégâts / lévitation `SP_PrismaticGlint`. |
| **F02.11 — Piment (`PimentTurbo`)** | `6.40` | `8.10` | **VETO** | **PASS** *(polish `_v2`)* | A trop générique et sans lecture cardinale. B bon sur fiche ; corriger la planche pour montrer le buff sur les 4 voisins `N/S/E/O` et le rouge `#FF3E2E`. |
| **F02.12 — Bambou Sniper (`BambouSniper`)** | `7.80` | `8.80` | **PASS** | **PASS** | Contrastes nets ; montrer la double traversée (`pierce = 2`) sur la planche. |
| **F02.13 — Maïs Popcorn (`MaisPopcorn`)** | `6.00` | `6.80` | **VETO** | **VETO** | **Polish `_v2` requis** : doublon exact de `2.8 Popcorn` sur planche et dans `VFXProfiles`. Ajouter charge dorée tirs 1→3 + grain `1.25×` au 4e tir + étoiles stun. |
| **F02.14 — Dionée (`DioneeCroqueuse`)** | `6.30` | `6.60` | **VETO** | **VETO** | **Polish `_v2` requis** : contradiction critique avec `SP_ChompBiteArc.png` (déjà double mâchoire → `emitCount = 2` à `±180°` est cassé !). Passer à `emitCount = 1` + squash de fermeture. |
| **F03 — Zombie touché** | `8.20` | `9.00` | **PASS** | **PASS** | B très fort (`6` réactions distinctes) ; afficher `IC_CritStarBadge`/`IC_ShieldBreak` + `ChefMetal`/`Miroir`/`Fumee` sur planche & proto. |
| **F04 — Zombie mort** | `8.10` | `9.10` | **PASS** | **PASS** | B excellent (`Gigogne 1->2`, `IC_CashSpark`) ; corriger visuel pièces & anneau violet `BarilTox` sur planche. |
| **F05 — Boss & Mini-Boss** | `6.50` | `8.90` | **VETO** | **PASS** *(polish `_v2`)* | A VETO : aucun télégraphe sol Titan (`1.0 s` injuste sur mobile). B PASS ; améliorer contraste label `TELEGRAPHE` + 3 étoiles stun + preview vignette. |

---

## 2. Évaluations Détaillées Zone par Zone & Verdicts Juge

### 2.1 Famille F01 — Tir normal de plante (`PistoSigma`, `CactusTungTung`, `TournesolSkibidi`, `NoixGigaChad`)

| Zone | Score A | Score B | Critique détaillée (A vs B) |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source (`Muzzle`)** | `6.0/10` | `9.0/10` | **A :** conserve des `MuzzleSparks` sans texture (carrés blancs Roblox) et une petite étoile plate sur la planche. **B :** associe `FB_MuzzleStar_4x4` (très propre) à `3` aiguilles `SP_ShardDiamond` orientées `VelocityParallel` (cône `22°`), donnant le punch sec de `gw1-02`/`bfn-01`. *(Attention dans le proto Luau : `emitBurst` oublie d'assigner ces textures).* |
| **(b) Projectile / Traînée** | `6.5/10` | `8.6/10` | **A :** `TR_CleanStreak` trop monotone (`WidthScale 0.9->0`). **B :** cœur `#FFFFFF` contrasté (`0..0.28`) + micro-douille sur `CactusTungTung`. **Défaut planche F01 :** A et B affichent un tube opaque épais reliant plante et zombie au lieu d'une traînée fuselée courte (`0.16–0.17 s`). |
| **(c) Sol / Anneau / Flaque** | `9.0/10` | `9.2/10` | Respect exemplaire de `allowGroundRingNormalShot = false` (`0 ShockRing` sur `"H"`) et `0` secousse caméra. Aucun masquage du terrain vert. |
| **(d) Popups / HUD** | `6.5/10` | `8.2/10` | **A :** `ImpactSparks` reste non texturé (carrés) et pas de flash comic. **B :** `SP_ShockStarburst` + `FB_PeaPop_4x4` + `SP_ShardDiamond` sans recouvrir les boutons `800×360`. Sur la planche, le label inférieur mord sur les dalles. |
| **(e) Arrière-plan / Retour calme** | `5.5/10` | `8.5/10` | En jeu, retour au calme `< 0.40 s` (`Motor6D.C0` à `0.395 s`). Mais dans `F01_05_CombatVFXProto.luau`, `rootTrove` fuit des références jusqu'à `ResetToCalm()`. |
| **Moyenne** | **`6.70/10`** | **`8.70/10`** | **Écart net en faveur de B.** |

- **Verdict Juge Beauté/Fun :**
  - **Candidate A : `VETO`** — Laisser des particules `MuzzleSparks`/`ImpactSparks` sans texture (carrés blancs Roblox) en Niveau 4 est visuellement sale et en deçà des standards Brainrot Garden.
  - **Candidate B : `PASS`** — Vraie personnalité *Garden Warfare* nerveuse sans voler la vedette aux capacités spéciales. Exige de câbler réellement les textures dans `CombatVFXProto` et de corriger l'aspect "tube opaque" sur `planche_F01`.

---

### 2.2 Famille F02 — Tir spécial / explosif / zone (14 sous-cas)

#### Sous-cas 2.1 — Feu (`Element = "Feu"` + `BombaBrainrot` `"X"`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.5`** (lancer `Muzzle_Throw` + mèche `FB_CartoonFireBlast_4x4`) vs **B `9.0`** (`SP_ShockStarburst` + cœur blanc-jaune `#FFF0A8` + anticipation `0.074 s`).
  - *(b) Projectile/Traînée :* **A `8.0`** (cloche `5.8 st` + `TR_CleanStreak`) vs **B `8.8`** (étincelles mèche `Rate 16`/`8` + `8` traits `SP_ShardDiamond` `VelocityParallel`).
  - *(c) Sol/Anneau :* **A `8.0`** (double `ShockRing` `0.38/0.28 s`) vs **B `9.0`** (ajoute `FB_ShockRingCartoon_4x4` cranté tout en réduisant l'opacité des flammes périphériques pour garder le zombie visible).
  - *(d) Popups/HUD :* **A `8.0`** / **B `8.8`** (`0` occlusion HUD `800×360`, micro-shake `0.28` coupé à `0` en `Léger`).
  - *(e) Ambiance/Retour calme :* **A `8.0`** / **B `8.9`** (dissipation `0.40 s`, zéro fumée grise opaque). *Remarque planche :* `1. FEU` sur `planche_F02 (1/2)` ne montre pas du tout `FB_CartoonFireBlast_4x4` ni le cœur lumineux.
- **Verdict Juge :** **A `PASS` (`7.90/10`)** | **B `PASS` (`8.90/10`)**.

#### Sous-cas 2.2 — Gel (`Element = "Gel"` + `MentheChill` + `IsFrozen`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.8`** (`FB_IceCristalShatter_4x4` 2 part.) vs **B `9.1`** (`3` part. + `4` facettes `SP_CrystalFacet_White`).
  - *(b) Projectile/Traînée :* **A `8.2`** / **B `9.2`** (`TR_GelTrail` sans couture corrige l'absence de traînée gel).
  - *(c) Sol/Anneau :* **A `7.8`** / **B `9.2`** (micro-anneau givre translucide `0.45 -> 1` déclenché **uniquement** à l'entrée en `IsFrozen`, zéro spam `"H"`).
  - *(d) Popups/HUD :* **A `8.0`** / **B `9.0`** (`Bone.Transform` `chillShiver` lisible sans texte ni `Highlight`).
  - *(e) Ambiance/Retour calme :* **A `7.7`** / **B `9.0`** (`Rate 6/3` léger, zombie non masqué).
- **Verdict Juge :** **A `PASS` (`7.90/10`)** | **B `PASS` (`9.10/10`)**.

#### Sous-cas 2.3 — Acide (`Element = "Acide"` + `ChampiAcide`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.8`** (écrasement chapeau `0.074 s` + double canon `Muzzle_L/R`) vs **B `8.8`** (idem + couronne `FB_AcidToxicBubble_4x4`).
  - *(b) Projectile/Traînée :* **A `8.0`** (`TR_AcidTrail` `0.20 s`) vs **B `8.9`** (`TR_AcidTrail` + `5` gouttes gravitaires `-12 Y`).
  - *(c) Sol/Anneau :* **A `7.2`** (disque `VFXAcidPuddle` un peu lisse) vs **B `8.4`** (flaque `0.56 -> 1` + anneau cranté `FB_ShockRingCartoon_4x4`, max `4.2 st`). *Défaut planche :* le disque acide paraît presque opaque.
  - *(d) Popups/HUD :* **A `7.8`** / **B `8.7`**.
  - *(e) Ambiance/Retour calme :* **A `7.7`** / **B `8.7`** (`0.38–0.42 s`, zéro nuage opaque).
- **Verdict Juge :** **A `PASS` (`7.70/10`)** | **B `PASS` (`8.70/10`)**.

#### Sous-cas 2.4 — Toxique (Anti-soin & DoT `BioToxique` / `RafflesiaToxique`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `6.0`** (réutilise 2 bulles génériques sans caractère) vs **B_v2 `7.0`** (4 bulles bicolores `#AEFF4E -> #AE44E2`, mais sur la planche on ne voit qu'un point violet sur la plante).
  - *(b) Projectile/Traînée :* **A `6.2`** / **B_v2 `7.2`** (`F01_05_VFXProfiles` mélange `FB_HealLeafCross_4x4` de la synergie `BioToxique` dans `Toxique`).
  - *(c) Sol/Anneau :* **A `5.8`** / **B_v2 `6.5`** (sur la planche, l'anneau est beige terne, sans aucun contraste lime/violet !).
  - *(d) Popups/HUD :* **A `6.0`** / **B_v2 `6.8`** (aucun indicateur visuel clair sur mobile `800×360` signifiant « Anti-Soin actif `4.0 s` »).
  - *(e) Ambiance/Retour calme :* **A `6.0`** / **B_v2 `7.0`** (`B_v1` avait un nuage opaque de 12 part. / `1.2 s` ; `B_v2` élimine le brouillard mais tombe dans l'excès inverse : fade et quasi invisible).
- **Verdict Juge :** **A : `VETO`** (fade, confondu avec Acide et BioToxique) | **B_v1 : `VETO`** (brouillard opaque) | **B_v2 : `VETO` — Polish `_v3` requis** : dissocier `BioToxique` de `Toxique` pur dans `VFXProfiles`, afficher 3–4 bulles bicolores nettes `#AEFF4E`/`#AE44E2` sur le zombie + un mini anneau sol lime/violet + un tag/icône anti-soin discret sans brouillard.

#### Sous-cas 2.5 — Aimant (`OrchideeAimant` + synergie `AimantCristal`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.5`** / **B `8.9`** (`Orb_Top` aspiration + `FB_MagnetGlitchArc_4x4` sur le bouclier arraché).
  - *(b) Projectile/Traînée :* **A `7.8`** (corrige l'absence de `TR_BeamTexture` l.2931) vs **B `9.2`** (double `Beam` sinusoïdal `CurveSize ±1.4`, `TextureSpeed = -4.0` aspirant vers la plante — excellente idée ! *La planche doit montrer cette sinusoïde au lieu d'une barre droite*).
  - *(c) Sol/Anneau :* **A `7.8`** / **B `8.8`** (`0` anneau inutile, sol dégagé).
  - *(d) Popups/HUD :* **A `7.7`** / **B `8.8`** (mini flash `IC_ShieldBreak` sur arrachage).
  - *(e) Ambiance/Retour calme :* **A `7.7`** / **B `8.8`** (`0.34 s`).
- **Verdict Juge :** **A `PASS` (`7.70/10`)** | **B `PASS` (`8.90/10`)**.

#### Sous-cas 2.6 — Cristal (`LotusCristal` éclats + `AimantCristal` ricochet)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.4`** / **B `8.6`** (`SP_PrismaticGlint` irisé aux nœuds de ricochet).
  - *(b) Projectile/Traînée :* **A `7.6`** (corrige `SynergyPrismBeam` `nil` l.3510) vs **B `8.9`** (`Beam` cyan→blanc→lavande + `3` facettes `SP_CrystalFacet_Prism`).
  - *(c) Sol/Anneau :* **A `7.2`** / **B `8.2`** (sur la planche, `CRISTAL` affiche un anneau gris générique qui ne montre pas le ricochet entre 2 zombies).
  - *(d) Popups/HUD :* **A `7.4`** / **B `8.4`**.
  - *(e) Ambiance/Retour calme :* **A `7.4`** / **B `8.4`** (`0.35 s`).
- **Verdict Juge :** **A `PASS` (`7.40/10`)** | **B `PASS` (`8.50/10`)** *(mettre à jour la planche pour illustrer le ricochet `<= 10 st` + `SP_PrismaticGlint`)*.

#### Sous-cas 2.7 — Sonic (`AnanasBass` 3 lignes + `OignonPleureur` + `ControleSonique`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `6.5`** / **B `8.6`** (`AnanasBass` or `#FFC426` / cyan `#4EEAFF`, anticipation `0.075 s`).
  - *(b) Projectile/Traînée :* **A `6.0`** (pas de propagation sur 3 lignes!) vs **B `9.0`** (triple arc `Beam` `TR_SonicRibbon` balayant les 3 lignes en `0.34 s` + `FB_SonicPulseRing_4x4`). *Point faible B :* `OignonPleureur` (larmes `#E4AEF5` + `SP_WaterDroplet_Clean`) n'a pas sa fiche paramètres dédiée dans `F01_05_VFXProfiles.luau` (juste un alias vers `Sonic` doré !).
  - *(c) Sol/Anneau :* **A `6.8`** / **B `8.4`** (ondes verticales + sol lisible `Transparency 0.22->1`).
  - *(d) Popups/HUD :* **A `6.6`** / **B `8.2`**.
  - *(e) Ambiance/Retour calme :* **A `6.6`** / **B `8.3`** (`0.40 s`).
- **Verdict Juge :** **A : `VETO`** (trop générique, ne traduit pas la mécanique 3 lignes d'`AnanasBass` ni les larmes d'`OignonPleureur`) | **B : `PASS` avec polish `_v2`** (séparer la palette/texture `OignonPleureur` `#E4AEF5` + `SP_WaterDroplet_Clean` dans `VFXProfiles` au lieu d'hériter du jaune `AnanasBass`).

#### Sous-cas 2.8 — Popcorn (Détonation AoE étourdissante générique `r = 4.5 st`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.4`** / **B `8.6`** (`SP_ShockStarburst` beurre/blanc + `FB_PopcornBurst_4x4`).
  - *(b) Projectile/Traînée :* **A `7.5`** / **B `8.6`** (`5` flocons popcorn rebondissants `-14 Y`).
  - *(c) Sol/Anneau :* **A `7.8`** / **B `8.7`** (`FB_ShockRingCartoon_4x4` `4.5 st`, `0` shake caméra).
  - *(d) Popups/HUD :* **A `7.6`** / **B `8.5`** (`2` mini étoiles stun `1.5 s`, bornées par `14` billboards en `Léger`).
  - *(e) Ambiance/Retour calme :* **A `7.7`** / **B `8.6`** (`0.36 s`).
- **Verdict Juge :** **A `PASS` (`7.60/10`)** | **B `PASS` (`8.60/10`)**.

#### Sous-cas 2.9 — Rafflésia (`RafflesiaToxique` souffle corrosif `+X`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `5.8`** / **B_v2 `6.8`** (sur la planche, aucun souffle organique net : juste un triangle plat beige-olive).
  - *(b) Projectile/Traînée :* **A `5.5`** / **B_v2 `7.0`** (sur le papier, `TR_AcidTrail` + `4` bulles `FB_AcidToxicBubble_4x4` `SpreadAngle 28°` est bon, mais absent du visuel de la planche et du prototype Luau).
  - *(c) Sol/Anneau :* **A `5.5`** / **B_v2 `6.4`** (l'anneau violet sur `planche_F02 (2/2)` déborde sur le bandeau texte `RAFFLESIA (A | B)`).
  - *(d) Popups/HUD :* **A `6.0`** / **B_v2 `6.8`**.
  - *(e) Ambiance/Retour calme :* **A `6.2`** / **B_v2 `7.0`**.
- **Verdict Juge :** **A : `VETO`** (cône opaque moche/confus, indiscernable de B sur la planche) | **B_v2 : `VETO` — Polish `_v3` requis** : remplacer le triangle plein de la maquette par un cône directionnel `+X` de `4` bulles `FB_AcidToxicBubble_4x4` bicolores `#AEFF4E`/`#AE44E2` + filets `TR_AcidTrail` (`Transparency >= 0.46`) et recadrer l'anneau sol hors du label.

#### Sous-cas 2.10 — Lotus (`LotusCristal` zone amplificatrice `+20 %` + slow `3.0 s`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `5.8`** / **B `6.8`** (sur la planche, rien ne distingue `LOTUS` de `CRISTAL`).
  - *(b) Projectile/Traînée :* **A `6.0`** / **B `6.8`** (`TR_GelTrail` générique ; pas de lévitation `SP_PrismaticGlint` visible sur la planche).
  - *(c) Sol/Anneau :* **A `5.6`** / **B `6.5`** (simple cercle gris-blanc fade qui n'exprime ni un lotus, ni un prisme, ni une zone d'amplification `+20 %`).
  - *(d) Popups/HUD :* **A `6.0`** / **B `6.6`**.
  - *(e) Ambiance/Retour calme :* **A `6.1`** / **B `6.8`**.
- **Verdict Juge :** **A : `VETO`** (complètement fade/générique) | **B : `VETO` — Polish `_v2` requis** : créer une vraie signature de zone amplificatrice lisible sur `800×360` (anneau double/hexagonal cyan-lavande translucide `Transparency 0.58`, `3` éclats `SP_PrismaticGlint` en lévitation lente `+0.4..1.2 st` et micro-icône/aura montante `+20%` pour ne jamais le confondre avec `2.6 Cristal`).

#### Sous-cas 2.11 — Piment (`PimentTurbo` tir rapide + aura cardinale `+25 %`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `6.2`** / **B `8.2`** (B décrit des flammèches montantes `FB_CartoonFireBlast_4x4` `#FF3E2E`/`#FFD428`, mais la planche montre une barre saumon terne).
  - *(b) Projectile/Traînée :* **A `6.4`** / **B `8.4`** (`TR_CleanStreak` chaud + braises `SP_ShardDiamond`).
  - *(c) Sol/Anneau :* **A `6.0`** (ne montre pas la portée cardinale) / **B `7.8`** (sur le papier : anneaux fins sur les `4` voisins `N/S/E/O` ; sur la planche : un seul anneau jaune autour du Piment, identique entre A et B !).
  - *(d) Popups/HUD :* **A `6.6`** / **B `8.0`**.
  - *(e) Ambiance/Retour calme :* **A `6.8`** / **B `8.1`** (`0.36 s`).
- **Verdict Juge :** **A : `VETO`** (fade, aucune lecture des 4 cases voisines) | **B : `PASS` avec polish `_v2` obligatoire** sur la planche et `CombatVFXProto` pour visualiser l'aura sur les **4 voisins cardinaux (`N/S/E/O`)** et le rouge vif `#FF3E2E`.

#### Sous-cas 2.12 — Bambou Sniper (`BambouSniper` perforant `speed = 82`, `pierce = 2`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `7.8`** / **B `9.0`** (`FB_MuzzleStar_4x4` serré orienté `+X`, `0.10 s`).
  - *(b) Projectile/Traînée :* **A `7.8`** (corrige `BambouSniperLine` sans texture l.2813) vs **B `9.1`** (`Beam` laser fin `Width0 = 0.16`, `TR_BeamTexture`, `0.16 s` + `SP_ShardDiamond` perce-armure à chaque traversée).
  - *(c) Sol/Anneau :* **A `8.0`** / **B `8.8`** (`0` anneau sol inutile).
  - *(d) Popups/HUD :* **A `7.7`** / **B `8.6`**.
  - *(e) Ambiance/Retour calme :* **A `7.7`** / **B `8.5`** (`0.28 s`, ultra net). *Remarque planche :* ajouter un 2e zombie en file pour illustrer visuellement `pierce = 2`.
- **Verdict Juge :** **A `PASS` (`7.80/10`)** | **B `PASS` (`8.80/10`)**.

#### Sous-cas 2.13 — Maïs Popcorn (`MaisPopcorn` 1 tir sur 4 étourdissant)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `6.0`** / **B `6.8`** (aucun signal visuel de montée en charge sur les tirs 1→3 avant le 4e tir ; doublon exact avec `2.8 Popcorn`).
  - *(b) Projectile/Traînée :* **A `6.0`** / **B `6.8`** (`projectile 1.25×` sur le papier, mais **pixel-pour-pixel identique à `2.8 Popcorn`** sur la planche et dans `F01_05_VFXProfiles.luau` !).
  - *(c) Sol/Anneau :* **A `6.0`** / **B `6.8`** (anneau identique à `2.8`).
  - *(d) Popups/HUD :* **A `6.0`** / **B `6.7`** (pas d'icône/étoiles stun rendues sur la planche).
  - *(e) Ambiance/Retour calme :* **A `6.0`** / **B `6.9`**.
- **Verdict Juge :** **A : `VETO`** | **B : `VETO` — Polish `_v2` requis** : différencier `MaisPopcorn` de `2.8 Popcorn` via une **charge visuelle progressive sur tirs 1→3** (lueur dorée croissante sur le canon/projectile), un projectile beurre doré `1.25×` au 4e tir, et des **étoiles de stun nettes** au-dessus du zombie étourdi.

#### Sous-cas 2.14 — Dionée (`DioneeCroqueuse` morsure mêlée `<= 11 st` + mastication `4.5 s`)
- **Critique Zone par Zone :**
  - *(a) Cœur/Source :* **A `6.2`** / **B `6.0`** (**Erreur critique de spécification :** B demande `emitCount = 2` avec `SP_ChompBiteArc` pivotés à `±180°`, alors que `SP_ChompBiteArc.png` contient déjà les **2 mâchoires complètes** ! Sur la planche, B affiche 2 pétales verticaux + 1 jaune incohérents).
  - *(b) Projectile/Traînée :* **A `6.4`** / **B `6.8`** (crocs `SP_ShardDiamond` `#A5FF37` bons sur le papier).
  - *(c) Sol/Anneau :* **A `6.5`** / **B `7.0`** (`0` anneau inutile, bien respecté).
  - *(d) Popups/HUD :* **A `6.2`** / **B `6.6`**.
  - *(e) Ambiance/Retour calme :* **A `6.2`** / **B `6.6`** (mastication `4.5 s` sans brouillard).
- **Verdict Juge :** **A : `VETO`** (trop plat/générique) | **B : `VETO` — Polish `_v2` requis** : corriger `SP_ChompBiteArc` (`emitCount = 1` animé par squash/échelle en morsure horizontale `+X`, ou découper en 2 sprites `UpperJaw` / `LowerJaw`), corriger la planche pour montrer la vraie mâchoire horizontale + `4` crocs `#A5FF37`.

---

### 2.3 Famille F03 — Zombie touché (`"H"`, `"Crit"`, `"S"`, `ChefMetal`, `Miroir`, `Fumee`)

| Zone | Score A | Score B | Critique détaillée (A vs B) |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Corps Zombie** | `8.4/10` | `9.2/10` | Flash `SurfaceAppearance.Color` `0.075 s` (`0 Highlight`, `0` lerp vers `(1,1,1)`) + flinch additif `Bone.Transform` (`0.18 s`, `effectiveAlpha >= 0.72`) solides dans A & B. B ajoute une différenciation nette pour `S` bloqué/brisé, `ChefMetal`, `Miroir` et `Fumee` (`>= 0.56`). |
| **(b) Éclats d'impact** | `8.0/10` | `9.2/10` | Suppression des carrés blancs via `SP_ShardDiamond` ; **B** brille sur `"S"` brisé avec `8` éclats `SP_CrystalFacet_White` + `FB_IceCristalShatter_4x4` (`gw2-x1`). *(Proto Luau & planche : `ChefMetal`/`Miroir`/`Fumee` manquent sur la planche).* |
| **(c) Sol / Anneau** | `8.8/10` | `9.2/10` | `0 ShockRing` sur `"H"`, anneau réservé à `"Crit"` et `"S"`. |
| **(d) Popups / HUD** | `7.8/10` | `8.6/10` | Les icônes `IC_CritStarBadge.png` et `IC_ShieldBreak.png` sont de superbe qualité et éliminent les emojis OS, **mais ne sont ni rendues sur `planche_F03` ni câblées dans `F01_05_CombatVFXProto.luau`**. Labels inférieurs de la planche mordent sur les dalles. |
| **(e) Arrière-plan / Retour calme** | `8.0/10` | `8.8/10` | Retour couleur à `0.075 s`, `Fumee` translucide (`>= 0.56`), `0` occlusion. |
| **Moyenne** | **`8.20/10`** | **`9.00/10`** | **Avantage net à B.** |

- **Verdict Juge Beauté/Fun :**
  - **Candidate A : `PASS`** (propre et conforme Charte).
  - **Candidate B : `PASS`** — L'arc frontal de parade + le bris cristallin + les badges cartoon donnent un excellent feedback tactile. Mettre à jour `planche_F03` et `CombatVFXProto` pour afficher réellement `IC_CritStarBadge`, `IC_ShieldBreak` et les 3 réactions spéciales (`ChefMetal`, `Miroir`, `Fumee`).

---

### 2.4 Famille F04 — Zombie mort (`"D"`, `ZombieTresor`, `ZombieBarilTox`, `ZombieGigogne`)

| Zone | Score A | Score B | Critique détaillée (A vs B) |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Corps KO** | `8.2/10` | `9.2/10` | Shrink-pop `0.18 s` (`0` disparition sèche, `0` gore). **B** ajoute `SP_ShockStarburst` + les `2` mini-zombies latéraux sur `ZombieGigogne` (très parlant sur `planche_F04`!). |
| **(b) Particules** | `8.0/10` | `9.2/10` | `IC_CashSpark` sur `ZombieTresor` et `FB_PopcornBurst_4x4` rose sur `Gigogne` remplacent très bien `SparkleBubble`. *Défaut planche :* les pièces sont rendues comme des boules beiges sans étoile `IC_CashSpark`. |
| **(c) Sol / Anneau** | `8.2/10` | `8.8/10` | Déduplication de `ZombieBarilTox` (supprime le double paquet `"X"` redondant). *Défaut planche :* `BarilTox` n'affiche pas sa teinte secondaire violette `#732DB9` pour se distinguer d'une mort standard verte. |
| **(d) Popups / HUD** | `7.8/10` | `9.1/10` | Suppression des emojis `"💥 KO!"` / `"🪙 +$"`, typographie nette. `+$` sur la planche gagne à afficher la vraie miniature `IC_CashSpark`. |
| **(e) Arrière-plan / Retour calme** | `8.3/10` | `9.2/10` | Dissipation `<= 0.36 s`, purge modèle `0.85 s`, zéro fumée sombre (`gw1-10`/`gw2-01`). |
| **Moyenne** | **`8.10/10`** | **`9.10/10`** | **Avantage net à B.** |

- **Verdict Juge Beauté/Fun :**
  - **Candidate A : `PASS`** | **Candidate B : `PASS`** — Scission `Gigogne` et fontaine `ZombieTresor` immédiatement lisibles en plein combat mobile.

---

### 2.5 Famille F05 — Boss & Mini-Boss (`ZombieBoss` & `ZombieTitanChantier`)

| Zone | Score A | Score B | Critique détaillée (A vs B) |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Silhouette Boss** | `7.0/10` | `9.2/10` | **A :** arrivée trop proche d'une mort standard en plus grand. **B :** colonne verticale `BossArrivalBeam` (`0.42 s`, `bfn-11`) + `FB_CartoonFireBlast_4x4` + `SP_PrismaticGlint` qui mettent en valeur la stature du Boss sans le cacher. |
| **(b) Faisceau / Gravats** | `7.2/10` | `9.0/10` | **B** ajoute les gravats paraboliques `SP_ShardDiamond` (`-24 Y`) sur `SlamDrill` + anneau voyageur `BossShockBeam`. |
| **(c) Sol / Télégraphe** | `5.0/10` | `8.8/10` | **A :** **0 télégraphe sol** pendant la charge `1.0 s` du `ZombieTitanChantier` → lecture injuste/confuse sur `800×360` ! **B :** télégraphe sol `2` cases (`Transparency 0.68..0.82`) très utile (`bfn-03`), mais sur `planche_F05` le texte `TELEGRAPHE 2 CASES (1.0s)` est **blanc sur beige pâle** (contraste très faible) et recoupé par l'anneau orange du Titan. |
| **(d) Popups / Vignette HUD** | `6.8/10` | `8.6/10` | Vignette bordure conforme (`>= 0.76` `Élevé` / `>= 0.86` `Léger`, `0` shake en `Léger`). Mais sur la planche, `ETOURDIE!` n'affiche que 2 hexagones beiges (au lieu de 3 étoiles + `IC_CritStarBadge`), identiques en A et B, et aucune preview de vignette HUD n'est montrée. |
| **(e) Arrière-plan / Retour calme** | `6.5/10` | `8.9/10` | Retour au calme `<= 0.65 s` (hors `2.0 s` stun), culling `<= 95 st` / shake `<= 55 st`. *(Dans `CombatVFXProto`, B n'est pas différencié de A).* |
| **Moyenne** | **`6.50/10`** | **`8.90/10`** | **B indispensable, A insuffisante sur le Titan.** |

- **Verdict Juge Beauté/Fun :**
  - **Candidate A : `VETO`** — L'absence de télégraphe sol pendant la charge `1.0 s` du Titan du Chantier rend l'impact punitif et confus sur petit écran mobile, et l'arrivée Boss manque de grandeur.
  - **Candidate B : `PASS` avec polish `_v2` mineur** — Corriger le contraste du texte `TELEGRAPHE 2 CASES` (contour sombre / texte jaune `#FFD859`), afficher les 3 étoiles + badge sur la plante étourdie et montrer la vignette bordure `Transparency >= 0.76` dans le cadre `800×360`.

---

## 3. Plan d'Action Recommandé Avant Sélection Finale du Coordinateur

1. **Retirer immédiatement tous les labels `(RETENU)`** des 5 planches visuelles concernées.
2. **Appliquer les 6 polishes `_v2`/`_v3` bloquants** avant validation définitive :
   - **`F02.14 DioneeCroqueuse` (`_v2`) :** corriger `emitCount = 1` sur `SP_ChompBiteArc` (qui contient déjà les 2 mâchoires) et orienter la morsure horizontalement.
   - **`F02.13 MaisPopcorn` (`_v2`) :** rompre le doublon avec `2.8 Popcorn` (charge dorée tirs 1→3 + grain `1.25×` au 4e tir + étoiles stun).
   - **`F02.10 Lotus` (`_v2`) :** distinguer visuellement `LotusCristal` zone (`+20 %` dégâts) de `2.6 Cristal` (anneau pétales/hexagone prismatique + éclats lévitants + indicateur `+20 %`).
   - **`F02.4 Toxique` & `F02.9 Rafflesia` (`_v3`) :** éliminer le triangle plat terne de Rafflésia et l'anneau beige invisible de Toxique ; séparer `BioToxique` (`FB_HealLeafCross_4x4`) de `Toxique` anti-soin pur.
   - **`F02.7 Sonic` (`OignonPleureur`) & `F02.11 Piment` (`_v2`) :** définir les paramètres dédiés `OignonPleureur` (`#E4AEF5` + `SP_WaterDroplet_Clean`) et visualiser les 4 cases cardinales `N/S/E/O` sur `PimentTurbo`.
   - **`F05` (`_v2` visuel) :** améliorer le contraste du télégraphe Titan + 3 étoiles `ETOURDIE!` + preview vignette.
3. **Corriger `F01_05_CombatVFXProto.luau` :** assigner les vraies textures (`FlipbookLayout`, `TR_*`, `SP_*`, `IC_*`), différencier `currentCandidate == "A"` vs `"B"` dans `F03`–`F05`, et corriger la fuite `rootTrove._items` + `flashOriginals[zombieModel]`.
