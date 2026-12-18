# Synthèse Consolidée des Rejets & Vetos du Juge Beauté (`M1C`)

> **Objet :** Archive d'audit complète de toutes les candidates rejetées (Agent A, Agent B pré-refonte, approches techniques non conformes) et de toutes les boucles **Veto du Juge Beauté/Personnalité → Refonte** sur le lot **`M1C`** (`ZombieBasique`, `Herbes Criardes`, `7 Moments Spéciaux`).  
> **Principe :** Garder une trace exacte des erreurs écartées pour empêcher toute régression sur les lots futurs (`15` plantes, `24` zombies, `10` herbes, `Frutiger Aero`).

---

## 1. Tableau Consolidé des Vetos du Juge Beauté (Boucles Veto → Refonte)

| Domaine / État | Candidate Veto | Timings Concernés | Cause Exacte du Veto (Beauté / Biomécanique / Technique) | Refonte Validée & Gain Obtenu |
| :--- | :--- | :--- | :--- | :--- |
| **`ZombieBasique` — `déplacement` (`Walk`)** | **A** *(Walk symétrique)* & **B1** *(Tango hystérique)* | **A :** `1.0667 s` symétrique<br>**B1 :** `0.78 s`, `±14°` roll `Pelvis`, `±28°` bras | **Double veto :** **A** est trop athlétique/symétrique (bras et foulées quasi parallèles, zéro boiterie). **B1** génère un tangage latéral excessif (`±14°`) qui fait décoller/patiner les pieds et transforme le zombie en pantin sans poids mort. | **B2 (`Walk_V2`, `1.133 s`) :** boiterie asymétrique `56%/44%`, `UpperArm.L +68°` / `R +48°` cassé, épaule gauche affaissée `-5°` roll, pas droit franc (`44°` genou) vs pas gauche traînant (`28°`). |
| **`Herbes Criardes` — `arrachage`** | **A** *(Linéaire plat)* & **B1** *(Saisie éjectée + vrille aveugle)* | **A :** hold `0.35 s`, envol sans stretch<br>**B1 :** hold `±0.45 st` + saut `0.45 st`, vrille `22 rad/s` | **Double veto :** **B1** déplace trop le pivot pendant le hold (`±0.45 st`), sortant de la zone tactile sur mobile `800×360`, et sa vrille `22 rad/s` sans squash rend l'herbe illisible. **A** manque d'effet « bouchon qui saute » (`0` stretch, `0` anneau terre). | **B2 (`WeedPull_V2`) :** hold borné (`±0.085 st`, tassement `-0.05→+0.15 st`, reset strict **`0.0000 st`** sur annulation) + clone client en stretch `1.32×` (`u<0.25`) + vrille lisible `13 rad/s` (`0.38 s`) + shrink pré-pop. |
| **`Moment Spécial 2` — `Greffe Labo 3D`** | **A** *(Swap froid)* & **B1** *(Particules Viewport + swap sec)* | **A :** sortie `0.22 s`, réassemblage simultané `0.34 s`<br>**B1 :** swap `0 s`, réassemblage `0.18 s` | **Double veto (Technique + Beauté) :** **B1** utilise `ParticleEmitter` dans un `ViewportFrame` (**invisible côté moteur Roblox**) et manque d'inertie d'arrachage/emboîtement. **A** manque de poids tactile et de séquence ADN marquante. | **B2 (`LabGraft_V2`, `1.58 s`) :** pullback `0.07 s` + anneau 3D cyan + sortie `Back.In 0.26 s` + entrée `Back.Out 0.28 s` + `playOrganSquashPop` (`0.14 s`) + réassemblage cascade `0.04 s` + triple ADN 3D (`Part` Neon). |

---

## 2. Tableau Consolidé de Toutes les Candidates Rejetées (`M1C`)

### 2.1 `ZombieBasique` (`Mesh_Body` continu 17 os — 11 états)

