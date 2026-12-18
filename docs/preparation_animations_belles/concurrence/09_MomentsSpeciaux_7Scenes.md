# Concurrence d'Animations — Les 7 Moments Spéciaux (Scènes Clés & Frutiger Aero)

> **Périmètre :** Préparation isolée (`M1C`) — zéro modification des fichiers de jeu.  
> **Sources de vérité :** `OrganViewportPreview.luau`, `VFXManager.luau`, `PlantAnimationController.luau`, `ZombieAnimationController.luau`, `BossService.luau`, `JuiceConfig.luau`, `VFXConfig.luau`, `AudioConfig.luau`, `CHARTE_JUICE_VFX_ANIMATIONS.md §2, §3, §5`.

---

## 1. Vue d'Ensemble & Contrats Transverses

Chaque moment spécial doit créer un **pic émotionnel lisible** sur Desktop et **Mobile `800×360` (`ScreenGui 705×280`)** sans jamais saturer l'écran ni violer les invariants moteur :
- **Labo 3D (`ViewportFrame` + `WorldModel` avec `skipRig = true`) :** **`0 ParticleEmitter`** (non rendus dans `ViewportFrame` — remplacés par des `Part` Neon 3D), **`0` flash blanc**, nettoyage strict par `Trove` si fermeture `< 0.4 s`.
- **Combat Monde (`Motor6D.C0` / `Bone.Transform`) :** **`0 ScaleTo()` à 60 FPS** sur une plante `Motor6D`, **`0 Highlight`** pour flash/boost, vignette Boss **`Transparency >= 0.76`** (`Élevé`) / **`>= 0.86`** (`Léger`), secousse caméra **`0`** en `Léger`, pulse HUD **`<= 1.26×`** exclusivement sur `isOwner == true`.
- **Références GW1/GW2/BfN exploitées (`00_INDEX_REFERENCES_GW.md`, zéro copie PvZ) :**
  - `gw1/gw1-13-gw-character-select-pose-plants-zombies.jpg` & `gw1/gw1-14-gw-character-select-pose-plants-zombies.jpg` : cadrage 3/4 dynamique (`yaw 22°`) et mise en scène des accessoires (`Hat`) en cabine.
  - `gw2/gw2-29-gw-2-customization-booth-pose.jpg` : éclairage arcade chaud et stabilité de `Head` pendant l'animation de `Hat`/organes au Labo.
  - `gw2/gw2-27-gw-2-imp-z-mech-pose.jpg` & `bfn/bfn-51-bfn-acorn-oak-pose.jpg` : cadrage focal + ancrage lourd large (`Heavy Wide Stance`) pour l'arrivée et le stomp du Boss.
  - `gw2/gw2-19-gw-2-citron-roll-animation.jpg`, `gw2/gw2-33-gw-2-victory-podium-plants-zombies.webp`, `bfn/bfn-47-bfn-character-select-animation.jpg` : contraste chromatique sur fond lumineux et brillance/rebond aquatique pour les **variantes futures *Frutiger Aero***.

---

## 2. Concurrence Complète sur les 7 Moments Spéciaux

