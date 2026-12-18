# Audit Technique Empirique — 10 Écrans (`800×360` Mobile & `1280×720` Desktop)

> **Rôle :** Agent Technique (`teamwork_challenger` — Sondes Empiriques Mobile `800×360` / Desktop `1280×720` / Tactile / Accessibilité / Performance UI / Intégration Roblox / Isolation R1)  
> **Méthode :** Sonde automatisée **Microsoft Edge Headless (CDP)** aux résolutions **`800×360`** et **`1280×720`**, couplée à l'analyse binaire des captures PNG, des **89 assets PNG** de `assets_nano_banana_3/finaux/` et au contrôle **SHA-256** contre [baseline_sha256.txt](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/baseline_sha256.txt).  
> **Isolation R1 :** Aucun fichier du jeu ni aucun fichier dans `ecrans/01..10/{maquettes,DOSSIER_ECRAN.md,EVALUATION.md,rejetes}` n'a été modifié.

---

## 0. Re-Vérification Gate 2 (Post-Réparation des 10 Candidates Gagnantes)

**Verdict Gate 2 : `PASS` (`0` FAIL bloquant restant sur les 10 gagnantes ; `4` WARN mineurs documentés pour le portage Luau M6).**

| Écran | Gagnante | PNG `800` / `1280` & Assets | Overflow / Clip | `< 10 px` (`800×360`) | Safe Areas `800×360` (HUD) | Tactile `>= 44 px` (`800×360`) | Contraste WCAG | Statut Gate 2 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **01_hud_combat** | **candA** | PASS (`0` cassée) | PASS (`0` clip) | **PASS** (`0`) | **PASS** (`0` collision — `Bonus` dégagé) | **WARN** (`Lancer Vague` `44 px` PASS ; `upg-btn` `84×40 px`) | **PASS** (`.notif-dot` `1`/`!` fixé à **`12.68:1`** ; `CoupJus` `4.02–4.31:1` avec stroke) | **PASS** *(WARN mineur `upg-btn` `40→44 px` en Luau)* |
| **02_barre_plantes** | **candB** | PASS (`0` cassée) | PASS (`0` clip) | **PASS** (`0`) | **PASS** (`0` collision `Thumbstick`/`Jump`) | **PASS** (`16/16` cibles `>= 44 px` en `800×360` ; `42 px` `f-tab` en `1280`) | **PASS** (`0` défaut contraste) | **PASS** |
| **03_boutique** | **candA** | PASS (`0` cassée) | **PASS** (`Bomba` `1 650 $` & `Acquis` fixés ; `.modal` `sh=313/ch=302` sans texte coupé) | **PASS** (`0`) | N/A *(modale scrim)* | **WARN** (`btn-close` `44×44` & `ACHETER` `44 px` PASS ; `tab` `32 px`, `f-chip` `24 px`) | **PASS / WARN** (`-20%` or fixé ; `sc-tag` `4.44:1`, `ÉPIQUE` `4.16:1`) | **PASS** *(WARN filtres/onglets compacts)* |
| **04_labo** | **candB** | PASS (`0` cassée) | **PASS** (`0` clipping `800×360` & `1280×720`) | **PASS** (`0`) | N/A *(modale scrim)* | **WARN** (`btn-close` & `GREFFER` `44 px` PASS ; `tab` `32`, `p-item` `34`, `organ` `30`, `Éclater` `22 px`) | **PASS** (`0` défaut contraste) | **PASS** *(WARN cibles internes modale)* |
| **05_codex** | **candB** | PASS (`0` cassée) | **PASS** (`Synergies 5/8` & `Recettes` fixés ; `.modal` `sh=314/ch=306` sans texte coupé) | **PASS** (`0`) | N/A *(modale scrim)* | **WARN** (`btn-close` `44×44` PASS ; `t7` `25 px`, `vt-btn` `32 px`, `th-pill` `30 px`) | **PASS** (`ÉPIQUE` `#E0B0FF` fixé, `0` défaut) | **PASS** *(WARN onglets `t7`/`th-pill`)* |
| **06_game_over** | **candA** | PASS (`0` cassée) | **PASS** (`0` clip texte) | **PASS** (`0` visible) | N/A *(modale scrim)* | **PASS** (`100 %` cibles `>= 44×44 px`) | **PASS** (`0` défaut réel) | **PASS** |
| **07_recompenses** | **candA** | PASS (`0` cassée) | **PASS** (`0` clip) | **PASS** (`0` visible ; `9–9.5 px` fixés) | N/A *(modale scrim)* | **PASS** (`6/6` cibles `>= 44×44 px` dont `skip-pill` & `btn-close`) | **PASS** (`0` défaut réel) | **PASS** |
| **08_parametres** | **candB** | PASS (`0` cassée) | **PASS** (`0` clip) | **PASS** (`0` visible ; `.seg-s` fixés) | N/A *(modale scrim)* | **PASS** (`14/14` cibles `>= 44×44 px` dont `MUTE`, toggles & `Reset`) | **PASS** (`0` défaut réel) | **PASS** |
| **09_tutoriel** | **candA** | PASS (`0` cassée) | **PASS** (`0` clip ; badge `+1` contenu dans `Labo`) | **PASS** (`0` ; `9.5 px` fixés) | **PASS** (`0` collision `Thumbstick`/`Jump`) | **PASS** (`6/6` cibles `>= 44×44 px` dont `LANCER VAGUE` & `Passer`) | **PASS** (`0` défaut texte) | **PASS** |
| **10_ecrans_futurs** | **candA** | PASS (`0` cassée) | **PASS** (`0` clip) | **PASS** (`0` visible ; `9.5 px` fixés) | N/A *(modale scrim)* | **PASS** (`5/5` cibles `>= 44×44 px` dont votes `49×44` & `LANCER VAGUE` `168×48`) | **PASS** (`LANCER VAGUE` lisible sur `Btn_Frutiger_AquaPill.png`) | **PASS** |