| État | Candidate Rejetée | Timings Rejetés | Raison Exacte du Rejet |
| :--- | :--- | :--- | :--- |
| `idle` | **A** (`Idle_A`) | `1.0667 s`, `Pelvis ±2.5°`, `UpperArm 24°/18°` | Pose trop droite et symétrique ; ne communique pas le poids mort sur mobile `800×360`. |
| `apparition` | **A** (`ZSpawn_A`) | `0.42 s`, `Pelvis up -0.45→+0.16` | Émergence rapide mais sans phase d'écrasement préparatoire ni contre-mouvement `Hat`. |
| `déplacement` | **A** & **B1 (Veto)** | `1.0667 s` / `0.78 s` | Voir Section 1 (manque de boiterie asymétrique sur A ; tangage patinant `±14°` sur B1). |
| `anticipation` | **A** (`ZAnticipate_A`) | `0.30 s`, `Chest -15°`, `UpperArm -30°` | Télégraphe trop discret avant morsure ; moins lisible derrière les plantes que l'ouverture en tenaille de B. |
| `attaque` | **A** (`Bite_A`) | `0.7333 s`, fente simple sans shake | Morsure lisse mais sans micro-secousse latérale de tête (`±9°`) ni prise asymétrique des bras. |
| `capacité spéciale` | **A** (`ZReact` réutilisé) | `0.38 s` | Réutilisation générique indiscernable de l'état victoire/réaction (rappel : `N/A gameplay` officiel). |
| `dégâts` | **A** (Clip `Hit` bloquant) | `0.4667 s` (remplace `Walk`) | Remplacer la locomotion par `Hit` à chaque pois provoque un patinage saccadé sous tir rapide (`PimentTurbo`). Rejeté au profit du sursaut additif `0.18 s` + tint `0.075 s`. |
| `ralentissement` | **A** (`IsFrozen` basique) | Continu (`0.48×` + bras fixes) | Bras trop rigides et tête trop haute ; l'effet frisson + épaules rentrées de B est nettement plus lisible. |
| `soin/boost` | **A** (`BuffReact` sinus) | `0.34 s` onde simple | Rebond sans redressement de tête ni ouverture thoracique ; moins drôle que le regain fier de B (`0.38 s`). |
| `mort` | **A** (`Death_A`) | `0.80 s` chute axiale droite | Chute trop rectiligne dans l'axe ; B ajoute décalage `yaw +14°`, pédalage asymétrique et pop initial `0.22 s` + shrink-pop `0.18 s`. |
| `victoire/réaction` | **A** (`ZReact_A`) | `0.38 s` petit saut | Trop bref pour célébrer une brèche ; remplacé par le double-flex bancal `0.72 s` (`bfn-45`). |

### 2.2 Herbes Criardes (6 états)

