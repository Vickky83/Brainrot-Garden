# Catalogue Audio Actif & Sons Futurs — Brainrot Garden (`Jardin1212`)

> **Statut :** ✅ Étape 34 — Audio API Moderne (`AudioPlayer`, `Wire`, `AudioEmitter`, `AudioListener`, `AudioDeviceOutput`)  
> **Fichier source associé :** [AudioConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AudioConfig.luau) • [AssetRegistry.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/AssetRegistry.luau)  
> **Licence & Vérification :** 100 % sans copyright (`.ogg` synthétisés sur mesure sous le compte créateur `1707725392` + sons officiels Roblox Creator Store `ProSoundEffects` / `APMOfficial` + `WeedScream` `9125652432`). Tous vérifiés `IsReady == true` et `TimeLength > 0` dans Roblox Studio.

---

## 1. Sons Actifs en Jeu par Catégorie Officielle (10 Catégories)

### 1.1 `tir` — Tirs des plantes & projectiles
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Shoot_Pea` | `rbxassetid://81499736873615` | 3D (`Plot60`) | Tir pois de `PistoSigma` (et hybrides à `Core` Pisto) |
| `Shoot_DoubleSnap` | `rbxassetid://132318244790944` | 3D (`Plot60`) | Double rafale Deagles de `CactusTungTung` (priorité `Limbs` armés) |
| `Shoot_AcidBubble` | `rbxassetid://102464974439265` | 3D (`Plot60`) | Jet de spores acides de `ChampiAcide` |
| `Shoot_ThrowWhoosh` | `rbxassetid://82537647448378` | 3D (`Plot60`) | Lancer de dynamite en cloche de `BombaBrainrot` |

### 1.2 `impact` — Impacts, critiques, boucliers & accents élémentaires
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Impact_Hit` | `rbxassetid://80200635884817` | 3D (`Plot60`) | Impact projectile standard (`CombatVFXBatch` `"H"`) |
| `Impact_Crit` | `rbxassetid://95137149483342` | 3D (`Plot60`) | Coup critique Brainrot (`"Crit"`) |
| `Impact_ShieldBlock` | `rbxassetid://72976515723913` | 3D (`Plot60`) | Ricochet métallique sur bouclier (`"S"` / `ShieldBlock`) |
| `Bomb_Explode` | `rbxassetid://76860566368702` | 3D (`Plot60`) | Explosion cartoon de `BombaBrainrot` (`"X"`) |
| `Impact_Fire` | `rbxassetid://121655005451616` | 3D (`Plot60`) | Accent crépitement élément **Feu** |
| `Impact_Ice` | `rbxassetid://108183639620865` | 3D (`Plot60`) | Accent cristallin élément **Gel** |
| `Impact_Acid` | `rbxassetid://103136714067067` | 3D (`Plot60`) | Accent bulle corrosive élément **Acide** |
| `Impact_Brainrot` | `rbxassetid://137649451721580` | 3D (`Plot60`) | Accent glitch élément **Brainrot** |
| `Steal_Intercept` | `rbxassetid://95137149483342` | 2D (`SFX`) | Interception / bousculade en arène *Steal a Seed* |

### 1.3 `capacite_speciale` — Capacités plantes, zombies, jardinage & Labo 3D
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Plant_TankFlex` | `rbxassetid://83368324928782` | 3D (`Plot60`) | Flex / encaissement de `NoixGigaChad` |
| `Bomb_Fuse` | `rbxassetid://92654936311058` | 3D (`Plot60`) | Grésillement mèche de `BombaBrainrot` |
| `Orb_Magnet` | `rbxassetid://91410203818366` | 3D (`Plot60`) | Magnétisation d'orbe (`Magnetizing == true`) |
| `Plant_Water` | `rbxassetid://98038917637183` | 3D (`Plot60`) | Arrosoir sur plante (`PlantWatered`) |
| `Plant_Fertilize` | `rbxassetid://107258829193822` | 3D (`Plot60`) | Application Engrais (`PlantFertilized`) |
| `Zombie_Glitch` | `rbxassetid://84604959100281` | 3D (`Plot60`) | Téléportation de `ZombieVRGlitch` |
| `Zombie_Summon` | `rbxassetid://140541616937318` | 3D (`Plot60`) | Invocation de `ZombieMini` par `ZombieInvoqueur` |
| `Boss_Stomp` | `rbxassetid://134519136814194` | 3D (`Boss80`) | Choc au sol du Boss (`ZBossStomp`) |
| `Boss_Stun` | `rbxassetid://114609910983288` | 3D (`Boss80`) | Onde d'étourdissement Boss (`BossShockwave`) |
| `Lab_Open` | `rbxassetid://103938840474921` | 2D (`UI`) | Ouverture du Labo ADN 3D |
| `Lab_SelectOrgan` | `rbxassetid://138104035028198` | 2D (`UI`) | Sélection d'un des 6 organes dans le Labo |
| `Lab_Explode` | `rbxassetid://91710497749047` | 2D (`UI`) | Passage en vue explosée (`🧩 Éclater`) |
| `Lab_Reassemble` | `rbxassetid://73779967088414` | 2D (`UI`) | Réassemblage des 6 organes après greffe |

