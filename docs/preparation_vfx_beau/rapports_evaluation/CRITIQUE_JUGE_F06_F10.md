# Évaluation Critique Zone par Zone & Verdict Juge Beauté/Fun (VETO) — Familles F06–F10

> **Mode d'audit :** Évaluation indépendante *cold-start* (zéro confiance accordée aux bandeaux `[RETENU]` pré-imprimés sur les planches M3).  
> **Référentiels audités :** `ORIGINAL_REQUEST.md`, `CHARTE_JUICE_VFX_ANIMATIONS.md` (Niveau 4 « Abusé Contrôlé », cible `800×360`), `NOTES-REFERENCES.md` (GW1/GW2/BfN sans copie), fiches `F06`–`F10` (`.md`/`.json`), prototypes `F06_10_WorldVFXProto.luau` & `F06_10_LabAndWeatherProto.luau`, inventaire réel `textures/finales/`, et inspection visuelle des 5 planches `planche_F06_*.png` à `planche_F10_*.png`.

---

## 1. Alertes Transversales Critiques (Avant Décision du Coordinateur)

1. **Bandeaux `[RETENU]` prématurés sur TOUTES les planches (`F06` à `F10`) :**
   - Les 5 planches (`planche_F06_herbe_criarde.png` à `planche_F10_meteo_frutiger_aero.png`) affichent déjà **`NIVEAU 4 • AGENT B [RETENU]`** dans l'en-tête or et **`AGENT B [RETENU] — Spectaculaire lisible`** sur la colonne de droite, avant même le passage du Critique Zone par Zone et du Juge Beauté/Fun.
   - **Action requise :** Retirer ou neutraliser la mention `[RETENU]` sur les en-têtes tant que les VETO ci-dessous (`F07` B, `F09` A & B, `F10` B) ne sont pas corrigés et validés par le Coordinateur.

2. **Références de textures inexistantes dans `textures/finales/` :**
   - `FB_ShockRing_4x4.png` *(utilisée dans `F06_10_WorldVFXProto.luau`, `F06_10_LabAndWeatherProto.luau` et citée sur `planche_F06` / `planche_F08`)* → **ABSENTE** sur disque (le fichier réel est `flipbooks/FB_ShockRingCartoon_4x4.png`).
   - `TR_EnergyRibbon.png` *(utilisée dans `F06_10_WorldVFXProto.luau` l.109 & l.593 et citée sur `planche_F07`)* → **ABSENTE** (les trails réels sont `TR_CleanStreak.png`, `TR_SonicRibbon.png`, `TR_BeamTexture.png`, `TR_AcidTrail.png`, `TR_GelTrail.png`).
   - `FB_CoinBurst_4x4.png` *(utilisée dans `F06_10_WorldVFXProto.luau` l.111 et citée sur `planche_F07`)* → **ABSENTE** (aucun flipbook de ce nom dans `textures/finales/flipbooks/`).
   - `SP_PeaCore_White.png` *(utilisée dans `F10_meteo_frutiger_aero.md` l.47/75 et `F06_10_LabAndWeatherProto.luau` l.115/560 pour `BrainrotCore`)* → **ABSENTE** dans `textures/finales/sprites/`.
   - **Texture existante ignorée dans `F09` :** `flipbooks/FB_JuiceOverdrive_4x4.png` **existe bien** sur disque, mais `F06_10_WorldVFXProto.luau` ne l'importe même pas et utilise `SP_PrismaticGlint_White` / `SP_HealingLeaf` à la place.

3. **Tableau récapitulatif des Scores & Verdicts :**

