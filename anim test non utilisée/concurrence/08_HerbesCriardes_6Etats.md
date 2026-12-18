# Concurrence d'Animations — Herbes Criardes (6 États & Déclinaisons 10 Personnalités)

> **Périmètre :** Préparation isolée (`M1C`) — zéro modification des fichiers du jeu.  
> **Sources de vérité :** `WeedFarmService.luau`, `VFXManager.luau:4000-4399, 4931-5299`, `GameConfig.luau:1322-1551`, `AudioConfig.luau:635-786, 2390-2537`, `CHARTE_JUICE_VFX_ANIMATIONS.md §2.6, §6.3`, `Paniquille_master.blend`.

---

## 1. Architecture Technique & Contrats Non Négociables

- **Double interaction (`WeedFarmService.luau:420-433`) :** `PullWeedPrompt` (`HoldDuration` dynamique `0.28–0.85 s`, défaut `0.35 s`, `MaxActivationDistance = 14 st`) + `PullWeedClick` (`28 st`, mobile-friendly).
- **Invariant absolu de restauration (`0.0000 st`) :** Pendant `PromptButtonHoldBegan`, seul le client anime le pivot et les sous-parties (`Arms_Leaves_L/R`, etc.) ; si le joueur relâche avant la fin (`PromptButtonHoldEnded`) ou perd la cible (`AncestryChanged`), `stopActiveWeedHold(true)` restaure le pivot et les sous-parties à **`0.0000 st` exacts** (`savedPivot` / `basePivot`).
- **Règle d'éjection sans conflit serveur :** Au moment de l'arrachage (`WeedScream`), le client masque l'instance serveur (`LocalTransparencyModifier = 1` + désactivation des prompts/particules) et fait jaillir un **clone visuel client** depuis `ReplicatedStorage.Assets.Weeds` en vrille squash-stretch (`0.38 s`) avant éclatement.
- **Budgets Charte Juice Niv. 4 & Mobile `800×360` :**
  - État `idle` (« Vie du monde ») **strictement client**, coupé si `dist > 90 st` ou en mode `Léger` (`0` trafic réseau).
  - État `panique` actif à `dist <= 14 st` (coupé en `Léger`).
  - Particules plafonnées (`<= 7` terre + `<= 7–10` `SparkleBubble` en `Élevé`, `× 0.48` en `Léger`), `MAX_ACTIVE_BILLBOARDS = 28` (`Élevé`) / `14` (`Léger`).
- **Références GW1/GW2/BfN exploitées (`00_INDEX_REFERENCES_GW.md`, zéro copie PvZ) :**
  - `bfn/bfn-35-bfn-emote-pose.jpg` : contraste vertical bas → sursaut soudain.
  - `bfn/bfn-40-bfn-nightcap-pose.webp` : course/agitation nerveuse rasante près du sol avec bras en opposition (`panique`).
  - `bfn/bfn-48-bfn-character-select-animation.jpg` : posture de garde/feuilles crispées en attente (`idle` / `CramponPousse`).
  - `gw2/gw2-17-gw-2-emote-gesture-dance.jpg` : tournis acrobatique lisible en plein vol (`arrachage` en vrille `0.38 s`).

---

## 2. Concurrence Complète sur les 6 États

### État 1 — `idle` (Vie du monde dans `WeedZone`, `14 < dist <= 90 st`)
- **Agent A (Fidèle fluide) :** Balancement sinusoïdal uniforme (`1.9 rad/s`, `±0.045 rad` Z, `0.025 st` Y) identique sur toutes les herbes.
- **Agent B (Cartoon exagéré lisible) :** **Respiration asymétrique personnalisée par archétype** (`seed` spatial anti-synchronisation) :
  - Micro-balancement organique à double harmonique (`1.85 rad/s` + micro-tressaillement `5.4 rad/s` toutes les `3.5 s` sur les nerveuses comme `Paniquille`), compression verticale douce (`-0.02..+0.03 st`) et battement léger des sous-parties non soudées (`partA`/`partB`, ex. feuilles-bras, bonnet de nuit, couronne) en déphasage `0.15 rad`.
  - Coupé proprement et restauré à `basePivot` (`0.0000 st`) si `dist > 90 st` ou en qualité `Léger`.
