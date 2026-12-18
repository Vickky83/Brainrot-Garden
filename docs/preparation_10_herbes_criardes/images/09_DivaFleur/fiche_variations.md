# Fiche des Variations & Cohérence 3D — Herbe #09 : Diva-Fleur (`09_DivaFleur`)

> **Statut :** 🔄 Image maître `01_principal_3q_avant.png` générée, convertie en PNG natif et validée visuellement (`10/10`) — `1/19` PNG prêts dans `docs/preparation_10_herbes_criardes/images/09_DivaFleur/` (`02..19` en attente).  
> **Passerelle jeu existant :** évolution de `MandragoreDoree` (Rareté **Épique**, `1,7 %`, `3,2` studs de haut × `2,5` studs de large, `28 $` + `1 Fragment Capsule Rare` + `85 % ⚙️`).  
> **Direction artistique :** Style **cartoon moderne propre et lisse** (figurine vinyle *PvZ Garden Warfare / Roblox*, `Shade Smooth`, zéro low-poly facetté, zéro texte sur `01..18`).

---

## 1. Architecture Modulaire & Pièces Séparées (Future 3D Blender 5.3)

Toutes les variations **A / B / C** partagent strictement le **même maillage de base**, la **même échelle (`3,2` studs)** et le **même mini-rig (`6` pièces séparables, budget cible `~2 550` tris, `1` seul atlas PBR `512×512`, `0` Emissive GLTF, `0` transparence empilée)** :

| Pièce / Sous-mesh | Pivot / Parent | Rôle visuel & d'animation |
| :--- | :--- | :--- |
| **`Roots_GoldMound`** | `Root` (`minY = 0.000`, seule pièce `Anchored = true`) | Tertre de terre chaud ancré à plat au sol + **4 grosses racines dorées dodues** qui vibrent à l'arrachage et restent `0,35 s` au sol après le décollage. |
| **`Body_Diva`** | Bas-centre du corps (`Body_Core`) | Corps élancé et gracieux en vinyle satiné or champagne, avec base de feuilles émeraude bordées d'or, grands yeux à paupières magenta et **2 cils-virgules épais sculptés** (jamais fins). |
| **`Mouth_Opera`** | Face `+X` de `Body_Diva` (`Mouth_Jaw`) | Bouche ovale chantante articulée : soupir outré à l'approche, grande ouverture lyrique vibrante pendant la note d'opéra à l'arrachage (`0,60 s`). |
| **`Petal_Boa`** | Sommet/collerette de `Body_Diva` (`Leaves_Crown`) | Grande collerette-boa en éventail de **7 gros pétales bombés et lisses** (`~450` tris) or champagne, crème perle et magenta velours encadrant largement la tête et le cou sans jamais cacher le visage. |
| **`Arms_Drama_L` / `Arms_Drama_R`** | Flancs de `Body_Diva` (`Arm.L` / `Arm.R`) | Deux bras-feuilles élégants émeraude-or : bras droit/gauche capable de se porter en pose tragique vers la tempe/front ou sur la hanche, puis d'accompagner la pirouette aérienne. |
| **`Crown_Tiara`** | Sommet de tête (`Accessory_Top`) | **Diadème doré brillant** serti d'une grosse gemme rubis (`#FF2458`) + **petites lunettes papillon dorées** plaquées proprement sur le haut du front (zéro pièce flottante, zéro transparence verre). |

---

## 2. Les 3 Variations (Règle `3B` — Même Maillage de Base)

### Variation A (Base officielle) — Diva-Fleur Opéra d'Or
- **Palette :** Or champagne satiné (`#FFD852`), pétales magenta velours (`#E8368C`) & crème perle (`#FFF5E4`), feuillage émeraude bordé d'or (`#3BC454`), gemme rubis (`#FF2458`), terreau chaud et 4 racines dorées.
- **Identité :** Palette chaude or/magenta immédiatement reconnaissable à `50` studs au milieu de la pelouse verte de la `WeedZone`. Fait le lien visuel naturel avec l'ancienne `MandragoreDoree` tout en la sublimant en star d'opéra.

### Variation B (Secondaire) — Diva-Fleur Gala Turquoise
- **Ce qui change :** Même silhouette, même maillage et même échelle ; corps **crème perle doré**, collerette-boa 7 pétales **bleu paon & turquoise profond** bordés crème, feuillage bleu-vert émeraude, gemme **améthyste** sur le diadème or, et **lunettes papillon turquoise** (micro-détail de teinte sur les verres opaques peints).
- **Ce qui ne change pas :** Exactement le même corps, la même collerette 7 pétales, les mêmes bras, le même tertre à 4 racines dorées et le même rig.

### Variation C (Prestige / Shiny) — Diva-Fleur Prima Donna
- **Ce qui change :** Finition **or rose métallique brillant** sur le corps et les racines, collerette-boa en **pétales blanc perle satiné à large bordure or massif**, paupières rose-or, et **double gemme diamant-cyan** lumineuse (`Roughness 0,15`, zéro map Emissive cassée) sur le diadème prestige.
- **Ce qui ne change pas :** Même silhouette élancée `3,2` studs, même maillage de base et même découpe en 6 pièces séparables.