- **Contrôle SHA-256 post-réparation (`baseline_sha256.txt`) :** **`61 / 61` fichiers principaux intacts octet pour octet**.
- **Note technique sur `.btn-close` (`06, 07, 08, 10`) :** l'attribut `font-size: 0` sert uniquement à masquer le texte d'accessibilité `"X"` derrière `Btn_GW2_Close.png` en `background-image` (`44×44 px` visuels nets).

---

## 1. Synthèse Globale des Sondes Empiriques

| Sonde | Résultat mesuré | Statut | Détails clés |
| :--- | :---: | :---: | :--- |
| **Contrôle SHA-256 (Isolation R1)** | **`61 / 61` intacts** | **PASS** | `61/61` fichiers principaux identiques octet pour octet *(note : `baseline_sha256.txt` débute par un BOM UTF-8 `EF BB BF`, lu en `utf-8-sig`)*. |
| **Intégrité Assets NB3 (`finaux/`)** | **`89 / 89` PNG valides** | **PASS** | `0` lien mort (`brokenImgs = 0`) sur les `20` maquettes HTML (`<img>` et `background-image: url(...)`). |
| **Dimensions des 40 PNG** | **`40 / 40` conformes** | **PASS** | `20/20` en `800×360` exact ; `20/20` en `1280×720` exact. |
| **Overflow Viewport (`scrollWidth/Height`)** | **`40 / 40` sans scrollbar** | **PASS** | `overflowX = false`, `overflowY = false` sur les `20` maquettes en `800×360` et `1280×720`. |
| **Interdiction grands fonds `#FFFFFF`** | **`0` fond blanc** | **PASS** | `0` bloc `#FFFFFF` dans le DOM ; `0.00 %` à `1.06 %` de pixels `>= 248` sur les `40` PNG (reflets spéculaires uniquement). |
| **Tailles de polices (`< 10 px` en `800×360`)** | **`6 / 20` maquettes avec `< 10 px`** | **FAIL** *(ciblé)* | `01` à `06` : **PASS** (`0` texte visible `< 10 px`). `08` : **WARN** (`9.5 px` × 2). **`07`, `09`, `10` : FAIL** (`9.0–9.5 px` sur 4 à 18 nœuds). |
| **Safe Areas `800×360` (Écrans HUD `01, 02, 09`)** | **Collisions sur `01` et `02`** | **FAIL** *(ciblé)* | **`02_barre_plantes` (A & B)** collisionne `DynamicThumbstick` (`0..156 × 212..360`) sur `Tout (8)` et la carte `Tournesol` (+ `Pelle` frôle `JumpButton` en B). **`01_hud_combat`** mord de `2 px` (`y=214`) sur `Thumbstick`. **`09_tutoriel`** : PASS. |
| **Cibles tactiles `>= 44×44 px` (`800×360`)** | **`18 / 20` ont des contrôles `< 44 px`** | **WARN / FAIL** | Seul **`06_game_over` (A & B)** a `100 %` de cibles `>= 44×44 px`. Critiques en HUD/Settings/Futurs : `PlantInspect` (`28 px` H), `f-tab`/`p-tool` (`34–38 px` H), `MUTE`/`toggles` (`22–26 px` H), `v-btn` (`18 px` H), `btn-wave`/`Passer` (`26–30 px` H). |
| **Contrastes WCAG 2.1 (`>= 4.5:1`)** | **1 bug CSS critique + 3 warns** | **FAIL** *(ciblé)* | **BUG CSS sur `01_hud_combat` (A & B) :** `.nav-tile span` écrase `.notif-dot` → `'1'` et `'!'` sont blancs sur fond or `#FFD859` (**`1.30:1`**). Badges `VITRINE -20%` (`03`) à `2.65–3.03:1` et violet `#CA85FF` (`02A`, `03`, `05`) à `3.32–4.25:1`. |
| **Performance UI & Intégration Roblox** | **Compatible, `4` points à cadrer** | **WARN** | `102–134` nœuds actifs sur modales (`< 150` OK) ; `135–160` nœuds UI réels sur `01`/`02` (hors grille pelouse) ; `0` `ParticleEmitter` en `ViewportFrame` ; fallback opaque `#0E2B42` requis pour `backdrop-filter` (CandB). |

