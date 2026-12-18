# Plan de Préparation — Les 10 Nouvelles Herbes qui Crient (*Brainrot Garden*)

> **Statut :** ✅ Plan validé — Dossier de préparation isolé (`docs/preparation_10_herbes_criardes/`).  
> **Isolation totale garantie :** Aucun fichier du jeu actuel (`src/`, `blender/`, `docs/plans/`, `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `SESSION_HANDOFF.md`), aucun modèle 3D existant ni la place `Jardin1212` (`v161`) ne sont modifiés.  
> **Aucune image générée, aucun modèle 3D créé** à cette étape.  
> **Fichiers compagnons dans ce dossier :**  
> - Catalogue des pièces & accessoires réutilisables : [CATALOGUE_PIECES_10_HERBES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/CATALOGUE_PIECES_10_HERBES.md)  
> - Préparation complète des images (`/swarm` 10 herbes d'un coup, 19 vues + 3 planches) : [PROMPTS_IMAGES_10_HERBES_CRIARDES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/PROMPTS_IMAGES_10_HERBES_CRIARDES.md)

---

## 1. Objectif & Cadre Vérifié sur le Jeu Actuel

### Ce qui existe déjà dans `WeedZone` (à respecter et sublimer)
- **Zone actuelle ([WorldBuilder.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WorldBuilder.luau#L1392-L1461), [WeedFarmService.luau](file:///c:/Users/steve/Desktop/Roblox/src/server/WeedFarmService.luau)) :** au centre du Hub (`0, 0, 0`), dalle `WeedFloor` de **`44 × 36` studs** (`36 × 28 = 1 008` studs² utiles), bordure potager + arche pergola Sud 3D Blender (`84329874608922`), **`MAX_WEEDS = 16`** herbes actives, repousse `3–6 s`, combo `4,0 s` plafonné à **`×1,5`**.
- **Les 4 mauvaises herbes actuelles ([GameConfig.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/GameConfig.luau#L513-L558)) :** `HerbeHurlante` (Commun, `5 $`), `RonceBrainrot` (Rare, `10 $`), `MandragoreDoree` (Épique, `24 $`), `TruffeSkibidi` (Brainrot, `48 $`), actuellement en **1 seul `MeshPart` rigide** sans animations d'expression ni mécaniques propres.
- **Contraintes économiques verrouillées ([EconomySimulator.luau](file:///c:/Users/steve/Desktop/Roblox/src/shared/EconomySimulator.luau#L77-L105)) :** récompense moyenne dans **`[6..12] $`** (actuellement **`8,52 $`**), pitié organes `WEED_ORGAN_PITY_PULLS = 6`, taux moyen `⚙️` **`>= 0,18`**.
- **Hiérarchie d'échelle cohérente avec tout le jeu :**
  - Plantes de combat (6 actuelles + 15 nouvelles) : **`4,2 – 5,6` studs**.
  - Zombies & Boss (10 actuels + 15 nouveaux) : **`4,3 – 7,5` studs**.
  - **Herbes qui crient (les 10 versions) :** **`2,0 – 3,5` studs**, toujours **ancrées dans un tertre de terre visible avec racines apparentes** pour se distinguer au premier coup d'œil des plantes de combat et donner envie d'être tirées du sol.

### Passerelle propre avec les 4 herbes existantes
- `HerbeHurlante` → évolue en **#1 `Paniquille`** *(Commun — Paniquée)*
- `RonceBrainrot` → évolue en **#6 `Ronce-Rage`** *(Rare — En colère)*
- `MandragoreDoree` → évolue en **#9 `Diva-Fleur`** *(Épique — Diva dramatique)*
- `TruffeSkibidi` → évolue en **#10 `Truffe-Roi`** *(Brainrot — Fière / Snob royale)*
- **+ 6 personnalités inédites :** **#2 `Pitié-Pousse`**, **#3 `Ronfl'Herbe`**, **#4 `Rougi-Pousse`**, **#5 `Rigol'Herbe`**, **#7 `Crampon-Pousse`**, **#8 `Choc-Racine`**.

---

## 2. Tableau Récapitulatif des 10 Herbes qui Crient

| # | Nom | Personnalité | Rareté (Poids / 100) | Taille | Arrachage (mobile-friendly) | Récompense principale | Récompense secondaire (lien personnalité) | Silhouette & Couleurs clés |
| :-: | :--- | :--- | :---: | :---: | :---: | :--- | :--- | :--- |
| **1** | **Paniquille** | Paniquée | Commun (`26 %`) | `2,3 st` | Très facile (`0,28 s`) | **`5 $`** BrainCash (`8 %` ⚙️) | `+0,5 s` grâce combo (arrachage éclair) | Goutte fine tremblante • Vert lime & bourgeon rose |
| **2** | **Pitié-Pousse** | Suppliante | Commun (`22 %`) | `2,2 st` | Facile (`0,30 s`) | **`6 $`** BrainCash (`8 %` ⚙️) | **Goutte de Rosée (`35 %`)** *(larmes : arrose/soigne 1 plante)* | Bulbe rond yeux géants, feuilles-oreilles • Vert menthe & bleu eau |
| **3** | **Ronfl'Herbe** | Fatiguée / Endormie | Commun (`18 %`) | `2,0 st` | Facile-Lourde (`0,35 s`) | **`7 $`** BrainCash (`10 %` ⚙️) | **Éclat Compost (`40 %`)** *(`4/4` → `+1` Engrais auto)* | Bulbe affaissé en bonnet de nuit • Vert sauge, lavande & terreau |
| **4** | **Rougi-Pousse** | Timide / Honteuse | Peu Commun (`11 %`) | `2,1 st` | Courte-Ludique (`0,35 s`, hitbox large) | **`9 $`** BrainCash (`15 %` ⚙️) | **Rosée Fraîche garantie** *(arrosage `25 s` / soin `+15 %` sur 2 plantes)* | Cachée derrière 2 feuilles-mains • Vert tendre & joues rose corail |
| **5** | **Rigol'Herbe** | Rire nerveux | Peu Commun (`9 %`) | `2,5 st` | Moyenne-Agile (`0,40 s`) | **`10 $`** BrainCash (`20 %` ⚙️) | **Boost « Fou Rire » (`15 s`)** *(+18 % vitesse Hub + combo `6 s`)* | Tige ressort rebondissante, grand sourire • Jaune citron & vert pomme |
| **6** | **Ronce-Rage** | En colère | Rare (`5 %`) | `2,7 st` | Moyenne-Ferme (`0,55 s`) | **`14 $`** + **`45 %` ⚙️** | **Boost « Rage Verte »** *(+10 % cadence `20 s` prochaine vague)* ou `20 %` Engrais | Trapue musclée à grosses épines • Violet-carmin & vert acide |
| **7** | **Crampon-Pousse** | Rebelle qui résiste | Rare (`4 %`) | `2,6 st` | **Résistante courte (`0,75 s`, 1 cran net à `50 %`)** | **`16 $`** + **`75 %` ⚙️** | **`30 %` Engrais** + compte **`×2`** pour les quêtes d'arrachage | Large, bras-racines plantés + bandeau • Vert forêt, orange & bois |
| **8** | **Choc-Racine** | Choquée / Électrisée | Épique (`2,5 %`) | `2,9 st` | Moyenne-Ferme (`0,55 s`) | **`22 $`** + **`1 Fragment ADN`** + **`70 %` ⚙️** | `4/4` ADN → **Bon Labo `-50 %` cash** auto | Cheveux-éclairs dressés, mâchoire décrochée • Indigo, cyan & jaune |
| **9** | **Diva-Fleur** | Diva dramatique | Épique (`1,7 %`) | `3,2 st` | Moyenne-Théâtrale (`0,60 s`, note opéra) | **`28 $`** + **`1 Fragment Capsule Rare`** + **`85 %` ⚙️** | `5/5` Capsule → **Capsule Rare** auto + Titre *« Critique d'Opéra »* | Grande collerette-boa + diadème/lunettes • Or champagne & magenta |
| **10** | **Truffe-Roi** | Fière / Snob royale | Brainrot (`0,8 %`) | `3,5 st` | **Élite courte (`0,85 s`, 2 actes : dignité → panique à `45 %`)** | **`45 $`** + **`1 ⚙️` garanti** (`20 %` ×2) + **`2 Fragments Capsule`** | **`1 Fragment ADN`** + Titre *« Destituteur de Truffes »* + Déco porche | Grand dôme truffe, cape-feuille & couronne d'or • Violet royal & or |

---

## 3. Répartition des Raretés, Garde-Fous Anti-Inflation & UX Simplifiée

### A. Répartition chiffrée (100 % compatible `EconomySimulator.luau`)

| Palier | Herbes | Poids cumulé | BrainCash unitaire | Drop `⚙️` brut | Moyenne / Rôle |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Commun** | Paniquille (`26`), Pitié-Pousse (`22`), Ronfl'Herbe (`18`) | **`66,0 %`** | `5 – 7 $` | `8 – 10 %` | Argent de départ + gouttes de Rosée / éclats de Compost. |
| **Peu Commun** | Rougi-Pousse (`11`), Rigol'Herbe (`9`) | **`20,0 %`** | `9 – 10 $` | `15 – 20 %` | Rythme, vitesse de combo & soin doux parcelle. |
| **Rare** | Ronce-Rage (`5`), Crampon-Pousse (`4`) | **`9,0 %`** | `14 – 16 $` | `45 – 75 %` | Cibles prioritaires : `⚙️ Organes`, Engrais, Quêtes `×2`, micro-boost combat. |
| **Épique** | Choc-Racine (`2,5`), Diva-Fleur (`1,7`) | **`4,2 %`** | `22 – 28 $` | `70 – 85 %` | Pont direct vers le **Labo** (`ADN`) et les **Capsules Rares**. |
| **Brainrot** | Truffe-Roi (`0,8`) | **`0,8 %`** | `45 $` | `100 %` (`+20 %` ×2) | Jackpot rare + prestige Herbier/Titre/Déco Porche. |
| **TOTAL** | **10 herbes** | **`100,0 %`** | **`8,50 $` moy.** | **`18,3 %` brut → `26,2 %` avec pitié (`6`)** | **Quasi identique aux `8,52 $` validés (`[6..12] $`), `⚙️` maîtrisé (`0,262` vs `0,295`).** |

### B. Garde-fous stricts anti-inflation (Combat & Labo restent le cœur)
1. **BrainCash & `⚙️ Organes` :** moyenne `8,50 $`, combo plafonné `×1,50` ; plafond doux de **`12 ⚙️ / 15 min`** en WeedZone (au-delà, les herbes continuent de donner BrainCash, fragments et progression Herbier sans remplacer les Vagues, Boss, Arène ni le Pack Boutique `95 $`).
2. **Engrais (`4/4` Compost ou drop `Ronce`/`Crampon`) :** plafonné à **`3` charges gratuites / `15 min`** → la Boutique (`60 $`) garde son intérêt.
3. **Fragments de Capsule Rare (`5/5` = `1` Capsule) :** `~1` capsule tous les `150` arrachages, plafonné à **`1` capsule complète / heure** en WeedZone → Boss (`100 %`), Zombie Trésor (`75 %`) et Arène restent les sources majeures.
4. **Fragments ADN (`4/4` = `1` Bon Labo `-50 %` cash) :** réduit uniquement le prix en **BrainCash** de la prochaine greffe/extraction (`65 $ → 32 $`), **jamais le coût en `⚙️ Organes`**.
5. **Rosée / Soin (`Pitié-Pousse`, `Rougi-Pousse`) :** réserve plafonnée à **`3` gouttes**, appliquée automatiquement au retour sur la parcelle entre les vagues (arrosage court `20–25 s` ou soin léger `+10–15 %` hors combat) — ne remplace jamais `Aloe Docteur` en combat ni l'Arrosoir `120 $`.
6. **Boosts temporaires (`Fou Rire`, `Rage Verte`) :** courts (`15–20 s`), **non cumulables** (se réinitialisent en durée, max `1` boost combat actif).
7. **Collection & Cosmétiques (0 pay-to-win) :** prime unique à la 1re découverte dans l'Herbier (`10–50 $`), **3 Titres** et **2 mini-décorations de porche**.

### C. Interface Simplifiée des Nouvelles Ressources *(compréhension immédiate)*
Pour éviter toute surcharge sur la TopBar ou le HUD mobile (`800×360`) :
- **TopBar inchangée :** toujours uniquement `BrainCash`, `⚙️ Organes`, `Vies`, `Vague`. Aucune nouvelle barre permanente ajoutée.
- **Feedback immédiat en 2 mots à l'arrachage :** un seul popup clair au-dessus de l'herbe :
  - Communes : `+6 $` · `+1 💧 Rosée (2/3)` · `Compost 3/4 → Engrais`
  - Rares / Épiques / Brainrot : `+16 $ · +1 ⚙️` · `ADN 3/4 → Labo -50 %` · `Capsule 4/5 🎁`
- **Conversion 100 % automatique (zéro craft manuel) :** dès qu'une jauge atteint son plein, le jeu crédite directement l'objet avec 1 toast clair :
  - `✨ Compost 4/4 → +1 Engrais Brainrot ajouté !`
  - `🧬 ADN 4/4 → Bon Labo -50 % cash prêt !` *(affiché automatiquement en badge or sur le bouton `GREFFER` du Labo)*
  - `🎁 Capsule 5/5 → 1 Capsule Graine Rare reçue !`
- **Mini-pilule contextuelle uniquement en `WeedZone` :** 1 petite barre discrète en bas/haut quand le joueur est *dans* la `WeedZone` (`💧 2/3 · 🌱 3/4 · 🧬 1/4 · 🎁 2/5`), qui s'efface totalement dès qu'il repart sur sa parcelle.
- **Boosts temporaires :** 1 petite icône ronde avec compte à rebours discret (`😂 12s` ou `😡 Prêt Vague`), jamais de gros bandeau gênant.

---

## 4. Lisibilité de la `WeedZone` & Confort Tactile Mobile

### A. Apparition dans la `WeedZone` sans jamais rendre la zone illisible
1. **Quotas simultanés sur les `16` emplacements :**
   - **Communes (`#1–#3`) :** `9 à 11` herbes (dominante verte douce qui sert de fond clair).
   - **Peu Communes (`#4–#5`) :** `2 à 4` herbes max (touches rose corail / jaune citron).
   - **Rares (`#6–#7`) :** `1 à 2` herbes max (violet-rouge / bandeau orange).
   - **Épiques (`#8–#9`) :** **`1` max** à la fois (`2` max en météo spéciale).
   - **Brainrot (`#10`) :** **`1` max** dans toute la zone (léger halo doré au sol, **0 `Highlight` permanent**).
2. **Espacement anti-chevauchement :** distance minimale **`4,8` studs** entre deux herbes et **`2,5` studs** des bordures/piliers.
3. **Zonage naturel :** centre dégagé = combos rapides de Communes/Peu Communes ; bordures près des buissons/brouette = légère affinité pour `Rougi-Pousse`, `Ronfl'Herbe` et `Crampon-Pousse` ; Rares/Épiques/Brainrot toujours bien dégagées et plus hautes (`2,7–3,5` st).
4. **Zéro spam texte :** nom et récompense visibles uniquement sur l'herbe ciblée ; bulle de cri affichée uniquement pendant l'arrachage (`0,9–1,2 s`).

### B. Ergonomie Mobile des Mécaniques Spéciales *(1 seul geste court & satisfaisant)*
Sur smartphone (`800×360` / `874×402`), **aucune mécanique ne demande de QTE complexe ni de glissement** : tout fonctionne avec le même bouton tactile confortable (`>= 48 px`, appui maintenu court) :
- **`Rougi-Pousse` (`0,35 s`) :** elle s'enfonce dans son tertre en rougissant quand tu approches, mais **sa hitbox et son `ProximityPrompt` restent grands et toujours accessibles** — dès que tu appuies, elle bondit hors du terrier en cachant ses joues !
- **`Crampon-Pousse` (`0,75 s`) :** 1 seul appui maintenu court avec **1 cran intermédiaire très net à `50 %`** (petit craquement de racines + saut de terre + flash sur l'anneau de maintien) suivi d'un gros « CRAC-POP ! » satisfaisant à `100 %`.
- **`Truffe-Roi` (`0,85 s`) :** 1 seul appui maintenu court en **2 actes visuels instantanés** : `0–45 %` posture snob rigide → à `45 %` sa couronne bascule net de travers et il passe en panique hilarante jusqu'au pop royal à `100 %`.

---

## 5. Les 10 Fiches Complètes (20 Points par Herbe)

> Échelle Roblox (`1 stud = 0,28 m`), pivot au sol (`minY = 0`), face avant `+X`, style **cartoon moderne propre et lisse** (zéro low-poly facetté, grosses expressions lisibles de loin sur téléphone).

---

### Herbe 1 — Paniquille (`01_Paniquille` — évolution de `HerbeHurlante`)

1. **Nom :** Paniquille *(alias compatible `HerbeHurlante`)*.
2. **Personnalité :** Hyper-anxieuse, paniquée au moindre bruit de pas ; crie avant même qu'on la touche.
3. **Rôle dans la WeedZone :** Herbe commune nerveuse qui lance et entretient les combos rapides.
4. **Rareté / Fréquence :** **Commun** (`26 %`, 4 à 5 présentes).
5. **Récompense proposée :** **`5 $` BrainCash** (`8 %` ⚙️, compte pitié `6`) + `+0,5 s` de grâce combo grâce à son arrachage éclair.
6. **Difficulté d'arrachage :** **Très facile** (`0,28 s`, sort d'un coup sec).
7. **Réaction quand le joueur s'approche (`<= 14` st) :** Écarquille les yeux, se tourne net vers le joueur, tremble vite sur place et lève ses deux feuilles-bras en l'air (`\o/`).
8. **Réaction pendant l'arrachage :** S'étire en élastique, agite frénétiquement ses bras-feuilles et pédale dans le vide au décollage.
9. **Type de cri :** Cri aigu continu et haché (*« AAAH ! PAS MOI ! PAS LA TONDEUSE !! »*).
10. **Silhouette générale :** Goutte verticale élancée et souple, couronne de feuilles dressées en panique + gros bourgeon tulipe rose au sommet.
11. **Taille approximative :** **`2,3` studs** de haut (`1,7` st de large).
12. **Couleurs principales :** Vert prairie vif (`#4ED144`), vert tendre (`#86F068`), bourgeon rose vif (`#FF4E9E`), terreau brun (`#6E492B`).
13. **Visage et expression :** Deux énormes yeux ronds asymétriques aux pupilles minuscules de terreur, sourcils hauts en `^ ^`, bouche géante en O vertical avec 2 dents et langue rose.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** 5 feuilles pointues hérissées, 1 bourgeon tulipe rose, 2 feuilles-bras latérales, tertre + 5 racines souples.
15. **Parties séparées utiles (3D & animation) :** `Roots_Mound`, `Body_Core`, `Mouth_Jaw`, `Leaves_Crown`, `Arms_Leaves_L/R`.
16. **Animations prévues :** *Attente* (sursaut nerveux + regard gauche/droite), *Croissance* (pop rapide `0,35 s` + sursaut), *Peur* (regard verrouillé + tremblement rapide + bras levés), *Arrachage* (étirement `Scale Y ×1,35` + mâchoire grande ouverte), *Cri & Sortie* (pop vertical `+1,6` st), *Disparition* (tourbillon rapide en feuilles), *Réapparition* (jaillit effrayée du tertre).
17. **Effets visuels simples :** 3–4 gouttes de sueur bleues à l'approche, mottes de terre au décollage, 4 feuilles vertes + étincelles blanches.
18. **Sons conseillés (plus tard) :** Couinement d'alarme à l'approche → cri aigu cartoon modulé (pitch `1,35–1,65`) → « pop ! » bouchon de liège.
19. **Risques 3D & simplifications :** Feuilles bombées et épaisses (jamais fines) pour la lisibilité mobile ; yeux et bouche bien avancés en `+X` sans enfoncement dans le bulbe.
20. **Images de référence à générer :** 19 vues (`01..19` : 7 vues tournantes, 7 poses complètes, vue explosée, variations A/B/C + planche ABC) + planches comparatives `01–05` & `01–10`.

---

### Herbe 2 — Pitié-Pousse (`02_PitiePousse`)

1. **Nom :** Pitié-Pousse.
2. **Personnalité :** Suppliante, attendrissante et manipulatrice (« Regarde mes grands yeux, tu vas vraiment m'arracher ?! »).
3. **Rôle dans la WeedZone :** Herbe commune à fort capital émotionnel comique qui relie la WeedZone à l'arrosage/soin doux de la parcelle.
4. **Rareté / Fréquence :** **Commun** (`22 %`, 3 à 4 présentes).
5. **Récompense proposée :** **`6 $` BrainCash** (`8 %` ⚙️) + **`35 %` de chance de `1 💧 Goutte de Rosée`** (stock `3` max → au retour sur ta parcelle, arrose `20 s` ou soigne `+10 %` hors combat 1 plante).
6. **Difficulté d'arrachage :** **Facile** (`0,30 s`, zéro résistance physique, uniquement émotionnelle).
7. **Réaction quand le joueur s'approche (`<= 14` st) :** Se tourne vers le joueur, joint ses feuilles-mains sous le menton en priant, penche la tête de `15°` et fait briller ses grands yeux.
8. **Réaction pendant l'arrachage :** Larmes en fontaine des deux côtés, bouche tremblante, secoue la tête « non-non-non ! ».
9. **Type de cri :** Plainte gémissante dramatique (*« NOOON ! J'AI UNE FAMILLE ! »*, *« JE PROMETS DE POUSSER DROIT ! »*).
10. **Silhouette générale :** Petit bulbe tout rond et bas, tête généreuse façon peluche vinyle, 2 grandes feuilles tombantes comme des oreilles de chiot.
11. **Taille approximative :** **`2,2` studs** de haut (`1,8` st de large).
12. **Couleurs principales :** Vert menthe tendre (`#6DE69C`), vert pâle (`#B2F7C8`), bleu larme cristal (`#6BE0FF`), joues rose pêche (`#FF9EBA`), terreau doux (`#755236`).
13. **Visage et expression :** Immenses yeux ronds brillants à gros reflets blancs et bord aqueux bleu clair, sourcils tombants en `/ \`, petite bouche tremblante en `⌒` s'ouvrant en sanglot.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** 2 grandes feuilles-oreilles tombantes, 1 pousse-goutte bleutée au sommet, 2 petits bras-feuilles joints, tertre + 4 racines rondes.
15. **Parties séparées utiles (3D & animation) :** `Roots_Mound`, `Body_Head`, `Ears_Leaves_L/R`, `Arms_Pray`, `Top_Sprout`.
16. **Animations prévues :** *Attente* (soupirs lents, oreilles qui s'affaissent/remontent), *Croissance* (sort doucement en secouant la terre), *Peur/Supplique* (tête penchée + mains jointes qui supplient), *Arrachage* (étirement souple, oreilles tirées vers le bas), *Cri & Sortie* (s'élève en battant des oreilles), *Disparition* (gerbe de gouttelettes bleues), *Réapparition* (pointe le nez timidement).
17. **Effets visuels simples :** Grosses larmes cartoon cyan giclant des yeux (`SparkleBubble` teinté bleu), petite flaque scintillante au sol.
18. **Sons conseillés (plus tard) :** « Mmmh… non… » suppliant à l'approche → gémissement descendant cartoon → « plouf ! » aqueux.
19. **Risques 3D & simplifications :** Zéro transparence verre sur les larmes → bord aqueux peint opaque brillant sur les yeux + particules `ParticleEmitter` pour les larmes en vol.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont poses supplique/sanglot + variations A/B/C) + planches comparatives.

---

### Herbe 3 — Ronfl'Herbe (`03_RonflHerbe`)

1. **Nom :** Ronfl'Herbe.
2. **Personnalité :** Crevée, grognon-paresseuse ; dort profondément dans son terreau moelleux et râle qu'on la réveille.
3. **Rôle dans la WeedZone :** Herbe commune à silhouette basse très distincte qui nourrit doucement l'Engrais Brainrot.
4. **Rareté / Fréquence :** **Commun** (`18 %`, 2 à 3 présentes).
5. **Récompense proposée :** **`7 $` BrainCash** (`10 %` ⚙️) + **`40 %` de chance de `1 🌱 Éclat de Compost`** (`4/4` → **`+1 ✨ Engrais Brainrot`** automatique, plafonné `3 / 15 min`).
6. **Difficulté d'arrachage :** **Facile-Lourde** (`0,35 s`, lourde et molle comme un coussin).
7. **Réaction quand le joueur s'approche (`<= 12` st) :** Ouvre juste **un œil** mi-clos agacé vers le joueur puis essaie de se rendormir en s'affaissant.
8. **Réaction pendant l'arrachage :** Réveil brutal en sursaut ! Yeux grands ouverts, feuille-bonnet de nuit qui bascule en arrière, gros bâillement furieux.
9. **Type de cri :** Bâillement-grognement furieux (*« ZZZ—HÉ ! ENCORE 5 MINUTES !! »*, *« QUI A ALLUMÉ LE SOLEIL ?! »*).
10. **Silhouette générale :** Très basse, large et molle, posée dans un gros coussin de terreau sombre, coiffée d'une grande feuille repliée en bonnet de nuit à pompon crème.
11. **Taille approximative :** **`2,0` studs** de haut (`2,2` st de large).
12. **Couleurs principales :** Vert sauge doux (`#74B86E`), bonnet lavande-bleu nuit (`#7C72D6`), pompon crème (`#FFF0A6`), gros tertre terreau chocolat (`#543720`).
13. **Visage et expression :** Paupières lourdes tombantes, petits cernes violets peints, bouche ronde qui ronfle puis grand bâillement agacé à l'arrachage.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** 1 grande feuille-bonnet de nuit + pompon fleur crème, 2 feuilles latérales façon couette au sol, gros tertre de compost à 4 racines épaisses.
15. **Parties séparées utiles (3D & animation) :** `Roots_CompostMound`, `Body_Squish`, `Nightcap_Leaf`, `Side_PillowLeaves`, `SleepBubble` *(optionnelle opaque)*.
16. **Animations prévues :** *Attente* (respiration très ample et lente `2,6 s`), *Croissance* (s'installe et s'affaisse confortablement), *Approche* (léger haussement agacé d'un sourcil/bonnet), *Arrachage* (sursaut net + étirement mou `Scale Y ×1,28`), *Cri & Sortie* (décolle lourdement), *Disparition* (nuage doré de compost), *Réapparition* (s'enfonce dans son coussin de terreau).
17. **Effets visuels simples :** Petits « Z » discrets (coupés en mode Léger), grosses mottes de terreau sombre + étincelles vert-or de compost.
18. **Sons conseillés (plus tard) :** Ronflement grave doux (`< 8` st) → « HÉÉÉ ! » bâillé-grognon → « plop » sourd de terreau.
19. **Risques 3D & simplifications :** Pas de bulle transparente sur le nez → soit sphère bleu pastel brillante opaque très légère, soit remplacée par une particule « Z » pour garder le visage parfaitement lisible.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont poses sommeil/réveil sursaut + variations A/B/C) + planches comparatives.

---

### Herbe 4 — Rougi-Pousse (`04_RougiPousse`)

1. **Nom :** Rougi-Pousse.
2. **Personnalité :** Ultra-timide et honteuse ; rougit comme une pivoine et se cache derrière ses feuilles dès qu'un joueur s'approche.
3. **Rôle dans la WeedZone :** Herbe peu commune ludique qui invite à observer les bords du potager et offre une **Rosée Fraîche** garantie.
4. **Rareté / Fréquence :** **Peu Commun** (`11 %`, 1 à 2 présentes).
5. **Récompense proposée :** **`9 $` BrainCash** (`15 %` ⚙️) + **`1 💧 Rosée Fraîche` garantie** (`2` plantes de ta parcelle reçoivent `25 s` d'arrosage gratuit ou `+15 %` soin hors combat ; stock `3` max).
6. **Difficulté d'arrachage :** **Courte-Ludique** (`0,35 s`, même geste tactile simple ; même quand elle rentre dans son trou, sa zone tactile reste large et facile à toucher sur téléphone).
7. **Réaction quand le joueur s'approche (`<= 13` st) :** S'abaisse de `~35 %` dans son terrier et referme ses 2 larges feuilles-mains devant ses joues en ne laissant dépasser que ses yeux gênés.
8. **Réaction pendant l'arrachage :** Remonte d'un coup, ses feuilles-mains s'écartent malgré elle, révélant ses joues écarlates ; se tortille de gêne.
9. **Type de cri :** Petit cri strident de honte (*« AAAH ! REGARDE PAS MES RACINES !! »*, *« JE SUIS PAS PRÊTE !! »*).
10. **Silhouette générale :** Bouton de fleur arrondi niché dans un tertre-nid, entouré de 2 très grandes feuilles-mains bombées formant un cocon ouvert.
11. **Taille approximative :** **`2,1` studs** debout (`1,4` st quand elle se cache — contraste immédiat).
12. **Couleurs principales :** Vert tendre pastel (`#6BE078`), joues et pétales rose pivoine vif (`#FF5D8F`), bouton crème (`#FFF3E6`), terreau chaud (`#6E4A2E`).
13. **Visage et expression :** Yeux en amande brillants fuyants, sourcils gênés, **énormes joues roses striées** peintes en texture, bouche ondulée `﹏` passant en « O » paniqué.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** 2 très larges feuilles-mains courbées, collerette de 3 pétales rose-crème au sommet, tertre-nid creusé à 4 racines courtes.
15. **Parties séparées utiles (3D & animation) :** `Roots_Nest`, `Body_Bulb`, `LeafShield_L/R`, `Flower_Hood`.
16. **Animations prévues :** *Attente* (entrebâille ses feuilles pour jeter un coup d'œil), *Croissance* (émerge prudemment en 2 temps), *Honte/Approche* (descend `Y -0,5` st et referme ses feuilles devant le visage), *Arrachage* (remonte vite, feuilles écartées en éventail), *Cri & Sortie* (tourne de honte en bondissant), *Disparition* (pétales roses + gouttelettes), *Réapparition* (regarde prudemment hors du nid).
17. **Effets visuels simples :** Bouffée rose discrète aux joues quand elle rougit, pluie de 5 pétales roses + gouttes d'eau claire à l'arrachage.
18. **Sons conseillés (plus tard) :** « Ooh ! » timide étouffé en se cachant → petit cri aigu de honte → bruissement de feuilles + gouttelettes.
19. **Risques 3D & simplifications :** Calibrer les pivots d'épaules de `LeafShield_L/R` avec `4 cm` de marge devant les joues pour garantir zéro clipping en position fermée.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose cachée + pose honteuse écartée + variations A/B/C) + planches comparatives.

---

### Herbe 5 — Rigol'Herbe (`05_RigolHerbe`)

1. **Nom :** Rigol'Herbe.
2. **Personnalité :** Mort de rire nerveusement, hyper-chatouilleuse ; éclate de rire hystérique dès qu'on lui touche les racines !
3. **Rôle dans la WeedZone :** Accélérateur de rythme et de combos — rend la session de désherbage dynamique et jubilatoire.
4. **Rareté / Fréquence :** **Peu Commun** (`9 %`, 1 à 2 présentes).
5. **Récompense proposée :** **`10 $` BrainCash** (`20 %` ⚙️) + **Boost « Fou Rire Turbo » (`15 s`, non cumulable)** : `+18 %` vitesse de marche dans le Hub + fenêtre combo WeedZone étendue à `6 s` (icône discrète `😂 15s`).
6. **Difficulté d'arrachage :** **Moyenne-Agile** (`0,40 s`, gigote et oscille gaiement sur sa tige ressort).
7. **Réaction quand le joueur s'approche (`<= 14` st) :** Tremble de gloussements contenus, penche la tête avec un énorme sourire figé et sautille sur sa tige spirale.
8. **Réaction pendant l'arrachage :** Crise de fou rire totale ! Tige ressort tendue en zig-zag, tête renversée en arrière, claquement de mâchoire.
9. **Type de cri :** Rire aigu contagieux déraillé (*« HIHIHI ! ÇA CHATOUILLLE !! »*, *« HAHAHA ARRÊTE MES RACINES !! »*).
10. **Silhouette générale :** Haute et bondissante, grosse tête ronde hilare perchée sur une **tige épaisse à 3 bourrelets-ressorts** avec 2 feuilles en boucles de bouffon.
11. **Taille approximative :** **`2,5` studs** de haut (`1,7` st de large).
12. **Couleurs principales :** Jaune citron électrique (`#FFE042`), vert pomme vif (`#6BE63B`), sourire corail & dents blanches (`#FF5468`), tige vert-jaune rayée.
13. **Visage et expression :** Grands yeux plissés en `> <` (ou `^ ^` hilares avec micro-larmes de rire peintes), énorme bouche en croissant à barre de dents blanches très lisible.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Tige épaisse 3 bourrelets-ressorts, 2 feuilles-boucles de bouffon à petites baies jaunes, 2 bras-feuilles sur le ventre, tertre à 4 racines.
15. **Parties séparées utiles (3D & animation) :** `Roots_Mound`, `Spring_Stem`, `Head_Laugh`, `Jaw_Smile`, `Jester_Leaves`, `Arms_Belly`.
16. **Animations prévues :** *Attente* (rebond élastique `1,2 s`), *Croissance* (jaillit comme un diable à ressort avec 2 rebonds), *Approche* (gloussements oscillants rapides), *Arrachage* (tige étirée `×1,45`, tête renversée, claquement de mâchoire), *Cri & Sortie* (saut salto `+2,2` st), *Disparition* (confettis jaunes + étoiles), *Réapparition* (« boing ! » hors de terre).
17. **Effets visuels simples :** Petites étoiles jaune-citron (`SparkleBubble`), mini-anneau jaune au sol transférant visuellement le boost de vitesse au joueur.
18. **Sons conseillés (plus tard) :** Gloussement « hihihi » à l'approche → fou rire cartoon accéléré + « boing ! » ressort.
19. **Risques 3D & simplifications :** Remplacer une vraie spirale fine par **3 gros bourrelets/anneaux empilés lisses** (`~260` tris) qui s'étirent parfaitement sans artefacts sur mobile.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose fou rire renversé + variations A/B/C) + planches comparatives.

---

### Herbe 6 — Ronce-Rage (`06_RonceRage` — évolution de `RonceBrainrot`)

1. **Nom :** Ronce-Rage *(alias compatible `RonceBrainrot`)*.
2. **Personnalité :** Furieuse, susceptible et bagarreuse ; n'a aucune peur et menace le joueur avec ses poings épineux !
3. **Rôle dans la WeedZone :** Première herbe **Rare** à forte présence visuelle : grosse source de **`⚙️ Organes`** et micro-boost de combat.
4. **Rareté / Fréquence :** **Rare** (`5 %`, `1` présente régulièrement).
5. **Récompense proposée :** **`14 $` BrainCash** + **`45 %` de chance de `1 ⚙️ Organe`** + **Boost « Rage Verte »** (`+10 %` vitesse de tir pendant `20 s` au début de la prochaine vague, non cumulable) OU `20 %` de chance de `1 ✨ Engrais`.
6. **Difficulté d'arrachage :** **Moyenne-Ferme** (`0,55 s`, secoue violemment pendant le tirage).
7. **Réaction quand le joueur s'approche (`<= 15` st) :** Se gonfle, fronce ses sourcils massifs vers le joueur, montre ses crocs et met ses poings épineux en garde de boxe.
8. **Réaction pendant l'arrachage :** Se débat férocement de gauche à droite, hérisse ses épines, deux petits jets de vapeur sortent des tempes.
9. **Type de cri :** Hurlement rauque et rageur (*« LÂCHE-MOI OU JE TE PIQUE !! »*, *« TU VAS REGRETTER MES ÉPINES !! »*).
10. **Silhouette générale :** Trapue, épaules larges en V agressif, grosses épines coniques lisses et crête de 5 griffes entourant un cristal jaune-or.
11. **Taille approximative :** **`2,7` studs** de haut (`2,2` st de large).
12. **Couleurs principales :** Violet-bordeaux intense (`#9C28B8`), front rouge colère (`#FF3B5C`), épines vert acide (`#A6FF38`), cristal jaune-or (`#FFD840`), ronces sombres (`#3D1C4A`).
13. **Visage et expression :** Gros sourcils obliques épais en `\ /`, yeux jaunes furieux, veine cartoon en croix peinte sur le front, bouche rectangulaire à 4 gros crocs arrondis + langue cyan.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Couronne de 5 griffes épineuses, cristal jaune-or serti, 2 bras-ronces poings de boxe, socle de ronces enroulées.
15. **Parties séparées utiles (3D & animation) :** `Roots_BriarBase`, `Body_Angry`, `Brow_Angry`, `Arms_Fists_L/R`, `Crown_SpikesCrystal`.
16. **Animations prévues :** *Attente* (respiration tendue + petits coups de poing), *Croissance* (perfore le sol brusquement), *Colère* (penchée en avant `+12°`, garde de boxe, sourcils écrasés), *Arrachage* (fortes secousses `±18°` + étirement tendu), *Cri & Sortie* (s'arrache en agitant les poings), *Disparition* (déflagration violette/acide), *Réapparition* (surgit en grognant).
17. **Effets visuels simples :** Deux mini-bouffées de vapeur blanche/rouge aux tempes, éclats violets + étincelles vert acide (`FB_CartoonImpact`) + mottes de terre.
18. **Sons conseillés (plus tard) :** Grognement « Grrr ! » à l'approche → cri rauque furieux (pitch `0,95–1,10`) → craquement sec de ronces.
19. **Risques 3D & simplifications :** Sculpter uniquement **6 à 8 grosses épines lisses épaisses** vert acide (jamais d'aiguilles fines) pour rester lisible sur téléphone et sous `2 400` tris.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose boxe + pose rage + variations A/B/C) + planches comparatives.

---

### Herbe 7 — Crampon-Pousse (`07_CramponPousse`)

1. **Nom :** Crampon-Pousse.
2. **Personnalité :** Rebelle, têtue et sportive ; refuse catégoriquement de quitter le potager et se cramponne à la terre de toutes ses forces !
3. **Rôle dans la WeedZone :** **Mini-défi physique punchy** : reine des **`⚙️ Organes`** rares, de l'**Engrais** et des **quêtes (`×2`)**.
4. **Rareté / Fréquence :** **Rare** (`4 %`, `1` présente régulièrement, souvent près des bords/pierres).
5. **Récompense proposée :** **`16 $` BrainCash** + **`75 %` de chance de `1 ⚙️ Organe`** + **`30 %` de `1 ✨ Engrais`** + compte **`×2` arrachages** dans les quêtes journalières (`dq_pull_weeds_15`) et succès (`ach_weeds_100`).
6. **Difficulté d'arrachage :** **Résistante courte & satisfaisante sur mobile (`0,75 s`)** : 1 seul appui maintenu avec **1 cran intermédiaire ultra-lisible à `50 %`** (craquement + saut de mottes + flash barre) puis gros « CRAC-POP ! » à `100 %`.
7. **Réaction quand le joueur s'approche (`<= 14` st) :** Plante ses deux gros bras-lianes musclés dans le sol devant elle, baisse la tête d'un air défiant et bombe le torse sous son bandeau.
8. **Réaction pendant l'arrachage :** Résiste en vibrant fort (`0–50 %`), craquement net à `50 %` (une racine saute !), tension maximale (`50–99 %`), puis détente élastique énorme quand elle lâche prise !
9. **Type de cri :** Cri d'effort tenace qui finit en protestation rebelle (*« JAMAIS ! JE BOUGE PAS D'ICI !! »*, *« HNNNNGH—NON MES RACINES !! »*).
10. **Silhouette générale :** Trapue, carrée et ultra-stable, base la plus large des 10 herbes, 2 gros bras-lianes plantés au sol, **bandeau de rebelle orange-rouge** + crête de feuilles en brosse.
11. **Taille approximative :** **`2,6` studs** de haut (`2,6` st de large).
12. **Couleurs principales :** Vert forêt riche (`#2F8F3E`), vert mousse (`#55BD4C`), bandeau orange-rouge vif (`#FF5A26`), racines bois clair musclées (`#9B6A3C`), terreau sombre (`#593C24`).
13. **Visage et expression :** Regard déterminé mi-plissé, sourire insolent en coin à l'approche → grimace d'effort dents serrées pendant le tirage → bouche surprise grande ouverte au décrochage.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Bandeau de rebelle noué à 2 pans courts épais à l'arrière, crête de 4 feuilles en brosse, 2 gros bras-lianes noueux agrippés au sol, 5 grosses racines-griffes dans un tertre fissuré.
15. **Parties séparées utiles (3D & animation) :** `Roots_CrackedMound`, `Body_Sturdy`, `Arms_Grip_L/R`, `Bandana_Crest`, `Roots_Claws`.
16. **Animations prévues :** *Attente* (tape du poing sur la terre en défiant), *Croissance* (plante ses bras dans le sol d'un coup sec), *Défi/Approche* (fléchit bas, poings cramponnés), *Arrachage 2 temps* (vibration forte → cran craquement `50 %` → décrochage brutal), *Cri & Sortie* (grand bond arrière racines écartées), *Disparition* (tourbillon + grosses mottes), *Réapparition* (s'ancre solidement).
17. **Effets visuels simples :** Grosses mottes de terre au cran `50 %` et à `100 %`, gouttes de sueur d'effort, mini onde de choc au sol au décrochage (`FB_ShockRing`).
18. **Sons conseillés (plus tard) :** Tension de corde + premier craquement à `50 %` → gros « CRAC-POP ! » ultra satisfaisant + cri rebelle qui s'éloigne.
19. **Risques 3D & simplifications :** Pans du bandeau courts et épais (zéro ruban mou qui traverse la tête) ; 5 racines-griffes fusionnées proprement sous le corps pour un décollage net.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose cramponnée + pose décrochage + variations A/B/C) + planches comparatives.

---

### Herbe 8 — Choc-Racine (`08_ChocRacine`)

1. **Nom :** Choc-Racine.
2. **Personnalité :** Traumatisée, électrisée et stupéfaite en permanence — elle a absorbé les fuites d'énergie du Labo ADN voisin !
3. **Rôle dans la WeedZone :** **Pont direct vers le Labo 3D** — source dédiée de **Fragments ADN** (`4/4` → Bon Labo `-50 %` cash auto) + fort drop `⚙️`.
4. **Rareté / Fréquence :** **Épique** (`2,5 %`, `1` Épique max à la fois).
5. **Récompense proposée :** **`22 $` BrainCash** + **`1 🧬 Fragment ADN` garanti** (`4/4` → Bon Labo `-50 %` cash sur la prochaine greffe/extraction, coût `⚙️` inchangé) + **`70 %` de chance de `1 ⚙️ Organe`**.
6. **Difficulté d'arrachage :** **Moyenne-Ferme** (`0,55 s`, crépite et vibre d'électricité).
7. **Réaction quand le joueur s'approche (`<= 16` st) :** Se fige net comme un lapin dans des phares, pupilles minuscules, mâchoire inférieure qui tombe d'un coup, feuilles-éclairs dressées tout droit.
8. **Réaction pendant l'arrachage :** Vibre à haute fréquence comme une décharge cartoon, yeux en spirale, corps étiré en zig-zag.
9. **Type de cri :** Cri strident grésillant (*« QUOOOIII ?! BZZZT-AAAH !! »*, *« MON ADN !! BZZZT !! »*).
10. **Silhouette générale :** Élancée en étoile/pétard dressé au sommet, grosse tête ronde aux yeux soucoupes et mâchoire décrochée — visible à `50` studs.
11. **Taille approximative :** **`2,9` studs** de haut (`2,1` st de large).
12. **Couleurs principales :** Bleu indigo électrique (`#3A46C8`), cyan vif propre (`#36EEFF`), jaune éclair (`#FFE838`), racine ardoise veinée cyan (`#3B4C5E`).
13. **Visage et expression :** Yeux géants parfaitement ronds en soucoupes choquées (anneaux concentriques peints), sourcils hauts perchés, **mâchoire inférieure articulée décrochée** laissant voir une grande bouche béante.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Couronne de 6 grosses feuilles-éclairs dressées, mini-ornement ADN cyan-or ancré par 2 tiges courtes au sommet, 2 petits bras tendus raides de choc, tertre craquelé à racines cyan.
15. **Parties séparées utiles (3D & animation) :** `Roots_ChargedMound`, `Body_Shock`, `Jaw_Drop`, `Lightning_Crown`, `DNA_Antenna`, `Arms_Stiff`.
16. **Animations prévues :** *Attente* (tic électrique toutes les `2 s`), *Croissance* (surgit dans un flash cyan déjà choquée), *Choc/Approche* (figée + mâchoire tombe `-25°` + feuilles dressées), *Arrachage* (vibrations électriques rapides + étirement saccadé), *Cri & Sortie* (jaillit verticalement façon fusée), *Disparition* (flash cyan + étincelles ADN), *Réapparition* (émerge en crépitant).
17. **Effets visuels simples :** Étincelles cyan/jaune légères (`FB_GlitchPixel`), anneau électrique cyan à l'arrachage (`FB_ShockRing`) + mini symbole ADN montant.
18. **Sons conseillés (plus tard) :** « Bzzzt ! » statique à l'approche → cri de surprise modulé électrique → « zap-pop ! » brillant.
19. **Risques 3D & simplifications :** Zéro map Emissive GLTF et zéro pièce flottante (`DNA_Antenna` solidement reliée par 2 tiges courtes ; rendu brillant obtenu via PBR saturé `Roughness 0,18`).
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose mâchoire décrochée + pose électrisée + variations A/B/C) + planches comparatives.

---

### Herbe 9 — Diva-Fleur (`09_DivaFleur` — évolution de `MandragoreDoree`)

1. **Nom :** Diva-Fleur *(alias compatible `MandragoreDoree`)*.
2. **Personnalité :** Diva d'opéra ultra-dramatique, capricieuse et théâtrale (« Ne touche pas à ma coiffure ! »).
3. **Rôle dans la WeedZone :** **Star spectaculaire de la WeedZone** — nourrit la chasse aux **Capsules Graines Rares** et la **Collection**.
4. **Rareté / Fréquence :** **Épique** (`1,7 %`, `1` Épique max à la fois).
5. **Récompense proposée :** **`28 $` BrainCash** + **`1 🎁 Fragment de Capsule Rare` garanti** (`5/5` → `1` Capsule Graine Rare auto, cap `1/h`) + **`85 %` de chance de `1 ⚙️ Organe`** + progression vers le **Titre *« Critique d'Opéra »*** (`10` captures).
6. **Difficulté d'arrachage :** **Moyenne-Théâtrale** (`0,60 s`, le temps qu'elle inspire et tienne sa note d'opéra).
7. **Réaction quand le joueur s'approche (`<= 16` st) :** Se redresse fièrement, lève un bras-feuille devant son front en pose tragique de théâtre et déploie sa grande collerette en éventail.
8. **Réaction pendant l'arrachage :** Gonfle la poitrine, rejette la tête en arrière, ouvre la bouche en grand et lâche une **note d'opéra suraiguë** faisant vibrer tous ses pétales !
9. **Type de cri :** Note d'opéra lyrique vibrante puis réplique de star (*« LAAAAA-AAAAAH !! PAS MES PÉTALES !! »*, *« MON AGENT VA VOUS APPELER !! »*).
10. **Silhouette générale :** Haute, gracieuse et large en éventail autour du visage (boa de pétales dorés/magenta) coiffée d'un diadème doré, reconnaissable de l'autre bout du Hub.
11. **Taille approximative :** **`3,2` studs** de haut (`2,5` st de large).
12. **Couleurs principales :** Or champagne satiné (`#FFD852`), magenta velours (`#E8368C`), crème perle (`#FFF5E4`), feuillage émeraude bordé d'or (`#3BC454`), rubis (`#FF2458`).
13. **Visage et expression :** Grands yeux expressifs à cils recourbés épais, paupières magenta, petites lunettes papillon dorées relevées sur le front/nez, bouche ovale chantante.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Collerette en éventail de 7 gros pétales dorés & magenta, diadème doré à gemme rubis, 2 bras-feuilles élégants, 4 grosses racines dorées.
15. **Parties séparées utiles (3D & animation) :** `Roots_GoldMound`, `Body_Diva`, `Mouth_Opera`, `Petal_Boa`, `Arms_Drama_L/R`, `Crown_Tiara`.
16. **Animations prévues :** *Attente* (se pavane gracieusement en éventant ses pétales), *Croissance* (éclôt comme un lever de rideau `0,55 s`), *Drame/Approche* (main au front indignée), *Arrachage* (inspiration + tête renversée + pétales vibrants), *Cri & Sortie* (pirouette dramatique aérienne), *Disparition* (pluie de paillettes or, pétales & notes), *Réapparition* (entrée de scène majestueuse).
17. **Effets visuels simples :** Petites notes de musique dorées sortant de la bouche pendant le cri, pluie de paillettes or + pétales magenta à l'arrachage (zéro `Highlight` permanent).
18. **Sons conseillés (plus tard) :** Soupir théâtral « Oh ! » à l'approche → note soprano aiguë vibrante → arpège de harpe + micro-applaudissements.
19. **Risques 3D & simplifications :** Cils sculptés en **2 virgules épaisses propres** (jamais fins) et collerette-boa en **7 gros pétales bombés lisses** (`~450` tris) à dégradé peint `512×512`.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose main au front + pose opéra + variations A/B/C) + planches comparatives.

---

### Herbe 10 — Truffe-Roi (`10_TruffeRoi` — évolution de `TruffeSkibidi`)

1. **Nom :** Truffe-Roi *(alias compatible `TruffeSkibidi`)*.
2. **Personnalité :** Fière, snob et mégalomane (« Je suis le roi de ce potager ! »)… puis perd toute dignité en paniquant pour sa couronne dès qu'on la sort de terre !
3. **Rôle dans la WeedZone :** **Jackpot Brainrot / Légendaire** — événement rare qui fait accourir le Hub, combinant argent, organes, fragments et cosmétiques de prestige.
4. **Rareté / Fréquence :** **Brainrot** (`0,8 %`, `1` max dans toute la zone).
5. **Récompense proposée :** **`45 $` BrainCash** + **`1 ⚙️ Organe` garanti** (`20 %` ×2) + **`2 🎁 Fragments Capsule Rare`** + **`1 🧬 Fragment ADN`** + **Collection Prestige** (1re capture : Fiche Légendaire Herbier ; `3` captures : **Titre *« Destituteur de Truffes »*** ; `5` captures : **Déco porche *« Mini-Couronne de la WeedZone »***).
6. **Difficulté d'arrachage :** **Élite courte & hilarante sur mobile (`0,85 s`)** : 1 seul appui maintenu en **2 actes visuels** — `0–45 %` résistance snob rigide → à `45 %` la couronne bascule de travers et il passe en panique totale jusqu'au gros pop royal à `100 %`.
7. **Réaction quand le joueur s'approche (`<= 18` st) :** Lève le menton de haut, croise les bras dans sa cape-feuille velours et ajuste son monocle/lunettes de star d'un air condescendant.
8. **Réaction pendant l'arrachage :** Acte 1 (`0–45 %`) outré et rigide ; Acte 2 (`45–100 %`) couronne de travers, monocle qui saute, bras qui battent l'air en panique !
9. **Type de cri :** Déclaration royale grave qui déraille dans les aigus (*« HÉ ! MANANT ! MA COUROOONNE !! »*, *« GARDE ! ARRÊTEZ CE DÉSHERBEUR !! »*).
10. **Silhouette générale :** La plus grande et large au sommet : gros dôme de truffe violet constellé de pépites d'or, cape-feuille pourpre drapée dans le dos, grande couronne royale en or massif.
11. **Taille approximative :** **`3,5` studs** de haut (`2,8` st de large).
12. **Couleurs principales :** Violet royal profond (`#6B2FD9`), magenta lumineux (`#D83BFF`), or massif métallique (`#FFD644`), cyan gemme (`#32EEFF`), cape pourpre (`#9E1F58`).
13. **Visage et expression :** Regard arrogant mi-clos avec monocle/lunettes dorées, sourire suffisant à **1 dent en or massif**, basculant en terreur comique yeux ronds + grande bouche ouverte à `45 %` d'arrachage.
14. **Feuilles, tiges, racines, fleurs ou accessoires :** Dôme truffe à lamelles cyan et 6–8 pépites d'or, grande couronne royale en or à 5 pointes + gemme cyan, cape-feuille pourpre bordée d'or, collerette de feuilles royales, 2 petits bras fiers, socle sombre à 4 pépites-racines d'or.
15. **Parties séparées utiles (3D & animation) :** `Roots_GoldNuggets`, `Body_Stem`, `Mushroom_Dome`, `Crown_Royal` *(articulée pour basculer !)*, `Cape_Leaf`, `Arms_Royal`, `Monocle_Shades`.
16. **Animations prévues :** *Attente* (posture majestueuse lente), *Croissance* (s'élève en tournant dans un éclat doré), *Snobisme/Approche* (nez levé `+14°`, bras croisés), *Arrachage 2 actes* (dignité rigide → bascule couronne + panique totale), *Cri & Sortie* (saute en rattrapant sa couronne), *Disparition* (explosion de pépites d'or & confettis violets), *Réapparition* (apparition royale solennelle).
17. **Effets visuels simples :** Halo doré doux au ras du sol (`PointLight` `Brightness 0,85, Range 8`, 0 Neon aveuglant), paillettes d'or subtiles à l'attente, onde de choc dorée (`FB_ShockRing`) + étoiles or & cyan à la sortie.
18. **Sons conseillés (plus tard) :** Mini-fanfare de trompette (`0,4 s`) au spawn → « Hm ! » snob à l'approche → cri royal grave qui déraille en couinement → pluie de pièces d'or + clochette légendaire.
19. **Risques 3D & simplifications :** Limiter le relief du dôme à **6–8 grosses pépites d'or lisses** (micro-éclats peints en texture `512×512`) et sculpter la cape comme **1 seule grande feuille épaisse bombée** (`~220` tris) pour rester sous `3 000` tris.
20. **Images de référence à générer :** 19 vues complètes (`01..19` dont pose snob + pose panique couronne de travers + variations A/B/C) + planches comparatives.

---

## 6. Règles Techniques (3D, Animations, Réseau & Fluidité Téléphone `60 FPS`)

- **Style 3D :** cartoon propre, moderne et **lisse** (`Shade Smooth`, **pas de low-poly facetté**), strictement fidèle aux images de référence. Grosses formes et expressions en 3D, micro-détails en texture PBR `512×512`.
- **Échelle & Pivots :** `1 stud = 0,28 m` (`×3,5714`), taille **`2,0 – 3,5` studs**, `minY = 0.000` (`gap = 0.000` sur `WeedFloor`), face `+X`, échelle aléatoire légère `0,92..1,10`.
- **Budget Triangles & Textures (`16` herbes actives) :**
  - Communes & Peu Communes (`#1–#5`) : **`1 600 – 2 200` tris**.
  - Rares & Épiques (`#6–#9`) : **`2 000 – 2 600` tris**.
  - Brainrot (`#10`) : **`< 3 000` tris**.
  - **`1` seul atlas PBR `512×512` par herbe**, **`0` map Emissive** (bug Open Cloud évité), **`0` transparence empilée**.
- **Parties mobiles & Animations 100 % Client (`WeedAnimationController.luau` + `Trove`) :**
  - `4 à 6` parties séparées (ou mini-armature `5–7` os) avec `Roots_Mound` ancré (`Anchored = true`) et parties mobiles légères (`Massless = true, CanCollide = false`).
  - **Regard qui suit le joueur :** calculé côté client uniquement dans un rayon **`<= 16` studs** (rotation douce `±45°`).
  - **Distance Culling (`90 / 96` st) :** hors `WeedZone` (quand le joueur est sur sa parcelle), **100 % des animations/particules d'herbes en pause (`0,00 ms` CPU)**.
  - **Mode `Léger` (`SettingsUI`) :** coupe les particules continues d'attente et baisse à `15 Hz` les herbes à `> 35` studs, tout en gardant intact le plaisir de l'arrachage.
  - **Réseau `20` joueurs :** cris et effets d'arrachage sur **`UnreliableRemoteEvent`** filtré à **`<= 75` studs** autour de la `WeedZone`.

---

## 7. Stratégie Images (`/swarm` Unique) & Ordre de Fabrication 3D

### A. Génération des Images — Un Seul `/swarm` pour les 10 Herbes d'un Coup
Conformément à la décision validée, **pas de lots séparés** : dès que tu lanceras la génération d'images plus tard, elle s'exécutera en **un seul `/swarm` parallèle sur les 10 herbes d'un seul coup** :
- **10 workers en parallèle** (`weed-01` à `weed-10`), chacun verrouillé sur le même bloc de style studio bleu-ardoise sombre (`#141D2B → #24394E`).
- Chaque worker génère d'abord son image maître **`01_principal_3q_avant.png`**, puis enchaîne directement ses **18 vues dérivées (`02..19`) + `fiche_variations.md`** en la fournissant comme référence stricte (7 vues tournantes, 7 poses complètes, vue explosée, variations A/B/C façon règle `3B` + planche ABC).
- En fin de `/swarm`, génération des **3 planches comparatives** (`planche_comparative_01_a_05.png`, `planche_comparative_06_a_10.png`, `planche_comparative_01_a_10.png`) pour vérifier échelles (`2,0 → 3,5` st), silhouettes et contrastes ensemble.

### B. Ordre Conseillé de Fabrication 3D *(plus tard, en dossier Blender isolé)*
1. **Étape 0 (1 seule fois) — Kit partagé (`weed_kit.py`) :** créer les `7` briques réutilisables détaillées dans [CATALOGUE_PIECES_10_HERBES.md](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_10_herbes_criardes/CATALOGUE_PIECES_10_HERBES.md) + mini-rig et clips d'animations de base partagés.
2. **Vague 3D #1 — Les 4 remplaçantes directes de l'existant :** `Paniquille` → `Ronce-Rage` → `Diva-Fleur` → `Truffe-Roi`.
3. **Vague 3D #2 — Les 3 herbes de variété quotidienne :** `Pitié-Pousse` → `Ronfl'Herbe` → `Rigol'Herbe`.
4. **Vague 3D #3 — Les 3 mécaniques spéciales :** `Rougi-Pousse` → `Crampon-Pousse` → `Choc-Racine`.

---

## 8. Arborescence du Dossier Isolé

```text
docs/preparation_10_herbes_criardes/
├── PLAN_10_HERBES_CRIARDES.md            # Ce plan complet validé (10 fiches 20 points, économie, UX, règles 3D)
├── CATALOGUE_PIECES_10_HERBES.md         # Catalogue technique des 7 kits réutilisables, pivots, budgets & variations A/B/C
├── PROMPTS_IMAGES_10_HERBES_CRIARDES.md  # Guide /swarm unique 10 herbes + prompts complets (19 vues/herbe + 3 planches)
└── images/                               # (Créé uniquement quand tu lanceras le /swarm images)
    ├── planche_comparative_01_a_05.png
    ├── planche_comparative_06_a_10.png
    ├── planche_comparative_01_a_10.png
    └── 01_Paniquille/ ... 10_TruffeRoi/
        ├── 01_principal_3q_avant.png
        ├── 02_vue_face.png ... 07_vue_dessus.png
        ├── 08_pose_attente.png ... 14_pose_reapparition.png
        ├── 15_vue_explosee_pieces.png
        ├── 16_variation_A_base.png ... 19_planche_variations_ABC.png
        └── fiche_variations.md
```
