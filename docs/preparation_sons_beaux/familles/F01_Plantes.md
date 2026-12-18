# Famille F01 — Plantes de Combat & Hybrides (8 Sous-États Obligatoires)

> **Statut :** Dossier isolé de refonte sonore — **Niveau 4 « Abusé contrôlé »** (*Charte Juice Mode B*).  
> **Rétrocompatibilité `AudioConfig.luau` :** Chaque clé `*_V2` ou nouvelle clé précise son mapping exact vers les clés historiques (`Shoot_Pea`, `Shoot_DoubleSnap`, `Shoot_AcidBubble`, `Shoot_ThrowWhoosh`, `Bomb_Explode`, `Impact_Hit`, `Impact_Crit`, `Impact_ShieldBlock`, `Impact_Fire`, `Impact_Ice`, `Impact_Acid`, `Impact_Brainrot`, `Plant_TankFlex`, `Shoot_Sun`, `Plant_Death`) pour permettre un basculement sans rupture dans `AudioManager.luau` et `PlantProfiles`.  
> **Prototypes `.wav` associés (9 fichiers Mono 44.1 kHz 16-bit dans `prototypes_audio/`) :**  
> `F01_Shoot_Pea_V2_A.wav` *(Rejeté A)*, `F01_Shoot_Pea_V2_R2.wav` *(Retenu R2)*, `F01_Shoot_Bomba_Lob_B.wav` *(Retenu B)*, `F01_Shoot_Champi_Acid_B.wav` *(Retenu B)*, `F01_Impact_Crit_B.wav` *(Retenu B)*, `F01_Impact_Shield_A.wav` *(Retenu A)*, `F01_Plant_TankFlex_B.wav` *(Retenu B)*, `F01_Plant_Death_A.wav` *(Retenu A)*, `F01_Plant_Victory_R2.wav` *(Retenu R2)*.

---

## 1. Compétition Multi-Agents (6 Rôles) par Sous-État

