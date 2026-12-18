# Dossier Écran 01 — `01_hud_combat` (HUD Combat Principal)

> **Périmètre :** TopBar (`BrainCash`, `Organes ⚙️`, `Vie Jardin 5/5`, `LANCER VAGUE`, `Vague 3`, `Mini-Boussole`), barre Boss (`BossBarFrame`), navigation gauche (`Labo`, `Shop`, `Bonus`), `PlantInspectCard` (paliers `55/120/240/420 $`), droite (`☰ Menu`, `WavePreviewCard`), dock bas (`Coup de Jus 4 s`, cartes plantes rapides, `Stats`, `Pelle 50 %`), zones sûres `DynamicThumbstick` & `JumpButton`.  
> **Maquettes rendues :**
> - Candidate A (*GW2 Brainrot Premium Fidèle*) : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_desktop_1280x720.png)
> - Candidate B (*Brainrot Pop / Frutiger Aero Assumée*) : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle & Dégagement du Centre

| Priorité | Élément | Rôle dans la lecture | Ancrage & Dégagement |
| :-: | :--- | :--- | :--- |
| **P1** | **TopBar (`367 $`, `4 ⚙️`, `Vie 5/5`, `LANCER VAGUE`, `Vague 3`)** | État vital + CTA de rythme | Bande supérieure `y: 4..54 px` (`800×360`, CTA `44 px` de haut) / `y: 12..80 px` (`1280×720`) sur **1 seule ligne**. |
| **P2** | **Dock bas (`Coup de Jus 4.0s` + Cartes + `Stats`/`Pelle`)** | Actions tactiques immédiates | Centré entre `x: 164..668` (`800×360`) : **zéro chevauchement** avec `DynamicThumbstick` (`0..156`) ni `JumpButton` (`676..800`). |
| **P3** | **Flancs (`Labo/Shop/Bonus` à gauche, `☰ Menu` + `WavePreviewCard` à droite)** | Navigation & anticipation | Colonne gauche `top: 56 px`, tuiles `44×44 px` finissant à **`y = 196 px`** (**`0 px` dans `DynamicThumbstick`** `y >= 212`) ; pastilles `1`/`!` en encre `#121E2A` sur `#FFD859` (`>= 10:1`). |
| **P4** | **Contextuel (`BossBarFrame`, `PlantInspectCard`)** | Affiché uniquement quand actif | `BossBarFrame` mince sous TopBar avec jauge PV remplie visible sur `800×360` ; `PlantInspectCard` à boutons `40–44 px` (`gap 6 px`) finissant `<= 206 px`. |