---

## 2. Tableau Récapitulatif par Écran et par Candidate (`A` vs `B`)

> **Légende :** `PASS` = conforme aux seuils ; `WARN` = défaut mineur/modale corrigeable sans refonte lors du portage Luau ; `FAIL` = non-conformité mesurée bloquante pour la mise en production mobile `800×360` si non corrigée.

| Écran | Cand. | Assets NB3 & PNG | Overflow & Clip | Polices `>= 10 px` (`800×360`) | Safe Areas `800×360` | Tactile `>= 44 px` & Gaps `>= 6 px` | Accessibilité & Contraste | Perf UI (`visNodes` / `blur`) | Verdict Technique Global |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **01_hud_combat** | **A** | PASS (`23` refs) | PASS (`0` clip) | PASS (`0` <10) | **WARN** (`Bonus` `y=214` vs `212`) | **FAIL** (`upg-btn` `28 px`, CTA `38 px`, gaps `4 px`) | **FAIL** (`.notif-dot` **`1.30:1`**, `CoupJus` `4.02–4.31:1`) | WARN (`209` dont `45` tuiles → `~164` HUD, `0` blur) | **WARN / FAIL** *(corriger `.notif-dot`, `Bonus`, `upg-btn`)* |
| **01_hud_combat** | **B** | PASS (`24` refs) | PASS (`0` clip) | PASS (`0` <10) | **WARN** (`Bonus` `y=214` vs `212`) | **FAIL** (`upg-btn` `28 px`, CTA `38 px`, gaps `4 px`) | **FAIL** (`.notif-dot` **`1.32:1`**) | WARN (`206` → `~161` HUD, `4` blur) | **WARN / FAIL** *(meilleur contraste `CoupJus` que A, mêmes fixes requis)* |
| **02_barre_plantes** | **A** | PASS (`25` refs) | PASS (`0` clip) | PASS (`0` <10) | **FAIL** (`Tout(8)` & `Tournesol` sur `Thumbstick`) | **FAIL** (`f-tab` `34 px`, `p-tool` `38 px`, gaps `4–5 px`) | **WARN** (`ÉPIQUE` `3.78:1`, bois `4.47:1`) | PASS (`180` dont `45` tuiles → `~135` UI, `0` blur) | **FAIL** *(décaler dock/onglets hors `x<164`)* |
| **02_barre_plantes** | **B** | PASS (`26` refs) | PASS (`0` clip) | PASS (`0` <10) | **FAIL** (`Thumbstick` + `Pelle` frôle `Jump` `y=237`) | **FAIL** (`f-tab` `34 px`, `p-tool` `38 px`, gaps `4–5 px`) | **PASS** (`0` défaut contraste sur B !) | PASS (`182` → `~137` UI, `4` blur) | **FAIL** *(contraste supérieur à A, recentrer hotbar)* |
| **03_boutique** | **A** | PASS (`29` refs) | **FAIL** (`Bomba` tronquée `1650$→`, `COMMUN` frôle bord) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `32×32`, `tab` `28 px`, `f-chip` `24 px`) | **WARN** (`VITRINE` `3.03:1`, `ÉPIQUE` `4.16:1`) | PASS (`133` mob / `206` desk, `0` blur) | **WARN** *(corriger hauteur carte `Bomba` & `btn-close`)* |
| **03_boutique** | **B** | PASS (`29` refs) | **FAIL** (`Bomba` tronquée `1650$→`) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `32×32`, `tab` `28 px`, `f-chip` `24 px`) | **WARN** (`VITRINE` `2.65:1`, `ÉPIQUE` `3.32:1`) | PASS (`133` mob / `206` desk, `1` blur) | **WARN** *(même clipping carte que A)* |
| **04_labo** | **A** | PASS (`17` refs) | PASS (`0` clip, 6 organes complets) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `32×32`, `tab` `28 px`, `p-item` `34 px`, `organ` `30 px`, `Éclater` `22 px`) | **PASS** (`0` défaut contraste !) | PASS (`114` nœuds, `0` blur) | **PASS / WARN** *(layout très sain, agrandir zones tactiles au portage)* |
| **04_labo** | **B** | PASS (`17` refs) | PASS (`0` clip, 6 organes complets) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `32×32`, `tab` `28 px`, `p-item` `34 px`, `organ` `30 px`, `Éclater` `22 px`) | **PASS** (`0` défaut contraste !) | PASS (`114` nœuds, `1` blur) | **PASS / WARN** *(layout très sain, prévoir plaque opaque sans blur)* |
| **05_codex** | **A** | PASS (`21` refs) | **WARN** (footer `SynergiesRecettes` collé) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `30×30`, `vt-btn` `22 px`, `th-pill` `20 px`, `tabs-7` `~26 px`) | **WARN** (`ÉPIQUE` `3.84–4.25:1`) | PASS (`118` mob / `134` desk, `0` blur) | **WARN** *(espacer footer gauche & agrandir `X`/onglets)* |
| **05_codex** | **B** | PASS (`21` refs) | **WARN** (footer similaire à A) | PASS (`0` <10) | PASS *(modale scrim)* | **WARN** (`X` `30×30`, `vt-btn` `22 px`, `th-pill` `20 px`, `tabs-7` `~26 px`) | **WARN** (`ÉPIQUE` `3.36:1`) | PASS (`118` mob / `134` desk, `1` blur) | **WARN** *(idem A + contraste `#CA85FF` sur aqua)* |
| **06_game_over** | **A** | PASS (`14` refs) | PASS *(sunburst hidden décoratif)* | PASS (`0` visible <10) | PASS *(modale scrim)* | **PASS** (`100 %` cibles `>= 44×44 px` !) | **PASS** (`0` défaut contraste réel) | PASS (`131` nœuds, `0` blur) | **PASS** *(référence tactile modale ; ramener hauteur `88vh → <=82vh`)* |
| **06_game_over** | **B** | PASS (`14` refs) | PASS *(sunburst décoratif)* | PASS (`0` <10) | PASS *(modale scrim)* | **PASS** (`100 %` cibles `>= 44×44 px` !) | **PASS** (`btn-close` `4.36:1` avec ombre) | PASS (`81` nœuds, `1` blur) | **PASS** *(très léger DOM `81` nœuds, 100 % tactile)* |
| **07_recompenses** | **A** | PASS (`19` refs) | PASS (`0` clip) | **FAIL** (`17` nœuds à `9–9.5 px`) | PASS *(modale scrim)* | **WARN** (`btn-close` `40×40`, `skip-pill` `28 px` H, gaps `5 px`) | **PASS** (`0` défaut réel) | WARN (`151` mob / `180` desk, `0` blur) | **FAIL** *(remonter `9–9.5 px → >=10.5 px`, `skip` `>=44 px`)* |
| **07_recompenses** | **B** | PASS (`19` refs) | PASS *(sunburst décoratif)* | **FAIL** (`17` nœuds à `9–9.5 px`) | PASS *(modale scrim)* | **WARN** (`btn-x` `40×40`, `skip-chip` `22 px` H, gaps `5 px`) | **PASS** (`btn-x` `4.36:1`) | PASS (`103` mob / `132` desk, `2` blur) | **FAIL** *(idem A, mais DOM beaucoup plus léger que A)* |
| **08_parametres** | **A** | PASS (`2` refs) | PASS (`0` clip) | **WARN** (`2` `.seg-sub` à `9.5 px`) | PASS *(modale scrim)* | **WARN/FAIL** (`-`/`+` & `Reset` `44 px` PASS, `MUTE` `22 px` & toggles `26 px` FAIL) | **PASS** (`0` défaut réel) | PASS (`133` nœuds, `0` blur) | **WARN** *(`-`/`+` et `Reset` conformes, agrandir `MUTE` et toggles)* |
| **08_parametres** | **B** | PASS (`2` refs) | PASS (`0` clip) | **WARN** (`2` `.seg-s` à `9.5 px`) | PASS *(modale scrim)* | **FAIL** (`-`/`+` `44 px` PASS, mais `Reset` **`22.6 px`**, `MUTE` `23.6 px`, toggles `26 px`) | **PASS** (`btn-x` `4.36:1`) | PASS (`82` nœuds, `1` blur) | **FAIL** *(`Reset` écrasé à `22.6 px` en B vs `44 px` en A)* |
| **09_tutoriel** | **A** | PASS (`7` refs) | PASS (`0` clip) | **FAIL** (`4` textes à `9.5 px`) | **PASS** (`0` collision Thumb/Jump) | **FAIL** (`LANCER VAGUE` `30 px` H, `Passer` `28 px` H) | **WARN** (pastille `+1` déborde bord haut `Labo`) | PASS (`100` nœuds, `0` blur) | **FAIL** *(remonter `9.5 px → 11 px`, CTA/Passer `>=44 px`)* |
| **09_tutoriel** | **B** | PASS (`8` refs) | PASS (`0` clip) | **FAIL** (`4` textes à `9.5 px`) | **PASS** (`0` collision Thumb/Jump) | **FAIL** (`LANCER VAGUE` `28 px` H, `Passer` `26 px` H) | **WARN** (pastille `+1` déborde bord haut `Labo`) | PASS (`101` nœuds, `3` blur) | **FAIL** *(idem A)* |
| **10_ecrans_futurs** | **A** | PASS (`15` refs) | PASS *(bubbles décoratif)* | **FAIL** (`15` textes à `9.5 px`) | PASS *(modale scrim)* | **FAIL** (`v-btn` vote `36–41 × 18 px` en `800×360`, `23 px` en `1280×720`) | **PASS** (`0` défaut réel) | PASS (`103` nœuds, `0` blur) | **WARN / FAIL** *(maquette vitrine 4-en-1 dense ; éclater en 1 écran/modale lors V1.0)* |
| **10_ecrans_futurs** | **B** | PASS (`13` refs) | PASS *(bubbles décoratif)* | **FAIL** (`15` textes à `9.5 px`) | PASS *(modale scrim)* | **FAIL** (`v-btn` `36–41 × 18 px`, `aqua-cta-pill` `28 px` H) | **PASS** (`btn-x` `4.36:1`) | PASS (`102` nœuds, `1` blur) | **WARN / FAIL** *(idem A)* |

