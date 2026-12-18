# Synthèse Finale des Sélections Multi-Agents — 10 Écrans (*Brainrot Garden*)

> **Jalon :** `M5 / M6` — Sélection Coordinateur Finale post-Gate 2  
> **Références vérifiées :** [EVALUATION.md ×10](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/) • [TECH_AUDIT_800x360.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/TECH_AUDIT_800x360.md) • [DESIGN_SYSTEM.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/design_system/DESIGN_SYSTEM.md)  
> **Résolutions validées :** Mobile-first **`800×360`** & Desktop **`1280×720`** (rendus Edge Headless inspectés visuellement)

---

## 1. Vue d'Ensemble des Résultats (`10 / 10` Validés)

- **Bilan global :** **`10 / 10` écrans validés** sans aucun veto bloquant restant après la ré-vérification **Gate 2**.
- **Répartition des gagnants :**
  - **6 écrans sur Thème A (`gw2_brainrot_premium`) :** `01_hud_combat`, `03_boutique`, `06_game_over`, `07_recompenses`, `09_tutoriel`, `10_ecrans_futurs`.
  - **4 écrans sur Thème B (`frutiger_aero`) :** `02_barre_plantes`, `04_labo`, `05_codex`, `08_parametres`.
- **Moyenne de qualité finale des 10 gagnantes :** **`9,01 / 10`** (de `8,7/10` à `9,4/10`), **0** texte `< 10 px` en `800×360`, **0** image cassée (`89/89` PNG valides), **0** grand fond `#FFFFFF`, **0** collision `DynamicThumbstick` / `JumpButton`.

---

## 2. Tableau Récapitulatif des 10 Écrans (`01` à `10`)

| # | Écran | Gagnant | Thème | Note finale | Captures PNG `800×360` & `1280×720` | Références GW1 / GW2 / BFN transposées (sans copie PvZ) |
| :-: | :--- | :---: | :---: | :---: | :--- | :--- |
| **01** | **`01_hud_combat`**<br>*HUD Combat Principal* | **Cand A** | `A` | **9,1 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_desktop_1280x720.png) | `gw1/02-hud-combat.jpg`, `gw2/01-hud-combat.jpg` (HUD 4 coins + centre libre + feuilles d'angle + aura capacité), `gw1/05-hud-vie-arme.jpg` (compteurs épais), `bfn/02-hud-combat.webp` (`BossBar`), `gw2/02-hud-objectif.webp` / `bfn/06-hud-niveau.jpg` (fiches latérales opaques). |
| **02** | **`02_barre_plantes`**<br>*Hotbar & Outils* | **Cand B** | `B` | **9,3 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/02_barre_plantes/maquettes/candB_desktop_1280x720.png) | `bfn/03-hud-capacites.jpg` (voile cooldown + secondes géantes), `gw2/06-boutique-stickers.jpg` (raretés redondantes), `bfn/07-selection-personnage-plante.jpg`, `bfn/08-selection-personnage-citron.jpg` (carte active `-8 px`), `gw2/12-menu-options-hub.webp` (plaque sombre `SeedInfoCard`). |
| **03** | **`03_boutique`**<br>*Catalogue 21 Plantes* | **Cand A** | `A` | **9,0 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/03_boutique/maquettes/candA_desktop_1280x720.png) | `bfn/12-boutique-legendaire.jpg` (vitrine *Sunburst* sans fond blanc), `gw2/07-boutique-packs.webp` (monnaies + timer rotation alignés en tête), `bfn/07-selection-personnage-plante.jpg`, `gw2/11-personnalisation-details.jpg` (Master-Detail + verrouillage explicite `🔒 Rebirth 1`). |
| **04** | **`04_labo`**<br>*Organ Lab 3D (6 Organes)* | **Cand B** | `B` | **9,3 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candB_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/04_labo/maquettes/candB_desktop_1280x720.png) | `gw1/06-selection-personnage.jpg` (liste verticale gauche + sujet 3D + stats), `gw2/09-personnalisation.jpg`, `gw2/10-personnalisation-carte.jpg` (socle central + deltas avant/après), `bfn/10-selection-personnage-sportif.jpg` (6 organes français complets sans troncature). |
| **05** | **`05_codex`**<br>*Codex & Herbier (7 Onglets)* | **Cand B** | `B` | **9,4 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candB_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/05_codex/maquettes/candB_desktop_1280x720.png) | `bfn/01-carte.jpg`, `bfn/08-selection-personnage-citron.jpg` (7 onglets sur 1 ligne), `gw2/06-boutique-stickers.jpg`, `gw2/11-personnalisation-details.jpg` (silhouettes mystère `???` + barre progression), `gw2/10-personnalisation-carte.jpg`, `bfn/07-selection-personnage-plante.jpg` (Vue Éclatée 3D + 4 thèmes). |
| **06** | **`06_game_over`**<br>*Débriefing Pédagogique* | **Cand A** | `A` | **8,9 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/06_game_over/maquettes/candA_desktop_1280x720.png) | `gw1/12-menu-matchmaking.jpg` (modale centrée compacte + 2 CTA en pied), `gw2/08-recompense-sticker.webp` (*Sunburst* sur `Contre Conseillé`), `bfn/07-selection-personnage-plante.jpg`, `bfn/09-selection-personnage-zombie.webp` (face-à-face menace vs contre). |
| **07** | **`07_recompenses`**<br>*Orbes, Capsules & Coffre* | **Cand A** | `A` | **8,9 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/07_recompenses/maquettes/candA_desktop_1280x720.png) | `gw1/09-boutique-cartes.jpg`, `gw2/08-recompense-sticker.webp` (cartes vedettes sur *Sunburst* + plateau sombre), `gw2/06-boutique-stickers.jpg` (monnaies TopBar + géométrie raretés), `bfn/05-reward-o-tron.webp` (théâtralité skippable en 1 tap). |
| **08** | **`08_parametres`**<br>*Audio 3D, VFX & Accessibilité* | **Cand B** | `B` | **8,7 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candB_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/08_parametres/maquettes/candB_desktop_1280x720.png) | `gw1/12-menu-matchmaking.jpg` (modale centrée sur fond assombri), `gw2/12-menu-options-hub.webp` (engrenage dédié + larges commandes contrastées), `bfn/01-carte.jpg` (états actifs or `#FFD859` sur fond marine profond). |
| **09** | **`09_tutoriel`**<br>*Onboarding 4 Étapes* | **Cand A** | `A` | **8,9 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/09_tutoriel/maquettes/candA_desktop_1280x720.png) | `gw1/02-hud-combat.jpg`, `bfn/04-hud-objectifs.png` (HUD léger aux bords + guidage concis 1 ligne), `gw1/10-menu-principal.jpg` (callout `Labo Prêt ! +1 ⚙️`), `gw2/03-hud-vague.jpg`, `bfn/06-hud-niveau.jpg` (anneau doré au sol). |
| **10** | **`10_ecrans_futurs`**<br>*Boss Coop, Ligues, Concours, Aero* | **Cand A** | `A` | **8,7 / 10** | [800×360](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candA_mobile_800x360.png) • [1280×720](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/10_ecrans_futurs/maquettes/candA_desktop_1280x720.png) | `gw1/03-hud-score-capacites.jpg`, `gw2/05-hud-equipe.webp` (barre Boss coop + classement ligue), `gw1/06-selection-personnage.jpg`, `bfn/07-selection-personnage-plante.jpg` (podium encadré or), `gw2/07-boutique-packs.webp`, `bfn/12-boutique-legendaire.jpg` (chronos & récompenses). |

