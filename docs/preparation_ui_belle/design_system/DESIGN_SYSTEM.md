# Design System Officiel — *Brainrot Garden* (GW2 Brainrot Premium & Compatibilité Frutiger Aero)

> **Statut :** Référentiel préparatoire isolé (`M2`) — source de vérité pour les maquettes **M3 / M4**, l'évaluation **M5** et le futur portage Luau **M6**.  
> **Fichier machine associé :** [tokens.json](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/design_system/tokens.json)  
> **Références internes lues :** `copies_reference/src/shared/UIThemeAssets.luau`, `JuiceConfig.luau`, `AudioConfig.luau`, `GameConfig.luau`, `UIHelpers.luau`, `UISkinHelper.luau`, `HudLayoutController.luau`, `docs/CHARTE_JUICE_VFX_ANIMATIONS.md`, `.agents/skills/roblox-ui/SKILL.md`.

---

## 1. Principes Fondateurs & Règles Non-Négociables

1. **Identité *Brainrot Garden* vivante et cartoon premium :**
   - Volume tactile (biseau inférieur *lip* 3D de `4–6 px`, reflets supérieurs doux, contours sombres nets), énergie humoristique et lisible inspirée du niveau d'exigence *PvZ Garden Warfare 1/2/BFN* — **sans jamais copier** de visuels PvZ.
   - **Zéro grand fond blanc `#FFFFFF` :** toutes les surfaces d'interface reposent sur des cuves sombres contrastées (ardoise marine `#162332`–`#24384E` en thème A ; plaque océan sombre `#0E2B42/86%` en thème B Frutiger Aero).
2. **Double thème par tokens sémantiques, zéro refonte de layout :**
   - Tout écran M3/M4 et tout futur composant Luau consomme **exclusivement des tokens sémantiques** (`surface.*`, `border.*`, `accent.*`, `text.*`), jamais des codes hex en dur.
   - Basculer de `"gw2_brainrot_premium"` (défaut) à `"frutiger_aero"` ne déplace aucun pixel, ne réduit aucune zone tactile et garantit un ratio WCAG **≥ 4,5:1** partout.
3. **Mobile-First `800×360` avant Desktop `1280×720` :**
   - Cibles tactiles principales **≥ 44×44 px** (`48×48 px` recommandés sur le HUD combat), espacées d'au moins `6 px`.
   - Aucun texte critique `< 10 px` (`11 px` plancher recommandé) sur `800×360` ; `TextTruncate = Enum.TextTruncate.None` sur tous les nombres.
   - Centre de la pelouse `5×9` libre hors modales ; zones `DynamicThumbstick` (bas-gauche) et `JumpButton` (bas-droit) strictement respectées.
4. **Redondance 100 % accessible (jamais de couleur seule) :**
   - Toute rareté combine **Couleur + Style/Épaisseur de bordure + Forme géométrique + Mot**.
   - Tout élément combine **Couleur + Pastille/Cadre + Icône dédiée + Mot**.
5. **Respect absolu de la Charte Juice Niveau 4 :**
   - Pulse badge HUD plafonné à **`≤ 1.26×`**, **`0` `ParticleEmitter` dans `ViewportFrame`**, **`0` flash blanc pur `(1,1,1)`**, retour strict au calme (`scale = 1.0`, `opacity = 0`), mode `Léger` respecté.

---

## 2. Double Thème par Tokens (Sans Refonte de Layout)

### 2.1 Comparatif Sémantique — Thème A vs Thème B

