# Guide de Playtest Muet — 5 Inconnus (Brainrot Garden)

> **But :** Observer **5 personnes qui ne connaissent pas le jeu**, **sans rien leur expliquer**, pendant 10 à 15 minutes chacune (PC + au moins 2 sur téléphone), afin de repérer les vrais blocages d'ergonomie, de compréhension et d'économie entre `t = 0 s` et la **Vague 5**.

---

## 1. Les 3 Règles d'Or du Playtest Muet

1. **Ne rien expliquer au départ.** Dis simplement : *« Essaie ce jeu Roblox et dis tout haut ce que tu penses. Je ne peux pas t'aider, c'est pour voir ce qui n'est pas clair. »*
2. **Ne jamais donner la réponse** si la personne hésite 5–10 secondes : note **exactement** où son regard ou son doigt se bloque (HUD, Hotbar, Labo, Boutique, parcelle).
3. **Noter les chiffres bruts** dans la grille ci-dessous (en complément de `PlaytestTelemetryService` qui enregistre automatiquement les temps dans les logs serveur / `AnalyticsService`).

---

## 2. Grille d'Observation (5 Testeurs)

| Métrique à observer | Cible | Testeur 1 | Testeur 2 | Testeur 3 | Testeur 4 | Testeur 5 |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Appareil** (PC / iOS / Android) | ≥ 2 mobiles | | | | | |
| **Temps vers 1re plante posée** | `< 20 s` | | | | | |
| **Temps vers Vague 1 lancée** | `< 35 s` | | | | | |
| **Temps vers 1re greffe (`ORGAN LAB`)** | **`< 90 s`** | | | | | |
| **A posé son 1er hybride sur la pelouse ?** | Oui (`5/5`) | | | | | |
| **A compris à quoi servent les `⚙️ Organes` ?** | Oui (`≥ 4/5`) | | | | | |
| **Bouton `Passer` le tuto cliqué ?** | Minoritaire | | | | | |
| **Vague atteinte en 10 min** | `Vague 3–5` | | | | | |
| **Ressenti Cash V1→V5** *(Bloqué / Juste bien / Trop riche)* | Juste bien | | | | | |
| **Gros point de blocage UI / 3D** | `0` bloquant | | | | | |

---

## 3. Questions à Poser UNIQUEMENT À LA FIN (2 min)

1. *« En une phrase, c'est quoi le but du jeu ? »* → Vérifier si la promesse *« fabriquer sa plante monstre pièce par pièce »* ressort naturellement.
2. *« Quel moment t'a le plus amusé ? Quel moment t'a frustré ou ralenti ? »*
3. *« Est-ce que tu avais l'impression d'avoir assez (ou trop) d'argent et de pièces d'organes ? »*

---

## 4. Seuils de Correction Rapide (`GameConfig.luau`)

- **Si ≥ 2/5 dépassent `120 s` avant la 1re greffe :** renforcer le contraste de la flèche/bandeau Étape 3 ou ouvrir un toast plus explicite à la fin de Vague 1.
- **Si ≥ 2/5 se sentent bloqués en Cash entre V2 et V4 :** augmenter `WAVE_CLEAR_BONUS_PER_WAVE` (`12 → 16`) ou baisser `PARCEL_TIERS[2].cost` (`175 → 150`).
- **Si ≥ 2/5 manquent de `⚙️ Organes` avant V5 :** ajouter `+1 ⚙️` en récompense de la Vague 1 (`GetWaveOrganPartsReward`) ou réduire le prix du Pack Organes en Boutique.
- **Si ≥ 3/5 trouvent le jeu trop facile / trop riche :** réduire `AMBIENT_ORB_VALUE` (`10 → 8`) ou augmenter `hpMultiplier` des Vagues 3–5 de `+10 %`.