### 1.4 `cri` — Cris variés des mauvaises herbes
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Weed_Scream_Base` | `rbxassetid://9125652432` | 3D (`Plot60`) | Cri de base (`HerbeHurlante`, `TruffeSkibidi` grave) |
| `Weed_Scream_Alt1` | `rbxassetid://83196344230202` | 3D (`Plot60`) | Cri cartoon aigu modulé (`RonceBrainrot`) |
| `Weed_Scream_Alt2` | `rbxassetid://99524414962941` | 3D (`Plot60`) | Cri théâtral vibrato (`MandragoreDoree`) |

### 1.5 `degats` — Morsures, dégâts maison, attaques lourdes & refus UI
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Zombie_Bite` | `rbxassetid://133336137378822` | 3D (`Plot60`) | Morsure zombie sur plante (`"B"`) |
| `Boss_Attack` | `rbxassetid://111090184288339` | 3D (`Boss80`) | Coup lourd du `ZombieBoss` (`"B"` avec `z == "ZombieBoss"`) |
| `House_Hit` | `rbxassetid://79408667764468` | 2D (`SFX`) | Zombie franchit la défense et frappe la maison |
| `UI_Error` | `rbxassetid://88329698686819` | 2D (`UI`) | Refus UI / fonds insuffisants / case invalide |
| `Lab_Error` | `rbxassetid://88329698686819` | 2D (`UI`) | Refus greffe / fusion / manque `⚙️` ou cash |

### 1.6 `mort` — Morts zombies, plantes, Boss & défaite
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Zombie_Death` | `rbxassetid://121854431531089` | 3D (`Plot60`) | Élimination zombie (`"D"`) |
| `Plant_Death` | `rbxassetid://101367763636844` | 3D (`Plot60`) | Plante détruite par les zombies (`"P"`) |
| `Boss_Death` | `rbxassetid://121136884718746` | 3D (`Boss80`) | Mort du `ZombieBoss` (`"D"` avec `z == "ZombieBoss"`) |
| `Game_Over` | `rbxassetid://119970443686441` | 2D (`SFX`) | Défaite / `GameOverUI` |

### 1.7 `apparition` — Spawns, plantations, vagues, météo & arrivées
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Plant_Place` | `rbxassetid://72760697550056` | 3D (`Plot60`) | Plantation d'une graine sur une case |
| `Plant_Grow` | `rbxassetid://75059958308408` | 3D (`Plot60`) | Fin de pousse (`PlantGrown`) |
| `Zombie_Spawn` | `rbxassetid://102318314174548` | 3D (`Plot60`) | Apparition zombie standard (rate-limité `1.6 s`/parcelle) |
| `Boss_Arrival` | `rbxassetid://85067946728473` | 2D (`SFX`) + 3D (`Boss80`) | Arrivée du `ZombieBoss` (Vague 5, 10…) |
| `Wave_Start` | `rbxassetid://96236141064743` | 2D (`SFX`) | Lancement d'une vague |
| `Weather_Alert` | `rbxassetid://85820233393380` | 2D (`SFX`) | Changement de météo locale ou globale |
| `Steal_Spawn` | `rbxassetid://114777520198699` | 2D (`SFX`) | Apparition graine en arène *Steal a Seed* |
| `Lab_NewOrganIn` | `rbxassetid://77011016169461` | 2D (`UI`) | Arrivée du nouvel organe greffé dans le Labo 3D |

