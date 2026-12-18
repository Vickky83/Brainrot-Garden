# Étude de Faisabilité & Plan — Variante « Liquid Glass » Frutiger Aero pour Brainrot Garden

> [!IMPORTANT]
> **Périmètre respecté :** Recherche, analyse technique vérifiée (état moteur Roblox au **18 décembre 2026**) et plan uniquement. **Aucun fichier du jeu modifié, aucune sauvegarde `Jardin1212`, aucune publication, aucune intégration lancée.**
>
> **Principe directeur :** Le rendu de base de *Brainrot Garden* reste **mat-velouté GW2** (`default_roughness = 0.78`) et l'UI principale reste **GW2 Moderne 2026** (ardoise profonde + acier-menthe). L'effet *Liquid Glass* Frutiger Aero est pensé comme une **variante optionnelle et 100 % réversible** (skins/catégorie `FrutigerAero`, thèmes UI sélectionnables, cartes/événements spéciaux), sans copier *Plants vs. Zombies* ni *Apple Liquid Glass*.

---

## 1. Synthèse Rapide — Ce qui est Réellement Possible Aujourd'hui dans Roblox

**Verdict court : OUI, partiellement à très bien — mais pas par « vraie réfraction physique partout ».**  
Dans Roblox fin 2026, on peut obtenir un rendu **Frutiger Aero « verre liquide » ultra-convaincant, publiable dès aujourd'hui et fluide à 60 FPS sur mobile `800×360`**, **à condition de ruser intelligemment** avec les forces réelles du moteur (`SurfaceAppearance` PBR verni + faux reflets peints, `UIShadow` 2026 avec `Inset` et `ShowBehindParent`, `UIGradient`, `UIStroke`, PNG 9-slice RGBA, `ParticleEmitter` flipbooks `#FFFFFF`) au lieu de forcer du vrai verre réfractif (`Enum.Material.Glass`) ou du flou bricolé.

### Matrice de Vérification Technique (État Moteur Roblox — Décembre 2026)

