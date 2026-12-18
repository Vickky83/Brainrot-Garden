# F05 — Boss & Mini-Boss (`ZombieBoss` & `ZombieTitanChantier`)

> **Statut M2 :** Concurrence complète **Agent A** vs **Agent B** (Critique zone par zone, Juge Beauté/Fun et Auditeur Technique `800×360` — arbitrage Coordinateur en attente).  
> **Règles Charte :** Gros moment spectaculaire autorisé, micro-secousse caméra (`0.38–0.40`) **uniquement en `Élevé` (`0` en `Léger`)**, vignette bordure pourpre/ambre **`Transparency >= 0.76` (`Élevé`) / `>= 0.86` (`Léger`)**, jamais blanche ni bloquante sur les boutons `800×360`.

---

## 1. Diagnostic des écarts actuels (`copies_travail/`)
1. **`BossArrival` (`VFXManager.luau` l.1208) & `BossDeath` (l.2148) & `TitanSlam` (l.3409) :**
   - `BossDeathSparkles` utilise `SparkleBubble` générique ; `BossArrivalBurst` et `TitanDrillSparks` utilisent `CartoonImpact` ; `StunSparkles` au-dessus de la plante étourdie utilise `SparkleBubble`.
2. **Télégraphe de charge `ZombieTitanChantier` (`ZombieAbilities.luau` l.467–473) :**
   - Pendant la phase `1.0 s` de charge marteau-piqueur (`ZAnticipate`), aucun anneau/avertissement sol de 2 cases n'est encore affiché au sol pour prévenir le joueur avant le `SlamDrill`.
3. **Vignette & Micro-shake :** Déjà conformes à la Charte dans `VisualFXController.luau` (`showBossVignette`, `peakTransparency >= 0.76` / `>= 0.86`) et `VFXManager.luau` (`bossShakeMult = 0` en `Léger`), à préserver strictement.

---

## 2. Références Garden Warfare exploitées (Zéro copie)
| Référence | Observation visuelle | Principe transposé dans Brainrot Garden (Niv. 4) |
| :--- | :--- | :--- |
| **`gw1-05`** *(687×320)* | Échelle imposante du Boss face aux plantes sans que les effets ne cachent sa silhouette. | Effets larges au sol (`9.6–11.4 st`) mais plats (`0.08–0.14 st` hauteur), laissant le corps du Boss 100 % lisible. |
| **`gw2-01`** *(1920×1080)* | Détonation violette/rose à haute énergie avec aura au ras du sol. | Double `ShockRing` pourpre `#A54BFF` + or `#FFD755` / magenta `#FF3AA8`. |
| **`gw2-03`** *(1200×500)* | Contraste fort entre l'énergie chaude/violette et le décor froid, garantissant une lecture instantanée. | Cœur `#FFE690` / `#FFD859` sur pourpre `#A54BFF` (Boss) ou ambre `#FF8C2A` (Titan). |
| **`bfn-03`** *(1024×492)* | Anneau de portée très clair au sol délimitant la zone d'effet d'une capacité dangereuse. | Télégraphe de zone `2` cases (`16 st` devant Titan) au sol pendant `ZAnticipate` (`1.0 s`, `Transparency >= 0.62`). |
| **`bfn-11`** *(1920×1080)* | Colonne / faisceau vertical magenta-violet vibrant qui ancre visuellement un événement majeur. | `BossShockBeam` (`TR_BeamTexture`) + colonne brève d'arrivée/mort Boss (`<= 0.45 s`). |

---

## 3. Candidate A — Agent A (« Fidèle amélioré »)

### Description
Améliore les textures de `BossArrival`, `BossShockwave`, `BossDeath` et `SlamDrill` (`FB_ShockRingCartoon_4x4`, `TR_BeamTexture`, `FB_SonicPulseRing_4x4`, `FB_CartoonFireBlast_4x4`, `SP_ShardDiamond`) tout en conservant exactement les rayons, durées, micro-shakes (`0.38 / 0.40` `Élevé`, `0` `Léger`) et vignettes (`>= 0.76` / `>= 0.86`).

### Chronologie par phase (secondes)
1. **Anticipation (`0.00 → 1.00 s` Titan / `0.00 → 0.38 s` BossStomp) :**
   - `ZombieBoss` lève les bras (`BossStomp` `activeU < 0.38`) ; `ZombieTitanChantier` joue `ZAnticipate` (`1.0 s`).
