# Évaluation Multi-Agents — `09_tutoriel` (*Tutoriel & Mini-Objectifs*)

> **Évaluateur :** Gate 2 Shard 2 (`teamwork_reviewer` — Agent Critique + Agent Juge Beauté/Clarté + Sélection Coordinateur)  
> **Cycle :** Re-vérification Gate 2 après réparation ciblée M4 de **`Candidate A`** (`v1` archivée dans `rejetes/` avec `candB`)  
> **Maquettes inspectées :** `candA_mobile_800x360.png`, `candA_desktop_1280x720.png` (réparées) + `candB_*` (archivées) + `DOSSIER_ECRAN.md`  
> **Verdict final écran :** **✅ VALIDÉ** (Gagnant final : **`Candidate A`** — *Tous les vetos levés*)

---

## 1. Contrôle de Levée des Vetos (Passe 1 → Passe 2)

| Ancien défaut bloquant (Passe 1) | Preuve de réparation vérifiée (Passe 2) | Statut |
| :--- | :--- | :---: |
| `▶ LANCER VAGUE` à `30 px` (`38 px` desktop) et `Passer` à `28 px` | `btn-wave-cta` relevé à **`44 px` mobile / `46 px` desktop** et `btn-skip` (`Passer`) relevé à **`44 px`**. | ✅ Levé |
| 4 micro-textes à `9.5 px` en `800×360` | Plancher strict relevé à **`10.5 px`** sur tout l'écran (`0` texte `< 10 px`). | ✅ Levé |
| Note meta `"Shop, Bonus & Menu masqués pendant 60 s"` | Supprimée de l'UI joueur : HUD de démarrage épuré naturellement. | ✅ Levé |
| Double bandeau empilé touchant le haut de la pelouse | `Mini-Boussole` déplacée en coin haut-droit libre (`.mini-compass-corner`), pelouse `5×9` 100 % dégagée sous le bandeau `3/4`. | ✅ Levé |
| Badge `+1 ⚙️` débordant hors de la tuile `Labo` | Pastille `.labo-inner-top` intégrée **strictement à l'intérieur** de la tuile `Labo` (`overflow: hidden`). | ✅ Levé |

---

## 2. Agent Critique — Notes Finales /10 Zone par Zone

| Zone évaluée | Candidate A (*Réparée*) | Candidate B (*Archivée*) | Observations finales |
| :--- | :---: | :---: | :--- |
| **En-tête (TopBar + Bandeau Tuto + Mini-Boussole)** | **9,0 / 10** | 6,0 / 10 | `LANCER VAGUE` (`44/46 px`) et `Passer` (`44 px`) bien dimensionnés ; bandeau `1 2 [3/4] 4` sur 1 ligne sans troncature ; `Mini-Boussole` calée en haut à droite sans chevaucher. |
| **Contenu principal (Pelouse 5×9 & Faisceau 3D)** | **9,0 / 10** | 5,5 / 10 | Pelouse verte saine et lisible, 3 colonnes futures assombries, faisceau doré-vert fluide vers `Case libre · Pose ici` + fantôme `Pisto-Sigma`. |
| **Cartes / Contrôles (Colonne gauche `Labo`)** | **8,5 / 10** | 6,0 / 10 | Tuile `Labo` (`68×74 px` mobile) avec badge `+1 ⚙️` bien contenu dedans et callout `✨ Labo Prêt !` clair (légère proximité visuelle avec l'avatar `Toi` en `800×360`, sans chevauchement de texte). |
| **CTA / Pied (Hotbar & Safe Areas)** | **9,0 / 10** | 8,0 / 10 | Hotbar 3 emplacements (`54×62 px` mobile) centrée, sélection `Pisto-Sigma` surélevée or, zones `Joystick` et `Saut` 100 % libres. |
| **Lisibilité Mobile `800×360` vs Desktop `1280×720`** | **9,0 / 10** | 5,5 / 10 | `0` texte `< 10 px` (`min 10.5 px`), toutes cibles `>= 44 px`, centre pelouse dégagé. |
| **Moyenne finale** | **8,9 / 10** | **6,2 / 10** | **Hausse +1,7 pts** — aucune régression détectée. |

---

## 3. Agent Juge Beauté & Clarté + Sélection Finale

- **Verdict Juge Beauté & Clarté (`Candidate A`) : `VALIDÉ`** — Onboarding doux, clair, non intrusif, fidèle au jardin cartoon et parfaitement exploitable au pouce en `800×360`.
- **Sélection Coordinateur Finale :** **`Candidate A` (*GW2 Brainrot Premium*)**. (`Candidate B` et `candA_v1` restent archivées dans `rejetes/`).
- **Références *Garden Warfare* citées & transposées (sans copie PvZ) :**
  - `gw1/02-hud-combat.jpg` & `bfn/04-hud-objectifs.png` : HUD léger aux 4 bords laissant l'aire de jeu 100 % libre, avec guidage directionnel concis.
  - `gw1/10-menu-principal.jpg` : badge d'appel vif (`OPEN ME!` → `Labo Prêt ! +1 ⚙️`) vers l'action clé.
  - `gw2/03-hud-vague.jpg` & `bfn/06-hud-niveau.jpg` : anneau cible doré au sol et suivi d'objectif contrasté.