| Famille | Moy. Agent A | Verdict Juge A | Moy. Agent B | Verdict Juge B | Flag `[RETENU]` prématuré |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **F06 — Herbe Criarde** | `7.18 / 10` | `PASS` | `8.52 / 10` | **`PASS`** *(réserves mineures)* | ⚠️ Oui (`planche_F06` + JSON/MD) |
| **F07 — Récompenses** | `7.72 / 10` | `PASS` | `7.84 / 10` | **`VETO`** *(planche B + proto)* | ⚠️ Oui (`planche_F07` + JSON/MD) |
| **F08 — Labo 3D** | `7.72 / 10` | `PASS` | `8.76 / 10` | **`PASS`** *(sync proto requise)* | ⚠️ Oui (`planche_F08` + JSON/MD) |
| **F09 — Coup de Jus** | `7.06 / 10` | **`VETO`** | `6.98 / 10` | **`VETO`** *(planche B + proto)* | ⚠️ Oui (`planche_F09` + JSON/MD) |
| **F10 — Météo & Frutiger Aero** | `8.18 / 10` | `PASS` | `7.32 / 10` | **`VETO`** *(planche B + proto)* | ⚠️ Oui (`planche_F10` + JSON/MD) |

---

## 2. Évaluation Détaillée Famille par Famille

### F06 — Herbe Criarde Arrachée (`WeedZone` / `WeedScream`)
> **Fichiers inspectés :** `F06_herbe_criarde.md/.json`, `F06_10_WorldVFXProto.luau` (l.117–512), `planche_F06_herbe_criarde.png`.  
> **Flag `[RETENU]` :** ⚠️ En-tête `AGENT B [RETENU]` présent prématurément sur `planche_F06_herbe_criarde.png` et `selected_candidate: "Agent B"` figé dans `F06_herbe_criarde.json`.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A (`/10`) | Agent B (`/10`) | Analyse critique détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `7.0` | `8.8` | **A :** Anticipation hold propre avec `LocalTransparencyModifier = 1` et restauration stricte à `0.0000 st` sur annulation, mais aucun repère visuel de progression pendant le hold. **B :** L'anneau de tension au sol + palier `50 %` de `CramponPousse` (`0.375 s`) rendent la résistance tactile sans texte. **Écarts proto :** `WEED_PROFILES` dans `WorldVFXProto.luau` diverge des specs `F06` (`CramponPousse` à `0.56 s` vert menthe au lieu de `0.75 s` orange, `TruffeRoi` tagué `Legendaire` au lieu de `Brainrot`, `DivaFleur` `0.72 s` vs `0.60 s`). |
| **(b) Projectile / Vol** | `7.2` | `8.2` | **A :** Vrille `0.38 s` fonctionnelle mais sans traînée ni variété entre les 10 herbes. **B :** La spec (`TR_CleanStreak` + flipbooks par herbe + flip couronne `360°` de `TruffeRoi` à `u = 0.45` / `0.171 s` + `SP_PrismaticGlint`) est forte, mais **sur `planche_F06`, le proxy est grossier** (ovale brun nu + triangles blancs plats + polygone jaune opaque sans couronne visible) et le prototype déclenche la bascule de couronne pendant le `Hold` (`p >= 0.45`) au lieu du vol `0.38 s`, tout en omettant `TR_CleanStreak`. |
| **(c) Sol / Anneau** | `7.0` | `8.0` | **A :** Anneau beige lisse un peu fade/générique sur la planche. **B :** Spec `FB_ShockRingCartoon_4x4` cranté excellente, mais sur `planche_F06` l'anneau jaune épais empiète légèrement sur la voie zombie marron : resserrer le diamètre sous le socle d'herbe avec `Transparency >= 0.45`. |
| **(d) Popups / HUD (`800×360`)** | `6.5` | `9.0` | **A :** Empile `3–4` billboards texte par herbe, risquant de saturer le plafond `14` billboards en mode `Léger` lors des combos. **B :** Fusion stricte en **`2` billboards** (`IC_ScreamBurst` + pill compacte `+$ / +⚙️ / COMBO`) qui divise par deux la pression HUD mobile (`0` occlusion boutons). *(À câbler dans `WorldVFXProto` qui sépare encore `burstBillboard` et `cashGui` sans texte cri).* |
| **(e) Arrière-plan / Retour au calme** | `8.2` | `8.6` | **A & B :** `0` fumée opaque, `0 Highlight`, retour au calme `< 1.45 s`, restauration exacte `0.0000 st` garantie sur `Cancel()` / `Destroy()`. |
| **Moyenne** | **`7.18 / 10`** | **`8.52 / 10`** | |

