import argparse
import datetime
import pathlib
import shutil

DRAFT_ROOT = pathlib.Path(r"c:\Users\steve\Desktop\Roblox\blender\assets\rework_v228\artisan_v3_draft")
HISTORY_ROOT = DRAFT_ROOT / "_history"
JOURNAL_PATH = HISTORY_ROOT / "JOURNAL_VERSIONS.md"


def main() -> None:
    parser = argparse.ArgumentParser(description="Sauvegarde versionnée avant toute modification 3D.")
    parser.add_argument("--character", required=True)
    parser.add_argument("--candidate", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--note", default="")
    args = parser.parse_args()

    HISTORY_ROOT.mkdir(parents=True, exist_ok=True)
    if not JOURNAL_PATH.exists():
        JOURNAL_PATH.write_text(
            "# Journal des Versions 3D — Mode Artisan (Sauvegardes avant chaque modification)\n\n"
            "| Date & Heure | Personnage | Candidat | Version | Statut / Note | Dossier Sauvegarde |\n"
            "| :--- | :--- | :--- | :--- | :--- | :--- |\n",
            encoding="utf-8",
        )

    now = datetime.datetime.now()
    stamp = now.strftime("%Y%m%d_%H%M%S")
    pretty = now.strftime("%Y-%m-%d %H:%M:%S")
    safe_ver = "".join(c if c.isalnum() or c in "._-" else "_" for c in args.version)
    snap_dir = HISTORY_ROOT / args.character / f"{safe_ver}_{args.candidate}_{stamp}"
    snap_dir.mkdir(parents=True, exist_ok=True)

    cand_src = DRAFT_ROOT / args.character / args.candidate
    if cand_src.exists():
        shutil.copytree(cand_src, snap_dir / args.candidate, dirs_exist_ok=True)

    renders_src = DRAFT_ROOT / "renders" / args.character
    if renders_src.exists():
        renders_dst = snap_dir / "renders"
        renders_dst.mkdir(parents=True, exist_ok=True)
        for img in renders_src.glob(f"{args.candidate}_*.png"):
            shutil.copy2(img, renders_dst / img.name)
        cmp_img = renders_src / f"compare_{args.character}.png"
        if cmp_img.exists():
            shutil.copy2(cmp_img, renders_dst / cmp_img.name)

    line = f"| {pretty} | `{args.character}` | `{args.candidate}` | `{args.version}` | {args.note} | `{snap_dir}` |\n"
    with JOURNAL_PATH.open("a", encoding="utf-8") as fh:
        fh.write(line)

    print(f"SNAPSHOT_OK: {snap_dir}")


if __name__ == "__main__":
    main()
