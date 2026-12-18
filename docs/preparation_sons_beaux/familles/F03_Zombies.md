# Famille F03 — Zombies, Équipements & Boss (`ZombieBoss` + `ZombieTitanChantier`)

> **Statut :** Dossier isolé de refonte sonore — **Niveau 4 « Abusé contrôlé »** (*Charte Juice Mode B*).  
> **Couverture des 6 sous-éléments obligatoires (`SPEC.md` §2.1 & `MECANIQUES_15_ZOMBIES.md`) :**  
> 1. Apparition (`Zombie_Spawn_V2`)  
> 2. Déplacement (`Zombie_Move_Step` : marche, sprint `ZombieSprinter`, dérapage `ZombieRoller`, glissement)  
> 3. Dégâts (`Zombie_Bite_V2`, `Boss_Attack_V2`)  
> 4. Mort (`Zombie_Death_V2` shrink-pop `0.18 s`, `Zombie_GigognePop_V2`, `Boss_Death_V2`)  
> 5. Boss arrivée & stomp (`Boss_Arrival_V2`, `Boss_Stomp_V2`, `Boss_Stun_V2` sur `Boss80` + `Boss_TitanChantier_Warning` & `Zombie_TitanChantierSlam_V2`)  
> 6. Équipements (`FrontShield` / `ZombieBouclier`, `Equip_PotHat` / `ZombieChefMetal`, `Equip_FridgeDoor` / `ZombieBelier`, `Equip_MirrorShield` / `ZombieMiroir`, `ZombieRuche` mini-drones)  
> **Prototypes `.wav` associés (7 fichiers Mono 44.1 kHz 16-bit dans `prototypes_audio/`, plus `F02_Pilot_ZombieBasique_DeathPop_B.wav`) :**  
> `F03_Zombie_Spawn_A.wav`, `F03_Zombie_Bite_B.wav`, `F03_Boss_Arrival_B.wav`, `F03_Boss_Stomp_R2.wav`, `F03_Titan_DrillSlam_B.wav`, `F03_Equip_MetalClang_B.wav`, `F03_Zombie_RucheBuzz_B.wav`.

---

## 1. Compétition Multi-Agents (6 Rôles) par Groupe

### Groupe F03-A — Apparition, Déplacement & Morsures (`Zombie_Spawn_V2`, `Zombie_Move_Step`, `Zombie_Bite_V2`, `Zombie_Death_V2`)
- **Agent A :** Propose `F03_Zombie_Spawn_A.wav` (`0.46 s`), une sortie de terreau étouffée (`520 Hz`) doublée d'un gémissement formant grave montant (`110 → 145 Hz`) sans agresser quand 4 zombies sortent ensemble, ainsi qu'un pas sourd discret `Zombie_Move_Step` coupé automatiquement en mode `Léger` et `> 90` st.
- **Agent B :** Propose `F03_Zombie_Bite_B.wav` (`0.28 s`), une morsure cartoon juteuse (`410 → 115 Hz` + craquement de feuille `1.95 kHz` + squish `280 → 520 Hz`) et `F02_Pilot_ZombieBasique_DeathPop_B.wav` (`0.36 s`) pour la mort shrink-pop `0.18 s`.
- **Agent Critique :** *Agent A* excelle sur le spawn (`8.9/10`, propre et non saturant en vague). *Agent B* excelle sur la morsure (`9.2/10`) et la mort pop vinyle (`9.4/10`).
- **Agent Juge Beauté/Fun :** **PASS mixte** — *Agent A* retenu sur `Zombie_Spawn_V2` & `Zombie_Move_Step`, *Agent B* retenu sur `Zombie_Bite_V2` & `Zombie_Death_V2`.
- **Agent Technique :** `Zombie_Spawn_V2` limité par compartiment spatial `55 st` (`minIntervalSec = 1.600`, `maxConcurrent = 2`). `Zombie_Move_Step` reste en `priority = 1`, `volume = 0.34`, désactivé en `Léger`.
- **Coordinateur :** Retient **A (`Spawn`, `Move_Step`) + B (`Bite`, `Death`)**. Références `SOURCES.md #11` (voix zombies) & `#20` (`spawn` / `run` / `dying`).