#### Verdict Juge Beauté/Fun (`F06`)
- **Agent A :** **`PASS`** — Propre et sans erreur moteur, mais trop discret visuellement et trop gourmand en billboards sur mobile en combo rapide.
- **Agent B :** **`PASS`** — Concept solide, drôle et lisible sur `800×360` grâce aux `2` billboards fusionnés et aux mécaniques signatures (`CramponPousse 50 %`, `TruffeRoi 45 %`). **Conditions d'amélioration recommandées :** corriger le chemin `FB_ShockRing_4x4` → `FB_ShockRingCartoon_4x4`, synchroniser `WEED_PROFILES` (`0.75 s` Crampon, `Brainrot` TruffeRoi), déplacer le flip couronne `360°` de `TruffeRoi` dans le vol `0.38 s` (`u = 0.45`), et affiner le proxy visuel sur `planche_F06` (couronne visible + anneau contenu hors voie zombie).

---

### F07 — Récompenses (`BrainCash`, `GoldenHarvest`, Orbes `⚙️`, `LootCapsule`)
> **Fichiers inspectés :** `F07_recompenses.md/.json`, `F06_10_WorldVFXProto.luau` (l.515–732), `planche_F07_recompenses.png`.  
> **Flag `[RETENU]` :** ⚠️ En-tête `AGENT B [RETENU]` présent prématurément sur `planche_F07_recompenses.png` alors que la planche B reproduit visuellement le défaut déjà sanctionné sur `B_v1` !

#### Critique Zone par Zone (`/10`)
| Zone | Agent A (`/10`) | Agent B (`/10`) | Analyse critique détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source** | `7.6` | `8.6` | **A :** Orbes propres mais indiscernables sur `planche_F07` (3 boules vertes identiques). **B :** La spec `B_v2` (orbe `⚙️` cyan à double anneau gyroscopique + `GoldenHarvest` doré + `SP_PrismaticGlint`) est claire, mais `WorldVFXProto.luau` ne crée qu'un seul anneau `Cylinder` + un beam `5.2 st` sur `OrganOrb`. |
| **(b) Trajectoire / Faisceau** | `7.8` | `6.2` | **A :** Arc `2.20 st` lisible, mais `TR_AcidTrail` sur Cash est peu logique et la capsule A n'est pas illustrée sur `planche_F07`. **B :** **Défaut majeur sur `planche_F07` et dans `WorldVFXProto` :** malgré le VETO antérieur de `B_v1` sur un faisceau trop large (`3.4 st`), **la planche `planche_F07` montre toujours un énorme pilier jaune plein et opaque** en plein milieu de la scène devant le zombie ! De plus, `WorldVFXProto` utilise `Width0 = 2.2` (au lieu de `1.90` `B_v2`) et référence deux textures inexistantes (`TR_EnergyRibbon` et `FB_CoinBurst_4x4`). |
| **(c) Sol / Anneau** | `7.4` | `8.2` | **A :** Anneau sol simple `0.52 s`. **B :** Mini-anneau de décollage (`0.18 s`) + double anneau capsule (`0.45 s`) cohérents dans la fiche, bien que l'anneau jaune soit très massif autour du pilier sur `planche_F07`. |
| **(d) Popups / HUD (`800×360`)** | `7.5` | `8.4` | **A :** `<= 1.26×` et `isOwner == true` respectés, mais `OrbHudBurst` reste en losanges `Frame` bruts. **B :** La fiche `B_v2` (`1.26×` strict + `IC_CashSpark` `20×20` + 3 glints) vaut `9.4/10`, mais **bug critique dans `WorldVFXProto.luau` (l.644–667)** : le tween lit `hudBadge.Size` à chaque orb sans cache ni anti-double-pulse `0.24 s` ; en rafale d'orbes, les échelles s'additionnent et dépassent le plafond Charte `1.26×` ! |
| **(e) Arrière-plan / Retour au calme** | `8.3` | `7.8` | **A :** Retour au calme `<= 2.50 s`, `<= 5 Highlight`. **B :** `<= 2.50 s` conforme sur papier (`<= 5 Highlight`), pénalisé par l'encombrement opaque du pilier sur la planche B. |
| **Moyenne** | **`7.72 / 10`** | **`7.84 / 10`** | |

