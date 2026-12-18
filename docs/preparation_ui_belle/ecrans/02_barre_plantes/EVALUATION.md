# Évaluation Multi-Agents — Écran 02 : `02_barre_plantes` (Barre de Plantes / Hotbar & Outils)

> **Statut Juge Beauté & Clarté :** **✅ VALIDÉ FINAL (Ré-vérification Gate 2 OK)** — Micro-polishes levés (`Rebirth 1` / `⚡ BRAIN.`, marges `800×360`)  
> **Sélection Coordinateur finale :** **Candidate B (*Brainrot Pop / Frutiger Aero Assumée*)**  
> **Maquettes inspectées :**
> - Candidate A *(archivée dans `rejetes/`)* : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candA_desktop_1280x720.png)
> - Candidate B : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_desktop_1280x720.png)

---

## 1. Verdict Agent Critique (Notes Zone par Zone `/10`)

| Zone évaluée | Cand A | Cand B | Constats visuels objectifs (`800×360` & `1280×720`) |
| :--- | :---: | :---: | :--- |
| **Mini TopBar** (`255 $`, `4 ⚙️`, bandeau `Pose sélectionnée`) | **9,2 / 10** | **9,4 / 10** | Lisible, nette, zéro troncature ; l'encadré et le reflet supérieur de **Cand B** s'intègrent avec une très belle finition. |
| **`SeedInfoCard` (Pancarte plante sélectionnée)** | **7,8 / 10** | **9,4 / 10** | **Différence décisive :** en **Cand A**, le bois `#CC945C` posé sur la pelouse verte offre un contraste plus modeste (`5,21:1`) et le badge `● ÉPIQUE` prend un contour or ambigu ; en **Cand B**, la plaque verre sombre `#0E2B42/92%` atteint `13,92:1` de contraste et affiche un badge **`● ÉPIQUE` violet fidèle**, nettement plus lisible en coup d'œil sur `800×360`. |
| **Cartes Hotbar (`8` cartes + `7` états)** | **8,5 / 10** | **8,8 / 10** | Surélévation `-8 px` + `✓` très clairs ; cooldown `4.2s RECHARGE` + barre cyan exemplaire ; badge `-45 $` net. **Défauts mineurs communs :** la pilule `Rebirth 1` sur `Dragonfruit Oméga` mord partiellement sur le libellé `⚡ BRAIN.` dessous, et sur `800×360` le tag `x.65` de la carte `Hybride` touche presque le bord droit. |
| **Barres d'action (`HotbarFilterBar` + 4 Outils épinglés)** | **8,6 / 10** | **9,2 / 10** | En **Cand B**, les gélules arrondies `Tout (8) / Graines / Hybrides / Outils` et `Arrosoir / Engrais / Stats / Pelle` créent une séparation visuelle plus fluide et dynamique avec le dock rectangulaire des cartes. |
| **Lisibilité Mobile `800×360` vs Desktop `1280×720`** | **8,4 / 10** | **8,7 / 10** | Sur `800×360`, aucun chevauchement tactile avec `Stick` et `Saut`, mais l'écart entre les bords bas de `Tout (8)` / `Pelle` et les arcs hauts des cercles `Stick` / `Saut` reste serré (~4–6 px) — prévoir un léger resserrement horizontal de ~6 px par côté en intégration. |
| **Moyenne globale** | **8,5 / 10** | **9,1 / 10** | **Cand B** apporte une vraie supériorité de contraste et de finition tout en restant 100 % lisible. |

---

## 2. Verdict Agent Juge Beauté & Clarté

- **Décision : ✅ VALIDÉ (Candidate B retenue).**
- **Qualité visuelle :** très vivante, cartoon premium, expressive, zéro `#FFFFFF` éblouissant, zéro copie PvZ. Les 7 états UI sont immédiatement compréhensibles sans lire une infobulle.
- **Polish mineur recommandé avant intégration :**
  1. Remonter légèrement le cadenas/pilule `Rebirth 1` sur la carte `Dragonfruit Oméga` pour laisser `⚡ BRAIN.` 100 % lisible en bas de carte.
  2. Ajouter `3 px` de marge droite au badge `x.65` sur `800×360`.
  3. Donner `4–6 px` d'air latéral supplémentaire entre `HotbarFilterBar` / `Pelle` et les cercles `Stick` / `Saut` sur `800×360`.

---

## 3. Audit Technique (`800×360` / `1280×720` / Tokens / Charte Juice / `DOSSIER_ECRAN.md`)

- **Accessibilité & Redondance :** chaque carte combine couleur + style de bordure + gemme NB3 + libellé textuel (`● COMMUN`, `◆ RARE`, `⬢ ÉPIQUE`, `✦ LÉGEND.`, `🧬 HYBRIDE`, `⚡ BRAIN.`) et chaque élément combine icône NB3 + pastille + texte (`GEL`, `FEU`).
- **Tactile & Nombres :** `TextTruncate = None`, chiffres prix/cooldown en `GothamBlack` épais, cibles `>= 44 px`.
- **Complétude `DOSSIER_ECRAN.md` :** 7 états, animations (`bounce -8 px`, `pop`, `slide`, `retour au calme`), sons `AudioConfig` et inventaire NB3 complets.

---

## 4. Sélection Coordinateur Provisoire & Références Garden Warfare

- **Candidate retenue : Candidate B (*Brainrot Pop / Frutiger Aero Assumée*).**
- **Justification :** sur `02_barre_plantes`, Candidate B surclasse nettement Candidate A sur la lisibilité réelle en jeu grâce à sa `SeedInfoCard` sur plaque sombre translucide (`13,92:1` vs `5,21:1` sur bois), à la justesse chromatique de son badge `● ÉPIQUE` violet, et à ses gélules de filtres/outils qui séparent clairement la barre de contrôle du rang de cartes.
- **Références Garden Warfare citées & transposées :**
  - `bfn/03-hud-capacites.jpg` : voile sombre de cooldown + décompte central géant `4.2s` impossible à confondre avec le coût `$`.
  - `gw2/06-boutique-stickers.jpg` : redondance stricte des raretés et jamais par couleur seule.
  - `bfn/07-selection-personnage-plante.jpg` & `bfn/08-selection-personnage-citron.jpg` : carte active surélevée et encadrée d'or (`-8 px`), filtre actif doré détaché.
  - `gw2/12-menu-options-hub.webp` : plaque sombre haute lisibilité à bordure nette pour les infos contextuelles (`SeedInfoCard`).

---

## 5. Ré-vérification Gate 2 (PNG Réparés) — Verdict Final

- **PNG inspectés :** `candB_mobile_800x360.png` & `candB_desktop_1280x720.png` (v2).
- **Preuves visuelles :**
  - Sur `Dragonfruit Oméga`, la pilule `Rebirth 1` est remontée proprement au centre de la carte et laisse `⚡ BRAIN.` 100 % lisible en bas de carte.
  - Sur `800×360`, la carte `Hybride` (`52 $`) est propre sans débordement latéral (`x.65` conservé en `1280×720`), et les barres de filtres/outils dégagent les zones `Stick` et `Saut`.
- **Notes finales Candidate B :** Mini TopBar `9,4/10` • `SeedInfoCard` `9,4/10` • Cartes Hotbar `9,3/10` • Barres filtres/outils `9,2/10` • Mobile vs Desktop `9,0/10` → **Moyenne finale : `9,3 / 10` — ✅ VALIDÉ FINAL.**