- **Pelouse `5×9` libre :** plus de **65 % du centre** (et 100 % des colonnes d'approche zombie `4..9`) reste dégagé sur `800×360`, et **~78 %** sur `1280×720`.

---

## 2. Identité Graphique & Composants (Candidate A vs Candidate B)

| Critère | Candidate A — *GW2 Brainrot Premium* | Candidate B — *Brainrot Pop / Frutiger Aero* |
| :--- | :--- | :--- |
| **Surfaces & Cadres** | Dégradé ardoise marine (`#263B52 → #162332`), bordure acier-menthe `#A9BDC4` (`3 px`), rivets d'angle et brin de feuilles `Deco_LeafSprig_GW2`. | Verre dépoli aquatique (`rgba(14,43,66,0.86)` + `backdrop-filter: blur(10px)`), double bordure spéculaire `#D9F7FF`, reflet *Aqua Gloss* supérieur et bulles `Deco_Frutiger_Bubbles`. |
| **Boutons CTA & Actions** | `LANCER VAGUE` vert jardin (`#49C652` / lip `#247D2C`, encre `#09240D`). Tuiles ardoise `#33495F`, badge prêt `#FFD859`, `Pelle` rouge `#D04448`. | Gélule aqua brillante (`#47F0C8` / lip `#0A7E66`, encre `#062638`) avec halo lumineux cyan ; tuiles verre bleu océan à biseau `#0068B5`. |
| **Typographies (`800×360` / `1280×720`)** | `GothamBlack` (`Montserrat 900`) : compteurs `16 / 22 px`, CTA `13 / 17 px`, cartes `11 / 14 px` ; `BuilderSans` : tags `10–11 / 12–13 px` (`TextTruncate = None`). | Identique (gabarits pixel-compatibles sans refonte), contour sombre `#071B2C` (`1.5–2 px`) garantissant un ratio WCAG ≥ 10:1 même sur ciel lumineux. |
| **Raretés & Éléments** | Cartes rapides avec pastille élément (`Icon_Elem_Neutre`, `Icon_Elem_Gel`), sélection or `#FFD859` + surélévation `-6 à -8 px`. | Idem + lueur cyan/or autour de `Coup de Jus` et bordure magenta néon `#FF5EE0` sur `BossBarFrame`. |

---

## 3. Les 7 États UI Documentés

| État | Application sur `01_hud_combat` (Cand A & Cand B) |
| :--- | :--- |
| **1. `normal`** | Cartes Hotbar (`Tournesol 50$`, `Menthe 90$`, `Cactus 160$`), boutons `Shop` et `☰ Menu` sur plaque standard ardoise/verre. |
| **2. `sélectionné`** | Carte `Pisto-Sigma 80 $` surélevée (`-6/-8 px`) avec cadre `#FFD859` épais + bouton `Stats` actif or + tuile pelouse `(3,2)` encadrée d'or. |
| **3. `désactivé`** | Boutons d'amélioration `PlantInspectCard` (`PV 240$`, `Or 420$`) ou carte trop chère passent en `surface.muted` (`opacité 0.58`) dès que `BrainCash < coût`. |
| **4. `cooldown`** | Après activation de `Coup de Jus (4.0s)`, la jauge bascule en voile cyan descendant `0 → 100 %` et le bouton `LANCER VAGUE` affiche `Vague en cours`. |
| **5. `verrouillé`** | Colonnes `7–9` de la pelouse `5×9` teintées en vert sombre ; badge `Auto-Vague` verrouillé avant Vague 3 avec mention `Vague 3`. |
| **6. `alerte`** | `BossBarFrame` magenta/rouge (`TITAN CHANTIER • 🛡️ Carapace`), tag `⚠️ Carapace` dans `WavePreviewCard`, `Vie Jardin` passe orange à `2/5` et rouge à `1/5`. |
| **7. `récompense`** | Pastilles or `1` sur `Labo` et `!` sur `Bonus` (strictement à l'intérieur des tuiles), bouton `COUP DE JUS PRÊT 4.0s` illuminé cyan-or. |

---

## 4. Animations UI Recommandées (Charte Juice Niveau 4 — Sans Intégration)

- **`pop` (`0.22 s`, `Back Out`) :** ouverture de `PlantInspectCard` à la sélection d'une plante sur la grille et apparition de `BossBarFrame` (`scale 0.82 → 1.0`, `0` particule dans `ViewportFrame`).
- **`slide` (`0.20 s`, `Quad Out`) :** déploiement latéral de `WavePreviewCard` et du tiroir `☰ Menu` (`translateX +24 px → 0`).
- **`bounce` (`0.16 s`, `Back Out`) :** arrivée des orbes `$`/`⚙️` sur la TopBar (pulse strictement plafonné à **`<= 1.26×`**), soulèvement `-8 px` de la carte Hotbar sélectionnée.
- **`retour au calme` (`0.14 s`, `Quad Out`) :** extinction nette de l'aura `Coup de Jus` après `4.0 s` et fermeture fluide de `PlantInspectCard` (`scale = 1.0`, `flash = 0`).

---

## 5. Sons UI Recommandés (Sans Intégration — `AudioConfig`)

- `LANCER VAGUE` → **`Wave_Start`** (`UI_Click` au tap).
- `Labo` / `Shop` / `Bonus` / `☰ Menu` → **`UI_Open`** (fallback `Lab_Open` `103938840474921`).
- Sélection carte Hotbar / `PlantInspectCard` → **`UI_SelectCard`** (`138104035028198`).
- Amélioration locale (`55/120/240/420 $`) → **`UI_Buy`** (ou **`UI_Locked`** / `UI_Error` si fonds insuffisants).
- Activation `Coup de Jus` → **`UI_RewardPop`** + SFX burst électrique dédié (futur cue `Juice_Activate`).
- Arrivée orbe solaire sur TopBar → **`UI_OrbLand`** (`Orb_Collect` avec combo pitch `+0.035`).
- Apparition `BossBarFrame` / `Vie <= 2` → **`UI_AlertDanger`** (`Boss_Arrival`).

---

## 6. Inventaire des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/`) | Source | Taille Source | Affichage `800×360` | Affichage `1280×720` | Usage / Variante |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `icons/Icon_BrainCash.png` | NB3 | `256×256` | `26×26` | `32×32` | Compteur TopBar `$` (A & B) |
| `icons/Icon_OrganParts.png` | NB3 | `256×256` | `26×26` | `32×32` | Compteur TopBar `⚙️` (A & B) |
| `icons/Icon_VieJardin.png` | NB3 | `256×256` | `24×24` | `32×32` | Vie Jardin `5/5` (A & B) |
| `icons/Icon_Vague.png` | NB3 | `256×256` | `22×22` | `24×24` | Badge `Vague 3` (A & B) |
| `icons/Icon_CoupDeJus.png` | NB3 | `256×256` | `22×22` | `30×30` | Jauge `Coup de Jus 4.0s` (A & B) |
| `icons/Icon_Hud_Labo.png`, `_Shop.png`, `_Bonus.png`, `_Quetes_Codex.png` | NB3 | `256×256` | `22×22` | `30×30` | Tuiles nav gauche + outil `Stats` |
| `icons/Icon_Tool_Pelle.png`, `Icon_OrbeSolaire.png` | NB3 | `256×256` | `22×22` / `32×32` | `30×30` / `32×32` | Outil `Pelle` + orbe sur pelouse |
| `cards_badges/Icon_Boss_Mondial.png` | NB3 | `256×256` | `18×18` | `22×22` | Icône `BossBarFrame` |
| `cards_badges/Icon_Elem_Neutre.png`, `Icon_Elem_Gel.png` | NB3 | `256×256` | `13×13` | `15×15` | Pastilles éléments sur cartes rapides |
| `portraits/plants/Portrait_{TournesolSkibidi,PistoSigma,MentheChill,CactusTungTung,NoixGigaChad}.png` | NB3 | `256×256` | `34×34` | `48×48` | Cartes Hotbar + acteurs pelouse + `Inspect` |
| `portraits/zombies/Portrait_{ZombieBasique,ZombieBouclier,ZombieParkour}.png` | NB3 | `256×256` | `16×16` / `46×46` | `22×22` / `66×66` | `WavePreviewCard` + zombies sur pelouse |
| `frames/Deco_LeafSprig_GW2.png` | NB3 | `256×256` | `22×22` | `24×24` | Accent végétal coin TopBar **(Cand A)** |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` | NB3 | `256×256` | `22–28 px` | `28–32 px` | Grappes bulles spéculaires **(Cand B)** |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | NB3 | `512×512` | Fond ciel | Fond ciel | Reflets caustiques ciel **(Cand B)** |

---

## 7. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/02-hud-combat.jpg` & `gw2/01-hud-combat.jpg` :** HUD réparti aux 4 coins laissant le centre pelouse libre, plaques acier-menthe rivetées avec petites feuilles aux coins (Cand A), et aura radiale sur capacité prête (`Coup de Jus`).
- **`gw1/05-hud-vie-arme.jpg` :** Chiffres épais contourés de noir (`367 $`, `Vie 5/5`, `50 $`) lisibles même devant explosions et projectiles.
- **`bfn/02-hud-combat.webp` & `gw2/05-hud-equipe.webp` :** `BossBarFrame` mince et contrastée ancrée juste sous la TopBar, sans bloquer le champ de vision.
- **`gw2/02-hud-objectif.webp` & `bfn/06-hud-niveau.jpg` :** Panneaux latéraux (`WavePreviewCard`, `PlantInspectCard`) posés sur fond ardoise/verre opaque à `86–92 %` pour survivre sur ciel/herbe très lumineux.