### 1.8 `arrachage` — Pelle, désherbage & retrait d'organe
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Plant_Uproot` | `rbxassetid://93784174093199` | 3D (`Plot60`) | Arrachage d'une plante à la pelle (même à 0 $) |
| `Weed_Pull` | `rbxassetid://107863747834838` | 3D (`Plot60`) | Arrachage des racines en `WeedZone` |
| `Lab_OldOrganOut` | `rbxassetid://128356822746416` | 2D (`UI`) | Ancien organe éjecté pendant la greffe Labo |

### 1.9 `recompense` — Récoltes, orbes, boutique, quêtes, succès & UI
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Shoot_Sun` | `rbxassetid://139839771387593` | 3D (`Plot60`) | Récolte solaire `TournesolSkibidi` (`Harvest`) |
| `Orb_Collect` | `rbxassetid://83131559203145` | 2D (`SFX`) | Collecte d'orbe BrainCash (combo pitch `+0.035`, cap `1.38`) |
| `Organ_Collect` | `rbxassetid://137974715434867` | 2D (`SFX`) | Gain d'une pièce d'organe `⚙️` |
| `Wave_Cleared` | `rbxassetid://73058800542550` | 2D (`SFX`) | Fin de vague réussie |
| `Steal_Success` | `rbxassetid://82270513113226` | 2D (`SFX`) | Livraison réussie *Steal a Seed* |
| `UI_Click` | `rbxassetid://89896672375569` | 2D (`UI`) | Clic bouton standard |
| `UI_Tab` | `rbxassetid://138104035028198` | 2D (`UI`) | Changement d'onglet / ouverture menu |
| `UI_Buy` | `rbxassetid://130056901662689` | 2D (`UI`) | Achat boutique / amélioration parcelle |
| `UI_Sell` | `rbxassetid://111473414298251` | 2D (`UI`) | Vente / recyclage de graine |
| `UI_Reward` | `rbxassetid://82270513113226` | 2D (`UI`) | Récompense générale, connexion 7j, hors-ligne |
| `UI_CapsuleRare` | `rbxassetid://125673781955082` | 2D (`UI`) | Ouverture / gain Capsule Graine Rare |
| `UI_QuestDone` | `rbxassetid://82270513113226` | 2D (`UI`) | Validation quête journalière / succès |
| `Lab_GraftSuccess` | `rbxassetid://73779967088414` | 2D (`UI`) | Confirmation greffe réussie |
| `Lab_HybridBirth` | `rbxassetid://94625488505871` | 2D (`UI`) | Naissance d'un hybride au Labo |
| `Rebirth_Fanfare` | `rbxassetid://114791960552249` | 2D (`UI`) | Prestige / Rebirth |

### 1.10 `ambiance` — Musique douce & ambiances spatialisées
| Clé `AudioConfig` | Asset ID | Mode / Bus | Déclencheur principal |
| :--- | :--- | :---: | :--- |
| `Music_GardenChill` | `rbxassetid://105328874301352` | 2D (`Music`, Loop `32 s`) | Boucle principale douce marimba + pad chaleureux |
| `Music_Meadows` | `rbxassetid://1842619325` | 2D (`Music`, Loop `32 s`) | Piste alternative *Picture Meadows* (APMOfficial) |
| `Amb_Hub` | `rbxassetid://9112877174` | 3D (`AmbientZone`) | Ambiance calme Hub (*Squam Lake 1*, ProSoundEffects) |
| `Amb_Plot` | `rbxassetid://9116969962` | 3D (`AmbientZone`) | Oiseaux matinaux parcelle (*Morning Birds 3*, ProSoundEffects) |
| `Amb_WeedZone` | `rbxassetid://9112761578` | 3D (`AmbientZone`) | Nature calme potager (*Convict Lake 2*, ProSoundEffects) |
| `Amb_Graveyard` | `rbxassetid://9113287001` | 3D (`AmbientZone`) | Vent léger cimetière (*Barstow Wind*, ProSoundEffects) |
| `Amb_Rain` | `rbxassetid://9112853422` | 3D (`AmbientZone`) | Pluie (*Rain Heavy Rainfall*, ProSoundEffects) |
| `Amb_Storm` | `rbxassetid://9120020741` | 3D (`AmbientZone`) | Orage (*Thunder Light Rain 1*, ProSoundEffects) |
| `Amb_Arena` | `rbxassetid://9114226954` | 3D (`AmbientZone`) | Tension Arène / Boss (*Eerie Metallic Tone 1*, ProSoundEffects) |

