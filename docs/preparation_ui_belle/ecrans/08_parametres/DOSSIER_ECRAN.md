# Dossier Écran 08 — `08_parametres` (*Paramètres & Accessibilité*)

> **Jalon :** M4 (Concurrence d'Agents : **Candidate A** *GW2 Brainrot Premium Fidèle* vs **Candidate B** *Brainrot Pop / Frutiger Aero Assumée*)  
> **Maquettes rendues & inspectées :**
> - `maquettes/candA.html` → [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candA_desktop_1280x720.png)
> - `maquettes/candB.html` → [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candB_desktop_1280x720.png)

---

## 1. Hiérarchie Visuelle (`P1 → P4`) & Ergonomie Mobile `800×360`

La grille en **2 colonnes fixes** permet d'afficher **100 % des réglages sans aucun défilement** ni sur `800×360` ni sur `1280×720`, tout en garantissant des cibles tactiles **`>= 44×44 px`** sur tous les contrôles principaux (`Mute`, `-`, `+`, `Élevé`, `Léger`, `Réinitialiser`, `X`).

| Priorité | Zone / Élément | Rôle dans la lecture | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :-: | :--- | :--- | :--- | :--- |
| **P1** | **Sélecteur Qualité VFX (`Élevé` / `Léger`) + Impact** | Choix visuel dominant (jaune-or actif) + impact explicite (`0 secousse · particules ×0.48 · 60 VFX max`). | Boutons segmentés `Gold`/`Slate` + encart inset `#14202E`. | Gélules rondes `Gold`/`Aero` + barre impact aqua `#47F0C8`. |
| **P2** | **Mute Global + 3 Volumes Tactiles** | `🔊 Son Activé`, `Musique 50 %`, `Effets 3D SFX 80 %`, `Interface UI 80 %` avec gros `- / +` (`44×44 px`). | Bouton vert `#49C652`, pistes vertes, curseurs or carrés biseautés. | Bouton `Aqua #47F0C8`, pistes cyan-aqua, curseurs sphériques lumineux. |
| **P3** | **Volet Accessibilité** | `Symboles Renforcés (Daltons)` (`ACTIVÉ`), `Taille Texte Mobile` (`NORMAL / GRAND`), `Réduction Flashs & Secousses`. | Lignes `#182839` + puces `Gold`/`Slate`. | Lignes verre `#091C2C/86%` + pilules `Gold`/`Aero`. |
| **P4** | **Bannière conseil mobile + `Réinitialiser`** | `Mobile : mode Léger dispo si < 28 FPS` (jamais forcé au lancement) + `↺ Réinitialiser par défaut`. | Pilule conseil or dans header + bouton ardoise plein cadre. | Pilule verre or dans header + bouton gélule verre plein cadre. |

---

## 2. Identité Graphique, Typographies, Raretés & Éléments

- **Typographies vérifiées (`>= 10.5 px` sur `800×360`, v2 réparée) :**
  - Titre header : `13.5–14 px` (`800×360`) / `20 px` (`1280×720`).
  - Libellés volumes, sous-labels VFX & Accessibilité : `10.5–11 px` (`800×360`) / `11–13.5 px` (`1280×720`) — `0` texte `< 10 px`.
  - Pourcentages (`50 %`, `80 %`) : `11 px` (`800×360`) / `13.5 px` (`1280×720`) en `Arial Black` / `GothamBlack` or `#FFD859`.
  - **100 % des cibles tactiles `>= 44 px` en `800×360` et `1280×720` :** `Btn_GW2_Close` (`44×44 px`), `MUTE GLOBAL` (`44 px` H), `- / +` (`44×44 px`), `Élevé / Léger` (`44 px` H), les `3` bascules Accessibilité (`44 px` H en grille 3 colonnes mobile), et `Réinitialiser par défaut` (`44 px` H).
  - **Icônes :** emojis OS remplacés par `Icon_OrganParts.png`, `Icon_CoupDeJus.png`, `Icon_Hud_Quetes_Codex.png`, `Icon_OrbeSolaire.png`, `Badge_Rarity_Rare.png`, `Btn_GW2_Close.png` et pictogrammes SVG vectoriels nets.
- **Conformité Charte Juice & Daltonisme :**
  - Le mode **Daltons / Symboles Renforcés** rappelle explicitement la règle du Design System (forme + icône + mot).
  - La bascule **VFX Léger** indique exactement les plafonds de `CHARTE_JUICE_VFX_ANIMATIONS.md` (`0` secousse caméra, particules `×0.48`, `60` VFX simultanés max).

---

## 3. Les 7 États UI Documentés (A & B)

| État | Candidate A (*GW2 Premium*) | Candidate B (*Frutiger Aero*) |
| :--- | :--- | :--- |
| **1. `normal`** | Boutons `- / +`, `Réinitialiser` et options inactives en `Slate #33495F`. | Gélules verre `#123A58/92%` bordées `#D9F7FF`. |
| **2. `sélectionné`** | Option active (`Élevé (Niv. 4)`, `Daltons ACTIVÉ`) en `Gold #FFD859` encre `#261606`. | Gélule `Gold` lumineuse + ombre `#B87A14`. |
| **3. `désactivé`** | Quand `Mute = true`, les 3 pistes passent en opacité `0.58` + tag `"Muet actif"`. | Idem : pistes passent en `#0E263A/78%` avec raison visible. |
| **4. `cooldown`** | Anti-spam `0.35 s` debounce + fenêtre anti-race `0.85 s` après drag curseur (aucun blocage visuel). | Idem côté curseur aqua. |
| **5. `verrouillé`** | Non bloquant (tous paramètres accessibles dès V1), sauf mode debug réservé. | Idem. |
| **6. `alerte`** | Lorsque `Mute = true`, bouton passe en `Danger #D04448` `"🔇 SON : COUPÉ (MUET)"` + pilule conseil mobile or. | Gélule rouge `#D84852` + halo d'alerte doux. |
| **7. `récompense`** | Non applicable (retour positif vert `#49C652` sur `Son Activé` / confirmation reset). | Retour aqua `#47F0C8` sur `Son Activé`. |

---

## 4. Animations UI & Sons Recommandés (Sans Intégration)

### Animations UI (`CHARTE_JUICE_VFX_ANIMATIONS.md`)
- **`pop` (`0.22 s`, `Back.Out`) :** ouverture de `SettingsPanel` (`scale 0.82 → 1.0`).
- **`slide` (`0.20 s`, `Quad.Out`) :** apparition douce de la pilule/bannière `LowPerfBanner` si FPS `< 28`.
- **`bounce` (`0.16 s`, `Back.Out`) :** enfoncement `+3 px` Y sur `- / +` et bascule `Élevé ↔ Léger`.
- **`retour au calme` (`0.14 s`, `Quad.Out`) :** fin de drag curseur (`ScrollingEnabled = true`) et fermeture propre sans résidu.

### Sons UI recommandés
- **Ouverture / Fermeture :** `UI_Open` (`Lab_Open`) / `UI_Close` (`UI_Tab` pitch `0.86`).
- **Clic `- / +` ou changement VFX :** `UI_Tab` (`rbxassetid://138104035028198`) — joue instantanément pour tester le niveau `UI` ou `SFX` en direct.
- **Mute / Réinitialiser :** `UI_Click` (`rbxassetid://89896672375569`).

---

## 5. Inventaire Complet des Assets Nano Banana 3 Utilisés

| Asset (`assets_nano_banana_3/finaux/...`) | Source | Affichage `800×360` | Affichage `1280×720` | Usage |
| :--- | :---: | :---: | :---: | :--- |
| `frames/Deco_LeafSprig_GW2.png` | `256×256` | `26×26 px` | `38×38 px` | Feuilles décoratives coin haut-gauche (**Cand A**) |
| `frames/Btn_GW2_Close.png` | `160×160` | `44×44 px` | `44×44 px` | Bouton fermer `X` encastré (**Cand A & B v2**) |
| `icons/Icon_OrganParts.png` | `256×256` | `18×18 px` | `22×22 px` | Badge engrenage header (**Cand B v2**) |
| `icons/Icon_CoupDeJus.png` | `256×256` | `15×15 px` | `15×15 px` | Icône ligne Effets 3D SFX (**Cand B v2**) |
| `icons/Icon_Hud_Quetes_Codex.png` | `256×256` | `15×15 px` | `15×15 px` | Icône ligne Interface UI (**Cand B v2**) |
| `icons/Icon_OrbeSolaire.png` | `256×256` | `16×16 px` | `16×16 px` | Icône section Qualité VFX (**Cand B v2**) |
| `cards_badges/Badge_Rarity_Rare.png` | `256×256` | `16×16 px` | `16×16 px` | Icône Symboles Daltons (**Cand B v2**) |
| `frutiger_aero/Bg_Frutiger_CausticWater.png` | `512×512` | Fond plein | Fond plein | Eau caustique thème Aero (**Cand B**) |
| `frutiger_aero/Deco_Frutiger_Bubbles.png` | `256×256` | `40×40 px` | `64×64 px` | Bulles spéculaires coin (**Cand B**) |

*(Note technique : les jauges, curseurs, commutateurs et boutons `-`/`+` utilisent des primitives CSS/9-slice vectorisées alignées sur `Panel_GW2_Steel` / `Panel_GW2_Inset` / `Panel_Frutiger_Glass` pour garantir des biseaux nets à toute taille tactile.)*

---

## 6. Références *Garden Warfare* Transposées (Sans Copie)

- **`gw1/12-menu-matchmaking.jpg` :** modale centrée compacte encadrée d'acier brossé sur fond de pelouse assombrie.
- **`gw2/12-menu-options-hub.webp` :** association claire de l'engrenage `⚙️` pour les options et boutons larges à fort contraste.
- **`bfn/01-carte.jpg` :** indicateurs d'état actifs par soulignement/remplissage jaune-or franc sur fond marine profond.
