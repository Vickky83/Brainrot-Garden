"""
Calcule le manifeste SHA-256 de référence (BASELINE_SHA256.json) pour tous les
fichiers du dépôt hors `docs/preparation_vfx_beau/` (en excluant `.git/` et
`__pycache__/`).

Exécution canonique :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" ^
      "c:\\Users\\steve\\Desktop\\Roblox\\docs\\preparation_vfx_beau\\textures\\scripts\\compute_sha256_baseline.py"
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
from pathlib import Path
from typing import Dict

REPO_ROOT = Path(r"c:\Users\steve\Desktop\Roblox")
PREP_DIR = REPO_ROOT / "docs" / "preparation_vfx_beau"
OUT_PATH = PREP_DIR / "BASELINE_SHA256.json"
EXCLUDED_TOP_OR_NAME = {".git", "__pycache__"}


def sha256_file(path: Path) -> tuple[str, int]:
    h = hashlib.sha256()
    total = 0
    with path.open("rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
            total += len(chunk)
    return h.hexdigest(), total


def scan_repo_files(repo_root: Path) -> Dict[str, Dict[str, object]]:
    files: Dict[str, Dict[str, object]] = {}
    prep_resolved = PREP_DIR.resolve()

    for dirpath, dirnames, filenames in os.walk(repo_root):
        current = Path(dirpath).resolve()
        # Filtrage en place pour ne jamais descendre dans .git, __pycache__ ni docs/preparation_vfx_beau
        kept_dirs = []
        for d in sorted(dirnames):
            if d in EXCLUDED_TOP_OR_NAME:
                continue
            cand = (current / d).resolve()
            if cand == prep_resolved:
                continue
            kept_dirs.append(d)
        dirnames[:] = kept_dirs

        for fname in sorted(filenames):
            fpath = current / fname
            rel = fpath.relative_to(repo_root.resolve()).as_posix()
            digest, nbytes = sha256_file(fpath)
            files[rel] = {
                "sha256": digest,
                "bytes": nbytes,
            }

    return dict(sorted(files.items(), key=lambda kv: kv[0]))


def main() -> int:
    PREP_DIR.mkdir(parents=True, exist_ok=True)
    files = scan_repo_files(REPO_ROOT)
    payload = {
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "repo_root": str(REPO_ROOT),
        "scope": "ALL_FILES_OUTSIDE_docs/preparation_vfx_beau",
        "excluded_dirs": [".git", "__pycache__", "docs/preparation_vfx_beau"],
        "file_count": len(files),
        "total_bytes": sum(int(v["bytes"]) for v in files.values()),
        "files": files,
    }
    OUT_PATH.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"[BASELINE_SHA256] OK: {len(files)} fichiers hashes, {payload['total_bytes']} octets -> {OUT_PATH}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
