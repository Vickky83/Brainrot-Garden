# Dossier Écran 02 — `02_barre_plantes` (Barre de Plantes / Hotbar & Outils)

> **Périmètre :** Focus gros plan sur la barre de plantes (`TournesolSkibidi`, `PistoSigma`, `NoixGigaChad`, `MentheChill`, `CactusTungTung`, Hybride `×0.65`, `BombaBrainrot`, `DragonfruitOmega`), prix nets, cooldown (voile sombre + décompte secondes `4.2s` + barre cyan), rareté 100 % redondante, élément 100 % redondant, sélection (`-8 px` + or + `✓` + pancarte `SeedInfoCard` sans troncature), `HotbarFilterBar` (`Tout`, `Graines`, `Hybrides`, `Outils`) et 4 outils épinglés (`Arrosoir`, `Engrais`, `Stats`, `Pelle`).  
> **Maquettes rendues :**
> - Candidate A (*GW2 Brainrot Premium Fidèle*) : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candA_desktop_1280x720.png)
> - Candidate B (*Brainrot Pop / Frutiger Aero Assumée*) : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle & Dégagement du Centre

| Priorité | Élément | Rôle dans la lecture | Ancrage |
| :-: | :--- | :--- | :--- |
| **P1** | **Carte sélectionnée (`Cactus TungTung 160 $`) + `SeedInfoCard`** | Identifie instantanément l'unité prête à poser | Carte surélevée `-8 px` + bordure or `3 px` + badge `✓` ; pancarte bois / plaque aqua juste au-dessus. |
| **P2** | **Dock des 8 cartes (`50 $` → `460 $`)** | Sélection rapide et lecture des états (`Cooldown`, `Hybride`, `Désactivé`, `Verrouillé`) | Strictement borné dans **`x: 162..670` (`max-width: 508 px`)** sur `800×360` : **`0 px` dans `DynamicThumbstick` (`0..156`) et `JumpButton` (`676..800`)**. |
| **P3** | **`HotbarFilterBar` + 4 Outils épinglés** | Filtrage (`Tout / Graines / Hybrides / Outils`) et entretien (`Arrosoir`, `Engrais`, `Stats`, `Pelle`) | Rangée dédiée dans `x: 162..670`, cibles **`>= 44 px`** de hauteur tactile sur `800×360` et `1280×720`. |
| **P4** | **Mini TopBar (`255 $`, `4 ⚙️`)** | Rappel du budget pour expliquer l'état désactivé `-45 $` sur `Bomba Brainrot` (`300 $`) | Bande haute compacte (`42 px` mobile / `56 px` desktop). |

- **Pelouse dégagée :** les 3 rangées supérieures de la grille `5×9` restent libres pour viser la tuile de pose cible (surbrillance pointillée or).

---

## 2. Identité Graphique & Composants (Candidate A vs Candidate B)

| Composant | Candidate A — *GW2 Brainrot Premium* | Candidate B — *Brainrot Pop / Frutiger Aero* |
| :--- | :--- | :--- |
| **Dock & Cartes** | Plaque acier-menthe `#A9BDC4` + ardoise `#263B52 → #162332`, brin `Deco_LeafSprig_GW2`. | Plaque verre aquatique `rgba(14,43,66,0.88)` + double bordure `#D9F7FF`, reflets *Aqua Gloss* et bulles `Deco_Frutiger_Bubbles`. |
| **`SeedInfoCard`** | **Pancarte bois chaud `WoodPlank`** (`#CC945C → #9E6A38`), texte sombre `#2A1608` (`5,21:1`), tags pilules sombres. | **Plaque verre aqua sombre `#0E2B42/92%`** bordée de cyan `#00B8FF` et blanc `#D9F7FF` (zéro grand fond blanc). |
| **Raretés 100 % Redondantes** | Couleur + style de bordure (`trait`, `double`, `biseau`, `or`, `neon`) + gemme NB3 `Badge_Rarity_*` + mot (`● COMMUN`, `◆ RARE`, `⬢ ÉPIQUE`, `✦ LÉGEND.`, `⚡ BRAIN.`, `🧬 HYBRIDE`). | Même redondance exacte sur chaque carte ; badge `HYBRIDE` en turquoise néon `#47F0C8` + tag `×.65`. |
| **Éléments 100 % Redondants** | Pastille haut-gauche : icône NB3 (`Icon_Elem_*`) + cercle/contour teinté + mot (`●`, `GEL`, `FEU`, `🌀`). | Identique avec pilules arrondies haute lisibilité sur fond sombre `#071B2C`. |
| **Typographies (`800×360` / `1280×720`)** | Prix `11 / 15 px` `GothamBlack` (`None`), Cooldown `16 / 24 px`, Raretés/Tags `10 / 12 px`, Titre pancarte `13 / 18 px` `FredokaOne`. | Identique. |

---

## 3. Les 7 États UI Documentés

