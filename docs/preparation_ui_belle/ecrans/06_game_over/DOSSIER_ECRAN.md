# Dossier Écran 06 — `06_game_over` (*Game Over Pédagogique*)

> **Jalon :** M4 (Concurrence d'Agents : **Candidate A** *GW2 Brainrot Premium Fidèle* vs **Candidate B** *Brainrot Pop / Frutiger Aero Assumée*)  
> **Maquettes rendues & inspectées :**
> - `maquettes/candA.html` → [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candA_desktop_1280x720.png)
> - `maquettes/candB.html` → [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle (`P1 → P4`) & Ton Non Punitif

L'écran évite tout fond rouge sang tragique : il adopte une posture de **coach jardin bienveillant** sur fond sombre contrasté, tout en laissant deviner la pelouse `5×9` sous le voile (`rgba(10,18,28,0.70)`).

| Priorité | Zone / Élément | Rôle dans la lecture | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :-: | :--- | :--- | :--- | :--- |
| **P1** | **Carte « Contre Conseillé » (`CounterSpec`)** | Point focal principal encadré d'or `#FFD859` + *sunburst* : greffer `Cœur Champi Acide` (`CORE` + `ACIDE`). | Cuve sombre `#1B2D41` → `#13202E`, bordure or `3 px`, `Deco_Sunburst_GW2.png`. | Plaque verre aqua `#103E5C`, halo `#47F0C8` + bordure or `2.5 px`. |
| **P2** | **Barre d'actions encastrée** | Décision immédiate : CTA principal `Réessayer cette vague` + secondaire `Aller au Labo (Contre)`. | Bouton `Vert Jardin #49C652` (lip `#247D2C`) + `Or Chaud #FFD859` (lip `#B87A14`). | Gélule `Aqua #47F0C8` (lip `#0A7E66`) + gélule `Or #FFD859` à reflet gloss. |
| **P3** | **Cause & Mutations actives** | Explication factuelle : **Vague 8**, `Zombie Bouclier` (+ soutien `Titan Chantier`), badges `🛡️ Carapace` et `⚡ Surcharge`. | Carte ardoise `#24384E`, double filet acier pour `Carapace`, tirets néon `#E168FF` pour `Surcharge`. | Carte verre `#103450/88%`, pilules rondes spéculaires avec même codage géométrique. |
| **P4** | **Bilan positif non punitif** | Rassure le joueur : `100 % PV (6/6)`, `Remboursement 50 % = +140 $`, `Plancher garanti >= 75 $ (+2 ⚙️)`. | Bandeau 3 vignettes ardoise sous les 2 colonnes. | Bandeau verre 3 pilules aqua/or sous les 2 colonnes. |

---

## 2. Identité Graphique, Typographies, Raretés & Éléments

### 2.1 Tokens & Typographies (`800×360` & `1280×720`)
- **Surfaces :** `surface.primary` (`#263B52` → `#162332` en A ; `rgba(22,74,112,0.90)` + blur `10 px` en B), `surface.inset` (`#14202E` en A ; `rgba(9,28,44,0.90)` en B). Zéro grand fond blanc `#FFFFFF`.
- **Échelle typographique respectée :**
  - Titre modal (`DÉBRIEFING DU COACH`) : `15 px` (`800×360`) / `20 px` (`1280×720`).
  - Noms espèces (`Zombie Bouclier`, `Cœur Champi Acide`) : `13–14 px` (`800×360`) / `16–18 px` (`1280×720`).
  - Corps / astuce / bilan : `10.5–11.5 px` (`800×360`) / `12–13 px` (`1280×720`) — jamais `< 10 px`.
  - Boutons CTA : `12.5 px` (`800×360`) / `15 px` (`1280×720`), hauteur `44 px` (`800×360`) / `48 px` (`1280×720`), strictement encastrés (`marge >= 12 px`).
- **Redondance Rareté & Élément :**
  - `Champi Acide` : **Épique** = couleur `#B255FF` + bordure biseautée `3 px` + hexagone `⬢ ÉPIQUE` + gemme `Badge_Rarity_Epique.png`.
  - Élément **Acide** = couleur `#91F24A` + pastille fiole `Icon_Elem_Acide.png` + libellé `ACIDE`.
  - Organe **Cœur** = icône `Icon_Organ_Core.png` + libellé complet non tronqué `Cœur (CORE)`.

---

## 3. Les 7 États UI Documentés (A & B)

| État | Application sur `06_game_over` (Candidate A) | Application sur `06_game_over` (Candidate B) |
| :--- | :--- | :--- |
| **1. `normal`** | Cartes Cause / Bilan en ardoise `#24384E` bordure `#46617A`, boutons CTA prêts. | Plaques verre `#103450/88%` bord `#8EE8FF/52%`, gélules aqua/or pleines. |
| **2. `sélectionné`** | Carte `Contre Conseillé` soulignée par cadre or `#FFD859` `3 px` + *sunburst*. | Carte `Contre Conseillé` bordée or `#FFD859` + halo aqua `#47F0C8`. |
| **3. `désactivé`** | Si `Labo` indisponible (0 `⚙️` et `< 65 $`), bouton Labo passe en `surface.muted` (`0.62`) avec pilule `"Manque 1 ⚙️"`. | Même règle sur plaque `rgba(14,38,58,0.78)` + texte `#9ACDE6` + raison courte. |
| **4. `cooldown`** | Garde-fou anti-double-clic `0.45 s` sur `Réessayer` / `Aller au Labo` (lip réduit le temps du serveur). | Idem + légère atténuation de l'arc gloss pendant l'envoi `RetryWave`. |
| **5. `verrouillé`** | Si espèce contre pas encore achetée, portrait grisé + `Icon_Lock_Padlock.png` + prix `"950 $"` sur la fiche Labo liée. | Même badge cadenas + verre sombre `rgba(9,28,44,0.90)`. |
| **6. `alerte`** | Badges mutations actives (`🛡️ Carapace` double filet acier, `⚡ Surcharge` tirets néon `#FF41D2`) sans flash rouge agressif. | Pilules mutations à bordure crantée/double avec icône + mot. |
| **7. `récompense`** | Encart bilan positif (`100 % PV`, `+140 $`, `>= 75 $`) avec valeurs or `#FFD859` et vert `#74EC76`. | Pilules bilan à lueur cyan/or `#47F0C8` / `#FFD859`. |

---

## 4. Animations UI & Sons Recommandés (Sans Intégration)

### Animations UI (conformes `CHARTE_JUICE_VFX_ANIMATIONS.md`)
- **`pop` (`0.22 s`, `Back.Out`) :** entrée de la modale (`scale 0.82 → 1.0`) à la défaite, sans aucun `ParticleEmitter` dans les portraits et sans flash blanc `(1,1,1)`.
- **`slide` (`0.20 s`, `Quad.Out`) :** glissement latéral doux de la carte `Contre Conseillé` (`offsetX +16 px → 0`) pour attirer l'œil vers la solution.
- **`bounce` (`0.16 s`, `Back.Out`) :** pression tactile sur `Réessayer cette vague` (`+3 px` Y) ou `Aller au Labo`.
- **`retour au calme` (`0.14 s`, `Quad.Out`) :** fermeture nette (`scale 1.0`, `opacity 0`), réinitialisation de toute vignette d'alerte avant le retour sur la pelouse.

### Sons UI recommandés (`AudioConfig.luau` / `tokens.json`)
- **Ouverture débriefing :** `UI_AlertDanger` (fallback `House_Hit` / `Game_Over`, ton adouci coach).
- **Survol / sélection contre :** `UI_SelectCard` (fallback `Lab_SelectOrgan`, bus `UI`).
- **Clic `Réessayer cette vague` :** `UI_Click` (`rbxassetid://89896672375569`).
- **Clic `Aller au Labo (Contre)` :** `UI_Open` (fallback `Lab_Open` `rbxassetid://103938840474921`).
- **Fermeture `X` :** `UI_Close` (fallback `UI_Tab` pitch `0.86`).

---

## 5. Inventaire Complet des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/...`) | Source | Affichage `800×360` | Affichage `1280×720` | Usage & Variante |
| :--- | :---: | :---: | :---: | :--- |
| `frames/Deco_LeafSprig_GW2.png` | `256×256` | `32×32 px` | `44×44 px` | Feuilles coin haut-gauche (**Cand A**) |
| `frames/Deco_Sunburst_GW2.png` | `512×512` | `180×180 px` | `240×240 px` | Halo radial derrière le contre (**A & B**) |
| `frames/Btn_GW2_Close.png` | `160×160` | `44×44 px` | `44×44 px` | Bouton fermer encastré (**Cand A**) |
| `icons/Icon_Vague.png` | `256×256` | `14×14 px` | `18×18 px` | Pastille `VAGUE 8` (**A & B**) |
| `icons/Icon_VieJardin.png` | `256×256` | `18×18 px` | `22×22 px` | Bilan `100 % PV (6/6)` (**A & B**) |
| `icons/Icon_BrainCash.png` | `256×256` | `18×18 px` | `22×22 px` | Bilan `+140 $` (**A & B**) |
| `icons/Icon_OrganParts.png` | `256×256` | `18×18 px` | `22×22 px` | Bilan `>= 75 $ (+2 ⚙️)` (**A & B**) |
| `icons/Icon_Hud_Labo.png` | `256×256` | `17×17 px` | `20×20 px` | Icône bouton `Aller au Labo` (**A & B**) |
| `portraits/zombies/Portrait_ZombieBouclier.png` | `256×256` | `42×42 px` | `64×64 px` | Portrait tueur principal (**A & B**) |
| `portraits/zombies/Portrait_ZombieTitanChantier.png` | `256×256` | `14×14 px` | `20×20 px` | Mini badge soutien (**A & B**) |
| `portraits/plants/Portrait_ChampiAcide.png` | `256×256` | `48×48 px` | `72×72 px` | Portrait contre conseillé (**A & B**) |
| `cards_badges/Badge_Rarity_Epique.png` | `256×256` | `18×18 px` | `24×24 px` | Gemme rareté Épique (**A & B**) |
| `cards_badges/Icon_Organ_Core.png` | `256×256` | `13×13 px` | `16×16 px` | Pastille organe `Cœur (CORE)` (**A & B**) |
| `cards_badges/Icon_Elem_Acide.png` | `256×256` | `13×13 px` | `16×16 px` | Pastille élément `ACIDE` (**A & B**) |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | `512×512` | Fond plein | Fond plein | Eau caustique thème Aero (**Cand B**) |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` | `256×256` | `46×46 px` | `68×68 px` | Bulles spéculaires aux coins (**Cand B**) |

---

## 6. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/12-menu-matchmaking.jpg` :** gabarit de modale centrée compacte sur fond flouté, avec 2 gros boutons d'action en pied et bouton `X` ajouté dans le coin supérieur droit.
- **`gw2/08-recompense-sticker.webp` :** mise en page claire en 2 blocs contrastés sur fond sombre + *sunburst* pour valoriser la carte clé sans texte superflu.
- **`bfn/07-selection-personnage-plante.jpg` & `bfn/09-selection-personnage-zombie.webp` :** opposition visuelle nette entre le portrait de menace (gauche) et le héros recommandé + gros CTA or/vert (droite).
