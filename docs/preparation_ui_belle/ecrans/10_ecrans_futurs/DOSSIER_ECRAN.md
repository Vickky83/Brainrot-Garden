# Dossier Écran 10 — `10_ecrans_futurs` (*Maquettes Futurs V1.0A / V1.0B / Frutiger Aero*)

> **Jalon :** M4 (Concurrence d'Agents : **Candidate A** *GW2 Brainrot Premium Fidèle* vs **Candidate B** *Brainrot Pop / Frutiger Aero Assumée*)  
> **Statut :** Maquettes **préparatoires uniquement, non intégrées** dans `src/` ni dans `Jardin1212`.  
> **Maquettes rendues & inspectées :**
> - `maquettes/candA.html` → [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candA_desktop_1280x720.png)
> - `maquettes/candB.html` → [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle (`P1 → P4`) — Tableau Multi-Panneaux `2×2`

Les 4 modules futurs (`PLAN_06` V1.0A/V1.0B + bascule thème Frutiger Aero) sont regroupés en une planche `2×2` lisible sans aucun scroll sur `800×360` comme sur `1280×720`.

| Panneau | Contenu exact modélisé | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :-: | :--- | :--- | :--- |
| **(a) Boss Mondial Coopératif (Hub)** | `Icon_Boss_Mondial.png`, `Portrait_ZombieBoss.png`, barre PV commune **3 phases** (`Phase 2/3 · 1 480k / 3 000k PV`), `20–24` emplacements hybrides, Top 3 dégâts (`#1 Kai 420k · #2 Lina 365k · #3 Toi 290k`), gains `150 $ + 2 ⚙️ + Frag. Capsule`. | Cuve `#14202E` bordure acier, barre magenta-rouge `#D04448 → #FF41D2` avec marqueurs de phases or. | Plaque verre `#091C2C/90%`, barre `#FF5EE0 → #47F0C8` à reflet gloss. |
| **(b) Ligues Hebdomadaires** | Progression `Badge_League_Graine` → `Badge_League_Or` *(Actif)* → `Badge_League_Brainrot`, poule 20 joueurs, ligne `#4 Toi · ▲ Zone Promotion Top 5`, chrono `Reset Lundi 2j 14h`, coffre `180 $ + 2 ⚙️`. | Tuile active or `#FFD859`, ligne promotion vert `#49C652`. | Pilule active or, ligne promotion aqua `#47F0C8`. |
| **(c) Concours d'Hybrides (`90 s`)** | `Icon_Trophy_HybridContest.png`, thème `"Chaos Croustillant"`, **podium 6 hybrides** (`#1 Oméga-Sigma 64 %`, `#2 Tung-Laser 22 %`, `#3 Bomba-Chill 14 %` + `#4 Lotus-Épine`, `#5 Pisto-Turbo`, `#6 Maïs-Cristal`), vote rapide `30 s` par icônes (`🔥 18`, `👍 11`, `😂 9`), gains `+30 $ votant / 200 $ + 3 ⚙️ #1`. | Cartes podium ardoise / or, barre de vote compacte `#33495F` / `#FFD859`. | Cartes podium verre aqua, boutons vote pilules arrondies. |
| **(d) Variante Complète Frutiger Aero** | Vraie mini-scène jouable Frutiger Aero (*Thème Frutiger Aero — Même HUD · Océan*) : mini TopBar (`480 $`, `5 ⚙️`, `5/5`, `Vague 12`), mini-carte `Menthe Chill 90 $ · GEL`, `Deco_Frutiger_Bubbles.png` et vrai bouton `Btn_Frutiger_AquaPill.png` (`LANCER VAGUE`, `>= 44 px`, sans bordure double) sur `Bg_Frutiger_CausticWater.png` (zéro jargon/nom de fichier). | Mini-scène Frutiger Aero dans le quadrant (d) contrastant face aux 3 panneaux GW2. | Tout l'écran + panneau (d) démontrent le thème Frutiger Aero complet actif. |

---

## 2. Identité Graphique, Typographies & Preuve de Switch Sans Refonte

- **Preuve d'architecture par Tokens (`tokens.json`) :** comparer `candA` et `candB` sur `800×360` et `1280×720` démontre que **le gabarit, les grilles, les safe areas et la hiérarchie restent identiques au pixel près** lorsque l'on passe de `gw2_brainrot_premium` à `frutiger_aero`.
- **Contraste garanti (`>= 4,5:1`) :** même sur l'eau caustique lumineuse `Bg_Frutiger_CausticWater.png`, tout texte reste posé sur une plaque sombre `#091C2C` / `#0E2B42` à `86–90 %` d'opacité (`13,9:1` mesuré).
- **Tailles typographiques & cibles tactiles (v2 réparée) :** `0` texte `< 10 px` (plancher **`>= 10.5 px`** sur `800×360`), boutons de vote `(c)` (`🔥 18`, `👍 11`, `😂 9`) à **`46×44 px`** min, bouton `Btn_Frutiger_AquaPill.png` `(d)` à **`48–52 px`** H sans bordure CSS parasite, bouton fermer `44×44 px` en mobile et desktop.

---

## 3. Les 7 États UI Documentés (A & B)

| État | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :--- | :--- | :--- |
| **1. `normal`** | Cartes `Graine`, `Brainrot`, votes `👍`/`😂` et challengers `#4–#6` en ardoise mat `#1D3044`. | Pilules verre `#103450/88%` bord `#8EE8FF/45%`. |
| **2. `sélectionné`** | Ligue active `Or (Actif)`, podium `#1` et vote `🔥 18` en or `#FFD859`. | Idem + lueur aqua `#47F0C8` sur la zone promotion. |
| **3. `désactivé`** | Vote verrouillé après les `30 s` ou slots Boss complets `24/24` → `surface.muted` + raison courte. | Pilule verre grisée `0.78` + raison `#9ACDE6`. |
| **4. `cooldown`** | Compte à rebours `Reset Lundi 2j 14h` et `Vote 30 s` en pilule header. | Pilule horloge aqua/or à bord spéculaire. |
| **5. `verrouillé`** | Ligue supérieure `Brainrot` grisée jusqu'à atteindre le Top 5 de la ligue `Or`. | Tuile `Brainrot` sur plaque sombre avec badge condition. |
| **6. `alerte`** | Changement de phase du Boss Mondial (`Phase 2/3`) souligné en magenta `#FF41D2`. | Phase Boss soulignée en `#FF5EE0` + marqueur or. |
| **7. `récompense`** | Ligne `▲ Zone Promotion Top 5` en vert `#49C652` et coffre `#1` `200 $ + 3 ⚙️` en or. | Ligne promotion `#47F0C8` + récompense or. |

---

## 4. Animations UI & Sons Recommandés (Sans Intégration)

- **`pop` (`0.22 s`, `Back.Out`) :** entrée du tableau multi-panneaux, apparition du gagnant `#1` du Concours d'Hybrides.
- **`slide` (`0.20 s`, `Quad.Out`) :** défilement des rangs de ligue (`#4 Toi` montant en zone promo) et transition entre phases Boss.
- **`bounce` (`0.16 s`, `Back.Out`) :** vote icône (`🔥 / 👍 / 😂`) et sélection d'hybride pour le Boss Mondial (`<= 1.26×`).
- **`retour au calme` (`0.14 s`, `Quad.Out`) :** fin du vote `30 s` / clôture événement sans particule résiduelle.
- **Sons UI recommandés :** `UI_Open` / `UI_Close`, `UI_Tab` (navigation onglets futurs), `UI_Click` (vote `30 s`), `UI_RewardPop` (coffre ligue / podium), `UI_AlertDanger` (`Boss_Arrival` passage phase Boss).

---

## 5. Inventaire Complet des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/...`) | Source | Affichage `800×360` | Affichage `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `frames/Deco_LeafSprig_GW2.png` | `256×256` | `24×24 px` | `38×38 px` | Feuilles coin shell (**Cand A**) |
| `frames/Btn_GW2_Close.png` | `160×160` | `44×44 px` | `44×44 px` | Bouton fermer (**Cand A**) |
| `cards_badges/Icon_Boss_Mondial.png` | `256×256` | `17×17 px` | `24×24 px` | En-tête (a) Boss Mondial (**A & B**) |
| `portraits/zombies/Portrait_ZombieBoss.png` | `256×256` | `36×36 px` | `54×54 px` | Colosse Boss Mondial (**A & B**) |
| `cards_badges/Badge_League_Graine.png` | `256×256` | `16×16 px` | `22×22 px` | Palier Ligue Graine (**A & B**) |
| `cards_badges/Badge_League_Or.png` | `256×256` | `16–17 px` | `22–24 px` | Palier Ligue Or actif (**A & B**) |
| `cards_badges/Badge_League_Brainrot.png` | `256×256` | `16×16 px` | `22×22 px` | Palier Ligue Brainrot (**A & B**) |
| `cards_badges/Icon_Trophy_HybridContest.png` | `256×256` | `17×17 px` | `24×24 px` | En-tête (c) Concours Hybrides (**A & B**) |
| `portraits/plants/Portrait_DragonfruitOmega.png` | `256×256` | `22×22 px` | `32×32 px` | Podium #1 Concours (**A & B**) |
| `portraits/plants/Portrait_CactusTungTung.png` | `256×256` | `22×22 px` | `32×32 px` | Podium #2 Concours (**A & B**) |
| `portraits/plants/Portrait_BombaBrainrot.png` | `256×256` | `22×22 px` | `32×32 px` | Podium #3 Concours (**A & B**) |
| `frutiger_aero/Panel_Frutiger_Glass.png` | `256×256` | `32×32 px` | `48×48 px` | Aperçu kit panneau verre (**A & B**) |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` | `256×256` | `34–38 px` | `52–62 px` | Bulles décoratives (**A & B**) |
| `frutiger_aero/Btn_Frutiger_AquaPill.png` | `512×160` | `84×28 px` | `110×38 px` | Bouton gélule Frutiger Aero (**A & B**) |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | `512×512` | Fond plein/carte | Fond plein/carte | Eau caustique (**A panel d / B plein**) |

---

## 6. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/03-hud-score-capacites.jpg` & `gw2/05-hud-equipe.webp` :** barre de Boss commune à marqueurs de phases et lisibilité compétition/classement instantanée.
- **`gw1/06-selection-personnage.jpg` & `bfn/07-selection-personnage-plante.jpg` :** podium de personnages/hybrides valorisé par l'or `#FFD859` sur fond sombre contrasté.
- **`gw2/07-boutique-packs.webp` & `bfn/12-boutique-legendaire.jpg` :** alignement net des chronos (`Reset Lundi`, `Vote 30 s`), récompenses et paliers de rareté sans surcharge textuelle.
