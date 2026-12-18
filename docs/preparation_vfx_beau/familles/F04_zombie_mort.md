# F04 — Zombie mort (`"D"` standard, `ZombieTresor`, `ZombieBarilTox`, `ZombieGigogne`)

> **Statut M2 :** Concurrence complète **Agent A** vs **Agent B** (Critique zone par zone, Juge Beauté/Fun et Auditeur Technique `800×360` — arbitrage Coordinateur en attente).  
> **Règles Charte :** `0` gore, `0` disparition instantanée sans shrink-pop (`0.18 s`), `5–7` particules cartoon max (hors pluie or `ZombieTresor`), `0` fumée opaque grise/noire, `0 Highlight`.

---

## 1. Diagnostic des écarts actuels (`copies_travail/`)
1. **Sur-utilisation de `SparkleBubble` (`VFXManager.luau` l.2148, l.2167, l.2211, l.3378) :**
   - `DeathSparkleBurst` (mort standard), `TreasureCoinShower` (`ZombieTresor`), `GigogneSplitSparkles` (`ZombieGigogne`), et `BossDeathSparkles` utilisent tous `SparkleBubble` !
2. **Emojis dans les popups de mort (`VFXManager.luau` l.2173 `"🪙 +$"` et l.2218 `"💥 KO!"`) :**
   - Peuvent être remplacés avantageusement par `IC_CashSpark.png` (sur `ZombieTresor`) et un tag `"KO!"` typographique net + `SP_ShockStarburst`.
3. **Mort `ZombieBarilTox` (`ZombieAbilities.luau` l.1005–1016) :**
   - Émet simultanément `"ZAB" ab="ToxicSplash"` ET `"X" e="Acide"`, ce qui déclenche `CartoonFireBlast` ou double `ShockRing` si `playStandardOrElementalImpact` n'est pas routé sur `playAcidImpact`.

---

## 2. Références Garden Warfare exploitées (Zéro copie)
| Référence | Observation visuelle | Principe transposé dans Brainrot Garden (Niv. 4) |
| :--- | :--- | :--- |
| **`gw1-10`** *(1280×720)* | Vanquish clair et joyeux : pop instantané avec texte de récompense lisible et 0 gore. | Shrink-pop `0.18 s` + mini tag `"KO!"` net + `ShockRing` court. |
| **`gw2-01`** *(1920×1080)* | Dissipation rapide d'un personnage KO avec éclats colorés qui libèrent immédiatement le champ de vision. | Particules `Lifetime <= 0.34 s` s'effaçant à `1` pour dégager la ligne de tir. |
| **`bfn-01`** *(1754×970)* | Étoile d'éclatement cartoon à la disparition sans fumée sombre persistante. | `FB_PeaPop_4x4` + `FB_ShockRingCartoon_4x4` sur la mort standard. |
| **`bfn-02`** *(1200×674)* | Cœur lumineux bref + traits radiaux propres lors d'un KO puissant. | Gerbe or `IC_CashSpark` + `SP_ShardDiamond` sur `ZombieTresor` ; éclats roses sur `ZombieGigogne`. |

---

## 3. Candidate A — Agent A (« Fidèle amélioré »)

### Description
Conserve exactement le rythme `ZDeath` (`0.62 s` chute squelettique puis `0.18 s` shrink-pop avec rebond `1.12× -> 0.05×`), remplace `CartoonImpact` par `FB_PeaPop_4x4`, `SparkleBubble` sur `ZombieTresor` par `IC_CashSpark` (`#FFE036`), `BarilTox` par `FB_AcidToxicBubble_4x4`, et `ZombieGigogne` scission par `FB_PopcornBurst_4x4` teinté rose `#FF9CE6`.

