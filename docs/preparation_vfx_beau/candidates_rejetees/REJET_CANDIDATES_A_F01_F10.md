# Archive — Candidates Agent A Non Retenues & VETO (`F01`–`F10`)

> **Règle d'archivage :** Sur `10/10` familles, **Agent B (`_v2`/`_v3`)** a été retenue par le Coordinateur (`M4`). Toutes les candidates **Agent A** (y compris les **`2` maintenues en `VETO` : `F05 A` et `F09 A`** et les `8` jugées `PASS` mais inférieures en lisibilité/expressivité Niveau 4) sont archivées ci-dessous avec leurs paramètres complets et captures de référence.

---

## 1. Candidates Agent A Rejetées par `VETO` Maintenu

### `F05 A` — Boss & Mini-Boss (« Fidèle amélioré ») — `6.50 / 10` (`VETO`)
- **Planche :** [planche_F05_boss_miniboss.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F05_boss_miniboss.png) (colonne gauche).
- **Spec source :** [F05_boss_miniboss.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/familles/F05_boss_miniboss.json).
- **Motif de VETO maintenu (Round 1 & Round 2) :** Aucun télégraphe sol pendant la charge `1.0 s` (`ZAnticipate`) du `ZombieTitanChantier` (`F01_05_CombatVFXProto.luau` l.1095) — attaque injuste et illisible sur mobile `800×360`. De plus, aucune colonne verticale `BossArrivalBeam` ni icône `IC_CritStarBadge` sur l'étourdissement (`2` hexagones simples). *(Note : corrige la phrase obsolète `A (PASS)` de `F05_boss_miniboss.md` §5.2).*
- **Paramètres complets archivés :**
  - `Highlight` : `0`. `CameraShake` (`Élevé` / `Léger`) : `{ Arrival = 0.38, Stomp = 0.40, Death = 0.34 }` / `0`.
  - `Vignette` : `>= 0.76` (`Élevé`) / `>= 0.86` (`Léger`), durée `0.18 s`.
  - `FB_ShockRingCartoon_4x4` (`Emit(1)`, `2.0 -> 6.4`, `0.32..0.44 s`), `TR_BeamTexture` (`BossShockBeam` uniquement, `Width0 = 1.6 -> 1.1`, `TextureSpeed = 3.5`, `0.24 s`), `TitanWarningZone = nil`.
  - Sons : `Boss_Arrival`, `Boss_Attack`, `Boss_Stomp`, `Boss_Stun`, `Boss_Death`, `Zombie_TitanChantierSlam`.

### `F09 A` — Coup de Jus / Survoltage (`4.0 s`) — `7.06 / 10` (`VETO`)
- **Planche :** [planche_F09_coup_de_jus.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F09_coup_de_jus.png) (colonne gauche).
- **Spec source :** [F09_coup_de_jus.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/familles/F09_coup_de_jus.json).
- **Motif de VETO maintenu (Round 1 & Round 2) :** Rendu et chorégraphie trop sobres/plats pour le moment phare de `4.0 s` Niveau 4 : `1` simple anneau vert au sol, `0` anneau orbital `±18°`, `0` traînée `TR_SonicRibbon` sur projectiles boostés, et coupure sèche `Enabled = false` à `3.75 s` sans contraction ni micro-flash de clôture.
- **Paramètres complets archivés :**
  - `Highlight` : `0`. Son : `Plant_Fertilize`.
  - Phase 1 : pulse `JuiceBoostBtn` `1.00 -> 1.08`.
  - Phase 2 (`0.00..0.35 s`) : `VFXShockRing` (`0.85 -> 4.8 st`) + `CoreFlash` (`0.40 -> 1.65 st`, `0.18 s`) + `6/3` `FB_JuiceOverdrive_4x4`.
  - Phase 3 (`0.35..3.75 s`) : `FB_JuiceOverdrive_4x4` `Rate = 9` (`Élevé`) / `4` (`Léger`), `0` anneau orbital, traînée standard inchangée.
  - Phase 4 (`3.75..4.00+ s`) : `aura.Enabled = false` à `3.75 s`.

---

## 2. Candidates Agent A (`PASS` Round 2) Non Retenues (Surpassées par Agent B)

