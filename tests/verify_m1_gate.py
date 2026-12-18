"""
Test boite noire du Milestone M1 (Archive v206, Inventaire References, Audit 56, Suppression _CategorySocle, Lint/Format).
Usage :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" tests/verify_m1_gate.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from _gate_common import (  # noqa: E402
    PLANTS_21,
    WEEDS_10,
    WEED_ALIASES_4,
    WORKSPACE_ROOT,
    ZOMBIES_25,
    GateCheckRunner,
    check_archive_v206,
    check_protected_backups,
    find_missing_tokens,
    run_selene_and_stylua,
    strip_luau_comments,
)


def check_docs_m1(runner: GateCheckRunner) -> None:
    inv_path = WORKSPACE_ROOT / "docs" / "INVENTAIRE_REFERENCES_V206.md"
    if inv_path.is_file() and inv_path.stat().st_size > 200:
        inv_txt = inv_path.read_text(encoding="utf-8", errors="replace")
        missing_p = find_missing_tokens(inv_txt, PLANTS_21)
        missing_z = find_missing_tokens(inv_txt, ZOMBIES_25)
        missing_w = find_missing_tokens(inv_txt, WEEDS_10)
        ok = len(missing_p) == 0 and len(missing_z) == 0 and len(missing_w) == 0
        detail = (
            "all 21P/25Z/10H covered"
            if ok
            else f"missing P={missing_p}, Z={missing_z}, H={missing_w}"
        )
        runner.record("Docs: INVENTAIRE_REFERENCES_V206.md covers 21P+25Z+10H", ok, detail)
    else:
        runner.record("Docs: INVENTAIRE_REFERENCES_V206.md exists", False, str(inv_path))

    audit_path = WORKSPACE_ROOT / "docs" / "AUDIT_QUALITE_56_V206.md"
    if audit_path.is_file() and audit_path.stat().st_size > 500:
        audit_txt = audit_path.read_text(encoding="utf-8", errors="replace")
        missing_p = find_missing_tokens(audit_txt, PLANTS_21)
        missing_z = find_missing_tokens(audit_txt, ZOMBIES_25)
        missing_w = find_missing_tokens(audit_txt, WEEDS_10)
        missing_aliases = find_missing_tokens(audit_txt, WEED_ALIASES_4)
        has_weed_cmp = all(
            kw in audit_txt.lower() for kw in ("weedzone", "taille", "stud")
        ) and len(missing_aliases) == 0

        # Verifie qu'il existe une table avec au moins 56 lignes de donnees (rang 1..56, avec ou sans gras Markdown)
        table_rows = [
            line
            for line in audit_txt.splitlines()
            if re.match(r"^\|\s*(?:\*\*)?\d+(?:\*\*)?\s*\|", line.strip())
        ]
        ok_roster = len(missing_p) == 0 and len(missing_z) == 0 and len(missing_w) == 0
        runner.record(
            "Docs: AUDIT_QUALITE_56_V206.md covers 21P+25Z+10H",
            ok_roster,
            "all 56 covered"
            if ok_roster
            else f"missing P={missing_p}, Z={missing_z}, H={missing_w}",
        )
        runner.record(
            "Docs: AUDIT_QUALITE_56_V206.md ranked table >= 56 rows",
            len(table_rows) >= 56,
            f"found {len(table_rows)} ranked rows",
        )
        runner.record(
            "Docs: AUDIT_QUALITE_56_V206.md weed size comparison section",
            has_weed_cmp,
            f"aliases_missing={missing_aliases}, weedzone_cmp={has_weed_cmp}",
        )
    else:
        runner.record("Docs: AUDIT_QUALITE_56_V206.md exists", False, str(audit_path))


def check_category_socle_removed(runner: GateCheckRunner) -> None:
    ar_path = WORKSPACE_ROOT / "src" / "shared" / "AssetRegistry.luau"
    ar_raw = ar_path.read_text(encoding="utf-8", errors="replace")
    ar_code = strip_luau_comments(ar_raw)

    forbidden_tokens = (
        "_CategorySocle",
        "_CategorySocleWeld",
        "_CategoryAmbientAttachment",
        "_CategoryAmbientFX",
        "CategoryAmbientVFX",
        "VFXAssets.MeshNames.CategorySocle",
    )
    found_forbidden = [tok for tok in forbidden_tokens if tok in ar_code]
    runner.record(
        "AssetRegistry.luau: no _CategorySocle / _CategoryAmbientFX creation",
        len(found_forbidden) == 0,
        f"forbidden tokens in active code: {found_forbidden}" if found_forbidden else "clean",
    )

    has_apply = "function AssetRegistry.ApplyGeneVisuals" in ar_code
    has_remove_gene = 'removeExistingOverlays(model, "_Gene")' in ar_code
    has_remove_cat = 'removeExistingOverlays(model, "_Category")' in ar_code
    has_attrs = (
        'SetAttribute("Element"' in ar_code
        and 'SetAttribute("TraitSpecial"' in ar_code
        and 'SetAttribute("Category"' in ar_code
    )
    runner.record(
        "AssetRegistry.luau: ApplyGeneVisuals preserves removeExistingOverlays & attributes",
        has_apply and has_remove_gene and has_remove_cat and has_attrs,
        f"apply={has_apply}, rmGene={has_remove_gene}, rmCat={has_remove_cat}, attrs={has_attrs}",
    )

    # Verification contractuelle VFXManager.luau & VFXAssets.luau
    vfx_mgr_code = strip_luau_comments(
        (WORKSPACE_ROOT / "src" / "client" / "modules" / "VFXManager.luau").read_text(
            encoding="utf-8", errors="replace"
        )
    )
    mgr_intact = (
        "refreshAllCategoryAmbientEmitters" in vfx_mgr_code
        and 'CollectionService:GetTagged("CategoryAmbientVFX")' in vfx_mgr_code
        and 'CollectionService:GetInstanceAddedSignal("CategoryAmbientVFX")' in vfx_mgr_code
        and "_CategorySocle" not in vfx_mgr_code
    )
    runner.record("VFXManager.luau: CategoryAmbientVFX listeners intact & no _CategorySocle ref", mgr_intact)

    vfx_assets_code = strip_luau_comments(
        (WORKSPACE_ROOT / "src" / "shared" / "VFXAssets.luau").read_text(
            encoding="utf-8", errors="replace"
        )
    )
    assets_intact = (
        'CategorySocle = "VFXMesh_CategorySocle"' in vfx_assets_code
        and "function VFXAssets.GetMeshTemplate" in vfx_assets_code
        and "function VFXAssets.GetAllAssetIds" in vfx_assets_code
    )
    runner.record("VFXAssets.luau: contract & v206 CategorySocle template name preserved", assets_intact)


def main() -> int:
    runner = GateCheckRunner("M1 Gate Verification")
    check_protected_backups(runner)
    check_archive_v206(runner)
    check_docs_m1(runner)
    check_category_socle_removed(runner)
    run_selene_and_stylua(runner)
    return runner.summarize()


if __name__ == "__main__":
    sys.exit(main())
