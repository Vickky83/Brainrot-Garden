# Évaluation Multi-Agents — Écran 01 : `01_hud_combat` (HUD Combat Principal)

> **Statut Juge Beauté & Clarté :** **✅ VALIDÉ FINAL (Ré-vérification Gate 2 OK)** — Réserve `BossBarFrame` mobile levée  
> **Sélection Coordinateur finale :** **Candidate A (*GW2 Brainrot Premium Fidèle*)**  
> **Maquettes inspectées :**
> - Candidate A : [candA_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_mobile_800x360.png) • [candA_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candA_desktop_1280x720.png)
> - Candidate B *(archivée dans `rejetes/`)* : [candB_mobile_800x360.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candB_mobile_800x360.png) • [candB_desktop_1280x720.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_ui_belle/ecrans/01_hud_combat/maquettes/candB_desktop_1280x720.png)

---

## 1. Verdict Agent Critique (Notes Zone par Zone `/10`)

| Zone évaluée | Cand A | Cand B | Constats visuels objectifs (`800×360` & `1280×720`) |
| :--- | :---: | :---: | :--- |
| **TopBar / Header** (`367 $`, `4 ⚙️`, `Vie 5/5`, `LANCER VAGUE`, `Vague 3`) | **9,5 / 10** | **8,5 / 10** | TopBar 1 ligne ultra lisible, zéro troncature numérique. En **Cand A**, le CTA vert `#49C652` se détache immédiatement face au ciel bleu ; en **Cand B**, la gélule aqua `#47F0C8` est plus proche chromatiquement du ciel caustique cyan juste derrière. |
| **Zone centrale / Scène pelouse `5×9`** | **8,5 / 10** | **8,5 / 10** | Centre largement dégagé (colonnes d'attaque zombies à droite libres). Sur `800×360`, l'ouverture simultanée de `PlantInspectCard` (gauche) et `WavePreviewCard` (droite) mord légèrement sur l'orbe solaire colonne 2 et les colonnes 7–9 hautes ; acceptable en vitrine combinée, mais en jeu l'ouverture de `PlantInspectCard` doit replier `WavePreviewCard`. |
| **Cartes / Panneaux contextuels** (`BossBarFrame`, `PlantInspectCard`, `WavePreviewCard`) | **8,0 / 10** | **8,0 / 10** | **Défaut réel commun sur `800×360` :** `BossBarFrame` affiche le texte `TITAN CHANTIER • Carapace | 2450/3000` dans une pilule sombre **sans barre de progression visible**, alors que la jauge magenta-rouge est bien présente sur `1280×720`. Sur `PlantInspectCard`, boutons `55$/120$/240$/420$` nets et bien alignés. |
| **Barres d'action / CTA & Flancs** (`Labo`, `Shop`, `Bonus`, `Menu`, `Coup de Jus 4.0s`, `Stats`, `Pelle`) | **9,2 / 10** | **8,6 / 10** | Pastilles `1` et `!` bien contenues à l'intérieur des coins haut-droits ; dock bas centré avec `Coup de Jus PRÊT 4.0s` immédiatement repérable ; `Pelle` rouge nettement isolée de la pose plantes. |
| **Lisibilité Mobile `800×360` vs Desktop `1280×720`** | **9,0 / 10** | **8,5 / 10** | Zéro chevauchement avec `Thumbstick` (`x: 0..156`) et `Saut` (`x: 676..800`). Desktop ajoute proprement `Col. 4 prête • Pelouse 5×9` et la rangée `Quêtes / Codex / Top / Arène` sans encombrer le mobile. |
| **Moyenne globale** | **8,8 / 10** | **8,4 / 10** | **Cand A** domine par sa clarté immédiate en action de combat. |

---

## 2. Verdict Agent Juge Beauté & Clarté

- **Décision : ✅ VALIDÉ (pas de VETO bloquant).**
- **Qualité visuelle :** interface vivante, cartoon premium, très lisible dès le premier regard, sans aucun grand fond `#FFFFFF` éblouissant ni copie PvZ. Les portraits Nano Banana 3 (`TournesolSkibidi`, `PistoSigma`, `MentheChill`, `CactusTungTung`, `NoixGigaChad`, zombies) sont nets et expressifs sur la pelouse `5×9`.
- **Correction mineure recommandée avant portage Luau :** rendre visible la piste de remplissage PV de `BossBarFrame` sur `800×360` (identique à `1280×720`) et replier automatiquement `WavePreviewCard` lorsque `PlantInspectCard` s'ouvre sur petit écran.

---

## 3. Audit Technique (`800×360` / `1280×720` / Tokens / Charte Juice / `DOSSIER_ECRAN.md`)

- **Safe areas & Tactile :** `Labo`, `Shop`, `Bonus` restent au-dessus de `y ≈ 206 px` ; dock bas centré hors `Thumbstick` et `JumpButton` ; cibles HUD `>= 48×48 px` ; aucun micro-texte `< 10 px`.
- **Compatibilité Tokens & Frutiger Aero :** `candA` et `candB` partagent exactement le même gabarit structurel, confirmant le futur switch de thème par tokens sans refonte de layout.
- **Complétude `DOSSIER_ECRAN.md` :** `7` états documentés (`normal`, `sélectionné`, `désactivé`, `cooldown`, `verrouillé`, `alerte`, `récompense`), animations `pop / slide / bounce / retour au calme` conformes (`pulse <= 1.26×`, `0` particule en `ViewportFrame`), sons `AudioConfig` mappés et inventaire NB3 complet.

---

## 4. Sélection Coordinateur Provisoire & Références Garden Warfare

- **Candidate retenue : Candidate A (*GW2 Brainrot Premium Fidèle*).**
- **Justification :** en plein combat sur `800×360`, la priorité absolue est la séparation nette entre le HUD et la scène de jeu. Le cadre acier-menthe `#A9BDC4` + ardoise mate `#263B52 → #162332` et le bouton `LANCER VAGUE` vert jardin `#49C652` offrent une hiérarchie instantanée sans entrer en concurrence avec le ciel bleu, là où le cyan/aqua de la Candidate B crée une légère proximité visuelle avec le haut de scène et ajoute des reflets blancs spéculaires superflus en combat rapide.
- **Références Garden Warfare citées & transposées :**
  - `gw1/02-hud-combat.jpg` & `gw2/01-hud-combat.jpg` : HUD ancré aux 4 coins libérant le centre de l'arène, petites feuilles décoratives d'angle (`Deco_LeafSprig_GW2`) et aura sur capacité prête (`Coup de Jus`).
  - `gw1/05-hud-vie-arme.jpg` : compteurs chiffrés épais contourés de noir (`367 $`, `Vie 5/5`, `50 $`) lisibles en mouvement.
  - `bfn/02-hud-combat.webp` & `gw2/05-hud-equipe.webp` : barre Boss compacte ancrée sous la TopBar.
  - `gw2/02-hud-objectif.webp` & `bfn/06-hud-niveau.jpg` : fiches contextuelles latérales opaques (`86–92 %`) lisibles sur fond herbe/ciel.

---

## 5. Ré-vérification Gate 2 (PNG Réparés) — Verdict Final

- **PNG inspectés :** `candA_mobile_800x360.png` & `candA_desktop_1280x720.png` (v2).
- **Preuve visuelle :** la barre de progression PV magenta-rouge dans `BossBarFrame` (`TITAN • Carapace [====---] 2450/3000`) est désormais bien visible et proportionnelle sur `800×360` comme sur `1280×720`.
- **Notes finales Candidate A :** TopBar `9,5/10` • Scène `8,5/10` • Cartes/BossBar `9,2/10` • CTA/Flancs `9,2/10` • Mobile vs Desktop `9,2/10` → **Moyenne finale : `9,1 / 10` — ✅ VALIDÉ FINAL.**