| Token sémantique | Thème A : `gw2_brainrot_premium` *(Défaut)* | Thème B : `frutiger_aero` *(Switchable)* | Rôle exact dans l'interface |
| :--- | :--- | :--- | :--- |
| `surface.primary` | `#1E3044` *(dégradé `#263B52` → `#162332`)* | `rgba(14, 43, 66, 0.86)` + *blur 10 px* | Fond principal TopBar, Modales, HotbarDock |
| `surface.inset` | `#14202E` | `rgba(9, 28, 44, 0.90)` | Cuves encastrées : scènes 3D, compteurs, listes |
| `surface.card` | `#24384E` | `rgba(16, 52, 80, 0.86)` | Cartes neutres (Boutique, Codex, Hotbar, Menu) |
| `surface.cardElevated` | `#2E4661` | `rgba(24, 72, 108, 0.88)` | Cartes mises en avant / survolées / fiches détail |
| `surface.muted` | `#1F2F40` | `rgba(14, 38, 58, 0.78)` | État désactivé / grisé lisible |
| `surface.woodOrPlaque` | `#B8824C` *(bois chaud `#CC945C` → `#9E6A38`)* | `rgba(14, 43, 66, 0.88)` *(plaque verre bord blanc)* | Pancarte `SeedInfoCard`, étiquettes contextuelles |
| `border.outer` | `#A9BDC4` *(acier-menthe brossé riveté)* | `#D9F7FF` *(bordure spéculaire blanche/aqua)* | Cadre extérieur de TopBar, Hotbar, Modales |
| `border.inner` | `#46617A` | `rgba(142, 232, 255, 0.55)` | Séparateur interne & contour des cuves/cartes |
| `border.active` | `#FFD859` | `#FFD859` | Sélection active, focus, onglet actif, notif prête |
| `border.ink` | `#121E2A` | `#071B2C` | Contour glyphes (`UIStroke`) et ombre dure |
| `accent.cta` | `#49C652` *(biseau `#247D2C`, reflet `#8BF093`)* | `#47F0C8` *(biseau `#0A7E66`, reflet `#B9FFF0`)* | CTA principal unique (`LANCER VAGUE`, `GREFFER`, `ACHETER`) |
| `accent.active` | `#FFD859` *(biseau `#B87A14`, reflet `#FFF0A8`)* | `#FFD859` *(biseau `#B87A14`, reflet `#FFF2B2`)* | Item sélectionné, onglet actif, Auto-Vague ON, Bonus |
| `accent.bio` | `#3AE8FF` *(profond `#0E7490`)* | `#00B8FF` *(profond `#0068B5`)* | Organes `⚙️`, ADN, Coup de Jus, Liens Labo 3D |
| `accent.brainrot` | `#FF41D2` *(profond `#8F1873`)* | `#FF5EE0` *(profond `#8F1873`)* | Rareté Brainrot, Boss, chaos énergétique |
| `accent.danger` | `#D04448` *(profond `#7D1E22`)* | `#D84852` *(profond `#7D1E22`)* | Bouton `X`, Pelle, alerte critique, recyclage |
| `accent.neutral` | `#33495F` | `rgba(18, 58, 88, 0.88)` | Boutons secondaires & entrées unifiées `☰ Menu` |
| `text.primary` | `#F4F9FF` | `#F4FBFF` | Titres, compteurs, libellés principaux |
| `text.secondary` | `#C2D6EA` | `#C8EEFF` | Descriptions, sous-titres, stats secondaires |
| `text.muted` | `#9EB8D1` | `#9ACDE6` | Placeholders, conditions de déblocage, états grisés |
| `text.onGold` | `#261606` | `#261606` | Texte sur boutons/badges Or `#FFD859` |
| `text.onGreen` | `#09240D` *(ou `#FFFFFF` sur `#247D2C` + contour)* | `#062638` *(ou `#F4FBFF` sur `#0068B5`)* | Texte sur CTA principal |
| `text.onWood` | `#2A1608` | `#F4FBFF` *(sur plaque sombre `#0E2B42/88%`)* | Texte sur `SeedInfoCard` |