---

## 3. Résumé des Candidates Rejetées & Boucles de Veto Levées

Toutes les candidates rejetées ainsi que les `v1` pré-réparation sont archivées avec leur motif exact dans `ecrans/*/rejetes/` (`MOTIF_REJET.md` dans chacun des 10 dossiers).

### 3.1 Pourquoi l'autre candidate a été écartée sur chaque écran
- **Rejets `Cand B` (sur `01`, `03`, `06`, `07`, `09`, `10`) :**
  - `01_hud_combat` : gélule aqua `#47F0C8` trop proche chromatiquement du ciel caustique derrière la TopBar + bruit spéculaire en action rapide.
  - `03_boutique` : icône `🛒` quasi invisible sur `#47F0C8` + liserés aqua constants atténuant la lecture des bordures de rareté (`Rare`, `Épique`, `Brainrot`).
  - `06_game_over` : bouton `X` CSS rond générique, cadre cyan sur `Champi Acide` (*Épique*) et disparition de la pelouse `5×9` sous l'eau caustique.
  - `07_recompenses` : portraits sous-dimensionnés (`46 px` mobile), `X` CSS générique, textes `< 10 px`, jargon visible (`≤1.26×`, `arc 2.20 st`).
  - `09_tutoriel` : superposition caustique donnant un effet « pelouse inondée », CTA `26–28 px`, micro-textes `9.5 px` et note développeur visible.
  - `10_ecrans_futurs` : `Btn_Frutiger_AquaPill.png` doublé d'une bordure CSS floue, phrase récompense concours amputée et jargon fichier/WCAG dans le quadrant `(d)`.
- **Rejets `Cand A` (sur `02`, `04`, `05`, `08`) :**
  - `02_barre_plantes` : `SeedInfoCard` sur bois (`5,21:1`) moins lisible sur l'herbe verte que la plaque sombre Frutiger (`13,92:1`), contour or ambigu sur `● ÉPIQUE`.
  - `04_labo` : présentation fonctionnelle mais moins évocatrice qu'une cuve holographique bio-tech eau/verre autour de `HoloPedestal_GW2`.
  - `05_codex` : **veto maintenu** — collision réelle dans le pied de grille `800×360` (`SynergiesRecettes 3/6 ???` collés sans espace).
  - `08_parametres` : **veto** — débordement du bouton `Réinitialiser par défaut` hors de la colonne droite en `800×360`, bascules `26 px`, abus d'emojis OS génériques.

