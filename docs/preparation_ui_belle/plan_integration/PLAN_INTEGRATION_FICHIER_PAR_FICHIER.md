# Plan d'Intégration Fichier par Fichier — Refonte UI *Brainrot Garden*

> **Statut : PLAN PRÉPARATOIRE NON APPLIQUÉ (Isolation R1 stricte)**  
> Aucune ligne de code Luau, aucun asset Studio et aucune sauvegarde `Jardin1212` n'ont été touchés. L'exécution ne démarrera qu'après validation explicite de **Victoria** sur les maquettes et arbitrages de [RISQUES_ET_POINTS_VICTORIA.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/plan_integration/RISQUES_ET_POINTS_VICTORIA.md).

---

## Vue d'Ensemble des Phases (5 Phases Séquentielles)

| Phase | Périmètre principal | Fichiers concernés | Prérequis |
| :---: | :--- | :--- | :--- |
| **Phase 0** | Finition Planche #14 NB3 + Upload Open Cloud + Registre | `assets_nano_banana_3/`, `src/shared/UIThemeAssets.luau` | Reset quota NB3 + feu vert Victoria |
| **Phase 1** | Moteur de tokens & skinning double thème (`A` / `B`) | `src/client/modules/UISkinHelper.luau`, `UIHelpers.luau` | Phase 0 |
| **Phase 2** | HUD Combat, Hotbar, Fiches Contextuelles & Tutoriel | `HudLayoutController.luau`, `WavePreviewUI.luau`, `PlantInspectUI.luau`, `BossUI.luau`, `TutorialController.luau` | Phase 1 |
| **Phase 3** | Modales Majeures (Boutique, Labo 3D, Codex) | `ShopUI.luau`, `MachineUI.luau`, `OrganViewportPreview.luau`, `CodexUI.luau` | Phase 1 |
| **Phase 4** | Rétention, Défaite, Paramètres, VFX & Audio | `GameOverUI.luau`, `RetentionUI.luau`, `VisualFXController.luau`, `SettingsUI.luau`, `GardenClient.client.luau`, `AudioConfig.luau` | Phases 2 & 3 |
| **Phase 5** | Qualité CLI, Device Simulator `800×360` & `save_place` | Toolchain Rokit (`selene`, `stylua`) + Studio `Jardin1212` | Phases 0–4 validées |

---

## Phase 0 — Finition Planche #14 NB3, Upload Open Cloud & `UIThemeAssets.luau`

### 0.1 Finition des 6 portraits fallback (`nb3_grid_portraits_plants_4.png`)
- **Action préparatoire :** après réinitialisation du quota HTTP 429 (`~05h36`), relancer le prompt `#14` (`id: nb3_14_portraits_plants_4_and_weeds` dans [PROMPTS_NB3.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/assets_nano_banana_3/prompts/PROMPTS_NB3.md)) pour obtenir les versions NB3 harmonisées des 6 portraits actuellement en fallback propre :
  - Plantes : `Portrait_BananeGlissade.png`, `Portrait_RafflesiaToxique.png`, `Portrait_DragonfruitOmega.png`
  - Herbes : `Portrait_Weed_Paniquille.png`, `Portrait_Weed_PitiePousse.png`, `Portrait_Weed_TruffeRoi.png`
- Passer le script [process_nb3_assets.py](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/assets_nano_banana_3/process_nb3_assets.py) et vérifier la planche contact avant tout upload.