| État | Candidate Rejetée | Timings Rejetés | Raison Exacte du Rejet |
| :--- | :--- | :--- | :--- |
| `idle` | **A** (`WeedIdle_A`) | Continu `1.9 rad/s` uniforme | Toutes les herbes bougent au même rythme sans déphasage des `partA`/`partB` (aspect mécanique). |
| `panique` | **A** (`WeedPanic_A`) | Continu `<= 14 st` mono-palier | Intensité purement linéaire sans changement de comportement à bout portant (`<= 6 st`) ni orientation de fuite. |
| `arrachage` | **A** & **B1 (Veto)** | **A :** `0.35 s` + vol sans stretch<br>**B1 :** hold `±0.45 st`, vrille `22 rad/s` | Voir Section 1 (`B1` casse la saisie tactile `800×360` ; `A` manque d'extraction élastique). |
| `cri` | **A** (`WeedScream_A`) | Texte statique + son générique | Pas de `UIScale` bounce synchronisé au stretch ni de différenciation chromatique/sonore par rareté/espèce. |
| `récompense` | **A** (`WeedReward_A`) | Texte plat + crédit silencieux | Manque d'arc aimanté `2.20 st` et d'orbe cyan `⚙️` rotatif ; satisfaction de collecte trop faible. |
| `disparition` | **A** (`WeedFarmService` brut) | `0.16 s` saccade serveur + `:Destroy()` | Disparition sèche et saccadée à 4 pas ; remplacée par le pop aérien `SparkleBubble` (`<= 7` part.) à `t = 0.38 s`. |

### 2.3 Les 7 Moments Spéciaux

| Moment | Candidate Rejetée | Timings Rejetés | Raison Exacte du Rejet |
| :--- | :--- | :--- | :--- |
| **1. Labo vue éclatée** | **A** | `0.30 s` `Quad.Out`, pilules sèches | Manque d'anticipation mécanique (`0.06 s`) et de révélation échelonnée des pilules `ExplodedLabel_*`. |
| **2. Greffe** | **A** & **B1 (Veto)** | `0.22 s` / `0 s` + `ParticleEmitter` | Voir Section 1 (`ParticleEmitter` non rendu en `ViewportFrame`, zéro pullback/squash). |
| **3. Naissance d'hybride** | **A** | Convergence linéaire `0.40 s` | Trop sobre pour une hybridation ; absence de spirale en cascade (`0.46 s`) et d'éclats étoilés 3D or. |
| **4. Coup de Jus (`4 s`)** | **A** | Aura seule `4.0 s` | Sans rebond `Motor6D.C0` (`16 rad/s`), le joueur ne distingue pas la plante survoltée en combat dense. |
| **5. Boss arrivée / stomp** | **A** | Stomp sans `stompBoost` ni vignette | Impact visuel insuffisant pour un Boss de vague 5+ (vignette `Transparency >= 0.76` nécessaire sans cacher le terrain). |
| **6. Récompenses / orbes** | **A** | Vol linéaire, HUD `1.10×` (ou `N5 1.42×`) | A trop mou ; et à l'inverse **N5 (`1.42×`)** rejeté par la Charte Niv. 4 car il déborde des marges mobile `800×360`. |
| **7. Variantes Frutiger Aero** | **A** *(Shader/Matériau seul)* | Timings standard sans modificateur | Respecte les rigs mais manque de signature aquatique/gélatine ; rejetée aussi toute idée de bulle opaque englobant la plante (cacherait les animations et `Hat`). |

---

## 3. Règles Préventives Verrouillées pour les Lots Futurs

1. **Règle Z1 (Armature Continue `17` os) :** Tout futur zombie (15 à venir) utilise un maillage principal skinné sans découpage mannequin en combat, avec la formule Model-Space exacte `Bone.Transform`, **un angle de genou strictement `<= 0` (`-pitch`)** et une asymétrie gauche/droite obligatoire en `Idle` et `Walk`.
2. **Règle Z2 (Sursaut Additif & Flash `0 Highlight`) :** Les dégâts `ZHit` ne doivent **jamais** couper ou écraser la boucle `Walk`/`Run` ; ils s'appliquent en additif (`0.18 s`, `effectiveAlpha >= 0.72`) couplés à `SurfaceAppearance.Color:Lerp(tint, 0.62)` (`0.075 s`, **jamais vers `(1,1,1)`**, **`0 Highlight`**).
3. **Règle H1 (Invariant Hold `0.0000 st`) :** Pendant `PullWeedPrompt`, toute oscillation client reste bornée (`<= 0.09 st`) pour le confort tactile mobile `800×360` et restaure **`0.0000 st`** sur annulation (`PromptButtonHoldEnded` / `AncestryChanged`). Tout `ScaleTo` ne s'applique qu'au clone client temporaire d'envol (`0.38 s`).
4. **Règle L1 (`0 ParticleEmitter` en `ViewportFrame`) :** Toute animation du Labo 3D (`OrganViewportPreview`) utilise exclusivement des géométries `Part` Neon 3D (`LabSocketRing3D`, `LabDnaRingFlash`, `LabBurstShard3D`) + `CFrameValue`/`playOrganSquashPop` gérés par `Trove`.
5. **Règle J1 (Plafonds Charte Juice Niv. 4 & `800×360`) :** `ShockRing` banni sur tirs normaux `"H"`, `0` shake caméra en `Léger`, vignette Boss `Transparency >= 0.76` (`Élevé`) / `>= 0.86` (`Léger`), pulse HUD `<= 1.26×` (`isOwner == true`), `0 ScaleTo()` à 60 FPS sur rigs `Motor6D`, et culling `> 90–95 st`.
6. **Règle FA1 (Compatibilité *Frutiger Aero*) :** Les futures variantes *Frutiger Aero* modulent uniquement de façon additive les courbes (`Motor6D.C0` / `Bone.Transform`) et les VFX translucides (`SparkleBubble` coupés en `Léger`) **sur les mêmes rigs et timings de base**, sans jamais ajouter de sphère opaque ni altérer la lisibilité des lignes.
