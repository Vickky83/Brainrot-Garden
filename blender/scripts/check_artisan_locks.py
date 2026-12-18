"""Script Cadenas Mode Artisan (Étape 0) — Brainrot Garden.

Vérifie de façon stricte et reproductible :
  1. Les règles statiques sur le dossier personnage (`--char-dir`) et la racine
     `artisan_v3_draft/` : fichiers partagés interdits (`*_common.py`, `*_builder.py`,
     `build_retouch.py`), isolement complet entre `candA` et `candB`, interdiction
     d'importer `archive/` / `lot2_artisan/` / `rework_v228/lot2/`, interdiction des
     chargeurs dynamiques (`importlib`, `runpy`, `exec`, `eval`), des opérateurs/mots
     interdits (`stylized_b`, `retouch`, `variant`/`CFG` toggle, `voxel_remesh`,
     `quadriflow`, `BOOLEAN`, `DECIMATE`, `REMESH`), et des primitives/tubes faciaux ou
     doigts à `segs <= 10` via analyse AST (sans faux positif sur `bmesh.ops.bevel`).
  2. Les règles géométriques dans Blender 5.3 sur le `.blend` cible (`--blend` ou scène
     ouverte) : évaluation des modificateurs hors `ARMATURE`, contrôle BMesh complet
     (trous/bords ouverts, non-manifold, arêtes filaires, sommets isolés, normales
     inversées ou incohérentes, n-gones, faces dégénérées), `qa_check(profile="roblox")`
     (zéro morceau flottant, zéro erreur QA), et détection géométrique des tubes /
     pôles UV-sphères `<= 10` côtés sur les zones visage et doigts.

Utilisation CLI :
  - Python 3.13 autonome :
      python.exe blender/scripts/check_artisan_locks.py --char-dir <dir> [--json-out <path>]
  - Blender 5.3 :
      blender.exe -b <blend> --python-exit-code 1 -P blender/scripts/check_artisan_locks.py -- ^
          --char-dir <dir> [--blend <blend>] [--json-out <path>]

API Python importable :
  - check_static_locks(char_dir) -> dict
  - check_blend_locks(blend_path=None, objects=None) -> dict
  - run_all_locks(char_dir, blend_path=None, raise_on_fail=False) -> dict
"""

from __future__ import annotations

import argparse
import ast
import hashlib
import json
import math
import re
import sys
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

try:
    import bmesh  # type: ignore
    import bpy  # type: ignore
    from mathutils import Vector  # type: ignore
except ImportError:
    bmesh = None  # type: ignore
    bpy = None  # type: ignore
    Vector = None  # type: ignore


THIS_FILE = Path(__file__).resolve()
REPO_ROOT = THIS_FILE.parents[2]
QA_SCRIPTS_DIR = REPO_ROOT / ".agents" / "skills" / "blender-asset-qa" / "scripts"

ALLOWED_EXTERNAL_UTILITIES: frozenset[str] = frozenset(
    {
        "blender_pilot_common",
        "uv_atlas_compositor",
        "png_io",
        "preview_hud_overlay",
        "verify_glb_budget",
        "qa_check",
    }
)

FORBIDDEN_FILENAMES_EXACT: frozenset[str] = frozenset({"build_retouch.py", "retouch.py"})
FORBIDDEN_FILENAME_SUFFIXES: tuple[str, ...] = ("_common.py", "_builder.py")
FORBIDDEN_FILENAME_PREFIXES: tuple[str, ...] = ("retouch_",)

SEG_PARAM_NAMES: frozenset[str] = frozenset(
    {
        "segs",
        "u_seg",
        "v_seg",
        "u_segments",
        "v_segments",
        "segments",
        "vertices",
        "ring_count",
        "n_seg",
        "sides",
        "major_segments",
        "minor_segments",
        "steps",
        "ring_segments",
        "n_sides",
        "num_sides",
    }
)

PRIMITIVE_CALL_NAMES: frozenset[str] = frozenset(
    {
        "primitive_cylinder_add",
        "primitive_uv_sphere_add",
        "primitive_circle_add",
        "primitive_cone_add",
        "primitive_torus_add",
        "create_uvsphere",
        "create_cone",
        "create_circle",
    }
)

ANATOMY_AST_WORDS: frozenset[str] = frozenset(
    {
        "eyelid",
        "eyelids",
        "paupiere",
        "paupieres",
        "lip",
        "lips",
        "levre",
        "levres",
        "brow",
        "brows",
        "eyebrow",
        "eyebrows",
        "sourcil",
        "sourcils",
        "eye",
        "eyes",
        "eyeball",
        "eyeballs",
        "oeil",
        "oeils",
        "finger",
        "fingers",
        "fingertip",
        "fingertips",
        "doigt",
        "doigts",
        "thumb",
        "thumbs",
        "pouce",
        "pouces",
        "phalanx",
        "phalange",
        "phalanges",
    }
)

GEO_TAG_KEYWORDS: tuple[str, ...] = (
    "eyelid",
    "paupiere",
    "lip",
    "levre",
    "brow",
    "sourcil",
    "eye",
    "oeil",
    "finger",
    "doigt",
    "thumb",
    "pouce",
    "phalanx",
    "phalange",
    "hand",
    "glove",
)

FORBIDDEN_TOKEN_SPECS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("stylized_b", re.compile(r"stylized_b", re.IGNORECASE)),
    ("retouch", re.compile(r"\bretouch\b|retouch_|build_retouch", re.IGNORECASE)),
    ("variant_switch", re.compile(r"\bvariant\b", re.IGNORECASE)),
    ("CFG_switch", re.compile(r"\bCFG\b")),
    ("voxel_remesh", re.compile(r"voxel_remesh", re.IGNORECASE)),
    ("quadriflow", re.compile(r"quadriflow", re.IGNORECASE)),
    (
        "BOOLEAN",
        re.compile(
            r"\bBOOLEAN\b|intersect_boolean|"
            r"modifiers\.new\s*\([^)]*['\"]boolean['\"]|"
            r"modifier_add\s*\([^)]*['\"]boolean['\"]",
            re.IGNORECASE,
        ),
    ),
    (
        "DECIMATE",
        re.compile(
            r"\bDECIMATE\b|bmesh\.ops\.decimate|"
            r"modifiers\.new\s*\([^)]*['\"]decimate['\"]|"
            r"modifier_add\s*\([^)]*['\"]decimate['\"]",
            re.IGNORECASE,
        ),
    ),
    (
        "REMESH",
        re.compile(
            r"\bREMESH\b|"
            r"modifiers\.new\s*\([^)]*['\"]remesh['\"]|"
            r"modifier_add\s*\([^)]*['\"]remesh['\"]",
            re.IGNORECASE,
        ),
    ),
)

