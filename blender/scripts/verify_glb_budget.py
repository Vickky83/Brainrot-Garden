"""
Vérificateur automatique de budget triangles, alignement, matériaux et images des exports .glb.
Usage :
  python verify_glb_budget.py calibration
  python verify_glb_budget.py step22
  python verify_glb_budget.py --profile quality_pass <export_dir_or_file> [--kind plant|zombie|weed]
  python verify_glb_budget.py --profile rework_v228 <export_dir_or_file> [--kind plant|zombie|weed]
"""

import argparse
import json
import os
import struct
import sys

STUD_TO_M = 0.28
MIN_ORGAN_TRIS = 400
MAX_ORGAN_TRIS = 900
MAX_FULL_TRIS = 4500

QUALITY_PASS_BUDGETS = {
    "plant": {"min_tris": 5000, "max_tris": 9000, "organ_min": 450, "organ_max": 2600},
    "zombie": {"min_tris": 6000, "max_tris": 11000, "boss_max_tris": 15000},
    "weed": {"min_tris": 3000, "max_tris": 7000},
}

REWORK_V228_BUDGETS = {
    "plant": {"min_tris": 6000, "max_tris": 12000, "organ_min": 450, "organ_max": 3600},
    "zombie": {"min_tris": 8000, "max_tris": 15000, "boss_max_tris": 24000},
    "weed": {"min_tris": 4000, "max_tris": 9000},
}

BASE_EXPORTS_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "exports"))


def read_glb(filepath: str):
    with open(filepath, "rb") as f:
        header = f.read(12)
        magic, version, length = struct.unpack("<III", header)
        if magic != 0x46546C67:
            raise ValueError(f"{filepath}: not a valid GLB file")

        json_data = None
        bin_data = b""
        while f.tell() < length:
            chunk_header = f.read(8)
            if len(chunk_header) < 8:
                break
            chunk_len, chunk_type = struct.unpack("<II", chunk_header)
            chunk_bytes = f.read(chunk_len)
            if chunk_type == 0x4E4F534A:  # JSON
                json_data = json.loads(chunk_bytes.decode("utf-8"))
            elif chunk_type == 0x004E4942:  # BIN
                bin_data = chunk_bytes
        return json_data, bin_data