### 0.2 Upload Open Cloud (`creatorUserId: 1707725392`)
Uploader uniquement les nouveaux PNG RGBA de `assets_nano_banana_3/finaux/` qui n'ont pas encore d'`rbxassetid://` dans `UIThemeAssets.luau` :
- **Nouveaux décors/icônes :** `Icon_CoupDeJus`, `Icon_CapsuleRare`, `Icon_OrbeSolaire`, `Icon_Lock_Padlock`, `Deco_Ribbon_Badge`, `Badge_Rarity_{Commun,Rare,Epique,Legendaire,Mythique,Brainrot}`, `Icon_Elem_Neutre`.
- **Kit Frutiger Aero (`4` PNG) :** `Panel_Frutiger_Glass`, `Deco_Frutiger_Bubbles`, `Btn_Frutiger_AquaPill`, `Bg_Frutiger_CausticWater` *(usage réservé aux écrans futurs / encarts, jamais en voile plein sur la pelouse)*.
- **Portraits à rafraîchir/compléter :** portraits NB3 `21` plantes, `6` zombies clés + `3` herbes *(les `rbxassetid://` existants restent valides en fallback jusqu'à remplacement validé)*.
- **Note :** ne **pas** uploader les emblèmes V1.0A/V1.0B (`Icon_Boss_Mondial`, `Badge_League_*`, `Icon_Trophy_HybridContest`) tant que `10_ecrans_futurs` reste hors périmètre.

### 0.3 `src/shared/UIThemeAssets.luau`
- **Conserver intact :** `UIThemeAssets.USE_SKIN_ASSETS = true`, `SetSkinEnabled`, `IsSkinEnabled`, `OnSkinToggleChanged`, `KEY_ALIASES`, `GetAllAssetIds()`.
- **Ajouter (selon `design_system/tokens.json`) :**
  1. `UIThemeAssets.ACTIVE_THEME = "gw2_brainrot_premium"` (`"gw2_brainrot_premium" | "frutiger_aero"`), plus `SetActiveTheme(themeId)`, `GetActiveTheme()`, `OnThemeChanged(cb)`.
  2. `UIThemeAssets.THEME_TOKENS`: table structurée reproduisant exactement les clés sémantiques de `tokens.json` (`surface`, `border`, `accent`, `text`, `rarity` avec `#E0B0FF` pour `ÉPIQUE` sur fond sombre, `elements`, `layout`).
  3. `UIThemeAssets.GetActiveColors()` : retourne la palette active (rétrocompatible avec `UIThemeAssets.GW2_COLORS`).
  4. Entrées `UIThemeAssets.Frames` pour `PanelFrutigerGlass`, `BtnFrutigerAquaPill`, `DecoFrutigerBubbles` (avec `SliceCenter` documenté pour le thème B) + entrées `UIThemeAssets.RarityBadges` (`Commun` → `Brainrot`) et `UIThemeAssets.Hud.CoupDeJus`, `CapsuleRare`, `OrbeSolaire`, `LockPadlock`.

---

## Phase 1 — Moteur Tokens & Skinning (`UISkinHelper.luau` + `UIHelpers.luau`)

### 1.1 `src/client/modules/UISkinHelper.luau`
- **Multi-thème à chaud sans recréer les fenêtres :**
  - Étendre `UISkinHelper.RefreshAll()` pour écouter aussi `UIThemeAssets.OnThemeChanged`.
  - Dans `applyFrameSpec`, `ApplyPanelSkin`, `ApplyInsetSkin`, `ApplyButtonSkin`, `ApplySlotSkin`, `ApplyWoodPlankSkin` :
    - Si `ACTIVE_THEME == "frutiger_aero"` : utiliser la **plaque sombre `#0E2B42`** (`BackgroundTransparency = 0.12`) + `UIGradient` spéculaire supérieur + `UIStroke` blanc-aqua `#D9F7FF` (`1.5–2 px`) — **aucun `backdrop-filter` GPU simulé coûteux**.
    - Sur `WoodPlank` en Thème B (ou pour la `SeedInfoCard` lisible de `02/candB`) : basculer vers `surface.woodOrPlaque` sombre `#0E2B42` (`13,92:1` de contraste).
- **Corrections structurelles globales :**
  - Ajouter `UISkinHelper.EnforceNoTruncate(label: TextLabel)` (`TextTruncate = Enum.TextTruncate.None`) sur tout compteur/prix.
  - Ajouter `UISkinHelper.CreateRarityBadge(rarity: string, opts)` combinant **Couleur + Forme (`● ◆ ⬢ ✦ ◈ ⚡ 🧬`) + Libellé complet** (redondance daltonisme).
  - Ajouter `UISkinHelper.CreateTouchWrapper(target: GuiButton, minPx: number?)` (`>= 44×44 px` par défaut) pour garantir la zone tactile même sur des pilules visuelles compactes.
  - Appliquer les presets Tween de `DESIGN_SYSTEM.md §8` (`pop` `0.22 s`, `slide` `0.20 s`, `bounce` `0.16 s`, `retour au calme` `0.14 s`) nettoyés via `Trove`, avec `pulse <= 1.26×` et respect de `vfxQuality == "Leger"`.

### 1.2 `src/client/modules/UIHelpers.luau`
- Aligner `UIHelpers.COLORS` sur les tokens `surface.primary` / `card` / `border.inner` (sans casser les clés existantes).
- Corriger les couleurs de rareté/texte pour respecter `>= 4.5:1` (`Épique` texte `#E0B0FF` sur fond sombre).
- Ajouter un helper `UIHelpers.getOrganDisplayName(slotKey: string)` retournant systématiquement les 6 libellés français complets non tronqués : `Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`.

---

## Phase 2 — HUD Combat, Hotbar, Fiches & Tutoriel

### 2.1 `src/client/modules/HudLayoutController.luau` (Écrans `01` & `02`)
- **TopBar (`01`):**
  - Maintenir l'ordre unifié (`BrainCash`, `Vie Jardin X/5` avec cœur + barre 5 blocs, `LANCER VAGUE`, `⚙️ Organes`) + onglet `Vague #` & `Mini-Boussole` sur 1 ligne.
  - Rehausser `StartWaveButton` à **`>= 44 px`** de hauteur tactile sur `800×360` (`48 px` recommandé).
  - **Fix contraste `Coup de Jus` (`TECH_AUDIT` WARN #1) :** texte sombre `#062330` sur badge cyan/or ou fond `#0E7490` + `UIStroke` `2 px` pour passer `> 5:1` (vs `4.02–4.31:1` mesuré en HTML).
- **Colonne Gauche (`Labo`, `Shop`, `Bonus`) :**
  - **Fix Safe Area `800×360` :** borner la colonne au-dessus de `y = 206 px` (`top <= 60 px`, `gap = 4–6 px`) afin de ne jamais empiéter sur `DynamicThumbstick` (`y >= 212`).
  - **Fix contraste `.notif-dot` (`TECH_AUDIT` bug CSS évité en Luau) :** forcer explicitement `TextColor3 = Color3.fromHex("#261606")` sur fond `#FFD859` (`12.68:1`), et contenir la pastille strictement dans le coin haut-droit de la tuile.
- **Hotbar & Outils (`02_barre_plantes/candB`) :**
  - Centrer `HotbarDock` et `HotbarFilterBar` dans la plage sûre **`x: 164..668`** sur `800×360` (largeur carte `56–58 px`, gap `6 px`, `<= 7` cartes visibles simultanées) pour garantir `0` collision avec `DynamicThumbstick` et `JumpButton` (`676..800`).
  - Porter `HotbarFilterBar` (`Tout`, `Graines`, `Hybrides`, `Outils`) et les 4 outils épinglés (`Arrosoir`, `Engrais`, `Inspecter`, `Pelle`) à **`44×44 px` minimum** en zone tactile.
  - Intégrer la **`SeedInfoCard` haute lisibilité** (style plaque sombre `#0E2B42/92%` en `Cand B` ou bois foncé `#9E6A38` texte `#221004` `> 6.2:1` en `Cand A`) avec badge rareté de couleur fidèle (`#B255FF` pour `Épique`).
  - Positionner la pilule `🔒 Rebirth 1` au centre haut de la carte verrouillée (`Dragonfruit Oméga`) sans recouvrir `⚡ BRAIN.` ni le prix.
  - Préserver les 7 états (`normal`, `sélectionné` `-8 px` + `✓`, `désactivé` avec raison, `cooldown` voile `74 %` + barre cyan + secondes géantes, `verrouillé`, `alerte`, `récompense`).

### 2.2 `src/client/modules/PlantInspectUI.luau` & `WavePreviewUI.luau` (Écran `01`)
- **`PlantInspectUI.luau` :**
  - **Fix tactile `TECH_AUDIT` WARN #1 :** porter les 4 boutons d'amélioration locale (`Degats`, `Cadence`, `Vitalite`, `Rendement` : `55 / 120 / 240 / 420 $`) à **`44 px` de hauteur** (ou wrapper tactile `44 px`) avec espacement `>= 6 px` sur `800×360`.
  - Émettre un callback/signal d'ouverture vers `WavePreviewUI` pour **replier automatiquement `WavePreviewCard`** quand `PlantInspectCard` s'ouvre sur mobile (`<= 900 px`), libérant la pelouse centrale `5×9`.
- **`WavePreviewUI.luau` :**
  - Appliquer les tokens du thème actif (`ApplyPanelSkin` + `ApplyInsetSkin`), masquer si `PlantInspectUI` est ouvert sur petit écran, et assurer `>= 10.5 px` sur tous les sous-labels.

### 2.3 `src/client/modules/BossUI.luau` (Écrans `01` & `07`)
- **`BossBarFrame` :** corriger la visibilité mobile `800×360` en garantissant l'affichage permanent de la **piste + barre de remplissage PV magenta-rouge** (`#FF41D2 → #D04448`) et des badges de mutation sous la TopBar (avec `TextTruncate.None` sur `PV / MaxPV`).
- **`BossChestPanel` (`1 parmi 3`) :** appliquer `ApplyPanelSkin`, `Sunburst`, raretés redondantes et bouton `Réclamer` vert `>= 44 px` aligné sur `07_recompenses`.

### 2.4 `src/client/modules/TutorialController.luau` (Écran `09`)
- Porter le bouton `Passer` et `LANCER VAGUE` à **`44×44 px` minimum** en `800×360`.
- Garantir un plancher de police **`>= 10.5–11 px`** (`UITextSizeConstraint.MinTextSize = 11`).
- Ancrer `Mini-Boussole` en coin haut-droit libre hors tuto, supprimer toute note méta développeur, et contenir la pastille `+1 ⚙️` **à l'intérieur** de la tuile `Labo`.

---

## Phase 3 — Modales Majeures (Boutique, Labo 3D, Codex)

*Contrainte commune Phase 3 :* toutes les modales doivent tenir dans **`<= 0.86` largeur × `<= 0.82` hauteur**, avoir un bouton fermer **`BtnRedClose` de `44×44 px` strict** (marge `>= 10 px` du bord) et un CTA principal encastré (`marge >= 12 px`, hauteur `>= 44 px`).

### 3.1 `src/client/modules/ShopUI.luau` (Écran `03`)
- **Fix tactile `TECH_AUDIT` WARN #2 :** augmenter les zones tactiles de `tab` (`Stock Tournant` / `Permanent`, `32 → 44 px` via hauteur barre ou hitbox transparente) et des filtres `f-chip` (`24 → 36 px` visuel + hitbox `44 px` espacée de `>= 6 px`).
- **Fix contrastes `TECH_AUDIT` WARN #2 :**
  - Badge promo `VITRINE -20%` : texte sombre `#261606` sur fond or `#FFD859` (ou `#FFFFFF` sur `#8F1873`, `> 6:1`).
  - Tags `sc-tag` (`4.44:1`) et rareté `ÉPIQUE` (`4.16:1`) : passer `ÉPIQUE` en `#E0B0FF` (`>= 5.5:1`) et éclaircir `sc-tag` à `#C8DCF0`.
- **Propreté cartes :** `white-space` équivalent (pas de `$` orphelin sur `Pose 50 $`), `Bomba Brainrot` sans troncature et gemme rareté dégagée du badge `-20%`, séparation nette du portrait verrouillé + pilule `🔒 Rebirth 1` sur `Dragonfruit Oméga`.

### 3.2 `src/client/modules/MachineUI.luau` & `OrganViewportPreview.luau` (Écran `04`)
- **`MachineUI.luau` :**
  - **Fix tactile `TECH_AUDIT` WARN #3 :** porter les onglets (`Greffer`, `Gènes`, `Fusion ???`), les lignes de liste `Mes Plantes`, les 6 nœuds d'organes (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`) et le bouton **`🧩 Éclater`** à une zone cliquable **`>= 44 px`** (en conservant la compacité visuelle par padding/hitbox).
  - Reproduire le recalcul de colonnes Desktop (`>= 1100 px`) ayant levé le veto `04_labo` afin que les 6 nœuds dont `Bras` gardent **`>= 12 px` de marge** interne sans jamais toucher le bord de la scène 3D.
  - Contraster l'icône du CTA `GREFFER / FUSER` (`#09240D` / `#062638`) et afficher les deltas avant/après (`+9`, `+50%`) + synergies actives avec redondance icône+texte.
- **`OrganViewportPreview.luau` :**
  - Confirmer **`0` `ParticleEmitter` dans le `ViewportFrame`** (uniquement `HoloPedestal_GW2` 2D externe + anneau/tween UI autorisés par la Charte Juice).
  - Garder le pooling `MAX_POOLED_CONTROLLERS = 4` / `MAX_CACHED_MODELS = 8` et nettoyer via `Trove`.

### 3.3 `src/client/modules/CodexUI.luau` (Écran `05`)
- **Fix tactile `TECH_AUDIT` WARN #4 :**
  - Les 7 onglets (`Plantes`, `Herbier`, `Zombies`, `Synergies`, `Recettes`, `Gènes`, `Thèmes`) restent sur **1 seule ligne** en `800×360` sans scroll horizontal, avec hitbox tactile `>= 44 px` de haut.
  - Bascule `Vue Complète / Vue Éclatée (6)` et pilules `Thèmes` (`BrainrotCore`, `FrutigerAero`, `Cyberpunk`, `Cristal`) portées à **`>= 44 px`** tactiles, avec glyphe sombre `#062638` contrasté sur `#47F0C8`.
- **Lisibilité & Footer :** séparer proprement `Synergies 5/8` et `Recettes 3/6 ???` en 2 blocs alignés, `ÉPIQUE` à `#E0B0FF`, `•` unique entre badges, et cartes `???` en bordure pointillée cyan/violet.

---

## Phase 4 — Rétention, Défaite, Paramètres, VFX & Audio

### 4.1 `src/client/modules/GameOverUI.luau` (Écran `06`)
- Gabarit non punitif validé (`<= 82 %` hauteur mobile), `BtnRedClose` `44×44 px`.
- Bloc Cause (`Vague X`, portrait zombie + badges mutations redondants) face au bloc `Contre Conseillé` (bordure or + `Sunburst` + bordure rareté exacte du contre, ex. `#B255FF` pour `Champi Acide`).
- Vignettes bilan positif (`100 % PV`, `+50 % remb.`, `Plancher >= 75 $`) + 2 CTA encastrés `>= 44 px` (`Réessayer cette vague` Vert Jardin ; `Aller au Labo (Contre)` Or Chaud).

### 4.2 `src/client/modules/RetentionUI.luau` & `VisualFXController.luau` (Écran `07`)
- **`RetentionUI.luau` :** plancher texte **`>= 10.5–11 px`**, boutons `X` et `Passer` `>= 44 px`, portraits agrandis (`>= 78 px` mobile / `>= 150 px` desktop) sur `Sunburst`, aucun jargon technique (`<= 1.26×`) dans les textes joueurs.
- **`VisualFXController.luau` :**
  - Maintenir le plafonnement Charte Juice Niveau 4 : pulse badge TopBar **`<= 1.26×`** à l'arrivée des orbes `$` / `⚙️`, zéro flash blanc `(1,1,1)`, `bossVignettePeakAlpha <= 0.14` en mode `Léger`.
  - Plafonner le pool actif à `< 150` instances UI simultanées (libération automatique via `Trove` + `Debris`).

### 4.3 `src/client/modules/SettingsUI.luau` & `GardenClient.client.luau` (Écran `08`)
- **`SettingsUI.luau` :**
  - Porter le bouton **`MUTE GLOBAL`**, les **3 bascules Accessibilité** (`Symboles Daltonisme`, `Texte Mobile Agrandi`, `Réduction Flashs & Secousses`) en grille 3 colonnes sur mobile, et **`Réinitialiser par défaut`** à **`>= 44 px` de hauteur** (100 % cibles `>= 44 px`, textes `>= 10.5–11 px`).
  - Remplacer les emojis OS génériques par les icônes PNG `UIThemeAssets` (`Icon_OrganParts`, `Icon_CoupDeJus`, etc.) + `Btn_GW2_Close`.
  - **Exposer le sélecteur `Thème Interface` (`GW2 Premium` / `Frutiger Aero`)** si validé par Victoria (persisté avec `UpdateSettings` ou préférence locale).
- **`GardenClient.client.luau` :**
  - Câbler les nouveaux hooks de préférence thème (`SettingsUI` → `UIThemeAssets.SetActiveTheme` → `UISkinHelper.RefreshAll`), le repli auto de `WavePreviewUI` lors de l'ouverture de `PlantInspectUI`, et précharger les nouveaux IDs via `ContentProvider:PreloadAsync(UIThemeAssets.GetAllAssetIds())`.

### 4.4 Recommandations Sonores `src/shared/AudioConfig.luau` *(Sans intégration)*
Conformément à `DESIGN_SYSTEM.md §9`, enregistrer ultérieurement les 8 alias/cues UI manquants (en réutilisant d'abord les `rbxassetid://` existants vérifiés en Studio, sans upload audio requis dans l'immédiat) :
- `UI_Open` *(fallback `Lab_Open` `84...` → `103938840474921`)*
- `UI_Close` *(fallback `UI_Tab` `138104035028198` à pitch `0.86`)*
- `UI_SelectCard` *(fallback `UI_Tab` `138104035028198`)*
- `UI_Locked` *(fallback `UI_Error` `88329698686819`)*
- `UI_GraftReady` *(fallback `Lab_GraftSuccess` `73779967088414`)*
- `UI_RewardPop` *(fallback `UI_Reward` `82270513113226`)*
- `UI_OrbLand` *(fallback `Orb_Collect` `83131559203145`, pitch combo `+0.035`, max `1.38`)*
- `UI_AlertDanger` *(fallback `House_Hit` `85067946728473`)*

---

## Phase 5 — Vérification Studio & Règles de Périmètre (Après Feu Vert Uniquement)

1. **Qualité statique CLI :** exécuter `selene src/` (`0` erreur) et `stylua --check src/` après chaque phase.
2. **Test Studio `Jardin1212` (`placeId: 134785016459221`) :**
   - Inspecter en **Device Simulator `800×360`** et **Desktop `1280×720`** via `screen_capture` : vérifier `0` chevauchement `DynamicThumbstick`/`JumpButton`, `0` troncature (`TextTruncate.None`), `0` erreur console Lua, test de bascule `USE_SKIN_ASSETS = true / false` et `ACTIVE_THEME = "gw2_brainrot_premium" / "frutiger_aero"`.
   - Exécuter `save_place` uniquement une fois l'ensemble validé (**sans publier** sauf consigne explicite).
3. **Rappel strict périmètre V1.0A / V1.0B :**
   - **NE PAS intégrer** les 3 fonctionnalités futures de `10_ecrans_futurs` (`Boss Mondial Coopératif`, `Ligues Hebdomadaires`, `Concours d'Hybrides 90 s`) avant le jalon V1.0A / V1.0B (`PLAN_06`). Seules leurs maquettes et la compatibilité tokens *Frutiger Aero* sont préparées.
