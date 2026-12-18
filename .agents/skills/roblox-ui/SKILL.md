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

## 4. Garde-Fous DA « GW2 Moderne 2026 » & Alignement Strict
- **Zéro fond blanc plein écran :** les intérieurs de panneaux, cartes et hotbar utilisent toujours un bleu-ardoise profond mat (`#1C2B3A`–`#26384B`) encadré par une tôle acier-menthe riveté (`#A9BDC4`) — jamais de grandes surfaces `#FFFFFF`.
- **Zéro effet "arc-en-ciel glossy" :** dans les listes (`☰ Menu`, colonnes de plantes, grilles de slots organes), tous les items neutres partagent la même teinte ardoise mat ; seul l'élément actif/sélectionné s'illumine en jaune-or chaud (`#FFD859`), et seule l'action principale utilise le vert jardin (`#49C652`).
- **Alignement sur grille & 0 débordement :**
  - Les modales restent bornées dans `<= 0.86` largeur et `<= 0.82` hauteur de l'écran : le bouton CTA principal (`GREFFER`, `Réclamer`) et le bouton fermer `X` sont **encastrés dans le panneau**, jamais suspendus hors cadre où ils risquent d'être coupés.
  - Chaque panneau possède une barre sous-en-tête unique alignant ressources à gauche et onglets à droite sur le même axe Y.
  - Aucun `UIPadding`/`UIListLayout`/`UIGridLayout` directement sur un conteneur habillé par `UISkinHelper` (toujours dans un enfant `Content`).
  - Pas de `TextTruncate.AtEnd` sur les compteurs numériques courts soumis à un `UIScale < 1` (bug moteur Roblox sur mobile).
- **Vérification visuelle obligatoire avant livraison :** inspecter chaque capture PC (`1920×1080`) et Mobile (`iPhone 7 667×375`) en traquant : coupes de bords, chevauchements d'icônes/badges, désalignements de barres et fatigue visuelle.