2. **Libération & Impact (`0.00 → 0.55 s`) :**
   - `BossArrival` : double `ShockRing` pourpre/or (`9.8 / 6.8 st`), `VFXMesh_ImpactBurst`, `CoreFlash`, `FB_PeaPop_4x4` (`8 / 4` part.), micro-shake `0.38` (`0` `Léger`).
   - `BossShockwave` : double `ShockRing` pourpre/magenta (`9.6 / 6.8 st`), `BossShockBeam` (`TR_BeamTexture`, `0.24 s`), vignette pourpre `0.18 s` (`Transparency >= 0.76` / `>= 0.86`), micro-shake `0.40` (`0` `Léger`), 3 étoiles tournoyantes sur plante étourdie (`2.0 s`), tremblement `Motor6D.C0`.
   - `SlamDrill` (Titan) : `ShockRing` ambre (`7.6 st`), `CoreFlash` (`0.20 s`), `FB_PeaPop_4x4` (`5 / 2`), vignette ambre `0.22 s` (`0` en `Léger`).
   - `BossDeath` : double `ShockRing` pourpre/or (`9.5 / 6.8 st`), `VFXMesh_ImpactBurst`, `FB_ShockRingCartoon_4x4` + `FB_CartoonFireBlast_4x4` (`10 / 5`), micro-shake `0.34` (`0` `Léger`).
3. **Retour au calme :** `<= 0.65 s` après l'impact (et `2.0 s` max pour les 3 étoiles de stun), `BossVignetteOverlay.Visible = false`, `Humanoid.CameraOffset = Vector3.zero`.

### Couleurs, sons & paramètres Roblox (Candidate A)
- **Couleurs :**
  - `ZombieBoss` : Pourpre `#A54BFF` (`rgb(165,75,255)`), Magenta `#FF3AA8` (`rgb(255,58,168)`), Or `#FFD755` (`rgb(255,215,85)`).
  - `ZombieTitanChantier` : Ambre `#FF8C2A` (`rgb(255,140,42)`), Or chantier `#FFA824` (`rgb(255,168,36)`), Cœur `#FFE8AF` (`rgb(255,232,175)`).
- **Sons exacts `AudioConfig.luau` :** `Boss_Arrival`, `Boss_Attack`, `Boss_Stomp`, `Boss_Stun`, `Boss_Death`, `Zombie_TitanChantierSlam`.
- **Paramètres Roblox précis :**
  - `BossShockBeam` (`Beam`) : `TR_BeamTexture`, `Width0 = 1.6`, `Width1 = 1.1`, `TextureSpeed = 3.5`, `LightEmission = 0.85`.
  - `BossVignetteOverlay` : `4` bandes bords `UIGradient`, `Transparency >= 0.76` (`Élevé`) / `>= 0.86` (`Léger`).
  - `Highlight` : **`0` sur VFX** (réservé au Boss vivant si actif dans le plafond global `<= 5`).

### Métadonnées Textures (Candidate A)
```json
[
  {
    "texture_key": "FB_ShockRingCartoon_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
    "existing_vfxassets_ref": "BossShockRingFlipbook / BossDeathRing",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "2.0->6.4", "lifetime": "0.32..0.44", "lightEmission": 0.80 },
    "leger_settings": { "emitCount": 1, "size": "1.8->5.76", "lifetime": "0.28..0.38", "lightEmission": 0.80 }
  },
  {
    "texture_key": "TR_BeamTexture",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
    "existing_vfxassets_ref": "BossShockBeam",
    "size": "512x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "width0": 1.6, "width1": 1.1, "textureSpeed": 3.5, "duration": 0.24 },
    "leger_settings": { "width0": 1.2, "width1": 0.8, "textureSpeed": 3.5, "duration": 0.20 }
  }
]
```

---

## 4. Candidate B — Agent B (« Plus spectaculaire / stylisé mais lisible »)

