"""
Helpers partages et referentiel canonique pour les tests boites noires de la passe qualite (v206+).
Workspace root: c:\\Users\\steve\\Desktop\\Roblox
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
from pathlib import Path
from typing import Iterable, List, Tuple

WORKSPACE_ROOT = Path(__file__).resolve().parent.parent

PLANTS_21: Tuple[str, ...] = (
    "TournesolSkibidi",
    "PistoSigma",
    "NoixGigaChad",
    "MentheChill",
    "AloeDocteur",
    "PimentTurbo",
    "CactusTungTung",
    "BambouSniper",
    "OignonPleureur",
    "TrefleStonks",
    "DioneeCroqueuse",
    "ChampiAcide",
    "CitrouilleBunker",
    "OrchideeAimant",
    "MaisPopcorn",
    "BombaBrainrot",
    "AnanasBass",
    "LotusCristal",
    "BananeGlissade",
    "RafflesiaToxique",
    "DragonfruitOmega",
)

ZOMBIES_25: Tuple[str, ...] = (
    "ZombieBasique",
    "ZombieCone",
    "ZombieConeTriple",
    "ZombieBouclier",
    "ZombieSprinter",
    "ZombieVRGlitch",
    "ZombieInvoqueur",
    "ZombieTresor",
    "ZombieMini",
    "ZombieBoss",
    "ZombieInfirmier",
    "ZombieParkour",
    "ZombieCatapulte",
    "ZombieChefMetal",
    "ZombieBelier",
    "ZombieBarilTox",
    "ZombieCryo",
    "ZombieRoller",
    "ZombieAspiCash",
    "ZombieTambour",
    "ZombieRuche",
    "ZombieMiroir",
    "ZombieFumee",
    "ZombieGigogne",
    "ZombieTitanChantier",
)

WEEDS_10: Tuple[str, ...] = (
    "Paniquille",
    "PitiePousse",
    "RonflHerbe",
    "RougiPousse",
    "RigolHerbe",
    "RonceRage",
    "CramponPousse",
    "ChocRacine",
    "DivaFleur",
    "TruffeRoi",
)

WEED_ALIASES_4: Tuple[str, ...] = (
    "HerbeHurlante",
    "RonceBrainrot",
    "MandragoreDoree",
    "TruffeSkibidi",
)

ARCHIVE_REQUIRED_DIRS: Tuple[str, ...] = (
    "plantes",
    "zombies",
    "herbes",
    "organes",
    "rigs",
    "animations",
    "VFX",
    "sons",
    "textures",
    "materiaux",
    "configs",
    "captures_avant",
)

PROTECTED_BACKUP_DIRS: Tuple[str, ...] = (
    "blender/assets/brainrot_v3_sculpt_backup",
    "blender/assets/_backup_before_rework",
)


class GateCheckRunner:
    """Collecteur simple de resultats PASS/FAIL pour les portes de validation."""

    def __init__(self, suite_name: str) -> None:
        self.suite_name = suite_name
        self.checks: List[Tuple[str, bool, str]] = []

    def record(self, name: str, passed: bool, detail: str = "") -> bool:
        self.checks.append((name, passed, detail))
        tag = "PASS" if passed else "FAIL"
        suffix = f" -- {detail}" if detail else ""
        print(f"[{tag}] {name}{suffix}")
        return passed

    def summarize(self) -> int:
        total = len(self.checks)
        passed = sum(1 for _, ok, _ in self.checks if ok)
        failed = total - passed
        print("-" * 72)
        print(f"{self.suite_name}: {passed}/{total} PASS, {failed} FAIL")
        return 0 if failed == 0 else 1


def rokit_env() -> dict:
    env = os.environ.copy()
    rokit_bin = str(Path.home() / ".rokit" / "bin")
    env["PATH"] = rokit_bin + os.pathsep + env.get("PATH", "")
    return env


def run_cli(args: List[str], cwd: Path = WORKSPACE_ROOT) -> Tuple[int, str]:
    env = rokit_env()
    cmd = list(args)
    resolved = shutil.which(cmd[0], path=env["PATH"])
    if resolved:
        cmd[0] = resolved
    proc = subprocess.run(
        cmd,
        cwd=str(cwd),
        env=env,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    output = (proc.stdout or "") + ("\n" + proc.stderr if proc.stderr else "")
    return proc.returncode, output.strip()


def run_selene_and_stylua(runner: GateCheckRunner) -> None:
    rc_selene, out_selene = run_cli(["selene", "src/"])
    has_zero_errors = (
        rc_selene == 0
        and ("0 errors" in out_selene or "Errors: 0" in out_selene or out_selene == "")
        and ("0 warnings" in out_selene or "Warnings: 0" in out_selene or out_selene == "")
    )
    detail = out_selene.replace("\n", " | ")[:240]
    runner.record("CLI: selene src/ (0 errors, 0 warnings)", has_zero_errors, detail)

    rc_stylua, out_stylua = run_cli(["stylua", "--check", "src/"])
    runner.record(
        "CLI: stylua --check src/ (exit 0)",
        rc_stylua == 0,
        out_stylua.replace("\n", " | ")[:240] if out_stylua else "clean",
    )


def strip_luau_comments(source: str) -> str:
    """Retire les commentaires bloc --[[...]] et ligne --... pour analyser le code Luau actif."""
    # Commentaires bloc multi-lignes --[=[ ... ]=] (niveau 0+)
    without_blocks = re.sub(r"--\[(=*)\[[\s\S]*?\]\1\]", "", source)
    # Commentaires ligne
    lines = []
    for line in without_blocks.splitlines():
        # Retire -- hors chaines simples (heuristique pragmatique pour tests statiques)
        cleaned = re.sub(r'--.*$', "", line)
        lines.append(cleaned)
    return "\n".join(lines)


def find_missing_tokens(text: str, tokens: Iterable[str]) -> List[str]:
    lowered = text.lower()
    missing = []
    for tok in tokens:
        if tok.lower() not in lowered:
            missing.append(tok)
    return missing


def check_protected_backups(runner: GateCheckRunner) -> None:
    for rel in PROTECTED_BACKUP_DIRS:
        p = WORKSPACE_ROOT / rel
        exists = p.is_dir() and any(p.iterdir())
        runner.record(f"Protected backup intact: {rel}", exists, str(p))


def check_archive_v206(runner: GateCheckRunner) -> None:
    archive_dir = WORKSPACE_ROOT / "archive" / "v206_baseline"
    runner.record("Archive root exists: archive/v206_baseline/", archive_dir.is_dir(), str(archive_dir))

    missing_dirs = [d for d in ARCHIVE_REQUIRED_DIRS if not (archive_dir / d).is_dir()]
    runner.record(
        f"Archive required subdirectories ({len(ARCHIVE_REQUIRED_DIRS)}/12)",
        len(missing_dirs) == 0,
        f"missing={missing_dirs}" if missing_dirs else "all 12 present",
    )

    snapshot_path = archive_dir / "studio_snapshot_v206.json"
    snapshot_ok = False
    snapshot_detail = "missing"
    if snapshot_path.is_file() and snapshot_path.stat().st_size > 100:
        import json

        try:
            data = json.loads(snapshot_path.read_text(encoding="utf-8"))
            if isinstance(data, dict) and len(data) > 0:
                snapshot_ok = True
                snapshot_detail = f"valid JSON ({snapshot_path.stat().st_size} bytes, keys={list(data.keys())[:8]})"
            else:
                snapshot_detail = "empty JSON object"
        except Exception as exc:
            snapshot_detail = f"invalid JSON: {exc}"
    runner.record("Archive studio_snapshot_v206.json valid", snapshot_ok, snapshot_detail)

    manifest_path = archive_dir / "MANIFEST.md"
    manifest_ok = False
    manifest_detail = "missing"
    if manifest_path.is_file() and manifest_path.stat().st_size > 200:
        txt = manifest_path.read_text(encoding="utf-8", errors="replace")
        has_restore = any(
            kw in txt.lower() for kw in ("restaur", "restore", "snapshot_v206_original", "insert_asset")
        )
        has_sections = all(kw in txt.lower() for kw in ("plante", "zombie", "herbe"))
        manifest_ok = has_restore and has_sections
        manifest_detail = f"size={manifest_path.stat().st_size}B, restore_proc={has_restore}, roster_refs={has_sections}"
    runner.record("Archive MANIFEST.md with restore procedure", manifest_ok, manifest_detail)

    # Verification couverture par personnage dans plantes/, zombies/, herbes/
    for folder_name, expected in (
        ("plantes", PLANTS_21),
        ("zombies", ZOMBIES_25),
        ("herbes", WEEDS_10),
    ):
        sub = archive_dir / folder_name
        if sub.is_dir():
            entries = {p.stem.lower() for p in sub.iterdir()} | {p.name.lower() for p in sub.iterdir()}
            missing = [item for item in expected if item.lower() not in entries]
        else:
            missing = list(expected)
        runner.record(
            f"Archive {folder_name}/ covers {len(expected)}/{len(expected)} species",
            len(missing) == 0,
            f"missing={missing}" if missing else "complete",
        )
