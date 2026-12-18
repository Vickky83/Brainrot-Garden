# Dossier Écran 03 — `03_boutique` (Boutique Complète — 21 Plantes, Stock Tournant & Permanent)

> **Périmètre :** Boutique Master-Detail pour `800×360` & `1280×720` : `2` onglets (`Stock Tournant (02:14)` / `Permanent (21/21)`), compteur `21/21`, recherche texte, filtres (`Rôle`, `Élément`, `Rareté`, `Thème`), tri (`Prix ↑`), Vitrine Mythique or + *sunburst*, cartes `TournesolSkibidi` → `DragonfruitOmega` avec verrouillages explicites (`Icon_Lock_Padlock` + `"🔒 Rebirth 1"`), et bouton CTA `ACHETER • 480 $` encastré strictement dans le panneau détail (jamais poussé hors écran).  
> **Maquettes rendues :**
> - Candidate A (*GW2 Brainrot Premium Fidèle*) : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candA_desktop_1280x720.png)
> - Candidate B (*Brainrot Pop / Frutiger Aero Assumée*) : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle & Ergonomie `800×360`

| Priorité | Zone | Rôle | Justification `800×360` |
| :-: | :--- | :--- | :--- |
| **P1** | **En-tête unifié (`BOUTIQUE`, `2` onglets, `1 480 $`, `4 ⚙️`, `X`)** | Navigation d'onglets & ressources visibles | Aligné sur 1 ligne, `Btn_GW2_Close` **`44×44 px`** encastré (`>= 10 px` de marge), solde `1 480 $` cohérent. |
| **P2** | **Panneau Détail Droite + CTA `ACHETER • 480 $`** | Fiche de l'offre sélectionnée & achat immédiat | Largeur fixe (`224 px` mobile / `312 px` desktop), CTA `44–52 px` **toujours visible sans scroll**. |
| **P3** | **Grille Catalogue (`6` cartes en `3×2` mobile / `12` en `4×3` desktop + `21/21`)** | Parcours des espèces et repérage de la Vitrine *Sunburst* | Remplace le carrousel lent par une grille lisible ; compteur `21 / 21 Plantes` et pagination `◀ Page 1/4 ▶`. |
| **P4** | **Barre Recherche + Filtres + Tri** | Affinage rapide par rôle, élément, rareté ou thème | Pilules compactes sans troncature ni débordement. |

- **Dégagement & Modale :** modale centrée à `86 % × 84 %` (`688×304 px` sur `800×360`), laissant le jardin assombri respirer sur le pourtour.

---

## 2. Identité Graphique & Composants (Candidate A vs Candidate B)

| Critère | Candidate A — *GW2 Brainrot Premium* | Candidate B — *Brainrot Pop / Frutiger Aero* |
| :--- | :--- | :--- |
| **Modale & Cuves** | Acier-menthe `#A9BDC4` + ardoise marine `#263B52 → #162332`, cuve `inset` `#14202E`, `Deco_LeafSprig_GW2`. | Verre dépoli aquatique `rgba(14,43,66,0.88)` + `blur(12px)`, double bordure spéculaire `#D9F7FF`, bulles `Deco_Frutiger_Bubbles` et caustiques en fond. |
| **Vitrine Mythique / Promo** | Carte `Bomba Brainrot` (`1 320 $`) sur **fond radial or + `Deco_Sunburst_GW2`**, sous-titre complet `ZONE • 1 650 $` sans troncature, pastille `-20%` (`#121E2A` sur `#FFD859`, `>= 10:1`) entre élément et **`Badge_Rarity_Mythique.png` 100 % visible**. | Même mise en scène *sunburst* sur fond océan profond + pilule promo magenta `#FF5EE0`. |
| **Boutons & Fermeture** | CTA Vert Jardin `#49C652` / lip `#247D2C`, `Btn_GW2_Close.png` encastré. | CTA AquaPill `#47F0C8` / lip `#0A7E66`, `X` gélule rouge brillant encastré. |
| **Raretés & Éléments Redondants** | Chaque carte affiche : icône Élément + gemme Rareté (`Badge_Rarity_*`) + bordure dédiée + mot (`● COMMUN`, `◆ RARE`, `⬢ ÉPIQUE`, `✦ LÉGEND.`, `⚡ BRAIN.`). | Identique avec ratio WCAG ≥ 10:1 sur fond `#071B2C`. |

---

## 3. Les 7 États UI Documentés

