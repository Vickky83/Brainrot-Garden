"""
Verificateur disque complet (Gate 1) pour les jalons M2-M6 et la livraison finale de la passe qualite v206+.
Usage :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" tests/verify_quality_pass_gate.py
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" tests/verify_quality_pass_gate.py --export-dir blender/assets/quality_pass
"""

from __future__ import annotations

import argparse
import re
import struct
import sys
from pathlib import Path
from typing import Dict, List, Optional

sys.path.insert(0, str(Path(__file__).resolve().parent))

from _gate_common import (  # noqa: E402
    PLANTS_21,
    WEEDS_10,
    WORKSPACE_ROOT,
    ZOMBIES_25,
    GateCheckRunner,
    check_archive_v206,
    check_protected_backups,
    find_missing_tokens,
    run_cli,
    run_selene_and_stylua,
    strip_luau_comments,
)

EVIDENCE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".mp4"}
MIN_MP4_BYTES = 10 * 1024 * 1024  # 10 MB
MIN_MP4_DURATION_SEC = 120.0  # Multi-minutes (>= 2 min)


def parse_mp4_duration_seconds(mp4_path: Path) -> Optional[float]:
    """Lit l'atome mvhd d'un MP4 ISO-BMFF en Python pur pour verifier la duree."""
    try:
        with mp4_path.open("rb") as f:
            file_size = mp4_path.stat().st_size

            def scan_boxes(start: int, end: int) -> Optional[float]:
                pos = start
                while pos + 8 <= end:
                    f.seek(pos)
                    hdr = f.read(8)
                    if len(hdr) < 8:
                        break
                    size, box_type = struct.unpack(">I4s", hdr)
                    hdr_len = 8
                    if size == 1:
                        ext = f.read(8)
                        if len(ext) < 8:
                            break
                        size = struct.unpack(">Q", ext)[0]
                        hdr_len = 16
                    elif size == 0:
                        size = end - pos
                    if size < hdr_len or pos + size > end:
                        break

                    if box_type == b"moov":
                        res = scan_boxes(pos + hdr_len, pos + size)
                        if res is not None:
                            return res
                    elif box_type == b"mvhd":
                        body = f.read(min(36, size - hdr_len))
                        if len(body) >= 20:
                            version = body[0]
                            if version == 0 and len(body) >= 20:
                                timescale, duration = struct.unpack(">II", body[12:20])
                                return (duration / timescale) if timescale > 0 else None
                            if version == 1 and len(body) >= 32:
                                timescale, duration = struct.unpack(">IQ", body[20:32])
                                return (duration / timescale) if timescale > 0 else None
                    pos += size
                return None

            return scan_boxes(0, file_size)
    except Exception:
        return None


def has_nonempty_media(folder: Path) -> bool:
    if not folder.is_dir():
        return False
    for p in folder.rglob("*"):
        if p.is_file() and p.suffix.lower() in EVIDENCE_EXTS and p.stat().st_size > 0:
            return True
    return False


def check_evidence_56(runner: GateCheckRunner) -> None:
    qp_root = WORKSPACE_ROOT / "docs" / "previews" / "quality_pass_v206"
    before_root = qp_root / "before"
    runner.record("Evidence root exists: docs/previews/quality_pass_v206/", qp_root.is_dir(), str(qp_root))

    search_roots = [qp_root / "pilote", qp_root / "plants", qp_root / "zombies", qp_root / "weeds"]
    all_56 = list(PLANTS_21) + list(ZOMBIES_25) + list(WEEDS_10)

    missing_before: List[str] = []
    missing_after: List[str] = []

    for char_id in all_56:
        # Avant : dossier before/<CharId> ou fichier <CharId>* dans before/
        before_dir = before_root / char_id
        before_ok = has_nonempty_media(before_dir)
        if not before_ok and before_root.is_dir():
            before_ok = any(
                p.is_file()
                and p.suffix.lower() in EVIDENCE_EXTS
                and p.stat().st_size > 0
                and char_id.lower() in p.name.lower()
                for p in before_root.rglob("*")
            )
        if not before_ok:
            missing_before.append(char_id)

        # Apres : dossier <CharId> dans pilote/plants/zombies/weeds contenant media
        after_ok = False
        for sr in search_roots:
            cand = sr / char_id
            if has_nonempty_media(cand):
                after_ok = True
                break
        if not after_ok:
            missing_after.append(char_id)

    runner.record(
        "Evidence before/: all 56 characters have capture files",
        len(missing_before) == 0,
        f"missing ({len(missing_before)}): {missing_before[:10]}" if missing_before else "56/56 present",
    )
    runner.record(
        "Evidence after (pilote/plants/zombies/weeds): all 56 characters have capture files",
        len(missing_after) == 0,
        f"missing ({len(missing_after)}): {missing_after[:10]}" if missing_after else "56/56 present",
    )