### Chronologie par phase (secondes)
1. **Anticipation / Pop initial (`0.000 → 0.220 s`) :** `ZombieAnimationController` joue `deathPopAmp` (`Pelvis +0.34uy`, `Head +0.22p`) + clip `Death`.
2. **Libération & Impact mort (`0.000 → 0.360 s`) :**
   - `t = 0.000 s` : Son `Zombie_Death` (ou `UI_CapsuleRare` Trésor / `Zombie_BarilToxSplash` Baril / `Zombie_GigognePop` Gigogne).
   - `ShockRing` sol (`3.2 st` standard, `4.6 st` Trésor, `4.4 st` BarilTox) + `CoreFlash` (`0.16–0.22 s`) + `5–7` particules cartoon (`<= 10` sur Trésor) + popup `"KO!"` / `"+$"`.
3. **Shrink-pop final (`0.620 → 0.800 s`) :** Rebond `1.12×` (`0..0.28 u`) puis rétrécissement `0.05×` en `0.18 s` (`scheduleZombieDeathShrinkPop`).
4. **Retour au calme (`0.850 s`) :** `Debris:AddItem(zombie.model, 0.85)`, `0` VFX actif restant.

### Couleurs, sons & paramètres Roblox (Candidate A)
- **Couleurs :**
  - Standard `"D"` : Cœur `#D2F5C3` (`rgb(210,245,195)`), Anneau `#91EB82` (`rgb(145,235,130)`).
  - `ZombieTresor` : Cœur `#FFF5AA` (`rgb(255,245,170)`), Or `#FFE036` (`rgb(255,224,54)`).
  - `ZombieBarilTox` : Lime `#9AF53A` (`rgb(154,245,58)`), Violet `#732DB9` (`rgb(115,45,185)`).
  - `ZombieGigogne` : Rose `#FF9CE6` (`rgb(255,156,230)`), Cœur `#FFEBFA` (`rgb(255,235,250)`).
- **Sons exacts `AudioConfig.luau` :** `Zombie_Death`, `UI_CapsuleRare`, `Zombie_BarilToxSplash`, `Zombie_GigognePop`.
- **Paramètres Roblox précis :**
  - `DeathPop` (`ParticleEmitter`) : `FB_PeaPop_4x4` (`Emit(6)` `Élevé` / `Emit(3)` `Léger`, `Lifetime 0.18..0.30`).
  - `TreasureCoinShower` (`ParticleEmitter`) : `IC_CashSpark`, `Acceleration = (0, -14, 0)`, `EmissionDirection = Top`, `SpreadAngle = 75°`, `Emit(10 / 5)`.
  - `Highlight` : **`0`**.

### Métadonnées Textures (Candidate A)
```json
[
  {
    "texture_key": "FB_PeaPop_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
    "existing_vfxassets_ref": "DeathPop standard",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 6, "size": "0.95->1.85", "lifetime": "0.18..0.30" },
    "leger_settings": { "emitCount": 3, "size": "0.85->1.66", "lifetime": "0.16..0.27" }
  },
  {
    "texture_key": "IC_CashSpark",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_CashSpark.png",
    "existing_vfxassets_ref": "Remplace SparkleBubble sur TreasureCoinShower",
    "size": "256x256",
    "alpha_mode": "Straight RGBA",
    "eleve_settings": { "emitCount": 10, "size": "0.48->0.12", "lifetime": "0.28..0.44" },
    "leger_settings": { "emitCount": 5, "size": "0.43->0.10", "lifetime": "0.25..0.38" }
  },
  {
    "texture_key": "FB_AcidToxicBubble_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_AcidToxicBubble_4x4.png",
    "existing_vfxassets_ref": "BarilToxDrops",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 5, "size": "0.85->1.55", "transparency": "0.24->1" },
    "leger_settings": { "emitCount": 2, "size": "0.76->1.39", "transparency": "0.30->1" }
  }
]
```

---

## 4. Candidate B — Agent B (« Plus spectaculaire / stylisé mais lisible »)

