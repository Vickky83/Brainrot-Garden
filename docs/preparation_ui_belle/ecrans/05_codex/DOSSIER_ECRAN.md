# Dossier Écran 05 — `05_codex` (Codex / Herbier Complet — 7 Onglets, Fiches 3D & Silhouettes `???`)

> **Périmètre :** Jauge de collection globale (`14/21 Plantes • +5 % BrainCash`), **7 onglets réels** (`Plantes 21`, `Herbier 10`, `Zombies 25`, `Synergies 8`, `Recettes 6`, `Gènes`, `Thèmes 8` V1.0 + V1.1), grille Master à raretés redondantes + silhouettes mystère `???`, et fiche Détail 3D avec bascule **`Vue Complète | Vue Éclatée (6 organes)`**, variantes de thèmes (`BrainrotCore`, `FrutigerAero`, `Cyberpunk`, `Cristal`) et recettes liées.  
> **Maquettes rendues :**
> - Candidate A (*GW2 Brainrot Premium Fidèle*) : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candA_desktop_1280x720.png)
> - Candidate B (*Brainrot Pop / Frutiger Aero Assumée*) : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle & Navigation

| Priorité | Zone | Rôle | Justification |
| :-: | :--- | :--- | :--- |
| **P1** | **En-tête + Jauge Collection (`14/21 Plantes • +5 % BrainCash`) + `X`** | Récompense immédiate de complétion | Barre horizontale lumineuse en haut qui valorise le bonus économique passif. |
| **P2** | **Barre des 7 Onglets (`Plantes`, `Herbier`, `Zombies`, `Synergies`, `Recettes`, `Gènes`, `Thèmes`)** | Accès direct à l'encyclopédie complète | 7 boutons égaux sans scroll horizontal sur `800×360` ni sur `1280×720`, actif jaune-or `#FFD859`. |
| **P3** | **Fiche Détail 3D Droite (`Vue Complète / Vue Éclatée (6)`)** | Inspection interactive sur `HoloPedestal_GW2` | Affiche les 6 organes complets (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`), variantes thèmes et indice recette secrète. |
| **P4** | **Grille d'entrées Gauche + Bandeau multi-catégories** | Exploration visuelle & repérage des `???` | Cartes à rareté redondante + silhouette sombre mystère `???` pour les espèces à débloquer. |

---

## 2. Identité Graphique & Composants (Candidate A vs Candidate B)

| Critère | Candidate A — *GW2 Brainrot Premium* | Candidate B — *Brainrot Pop / Frutiger Aero* |
| :--- | :--- | :--- |
| **Modale & Onglets** | Acier-menthe `#A9BDC4` + ardoise `#263B52 → #162332`, onglets biseautés `#24384E` (actif `#FFD859`), `Btn_GW2_Close.png`. | Verre dépoli `rgba(14,43,66,0.88)` + `blur(12px)`, onglets gélules, bulles `Deco_Frutiger_Bubbles` et eau caustique en fond. |
| **Cartes Mystère `???`** | Fond sombre `#0E1824`, bordure pointillée cyan `#3AE8FF`, silhouette noire + grand `???` `FredokaOne`. | Fond `#071B2C`, bordure pointillée aqua `#47F0C8`, silhouette sombre + `???` lumineux. |
| **Toggle Vue Éclatée** | Segmenté cyan `#3AE8FF` sur `#0c141d` + pilules des 6 organes (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`). | Segmenté aqua `#47F0C8` (`32–38 px`), icône puzzle SVG sombre `#062638`, Épique `#DFB3FF` (`>= 5.2:1`), `X` `44×44 px`, zéro double puce `• •`. |
| **Thèmes V1.0 & V1.1** | `BrainrotCore`, `FrutigerAero`, `Cyberpunk`, `Cristal` cliquables + mention V1.1 (`Vaporwave`, `Y2K`, `Kawaii`, `Steampunk`). | Identique avec surbrillance active cyan Frutiger Aero. |

---

## 3. Les 7 États UI Documentés

| État | Application sur `05_codex` |
| :--- | :--- |
| **1. `normal`** | Cartes découvertes (`Tournesol Skibidi`, `Menthe Chill`, `Bomba Brainrot`, `Lotus Cristal`, `Ananas Bass`, `Pisto-Sigma`) et onglets inactifs. |
| **2. `sélectionné`** | Carte `Cactus TungTung` encadrée d'or `#FFD859`, onglet actif `🌱 Plantes (21)` or, bouton **`🧩 Vue Éclatée (6)`** actif cyan/aqua. |
| **3. `désactivé`** | Entrées d'un filtre vide ou bouton d'aperçu d'une variante thème V1.1 non encore débloquée (`opacité 0.58`). |
| **4. `cooldown`** | Non bloquant ici ; transition douce `0.20 s` lors du changement entre les 7 onglets et la bascule `Vue Complète ↔ Vue Éclatée`. |
| **5. `verrouillé`** | Carte **`Dragonfruit Oméga ???`** en silhouette sombre + bordure pointillée cyan + mention `Non découvert`, et recette **`Canon Pyro-Sigma ???`**. |
| **6. `alerte`** | Dans l'onglet `Zombies (25)`, badge alerte rouge sur les `6` mutations actives (`Carapace`, `SurchargeBrainrot`, etc.). |
| **7. `récompense`** | Jauge Collection (`14/21 • +5 % BrainCash`) et prime de découverte recette (`+130 $`). |

---

## 4. Animations UI Recommandées (Charte Juice Niveau 4 — Sans Intégration)

- **`pop` (`0.22 s`, `Back Out`) :** ouverture du Codex (`scale 0.82 → 1.0`) et révélation d'une nouvelle silhouette `??? → Portrait` lors d'une découverte.
- **`slide` (`0.20 s`, `Quad Out`) :** passage entre les `7` onglets et transition entre `Vue Complète` et `Vue Éclatée (6)`.
- **`bounce` (`0.16 s`, `Back Out`) :** clic sur une entrée ou sur une pilule thème (`BrainrotCore` ↔ `FrutigerAero`), pulse jauge collection **`<= 1.26×`**.
- **`retour au calme` (`0.14 s`, `Quad Out`) :** fermeture par `X` avec nettoyage `Trove`.

---

## 5. Sons UI Recommandés (Sans Intégration — `AudioConfig`)

- Ouverture Codex → **`UI_Open`** ; Fermeture `X` → **`UI_Close`**.
- Changement parmi les 7 onglets → **`UI_Tab`** (`138104035028198`).
- Sélection d'une fiche ou variante thème → **`UI_SelectCard`**.
- Bascule `Vue Complète ↔ Vue Éclatée` → **`Lab_Explode`** (doux) ; tap sur silhouette `???` → **`UI_Locked`**.

---

## 6. Inventaire des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/`) | Taille Source | `800×360` | `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `portraits/plants/Portrait_{TournesolSkibidi,MentheChill,CactusTungTung,BombaBrainrot,LotusCristal,DragonfruitOmega,AnanasBass,PistoSigma}.png` | `256×256` | `32–42 px` | `54–78 px` | Grille Codex + fiche détail + silhouette `???` |
| `cards_badges/Icon_Organ_{Hat,Head,Stem,Limbs,Core,Base}.png` | `256×256` | `15×15` | `22×22` | Vue éclatée 6 organes dans fiche détail |
| `cards_badges/Badge_Rarity_{Commun,Epique,Legendaire}.png` | `256×256` | `13×13` | `18×18` | Gemmes rareté redondantes |
| `frames/HoloPedestal_GW2.png` | `256×256` | `50×24` | `90×42` | Socle 3D de la fiche détail |
| `icons/Icon_Hud_Quetes_Codex.png` | `256×256` | `22×22` | `32×32` | Icône titre Codex |
| `frames/Btn_GW2_Close.png`, `Deco_LeafSprig_GW2.png` | `160–256 px` | `26–30 px` | `26–40 px` | Fermeture + déco **(Cand A)** |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` & `Bg_Frutiger_CausticWater.png` | `256–512 px` | `36 px` / fond | `36 px` / fond | Bulles & eau caustique **(Cand B)** |

---

## 7. Références *Garden Warfare* Transposées (Sans Copie)

- **`bfn/01-carte.jpg` & `bfn/08-selection-personnage-citron.jpg` :** Barre d'onglets plate et nette avec onglet actif surligné jaune-or (`Plantes 21`, `Herbier 10`, etc.) et compteurs fractionnés.
- **`gw2/06-boutique-stickers.jpg` & `gw2/11-personnalisation-details.jpg` :** Silhouettes sombres `???` pour le contenu inconnu et progression globale visible en tête.
- **`gw2/10-personnalisation-carte.jpg` & `bfn/07-selection-personnage-plante.jpg` :** Fiche détail Master-Detail sur socle 3D avec bascule `Vue Complète / Vue Éclatée` et variantes esthétiques.
