# Dossier Écran 04 — `04_labo` (Organ Lab 3D — 6 Organes, Vue Éclatée, Greffe & Synergies)

> **Périmètre :** Master-Detail 3 colonnes : liste plantes à gauche (noms jamais tronqués), scène centrale 3D autour de `HoloPedestal_GW2` avec les **6 organes complets jamais coupés** (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`) + bouton `🧩 Éclater 3D`, onglets `Greffer` / `Gènes` / `Fusion ???`, pop-over donneur avant/après (`Dégâts 25 → 34 (+9)`, `Cadence`, `PV Max`, `Élément`), synergies actives (`Pyro-Cryo`, `Bio-Toxique`) et CTA `🧬 GREFFER / FUSER` strictement encastré dans le cadre (zéro chevauchement avec `JumpButton`).  
> **Maquettes rendues :**
> - Candidate A (*GW2 Brainrot Premium Fidèle*) : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candA_desktop_1280x720.png)
> - Candidate B (*Brainrot Pop / Frutiger Aero Assumée*) : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle & Ergonomie `800×360`

| Priorité | Zone | Rôle | Règle anti-troncature & safe areas |
| :-: | :--- | :--- | :--- |
| **P1** | **Scène Centrale 3D (`HoloPedestal_GW2` + 6 organes éclatés)** | Visualisation immédiate des 6 organes et du slot sélectionné (`Bras`) | Libellés français complets **`Coiffe`**, **`Pétales`**, **`Tige`**, **`Bras`**, **`Cœur`**, **`Racines`** dans `.exploded-arena` (`minmax(136px,1fr) minmax(130px,1fr) minmax(136px,1fr)` desktop) avec **`0 px` de clipping** ; `Btn_GW2_Close` `44×44 px`. |
| **P2** | **Colonne Droite (`Donneur Avant/Après` + `Synergies` + `GREFFER / FUSER`)** | Comparatif clair du gain et validation | CTA `44–54 px` strictement encastré à l'intérieur du panneau (`688×304 px` centré = hors `JumpButton`). |
| **P3** | **Colonne Gauche (`MES PLANTES`)** | Choix du spécimen cible | Noms complets (`Pisto-Sigma`, `Tournesol Skibidi`, `Menthe Chill`, `Cactus TungTung`, `Bio-Sigma #04 🧬`) jamais coupés. |
| **P4** | **En-tête (`LABO D'ORGANES`, 3 onglets, `367 $`, `4 ⚙️`, `X`)** | Bascule `Greffer` / `Gènes` / `Fusion ???` | Ressources et onglets sur 1 ligne alignée, `X` encastré. |

---

## 2. Identité Graphique & Composants (Candidate A vs Candidate B)

| Critère | Candidate A — *GW2 Brainrot Premium* | Candidate B — *Brainrot Pop / Frutiger Aero* |
| :--- | :--- | :--- |
| **Modale & Scène 3D** | Acier-menthe `#A9BDC4` + ardoise `#263B52 → #162332`, cuve centrale `#101d2b` bordée de cyan `#3AE8FF` + `HoloPedestal_GW2`. | Verre dépoli océan `rgba(14,43,66,0.88)` + `blur(12px)`, bordures blanches `#D9F7FF`, bulles `Deco_Frutiger_Bubbles` et lueur aqua `#00B8FF` autour de `HoloPedestal_GW2`. |
| **Nœuds des 6 Organes** | Cartouches ardoise `#14202E`, icône NB3 `Icon_Organ_*` + nom complet + sous-info ; nœud `Bras` encadré or `#FFD859` + liaison or pointillée. | Cartouches verre sombre arrondies à bordure aqua + liaison aqua `#47F0C8` / or `#FFD859`. |
| **Comparatif Avant/Après** | Lignes nettes `#1b2b3d` avec deltas vert jardin `#74EC76` (`(+9)`, `(+50%)`, `(+30)`). | Pilules océan arrondies avec deltas turquoise `#47F0C8` très contrastés. |
| **Bouton Validation** | `🧬 GREFFER / FUSER` vert jardin (`#49C652` / lip `#247D2C`). | `🧬 GREFFER / FUSER` gélule aqua (`#47F0C8` / lip `#0A7E66`). |

---

## 3. Les 7 États UI Documentés

| État | Application sur `04_labo` |
| :--- | :--- |
| **1. `normal`** | Organes non sélectionnés (`Coiffe`, `Pétales`, `Tige`, `Cœur`, `Racines`), plantes inactives de la liste gauche, onglets `Gènes` / `Fusion ???`. |
| **2. `sélectionné`** | Plante `Pisto-Sigma` en jaune-or à gauche + nœud organe **`Bras`** encadré d'or + ligne de liaison dorée vers le socle 3D. |
| **3. `désactivé`** | Si `OrganParts < 1` ou `BrainCash < 65 $`, le CTA `GREFFER / FUSER` passe en ardoise muted `0.58` avec la pilule raison (`Manque 1 ⚙️` ou `Manque 25 $`). |
| **4. `cooldown`** | Pendant l'animation de greffe (`0.6 s` de réassemblage), le CTA affiche `Assemblage...` pour éviter les doubles envois. |
| **5. `verrouillé`** | Dans l'onglet `Fusion ???`, les `6` recettes secrètes non découvertes restent en silhouette mystère `???` jusqu'au croisement valide. |
| **6. `alerte`** | Badge rouge/orange si l'espèce donneuse choisie est identique à l'espèce hôte (`0` synergie active — `>= 2` espèces requises). |
| **7. `récompense`** | Badges synergies actives (`🔥❄️ Pyro-Cryo +18%`, `☣️ Bio-Toxique +15%`) et pill `2/2 espèces ✓` vert/turquoise. |

---

## 4. Animations UI Recommandées (Charte Juice Niveau 4 — Sans Intégration)

- **`pop` (`0.22 s`, `Back Out`) :** ouverture de la modale Labo (`scale 0.82 → 1.0`) et pop de validation après greffe (`0` `ParticleEmitter` dans le `ViewportFrame`).
- **`slide` (`0.20 s`, `Quad Out`) :** écartement souple des `6` organes sur `🧩 Éclater 3D : ON` et apparition du panneau Avant/Après.
- **`bounce` (`0.16 s`, `Back Out`) :** clic sur un des 6 nœuds d'organes (`Coiffe..Racines`) et activation d'une nouvelle synergie (`pulse <= 1.26×`).
- **`retour au calme` (`0.14 s`, `Quad Out`) :** réassemblage propre des organes sur `HoloPedestal_GW2` à la fermeture ou après greffe.

---

## 5. Sons UI Recommandés (Sans Intégration — `AudioConfig`)

- Ouverture Labo → **`Lab_Open`** (`103938840474921`) ; Fermeture `X` → **`UI_Close`**.
- Toggle `🧩 Éclater 3D` → **`Lab_Explode`** ; Sélection d'un organe → **`Lab_SelectOrgan`**.
- Prévisualisation donneur → **`Lab_OldOrganOut`** / **`Lab_NewOrganIn`**.
- Validation `🧬 GREFFER / FUSER` → **`Lab_GraftSuccess`** (`73779967088414`) ou **`Lab_HybridBirth`** / **`Lab_Error`** si ressources insuffisantes.

---

## 6. Inventaire des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/`) | Taille Source | `800×360` | `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `cards_badges/Icon_Organ_{Hat,Head,Stem,Limbs,Core,Base}.png` | `256×256` | `22×22` | `34×34` | Les `6` organes complets autour du socle |
| `frames/HoloPedestal_GW2.png` | `256×256` | `92×48` | `168×84` | Socle holographique central 3D |
| `portraits/plants/Portrait_{PistoSigma,TournesolSkibidi,MentheChill,CactusTungTung,ChampiAcide}.png` | `256×256` | `24–74 px` | `38–136 px` | Liste plantes gauche + spécimen sur socle |
| `icons/Icon_{Hud_Labo,BrainCash,OrganParts}.png` | `256×256` | `18–22 px` | `24–32 px` | Header et ressources alignées |
| `frames/Btn_GW2_Close.png`, `Deco_LeafSprig_GW2.png` | `160–256 px` | `26–32 px` | `26–42 px` | Fermeture + déco coin **(Cand A)** |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` & `Bg_Frutiger_CausticWater.png` | `256–512 px` | `36 px` / fond | `36 px` / fond | Bulles & eau caustique **(Cand B)** |

---

## 7. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/06-selection-personnage.jpg` :** Liste verticale neutre à gauche avec élément actif en **jaune-or vif**, grand spécimen vivant au centre et progression/stats à droite.
- **`gw2/09-personnalisation.jpg` & `gw2/10-personnalisation-carte.jpg` :** Atelier de personnalisation 3D autour d'un socle central avec catégories d'organes claires et retour visuel immédiat.
- **`bfn/10-selection-personnage-sportif.jpg` :** Règle d'or des libellés français complets sans troncature (`Coiffe`, `Pétales`, `Tige`, `Bras`, `Cœur`, `Racines`).