---

## 3. Points d'Attention 3D & Mobile (`800×360` / 60 FPS)

1. **Cils & lunettes papillon :** ne jamais faire de cils fins en alpha ou filaires → sculpter **2 virgules épaisses propres** par œil ; les lunettes papillon doivent être épaisses (`>= 3 cm` réels), opaques brillantes (reflet peint, zéro transparence verre) et plaquées sans flottement au-dessus des yeux.
2. **Collerette-boa 7 pétales (`Petal_Boa`) :** garder **7 gros pétales charnus bombés** (`>= 4 cm` d'épaisseur, `~450` tris au total) avec dégradé or/magenta/crème peint dans l'atlas `512×512`. Bien dégager la face `+X` pour que le visage reste lisible de face et de 3/4.
3. **Diadème or & rubis (`Crown_Tiara`) :** pointes épaisses arrondies (style figurine vinyle robuste), serti solide sur le crâne sans tige fragile.
4. **Pose des bras & zéro clipping :** lors de la pose tragique « main au front » (`10_pose_approche_reaction`), garder une marge de `4–5 cm` devant les lunettes/cils pour éviter toute pénétration de maillage dans le visage ou le diadème.
5. **Tertre + 4 racines dorées (`Roots_GoldMound`) :** les 4 racines dorées doivent sortir nettement de la terre et poser à plat (`minY = 0.000`) avec face inférieure fermée proprement (visible lors de la pirouette `12_pose_cri_sortie_terre` et sur `15_vue_explosee_pieces`).
6. **Zéro `Highlight` permanent :** la brillance royale vient uniquement des matériaux PBR satinés/métalliques (`Metalness` / `Roughness`) + particules légères (notes dorées, paillettes, pétales magenta) pendant le cri/arrachage.

---

## 4. Verrouillage Visuel de Référence (`01_principal_3q_avant.png`) pour `02..19` & 3D

- **Fichier maître validé :** `01_principal_3q_avant.png` — PNG natif (`89 50 4E 47`), `1024×1024`, `1 451 315` octets, SHA256 `F492FB7C3D0F6EC71E208A3B0911C14015684DCAEE016D63367796C429663BE1`.
- **Verdict visuel : ✅ 10/10 (aucun défaut bloquant)** — rendu vinyle cartoon satiné lisse fidèle à `01_MentheChill`, zéro low-poly facetté, fond studio bleu-ardoise `#141D2B→#24394E`, zéro texte/logo.
- **Repères exacts verrouillés pour `02..19` et la modélisation Blender :**
  1. **Collerette-boa (`Petal_Boa`) :** exactement **7 gros pétales bombés magenta velours à bordure or épaisse**, se refermant en **pointe en V dorée** sous le menton (visage 100 % dégagé).
  2. **Diadème & lunettes (`Crown_Tiara`) :** lunettes œil-de-chat/papillon dorées opaques relevées sur le front (verres dorés satinés, zéro transparence) surmontées d'un diadème or à 2 petites volutes encadrant un gros **rubis losange** rouge-magenta.
  3. **Visage (`Body_Diva` + `Mouth_Opera`) :** paupières magenta dégradées, sourcils arqués dramatiques, cils noirs épais, bouche ovale ouverte à lèvres magenta (langue rose + bord de dents supérieures blanches).
  4. **Corps & bras (`Body_Diva` + `Arms_Drama_L/R`) :** tige-corps mandragore or champagne élancée légèrement cambrée, collerette de **4–5 feuilles de base émeraude à nervure dorée** au bas du corps, 2 bras-feuilles vert émeraude nerveurés (bras droit levé près de la tempe sans masquer le visage, bras gauche posé sur la hanche).
  5. **Socle (`Roots_GoldMound`) :** **4 grosses racines dorées annelées** (2 avant, 2 latérales) sortant d'un tertre brun chaud dodu posé bien à plat au sol (`minY = 0`).
- **Simplifications 3D à retenir dès maintenant :** garder les volutes du diadème en volumes épais (`>= 2,5 cm`), peindre les petits cils inférieurs en texture `512×512` et limiter les cils supérieurs sculptés à 2 virgules épaisses pour rester autour de `~2 550` tris.

---

## 5. Suivi Qualité & Inventaire des 19 Images

| # | Fichier | Statut | Détails / SHA256 |
| :-: | :--- | :---: | :--- |
| **01** | `01_principal_3q_avant.png` | ✅ Validée (`10/10`) | PNG `1024×1024`, `1 451 315` o, `F492FB7C...9663BE1` |
| **02..19** | `02_vue_face.png` → `19_planche_variations_ABC.png` | ⏳ En attente | À générer en référençant strictement `01_principal_3q_avant.png`. |