### Description
Rend chaque mort de zombie aussi expressive qu'un vanquish *Garden Warfare* sans jamais gêner les zombies derrière lui :
1. **Mort Standard (`"D"`) :** Anneau sol cranté `FB_ShockRingCartoon_4x4` + `SP_ShockStarburst` bref (`0.12 s`) + `6` particules `FB_PeaPop_4x4` (`3` en `Léger`) + tag `"KO!"` propre sans emoji (`TextLabel` vert-citron cerclé d'encre sombre, `UIScale` `0.45 -> 1.25 -> 1.0`), suivi du shrink-pop `0.18 s` à `0.62 s`.
2. **`ZombieTresor` (Pactole) :** Double fontaine dorée : `IC_CashSpark` (`8` pièces tournoyantes gravitaires `Acceleration = (0, -16, 0)`) + `SP_PrismaticGlint` (`4` éclats étoiles or) + anneau `FB_ShockRingCartoon_4x4` or + badge `IC_CashSpark` à côté de `"+$"`.
3. **`ZombieBarilTox` (Explosion Anti-Soin) :** Déduplique les événements `"ZAB"`/`"X"` en une seule onde de choc translucide lime-violet (`FB_ShockRingCartoon_4x4`, `r = 7.5 st`, `Transparency 0.54 -> 1`) + `6` bulles montantes `FB_AcidToxicBubble_4x4` (`0` brouillard opaque).
4. **`ZombieGigogne` (Scission 1 → 2) :** Pop élastique rose `#FF9CE6` avec **`2` arcs directionnels `SP_ShardDiamond`** pointés à gauche et droite (matérialisant la séparation en 2 mini-zombies!) + `FB_PopcornBurst_4x4` rose (`5` part.) + `FB_ShockRingCartoon_4x4`.

### Chronologie par phase (secondes)
1. **Pop initial (`0.000 → 0.220 s`) :** `ZDeath` + `deathPopAmp` + `CoreFlash` (`0.16 s`) + `SP_ShockStarburst` (`0.12 s`) + `FB_ShockRingCartoon_4x4` (`0.28 s`).
2. **Gerbe & Tag (`0.020 → 0.360 s`) :** Émission `FB_PeaPop_4x4` / `IC_CashSpark` / `FB_AcidToxicBubble_4x4` (`5–7` part. standard, `8+4` Trésor) + popup `"KO!"` (`0.58 s`).
3. **Shrink-pop final (`0.620 → 0.800 s`) :** Rebond `1.14×` puis shrink `0.05×` en `0.18 s`.
4. **Retour au calme (`0.850 s`) :** Modèle détruit, `0` particule ni anneau actif.

### Couleurs, sons & paramètres Roblox (Candidate B)
- **Couleurs :** Identiques à A par archétype (`#91EB82` standard, `#FFE036` Trésor, `#9AF53A`+`#732DB9` BarilTox, `#FF9CE6` Gigogne).
- **Sons exacts `AudioConfig.luau` :** `Zombie_Death`, `UI_CapsuleRare`, `Zombie_BarilToxSplash`, `Zombie_GigognePop`.
- **Paramètres Roblox précis :**
  - `FB_ShockRingCartoon_4x4` : `Orientation = FacingCameraWorldUp` (ou mesh `VFXMesh_ShockRing` plat au sol), `Lifetime = 0.26..0.34`, `Transparency = 0.15 -> 1`.
  - `TreasureCoins` (`IC_CashSpark`) : `RotSpeed = -240..240`, `Acceleration = Vector3.new(0, -16, 0)`, `Size = 0.50 -> 0.14`, `LightEmission = 0.85`.
  - `Highlight` : **`0`**.

### Métadonnées Textures (Candidate B)
```json
[
  {
    "texture_key": "FB_ShockRingCartoon_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
    "existing_vfxassets_ref": "Anneau cranté mort / scission / baril",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 1, "size": "0.9->3.4", "lifetime": "0.24..0.32" },
    "leger_settings": { "emitCount": 1, "size": "0.81->3.06", "lifetime": "0.22..0.28" }
  },
  {
    "texture_key": "FB_PeaPop_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
    "existing_vfxassets_ref": "DeathPop standard",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 6, "size": "0.95->1.85" },
    "leger_settings": { "emitCount": 3, "size": "0.85->1.66" }
  },
  {
    "texture_key": "IC_CashSpark",
    "path": "docs/preparation_vfx_beau/textures/finales/icons/IC_CashSpark.png",
    "existing_vfxassets_ref": "Fontaine pièces ZombieTresor",
    "size": "256x256",
    "alpha_mode": "Straight RGBA",
    "eleve_settings": { "emitCount": 8, "size": "0.50->0.14", "lifetime": "0.28..0.44" },
    "leger_settings": { "emitCount": 4, "size": "0.45->0.12", "lifetime": "0.25..0.38" }
  },
  {
    "texture_key": "FB_PopcornBurst_4x4",
    "path": "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PopcornBurst_4x4.png",
    "existing_vfxassets_ref": "Remplace SparkleBubble sur scission ZombieGigogne",
    "size": "512x512 (4x4)",
    "alpha_mode": "Straight RGBA, #FFFFFF tintable",
    "eleve_settings": { "emitCount": 5, "size": "0.75->1.35" },
    "leger_settings": { "emitCount": 2, "size": "0.68->1.21" }
  }
]
```

---

## 5. Évaluation Multi-Agents (F04)

### 5.1 Critique Zone par Zone
| Zone | Candidate A (`/10`) | Candidate B (`/10`) | Analyse détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Corps KO** | `8.5/10` | **`9.3/10`** | Le shrink-pop `0.18 s` est identique et fluide ; B ajoute un pop visuel `SP_ShockStarburst` et des vecteurs gauche/droite sur `ZombieGigogne` qui expliquent instantanément la scission. |
| **(b) Particules** | `8.4/10` | **`9.4/10`** | `IC_CashSpark` en fontaine gravitaire sur `ZombieTresor` est infiniment plus lisible et gratifiant que `SparkleBubble`. |
| **(c) Sol / Anneau** | `8.6/10` | **`9.1/10`** | Déduplication propre de `ZombieBarilTox` évitant double explosion sur le terrain. |
| **(d) Popups / HUD** | `8.0/10` | **`9.2/10`** | Suppression des emojis `"💥"` / `"🪙"` au profit d'un badge `IC_CashSpark` et d'un `"KO!"` typographique net à `800×360`. |
| **(e) Arrière-plan / Ambiance** | `8.8/10` | **`9.2/10`** | Zéro fumée opaque, libération immédiate de la ligne de vue vers les zombies suivants. |
| **Total moyen** | **8.46/10** | **9.24/10** | Avantage lisibilité à B (arbitrage Coordinateur en attente). |

### 5.2 Juge Beauté / Fun & Auditeur Technique
- **Juge Beauté/Fun :** **A (`PASS`)** / **B (`PASS`)** — *« Fontaine de pièces dorées, éclatement Gigogne lisible et KO cartoon sans gore : 100 % fidèle à l'esprit Garden Warfare. »*
- **Auditeur Technique (`800×360` & Réseau) :**
  - `Highlight` : `0`. `MAX_CONCURRENT_VFX` : `120 / 60`. `MAX_ACTIVE_BILLBOARDS` : `28 / 14`.
  - Attention : `scheduleZombieDeathShrinkPop` appelle `zModel:ScaleTo()` sur le **zombie** uniquement (autorisé : l'interdit Charte concerne exclusivement les plantes `Motor6D`, pas les `Debris` zombies pendant `0.18 s`).
  - Réseau : 1 paquet `"D"` par mort (`<= 95 st`, batch `0.06 s`), `< 0.08 Ko/s`.

### 5.3 Synthèse & Plan d'Intégration Futur (NON appliqué — arbitrage en attente)
- **Statut arbitrage Coordinateur :** **En attente de décision (A vs B)**.
- **Plan d'intégration futur (non appliqué) :**
  1. `src/client/modules/VFXManager.luau` : mettre à jour `playZombieDeathFX` (l.2109–2228), `BarilToxSplash` (l.3154) et `GigognePop` (l.3358) avec `FB_ShockRingCartoon_4x4`, `IC_CashSpark`, `FB_PopcornBurst_4x4`, et remplacer `"💥 KO!"`/`"🪙 +$"`.
  2. `src/server/ZombieAbilities.luau` : ne plus émettre un second paquet `"X"` redondant sur `ZombieBarilTox` (l.1013) une fois `BarilToxSplash` unifié.