DYNAMIC_EXEC_CALLS: frozenset[str] = frozenset(
    {
        "exec",
        "eval",
        "__import__",
        "import_module",
        "run_path",
        "run_module",
        "spec_from_file_location",
        "module_from_spec",
    }
)


def compute_self_sha256() -> str:
    """Calcule l'empreinte SHA-256 du présent script cadenas."""
    h = hashlib.sha256()
    with THIS_FILE.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def _strip_accents(text: str) -> str:
    return "".join(
        ch for ch in unicodedata.normalize("NFKD", text) if not unicodedata.combining(ch)
    )


def _tokenize_identifier(text: str) -> set[str]:
    clean = _strip_accents(text)
    spaced = re.sub(r"([a-z0-9])([A-Z])", r"\1 \2", clean)
    tokens = re.split(r"[^a-zA-Z]+", spaced)
    return {t.lower() for t in tokens if t}


def _has_anatomy_keyword(text: str) -> bool:
    if not text:
        return False
    return bool(_tokenize_identifier(text) & ANATOMY_AST_WORDS)


def _has_geo_tag(text: str) -> bool:
    if not text:
        return False
    tokens = _tokenize_identifier(text)
    if any(k in tokens for k in GEO_TAG_KEYWORDS):
        return True
    low = _strip_accents(text).lower()
    return any(k in low for k in ("eyelid", "paupiere", "eyebrow", "sourcil", "fingertip", "phalange"))


def _classify_candidate(path: Path, char_dir: Path) -> str | None:
    try:
        rel = path.resolve().relative_to(char_dir.resolve())
    except ValueError:
        rel = path
    parts_low = [p.lower() for p in rel.parts]
    stem_low = path.stem.lower()
    is_a = any(p == "canda" or p.startswith("canda_") for p in parts_low[:-1]) or "canda" in stem_low
    is_b = any(p == "candb" or p.startswith("candb_") for p in parts_low[:-1]) or "candb" in stem_low
    if is_a and not is_b:
        return "candA"
    if is_b and not is_a:
        return "candB"
    return None


def _is_forbidden_filename(path: Path) -> bool:
    name_low = path.name.lower()
    if name_low in FORBIDDEN_FILENAMES_EXACT:
        return True
    if any(name_low.endswith(sfx) for sfx in FORBIDDEN_FILENAME_SUFFIXES):
        return True
    if any(name_low.startswith(pfx) for pfx in FORBIDDEN_FILENAME_PREFIXES):
        return True
    return False


def _extract_int_const(node: ast.AST | None) -> int | None:
    if node is None:
        return None
    if isinstance(node, ast.Constant) and isinstance(node.value, int) and not isinstance(node.value, bool):
        return int(node.value)
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        inner = _extract_int_const(node.operand)
        return -inner if inner is not None else None
    return None


def _call_leaf_name(node: ast.expr) -> str:
    if isinstance(node, ast.Name):
        return node.id
    if isinstance(node, ast.Attribute):
        return node.attr
    return ""


def _call_full_name(node: ast.expr) -> str:
    parts: list[str] = []
    cur: ast.expr = node
    while isinstance(cur, ast.Attribute):
        parts.append(cur.attr)
        cur = cur.value
    if isinstance(cur, ast.Name):
        parts.append(cur.id)
    return ".".join(reversed(parts))


def _expr_str_literals(node: ast.AST) -> list[str]:
    out: list[str] = []
    for sub in ast.walk(node):
        if isinstance(sub, ast.Constant) and isinstance(sub.value, str):
            out.append(sub.value)
    return out


def _check_forbidden_tokens_in_text(
    rel_label: str,
    text: str,
    errors: list[str],
) -> None:
    lines = text.splitlines()
    for token_name, pattern in FORBIDDEN_TOKEN_SPECS:
        for idx, line in enumerate(lines, start=1):
            # Ignore l'opérateur regex exact sur plusieurs lignes si déjà traité par ligne ;
            # on vérifie ligne par ligne puis le texte complet si besoin (pour appels multilignes).
            if pattern.search(line):
                errors.append(
                    f"[FICHIER {rel_label}:{idx}] Token/opérateur interdit '{token_name}' détecté : {line.strip()[:120]}"
                )
    # Vérification multiligne spécifique pour modifiers.new(...) / modifier_add(...)
    multiline_mods = (
        ("BOOLEAN", re.compile(r"(?:modifiers\.new|modifier_add)\s*\([^)]*['\"]boolean['\"]", re.IGNORECASE | re.DOTALL)),
        ("DECIMATE", re.compile(r"(?:modifiers\.new|modifier_add)\s*\([^)]*['\"]decimate['\"]", re.IGNORECASE | re.DOTALL)),
        ("REMESH", re.compile(r"(?:modifiers\.new|modifier_add)\s*\([^)]*['\"]remesh['\"]", re.IGNORECASE | re.DOTALL)),
    )
    for token_name, mpat in multiline_mods:
        for m in mpat.finditer(text):
            lineno = text[: m.start()].count("\n") + 1
            msg = f"[FICHIER {rel_label}:{lineno}] Modificateur interdit '{token_name}' détecté en appel multiligne."
            if not any(f"{rel_label}:{lineno}]" in e and token_name in e for e in errors):
                errors.append(msg)


def _check_forbidden_paths_in_text(rel_label: str, text: str, errors: list[str]) -> None:
    patterns = (
        ("archive/", re.compile(r"(?:^|[\s\"'(/\\=,:])archive[/\\]", re.IGNORECASE)),
        ("rework_v228/lot2/", re.compile(r"rework_v228[/\\]lot2(?:[/\\]|$|\b)", re.IGNORECASE)),
        ("lot2_artisan/", re.compile(r"lot2_artisan(?:[/\\]|$|\b)", re.IGNORECASE)),
    )
    for idx, line in enumerate(text.splitlines(), start=1):
        for label, pat in patterns:
            if pat.search(line):
                errors.append(
                    f"[FICHIER {rel_label}:{idx}] Référence interdite vers '{label}' : {line.strip()[:120]}"
                )