---

## 2. Catalogue des Sons Futurs à Générer Plus Tard (Phases E1–E5)

> Toutes ces entités sont **déjà pré-enregistrées** dans `AudioConfig.luau` avec un `fallbackKey` propre : le jeu n'aura aucune erreur ni son manquant lors de leur intégration, et chaque son définitif pourra être ajouté plus tard en 1 ligne.

### 2.1 Les 15 Futures Plantes (`PLAN_15_NOUVELLES_PLANTES.md`)
| # | ID Plante | Rôle / Élément | Son conseillé — Tir principal (`tir`) | Son conseillé — Capacité spéciale (`capacite_speciale`) | Son conseillé — Impact / Récolte | Repli actif (`fallbackKey`) |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `MentheChill` | Gel / Ralentissement | Souffle glacé doux façon flûte-brume (« fwooh ! ») | — | Cristallisation givre légère | `Shoot_Pea` + `Impact_Ice` |
| 2 | `AloeDocteur` | Soutien Soin | Vaporisation spray gel apaisant (« psssh ! ») | Impulsion anneau soin carillon vert doux | Scintillement guérison | `Plant_Water` + `Plant_Fertilize` |
| 3 | `PimentTurbo` | Feu / Cadence | Crépitement rapide d'étincelle + « pop » nerveux | Vrombissement mini-échappement boost alliés | Mini-flash brûlant | `Shoot_DoubleSnap` + `Impact_Fire` |
| 4 | `BambouSniper` | Neutre / Perforant | Claquement sarbacane bambou sec et profond (« THWACK ! ») | Reflet optique viseur cyan (verrouillage) | Impact lourd perforant | `Shoot_DoubleSnap` + `Impact_Crit` |
| 5 | `OignonPleureur` | Acide / Repoussement | Sanglot cartoon comique + souffle vapeur | Soupir dramatique + onde repoussante | Pshit lacrymogène | `Shoot_AcidBubble` + `Weather_Alert` |
| 6 | `TrefleStonks` | Neutre / Argent | Tintement pièce dorée + « bling ! » joyeux | Carillon jackpot Récolte Dorée (`×2`) | Cascade de pièces | `Shoot_Sun` + `Orb_Collect` |
| 7 | `DioneeCroqueuse` | Acide / Mêlée | Claquement sec d'énorme mâchoire (« CHOMP ! ») | Mâchouillement cartoon rapide (2 s) | Craquement armure + acide | `Zombie_Bite` + `Impact_Crit` |
| 8 | `CitrouilleBunker` | Feu / Tank + Bouclier | Choc sourd d'acier blindé | Entrechoquement boucliers + souffle braise | Résonance métallique chaude | `Plant_TankFlex` + `Impact_ShieldBlock` |
| 9 | `OrchideeAimant` | Brainrot / Aimant | Bourdonnement magnétique montant (« bzz-zwoop ! ») | Arrachement métallique + clink de casque | Arc électrique magenta | `Orb_Magnet` + `Impact_ShieldBlock` |
| 10 | `MaisPopcorn` | Feu / Cadence + Stun | Mitraillette « pop-pop-pop ! » rapide | Gros « POP ! » explosif beurré (1 tir / 4) | Éclatement léger étourdissant | `Shoot_DoubleSnap` + `Bomb_Explode` |
| 11 | `AnanasBass` | Brainrot / Onde 3 lignes | Gros drop sub-basse synthé groovy | Scratch DJ + onde circulaire 3 lignes | Vibration basse + glitch | `Boss_Stomp` + `Impact_Brainrot` |
| 12 | `LotusCristal` | Gel / Zone & Ampli | Carillon harpe cristal pur | Déploiement flaque gelée cristalline | Résonance verre-glace (+20 %) | `Impact_Ice` + `Plant_Fertilize` |
| 13 | `BananeGlissade` | Neutre / Piège | Lancer farceur « fwoop ! » + note slide | Déraper cartoon (« wiiip-bonk ! ») au déclenchement | Glissade comique | `Shoot_ThrowWhoosh` + `Weed_Pull` |
| 14 | `RafflesiaToxique` | Acide / Zone anti-soin | Souffle lourd de nuage spores | Bouillonnement marais toxique continu | Pétillement acide anti-soin | `Shoot_AcidBubble` + `Impact_Acid` |
| 15 | `DragonfruitOmega` | Brainrot / Ultime | Rayon cosmique doré-glitch puissant | Impulsion royale boost devant lui | Explosion critique dorée | `Shoot_DoubleSnap` + `Impact_Crit` |