### Moment 1 — `Labo vue éclatée` (`OrganViewportPreview.setExploded`)
- **Agent A (Fidèle fluide) :** Translation linéaire simple (`Quad.Out 0.30 s`) des 6 sous-modèles `Organ_*` vers `EXPLODE_OFFSETS`, affichage instantané des 6 pilules `ExplodedLabel_*`.
- **Agent B (Cartoon exagéré lisible) :** **« Décompression mécanique veloutée »** (`0.38 s` total) :
  - *Anticipation (`0.00–0.06 s`) :* micro-tremblement horizontal en 3 pas (`±0.055 st`, `0.02 s`/pas) annonçant le déverrouillage des joints.
  - *Action (`0.06–0.38 s`, `Back.Out 0.32 s`) :* éclatement élastique vers `EXPLODE_OFFSETS` (`Base`, `Stem`, `Core`, `Limbs`, `Head`, `Hat`) + masquage des `GraftBridge_*` + zoom arrière caméra calculé sur la BBox réelle (`dist = clamp(..., 9.5, 22.0)`).
  - *Révélation pilules (`0.38–0.54 s`) :* apparition échelonnée (`0.032 s` d'écart) des 6 pilules `ExplodedLabel_*` avec `UIScale` bounce (`0.62 → 1.0`, `Back.Out 0.20 s`) et passe anti-chevauchement 2D (3 itérations) garantissant la lecture sur `800×360`.
- **Critique (zone par zone) :** *Lisibilité 3D* A `8.0/10` vs B `9.4/10` ; *Lisibilité pilules `800×360`* A `7.0/10` (pop sec simultané) vs B `9.5/10` (cascade propre + BBox dynamique) ; *Sensation tactile* B `9.3/10`.
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`). La respiration avant l'éclatement rend le Labo immédiatement plus « physique ».
- **Technique :** **`0 ParticleEmitter`** dans `ViewportFrame`, `skipRig = true` (sub-models indépendants sans `Motor6D`), `AudioManager.PlayLab("Explode"/"Reassemble")`, nettoyage complet `transitionTrove:Clean()` si fermeture `< 0.4 s`.
- **Coordinateur :** **Retient B** (`LabExplode_V2`), archive A.

### Moment 2 — `Greffe` (`OrganViewportPreview.playGraftSequence`) — **Boucle Veto → Refonte archivée**
- **Agent A (Fidèle fluide) :** Éclatement `0.28 s` → disparition simple de l'ancien organe (`0.22 s`) → apparition du nouveau → réassemblage simultané (`0.34 s`) + 2 anneaux ADN.
- **Agent B — Tentative B1 (Rejetée par Veto du Juge) :** Utilisation de `ParticleEmitter` d'étincelles dans `WorldModel` + swap instantané sans pullback ni squash pop + réassemblage simultané trop rapide (`0.18 s`).
- **Critique (sur A vs B1) :**
  - *Rendu moteur :* B1 `0/10` (**bloquant** : Roblox ne rend pas `ParticleEmitter` dans un `ViewportFrame` !).
  - *Impact de greffe :* A `6.5/10` et B1 `5.2/10` (l'ancien organe part sans élan, le nouveau arrive sans poids d'emboîtement).
- **⛔ VETO DU JUGE BEAUTÉ/PERSONNALITÉ & TECHNIQUE (sur A et B1) :**
  - *Motif exact du veto :* **B1** est techniquement cassé (`ParticleEmitter` invisibles en `ViewportFrame`) et manque de poids ; **A** est trop mécanique et froid au moment où le nouvel organe remplace l'ancien. **Refonte obligatoire `LabGraft_V2` 100 % géométrie 3D `WorldModel`.**
- **Refonte B2 (`LabGraft_V2` — Post-Veto) :**
  1. *Anticipation (`0.00–0.05 s`) :* micro-tremblement (`±0.05 st`, 2 pas `0.025 s`).
  2. *Éclatement (`0.05–0.33 s`, `Back.Out 0.28 s`) :* séparation des 6 organes + caméra éclatée.
  3. *Pullback + Éjection tournoyante (`0.33–0.66 s`) :* **pullback `0.07 s`** (`-0.35` en Z/X) → anneau socket 3D cyan (`spawnSocketRing3D` `0.32 s`, `Part` Neon) → sortie tournoyante `Back.In 0.26 s` (`+16°/+135°/+32°`).
  4. *Entrée Overshoot + Impact Squash Pop (`0.66–1.08 s`) :* entrée `Back.Out 0.28 s` depuis le côté opposé → à l'emboîtement : anneau socket 3D doré (`1.85 st`) + **`playOrganSquashPop` (`0.14 s`, `squashAmp 0.24`, restauration `Trove` garantie `Vector3.one`)**.
  5. *Réassemblage en cascade + Triple ADN (`1.08–1.58 s`) :* rappel des 6 organes avec **`0.04 s` d'écart** (`pieceDur = 0.30 s`, `Back.Out`) + **triple anneau ADN 3D Neon** (`Cyan`, `Or`, `Cyan clair` incliné `24°`) + `6` éclats géométriques 3D (`spawn3DBurstShards`, `0 ParticleEmitter`) + `Lab_GraftSuccess`.
- **Critique (sur B2) :** *Rendu `ViewportFrame`* `10/10`, *Poids & emboîtement* `9.6/10`, *Cascade* `9.5/10`.
- **Juge Beauté/Personnalité :** **Veto levé — Approuvé (`9.6/10`)**.
- **Technique :** **`0 ParticleEmitter`**, `Trove` nettoie `sequenceTrove` + `fxTrove` + restaure `Vector3.one` si fermeture `< 0.4 s`.
- **Coordinateur :** **Retient B2 (`LabGraft_V2`)** ; archive **A** et **B1 (veto)**.

### Moment 3 — `Naissance d'hybride` (`OrganViewportPreview.PlayHybridBirthSequence` & `LabFusion` monde)
- **Agent A (Fidèle fluide) :** Convergence linéaire simultanée des 6 organes (`0.40 s`) + double anneau ADN.
- **Agent B (Cartoon exagéré lisible) :** **« Convergence Spirale ADN & Éclosion Dorée »** (`~1.05 s` dans le Labo + écho monde `LabFusion`) :
  - *Départ (`t = 0.00 s`) :* les 6 organes sont dispersés à `×1.65` de `EXPLODE_OFFSETS` avec inclinaison alternée (`±12°`/`±28°`).
  - *Convergence spirale en cascade (`0.00–0.71 s`) :* chaque organe tourbillonne en orbite resserrée (`spiralAmp = 115°`, `Back.Out 0.46 s`, **décalage `0.05 s`** par organe).
  - *Verrouillage & Éclosion (`0.71–1.05 s`) :* réapparition des `GraftBridge_*` + **triple anneau ADN doré 3D** (`#FFD856`, `#FFF0A5`, `#FFE478`) + `10` éclats étoilés 3D dorés (`spawn3DBurstShards`) + `playOrganSquashPop` global (`0.18 s`, intensité `0.75`) + `Lab_HybridBirth`.
  - *Côté Monde (`VFXManager.playLabFusionFX` sur `GeneticsMachine` / `PorchMachine`) :* `VFXMesh_DNAHelix` rotatif ascendant (`0.85 s`, `1.05 s` + `ShockRing` or + micro-shake `0.20 s / 0.32` si Recette Secrète, coupé en `Léger`).
- **Critique :** A = `7.0/10` (trop plat pour une fusion à 46 656 combinaisons), B = `9.7/10` (spectaculaire sans aucune particule bloquante dans le `ViewportFrame`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.7/10`). Vend l'événement rare comme un vrai moment de récompense.
- **Technique :** `0 ParticleEmitter` dans `ViewportFrame`, `0` flash blanc (`GraftSuccessFlash` modulé `GoldBg` uniquement), nettoyage `sequenceTrove` si fermeture `< 0.4 s`.
- **Coordinateur :** **Retient B** (`HybridBirth_V2`), archive A.

### Moment 4 — `Coup de Jus / Survoltage` (`4.0 s`, `"JB"`)
- **Agent A (Fidèle fluide) :** Aura de particules jaunes pendant `4.0 s` + légère accélération des clips de tir, sans rebond propre du corps.
- **Agent B (Cartoon exagéré lisible) :** **« Survoltage rythmique `Motor6D.C0` + Aura élémentaire non opaque »** (`4.0 s`) :
  - *Activation (`t = 0.00–0.38 s`) :* `ShockRing` sol (`0.85 → 4.8 st`) teinté par l'élément (`ev.e` ou or `#FFDA48` si Neutre) + `CoreFlash` (`0.40 → 1.65 st`, `0.18 s`) + audio `Juice_Activate` (repli `Plant_Fertilize`).
  - *Boucle `4.0 s` (`PlantAnimationController.lua:584-601`) :* rebond énergique à `16 rad/s` piloté **100 % par `Motor6D.C0`** (`0 ScaleTo()`) : `Base` `+0.04*bounce`, `Stem` `+0.08*bounce` & roulis `-0.09*bounce`, `Core` poussée avant `+0.04*bounce`, `Limbs` battement `+0.18*bounce`, `Hat` suivi dynamique `+0.07*bounce` + bascule `+0.12*bounce`, avec `fadeOut` doux sur les dernières `0.35 s` jusqu'à `CFrame.identity`.
  - *Aura (`VFXManager.playJuiceBoostAuraFX`) :* `JuiceBoostSparkles` (`SparkleBubble`, `Rate = 9` en `Élevé` / `4` en `Léger`, transparence `0.18 → 1`), **`0` flash plein écran**, **`0 Highlight`**.
- **Critique :** A = `6.8/10` (visuellement proche d'un simple buff passif), B = `9.4/10` (on voit immédiatement quelle plante sur la grille 5×9 est sous Coup de Jus, même sur `800×360`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`).
- **Technique :** **`0 ScaleTo()`** à 60 FPS sur rig `Motor6D`, **`0 Highlight`**, **`0` flash plein écran**, durée bornée `math.clamp(dur, 0.5, 6.0)` (défaut `4.0 s`).
- **Coordinateur :** **Retient B** (`JuiceBoost4s_V2`), archive A.

### Moment 5 — `Boss arrivée / stomp` (`ZombieBoss_Baked.blend` + `BossService.luau` + `VFXManager.luau`)
- **Agent A (Fidèle fluide) :** Double anneau simple à l'arrivée + animation `BossStomp` (`1.0 s`) + 3 étoiles de stun sur la plante sans vignette ni accentuation `Motor6D`.
- **Agent B (Cartoon exagéré lisible) :** **« Impact Sismique Lisibilité Totale »** :
  - *Arrivée (`playBossArrival3D`) :* double `ShockRing` pourpre (`9.8 st`) & or (`6.8 st`) + `VFXMesh_ImpactBurst` (`2.2 st`) + `8` `CartoonImpact` + micro-shake (`0.22 s`, `0.38` en `Élevé` / **`0` en `Léger`**) + `Boss_Arrival` (`Boss80`).
  - *Stomp (`BossStomp` `1.0 s` + `stompBoost` additif sur `17` os + `playBossShockwaveAndStun`) :*
    - *Windup (`0.00–0.38 s`) :* `Pelvis` monte (`+0.244 st` + boost `+0.22`) et se cambre (`+14°`), bras massifs levés très haut (`UpperArm +140°` = `2.45 rad`), jambe gauche armée (`Thigh.L +33°`, `Shin.L -45°`).
    - *Slam (`0.38–0.58 s`) :* écrasement brutal (`Pelvis -0.39 st`, buste plié en avant `-27°`, pieds plantés large `±8°` roll — `bfn-51`), double `ShockRing` pourpre/magenta (`9.6` & `6.8 st`), `BossShockBeam` (`Beam` `FaceCamera = true`, `0.24 s`) filant vers la plante cible, **`BossVignetteOverlay` brève `0.18 s` (`Transparency >= 0.76` en `Élevé`, `>= 0.86` en `Léger`)**, micro-shake (`0.22 s`, `0.40` en `Élevé` / **`0` en `Léger`**).
    - *Stun plante (`TriggerStunAt` `2.0 s`) :* tremblement `Motor6D.C0` haute fréquence (`44 rad/s` sur `Stem`/`Core`/`Limbs`/`Hat`) sous 3 étoiles 3D tournoyantes + `"⚡ ÉTOURDIE !"`.
- **Critique :** *Contraste Boss* A `7.5/10` vs B `9.6/10` ; *Lisibilité terrain `800×360`* B `9.3/10` (vignette bordure transparente `>= 0.76` ne masque jamais les lignes ni les boutons).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.6/10`).
- **Technique :** Audio `ZBossStomp` dédupliqué `>= 0.5 s` (`ZombieAnimationController.luau:610-620`), `0` shake en `Léger`, vignette jamais blanche ni opaque, nettoyage complet des étoiles à `dur + 0.12 s`.
- **Coordinateur :** **Retient B** (`BossArrivalStomp_V2`), archive A.

### Moment 6 — `Récompenses / orbes` (`BrainCash` & `⚙️ Organes`)
- **Agent A (Fidèle fluide) :** Vol linéaire doux vers le joueur sans squash initial ni anneau sur `⚙️`, pulse HUD faible (`1.10×`).
- **Agent B (Cartoon exagéré lisible) :** **« Pop Élastique → Arc Aimanté → Pulse HUD Unifié »** :
  - *Pop initial (`u < 0.24`, `~0.14 s`) :* étirement vertical `stretchY = 1 + 0.38*sin(...)` avec compensation de volume `squashXZ = 1/sqrt(stretchY)` + impulsion verticale `orbArcPopHeight = 2.20 st` (`JuiceConfig` Mode B).
  - *Vol 60 FPS (`0.32–0.58 s`) :* courbe de Bézier accélérée (`u^2*(2.2-1.2u)`) + arc latéral aléatoire + `Trail` court (`0.24 s`, `EnergyRibbon` / `AcidDrip`) + **`OrganOrbRing` cyan rotatif dédié sur `⚙️`** + `SparkleBubble` (`Rate 16` `Élevé` / `8` `Léger`).
  - *Arrivée & HUD :* `CoreFlash` (`0.14 s`) + **filtre strict `isOwner == true`** → `OnOrbHudCollect` déclenche le **pulse unifié `<= 1.26×`** sur `CashBadge` / `OrganPartsBadge` (jamais `1.42×` du N5, jamais sur l'orbe d'un voisin).
- **Critique :** A = `6.4/10`, B = `9.5/10` (clarté immédiate entre `BrainCash` or et `⚙️` cyan).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.5/10`).
- **Technique :** Clone visuel client indépendant avant destruction serveur à `<= 8 st`, `flightTrove` + `Debris`, filtre `isOwner == true`, plafond HUD `<= 1.26×`.
- **Coordinateur :** **Retient B** (`OrbsRewards_V2`), archive A.

### Moment 7 — `Variantes futures Frutiger Aero` (`BG_FrutigerAero`, `MentheChill`, `AloeDocteur`, futures)
- **Contrainte absolue du mandat :** **Mêmes rigs** (`6` organes `Motor6D.C0` / `17` os `Bone.Transform`) et **mêmes timings de base** (`0.055 s` anticipation, `0.34 s` recul, `0.035 s` déphasage `Hat`, `4.0 s` JB, `<= 95 st` culling) ; **zéro surcharge sur `800×360`**, zéro bulle opaque masquant la cible (`gw2-33`, `bfn-47`).
- **Agent A (Fidèle fluide) :** Simplement changer le `MaterialVariant` en `BG_FrutigerAero` + particules `SparkleBubble` cyan-menthe (`#62E87A` / `#6AE6FF`) sans modifier les courbes d'animation.
- **Agent B (Cartoon exagéré lisible) :** **« Modulateur Aquatique & Glossy Élasticité Douce » (`FrutigerAeroAnimMod`)** superposé sans casser les rigs ni les timings :
  - *Signatures cinétiques sur les mêmes `Motor6D.C0` / `Bone.Transform` (durées inchangées !) :*
    - **Flottement aquatique (« Water Buoyancy ») en `idle` :** ajout d'une micro-sinusoïde de flottaison verticale (`+0.045 st` sinusoïdal lissé, fréquence `0.85×`) et d'un roulis fluide continu sur `Stem`/`Core` (zéro à-coup sec).
    - **Rebond gélatine / bulle (« Glossy Gel Bounce ») sur `Shoot` / `Harvest` / `JB` :** lors du recul (`recDur = 0.34 s` inchangé), amortissement légèrement plus élastique (`exp(-tr * 7.5)` au lieu de `9.0` + double rebond gélatine sur `Hat`/`Core`, `±12%` d'amplitude max dans le budget de `B`).
    - **VFX & Reflets Glossy propres :** micro-bulles translucides montantes (`SparkleBubble` `#E8FDFF` → `#6AE6FF`, `Size <= 0.34`, `Transparency 0.25 → 1`, `Rate = 2` en `Élevé` / **coupé en `Léger`**), anneau d'eau fin translucide uniquement sur capacités spéciales (`ShockRing` cyan clair `#5FD7FF`, jamais sur `"H"`), et reflet spéculaire via `MaterialVariant = "BG_FrutigerAero"` (jamais de sphère verre/bulle opaque autour du modèle façon `gw2-19` non translucide).
- **Critique (zone par zone) :** *Respect des rigs/timings* `10/10` ; *Contraste fond clair `gw2-33`/`bfn-47`* `9.3/10` (les micro-bulles cyan/menthe et reflets glossy restent nets sans aveugler) ; *Mobile `800×360`* `9.4/10` (`0` sphère bloquante).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`). Donne une vraie signature *Frutiger Aero* (frais, aquatique, rebond gélatine glossy) tout en garantissant 100 % de compatibilité mécanique.
- **Technique :** Implémentable comme simple modificateur additif `FrutigerAeroAnimMod` (testable isolément en `M2B`), `0` changement de squelette, `0` changement de clip de base, particules coupées en `Léger` (`allowAmbientCategoryParticles = false`).
- **Coordinateur :** **Retient B** (`FrutigerAeroMod_V2`), archive A.

---

## 3. Récapitulatif Timings & Mapping (`M2A` / `M2B`)

| # | Moment Spécial | Durée Totale | Courbe / Moteur | Contrainte Critique Validée | Planche M2A / Prototype M2B |
| :---: | :--- | :---: | :--- | :--- | :--- |
| **1** | `Labo vue éclatée` | `0.38 s` (+`0.16 s` pilules) | `CFrameValue` `Back.Out` + `UIScale` | `0 ParticleEmitter` en `ViewportFrame`, anti-chevauchement `ExplodedLabel_*` | `../storyboards/planches_finales/SB_09_Labo_Greffe_Hybride.png` (`../storyboards/prompts_nano_banana_3/SB_09_Labo_Greffe_Hybride.md`) / `LabSpecialMomentsV2.luau` |
| **2** | `Greffe` | `1.58 s` | `CFrameValue` + `playOrganSquashPop` + `Part` 3D | Pullback `0.07 s`, squash `0.14 s`, cascade `0.04 s`, reset `Trove` `< 0.4 s` | `../storyboards/planches_finales/SB_09_Labo_Greffe_Hybride.png` (`../storyboards/prompts_nano_banana_3/SB_09_Labo_Greffe_Hybride.md`) / `LabSpecialMomentsV2.luau` |
| **3** | `Naissance d'hybride` | `1.05 s` | Spirale `Back.Out 0.46 s` (`0.05 s` stagger) | Triple ADN or 3D + `10` éclats 3D géométriques (`0` flash blanc) | `../storyboards/planches_finales/SB_09_Labo_Greffe_Hybride.png` (`../storyboards/prompts_nano_banana_3/SB_09_Labo_Greffe_Hybride.md`) / `LabSpecialMomentsV2.luau` |
| **4** | `Coup de Jus` | `4.00 s` | `Motor6D.C0` (`16 rad/s`) + `ParticleEmitter` | **`0 ScaleTo()`**, **`0 Highlight`**, `fadeOut 0.35 s` vers `CFrame.identity` | `../storyboards/planches_finales/SB_10_BossStomp_CoupDeJus_Orbes.png` (`../storyboards/prompts_nano_banana_3/SB_10_BossStomp_CoupDeJus_Orbes.md`) / `PlantAdditiveStatesV2.luau` |
| **5** | `Boss arrivée / stomp` | `1.00 s` (+`2.0 s` stun) | `Bone.Transform` + `Beam` + `Motor6D.C0` stun | Vignette `Transp >= 0.76`/`0.86`, shake `0` en `Léger`, `Boss_Stomp` dédupliqué | `../storyboards/planches_finales/SB_10_BossStomp_CoupDeJus_Orbes.png` (`../storyboards/prompts_nano_banana_3/SB_10_BossStomp_CoupDeJus_Orbes.md`) / `ZombieAnimClipsV2.luau` |
| **6** | `Récompenses / orbes` | `0.32–0.58 s` | Bézier `RenderStepped` + `UIScale` | Pop `0.14 s`, arc `2.20 st`, filtre `isOwner`, pulse HUD `<= 1.26×` | `../storyboards/planches_finales/SB_10_BossStomp_CoupDeJus_Orbes.png` (`../storyboards/prompts_nano_banana_3/SB_10_BossStomp_CoupDeJus_Orbes.md`) / `LabSpecialMomentsV2.luau` |
| **7** | `Variantes Frutiger Aero` | Mêmes durées | Additif `Motor6D.C0` / `Bone.Transform` + `BG_FrutigerAero` | Mêmes rigs & timings, rebond gélatine/aquatique, `0` sphère opaque | `../storyboards/planches_finales/SB_11_FrutigerAero_Variantes.png` (`../storyboards/prompts_nano_banana_3/SB_11_FrutigerAero_Variantes.md`) / `FrutigerAeroAnimMod.luau` |