class _ScriptASTChecker(ast.NodeVisitor):
    """Analyse AST : imports, partage A/B, loaders dynamiques, toggle `stylized`, `segs <= 10`."""

    def __init__(
        self,
        rel_label: str,
        source: str,
        cand_role: str | None,
        local_module_names: dict[str, Path],
    ) -> None:
        self.rel_label = rel_label
        self.source = source
        self.lines = source.splitlines()
        self.cand_role = cand_role
        self.local_module_names = local_module_names
        self.errors: list[str] = []
        self.imported_local_paths: set[Path] = set()
        self.func_stack: list[tuple[str, bool, int, int]] = []  # (name, is_anatomy, start_line, end_line)

    def _window_has_anatomy(self, lineno: int) -> bool:
        lo = 1
        hi = len(self.lines)
        if self.func_stack:
            _, is_anat, f_start, f_end = self.func_stack[-1]
            if is_anat:
                return True
            lo = max(lo, f_start)
            hi = min(hi, f_end)
        s = max(lo, lineno - 8)
        e = min(hi, lineno + 8)
        snippet = "\n".join(self.lines[s - 1 : e])
        return _has_anatomy_keyword(snippet)

    def _check_cross_cand_ref(self, text: str, lineno: int, kind: str) -> None:
        if not self.cand_role or not text:
            return
        low = text.lower()
        if self.cand_role == "candB":
            if re.search(r"(?<![a-z0-9])(cand_?a|build_canda|build_artisan_canda)(?![a-z0-9])", low):
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{lineno}] Isolement violé : script candB référence '{text[:80]}' ({kind})."
                )
        elif self.cand_role == "candA":
            if re.search(r"(?<![a-z0-9])(cand_?b|build_candb|build_artisan_candb)(?![a-z0-9])", low):
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{lineno}] Isolement violé : script candA référence '{text[:80]}' ({kind})."
                )

    def _record_module_import(self, mod_name: str, lineno: int) -> None:
        if not mod_name:
            return
        parts = mod_name.split(".")
        top = parts[0].lower()
        if top in {"importlib", "runpy"}:
            self.errors.append(
                f"[FICHIER {self.rel_label}:{lineno}] Chargement dynamique interdit ('import {mod_name}')."
            )
            return
        if top == "archive" or any(p in {"lot2", "lot2_artisan"} for p in (s.lower() for s in parts)):
            self.errors.append(
                f"[FICHIER {self.rel_label}:{lineno}] Import interdit depuis '{mod_name}'."
            )
            return
        self._check_cross_cand_ref(mod_name, lineno, "import")

        # Résolution vers modules locaux sous char_dir
        for candidate_key in (mod_name.lower(), parts[-1].lower(), top):
            if candidate_key in ALLOWED_EXTERNAL_UTILITIES:
                return
            if candidate_key in self.local_module_names:
                target_path = self.local_module_names[candidate_key]
                self.imported_local_paths.add(target_path)
                break

    def visit_Import(self, node: ast.Import) -> None:
        for alias in node.names:
            self._record_module_import(alias.name, node.lineno)
        self.generic_visit(node)

    def visit_ImportFrom(self, node: ast.ImportFrom) -> None:
        if node.module:
            self._record_module_import(node.module, node.lineno)
        for alias in node.names:
            self._check_cross_cand_ref(alias.name, node.lineno, "from-import")
            if alias.name.lower() in self.local_module_names:
                self.imported_local_paths.add(self.local_module_names[alias.name.lower()])
            if alias.name in {"import_module", "run_path", "run_module"}:
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{node.lineno}] Chargement dynamique interdit ('{alias.name}')."
                )
        self.generic_visit(node)

    def visit_Name(self, node: ast.Name) -> None:
        self._check_cross_cand_ref(node.id, node.lineno, "identifiant")
        if node.id.lower() in {"importlib", "runpy"}:
            self.errors.append(
                f"[FICHIER {self.rel_label}:{node.lineno}] Référence dynamique interdite '{node.id}'."
            )
        self.generic_visit(node)

    def visit_Attribute(self, node: ast.Attribute) -> None:
        self._check_cross_cand_ref(node.attr, node.lineno, "attribut")
        self.generic_visit(node)

    def visit_Constant(self, node: ast.Constant) -> None:
        if isinstance(node.value, str):
            self._check_cross_cand_ref(node.value, node.lineno, "chaîne/chemin")
            low = node.value.lower().strip()
            if low in {"archive", "lot2_artisan"}:
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{node.lineno}] Référence littérale interdite '{node.value}'."
                )
        self.generic_visit(node)

    def visit_FunctionDef(self, node: ast.FunctionDef) -> None:
        doc = ast.get_docstring(node) or ""
        arg_names = [a.arg for a in (*node.args.posonlyargs, *node.args.args, *node.args.kwonlyargs)]
        is_anatomy = _has_anatomy_keyword(node.name) or _has_anatomy_keyword(doc) or any(
            _has_anatomy_keyword(a) for a in arg_names
        )
        is_bevel = "bevel" in node.name.lower()

        if is_anatomy and not is_bevel:
            # Vérifie les valeurs par défaut des paramètres de segments
            pos_args = list(node.args.posonlyargs) + list(node.args.args)
            pos_defaults = list(node.args.defaults)
            offset = len(pos_args) - len(pos_defaults)
            for idx, dnode in enumerate(pos_defaults):
                aname = pos_args[offset + idx].arg
                if aname.lower() in SEG_PARAM_NAMES:
                    val = _extract_int_const(dnode)
                    if val is not None and val <= 10:
                        self.errors.append(
                            f"[FICHIER {self.rel_label}:{node.lineno}] Définition '{node.name}' "
                            f"dans un contexte visage/doigt avec '{aname}={val}' (<= 10 interdit, >= 16 requis)."
                        )
            for kwarg, dnode in zip(node.args.kwonlyargs, node.args.kw_defaults):
                if kwarg.arg.lower() in SEG_PARAM_NAMES:
                    val = _extract_int_const(dnode)
                    if val is not None and val <= 10:
                        self.errors.append(
                            f"[FICHIER {self.rel_label}:{node.lineno}] Définition '{node.name}' "
                            f"dans un contexte visage/doigt avec '{kwarg.arg}={val}' (<= 10 interdit, >= 16 requis)."
                        )

        # Détecte les paramètres interrupteurs A/B (`stylized` / `is_stylized`)
        for aname in arg_names:
            if aname.lower() in {"stylized", "is_stylized", "use_stylized"}:
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{node.lineno}] Paramètre interrupteur A/B interdit '{aname}' dans '{node.name}'."
                )

        end_line = getattr(node, "end_lineno", node.lineno) or node.lineno
        self.func_stack.append((node.name, is_anatomy, node.lineno, end_line))
        self.generic_visit(node)
        self.func_stack.pop()

    def visit_AsyncFunctionDef(self, node: ast.AsyncFunctionDef) -> None:
        end_line = getattr(node, "end_lineno", node.lineno) or node.lineno
        is_anatomy = _has_anatomy_keyword(node.name)
        self.func_stack.append((node.name, is_anatomy, node.lineno, end_line))
        self.generic_visit(node)
        self.func_stack.pop()

    def visit_Assign(self, node: ast.Assign) -> None:
        for tgt in node.targets:
            if isinstance(tgt, ast.Name):
                tname = tgt.id
                tlow = tname.lower()
                if tlow in {"stylized", "is_stylized", "use_stylized"}:
                    self.errors.append(
                        f"[FICHIER {self.rel_label}:{node.lineno}] Interrupteur A/B interdit '{tname} = ...'."
                    )
                if "bevel" not in tlow:
                    val = _extract_int_const(node.value)
                    if val is not None and val <= 10:
                        is_anat_var = _has_anatomy_keyword(tname) and any(
                            tlow.endswith(s) for s in ("_segs", "_seg", "_segments", "_sides", "_vertices", "_steps")
                        )
                        is_seg_in_ctx = tlow in SEG_PARAM_NAMES and self._window_has_anatomy(node.lineno)
                        if is_anat_var or is_seg_in_ctx:
                            self.errors.append(
                                f"[FICHIER {self.rel_label}:{node.lineno}] Variable de résolution '{tname} = {val}' "
                                f"dans un contexte visage/doigt (<= 10 interdit, >= 16 requis)."
                            )
        self.generic_visit(node)

    def visit_AnnAssign(self, node: ast.AnnAssign) -> None:
        if isinstance(node.target, ast.Name) and node.value is not None:
            tname = node.target.id
            tlow = tname.lower()
            if tlow in {"stylized", "is_stylized", "use_stylized"}:
                self.errors.append(
                    f"[FICHIER {self.rel_label}:{node.lineno}] Interrupteur A/B interdit '{tname} = ...'."
                )
            if "bevel" not in tlow:
                val = _extract_int_const(node.value)
                if val is not None and val <= 10:
                    is_anat_var = _has_anatomy_keyword(tname) and any(
                        tlow.endswith(s) for s in ("_segs", "_seg", "_segments", "_sides", "_vertices", "_steps")
                    )
                    is_seg_in_ctx = tlow in SEG_PARAM_NAMES and self._window_has_anatomy(node.lineno)
                    if is_anat_var or is_seg_in_ctx:
                        self.errors.append(
                            f"[FICHIER {self.rel_label}:{node.lineno}] Variable de résolution '{tname} = {val}' "
                            f"dans un contexte visage/doigt (<= 10 interdit, >= 16 requis)."
                        )
        self.generic_visit(node)

    def visit_Call(self, node: ast.Call) -> None:
        leaf = _call_leaf_name(node.func)
        full = _call_full_name(node.func)
        leaf_low = leaf.lower()
        full_low = full.lower()

        if leaf in DYNAMIC_EXEC_CALLS:
            self.errors.append(
                f"[FICHIER {self.rel_label}:{node.lineno}] Appel dynamique interdit '{full or leaf}(...)'."
            )

        # Opérateurs de remesh / boolean / decimate via bpy.ops / bmesh.ops
        if full_low in {
            "bpy.ops.object.voxel_remesh",
            "bpy.ops.object.quadriflow_remesh",
            "bpy.ops.mesh.intersect_boolean",
            "bmesh.ops.decimate",
        }:
            self.errors.append(
                f"[FICHIER {self.rel_label}:{node.lineno}] Opérateur destructif interdit '{full}(...)'."
            )

        # Vérification segs <= 10 sur appels hors bevel
        if "bevel" not in leaf_low and "bevel" not in full_low:
            call_str_lits = []
            for a in node.args:
                call_str_lits.extend(_expr_str_literals(a))
            for kw in node.keywords:
                call_str_lits.extend(_expr_str_literals(kw.value))
            in_anat = (
                _has_anatomy_keyword(leaf)
                or any(_has_anatomy_keyword(s) for s in call_str_lits)
                or self._window_has_anatomy(node.lineno)
            )
            if in_anat:
                for kw in node.keywords:
                    if kw.arg and kw.arg.lower() in SEG_PARAM_NAMES:
                        val = _extract_int_const(kw.value)
                        if val is not None and val <= 10:
                            self.errors.append(
                                f"[FICHIER {self.rel_label}:{node.lineno}] Appel '{full or leaf}(..., {kw.arg}={val})' "
                                f"dans un contexte visage/doigt (<= 10 interdit, >= 16 requis)."
                            )
                # Primitives Blender avec u_segments / v_segments / vertices / segments <= 10
                if leaf_low in PRIMITIVE_CALL_NAMES:
                    for kw in node.keywords:
                        if kw.arg and kw.arg.lower() in {"vertices", "segments", "u_segments", "v_segments", "ring_count", "major_segments", "minor_segments"}:
                            val = _extract_int_const(kw.value)
                            if val is not None and val <= 10:
                                msg = (
                                    f"[FICHIER {self.rel_label}:{node.lineno}] Primitive '{leaf}' "
                                    f"avec '{kw.arg}={val}' dans un contexte visage/doigt (<= 10 interdit)."
                                )
                                if msg not in self.errors:
                                    self.errors.append(msg)

        self.generic_visit(node)