- **Critique (zone par zone) :** *Corps/Pivot* A `7.2/10` vs B `9.1/10` ; *Sous-parties (`partA/B`)* A `6.0/10` (bougent en bloc rigide) vs B `9.2/10` (déphasage vivant) ; *Lisibilité `800×360`* B `9.5/10` (amplitude discrète qui ne gêne pas le clic).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.2/10`). La `WeedZone` respire comme un jardin vivant et chaque rareté se devine déjà de loin.
- **Technique :** 100 % client dans `RunService.RenderStepped`, `0` trafic réseau, `restoreReactiveWeedPose(entry)` garanti à la sortie de zone (`> 90 st`) ou bascule `Léger`.
- **Coordinateur :** **Retient B** (`WeedIdle_V2`), archive A.

### État 2 — `panique` (Approche du joueur `dist <= 14 st` — avant même le clic)
- **Agent A (Fidèle fluide) :** Tremblement fixe par type dans `VFXManager.luau:5103-5207`, intensité linéaire `clamp(1 - dist/14, 0.35, 1.0)`.
- **Agent B (Cartoon exagéré lisible) :** **« Alerte en 2 paliers » (`14 → 6 st` puis `<= 6 st`)** :
  - De `14` à `6 st` : l'herbe se tourne légèrement vers la direction de fuite opposée au joueur (`yaw` orienté) et agite ses `partA`/`partB` en alerte rapide (`bfn-40` / `bfn-48`).
  - Sous `6 st` (portée d'arrachage imminente) : cadence accélérée (`×1.35`), petits bonds d'affolement (`hopY` jusqu'à `0.16 st` sur `Paniquille`/`RigolHerbe`), ou au contraire ancrage bas crispé (`-0.06 st` sur `CramponPousse` / `RougiPousse`), rendant immédiate l'envie d'arracher.
- **Critique :** *Réactivité* A `8.0/10` vs B `9.4/10` ; *Contraste entre personnalités* A `8.2/10` vs B `9.5/10` ; *Stabilité clic mobile* B `9.1/10` (`hopY` borné à `<= 0.16 st` pour ne pas faire rater le tap `ClickDetector`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`). L'orientation réactive à `< 6 st` donne l'impression que l'herbe « regarde le joueur arriver ».
- **Technique :** Même boucle client `RenderStepped` (`<= 14 st`, coupé en `Léger`), restauration exacte `0.0000 st` garantie si le joueur s'éloigne.
- **Coordinateur :** **Retient B** (`WeedPanic_V2`), archive A.