---

## 3. Détails Empiriques par Axe de Sonde

### 3.1 Intégrité des Assets Nano Banana 3 & Des 40 Captures PNG
- **Catalogue `assets_nano_banana_3/finaux/` :** `89 / 89` fichiers `.png` vérifiés (en-tête PNG valide, dimensions > 0).
- **Liens HTML & CSS :** `0` image cassée (`brokenImgs = []` sur les 20 HTML en Edge Headless).
- **Captures `800×360` (20 PNG) & `1280×720` (20 PNG) :** `40 / 40` présentes et exactement dimensionnées à `800×360` et `1280×720` (aucun écart de résolution).

### 3.2 Audit Safe Areas & Tactile `800×360` (Données Mesurées Exactes)
Zones réservées Mobile Roblox sur `800×360` :
- `DynamicThumbstick` : `x: 0..156`, `y: 212..360`
- `JumpButton` : `x: 676..800`, `y: 236..360`

**Collisions critiques sur écrans HUD actifs :**
1. **`02_barre_plantes` (`candA` & `candB`) :**
   - `f-tab.active` (`"Tout (8)"`) occupe `(93, 200) → (155, 234)` : **entre de `63 × 22 px`** dans `DynamicThumbstick`.
   - `p-card` (`Tournesol Skibidi`) occupe `(131, 250) → (194, 342)` : **entre de `25 × 92 px`** dans `DynamicThumbstick` (visible sur les PNG `800×360`).
   - En `candB`, `p-tool.red` (`"Pelle"`) occupe `(696, 199) → (760, 237)` : **frôle `JumpButton`** (`1 px` sur `y = 236..237`).
   - **Correctif requis avant intégration :** réduire à `6–7` cartes visibles simultanées ou passer la largeur de carte hotbar de `63 px` à `56–58 px` (`gap: 6 px`) dans la plage sûre `x: 164..668` prévue par `DESIGN_SYSTEM.md` §4.2, et aligner `HotbarFilterBar` à `x >= 164` et `x <= 668`.
