---
name: roblox-ui
description: Roblox UI/UX standards (Mobile-first Scale layout, UIAspectRatioConstraint, >=44px touch targets, 9-slice PNG RGBA skins, ViewportFrame 3D previews, TweenService, PreferredInput gamepad support, and toggleable UI skinning).
---

# Roblox UI — Mobile-First, 9-Slice PNG RGBA & `ViewportFrame`

## 1. Ergonomie Mobile-First & Responsive
- Toujours dimensionner et positionner en **`Scale`** (`UDim2.fromScale`) avec `AnchorPoint` centré (`Vector2.new(0.5, 0.5)`) plutôt qu'en `Offset` brut.
- Protéger les carrés, cercles, badges et cartes avec `UIAspectRatioConstraint` + `UISizeConstraint` (bornes min/max pour tablette, téléphone et écran 4K).
- Zones tactiles minimales confortables : `>= 44×44` px effectifs, texte lisible (`TextScaled = true` + `UITextSizeConstraint`).
- Tester systématiquement via le Device Simulator (`rbx-device-simulator-lua`) sur formats Smartphone, Tablette et Desktop.

## 2. Habillage PNG RGBA en calques & débranchable (`USE_SKIN_ASSETS`)
- Roblox ne supporte pas le `.svg` : utiliser des **PNG transparents (`RGBA`)** découpés par calques animables.
- Cadres et boutons redimensionnables : `ScaleType = Enum.ScaleType.Slice` avec `SliceCenter = Rect.new(...)` exact.
- Séparer strictement l'habillage visuel du code gameplay via un registre central (`UIThemeAssets.luau`) et un helper (`UISkinHelper.luau`) respectant un interrupteur `USE_SKIN_ASSETS = true / false` (fallback plat propre immédiat si `false`).

## 3. Aperçus 3D (`ViewportFrame`) & Micro-Animations
- Dans un `ViewportFrame` (`OrganViewportPreview`), garder le modèle cloné dans un `WorldModel`, avec `Root.Anchored = true` et caméra centrée sur la bounding box (`CFrame.lookAt`).
- Animations UI (`TweenService`) : préférer `Quad` / `Back` rapides (`0.15–0.28 s`), nettoyées par `Trove`.
- Support Manette (`UserInputService.PreferredInput` / `GuiService.SelectedObject`) : s'assurer que chaque bouton clé est sélectionnable (`Selectable = true`) sans boucle morte.

## 4. Garde-Fous DA « HUD Flottant Transparent + Menus Pet Simulator 99 / TDAH-Pro »
- **Séparation stricte HUD vs Menus :**
  - Le **HUD principal** reste flottant et transparent (zéro boîte grise derrière `TopBar`, `Labo Prêt / Shop / Bonus`, `☰ Menu`, `HotbarDock`, `MiniCompass` haut-droite et météo) ; seul le bouton d'action vert bas-droite reste plein.
  - Les **menus & fenêtres** utilisent obligatoirement `src/client/modules/PetSimMenuTheme.luau` (**Mix A + touches B & C**) : fond crème chaud → bleu-ciel doux (`#FFFCF0` → `#F4F9FF`), cuves pastel (`#E5F2FF`), épais contours cartoon bleu marine (`#101E34`), encres sombres (`#15243A` / `#3A4E6A`), rubans bombés colorés avec petites feuilles, cartes claires à bordures de rareté et éclats géométriques 4 branches (`Frame`) sur les vitrines Mythiques, et aperçus 3D sur ciel bleu ensoleillé.
- **Boutons 3D dodus & anti-teinte `UIGradient` :**
  - En Roblox, un `UIGradient` posé directement sur un `TextButton` teinte aussi son `.Text` : toujours passer par `PetSimMenuTheme.CreateChunkyButton` ou `ApplyChunkyButton` / `ApplyCloseButton` (qui crée `__PetSimAutoLabel` au-dessus du dégradé avec texte blanc pur contouré sur Vert/Rouge/Cyan).
- **Alignement sur grille, anti-tofu & 0 débordement :**
  - **Zéro caractère Unicode tofu (`▯`) :** interdire `✦`, `🎲`, `▸` ou tout symbole absent de Gotham ; utiliser des `Frame` géométriques ou des caractères ASCII/émojis vérifiés en capture.
  - Les modales restent bornées et centrées : le bouton CTA principal (`GREFFER`, `Réclamer`, `Acheter`) et le bouton fermer `X` sont **encastrés dans le panneau** (marge `>= 12 px`), jamais coupés hors cadre.
  - Chaque panneau possède une barre sous-en-tête alignant ressources à gauche et onglets à droite sur le même axe Y.
  - Aucun `UIPadding`/`UIListLayout`/`UIGridLayout` directement sur un conteneur habillé par `UISkinHelper` ou `PetSimMenuTheme` (toujours dans un enfant `Content`).
  - Pas de `TextTruncate.AtEnd` sur les compteurs numériques courts soumis à un `UIScale < 1` (bug moteur Roblox sur mobile).
- **Vérification visuelle obligatoire avant livraison :** inspecter chaque capture PC (`1920×1080`) et Mobile (`800×360`) en traquant : coupes de bords, tofu `▯`, texte illisible sur fond clair ou bouton coloré, chevauchements d'icônes/badges et désalignements.
