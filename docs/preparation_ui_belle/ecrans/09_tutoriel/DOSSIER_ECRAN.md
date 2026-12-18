# Dossier Écran 09 — `09_tutoriel` (*Tutoriel & Mini-Objectifs*)

> **Jalon :** M4 (Concurrence d'Agents : **Candidate A** *GW2 Brainrot Premium Fidèle* vs **Candidate B** *Brainrot Pop / Frutiger Aero Assumée*)  
> **Maquettes rendues & inspectées :**
> - `maquettes/candA.html` → [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candA_desktop_1280x720.png)
> - `maquettes/candB.html` → [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle (`P1 → P4`) & HUD Léger des 60 Premières Secondes

L'écran montre la pelouse `5×9` **100 % dégagée au centre**, avec un HUD de démarrage épuré (`SetTutorialHudStage` masquant `Shop`, `Bonus` et `☰ Menu` pendant les 60 premières secondes).

| Priorité | Zone / Élément | Rôle dans la lecture | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :-: | :--- | :--- | :--- | :--- |
| **P1** | **Bandeau Tutoriel 1 ligne (`1/4 → 4/4`) + `Passer`** | Progression visuelle `1 2 [3/4] 4` + consigne courte **jamais tronquée sur `800×360`** + bouton `Passer`. | Cadre ardoise bordé or `#FFD859`, pastille active or, bouton `Passer` ardoise. | Pilule verre `#0E2B42/92%` bordée or `#FFD859`, étapes rondes aqua/or. |
| **P2** | **Guidage 3D sur pelouse** | Faisceau doré courbe reliant le joueur (`Toi`) à une **case libre** illuminée + **fantôme translucide** (`Pisto-Sigma`) + label `Case libre · Pose ici`. | Faisceau dégradé or→vert + anneau doré sur tuile pelouse. | Faisceau or/aqua `#47F0C8` + tuile lueur aqua-or + caustiques douces. |
| **P3** | **Tuile `Labo Prêt !` (`+1 ⚙️`)** | Débloquée à l'étape 3 : bordure or brillante, barre interne verte **`+1 ⚙️`** contenue strictement dans la tuile + callout `✨ Labo Prêt !` (zéro note développeur). | Tuile acier-ardoise bordée `#FFD859` + ruban interne `#49C652`. | Tuile verre aqua bordée `#FFD859` + badge `#47F0C8`. |
| **P4** | **Aperçu `Mini-Boussole` coin haut-droit + Hotbar** | Pilule 1 ligne ancrée dans le coin haut-droit libre (`🧭 Arrose tes plantes ou greffe au Labo`, zéro empiétement pelouse) + Hotbar 3 slots hors zones `Joystick` & `Saut`. | Pilule `#14202E` bord cyan `#3AE8FF` en haut-droit, Hotbar centrée. | Pilule verre bord `#47F0C8`, Hotbar verre dépoli centrée. |

---

## 2. Identité Graphique, Typographies & Safe Areas `800×360`

- **Safe areas `800×360` & seuils v2 strictement respectés :**
  - TopBar à gauche/centre (`y: 6..50 px`, **`▶ LANCER VAGUE` = `44 px` H**) ; `Mini-Boussole` hors tuto en coin haut-droit (`y: 6 px, right: 10 px`) ; Bandeau tuto 1 ligne (`y: 62 px`, **`Passer` = `44 px` H**).
  - `Labo` à gauche (`x: 10..78 px`, `y: 118..192 px`) largement au-dessus du `DynamicThumbstick` (`y: 212..360 px`), avec `+1 ⚙️` contenu à l'intérieur.
  - Plancher typographique **`>= 10.5 px`** sur 100 % des textes (`0` nœud `< 10 px`).
  - Hotbar démarrage (`52×60 px` × 3) centrée en bas, très loin du `Joystick` (gauche) et du `JumpButton` (`Saut` à droite).
- **Zéro troncature sur `800×360` :** le texte `"Ouvre le Labo à gauche pour greffer ton 1er organe !"` tient intégralement sur 1 ligne sans ellipse `...` grâce à une largeur fluide (`max-width: 94vw`) et une taille `11 px` (`13 px` desktop).

---

## 3. Les 7 États UI Documentés (A & B)

| État | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :--- | :--- | :--- |
| **1. `normal`** | Slots Hotbar (`Tournesol`, `Pelle`) et étapes futures (`4`) en ardoise neutre `#24384E`. | Slots verre `#103450/88%`, étapes futures aqua sombre. |
| **2. `sélectionné`** | Carte `Pisto-Sigma 80 $` surélevée `-6/-8 px` avec bordure or `#FFD859` + fantôme actif sur la pelouse. | Carte `Pisto-Sigma` surélevée + halo or/aqua. |
| **3. `désactivé`** | Boutons secondaires (`Shop`, `Bonus`, `☰ Menu`) masqués pendant les 60 premières secondes (`SetTutorialHudStage`). | Idem : masquage progressif sans encombrer l'écran. |
| **4. `cooldown`** | Si une plante vient d'être posée pendant l'étape 1/4, voile sombre `74 %` + secondes centrées sur son slot. | Voile sombre aqua + barre progression `#47F0C8`. |
| **5. `verrouillé`** | Colonnes `7–9` de la pelouse `5×9` visuellement assombries (`locked`) pour indiquer la zone d'extension future. | Colonnes `7–9` teintées verre sombre `#0E2B42/55%`. |
| **6. `alerte`** | Halo doré pulsant sur la cible exacte (`Labo` à l'étape 3, `LANCER VAGUE` à l'étape 2) sans secousse. | Halo or/aqua sur la cible active du tutoriel. |
| **7. `récompense`** | Badge **`+1 ⚙️`** vert brillant + tag `✨ Labo Prêt !` + pastilles étapes `1` & `2` cochées en vert `#247D2C`. | Badge **`+1 ⚙️`** aqua `#47F0C8` + étapes `1` & `2` en `#13B896`. |

---

## 4. Animations UI & Sons Recommandés (Sans Intégration)

### Animations UI (`CHARTE_JUICE_VFX_ANIMATIONS.md`)
- **`pop` (`0.22 s`, `Back.Out`) :** apparition du bandeau tutoriel (`1/4`), du badge `Labo Prêt !` et du fantôme sur pelouse.
- **`slide` (`0.20 s`, `Quad.Out`) :** transition fluide entre étapes `1/4 → 2/4 → 3/4 → 4/4` et apparition de `Mini-Boussole` après fin du tuto.
- **`bounce` (`0.16 s`, `Back.Out`) :** léger rebond du badge `+1 ⚙️` (`<= 1.26×`) et surélévation carte Hotbar (`-8 px`).
- **`retour au calme` (`0.14 s`, `Quad.Out`) :** clic sur `Passer` ou complétion `4/4` → nettoyage immédiat du faisceau 3D, du halo et du fantôme via `Trove`.

### Sons UI recommandés
- **Avancement d'étape (`1/4 → 4/4`) :** `UI_QuestDone` / `UI_RewardPop`.
- **Sélection graine Hotbar / Ouverture Labo :** `UI_SelectCard` / `UI_Open`.
- **Clic `Passer` :** `UI_Click` (`rbxassetid://89896672375569`).

---

## 5. Inventaire Complet des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/...`) | Source | Affichage `800×360` | Affichage `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `icons/Icon_BrainCash.png` | `256×256` | `15×15 px` | `19×19 px` | Compteur TopBar `135 $` (**A & B**) |
| `icons/Icon_OrganParts.png` | `256×256` | `12–15 px` | `12–19 px` | TopBar `1 ⚙️` + badge `+1` sur `Labo` (**A & B**) |
| `icons/Icon_VieJardin.png` | `256×256` | `15×15 px` | `19×19 px` | Compteur `5/5` TopBar (**A & B**) |
| `icons/Icon_Hud_Labo.png` | `256×256` | `26×26 px` | `34×34 px` | Tuile `Labo` gauche débloquée (**A & B**) |
| `icons/Icon_Tool_Pelle.png` | `256×256` | `34×34 px` | `42×42 px` | Outil Pelle en Hotbar (**A & B**) |
| `portraits/plants/Portrait_TournesolSkibidi.png` | `256×256` | `34–40 px` | `42–56 px` | Plante posée Col 1 + carte Hotbar (**A & B**) |
| `portraits/plants/Portrait_PistoSigma.png` | `256×256` | `34–40 px` | `42–56 px` | Carte sélectionnée + fantôme case libre (**A & B**) |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | `512×512` | Opacité `0.22` | Opacité `0.22` | Reflets caustiques subtils sur scène (**Cand B**) |

---

## 6. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/02-hud-combat.jpg` & `bfn/04-hud-objectifs.png` :** HUD léger aux 4 coins laissant le centre 100 % libre, avec guidage contextuel simple vers l'objectif.
- **`gw1/10-menu-principal.jpg` :** badge d'incitation vif (`OPEN ME!` → `Labo Prêt ! +1 ⚙️`) guidant le joueur vers l'atelier clé.
- **`gw2/03-hud-vague.jpg` & `bfn/06-hud-niveau.jpg` :** anneau de cible au sol + suivi d'objectif sur fond sombre opaque à fort contraste.