2. **`01_hud_combat` (`candA` & `candB`) :**
   - `nav-tile` (`"! Bonus"`) occupe `(14, 168) → (66, 214)` : dépasse de **`2 px`** dans le haut du `DynamicThumbstick` (`y = 212`). **Correctif :** passer `top` de la colonne gauche de `64 px` à `60 px` ou `gap` de `6 px` à `4 px` / hauteur tuile `44 px` → bas à `y = 204`.
   - Boutons `PlantInspectCard` (`upg-btn`) à `79×28 px` (`gap 4 px`) et `▶ LANCER VAGUE` à `38 px` H : passer `upg-btn` à `>= 40–44 px` H (ou wrapper tactile invisible `44 px`) et `▶ LANCER VAGUE` à `44 px` H (`TopBar` `52 px` avec `4 px` de padding).
3. **Cibles `< 44×44 px` récurrentes sur Modales (`03`, `04`, `05`, `07`, `08`, `10`) :**
   - Boutons `X` de fermeture : `44×44` sur `06` (**PASS**), `40×40` sur `07` (**WARN**), `32×32` sur `03` & `04` (**WARN**), `30×30` sur `05` (**WARN**). Même en desktop `1280×720`, `03`/`04` restent à `42×42` et `05` à `40×40`. **Recommandation :** imposer `44×44 px` strict sur `btn-close` dès `800×360` (compatible avec `marge >= 10 px` sur un header de `54–56 px`).
   - Modales `03`, `04`, `05` font `688×304 px` en `800×360` soit **`86.0 % × 84.4 %`** (dépasse légèrement la borne `<= 82 %` hauteur = `295 px` de `DESIGN_SYSTEM.md` §4.1 ; `06_game_over` atteint `88 % × 88 %`).
   - `08_parametres` : les pas `-` et `+` font bien **`44×44 px`** (**PASS**), mais `MUTE GLOBAL` (`22–23.6 px` H), les toggles Accessibilité (`26 px` H mobile / `34 px` desktop) et `reset-aero` en `candB` (`22.6 px` H vs `44 px` en `candA`) doivent être rehaussés à `>= 44 px` en Luau.
   - `10_ecrans_futurs` : les boutons de vote du Concours Hybride (`🔥 18`, `👍 11`, `😂 9`) font **`36–41 × 18 px`**. Normal dans cette planche vitrine 4-quadrants, mais **obligatoirement `>= 48×44 px`** quand cet écran deviendra une modale dédiée en V1.0B.