def check_static_locks(char_dir: str | Path) -> dict[str, Any]:
    """Vérifie toutes les règles statiques (fichiers, isolement, tokens, AST) sous `char_dir`."""
    cdir = Path(char_dir).resolve()
    errors: list[str] = []
    warnings: list[str] = []

    if not cdir.exists() or not cdir.is_dir():
        raise ValueError(f"Dossier personnage introuvable ou invalide : {cdir}")

    char_py_files = sorted(
        p for p in cdir.rglob("*.py") if "__pycache__" not in p.parts
    )

    # Scanne aussi la racine artisan_v3_draft/ si char_dir en est un sous-dossier direct
    draft_root_py: list[Path] = []
    if cdir.parent.name.lower() == "artisan_v3_draft":
        draft_root_py = sorted(
            p for p in cdir.parent.glob("*.py") if p.is_file()
        )

    for p in draft_root_py:
        rel = f"artisan_v3_draft/{p.name}"
        if _is_forbidden_filename(p):
            errors.append(
                f"[RACINE {rel}] Fichier partagé/retouche interdit à la racine artisan_v3_draft : {p.name}"
            )
        txt = p.read_text(encoding="utf-8", errors="replace")
        _check_forbidden_paths_in_text(rel, txt, errors)

    # Index des modules locaux présents dans char_dir
    local_modules: dict[str, Path] = {}
    for p in char_py_files:
        stem_low = p.stem.lower()
        local_modules.setdefault(stem_low, p.resolve())
        rel = p.resolve().relative_to(cdir)
        dotted = ".".join((*rel.parts[:-1], rel.stem)).lower()
        local_modules.setdefault(dotted, p.resolve())

    candA_scripts: list[str] = []
    candB_scripts: list[str] = []
    imported_by_A: set[Path] = set()
    imported_by_B: set[Path] = set()

    for p in char_py_files:
        rel = str(p.resolve().relative_to(cdir)).replace("\\", "/")
        if _is_forbidden_filename(p):
            errors.append(
                f"[FICHIER {rel}] Nom de fichier interdit (*_common.py, *_builder.py, build_retouch.py) : {p.name}"
            )

        role = _classify_candidate(p, cdir)
        if role == "candA":
            candA_scripts.append(rel)
        elif role == "candB":
            candB_scripts.append(rel)

        text = p.read_text(encoding="utf-8", errors="replace")
        _check_forbidden_tokens_in_text(rel, text, errors)
        _check_forbidden_paths_in_text(rel, text, errors)

        try:
            tree = ast.parse(text, filename=str(p))
        except SyntaxError as exc:
            errors.append(f"[FICHIER {rel}:{exc.lineno}] SyntaxError : {exc.msg}")
            continue

        checker = _ScriptASTChecker(rel, text, role, local_modules)
        checker.visit(tree)
        errors.extend(checker.errors)

        if role == "candA":
            imported_by_A.update(checker.imported_local_paths)
        elif role == "candB":
            imported_by_B.update(checker.imported_local_paths)

    shared_between_ab = sorted(
        str(p.relative_to(cdir)).replace("\\", "/")
        for p in (imported_by_A & imported_by_B)
    )
    for sp in shared_between_ab:
        errors.append(
            f"[PARTAGE A/B] Le fichier local '{sp}' est importé à la fois par candA et candB (interdit)."
        )

    return {
        "pass": len(errors) == 0,
        "sha256": compute_self_sha256(),
        "char_dir": str(cdir),
        "blend": None,
        "errors": errors,
        "warnings": warnings,
        "metrics": {
            "static": {
                "char_dir_py_count": len(char_py_files),
                "draft_root_py_count": len(draft_root_py),
                "candA_scripts": candA_scripts,
                "candB_scripts": candB_scripts,
                "shared_between_ab": shared_between_ab,
                "checked_files": [str(p.resolve().relative_to(cdir)).replace("\\", "/") for p in char_py_files],
            }
        },
    }