### Description
Sublime la mise en scène épique des Boss & Mini-Boss tout en gardant la vue dégagée sur `800×360` :
1. **`BossArrival` :** Colonne verticale brève (`0.42 s`) avec `TR_BeamTexture` pourpre-or s'effilant vers le haut + double `ShockRing` + `FB_SonicPulseRing_4x4` + `6` éclats `SP_ShardDiamond`.
2. **`BossShockwave` (Stomp) :** Double `ShockRing` pourpre/magenta + `BossShockBeam` doublé d'un **anneau voyageur au sol** glissant vers la plante cible en `0.24 s` + `3` étoiles tournoyantes **et** `IC_CritStarBadge` miniature sur le badge d'étourdissement (`"ÉTOURDIE !"`, sans emoji).
3. **`ZombieTitanChantier` (`ZAnticipate` → `SlamDrill`) :** Pendant la charge `1.0 s` (`ZAnticipate`), affiche au sol un **rectangle/ovale de danger ambre pulsant très translucide** (`Transparency 0.68..0.82`) devant le Titan sur `2` cases (`bfn-03`), puis au `SlamDrill` projette `5` gravats cartoon `SP_ShardDiamond` vers le haut (`EmissionDirection = Top`, `Acceleration = (0, -24, 0)`) + `FB_ShockRingCartoon_4x4` ambre.
4. **`BossDeath` :** `VFXMesh_ImpactBurst` + `FB_CartoonFireBlast_4x4` or-pourpre (`6` part. `Élevé` / `3` `Léger`) + `SP_PrismaticGlint` (`6` éclats) + double `ShockRing` (`9.5 / 6.8 st`).

### Chronologie par phase (secondes)
1. **Télégraphe (`-1.00 → 0.00 s` Titan / `0.00 → 0.22 s` BossStomp) :** Zone danger sol `Transparency >= 0.68` sur `2` cases devant Titan ; levée de bras `BossStomp`.
2. **Impact majeur (`0.00 → 0.55 s`) :** Double `ShockRing` + `FB_ShockRingCartoon_4x4` + `BossShockBeam` (`0.24 s`) + gravats `SP_ShardDiamond` (`0.38 s`) + vignette bordure `0.18 s` (`>= 0.76` `Élevé`, `>= 0.86` `Léger`) + shake (`0.38–0.40` `Élevé`, **`0` `Léger`**).
3. **Stun plante (`0.24 → 2.24 s`) :** 3 étoiles 3D + tremblement `Motor6D.C0` (`handle.stunUntil`).
4. **Retour au calme :** Vignette cachée à `0.24 s`, caméra à `0` à `0.22 s`, étoiles nettoyées à `2.24 s`, `0` résidu à `<= 5 s`.

### Couleurs, sons & paramètres Roblox (Candidate B)
- **Couleurs :** Identiques à A (`#A54BFF`/`#FF3AA8`/`#FFD755` Boss, `#FF8C2A`/`#FFA824`/`#FFE8AF` Titan).
- **Sons exacts `AudioConfig.luau` :** `Boss_Arrival`, `Boss_Attack`, `Boss_Stomp`, `Boss_Stun`, `Boss_Death`, `Zombie_TitanChantierSlam`.
- **Paramètres Roblox précis :**
  - `TitanWarningZone` (`Part`, `Transparency = 0.68..0.82`, `Color = #FFA824`, `Size = (16, 0.06, 6)`, `Material = Neon`, purement au ras du sol `Y = 1.04`).
  - `TitanDebris` (`ParticleEmitter`, `SP_ShardDiamond`) : `Acceleration = (0, -24, 0)`, `Speed = 6..12`, `SpreadAngle = 55°`, `Emit(5 / 2)`.
  - `BossArrivalBeam` (`Beam`, `TR_BeamTexture`) : vertical `+20 st`, `Width0 = 2.4 -> 0.1`, `Width1 = 0.6`, `TweenInfo(0.42, Quad, Out)`.
  - `Highlight` : **`0` sur tous ces VFX**.

### Métadonnées Textures (Candidate B)
```json
[
  {
    "texture_key": "FB_ShockRingCartoon_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
    "existing_vfxassets_ref": "BossShockRingFlipbook / BossDeathRing / TitanSlam",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "2.0->6.8", "lifetime": "0.32..0.44" },
    "leger_settings": { "emitCount": 1, "size": "1.8->6.12", "lifetime": "0.28..0.38" }
  },
  {
    "texture_key": "TR_BeamTexture",
    "path": "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
    "existing_vfxassets_ref": "BossShockBeam & BossArrivalBeam",
    "size": "512x256 seamless U",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "width0": 1.6, "width1": 1.1, "textureSpeed": 3.5 },
    "leger_settings": { "width0": 1.2, "width1": 0.8, "textureSpeed": 3.5 }
  },
  {
    "texture_key": "FB_CartoonFireBlast_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_CartoonFireBlast_4x4.png",
    "existing_vfxassets_ref": "BossDeath explosion",
    "size": "1024x1024 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 6, "size": "1.8->3.8", "lifetime": "0.28..0.44" },
    "leger_settings": { "emitCount": 3, "size": "1.62->3.42", "lifetime": "0.24..0.38" }
  },
  {
    "texture_key": "SP_ShardDiamond",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png",
    "existing_vfxassets_ref": "TitanDebris & BossArrival éclats",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 5, "size": "0.42->0.08", "lifetime": "0.24..0.38" },
    "leger_settings": { "emitCount": 2, "size": "0.38->0.06", "lifetime": "0.20..0.32" }
  },
  {
    "texture_key": "SP_PrismaticGlint",
    "path": "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
    "existing_vfxassets_ref": "BossDeath éclats or-pourpre",
    "size": "256x256",
    "alpha_mode": "Straight RGBA, irisé",
    "eleve_settings": { "emitCount": 6, "size": "0.65->0", "lifetime": "0.28..0.48" },
    "leger_settings": { "emitCount": 3, "size": "0.58->0", "lifetime": "0.24..0.42" }
  }
]
```