### 3.3 Audit Accessibilité, Contrastes & Polices
1. **Bug CSS mesuré sur `01_hud_combat` (`candA` et `candB`) :**
   - Dans `01_hud_combat/maquettes/candA.html` (lignes `268` vs `272`) et `candB.html`, `.nav-tile span { color: #F4F9FF; }` a une spécificité `(0,1,1)` supérieure à `.notif-dot { color: #261606; }` `(0,1,0)`. Résultat mesuré à l'écran : les pastilles **`1`** (sur `Labo`) et **`!`** (sur `Bonus`) s'affichent en **blanc `#F4F9FF` sur jaune `#FFD859`**, donnant un ratio WCAG de **`1.30:1`** (quasi illisible).
   - **Correctif :** utiliser `.nav-tile .notif-dot { color: #261606; }` (ou `TextColor3 = Color3.fromHex("#261606")` direct en Luau).
2. **Contrastes raretés / promos sous `4.5:1` :**
   - `03_boutique` : bandeau `VITRINE -20%` texte `#FFFFFF` sur `#FF41D2` (`3.03:1` en A) / `#FF5EE0` (`2.65:1` en B). À passer en texte sombre `#1A0618` ou fond magenta foncé `#8F1873` (`> 6:1`).
   - `02_barre_plantes` (`candA`), `03_boutique` (`A/B`), `05_codex` (`A/B`) : libellé `#CA85FF` (`ÉPIQUE`) sur fonds bleu-violet/aqua donne `3.32:1` à `4.25:1`. Éclaircir à **`#E0B0FF`** (`>= 5.5:1` sur `#1E3044` et `#0E2B42`).
   - `02_barre_plantes` (`candA`) : `SeedInfoCard` bois (`#3A1F0B` sur `#B6804B`) mesure `4.47:1` (à `0.03` du seuil `4.5:1`). Assombrir le texte en `#221004` (`> 6.2:1`) ou assombrir légèrement la planche bois.