### 3.2 Boucle d'itération & levée des vetos (Passe 1 → Gate 2)
9 écrans sur 10 (`01..05` et `07..10`) ont fait l'objet d'une **passe de réparation ciblée** (les `v1` ayant été archivées dans `rejetes/v1_cand*.{html,png}`), tandis que `06_game_over` a passé le contrôle dès la première passe :
1. **`01_hud_combat` (`Cand A`) :** barre de progression PV magenta-rouge restaurée dans `BossBarFrame` sur `800×360` ; `Bonus` remonté hors `DynamicThumbstick` (`y <= 206`) ; `.notif-dot` (`1`/`!`) réparé de `1.30:1` → **`12.68:1`**.
2. **`02_barre_plantes` (`Cand B`) :** pilule `Rebirth 1` remontée pour dégager `⚡ BRAIN.`, badge `x.65` dégagé en mobile, barre recentrée entre `x: 164..668` (`16/16` cibles `>= 44×44 px`, zéro collision `Thumbstick` / `JumpButton`).
3. **`03_boutique` (`Cand A`) :** veto levé — `Bomba Brainrot` complet (`ZONE • 1 650 $`), gemme rareté dégagée du tag `-20%`, budget démo cohérent (`1 480 $`), `Dragonfruit Oméga` sans collision cadenas, suppression de `• •` et des `$` orphelins en `1280×720`.
4. **`04_labo` (`Cand B`) :** veto levé — recalibrage CSS de `.lab-body` et `.exploded-arena` sur `>= 1100 px` supprimant le clipping de `48 px` sur `Bras / Cactus Nv.4` en `1280×720`.
5. **`05_codex` (`Cand B`) :** suppression du double point (`⬢ ÉPIQUE • NEUTRE • RAFALE`), contraste `#062638` sur `Vue Éclatée (6)`, `#E0B0FF` (`>= 5.5:1`) sur `ÉPIQUE` et footer espacé proprement.
6. **`07_recompenses` (`Cand A`) :** veto levé — plancher texte `>= 10.5 px`, `btn-close` & `skip-pill` `>= 44 px`, portraits agrandis (`78 px` → `168 px`), retrait du jargon spec (`≤1.26×`, `2.20 st`).
7. **`08_parametres` (`Cand B`) :** veto levé — bascules Accessibilité passées à `44 px` en grille 3 colonnes, `.seg-s` à `10.5 px`, bouton `Réinitialiser` contenu (`44 px`), remplacement des emojis OS par icônes NB3 + `Btn_GW2_Close.png`.
8. **`09_tutoriel` (`Cand A`) :** veto levé — `LANCER VAGUE` & `Passer` à `>= 44 px`, textes `>= 10.5 px`, suppression de la note meta développeur, `Mini-Boussole` déplacée en coin haut-droit, badge `+1` contenu dans `Labo`.
9. **`10_ecrans_futurs` (`Cand A`) :** veto levé — plancher `10.5 px`, boutons de vote `46×44 px` / `49×44 px`, CTA `(d)` `48 px` avec `Btn_Frutiger_AquaPill.png` sans double bordure, vraie mini-scène Frutiger Aero sans jargon technique.

---

## 4. Note d'Harmonisation des Thèmes A (`gw2_brainrot_premium`) & B (`frutiger_aero`)

Constat clé de la sélection : **6 gagnantes sont en Thème A (`01, 03, 06, 07, 09, 10`)** et **4 gagnantes sont en Thème B (`02, 04, 05, 08`)**. En production, mélanger sans règle deux esthétiques différentes sur un même écran (ex. HUD `01` en acier-menthe + Hotbar `02` en verre Frutiger Aero) créerait une couture visuelle visible.

**Stratégie d'harmonisation recommandée dans le Design System ([DESIGN_SYSTEM.md §2](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/design_system/DESIGN_SYSTEM.md)) :**
1. **Un seul moteur de gabarits et d'ergonomie :** les 10 écrans gagnants partagent déjà la même hiérarchie (`Panel`, `Inset`, `Slot`, `Btn`, `WoodOrPlaque`) et les mêmes contraintes Gate 2 (`>= 44 px`, `>= 10.5 px`, `TextTruncate.None`).
2. **Thème global unifié configurable (`UIThemeAssets.ACTIVE_THEME`) :**
   - Par défaut au lancement : **`gw2_brainrot_premium` (Thème A)** pour **toute la boucle HUD + Modales**, en y **importants les meilleures décisions ergonomiques trouvées par `Cand B`** sur `02`, `04`, `05`, `08` (plaque sombre `SeedInfoCard` à `13,92:1` avec contour violet fidèle sur `ÉPIQUE`, onglets gélules sur 1 ligne, grille 3 colonnes d'accessibilité `44 px`).
   - En option globale ou contextuelle (dans `SettingsUI` : sélecteur `Thème UI : GW2 Premium / Frutiger Aero`, ou sur les écrans bio-tech Labo/Codex si souhaité par Victoria) : **`frutiger_aero` (Thème B)** applique à chaud la plaque sombre océan `#0E2B42/86%`, les bordures `#D9F7FF`, les reflets *Aqua Gloss* et les bulles NB3 sur l'ensemble des 10 écrans, **sans jamais superposer `Bg_Frutiger_CausticWater` sur la pelouse `5×9` en combat**.
