# Rapport de Vérification Luau — Jalon M2B (`Brainrot Garden`)

> **Portée :** Prototypes Luau isolés sous `c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\prototypes_luau\`  
> **Zéro effet de bord :** Aucun fichier de production (`src/`, `blender/`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`) n'a été modifié.  
> **Outillage vérifié :** `selene 0.33.0`, `stylua 2.7.0`, `lune 0.11.2`.

---

## 1. Inventaire des Fichiers Créés & Correctifs Appliqués (Itération 1)

| Fichier | Rôle principal & Correctifs appliqués | `--!strict` & Commentaires FR |
| :--- | :--- | :---: |
| `prototypes_luau/PlantAnimProfilesV2.luau` | Profils de personnalité & enveloppes `Motor6D.C0` des 6 plantes pilotes ; suivi retardé `Hat` (`0.035 s`) C0-continu nul aux bornes `[antSec + hatLagSec, totalDur]` ; `MaisPopcorn` aligné à `burstCount = 1, burstDelay = 0, sockets = { "Muzzle_L", "Muzzle_R" }` ; `RafflesiaToxique` rétabli à `isArmedLimbs = false, attachTarget = "Core", burstCount = 1, sockets = { "Muzzle_Core" }` (+ `specialSockets`) ; contrat `LOCKED_HEAD_SPECIES` & priorité hybride `Limbs > Core` + `35 %` sur `Stem`. | ✅ |
| `prototypes_luau/PlantAdditiveStatesV2.luau` | Durées `Appear` (`0.34–0.48 s`) et `Move` (`0.28–0.40 s`) dédiées par espèce ; spécialisation de `ComputeSlowOffset`, `ComputeHealOffset` et `ComputeJBOffset` pour chacune des 6 plantes pilotes ; séquence 3 actes **`ComputeChewOffset`** de `DioneeCroqueuse` (`4.45 s` : `0.52 s` fente + `3.23 s` 6 mâchonnements asymétriques décroissants + `0.70 s` déglutition, retour strict `CFrame.identity`) ; contrat **`PDeath`** (`0.42 s` sur clone détaché sans `ScaleTo`). | ✅ |
| `prototypes_luau/ZombieAnimClipsV2.luau` | Pistes `Bone.Transform` Model-Space sur armature canonique `17` os (`Mesh_Body` continu, `0` découpage mannequin) alignées sur `07_ZombieBasique.md` & `PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md` (`Idle = 1.20 s`, `Walk = 1.1333 s` boiterie `56%/44%`, `ZSpawn = 0.50 s`, `ZAnticipate = 0.32 s`, `Bite = 0.70 s`, `ZTaunt = 0.60 s`, `BuffReact = 0.38 s`, `ZReact = 0.72 s` double-flex `bfn-45`) ; **`Shin.L <= 0` et `Shin.R <= 0` garantis sur 100 % des keyframes de tous les clips** (`VerifyZeroKneeHyperextension`). | ✅ |
| `prototypes_luau/WeedScreamAnimV2.luau` | Machine à états client des 6 états des Herbes criardes (`Idle <= 90 st`, `Panique <= 14 st`, `Arrachage` hold `0.35 s` plafonné à `pullLift <= 0.15 st`, `vibAmp <= 0.085 st`, `tilt <= 0.09 rad`, restauration exacte **`0.0000 st`** à l'annulation, `Cri` vrille `0.38 s`, `Recompense`, `Disparition`). | ✅ |
| `prototypes_luau/LabSpecialMomentsV2.luau` | Séquences `TweenInfo` / cascades client pour Labo vue éclatée (`0.06 s` + `0.32 s Back.Out`, `0 ParticleEmitter`, anti-chevauchement pilules), Greffe (`0.28 + 0.07 + 0.26 + 0.28 + 0.14 s` + cascade `0.04 s` + reset `< 0.4 s`), Naissance hybride (`0.46 s` + `0.05 s` + triple anneau or), Boss Arrivée/Stomp (vignette `Transparency >= 0.76`), Orbes (`arc 2.20 st`, filtre `isOwner`, pulse `<= 1.26×`), budgets réseau (`<= 95 st`, `0.06 s`, `UnreliableRemoteEvent`). | ✅ |
| `prototypes_luau/FrutigerAeroAnimMod.luau` | Modificateur aquatique/glossy borné Charte Juice Niv. 4 (`<= 1.26×` HUD, `0 ScaleTo`, `<= 0.14 st`, `<= 0.18 rad`) et 100 % réversible. | ✅ |
| `prototypes_luau/tests/run_all.luau` | Suite de tests exécutée sous `lune 0.11.2` avec shim déterministe `Vector3` / `CFrame` / `TweenInfo` vérifiant les 7 familles `(a)` à `(g)` + non-régression complète des correctifs de l'Itération 1. | ✅ |

---

## 2. Sorties Exactes des Commandes de Vérification

### 2.1 `selene` (Lint Statique — `std = "roblox"`)
Commande exécutée :
```powershell
$env:Path = "$env:USERPROFILE\.rokit\bin;$env:Path"
selene --config c:\Users\steve\Desktop\Roblox\selene.toml c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\prototypes_luau
```
Sortie exacte :
```text
Results:
0 errors
0 warnings
0 parse errors
SELENE_EXIT=0
```

### 2.2 `stylua --check` (Formatage Luau)
Commande exécutée :
```powershell
stylua --check c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\prototypes_luau
```
Sortie exacte :
```text
STYLUA_EXIT=0
```

### 2.3 `lune run` (Suite d'Invariants Mathématiques & Contrats)
Commande exécutée :
```powershell
lune run c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles\prototypes_luau\tests\run_all.luau
```
Sortie exacte :
```text
--- (a) Verification zero ScaleTo dans les controleurs plantes ---
[OK] (a) 0 ScaleTo verifie sur tous les modules plantes
--- (b) Verification retour strict CFrame.identity (< 1e-4) & PDeath ---
[OK] (b) Retour strict CFrame.identity (< 1e-4) et contrat PDeath valides
--- (c) Verification continuite boucles Idle/Walk & Zombie 17 os ---
[OK] (c) Continuite boucles < 0.05 deg et etats Zombie 17 os valides
--- (d) Verification Herbes Criardes (6 etats & restauration 0.0000 st) ---
[OK] (d) Restauration exacte 0.0000 st et 6 etats Herbes valides
--- (e) Verification LOCKED_HEAD_SPECIES & priorite hybride Limbs > Core ---
[OK] (e) Contrats LOCKED_HEAD_SPECIES & Limbs > Core (+35% Stem) valides
--- (f) Verification limites Charte Juice Niv. 4 & Moments Speciaux ---
[OK] (f) Limites Charte Juice Niv. 4 & Moments Speciaux valides
--- (g) Verification FrutigerAeroAnimMod bornee & reversible ---
[OK] (g) FrutigerAeroAnimMod bornee et reversible validee
================================================================================
BILAN SUITE DE TESTS M2B : 263 / 263 assertions reussies (0 echecs)
================================================================================
LUNE_EXIT=0
```

---

## 3. Synthèse des Invariants Validés (`263 / 263`)

- **(a) Zéro `ScaleTo` sur les contrôleurs plantes :** `0` occurrence exécutable dans `PlantAnimProfilesV2.luau`, `PlantAdditiveStatesV2.luau` et `FrutigerAeroAnimMod.luau`.
- **(b) Retour exact à `CFrame.identity` (`< 1e-4`), continuité `Hat`, spécialisation & `Chew` / `PDeath` :**
  - Continuité `Hat` vérifiée sur `[antSec, antSec + hatLagSec]` (`< 1e-6`) et `totalDur - 1e-4` (`< 1e-3 st` / `< 0.25°`).
  - Durées `Appear`/`Move` et courbes `Slow`/`Heal`/`JB` spécialisées vérifiées pour les 6 pilotes.
  - Séquence 3 actes `ComputeChewOffset` (`DioneeCroqueuse`, `4.45 s`) vérifiée sur Actes I/II/III avec retour exact à `CFrame.identity` à `now >= chewUntil`.
  - Contrat `PDeath` (`0.42 s` + `cleanupReady` à `0.48 s`) validé sans `ScaleTo`.
- **(c) Continuité de boucle `Idle`/`Walk` (`seam < 0.05°`), alignement durées & `Shin <= 0` :**
  - Durées exactes vérifiées (`Idle = 1.20 s`, `Walk = 1.1333 s`, `ZSpawn = 0.50 s`, `ZAnticipate = 0.32 s`, `Bite = 0.70 s`, `ZTaunt = 0.60 s`, `BuffReact = 0.38 s`, `ZReact = 0.72 s`).
  - `VerifyZeroKneeHyperextension()` validé (`0` violation `Shin.L/R > 0` sur tous les keyframes de tous les clips).
- **(d) Restauration exacte `0.0000 st` & bornes `StepHold` herbes :** `StepHold` à `u = 1` plafonné à `pullLift <= 0.15 st`, `vibAmp <= 0.085 st`, `tilt <= 0.09 rad` ; `CancelHold()` restaure pivot et `partA`/`partB` à `< 1e-6 st`.
- **(e) `LOCKED_HEAD_SPECIES` & alignement `MaisPopcorn` / `RafflesiaToxique` :** `MaisPopcorn` (`isArmedLimbs = true, burstCount = 1, { "Muzzle_L", "Muzzle_R" }`), `RafflesiaToxique` (`isArmedLimbs = false, attachTarget = "Core", burstCount = 1, { "Muzzle_Core" }`), `MaisPopcorn` tête toujours verrouillée, et priorité hybride `Limbs > Core` + `35 %` sur `Stem` validées.
- **(f) Charte Juice Niveau 4 & Moments Spéciaux :** `allowGroundRingNormalShot == false`, `hudBadgePulseScale <= 1.26`, `vignetteTransparency >= 0.76`/`0.86`, `0` shake en `Léger`, `0 ParticleEmitter` en `ViewportFrame`, filtre `isOwner`, micro-batch `0.06 s` `UnreliableRemoteEvent`.
- **(g) `FrutigerAeroAnimMod` bornée & réversible :** `disabled`/`weight = 0` -> identique à l'entrée (`< 1e-6`), `u = 1.0` -> `CFrame.identity`.