### Groupe F03-B — Boss `ZombieBoss` & Mini-Boss `ZombieTitanChantier` (`Boss_Arrival_V2`, `Boss_Stomp_V2`, `Boss_Stun_V2`, `Boss_Death_V2`, `Zombie_TitanChantierSlam_V2`)
- **Agent A :** Propose une sirène grave simple pour l'arrivée et un coup de basse unique pour le stomp.
- **Agent B (Round 1 sur `Boss_Stomp`) :** Propose un coup infra-basse pur centré à `55–80 Hz` très lourd.
- **Agent Critique :** *Agent B R1* disparaît littéralement sur haut-parleur mobile (énergie `300 Hz–4 kHz < 12 %` !) et fait saturer le bus 3D au casque.
- **Agent Juge Beauté/Fun :** **VETO Round 1 sur `Boss_Stomp` infra-basse** → **Round 2 (`F03_Boss_Stomp_R2.wav`, `0.70 s`)** : 3 couches lisibles inspirées du Giga Gargantuar GW1 (`SOURCES.md #10`) : levée d'air `0.11 s` → impact multi-bandes (`sub 240→82 Hz` + `mid_punch 680/1020 Hz` + gravier `1.45 kHz`) → queue pourpre cristalline `622.25 Hz` synchronisée sur la vignette pourpre `0.18 s`. Sur `Boss_Arrival_B` (`0.95 s`), double note de corne royale grotesque (`Ré3 → La2`) + tassement `7.5` studs. Sur `ZombieTitanChantier` (`F03_Titan_DrillSlam_B.wav`, `0.68 s`), double bip de gyrophare orange (`1380 Hz`, avertissement `1.0 s` !) puis rafale de `5` coups percussifs de marteau-piqueur + gravier.
- **Agent Technique :** Passe-haut `95 Hz` sur Boss (`115 Hz` sur Titan), courbe `Boss80` (`0.0` à `76` st, hard cull `78` st), `priority = 4` (jamais volé par `<= 3`), `61.8–91.4 %` d'énergie dans `300 Hz–4 kHz` (parfaitement lisible sur téléphone !).
- **Coordinateur :** Retient **`Boss_Arrival_B`**, **`Boss_Stomp_R2`**, **`Titan_DrillSlam_B`**. Références `SOURCES.md #9` (Gargantuar pas lourds & chute), `#10` (Giga Gargantuar multi-couches `charge/core/hifi/tail/width`) & `#43` (Mindblower sirène + payoff).

