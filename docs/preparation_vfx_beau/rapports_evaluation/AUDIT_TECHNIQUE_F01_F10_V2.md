# Re-Audit Technique Indépendant V2 — Post-Réparation `_v2`/`_v3` (`F01`–`F10`)

> **Auditeur :** Agent Technique (Mobile `800×360` / `ScreenGui 705×280`, Budgets, Réseau & Intégration)  
> **Règle d'intégrité :** Lecture seule totale ; `AUDIT_TECHNIQUE_F01_F10.{md,json}` (Round 1) conservés intacts ; rapport V2 écrit exclusivement dans `AUDIT_TECHNIQUE_F01_F10_V2.{md,json}`.

---

## 1. Preuves Empiriques des Commandes & Vérifications Disque

| Vérification | Commande / Source | Résultat mesuré | Statut |
| :--- | :--- | :--- | :---: |
| **`selene`** | `selene.exe docs/preparation_vfx_beau/prototypes` | `0 errors`, `0 warnings`, `0 parse errors` (`exit 0`) | ✅ **PASS** |
| **`stylua --check`** | `stylua.exe --check docs/preparation_vfx_beau/prototypes` | `0` diff de formatage (`exit 0`) | ✅ **PASS** |
| **JSON `familles/F01..F10.json`** | Script de validation sur disque | `10/10` JSON valides ; `F02` `texture_meta` complet **`14/14` sur `candidate_a` ET `14/14` sur `candidate_b`** ; `0` chemin manquant sur disque ou hors `TEXTURES_MANIFEST.json` | ✅ **PASS** |
| **Sync `GameConfig` & `AudioConfig`** | `copies_travail/src/shared/{GameConfig,AudioConfig}.luau` | `10/10` herbes `F06` (`HoldDuration` & `Rarity` exacts) ; `10/10` météos `F10` (`6` locales + `4` globales exactes) ; `56/56` clés audio JSON dans `AudioConfig.Sounds` ; `0` texture manquante dans `F01..F10.md` (`SP_PeaCore_White` retiré de `F10.md`) | ✅ **PASS** |
| **Prototypes `prototypes/*.luau`** | `F01_05_*` & `F06_10_*` | `0` chemin fictif (`61/61` refs valides), `0` clé audio fictive (`Weed_*Scream` & `Plant_Uproot` exacts), plafond strict `<= 120/60` | ✅ **PASS** *(avec warnings mineurs)* |
| **Intégrité SHA-256** | `verify_sha256_integrity.py --allow-sibling-prep` | `0` fichier jeu ajouté (`dont hors prep (jeu): 0`), `0` supprimé, `25/25` `copies_travail` identiques octet-pour-octet *(1 fichier modifié hors VFX dans dossier parallèle `docs/preparation_sons_beaux/prototypes_audio/qa_report.json`)* | ✅ **PASS (Jeu intact)** |

---

## 2. Vérification des Corrections Round 1 → Round 2 (`prototypes/*.luau`)

1. **`F01_05_CombatVFXProto.luau` & `F01_05_VFXProfiles.luau` :**
   - ✅ **Plafond strict `maxConcurrentVFX` (`<= 120` Élevé / `<= 60` Léger sans `+8`) :** corrigé dans `tryAcquireVFXSlot` (`L219–226`).
   - ✅ **`.Texture` et `.FlipbookLayout` assignés :** `emitBurst` (`L375–382`) assigne `emitter.Texture = resolveTexturePath(textureKey)` + `Grid4x4`/`OneShot` ; `ProtoF02Beam` (`L808`), `BossArrivalBeam` (`L1149`) et `BossShockBeam` (`L1182`) assignent `.Texture` via `resolveTexturePath`.
   - ✅ **`DioneeCroqueuse` (`SP_ChompBiteArc`) :** `emitCount = 1` strict (`F01_05_VFXProfiles.luau` `L287/296`, `F01_05_CombatVFXProto.luau` `L688–694` `overrideCount = 1`) + `ChompSquashProxy` horizontal `+X`.
   - ✅ **Cycle de vie `Trove` :** `popIn.Completed:Once` (`L489`) et `zombieModel.Destroying:Once` (`L526`) sans accumulation de connexions.
   - ⚠️ **Warning mineur (`L486`) :** `ProtoPopup` `BillboardGui` (monde, non HUD) applique `UIScale = 1.32` sur priorité en Candidate B (`1.25` recommandé par Charte §3.8 pour les popups dégâts ; le badge HUD `F07` est bien `<= 1.26×`).
