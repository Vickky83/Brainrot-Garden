"""
Vérifie l'intégrité absolue du dépôt contre BASELINE_SHA256.json :
- 0 fichier modifié hors docs/preparation_vfx_beau/
- 0 fichier ajouté hors docs/preparation_vfx_beau/
- 0 fichier supprimé hors docs/preparation_vfx_beau/
- Vérifie aussi que les 25 fichiers dans copies_travail/ correspondent 100 %
  octet-pour-octet au manifeste BASELINE_SHA256.json.

Exécution canonique :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" ^
      "c:\\Users\\steve\\Desktop\\Roblox\\docs\\preparation_vfx_beau\\textures\\scripts\\verify_sha256_integrity.py"
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPT_DIR))
from compute_sha256_baseline import PREP_DIR, REPO_ROOT, scan_repo_files, sha256_file  # noqa: E402

BASELINE_PATH = PREP_DIR / "BASELINE_SHA256.json"
COPIES_DIR = PREP_DIR / "copies_travail"

SIBLING_PREP_PREFIXES = (
    "docs/preparation_animations_belles/",
    "docs/preparation_sons_beaux/",
    "docs/preparation_ui_belle/",
    "docs/preparation_modeles_beaux/",
)

EXPECTED_WORKING_COPIES = [
    "src/shared/VFXConfig.luau",
    "src/shared/VFXAssets.luau",
    "src/shared/JuiceConfig.luau",
    "src/shared/AudioConfig.luau",
    "src/shared/GameConfig.luau",
    "src/shared/Trove.luau",
    "src/shared/PlantAssembler.luau",
    "src/shared/AssetRegistry.luau",
    "src/client/modules/VFXManager.luau",
    "src/client/modules/VisualFXController.luau",
    "src/client/modules/OrganViewportPreview.luau",
    "src/client/modules/WeatherVisuals.luau",
    "src/client/modules/PlantAnimationController.luau",
    "src/client/modules/ZombieAnimationController.luau",
    "src/client/modules/HudLayoutController.luau",
    "src/client/modules/MachineUI.luau",
    "src/client/GardenClient.client.luau",
    "src/server/PlantAbilities.luau",
    "src/server/CombatEngine.luau",
    "src/server/ZombieAbilities.luau",
    "src/server/WeedFarmService.luau",
    "src/server/StealSeedService.luau",
    "src/server/WeatherEventService.luau",
    "docs/CHARTE_JUICE_VFX_ANIMATIONS.md",
    "default.project.json",
]


def main() -> int:
    parser = argparse.ArgumentParser(description="Vérification intégrité SHA-256 contre BASELINE_SHA256.json")
    parser.add_argument(
        "--allow-sibling-prep",
        action="store_true",
        help="Tolère les ajouts dans les autres dossiers docs/preparation_*/ parallèles tout en exigeant 0 changement dans le jeu.",
    )
    args = parser.parse_args()

    if not BASELINE_PATH.exists():
        print(f"ERREUR: Baseline introuvable : {BASELINE_PATH}", file=sys.stderr)
        return 2

    baseline = json.loads(BASELINE_PATH.read_text(encoding="utf-8"))
    expected_files = baseline["files"]
    current_files = scan_repo_files(REPO_ROOT)

    expected_keys = set(expected_files.keys())
    current_keys = set(current_files.keys())

    added = sorted(current_keys - expected_keys)
    added_sibling_prep = [k for k in added if k.startswith(SIBLING_PREP_PREFIXES)]
    added_game = [k for k in added if not k.startswith(SIBLING_PREP_PREFIXES)]
    deleted = sorted(expected_keys - current_keys)
    modified = sorted(
        k
        for k in (expected_keys & current_keys)
        if expected_files[k]["sha256"] != current_files[k]["sha256"]
        or expected_files[k]["bytes"] != current_files[k]["bytes"]
    )

    copy_errors = []
    if COPIES_DIR.exists():
        for rel in EXPECTED_WORKING_COPIES:
            cpath = COPIES_DIR / rel
            if not cpath.exists():
                copy_errors.append(f"COPIE MANQUANTE: {rel}")
                continue
            if rel not in expected_files:
                copy_errors.append(f"ABSENT DE BASELINE: {rel}")
                continue
            cdigest, cbytes = sha256_file(cpath)
            if cdigest != expected_files[rel]["sha256"] or cbytes != expected_files[rel]["bytes"]:
                copy_errors.append(f"COPIE DIVERGENTE: {rel}")
    else:
        copy_errors.append("DOSSIER copies_travail/ MANQUANT")

    print("=== VERIFICATION INTEGRITE SHA-256 ===")
    print(f"Baseline file_count     : {len(expected_files)}")
    print(f"Current  file_count     : {len(current_files)}")
    print(f"Ajoutes (total)         : {len(added)}")
    print(f"  dont prep paralleles  : {len(added_sibling_prep)}")
    print(f"  dont hors prep (jeu)  : {len(added_game)}")
    print(f"Supprimes               : {len(deleted)}")
    print(f"Modifies                : {len(modified)}")
    print(f"Erreurs copies (25)     : {len(copy_errors)}")

    if added_game:
        print("  + Ajoutes hors prep:", added_game[:20])
    if deleted:
        print("  - Supprimes:", deleted[:20])
    if modified:
        print("  ! Modifies:", modified[:20])
    if copy_errors:
        print("  ! Copies:", copy_errors)

    has_unexpected_added = bool(added_game) if args.allow_sibling_prep else bool(added)
    if has_unexpected_added or deleted or modified or copy_errors:
        return 1

    print("PASS: 0 modifie, 0 supprime, 0 ajoute dans le jeu, 25/25 copies identiques octet-pour-octet.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
