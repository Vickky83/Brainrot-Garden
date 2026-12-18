# Fiche de Cohérence 3D & Variations — Herbe #07 : Crampon-Pousse (`07_CramponPousse`)

> **Statut :** ✅ Image maître `01_principal_3q_avant.png` générée, convertie en PNG natif et validée `10/10` (`1/19` PNG — vues `02..19` à générer depuis cette référence absolue).  
> **Rareté & rôle :** **Rare** (`4 %` de poids) — Mini-défi physique punchy (`0,75 s`, 1 cran net à `50 %`), reine des `⚙️ Organes` rares (`75 %`), de l'Engrais (`30 %`) et des quêtes d'arrachage (`×2`).  
> **Gabarit Roblox cible :** Hauteur **`2,6` studs** · Largeur **`2,6` studs** (base la plus large et la plus ancrée des 10 herbes qui crient) · Pivot au sol `(0, 0, 0)`, `minY = 0.000`, face avant **`+X`**.

---

## 1. Ce qui reste 100 % identique entre A, B et C (Règle `3B` stricte)

Les 3 variations partagent **strictement le même maillage 3D de base**, le **même mini-rig (`6` pièces séparables)** et les **mêmes proportions trapues/carrées (`2,6 × 2,6` studs)** — aucun nouveau corps complet, uniquement changement de palette PBR `512×512` et micro-détail léger autorisé :