#### Verdict Juge Beauté/Fun (`F07`)
- **Agent A :** **`PASS`** — Baseline sain (`isOwner == true`, `<= 1.26×`, `TR_BeamTexture` corrige le `nil`), même si visuellement modeste sur la planche.
- **Agent B :** **`VETO`** — **Droit de veto exercé sur l'état actuel (Planche B + Prototype `WorldVFXProto.luau`) :**
  1. **Régression visuelle sur `planche_F07_recompenses.png` :** le faisceau `LootCapsule` y apparaît comme un pilier jaune épais, opaque et encombrant dans la ligne devant le zombie (répétant visuellement le défaut de `B_v1` déjà rejeté), au lieu d'un faisceau fin (`1.90 -> 0.70 st`) translucide (`0.22 -> 1`) laissant les zombies 100 % visibles.
  2. **Textures fantômes :** `TR_EnergyRibbon.png` et `FB_CoinBurst_4x4.png` (citées sur la planche et dans `WorldVFXProto`) n'existent pas dans `textures/finales/`.
  3. **Bug HUD `<= 1.26×` dans `WorldVFXProto.luau` :** `hudBadge.Size` est tweené sans cache de taille initiale ni anti-double-pulse `0.24 s` (risque de grossissement cumulatif hors Charte).
  - *Note de passage rapide (`B_v3`) :* Passer `TR_EnergyRibbon` → `TR_CleanStreak`, `FB_CoinBurst_4x4` → `SP_PrismaticGlint`, `Width0 = 1.90 -> 0.70`, `UIScale` + debounce `0.24 s`, et re-rendre `planche_F07` avec faisceau fin translucide.

---