| État | Application sur `03_boutique` |
| :--- | :--- |
| **1. `normal`** | `Menthe Chill 260 $`, `Piment Turbo 400 $`, `Champi Acide 950 $`, `Ananas Bass 1 950 $`, `Lotus Cristal 2 400 $`. |
| **2. `sélectionné`** | `Cactus TungTung 480 $` : bordure or `#FFD859` brillante + fiche détail complète chargée à droite + CTA vert/aqua actif. |
| **3. `désactivé`** | `Rafflesia Toxique 3 600 $` (avec budget `1 240 $`) : portrait désaturé et prix teinté rouge doux `#FF8C90` ; si sélectionnée, le CTA affiche `Manque 2 360 $`. |
| **4. `cooldown`** | Compte à rebours dynamique de rotation du `Stock Tournant (02:14)` sur l'onglet dédié (cycle `180 s`). |
| **5. `verrouillé`** | `Dragonfruit Oméga 4 800 $` : portrait assombri, cadenas `Icon_Lock_Padlock.png` centré + badge **`🔒 Rebirth 1`**. |
| **6. `alerte`** | Badge promo urgent `VITRINE -20%` sur la carte mise en avant + avertissement solde insuffisant sur `3 600 $`. |
| **7. `récompense`** | Cartes déjà acquises (`Tournesol Skibidi`, `Pisto-Sigma`) affichées avec **`Possédée ✓`** vert émeraude ; Vitrine *Sunburst* dorée. |

---

## 4. Animations UI Recommandées (Charte Juice Niveau 4 — Sans Intégration)

- **`pop` (`0.22 s`, `Back Out`) :** ouverture de la modale Boutique (`scale 0.82 → 1.0`) et rotation lente très douce (`<= 6 °/s`) du calque `Deco_Sunburst_GW2` derrière la Vitrine (stoppée en mode `Léger`).
- **`slide` (`0.20 s`, `Quad Out`) :** transition horizontale des cartes lors du passage `Stock Tournant ↔ Permanent` ou changement de page (`1/4 → 2/4`).
- **`bounce` (`0.16 s`, `Back Out`) :** tap sur une carte (mise à jour du panneau Détail) et feedback d'achat réussi (`pulse <= 1.26×` sur `BrainCash`).
- **`retour au calme` (`0.14 s`, `Quad Out`) :** fermeture propre par `X` et nettoyage complet via `Trove`.

---

## 5. Sons UI Recommandés (Sans Intégration — `AudioConfig`)

- Ouverture Boutique → **`UI_Open`** (`103938840474921`) ; Fermeture `X` → **`UI_Close`**.
- Bascule `Stock Tournant` / `Permanent` / Filtres → **`UI_Tab`** (`138104035028198`).
- Sélection d'une plante → **`UI_SelectCard`**.
- Achat réussi `ACHETER • 480 $` → **`UI_Buy`** (ou **`UI_Locked`** / `UI_Error` sur `Rafflesia` / `Dragonfruit Rebirth 1`).

---

## 6. Inventaire des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/`) | Taille Source | `800×360` | `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `portraits/plants/Portrait_*.png` (`12` affichés dont `TournesolSkibidi`, `MentheChill`, `CactusTungTung`, `BombaBrainrot`, `RafflesiaToxique`, `DragonfruitOmega`, `PistoSigma`, `PimentTurbo`, `ChampiAcide`, `AnanasBass`, `LotusCristal`, `BananeGlissade`) | `256×256` | `38–46 px` | `54–84 px` | Grille catalogue + fiche détail droite |
| `cards_badges/Badge_Rarity_{Commun,Rare,Epique,Legendaire,Brainrot}.png` | `256×256` | `14×14` | `18×18` | Redondance rareté |
| `cards_badges/Icon_Elem_{Neutre,Gel,Feu,Acide,Brainrot}.png` | `256×256` | `14×14` | `18×18` | Redondance élément |
| `icons/Icon_{Hud_Shop,BrainCash,OrganParts,Lock_Padlock}.png` | `256×256` | `18–22 px` | `24–32 px` | Header, ressources, verrou `Rebirth 1` |
| `frames/Btn_GW2_Close.png`, `Deco_LeafSprig_GW2.png`, `Deco_Sunburst_GW2.png` | `160–512 px` | `26–110 px` | `26–110 px` | Fermeture, déco coin, Vitrine *Sunburst* **(Cand A)** |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` & `Bg_Frutiger_CausticWater.png` | `256–512 px` | `36 px` / fond | `36 px` / fond | Bulles & fond aquatique **(Cand B)** |

---

## 7. Références *Garden Warfare* Transposées (Sans Copie)

- **`bfn/12-boutique-legendaire.jpg` :** Carte Vitrine dorée avec *sunburst*, badge de réduction net et séparation visuelle claire des paliers de rareté sans grand fond blanc.
- **`gw2/07-boutique-packs.webp` :** Monnaies (`1 240 $`, `4 ⚙️`) et timer (`02:14`) alignés sur la barre supérieure au-dessus d'un plateau ardoise profond.
- **`bfn/07-selection-personnage-plante.jpg` & `gw2/11-personnalisation-details.jpg` :** Architecture Master-Detail (grille à gauche + fiche stats/achat à droite) et verrouillage explicite (`🔒 Rebirth 1`).