| Fonctionnalité / Approche | Statut vérifié | Publiable en jeu live ? | Notes techniques & sources |
| :--- | :---: | :---: | :--- |
| **`UIShadow`** (`Inset`, `ShowBehindParent` / Knockout, `Mode = Text`, `UIGradient`) | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** | Sorti en *Full Release* mi-2026 puis enrichi en oct.–nov. 2026 (*Upgraded UIShadow Capabilities*). Permet ombres externes sans salir la transparence (`ShowBehindParent = false`), reflets biseautés internes (`Inset = true`) et ombres sur texte. [Doc `UIShadow`](https://create.roblox.com/docs/reference/engine/classes/UIShadow) |
| **`UIGradient`, `UIStroke`, `UICorner`, `ImageLabel` 9-slice, `TweenService`** | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** | Socle natif ultra-rapide sur mobile. `UIStroke` accepte un `UIGradient` enfant (bordure spéculaire brillante en haut / turquoise en bas). [Doc UI](https://create.roblox.com/docs/ui) |
| **`SurfaceAppearance`** (`Opaque` / `Transparency`, `ColorMap`, `RoughnessMap`, `NormalMap`, `MetalnessMap`) | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** | **Piège majeur :** écrase complètement `Material` et `MaterialVariant` sur un `MeshPart` ; maps non modifiables à l'exécution (il faut swapper l'instance ou utiliser une variante pré-exportée) ; plafond moteur ~100 sets PBR uniques actifs. [Doc `SurfaceAppearance`](https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance) |
| **`MaterialVariant`** (`MaterialService`) | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** | Idéal pour décors/sols/props sans `SurfaceAppearance` (déjà câblé pour `BG_FrutigerAero` dans [`VFXAssets.luau`](../../src/shared/VFXAssets.luau)), **mais inefficace sur nos personnages PBR actuels qui ont déjà un `SurfaceAppearance`**. [Doc `MaterialVariant`](https://create.roblox.com/docs/reference/engine/classes/MaterialVariant) |
| **`ParticleEmitter` (Flipbooks 4×4), `Beam`, `Trail`** | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** | Déjà en production dans [`VFXManager.luau`](../../src/client/modules/VFXManager.luau) (`SparkleBubble`, `IceShatter`, `ShockRing`, `EnergyRibbon`). **Non rendus dans `ViewportFrame`.** [Doc `ParticleEmitter`](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter) |
| **`CanvasGroup`** | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** *(avec réserves)* | Utile pour un fondu groupé propre, **mais** alloue un buffer hors-écran (RAM GPU), capé à `1024×1024` (flou sur grands écrans) dès que `GroupTransparency > 0` ou qu'un `UIGradient` est appliqué. [Doc `CanvasGroup`](https://create.roblox.com/docs/reference/engine/classes/CanvasGroup) |
| **`ViewportFrame`** (+ `Sky` cubemap enfant) | 🟢 **Confirmé officiel Roblox** | ✅ **OUI** *(limité)* | Pas d'ombres, pas de particules, `Glass` au niveau minimal. **Astuce officielle :** placer un enfant `Sky` dans le `ViewportFrame` réactive `EnvironmentSpecularScale` et donne des reflets glossy sur `SurfaceAppearance` ! [Doc `ViewportFrame`](https://create.roblox.com/docs/reference/engine/classes/ViewportFrame) |
| **`Enum.Material.Glass`** | 🟢 **Confirmé officiel Roblox** | ⚠️ **OUI mais piégeux** | **Fait disparaître** tous les `ParticleEmitter`, `BillboardGui`, `Beam`/`Trail` et objets semi-transparents situés derrière lui. Réfraction absente/dégradée sur mobile basse qualité et dans `ViewportFrame`. [Doc Matériaux](https://create.roblox.com/docs/parts/materials) |
| **`UIBlur`** (flou d'arrière-plan natif `ScreenGui`) | 🟡 **Beta Studio seulement** | ❌ **NON (pas encore)** | Annoncé en **Studio Beta le 9 décembre 2026**. Propriétés : `Color`, `Enabled`, `Strength` (`Light`/`Medium`/`Heavy`), `Transparency`. Cap moteur : **10 blurs actifs max**, surface cumulée **<= 1.5× l'écran**. Uniquement dans `ScreenGui` (pas `SurfaceGui`/`BillboardGui`). **Interdit en jeu publié tant que non passé en Full Release.** [Doc `UIBlur`](https://create.roblox.com/docs/reference/engine/classes/UIBlur) |
| **`EditableImage` temps réel pour UI Blur / Réfraction** | 🟢 API officielle / 🟠 **Workaround risqué** | ⚠️ **Très contraint** | Exige compte propriétaire **vérifié ID 13+** + activation *Allow Mesh/Image APIs*. **Ne peut pas lire le framebuffer 3D du monde** (ne floute que des images déjà connues), limité à **1 seule mise à jour d'affichage par frame**, et retourne `nil` dès que le budget RAM mobile est plein. [Doc `EditableImage`](https://create.roblox.com/docs/reference/engine/classes/EditableImage) |
| **Hack 3D « `Glass` Part collé devant la caméra + `DepthOfField` »** (`Acrylic`, `Objectual UI Blur`, `Liquid Glass Handler`) | 🟠 **Workaround communautaire** | ⚠️ **Déconseillé / obsolète** | Casse sur mobile basse qualité graphique (`< 8`), efface particules & `BillboardGui` derrière les menus, détourne le `Lighting.DepthOfField` global, dérive visuelle au mouvement caméra, et déjà reconnu comme obsolète face à l'arrivée de `UIBlur`. |
| **Vrais shaders GPU personnalisés (GLSL/HLSL, réfraction chromatique temps réel sur personnages ou UI 3D)** | 🔴 **Impossible dans Roblox** | ❌ **NON** | Roblox n'expose aucun shader custom ni accès au framebuffer écran. Toute promesse « vrai Apple Liquid Glass en temps réel sur mobile Roblox » relève de la **rumeur ou d'un hack lourd non viable**. |

---

## 2. Comparatif Détaillé — Personnages 3D (Plantes 6 Organes & Zombies `Mesh_Body` Continu)

### Rappel des contraintes spécifiques de Brainrot Garden
1. **Plantes modulaires (`21` espèces, `46 656+` hybrides) :** `6` `MeshPart`s séparés (`Organ_Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) reliés par `Motor6D`, qui doivent rester lisibles même quand un joueur mélange 1 organe *Frutiger Aero* avec 5 organes *mat-velouté* dans le Labo 3D (`OrganViewportPreview`).
2. **Zombies (`25` espèces) :** `Mesh_Body` continu riggé sur une **Armature `17` os** (Skinned Mesh) + équipements séparables.
3. **Flash d'impact combat (`VFXManager.luau`) :** flash `0.075 s` via `SurfaceAppearance.Color:Lerp(tint, 0.62)` (`0 Highlight` pour rester sous la limite globale `<= 5 Highlights`).
4. **Mobile `800×360` & 20 parcelles (`120` plantes + `80` zombies) :** `60 FPS` obligatoire, `0` particule cachée.

### Tableau Comparatif des 7 Approches Personnages

| Approche | Rendu Frutiger Aero | Compatibilité Hybrides 6 Organes | Compatibilité Zombies Skinned 17 os | Risques & Limites Moteur (Mobile, Tri, Particules) | Verdict |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **1. `Enum.Material.Glass`** | Reflets Fresnel + teinte brillante (PC haut niveau seulement) | ❌ Mauvais : perd les textures peintes (visages, yeux, dents) sauf si remplacé par du verre uniforme | ❌ Mauvais : écrase les détails sculptés peints + bugs de réfraction | **Bloquant :** rend **invisibles** les `ParticleEmitter`, projectiles transparents, flaques acides et chiffres de dégâts `BillboardGui` derrière le perso ; réfraction cassée sur mobile bas de gamme et dans `ViewportFrame`. | ❌ **À bannir sur les corps** |
| **2. `SmoothPlastic` transparent glossy (`Transparency 0.25–0.5`)** | Gelée/bonbon translucide simple | ⚠️ Moyen : chaque organe se superpose avec glitches de profondeur aux jonctions | ❌ Mauvais : **tri de transparence au pivot d'objet** (bras arrière qui passe devant le torse) + risques de *frustum culling* erratique sur Skinned Mesh transparent + **overdraw mobile élevé**. | Perd tout le travail de peinture GW2 Rich Painted V2 ; silhouette peu lisible sur fond d'herbe verte. | ⚠️ **Uniquement pour micro-accessoires (bulles/visières)** |
| **3. `SurfaceAppearance` PBR (`AlphaMode.Opaque` + `RoughnessMap` vernie `0.10–0.22` + `NormalMap` gouttelettes)** | **Très bon** : aspect céramique/verre laqué brillant + micro-gouttelettes qui captent le soleil, tout en gardant visages/yeux ultra-nets | ✅ **Excellent** : fonctionne organe par organe ; compatible `SurfaceAppearance.Color` flash impact ; `0` glitch aux raccords | ✅ **Excellent** : zéro bug de tri sur `Mesh_Body` continu, zéro overdraw supplémentaire, `100 %` compatible `Bone.Transform` | Ne fait pas de « vraie transparence traversante » tout seul ; il faut **peindre la profondeur interne** (approche 6) et ajouter 1–3 micro-accessoires/bulles (approche 7). Attention au cap ~100 sets `SurfaceAppearance` uniques en scène. | ✅ **SOCLE OBLIGATOIRE** |
| **4. `SurfaceAppearance` (`AlphaMode.Transparency`)** | Transparence partielle locale (ex. feuilles/nageoires vitrées) | ⚠️ Risqué : tri grossier au pivot entre organes, artefacts de bordure sur semi-transparence douce | ❌ Risqué : mêmes bugs de tri et overdraw GPU sur Skinned Mesh | Sur `MeshPart.Transparency = 0`, les zones opaques gardent le depth-test, mais les dégradés semi-transparents créent du banding et du tri instable. | ⚠️ **Éviter sur les corps** *(OK seulement sur 1 pétale/aile isolée)* |
| **5. Coque transparente séparée (*double shell* / coquille enveloppante)** | Effet « enrobé de verre/eau » séduisant sur rendu fixe | ❌ **Très risqué** : multiplie les `MeshPart`s par 2 (`12` au lieu de `6`), z-fighting sur les déformations et raccords hybrides, double draw call + overdraw ×2 | ❌ **Catastrophique** : une 2e peau skinner transparente autour de `Mesh_Body` double les calculs de skinning, provoque des artefacts de tri permanents en mouvement et tue le fill-rate mobile. | Sur `120` plantes + `80` zombies, ajouterait `200` meshes transparents plein écran = chute FPS assurée sur Android entrée de gamme. | ❌ **À éviter absolument** |
| **6. Textures Nano Banana 3 « Faux Verre Liquide Peint » (caustiques, reflets spéculaires aqua, bulles internes peintes dans l'albedo)** | **Exceptionnel en style cartoon premium** : donne immédiatement l'illusion de profondeur aqueuse, de bulles piégées et de lumière turquoise **à tous les niveaux graphiques mobile (1 à 10) et dans `ViewportFrame` !** | ✅ **Parfait** : s'intègre directement dans le pipeline existant `archive/v6_production_kits/` (`tex_recipe_frutiger_aero.json`) | ✅ **Parfait** : `0` surcoût GPU, `0` overdraw, `0` glitch de tri, `100 %` lisible à `800×360` | Les reflets peints sont statiques (ne tournent pas avec la caméra), donc il faut **les combiner avec la `RoughnessMap` vernie (0.12–0.20)** qui apporte le vrai reflet spéculaire dynamique du soleil Roblox ! | ✅ **MEILLEUR LEVIER VISUEL** |
| **7. Bulles/gouttelettes VFX + Micro-accessoires 3D légers** | Donne la **vie** et la **vraie translucidité localisée** : 2–3 petites gouttes/bulles 3D (`< 120` tris, `SmoothPlastic` `Transparency = 0.35`, `Reflectance = 0.35`) + flipbook `SparkleBubble` + anneaux aquatiques sur actions | ✅ **Excellent** : 1 `Attachment` sur `Core` ou `Hat`, n'interfère pas avec `PlantAssembler` ni `Motor6D` | ✅ **Excellent** : même mécanisme déjà éprouvé que `AssetRegistry.ApplyZombieMutationVisuals` (soudé proprement sur `RootPart` ou `Bone`, `CanQuery = false`) | Couper l'émetteur ambiant en mode `Léger` et `> 90` studs (déjà géré par `VFXConfig.QUALITY_PRESETS.Leger.allowAmbientCategoryParticles = false`). Ne jamais bloquer la silhouette ni cacher le visage. | ✅ **COMPLÉMENT INDISPENSABLE** |

> [!TIP]
> **Règle d'or Personnages (la combinaison gagnante) :**  
> **Corps 100 % Opaque PBR (`AlphaMode.Opaque`)** + **Tuiles peintes Nano Banana 3 à faux reflets/caustiques/bulles internes** (`tex_recipe_frutiger_aero.json`) + **`RoughnessMap` sélective** (`0.10–0.20` sur coque/feuilles vernies, `0.65–0.80` sur yeux/bouche/dents pour garder le visage lisible) + **`NormalMap` gouttelettes fines** + **1 à 3 micro-gouttes/bulles 3D légères en `SmoothPlastic` translucide (jamais `Glass`)** + **VFX `SparkleBubble` (coupé en `Léger`)**.

---

## 3. Comparatif Détaillé — UI / HUD / Cartes / Boutique / Labo / Récompenses

### Rappel des contraintes UI de Brainrot Garden
- **Mobile `800×360` (`ScreenGui ~705×280`) :** zéro coupure, cibles tactiles `>= 44 px` (HUD) / `>= 26 px` (en-tête Labo), respect strict des *safe areas* (`ScreenInsets = CoreUISafeInsets`).
- **Direction UI existante :** zéro grand fond blanc `#FFFFFF` éblouissant, contraste élevé, habillage **100 % débranchable** via [`UIThemeAssets.luau`](../../src/shared/UIThemeAssets.luau) + [`UISkinHelper.luau`](../../src/client/modules/UISkinHelper.luau) (`USE_SKIN_ASSETS` / futur sélecteur de thème `UI_THEME_ID = "GW2" | "FrutigerAero"`).

### Tableau Comparatif des 10 Outils UI Roblox

| Technique UI | Statut Live | Apport « Liquid Glass » Frutiger Aero | Coût Perf Mobile `800×360` | Limites & Pièges (Lisibilité, Safe Areas, Tactile) | Recommandation |
| :--- | :---: | :--- | :---: | :--- | :---: |
| **`UIBlur` natif** | ❌ Studio Beta *(09/12/2026)* | Vrai flou de l'arrière-plan 3D + UI derrière un panneau (`Light`/`Medium`/`Heavy` + tint `Color`) | Moyen (optimisé moteur, cap **10 blurs** / **1.5× surface écran**) | **Non publiable aujourd'hui.** Ne fonctionne pas en `SurfaceGui`/`BillboardGui`. Trop de blurs = les plus bas disparaissent sans prévenir. | ⏳ **Préparer le hook, activer uniquement après Full Release** |
| **Fallback sans `UIBlur`** (Fond teinté sombre-aqua translucide + reflet + double bordure) | ✅ Publiable | Très convaincant si le fond reste **lagon profond `#0D3447`–`#144B63`** (`Transparency 0.14–0.24`), pas trop transparent ! | **Quasi nul** | Si `BackgroundTransparency > 0.35`, le jardin vert lumineux derrière rend le texte blanc illisible sur mobile. | ✅ **Base obligatoire dès maintenant** |
| **`BackgroundTransparency`** | ✅ Publiable | Laisse deviner les couleurs et mouvements du jardin derrière le verre | **Nul** | Garder `0.12–0.22` sur panneaux de texte (Boutique/Labo/Quêtes), `0.22–0.32` max sur badges HUD compacts. Jamais `> 0.40` sous du petit texte. | ✅ **Oui, borné strictement** |
| **`UIGradient`** (sur fond + sur `UIStroke` + sur reflet) | ✅ Publiable | Crée la profondeur aquatique (bleu-cyan clair en haut → vert-lagon profond en bas) + **bordure spéculaire** (blanc lumineux en haut-gauche → turquoise en bas-droite) | **Très faible** | Éviter d'animer `Offset`/`Rotation` sur 40 cartes en même temps à 60 FPS ; réserver l'animation de reflet balayant aux cartes rares / bouton principal. | ✅ **Indispensable** |
| **`UIStroke`** (avec `UIGradient` enfant) | ✅ Publiable | Simule l'épaisseur du bord en verre réfractant la lumière (« rim light ») | **Très faible** | `Thickness = 1.5–2.5 px` max sur mobile `800×360` pour ne pas grignoter la zone tactile ni coller au texte. | ✅ **Indispensable** |
| **`UICorner`** (dont coins individuels 2026) | ✅ Publiable | Formes pilules organiques et galets d'eau doux caractéristiques du Frutiger Aero (`CornerRadius` `10–18 px` sur cartes, `1` sur pilules) | **Très faible** | Cohérent avec le `SliceCenter` des assets 9-slice. | ✅ **Indispensable** |
| **`UIShadow` natif (2026)** | ✅ Publiable | **Game changer 2026 :** 1) ombre portée externe avec **`ShowBehindParent = false`** (ne ternit pas le panneau translucide !) ; 2) reflet/profondeur interne avec **`Inset = true`** ; 3) lisibilité texte avec **`Mode = Enum.ApplyShadowMode.Text`**. | **Faible à modéré** | Ne pas empiler 4 `UIShadow` sur chaque petit slot de liste : réserver à 1–2 `UIShadow` par panneau principal / bouton CTA + `Mode = Text` sur les titres/prix critiques. | ✅ **Indispensable (atout 2026 !)** |
| **`CanvasGroup`** | ✅ Publiable | Permet des fondus globaux propres (ouverture modale) ou un masquage propre aux coins arrondis | ⚠️ **Élevé (RAM GPU)** | Cap `1024×1024` (flou sur grands écrans), lourd sur téléphones 2–3 Go RAM si laissé en permanence sur plusieurs panneaux. | ⚠️ **Usage ponctuel uniquement** *(jamais permanent sur tout le HUD)* |
| **`ImageLabel` 9-slice + calques bulles/reflets Nano Banana 3** | ✅ Publiable | Apporte ce que le vectoriel pur ne sait pas faire : **arche glossy organique**, **micro-gouttelettes réalistes aux coins**, **reflets prismatiques subtils**, **feuilles/bulles d'eau** | **Très faible** (textures 256–512 px partagées) | **Règle anti-bruit :** confiner bulles/feuilles dans les **15 % périphériques** (coins/en-tête), **0 bulle derrière les chiffres ou descriptions**, et texte toujours au-dessus (`ZIndex` supérieur). | ✅ **Indispensable (déjà natif dans `UISkinHelper`)** |
| **Animations `TweenService` gelée/liquide** | ✅ Publiable | Effet « bouton en goutte d'eau élastique » au survol/clic (`UIScale` `1.0 → 0.94 → 1.05 → 1.0` en `0.14 s`, `Back.Out`) + reflet balayant discret | **Très faible** | **Respect strict de la Charte Juice :** pulse badge HUD **`<= 1.26×`**, durée courte `<= 0.18 s`, aucune animation qui déplace la hitbox tactile pendant un tap mobile, et réduction automatique en mode `Léger`. | ✅ **Oui, sobre et borné** |

---

## 4. Librairies, Projets Similaires & Ressources Publiques Analysés

Voici 8 ressources publiques réelles (GitHub & DevForum) examinées pour savoir ce qu'on peut en apprendre **sans jamais copier aveuglément** ni introduire de dépendance fragile :

| # | Nom & Lien | Ce que ça fait | Licence | Maintenance (fin 2026) | Compatibilité Roblox / Luau | Risques | Ce qu'on en retient pour Brainrot Garden |
| :---: | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| **1** | **[alexkkork/liquid-glass-luau](https://github.com/alexkkork/liquid-glass-luau)** | Librairie UI *Liquid Glass* en 2 profils : **Basic** (couches glossy + ressorts élastiques + bordures réfléchissantes) et **Pro** (simulation de réfraction de bord et aberration chromatique RGB). | **MIT** | Récent (vague 2025–2026, maintenance solo) | Luau client | Le mode *Pro* multiplie les calques/effets et cible surtout le showcase desktop ; pas pensé pour un jeu mobile `800×360` à 20 parcelles. | **Très bonne idée d'architecture :** séparer un mode **Léger/Basic** (pur dégradé + bordure spéculaire + ressort) d'un mode enrichi, et soigner la physique ressort (`spring`/`Back.Out`) sur les interactions. |
| **2** | **[boatbeaker/GlassmorphicUI](https://github.com/boatbeaker/GlassmorphicUI)** | Utilitaire qui applique un effet glassmorphism / échantillonnage d'arrière-plan à des `GuiObject` existants via tags (`CollectionService`) ou `GlassmorphicUI.new()`. | **MPL-2.0** | Récent (2025–2026) | Luau client | Licence **MPL-2.0** (copyleft au niveau fichier si modifié) ; coût du rafraîchissement d'arrière-plan sur mobile non garanti sous forte charge. | **Excellente ergonomie API :** appliquer un habillage verre de façon **non-destructive par décorateur/tag**, ce qui correspond exactement à notre [`UISkinHelper.luau`](../../src/client/modules/UISkinHelper.luau) existant ! |
| **3** | **[R3CCA61611/Velvet-Glass-UI](https://github.com/R3CCA61611/Velvet-Glass-UI)** | Framework UI sombre « verre velouté » pensé pour PC & mobile (tons profonds + reflets doux pour préserver le contraste). | **MIT** | Récent (2025–2026, projet communautaire) | Luau client | Direction trop sombre/charbon pour Frutiger Aero ; framework complet inutile (ferait doublon avec nos modules UI). | **Leçon cruciale de lisibilité :** un fond **sombre-teinté translucide** (dans notre cas bleu-lagon profond) + reflets lumineux sur les bords bat toujours un verre blanc laiteux sur mobile. |
| **4** | **[i3wF/GlassUILibrary](https://github.com/i3wF/GlassUILibrary)** | Librairie de fenêtres dark liquid glass (fenêtres déplaçables, navigation coulissante, scaling réactif). | **MIT** | Récent (2025–2026) | Luau client | Orientée menus utilitaires/hubs génériques (inclut des features hors-sujet type « stealth mode »). | Confirme l'importance de la superposition propre : fond semi-transparent + liseré lumineux fin + transitions coulissantes fluides. |
| **5** | **[dawid-scripts/Fluent](https://github.com/dawid-scripts/Fluent)** *(via `7kayoh/Acrylic`)* | Célèbre librairie UI Luau utilisant le hack **Acrylic** (`Part` `Glass` devant la caméra + `Lighting.DepthOfField`). | **MIT** | Mature / peu évolué depuis l'annonce `UIBlur` | Luau client | **Risque majeur :** dépend du niveau graphique >= 8, casse `DepthOfField`, masque les particules du monde derrière l'UI, inadapté à un Tower Defense mobile. | **Surtout ce qu'il ne faut PAS importer :** ne jamais adopter le hack `Glass + DepthOfField` en production. |
| **6** | **DevForum — *Objectual UI Blur* (Tavikron) & *Liquid Glass - UI Blur Is A Thing Of The Past*** ([DevForum](https://devforum.roblox.com)) | Modules communautaires utilisant des meshes 3D à normales déformées / coins arrondis devant la caméra pour simuler flou et réfraction. | Variable (ressources DevForum) | 2025–fév. 2026 (déclarés obsolètes par la communauté fin 2026) | Luau client | Coût caméra/3D, glitches au clipping ou zoom, réfraction absente en qualité basse mobile, maintenance incertaine. | Confirme que tout hack 3D devant la caméra est une impasse à court terme maintenant que `UIBlur` officiel existe en Studio Beta. |
| **7** | **DevForum — *Liquid Glass & UI Blur with Editable Images*** ([DevForum](https://devforum.roblox.com)) | Démos de réfraction/flou pixel par pixel via `EditableImage` + cache/atlas downscalé. | Démos / snippets | 2025–2026 | Luau + `AssetService` | Ne capture pas le monde 3D en direct, limite **1 update/frame**, quota RAM mobile strict (`nil`), vérification d'identité 13+ requise en jeu publié. | **À retenir uniquement en labo :** si on faisait un fond animé 2D pré-calculé dans un menu fermé, on pourrait l'étudier, mais pour du HUD/Boutique mobile en jeu live c'est trop fragile. |
| **8** | **Docs officielles Roblox — `UIBlur` (Studio Beta, 9 déc. 2026) & `UIShadow` (Full Release, nov. 2026)** ([UIBlur](https://create.roblox.com/docs/reference/engine/classes/UIBlur) • [UIShadow](https://create.roblox.com/docs/reference/engine/classes/UIShadow)) | Primitives natives du moteur Roblox pour le flou d'arrière-plan (`UIBlur`) et les ombres/biseaux internes/knockout (`UIShadow`). | Natif moteur Roblox | **Officiel & actif (déc. 2026)** | 100 % natif Luau | `UIBlur` pas encore publiable (Studio Beta) ; cap 10 blurs / 1.5× écran. | **Notre vraie référence technique :** utiliser `UIShadow` 2026 dès aujourd'hui et architecturer un interrupteur propre pour `UIBlur` dès sa sortie en Full Release. |

> [!NOTE]
> **Décision librairies :** N'importer **aucune** de ces librairies externes en dépendance brute dans *Brainrot Garden*. Notre architecture [`UIThemeAssets.luau`](../../src/shared/UIThemeAssets.luau) + [`UISkinHelper.luau`](../../src/client/modules/UISkinHelper.luau) + [`Trove.luau`](../../src/shared/Trove.luau) est déjà plus propre, plus légère et 100 % alignée sur notre mobile `800×360` et Selene strict. On reprend uniquement leurs **bonnes idées de design technique**.

---

## 5. Architecture Proposée (Non-Destructive & 100 % Réversible)

```mermaid
flowchart LR
    A["Interrupteur Maitre\nTheme = GW2 | FrutigerAero"] --> B["UI / HUD / Cartes\nUISkinHelper + UIThemeAssets"]
    A --> C["Personnages Variantes\narchive/v6_production_kits\ntex_recipe_frutiger_aero.json"]
    A --> D["VFX Aquatiques\nVFXConfig + VFXManager"]

    B --> B1["Recette 1 (Live)\nFond Lagon Translucide +\nUIGradient + UIStroke +\nUIShadow (Inset & Knockout) +\nPNG 9-slice Nano Banana 3"]
    B -. "Des que Full Release" .-> B2["Recette 2 (Futur)\n+ UIBlur natif (<= 3 actifs)\nStrength Light/Medium"]

    C --> C1["Corps Opaque PBR\nAlphaMode.Opaque\nRoughness 0.12-0.20 vernie\nFaux reflets & bulles peints"]
    C --> C2["1-3 Micro-gouttes 3D\nSmoothPlastic Transp 0.35\n(ZERO Material Glass)"]

    D --> D1["Flipbooks #FFFFFF\nSparkleBubble + WaterDrop +\nLiquidRing (culling 90 st)"]
```

---

## 6. Les 3 Recettes Complètes

### 🟢 Recette 1 — Sûre & Publiable Maintenant (« Aqua-Gel Verni + Verre UI Natif 2026 »)

> **Objectif :** Livrer un vrai ressenti **Frutiger Aero verre liquide** (frais, aquatique, lumineux, bulles, reflets glossy, vert nature + turquoise) **100 % publiable aujourd'hui**, sans aucune beta ni hack, à **60 FPS sur mobile `800×360`**.

- **Rendu attendu :**
  - **Personnages (Variante Frutiger Aero) :** silhouettes 100 % identiques aux modèles GW2 validés, mais habillées d'une **peau vernie aqua/émeraude/turquoise** aux reflets lumineux peints dans la texture (caustiques d'eau, bulles internes, dégradés verts saturés → cyan clair) + **vernis PBR brillant** (`Roughness 0.12–0.20` sur les zones gel/verre, `0.65–0.80` sur les yeux/dents pour la lisibilité) + **micro-relief de gouttelettes** dans la `NormalMap` + **1 à 3 petites bulles/gouttelettes 3D** en `SmoothPlastic` translucide (`Transparency = 0.38`, `Reflectance = 0.35`) qui gravitent doucement ou ornent la coiffe/base. Dans `OrganViewportPreview` (Labo 3D), ajout d'un `Sky` Frutiger Aero léger dans le `ViewportFrame` pour allumer les reflets PBR.
  - **UI / Cartes / Boutique / Labo / Récompenses :** panneaux bleu-lagon profond translucides (`#0F384C`, `BackgroundTransparency = 0.18`), **double `UIShadow` natif 2026** (ombre douce externe `ShowBehindParent = false` + reflet biseauté interne `Inset = true` cyan-blanc), **`UIStroke` avec `UIGradient`** (liseré lumineux en haut / turquoise en bas), **arche glossy supérieure + micro-bulles aux coins en PNG 9-slice RGBA**, texte blanc net avec `UIShadow (Mode = Text)`, boutons tactiles vert-émeraude/aqua avec ressort `UIScale` gelée (`0.14 s`, `Back.Out`).
  - **VFX associés :** bulles nacrées (`SparkleBubble` teinté aqua `#6EF2FF` / vert nature `#5CF28B`), gouttelettes projetées à l'impact, anneaux liquides fins sur capacités spéciales / récoltes / évolutions (jamais sur tir normal `"H"` conformément à la Charte Juice).
- **Étapes de création :**
  1. Générer les tuiles et calques **Nano Banana 3** (voir liste ci-dessous).
  2. Cloner `tex_recipe.json` d'1 plante pilote + 1 zombie pilote depuis `archive/v6_production_kits/` en `tex_recipe_frutiger_aero.json` (albedo aqua/caustiques + `roughness_map` vernie + `normal_map` gouttelettes) et exporter un `.glb` variante sans toucher au modèle de base.
  3. Créer le pack UI 9-slice Frutiger Aero (`Panel_FA_Glass`, `Slot_FA_Glass`, `Slot_FA_Active`, `Btn_FA_Green`, `Btn_FA_Aqua`, `GlossOverlay_FA`, `CornerBubbles_FA`) et le brancher en thème optionnel dans un registre dédié.
  4. Ajouter 1–2 flipbooks aquatiques (`WaterDroplets`, `PrismaticRing`) en `#FFFFFF` tintable + preset `FrutigerAero` enrichi dans `VFXConfig`.
  5. Tester en **copie isolée** (Desktop + Mobile `800×360` `Élevé` et `Léger`).
- **Fichiers / modules concernés (si intégration future validée) :**
  - *UI :* [`UIThemeAssets.luau`](../../src/shared/UIThemeAssets.luau) (ajout table `THEMES.FrutigerAero` + `ACTIVE_THEME`), [`UISkinHelper.luau`](../../src/client/modules/UISkinHelper.luau) (support `UIShadow` `Inset`/`ShowBehindParent` + `UIStroke` dégradé + micro-tween gelée), [`SettingsUI.luau`](../../src/client/modules/SettingsUI.luau) (sélecteur de thème UI optionnel).
  - *Personnages :* `archive/v6_production_kits/<lot>/<Perso>/tex_recipe_frutiger_aero.json`, [`AssetRegistry.luau`](../../src/shared/AssetRegistry.luau) (attachement optionnel des micro-bulles 3D de variante `FrutigerAero`), [`OrganViewportPreview.luau`](../../src/client/modules/OrganViewportPreview.luau) (enfant `Sky` optionnel pour reflets PBR dans le Labo 3D).
  - *VFX :* [`VFXAssets.luau`](../../src/shared/VFXAssets.luau), [`VFXConfig.luau`](../../src/shared/VFXConfig.luau), [`VFXManager.luau`](../../src/client/modules/VFXManager.luau).
- **Assets Nano Banana 3 nécessaires :**
  - **Pour personnages (4 tuiles seamless 512–1024 px) :** `tile_fa_aqua_gel.png` (verre liquide turquoise + bulles internes peintes), `tile_fa_nature_gloss.png` (vert nature saturé verni + reflets eau), `tile_fa_caustic_pearl.png` (caustiques prismatiques douces), `tile_fa_droplets_height.png` (carte de hauteur gouttelettes pour `NormalMap` Sobel).
  - **Pour UI (6 PNG RGBA transparents, vierges de texte) :** `Panel_FA_Glass` (9-slice 256×256, bordure aqua lumineuse + reflet courbe doux), `Slot_FA_Glass` (9-slice 256×256), `Btn_FA_EmeraldGlass` & `Btn_FA_AquaGlass` (9-slice 256×128, gelée verte/turquoise glossy), `Overlay_FA_CornerBubbles` (256×256, grappe de 4–5 bulles + 2 mini-feuilles confinées au coin), `Overlay_FA_TopGloss` (512×128, arche spéculaire douce).
  - **Pour VFX (2 flipbooks 4×4 512×512 PNG RGBA blanc pur `#FFFFFF` tintable, produits en Blender/Cycles) :** `WaterDroplets` (éclaboussure de gouttes nettes) et `LiquidRing` (anneau ondulant aquatique).
- **Budgets Mobile `800×360` :**
  - **Mode `Élevé` :** `0` `UIBlur`, `0` `CanvasGroup` permanent, `<= 2` `UIShadow` par panneau majeur, `<= 3` micro-gouttes 3D par perso variante (`<= 120` tris total/perso), `<= 4` particules bulles/burst (`MAX_CONCURRENT_VFX = 120`), `0` `Highlight` supplémentaire, `60 FPS` stable.
  - **Mode `Léger` :** désactivation des `UIShadow` internes (`Inset`) sur les petits boutons, coupure des bulles ambiantes sur personnages (`allowAmbientCategoryParticles = false`), `×0.48` particules, coupure des tweens gelée continus, maintien des textures vernies et bordures `UIStroke` (coût nul).
- **Risques :**
  - *Lisibilité :* si le bleu-aqua est trop clair ou trop transparent (`> 0.25`), le texte blanc perd du contraste → **parade :** fond lagon sombre `#0F384C`–`#164C63` + `UIShadow (Mode = Text)`.
  - *Plastique cheap :* si `Roughness` est uniforme partout (`0.10` y compris sur le visage), le personnage perd son charme cartoon → **parade :** garder yeux/bouche/dents en `0.60–0.75` et réserver `0.12–0.20` au corps/feuilles/gelée.
  - *Cap `SurfaceAppearance` :* ne pas créer 56 variantes simultanées chargées sur une même parcelle ; limiter aux variantes équipées/actuelles.
- **Test minimal en copie isolée :**
  - Dossier dédié et 100 % isolé : `scratch/proto_frutiger_aero/` (et dans Studio, un `Folder` temporaire `Workspace.__ProtoFrutigerAero` + `ScreenGui` isolé, jamais sauvegardé dans `Jardin1212`).
  - Tester **1 plante** (ex. `PistoSigma` ou `LotusCristal`) + **1 hybride 6 organes** (3 organes GW2 mats + 3 organes Frutiger Aero) + **1 zombie** (`ZombieBasique` `Mesh_Body`) + **1 maquette carte Boutique + 1 mini-HUD** en plein jour et en résolution simulée **`800×360` (`Élevé` et `Léger`)**.
- **Comment supprimer proprement si Victoria n'aime pas :**
  - Pendant le prototype isolé : supprimer le dossier `scratch/proto_frutiger_aero/` et fermer la copie Studio sans sauvegarder (**zéro trace**).
  - Après intégration éventuelle : passer `UIThemeAssets.ACTIVE_THEME = "GW2"` (retour instantané en 1 ligne), supprimer la table `THEMES.FrutigerAero`, les `tex_recipe_frutiger_aero.json` et les 2 flipbooks ajoutés. Aucune logique gameplay ni aucun modèle de base n'est touché.

---

### 🟡 Recette 2 — Premium Futur (« Recette 1 + `UIBlur` Natif Officiel dès sa Full Release »)

> **Objectif :** Obtenir un **vrai effet verre dépoli / liquide qui floute réellement le jardin 3D derrière l'UI**, proprement et nativement, **dès que Roblox sortira `UIBlur` de la Studio Beta** (annoncée le 9 déc. 2026).

- **Rendu attendu :**
  - **Personnages & VFX :** strictement identiques à la **Recette 1** (`UIBlur` ne s'applique pas aux objets 3D ni aux `BillboardGui`).
  - **UI / Boutique / Labo / Récompenses :** identique à la Recette 1 **+ flou d'arrière-plan réel** derrière le panneau ouvert (`UIBlur`, `Strength = Enum.UIBlurStrength.Medium`, `Color = Color3.fromRGB(165, 240, 255)`, `Transparency = 0.25`) et léger flou (`Strength = Light`) derrière la TopBar HUD. Les couleurs du jardin (vert pelouse, tirs colorés, orbes dorés) se fondent doucement à travers le verre comme sur un vrai système d'exploitation moderne, tout en gardant le texte parfaitement lisible !
- **Étapes de création :**
  1. Construire intégralement la **Recette 1** (qui sert automatiquement de **fallback** en mode `Léger` ou si le cap moteur est atteint).
  2. Ajouter dans `UISkinHelper.luau` une fonction `ApplyGlassBlur(frame, opts)` protégée par un drapeau `UIThemeAssets.ENABLE_NATIVE_UIBLUR` (mis à `false` tant que `UIBlur` est en Studio Beta) et un **compteur global strict (`MAX_ACTIVE_BLURS = 3`)**.
  3. Activer `UIBlur` uniquement sur les grands conteneurs actifs (1 modale ouverte = 1 blur ; TopBar = 1 blur ; carte survolée = 1 blur → **total `<= 3`**, très en dessous du cap moteur de `10` et de `1.5×` surface écran).
  4. En Studio uniquement (tant que Beta), tester visuellement avec *File > Beta Features > UIBlur* sur une copie locale **non sauvegardée et non publiée**.
- **Fichiers / modules concernés (si intégration future) :**
  - Mêmes fichiers que Recette 1 + gestionnaire central de quota `UIBlur` dans [`UISkinHelper.luau`](../../src/client/modules/UISkinHelper.luau) + option `Flou verre (Élevé uniquement)` dans [`SettingsUI.luau`](../../src/client/modules/SettingsUI.luau).
- **Assets Nano Banana 3 nécessaires :**
  - Strictement les mêmes que la Recette 1 (aucun asset supplémentaire requis ; on augmente simplement un peu `BackgroundTransparency` de `0.18` → `0.28` quand `UIBlur` est actif pour laisser respirer le flou).
- **Budgets Mobile `800×360` :**
  - **Mode `Élevé` :** **`<= 3` instances `UIBlur` actives simultanément** (`Strength = Light` sur HUD, `Medium` sur modale ouverte, surface cumulée `< 0.9×` écran — bien sous la limite officielle `10` / `1.5×`).
  - **Mode `Léger` :** **`0` `UIBlur`** (`Enabled = false`), bascule automatique et transparente vers la Recette 1 (fond lagon `Transparency = 0.16`).
- **Risques :**
  - **Calendrier Roblox :** impossible de garantir la date exacte de sortie en Full Release de `UIBlur` (peut prendre quelques semaines à quelques mois après le 9 déc. 2026).
  - **Surcharge si mal géré :** si quelqu'un met un `UIBlur` sur chaque carte d'une grille de 12 objets en Boutique, on dépasse la limite des `10` blurs et les cartes du bas perdent brutalement leur flou → **parade :** un seul `UIBlur` sur le panneau parent, **jamais** sur chaque cellule d'une `ScrollingFrame` !
- **Test minimal en copie isolée :**
  - Sur une copie locale `.rbxl` dans `scratch/proto_frutiger_aero/` avec Beta `UIBlur` activée en Studio : comparer côte à côte `UIBlur OFF` (Recette 1) vs `UIBlur ON` (`Light` / `Medium`) sur Boutique + Labo + HUD en `800×360`.
- **Comment supprimer proprement si Victoria n'aime pas :**
  - Passer `UIThemeAssets.ENABLE_NATIVE_UIBLUR = false` → désactive 100 % des `UIBlur` en 1 seconde et retombe proprement sur la Recette 1 (ou GW2).

---

### 🔴 Recette 3 — Expérimentale Spectaculaire mais Risquée (« Réfraction 3D / `Glass` / `EditableImage` »)

> **Objectif :** Chercher le maximum d'effet « verre liquide optique réel » (distorsion de l'image derrière les cartes, personnages partiellement réfractifs) — **à connaître pour savoir pourquoi ne PAS l'utiliser en jeu mobile publié**, sauf éventuellement pour un **écran titre / vitrine PC isolée**.

- **Rendu attendu :**
  - **Personnages :** micro-parties non-essentielles en `Enum.Material.Glass` (`Transparency = 0.35`, ex. une sphère d'eau flottante ou un casque-bocal isolé) **OU** coque de verre séparée sur un modèle vitrine immobile (ex. statue du Hub).
  - **UI :** simulation de réfraction de bord / distorsion liquide en 2D via `EditableImage` (pixel warping sur un fond d'image statique connu, ex. écran d'accueil ou fond de récompense mythique) **OU** mesh réfractif 3D devant la caméra (`Liquid Glass Handler` / `Objectual UI Blur`) sur PC qualité graphique 8–10.
- **Étapes de création :**
  1. Pour un écran récompense fermé (ex. coffre mythique) : pré-charger 1 image de fond appartenant au créateur (`creatorUserId: 1707725392`), créer 1 `EditableImage` basse résolution (`256×128`), appliquer une onde sinusoïdale/lentille légère sur les bords et l'afficher en arrière-plan du panneau (limité à 1 seul panneau à la fois).
  2. Pour une statue/prop vitrine 3D sans particules derrière : utiliser `Enum.Material.Glass` (`Transparency = 0.35`) uniquement sur une bulle décorative isolée.
- **Fichiers / modules concernés (uniquement si expérimentation isolée) :**
  - Aucun module cœur du jeu ! Un module autonome jetable `LiquidGlassExperimental.luau` strictement désactivé sur mobile et hors Studio.
- **Assets Nano Banana 3 nécessaires :**
  - 1 fond panoramique Frutiger Aero `512×256` (uploadé sous le compte propriétaire pour satisfaire les permissions `EditableImage`) + éventuelle normal map de lentille 2D.
- **Budgets Mobile `800×360` :**
  - **Mode `Élevé` :** déconseillé sur mobile (latence `EditableImage` 1 update/frame + risque `nil` mémoire ; réfraction `Glass` désactivée ou cassée sous Graphics Quality < 8).
  - **Mode `Léger` :** **obligatoirement coupé (`0 %`)**, fallback Recette 1.
- **Risques majeurs (pourquoi cette recette est rouge) :**
  1. **`Material.Glass` efface les particules et `BillboardGui` :** un zombie ou projectile derrière un accessoire `Glass` perd ses chiffres de dégâts, ses éclats et sa traînée.
  2. **Permissions `EditableImage` en jeu live :** exige vérification d'identité 13+ du propriétaire + option *Allow Mesh/Image APIs* activée ; retourne `nil` silencieusement sur les téléphones à faible RAM.
  3. **Inconsistance visuelle PC vs Mobile :** magnifique sur PC niveau 10, cassé ou terne sur un Galaxy A06 (`800×360`) en niveau graphique automatique 2–4.
  4. **Hack `DepthOfField + Glass` devant la caméra :** détruit la lisibilité combat, provoque du lag d'alignement caméra et deviendra 100 % obsolète dès que `UIBlur` sortira de Beta.
- **Test minimal en copie isolée :**
  - Uniquement en démonstration comparative dans `scratch/proto_frutiger_aero/` sur **1 statue vitrine** et **1 carte récompense statique**, jamais en combat réel.
- **Comment supprimer proprement si Victoria n'aime pas :**
  - Supprimer le fichier autonome `LiquidGlassExperimental.luau` et le dossier `scratch/proto_frutiger_aero/`. Aucune dépendance ailleurs.

---

## 7. Avis Franc & Recommandation Finale

### 1. Est-ce vraiment possible ?
**Partiellement au sens physique pur, mais OUI à 90 % sur le ressenti visuel joueur.**  
Si tu cherches une *vraie réfraction optique temps réel type Apple Liquid Glass* sur un personnage animé et sur tout le HUD sur un téléphone Android `800×360`, **Roblox ne sait pas faire ça proprement aujourd'hui** (pas de shaders custom, `Glass` casse les particules et disparaît en bas niveau graphique, `UIBlur` est encore en Studio Beta depuis le 9 décembre 2026).  
En revanche, si tu transposes les **vrais codes visuels du Frutiger Aero** (couleurs aqua/turquoise/vert nature lumineux, vernis glossy, bulles, gouttelettes, reflets courbes, liserés spéculaires, profondeur translucide) avec les **outils natifs 2026**, le résultat peut être **bluffant, 100 % publiable dès maintenant et parfaitement fluide à 60 FPS sur mobile**.

### 2. Meilleure approche pour les personnages (Plantes & Zombies)
**Recette 1 — Corps Opaque PBR Verni + Faux Reflets Nano Banana 3 + 1–3 Micro-gouttes 3D (`SmoothPlastic`, jamais `Glass`) + Bulles VFX.**
- **Pourquoi :** c'est la **seule** approche qui respecte simultanément les hybrides 6 organes, les zombies `Mesh_Body` 17 os sans glitch de tri, le flash d'impact `SurfaceAppearance.Color`, les particules/chiffres de dégâts visibles derrière le personnage, et les 60 FPS sur 20 parcelles.
- **Bonus projet :** ton pipeline `archive/v6_production_kits/` est **déjà conçu** pour produire ces variantes en clonant simplement `tex_recipe.json` → `tex_recipe_frutiger_aero.json` ! Et dans le Labo 3D (`OrganViewportPreview`), ajouter un enfant `Sky` Frutiger Aero allumera immédiatement les reflets brillants sur les organes.

### 3. Meilleure approche pour l'UI (HUD, Cartes, Boutique, Labo, Récompenses)
**Recette 1 aujourd'hui + Hook `UIBlur` (Recette 2) prêt pour la Full Release.**
- Le vrai atout méconnu de fin 2026, ce n'est pas encore `UIBlur` (trop tôt pour publier), c'est **`UIShadow` Full Release** (`ShowBehindParent = false` + `Inset = true` + `Mode = Text`), combiné à un **fond lagon sombre translucide** (`Transparency 0.16–0.22`), un **`UIStroke` à `UIGradient` spéculaire**, et **6 calques PNG 9-slice Nano Banana 3** (arche glossy + micro-bulles aux coins) branchés sur notre `UISkinHelper.luau` déjà débranchable.
- Dès que Roblox basculera `UIBlur` en Full Release, il suffira de passer un booléen à `true` (capé à `<= 3` blurs actifs, coupé en mode `Léger`) pour passer automatiquement au niveau premium.

### 4. Ce qu'il ne faut SURTOUT PAS faire
1. **Ne jamais mettre `Enum.Material.Glass` sur des personnages, des coques ou des vitres devant la pelouse** → fait disparaître les particules, projectiles transparents et chiffres de dégâts `BillboardGui` derrière.
2. **Ne jamais ajouter une 2e peau transparente (*double shell*) sur un zombie skinner ou un hybride 6 organes** → bugs de tri de profondeur, z-fighting, overdraw ×2 sur mobile.
3. **Ne jamais compter sur `MaterialVariant = "BG_FrutigerAero"` pour transformer nos personnages GW2 actuels** → `SurfaceAppearance` écrase `MaterialVariant` sur `MeshPart`.
4. **Ne jamais publier `UIBlur` tant qu'il est en Studio Beta**, ni utiliser le vieux hack `Glass + DepthOfField` devant la caméra, ni mettre `UIBlur` sur chaque carte d'une liste défilante.
5. **Ne jamais faire de grands panneaux UI blanc-aqua très pâles ou trop transparents (`Transparency > 0.35`)** → illisibles sur téléphone `800×360` par-dessus l'herbe verte et les VFX combat.
6. **Ne jamais multiplier les `CanvasGroup` permanents** ni utiliser `EditableImage` temps réel pour du HUD mobile.

### 5. Prochain prototype isolé recommandé (si tu veux tester le rendu)
Avant de toucher à quoi que ce soit dans `Jardin1212` (et sans interrompre la validation humaine du Lot 1 3D en cours), créer un **mini-prototype 100 % isolé et supprimable** dans un dossier dédié `scratch/proto_frutiger_aero/` sur une copie locale :
1. **1 plante pilote** (`LotusCristal` ou `PistoSigma`) + **1 hybride mixte** (3 organes mats GW2 + 3 organes Frutiger Aero) + **1 zombie** (`ZombieBasique`) en Recette 1 (`tex_recipe_frutiger_aero.json` + 2 micro-gouttes 3D + `SparkleBubble`).
2. **1 panneau test UI** (1 carte Boutique + 1 extrait Labo + 1 barre HUD) en **Recette 1 (live)** comparé côte à côte sur captures **`1920×1080` et `800×360` (`Élevé` vs `Léger`)**, avec option de prévisualisation locale Studio de `UIBlur` (Recette 2) uniquement pour juger du potentiel futur.
3. **Revue visuelle avec Victoria :** si elle adore → on garde la recette pour l'étape des variantes/thèmes (après les Lots 2–5 et Bêta) ; si elle n'aime pas → `Remove-Item scratch/proto_frutiger_aero` en 1 seconde, **zéro trace dans le jeu**.

---

## Questions Ouvertes Avant Toute Action Future

> [!IMPORTANT]
> Rien n'a été modifié dans le jeu et rien ne sera lancé sans validation explicite. Avant un éventuel prototype isolé :
> 1. **Cible prioritaire du prototype isolé :** tester d'abord **les personnages (1 plante + 1 zombie)**, **l'UI (1 carte Boutique + 1 mini-HUD)**, ou **les deux côte à côte** ?
> 2. **Rôle exact de la variante UI Frutiger Aero :** thème global débloquable/sélectionnable dans les Paramètres, ou habillage réservé à une catégorie/boutique/événement spécial Frutiger Aero ?
> 3. **Timing par rapport à la roadmap actuelle :** lancer ce mini-prototype isolé maintenant en parallèle, ou attendre d'abord la fin des Lots 3D (Lots 2–5) et le Playtest Bêta ?