3. **Polices `< 10 px` en `800×360` :**
   - `07_recompenses` (`17` nœuds à `9.0–9.5 px` : rareté, élément, ruban `✓ CHOISIE`, annotations `≤1.26×`), `09_tutoriel` (`4` nœuds à `9.5 px` : `Mini-Boussole`, `Labo Prêt`, `+1`, note), `10_ecrans_futurs` (`15–16` nœuds à `9.5 px`), `08_parametres` (`2` sous-labels à `9.5 px`). Tous devront respecter le plancher **`>= 10.5–11 px`** (ou `TextSize >= 11` minimum avec `UITextSizeConstraint`) lors de l'implémentation Luau.
4. **Encodage redondant (zéro couleur seule) :**
   - Toutes les cartes de plantes, boutique, codex et récompenses combinent systématiquement **Couleur + Bordure dédiée + Forme géométrique (`● ◆ ⬢ ✦ ◈ ⚡ 🧬`) + Mot complet (`COMMUN`, `RARE`, `ÉPIQUE`, `LÉGENDAIRE`, `BRAINROT`, `HYBRIDE`)** et **Icône élément + Pastille + Mot (`FEU`, `GEL`, `ACIDE`, `NEUTRE`, `BRAINROT`)**. Conforme aux exigences daltonisme.

