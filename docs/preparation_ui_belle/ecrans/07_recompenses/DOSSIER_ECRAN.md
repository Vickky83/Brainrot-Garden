# Dossier Écran 07 — `07_recompenses` (*Récompenses & Rétention*)

> **Jalon :** M4 (Concurrence d'Agents : **Candidate A** *GW2 Brainrot Premium Fidèle* vs **Candidate B** *Brainrot Pop / Frutiger Aero Assumée*)  
> **Maquettes rendues & inspectées :**
> - `maquettes/candA.html` → [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candA_desktop_1280x720.png)
> - `maquettes/candB.html` → [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle (`P1 → P4`) & Respect Charte Juice Niveau 4

| Priorité | Zone / Élément | Rôle dans la lecture | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :-: | :--- | :--- | :--- | :--- |
| **P1** | **Scène Coffre Boss (1 parmi 3) & Capsule Rare** | Révélation théâtrale sur `Deco_Sunburst_GW2.png` : `Bomba Brainrot` (Légendaire), `Dragonfruit Oméga` (Brainrot sélectionnée), `Lotus Cristal` (Épique). | Cartes sombres teintées par rareté, ruban or `✓ SÉLECTIONNÉE`, `Capsule Rare +1`. | Cartes verre `#103450/88%`, ruban aqua `#47F0C8` `✓ CHOISIE`, halo néon. |
| **P2** | **Trajectoires d'orbes vers TopBar** | Pilules d'envol (`Envol vers HUD ↗`, `↖ Orbes aimantées`) au-dessus du panneau vers `CashBadge` (`+180 $`) & `OrganPartsBadge` (`+2`), sans couper les bordures. | Badges TopBar ardoise/or/cyan (`425 $`, `5 ⚙️`) + pilules d'envol au-dessus du cadre. | Pilules TopBar verre dépoli + arcs cyan/or. |
| **P3** | **Popups courts de gain + Skip 1 tap** | Feedback immédiat : `+180 $ BrainCash`, `+2 ⚙️ OrganParts`, `Coup de Jus 100 % PRÊT` + pilule `👆 1 Tap pour passer`. | Lignes `#24384E` contrastées + CTA vert `✓ RÉCLAMER LA RÉCOMPENSE`. | Lignes verre aqua + gélule `AquaPill` `✓ RÉCLAMER LA RÉCOMPENSE`. |
| **P4** | **Aperçu Bonus 7 jours & Hors-Ligne** | Rappel compact : `Jour 5/7 (+150 $ Prêt · J7 Mythique)` et `Hors-Ligne 4h 20m / 8h (+240 $ · +1 ⚙️)`. | Mini-cartes ardoise + barres d'étapes 7j/8h. | Mini-cartes verre + barres cyan/or. |

---

## 2. Identité Graphique, Typographies, Raretés & Éléments

- **Zéro fond blanc `#FFFFFF` :** la scène de révélation utilise un dégradé radial sombre (`#223B54 → #111C28` en A ; `#00B8FF/22% → #091C2C` en B) afin que `Deco_Sunburst_GW2.png` et les portraits saturés ressortent sans fatigue visuelle.
- **Tailles typographiques (v2 réparée) :**
  - Titre header : `13.5 px` (`800×360`) / `18 px` (`1280×720`).
  - Noms de plantes sur cartes : `11 px` (`800×360`) / `15 px` (`1280×720`).
  - Plancher absolu mobile `800×360` : **`>= 10.5 px`** (`0` nœud `< 10 px`).
  - Portraits des 3 cartes : **`78×78 px`** (`800×360`) et **`168×168 px`** (`1280×720`).
  - Cibles tactiles `Btn_GW2_Close`, `1 Tap : Passer` et `✓ RÉCLAMER LA RÉCOMPENSE` : **`>= 44 px`** (`44×44 px` et `44–46 px` H).
- **Redondance 100 % des 3 cartes affichées :**
  - `Bomba Brainrot` : `✦ LÉGENDAIRE` (`#FFC32D` + double filet or + étoile 4 branches + `Badge_Rarity_Legendaire.png`) + élément `Feu` (`Icon_Elem_Feu.png`).
  - `Dragonfruit Oméga` : `⚡ BRAINROT` (`#FF41D2` + bordure double néon + éclair + `Badge_Rarity_Brainrot.png`) + élément `Brainrot` (`Icon_Elem_Brainrot.png`).
  - `Lotus Cristal` : `⬢ ÉPIQUE` (`#B255FF` + bordure biseautée + hexagone + `Badge_Rarity_Epique.png`) + élément `Gel` (`Icon_Elem_Gel.png`).

---

## 3. Les 7 États UI Documentés (A & B)

| État | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :--- | :--- | :--- |
| **1. `normal`** | Cartes non sélectionnées du coffre (`Bomba`, `Lotus`) avec bordure de rareté nette. | Cartes verre `#103450/88%` avec reflet gloss supérieur. |
| **2. `sélectionné`** | Carte `Dragonfruit Oméga` avec double liseré cyan/magenta + ruban or `✓ SÉLECTIONNÉE`. | Liseré `#47F0C8` + `#FF5EE0` et ruban aqua `✓ CHOISIE`. |
| **3. `désactivé`** | Bouton `Réclamer` tant qu'aucune carte n'est choisie : `surface.muted` (`0.62`) + `"Choisis 1 carte"`. | Gélule grisée translucide avec texte `#9ACDE6` + raison. |
| **4. `cooldown`** | Protection anti-double-clic `ClaimBossChest` + timer reset UTC sur l'aperçu 7 jours. | Idem avec léger voile cyan sur le bouton réclamer. |
| **5. `verrouillé`** | Jours `J6`–`J7` futurs du calendrier marqués avec cadenas `Icon_Lock_Padlock.png` jusqu'au jour requis. | Idem sur tuiles sombres `rgba(9,28,44,0.90)`. |
| **6. `alerte`** | Badge `Hors-Ligne 8h/8h PLEIN` ambre si plafond atteint pour inciter à récolter. | Badge ambre-or `#FFD859` sur la carte Hors-Ligne. |
| **7. `récompense`** | Tuile `Jour 5/7` bordée or `#FFD859` + fond *sunburst* sur révélation + badge TopBar `≤ 1.26×`. | Tuile or + halo `#47F0C8` + badge TopBar `≤ 1.26×`. |

---

## 4. Animations UI & Sons Recommandés (Sans Intégration)

### Animations UI (`CHARTE_JUICE_VFX_ANIMATIONS.md`)
- **`pop` (`0.22 s`, `Back.Out`) :** apparition du coffre / Capsule Rare + cartes (`0 → 1`) ; **`0` `ParticleEmitter` dans `ViewportFrame`**.
- **`slide` (`0.20 s`, `Quad.Out`) :** entrée en cascade (`+0.05 s`) des 3 popups de gains (`+180 $`, `+2 ⚙️`, `Coup de Jus`).
- **`bounce` (`0.16 s`, `Back.Out`) :** trajectoire d'orbes en arc `2.20 st` vers la TopBar, déclenchant un pulse unifié **`<= 1.26×`** (`hudBadgePulseScale = 1.26`, jamais `1.42×`) et uniquement pour `isOwner == true`.
- **`retour au calme` (`0.14 s`, `Quad.Out`) :** skip instantané en 1 tap ou après `Réclamer`, remise à `scale = 1.0`.

### Sons UI recommandés
- **Ouverture Capsule Rare / Coffre Boss :** `UI_RewardPop` (`UI_CapsuleRare` / `UI_Reward` `rbxassetid://82270513113226`).
- **Sélection d'une des 3 cartes :** `UI_SelectCard` (fallback `Lab_SelectOrgan`).
- **Impact orbe `$` / `⚙️` sur TopBar :** `UI_OrbLand` (`Orb_Collect` `rbxassetid://83131559203145`, combo pitch `+0.035`, max `1.38` ; `Organ_Collect` pour `⚙️`).
- **Skip / Fermeture :** `UI_Click` / `UI_Close`.

---

## 5. Inventaire Complet des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/...`) | Source | Affichage `800×360` | Affichage `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `frames/Deco_Sunburst_GW2.png` | `512×512` | `260×260 px` | `420×420 px` | Fond rayonnant de révélation (**A & B**) |
| `frames/Deco_LeafSprig_GW2.png` | `256×256` | `26×26 px` | `40×40 px` | Feuilles coin panneau (**Cand A**) |
| `frames/Btn_GW2_Close.png` | `160×160` | `44×44 px` | `44×44 px` | Bouton fermer (**Cand A**) |
| `icons/Icon_CapsuleRare.png` | `256×256` | `19×19 px` | `26×26 px` | Header & pilule Capsule Rare (**A & B**) |
| `icons/Icon_BrainCash.png` | `256×256` | `14×14 px` | `20×20 px` | TopBar & popup `+180 $` (**A & B**) |
| `icons/Icon_OrganParts.png` | `256×256` | `14–22 px` | `20–22 px` | TopBar, popup `+2 ⚙️` & orbe volant (**A & B**) |
| `icons/Icon_OrbeSolaire.png` | `256×256` | `14–22 px` | `18–22 px` | Orbe volant, légende & Hors-Ligne (**A & B**) |
| `icons/Icon_CoupDeJus.png` | `256×256` | `14×14 px` | `20×20 px` | Popup `Coup de Jus 100 % PRÊT` (**A & B**) |
| `icons/Icon_Hud_Bonus.png` | `256×256` | `12×12 px` | `15×15 px` | Carte `Jour 5/7` (**A & B**) |
| `icons/Icon_Vague.png` | `256×256` | `14×14 px` | `19×19 px` | Badge `VAGUE 10 TERMINÉE` (**A & B**) |
| `portraits/plants/Portrait_BombaBrainrot.png` | `256×256` | `78×78 px` | `168×168 px` | Carte #1 Coffre Boss (**A & B**) |
| `portraits/plants/Portrait_DragonfruitOmega.png` | `256×256` | `78×78 px` | `168×168 px` | Carte #2 sélectionnée (**A & B**) |
| `portraits/plants/Portrait_LotusCristal.png` | `256×256` | `78×78 px` | `168×168 px` | Carte #3 Coffre Boss (**A & B**) |
| `cards_badges/Badge_Rarity_{Legendaire,Brainrot,Epique}.png` | `256×256` | `15×15 px` | `22×22 px` | Gemmes raretés sur les 3 cartes (**A & B**) |
| `cards_badges/Icon_Elem_{Feu,Brainrot,Gel}.png` | `256×256` | `11×11 px` | `14×14 px` | Pastilles éléments (**A & B**) |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | `512×512` | Fond plein | Fond plein | Fond caustique (**Cand B**) |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` | `256×256` | `40×40 px` | `64×64 px` | Bulles coin haut-gauche (**Cand B**) |

---

## 6. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/09-boutique-cartes.jpg` & `gw2/08-recompense-sticker.webp` :** présentation centrée de la carte mise en avant avec bordure de rareté épaisse, portrait dominant et plateau sombre aéré.
- **`gw2/06-boutique-stickers.jpg` :** barre supérieure alignant toutes les monnaies (`BrainCash`, `OrganParts`, `Vague`) et codage géométrique des raretés.
- **`bfn/05-reward-o-tron.webp` :** théâtralité joyeuse de la capsule et récompenses courtes non bloquantes.
