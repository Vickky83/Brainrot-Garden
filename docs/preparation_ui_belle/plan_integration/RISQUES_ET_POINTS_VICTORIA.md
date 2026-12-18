# Risques, Arbitrages & Points d'Attention pour Victoria

> **Objet :** Recenser les décisions de direction artistique, dettes techniques mineures et risques Roblox Studio à trancher ou garder sous contrôle avant de lancer l'intégration Luau.

---

## 1. Arbitrage #1 — Cohérence Globale Thème A vs Thème B (`6` vs `4`)

- **Constat factuel :**
  - Les **6 écrans** `01_hud_combat`, `03_boutique`, `06_game_over`, `07_recompenses`, `09_tutoriel`, `10_ecrans_futurs` ont sélectionné **Candidate A (`gw2_brainrot_premium`)**.
  - Les **4 écrans** `02_barre_plantes`, `04_labo`, `05_codex`, `08_parametres` ont sélectionné **Candidate B (`frutiger_aero`)**.
- **Risque si intégré tel quel sans arbitrage :** un joueur qui ouvre le jeu verrait une TopBar acier-menthe (`01`) cohabiter en permanence avec une Hotbar verre-aqua (`02`), puis ouvrirait une Boutique acier-menthe (`03`) suivie d'un Labo verre-aqua (`04`). Cela casserait l'unité de marque.
- **Recommandation pour Victoria (2 options propres, zéro refonte requise) :**
  1. **Option Recommandée — Thème Unifié + Basculeur dans `Paramètres` :**
     - Définir **`gw2_brainrot_premium` (Thème A)** comme thème par défaut unifié sur **les 10 écrans**, tout en **conservant les gains ergonomiques de `Cand B`** (`SeedInfoCard` sombre `13,92:1` avec badge `#B255FF` fidèle, onglets gélules sur 1 ligne, grille 3 colonnes d'accessibilité `44 px`).
     - Exposer dans `SettingsUI` (`08_parametres`) un sélecteur **`Thème UI : GW2 Premium | Frutiger Aero`** qui bascule instantanément l'ensemble de l'interface via `UIThemeAssets.ACTIVE_THEME` + `UISkinHelper.RefreshAll()`.
  2. **Option Contextuelle (Alternative) :** garder le **HUD de combat (`01` + `02` + `09`)** 100 % unifié en **GW2 Premium**, et réserver l'habillage **Frutiger Aero** uniquement aux écrans bio-technologiques/système (`04_labo`, `05_codex`, `08_parametres`) ou aux cartes/zones liées à la catégorie `FrutigerAero`.

---

## 2. Statut Planche #14 Nano Banana 3 (`HTTP 429`) & 6 Fallbacks Actifs

- **Incident rencontré en M2 :** la génération IA de la 14e planche (`nb3_grid_portraits_plants_4.png`, prompt `#14`) a été bloquée par un quota API **`HTTP 429 RESOURCE_EXHAUSTED`** (reset annoncé autour de `05h36`).
- **État actuel sur disque :** **aucun trou ni placeholder cassé (`83/83` PNG valides)**. `6` portraits utilisent temporairement des sources propres détourées sans fond :
  - `Portrait_BananeGlissade.png`, `Portrait_RafflesiaToxique.png`, `Portrait_DragonfruitOmega.png` → rendus transparents Blender 5.3 de nos vrais kits 3D.
  - `Portrait_Weed_Paniquille.png`, `Portrait_Weed_PitiePousse.png`, `Portrait_Weed_TruffeRoi.png` → issus des maîtres Nano Banana 3 dans `docs/preparation_10_herbes_criardes/`.
- **Action au réveil :** relancer la planche `#14` (`nb3_14_portraits_plants_4_and_weeds` dans [PROMPTS_NB3.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/assets_nano_banana_3/prompts/PROMPTS_NB3.md)) pour homogénéiser le style cartoon illustré de ces 6 portraits avant l'upload Open Cloud.

---

## 3. Les 4 `WARN` Mineurs de `TECH_AUDIT_800x360.md` à Corriger au Portage Luau

Gate 2 a certifié **`0` FAIL bloquant** sur les 10 gagnantes, mais a relevé **`4` WARN mineurs** sur `800×360` (tous faciles à résoudre directement lors de l'écriture Luau sans refaire les maquettes) :

| Écran | Élément mesuré en `800×360` | Mesure actuelle | Correction exacte à appliquer en Luau |
| :--- | :--- | :--- | :--- |
| **`01_hud_combat`** | `PlantInspectCard` (`upg-btn`) + badge `Coup de Jus` | `upg-btn` à `84×40 px` ; contraste `CoupJus` `4.02–4.31:1` | Passer `upg-btn` à **`44 px`** de hauteur (ou hitbox `44 px`) ; assombrir texte `CoupJus` (`#062330` sur `#3AE8FF`) ou fond `#0E7490` (`> 5:1`). |
| **`03_boutique`** | Onglets `tab`, filtres `f-chip`, tags `sc-tag` & `ÉPIQUE` | `tab` `32 px`, `f-chip` `24 px` ; `sc-tag` `4.44:1`, `ÉPIQUE` `4.16:1` | Ajouter hitbox tactile `44 px` sur onglets/filtres (`gap >= 6 px`) ; passer `ÉPIQUE` à **`#E0B0FF`** (`>= 5.5:1`) et `sc-tag` à `#C8DCF0`. |
| **`04_labo`** | Onglets `tab`, liste `p-item`, nœuds `organ-node`, `🧩 Éclater` | `tab` `32 px`, `p-item` `34 px`, `organ` `30–32 px`, `Éclater` `22 px` | Ajouter un conteneur/hitbox tactile **`>= 44 px`** sur chaque ligne, onglet, nœud d'organe et sur le bouton `Éclater`. |
| **`05_codex`** | 7 onglets `t7`, bascule `vt-btn`, pilules `th-pill` | `t7` `25 px`, `vt-btn` `32 px`, `th-pill` `30 px` | Envelopper chaque onglet/bouton/pilule dans une zone cliquable **`44 px`** de haut (sans élargir la ligne des 7 onglets). |

*Note complémentaire de lisibilité issue des fiches `EVALUATION.md` :* sur `01_hud_combat`, prévoir dans le contrôleur client de **replier `WavePreviewCard` automatiquement** lorsque `PlantInspectCard` est ouvert sur petit écran (`<= 900 px`).

---

## 4. Risques Techniques Spécifiques Roblox Studio à Surveiller

1. **Absence de `backdrop-filter: blur(...)` natif sur `Frame` Roblox (Thème B Frutiger Aero) :**
   - Les maquettes HTML `Cand B` utilisent `backdrop-filter: blur(10px)`. Roblox Studio ne propose pas de flou d'arrière-plan GPU arbitraire par `Frame`.
   - **Parade prévue :** s'appuyer exclusivement sur la **plaque sombre `#0E2B42` (`BackgroundTransparency = 0.12`)** + `UIGradient` spéculaire supérieur + `UIStroke` `#D9F7FF`, ce qui garantit `> 12:1` de contraste à coût GPU nul.
2. **Piège `UIScale` et troncature de nombres :**
   - Lorsque `UIScale < 1` sur mobile `800×360`, Roblox a tendance à tronquer les `TextLabel` en `...`.
   - **Règle stricte :** forcer `TextTruncate = Enum.TextTruncate.None` sur tous les compteurs (`BrainCash`, `Organes`, `Vie Jardin`, `Vague`, `Prix`, `Cooldown`, stats Labo), utiliser des `UITextSizeConstraint` (`MinTextSize = 11`) et conserver le conteneur modale sans `UIScale` réducteur excessif (comme déjà fait dans `SettingsUI.luau`).
3. **Limite moteur des `31 Highlight` simultanés :**
   - La sélection Hotbar, les plantes/zombies en combat et le Labo ne doivent **jamais** consommer de `Highlight` supplémentaires pour l'UI. Utiliser `Slot_GW2_Gold`, `UIStroke`, `Beam` 3D (Tutoriel) et réserver les `Highlight` aux Boss, Capsules Rares et sélection parcelle.
4. **Budget `<= 150` instances actives par panneau & `0` `ParticleEmitter` en `ViewportFrame` :**
   - `ShopUI` et `CodexUI` doivent conserver leur **pooling/virtualisation** (`UpdateIcon` plutôt que `Destroy`/`Instance.new` à chaque changement d'onglet).
   - `01_hud_combat` (`~164` nœuds si tous les overlays sont affichés) doit masquer (`Visible = false`) `BossBarFrame`, `WavePreviewCard` et `PlantInspectCard` quand ils sont inactifs.
   - `OrganViewportPreview` doit garder **`0` `ParticleEmitter` dans les `ViewportFrame`** (`HoloPedestal` 2D externe uniquement).
5. **Périmètre `10_ecrans_futurs` :**
   - Ne **pas** câbler `Boss Mondial Coop`, `Ligues Hebdomadaires` ni `Concours d'Hybrides` avant V1.0A/V1.0B (`PLAN_06`). Lorsque ces fonctionnalités seront implémentées, chacune disposera de sa propre modale dédiée (boutons de vote `>= 48×44 px`).