### 3.4 Audit Performance UI Roblox & Compatibilité Architecture
- **Budget d'instances par panneau (`< 150` nœuds actifs) :**
  - Les modales `03` (`133`), `04` (`114`), `05` (`118`), `06` (`81–131`), `07B` (`103`), `08` (`82–133`), `09` (`100`), `10` (`102`) tiennent confortablement sous le plafond de **`150` éléments actifs**.
  - `01_hud_combat` (`209` nœuds DOM dont `45` tuiles pelouse 3D simulées → `~164` nœuds HUD quand `InspectCard` + `WavePreview` + `BossBar` sont affichés simultanément) et `07_recompenses` CandA (`151` mob / `180` desk) devront recycler les cartes via un pool `Trove` et masquer les cartes contextuelles inutilisées (`Visible = false`).
- **Compatibilité `UISkinHelper.luau` & `UIThemeAssets.luau` :**
  - Les 10 écrans A et B partagent la même hiérarchie structurelle (`Frames` 9-slice / `Header` / `Slot` / `Btn` / `WoodPlank`), permettant le basculement à chaud `gw2_brainrot_premium` ↔ `frutiger_aero` sans recréer les fenêtres.
  - **Point d'attention Frutiger Aero (Candidates B) :** le CSS utilise `backdrop-filter: blur(...)` (`1` à `4` éléments par écran). Comme Roblox ne propose pas de `backdrop-filter` GPU arbitraire sur `Frame`, l'intégration Luau doit s'appuyer exclusivement sur la **plaque sombre `#0E2B42` (`BackgroundTransparency = 0.12`)** + `UIGradient` spéculaire supérieur + bordure `#D9F7FF`, ce qui préserve `> 12:1` de contraste sans coût shader.
- **`TextTruncate` & `ViewportFrame` :**
  - `0` troncature `text-overflow: ellipsis` dans les CSS. En Luau, forcer `TextTruncate = Enum.TextTruncate.None` sur tous les compteurs (`BrainCash`, `Organes`, `Vies`, `Prix`, `Cooldown`, `Dégâts/PV`).
  - `0` `ParticleEmitter` prévu dans les `ViewportFrame` (utilisation conforme de `HoloPedestal` 2D externe + rotation `OrganViewportPreview`).

---

## 4. Preuve d'Isolation R1 (`SHA-256` contre `baseline_sha256.txt`)

- Fichiers vérifiés : **`61 / 61`** (`src/client/*`, `src/server/*`, `src/shared/*`, `default.project.json`, `SESSION_HANDOFF.md`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `GEMINI.md`).
- Empreintes concordantes : **`61 / 61` (`100 %` intacts octet pour octet)**.
- Place Roblox Studio `Jardin1212` (`134785016459221`) : **non ouverte, non modifiée, non sauvegardée, non publiée**.