| Famille | Moy. A (`/10`) | Moy. B (`/10`) | Planche de comparaison | Paramètres complets Agent A | Raison exacte de non-sélection |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **`F01 A`** | `7.96` | **`9.10`** | [planche_F01_tir_normal.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F01_tir_normal.png) | `FB_MuzzleStar_4x4` (`Emit 1`, `0.65->1.15`, `0.10..0.15 s`), `TR_CleanStreak` (`0.16 s`, `Width 0.9->0`, `LightEmission 0.65`), `FB_PeaPop_4x4` (`Emit 2/1`, `0.95->1.75`, `0.18..0.26 s`), `0 ShockRing`, `0` shake, `0 Highlight`. | Corrige les carrés blancs mais reste moins nerveuse/directionnelle que B (absence des aiguilles `VelocityParallel` `SP_ShardDiamond` et du flash impact `SP_ShockStarburst`). |
| **`F02 A` (14 sous-cas)** | `7.46–8.00` | **`8.72–9.12`** | [planche_F02_elements...](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F02_elements_feu_gel_acide_tox_aimant.png) & [planche_F02_plantes...](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png) | Voir détail des 14 sous-cas ci-dessous (`Feu` `8.00`, `Gel` `7.96`, `Acide` `7.80`, `Toxique` `7.72`, `Aimant` `7.76`, `Cristal` `7.56`, `Sonic` `7.56`, `Popcorn` `7.64`, `Rafflesia` `7.54`, `Lotus` `7.50`, `Piment` `7.46`, `BambouSniper` `7.90`, `MaisPopcorn` `7.62`, `DioneeCroqueuse` `7.64`). | Moins expressive et moins distincte entre mécaniques proches que B (pas de traits vitesse `Feu`, pas de sinusoïde `±1.4` `Aimant`, pas de triple arc `AnanasBass`, pas de `4` anneaux `N/S/E/O` lisibles `Piment`). |
| **`F03 A`** | `8.44` | **`9.24`** | [planche_F03_zombie_touche.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F03_zombie_touche.png) | Flash `SurfaceAppearance.Color` `0.075 s` (`alpha 0.62`), flinch `Bone.Transform` `0.18 s`, `SP_ShardDiamond` (`4..6` / `2..3`), `IC_CritStarBadge` & `IC_ShieldBreak` (`22×22`/`18×18`), `0 Highlight`. | N'ajoute ni l'arc frontal de déviation sur `"S"` bloqué, ni les `8` éclats `SP_CrystalFacet_White` sur bris de bouclier, ni les signatures fines `ChefMetal`/`Miroir`/`Fumee`. |
| **`F04 A`** | `8.32` | **`9.22`** | [planche_F04_zombie_mort.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F04_zombie_mort.png) | `ZDeath` + shrink-pop `0.18 s` à `0.62 s`, `FB_PeaPop_4x4` (`6/3`), `IC_CashSpark` (`10/5`), `FB_AcidToxicBubble_4x4` (`5/2`), `FB_PopcornBurst_4x4`, `0 Highlight`. | Moins de punch cartoon sur `"D"` (`0` `FB_ShockRingCartoon_4x4`, `0` `SP_ShockStarburst`) et scission `Gigogne 1->2` sans vecteurs latéraux ni `SP_PrismaticGlint` Trésor. |
| **`F06 A`** | `7.56` | **`9.06`** | [planche_F06_herbe_criarde.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F06_herbe_criarde.png) | Hold `0.28..0.85 s`, restore `0.0000 st`, `LocalTransparencyModifier=1`, vrille `0.38 s`, flip `TruffeRoi` `u=0.45`, `3–4` billboards texte + `IC_ScreamBurst`, `0 Highlight`. | Consomme `3–4` billboards par arrachage (contre `2` fusionnés en B, risquant le plafond mobile `14` en combo rapide) et n'a pas d'anneau de tension au sol ni de traînée de vrille. |
| **`F07 A`** | `7.80` | **`9.12`** | [planche_F07_recompenses.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F07_recompenses.png) | Arc `2.20 st`, `isOwner==true`, pulse HUD `<= 1.26×`, `OrbHudBurst` `3` losanges `Frame` bruts, `LootCapsuleBeam` `TR_BeamTexture` `Width0=2.3 -> 0.85`, `H=26 st`. | `OrbHudBurst` encore en `Frame` bruts (au lieu de `IC_CashSpark` + `SP_PrismaticGlint`), faisceau `LootCapsule` plus large/haut et absence de double anneau gyroscopique cyan sur `⚙️`. |
| **`F08 A`** | `7.80` | **`9.16`** | [planche_F08_labo_3d.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F08_labo_3d.png) | `0 ParticleEmitter` en `ViewportFrame`, `Cylinder` plein + `10` cubes `Block`, `GraftBridge_*` flash uni `0.18 s`, `6` pilules `ExplodedLabel_*`, `LabFusion` sans faisceau `TR_BeamTexture`. | Géométrie 3D basique (`Cylinder`/`Block` traversant la plante) surpassée par les meshes évidés `VFXMesh_ShockRing`, `VFXMesh_ImpactBurst` et la soudure ADN double-ton `0.26 s` de B. |
| **`F10 A`** | `8.18` | **`9.02`** | [planche_F10_meteo_frutiger_aero.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_vfx_beau/planches/planche_F10_meteo_frutiger_aero.png) | Remplacement direct de `Texture=""` par les nouveaux sprites sur ancres `46×1×46` / `42×0.5×42`, `Atmosphere` `0.45 s`, retour calme `<= 1.40 s`, terrain mat-velouté `9.0/10`. | Repli sain mais dépourvu de la couche glossy translucide Frutiger Aero (`Y=6..18`) et des accents de catégories `BG_*` qui donnent sa personnalité unique au jeu. |

