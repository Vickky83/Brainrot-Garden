# 🛠️ Méthode Complète des Agents 3D — Mode Artisan (Brainrot Garden)

> **Sauvegarde complète du fonctionnement des agents 3D** réalisée le **18 décembre 2026 à 21 h 00**, à la demande de Victoria, pour pouvoir reprendre exactement au même niveau de qualité lors de la prochaine session (même depuis un autre compte Antigravity).

---

## 1. Règles Permanentes & Cadenas Verrouillé

- **Règles actives :** [regles-3d-artisan.md](file:///c:/Users/steve/Desktop/Roblox/.agents/rules/regles-3d-artisan.md)
- **Script cadenas intouchable :** [check_artisan_locks.py](file:///c:/Users/steve/Desktop/Roblox/blender/scripts/check_artisan_locks.py)
  - **Empreinte SHA-256 vérifiée (ne doit JAMAIS changer) :**
    `ACD73A4F999B338503B24E2085A9BE1F535B4A2107ACA1E32228942B03F9A652`
  - **Commande CLI officielle :**
    ```powershell
    & "C:\Program Files\Blender Foundation\Blender 5.3\5.3\blender.exe" -b -P "c:\Users\steve\Desktop\Roblox\blender\scripts\check_artisan_locks.py" -- --char-dir "<dossier_candidat>" --blend "<fichier.blend>" --json-out "<lock_report.json>"
    ```
  - **Bloque automatiquement :** fichiers partagés (`*_common.py`, `*_builder.py`, `build_retouch.py`), import croisé `CandB → CandA`, mots/opérateurs interdits (`stylized_b`, `retouch`, `variant`, `CFG`, `voxel_remesh`, `quadriflow`, `BOOLEAN`, `DECIMATE`, `REMESH`), tubes organiques avec `segs <= 10`, trous (`boundary_edges > 0`), non-manifold, normales inversées, objets flottants, z-fighting.
- **Système de sauvegarde avant chaque modification :** [snapshot_artisan_version.py](file:///c:/Users/steve/Desktop/Roblox/blender/scripts/snapshot_artisan_version.py)
  - Exécuté avec le Python de Blender 5.3 :
    ```powershell
    & "C:\Program Files\Blender Foundation\Blender 5.3\5.3\python\bin\python.exe" "c:\Users\steve\Desktop\Roblox\blender\scripts\snapshot_artisan_version.py" --character "<Nom>" --candidate "candA|candB" --version "<tag>" --note "<description>"
    ```
  - Archive automatiquement `.py`, `.blend`, `.glb`, `lock_report.json` et rendus dans `blender/assets/rework_v228/artisan_v3_draft/_history/<Nom>/` et journalise tout dans [JOURNAL_VERSIONS.md](file:///c:/Users/steve/Desktop/Roblox/blender/assets/rework_v228/artisan_v3_draft/_history/JOURNAL_VERSIONS.md).
- **Acquis intouchables :** les **7 Pilotes** (`archive/v6_production_kits/pilot/`) et les **10 plantes du Lot 1 (`v242` / commit `79e3b27`)** (`archive/v6_production_kits/lot1/`).

---

## 2. Organisation des 5 Agents par Personnage (Recette Validée)

Pour chaque personnage dans `blender/assets/rework_v228/artisan_v3_draft/<Nom>/` :

1. **Artiste A — Fidèle (`self`)** :
   - Écrit `candA/build_candA.py` **100 % indépendant** (zéro partage avec B).
   - Ouvre obligatoirement `01_principal_3q_avant.png` (référence) et `docs/previews/rework_v228/pilot/Blender_Pilot7_Lineup.png` (barre qualité 7 Pilotes) avant de coder.
   - Exporte `.blend`, `.glb` (+ les 6 `organs_candA/Organ_*.glb` pour les plantes) et **9 rendus Cycles `900×900`** : `3q`, `face`, `back`, `profile`, `macro_face`, `macro_hands`, `macro_torso`, `macro_feet`, `exploded` (plantes) ou `rig_stress` (zombies).
   - Passe `check_artisan_locks.py` (`"pass": true, "errors": []`) + réimporte son `.glb` pour vérifier visuellement les couleurs (`candA_glb_3q.png`).
2. **Artiste B — Stylisé GW2 Pop (`self`)** :
   - Écrit `candB/build_candB.py` **100 % de zéro** sans jamais ouvrir ni importer `candA`.
   - Mêmes contrats, mêmes 9 rendus, mêmes vérifications.
3. **Vérificateur Technique Indépendant (`self`)** :
   - Prouve le SHA-256 exact de `check_artisan_locks.py` (`ACD73A4F...652`).
   - Relance `check_artisan_locks.py` indépendamment sur A et B.
   - Audite `.blend` **ET `.glb` réimporté** (JSON binaire + réimport Blender + rendu neutre du `.glb` réimporté) :
     - **1 seul atlas PBR `1024×1024` baké Cycles** (`Albedo` sRGB, `MetallicRoughness`, **VRAIE `Normal` RGB espace tangent** `0 %` pixels `B < 0.5`), **0 nœud `Mix/RGB/AO/VertexColor` non baké**, **0 `KHR_texture_transform`**, **0 émissif (`emissiveFactor == [0,0,0]`, 0 `emissiveTexture`)**.
     - **UV Overlap 2D exact = `0.0 %`** (intra-mesh ET inter-mesh global sur l'atlas, `.blend` et `.glb`).
     - **Plantes :** 6 organes séparables (`Base`, `Stem`, `Limbs`, `Core`, `Head`, `Hat`), `< 10 000` tris/organe, face `+X`, `minZ = 0.0`, sockets propres sans `.001`, zéro `_CategorySocle`.
     - **Zombies :** corps continu sans découpe mannequin, face `-X`, `minZ = 0.0`, **Armature 17 os exacte `ZombieBasique`** (`Root` `use_deform=False` à `0` poids + `16` deform bones : `Pelvis`, `Spine`, `Chest`, `Neck`, `Head`, `Hat`, `UpperArm.L/R`, `LowerArm.L/R`, `Thigh.L/R`, `Shin.L/R`, `Foot.L/R`), max `4` influences/sommet.
   - Génère la planche comparative `renders/<Nom>/compare_<Nom>.png` (`[Référence | CandA | CandB]`).
4. **Juge Beauté Indépendant (`research` — IMAGES UNIQUEMENT, zéro code ni JSON)** :
   - Inspecte la référence + les 7 Pilotes + les 18 rendus (dont les 4 gros plans).
   - Pouvoir de **veto total** si `< 8,0 / 10`. Donne une note `/10` et une liste courte de corrections si veto.
5. **Critique Zone par Zone Indépendant (`research` — IMAGES UNIQUEMENT, zéro code ni JSON)** :
   - Audite chaque zone une par une en gros plan + `exploded`/`rig_stress`.
   - Rend un verdict franc (`GARDER A`, `GARDER B`, `FUSIONNER`, ou `REFAIRE`).

---

## 3. Leçons Techniques Cruciales Apprises Pendant Cette Session

1. **Ne JAMAIS exporter des nœuds `Mix / RGB / HueSat / AO / VertexColor` non bakés en `.glb` :** glTF les ignore (`baseColorFactor = [1,1,1,1]`) et blanchit/noircit tout dans Roblox ! Toujours baker **1 atlas PBR Cycles `1024×1024`** (`TEX_IMAGE → Principled BSDF`) et **rendre le `.glb` réimporté** pour prouver 100 % des couleurs.
2. **Ne JAMAIS brancher une bump map grise dans `normalTexture` du `.glb` :** cela crée de grosses taches noires dans Roblox. Toujours baker une **vraie Normal Map RGB espace tangent** (`0 %` pixels `B < 0.5`).
3. **Éviter le faux overlap UV de triangulation glTF :** utiliser une grille UV asymétrique (`cols != rows`), `14 %` de marge, quad légèrement incliné hors `45°`, et pour les lofts torse/col calculer `V` avec la **longueur d'arc cumulative strictement croissante** (jamais `Z` brut qui se replie sur un col !).
4. **Réduction propre de triangles sans `Decimate` (prouvé sur `ZombieCatapulte`) :** ajuster les anneaux paramétriques des zones non-faciales a descendu `ZombieCatapulte` de `38 244` → **`20 308` tris (`-47 %`)** et **`2,57 Mo`** avec note en hausse (`7,2` → **`8,6/10`**) !

---

## 4. État Exact des 21 Modèles à l'Arrêt de 21 h 00

### ✅ A. Les 13 Modèles VALIDÉS `3/3` UNANIMES (Prêts & Implémentés)

| # | Personnage | Catégorie | Gagnant | Note Beauté | Tech / Poids | Snapshot `_history/` |
|---|---|---|---|---|---|---|
| 1 | **PistoSigma** | Plante `01` | `CandA v2` | `8,0 / 10` ✅ | `35 400` tris, 6 organes `<10k`, `0%` UV | `PistoSigma/v2_valide_candA_20261218_182201` |
| 2 | **TournesolSkibidi** | Plante `02` | `CandA v2` | `8,0 / 10` ✅ | `28 456` tris, 6 organes `<10k`, `0%` UV | `TournesolSkibidi/v2_polish_19h00_candA_20261218_190038` |
| 3 | **CactusTungTung** | Plante `03` | `CandA v2` | `8,8 / 10` ✅ | `34 668` tris, 6 organes `<10k`, `0%` UV | `CactusTungTung/v2_pass_round2_candA_20261218_192036` |
| 4 | **NoixGigaChad** | Plante `04` (Prop 1) | `CandB v3` | `8,8 / 10` ✅ | `44 088` tris, `0` err, `0` warn, `0` ém, `0%` UV | `NoixGigaChad/v3_valide_3sur3_candB_20261218_194625` |
| 5 | **BombaBrainrot** | Plante `05` | `CandA v2` | `8,5 / 10` ✅ | `39 944` tris, 6 organes `<10k`, `0%` UV | `BombaBrainrot/v2_pass_0uv_candA_20261218_191741` |
| 6 | **ChampiAcide** | Plante `06` (tête B) | `CandA v3` | `9,2 / 10` ✅ | `43 180` tris, `0` z-fight, `0%` UV | `ChampiAcide/v3_valide_3sur3_candA_20261218_194959` |
| 7 | **ZombieInfirmier** | Zombie `01` | `CandA v5` | `9,0 / 10` ✅ | `24 620` tris, `0%` UV, `17` os | `ZombieInfirmier/v5_valide_3sur3_candA_20261218_193518` |
| 8 | **ZombieCatapulte** | Zombie `02` | `CandA R3` | `8,6 / 10` ✅ | `20 308` tris, `2,57 Mo` 1 atlas PBR, `0%` UV | `ZombieCatapulte/v6_valide_3sur3_candA_20261218_203421` |
| 9 | **ZombieParkour** | Zombie `03` | `CandB v3` (tex A) | `8,3 / 10` ✅ | `25 588` tris, 1 atlas PBR, `0%` UV, `17` os | `ZombieParkour/v3_textureA_19h01_candB_20261218_190215` |
| 10 | **ZombieBelier** | Zombie `04` | `CandA v3` | `8,4 / 10` ✅ | `26 812` tris, `2,70 Mo` 1 atlas PBR, `0%` UV | `ZombieBelier/v3_valide_3sur3_candA_20261218_194727` |
| 11 | **ZombieBarilTox** | Zombie `06` | `CandA R2` | `8,5 / 10` ✅ | `28 292` tris, `2,83 Mo` 1 atlas PBR, `0%` UV | `ZombieBarilTox/v7_valide_3sur3_candA_20261218_205603` |
| 12 | **ZombieCryo** | Zombie `07` | `CandA R2` | `9,2 / 10` ✅ | `38 204` tris, `3,34 Mo` 1 atlas PBR, `0%` UV | `ZombieCryo/v4_valide_3sur3_candA_20261218_202918` |
| 13 | **ZombieRuche** | Zombie `09` | `CandA R2` | `9,0 / 10` ✅ | `41 652` tris, `3,18 Mo` 1 atlas PBR, `0%` UV | `ZombieRuche/v5_valide_3sur3_candA_20261218_205651` |

### 🔄 B. Les 6 Zombies Bien Avancés à Reprendre à la Prochaine Session (Tous Archivés `_history/`)

1. **`05_ZombieChefMetal` :** Round 2 terminé A (`8,4/10` Beauté) & B (`PASS` Tech `2,66 Mo` + `GARDER B` Critique) — attendre le choix final de Victoria (A ou B) puis micro-finition si besoin (`_history/ZombieChefMetal/v4_r2_ready_jury_*`).
2. **`08_ZombieRoller` :** Round 2 `CandA` déjà rendu avec vrai short jean + poches + coudières + `candA_glb_3q.png` (`_history/ZombieRoller/v3_wip_21h00_candA_*`) → vérifier fin de build puis repasser aux 3 juges.
3. **`10_ZombieAspiCash` :** `CandA` (`33 480` tris, 1 atlas PBR, `0%` UV) ET `CandB` (`26 484` tris, `2,74 Mo`, 1 atlas PBR, `0%` UV) sont **tous les deux finis** (`_history/ZombieAspiCash/v4_ready_jury_candA_*` & `v2_ready_jury_candB_*`) → **prêts directement pour les 3 juges !**
4. **`11_ZombieMiroir` :** `CandA` est **100 % fini** (`4,49 Mo`, 1 atlas PBR, `0%` UV, `17` os, `_history/ZombieMiroir/v3_ready_jury_21h00_candA_*`), `CandB` déjà rendu (`v3_wip_21h00_candB_*`) → finir `CandB` puis passer aux 3 juges.
5. **`12_ZombieTambour` :** `CandA` & `CandB` déjà rendus en couleurs (`v3_wip_21h00_*`) → finir checks + passer aux 3 juges.
6. **`13_ZombieFumee` :** `CandA` & `CandB` déjà rendus en couleurs (`v2_wip_21h00_*`) → finir checks + passer aux 3 juges.

### ⏳ C. Les 2 Derniers Zombies à Démarrer à la Prochaine Session
7. **`14_ZombieGigogne`** *(poupée russe rouge/or + ruban & moufles turquoise)*
8. **`15_ZombieTitanChantier`** *(boss chantier jaune/noir + épaulières métal à piques + marteau-piqueur)*
