# Concurrence d'Animations — Pilote 7 : `ZombieBasique` (`Mesh_Body` continu 17 os, 11 États)

> **Périmètre :** Préparation isolée (`M1C`) — zéro modification des fichiers de jeu ou de `ZombieBasique_final.blend`.  
> **Profil cible :** Charte Juice **Niveau 4 (« Abusé contrôlé » — Mode B)**, lisibilité **Mobile `800×360`** (`ScreenGui 705×280`), budget réseau **`UnreliableRemoteEvent` (`PlantAnimAction` / `CombatVFXBatch`) `<= 95 st` + micro-batch `0.06 s`**.

---

## 1. Fiche d'Identité, Rig & Contrats Techniques

- **Identité (`GameConfig.luau:837-848`) :** *« Marcheur classique attiré par ton cerveau et tes salades. »* (`maxHp = 100`, `speed = 3.2`, `damage = 18`, `attackRate = 1.0`, `reward = 16`, aucune capacité spéciale active).
- **Personnalité d'animation (*Vinyl Chaos Pop*) :** Idiot déterminé, poids mort désarticulé, bras tendus asymétriques, tête tombante à lunettes MLG de travers et langue pendante qui rebondit à chaque pas ou choc.
- **Contrat Rig Obligatoire (`ZombieBasique_final.blend`) :**
  - **1 seul maillage continu skinné `Mesh_Body`** (`8 000–15 000` tris, `<= 4` poids/sommet). **Zéro découpage mannequin** (`Mesh_Head`..`Mesh_Legs` du futur Bio-Lab V1.1 non utilisé ici).
  - **Lunettes MLG & langue intégrées** directement dans la géométrie/skinning de `Mesh_Body` (pilotées par `Head`, sans pièce flottante détachée).
  - **Armature canonique 17 os :** `Root` (`0` poids, ancrage) + **16 os de déformation** : `Pelvis`, `Spine`, `Chest`, `Neck`, `Head`, `Hat`, `UpperArm.L`, `LowerArm.L`, `UpperArm.R`, `LowerArm.R`, `Thigh.L`, `Shin.L`, `Foot.L`, `Thigh.R`, `Shin.R`, `Foot.R`.
