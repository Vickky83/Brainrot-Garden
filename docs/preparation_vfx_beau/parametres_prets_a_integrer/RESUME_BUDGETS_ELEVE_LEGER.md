# Résumé des Budgets `Élevé` vs `Léger` (Mobile `800×360` / `ScreenGui 705×280`)

> **Référentiel :** `CHARTE_JUICE_VFX_ANIMATIONS.md` (Niveau 4, Profil `"B"`) + correctifs V2 intégrés (`M4`).

---

## 1. Plafonds Globaux Client & Réseau 20 Joueurs

| Paramètre | Mode **`Élevé`** (Cible B) | Mode **`Léger`** (Mobile faible perf) | Invariant vérifié |
| :--- | :---: | :---: | :--- |
| **`MAX_CONCURRENT_VFX`** | **`120`** *(plafond strict, 0 dépassement `+8`)* | **`60`** | `VFXManager` / `tryAcquireVFXSlot` |
| **`MAX_ACTIVE_BILLBOARDS`** | **`28`** | **`14`** | `VisualFXController` (`2` max / herbe `F06`) |
| **`maxEffectsPerSec`** | **`90 / s`** | **`42 / s`** | `VFXConfig.QUALITY_PRESETS` |
| **`particleCountMult` / `SizeMult`** | `1.00` / `1.05` | **`0.48`** / **`0.945`** (`×0.90`) | `JuiceConfig.GetEffectiveProfile` |
| **Secousses caméra (`CameraShake`)** | Boss (`0.34–0.40`) & `"X"` (`0.28`) | **`0` strict** | Coupé sur `Leger` et > `55 st` |
| **Vignette Boss (`BossVignetteOverlay`)** | `Transparency >= 0.76` | **`Transparency >= 0.86`** | Jamais blanche, 0 occlusion boutons |
| **`UIScale` Popups Monde / Pulse HUD** | Monde `<= 1.25×` / HUD `<= 1.26×` | Monde `<= 1.20×` / HUD `<= 1.26×` | Correctif V2 `(a)` + debounce `0.24 s` |
| **`Highlight` globaux / VFX combat** | `<= 5` *(capsules/Boss/sélection)* / **`0` VFX** | `<= 5` / **`0` VFX** | `0 Highlight` sur `F01..F06, F08..F10` |
| **`ViewportFrame` Labo (`F08`)** | **`0 ParticleEmitter`**, `12` éclats 3D max | **`0 ParticleEmitter`**, `6` éclats 3D max | `VFXMesh_ShockRing` & `ImpactBurst` |
| **Survoltage `F09` (`4.0 s`)** | `2` anneaux `±18°`, `Rate 6/s`, cap parcelle **`45/s`** | `1` anneau, `Rate 3/s`, cap parcelle **`22/s`** | `Trove` lié à `plantModel.Destroying` |
| **Météo `F10` (double Locale+Globale)** | `overlapScale = 0.65`, cap **`<= 34/s`**, `catEm = true` | `overlapScale = 0.55`, cap **`<= 15/s`**, **`catEm = false`** | Correctif V2 `(b)` + `Metalness = 0` |
| **Distance Culling & Réseau 20J** | Client `<= 90 st` / Serveur `<= 95 st` (`< 2 Ko/s`) | Client `<= 90 st` (`68 st` météo) / Serveur `<= 95 st` | `CombatVFXBatch` `UnreliableRemoteEvent` `0.06 s` |
| **Retour au calme strict** | **`0.28 s` à `4.22 s` (`< 5.0 s`)** | **`0.24 s` à `4.22 s` (`< 5.0 s`)** | `ActiveVFX == 0`, pivots `0.0000 st` |