### Groupe F01-A — Tir Normal & Anticipation `0.055 s` (`Shoot_Pea_V2`, `Shoot_DoubleSnap_V2`)
- **Agent A (*Fidèle Brainrot Garden*) :** Propose `Shoot_Pea_V2_A` (`F01_Shoot_Pea_V2_A.wav`, `0.20 s`), un « pop » pneumatique propre à `440 → 210 Hz` avec souffle discret `950 Hz`. Très sobre, zéro saturation, facile à empiler par 10 plantes.
- **Agent B (*Cartoon / Brainrot Exagéré*) :** Propose un « PLOP-ZING ! » ultra-expressif avec une pré-aspiration de `55 ms` suivie d'un coup pneumatique `620 → 185 Hz` et d'une étincelle harmonique montante `1250 → 2250 Hz` (*PopCap zing*), plus un double snap bois/or décalé de `75 ms` pour `CactusTungTung` (`Shoot_DoubleSnap_V2`).
- **Agent Critique (Score /10 par zone) :**
  - *Agent A :* Attaque `6.5`, Corps `6.0`, Queue `5.5`, Identité Brainrot `5.0`, Lisibilité mobile `8.5`, Anti-fatigue `9.0`. *Constat :* Propre mais un peu trop sage ; manque le souffle d'anticipation `0.055 s` exigé par la Charte.
  - *Agent B (R1 brut) :* Attaque `9.0`, Corps `8.5`, Queue `7.5`, Identité Brainrot `9.0`, Lisibilité mobile `8.0`, Anti-fatigue `6.5` (l'étincelle `2.25 kHz` est un peu haute en rafale).
- **Agent Juge Beauté/Fun (Pouvoir de VETO) :** **VETO sur Agent A** (trop fade, son « pew » générique interdit par `NOTES-REFERENCES.md §1`) et **VETO partiel Round 1 sur Agent B** (aigu `2.25 kHz` légèrement fatigant à 10 plantes en Coup de Jus `4 s`) → **Déclenchement Round 2 (`Shoot_Pea_V2_R2`)** : conserver l'aspiration `55 ms` + le corps charnu `620 → 185 Hz`, abaisser le gain du zing harmonique à `0.28` avec micro-réverb `11/19 ms` et douceur `tanh(1.55)`. **PASS Round 2**.
- **Agent Technique :** `Shoot_Pea_V2_R2` (`0.26 s`) affiche `-1.7 dBFS`, `0` clip, `98.3 %` d'énergie dans `300 Hz–4 kHz`, `minIntervalSec = 0.055` (et garde-fou `0.18 s` dans `AudioManager.PlayPlantShoot`), `maxConcurrent = 3`, courbe `Plot60` (`0.0` à `58` st).
- **Coordinateur :** Retient **`Shoot_Pea_V2` (Round 2)** et son jumeau double-coup **`Shoot_DoubleSnap_V2`** (`CactusTungTung`). Transpose `SOURCES.md #2` (*PopCap zing* lisible mais non agressif) et `#3` (séparation pré-tir / corps / queue). Archive `F01_Shoot_Pea_V2_A.wav` comme référence comparative rejetée.

### Groupe F01-B — Tir Spécial & Anticipation `0.075–0.08 s` (`Shoot_AcidBubble_V2`, `Shoot_ThrowWhoosh_V2`, `Bomb_Fuse_V2`)
- **Agent A :** Propose deux tirs directs simples sans pré-phase : une bulle courte `340 Hz` (`ChampiAcide`) et un whoosh neutre (`BombaBrainrot`).
- **Agent B :** Propose deux signatures multi-couches synchronisées sur l'anticipation `0.075 s` :
  - `Shoot_AcidBubble_V2` (`F01_Shoot_Champi_Acid_B.wav`, `0.38 s`) : écrase-chapeau sourd suivi de 2 jets décalés (`40 ms` / `115 ms` pour `Muzzle_L`/`Muzzle_R`) et 3 micro-bulles visqueuses aléatoires en queue.
  - `Shoot_ThrowWhoosh_V2` (`F01_Shoot_Bomba_Lob_B.wav`, `0.46 s`) + `Bomb_Fuse_V2` : `75 ms` de mèche grésillante `2.45 kHz`, puis coup de mortier boisé `420 → 145 Hz` avec harmoniques chaudes + whoosh en cloche parabolique jusqu'à l'impact.
- **Agent Critique :** *Agent A* perd le contraste Niveau 4 entre tir normal et spécial. *Agent B* obtient `9.2/10` en Identité, `9.0/10` en Corps et `8.8/10` en Lisibilité mobile (`91.5 %` à `99.2 %` dans `300 Hz–4 kHz` grâce aux harmoniques `2x/3x` du mortier).
- **Agent Juge Beauté/Fun :** **PASS direct sur Agent B** — le départ de `BombaBrainrot` et la double bulle de `ChampiAcide` sonnent immédiatement comme des armes spéciales PvZ GW2 sans jamais devenir de la fumée sonore confuse.
- **Agent Technique :** Priorité `2` (tir) / `3` (`Bomb_Explode_V2`), `Plot60`, zéro infra-basse sous `115 Hz` sur `Bomba_Lob` pour éviter tout boum sourd sur haut-parleur mobile.
- **Coordinateur :** Retient **Agent B** (`Shoot_AcidBubble_V2`, `Shoot_ThrowWhoosh_V2`, `Bomb_Fuse_V2`). Références `SOURCES.md #4` (Engineer grenade launcher cartoon bass/boop), `#18` (Chili Bean Bomb satisfaction) et `#8` (séparation par famille).

### Groupe F01-C — Impacts, Critiques, Boucliers & Élémentaires (`Impact_Hit_V2`, `Impact_Crit_V2`, `Impact_ShieldBlock_V2`, `Bomb_Explode_V2`, `Impact_Fire_V2`, `Impact_Ice_V2`, `Impact_Acid_V2`, `Impact_Brainrot_V2`)
- **Agent A :** Propose un `Impact_Shield_A` (`F01_Impact_Shield_A.wav`, `0.28 s`) très net à 4 modes inharmoniques (`540/890/1460/2180 Hz`) qui coupe net pour que l'on entende l'armure encaisser sans masquer les tirs suivants, et un impact standard mat.
- **Agent B :** Propose `Impact_Crit_B` (`F01_Impact_Crit_B.wav`, `0.32 s`) : crunch boisé `480 → 120 Hz` + claquement `2.4 kHz` + double carillon or majeur (`Do6 → Mi6`) pour souligner le chiffre or du `Crit` ; plus des micro-accents élémentaires courts (`Fire` crépitant, `Ice` cristal, `Acid` pschitt visqueux, `Brainrot` glitch doux).
- **Agent Critique :** *Agent A* excelle sur `ShieldBlock` (`9.0/10` anti-fatigue). *Agent B* excelle sur `Crit` (`9.4/10` satisfaction récompense combat) et sur la séparation des 4 éléments.
- **Agent Juge Beauté/Fun :** **PASS mixte** — *Agent A* retenu sur `Impact_ShieldBlock_V2` (une version Agent B trop réverbérante aurait fatigué contre `ZombieBouclier` et `ZombieConeTriple`), *Agent B* retenu sur `Impact_Crit_V2`, `Bomb_Explode_V2` et les 4 accents élémentaires.
- **Agent Technique :** Les 4 accents élémentaires restent en `priority = 1`, `volume = 0.44–0.46`, `minIntervalSec = 0.075` afin d'être écartés en premier sous forte charge (`activePoolCount >= 18`).
- **Coordinateur :** Retient **Hybride A (`Impact_ShieldBlock_V2`) + B (`Impact_Crit_V2`, `Bomb_Explode_V2`, `Impact_Hit_V2`, éléments)**. Références `SOURCES.md #8` (débris différenciés par personnage), `#13` (confirmation kill/crit satisfaisante) et `#38` (éviter les explosions trop timides de BFN).

### Groupe F01-D — Capacités de Soutien / Tank / Économie (`Plant_TankFlex_V2`, `Shoot_Sun_V2`, `Shoot_AloeDocteur_V2` + roster `15` plantes)
- **Agent A :** Propose un léger bruit de bois creux pour `NoixGigaChad` et un ding simple pour `TournesolSkibidi`.
- **Agent B :** Propose `Plant_TankFlex_V2` (`F01_Plant_TankFlex_B.wav`, `0.42 s`) : montée de contraction musculaire (`220 → 410 Hz`) + coup de coque Karplus-Strong `340 Hz` + petite étincelle couronne d'or à `1174.7 Hz` ; pour `TournesolSkibidi` (`Shoot_Sun_V2`) un pop solaire chaud à 2 notes ; et pour `AloeDocteur` (`Shoot_AloeDocteur_V2`) un double « pschitt-bulle » apaisant de gel végétal.
- **Agent Critique & Juge Beauté/Fun :** **PASS Agent B** (`9.1/10` identité GigaChad — le coup creux boisé + scintillement de couronne raconte visuellement le flex sans un seul mot).
- **Agent Technique :** `Plant_TankFlex_V2` reste en `minIntervalSec = 0.14`, `maxConcurrent = 2`, `72.5 %` d'énergie utile `300 Hz–4 kHz`.
- **Coordinateur :** Retient **Agent B**. Référence `SOURCES.md #3` (Sunflower heal/sun distinct) & `#26` (identités sonores par ability).

### Groupe F01-E — Dégâts reçus, Mort & Victoire des Plantes (`Plant_Bitten`, `Plant_Death_V2`, `Plant_Victory`)
- **Agent A :** Propose `Plant_Death_A` (`F01_Plant_Death_A.wav`, `0.48 s`), un glissando vocalisé descendant comique (`520 → 155 Hz`) ponctué d'un dernier petit « pop » de feuille à `0.33 s`, et un froissement sec `Plant_Bitten` quand une plante se fait mordre.
- **Agent B (R1 sur `Plant_Victory`) :** Propose en R1 une fanfare cuivrée de `1.8 s` à la fin de la vague qui chevauche `Wave_Cleared`.
- **Agent Critique :** *Agent A* sur `Plant_Death_A` est clair, touchant et jamais glauque (`8.8/10`). En revanche, *Agent B* R1 sur `Plant_Victory` écrase le jingle `Wave_Cleared` (`1.8 s` trop long).
- **Agent Juge Beauté/Fun :** **VETO Round 1 sur `Plant_Victory` B** (conflit avec `Wave_Cleared` et fatigue après chaque vague) → **Round 2 (`Plant_Victory_R2`, `F01_Plant_Victory_R2.wav`, `0.55 s`)** : 4 notes marimba bois chaudes (`Do5-Mi5-Sol5-Do6`) + petit « wouhou ! » végétal en formant à `0.12 s`. **PASS Round 2**.
- **Coordinateur :** Retient **`Plant_Death_A`** (`Plant_Death_V2`), **`Plant_Bitten`** (A) et **`Plant_Victory` (R2)**. Référence `SOURCES.md #20` (taxonomie `dying` / `taking damage` / `celebrate`) & `#14` (Cactus death/damage).

---

## 2. Fiches Complètes à 13 Champs (Candidats Retenus & Clés Rejetées)

### Fiche F01.1 — `Shoot_Pea_V2` *(Retenu R2 — remplace `Shoot_Pea` pour `PistoSigma` et base hybrides)*
1. **Intention et personnalité :** Tir signature nerveux mais propre du Tireur de base : un pois pneumatique « pop ! » avec un zing végétal plein de caractère, dynamique dès la Vague 1.
2. **Description précise du son :** Courte aspiration d'air (`0–55 ms`) débouchant sur un claquement pneumatique rond (`620 → 185 Hz`), doublé d'un zing brillant contrôlé (`1250 → 2250 Hz`) et d'une courte queue d'air.
3. **Durée, attaque, decay, pitch et variation aléatoire :** Durée `0.26 s`, attaque `55 ms` (anticipation), decay `55 ms` après impact, `pitchMin = 0.94`, `pitchMax = 1.08`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (corps sinusoïdal + 2e harmonique `620 → 185 Hz`) + Accent (zing `1250 → 2250 Hz` à `0.28`) + Queue (souffle passe-bande `1.8 kHz` + room `11/19 ms` mix `0.12`).
5. **Volume relatif et priorité :** `volume = 0.58`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** Bus `"3D"`, courbe `Plot60` (`0.0` à `58` st, hard cull `62` st), `maxConcurrent = 3`, `minIntervalSec = 0.055` (`0.18 s` appliqué par espèce dans `PlayPlantShoot`).
7. **Synchronisation recommandée avec animation / VFX :** Départ à `t = 0` sur `PlantAnimAction` (`Shoot`) : les `55 ms` d'aspiration épousent exactement `plantAnticipationSec = 0.055`, le « pop » tombe pile au recul `Motor6D.C0` et au `MuzzlePop`.
8. **Prototype audio `.wav` isolé :** `F01_Shoot_Pea_V2_R2.wav` (`44.1 kHz`, Mono, `-1.7 dBFS`, `98.3 %` énergie `300 Hz–4 kHz`) — comparaison rejetée : `F01_Shoot_Pea_V2_A.wav`.
9. **Verdict critique zone par zone :** Attaque `9.0/10`, Corps `8.8/10`, Queue `8.5/10`, Identité Brainrot `8.7/10`, Lisibilité mobile `9.2/10`, Anti-fatigue `8.8/10`.
10. **Verdict juge beauté/fun :** **PASS en Round 2** (après VETO sur Agent A trop sec et réduction du zing R1 de Agent B).
11. **Verdict technique :** Zéro sous-basse inutile, `0` clipping, lisible à faible volume sur haut-parleur mobile, sûr à 20 parcelles.
12. **Candidate retenue & justification + références GW :** **R2 (`F01_Shoot_Pea_V2_R2.wav`)** — transposition de `SOURCES.md #2` (*PopCap zing*) et `#3` (séparation pré-tir / corps / sillage).
13. **Plan d'intégration futur (non appliqué) :** Remplacer `assetId` de `Shoot_Pea` (ou ajouter `Shoot_Pea_V2` avec alias) dans `AudioConfig.luau` ; aucun changement nécessaire dans `AudioManager.PlayPlantShoot`.

### Fiche F01.2 — `Shoot_DoubleSnap_V2` *(Retenu B — `CactusTungTung`)*
1. **Intention et personnalité :** Double pistolet or de cow-boy streetwear : sec, bois-métal claqué, rythme rapide alterné gauche/droite.
2. **Description précise du son :** Claquement sec de percuteur doré (`820 → 240 Hz`) + corps bois creux (`340 Hz`) + micro-queue claquant à `+75 ms` si `burstCount > 1`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.24 s`, attaque `3 ms`, decay `45 ms`, `pitchMin = 0.95`, `pitchMax = 1.12`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (claquement `820 → 240 Hz`) + Accent (bruit court `2.1 kHz`) + Queue (écho sec `9/17 ms`).
5. **Volume relatif et priorité :** `volume = 0.60`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** Bus `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.055` (second coup décalé `0.075 s` coupé automatiquement si `active3DCount >= 16`).
7. **Synchronisation recommandée :** Alternance `Muzzle_L` / `Muzzle_R` sur `ShootL` / `ShootR`.
8. **Prototype audio `.wav` isolé :** Dérivé de la même architecture que `F01_Shoot_Pea_V2_R2.wav` + `F01_Impact_Shield_A.wav` (version canonique `.wav` dédiée au pilote `BambouSniper` en `F02_Pilot_Bambou_Sniper_B.wav`).
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `8.5`, Queue `8.2`, Identité `8.8`, Mobile `9.0`, Anti-fatigue `8.5`.
10. **Verdict juge beauté/fun :** **PASS** — le décalage `75 ms` avec `pitchMult = 1.07` sur la 2e main rend le double Deagle immédiatement drôle et nerveux.
11. **Verdict technique :** Coupure automatique du 2e coup sous charge (`active3DCount >= 16`) déjà câblée dans `AudioManager.luau:1190`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #8` (Cactus signature distincte) & `#14` (Cactus percussif sec).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Shoot_DoubleSnap` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.3 — `Shoot_AcidBubble_V2` *(Retenu B — `ChampiAcide`)*
1. **Intention et personnalité :** Doubles canons d'épaule bio-toxiques qui crachent des globs acides visqueux et pétillants.
2. **Description précise du son :** Deux « BLOUP ! » décalés (`40 ms` et `115 ms`, `340 → 715 Hz` puis `390 → 820 Hz`) accompagnés d'un pschitt acide `2.3 kHz` et de 3 micro-bulles en queue.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.38 s`, attaque `4 ms`, decay `90 ms`, `pitchMin = 0.92`, `pitchMax = 1.10`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (double sweep montant liquide) + Accent (pétillement `2.3 kHz`) + Queue (3 micro-bulles aléatoires `620–840 Hz`).
5. **Volume relatif et priorité :** `volume = 0.60`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.055`.
7. **Synchronisation recommandée :** Sur l'écrasement du chapeau de `ChampiAcide` (`Joint_Hat` anticipation `0.075 s`) et éjection `Muzzle_L`/`Muzzle_R`.
8. **Prototype audio `.wav` isolé :** `F01_Shoot_Champi_Acid_B.wav` (`0.38 s`, `-1.8 dBFS`, `99.2 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.7`, Corps `9.0`, Queue `9.2`, Identité `9.3`, Mobile `9.4`, Anti-fatigue `8.9`.
10. **Verdict juge beauté/fun :** **PASS** — on « voit » les bulles vert fluo rien qu'à l'oreille.
11. **Verdict technique :** Aucune résonance stridente, énergie focalisée sur `400 Hz–2.8 kHz`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #25` (Stink Cloud / effets chimiques lisibles) & `#3` (séparation par couche).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Shoot_AcidBubble` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.4 — `Shoot_ThrowWhoosh_V2` *(Retenu B — `BombaBrainrot` tir en cloche + `Bomb_Fuse_V2`)*
1. **Intention et personnalité :** Lancer théâtral de dynamite vers la cible en cloche (`~0.45 s`), joyeusement explosif.
2. **Description précise du son :** Grésillement de mèche (`0–160 ms`) qui laisse place à un coup de mortier boisé chaud (`420 → 145 Hz`) suivi d'un arc whoosh montant/descendant (`340 → 620 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.46 s`, attaque `75 ms` (anticipation mèche), decay `280 ms`, `pitchMin = 0.93`, `pitchMax = 1.07`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (mortier harmonique `2x/3x`) + Accent (mèche `2.45 kHz` modulée `38 Hz`) + Queue (arc aérien `1.05 kHz` + room `15/29 ms`).
5. **Volume relatif et priorité :** `volume = 0.62`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.070`.
7. **Synchronisation recommandée :** `0–75 ms` sur l'inclinaison/gonflement de `BombaBrainrot`, lancement à `75 ms` depuis `Muzzle_Throw`.
8. **Prototype audio `.wav` isolé :** `F01_Shoot_Bomba_Lob_B.wav` (`0.46 s`, `-1.6 dBFS`, `91.5 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.1`, Corps `9.0`, Queue `8.9`, Identité `9.3`, Mobile `9.0`, Anti-fatigue `8.7`.
10. **Verdict juge beauté/fun :** **PASS** — parfait prélude à `Bomb_Explode`.
11. **Verdict technique :** Passe-haut `115 Hz` empêchant la bouillie dans les graves sur téléphone tout en conservant le poids via les harmoniques `2x/3x`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #4` (Engineer lance-grenades) & `#18` (Chili Bean Bomb).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Shoot_ThrowWhoosh` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.5 — `Impact_Crit_V2` *(Retenu B — Coup critique or)*
1. **Intention et personnalité :** Impact jubilatoire qui récompense immédiatement un critique `Brainrot` sans saturer la piste.
2. **Description précise du son :** Coup sec basse-médium (`480 → 120 Hz`) + craquement bref + deux tintements dorés ascendants (`Do6 → Mi6`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.32 s`, attaque `2 ms`, decay `120 ms`, `pitchMin = 0.96`, `pitchMax = 1.10`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (`480 → 120 Hz`) + Accent (crack `2.4 kHz`) + Queue (double clochette `1046.5 / 1318.5 Hz`).
5. **Volume relatif et priorité :** `volume = 0.74`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.055`.
7. **Synchronisation recommandée :** Synchronisé sur événement `"Crit"` de `CombatVFXBatch` (flash or `SurfaceAppearance.Color` `0.075 s` + `ShockRing`).
8. **Prototype audio `.wav` isolé :** `F01_Impact_Crit_B.wav` (`0.32 s`, `-1.6 dBFS`, `97.8 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.3`, Corps `8.8`, Queue `9.2`, Identité `9.1`, Mobile `9.5`, Anti-fatigue `8.7`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** `0` clip, très distinct d'`Impact_Hit` grâce à la tierce majeure dorée.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #13` (Killpop satisfaction) & `#31` (identité reconnaissable sans visuel).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Impact_Crit` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.6 — `Impact_ShieldBlock_V2` *(Retenu A — Blocage bouclier / armure)*
1. **Intention et personnalité :** Information tactile instantanée que l'armure absorbe le projectile (et coup plus aigu à `pitchMult = 1.15` quand `broken == true`).
2. **Description précise du son :** Clang creux plastique/acier à 4 fréquences propres (`540/890/1460/2180 Hz`) avec snap frontal bref `2.8 kHz`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.28 s`, attaque `1 ms`, decay `75 ms`, `pitchMin = 0.92`, `pitchMax = 1.12`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (4 modes métalliques amortis) + Accent (snap `2.8 kHz`) + Queue (room `9/17 ms` mix `0.12`).
5. **Volume relatif et priorité :** `volume = 0.65`, `priority = 2` (`3` si `broken`).
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.055`.
7. **Synchronisation recommandée :** Sur événement `"S"` (`ShieldBlock`) + flash cyan `(95, 225, 255)`.
8. **Prototype audio `.wav` isolé :** `F01_Impact_Shield_A.wav` (`0.28 s`, `-1.9 dBFS`, `99.6 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.0`, Corps `8.7`, Queue `8.2`, Identité `8.6`, Mobile `9.4`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS Agent A** (Agent B jugé trop réverbérant en tir soutenu).
11. **Verdict technique :** Decay rapide `<= 75 ms` évitant l'empilement sur `ZombieBouclier`.
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #34` (préserver la lisibilité des couches d'armes sous charge).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Impact_ShieldBlock` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.7 — `Plant_TankFlex_V2` *(Retenu B — Capacité `NoixGigaChad`)*
1. **Intention et personnalité :** Pose bodybuilder GigaChad comique : contraction fière suivie d'un coup de poing sur la coque boisée et d'un éclat de couronne d'or.
2. **Description précise du son :** Montée tendue (`220 → 410 Hz`) puis choc de coque creuse Karplus-Strong (`340 Hz`) + thud rond + scintillement bref `1174.7 Hz`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.42 s`, attaque `30 ms`, decay `140 ms`, `pitchMin = 0.92`, `pitchMax = 1.06`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (flex `220 → 410 Hz`) + Accent (Karplus-Strong noix `340 Hz` + thud) + Queue (éclat couronne `1174.7 Hz`).
5. **Volume relatif et priorité :** `volume = 0.62`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.140`.
7. **Synchronisation recommandée :** Sur clip `Flex` de `NoixGigaChad` (`Joint_Limbs`).
8. **Prototype audio `.wav` isolé :** `F01_Plant_TankFlex_B.wav` (`0.42 s`, `-1.8 dBFS`, `72.5 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.6`, Corps `9.1`, Queue `8.8`, Identité `9.5`, Mobile `8.7`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS** — caractère GigaChad instantané.
11. **Verdict technique :** `minIntervalSec = 0.14` évite le spam si 4 zombies mordent en même temps.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #1` (effets bois/cloche de boxe) & `#39` (humour identitaire).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Plant_TankFlex` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.8 — `Plant_Death_V2` *(Retenu A — Mort d'une plante)*
1. **Intention et personnalité :** Adieu dramatique mais cartoon lorsqu'une plante cède sous les morsures.
2. **Description précise du son :** Soupir végétal descendant en formant (`520 → 155 Hz` avec léger vibrato tremblant `9 Hz`) ponctué d'un petit « pop » de feuille final à `0.33 s`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.48 s`, attaque `15 ms`, decay `360 ms`, `pitchMin = 0.92`, `pitchMax = 1.06`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (formant `580 / 1180 Hz`) + Accent (souffle feuille) + Queue (pop final `480 → 260 Hz`).
5. **Volume relatif et priorité :** `volume = 0.72`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.090`.
7. **Synchronisation recommandée :** Sur événement `"P"` (`Plant_Death`) dans `CombatVFXBatch`.
8. **Prototype audio `.wav` isolé :** `F01_Plant_Death_A.wav` (`0.48 s`, `-1.9 dBFS`, `99.5 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.5`, Corps `8.9`, Queue `8.8`, Identité `9.0`, Mobile `9.4`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS** — signale clairement la perte d'une défense sans être sinistre.
11. **Verdict technique :** Priorité `3` pour prévenir le joueur même en plein combat.
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #14` & `#20` (catégorie vocale `dying` lisible).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Plant_Death` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F01.9 — `Plant_Victory` *(Retenu R2 — Célébration plantes fin de vague)*
1. **Intention et personnalité :** Petit cri de joie collectif des plantes survivantes à la fin d'une vague sans écraser `Wave_Cleared`.
2. **Description précise du son :** Quatre notes bois/marimba légères (`Do5-Mi5-Sol5-Do6`) doublées d'un court « wouhou ! » végétal ascendant en formant.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.55 s`, attaque `3 ms`, decay `320 ms`, `pitchMin = 0.96`, `pitchMax = 1.05`, `volumeJitter = 0.03`.
4. **Couches sonores :** Base (marimba chaud `Do5..Do6`) + Accent (voix formant `720 / 1650 Hz`) + Queue (room `14/26/41 ms`).
5. **Volume relatif et priorité :** `volume = 0.64`, `priority = 3`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 1`, `minIntervalSec = 1.200`.
7. **Synchronisation recommandée :** Joué `0.22 s` après `WaveCleared` au centre de la parcelle du joueur pendant l'animation `Celebrate`/`Idle` joyeux.
8. **Prototype audio `.wav` isolé :** `F01_Plant_Victory_R2.wav` (`0.55 s`, `-1.7 dBFS`, `100 %` énergie `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.8`, Corps `8.9`, Queue `8.7`, Identité `9.2`, Mobile `9.5`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS en Round 2** (après **VETO R1** contre la fanfare `1.8 s` d'Agent B qui doublonnait avec `Wave_Cleared`).
11. **Verdict technique :** `maxConcurrent = 1` + `minIntervalSec = 1.2 s` pour éviter un chœur cacophonique si 15 plantes célèbrent.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #20` (catégorie `celebrate`) & `#18` (humour léger).
13. **Plan d'intégration futur (non appliqué) :** Ajouter `Plant_Victory` dans `AudioConfig_PropositionRefonte.luau` et déclencher 1 fois par vague sur `WaveCleared` dans `AudioManager_PropositionHooks.luau`.

### Fiche F01.10 — `Plant_Bitten` & Clés Complémentaires (`Impact_Hit_V2`, `Bomb_Explode_V2`, `Shoot_Sun_V2`, `Impact_Fire/Ice/Acid/Brainrot_V2`)
1. **Intention et personnalité :** Compléter les 8 sous-états de `F01` : froissement végétal quand une plante reçoit des dégâts (`Plant_Bitten`), explosion cartoon propre (`Bomb_Explode_V2`), récolte solaire (`Shoot_Sun_V2`) et les 4 accents élémentaires.
2. **Description précise du son :** `Plant_Bitten` = froissement feuille court (`1.1 kHz` + micro-« aïe » `380 → 260 Hz`, `0.18 s`) ; `Bomb_Explode_V2` = thump `320 → 75 Hz` + craquement festif `1.6 kHz` (`0.42 s`) ; `Shoot_Sun_V2` = pop doux + deux notes chaudes (`0.30 s`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.18–0.42 s`, attaque `2–5 ms`, `pitchMin = 0.92`, `pitchMax = 1.10`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (corps organique) + Accent (élémentaire / croquant) + Queue courte `<= 180 ms`.
5. **Volume relatif et priorité :** `Plant_Bitten` `0.56` (`priority 2`), `Bomb_Explode_V2` `0.80` (`priority 3`), `Impact_*` élémentaires `0.44–0.46` (`priority 1`).
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2–4`, `minIntervalSec = 0.050–0.120`.
7. **Synchronisation recommandée :** `Plant_Bitten` couplé à `Zombie_Bite` (`+20 ms`), `Bomb_Explode_V2` sur `"X"`, `Shoot_Sun_V2` sur `PlayPlantHarvest`.
8. **Prototype audio `.wav` isolé :** Dérivés des architectures vérifiées `F01_Shoot_Bomba_Lob_B.wav`, `F01_Impact_Crit_B.wav` et `F05_Orb_Collect_B.wav`.
9. **Verdict critique zone par zone :** Moyenne `8.8/10` — hiérarchie nette entre tir normal, critique, explosion et dégâts reçus.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Les 4 éléments restent en `priority = 1` pour préserver le budget `24` voix 3D sur mobile.
12. **Candidate retenue & justification + références GW :** Retenus — `SOURCES.md #8`, `#18`, `#38`.
13. **Plan d'intégration futur (non appliqué) :** Enregistrés dans `AudioConfig_PropositionRefonte.luau` avec mapping rétrocompatible exact.

---

## 3. Archive des Candidats Rejetés (F01)

| Candidat Rejeté | Prototype `.wav` | Paramètres Clés | Raison Exacte du Rejet / Veto |
| :--- | :--- | :--- | :--- |
| `Shoot_Pea_V2_A` (Agent A) | `F01_Shoot_Pea_V2_A.wav` | `0.20 s`, `-2.2 dBFS`, `440→210 Hz` seul | Trop sec/fade (« pew » générique interdit par `NOTES-REFERENCES.md §1`), sans pré-souffle `55 ms`. |
| `Shoot_Pea_V2_B_R1` (Agent B R1) | — *(corrigé en R2)* | `0.26 s`, zing `2.25 kHz` à gain `0.65` | **VETO Juge** : aigües fatigantes quand 6+ plantes tirent sous Coup de Jus `4 s` (`F01_Shoot_Pea_V2_R2.wav` abaisse le zing à `0.28`). |
| `Impact_Shield_B` (Agent B) | — | `0.45 s`, longue réverb métallique | Trop envahissant contre `ZombieBouclier` / `ZombieConeTriple` ; masque les tirs de rafale. |
| `Plant_Victory_R1` (Agent B R1) | — | `1.80 s`, fanfare cuivre longue | **VETO Juge** : entre en collision directe avec le jingle global `Wave_Cleared`. Remplacé par `F01_Plant_Victory_R2.wav` (`0.55 s`). |

---

## Table Récapitulative des Clés Audio (F01)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- | :---: |
| `Shoot_Pea_V2` *(alias `Shoot_Pea`)* | `3D` | `tir` | `2` | `0.58` | `0.94` | `1.08` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `F01_Shoot_Pea_V2_R2.wav` | Retenu |
| `Shoot_Pea_V2_A` | `3D` | `tir` | `2` | `0.52` | `0.94` | `1.06` | `0.05` | `0.055` | `3` | `Plot60` | `false` | `F01_Shoot_Pea_V2_A.wav` | Rejeté |
| `Shoot_DoubleSnap_V2` *(alias `Shoot_DoubleSnap`)* | `3D` | `tir` | `2` | `0.60` | `0.95` | `1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `F01_Shoot_Pea_V2_R2.wav` | Retenu |
| `Shoot_AcidBubble_V2` *(alias `Shoot_AcidBubble`)* | `3D` | `tir` | `2` | `0.60` | `0.92` | `1.10` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `F01_Shoot_Champi_Acid_B.wav` | Retenu |
| `Shoot_ThrowWhoosh_V2` *(alias `Shoot_ThrowWhoosh`)* | `3D` | `tir` | `2` | `0.62` | `0.93` | `1.07` | `0.06` | `0.070` | `3` | `Plot60` | `false` | `F01_Shoot_Bomba_Lob_B.wav` | Retenu |
| `Bomb_Fuse_V2` *(alias `Bomb_Fuse`)* | `3D` | `capacite_speciale` | `1` | `0.48` | `0.95` | `1.08` | `0.05` | `0.120` | `2` | `Plot60` | `false` | `F01_Shoot_Bomba_Lob_B.wav` | Retenu |
| `Bomb_Explode_V2` *(alias `Bomb_Explode`)* | `3D` | `impact` | `3` | `0.80` | `0.90` | `1.08` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `F01_Shoot_Bomba_Lob_B.wav` | Retenu |
| `Impact_Hit_V2` *(alias `Impact_Hit`)* | `3D` | `impact` | `2` | `0.54` | `0.90` | `1.14` | `0.06` | `0.050` | `4` | `Plot60` | `false` | `F01_Shoot_Pea_V2_R2.wav` | Retenu |
| `Impact_Crit_V2` *(alias `Impact_Crit`)* | `3D` | `impact` | `3` | `0.74` | `0.96` | `1.10` | `0.05` | `0.055` | `3` | `Plot60` | `false` | `F01_Impact_Crit_B.wav` | Retenu |
| `Impact_ShieldBlock_V2` *(alias `Impact_ShieldBlock`)* | `3D` | `impact` | `2` | `0.65` | `0.92` | `1.12` | `0.06` | `0.055` | `3` | `Plot60` | `false` | `F01_Impact_Shield_A.wav` | Retenu |
| `Impact_Fire_V2` *(alias `Impact_Fire`)* | `3D` | `impact` | `1` | `0.44` | `0.92` | `1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `F01_Shoot_Bomba_Lob_B.wav` | Retenu |
| `Impact_Ice_V2` *(alias `Impact_Ice`)* | `3D` | `impact` | `1` | `0.44` | `0.94` | `1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `F02_Pilot_Lotus_Cristal_B.wav` | Retenu |
| `Impact_Acid_V2` *(alias `Impact_Acid`)* | `3D` | `impact` | `1` | `0.46` | `0.92` | `1.10` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `F01_Shoot_Champi_Acid_B.wav` | Retenu |
| `Impact_Brainrot_V2` *(alias `Impact_Brainrot`)* | `3D` | `impact` | `1` | `0.46` | `0.94` | `1.12` | `0.05` | `0.075` | `3` | `Plot60` | `false` | `F01_Impact_Crit_B.wav` | Retenu |
| `Plant_TankFlex_V2` *(alias `Plant_TankFlex`)* | `3D` | `capacite_speciale` | `2` | `0.62` | `0.92` | `1.06` | `0.05` | `0.140` | `2` | `Plot60` | `false` | `F01_Plant_TankFlex_B.wav` | Retenu |
| `Shoot_Sun_V2` *(alias `Shoot_Sun`)* | `3D` | `recompense` | `2` | `0.56` | `0.96` | `1.06` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F05_Orb_Collect_B.wav` | Retenu |
| `Plant_Bitten` | `3D` | `degats` | `2` | `0.56` | `0.92` | `1.08` | `0.05` | `0.120` | `3` | `Plot60` | `false` | `F01_Plant_Death_A.wav` | Retenu |
| `Plant_Death_V2` *(alias `Plant_Death`)* | `3D` | `mort` | `3` | `0.72` | `0.92` | `1.06` | `0.04` | `0.090` | `2` | `Plot60` | `false` | `F01_Plant_Death_A.wav` | Retenu |
| `Plant_Victory` | `3D` | `recompense` | `3` | `0.64` | `0.96` | `1.05` | `0.03` | `1.200` | `1` | `Plot60` | `false` | `F01_Plant_Victory_R2.wav` | Retenu |
