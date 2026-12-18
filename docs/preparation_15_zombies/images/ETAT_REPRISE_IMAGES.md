# État Exact & Point de Reprise — Images des 15 Nouveaux Zombies

> **Dernière mise à jour (pause quota #2) :** 16/12/2026 à 22h48 *(quota `gemini-nano-banana-3` épuisé : `HTTP 429 RESOURCE_EXHAUSTED`, réinitialisation annoncée dans `~4h45m`, soit vers **`03h35`**)*  
> **Total généré et vérifié par SHA256 :** **`101 / 258` images PNG uniques (`0` doublon, `0` copie déguisée)** + **`15 / 15` `fiche_variations.md` à jour**.  
> **Progression de cette session (22h35 → 22h48) :** **`+61` nouvelles images uniques générées**, bouclant **100 % des 5 premiers zombies (`01` à `05`)** à **`17 / 17` chacun** !  
> **Règle respectée à 100 % :** Arrêt propre immédiat dès le blocage de quota, aucune modification du jeu, des plans officiels, du code, ni de `Jardin1212`.

---

## 1. Bilan Exact par Zombie (Vérifié sur Disque + SHA256)

| # | Dossier | PNG uniques | Fiche | Vues déjà générées (100 % uniques) | Vues restantes à générer |
| :-: | :--- | :---: | :---: | :--- | :--- |
| **01** | `01_ZombieInfirmier` | **17 / 17** ✅ | ✅ | Toutes (`01` à `17`) | **0** |
| **02** | `02_ZombieCatapulte` | **17 / 17** ✅ | ✅ | Toutes (`01` à `17`) | **0** |
| **03** | `03_ZombieParkour` | **17 / 17** ✅ | ✅ | Toutes (`01` à `17`) | **0** |
| **04** | `04_ZombieBelier` | **17 / 17** ✅ | ✅ | Toutes (`01` à `17`) | **0** |
| **05** | `05_ZombieChefMetal` | **17 / 17** ✅ | ✅ | Toutes (`01` à `17`) | **0** |
| **06** | `06_ZombieBarilTox` | **4 / 17** | ✅ | `01, 03, 04, 05` | **13** : `02, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17` |
| **07** | `07_ZombieCryo` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **08** | `08_ZombieRoller` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **09** | `09_ZombieRuche` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **10** | `10_ZombieAspiCash` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **11** | `11_ZombieMiroir` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **12** | `12_ZombieTambour` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **13** | `13_ZombieFumee` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **14** | `14_ZombieGigogne` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **15** | `15_ZombieTitanChantier` | **1 / 17** | ✅ | `01_principal_3q_avant.png` | **16** : `02` à `17` |
| **—** | **Planches comparatives 5×5** | **3 / 3** ✅ | — | `01_a_05`, `06_a_10`, `11_a_15` | **0** |
| | **TOTAL** | **101 / 258** | **15/15** | **5 zombies complets (`01`..`05`) + `06` (`4/17`) + `07..15` maîtres + `3/3` planches** | **`157` vues restantes** |

---

## 2. Retouches Mineures Optionnelles Repérées (0 Vue Bloquante)

Aucune des **`101` images générées** n'est bloquante pour la 3D. Seules 4 retouches optionnelles de priorité basse (à faire seulement *après* les `157` vues manquantes) sont notées :
1. `01_ZombieInfirmier/07_vue_dessus.png` : plongée ~65° au lieu d'un 90° strict.
2. `01_ZombieInfirmier/17_planche_variations_ABC.png` : chapeaux B/C légèrement différents de `15`/`16` (garder `15`/`16` comme référence 3D pour `Hat`).
3. `02_ZombieCatapulte/08_pose_attente.png` : unique en SHA256 mais posture proche de `01` (à accentuer penchée en arrière si retouchée).
4. `06_ZombieBarilTox/05_vue_profil_droit.png` : unique et propre mais angle 3/4 avant droit (~45°–50°) au lieu d'un profil 90° strict.

---

## 3. Prompt Prêt pour Reprendre Exactement au Même Endroit (Dès ~03h35 ou Demain Matin)

```text
Reprends exactement la génération des 157 images manquantes des 15 nouveaux zombies avec le /swarm selon `docs/preparation_15_zombies/images/ETAT_REPRISE_IMAGES.md` et `docs/preparation_15_zombies/PROMPTS_IMAGES_15_ZOMBIES.md` :
- Déjà terminés et validés (101/258 PNG uniques SHA256, 0 doublon) : les 3 planches comparatives (`01_a_05`, `06_a_10`, `11_a_15`), les 15 maîtres (`01` à `15`), les 5 premiers zombies complets (`01_ZombieInfirmier` à `05_ZombieChefMetal` = 17/17 chacun) et `06_ZombieBarilTox` (`01, 03, 04, 05`).
- À générer maintenant par lots doux de 5 appels parallèles (en passant toujours le maître `01_principal_3q_avant` du zombie comme référence unique, 0 doublon SHA256, zéro modification hors `docs/preparation_15_zombies/`) :
  1. Finir `06_ZombieBarilTox` (`02, 06..17` = 13 vues) → `@lot-2` vérifie et passe `fiche_variations.md` en Complet.
  2. Compléter `07_ZombieCryo`, `08_ZombieRoller`, `09_ZombieRuche` (`02..17` chacun ; sur `09_ZombieRuche`, verrouiller 2 gants jaunes complets) → `@lot-3` vérifie et met à jour les fiches.
  3. Enchaîner `10` à `15` (`02..17` chacun) → `@lot-4` et `@lot-5` mettent à jour les fiches, puis `@qa-planches` fait l'audit global final.
- Si le quota bloque à nouveau, arrête proprement sans forcer et mets à jour `ETAT_REPRISE_IMAGES.md`.
```