### 2.2 Les 15 Futurs Zombies (`PLAN_15_NOUVEAUX_ZOMBIES.md`)
| # | ID Zombie | Rôle | Son conseillé — Apparition (`apparition`) | Son conseillé — Attaque (`degats`) | Son conseillé — Spécial (`capacite_speciale`) | Son conseillé — Mort (`mort`) | Repli actif (`fallbackKey`) |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `ZombieInfirmier` | Soigneur | Petit bip trousse secours | Morsure légère | Jet seringue gel (« psch-bloop ! ») + carillon vert | Chute sac médical | `Plant_Fertilize` |
| 2 | `ZombieCatapulte` | Lanceur arrière | Grincement ressort boîte | Choc carton chaud | Armement catapulte + lancer cloche pizza | Éclatement boîtes carton | `Shoot_ThrowWhoosh` |
| 3 | `ZombieParkour` | Sauteur perche | Sifflet sprint | Morsure vive | « BOING ! » perche plantée + saut | Chute souple | `Shoot_ThrowWhoosh` |
| 4 | `ZombieBelier` | Chargeur frigo | Souffle taureau grave | Grosse percussion porte | Bruit course lourde + crash bélier | Fracas porte émaillée | `Boss_Attack` |
| 5 | `ZombieChefMetal` | Blindé métal | Entrechoquement casseroles | « CLANG ! » coup de poêle | Ricochet inox brillant | Chute marmite résonnante | `Impact_ShieldBlock` |
| 6 | `ZombieBarilTox` | Anti-soin | Glouglou lourd baril | Éclaboussure boueuse | Déversement boue toxique anti-soin | Fissure baril + pschitt | `Impact_Acid` |
| 7 | `ZombieCryo` | Contrôle Gel | Claquement dents + givre | Morsure froide | Souffle canon à neige + cristal gelant plante | Éclats glaçons | `Impact_Ice` |
| 8 | `ZombieRoller` | Changeur ligne | Roulement patins rétro | Morsure rapide | Déraper strident (« skrrt ! ») au changement ligne | Roues qui tournent dans le vide | `Shoot_ThrowWhoosh` |
| 9 | `ZombieRuche` | Essaim 3 lignes | Bourdonnement tech | Morsure simple | Bip télécommande + décollage 3 mini-drones | Coupure moteur drone | `Zombie_Summon` |
| 10 | `ZombieAspiCash` | Pilleur d'orbes | Démarrage aspirateur | Aspiration « shwooop ! » | Vrombissement accéléré quand sac plein | Explosion pluie de pièces | `Orb_Magnet` |
| 11 | `ZombieMiroir` | Réflecteur | Accord funk court | Coup de panneau | Flash miroir + ricochet « pew-ping ! » | Bris boule à facettes cartoon | `Impact_ShieldBlock` |
| 12 | `ZombieTambour` | Booster groupe | Roulement fanfare | Coup de mailloche | Double coup grosse caisse + sifflet boost | Coup de cymbale raté | `Wave_Start` |
| 13 | `ZombieFumee` | Camouflage | Bruissement ninja | Coup rapide | « POUF ! » boule fumigène violette | Disparition smoke cartoon | `Bomb_Fuse` |
| 14 | `ZombieGigogne` | Division 1 → 2 | Cliquetis bois creux | Coup de ventre sourd | Craquement joint doré sous 35 % PV | « POP ! » coque bois qui s'ouvre en 2 | `Zombie_Summon` |
| 15 | `ZombieTitanChantier` | Mini-Boss | Sirène chantier + pas lourds | Gros coup de gant acier | Martèlement marteau-piqueur + gravier | Effondrement métallique lourd | `Boss_Stomp` |