def check_glb_budget_script(runner: GateCheckRunner, export_dir_arg: Optional[str]) -> None:
    script = WORKSPACE_ROOT / "blender" / "scripts" / "verify_glb_budget.py"
    if not script.is_file():
        runner.record("GLB budget script exists", False, str(script))
        return

    txt = script.read_text(encoding="utf-8", errors="replace")
    has_profile = "quality_pass" in txt
    runner.record(
        "verify_glb_budget.py supports --profile quality_pass",
        has_profile,
        "flag found in script" if has_profile else "--profile quality_pass not yet added (M2)",
    )
    if not has_profile:
        return

    target_dirs: List[Path] = []
    if export_dir_arg:
        target_dirs.append((WORKSPACE_ROOT / export_dir_arg).resolve())
    else:
        qp_assets = WORKSPACE_ROOT / "blender" / "assets" / "quality_pass"
        if qp_assets.is_dir():
            target_dirs.append(qp_assets)
        exports_qp = WORKSPACE_ROOT / "blender" / "exports" / "quality_pass"
        if exports_qp.is_dir():
            target_dirs.append(exports_qp)

    if not target_dirs:
        runner.record("verify_glb_budget.py --profile quality_pass execution", False, "no quality_pass export dir found")
        return

    blender_py = r"C:\Program Files\Blender Foundation\Blender 5.3\5.3\python\bin\python.exe"
    for td in target_dirs:
        rc, out = run_cli([blender_py, str(script), "--profile", "quality_pass", str(td)])
        runner.record(
            f"verify_glb_budget.py --profile quality_pass ({td.name})",
            rc == 0,
            out.replace("\n", " | ")[:240],
        )