### 2.2 Spécificités Visuelles Frutiger Aero (Thème B)
Pour garantir une vraie identité **Frutiger Aero** (verre dépoli, bulles d'air/eau, reflets ciel/aqua) **sans sacrifier la lisibilité sur pelouse verte ou ciel clair** :
1. **Plaque sombre translucide obligatoire :** chaque texte ou chiffre repose sur `#0E2B42` à `86–90 %` d'opacité (`rgba(14, 43, 66, 0.86)`), jamais directement sur du verre transparent clair posé sur l'herbe.
2. **Double bordure spéculaire :** trait extérieur blanc pur `rgba(255, 255, 255, 0.78)` (`1.5–2 px`) + halo interne aqua `#00B8FF` (`0.35`).
3. **Reflet *Aqua Gloss* en arc supérieur :** dégradé brillant sur les `44 %` supérieurs des boutons et en-têtes (`rgba(255,255,255,0.44)` → `rgba(217,247,255,0.14)` → transparent).
4. **Décor bulles & eau :** remplace les feuilles/rivets métal du Thème A par des grappes de **bulles spéculaires RGBA** (`frutiger_aero/bubbles_cluster.png`) dans les coins sans jamais recouvrir un chiffre ou une zone tactile.
5. **Compatibilité Luau (`UIThemeAssets` + `UISkinHelper`) :** même arbre `Frames` / `SliceCenter` ; il suffit d'ajouter une table `UIThemeAssets.THEME_TOKENS[themeId]` et de brancher les CSS custom properties `[data-theme="frutiger_aero"]` dans les maquettes M3/M4.

### 2.3 Audit Mathématique des Ratios de Contraste (WCAG 2.1 ≥ 4,5:1)

| Paire Texte / Fond | Thème A (`gw2_brainrot_premium`) | Thème B (`frutiger_aero`) | Conforme ≥ 4,5:1 |
| :--- | :---: | :---: | :---: |
| `text.primary` / `surface.primary` | **12,70 : 1** | **13,92 : 1** *(plaque `#0E2B42`)* | ✅ AAA |
| `text.primary` / `surface.inset` | **15,02 : 1** | **15,10 : 1** | ✅ AAA |
| `text.primary` / `surface.card` | **11,33 : 1** | **12,40 : 1** | ✅ AAA |
| `text.secondary` / `surface.primary` | **9,02 : 1** | **11,87 : 1** | ✅ AAA |
| `text.muted` / `surface.inset` | **7,22 : 1** | **8,49 : 1** | ✅ AAA |
| `text.gold` / `surface.inset` | **11,52 : 1** | **10,55 : 1** | ✅ AAA |
| `text.onGold` / `accent.active` | **12,68 : 1** | **12,68 : 1** | ✅ AAA |
| `text.onGreen` / `accent.cta` | **7,47 : 1** *(`#09240D` / `#49C652`)* | **10,85 : 1** *(`#062638` / `#47F0C8`)* | ✅ AAA |
| `text.onGreenDeep` / `accent.ctaDeep` | **5,19 : 1** *(`#FFFFFF` / `#247D2C`)* | **5,51 : 1** *(`#F4FBFF` / `#0068B5`)* | ✅ AA |
| `text.onDanger` / `accent.dangerDeep` | **5,59 : 1** | **5,66 : 1** | ✅ AA |
| `text.onWood` / `surface.woodOrPlaque` | **5,21 : 1** | **13,92 : 1** | ✅ AA / AAA |

> **Note critique CTA Vert :** le texte blanc pur `#FFFFFF` directement sur du vert vif `#49C652` n'atteint que `2,21 : 1`. On applique donc **soit** l'encre sombre `#09240D` sur face claire `#49C652` (`7,47 : 1`), **soit** du texte blanc `#FFFFFF` sur un corps de bouton vert soutenu `#247D2C` (avec reflet supérieur `#49C652` + contour texte `UIStroke #09240D` de `2 px`, `5,19 : 1`).

---

## 3. Échelle Typographique Mobile-First (`800×360` & `1280×720`)

### 3.1 Polices Officielles Roblox & Équivalents Maquettes HTML

| Rôle typographique | `Enum.Font` Roblox | Pile CSS Maquettes HTML | Usage |
| :--- | :--- | :--- | :--- |
| **Display / Compteurs** | `Enum.Font.GothamBlack` | `'Montserrat', 'Arial Black', sans-serif` (900) | Compteurs HUD, prix, cooldowns, CTA, onglets actifs |
| **Cartoon / Espèces** | `Enum.Font.FredokaOne` | `'Fredoka', 'Baloo 2', 'Nunito', sans-serif` (700) | Noms plantes/zombies/herbes, popups récompense, titres fun |
| **Corps / Détails** | `Enum.Font.BuilderSans` | `'Plus Jakarta Sans', 'Segoe UI', sans-serif` (600) | Descriptions, stats, filtres, paramètres, infobulles |
| **Corps Gras / Tags** | `Enum.Font.BuilderSansBold` | `'Plus Jakarta Sans', 'Segoe UI', sans-serif` (700) | Libellés raretés/éléments, 6 organes, boutons secondaires |

### 3.2 Grille de Tailles & Règles Anti-Troncature

| Token échelle | `800×360` *(Min / Défaut / Max)* | `1280×720` *(Min / Défaut / Max)* | `UIStroke` texte | Règle stricte |
| :--- | :---: | :---: | :---: | :--- |
| `caption` | **`10` / `11` / `12` px** | `12` / `12` / `14` px | `1.2 px` `#121E2A` | Jamais `< 10 px` sur `800×360` (`11 px` recommandé) |
| `body` | **`11` / `12` / `13` px** | `13` / `14` / `16` px | `1.0 px` *(optionnel sur inset)* | Max 2 lignes courtes dans les cartes |
| `labelStrong` | **`12` / `13` / `15` px** | `14` / `16` / `18` px | `1.5 px` `#121E2A` | CTA, onglets, titres de cartes |
| `title` | **`16` / `18` / `22` px** | `22` / `24` / `28` px | `2.0 px` `#121E2A` | Titres modales, fiches détail, vagues |
| `hudCounter` | **`16` / `20` / `24` px** | `22` / `26` / `34` px | `2.0 px` `#121E2A` | **`TextTruncate = None` obligatoire** sur tout chiffre |
| `heroDisplay` | **`22` / `26` / `32` px** | `30` / `36` / `44` px | `2.5 px` `#121E2A` | Récompense, Boss, Vague, Game Over |

- **Règle organes du Labo (zéro troncature) :** utiliser systématiquement les libellés français complets **`Coiffe`** (`HAT`), **`Pétales`** (`HEAD`), **`Tige`** (`STEM`), **`Bras`** (`ARMS`), **`Cœur`** (`CORE`), **`Racines`** (`ROOTS`) — jamais coupés en `Coif...` ou `Péta...`.
- **Règle chiffres Roblox :** `TextTruncate = Enum.TextTruncate.None` sur tous les compteurs (`BrainCash`, `Vie Jardin`, `Vague`, `Prix`, `Cooldown`, `OrganParts`, stats) pour éviter le bug moteur Roblox lorsque `UIScale < 1`.

---

## 4. Espacements, Rayons, Ombres, 9-Slice & Safe Areas `800×360`

### 4.1 Grille d'Espacement, Rayons & Volume 3D Cartoon
- **Grille :** multiples de **`4 px`** (`2 / 4 / 8 / 12 / 16 / 20 / 24 / 32 px`).
- **Rayons (`UICorner`) :** `6 px` (micro-badge), `8 px` (bouton compact / `X`), `10 px` (carte / slot / inset), `12–16 px` (modale / panneau maître), `999 px` (pilule / cercle / pastille).
- **Élévation *lip* 3D cartoon :**
  - Bouton principal / CTA : biseau bas solide **`5 px`** (`accent.ctaDeep` / `accent.activeDeep`) ; enfoncement `+3 px` Y à la pression.
  - Bouton compact / Carte : biseau bas **`4 px`** ; sélection carte Hotbar : **`-8 px`** Y (`SELECTED_LIFT`).
  - Ombre portée panneau : `0 10px 24px rgba(6, 12, 20, 0.58)`.
- **Contrainte Modales :** largeur max **`<= 0.86`**, hauteur max **`<= 0.82`**, padding interne **`>= 12 px`** (`16 px` desktop). Le bouton **`X`** (marge `>= 10 px` du bord) et le **CTA principal** (marge `>= 12 px`) sont **strictement encastrés à l'intérieur** du cadre.

### 4.2 Safe Areas `800×360` (Mobile Paysage)

```text
+--------------------------------------------------------------------------------+ 0
| [14px] |========== TOPBAR UNIFIÉE (y: 6..58, h<=52px) + [VAGUE] ==========| [14px] |
|                                                                                | 58
| [NavG]  x:14..74                                                [Menu] x:728..786 |
| Labo    y:64..204      +-----------------------------------+    y:64..224      |
| Shop                   |   CENTRE 100% LIBRE (Pelouse 5x9) |    ☰ Menu         |
| Bonus                  |   x: 110..690  |  y: 64..260      |    WavePreview    |
|                        +-----------------------------------+                   | 204
| +------------------+                                       +-----------------+ | 236
| | THUMBSTICK ZONE  |   [====== HOTBAR + OUTILS =======]    |   JUMP BUTTON   | |
| | x: 0..156        |   x: 164..668  |  y: 268..354         |   x: 676..800   | |
| | y: 212..360      |   (aucun chevauchement tactile)       |   y: 236..360   | |
| +------------------+                                       +-----------------+ | 360
```

- **Cibles tactiles :** HUD principal `>= 48×48 px` (`Labo`, `Shop`, `Bonus`, `Menu`, `Lancer Vague`) ; boutons de modales `>= 44×44 px` ; espace inter-cibles `>= 6 px` (`8 px` recommandé).

### 4.3 Métadonnées 9-Slice Existantes (`UIThemeAssets.Frames`)

| Clé Luau | Asset / Fichier | Taille source | `SliceCenter` (`Rect.new`) | `SliceScale` |
| :--- | :--- | :---: | :---: | :---: |
| `PanelDarkTech` | `Panel_GW2_Steel` (`81902041662147`) | `256×256` | `(56, 56, 200, 200)` | `0.55` |
| `PanelInset` | `Panel_GW2_Inset` (`87975025527600`) | `256×256` | `(36, 36, 220, 220)` | `0.50` |
| `HeaderMetal` | `Header_GW2_Slate` (`94499022985014`) | `512×128` | `(64, 34, 448, 94)` | `0.45` |
| `SlotDefault` | `Slot_GW2_Slate` (`138942570073703`) | `256×256` | `(44, 44, 212, 212)` | `0.42` |
| `SlotActiveGlow` | `Slot_GW2_Gold` (`120826201382403`) | `256×256` | `(44, 44, 212, 212)` | `0.42` |
| `BtnGreen` / `Slate` / `Gold` / `Red` | `Btn_GW2_*` | `512×128` | `(54, 34, 458, 94)` | `0.40` |
| `WoodPlank` | `WoodPlank_GW2` (`108017387170249`) | `512×112` | `(56, 30, 456, 82)` | `0.45` |

---

## 5. Composants Normalisés

### 5.1 Boutons (6 Variantes Officielles)

| Variante | Usage strict | Surface & Lip (Thème A → Thème B) | Texte & Hauteur min (`800×360`) |
| :--- | :--- | :--- | :--- |
| **Primary Green** | **1 seule action principale par écran** (`LANCER VAGUE`, `GREFFER / FUSER`, `ACHETER`, `RÉCLAMER`, `RÉESSAYER`) | A: `#49C652` / lip `#247D2C` <br>B: `#47F0C8` / lip `#0A7E66` | `text.onGreen` *(ou blanc sur lip profond + stroke)* • **`≥ 44–48 px`** |
| **Gold Active** | Onglet actif, Auto-Vague ON, notification prête (`Bonus` / `Quêtes`), choix sélectionné | `#FFD859` / lip `#B87A14` | `#261606` (`12,68:1`) • **`≥ 44 px`** |
| **Slate Neutral** | Liste unifiée `☰ Menu`, onglets inactifs, filtres, actions secondaires | A: `#33495F` / lip `#121E2A` <br>B: `rgba(18,58,88,0.88)` / bord `#D9F7FF` | `text.primary` • **`≥ 44 px`** |
| **Danger Red** | `X` fermer, Pelle, recyclage graine, alerte / annulation destructive | `#D04448` / lip `#7D1E22` | `#F4F9FF` • **`≥ 44 px`** |
| **Disabled / Muted** | Action indisponible (`$ insuffisants`, vague en cours, prérequis) | `surface.muted` (opacité `0.62`), lip `2 px` | `text.muted` + **pilule raison courte** • **`≥ 44 px`** |
| **Compact Icon** | Tuiles gauche/droite HUD (`Labo`, `Shop`, `Bonus`, `Menu`), Outils, `🧩 Éclater`, `X` | `SlotDefault` / `BtnSlate` / `BtnRedClose` | `48×48 px` HUD / `44×44 px` modales (`36×36` mini contrôle header) |

### 5.2 Cartes (5 Variantes Officielles)

| Variante | Dimensions (`800×360` / `1280×720`) | Structure & Détails obligatoires |
| :--- | :---: | :--- |
| **Carte Plante** | Hotbar `58×68` / `74×84`<br>Boutique/Codex `132×168` / `156×196` | Portrait **≥ 56 %** de la surface ; pastille Élément haut-gauche ; gemme Rareté haut-droit ; nom court lisible ; bandeau Prix en bas (`TextTruncate = None`). |
| **Carte Hybride** | Idem + tag `🧬 HYBRIDE` | Double liseré turquoise-or (`#5FEBC3` / `#FFD859`), pastille coût `×0.65`, badge synergie active si `>= 2` espèces. |
| **Carte Mythique / Brainrot** | Idem + fond *Sunburst* | Fond radial discret (`Sunburst`), bordure bicolore prisme cyan/magenta `3.5 px`, double biseau brillant, libellé rareté explicite. |
| **Carte Verrouillée** | Idem | Voile sombre `rgba(10,18,28,0.72)`, portrait désaturé, cadenas `🔒` centré + **condition courte explicite** (`Rebirth 1`, `Vague 6`, `480 $`). |
| **Carte Mystère `???`** | Idem | Silhouette sombre `#0E1824` sur fond `inset`, bordure pointillée cyan/violet `#3AE8FF`, grand `???` `FredokaOne`, compteur de découverte (`3/6`). |

### 5.3 Badges & Pilules
- **Compteurs TopBar :** `BrainCash ($)` (or `#FFD859`), `Organes (⚙️)` (cyan `#3AE8FF`), `Vague` (onglet central `#FFD859` / `#F4F9FF`), `Herbes` (`💧 0/3 · 🌱 0/4 · 🧬 0/4 · 🎁 0/5`).
- **Pastilles Notification :** cercle `#FFD859` ou `#D04448` (`>= 18 px`) **strictement contenu à l'intérieur** du coin haut-droit du bouton parent (jamais suspendu à moitié dehors).
- **Badges Gènes (`Nv. 1–5`) :** barre de 5 segments ou pilule `Nv. 4` avec couleur + mot.

### 5.4 Jauges (4 Types Normalisés)
1. **Vie Jardin (`X/5`) :** gros cœur feuillu `Hud/Heart` + nombre géant `5/5` + barre segmentée 5 blocs (`#49C652` à `5–3`, `#FFA726` à `2`, `#D04448` pulsant doux à `1`).
2. **Barre Boss (`BossBarFrame`) :** ancrée sous la TopBar en combat Boss ; nom + badge mutation + barre magenta-rouge `#FF41D2`→`#D04448` + PV chiffrés sans troncature + marqueurs de phases.
3. **Cooldown de Carte :** voile vertical descendant `rgba(10, 16, 26, 0.74)` + barre de remplissage cyan `#3AE8FF` en bas + secondes centrées géantes `GothamBlack` (`4.2s`).
4. **Coup de Jus / Survoltage (`4.0 s`) :** jauge `0 → 100 %` (`#3AE8FF` → `#FFD859`). À `100 %`, bouton pulse `<= 1.26×` ; pendant les `4.0 s` actives, compte à rebours géant + tag `×2.2 CAD • ×1.5 DMG`.

---

## 6. Les 6 Raretés & 5 Éléments — 100 % Redondants (Jamais Couleur Seule)

### 6.1 Matrice des 6 Raretés (+ `Hybride`)

| Rareté | Couleur bordure/gemme | Couleur texte *(WCAG ≥ 4,5:1)* | Style de bordure | Forme géométrique | Libellé textuel |
| :--- | :---: | :---: | :--- | :---: | :--- |
| **Commun** | `#A5AFC3` | `#C6D0E0` *(7,21:1)* | Trait simple `2 px` | **Cercle** `●` | `COMMUN` |
| **Rare** | `#46A0FF` | `#6BB8FF` *(5,86:1)* | Double filet `2.5 px` | **Losange** `◆` | `RARE` |
| **Épique** | `#B255FF` | `#CA85FF` *(6,29:1)* | Biseauté `3 px` | **Hexagone** `⬢` | `ÉPIQUE` |
| **Légendaire** | `#FFC32D` | `#FFD859` *(9,92:1)* | Double filet or `3 px` | **Étoile 4 branches** `✦` | `LÉGENDAIRE` |
| **Mythique** | `#3AE8FF` + `#FF41D2` | `#3AE8FF` *(10,73:1)* | Prisme bicolore `3.5 px` | **Gemme octogonale** `◈` | `MYTHIQUE` |
| **Brainrot** | `#FF41D2` + `#3AE8FF` | `#FF78E2` *(6,84:1)* | Crantée néon `3.5 px` | **Éclair** `⚡` | `BRAINROT` |
| **Hybride** *(transverse)* | `#5FEBC3` + `#FFD859` | `#5FEBC3` *(10,72:1)* | Double hélice `3 px` | **Double hélice** `🧬` | `HYBRIDE` |

### 6.2 Matrice des 5 Éléments

| Élément | Couleur badge | Couleur texte *(WCAG)* | Forme pastille | Icône PNG NB3 / `UIThemeAssets` | Libellé |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **Neutre** | `#96AEBA` | `#C2D6EA` *(9,02:1)* | Cercle sobre `●` | Feuille / Graine neutre | `NEUTRE` |
| **Feu** | `#F8882C` | `#FFA04D` *(6,47:1)* | Écu flamme | `Elements/Feu` (`120824582627872`) 🔥 | `FEU` |
| **Gel** | `#60E0FF` | `#7CE6FF` *(10,30:1)* | Hexagone cristal | `Elements/Gel` (`113893994579551`) ❄️ | `GEL` |
| **Acide** | `#91F24A` | `#A5F768` *(11,36:1)* | Goutte / fiole | `Elements/Acide` (`75091816277035`) 🧪 | `ACIDE` |
| **Brainrot** | `#B858FF` / `#FF41D2` | `#C67BFF` *(5,81:1)* | Vortex cranté | `Elements/Brainrot` (`74062454772061`) 🌀 | `BRAINROT` |

---

## 7. Les 7 États UI Documentés

| État | Surface & Opacité | Bordure & Échelle / Décalage | Icône / Voile / Texte | Accessibilité (`Selectable` & Daltonisme) |
| :--- | :--- | :--- | :--- | :--- |
| **1. `normal`** | `surface.card`, opacité `1.0` | `border.inner` `2.5 px`, `scale 1.0`, `Y = 0` | Portrait + prix/nom nets | `Selectable = true`, contraste ≥ 4,5:1 |
| **2. `sélectionné`** | `accent.active` / halo or, opacité `1.0` | `border.active` `#FFD859` `3.5 px`, `scale 1.05`, **`Y = -8 px`** Hotbar | Badge `✓` ou double contour or + surélévation | Jamais couleur seule (surélévation + bordure épaisse + `✓`) |
| **3. `désactivé`** | `surface.muted`, opacité `0.58–0.62` | `border.ink`, lip réduit `2 px`, `scale 1.0` | **Pilule raison courte** (`Manque 40 $`, `En vague`) | `Selectable = false` ou feedback sonore `UI_Locked` + raison textuelle |
| **4. `cooldown`** | `surface.inset`, opacité `0.85` | `accent.bio` `#3AE8FF` `2.5 px` | **Voile sombre 74 %** descendant + barre cyan + **secondes géantes** (`3.5s`) | Chiffres `TextTruncate = None` + `UIStroke 2 px` |
| **5. `verrouillé`** | `surface.inset` + voile `0.72` | `border.outerShadow`, saturation réduite | Cadenas **`🔒`** centré + **condition courte** (`Rebirth 1` / `480 $` / `Vague 6`) | Condition toujours lisible sans ouvrir un sous-menu |
| **6. `alerte`** | `accent.danger` / liseré `#D04448`, opacité `1.0` | `text.danger` `3 px`, `scale 1.03` *(pulse doux ≤ 1.12×)* | Icône `⚠️` / crâne + mot (`Vie 1/5`, `Boss`, `Mutation`) | Pas de flash stroboscopique ; coupé en mode `Léger` |
| **7. `récompense`** | `accent.active` + `sunburstTint`, opacité `1.0` | `#FFD859` + `#49C652`, `scale 1.04`, `Y = -2 px` | Icône `🎁` / étoiles + pastille `+1` / `PRÊT` | Pulse badge **strictement `≤ 1.26×`** |

---

## 8. Animations UI & Conformité Charte Juice (Niveau 4)

| Preset | Usage | `TweenInfo` Roblox | CSS Maquettes | Plafond Charte (`CHARTE_JUICE_VFX_ANIMATIONS.md`) |
| :--- | :--- | :--- | :--- | :--- |
| **`pop`** | Ouverture modale, popup récompense, chiffre pop | `TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)` | `0.22s cubic-bezier(0.34, 1.56, 0.64, 1)` (`scale 0.82 → 1`) | **`0` `ParticleEmitter` dans `ViewportFrame`** ; pas de flash blanc pur `(1,1,1)` |
| **`slide`** | `MenuDrawer`, `WavePreviewCard`, `PlantInspectCard` | `TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` | `0.20s cubic-bezier(0.25, 1, 0.5, 1)` (`translateX 24px → 0`) | Ne bloque jamais la pelouse centrale ni `JumpButton` |
| **`bounce`** | Sélection carte (`-8 px`), arrivée orbe HUD, clic | `TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)` | `0.16s cubic-bezier(0.34, 1.56, 0.64, 1)` | **Pulse badge HUD `<= 1.26×`** (`hudBadgePulseScale = 1.26`, jamais `1.42×`) |
| **`retour au calme`** | Fermeture, fin d'action, reset `< 0.4 s` | `TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` | `0.14s ease-out` → `scale(1) rotate(0) flash(0)` | Retour strict au repos garanti par `Trove` ; zéro effet collé à l'écran |

- **Accessibilité & Mode `Léger` (`SettingsUI`) :** si `vfxQuality == "Leger"` ou option *Réduction des mouvements* active : `0` secousse caméra, `bossVignettePeakAlpha <= 0.14` (`Transparency >= 0.86`), suppression des boucles de pulsation décoratives.

---

## 9. Catalogue des Sons UI Recommandés (Sans Intégration)

Tous les sons passent par `AudioManager.luau` (`AudioPlayer`/`Wire`, bus `UI` ou `SFX`, pool `8` voix 2D, respect du mute et du curseur `Volume UI`).

| Cue recommandé | Statut | Mapping `AudioConfig.luau` actuel | `AssetId` / Fallback | Déclencheur exact |
| :--- | :---: | :--- | :--- | :--- |
| **`UI_Click`** | ✅ Existant | `UI_Click` | `rbxassetid://89896672375569` | Clic bouton standard, filtre, toggle |
| **`UI_Tab`** | ✅ Existant | `UI_Tab` | `rbxassetid://138104035028198` | Changement d'onglet Labo / Shop / Codex / Paramètres |
| **`UI_Open`** | 🆕 Recommandé | Fallback `Lab_Open` | `rbxassetid://103938840474921` | Ouverture d'une modale ou du `MenuDrawer` |
| **`UI_Close`** | 🆕 Recommandé | Fallback `UI_Tab` *(pitch `0.86`)* | `rbxassetid://138104035028198` | Fermeture via `X` ou tap extérieur |
| **`UI_SelectCard`** | 🆕 Recommandé | Fallback `Lab_SelectOrgan` | `rbxassetid://138104035028198` | Sélection carte Hotbar / Boutique / Slot organe |
| **`UI_Locked`** | 🆕 Recommandé | Fallback `UI_Error` | `rbxassetid://88329698686819` | Tap sur carte verrouillée, fonds insuffisants, cooldown |
| **`UI_GraftReady`** | 🆕 Recommandé | Fallback `Lab_GraftSuccess` / `Lab_HybridBirth` | `rbxassetid://73779967088414` | Greffe prête / validée, naissance hybride |
| **`UI_RewardPop`** | 🆕 Recommandé | Fallback `UI_Reward` / `UI_CapsuleRare` | `rbxassetid://82270513113226` | Apparition popup récompense, capsule rare, coffre Boss |
| **`UI_OrbLand`** | 🆕 Recommandé | Fallback `Orb_Collect` *(pitch combo `+0.035`, max `1.38`)* | `rbxassetid://83131559203145` | Impact orbe `$` / `⚙️` sur le badge TopBar (`<= 1.26×`) |
| **`UI_AlertDanger`** | 🆕 Recommandé | Fallback `Boss_Arrival` / `House_Hit` | `rbxassetid://85067946728473` | Vie Jardin `<= 2`, arrivée Boss, Game Over |

*Cues existants complémentaires déjà disponibles dans `AudioConfig.luau` :* `UI_Buy`, `UI_Sell`, `UI_QuestDone`, `Lab_Explode`, `Lab_OldOrganOut`, `Lab_NewOrganIn`, `Lab_Reassemble`, `Lab_Error`, `Organ_Collect`, `Wave_Start`, `Wave_Cleared`, `Rebirth_Fanfare`.

---

## 10. Guide Rapide d'Usage pour les Maquettes M3/M4 & Futur Portage Luau

### 10.1 Maquettes HTML/CSS (M3 & M4)
Injecter les tokens de `tokens.json` en variables CSS sur `:root` (Thème A) et `[data-theme="frutiger_aero"]` (Thème B) :
```css
:root {
  --surface-primary: #1E3044;
  --surface-inset: #14202E;
  --surface-card: #24384E;
  --border-outer: #A9BDC4;
  --border-active: #FFD859;
  --accent-cta: #49C652;
  --accent-cta-deep: #247D2C;
  --text-primary: #F4F9FF;
  --text-on-gold: #261606;
}
[data-theme="frutiger_aero"] {
  --surface-primary: rgba(14, 43, 66, 0.86);
  --surface-inset: rgba(9, 28, 44, 0.90);
  --surface-card: rgba(16, 52, 80, 0.86);
  --border-outer: #D9F7FF;
  --accent-cta: #47F0C8;
  --accent-cta-deep: #0A7E66;
  --text-primary: #F4FBFF;
}
```
### 10.2 Futur Portage Luau (M6 — Non Appliqué)
- Ajouter un sélecteur `UIThemeAssets.ActiveTheme = "gw2_brainrot_premium" | "frutiger_aero"` exposant les mêmes clés que `GW2_COLORS` + les 9-slice `PanelFrutigerAero` / `BtnFrutigerAero` dans `UIThemeAssets.Frames`.
- `UISkinHelper.RefreshAll()` réappliquera à chaud la palette active sans recréer aucun élément de jeu.