2. **`F06_10_WorldVFXProto.luau` :**
   - ✅ **Chemins textures corrigés (`18/18` valides) :** `FB_ShockRingCartoon_4x4.png`, `TR_BeamTexture.png`, `FB_JuiceOverdrive_4x4.png`, `FB_PeaPop_4x4.png`, `IC_CashSpark.png`, `IC_ScreamBurst.png`, etc.
   - ✅ **Herbes `F06` synchronisées :** `10/10` profils `WEED_PROFILES` (`L210–351`) alignés sur `GameConfig.WEED_TYPES` et `AudioConfig.Sounds` (`Plant_Uproot` sur `CramponPousse`, `Weed_*Scream` exacts), culling `<= 90 st`, caps `120/60` & `28/14`.
   - ✅ **Pulse HUD `F07` :** `triggerSafeHudBadgePulse` (`L826–869`) utilise un `UIScale` mis en cache (`F07_HudPulseScale`) + debounce `0.24 s` + plafond strict `<= 1.26×` (`1.24` en B / `1.16` en A).
   - ✅ **Coup de Jus `F09` (`_v2` complet) :** `PlayJuiceSurgeSequence` (`L1131–1327`) implémente `FB_ShockRingCartoon_4x4`, `2` anneaux orbitaux `VFXMesh_ShockRing` à `±18°` (`1` en `Léger`), `FB_JuiceOverdrive_4x4` lissé sous cap parcelle `<= 45/s` (`Eleve`) / `<= 22/s` (`Leger`), `TR_SonicRibbon`, contraction `0.25 s` à `3.75 s`, micro-flash `0.14 s` à `4.00 s`, **`0 Highlight`** strict et `Plant_Fertilize` (`Juice_Activate` en recommandation future).
3. **`F06_10_LabAndWeatherProto.luau` :**
   - ✅ **Chemins textures corrigés (`15/15` valides) :** `FB_ShockRingCartoon_4x4.png`, `FB_PeaPop_4x4.png`, `FB_JuiceOverdrive_4x4.png`, `TR_BeamTexture.png`.
   - ✅ **`F08` Labo 3D :** **`0 ParticleEmitter` dans `ViewportFrame`** vérifié (`L245–249`, `L422–485`) ; géométrie 3D pure `VFXMesh_ShockRing` / `VFXMesh_ImpactBurst` + `GraftBridge_*` double-ton.
   - ✅ **`F10` Météo & Catégories :** `catEm.Enabled = (qual == "Eleve")` (`L1000–1001`), `MetalnessLock = 0` & `Roughness 0.72..0.92`, bulles dans bande visible `Y = 6..18` (ancre `+12.5`), clamp double-météo strict `<= 34/s` (`Eleve`) / `<= 15/s` (`Leger`).
   - ⚠️ **Warnings mineurs :** `overlapScale` vaut `0.65` en `Leger` avant clamp (`L875`) vs `0.55` dans `F10_meteo_frutiger_aero.json` (clamp `<= 15/s` reste garanti) ; `FB_FrutigerBubbles_4x4.png` a `57` px halo magenta dans `TEXTURES_MANIFEST.json` (`_White` = `0`) et `FB_JuiceOverdrive_4x4.png` a `empty_frames = [15]`.

---

## 3. Verdicts Techniques par Famille (`F01`–`F10`)