def _islands(bm: Any) -> list[int]:
    parent = list(range(len(bm.verts)))

    def find(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for e in bm.edges:
        a, b = find(e.verts[0].index), find(e.verts[1].index)
        if a != b:
            parent[a] = b
    roots = [find(i) for i in range(len(bm.verts))]
    remap = {r: n for n, r in enumerate(dict.fromkeys(roots))}
    return [remap[r] for r in roots]


def _target_face_indices_for_segs_check(ob: Any, bm_eval: Any, has_any_specialized_target: bool) -> set[int]:
    """Détermine les indices de faces à inspecter pour la règle géométrique `segs <= 10`."""
    n_faces = len(bm_eval.faces)
    if n_faces == 0:
        return set()

    # 1. Tags explicites via attribut face `region` ou slots matériaux
    tagged_faces: set[int] = set()

    # Attribut string/int `region` sur le mesh évalué (si préservé par depsgraph)
    region_attr = ob.data.attributes.get("region")
    if region_attr is not None and region_attr.domain == "FACE" and len(bm_eval.faces) == len(ob.data.polygons):
        try:
            for i, item in enumerate(region_attr.data):
                val = getattr(item, "value", "")
                if isinstance(val, bytes):
                    val = val.decode("utf-8", errors="ignore")
                if isinstance(val, str) and _has_geo_tag(val):
                    tagged_faces.add(i)
        except Exception:
            pass

    # Slots matériaux contenant eye / eyelid / lip / brow / finger / thumb / hand / glove
    flagged_mat_indices = {
        idx
        for idx, slot in enumerate(ob.material_slots)
        if slot.material is not None and _has_geo_tag(slot.material.name)
    }
    if flagged_mat_indices:
        for f in bm_eval.faces:
            if f.material_index in flagged_mat_indices:
                tagged_faces.add(f.index)

    if tagged_faces:
        return tagged_faces

    # 2. Plantes multi-organes : Organ_Core (tête) et Organ_Limbs (bras/mains/doigts)
    ob_low = ob.name.lower()
    if ob_low in {"organ_core", "organ_limbs"} or _has_geo_tag(ob.name):
        return {f.index for f in bm_eval.faces}

    # 3. Zombies / maillages skinnés : poids d'os Head ou extrémité distale LowerArm.L/.R
    vg_names = {g.name: g.index for g in ob.vertex_groups}
    deform_groups = {"Head", "LowerArm.L", "LowerArm.R"} & set(vg_names.keys())
    if deform_groups and len(bm_eval.verts) == len(ob.data.vertices):
        selected_verts: set[int] = set()
        if "Head" in vg_names:
            h_idx = vg_names["Head"]
            for v in ob.data.vertices:
                if any(g.group == h_idx and g.weight > 0.25 for g in v.groups):
                    selected_verts.add(v.index)

        for side in ("L", "R"):
            lower_name = f"LowerArm.{side}"
            upper_name = f"UpperArm.{side}"
            if lower_name not in vg_names:
                continue
            l_idx = vg_names[lower_name]
            lower_verts = [
                v.index
                for v in ob.data.vertices
                if any(g.group == l_idx and g.weight > 0.25 for g in v.groups)
            ]
            if not lower_verts:
                continue
            lower_center = sum((bm_eval.verts[vi].co for vi in lower_verts), Vector((0.0, 0.0, 0.0))) / len(lower_verts)
            if upper_name in vg_names:
                u_idx = vg_names[upper_name]
                upper_verts = [
                    v.index
                    for v in ob.data.vertices
                    if any(g.group == u_idx and g.weight > 0.25 for g in v.groups)
                ]
            else:
                upper_verts = []
            if upper_verts:
                upper_center = sum((bm_eval.verts[vi].co for vi in upper_verts), Vector((0.0, 0.0, 0.0))) / len(upper_verts)
                axis = lower_center - upper_center
                if axis.length > 1e-5:
                    axis.normalize()
                    projs = [bm_eval.verts[vi].co.dot(axis) for vi in lower_verts]
                    p_min, p_max = min(projs), max(projs)
                    cutoff = p_min + 0.45 * (p_max - p_min)
                    for vi, pr in zip(lower_verts, projs):
                        if pr >= cutoff:
                            selected_verts.add(vi)
                else:
                    selected_verts.update(lower_verts)
            else:
                selected_verts.update(lower_verts)

        if selected_verts:
            return {
                f.index
                for f in bm_eval.faces
                if any(v.index in selected_verts for v in f.verts)
            }

    # 4. Fallback si `Mesh_Body` sans vertex groups (ou scène de test sans organes nommés)
    if ob_low == "mesh_body" or not has_any_specialized_target:
        return {f.index for f in bm_eval.faces}

    return set()


def _detect_low_seg_geometry(ob: Any, bm_eval: Any, target_face_indices: set[int]) -> list[dict[str, Any]]:
    """Détecte les pôles UV-sphères/caps et boucles tubulaires `<= 10` côtés sur les zones ciblées."""
    if not target_face_indices:
        return []

    findings: list[dict[str, Any]] = []
    target_verts = {v.index for fi in target_face_indices for v in bm_eval.faces[fi].verts}
    target_edges = {e.index for fi in target_face_indices for e in bm_eval.faces[fi].edges}

    # 1. Pôles UV-sphères / cônes / capsules triangulées (5 <= valence <= 10, toutes faces incidentes triangles)
    reported_pole_clusters: list[Vector] = []
    for v in bm_eval.verts:
        if v.index not in target_verts:
            continue
        deg = len(v.link_edges)
        if not (5 <= deg <= 10):
            continue
        if len(v.link_faces) != deg:
            continue
        if not all(len(f.verts) == 3 for f in v.link_faces):
            continue
        # Vérifie que la couronne voisine est reliée en cycle manifold (vrai pôle de sphère/cap)
        ring_verts = [e.other_vert(v) for e in v.link_edges]
        if any(len(rv.link_edges) < 3 for rv in ring_verts):
            continue
        # Ignore les tout petits rivets/boutons < 4 mm de rayon si nécessaire? Non, un œil miniature ferait ~8-20 mm
        # Vérifie surtout que les voisins forment une vraie couronne autour du pôle (non coplanaire plat? une sphère/cône a du relief,
        # mais même un cap plat de tube 8 côtés a ses voisins sur un cercle régulier de rayon > 1.5 mm).
        radii = [(rv.co - v.co).length for rv in ring_verts]
        if max(radii) < 1e-4:
            continue
        pos = v.co.copy()
        # Regroupe pôles très proches pour éviter le spam sur un même objet
        if any((pos - c).length < 0.008 for c in reported_pole_clusters):
            continue
        reported_pole_clusters.append(pos)
        findings.append(
            {
                "kind": "pole_fan",
                "object": ob.name,
                "sides": deg,
                "pos": [round(pos.x, 4), round(pos.y, 4), round(pos.z, 4)],
            }
        )

    # 2. Boucles d'arêtes tubulaires fermées (quad edge-loops de longueur 5 <= L <= 10)
    visited_edges: set[int] = set()
    reported_loop_centers: list[Vector] = []
    for start_e in bm_eval.edges:
        if start_e.index not in target_edges or start_e.index in visited_edges:
            continue
        if len(start_e.link_faces) != 2:
            continue
        if not all(len(f.verts) == 4 for f in start_e.link_faces):
            continue

        # Marche edge-loop le long d'une bande de quads
        loop_edges: list[Any] = [start_e]
        loop_verts: list[Any] = [start_e.verts[0], start_e.verts[1]]
        cur_e = start_e
        cur_v = start_e.verts[1]
        closed = False

        for _ in range(12):
            if len(cur_v.link_edges) != 4 or not all(len(f.verts) == 4 for f in cur_v.link_faces):
                break
            cur_faces = set(cur_e.link_faces)
            next_e = None
            for cand_e in cur_v.link_edges:
                if cand_e == cur_e:
                    continue
                if not (set(cand_e.link_faces) & cur_faces):
                    next_e = cand_e
                    break
            if next_e is None or len(next_e.link_faces) != 2:
                break
            if next_e == start_e:
                closed = True
                break
            if next_e in loop_edges:
                break
            next_v = next_e.other_vert(cur_v)
            loop_edges.append(next_e)
            loop_verts.append(next_v)
            cur_e = next_e
            cur_v = next_v

        if not closed:
            continue
        for e in loop_edges:
            visited_edges.add(e.index)

        n_sides = len(loop_edges)
        if not (5 <= n_sides <= 10):
            continue
        # Exclut la dernière répétition du sommet de départ si fermé
        pts = [v.co for v in loop_verts[:-1]]
        if len(pts) != n_sides:
            continue
        center = sum(pts, Vector((0.0, 0.0, 0.0))) / n_sides
        radii = [(p - center).length for p in pts]
        mean_r = sum(radii) / n_sides
        if mean_r < 0.002 or mean_r > 0.22:
            continue
        # Vérifie la quasi-planarité et le caractère circulaire/elliptique de la section
        # Normale moyenne de Newells
        normal = Vector((0.0, 0.0, 0.0))
        for i in range(n_sides):
            a = pts[i] - center
            b = pts[(i + 1) % n_sides] - center
            normal += a.cross(b)
        if normal.length < 1e-8:
            continue
        normal.normalize()
        plane_err = max(abs((p - center).dot(normal)) for p in pts)
        if plane_err > 0.30 * mean_r:
            continue
        # Vérifie la progression angulaire totale (~ 2*pi) autour de `normal`
        total_ang = 0.0
        for i in range(n_sides):
            a = pts[i] - center
            b = pts[(i + 1) % n_sides] - center
            a_p = a - normal * a.dot(normal)
            b_p = b - normal * b.dot(normal)
            if a_p.length < 1e-6 or b_p.length < 1e-6:
                total_ang = 0.0
                break
            a_p.normalize()
            b_p.normalize()
            ang = math.atan2(normal.dot(a_p.cross(b_p)), max(-1.0, min(1.0, a_p.dot(b_p))))
            total_ang += ang
        if abs(abs(total_ang) - 2.0 * math.pi) > 0.65:
            continue
        if any((center - c).length < 0.012 for c in reported_loop_centers):
            continue
        reported_loop_centers.append(center)
        findings.append(
            {
                "kind": "tubular_loop",
                "object": ob.name,
                "sides": n_sides,
                "pos": [round(center.x, 4), round(center.y, 4), round(center.z, 4)],
            }
        )

    return findings


def check_blend_locks(
    blend_path: str | Path | None = None,
    objects: list[str] | None = None,
) -> dict[str, Any]:
    """Vérifie la géométrie évaluée (hors ARMATURE), `qa_check(profile="roblox")` et `segs <= 10` dans Blender."""
    if bpy is None or bmesh is None or Vector is None:
        raise RuntimeError("check_blend_locks() doit être exécuté dans Blender (bpy requis).")

    errors: list[str] = []
    warnings: list[str] = []

    resolved_blend: str | None = None
    if blend_path is not None:
        bp = Path(blend_path).resolve()
        if not bp.exists() or not bp.is_file():
            raise FileNotFoundError(f"Fichier .blend introuvable : {bp}")
        cur_fp = Path(bpy.data.filepath).resolve() if bpy.data.filepath else None
        if cur_fp != bp:
            status = bpy.ops.wm.open_mainfile(filepath=str(bp))
            if status != {"FINISHED"}:
                raise RuntimeError(f"Impossible d'ouvrir {bp} : {sorted(status)}")
        resolved_blend = str(bp)
    elif bpy.data.filepath:
        resolved_blend = str(Path(bpy.data.filepath).resolve())

    if bpy.context.mode != "OBJECT":
        try:
            bpy.ops.object.mode_set(mode="OBJECT")
        except Exception:
            pass

    if objects is not None:
        missing = [n for n in objects if n not in bpy.data.objects]
        if missing:
            raise KeyError(f"Objets Blender introuvables : {missing}")
        mesh_obs = [bpy.data.objects[n] for n in objects if bpy.data.objects[n].type == "MESH"]
    else:
        mesh_obs = [
            o
            for o in bpy.context.scene.objects
            if o.type == "MESH"
            and not any(c.name in {"QA_Stage", "STUDIO", "glTF_not_exported"} for c in o.users_collection)
        ]

    if not mesh_obs:
        errors.append("[BLEND] Aucun objet MESH trouvé dans la scène à inspecter.")
        return {
            "pass": False,
            "sha256": compute_self_sha256(),
            "char_dir": "",
            "blend": resolved_blend,
            "errors": errors,
            "warnings": warnings,
            "metrics": {"blend": {"objects": {}, "qa_check": None}},
        }

    # Détecte si la scène utilise des objets spécialisés (Organ_Core/Limbs, Mesh_Body, tags)
    has_specialized = any(
        o.name.lower() in {"organ_core", "organ_limbs", "mesh_body"}
        or _has_geo_tag(o.name)
        or any(s.material is not None and _has_geo_tag(s.material.name) for s in o.material_slots)
        or any(g.name in {"Head", "LowerArm.L", "LowerArm.R"} for g in o.vertex_groups)
        for o in mesh_obs
    )

    per_obj_metrics: dict[str, Any] = {}

    # Désactive temporairement les modificateurs ARMATURE pour contrôler la géométrie en rest-pose
    saved_armatures: list[tuple[Any, bool, bool]] = []
    try:
        for ob in mesh_obs:
            for md in ob.modifiers:
                if md.type == "ARMATURE":
                    saved_armatures.append((md, md.show_viewport, md.show_render))
                    md.show_viewport = False
                    md.show_render = False
        bpy.context.view_layer.update()
        deps = bpy.context.evaluated_depsgraph_get()

        for ob in mesh_obs:
            bm = bmesh.new()
            bm.from_object(ob, deps)
            bm.transform(ob.matrix_world)
            if ob.matrix_world.determinant() < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
            bm.verts.ensure_lookup_table()
            bm.edges.ensure_lookup_table()
            bm.faces.ensure_lookup_table()

            ecount = Counter(len(e.link_faces) for e in bm.edges)
            boundary_edges = ecount.get(1, 0)
            nonmanifold_edges = sum(c for k, c in ecount.items() if k > 2)
            wire_edges = ecount.get(0, 0)
            loose_verts = sum(1 for v in bm.verts if not v.link_edges)
            ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
            degenerate_faces = sum(1 for f in bm.faces if f.calc_area() < 1e-10)
            directed = Counter(
                (loop.vert.index, loop.link_loop_next.vert.index)
                for f in bm.faces
                for loop in f.loops
            )
            inconsistent_normals_edges = sum(1 for c in directed.values() if c > 1)

            isl = _islands(bm)
            n_isl = max(isl) + 1 if isl else 0
            closed = defaultdict(lambda: True)
            for e in bm.edges:
                if len(e.link_faces) != 2:
                    closed[isl[e.verts[0].index]] = False
            vol = defaultdict(float)
            bm_t = bm.copy()
            bmesh.ops.triangulate(bm_t, faces=bm_t.faces[:])
            bm_t.verts.ensure_lookup_table()
            ref: dict[int, Any] = {}
            for v in bm.verts:
                ref.setdefault(isl[v.index], v.co.copy())
            for f in bm_t.faces:
                g = isl[f.verts[0].index]
                o_pt = ref[g]
                a, b, c = (v.co - o_pt for v in f.verts)
                vol[g] += a.dot(b.cross(c)) / 6.0
            bm_t.free()
            inside_out_islands = sum(1 for g in range(n_isl) if closed[g] and vol[g] < -1e-9)

            # Vérification géométrique segs <= 10 sur les zones visage / doigts
            target_faces = _target_face_indices_for_segs_check(ob, bm, has_specialized)
            low_seg_findings = _detect_low_seg_geometry(ob, bm, target_faces)

            tris_count = sum(max(0, len(f.verts) - 2) for f in bm.faces)
            per_obj_metrics[ob.name] = {
                "verts": len(bm.verts),
                "faces": len(bm.faces),
                "tris": tris_count,
                "boundary_edges": boundary_edges,
                "nonmanifold_edges": nonmanifold_edges,
                "wire_edges": wire_edges,
                "loose_verts": loose_verts,
                "inside_out_islands": inside_out_islands,
                "inconsistent_normals_edges": inconsistent_normals_edges,
                "ngons": ngons,
                "degenerate_faces": degenerate_faces,
                "segs_le_10_findings": low_seg_findings,
            }
            bm.free()

            if per_obj_metrics[ob.name]["faces"] == 0:
                errors.append(f"[BMESH {ob.name}] Maillage vide (0 face).")
            if boundary_edges > 0:
                errors.append(f"[BMESH {ob.name}] boundary_edges={boundary_edges} (trou ou coque ouverte interdit).")
            if nonmanifold_edges > 0:
                errors.append(f"[BMESH {ob.name}] nonmanifold_edges={nonmanifold_edges} (interdit).")
            if wire_edges > 0 or loose_verts > 0:
                errors.append(f"[BMESH {ob.name}] wire_edges={wire_edges}, loose_verts={loose_verts} (interdit).")
            if inside_out_islands > 0:
                errors.append(f"[BMESH {ob.name}] inside_out_islands={inside_out_islands} (normales inversées interdites).")
            if inconsistent_normals_edges > 0:
                errors.append(
                    f"[BMESH {ob.name}] inconsistent_normals_edges={inconsistent_normals_edges} (normales incohérentes)."
                )
            if ngons > 0:
                errors.append(f"[BMESH {ob.name}] ngons={ngons} (n-gones interdits).")
            if degenerate_faces > 0:
                errors.append(f"[BMESH {ob.name}] degenerate_faces={degenerate_faces} (faces dégénérées interdites).")

            for fd in low_seg_findings:
                errors.append(
                    f"[GEO SEGS<=10 {fd['object']}] {fd['kind']} détecté à pos={fd['pos']} "
                    f"avec {fd['sides']} côtés (<= 10 interdit, >= 16 requis)."
                )
    finally:
        for md, sv, sr in saved_armatures:
            md.show_viewport = sv
            md.show_render = sr
        bpy.context.view_layer.update()

    # Exécution de qa_check(profile="roblox")
    if str(QA_SCRIPTS_DIR) not in sys.path:
        sys.path.insert(0, str(QA_SCRIPTS_DIR))
    import qa_check  # type: ignore

    mesh_names = [o.name for o in mesh_obs]
    qa = qa_check.run(objects=mesh_names, profile="roblox")
    floating = qa.get("floating", [])
    if floating:
        errors.append(f"[QA_CHECK] {len(floating)} morceau(x) flottant(s) détecté(s) : {floating[:5]}")
    if not qa.get("pass", False):
        for qerr in qa.get("errors", []):
            errors.append(f"[QA_CHECK] {qerr}")
        if not qa.get("errors"):
            errors.append("[QA_CHECK] profile='roblox' a échoué (pass=False).")
    warnings.extend(f"[QA_CHECK] {w}" for w in qa.get("warnings", []))

    return {
        "pass": len(errors) == 0,
        "sha256": compute_self_sha256(),
        "char_dir": "",
        "blend": resolved_blend,
        "errors": errors,
        "warnings": warnings,
        "metrics": {
            "blend": {
                "objects": per_obj_metrics,
                "qa_check": {
                    "pass": qa.get("pass"),
                    "ground_z": qa.get("ground_z"),
                    "floating": floating,
                    "zfighting": qa.get("zfighting", []),
                    "errors": qa.get("errors", []),
                    "warnings": qa.get("warnings", []),
                },
            }
        },
    }


def run_all_locks(
    char_dir: str | Path,
    blend_path: str | Path | None = None,
    raise_on_fail: bool = False,
) -> dict[str, Any]:
    """Exécute les verrous statiques puis (si dans Blender ou si blend_path donné) les verrous .blend."""
    static_res = check_static_locks(char_dir)
    errors = list(static_res["errors"])
    warnings = list(static_res["warnings"])
    metrics = dict(static_res["metrics"])
    resolved_blend: str | None = None

    should_check_blend = blend_path is not None or (bpy is not None and bool(bpy.data.filepath))
    if should_check_blend:
        blend_res = check_blend_locks(blend_path=blend_path)
        resolved_blend = blend_res["blend"]
        errors.extend(blend_res["errors"])
        warnings.extend(blend_res["warnings"])
        metrics.update(blend_res["metrics"])

    result = {
        "pass": len(errors) == 0,
        "sha256": compute_self_sha256(),
        "char_dir": static_res["char_dir"],
        "blend": resolved_blend,
        "errors": errors,
        "warnings": warnings,
        "metrics": metrics,
    }
    if raise_on_fail and not result["pass"]:
        raise RuntimeError(
            f"Échec du script cadenas ({len(errors)} erreur(s)) :\n" + "\n".join(errors[:20])
        )
    return result


def _parse_cli_args() -> argparse.Namespace:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
    parser = argparse.ArgumentParser(
        prog="check_artisan_locks.py",
        description="Script Cadenas Mode Artisan (Étape 0) — vérifie statiquement et géométriquement un personnage.",
    )
    parser.add_argument(
        "--char-dir",
        required=True,
        help="Racine personnage sous artisan_v3_draft/<Character> (contient candA/ et candB/).",
    )
    parser.add_argument(
        "--blend",
        default=None,
        help="Chemin du fichier .blend à auditer (optionnel sous Blender si déjà passé avec -b).",
    )
    parser.add_argument(
        "--json-out",
        default=None,
        help="Chemin optionnel où écrire le rapport JSON complet.",
    )
    return parser.parse_args(argv)


def main() -> int:
    args = _parse_cli_args()
    cdir = Path(args.char_dir)
    if not cdir.exists() or not cdir.is_dir():
        err_payload = {
            "pass": False,
            "sha256": compute_self_sha256(),
            "char_dir": str(cdir),
            "blend": args.blend,
            "errors": [f"Argument --char-dir invalide ou inexistant : {cdir}"],
            "warnings": [],
            "metrics": {},
        }
        print(json.dumps(err_payload, ensure_ascii=False, indent=2))
        return 2

    if args.blend is not None:
        bp = Path(args.blend)
        if not bp.exists() or not bp.is_file():
            err_payload = {
                "pass": False,
                "sha256": compute_self_sha256(),
                "char_dir": str(cdir.resolve()),
                "blend": str(bp),
                "errors": [f"Argument --blend invalide ou inexistant : {bp}"],
                "warnings": [],
                "metrics": {},
            }
            print(json.dumps(err_payload, ensure_ascii=False, indent=2))
            return 2

    try:
        report = run_all_locks(char_dir=cdir, blend_path=args.blend, raise_on_fail=False)
    except Exception as exc:
        report = {
            "pass": False,
            "sha256": compute_self_sha256(),
            "char_dir": str(cdir.resolve()),
            "blend": args.blend,
            "errors": [f"{type(exc).__name__}: {exc}"],
            "warnings": [],
            "metrics": {},
        }

    out_text = json.dumps(report, ensure_ascii=False, indent=2)
    if args.json_out:
        out_path = Path(args.json_out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(out_text, encoding="utf-8")

    print(out_text, flush=True)
    return 0 if report["pass"] else 1


if __name__ == "__main__":
    sys.exit(main())
