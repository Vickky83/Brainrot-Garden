# Fiche des Variations — Zombie 15 : Zombie Titan Chantier (`ZombieTitanChantier`) — *Mini-Boss*

> **Statut actuel :** ⏸️ **Pause quota image (`RESOURCE_EXHAUSTED`)** — **`1/17` PNG générée et validée (`PASS` QA)** dans `docs/preparation_15_zombies/images/15_ZombieTitanChantier/` (+ saut d'échelle `~1,35×` validé sur [planche_comparative_11_a_15.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/planche_comparative_11_a_15.png)).  
> **Rôle :** Mini-Boss Intermédiaire (`DrillSlam` — forage de zone sur 2 cases, armure lourde, arrivée **Vagues 8, 12, 16+** puis élite rare V18+).  
> **Zéro copie PNG / zéro doublon :** aucune image manquante n'a été dupliquée en secours.

---

## 1. État Exact des Images (1/17 Faite · 16/17 Restantes)

### Image générée & vérifiée (SHA256)
- [x] **[01_principal_3q_avant.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/15_ZombieTitanChantier/01_principal_3q_avant.png)** — **Image maître validée (`PASS`)**  
  - Taille : `1 557 720` octets  
  - SHA256 : `82FD6240F722EA64B7435D552B093C5AA97B6DAC9916FF156A2B2956E942C87C`  
  - Contrôle visuel : style *Fusion A Vinyl Chaos Pop* lisse moderne, parenté directe avec le Méga-Zombie Boss de [fusion_A_vinyl_chaos_pop.png](file:///c:/Users/steve/Desktop/Roblox/docs/concepts/zombies_step35/fusion_A_vinyl_chaos_pop.png), zéro low-poly facetté, grosses bottes + pointe du marteau-piqueur solidement posées au sol, rig 17 os lisible, fond bleu-ardoise `#141D2B → #24394E`, **zéro texte / zéro logo**.

### Liste exacte des 16 vues restantes à générer au retour du quota
*(Toutes devront passer strictement `01_principal_3q_avant.png` comme référence visuelle, et être vérifiées en SHA256 unique — zéro copie entre `01` et `14`.)*
- [ ] `02_vue_face.png` — Vue orthogonale de face (carrure massive `1,35×`, symétrie des épaulières à pics et du marteau-piqueur)
- [ ] `03_vue_dos.png` — Vue de dos (dos du gilet haute-visibilité jaune/noir, ceinture à outils, arrière du casque à gyrophare)
- [ ] `04_vue_profil_gauche.png` — Profil gauche 90° (volume des épaulières, posture du marteau-piqueur devant le corps)
- [ ] `05_vue_profil_droit.png` — Profil droit 90° (profondeur du bras droit, ceinture à outils et bottes blindées)
- [ ] `06_vue_3q_arriere.png` — Trois-quarts arrière 135°
- [ ] `07_vue_dessus.png` — Plongée 90° du dessus (vérification emprise large du Mini-Boss sur case)
- [ ] `08_pose_attente.png` — Attente (`Idle`) : solidement campé, appuyé lourdement sur son marteau-piqueur posé devant lui
- [ ] `09_pose_marche.png` — Marche (`Walk`) : pas de géant pesants, marteau-piqueur soulevé au-dessus du sol devant/côté
- [ ] `10_pose_attaque_speciale.png` — Capacité spéciale (`DrillSlam`) : plante son marteau-piqueur dans le sol avec onde orange propre, graviers cartoon et gyrophare allumé
- [ ] `11_pose_touche.png` — Touché (`Hit`) : encaisse en grognant, secousse courte sans lâcher son arme
- [ ] `12_pose_mort.png` — Mort (`Death`) : chute lourde en arrière, casque jaune qui roule à côté (zéro gore)
- [ ] `13_vue_explosee_accessoires.png` — Vue explosée : titan debout au centre + casque à gyrophare orange, épaulières blindées à pics, marteau-piqueur géant, ceinture à outils, genouillères jaunes, bottes blindées séparés autour
- [ ] `14_variation_A_base.png` — Variation A dédiée (nouvelle image unique, jamais une copie de `01`)
- [ ] `15_variation_B_secondaire.png` — Variation B (*Titan Démolition Rouge*)
- [ ] `16_variation_C_prestige.png` — Variation C (*Titan Industriel Or & Carbone*)
- [ ] `17_planche_variations_ABC.png` — Planche A / B / C côte à côte à la même échelle (`1,35×`)

---

## 2. Détails Réels Observés sur `01_principal_3q_avant.png` (à Verrouiller pour `02..17` & la Future 3D)

Sur les 16 vues à venir et les 3 variations, conserver **exactement** le design validé sur l'image maître :
- **Gabarit & échelle Mini-Boss :** silhouette colossale et trapue (~`6,2` studs, soit **`1,35×`** un zombie standard — nettement au-dessus des élites sur [planche_comparative_11_a_15.png](file:///c:/Users/steve/Desktop/Roblox/docs/preparation_15_zombies/images/planche_comparative_11_a_15.png), tout en restant plus compact que le Méga-Zombie Boss de `7,5` studs). Épaules carrées ultra-larges, torse puissant, jambes écartées en pilier.
- **`Mesh_Head` (Tête / visage) :** grosse mâchoire carrée olive foncée avec barbe mal rasée finement peinte sur le menton, arcades sourcilières épaisses très froncées, **deux yeux lumineux jaune d'or sans pupille** (filiation directe avec le Méga-Zombie Boss), nez squelettique et large rictus de dents carrées serrées.
- **`Mesh_Hat` (Coiffe) :** lourd casque de chantier **jaune pelleteuse à nervures moulées** emboîté proprement au-dessus des sourcils, coiffé d'un **gros dôme gyrophare cylindrique orange brillant** posé sur une embase gris métal.
- **`Mesh_Torso` (Torse) :** chemise de travail gris anthracite à col ouvert sous un **gilet haute-visibilité jaune pelleteuse à rayures diagonales noires** (bandes verticales devant + bandeau horizontal rayé à la taille), **énormes épaulières blindées gris acier gunmetal munies chacune de 3 pics courts émoussés et de rivets**, plus une grosse ceinture à outils marron-gris visible sur les hanches.
- **`Mesh_Arms` (Bras & Marteau-piqueur) :** avant-bras et biceps vert olive foncé très musclés sortant de manches déchirées gris foncé, protégés par de gros **gants de chantier noirs à renforts jaune pelleteuse**. Les deux mains agrippent solidement les poignées latérales en T d'un **énorme marteau-piqueur jaune pelleteuse, noir strié et acier chrome** (bloc supérieur noir nervuré, carter central jaune biseauté, deux petits flexibles latéraux, piston cylindrique acier et grosse pointe burin plate posée au sol entre ses pieds).
- **`Mesh_Legs` (Jambes / pieds) :** pantalon cargo de chantier gris anthracite à poches latérales, **grosses genouillères blindées jaune pelleteuse rivetées**, et **énormes bottes de chantier gris-noir à coques acier brillantes, lacets et épaisses semelles crantées orange chantier** posées à plat à `Y = 0`.

---

## 3. Les 3 Variations (A / B / C) — Même Corps & Même Rig 17 Os (`1,35×`)

Toutes les variations conservent exactement la même carrure Mini-Boss, les mêmes 5 sous-meshes séparables et le rig canonique `17` os :

### Variation A (Base officielle) — Titan Chantier Jaune
- **Palette :** Jaune pelleteuse vif (`#FFB81C`), rayures noir chantier (`#1F242D`), acier gunmetal (`#667385`), gyrophare & semelles orange vif (`#FF5A1F`), peau olive foncée (`#557D32`), yeux jaunes lumineux.
- **Identité :** Le combo jaune chantier + gyrophare orange est immédiatement repérable sur toute la parcelle dès son entrée en Vague 8 et signale instantanément son statut de Mini-Boss.

### Variation B (Secondaire) — Titan Démolition Rouge
- **Palette :** Casque, gilet haute-visibilité et genouillères **rouge démolition** à rayures **blanches**, épaulières et marteau-piqueur **acier sombre & rouge**, bottes noires à semelles rouge/gris, **gyrophare bleu électrique** au sommet du casque, yeux bleu-blanc brillants.
- **Petit détail léger :** Même châssis exact, avec simple inversion du code lumineux du gyrophare (bleu électrique) pour le différencier nettement en variante élite/événement.

### Variation C (Prestige) — Titan Industriel Or & Carbone
- **Palette :** Gilet et pantalon **noir carbone mat**, épaulières blindées, genouillères et casque **noir satiné bordés d'or métallisé** (pics dorés), marteau-piqueur **chrome & or à pointe cyan brillante**, bottes noires à semelles or.
- **Petit ornement léger :** **Double gyrophare doré léger** sur le dessus du casque (`Hat`), respectant strictement le budget mobile sans alourdir la silhouette.

### Variation recommandée
- **Pour le Mini-Boss officiel (V1) : Variation A — Titan Chantier Jaune**, la plus lisible sur le gazon vert et la plus complémentaire face au Méga-Zombie Boss violet/or (zéro confusion entre les deux boss !).
- **Pour un défi prestige / Vagues élevées : Variation C — Titan Industriel Or & Carbone**, qui impose tout de suite un vrai cachet « boss ultime de chantier ».

---

## 4. Risques 3D Précis Observés sur l'Image Maître (Blender 5.3 → Roblox Mobile)

1. **Marteau-piqueur tenu à deux mains (`LowerArm.L/R`) & dégagement du sol :** sur l'image maître, la pointe repose exactement au sol entre les bottes. Pendant la marche (`Walk`), il faudra le porter légèrement relevé pour ne pas racler le sol ni traverser les genoux. Côté rig, **attacher le marteau-piqueur à `100 %` sur `LowerArm.R`** et animer `LowerArm.L` en appui visuel sur la poignée gauche (même technique éprouvée que le bouclier/sceptre), pour garantir 0 décalage en Slerp.
2. **Budget triangles Mini-Boss (`< 6 500` tris) & petits flexibles du marteau-piqueur :** l'image maître montre deux petits tuyaux fins sur le flanc du marteau-piqueur ainsi que des lacets, coutures et micro-boulons. En 3D mobile, **peindre lacets, barbe, rayures, coutures et rivets secondaires en texture PBR `512×512`**, et remplacer les deux tuyaux fins par **un seul arceau robuste ou un relief simplifié** collé au carter.
3. **Gyrophare orange translucide au sommet du casque (`Hat`) :** ne jamais utiliser de double coque en verre transparent (coûteux et risqué sur mobile). Modéliser un dôme **opaque brillant** jaune-orange saturé (faible roughness + teinte lumineuse) et gérer le flash d'alerte avant `DrillSlam` via un léger pulse VFX.
4. **Épaulières géantes à 3 pics (`Chest` vs `UpperArm.L/R`) :** les épaulières gunmetal sont très volumineuses. Les pondérer proprement sur `UpperArm.L/R` (ou `Chest` avec léger décalage latéral) et tester en Blender les poses de marche et de forage (`ZSlamDrill`) pour garantir **zéro clipping** contre le casque jaune et la mâchoire.
5. **Respect exact du saut d'échelle (`~6,2` studs / `1,35×`) :** calibrer rigoureusement la hauteur finale dans Blender (`minZ = 0` sous les semelles orange, avant orienté `-X` en jeu) pour qu'il domine nettement les 14 autres zombies tout en restant clairement plus petit que le Méga-Zombie Boss (`7,5` studs).