def inspect_glb(filepath: str):
    gltf, _ = read_glb(filepath)
    meshes = gltf.get("meshes", [])
    accessors = gltf.get("accessors", [])
    materials = gltf.get("materials", [])
    images = gltf.get("images", [])

    total_tris = 0
    per_mesh = []
    min_bounds = [float("inf"), float("inf"), float("inf")]
    max_bounds = [float("-inf"), float("-inf"), float("-inf")]

    node_translations = {}
    for node in gltf.get("nodes", []):
        if "mesh" in node:
            tr = node.get("translation", [0.0, 0.0, 0.0])
            node_translations[node["mesh"]] = tr

    for mesh_idx, mesh in enumerate(meshes):
        tr = node_translations.get(mesh_idx, [0.0, 0.0, 0.0])
        m_tris = 0
        m_min = [float("inf"), float("inf"), float("inf")]
        m_max = [float("-inf"), float("-inf"), float("-inf")]
        for prim in mesh.get("primitives", []):
            if "indices" in prim:
                idx_acc = accessors[prim["indices"]]
                m_tris += int(idx_acc["count"] // 3)
            else:
                pos_acc = accessors[prim["attributes"]["POSITION"]]
                m_tris += int(pos_acc["count"] // 3)

            pos_acc = accessors[prim["attributes"]["POSITION"]]
            if "min" in pos_acc and "max" in pos_acc:
                for axis in range(3):
                    lo = pos_acc["min"][axis] + tr[axis]
                    hi = pos_acc["max"][axis] + tr[axis]
                    min_bounds[axis] = min(min_bounds[axis], lo)
                    max_bounds[axis] = max(max_bounds[axis], hi)
                    m_min[axis] = min(m_min[axis], lo)
                    m_max[axis] = max(m_max[axis], hi)
        total_tris += m_tris
        per_mesh.append({
            "name": mesh.get("name", f"mesh_{mesh_idx}"),
            "tris": m_tris,
            "minX_m": m_min[0],
            "maxX_m": m_max[0],
            "minY_m": m_min[1],
            "maxY_m": m_max[1],
        })

    mat_info = []
    for mat in materials:
        pbr = mat.get("pbrMetallicRoughness", {})
        mat_info.append({
            "name": mat.get("name", "unnamed"),
            "hasBaseColorTexture": "baseColorTexture" in pbr,
            "baseColorFactor": pbr.get("baseColorFactor"),
            "hasEmissiveTexture": "emissiveTexture" in mat,
            "emissiveFactor": mat.get("emissiveFactor"),
        })

    height_m = max_bounds[1] - min_bounds[1] if meshes else 0.0
    skins = gltf.get("skins", [])
    nodes = gltf.get("nodes", [])
    return {
        "file": os.path.basename(filepath),
        "path": filepath,
        "meshes": len(meshes),
        "per_mesh": per_mesh,
        "images": len(images),
        "skins": len(skins),
        "joints_count": len(skins[0].get("joints", [])) if skins else 0,
        "nodes_count": len(nodes),
        "tris": total_tris,
        "minY_m": min_bounds[1],
        "maxY_m": max_bounds[1],
        "height_studs": round(height_m / STUD_TO_M, 3),
        "minX_m": min_bounds[0],
        "maxX_m": max_bounds[0],
        "materials": mat_info,
    }


def check_calibration(export_dir: str):
    expected_organs = [
        "Base_CalibrationWitness.glb",
        "Stem_CalibrationWitness.glb",
        "Core_CalibrationWitness.glb",
        "Head_CalibrationWitness.glb",
        "Limbs_CalibrationWitness.glb",
        "Hat_CalibrationWitness.glb",
    ]
    full_file = "CalibrationWitness_Full.glb"
    errors, results = [], []

    for fname in expected_organs:
        path = os.path.join(export_dir, fname)
        if not os.path.isfile(path):
            errors.append(f"Missing export: {fname}")
            continue
        info = inspect_glb(path)
        results.append(info)
        if info["meshes"] < 1:
            errors.append(f"{fname}: expected >= 1 mesh")
        if not (MIN_ORGAN_TRIS <= info["tris"] <= MAX_ORGAN_TRIS):
            errors.append(f"{fname}: tris={info['tris']} outside [{MIN_ORGAN_TRIS}, {MAX_ORGAN_TRIS}]")
        if len(info["materials"]) < 1:
            errors.append(f"{fname}: missing material")
        if fname == "Head_CalibrationWitness.glb" and not (info["maxX_m"] > abs(info["minX_m"]) + 0.05):
            errors.append(f"{fname}: +X snout asymmetry failed")

    full_path = os.path.join(export_dir, full_file)
    if not os.path.isfile(full_path):
        errors.append(f"Missing full export: {full_file}")
    else:
        full_info = inspect_glb(full_path)
        results.append(full_info)
        if full_info["meshes"] != 6 or full_info["tris"] >= MAX_FULL_TRIS or abs(full_info["minY_m"]) > 0.01:
            errors.append(f"{full_file}: failed budget or alignment checks")
    return results, errors


def check_species_pack(export_dir: str, species_list):
    organ_prefixes = ["Base", "Stem", "Core", "Head", "Limbs", "Hat"]
    errors, results = [], []

    for species in species_list:
        for prefix in organ_prefixes:
            fname = f"{prefix}_{species}.glb"
            path = os.path.join(export_dir, fname)
            if not os.path.isfile(path):
                errors.append(f"Missing export: {fname}")
                continue
            info = inspect_glb(path)
            results.append(info)
            if info["meshes"] < 1:
                errors.append(f"{fname}: expected >= 1 mesh")
            if not (MIN_ORGAN_TRIS <= info["tris"] <= MAX_ORGAN_TRIS):
                errors.append(f"{fname}: tris={info['tris']} outside [{MIN_ORGAN_TRIS}, {MAX_ORGAN_TRIS}]")
            if info["images"] < 1:
                errors.append(f"{fname}: missing embedded PNG texture image")
            if prefix == "Head" and not (info["maxX_m"] > abs(info["minX_m"]) + 0.02):
                errors.append(f"{fname}: +X forward asymmetry failed (minX={info['minX_m']:.3f}, maxX={info['maxX_m']:.3f})")

        kit_name = f"{species}_Kit6.glb"
        kit_path = os.path.join(export_dir, kit_name)
        if not os.path.isfile(kit_path):
            errors.append(f"Missing kit export: {kit_name}")
        else:
            kinfo = inspect_glb(kit_path)
            results.append(kinfo)
            if kinfo["meshes"] != 6:
                errors.append(f"{kit_name}: expected 6 meshes, got {kinfo['meshes']}")
            if kinfo["tris"] >= MAX_FULL_TRIS:
                errors.append(f"{kit_name}: tris={kinfo['tris']} exceeds {MAX_FULL_TRIS}")
            if abs(kinfo["minY_m"]) > 0.015:
                errors.append(f"{kit_name}: ground minY={kinfo['minY_m']:.4f} m expected near 0.0")
            if kinfo["images"] < 1:
                errors.append(f"{kit_name}: missing embedded PNG atlas")
            for m in kinfo["per_mesh"]:
                if not (MIN_ORGAN_TRIS <= m["tris"] <= MAX_ORGAN_TRIS):
                    errors.append(f"{kit_name} mesh {m['name']}: tris={m['tris']} outside [{MIN_ORGAN_TRIS}, {MAX_ORGAN_TRIS}]")
    return results, errors


def infer_quality_kind(filename: str, info: dict, explicit_kind: str | None) -> str:
    if explicit_kind:
        return explicit_kind
    low = filename.lower()
    if info.get("skins", 0) > 0 or low.startswith("zombie"):
        return "zombie"
    if any(w in low for w in ("rougi", "paniquille", "pitie", "ronfl", "rigol", "ronce", "crampon", "choc", "diva", "truffe", "weed")):
        return "weed"
    return "plant"


def check_quality_pass(
    target_path: str,
    explicit_kind: str | None = None,
    budgets: dict | None = None,
    forbid_emissive: bool = False,
):
    active_budgets = budgets or QUALITY_PASS_BUDGETS
    glb_files = []
    if os.path.isfile(target_path) and target_path.lower().endswith(".glb"):
        glb_files = [target_path]
    elif os.path.isdir(target_path):
        for root, _dirs, files in os.walk(target_path):
            # Ignore individual organ/part GLBs when a full GameReady GLB exists in parent
            if os.path.basename(root) in ("organs", "parts"):
                continue
            for fn in sorted(files):
                if fn.lower().endswith(".glb"):
                    glb_files.append(os.path.join(root, fn))
    else:
        return [], [f"Target path not found: {target_path}"]

    if not glb_files:
        return [], [f"No .glb files found under: {target_path}"]

    results, errors = [], []
    for glb_path in glb_files:
        info = inspect_glb(glb_path)
        fname = info["file"]
        kind = infer_quality_kind(fname, info, explicit_kind)
        info["inferred_kind"] = kind
        results.append(info)

        if info["images"] < 1:
            errors.append(f"{fname}: missing embedded PNG texture image")
        if len(info["materials"]) < 1:
            errors.append(f"{fname}: missing PBR material")
        if abs(info["minY_m"]) > 0.025:
            errors.append(f"{fname}: ground minY={info['minY_m']:.4f} m expected near 0.0")
        if forbid_emissive:
            for minfo in info["materials"]:
                if minfo.get("hasEmissiveTexture"):
                    errors.append(f"{fname} material {minfo['name']}: forbidden emissiveTexture in GLB")
                ef = minfo.get("emissiveFactor")
                if ef and any(float(x) > 1e-4 for x in ef):
                    errors.append(f"{fname} material {minfo['name']}: non-zero emissiveFactor {ef} in GLB")

        if kind == "plant":
            b = active_budgets["plant"]
            if not (b["min_tris"] <= info["tris"] <= b["max_tris"]):
                errors.append(f"{fname}: plant tris={info['tris']} outside [{b['min_tris']}, {b['max_tris']}]")
            if info["meshes"] != 6:
                errors.append(f"{fname}: plant expected 6 separable organ meshes, got {info['meshes']}")
            for m in info["per_mesh"]:
                if not (b["organ_min"] <= m["tris"] <= b["organ_max"]):
                    errors.append(
                        f"{fname} organ {m['name']}: tris={m['tris']} outside [{b['organ_min']}, {b['organ_max']}]"
                    )
        elif kind == "zombie":
            b = active_budgets["zombie"]
            max_t = b["boss_max_tris"] if ("boss" in fname.lower() or "titan" in fname.lower()) else b["max_tris"]
            if not (b["min_tris"] <= info["tris"] <= max_t):
                errors.append(f"{fname}: zombie tris={info['tris']} outside [{b['min_tris']}, {max_t}]")
            if info["skins"] < 1 or info["joints_count"] < 16:
                errors.append(f"{fname}: zombie expected >=1 skin and >=16 joints, got skins={info['skins']}, joints={info['joints_count']}")
            mesh_names = [m["name"] for m in info["per_mesh"]]
            if not any("Body" in n or "Mesh_Body" in n for n in mesh_names):
                errors.append(f"{fname}: zombie expected continuous organic Mesh_Body (got {mesh_names})")
        elif kind == "weed":
            b = active_budgets["weed"]
            if not (b["min_tris"] <= info["tris"] <= b["max_tris"]):
                errors.append(f"{fname}: weed tris={info['tris']} outside [{b['min_tris']}, {b['max_tris']}]")

    return results, errors


def main():
    parser = argparse.ArgumentParser(description="Verify GLB polygon budgets, alignment, materials and images.")
    parser.add_argument("target", nargs="?", default="calibration", help="Mode ('calibration'|'step22') or path for --profile quality_pass / rework_v228")
    parser.add_argument("--profile", choices=["legacy", "quality_pass", "rework_v228"], default="legacy")
    parser.add_argument("--kind", choices=["plant", "zombie", "weed"], default=None)
    args = parser.parse_args()

    if args.profile == "quality_pass":
        results, errors = check_quality_pass(args.target, explicit_kind=args.kind, budgets=QUALITY_PASS_BUDGETS, forbid_emissive=False)
        mode = f"quality_pass:{args.target}"
    elif args.profile == "rework_v228":
        results, errors = check_quality_pass(args.target, explicit_kind=args.kind, budgets=REWORK_V228_BUDGETS, forbid_emissive=True)
        mode = f"rework_v228:{args.target}"
    elif args.target == "calibration":
        results, errors = check_calibration(os.path.join(BASE_EXPORTS_DIR, "calibration"))
        mode = "calibration"
    elif args.target == "step22":
        results, errors = check_species_pack(os.path.join(BASE_EXPORTS_DIR, "step22"), ["TournesolSkibidi", "PistoSigma"])
        mode = "step22"
    else:
        print(f"Unknown mode: {args.target}")
        sys.exit(2)

    print(json.dumps({"mode": mode, "results": results, "errors": errors}, indent=2))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