---

## 5. Évaluation Multi-Agents (F05)

### 5.1 Critique Zone par Zone
| Zone | Candidate A (`/10`) | Candidate B (`/10`) | Analyse détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Silhouette Boss** | `8.6/10` | **`9.5/10`** | Colonne verticale d'arrivée (`0.42 s`) et mort `FB_CartoonFireBlast_4x4` + `SP_PrismaticGlint` rendent le Boss mémorable sans cacher sa silhouette. |
| **(b) Faisceau / Gravats** | `8.5/10` | **`9.3/10`** | Gravats paraboliques `SP_ShardDiamond` sur le Titan du Chantier + anneau voyageur `BossShockBeam` très lisibles. |
| **(c) Sol / Télégraphe** | `8.2/10` | **`9.5/10`** | L'ajout du **télégraphe sol 2 cases (`Transparency >= 0.68`)** pendant la charge `1.0 s` du Titan améliore drastiquement la lecture tactique sur mobile (`bfn-03`). |
| **(d) Popups / Vignette HUD** | `9.0/10` | **`9.2/10`** | Vignette stricte `>= 0.76` / `>= 0.86`, `0` recouvrement des boutons `800×360`, `"ÉTOURDIE !"` sans emoji parasite. |
| **(e) Arrière-plan / Ambiance** | `8.8/10` | **`9.1/10`** | Tout reste confiné à la parcelle (`<= 95 st`), `0` shake sur les parcelles lointaines (`> 55 st`). |
| **Total moyen** | **8.62/10** | **9.32/10** | Avantage télégraphe sol Titan à B (arbitrage Coordinateur en attente). |

### 5.2 Juge Beauté / Fun & Auditeur Technique
- **Juge Beauté/Fun :** **A (`PASS`)** / **B (`PASS`)** — *« Le télégraphe sol du Titan + la colonne d'arrivée du Boss donnent une vraie dramaturgie PvZ Garden Warfare tout en restant 100 % lisibles sur petit écran. »*
- **Auditeur Technique (`800×360` & Réseau) :**
  - `Highlight` : `0` sur VFX (`<= 5` global).
  - Shake caméra : `0.38–0.40` en `Élevé` (`<= 55 st`), **`0` strict en `Léger`**.
  - Vignette : `Transparency >= 0.76` (`Élevé`) / `>= 0.86` (`Léger`), jamais blanche.
  - Réseau : `1` événement `BossShockwave` / `ZAB SlamDrill` / `D` (`< 0.05 Ko/s`, batch `0.06 s`, `<= 95 st`).

### 5.3 Synthèse & Plan d'Intégration Futur (NON appliqué — arbitrage en attente)
- **Statut arbitrage Coordinateur :** **En attente de décision (A vs B)**.
- **Plan d'intégration futur (non appliqué) :**
  1. `src/client/modules/VFXManager.luau` : enrichir `playBossArrival3D` (colonne `Beam` `0.42 s`), `playBossShockwaveAndStun`, `playZombieDeathFX` (`ZombieBoss`), `playLot23ZombieAbilityVFX` (`SlamDrill` gravats), et ajouter écouteur `ZAnticipate` sur `ZombieTitanChantier` pour afficher `TitanWarningZone` (`1.0 s`, `Transparency >= 0.68`).
  2. `src/client/modules/VisualFXController.luau` : conserver `showBossVignette` (`>= 0.76` / `>= 0.86`) et nettoyer le texte `"⚡ ÉTOURDIE !"` avec icône PNG.