def check_recap_and_report(runner: GateCheckRunner) -> None:
    qp_root = WORKSPACE_ROOT / "docs" / "previews" / "quality_pass_v206"
    mp4_path = qp_root / "BrainrotGarden_PasseQualite_Recap_Final.mp4"
    if mp4_path.is_file():
        size_mb = mp4_path.stat().st_size / (1024 * 1024)
        dur = parse_mp4_duration_seconds(mp4_path)
        dur_ok = (dur is not None and dur >= MIN_MP4_DURATION_SEC)
        runner.record(
            "Recap video exists (> 10 MB, multi-minute)",
            mp4_path.stat().st_size >= MIN_MP4_BYTES and dur_ok,
            f"size={size_mb:.2f} MB, duration={dur:.1f}s" if dur is not None else f"size={size_mb:.2f} MB, duration=unknown",
        )
    else:
        runner.record("Recap video exists (> 10 MB, multi-minute)", False, str(mp4_path))

    idx_path = qp_root / "INDEX_TIMECODES.md"
    if idx_path.is_file() and idx_path.stat().st_size > 200:
        idx_txt = idx_path.read_text(encoding="utf-8", errors="replace")
        timecodes = re.findall(r"\b\d{1,2}:\d{2}(?::\d{2})?\b", idx_txt)
        runner.record(
            "INDEX_TIMECODES.md exists with timecodes",
            len(timecodes) >= 10,
            f"found {len(timecodes)} timecodes",
        )
    else:
        runner.record("INDEX_TIMECODES.md exists", False, str(idx_path))

    rep_path = WORKSPACE_ROOT / "docs" / "RAPPORT_FINAL_PASSE_QUALITE_3D.md"
    if not rep_path.is_file() or rep_path.stat().st_size < 1000:
        runner.record("RAPPORT_FINAL_PASSE_QUALITE_3D.md exists", False, str(rep_path))
        return

    rep_txt = rep_path.read_text(encoding="utf-8", errors="replace")
    # Verifie les 16 points numerotes (1..16) et la couverture des 56 personnages
    missing_nums = [
        str(i)
        for i in range(1, 17)
        if not re.search(rf"(?m)^(?:#+\s*|[-*]\s*|\*\*)?{i}\s*[.)\-:]", rep_txt)
    ]
    missing_roster = find_missing_tokens(rep_txt, list(PLANTS_21) + list(ZOMBIES_25) + list(WEEDS_10))
    has_required_paths = all(
        p in rep_txt
        for p in (
            "archive/v206_baseline",
            "BrainrotGarden_PasseQualite_Recap_Final.mp4",
            "INDEX_TIMECODES.md",
        )
    )
    has_socle_note = "_CategorySocle" in rep_txt
    has_ready_verdict = bool(re.search(r"\b(OUI|NON)\b", rep_txt))
    runner.record(
        "RAPPORT_FINAL_PASSE_QUALITE_3D.md has all 16 sections",
        len(missing_nums) == 0,
        f"missing section numbers: {missing_nums}" if missing_nums else "1..16 present",
    )
    runner.record(
        "RAPPORT_FINAL_PASSE_QUALITE_3D.md covers 56 characters & exact paths",
        len(missing_roster) == 0 and has_required_paths and has_socle_note and has_ready_verdict,
        f"missing_roster={missing_roster[:8]}, paths={has_required_paths}, socle={has_socle_note}, verdict={has_ready_verdict}",
    )

    # Verifie que chaque chemin workspace cite explicitement existe sur le disque
    cited_paths = set(
        re.findall(
            r"(?:archive|docs|blender|src)/[A-Za-z0-9_./\-]+",
            rep_txt,
        )
    )
    broken_paths = []
    for cp in sorted(cited_paths):
        cp_clean = cp.rstrip(".,;:)`'\"")
        # Ignore les motifs glob comme /** ou <Char>
        if "*" in cp_clean or "<" in cp_clean:
            continue
        if not (WORKSPACE_ROOT / cp_clean).exists():
            broken_paths.append(cp_clean)
    runner.record(
        "RAPPORT_FINAL_PASSE_QUALITE_3D.md cited disk paths exist",
        len(broken_paths) == 0,
        f"missing on disk: {broken_paths[:10]}" if broken_paths else f"{len(cited_paths)} paths verified",
    )


def check_combat_weather_regression(runner: GateCheckRunner) -> None:
    """Regression check (M6A): CombatEngine ne doit jamais appeler GetActiveModifiers (seul GetEffectiveModifiers existe)."""
    combat_path = WORKSPACE_ROOT / "src" / "server" / "CombatEngine.luau"
    weather_path = WORKSPACE_ROOT / "src" / "server" / "WeatherEventService.luau"

    if not combat_path.is_file() or not weather_path.is_file():
        runner.record(
            "Regression: CombatEngine <-> WeatherEventService API",
            False,
            f"missing file(s): combat={combat_path.is_file()}, weather={weather_path.is_file()}",
        )
        return

    combat_code = strip_luau_comments(combat_path.read_text(encoding="utf-8", errors="replace"))
    weather_code = strip_luau_comments(weather_path.read_text(encoding="utf-8", errors="replace"))

    has_bad_call = bool(re.search(r"\bGetActiveModifiers\b", combat_code))
    has_effective_def = "function WeatherEventService.GetEffectiveModifiers" in weather_code

    runner.record(
        "Regression: CombatEngine.luau never calls GetActiveModifiers",
        (not has_bad_call) and has_effective_def,
        f"GetActiveModifiers_in_CombatEngine={has_bad_call}, GetEffectiveModifiers_defined={has_effective_def}",
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Gate 1 disk verification for Brainrot Garden Quality Pass")
    parser.add_argument("--export-dir", default=None, help="Optional GLB export directory relative to workspace root")
    args = parser.parse_args()

    runner = GateCheckRunner("Quality Pass Full Gate Verification")
    check_protected_backups(runner)
    check_archive_v206(runner)
    check_evidence_56(runner)
    check_glb_budget_script(runner, args.export_dir)
    check_recap_and_report(runner)
    check_combat_weather_regression(runner)
    run_selene_and_stylua(runner)
    return runner.summarize()


if __name__ == "__main__":
    sys.exit(main())