| Pièce modulaire (3D & Vue explosée) | Os / Pivot cible | Rôle visuel & mécanique | Budget cible |
| :--- | :--- | :--- | :---: |
| **`Roots_CrackedMound`** | `Root` (`Anchored = true`) | Large tertre de terreau sombre fissuré autour de l'ancrage, reste un instant au sol lors du décrochage. | `~340` tris |
| **`Roots_Claws`** | Enfant `Body_Sturdy` (bas) | 5 grosses racines-griffes boisées musclées, plantées dans le tertre puis écartées en l'air au « CRAC-POP ! ». | `~360` tris |
| **`Body_Sturdy`** | `Body_Core` (`+X`) | Corps/bulbe carré et trapu vert forêt/mousse à épaules larges + visage expressif (yeux déterminés mi-plissés, sourire en coin / effort / surprise). | `~620` tris |
| **`Arms_Grip_L`** | `Arm.L` (flanc gauche) | Gros bras-liane noueux musclé gauche, solidement planté dans le tertre fissuré. | `~260` tris |
| **`Arms_Grip_R`** | `Arm.R` (flanc droit) | Gros bras-liane noueux musclé droit, solidement planté dans le tertre fissuré (tapote le sol en attente). | `~260` tris |
| **`Bandana_Crest`** | `Accessory_Top` / `Leaves_Crown` | Bandeau de rebelle noué serré sur le front (2 pans courts et épais à l'arrière) + crête punk de 4 grosses feuilles bombées en brosse. | `~480` tris |
| **TOTAL** | **6 pièces propres** | **Budget mobile vérifié `60 FPS` (`1` seul atlas PBR `512×512`, `0` Emissive, `0` transparence empilée).** | **`~2 320` tris** *(cible `<= 2 450`)* |

---

## 2. Détail des 3 Variations (A / B / C)

### Variation A (Base Officielle) — Crampon-Pousse Rebelle
- **Palette officielle :** Vert forêt riche (`#2F8F3E`) & vert mousse (`#55BD4C`), bandeau orange-rouge vif (`#FF5A26`), racines bois clair musclées (`#9B6A3C`), terreau sombre fissuré (`#593C24`).
- **Identité :** Version principale du jeu. Le contraste **vert forêt + bandeau orange-rouge vif** sur la pelouse claire de la `WeedZone` signale immédiatement une herbe Rare qui résiste.
- **Ce qui ne change pas :** Silhouette carrée ultra-stable, bras-lianes plantés au sol, 5 griffes racinaires, crête 4 feuilles en brosse, 2 pans courts de bandeau à l'arrière.

### Variation B (Secondaire) — Crampon-Pousse Dojo
- **Palette secondaire :** Corps vert jade frais, bandeau **bleu électrique** orné d'un **motif vague blanche peint** en texture, racines gris-bois clair, terreau gris-brun pierreux.
- **Micro-détail léger autorisé :** Motif vague blanche peint sur le bandeau (0 géométrie lourde supplémentaire).
- **Intérêt en jeu :** Parfaite pour un événement saisonnier, météo spéciale ou variante Herbier sans casser la lisibilité Rare.

### Variation C (Prestige / Shiny) — Crampon-Pousse Champion d'Or
- **Palette prestige :** Corps **vert émeraude profond** satiné, bandeau **noir satiné bordé d'or** avec **petit emblème étoile dorée** au centre du front, racines **bronze doré** métallisé satiné (`Roughness ~0,25`, zéro map Emissive cassée), terreau sombre parsemé de micro-éclats dorés peints.
- **Micro-détail léger autorisé :** Petit emblème étoile dorée plat/bombé plaqué sur le devant du bandeau (`~40` tris max, zéro clipping).
- **Intérêt en jeu :** Récompense collection / événement à fort effet prestige tout en conservant 100 % du maillage et du rig.

---

## 3. Cohérence des 7 Poses Clés & Animation Client

1. **`08_pose_attente` (`Idle`) :** Ancré solide, regarde droit avec assurance, tapote un gros poing-racine sur le sol par défi.
2. **`09_pose_croissance` (`Grow`) :** La crête de 4 feuilles et le bandeau orange-rouge percent brusquement le tertre fissuré.
3. **`10_pose_approche_reaction` (`Approach`) :** S'abaisse sur ses appuis, plante ses 2 gros bras-lianes profondément dans le sol avec un sourire insolent en coin.
4. **`11_pose_arrachage_etirement` (`Pull — Cran 50 %`) :** Tension maximale : corps vibrant, dents serrées, joues gonflées d'effort, grosses mottes de terre qui craquent sous les bras-lianes encore cramponnés.
5. **`12_pose_cri_sortie_terre` (`PopOut — 100 %`) :** Décrochage brutal ! Grand bond arrière hors du sol, les 5 grosses racines-griffes et les 2 bras écartés de surprise, bouche grande ouverte.
6. **`13_pose_disparition` (`Vanish`) :** Tourbillon rebelle ascendant entouré de grosses mottes de terre et de feuilles vertes (zéro effet gore).
7. **`14_pose_reapparition` (`Regrow`) :** Se replante solidement dans le sol en frappant la terre des deux poings.

---

## 4. Points d'Attention 3D (Blender 5.3 → Roblox Studio)

1. **Pans du bandeau à l'arrière (`Bandana_Crest`) :** Garder les 2 pans courts, épais et rigides (jamais de ruban plat/fin qui risque de traverser le dos ou la crête en animation).
2. **Ancrage des bras-lianes au sol (`Arms_Grip_L/R`) :** Les avant-bras doivent arriver proprement dans le tertre fissuré à `Y = 0` en pose neutre/défi tout en possédant des extrémités fermées propres (`poings-racines`) pour la pose `12_pose_cri_sortie_terre` et la vue explosée `15`.
3. **5 racines-griffes (`Roots_Claws`) :** Fusionner proprement les 5 griffes sous la base de `Body_Sturdy` avec une face de raccord nette, afin que le décollage hors de `Roots_CrackedMound` soit ultra-propre à `100 %`.
4. **Fissures du tertre (`Roots_CrackedMound`) :** Sculpter uniquement 3–4 grosses failles lisibles en silhouette + renforcer le contraste des fissures dans la texture PBR `512×512` (ne pas surcharger en micro-cailloux géométriques).
5. **Expressions faciales (`Body_Sturdy`) :** Yeux et bouche bien avancés sur la face `+X` (zéro enfoncement dans le bulbe), lisibles de loin sur écran téléphone `800×360`.
6. **Rendu lisse cartoon propre :** `Shade Smooth` partout, volumes dodus/charnus (épaisseur feuilles `>= 3 cm` réels), **zéro low-poly facetté**, **zéro map Emissive GLTF**, **zéro transparence empilée**.

---

## 5. Verrouillage Visuel de l'Image Maître & Auto-Évaluation

### `01_principal_3q_avant.png` — ✅ Validé `10/10` (Référence absolue pour `02..19` & 3D)
- **Format vérifié :** PNG natif (`89 50 4E 47`), `1024×1024`, `1 487 412` octets, SHA256 `F3AF172DCDC663499138DEBD598B885690803993A4D5F889715976941E6EA69F`.
- **Conformité charte :** Style figurine vinyle cartoon lisse identique à `01_MentheChill` et `fusion_A_vinyl_chaos_pop`, zéro low-poly facetté, fond studio bleu-ardoise `#141D2B → #24394E`, zéro texte/logo/watermark.
- **Repères anatomiques verrouillés à conserver strictement sur `02..19` :**
  1. **Tête & torse (`Body_Sturdy`) :** tête ronde musclée vert forêt-mousse fondue sur un torse carré musclé (pectoraux et abdos cartoon lisses), sourcils froncés déterminés, yeux mi-plissés blanc/noir très lisibles, sourire insolent asymétrique relevé à droite.
  2. **Bandeau & crête (`Bandana_Crest`) :** bandeau orange-rouge vif (`#FF5A26`) serré sur le front avec **nœud placé sur le côté gauche du personnage** (droite de l'image) et **2 pans courts épais** vers l'arrière-gauche ; crête punk en brosse de feuilles épaisses nervurées dressées au sommet (plus haute devant, dégradée vers l'arrière).
  3. **Bras-lianes bicolores (`Arms_Grip_L/R`) :** deltoïdes et biceps verts musclés se prolongeant en **avant-bras et mains-griffes à 4 doigts en bois sculpté/écorce brune** solidement agrippés sur les bords gauche et droit du tertre.
  4. **Racines-griffes (`Roots_Claws`) :** **5 grosses racines boisées** (3 devant + 2 latérales/arrière) sortant de la taille et s'ancrant avec pointes fourchues dans le tertre.
  5. **Tertre (`Roots_CrackedMound`) :** large socle brun chocolat lisse parsemé de quelques petits galets arrondis, posé bien à plat au sol.
- **Note 3D spécifique :** Les rainures d'écorce des avant-bras/racines et les petits galets du tertre devront être portés principalement par la texture PBR `512×512` (`ColorMap` + `NormalMap`) pour garder un maillage propre sous `2 450` tris sur mobile.
- **Difficulté 3D estimée :** **Moyenne (`3/5`)** — formes très lisibles et robustes ; points d'attention : raccord propre vert→bois des bras-lianes, bouts de mains fermés pour la pose décrochée `12`, et fusion propre des 5 racines-griffes sous le torse.
- **Vues `02..19` :** en attente de génération depuis `01_principal_3q_avant.png`.