### État 3 — `arrachage` (Hold `0.35 s` + Jaillissement en vrille `0.38 s`) — **Boucle Veto → Refonte archivée**
- **Agent A (Fidèle fluide) :** Vibration sinusoïdale linéaire pendant le hold (`vib = sin(t*46)*0.09*ramp`, `lift = 0.14*ramp`) puis simple envol vertical sans squash.
- **Agent B — Tentative B1 (Rejetée par Veto du Juge) :** Pendant le hold `0.35 s`, écartement horizontal extrême (`±0.45 st`) + saut brusque de `0.45 st` pendant la saisie, puis vrille en vol à `22 rad/s` sans phase d'étirement.
- **Critique (sur A vs B1) :**
  - *Tenue pendant le hold :* B1 `4.2/10` — à `±0.45 st`, le modèle sort visuellement de la zone du prompt et du doigt sur mobile `800×360` ; A `7.5/10` (stable mais fade à l'envol).
  - *Envol `0.38 s` :* A `5.8/10` (sans squash-stretch ni pop aérien, ressemble à un objet téléporté), B1 `5.0/10` (vrille trop rapide illisible).
- **⛔ VETO DU JUGE BEAUTÉ/PERSONNALITÉ (sur A et B1) :**
  - *Motif exact du veto :* **A** manque totalement d'effet « bouchon qui saute de la terre » lors de l'extraction (`0` stretch, `0` anneau terre), tandis que **B1** déplace trop le pivot pendant le hold (`0.45 st` nuit au confort tactile mobile) et tourne trop vite en l'air pour qu'on reconnaisse l'herbe. **Refonte obligatoire `WeedPull_V2`.**
- **Refonte B2 (`WeedPull_V2` — Post-Veto) :**
  1. **Anticipation Hold (`0.00 → holdDuration`, défaut `0.35 s`, dynamique `0.28–0.85 s`) :**
     - Tassement initial de résistance (`0.00–0.08 s` : `lift = -0.05 st`) puis traction progressive (`lift` jusqu'à `+0.15 st`), vibration haute fréquence bornée (`±0.085 st`, `±0.09 rad`), pivot mémorisé dans `savedPivot`.
     - **Invariant absolu :** sur `PromptButtonHoldEnded` ou perte de parent, `stopActiveWeedHold(true)` restaure **`0.0000 st` exacts**.
  2. **Extraction & Jaillissement en Vrille (`0.38 s` sur clone client `Assets.Weeds`) :**
     - Masquage immédiat de l'herbe serveur (`LocalTransparencyModifier = 1`) + anneau terre (`0.55 → 3.0/4.0 st`) + `<= 7` particules `WeedDirtBurst`.
     - *Phase Stretch (`0.00–0.095 s`, `u < 0.25`) :* étirement élastique (`stretch` jusqu'à `1.32×` via `ScaleTo` sur le **clone client hors `Motor6D`**) + propulsion verticale vive (`riseY` jusqu'à `~8.4 st` courbe parabolique).
     - *Phase Vrille lisible (`0.095–0.275 s`) :* rotation harmonieuse `~2` tours (`13.0 rad`) avec roulis oscillant (`±0.35 rad`, inspiré `gw2-17`).
     - *Phase Compression pré-pop (`0.275–0.38 s`, `u > 0.72`) :* rétrécissement élastique jusqu'à `0.12×` avant éclatement final.
- **Critique (sur B2) :** *Ancrage hold* `9.5/10`, *Satisfaction « bouchon »* `9.6/10`, *Lisibilité `800×360`* `9.3/10`.
- **Juge Beauté/Personnalité :** **Veto levé — Approuvé (`9.5/10`)**.
- **Technique :** `ScaleTo` autorisé car appliqué **uniquement sur le clone client temporaire sans `Motor6D`**. Conforme `VFXManager.luau:4189-4399, 5212-5299`.
- **Coordinateur :** **Retient B2 (`WeedPull_V2`)** ; archive **A** et **B1 (veto)**.

### État 4 — `cri` (Explosion vocale & bulle BD synchrone à l'arrachage)
- **Agent A (Fidèle fluide) :** Emission de texte flottant simple + son générique `Weed_Scream_Base`.
- **Agent B (Cartoon exagéré lisible) :** **« Cri BD synchronisé au pic d'étirement » (`t = 0.04–0.32 s`)** :
  - Déclenchement simultané de la bulle de cri textuelle (`WEED_SCREAM_PHRASES_BY_RARITY`, ex. `"LÂCHE MES RACINES, FRÉROT !"`) avec **`UIScale` bounce (`0.45 → 1.25 → 1.0`)**, teinte propre à l'espèce (`WEED_PULL_TINTS`), et **onde de cri visuelle** (`spawnSimpleBurstRing` `0.6 → 3.2/4.6 st` si combo).
  - Audio 3D dédié parmi les 10 profils `AudioConfig.WeedProfiles` (`Weed_PaniquilleScream`..`Weed_TruffeRoiScream`, dédupliqué `>= 0.18 s`, `pitchMult` respectant la personnalité : `0.85` grave pour `RonflHerbe` vs `1.15` aigu pour `RigolHerbe`).
- **Critique :** A = `6.8/10`, B = `9.3/10` (le pic de `UIScale` synchronisé avec le stretch `0.095 s` du clone vend l'illusion parfaite que l'herbe hurle en sortant de terre).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.3/10`).
- **Technique :** Respecte `MAX_ACTIVE_BILLBOARDS` (`28` `Élevé` / `14` `Léger`) et `audioPitchJitter = 0.08`.
- **Coordinateur :** **Retient B** (`WeedScream_V2`), archive A.

### État 5 — `récompense` (`BrainCash`, `⚙️ Organes`, Combo & Bonus spéciaux)
- **Agent A (Fidèle fluide) :** Pop texte `+$` statique et crédit silencieux vers le HUD.
- **Agent B (Cartoon exagéré lisible) :** **« Cascade lisible en 2 temps » (`t = 0.12–0.75 s`)** :
  - À l'extraction : popup `+$` / `+⚙️` / `🧬` (`ChocRacine`) avec `UIScale` bounce, + badge combo si `comboMultiplier > 1.0` (`x1.15`, `x1.30`, `x1.50`).
  - Vol 60 FPS d'orbes aimantés (`launchOrbFlightToPlayer` / `SpawnOrganOrbFlight` max `3` orbes `⚙️` cyan avec anneau rotatif, espacement `0.06 s`, arc `2.20 st`, pop `0.14 s`), suivi du pulse HUD unifié **`<= 1.26×`** exclusivement si `isOwner == true`.
- **Critique :** A = `6.5/10`, B = `9.4/10` (feedback économique gratifiant sans jamais boucher le centre de l'écran `800×360`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.4/10`).
- **Technique :** Filtre `isOwner == true`, plafond `<= 1.26×` sur `CashBadge`/`OrganPartsBadge`, `Organ_Collect` pitch combo croissant (`+0.035` par palier, max `1.38`).
- **Coordinateur :** **Retient B** (`WeedReward_V2`), archive A.

### État 6 — `disparition` (Éclatement final en vol `t = 0.38 s` & repousse)
- **Agent A (Fidèle fluide) :** Destruction simple du modèle au bout de `0.20 s` (`WeedFarmService.luau:527-552` sans clone client).
- **Agent B (Cartoon exagéré lisible) :** **« Éclatement en confettis lumineux + nettoyage total » (`t = 0.38–0.70 s`)** :
  - À `u = 1.0` de la vrille (`t = 0.38 s`) : `spawnCoreFlash` (`0.45 → 1.55 st`, `0.16 s`) + émission `<= 7` particules `SparkleBubble` (`WeedAirPopSparkles`, `Lifetime 0.18–0.32 s`, transparence vers `1`) teintées à la couleur de l'herbe.
  - Suppression propre du clone via `ejectTrove:Destroy()` + `Debris`, puis repousse serveur d'une nouvelle herbe (`3–6 s`) avec espace minimal `5.1 st`.
- **Critique :** A = `5.0/10` (disparition brutale sans poésie), B = `9.2/10` (ferme la boucle proprement et libère la `WeedZone` en `<= 0.70 s`).
- **Juge Beauté/Personnalité :** **Validation de B** (`9.2/10`).
- **Technique :** `ejectTrove` + `Debris` garantissent `0` instance orpheline après `0.8 s`.
- **Coordinateur :** **Retient B** (`WeedDisappear_V2`), archive A.

---

## 3. Déclinaisons par Personnalités (5 Vedettes + Table Complète des 10 Herbes)

| Espèce (`WeedId`) | Rareté / Hold | Sous-parties animées (`partA`, `partB`) | Comportement `idle` / `panique (<= 14 st)` | Signature `cri / arrachage / disparition` |
| :--- | :---: | :--- | :--- | :--- |
| **`Paniquille`** *(Pilote `.blend`)* | Commun (`0.28 s`) | `Arms_Leaves_L`, `Arms_Leaves_R` | Frémissement nerveux continu ; à `<= 14 st`, tremblement `36 rad/s`, bonds `0.14 st`, bras en moulinet paniqué (`±0.65 rad`) | Cri suraigu (`pitchMult 1.08`), vert/rose (`SparkleBubble`), `+0.5 s` grâce combo |
| **`PitiePousse`** | Commun (`0.30 s`) | `Ears_Leaves_L`, `Ears_Leaves_R` | Légers soupirs lents ; à `<= 14 st`, inclinaison suppliante (`-0.10 rad` Z), oreilles-feuilles tombantes (`±0.22 rad`), petits rebonds timides | Cri attendrissant (`1.05`), tint bleu larme `#69C3FF`, 35 % Goutte de Rosée |
| **`RonflHerbe`** | Commun (`0.35 s`) | `Nightcap_Leaf`, `SleepBubble` | Respiration profonde de dormeuse (`2.2 rad/s`) ; bonnet bascule lentement, bulle de nez gonfle/dégonfle (`+0.08 st` Y) | Grognement réveillé grave (`0.85`), tint or compost `#FFCE52` |
| **`CramponPousse`** | Rare (`0.75 s`) | `Arms_Grip_L`, `Arms_Grip_R` | Garde basse ancrée (`bfn-48`) ; à `<= 14 st`, s'enfonce dans le sol (`-0.04 st` Y), torsion de résistance `16 rad/s` | Hold long `0.75 s` de traction musclée, anneau terre large `4.0 st` + `ImpactBurst` orange, `×2` quêtes |
| **`TruffeRoi`** | Brainrot (`0.85 s`) | `Crown_Royal`, `Royal_Cape` | Port majestueux lent (`2.5 rad/s`) ; à `<= 14 st`, inclinaison royale hautaine, couronne stable avec micro-oscillation | Hold royal `0.85 s`, cri grave impérial (`0.90`), `ImpactBurst` doré + anneau `4.0 st`, `+1–2 ⚙️` garantis |
| *Autres 5 herbes :* `RougiPousse` (`0.35 s`), `RigolHerbe` (`0.40 s`), `RonceRage` (`0.55 s`), `ChocRacine` (`0.55 s`), `DivaFleur` (`0.60 s`) | PeuCommun → Epique | `Arms_Blush`, `Antenna_Leaves`, `Arms_Fist`, `Crown_Lightning`/`Jaw_Drop`, `Arms_Diva` | Timide enfoncée / ressort joyeux `11 rad/s` / tremblement poings `42 rad/s` / décharges `48 rad/s` mâchoire tombante / pose opéra théâtrale | Tints `WEED_PULL_TINTS`, flipbooks dédiés (`CartoonImpact` Ronce, `IceShatter`+`"🧬"` ChocRacine, `SparkleBubble` Diva/Rigol/Rougi) |

---

## 4. Synthèse Timings, Charte Juice Niv. 4 & Mapping Storyboard

- **Récapitulatif timings :** `idle` continu (`<= 90 st`, coupé `Léger`) → `panique` continu (`<= 14 st`, coupé `Léger`) → `arrachage hold` (`0.28–0.85 s`, défaut `0.35 s`, restauration **`0.0000 st`** sur annulation) → `arrachage jaillissement vrille` (`0.38 s`, stretch `u<0.25`, shrink `u>0.72`) → `cri` (`t=0.04–0.32 s`, `UIScale` bounce) → `récompense` (`0.14 s` pop + vol orbes `0.32–0.58 s` + pulse HUD `<= 1.26×`) → `disparition` (`t=0.38 s` pop air `<= 7` part., fin totale `<= 0.70 s`).
- **Conformité Mobile `800×360` :** `0` blocage des boutons tactiles, `0` déplacement excessif du pivot pendant le hold (`<= 0.085 st`), `MAX_ACTIVE_BILLBOARDS` respecté (`28`/`14`), `particleCountMult = 0.48` et coupure `idle`/`panique` en `Léger`.
- **Planche finale M2A :** `../storyboards/planches_finales/SB_08_HerbesCriardes.png` (basée sur `Paniquille_master.blend`, prompt Nano Banana 3 : `../storyboards/prompts_nano_banana_3/SB_08_HerbesCriardes.md`), mappée vers `prototypes_luau/WeedScreamAnimV2.luau`.
