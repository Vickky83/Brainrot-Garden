---
trigger: always_on
description: Règles permanentes 3D Mode Artisan — Brainrot Garden (beauté, fidélité, interdictions strictes, organisation 2 artistes + Juge Beauté séparé)
---

# Règles Permanentes 3D — Brainrot Garden (Mode Artisan)

Ces 9 règles sont **toujours actives** et non négociables pour tout travail 3D sur Brainrot Garden.

1. **Beauté et fidélité avant tout :** un modèle n'est jamais validé s'il ne ressemble pas clairement à son image de référence. Zéro excuse « simplifié pour téléphone » ou « invisible à distance de jeu ».
2. **Acquis intouchable :** les **7 Pilotes** (`RafflesiaToxique`, `PimentTurbo`, `BambouSniper`, `DioneeCroqueuse`, `MaisPopcorn`, `LotusCristal`, `ZombieBasique`) et les **10 plantes du Lot 1** (`v242` / commit `79e3b27`, kits dans `archive/v6_production_kits/pilot/` et `archive/v6_production_kits/lot1/`) sont validés et intacts. Ne jamais les casser ni les écraser sans demande explicite.
3. **Méthode 3D unique (celle des 7 Pilotes) :** volumes fermés et lisses en Blender + textures 2D propres Nano Banana en Mat-Velouté (`GW2 Rich Painted V2`, `Roughness` `0.72` à `0.92`, `ao_strength` doux `0.28`, `cavity_strength` `0.14`, `normal_strength` `2.0`, zéro texture procédurale sale).
4. **Plantes :** `6` organes séparables (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`) formant une belle silhouette complète une fois assemblés, jonctions propres, zéro socle `_CategorySocle`. Double synchro obligatoire dans Roblox Studio (`Assets.Plants` ET `Assets.PlantParts`).
5. **Zombies :** corps continu et naturel (jamais découpé en mannequin), `17` os, dents 100 % verticales vers le haut ou le bas (jamais vers l'avant), seuls les équipements utiles au gameplay sont séparables.
6. **Interdictions absolues (à bloquer automatiquement par script cadenas avant tout rendu) :**
   - **INTERDIT :** fichiers `*_common.py` / `*_builder.py` partagés ou interrupteurs `stylized_b` / `variant` / `CFG` pour faire de faux candidats A et B.
   - **INTERDIT :** `Voxel Remesh`, `Boolean`, `Decimate` et `QuadriFlow` sur les visages et corps organiques.
   - **INTERDIT :** boudins anguleux de 10 côtés ou moins (`segs <= 10`) pour des paupières, lèvres, sourcils, yeux ou doigts.
   - **INTERDIT :** rustines `if retouch` ou `build_retouch.py` sur un modèle raté (si la base est mauvaise, on reconstruit proprement).
   - **INTERDIT :** lancer plus de **2 personnages en même temps**.
   - **INTERDIT :** fusionner le **Juge Beauté** et le **Vérificateur Technique** dans un seul agent.
   - **INTERDIT :** mettre des rendus non vérifiés dans `docs/previews/`, sauvegarder Studio avant le feu vert visuel de Victoria, ou publier le jeu.
7. **Organisation obligatoire :**
   - **2 artistes séparés** écrivant **2 scripts 100 % indépendants** (`CandA` fidèle, `CandB` stylisé).
   - **1 Juge Beauté** qui ne regarde **QUE les images** (zéro lecture de code ni de JSON), avec **4 gros plans obligatoires** (visage, mains, torse, pieds) + **comparaison avec un des 7 Pilotes**, et **pouvoir de veto total**.
   - **1 Vérificateur Technique séparé**.
8. **En cas de crash ou remplacement d'un chef d'équipe :** le nouveau chef **DOIT** relire ces règles et ouvrir les images des **7 Pilotes** avant de lancer quoi que ce soit.
9. **Langage avec Victoria :** français simple (niveau étudiante de 22 ans en DAEU A, pas développeuse), phrases courtes, exemples concrets, zéro jargon sans explication, honnêteté totale sur ce qui est beau et ce qui est raté.