- **Formule exacte `Bone.Transform` Model-Space (`ZombieAnimationController.luau:98-172` & `animate_zombies_v1.py:264-285`) :**
  - Repère Roblox zombie : Avant = **`-X`**, Haut = **`+Y`**, Droite = **`-Z`**.
  - `R_model = CFrame.fromAxisAngle(AXIS_UP, yaw) * CFrame.fromAxisAngle(AXIS_RIGHT, pitch) * CFrame.fromAxisAngle(AXIS_FWD, roll)`
  - `Bone.Transform = CFrame.new(Q:VectorToObjectSpace(Vector3.new(-fwdStuds, upStuds, -rightStuds))) * (QInv * R_model * Q)` où `Q = restRot[boneName]`.
  - Signes Model-Space : sur le buste (`Pelvis`..`Hat`), **`-pitch` penche en AVANT**, **`+pitch` penche en ARRIÈRE** ; sur les membres (`UpperArm`/`Thigh`), **`+pitch` balance en AVANT**, **`-pitch` en ARRIÈRE** ; genoux (`Shin.L/R`) pliés uniquement en `-pitch` (jamais d'inversion anatomique).
- **Références GW1/GW2/BfN exploitées (`00_INDEX_REFERENCES_GW.md`, zéro copie PvZ) :**
  - `gw1/gw1-10-gw-foot-soldier-zombie-pose.webp` : cou cassé de biais, colonne voûtée, bras à hauteurs asymétriques, pieds décalés (transposé sur les 16 os déformables de `ZombieBasique`).
  - `gw1/gw1-11-gw-foot-soldier-zombie-pose.png` : centre de gravité bas et flexion permanente des genoux (`Thigh`/`Shin`) pour bannir l'effet « bâton raide ».
  - `gw1/gw1-09-gw-chomper-bite-attack.webp` : silhouette projetée bras/jambes écartés en X lors d'un impact critique ou d'une mort (`ZDeath`).
  - `gw2/gw2-16-gw-2-emote-gesture-dance.jpg` & `bfn/bfn-34-bfn-emote-pose.webp` : posture lisible jusqu'en vignette/mobile par contraste diagonal et pointage clair (`ZReact`/`ZTaunt`).
  - `bfn/bfn-37-bfn-snapdragon-fire-attack.jpg` : action-réaction directe lors d'un hit (`ZHit` tête rejetée en arrière).
  - `bfn/bfn-45-bfn-zombie-victory-pose.jpg` : humour vaniteux bancal pour la réaction/victoire (`ZReact`/`ZVictory`).

---

## 2. Concurrence Complète sur les 11 États

### État 1 — `idle` (Attente sur parcelle / pause / devant maison)
- **Agent A (Fidèle fluide) :** Respiration cyclique `1.07 s` (`32` frames @ `30` fps), léger balancement `Pelvis` (`±2.5°` roll, `±0.036 st` vertical), `Head` inclinée `+4° ± 3.5°` pitch et `±5°` yaw, bras légèrement écartés (`24°` L / `18°` R), genoux fléchis à `-8°`/`-6°`.
- **Agent B (Cartoon exagéré lisible) :** Respiration plus marquée en déséquilibre asymétrique (`1.20 s` boucle) : `Pelvis` décalé en hanche droite (`+5.5°` roll), `Spine` + `Chest` affaissés (`-11°` pitch cumulé) avec relâchement respiratoire en S, `Head` cassée sur le flanc droit (`+10°` roll, `+9°` yaw) faisant pendre lunettes MLG et langue, `UpperArm.L` plus haut en garde molle (`+34°`) tandis que `UpperArm.R` traîne plus bas (`+14°`), `Hat` en contre-phase (`0.035 s` de décalage effectif) + micro-tressaillement toutes les demi-boucles.
- **Critique (zone par zone) :**
  - *Bassin/Jambes :* A = `7/10` (propre mais genoux peu fléchis en vue `800×360`), B = `9/10` (flexion `Shin.L -14°` / `Shin.R -9°` ancrée `gw1-11`).
  - *Colonne/Bras :* A = `6.5/10` (presque symétrique), B = `9.2/10` (vrai contraste gauche/droite `gw1-10`).
  - *Tête/Lunettes/Langue (`Hat`) :* A = `7/10`, B = `9.4/10` (attitude comique immédiate, zéro glissement grâce au skinning continu `Head`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.2/10`). A est trop sage et paraît presque « garde au repos » vu de profil sur mobile.
- **Technique :** Boucle `loop = true`, `duration = 1.20 s`, `16` samples, `0` translation horizontale `fwd` (zéro glissement de pied), compatible `CROSSFADE_SEC = 0.12 s`.
- **Coordinateur :** **Retient B** (`Idle_V2`), archive A comme rejeté.

### État 2 — `apparition` (`ZSpawn`, entrée sur la parcelle)
- **Agent A (Fidèle fluide) :** Émergence rapide `0.42 s` (`7` samples) : départ accroupi (`Pelvis up = -0.45 st`), rebond vertical `+0.16 st`, bras ouverts `+37°` (`0.65 rad`), retour neutre.
- **Agent B (Cartoon exagéré lisible) :** « Pop hors du cimetière » en `0.50 s` (`10` samples) :
  - *Anticipation (`0.00–0.12 s`) :* compression basse (`Pelvis up = -0.52 st`, `Thigh +32°`, `Shin -48°`), buste replié en boule (`Spine +16°`, `Chest +18°`).
  - *Jaillissement / Stretch (`0.12–0.26 s`) :* projection verticale (`Pelvis up = +0.24 st`) avec coup de menton vers l'avant, bras grands ouverts asymétriques (`UpperArm.L +44°/+28° roll`, `UpperArm.R +36°/-24° roll`), `Hat` propulsé en arrière (`+14°` pitch) avant de retomber.
  - *Overshoot & Pose (`0.26–0.50 s`) :* atterrissage lourd (`up = -0.09 st`), claquement de genoux, tête qui se cale sur le côté en posture zombie.
- **Critique (zone par zone) :** *Ancrage* A `7.5/10` vs B `9.1/10` ; *Silhouette* A `7/10` vs B `9.3/10` (le contraste boule compressée → bras ouverts est ultra lisible à `65` studs) ; *Suivi `Hat`* A `6.5/10` vs B `9/10`.
- **Juge Beauté/Personnalité :** **Validation de B** (`9.2/10`). Vend instantanément le côté comique-chaotique *Vinyl Chaos Pop*.
- **Technique :** Déclenché automatiquement à `ChildAdded` (`isFreshSpawn == true`) dans `ZombieAnimationController.RegisterZombieModel` + audio `Zombie_Spawn` (`<= 62 st`). `loop = false`, `duration = 0.50 s`, retour lissé vers `Walk` via `CROSSFADE_SEC = 0.12 s`.
- **Coordinateur :** **Retient B** (`ZSpawn_V2`), archive A.

### État 3 — `déplacement` (`Walk`, locomotion continue sur la ligne) — **Boucle Veto → Refonte archivée**
- **Agent A (Fidèle fluide) :** Cycle `1.0667 s` (`32` frames @ `30` fps), balancement de hanches `±8°` yaw / `±6°` roll, bras tendus à `+62°`/`+56°` pitch, foulée jambes symétrique `±32°` cuisses et genoux `-38°` max.
- **Agent B — Tentative B1 (Rejetée par Veto du Juge) :** Exagération symétrique rapide (`0.78 s`), roulis latéral excessif (`±14°` roll sur `Pelvis`) et bras en moulinet synchrone (`±28°`), jambes projetées à `+48°`.
- **Critique (sur A vs B1) :**
  - *Bassin/Équilibre :* A = `7.8/10`, B1 = `4.5/10` (le roulis `±14°` donne l'impression de patiner/tanguer sur place, les pieds décollent visuellement).
  - *Personnalité :* A = `7.2/10` (correct mais un peu « robot qui tend les deux bras à la même hauteur »), B1 = `5.0/10` (trop caricatural, perd le poids mort zombie).
- **⛔ VETO DU JUGE BEAUTÉ/PERSONNALITÉ (sur A et B1) :**
  - *Motif exact du veto :* **A** reste trop symétrique et propre sur les épaules/jambes (foulée presque athlétique), et **B1** transforme le zombie en pantin hystérique sans poids ni boiterie crédible. **Refus formel des deux propositions : exigence de refonte `Walk_V2` avec boiterie asymétrique réelle, épaule gauche décrochée et tête ballottante.**
- **Refonte B2 (`Walk_V2` — Post-Veto) :**
  - *Intention & timing (`1.1333 s`, `34` frames @ `30` fps, `17` samples `loop = true`) :* Démarche **shambling asymétrique à temps de pas décalé** (jambe gauche traîne légèrement `56%` du cycle, jambe droite pousse `44%`), inspirée de `gw1-10` et `gw1-11`.
  - *Mouvements par os :*
    - `Pelvis` : `-8°` avant + `±9.5°` yaw + roulis asymétrique (`+8°` appui D / `-5°` appui G), `up` entre `-0.05 st` (tassement appui) et `+0.05 st` (poussée), `right` `±0.065 st`.
    - `Spine` & `Chest` : voûtés (`-8°` / `-7°` pitch), torsion opposée (`∓10°` yaw) et épaule gauche affaissée (`-5°` roll constant).
    - `Head` & `Hat` : tête cassée en biais (`+9°` pitch, `+8°` roll base + `±8.5°` balancement), `Hat` déphasé en retard (`+0.08 rad` de latence de phase).
    - `UpperArm.L/R` & `LowerArm.L/R` : bras gauche tendu haut et raide (`+68° ± 10°` pitch, coude `+16°`), bras droit plus bas et cassé (`+48° ± 18°` pitch, coude `+34°`) — zéro parallélisme robotique.
    - `Thigh.L/R`, `Shin.L/R`, `Foot.L/R` : pas droit franc (`Thigh.R` `+34°` / `-26°`, `Shin.R` max `-44°`), pas gauche traînant (`Thigh.L` `+26°` / `-22°`, `Shin.L` max `-28°` avec pied rasant `Foot.L` `-10°..+14°`).
- **Critique (sur B2 refonte) :** *Poids* `9.5/10`, *Asymétrie* `9.6/10`, *Lisibilité `800×360`* `9.4/10` (profil voûté + bras décalés immédiatement reconnaissables même derrière une plante).
- **Juge Beauté/Personnalité :** **Veto levé — Approuvé (`9.5/10`)**. Le zombie a enfin une vraie gueule et un poids mort crédible.
- **Technique :** `locoRate = math.clamp(smoothSpeed / 3.2, 0.65, 1.65)` (multiplié par `0.48` si `IsFrozen`). Zéro écriture réseau supplémentaire (`smoothSpeed` calculé localement à 60 FPS).
- **Coordinateur :** **Retient B2 (`Walk_V2`)** ; archive **A** et **B1 (veto)** dans `10_Synthese_Rejets_et_Vetos.md`.

### État 4 — `anticipation` (`ZAnticipate`, juste avant morsure)
- **Agent A (Fidèle fluide) :** `0.30 s` (`6` samples), retrait léger du buste (`Pelvis` `-7°`, `Chest` `-15°`), bras tirés vers l'arrière (`-30°`/`-35°`), genoux fléchis.
- **Agent B (Cartoon exagéré lisible) :** « Enroulement vorace » en `0.32 s` (`7` samples) :
  - `0.00–0.20 s` (armement) : `Pelvis` recule et s'écrase (`fwd = -0.16 st`, `up = -0.20 st`, `+4°` pitch), `Spine` + `Chest` se cambrent en arrière (`+14°` / `+18°` pitch, `-10°` yaw), `Head` se rejette en ouvrant la silhouette vers le haut (`+16°` pitch, langue/mâchoire prête), les deux bras s'arment largement en tenaille ouverte (`UpperArm` `-32°` pitch, `±18°` roll écartement, coudes pliés `+42°`).
  - `0.20–0.32 s` : maintien de tension tendue (`hold` léger) juste avant le déclenchement de `Bite`.
- **Critique :** A = `7.4/10` (télégraphe un peu timide), B = `9.3/10` (le joueur voit à `800×360` que la plante est sur le point d'être mordue et peut déclencher une pelle ou un boost).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.3/10`). L'ouverture en tenaille + cambrure vend l'appétit zombie.
- **Technique :** Clip `ZAnticipate` (`0.32 s`, `loop = false`) envoyé sur `PlantAnimAction` (micro-batch `0.06 s`, `<= 95 st`). Déduplication `handle.actionTime < 0.08` déjà en place.
- **Coordinateur :** **Retient B** (`ZAnticipate_V2`), archive A.

### État 5 — `attaque` (`Bite`, morsure d'une plante)
- **Agent A (Fidèle fluide) :** `0.7333 s` (`12` samples) : petite anticipation (`0.00–0.20 s`) puis plongeon avant (`0.40 s`) avec bras en avant (`+97°`) et retour.
- **Agent B (Cartoon exagéré lisible) :** « Claquement vorace + secousse de mâchoire » en `0.70 s` (`14` samples) :
  - *Anticipation (`0.00–0.14 s` — reliée à `ZAnticipate` si précédée) :* léger recul `-0.14 st` et ouverture des bras en V large.
  - *Action / Fente (`0.14–0.34 s`) :* projection brutale (`Pelvis fwd = +0.26 st`, `up = -0.14 st`, `-16°` pitch), `Spine` + `Chest` plongent à `-22°` / `-24°`, `Head` claque vers l'avant-bas (`-22°` pitch, `+10°` roll) comme un coup de croc, `UpperArm.L/R` se referment en étreinte asymétrique (`+102°` L / `+92°` R, `∓14°` yaw).
  - *Recoil / Secousse (`0.34–0.48 s`) :* micro-secousse latérale de tête (`±9°` yaw) comme s'il arrachait un morceau de feuille + rebond du `Hat`.
  - *Retour au calme (`0.48–0.70 s`) :* retour amorti vers `Walk`/`Idle`.
- **Critique :** A = `7.6/10` (morsure un peu raide sans secousse), B = `9.4/10` (l'étreinte asymétrique + secousse de tête donne un vrai impact comique).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`).
- **Technique :** Déclenché via `ZBite` (`PlantAnimAction`), synchronisé avec `playBiteOrThornsFX("B")` (`CartoonImpact` + `Zombie_Bite`), `0 ShockRing`, `0 Highlight`.
- **Coordinateur :** **Retient B** (`Bite_V2`), archive A.

### État 6 — `capacité spéciale` (`N/A gameplay` + Option Esthétique *Taunt / Menace d'approche*)
- **Statut strict (`GameConfig.luau:837-848`) :** `ZombieBasique` n'a **aucune capacité spéciale active** en combat → **`N/A gameplay`**.
- **Concurrence pour l'option purement esthétique (`ZSpecialCast` / *Taunt de menace d'approche*, 0 impact gameplay) :**
  - **Agent A (Fidèle fluide) :** Réutilisation directe de `ZReact` (`0.38 s`, petit saut bras levés).
  - **Agent B (Cartoon exagéré lisible) :** *« Grognement / Secouage de poing d'approche »* (`0.60 s`, `11` samples, `loop = false`) : tout en continuant de glisser visuellement, `Chest` se redresse (`+8°` pitch), `UpperArm.R` secoue un poing en avant-haut (`+105°` pitch avec double oscillation `±14°`) tandis que `Head` fait un hochement provocateur (`bfn-34` transposé en version zombie grognon), `0` blocage gameplay.
- **Critique :** A = `6.0/10` (trop générique, confondu avec `ZReact`), B = `8.8/10` (donne de la vie lors des vagues de début sans duper le joueur sur un danger de capacité).
- **Juge Beauté/Personnalité :** **Validation de B** comme *option esthétique facultative* (`ZTaunt_Opt`), sous réserve qu'elle ne soit jamais jouée quand un zombie spécial lance une vraie capacité.
- **Technique :** `N/A gameplay` ; si activée, 1 seul octet/tag éventuel dans `PlantAnimAction` (`"ZSpecialCast"`), `0` VFX bloquant, `0` anneau sol.
- **Coordinateur :** Documente **`N/A gameplay`** comme contrat officiel, et **retient B** pour l'option esthétique `ZTaunt`.

### État 7 — `dégâts` (`ZHit`, sursaut additif `0.18 s` + flash teinte `0.075 s`)
- **Agent A (Fidèle fluide) :** Clip `Hit` (`0.4667 s`) qui remplace la locomotion + léger recul `Pelvis` (`+8°`) et `Head` (`+22°`).
- **Agent B (Cartoon exagéré lisible) :** **Double couche synchrone** sans couper la marche fluide :
  1. **Sursaut additif `Bone.Transform` (`flinchDuration = 0.18 s`, `effectiveAlpha >= 0.72`) :** même en rafale rapide (`flinchSeed` alterne gauche/droite à chaque projectile), coup sec arrière sur `Head`/`Hat` (`+0.34 rad` pitch, `±0.18 rad` yaw, `∓0.15 rad` roll — lunettes et langue projetées en arrière façon `bfn-37`), `Spine`/`Chest` (`+0.24 rad`), `Pelvis` recul (`fwd -0.26 st`, `up +0.28 st` micro-pop d'impact) et écartement réflexe des deux bras (`UpperArm` `±0.32 rad` roll), avec décroissance exponentielle `math.exp(-elapsed * 14)`.
  2. **Flash teinte court `SurfaceAppearance.Color` (`0.075 s`) :** `orig:Lerp(tintColor, 0.62)` (corail `255,105,90` sur `"H"`, or `255,215,85` sur `"Crit"`, cyan `95,225,255` sur `"S"`), **`0 Highlight`**, jamais de lerp vers `(1,1,1)`.
- **Critique :** A = `6.2/10` (remplacer `Walk` par `Hit` à chaque pois fait « saccader/patiner » le zombie sous tir rapide de `PimentTurbo`/`MaisPopcorn`), B = `9.6/10` (le sursaut additif sur `Walk` préserve 100 % la fluidité de la marche tout en vendant chaque impact même en rafale).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.6/10`). L'alternance gauche/droite (`flinchSeed`) sur `Head`/`Hat` rend les rafales hilarantes sans jamais briser `Mesh_Body`.
- **Technique :** Conforme à `ZombieAnimationController.luau:482-536, 602` (`effectiveAlpha >= 0.72`) et `VFXManager.luau:1107-1169` (`zombieHitFlashAlpha = 0.62`, `zombieHitFlashSec = 0.075`). **`0 Highlight`**, **`0 ShockRing` sur `"H"`**.
- **Coordinateur :** **Retient B** (`ZHit_Additif_V2`), archive A.

### État 8 — `ralentissement` (`IsFrozen` `0.48×` + posture frigorifiée)
- **Agent A (Fidèle fluide) :** Réduction de vitesse `locoRate *= 0.48` + inclinaison statique des bras vers le torse (`+0.22` pitch) + frisson uniforme `0.045`.
- **Agent B (Cartoon exagéré lisible) :** `locoRate *= 0.48` + **posture frigorifiée recroquevillée asymétrique** :
  - `Spine` (`+0.16 rad`) et `Chest` (`+0.22 rad`) rentrent les épaules vers le cou ;
  - `UpperArm.L/R` ramenés en grelottement contre la poitrine (`±0.24 rad` roll, coudes pliés `+0.35 rad`) ;
  - `Head` rentrée dans les épaules (`+0.14 rad` pitch) avec **claquement de dents/frisson haute fréquence** (`math.sin(t * 36 + seed) * 0.055` en yaw sur `Head`, contre-phase `0.045` sur `Chest`/`Hat`) ;
  - Accompagné côté VFX par `_VFXFreezeFX` (`IceShatter` rate `8` en `Élevé` / `4` en `Léger`, coupé `> 90 st`).
- **Critique :** A = `7.5/10`, B = `9.1/10` (les coudes ramenés contre le torse + frisson de tête rendent le gel immédiatement lisible en `800×360` même avant de voir les flocons).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.1/10`).
- **Technique :** Piloté par l'attribut répliqué `IsFrozen` (`ZombieAnimationController.luau:255-257, 448-450, 569-586`), `0` trafic réseau additionnel.
- **Coordinateur :** **Retient B** (`IsFrozen_V2`), archive A.

### État 9 — `soin/boost` (`BuffReactTick` / `ZHealCast`)
- **Agent A (Fidèle fluide) :** Rebond `buffReactTimer = 0.34 s` (`Pelvis up +0.22`, `Chest -0.20`, `UpperArm +0.30`) en onde sinusoïdale simple.
- **Agent B (Cartoon exagéré lisible) :**
  - *Réception de soin/boost (`BuffReactTick`, `0.38 s` additif sur `ZombieBasique` soigné par `ZombieInfirmier` ou boosté par `ZombieTambour`) :* **« Regain de vitalité »** en courbe `Back.Out` simulée : tassement bref (`0.00–0.08 s`, `Pelvis up -0.08`) → bombe le torse fier (`Chest -0.26 rad` pitch = redressement thoracique, `Pelvis up +0.26 st`), bras levés en V vainqueur (`UpperArm.L/R +0.38 rad` pitch, `±0.16 rad` roll), `Head` redressée vers le haut (`-0.16 rad` pitch) et `Hat` qui saute avec `0.035 s` de retard.
  - *Option `ZHealCast` (`0.80 s`, partagée si réutilisée par un soigneur) :* conservée proprement sur le canal `ZHealCast` avec même géométrie Model-Space.
- **Critique :** A = `7.2/10` (rebond un peu plat sans redressement de tête), B = `9.0/10` (le contraste « zombie voûté → soudain bombé et fier 0.38 s » est ultra drôle et lisible).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.0/10`).
- **Technique :** Déclenché par `GetAttributeChangedSignal("BuffReactTick")` (`ZombieAnimationController.luau:258-261, 589-597`), `0` écriture hors attribut existant.
- **Coordinateur :** **Retient B** (`BuffReact_V2`), archive A.

### État 10 — `mort` (`ZDeath` + pop `0.22 s` + shrink-pop `0.18 s`) — **2e point d'exigence critique**
- **Agent A (Fidèle fluide) :** `Death` (`0.80 s`, `hold = true`) : bascule en arrière sur le dos (`Pelvis +82°` pitch, `up -0.34 m`, `fwd -0.22 m`) + petit pop initial `0.22 s` + shrink-pop `0.18 s` à `t+0.62 s`.
- **Agent B (Cartoon exagéré lisible) :** **« Mort théâtrale Vinyl Chaos Pop »** (`0.80 s`, `hold = true`) :
  - *Pop initial (`0.00–0.22 s` via `deathPopTimer`) :* **envolée surprise façon `gw1-09`** (`Pelvis up +0.40 st`, `fwd -0.22 st`, `+18°` pitch), `Head`/`Hat` basculent en arrière (`+26°`), bras projetés en X (`±72°` roll).
  - *Chute dramatique (`0.22–0.58 s`) :* bascule complète sur le dos (`Pelvis +84°` pitch, `yaw +14°` pour casser l'axe rectiligne), jambes pédalant brièvement en l'air (`Thigh.L +32°` / `Thigh.R +18°`, `Shin -36°`/`-22°`), `Hat` qui se décroche visuellement en torsion (`+34°` pitch, `+30°` roll) sans quitter `Mesh_Body`.
  - *Rebond au sol (`0.58–0.64 s`) :* léger rebond du bassin et des talons sur la pelouse.
  - *Shrink-pop final (`t+0.62 s → t+0.80 s`, durée `0.18 s` dans `VFXManager.scheduleZombieDeathShrinkPop`) :* micro-gonflement `+12%` (`0..0.05 s`) puis rétrécissement élastique jusqu'à `0.05×` accompagné d'un `ShockRing` vert-gris (`3.2 st`) + `5–6` `CartoonImpact`/`SparkleBubble` + `"💥 KO!"`.
- **Critique :** A = `7.8/10` (chute propre mais un peu symétrique), B = `9.5/10` (le décalage `yaw +14°` + pédalage asymétrique des jambes + pop initial rendent chaque élimination gratifiante).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.5/10`). Zéro disparition sèche, 100 % conforme à la Charte Juice Niv. 4.
- **Technique :** `actionHold = true` empêche tout retour intempestif à `Walk` (`if handle.isDead and resolvedName ~= "Death" then return end`), `restoreZombieFlashColors` exécuté avant `scheduleZombieDeathShrinkPop` (`VFXManager.luau:2066`).
- **Coordinateur :** **Retient B** (`ZDeath_V2`), archive A.