### Détail des 14 sous-cas `F02 A` archivés
- **`2.1 Feu A` (`8.00/10`) :** `FB_CartoonFireBlast_4x4` (`4/2`, `2.2->4.1`, `0.20..0.38 s`, `LightEmission 0.78`), double `ShockRing`, shake `0.28` `Élevé` / `0` `Léger`.
- **`2.2 Gel A` (`7.96/10`) :** `TR_GelTrail` (`0.18/0.14 s`, `0.9->0`), `FB_IceCristalShatter_4x4` (`2/1`, `1.1->2.0`), `IsFrozen` `Rate 8/4`.
- **`2.3 Acide A` (`7.80/10`) :** `TR_AcidTrail` (`0.20/0.16 s`), `FB_AcidToxicBubble_4x4` (`2/1`, `1.2->2.3`), flaque translucide `>= 0.52` (`0.38 s`).
- **`2.4 Toxique A` (`7.72/10`) :** `FB_AcidToxicBubble_4x4` (`3/2`, `#A5FF37`/`#AE44E2`, `0.45->1`), `TR_AcidTrail`, `FB_HealLeafCross_4x4` (`2/1` uniquement sur synergie `BioToxique`).
- **`2.5 Aimant A` (`7.76/10`) :** `TR_BeamTexture` (`0.24->0.02`, `TextureSpeed 3.2`), `FB_MagnetGlitchArc_4x4` (`4/2`, `0.60->1.25`).
- **`2.6 Cristal A` (`7.56/10`) :** `TR_BeamTexture` (`0.22->0.14`), `FB_IceCristalShatter_4x4` (`2/1`), `SP_PrismaticGlint_White` (`2/1`).
- **`2.7 Sonic A` (`7.56/10`) :** `FB_SonicPulseRing_4x4` (`2/1`, `1.2->3.8`), `SP_WaterDroplet_Clean` (`3/1`, `0.32->0.08`), `ShockRing` `0.38 s`.
- **`2.8 Popcorn A` (`7.64/10`) :** `FB_PopcornBurst_4x4` (`4/2`, `0.85->1.65`), `ShockRing` doré `3.4 st` (`0.28 s`), `0` shake.
- **`2.9 Rafflesia A` (`7.54/10`) :** Souffle cône `+X` `35°` `FB_AcidToxicBubble_4x4` (`4/2`, `0.45->1`), `ShockRing` `3.8 st` (`0.30 s`).
- **`2.10 Lotus A` (`7.50/10`) :** `TR_GelTrail` (`0.18/0.14 s`), anneau hexagonal `4.4 st` (`>= 0.55`), `FB_IceCristalShatter_4x4` (`3/2`), tag `+20%`.
- **`2.11 Piment A` (`7.46/10`) :** `FB_CartoonFireBlast_4x4` (`Rate 6/3`, `0.28->0`), `TR_CleanStreak` rouge `#FF3E2E`.
- **`2.12 BambouSniper A` (`7.90/10`) :** `TR_BeamTexture` (`0.18->0.06`, `0.18 s`), `FB_PeaPop_4x4` (`2/1`, `0.85->1.55`).
- **`2.13 MaisPopcorn A` (`7.62/10`) :** Tirs `1..3` `FB_PeaPop_4x4` (`2/1`), tir `4` `1.25×` + `FB_PopcornBurst_4x4` (`5/2`) + stun `1.5 s`.
- **`2.14 DioneeCroqueuse A` (`7.64/10`) :** `SP_ChompBiteArc` (`emitCount=1`, horizontal `+X`, `1.5->0.8`), `FB_PeaPop_4x4` (`4/2`), mastication `4.5 s`.