### F08 — Labo 3D (`OrganViewportPreview` & `LabFusion` Monde)
> **Fichiers inspectés :** `F08_labo_3d.md/.json`, `F06_10_LabAndWeatherProto.luau` (l.121–377), `planche_F08_labo_3d.png`.  
> **Règle moteur vérifiée :** **`0 ParticleEmitter` dans `ViewportFrame`** strictement respecté dans les specs et nettoyé défensivement dans `LabAndWeatherProto.luau` (l.153–157).  
> **Flag `[RETENU]` :** ⚠️ En-tête `AGENT B [RETENU]` présent prématurément sur `planche_F08_labo_3d.png`.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A (`/10`) | Agent B (`/10`) | Analyse critique détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source (`PreviewWorld`)** | `7.4` | `9.1` | **A :** `0 ParticleEmitter`, micro-tremble `0.06 s` + `Back.Out` sains, mais la planche A montre une pile statique à 4 boules sans `Limbs` ni `Hat` et la spec garde des cylindres pleins traversant la plante. **B :** Cadre acier-ardoise GW2 très réussi sur `planche_F08`, les 6 organes éclatés (`Base` à `Hat`) sont tous lisibles et les anneaux évidés (`VFXMesh_ShockRing`) respectent la silhouette. |
| **(b) Mouvement `WorldModel` / Éjection / Spirale** | `7.8` | `8.9` | **A :** Éjection `Back.In` / entrée `Back.Out` + `0.14 s` squash propres, mais éclats `Block` cubiques peu gracieux. **B :** Éclats 3D étoilés/facettés (`VFXMesh_ImpactBurst`, `10–12` en `Élevé`, `5–6` en `Léger`) très lisibles en capture figée. **Point technique :** `LabAndWeatherProto.luau` utilise encore des `Part` cylindriques/cubiques au lieu de `VFXMesh_ShockRing` / `VFXMesh_ImpactBurst`, et `organPart.Size` ne couvre que les `BasePart` (attention aux organes `Model` multi-parts dans `OrganViewportPreview`). |
| **(c) Sol / Colliers `GraftBridge_*`** | `7.4` | `8.6` | **A :** Transition `Neon` unie `0.18 s`. **B :** Pulse de soudure double-ton (`#27D7FF → #FFD856 → tige` en `0.26 s`) justifie visuellement la greffe d'espèces différentes ; à déclencher aussi à la fin de `PlayCascadeReassemble` dans le prototype et à illustrer sur la planche. |
| **(d) Pilules `ExplodedLabel_*` & HUD (`800×360`)** | `8.4` | `8.7` | **A & B :** `WorldToViewportPoint` + tri/anti-chevauchement (`0.068`), `0` modification de `MachineUI.luau`, CTA `GREFFER / FUSER` et bouton `X` intacts. Sur `planche_F08`, les 6 pilules `ExplodedLabel_*` ne sont pas représentées visuellement dans le cadre B (petite lacune de démonstration). |
| **(e) Monde `LabFusion` / Retour au calme** | `7.6` | `8.5` | **A & B :** `0` flash blanc (`GoldBg`), `cancelSequences()` nettoie si fermeture `< 0.4 s`. En monde `LabFusion`, `LabAndWeatherProto` importe `FB_ShockRing_4x4` (fichier inexistant, réel = `FB_ShockRingCartoon_4x4`) et n'implémente pas encore `VFXMesh_DNAHelix`, `TR_BeamTexture` ni `FB_JuiceOverdrive_4x4` (recette secrète). |
| **Moyenne** | **`7.72 / 10`** | **`8.76 / 10`** | |

#### Verdict Juge Beauté/Fun (`F08`)
- **Agent A :** **`PASS`** — Conforme `0 ParticleEmitter`, propre mais visuellement trop rudimentaire sur la planche.
- **Agent B :** **`PASS`** — Belle composition GW2 sur `planche_F08`, `0 ParticleEmitter` dans `ViewportFrame` respecté, silhouette holo-DNA lisible et fun sans altérer les modèles ni l'UI. **Réserves à corriger avant intégration :** remplacer `FB_ShockRing_4x4` par `FB_ShockRingCartoon_4x4` dans `LabAndWeatherProto`, utiliser des `MeshPart` évidées/facettées (`VFXMesh_ShockRing`/`ImpactBurst`) au lieu des `Cylinder`/`Block` bruts, déclencher le pulse `GraftBridge_*` en fin de cascade, et montrer les 6 pilules `ExplodedLabel_*` sur la planche.

---

### F09 — Coup de Jus / Survoltage (`4.0 s`, `"JB"`)
> **Fichiers inspectés :** `F09_coup_de_jus.md/.json`, `F06_10_WorldVFXProto.luau` (l.735–836), `planche_F09_coup_de_jus.png`.  
> **Contraintes strictes vérifiées :** `0 Highlight` respecté, son existant `Plant_Fertilize` utilisé (`Juice_Activate` bien noté `[RECOMMANDATION FUTURE NON APPLIQUÉE]`), `0` changement stats/gameplay.  
> **Flag `[RETENU]` :** ⚠️ En-tête `AGENT B [RETENU]` présent prématurément sur `planche_F09_coup_de_jus.png` alors que la planche B et le prototype manquent gravement de punch !