| Famille | Verdict V2 | Preuves & Warnings résiduels |
| :--- | :---: | :--- |
| **`F01` — Tir normal** | ✅ **`PASS`** | Spec A/B + proto conformes : `0 ShockRing` sur `"H"`, `0` shake, `0 Highlight`, `.Texture` + `.FlipbookLayout` assignés, `<= 120/60`, calm `0.40 s`. |
| **`F02` — Tir spécial (14 sous-cas)** | 🟡 **`PASS_WITH_WARNINGS`** | `14/14` sous-cas complets (`texture_meta` A & B `14/14`), `+8` supprimé, `ProtoF02Beam` texturé, `SP_ChompBiteArc` `emitCount=1`. *Warning :* `UIScale = 1.32` sur `BillboardGui` monde prioritaire (non HUD). |
| **`F03` — Zombie touché** | 🟡 **`PASS_WITH_WARNINGS`** | `0 Highlight`, flash `0.075 s` sans `(1,1,1)` + `Destroying`, `+8` supprimé, `IC_CritStarBadge`/`IC_ShieldBreak` câblés. *Warning :* `UIScale = 1.32` sur `BillboardGui` monde prioritaire. |
| **`F04` — Zombie mort** | 🟡 **`PASS_WITH_WARNINGS`** | `0 Highlight`, shrink-pop `0.18 s`, `+8` supprimé, `FB_ShockRingCartoon_4x4` & `IC_CashSpark`. *Warning :* `UIScale = 1.32` sur `BillboardGui` monde prioritaire. |
| **`F05` — Boss & Mini-Boss** | 🟡 **`PASS_WITH_WARNINGS`** | `0 Highlight` VFX, `0` shake `Leger`, vignette `>= 0.76/0.86`, `BossArrivalBeam`/`BossShockBeam` texturés `TR_BeamTexture`, télégraphe Titan `2` cases, `+8` supprimé. *Warning :* `UIScale = 1.32` sur `BillboardGui` `ETOURDIE!`. |
| **`F06` — Herbe criarde** | ✅ **`PASS`** | `10/10` herbes synchronisées `GameConfig` & `AudioConfig` (`Weed_*Scream` + `Plant_Uproot`), pivot `0.0000 st` restauré, `<= 2` billboards fusionnés, culling `90 st`, `120/60` & `28/14`. |
| **`F07` — Récompenses** | ✅ **`PASS`** | Chemins valides, pulse HUD via `UIScale` caché + debounce `0.24 s` `<= 1.26×`, `isOwner==true`, `LootCapsule` `1.90->0.65` avec `<= 5 Highlight`, culling `90 st`. |
| **`F08` — Labo 3D** | ✅ **`PASS`** | `0 ParticleEmitter` dans `ViewportFrame`, `VFXMesh_ShockRing`/`ImpactBurst`, `GraftBridge_*` double-ton, `LabFusion` monde avec chemins valides, culling `90 st`. |
| **`F09` — Coup de Jus `4.0 s`** | 🟡 **`PASS_WITH_WARNINGS`** | `0 Highlight` strict, `Plant_Fertilize` (`Juice_Activate` = recommandation future), proto `_v2` complet (`±18°` orbitaux, `FB_JuiceOverdrive_4x4`, `TR_SonicRibbon`, contraction `0.25 s` + flash `0.14 s`). *Warnings :* `empty_frames=[15]` sur `FB_JuiceOverdrive_4x4.png` ; lier le `Trove` orbital à `plantModel.Destroying` en prod. |
| **`F10` — Météo & Frutiger Aero** | 🟡 **`PASS_WITH_WARNINGS`** | `10/10` météos alignées `GameConfig`, `0 Texture=""`, `SP_PeaCore_White` retiré, `catEm.Enabled=false` en `Leger`, `Metalness=0`, `Roughness 0.72..0.92`, clamp `<= 34/15`. *Warnings :* `magenta_halo_pixels=57` sur `FB_FrutigerBubbles_4x4.png` (`_White=0`) ; `overlapScale` proto `0.65` vs `0.55` JSON en `Leger` avant clamp `15/s`. |