### Groupe F03-C — Équipements & Drones (`FrontShield`, `Equip_PotHat`, `Equip_FridgeDoor`, `Equip_MirrorShield`, `ZombieRuche`)
- **Agent A :** Propose de réutiliser `Impact_ShieldBlock` partout sans distinction entre marmite, porte de frigo et miroir disco.
- **Agent B :** Propose de différencier les équipements (`F03_Equip_MetalClang_B.wav`, `0.38 s`, résonance tôle/marmite FM cartoon pour `Equip_PotHat` & `Equip_FridgeDoor` + sparkle disco `Zombie_MiroirSparkle_V2` pour `Equip_MirrorShield` + `F03_Zombie_RucheBuzz_B.wav`, `0.50 s`, bourdonnement triple-fréquence + 3 mini-pops d'essaimage sur 3 lignes pour `ZombieRuche`).
- **Agent Critique & Juge Beauté/Fun :** **PASS Agent B** — le joueur entend immédiatement la différence entre un bouclier SWAT (`Impact_Shield_A`), une marmite/porte de frigo (`Equip_MetalClang_B`), un miroir disco qui renvoie un tir et l'essaim 3 lignes de `ZombieRuche` !
- **Agent Technique :** `ZombieRuche` reste plafonné à `6` drones actifs par parcelle côté serveur (`MECANIQUES_15_ZOMBIES.md §3.9`), `maxConcurrent = 2`, `minIntervalSec = 0.250`.
- **Coordinateur :** Retient **Agent B**. Références `SOURCES.md #4` (Engineer drone deploy) & `#8` (impacts/débris différenciés par personnage).

---

## 2. Fiches Complètes à 13 Champs (F03)

### Fiche F03.1 — `Zombie_Spawn_V2` *(Retenu A — Apparition zombie)*
1. **Intention et personnalité :** Signal clair d'entrée en piste sans envahir les vagues de 15 zombies.
2. **Description précise du son :** Grattement de terreau étouffé (`520 Hz`) + gémissement formant court montant (`110 → 145 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.46 s`, attaque `20 ms`, decay `320 ms`, `pitchMin = 0.90`, `pitchMax = 1.12`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (formant `450/1020 Hz`) + Accent (terreau `520 Hz`) + Queue (room `15/28 ms`).
5. **Volume relatif et priorité :** `volume = 0.52`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 1.600` (bucket spatial `55 st`).
7. **Synchronisation recommandée :** Sur `PlayZombieEvent("ZombieSpawn", ...)` à l'émergence au bord droit de la parcelle.
8. **Prototype audio `.wav` isolé :** `F03_Zombie_Spawn_A.wav` (`0.46 s`, `-1.9 dBFS`, `86.4 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.5`, Corps `8.8`, Queue `8.6`, Identité `8.7`, Mobile `9.0`, Anti-fatigue `9.3`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Cooldown spatial `1.6 s` très efficace contre le spam de début de vague.
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #11` & `#20`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Zombie_Spawn` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F03.2 — `Zombie_Move_Step` *(Retenu A — Déplacement marche/sprint/roller)*
1. **Intention et personnalité :** Vie du terrain subtile : pas patauds ou sifflement léger de rollers sans jamais masquer les tirs.
2. **Description précise du son :** Pas souple caoutchouc (`220 → 95 Hz` + gravier `900 Hz`, `0.14 s`) ; joué avec `pitchMult = 1.25` pour `ZombieSprinter` et `ZombieRoller`.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.14 s`, attaque `4 ms`, decay `60 ms`, `pitchMin = 0.88`, `pitchMax = 1.15`, `volumeJitter = 0.08`.
4. **Couches sonores :** Base (semelle caoutchouc) + Accent (gravier pelouse) + Queue sèche.
5. **Volume relatif et priorité :** `volume = 0.34`, `priority = 1`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.280` (coupé automatiquement en mode `Léger` et `> 90` st).
7. **Synchronisation recommandée :** Synchronisé avec la boucle `smoothSpeed > 3.8` et la poussière de course dans `ZombieAnimationController.luau`.
8. **Prototype audio `.wav` isolé :** Utilise la couche pas de `F02_Pilot_ZombieBasique_Groan_B.wav` (`0..0.14 s`).
9. **Verdict critique zone par zone :** Attaque `8.4`, Corps `8.2`, Queue `8.0`, Identité `8.5`, Mobile `8.6`, Anti-fatigue `9.4`.
10. **Verdict juge beauté/fun :** **PASS** (coupé en `Léger` selon Charte §4).
11. **Verdict technique :** `priority = 1` garantit zéro vol de voix face aux tirs et aux Boss.
12. **Candidate retenue & justification + références GW :** Retenu A — `SOURCES.md #9` & `#34` (priorisation Switch/mobile).
13. **Plan d'intégration futur (non appliqué) :** Ajout de `Zombie_Move_Step` dans `AudioConfig_PropositionRefonte.luau` + check qualité `Eleve` dans `AudioManager_PropositionHooks.luau`.

### Fiche F03.3 — `Zombie_Bite_V2` *(Retenu B — Dégâts morsure)*
1. **Intention et personnalité :** Alerte claire qu'une plante se fait grignoter en première ligne.
2. **Description précise du son :** Claquement sec de mâchoire (`410 → 115 Hz`) + craquement croustillant de feuille (`1.95 kHz`) + petit squish humide (`280 → 520 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.28 s`, attaque `2 ms`, decay `40 ms`, `pitchMin = 0.90`, `pitchMax = 1.12`, `volumeJitter = 0.06`.
4. **Couches sonores :** Base (chomp) + Accent (crunch feuille `1.95 kHz`) + Queue (squish `10/19 ms`).
5. **Volume relatif et priorité :** `volume = 0.60`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.080` (`0.16 s` dans `PlayCombatEvent`).
7. **Synchronisation recommandée :** Sur événement `"B"` (`ZBite`) du `CombatVFXBatch`.
8. **Prototype audio `.wav` isolé :** `F03_Zombie_Bite_B.wav` (`0.28 s`, `-1.7 dBFS`, `72.4 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.2`, Corps `9.0`, Queue `8.8`, Identité `9.1`, Mobile `9.1`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Très distinct de `DioneeCroqueuse` (plus court, sans le burp punk).
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #17` & `#20`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Zombie_Bite` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F03.4 — `Boss_Arrival_V2` *(Retenu B — Arrivée `ZombieBoss`)*
1. **Intention et personnalité :** Entrée royale comique et imposante du Méga-Zombie Boss (`7.51` studs, couronne d'or).
2. **Description précise du son :** Deux notes de corne royale cuivrée grotesque (`Ré3 → La2`, harmoniques `2x..6x` riches) suivies à `0.28 s` d'un tassement lourd au sol + gravier.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.95 s`, attaque `25 ms`, decay `620 ms`, `pitchMin = 0.98`, `pitchMax = 1.02`, `volumeJitter = 0.02`.
4. **Couches sonores :** Base (corne royale 6 harmoniques) + Accent (boom `210→82 Hz`) + Queue (gravier + room `19/35/53 ms`).
5. **Volume relatif et priorité :** `volume = 0.82`, `priority = 4` (protégée contre tout vol).
6. **Distance 3D, rolloff et voix max :** `"SFX"` (2D) ou `"3D"` (`Boss80` selon appelant, `AudioManager.luau:1349` / `1520`), `maxConcurrent = 1`, `minIntervalSec = 0.800`.
7. **Synchronisation recommandée :** Sur `BossArrival` (double `ShockRing` pourpre/or + micro-shake `0.38 s` en `Élevé`).
8. **Prototype audio `.wav` isolé :** `F03_Boss_Arrival_B.wav` (`0.95 s`, `-1.5 dBFS`, `64.3 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.3`, Corps `9.4`, Queue `9.1`, Identité `9.5`, Mobile `8.8`, Anti-fatigue `9.2`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Passe-haut `95 Hz` + harmoniques `2x..4x` rendant la corne royale massive même sur haut-parleur de téléphone.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #15` (*D Boss is here*) & `#9` (Gargantuar).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Boss_Arrival` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F03.5 — `Boss_Stomp_V2` *(Retenu R2 — Stomp `Boss80` après VETO R1)*
1. **Intention et personnalité :** Onde de choc majeure qui secoue la ligne et étourdit les plantes sans noyer le mix.
2. **Description précise du son :** Courte levée d'air (`0.11 s`) suivie d'un stomp à 3 couches : basse contrôlée (`240 → 82 Hz`), punch médium (`680/1020 Hz`), gravier (`1.45 kHz`) et résonance pourpre (`622.25 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.70 s`, attaque `110 ms` (levée), decay `450 ms`, `pitchMin = 0.94`, `pitchMax = 1.04`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (sub + mid_punch) + Accent (levée + gravier) + Queue (shimmer pourpre + room `17/31/48 ms`).
5. **Volume relatif et priorité :** `volume = 0.86`, `priority = 4`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Boss80` (`0.0` à `76` st, hard cull `78` st), `maxConcurrent = 2`, `minIntervalSec = 0.450`.
7. **Synchronisation recommandée :** Levée sur l'amorce de `ZBossStomp`, impact à `0.11 s` avec `BossShockBeam` + vignette pourpre `0.18 s` + `Boss_Stun`.
8. **Prototype audio `.wav` isolé :** `F03_Boss_Stomp_R2.wav` (`0.70 s`, `-1.4 dBFS`, `61.8 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.5`, Corps `9.4`, Queue `9.2`, Identité `9.3`, Mobile `9.1`, Anti-fatigue `9.0`.
10. **Verdict juge beauté/fun :** **PASS Round 2** (après **VETO R1** sur le stomp infra-basse inaudible sur mobile).
11. **Verdict technique :** Couverture spectrale complète `95 Hz–3 kHz`, zéro saturation.
12. **Candidate retenue & justification + références GW :** Retenu R2 — `SOURCES.md #10` (Giga Gargantuar multi-couches `charge/core/hifi/tail/width`).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Boss_Stomp` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F03.6 — `Zombie_TitanChantierSlam_V2` *(Retenu B — Mini-Boss `ZombieTitanChantier`)*
1. **Intention et personnalité :** Ouvrier colossal brutal : alarme gyrophare orange suivie d'une rafale de marteau-piqueur sur les 2 cases devant lui.
2. **Description précise du son :** Double bip d'avertissement chantier (`1380 Hz` à `0.00` & `0.11 s`) puis 5 coups percussifs rapides de marteau-piqueur (`480 → 175 Hz` + clangs `1.95 kHz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.68 s`, attaque `4 ms`, decay `120 ms` sur le dernier coup, `pitchMin = 0.92`, `pitchMax = 1.04`, `volumeJitter = 0.04`.
4. **Couches sonores :** Base (5 coups foreuse) + Accent (2 bips gyrophare `1380 Hz`) + Queue (clangs gravier `14/27 ms`).
5. **Volume relatif et priorité :** `volume = 0.80`, `priority = 4`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Boss80`, `maxConcurrent = 2`, `minIntervalSec = 0.300`.
7. **Synchronisation recommandée :** Double bip durant l'arrêt d'avertissement `1.0 s` (gyrophare), rafale marteau-piqueur sur clip `ZSlamDrill` + `VFXMesh_ShockRing` orange.
8. **Prototype audio `.wav` isolé :** `F03_Titan_DrillSlam_B.wav` (`0.68 s`, `-1.5 dBFS`, `91.4 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.4`, Corps `9.3`, Queue `8.9`, Identité `9.7`, Mobile `9.6`, Anti-fatigue `8.8`.
10. **Verdict juge beauté/fun :** **PASS** — immédiatement identifiable les yeux fermés vs le Roi Boss.
11. **Verdict technique :** `91.4 %` dans `300 Hz–4 kHz`, lisible au milieu de 20 plantes.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #30` (Mech/Boss signature) & `#43` (sirène d'alerte).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Zombie_TitanChantierSlam` + `Boss_TitanChantier_Warning` dans `AudioConfig_PropositionRefonte.luau`.

### Fiche F03.7 — `Equip_MetalClang_V2` *(Retenu B — `Equip_PotHat`, `Equip_FridgeDoor`, `FrontShield`, `Equip_MirrorShield`)*
1. **Intention et personnalité :** Impact cartoon de casserole / porte de frigo qui sonne creux avec humour (et variante miroir disco `Zombie_MiroirSparkle_V2`).
2. **Description précise du son :** Quatre modes de tôle vibrante (`495 / 985 / 1590 / 2420 Hz`) légèrement modulés en FM à `45 Hz` à l'impact pour l'effet « BOING-CLANG ! » de marmite.
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.38 s`, attaque `1 ms`, decay `110 ms`, `pitchMin = 0.92`, `pitchMax = 1.10`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (4 modes métalliques creux) + Accent (modulation FM `45 Hz` de tôle) + Queue (`11/20 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 3`, `minIntervalSec = 0.100`.
7. **Synchronisation recommandée :** Sur ricochet projectile (`ZombieChefMetal`), choc `Equip_FridgeDoor` (`ZombieBelier`) ou arrachage par `OrchideeAimant`.
8. **Prototype audio `.wav` isolé :** `F03_Equip_MetalClang_B.wav` (`0.38 s`, `-1.7 dBFS`, `99.6 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `9.3`, Corps `9.1`, Queue `9.0`, Identité `9.5`, Mobile `9.6`, Anti-fatigue `8.8`.
10. **Verdict juge beauté/fun :** **PASS** — évoque instantanément la marmite cartoon sans être strident.
11. **Verdict technique :** Decay modéré `<= 110 ms`, `99.6 %` d'énergie `300 Hz–4 kHz`.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #8` & `#40`.
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Zombie_ChefMetalClang` + partage sur `Equip_FridgeDoor` (`Zombie_BelierCharge`) et `Zombie_MiroirSparkle`.

### Fiche F03.8 — `Zombie_RucheBuzz_V2` *(Retenu B — `ZombieRuche` + 3 mini-drones)*
1. **Intention et personnalité :** Bourdonnement comique de 3 mini-drones qui s'égaillent sur 3 lignes voisines.
2. **Description précise du son :** Essaim tri-fréquence (`235 / 248 / 476 Hz` modulé `24–27 Hz`) filtré à `750 Hz`, ponctué de 3 mini-pops ascendants de décollage (`880 / 1040 / 1220 Hz`).
3. **Durée, attaque, decay, pitch et variation aléatoire :** `0.50 s`, attaque `50 ms`, decay `400 ms`, `pitchMin = 0.94`, `pitchMax = 1.08`, `volumeJitter = 0.05`.
4. **Couches sonores :** Base (bourdonnement 3 drones) + Accent (3 pops de lancement) + Queue (`13/24 ms`).
5. **Volume relatif et priorité :** `volume = 0.66`, `priority = 2`.
6. **Distance 3D, rolloff et voix max :** `"3D"`, `Plot60`, `maxConcurrent = 2`, `minIntervalSec = 0.250`.
7. **Synchronisation recommandée :** Sur `ZSpecialCast` de `ZombieRuche` + `FB_GlitchPixel` orange sur les 3 lignes.
8. **Prototype audio `.wav` isolé :** `F03_Zombie_RucheBuzz_B.wav` (`0.50 s`, `-1.8 dBFS`, `55.3 %` `300 Hz–4 kHz`).
9. **Verdict critique zone par zone :** Attaque `8.7`, Corps `9.0`, Queue `8.8`, Identité `9.3`, Mobile `8.8`, Anti-fatigue `9.1`.
10. **Verdict juge beauté/fun :** **PASS**.
11. **Verdict technique :** Plafond `6` drones actifs par parcelle + `maxConcurrent = 2` évitant tout bourdonnement continu gênant.
12. **Candidate retenue & justification + références GW :** Retenu B — `SOURCES.md #4` (drone deploy) & `#28` (lisibilité drone).
13. **Plan d'intégration futur (non appliqué) :** Mise à jour `Zombie_RucheBuzz` dans `AudioConfig_PropositionRefonte.luau`.

---

## 3. Archive des Candidats Rejetés (F03)

| Candidat Rejeté | Prototype `.wav` | Paramètres Clés | Raison Exacte du Rejet / Veto |
| :--- | :--- | :--- | :--- |
| `Boss_Stomp_B_R1` | — *(corrigé en `R2`)* | `0.65 s`, sub-bass pure `55–80 Hz` | **VETO Juge & Technique** : `< 12 %` d'énergie dans `300 Hz–4 kHz`, quasi inaudible sur smartphone. Remplacé par `F03_Boss_Stomp_R2.wav`. |
| `Equip_Unified_A` | — | Réutilisation brute d'`Impact_ShieldBlock` | Rejeté : annule la différenciation sonore entre bouclier SWAT, marmite Chef, porte frigo et miroir disco. |
| `Zombie_Spawn_Loud_B` | — | `0.70 s`, `volume = 0.78`, cri long | Rejeté : sature les vagues de 10+ zombies au spawn et masque les tirs précoces. |

---

## Table Récapitulative des Clés Audio (F03)

| SoundKey | Bus | Category | Priority | Volume | PitchMin | PitchMax | VolumeJitter | MinIntervalSec | MaxConcurrent | AttenuationCurve | Looped | PrototypeWav | Statut |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- | :---: |
| `Zombie_Spawn_V2` *(alias `Zombie_Spawn`)* | `3D` | `apparition` | `2` | `0.52` | `0.90` | `1.12` | `0.06` | `1.600` | `2` | `Plot60` | `false` | `F03_Zombie_Spawn_A.wav` | Retenu |
| `Zombie_Move_Step` | `3D` | `apparition` | `1` | `0.34` | `0.88` | `1.15` | `0.08` | `0.280` | `2` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_Groan_B.wav` | Retenu |
| `Zombie_Bite_V2` *(alias `Zombie_Bite`)* | `3D` | `degats` | `2` | `0.60` | `0.90` | `1.12` | `0.06` | `0.080` | `3` | `Plot60` | `false` | `F03_Zombie_Bite_B.wav` | Retenu |
| `Zombie_Death_V2` *(alias `Zombie_Death`)* | `3D` | `mort` | `3` | `0.68` | `0.90` | `1.12` | `0.06` | `0.060` | `3` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` | Retenu |
| `Boss_Arrival_V2` *(alias `Boss_Arrival`)* | `SFX` | `apparition` | `4` | `0.82` | `0.98` | `1.02` | `0.02` | `0.800` | `1` | `Boss80` | `false` | `F03_Boss_Arrival_B.wav` | Retenu |
| `Boss_Stomp_V2` *(alias `Boss_Stomp`)* | `3D` | `capacite_speciale` | `4` | `0.86` | `0.94` | `1.04` | `0.04` | `0.450` | `2` | `Boss80` | `false` | `F03_Boss_Stomp_R2.wav` | Retenu |
| `Boss_Stun_V2` *(alias `Boss_Stun`)* | `3D` | `capacite_speciale` | `4` | `0.78` | `0.96` | `1.06` | `0.04` | `0.350` | `2` | `Boss80` | `false` | `F03_Boss_Stomp_R2.wav` | Retenu |
| `Boss_Attack_V2` *(alias `Boss_Attack`)* | `3D` | `degats` | `4` | `0.78` | `0.93` | `1.05` | `0.04` | `0.250` | `2` | `Boss80` | `false` | `F03_Boss_Arrival_B.wav` | Retenu |
| `Boss_Death_V2` *(alias `Boss_Death`)* | `3D` | `mort` | `4` | `0.88` | `0.96` | `1.02` | `0.02` | `0.500` | `1` | `Boss80` | `false` | `F03_Boss_Stomp_R2.wav` | Retenu |
| `Zombie_TitanChantierSlam_V2` *(alias `Zombie_TitanChantierSlam`)* | `3D` | `capacite_speciale` | `4` | `0.80` | `0.92` | `1.04` | `0.04` | `0.300` | `2` | `Boss80` | `false` | `F03_Titan_DrillSlam_B.wav` | Retenu |
| `Boss_TitanChantier_Warning` | `SFX` | `apparition` | `4` | `0.78` | `0.97` | `1.03` | `0.02` | `0.800` | `1` | `Boss80` | `false` | `F03_Titan_DrillSlam_B.wav` | Retenu |
| `Zombie_ChefMetalClang_V2` *(alias `Zombie_ChefMetalClang`)* | `3D` | `impact` | `2` | `0.66` | `0.92` | `1.10` | `0.05` | `0.100` | `3` | `Plot60` | `false` | `F03_Equip_MetalClang_B.wav` | Retenu |
| `Zombie_BelierCharge_V2` *(alias `Zombie_BelierCharge`)* | `3D` | `capacite_speciale` | `3` | `0.72` | `0.93` | `1.06` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `F03_Equip_MetalClang_B.wav` | Retenu |
| `Zombie_MiroirSparkle_V2` *(alias `Zombie_MiroirSparkle`)* | `3D` | `impact` | `2` | `0.66` | `0.96` | `1.08` | `0.04` | `0.120` | `3` | `Plot60` | `false` | `F01_Impact_Shield_A.wav` | Retenu |
| `Zombie_RucheBuzz_V2` *(alias `Zombie_RucheBuzz`)* | `3D` | `capacite_speciale` | `2` | `0.66` | `0.94` | `1.08` | `0.05` | `0.250` | `2` | `Plot60` | `false` | `F03_Zombie_RucheBuzz_B.wav` | Retenu |
| `Zombie_GigognePop_V2` *(alias `Zombie_GigognePop`)* | `3D` | `capacite_speciale` | `3` | `0.72` | `0.94` | `1.08` | `0.04` | `0.200` | `2` | `Plot60` | `false` | `F02_Pilot_ZombieBasique_DeathPop_B.wav` | Retenu |