#### Critique Zone par Zone (`/10`)
| Zone | Agent A (`/10`) | Agent B (`/10`) | Analyse critique détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Plante** | `6.5` | `6.4` | **A :** Un simple anneau vert au sol sur `planche_F09`, aucune aura visible autour des plantes : trop timide pour 4 s de survoltage. **B :** La fiche `B_v2` promet **`2` anneaux orbitaux évidés inclinés (`±18°`) + `FB_JuiceOverdrive_4x4` + rebond `Motor6D.C0`**, mais **RIEN de cela n'apparaît sur `planche_F09_coup_de_jus.png` ni dans `WorldVFXProto.luau`** ! Sur la planche B, on ne voit que **~11 petits confettis rectangulaires plats** jaune/cyan autour de 3 plantes immobiles, et le prototype omet complètement les anneaux orbitaux et `FB_JuiceOverdrive_4x4` (alors que la texture existe sur disque !). |
| **(b) Projectiles / Traînées boostées** | `6.0` | `5.5` | **A :** Traînées standard inchangées. **B :** La fiche `B_v2` promet **`TR_SonicRibbon` (`WidthScale 1.25`)** sur les projectiles pendant `4 s` pour montrer la cadence `×2.2`, mais **ni la planche `planche_F09` (0 projectile, 0 ruban) ni `WorldVFXProto.luau` ne le montrent ou ne l'implémentent** ! |
| **(c) Sol / Anneau (`0..0.35 s`)** | `7.5` | `7.8` | **A :** Anneau vert unique, lisible mais plat. **B :** Double anneau jaune/cyan propre au sol sur la planche, mais `WorldVFXProto` pointe vers `FB_ShockRing_4x4` (inexistant) au lieu de `FB_ShockRingCartoon_4x4`. |
| **(d) Jauge & HUD (`<= 1.26×`)** | `7.5` | `8.0` | **A :** Pulse bouton `<= 1.08×` sobre. **B :** Pulse `1.12×` + `MiniCompass` conforme `<= 1.26×` sans modifier l'UI (non illustré sur la planche). |
| **(e) Fin propre (`3.75..4.00+ s`) & Budget** | `7.8` | `7.2` | **A :** Coupure `Enabled = false` un peu sèche à `3.75 s`. **B :** La fiche `B_v2` prévoit une contraction des anneaux `0.25 s` + micro-flash de clôture `0.14 s` (`9.4/10` sur papier), mais `WorldVFXProto.luau` fait exactement la coupure sèche d'Agent A (`em.Enabled = false` puis `trove:Destroy()`). De plus, la légende de `planche_F09` affiche **`SP_PrismaticGlint (Eleve 14/s | Leger 6/s)`** par plante (incohérent avec la fiche `10/4` `FB_JuiceOverdrive_4x4`) : sur une parcelle de 10 plantes, `14/s × 10 = 140/s`, dépassant `90 events/s` et le plafond `120` VFX ! |
| **Moyenne** | **`7.06 / 10`** | **`6.98 / 10`** | |

#### Verdict Juge Beauté/Fun (`F09`)
- **Agent A :** **`VETO`** — Trop fade/sobre (`1` anneau sol plat, 0 projectile boosté, 0 arcs électriques) pour incarner les « 4 secondes spectaculaires » exigées par `ORIGINAL_REQUEST.md` (`R4.9`).
- **Agent B :** **`VETO`** — **Droit de veto exercé sur l'état actuel (Planche B + Prototype `WorldVFXProto.luau`) pour manque flagrant de punch et écart critique avec `B_v2` :**
  1. **Visuel de planche pauvre (« confettis plats ») :** `planche_F09_coup_de_jus.png` ne montre ni les 2 anneaux orbitaux inclinés `±18°` (`VFXMesh_ShockRing`), ni les arcs `FB_JuiceOverdrive_4x4`, ni des projectiles à traînée `TR_SonicRibbon`, ni la moindre pose dynamique de tir rapide.
  2. **Prototype incomplet :** `PlayJuiceSurgeSequence` n'implémente pas les anneaux orbitaux, ignore `FB_JuiceOverdrive_4x4.png` (pourtant présent sur disque !), référence `FB_ShockRing_4x4` (inexistant), et coupe brutalement au lieu de jouer la contraction `0.25 s` + flash clôture `0.14 s`.
  3. **Budget multi-plantes (`14/s` sur la planche vs `10/s` en fiche) :** plafonner le taux cumulé par parcelle (`<= 45/s` réparti sur les plantes actives) pour préserver `MAX_CONCURRENT_VFX = 120 / 60`.