| État | Exemple visible sur `02_barre_plantes` |
| :--- | :--- |
| **1. `normal`** | `Tournesol Skibidi 50 $`, `Pisto-Sigma 80 $`, `Noix GigaChad 75 $`, `Hybride 52 $ ×0.65`. |
| **2. `sélectionné`** | `Cactus TungTung 160 $` : **`translateY(-8 px)`**, bordure or `#FFD859`, pastille `✓`, bandeau prix or, pancarte `SeedInfoCard` active. |
| **3. `désactivé`** | `Bomba Brainrot 300 $` (avec budget `255 $`) : portrait désaturé (`saturate 0.45`) + pilule rouge centrée **`-45 $`**. |
| **4. `cooldown`** | `Menthe Chill 90 $` : voile sombre `78 %`, chiffre géant cyan **`4.2s`**, label `RECHARGE`, barre de progression cyan dessous. |
| **5. `verrouillé`** | `Dragonfruit Oméga 460 $` : portrait désaturé assombri, cadenas `Icon_Lock_Padlock.png` centré + badge **`Rebirth 1`**. |
| **6. `alerte`** | Outil **`Pelle`** teinté rouge danger (`#c23d42`) pour éviter tout arrachage accidentel. |
| **7. `récompense`** | Carte `Hybride` à liseré double turquoise-or + badge **`×.65`** (économie `-35 %` BrainCash). |

---

## 4. Animations UI Recommandées (Charte Juice Niveau 4 — Sans Intégration)

- **`bounce` (`0.16 s`, `Back Out`) :** élévation **`-8 px`** de la carte sélectionnée (`scale 1.0 → 1.05`) et rebond léger du filtre actif dans `HotbarFilterBar`.
- **`pop` (`0.22 s`, `Back Out`) :** apparition de `SeedInfoCard` au-dessus de la carte sélectionnée (`scale 0.85 → 1.0`, `0` particule).
- **`slide` (`0.20 s`, `Quad Out`) :** défilement fluide du voile `cooldown` de haut en bas jusqu'à `0.0s`, suivi d'un flash cyan doux (`opacity <= 0.35`, jamais blanc pur) à la disponibilité.
- **`retour au calme` (`0.14 s`, `Quad Out`) :** redescente de la carte précédente à `Y = 0, scale = 1.0`.

---

## 5. Sons UI Recommandés (Sans Intégration — `AudioConfig`)

- Sélection carte plante → **`UI_SelectCard`** (`Lab_SelectOrgan` `138104035028198`).
- Changement de filtre `HotbarFilterBar` → **`UI_Tab`** (`138104035028198`).
- Tap sur carte en `cooldown`, `-45 $` ou `Rebirth 1` → **`UI_Locked`** (`UI_Error` `88329698686819`).
- Pose réussie / utilisation `Arrosoir`, `Engrais`, `Pelle` → **`UI_Click`** / **`UI_Sell`** (remboursement Pelle `50 %`).

---

## 6. Inventaire des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/`) | Taille Source | `800×360` | `1280×720` | Usage / Variante |
| :--- | :---: | :---: | :---: | :--- |
| `portraits/plants/Portrait_{TournesolSkibidi,PistoSigma,NoixGigaChad,MentheChill,CactusTungTung,PimentTurbo,BombaBrainrot,DragonfruitOmega}.png` | `256×256` | `38×38` | `62×62` | Portraits des 8 cartes Hotbar |
| `cards_badges/Badge_Rarity_{Commun,Rare,Epique,Legendaire,Brainrot}.png` | `256×256` | `14×14` | `18×18` | Gemmes redondantes de rareté |
| `cards_badges/Icon_Elem_{Neutre,Gel,Feu,Brainrot}.png` | `256×256` | `12×12` | `16×16` | Pastilles d'éléments redondantes |
| `icons/Icon_{BrainCash,OrganParts,OrbeSolaire,Hud_Quetes_Codex,Lock_Padlock}.png` | `256×256` | `18–24 px` | `24–34 px` | Budget, Engrais, Stats, Verrou `Rebirth 1` |
| `icons/Icon_Tool_{Arrosoir,Pelle}.png` | `256×256` | `18×18` | `24×24` | Outils épinglés `Arrosoir` & `Pelle` |
| `frames/Deco_LeafSprig_GW2.png` | `256×256` | `24×24` | `26×26` | Décor coin dock **(Cand A)** |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` & `Bg_Frutiger_CausticWater.png` | `256×256` / `512×512` | `26–32 px` | `32–36 px` | Bulles + caustiques ciel **(Cand B)** |

---

## 7. Références *Garden Warfare* Transposées (Sans Copie)

- **`bfn/03-hud-capacites.jpg` :** Cooldown à voile sombre + chiffre géant centré (`4.2s`) impossible à confondre avec le prix.
- **`gw2/06-boutique-stickers.jpg` :** Redondance stricte des raretés (géométrie de bordure + gemme + mot) et jamais par couleur seule.
- **`bfn/07-selection-personnage-plante.jpg` & `bfn/08-selection-personnage-citron.jpg` :** Carte active encadrée d'or et détachée du rang (`-8 px`), et filtre actif souligné/doré (`Tout (8)`).
- **`gw1/10-menu-principal.jpg` & `gw2/12-menu-options-hub.webp` :** Pancarte bois chaleureuse pour `SeedInfoCard` (Cand A), remplacée en Cand B par la plaque verre sombre aqua à bordure spéculaire.