### 2.3 Les 10 Futures Herbes Qui Crient (`PLAN_10_HERBES_CRIARDES.md`)
| # | ID Herbe | Personnalité / Rareté | Cri & arrachage conseillés plus tard | Pitch (`pitchMult`) | Repli actif (`fallbackKey`) |
| :-: | :--- | :--- | :--- | :---: | :--- |
| 1 | `Paniquille` | Paniquée (`Commun`) | Couinement d'alarme à l'approche + cri aigu haché + « pop ! » bouchon | `1.24` | `Weed_Scream_Base` |
| 2 | `PitiePousse` | Suppliante (`Commun`) | « Mmmh… non… » suppliant + gémissement descendant + « plouf ! » aqueux | `1.05` | `Weed_Scream_Alt1` |
| 3 | `RonflHerbe` | Endormie (`Commun`) | Ronflement doux + « HÉÉÉ ! » bâillé-grognon + « plop » sourd de terreau | `0.78` | `Weed_Scream_Base` |
| 4 | `RougiPousse` | Timide (`PeuCommun`) | « Ooh ! » étouffé en se cachant + petit cri aigu de honte + bruissement feuilles | `1.18` | `Weed_Scream_Alt1` |
| 5 | `RigolHerbe` | Fou rire (`PeuCommun`) | Gloussement « hihihi » + crise de fou rire cartoon accéléré + « boing ! » ressort | `1.28` | `Weed_Scream_Alt1` |
| 6 | `RonceRage` | En colère (`Rare`) | Grognement « Grrr ! » à l'approche + cri rauque furieux + craquement ronces | `0.90` | `Weed_Scream_Base` |
| 7 | `CramponPousse` | Rebelle (`Rare`) | Tension de corde + craquement net à 50 % + gros « CRAC-POP ! » + cri rebelle | `0.95` | `Weed_Scream_Base` |
| 8 | `ChocRacine` | Électrisée (`Epique`) | « Bzzzt ! » statique + cri de surprise modulé électrique + « zap-pop ! » | `1.14` | `Zombie_Glitch` |
| 9 | `DivaFleur` | Diva opéra (`Epique`) | Soupir théâtral + note soprano vibrante + arpège de harpe | `1.15` | `Weed_Scream_Alt2` |
| 10 | `TruffeRoi` | Snob royale (`Brainrot`) | Mini-fanfare trompette + « Hm ! » snob + cri royal qui déraille + pluie d'or | `0.84` | `Weed_Scream_Alt2` |

### 2.4 Futurs Boss, Bio-Lab V1.1 & Météos / Événements
| ID Événement (`FutureEvents`) | Catégorie | Bus | Son conseillé à produire | Repli actif (`fallbackKey`) |
| :--- | :---: | :---: | :--- | :--- |
| `Boss_TitanChantier_Warning` | `apparition` | `SFX` | Sirène de chantier courte + klaxon cartoon + grondement moteur | `Boss_Arrival` |
| `Boss_TitanChantier_Drill` | `capacite_speciale` | `3D` | Rafale percussive marteau-piqueur + gravier | `Boss_Stomp` |
| `BioLab_Dissect` | `capacite_speciale` | `UI` | Scie laser cartoon courte + bulle bocal ADN | `Lab_Explode` |
| `BioLab_Mixer` | `recompense` | `UI` | Mixeur chimique effervescent + carillon réussite épique | `Lab_HybridBirth` |
| `Weather_SolarOverdrive` | `ambiance` | `SFX` | Chœur synthé lumineux montant + énergie douce | `Weather_Alert` |

---

## 3. Comment Ajouter un Nouveau Son Plus Tard (1 Seule Étape, 0 Code Moteur)

Grâce à `AudioConfig.luau`, **`AudioManager.luau` n'a jamais besoin d'être modifié** pour ajouter le son d'une nouvelle plante, d'un nouveau zombie, d'une nouvelle herbe ou d'un futur événement :

1. Importer le fichier `.ogg` / `.mp3` sans copyright et vérifier son `rbxassetid://` dans Studio (`IsReady == true`, `TimeLength > 0`).
2. Dans `src/shared/AudioConfig.luau` :
   - Ajouter l'entrée dans `AudioConfig.Sounds` (en choisissant l'une des 10 `AudioCategory`, le `bus`, la courbe `Plot60`/`Boss80`/`AmbientZone`, et `fallbackKey`),
   - Pointer le `shootKey` / `attackKey` / `screamKey` correspondant dans `AudioConfig.PlantProfiles`, `AudioConfig.ZombieProfiles` ou `AudioConfig.WeedProfiles`.
3. C'est tout : `ContentProvider:PreloadAsync`, l'atténuation 3D `> 60` studs, la priorité anti-saturation et les variations de pitch/volume s'appliquent automatiquement !