---

### F10 — Météo, Ambiance, Catégories & Frutiger Aero
> **Fichiers inspectés :** `F10_meteo_frutiger_aero.md/.json`, `F06_10_LabAndWeatherProto.luau` (l.380–734), `planche_F10_meteo_frutiger_aero.png`.  
> **Flag `[RETENU]` :** ⚠️ En-tête `AGENT B [RETENU]` présent prématurément sur `planche_F10_meteo_frutiger_aero.png` et `AGENT B ... RETENU` dans `F10_meteo_frutiger_aero.md/.json`.

#### Critique Zone par Zone (`/10`)
| Zone | Agent A (`/10`) | Agent B (`/10`) | Analyse critique détaillée |
| :--- | :---: | :---: | :--- |
| **(a) Cœur / Source (`Atmosphere` & Émetteurs)** | `7.8` | `8.2` | **A :** Résout proprement `Texture = ""` sur les 10 météos (`WeatherVisuals.luau` l.509). **B :** Couvre les 10 météos (`6` locales + `4` globales) + `OrageCyberpunk` plafonné à `+0.18 ExposureCompensation` (`0.10 s`, coupé en `Léger`). **Erreur asset :** référence `SP_PeaCore_White.png` pour `BrainrotCore`, fichier inexistant sur disque. |
| **(b) Bulles / Gouttes / Glints Frutiger Aero** | `7.6` | `6.5` | **A :** Filets de pluie cyan nets sur `planche_F10`, lisibles mais sans signature Frutiger Aero (aucune bulle glossy). **B :** **Gros écart sur `planche_F10` et dans `LabAndWeatherProto` :** sur la planche, les bulles ressemblent à **6 grosses sphères pastel mates/opaques** (avec hexagones blancs plats) au lieu de bulles *Frutiger Aero* vitrées, irisées et translucides (`Transparency 0.38..0.75`). De plus, dans `LabAndWeatherProto.luau` (l.640–659), `bubbleLayer` est collé sur `skyAnchor` (`Y = +20`) avec direction par défaut vers le haut (`+Y`), donc les bulles partent au-dessus du cadre caméra `800×360` au lieu de flotter dans la bande haute `Y = 10..15` ! |
| **(c) Sol / Préservation Mat-Velouté (`roughness 0.72–0.92`)** | `9.0` | `6.2` | **A :** Sol herbe/terre 100 % mat-velouté préservé. **B :** **Alerte Mat-Velouté !** Sur `planche_F10`, 4 dalles plates brillantes/plastiques (cyan `Cyberpunk`, gris `Cristal`, vert vif) recouvrent le gazon et le sommet de la plante montre du bruit d'ombrage granuleux. En code, `Cyberpunk` utilise `Enum.Material.Metal` (`Roughness = 0.72`) et `FrutigerAero` `Plastic` sans verrouiller explicitement **`Metalness = 0`** sur le `MaterialVariant` — un `Metal` à `0.72` reste métallique/reflétable sous Roblox ! Et `LabAndWeatherProto` pose seulement une `Part` plate `Transparency = 0.82` avec un attribut dummy `LockedRoughness`. |
| **(d) Popups / HUD / Lisibilité (`800×360`)** | `8.5` | `7.8` | **A :** Aucune occlusion de combat ni HUD. **B :** La règle d'exclusion centrale (`Y = 1.2..6.5`) et la taille mobile `<= 3.8 %` sont excellentes sur papier, mais le calcul de cumul météo (`PluieFrutigerAero` `34/s × 0.65` + `OrageCyberpunk` `26/s` = **`48.1/s`**) dépasse le budget déclaré `<= 34/s` en `Élevé` (il faut plafonner la somme finale à `34/s` en `Élevé` et `15/s` en `Léger`). |
| **(e) Arrière-plan / Retour au calme (`<= 5 s`)** | `8.0` | `7.9` | **A :** Sortie `<= 1.80 s` propre. **B :** Sortie `<= 1.60 s` + fade `Atmosphere` `0.85 s` conforme `< 5.0 s` en fiche, mais `LabAndWeatherProto` n'implémente ni la montée `Atmosphere` (`0.55 s`) ni l'extinction douce (`Enabled = false` avant `trove:Destroy()`). |
| **Moyenne** | **`8.18 / 10`** | **`7.32 / 10`** | |