### État 11 — `victoire/réaction` (`ZReact` / `ZVictory` — brèche maison ou fin d'action)
- **Agent A (Fidèle fluide) :** `ZReact` (`0.38 s`, `6` samples) : saut rapide bras en l'air (`+54°` pitch) et retour.
- **Agent B (Cartoon exagéré lisible) :** **« Double-Flex Bancal de Champion Zombie »** (`0.72 s`, `12` samples, `loop = false`) inspiré de `bfn-45` (*Double Bicep Flex*) et `gw2-16` :
  - *Anticipation (`0.00–0.10 s`) :* léger tassement genoux fléchis (`Pelvis up -0.10 st`).
  - *Pose Star (`0.10–0.52 s`) :* saut joyeux (`up +0.26 st`), `Chest` bombé en arrière (`-16°` pitch), les deux bras pliés en **flex de biceps asymétrique** (`UpperArm.L +62°` / `LowerArm.L +88°`, `UpperArm.R +50°` / `LowerArm.R +76°` — un bras un peu plus mou que l'autre !), `Head` tournée vers son propre biceps gauche (`+16°` yaw, `-10°` pitch) avec `Hat` incliné de biais.
  - *Retour (`0.52–0.72 s`) :* atterrissage souple avec amorti des genoux.
- **Critique :** A = `6.5/10` (trop court `0.38 s` pour être lu comme une victoire), B = `9.3/10` (le regard vers le biceps bancal est immédiatement drôle et lisible même sur mobile `800×360`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.3/10`).
- **Technique :** Utilise le canal existant `ZReact` / `ZVictory` (`ZombieAnimationController.luau:296-299, 653-655`) ; zéro changement de contrat réseau.
- **Coordinateur :** **Retient B** (`ZVictory_V2`), archive A.

---

## 3. Synthèse Timings & Paramètres `Bone.Transform` (`ZombieBasique` Retenu)

| État | Clip / Canal | Durée | Loop / Hold | Anticipation | Action / Pic | Overshoot / Retour | Cibles os clés (`Model-Space`) | VFX & Audio (sans intégration) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `idle` | `Idle` | `1.20 s` | `loop=true` | — | Balancier continu | Continu | `Pelvis` `±5.5°` roll, `Spine/Chest` `-11°` pitch, `Head` `+10°` roll / `+9°` yaw, `UpperArm` `34°/14°` | Aucun (`0` particule) / Silence |
| `apparition` | `ZSpawn` | `0.50 s` | `loop=false` | `0.12 s` (`-0.52 st`) | `0.14 s` (`+0.24 st`) | `0.24 s` | `Pelvis` `up -0.52→+0.24→0`, `UpperArm ±44°`, `Hat +14°` | `Zombie_Spawn` (`<= 62 st`) |
| `déplacement` | `Walk` | `1.133 s` | `loop=true` | — | Boiterie 56/44 % | Continu | `Pelvis` `+8°/-5°` roll, `UpperArm L68°/R48°`, `Thigh R34°/L26°`, `Shin -44°/-28°` | Aucun (pas un runner) |
| `anticipation` | `ZAnticipate` | `0.32 s` | `loop=false` | `0.20 s` | `0.12 s` hold | Transition `Bite` | `Pelvis fwd -0.16 st`, `Chest +18°`, `UpperArm -32°`, `LowerArm +42°` | Grognement court optionnel |
| `attaque` | `Bite` | `0.70 s` | `loop=false` | `0.14 s` | `0.20 s` lunge | `0.36 s` shake+retour | `Pelvis fwd +0.26 st`, `Head -22°` pitch + `±9°` yaw, `UpperArm +102°/92°` | `CartoonImpact` + `Zombie_Bite` (`0 ShockRing`) |
| `capacité spéciale` | `N/A gameplay` *(Opt `ZTaunt`)* | `0.60 s` | `loop=false` | `0.10 s` | `0.32 s` poing | `0.18 s` | `UpperArm.R +105° ± 14°`, `Chest +8°` | `0` VFX gameplay / `0` son spécial |
| `dégâts` | `ZHit` (Additif) | `0.18 s` | Additif | `0.00 s` | `0.04 s` pic (`α≥0.72`) | `0.14 s` exp decay | `Head/Hat +0.34 rad` pitch `±0.18` yaw, `Pelvis -0.26 st` fwd `+0.28 st` up | Flash `SurfaceAppearance.Color` `0.075 s` (`0.62`), `0 Highlight`, `Impact_Hit` |
| `ralentissement` | `IsFrozen` (Additif) | Continu | État | — | `locoRate × 0.48` | Sur sortie gel | `Spine +0.16`, `Chest +0.22`, `UpperArm ±0.24`, `Head` frisson `36 rad/s` | `_VFXFreezeFX` (`IceShatter`, coupé `> 90 st`) |
| `soin/boost` | `BuffReactTick` (Additif) | `0.38 s` | Additif | `0.08 s` (`-0.08 st`) | `0.16 s` (`+0.26 st`) | `0.14 s` | `Chest -0.26 rad`, `UpperArm +0.38 rad`, `Head -0.16 rad` | Aura du soigneur/tambour |
| `mort` | `ZDeath` | `0.80 s` | `hold=true` | `0.22 s` pop | `0.36 s` chute | `0.18 s` shrink-pop | `Pelvis up +0.40→-1.25 st`, `pitch +84°`, `yaw +14°`, `Hat +34°` | `ShockRing` vert-gris + `5–6` part. + `"💥 KO!"` + `Zombie_Death` |
| `victoire/réaction` | `ZReact` / `ZVictory` | `0.72 s` | `loop=false` | `0.10 s` | `0.42 s` flex | `0.20 s` | `Pelvis up +0.26 st`, `UpperArm L62°/R50°`, `LowerArm 88°/76°`, `Head +16°` yaw | Aucun bloquant |

---

## 4. Référence Storyboard & Table de Mapping (`Bone.Transform`)

- **Planche finale M2A :** `../storyboards/planches_finales/SB_07_ZombieBasique.png` (et version rejetée `../storyboards/versions_rejetees/REJET_03_ZombieBasique_Symetrique_Et_DisparitionSeche.png`, prompt Nano Banana 3 : `../storyboards/prompts_nano_banana_3/SB_07_ZombieBasique.md`).
- **Correspondance directe pour `M2B` (`prototypes_luau/ZombieAnimClipsV2.luau`) :**
  - Les pistes `tracks[boneName]` stockent `{ pitch, yaw, roll, fwd?, up?, right? }` en radians et studs (`1/0.28`), échantillonnées par `sampleTrack` et converties à 60 FPS en `Bone.Transform` via `computeBoneTransform(handle, bname, p, y, r, fx, uy, rz)`.
  - Tous les canaux `ZSpawn`, `ZAnticipate`, `Bite`, `ZHit` (additif), `IsFrozen` (additif), `BuffReactTick` (additif), `Death` (`hold=true`), `ZReact`/`ZVictory` restent 100 % rétrocompatibles avec `ZombieAnimationController.luau`.