#### Verdict Juge Beauté/Fun (`F10`)
- **Agent A :** **`PASS`** — Corrige `Texture = ""` proprement et respecte sans faille le rendu mat-velouté du terrain (`9.0/10`), même si l'effet reste sobre.
- **Agent B :** **`VETO`** — **Droit de veto exercé sur l'état actuel (Planche B + `LabAndWeatherProto.luau`) :**
  1. **Risque de rupture du mat-velouté (`0.72–0.92`) :** les dalles sur `planche_F10` font plastique/plat sur la pelouse et `Cyberpunk` (`Enum.Material.Metal` à `0.72`) ne verrouille pas `Metalness = 0` sur son `MaterialVariant`.
  2. **Rendu Frutiger Aero opaque sur `planche_F10` :** les 6 sphères de droite font boules mates opaques au lieu de bulles glossy translucides irisées (`Transparency 0.38..0.75`), et `bubbleLayer` dans le prototype émet vers le haut depuis `Y = +20` (hors écran `800×360`).
  3. **Texture manquante & calcul de débit :** remplacer `SP_PeaCore_White` (absent) par `FB_PeaPop_4x4` / `SP_HealingLeaf`, et corriger l'échelle de cumul Locale+Globale pour ne jamais dépasser `34/s` (`Élevé`) / `15/s` (`Léger`).

---

## 3. Synthèse Décisionnelle pour le Coordinateur

- **Prêts (avec corrections mineures de sync proto/planche) :** **`F06` (Agent B)** et **`F08` (Agent B)**.
- **À corriger impérativement avant sélection (VETO actifs sur Agent B) :**
  1. **`F07` (B_v2 → B_v3) :** Affiner & rendre translucide le faisceau `LootCapsule` sur `planche_F07`, retirer `TR_EnergyRibbon` & `FB_CoinBurst_4x4` (inexistants), passer `Width0 = 1.90`, et corriger le tween `hudBadge.Size` (`UIScale` + debounce `0.24 s`). *(Repli actuel valide : Agent A).*
  2. **`F09` (A & B → B_v3) :** Double VETO actuel — implémenter réellement dans `WorldVFXProto` et sur `planche_F09` les `2` anneaux orbitaux `±18°`, `FB_JuiceOverdrive_4x4.png`, les projectiles sous `TR_SonicRibbon`, la contraction de fin `0.25 s + 0.14 s`, et plafonner le débit par parcelle.
  3. **`F10` (B_v2 → B_v3) :** Retirer `SP_PeaCore_White`, verrouiller `Metalness = 0` + `Roughness 0.72–0.92` sur tous les `MaterialVariant`, re-rendre `planche_F10` avec de vraies bulles glossy translucides à `Y = 10..15` au-dessus d'un sol 100 % mat-velouté, et plafonner le cumul Locale+Globale à `34/s` / `15/s`. *(Repli actuel valide : Agent A).*
