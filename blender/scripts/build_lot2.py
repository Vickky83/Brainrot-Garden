"""
Construction Blender 5.3 — Lot 2 Expansion V1 (5 Plantes, 6 Zombies, 4 Herbes = 15 personnages).

Usage :
  blender -b -P blender/scripts/build_lot2.py -- --target all
  blender -b -P blender/scripts/build_lot2.py -- --group plants
  blender -b -P blender/scripts/build_lot2.py -- --group zombies
  blender -b -P blender/scripts/build_lot2.py -- --group weeds
  blender -b -P blender/scripts/build_lot2.py -- --target OignonPleureur
"""

from __future__ import annotations

import argparse
import json
import math
import shutil
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Vector

WORKSPACE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(WORKSPACE / "blender/scripts"))
sys.path.insert(0, str(WORKSPACE / "blender/assets/brainrot_v4/build"))
sys.path.insert(0, str(WORKSPACE / "blender/assets/zombies_v1/build"))
sys.path.insert(0, str(WORKSPACE / ".agents/skills/blender-asset-qa/scripts"))

import bake_export_v4 as bev4
import bake_export_zombies as bez
import build_lot1 as lot1
import build_pilot_trio as pilot
import common_kit as ck
import numpy as np
import preview_hud_overlay as hud
import zombie_kit as zk

LOT2_DIR = WORKSPACE / "blender/assets/expansion_v1/lot2"
PREVIEW_DIR = WORKSPACE / "docs/previews/expansion_v1/lot2/blender"


# ==============================================================================
# HELPERS PARTAGÉS LOT 2
# ==============================================================================

add_smooth_box = lot1.add_smooth_box
add_closed_torus = lot1.add_closed_torus
add_smooth_lathe = lot1.add_smooth_lathe
add_smooth_loft = lot1.add_smooth_loft
add_smooth_sphere = lot1.add_smooth_sphere
make_checker_mat = lot1.make_checker_mat
make_stripe_wave_mat = lot1.make_stripe_wave_mat


def render_lot2_previews(
    name: str, kind_label: str, objs: list, explode_offsets: dict, preview_dir: Path, accent_rgb: tuple
) -> dict:
    """Rend 4 Vues, 3/4, Vue Éclatée avec bandeau HUD permanent Lot 2."""
    preview_dir.mkdir(parents=True, exist_ok=True)
    tmp_dir = preview_dir / f"_tmp_{name}"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    scene = bpy.context.scene
    res = 440
    ck.setup_eevee_standard(scene, rx=res, ry=res)
    ck.setup_world_sky(scene, strength=0.52)

    stage = bpy.data.collections.get("STUDIO_STAGE") or ck.ensure_col("STUDIO_STAGE")
    cam = bpy.data.objects.get("StageCam")
    if cam is None or not any(o.type == "LIGHT" for o in scene.objects):
        cam = ck.add_studio_stage(stage)
    scene.camera = cam

    ext = bev4.mesh_world_extents(objs)
    bmin, bmax = Vector(ext["min_m"]), Vector(ext["max_m"])
    center = (bmin + bmax) * 0.5
    radius = max((bmax - bmin).length * 0.5, 0.25)
    dist = radius * 2.65

    views = [
        ("face", center + Vector((dist, 0.0, radius * 0.12))),
        ("dos", center + Vector((-dist, 0.0, radius * 0.12))),
        ("cote", center + Vector((0.0, -dist, radius * 0.12))),
        ("dessus", center + Vector((dist * 0.18, -dist * 0.08, dist * 1.04))),
    ]
    imgs = []
    for tag, loc in views:
        pilot._aim_cam(cam, loc, center)
        p = tmp_dir / f"{name}_{tag}.png"
        scene.render.filepath = str(p)
        bpy.ops.render.render(write_still=True)
        imgs.append(hud.load_rgb_png(p))

    grid = np.zeros((res * 2, res * 2, 3), dtype=np.uint8)
    grid[0:res, 0:res] = imgs[0]
    grid[0:res, res : res * 2] = imgs[1]
    grid[res : res * 2, 0:res] = imgs[2]
    grid[res : res * 2, res : res * 2] = imgs[3]
    out_4v = preview_dir / f"{name}_4views.png"
    hud.save_rgb_png(
        hud.stamp_indicator_rgb(grid, f"{name} | {kind_label} | 4 Vues | Lot 2 | 00:00", accent_rgb=accent_rgb),
        out_4v,
    )

    ck.setup_eevee_standard(scene, rx=840, ry=840)
    pilot._aim_cam(cam, center + Vector((dist * 0.84, -dist * 0.56, radius * 0.28)), center)
    out_3q = preview_dir / f"{name}_3q.png"
    scene.render.filepath = str(out_3q)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(out_3q, f"{name} | {kind_label} | Modele 3D | Lot 2 | 00:00", accent_rgb=accent_rgb)

    saved_locs = {ob.name: ob.location.copy() for ob in objs}
    for ob in objs:
        off = explode_offsets.get(ob.name)
        if off is None:
            for k, v in explode_offsets.items():
                if k in ob.name:
                    off = v
                    break
        if off is not None:
            ob.location = saved_locs[ob.name] + off
    bpy.context.view_layer.update()

    ext_exp = bev4.mesh_world_extents(objs)
    emin, emax = Vector(ext_exp["min_m"]), Vector(ext_exp["max_m"])
    ecenter = (emin + emax) * 0.5
    eradius = max((emax - emin).length * 0.5, 0.35)
    edist = eradius * 2.55
    pilot._aim_cam(cam, ecenter + Vector((edist * 0.86, -edist * 0.54, eradius * 0.24)), ecenter)
    out_exp = preview_dir / f"{name}_exploded.png"
    scene.render.filepath = str(out_exp)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(out_exp, f"{name} | {kind_label} | Vue Eclatee | Lot 2 | 00:00", accent_rgb=accent_rgb)

    for ob in objs:
        ob.location = saved_locs[ob.name]
    bpy.context.view_layer.update()
    shutil.rmtree(tmp_dir, ignore_errors=True)
    return {"4views": str(out_4v), "3q": str(out_3q), "exploded": str(out_exp)}


def finalize_plant_v4(
    species: str, organs: list, explode_offsets: dict, accent_rgb: tuple,
    cam_dist_mult: float = 3.25, sockets_studs: dict | None = None
) -> dict:
    scene = bpy.context.scene
    out_dir = LOT2_DIR / species
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / f"{species}_v4_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    all_src_mats = set()
    for ob in organs:
        bev4.prepare_organ_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)

    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    with bev4._isolate_render_to(set(organs)):
        for ob in organs:
            orig_n = ob.name
            ob.name = f"{orig_n.replace('_', '')}_{species}"
            try:
                bm_res = bev4.bake_organ_maps(ob, species, tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, species, bm_res)
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=840, ry=840)
    ck.setup_world_sky(scene, strength=0.52)

    gameready_blend = out_dir / f"{species}_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gameready_blend))

    combined_glb = out_dir / f"{species}_v4_GameReady.glb"
    combined_bytes = bev4.export_glb_selection(organs, combined_glb)

    organ_glbs = {}
    for ob in organs:
        oglb = out_dir / "organs" / f"{ob.name}.glb"
        obytes = bev4.export_glb_selection([ob], oglb)
        organ_glbs[ob.name] = {"path": str(oglb), "bytes": obytes}

    portrait_path = out_dir / f"Portrait_{species}.png"
    pilot.render_portrait_512(organs, portrait_path, target_offset_z=0.0, cam_dist_mult=cam_dist_mult)
    previews = render_lot2_previews(species, "Plante", organs, explode_offsets, PREVIEW_DIR, accent_rgb)

    qa_blend = pilot.run_roblox_qa_check(organs, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(combined_glb))
    reimp = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    qa_report = pilot.run_roblox_qa_check(reimp, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    extents = bev4.mesh_world_extents(reimp)

    return {
        "species": species,
        "type": "Plante",
        "master_blend": str(master_blend),
        "gameready_blend": str(gameready_blend),
        "combined_glb": str(combined_glb),
        "combined_bytes": combined_bytes,
        "organ_glbs": organ_glbs,
        "portrait": str(portrait_path),
        "previews": previews,
        "extents": extents,
        "qa": qa_report,
        "sockets_studs": sockets_studs or {},
    }


def _finalize_zombie(species: str, arm_obj, parts: dict, equip_ob, accent_rgb: tuple) -> dict:
    scene = bpy.context.scene
    out_dir = LOT2_DIR / species
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / f"{species}_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    all_meshes = list(parts.values()) + [equip_ob]
    all_src_mats = set()
    for ob in all_meshes:
        bez.prepare_skinned_part_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)
    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    with bev4._isolate_render_to(set(all_meshes)):
        for ob in all_meshes:
            orig_n = ob.name
            ob.name = f"{orig_n.replace('_', '')}_{species}"
            try:
                bm_res = bev4.bake_organ_maps(ob, species, tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, species, bm_res)
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=840, ry=840)
    ck.setup_world_sky(scene, strength=0.52)

    gr_blend = out_dir / f"{species}_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gr_blend))

    glb_path = out_dir / f"{species}_GameReady_Rigged.glb"
    glb_bytes = bez.export_skeletal_glb(arm_obj, all_meshes, glb_path)

    portrait_path = out_dir / f"Portrait_{species}.png"
    pilot.render_portrait_512(all_meshes, portrait_path, target_offset_z=0.0, cam_dist_mult=3.15)
    previews = render_lot2_previews(
        species, "Zombie", all_meshes,
        {
            "Mesh_Legs": Vector((0, 0, 0)),
            "Mesh_Torso": Vector((0, 0, 0.24)),
            "Mesh_Arms": Vector((0, 0, 0.24)),
            equip_ob.name: Vector((0.32 if "Fridge" in equip_ob.name or "Pot" in equip_ob.name else -0.30, 0, 0.42)),
            "Mesh_Head": Vector((0, 0, 0.56)),
            "Mesh_Hat": Vector((0, 0, 0.90)),
        },
        PREVIEW_DIR, accent_rgb,
    )

    qa_blend = pilot.run_roblox_qa_check(all_meshes, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    reimp_meshes = [
        o for o in bpy.context.scene.objects
        if o.type == "MESH" and not any("glTF_not_exported" in c.name for c in o.users_collection) and not o.name.startswith("Icosphere")
    ]
    reimp_arm = next((o for o in bpy.context.scene.objects if o.type == "ARMATURE"), None)
    rt_rig = zk.verify_rig_weights(reimp_arm, reimp_meshes) if reimp_arm else {"pass": False}
    qa_report = pilot.run_roblox_qa_check(reimp_meshes, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    extents = bev4.mesh_world_extents(reimp_meshes)
    return {
        "species": species, "type": "Zombie", "master_blend": str(master_blend), "gameready_blend": str(gr_blend),
        "glb_path": str(glb_path), "glb_bytes": glb_bytes, "portrait": str(portrait_path), "previews": previews,
        "bones_total": rt_rig.get("bones_total", 0), "rig_pass": rt_rig.get("pass", False), "extents": extents, "qa": qa_report,
    }


def _finalize_herb(species: str, all_parts: list, explode_offsets: dict, accent_rgb: tuple, cam_dist_mult: float = 3.35) -> dict:
    scene = bpy.context.scene
    out_dir = LOT2_DIR / species
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / f"{species}_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    all_src_mats = set()
    for ob in all_parts:
        bev4.prepare_organ_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)
    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    with bev4._isolate_render_to(set(all_parts)):
        for ob in all_parts:
            orig_n = ob.name
            ob.name = f"{orig_n.replace('_', '')}_{species}"
            try:
                bm_res = bev4.bake_organ_maps(ob, species, tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, species, bm_res)
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=840, ry=840)
    ck.setup_world_sky(scene, strength=0.52)

    gameready_blend = out_dir / f"{species}_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gameready_blend))
    glb_path = out_dir / f"{species}_GameReady.glb"
    glb_bytes = bev4.export_glb_selection(all_parts, glb_path)

    portrait_path = out_dir / f"Portrait_{species}.png"
    pilot.render_portrait_512(all_parts, portrait_path, target_offset_z=0.0, cam_dist_mult=cam_dist_mult)
    previews = render_lot2_previews(species, "Herbe", all_parts, explode_offsets, PREVIEW_DIR, accent_rgb)

    qa_blend = pilot.run_roblox_qa_check(all_parts, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    reimp = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    qa_report = pilot.run_roblox_qa_check(reimp, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    extents = bev4.mesh_world_extents(reimp)
    return {
        "species": species, "type": "Herbe", "master_blend": str(master_blend), "gameready_blend": str(gameready_blend),
        "glb_path": str(glb_path), "glb_bytes": glb_bytes, "portrait": str(portrait_path), "previews": previews,
        "extents": extents, "qa": qa_report,
    }


def add_stud_magnet_u(bm, uv, center: Vector, rot_euler, scale: float, mat_silver: int, mat_tip_a: int, mat_tip_b: int):
    """Ajoute un aimant en U propre (arc + 2 embouts colorés, zéro z-fighting)."""
    rm = Euler(rot_euler, "XYZ").to_matrix()
    pts = []
    segs = 10
    r_arc = 0.095 * scale
    rad_tube = 0.022 * scale
    for i in range(segs + 1):
        ang = math.pi * (i / segs)
        local = Vector((-r_arc * math.cos(ang), 0.0, -r_arc * math.sin(ang)))
        pts.append((center + rm @ local, rad_tube, rad_tube))
    add_smooth_loft(bm, uv, pts, segs=8, mat_idx=mat_silver)
    for sgn, m_tip in ((-1.0, mat_tip_a), (1.0, mat_tip_b)):
        p0 = center + rm @ Vector((sgn * r_arc, 0.0, -0.014 * scale))
        p1 = center + rm @ Vector((sgn * r_arc, 0.0, 0.060 * scale))
        add_smooth_box(bm, uv, (p0 + p1) * 0.5, (0.048 * scale, 0.048 * scale, 0.076 * scale), rot_euler=rot_euler, bevel_w=0.006 * scale, segs=1, mat_idx=m_tip)


# ==============================================================================
# PLANTE 1 : OIGNON PLEUREUR (< 4 500 tris)
# ==============================================================================

def build_oignon_pleureur() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("OignonPleureur")
    m_cream = ck.make_chiseled_skin_mat("Mat_OP_Cream", [(0.05, "#DCCFA8"), (0.55, "#F6EED5"), (0.95, "#FFFDF5")], rough=0.34, sss=0.14, ao_str=0.34)
    m_peel = ck.make_chiseled_skin_mat("Mat_OP_Peel", [(0.05, "#9C4E2E"), (0.50, "#CD7952"), (0.95, "#E8A27C")], rough=0.40, ao_str=0.38)
    m_slip = ck.make_pbr_solid("Mat_OP_Slipper", "#E67C73", rough=0.36, ao_str=0.26)
    m_spray = ck.make_pbr_solid("Mat_OP_Spray", "#77D645", rough=0.26, coat=0.25, ao_str=0.22)
    m_cloth = ck.make_pbr_solid("Mat_OP_Cloth", "#F4F7FA", rough=0.52, ao_str=0.24)
    m_tear = ck.make_pbr_solid("Mat_OP_Tear", "#65D9FF", rough=0.12, coat=0.80, ao_str=0.08)
    m_leaf = ck.make_veined_foliage_mat("Mat_OP_Leaf", [(0.0, "#469428"), (0.5, "#6BC244"), (0.92, "#9CEB6C")], vein_hex="#CCFF9E")
    m_tie = ck.make_pbr_solid("Mat_OP_Tie", "#4EA8DE", rough=0.28, coat=0.25, ao_str=0.18)
    m_ew = ck.make_pbr_solid("Mat_OP_EyeW", "#FAFCFF", rough=0.08, coat=0.55, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_OP_EyeP", "#10161F", rough=0.05, coat=0.95, ao_str=0.05)
    m_mouth = ck.make_pbr_solid("Mat_OP_Mouth", "#3C141E", rough=0.46, ao_str=0.34)
    m_tongue = ck.make_pbr_solid("Mat_OP_Tongue", "#EE6F86", rough=0.30, coat=0.20, ao_str=0.18)

    # 1. Base : pantoufles rose corail + petites jambes + collerette racines
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0.035, sgn * 0.095, 0.045), (0.088, 0.056, 0.045), u_seg=9, v_seg=4, mat_idx=0)
        add_smooth_box(bm, uv, Vector((-0.01, sgn * 0.095, 0.035)), (0.085, 0.070, 0.036), bevel_w=0.008, segs=1, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.095, 0.065)), 0.040, 0.040), (Vector((0, sgn * 0.095, 0.280)), 0.046, 0.046)], segs=7, mat_idx=1)
    add_smooth_sphere(bm, uv, (0, 0, 0.290), (0.145, 0.145, 0.042), u_seg=10, v_seg=4, mat_idx=1)
    for ri in range(10):
        a = math.radians(ri * 36.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.12 * ca, 0.12 * sa, 0.285)), 0.022, 0.020), (Vector((0.20 * ca, 0.20 * sa, 0.235)), 0.008, 0.008)], segs=5, mat_idx=1)
    ob_base = ck.build_final_mesh_obj("Base_OignonPleureur", bm, [m_slip, m_cream], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : bulbe ventru en peau cuivrée fendue devant sur cœur crème
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_onion_stem(u, v):
        ang = 2 * math.pi * u
        r = 0.09 + 0.135 * math.sin(math.pi * (0.15 + 0.72 * v))
        return Vector((r * math.cos(ang), r * 1.04 * math.sin(ang), 0.29 + 0.36 * v))
    add_smooth_lathe(bm, uv, 14, 5, eval_onion_stem, mat_idx=0)
    # Tunique pelure cuivrée enveloppant les côtés et le dos, ouverte devant
    add_smooth_sphere(bm, uv, (-0.015, 0, 0.465), (0.215, 0.232, 0.188), u_seg=14, v_seg=6, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0.075, sgn * 0.132, 0.482), (0.140, 0.088, 0.166), rot_euler=(0, 0, sgn * -0.25), u_seg=10, v_seg=5, mat_idx=1)
    ob_stem = ck.build_final_mesh_obj("Stem_OignonPleureur", bm, [m_cream, m_peel], col, shading_mode="smooth")

    # 3. Limbs : bras droit avec flacon gouttes vert + bras gauche avec mouchoir blanc
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    # Bras droit (-Y)
    add_smooth_loft(bm, uv, [(Vector((0.02, -0.195, 0.545)), 0.042, 0.042), (Vector((0.14, -0.225, 0.440)), 0.036, 0.036), (Vector((0.205, -0.175, 0.485)), 0.038, 0.038)], segs=7, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((0.215, -0.175, 0.445)), 0.032, 0.032), (Vector((0.215, -0.175, 0.575)), 0.030, 0.030)], segs=7, mat_idx=1)
    add_smooth_loft(bm, uv, [(Vector((0.215, -0.175, 0.575)), 0.016, 0.016), (Vector((0.215, -0.175, 0.625)), 0.010, 0.010)], segs=6, mat_idx=1)
    # Bras gauche (+Y) tenant mouchoir blanc près de la joue
    add_smooth_loft(bm, uv, [(Vector((0.02, 0.195, 0.545)), 0.042, 0.042), (Vector((0.135, 0.225, 0.480)), 0.036, 0.036), (Vector((0.175, 0.155, 0.615)), 0.036, 0.036)], segs=7, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.178, 0.128, 0.605)), (0.046, 0.042, 0.135), rot_euler=(0.15, 0.10, -0.15), bevel_w=0.012, segs=1, mat_idx=2)
    ob_limbs = ck.build_final_mesh_obj("Limbs_OignonPleureur", bm, [m_cream, m_spray, m_cloth], col, shading_mode="smooth")

    # 4. Core : tête oignon crème larmoyante + ruisseaux de larmes bleues + bouche qui pleure
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_onion_head(u, v):
        ang = 2 * math.pi * u
        r = 0.048 + 0.155 * math.sin(math.pi * (0.08 + 0.86 * v)) * (1.0 - 0.18 * v)
        return Vector((r * math.cos(ang), r * 1.03 * math.sin(ang), 0.63 + 0.37 * v))
    add_smooth_lathe(bm, uv, 16, 6, eval_onion_head, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.165, sgn * 0.068, 0.815))
        add_smooth_sphere(bm, uv, ec, (0.036, 0.042, 0.046), u_seg=10, v_seg=5, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.016, sgn * -0.004, 0.004)), (0.025, 0.029, 0.032), u_seg=8, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.034, 0.008, 0.014)), (0.009, 0.011, 0.011), u_seg=5, v_seg=3, mat_idx=1)
        # Ruisseaux de larmes
        add_smooth_loft(bm, uv, [(ec + Vector((0.024, sgn * 0.008, -0.025)), 0.016, 0.018), (Vector((0.165, sgn * 0.098, 0.685)), 0.014, 0.014)], segs=6, mat_idx=3)
        add_smooth_box(bm, uv, ec + Vector((-0.008, sgn * 0.004, 0.056)), (0.022, 0.048, 0.012), rot_euler=(sgn * 0.32, 0.08, sgn * 0.15), bevel_w=0.004, segs=1, mat_idx=4)
    add_smooth_sphere(bm, uv, (0.172, 0, 0.728), (0.034, 0.058, 0.040), u_seg=9, v_seg=5, mat_idx=5)
    add_smooth_sphere(bm, uv, (0.184, 0, 0.715), (0.020, 0.036, 0.018), u_seg=6, v_seg=3, mat_idx=6)
    ob_core = ck.build_final_mesh_obj("Core_OignonPleureur", bm, [m_cream, m_ew, m_ep, m_tear, m_peel, m_mouth, m_tongue], col, shading_mode="smooth")

    # 5. Head : 2 grandes coques de pelure cuivrée écartées de chaque côté + col
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.640), (0.135, 0.135, 0.026), u_seg=10, v_seg=3, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (-0.01, sgn * 0.185, 0.840), (0.145, 0.058, 0.195), rot_euler=(sgn * -0.18, 0.10, sgn * 0.15), u_seg=9, v_seg=5, mat_idx=0)
        for pk_i, (px, pz) in enumerate(((-0.04, 1.01), (0.02, 1.04), (0.08, 0.99))):
            add_smooth_loft(bm, uv, [(Vector((px, sgn * 0.215, pz - 0.04)), 0.026, 0.018), (Vector((px, sgn * 0.228, pz + 0.05)), 0.008, 0.008)], segs=5, mat_idx=0)
    ob_head = ck.build_final_mesh_obj("Head_OignonPleureur", bm, [m_peel], col, shading_mode="smooth")

    # 6. Hat : lien bleu cyan + touffe de pousses vertes d'oignon nouveau
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_tie(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.058 + 0.016 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.995 + 0.018 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 5, eval_tie, mat_idx=0)
    for si in range(6):
        a = math.radians(si * 60.0 + 15.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((0.015 * ca, 0.015 * sa, 0.995)), 0.024, 0.024),
            (Vector((0.065 * ca, 0.065 * sa, 1.135)), 0.018, 0.018),
            (Vector((0.125 * ca, 0.125 * sa, 1.225 - 0.02 * (si % 2))), 0.006, 0.006),
        ], segs=5, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Hat_OignonPleureur", bm, [m_tie, m_leaf], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.22)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.56)), "Head": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 0.98))}
    return finalize_plant_v4("OignonPleureur", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (101, 217, 255), cam_dist_mult=3.30)


# ==============================================================================
# PLANTE 2 : DIONÉE CROQUEUSE (< 4 500 tris)
# ==============================================================================

def build_dionee_croqueuse() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("DioneeCroqueuse")
    m_skin = ck.make_chiseled_skin_mat("Mat_DC_Skin", [(0.05, "#4A8F28"), (0.50, "#75C23D"), (0.95, "#A8EA62")], rough=0.30, sss=0.12, ao_str=0.36)
    m_leaf = ck.make_veined_foliage_mat("Mat_DC_Leaf", [(0.0, "#387822"), (0.5, "#60A834"), (0.92, "#92D856")], vein_hex="#B8F582")
    m_leather = ck.make_pbr_solid("Mat_DC_Leather", "#24272D", rough=0.36, coat=0.18, ao_str=0.36)
    m_pink = ck.make_pbr_solid("Mat_DC_Pink", "#EC4D8A", rough=0.26, coat=0.22, ao_str=0.18)
    m_metal = ck.make_pbr_metal("Mat_DC_Metal", "#C2CCD6", rough=0.22, metal=0.84, coat=0.24)
    m_jaw = ck.make_pbr_solid("Mat_DC_Jaw", "#A62439", rough=0.32, coat=0.24, ao_str=0.30)
    m_tooth = ck.make_pbr_solid("Mat_DC_Tooth", "#FFF4D8", rough=0.20, coat=0.35, ao_str=0.12)
    m_eye = ck.make_pbr_solid("Mat_DC_Eye", "#FFD02E", rough=0.14, coat=0.65, ao_str=0.08)
    m_pupil = ck.make_pbr_solid("Mat_DC_Pupil", "#14181E", rough=0.06, coat=0.90, ao_str=0.05)

    # 1. Base : boots punk noires à semelles vertes et lacets rose néon + mollets verts
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.020, sgn * 0.115, 0.022)), (0.195, 0.110, 0.044), bevel_w=0.008, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.015, sgn * 0.115, 0.105)), (0.175, 0.098, 0.130), bevel_w=0.014, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.060, sgn * 0.115, 0.082), (0.062, 0.054, 0.048), u_seg=8, v_seg=4, mat_idx=0)
        for lz in (0.100, 0.132, 0.160):
            add_smooth_box(bm, uv, Vector((0.080, sgn * 0.115, lz)), (0.024, 0.066, 0.014), bevel_w=0.004, segs=1, mat_idx=2)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.115, 0.165)), 0.044, 0.044), (Vector((0, sgn * 0.105, 0.295)), 0.054, 0.054)], segs=7, mat_idx=3)
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.115, 0.125, 0.042), u_seg=10, v_seg=4, mat_idx=3)
    ob_base = ck.build_final_mesh_obj("Base_DioneeCroqueuse", bm, [m_leather, m_skin, m_pink, m_skin], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : torse vert musclé + veste en cuir sans manches + collier à clous
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.29)), 0.110, 0.118), (Vector((0, 0, 0.45)), 0.126, 0.145), (Vector((0, 0, 0.63)), 0.115, 0.130)], segs=10, mat_idx=0)
    # Veste cuir gauche/droite + dos
    add_smooth_box(bm, uv, Vector((-0.055, 0, 0.485)), (0.120, 0.265, 0.285), bevel_w=0.016, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.055, sgn * 0.092, 0.485)), (0.120, 0.092, 0.280), bevel_w=0.014, segs=1, mat_idx=1)
    # Collier clouté
    add_smooth_sphere(bm, uv, (0, 0, 0.640), (0.112, 0.118, 0.036), u_seg=12, v_seg=4, mat_idx=1)
    for si in range(6):
        a = math.radians(-75.0 + si * 30.0)
        add_smooth_sphere(bm, uv, (0.112 * math.cos(a), 0.118 * math.sin(a), 0.640), (0.014, 0.014, 0.014), u_seg=5, v_seg=3, mat_idx=2)
    ob_stem = ck.build_final_mesh_obj("Stem_DioneeCroqueuse", bm, [m_skin, m_leather, m_metal], col, shading_mode="smooth")

    # 3. Limbs : bras musclés à pics + gants mitaines cloutés
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.145, 0.575)), 0.052, 0.052), (Vector((0.02, sgn * 0.235, 0.470)), 0.048, 0.048), (Vector((0.08, sgn * 0.245, 0.365)), 0.042, 0.042)], segs=7, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.088, sgn * 0.245, 0.345), (0.052, 0.048, 0.052), u_seg=8, v_seg=4, mat_idx=1)
        for spz in (0.525, 0.455):
            add_smooth_loft(bm, uv, [(Vector((0.01, sgn * 0.235, spz)), 0.018, 0.018), (Vector((0.01, sgn * 0.285, spz + 0.012)), 0.004, 0.004)], segs=5, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.085, sgn * 0.245, 0.392), (0.048, 0.048, 0.018), u_seg=8, v_seg=3, mat_idx=2)
    ob_limbs = ck.build_final_mesh_obj("Limbs_DioneeCroqueuse", bm, [m_skin, m_leather, m_metal], col, shading_mode="smooth")

    # 4. Core : grande gueule de Dionée carnassière + crocs blancs + yeux jaunes féroces
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0.010, 0, 0.750), (0.165, 0.205, 0.085), u_seg=12, v_seg=5, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.015, 0, 0.905), (0.172, 0.212, 0.095), u_seg=12, v_seg=5, mat_idx=0)
    # Intérieur gueule rouge + langue
    add_smooth_sphere(bm, uv, (0.055, 0, 0.822), (0.125, 0.165, 0.070), u_seg=10, v_seg=4, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.105, 0, 0.788), (0.072, 0.095, 0.025), u_seg=8, v_seg=3, mat_idx=2)
    # 6 crocs pointus haut & bas
    for ty in (-0.11, -0.04, 0.04, 0.11):
        add_smooth_loft(bm, uv, [(Vector((0.155, ty, 0.875)), 0.018, 0.018), (Vector((0.162, ty, 0.822)), 0.004, 0.004)], segs=5, mat_idx=3)
    for ty in (-0.08, 0.0, 0.08):
        add_smooth_loft(bm, uv, [(Vector((0.152, ty, 0.772)), 0.018, 0.018), (Vector((0.158, ty, 0.825)), 0.004, 0.004)], segs=5, mat_idx=3)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.118, sgn * 0.076, 0.975))
        add_smooth_sphere(bm, uv, ec, (0.036, 0.038, 0.038), u_seg=9, v_seg=4, mat_idx=4)
        add_smooth_sphere(bm, uv, ec + Vector((0.026, sgn * -0.004, 0)), (0.014, 0.016, 0.018), u_seg=6, v_seg=3, mat_idx=5)
        add_smooth_box(bm, uv, ec + Vector((0.005, sgn * 0.004, 0.034)), (0.040, 0.056, 0.018), rot_euler=(sgn * -0.28, 0, 0), bevel_w=0.005, segs=1, mat_idx=0)
    ob_core = ck.build_final_mesh_obj("Core_DioneeCroqueuse", bm, [m_skin, m_jaw, m_pink, m_tooth, m_eye, m_pupil], col, shading_mode="smooth")

    # 5. Head : 2 éventails de feuilles vertes pointues à bouts rose fluo sur les côtés
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.675), (0.105, 0.110, 0.024), u_seg=10, v_seg=3, mat_idx=0)
    for sgn in (-1.0, 1.0):
        for ang_z, dz in ((-28.0, -0.04), (0.0, 0.02), (28.0, 0.08)):
            add_smooth_loft(bm, uv, [
                (Vector((0.0, sgn * 0.185, 0.840 + dz)), 0.034, 0.022),
                (Vector((-0.02, sgn * 0.305, 0.855 + dz + 0.002 * ang_z)), 0.042, 0.014),
                (Vector((-0.03, sgn * 0.365, 0.865 + dz + 0.003 * ang_z)), 0.012, 0.008),
            ], segs=5, mat_idx=0)
            add_smooth_sphere(bm, uv, (-0.03, sgn * 0.360, 0.865 + dz + 0.003 * ang_z), (0.014, 0.026, 0.016), u_seg=6, v_seg=3, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_DioneeCroqueuse", bm, [m_leaf, m_pink], col, shading_mode="smooth")

    # 6. Hat : crête punk iroquoise verte à pointes rose vif
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.995), (0.105, 0.075, 0.032), u_seg=10, v_seg=4, mat_idx=0)
    for si, (sx, sz, h) in enumerate(((0.06, 1.02, 0.17), (-0.02, 1.01, 0.15), (-0.09, 0.98, 0.12))):
        add_smooth_loft(bm, uv, [(Vector((sx, 0, sz)), 0.046, 0.026), (Vector((sx - 0.03, 0, sz + h)), 0.014, 0.010)], segs=6, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Hat_DioneeCroqueuse", bm, [m_leaf, m_pink], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.54)), "Head": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 0.98))}
    return finalize_plant_v4("DioneeCroqueuse", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (236, 77, 138), cam_dist_mult=3.35)


# ==============================================================================
# PLANTE 3 : CITROUILLE BUNKER (< 4 500 tris)
# ==============================================================================

def build_citrouille_bunker() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("CitrouilleBunker")
    m_pump = ck.make_chiseled_skin_mat("Mat_CB_Pumpkin", [(0.05, "#B0450E"), (0.50, "#E4701C"), (0.95, "#FF9A3C")], rough=0.36, ao_str=0.38)
    m_steel = ck.make_pbr_metal("Mat_CB_Steel", "#56606D", rough=0.30, metal=0.82, coat=0.20)
    m_steel_lt = ck.make_pbr_metal("Mat_CB_SteelLt", "#8C98A6", rough=0.24, metal=0.86, coat=0.25)
    m_glow = ck.make_pbr_solid("Mat_CB_Glow", "#FFC438", rough=0.14, coat=0.50, ao_str=0.05)
    m_leaf = ck.make_veined_foliage_mat("Mat_CB_Leaf", [(0.0, "#356E24"), (0.5, "#5A9B38"), (0.92, "#8AD056")], vein_hex="#B4ED7C")
    m_wood = ck.make_pbr_solid("Mat_CB_Wood", "#C8621C", rough=0.48, ao_str=0.34)

    # 1. Base : bottes lourdes d'acier rivetées + sangles orange + genouillères
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.025, sgn * 0.125, 0.026)), (0.205, 0.120, 0.052), bevel_w=0.008, segs=1, mat_idx=0)
        add_smooth_box(bm, uv, Vector((0.015, sgn * 0.125, 0.115)), (0.175, 0.110, 0.145), bevel_w=0.014, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.068, sgn * 0.125, 0.088), (0.066, 0.060, 0.052), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.045, sgn * 0.125, 0.105)), (0.135, 0.118, 0.026), bevel_w=0.004, segs=1, mat_idx=2)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.125, 0.175)), 0.054, 0.054), (Vector((0, sgn * 0.115, 0.295)), 0.058, 0.058)], segs=7, mat_idx=2)
        add_smooth_box(bm, uv, Vector((0.048, sgn * 0.125, 0.245)), (0.048, 0.085, 0.070), bevel_w=0.008, segs=1, mat_idx=1)
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.140, 0.155, 0.042), u_seg=10, v_seg=4, mat_idx=2)
    ob_base = ck.build_final_mesh_obj("Base_CitrouilleBunker", bm, [m_steel, m_steel_lt, m_pump], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : gros ventre citrouille côtelé + ceinture d'acier à boucle grille lumineuse
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_pump_body(u, v):
        ang = 2 * math.pi * u
        rib = 1.0 + 0.075 * abs(math.sin(5.0 * ang))
        r = (0.125 + 0.115 * math.sin(math.pi * (0.12 + 0.76 * v))) * rib
        return Vector((r * math.cos(ang), r * 1.06 * math.sin(ang), 0.29 + 0.35 * v))
    add_smooth_lathe(bm, uv, 20, 6, eval_pump_body, mat_idx=0)
    def eval_belt(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.240 + 0.022 * math.cos(ta)
        return Vector((r * math.cos(ang), r * 1.06 * math.sin(ang), 0.440 + 0.032 * math.sin(ta)))
    add_closed_torus(bm, uv, 16, 5, eval_belt, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.248, 0, 0.440)), (0.045, 0.135, 0.095), bevel_w=0.008, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.258, 0, 0.440)), (0.035, 0.092, 0.062), bevel_w=0.005, segs=1, mat_idx=3)
    ob_stem = ck.build_final_mesh_obj("Stem_CitrouilleBunker", bm, [m_pump, m_steel, m_steel_lt, m_glow], col, shading_mode="smooth")

    # 3. Limbs : bras citrouille + gantelets d'acier + 2 grands boucliers bunker cintrés
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.215, 0.565)), 0.056, 0.056), (Vector((0.02, sgn * 0.285, 0.455)), 0.052, 0.052), (Vector((0.08, sgn * 0.280, 0.360)), 0.054, 0.054)], segs=7, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.085, sgn * 0.280, 0.345), (0.056, 0.052, 0.056), u_seg=7, v_seg=4, mat_idx=1)
        # Grand bouclier bunker extérieur
        sh_c = Vector((0.075, sgn * 0.355, 0.425))
        add_smooth_box(bm, uv, sh_c, (0.215, 0.042, 0.295), rot_euler=(0, 0, sgn * 0.16), bevel_w=0.010, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, sh_c + Vector((0, sgn * 0.014, 0)), (0.170, 0.028, 0.240), rot_euler=(0, 0, sgn * 0.16), bevel_w=0.006, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, sh_c + Vector((0, sgn * 0.022, 0)), (0.210, 0.022, 0.036), rot_euler=(0, 0, sgn * 0.16), bevel_w=0.004, segs=1, mat_idx=3)
    ob_limbs = ck.build_final_mesh_obj("Limbs_CitrouilleBunker", bm, [m_pump, m_steel, m_wood, m_steel_lt], col, shading_mode="smooth")

    # 4. Core : tête Jack-o'-lantern sculptée aux yeux & sourire flamboyants
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_pump_head(u, v):
        ang = 2 * math.pi * u
        rib = 1.0 + 0.065 * abs(math.sin(5.0 * ang))
        r = (0.085 + 0.098 * math.sin(math.pi * (0.08 + 0.84 * v))) * rib
        return Vector((r * math.cos(ang), r * 1.05 * math.sin(ang), 0.69 + 0.27 * v))
    add_smooth_lathe(bm, uv, 18, 5, eval_pump_head, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.170, sgn * 0.056, 0.842)), (0.036, 0.048, 0.036), rot_euler=(sgn * -0.25, 0, 0), bevel_w=0.004, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.174, sgn * 0.058, 0.872)), (0.036, 0.058, 0.016), rot_euler=(sgn * -0.28, 0, 0), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.180, 0, 0.808)), (0.028, 0.028, 0.028), bevel_w=0.004, segs=1, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.166, 0, 0.758), (0.036, 0.098, 0.032), u_seg=8, v_seg=3, mat_idx=1)
    ob_core = ck.build_final_mesh_obj("Core_CitrouilleBunker", bm, [m_pump, m_glow, m_steel], col, shading_mode="smooth")

    # 5. Head : gorgerin blindé + épaulières d'acier rivetées + touffes de feuilles vertes
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.665), (0.165, 0.185, 0.048), u_seg=12, v_seg=4, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0.01, sgn * 0.245, 0.655), (0.115, 0.105, 0.085), rot_euler=(sgn * -0.22, 0, 0), u_seg=9, v_seg=4, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.185, 0.680)), 0.048, 0.024), (Vector((-0.02, sgn * 0.300, 0.785)), 0.018, 0.012)], segs=5, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((-0.03, sgn * 0.165, 0.695)), 0.042, 0.022), (Vector((-0.06, sgn * 0.255, 0.815)), 0.016, 0.010)], segs=5, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_CitrouilleBunker", bm, [m_steel, m_leaf], col, shading_mode="smooth")

    # 6. Hat : heaume d'acier riveté + garde-nez + tige de citrouille courbe
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.010, 0, 0.915), (0.172, 0.180, 0.118), u_seg=12, v_seg=5, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.155, 0, 0.895)), (0.036, 0.042, 0.085), bevel_w=0.005, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.02, sgn * 0.165, 0.865)), (0.125, 0.032, 0.110), bevel_w=0.006, segs=1, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 1.015)), 0.038, 0.034), (Vector((0.03, 0.01, 1.115)), 0.024, 0.022), (Vector((0.065, 0.02, 1.165)), 0.018, 0.016)], segs=6, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Hat_CitrouilleBunker", bm, [m_steel, m_steel_lt, m_leaf], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Head": Vector((0, 0, 0.48)), "Core": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 1.00))}
    return finalize_plant_v4("CitrouilleBunker", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (228, 112, 28), cam_dist_mult=3.35)


# ==============================================================================
# PLANTE 4 : ORCHIDÉE AIMANT (< 4 500 tris)
# ==============================================================================

def build_orchidee_aimant() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("OrchideeAimant")
    m_petal = ck.make_chiseled_skin_mat("Mat_OA_Petal", [(0.05, "#A42468"), (0.50, "#DC4896"), (0.95, "#F98AC4")], rough=0.28, sss=0.14, ao_str=0.34)
    m_stem = ck.make_veined_foliage_mat("Mat_OA_Stem", [(0.0, "#327E24"), (0.5, "#59B83E"), (0.92, "#92E468")], vein_hex="#BEFFA2")
    m_silver = ck.make_pbr_metal("Mat_OA_Silver", "#CBD4DE", rough=0.20, metal=0.88, coat=0.28)
    m_cyan = ck.make_pbr_solid("Mat_OA_Cyan", "#45E6FF", rough=0.14, coat=0.65, ao_str=0.06)
    m_plasma = ck.make_pbr_solid("Mat_OA_Plasma", "#FF4EE0", rough=0.14, coat=0.70, ao_str=0.06)
    m_red = ck.make_pbr_solid("Mat_OA_Red", "#E82D2D", rough=0.24, coat=0.26, ao_str=0.18)
    m_blue = ck.make_pbr_solid("Mat_OA_Blue", "#2884FF", rough=0.24, coat=0.26, ao_str=0.18)
    m_purple = ck.make_pbr_solid("Mat_OA_Purple", "#8C54B8", rough=0.36, ao_str=0.28)
    m_ew = ck.make_pbr_solid("Mat_OA_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_OA_EyeP", "#101824", rough=0.04, coat=0.95, ao_str=0.04)

    # 1. Base : sneakers argent à semelles LED cyan + racines violettes
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.025, sgn * 0.110, 0.022)), (0.195, 0.105, 0.044), bevel_w=0.008, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.020, sgn * 0.110, 0.098)), (0.175, 0.096, 0.118), bevel_w=0.014, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.065, sgn * 0.110, 0.075), (0.062, 0.052, 0.045), u_seg=8, v_seg=4, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.110, 0.155)), 0.040, 0.040), (Vector((0, sgn * 0.090, 0.295)), 0.046, 0.046)], segs=7, mat_idx=2)
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.085, 0.095, 0.036), u_seg=9, v_seg=4, mat_idx=2)
    ob_base = ck.build_final_mesh_obj("Base_OrchideeAimant", bm, [m_silver, m_cyan, m_purple], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : tige verte + cœur plasma magenta + bobine électromagnétique argentée + racines latérales
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.29)), 0.072, 0.072), (Vector((0, 0, 0.64)), 0.058, 0.058)], segs=9, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.032, 0, 0.455), (0.062, 0.062, 0.088), u_seg=9, v_seg=5, mat_idx=1)
    for cz in (0.375, 0.425, 0.475, 0.525, 0.575):
        def eval_coil(u, v, z0=cz):
            ang, ta = 2 * math.pi * u, 2 * math.pi * v
            r = 0.088 + 0.015 * math.cos(ta)
            return Vector((r * math.cos(ang), r * math.sin(ang), z0 + 0.015 * math.sin(ta)))
        add_closed_torus(bm, uv, 12, 5, eval_coil, mat_idx=2)
    for ri in range(4):
        a = math.radians(ri * 90.0 + 45.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.05 * ca, 0.05 * sa, 0.315)), 0.022, 0.020), (Vector((0.18 * ca, 0.18 * sa, 0.255)), 0.008, 0.008)], segs=5, mat_idx=3)
    ob_stem = ck.build_final_mesh_obj("Stem_OrchideeAimant", bm, [m_stem, m_plasma, m_silver, m_purple], col, shading_mode="smooth")

    # 3. Limbs : bras foliés avec 2 gros aimants en U au bout des poignets
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.085, 0.575)), 0.032, 0.032), (Vector((0.04, sgn * 0.215, 0.470)), 0.028, 0.028), (Vector((0.12, sgn * 0.275, 0.405)), 0.036, 0.036)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.13, sgn * 0.285, 0.395), (0.042, 0.042, 0.042), u_seg=7, v_seg=4, mat_idx=1)
        # Support métallique reliant le poignet au socle de l'aimant en U
        add_smooth_loft(bm, uv, [(Vector((0.13, sgn * 0.285, 0.395)), 0.024, 0.024), (Vector((0.16, sgn * 0.315, 0.272)), 0.024, 0.024)], segs=6, mat_idx=1)
        m_a, m_b = (2, 2) if sgn < 0 else (3, 3)
        add_stud_magnet_u(bm, uv, Vector((0.16, sgn * 0.315, 0.335)), (sgn * 0.35, 0.45, 0), 0.72, 1, m_a, m_b)
    ob_limbs = ck.build_final_mesh_obj("Limbs_OrchideeAimant", bm, [m_stem, m_silver, m_blue, m_red], col, shading_mode="smooth")

    # 4. Core : tête rose orchidée + grands yeux cyan + visière sci-fi translucide
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.780), (0.138, 0.148, 0.132), u_seg=14, v_seg=7, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.118, sgn * 0.056, 0.785))
        add_smooth_sphere(bm, uv, ec, (0.028, 0.034, 0.034), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.015, sgn * -0.002, 0)), (0.018, 0.022, 0.022), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.024, 0, 0)), (0.010, 0.012, 0.012), u_seg=5, v_seg=3, mat_idx=3)
    # Visière cyan + sourire intégré
    add_smooth_box(bm, uv, Vector((0.125, 0, 0.842)), (0.058, 0.245, 0.042), bevel_w=0.010, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.122, 0, 0.728)), (0.024, 0.068, 0.012), bevel_w=0.004, segs=1, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_OrchideeAimant", bm, [m_petal, m_ew, m_cyan, m_ep], col, shading_mode="smooth")

    # 5. Head : 5 grands pétales d'orchidée derrière la tête + aimants géants en U verticaux gauche/droite
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.655), (0.072, 0.072, 0.024), u_seg=8, v_seg=3, mat_idx=0)
    for ang_d in (90, 22, 158, -32, 212):
        a = math.radians(ang_d)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_sphere(bm, uv, (-0.065, 0.165 * ca, 0.805 + 0.165 * sa), (0.036, 0.115, 0.128), rot_euler=(0, 0.15, a), u_seg=8, v_seg=4, mat_idx=0)
    # 2 aimants latéraux massifs orientés vers le haut (-Y rouge, +Y bleu) + bras de support au col
    add_smooth_loft(bm, uv, [(Vector((0.0, -0.225, 0.790)), 0.022, 0.022), (Vector((0.0, 0.0, 0.750)), 0.026, 0.026), (Vector((0.0, 0.225, 0.790)), 0.022, 0.022)], segs=6, mat_idx=1)
    add_stud_magnet_u(bm, uv, Vector((0.0, -0.225, 0.885)), (0, 0, math.radians(-90)), 1.02, 1, 2, 2)
    add_stud_magnet_u(bm, uv, Vector((0.0, 0.225, 0.885)), (0, 0, math.radians(90)), 1.02, 1, 3, 3)
    ob_head = ck.build_final_mesh_obj("Head_OrchideeAimant", bm, [m_petal, m_silver, m_red, m_blue], col, shading_mode="smooth")

    # 6. Hat : casque cyber DJ argenté + anneaux plasma + 2 antennes ressort bleues
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_hp_arc(u, v):
        ang = math.pi * (-0.55 + 1.10 * u)
        ta = 2 * math.pi * v
        r = 0.155 + 0.018 * math.cos(ta)
        return Vector((0.015 * math.sin(ta), r * math.sin(ang), 0.815 + r * math.cos(ang)))
    add_closed_torus(bm, uv, 12, 5, eval_hp_arc, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0, sgn * 0.155, 0.825), (0.056, 0.032, 0.058), u_seg=8, v_seg=4, mat_idx=0)
        add_smooth_sphere(bm, uv, (0, sgn * 0.170, 0.825), (0.036, 0.016, 0.038), u_seg=7, v_seg=3, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.075, 0.960)), 0.014, 0.014), (Vector((0, sgn * 0.125, 1.075)), 0.012, 0.012)], segs=5, mat_idx=2)
        add_smooth_sphere(bm, uv, (0, sgn * 0.128, 1.085), (0.022, 0.022, 0.022), u_seg=6, v_seg=4, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Hat_OrchideeAimant", bm, [m_silver, m_plasma, m_blue], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.56)), "Head": Vector((0, 0, 0.78)), "Hat": Vector((0, 0, 1.05))}
    return finalize_plant_v4("OrchideeAimant", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (236, 78, 168), cam_dist_mult=3.35)


# ==============================================================================
# PLANTE 5 : MAÏS POPCORN (< 4 500 tris)
# ==============================================================================

def build_mais_popcorn() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("MaisPopcorn")
    m_corn = ck.make_chiseled_skin_mat("Mat_MP_Corn", [(0.05, "#CE8A08"), (0.50, "#F6C222"), (0.95, "#FFE664")], rough=0.28, ao_str=0.34)
    m_vest = make_stripe_wave_mat("Mat_MP_Vest", "#D43832", "#F7EED7", dir_mode="Y", scale=12.0, rough=0.38)
    m_red = ck.make_pbr_solid("Mat_MP_Red", "#D43832", rough=0.28, coat=0.20, ao_str=0.24)
    m_cream = ck.make_pbr_solid("Mat_MP_Cream", "#F7F1DF", rough=0.38, ao_str=0.20)
    m_husk = ck.make_veined_foliage_mat("Mat_MP_Husk", [(0.0, "#418824"), (0.5, "#6BB83C"), (0.92, "#9CE864")], vein_hex="#CAFF96")
    m_gold = ck.make_pbr_metal("Mat_MP_Gold", "#E8B838", rough=0.22, metal=0.82, coat=0.24)
    m_pop = ck.make_chiseled_skin_mat("Mat_MP_Pop", [(0.05, "#F2CA68"), (0.55, "#FFF4CE"), (0.95, "#FFFFFF")], rough=0.44, sss=0.14, ao_str=0.28)
    m_cyan = ck.make_pbr_solid("Mat_MP_Cyan", "#32C8FF", rough=0.14, coat=0.60, ao_str=0.08)
    m_mouth = ck.make_pbr_solid("Mat_MP_Mouth", "#42161E", rough=0.44, ao_str=0.32)

    # 1. Base : baskets cinéma rayées rouge/crème + cols feuilles vertes
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.025, sgn * 0.115, 0.020)), (0.195, 0.105, 0.040), bevel_w=0.008, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.005, sgn * 0.115, 0.088)), (0.145, 0.095, 0.105), bevel_w=0.012, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.080, sgn * 0.115, 0.068), (0.055, 0.052, 0.045), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.005, sgn * 0.115, 0.155), (0.062, 0.062, 0.028), u_seg=8, v_seg=3, mat_idx=2)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.115, 0.160)), 0.036, 0.036), (Vector((0, sgn * 0.095, 0.295)), 0.042, 0.042)], segs=7, mat_idx=2)
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.095, 0.105, 0.038), u_seg=9, v_seg=4, mat_idx=2)
    ob_base = ck.build_final_mesh_obj("Base_MaisPopcorn", bm, [m_vest, m_cream, m_husk], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : épi de maïs jaune + veste varsity cinéma ouverte rayée rouge/crème
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.285)), 0.115, 0.125), (Vector((0, 0, 0.480)), 0.132, 0.142), (Vector((0, 0, 0.665)), 0.124, 0.134)], segs=12, mat_idx=0)
    add_smooth_box(bm, uv, Vector((-0.055, 0, 0.485)), (0.115, 0.285, 0.280), bevel_w=0.016, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.045, sgn * 0.105, 0.485)), (0.125, 0.090, 0.275), bevel_w=0.014, segs=1, mat_idx=1)
    ob_stem = ck.build_final_mesh_obj("Stem_MaisPopcorn", bm, [m_corn, m_vest], col, shading_mode="smooth")

    # 3. Limbs : bras verts tenant 2 pistolets popcorn rayés à canons laiton/or
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.145, 0.560)), 0.038, 0.038), (Vector((0.08, sgn * 0.245, 0.495)), 0.034, 0.034), (Vector((0.18, sgn * 0.265, 0.535)), 0.036, 0.036)], segs=6, mat_idx=0)
        # Corps pistolet popcorn + poignée + canon doré
        gc = Vector((0.235, sgn * 0.265, 0.565))
        add_smooth_box(bm, uv, gc, (0.155, 0.072, 0.082), bevel_w=0.014, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, gc + Vector((-0.03, 0, -0.065)), (0.048, 0.042, 0.078), rot_euler=(0, 0.18, 0), bevel_w=0.008, segs=1, mat_idx=2)
        add_smooth_loft(bm, uv, [(gc + Vector((0.075, 0, 0.008)), 0.024, 0.024), (gc + Vector((0.135, 0, 0.008)), 0.034, 0.034)], segs=8, mat_idx=3)
    ob_limbs = ck.build_final_mesh_obj("Limbs_MaisPopcorn", bm, [m_husk, m_vest, m_red, m_gold], col, shading_mode="smooth")

    # 4. Core : haut de l'épi + sourire joyeux + lunettes 3D blanc/rouge/cyan
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.695)), 0.122, 0.130), (Vector((0, 0, 0.945)), 0.112, 0.118)], segs=12, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.118, 0, 0.768), (0.032, 0.072, 0.036), u_seg=8, v_seg=4, mat_idx=4)
    add_smooth_box(bm, uv, Vector((0.128, 0, 0.855)), (0.034, 0.235, 0.068), bevel_w=0.006, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.142, -0.056, 0.855)), (0.014, 0.075, 0.046), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.142, 0.056, 0.855)), (0.014, 0.075, 0.046), bevel_w=0.004, segs=1, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_MaisPopcorn", bm, [m_corn, m_cream, m_red, m_cyan, m_mouth], col, shading_mode="smooth")

    # 5. Head : collerette de 4 feuilles de maïs évasées autour du cou
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.675), (0.128, 0.134, 0.026), u_seg=10, v_seg=3, mat_idx=0)
    for fi in range(4):
        a = math.radians(fi * 90.0 + 45.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((0.105 * ca, 0.105 * sa, 0.680)), 0.052, 0.024),
            (Vector((0.205 * ca, 0.205 * sa, 0.775)), 0.038, 0.016),
            (Vector((0.265 * ca, 0.265 * sa, 0.725)), 0.010, 0.008),
        ], segs=5, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_MaisPopcorn", bm, [m_corn, m_husk], col, shading_mode="smooth")

    # 6. Hat : gros nuage moelleux de popcorn éclaté (posé sur le sommet de l'épi)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    puffs = (
        (0.0, 0.0, 1.015, 0.108),
        (0.085, 0.0, 0.980, 0.078),
        (-0.085, 0.0, 0.980, 0.078),
        (0.0, 0.095, 0.980, 0.082),
        (0.0, -0.095, 0.980, 0.082),
        (0.055, 0.065, 1.080, 0.068),
        (-0.055, -0.065, 1.080, 0.068),
        (0.0, 0.0, 1.135, 0.075),
    )
    for px, py, pz, pr in puffs:
        add_smooth_sphere(bm, uv, (px, py, pz), (pr, pr * 1.04, pr * 0.96), u_seg=8, v_seg=5, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Hat_MaisPopcorn", bm, [m_pop], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Head": Vector((0, 0, 0.48)), "Core": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 1.00))}
    sockets = {
        "Limbs": {"Attach_Center": [0, 1.8, 0], "Muzzle_L": [1.32, 2.04, -0.95], "Muzzle_R": [1.32, 2.04, 0.95]},
        "Core": {"Attach_Bottom": [0, 3.0, 0], "Muzzle": [0.75, 2.85, 0], "Muzzle_Core": [0.75, 2.85, 0]},
    }
    return finalize_plant_v4("MaisPopcorn", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (246, 194, 34), cam_dist_mult=3.35, sockets_studs=sockets)


# ==============================================================================
# HELPERS GÉNÉRIQUES ZOMBIE LOT 2 (17 os, 5 submeshes + Equip_*)
# ==============================================================================

def _build_zombie_std_limbs_legs(mats: dict, root_col, boot_mat_key: str, pant_mat_key: str, sleeve_mat_key: str, glove_mat_key: str, kneepad_key: str | None = None, roller_boots: bool = False):
    """Construit Mesh_Arms et Mesh_Legs lissés (4350-5200 tris totaux sur le zombie)."""
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        y = sgn * 0.195
        add_smooth_loft(bm, uv, [(Vector((0.0, y, 0.790)), 0.056, 0.056), (Vector((0.062, y * 1.02, 0.740)), 0.054, 0.054), (Vector((0.125, y * 1.04, 0.690)), 0.052, 0.052)], segs=16, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.125, y * 1.04, 0.690)), 0.050, 0.050), (Vector((0.205, y * 1.03, 0.665)), 0.047, 0.047), (Vector((0.285, y * 1.02, 0.640)), 0.044, 0.044)], segs=16, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.315, y * 1.02, 0.635), (0.052, 0.046, 0.050), u_seg=14, v_seg=8, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.125, y * 1.08, 0.695), (0.058, 0.052, 0.052), u_seg=12, v_seg=6, mat_idx=1)
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, [mats[sleeve_mat_key], mats[glove_mat_key]], root_col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        y = sgn * 0.095
        add_smooth_loft(bm, uv, [(Vector((0, y, 0.430)), 0.068, 0.068), (Vector((0.008, y, 0.340)), 0.063, 0.063), (Vector((0.01, y, 0.250)), 0.058, 0.058), (Vector((0.005, y, 0.180)), 0.055, 0.055), (Vector((0, y, 0.110)), 0.052, 0.052)], segs=18, mat_idx=0)
        if kneepad_key:
            add_smooth_box(bm, uv, Vector((0.062, y, 0.255)), (0.042, 0.088, 0.078), bevel_w=0.010, segs=2, mat_idx=2)
        bz = 0.085 if roller_boots else 0.060
        add_smooth_box(bm, uv, Vector((0.025, y, bz)), (0.185, 0.105, 0.115), bevel_w=0.014, segs=2, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.085, y, bz - 0.010), (0.065, 0.056, 0.048), u_seg=14, v_seg=7, mat_idx=1)
    leg_mats = [mats[pant_mat_key], mats[boot_mat_key]] + ([mats[kneepad_key]] if kneepad_key else [])
    ob_legs = ck.build_final_mesh_obj("Mesh_Legs", bm, leg_mats, root_col, shading_mode="smooth", ground_to_zero=not roller_boots)
    return ob_arms, ob_legs


def _bind_equip(arm_obj, equip_ob, bone_name: str, second_bone: str | None = None):
    equip_ob.vertex_groups.clear()
    if second_bone is None:
        vg = equip_ob.vertex_groups.new(name=bone_name)
        vg.add([v.index for v in equip_ob.data.vertices], 1.0, "REPLACE")
    else:
        vg_l = equip_ob.vertex_groups.new(name=bone_name)
        vg_r = equip_ob.vertex_groups.new(name=second_bone)
        for v in equip_ob.data.vertices:
            if v.co.y >= 0.0:
                vg_l.add([v.index], 1.0, "REPLACE")
            else:
                vg_r.add([v.index], 1.0, "REPLACE")
    equip_ob.parent = arm_obj
    mod = equip_ob.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj


def _make_zombie_base_head(mats: dict, root_col, head_c: Vector, htilt, extra_mats=None, squint_r=False, tongue_out=False):
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.005, 0, 0.80)), 0.058, 0.056), (Vector((0.015, 0, 0.90)), 0.054, 0.052)], segs=8, mat_idx=0)
    zk.add_rounded_block_head(bm, uv, head_c, rx=0.168, ry=0.176, rz=0.176, tilt_euler=htilt, mat_idx=0)
    zk.add_zombie_face_features(
        bm, uv, head_c, head_rx=0.168, tilt_euler=htilt, eye_scale_l=1.18, eye_scale_r=0.95 if squint_r else 1.15,
        squint_l=False, squint_r=squint_r, tongue_out=tongue_out,
        mat_idx_map={"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7},
    )
    mlist = [mats["skin"], mats["skin_dark"], mats["eye_white"], mats["eye_pupil"], mats["eye_glint"], mats["mouth_dark"], mats["teeth"], mats["tongue"]] + (extra_mats or [])
    return bm, uv, mlist


# ==============================================================================
# ZOMBIE 1 : ZOMBIE BELIER (17 os + Equip_FridgeDoor)
# ==============================================================================

def build_zombie_belier() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieBelier")
    mats = zk.build_fusion_a_materials("ZB", skin_tone="olive")
    mats["slate"] = ck.make_chiseled_skin_mat("Mat_ZB_Slate", [(0.05, "#424C56"), (0.50, "#667380"), (0.95, "#8C9AA8")], rough=0.40, ao_str=0.38)
    mats["hazard"] = make_stripe_wave_mat("Mat_ZB_Hazard", "#F5C21B", "#22262E", dir_mode="DIAGONAL", scale=7.5, rough=0.36)
    mats["yellow"] = ck.make_pbr_solid("Mat_ZB_Yellow", "#F5C21B", rough=0.28, coat=0.22, ao_str=0.22)
    mats["dark"] = ck.make_pbr_solid("Mat_ZB_Dark", "#2A3038", rough=0.46, ao_str=0.36)
    mats["cream"] = ck.make_pbr_solid("Mat_ZB_Cream", "#ECE5D0", rough=0.28, coat=0.24, ao_str=0.24)
    mats["chrome"] = ck.make_pbr_metal("Mat_ZB_Chrome", "#D6E0EA", rough=0.14, metal=0.92, coat=0.35)
    mats["red"] = ck.make_pbr_solid("Mat_ZB_Red", "#E83838", rough=0.28, ao_str=0.18)
    mats["cyan"] = ck.make_pbr_solid("Mat_ZB_Cyan", "#35B8E8", rough=0.28, ao_str=0.18)
    mats["green"] = ck.make_pbr_solid("Mat_ZB_Green", "#58C848", rough=0.28, ao_str=0.18)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(3), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : casque de chantier/bélier gris ardoise + bande centrale jaune
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((-0.005, 0, 0.095)), (0.188, 0.192, 0.135), u_seg=14, v_seg=7, mat_idx=0)
    add_smooth_box(bm, uv, head_c + Vector((0.02, 0, 0.160)), (0.280, 0.056, 0.120), bevel_w=0.014, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, head_c + Vector((0.125, 0, 0.105)), (0.090, 0.235, 0.032), bevel_w=0.008, segs=1, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["slate"], mats["yellow"]], root_col, shading_mode="smooth")

    # Mesh_Torso : veste grise à épaules rayées danger noir/jaune + ceinture (non-coplanaire)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.43)), 0.135, 0.165), (Vector((0, 0, 0.54)), 0.142, 0.175), (Vector((0, 0, 0.64)), 0.145, 0.185), (Vector((0, 0, 0.74)), 0.135, 0.170), (Vector((0, 0, 0.83)), 0.125, 0.155)], segs=20, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.0, 0, 0.785)), (0.242, 0.362, 0.108), bevel_w=0.016, segs=2, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.0, 0, 0.468)), (0.292, 0.352, 0.066), bevel_w=0.012, segs=2, mat_idx=2)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["slate"], mats["hazard"], mats["dark"]], root_col, shading_mode="smooth")

    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "dark", "dark", "slate", "yellow", kneepad_key="slate")

    # Equip_FridgeDoor : porte de frigo crème devant le torse + poignée chrome + bande danger + 4 aimants
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    fc = Vector((0.320, 0.0, 0.560))
    add_smooth_box(bm, uv, fc, (0.095, 0.415, 0.560), bevel_w=0.022, segs=2, mat_idx=0)
    add_smooth_box(bm, uv, fc + Vector((0.036, 0, -0.215)), (0.036, 0.390, 0.085), bevel_w=0.008, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, fc + Vector((0.062, -0.145, 0.010)), (0.036, 0.028, 0.165), bevel_w=0.008, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, fc + Vector((0.052, -0.02, 0.155)), (0.020, 0.065, 0.065), bevel_w=0.004, segs=1, mat_idx=3)
    add_smooth_sphere(bm, uv, fc + Vector((0.052, 0.105, 0.130)), (0.016, 0.038, 0.038), u_seg=8, v_seg=4, mat_idx=4)
    add_smooth_box(bm, uv, fc + Vector((0.052, 0.02, 0.030)), (0.020, 0.062, 0.055), bevel_w=0.004, segs=1, mat_idx=5)
    add_smooth_box(bm, uv, fc + Vector((0.052, 0.095, -0.075)), (0.020, 0.078, 0.042), bevel_w=0.004, segs=1, mat_idx=6)
    ob_eq = ck.build_final_mesh_obj("Equip_FridgeDoor", bm, [mats["cream"], mats["hazard"], mats["chrome"], mats["red"], mats["cyan"], mats["green"], mats["yellow"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieBelier", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Chest")
    return _finalize_zombie("ZombieBelier", arm_obj, parts, ob_eq, (245, 194, 27))


# ==============================================================================
# ZOMBIE 2 : ZOMBIE CHEF METAL (17 os + Equip_PotHat)
# ==============================================================================

def build_zombie_chef_metal() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieChefMetal")
    mats = zk.build_fusion_a_materials("ZCM", skin_tone="olive")
    mats["steel"] = ck.make_pbr_metal("Mat_ZCM_Steel", "#C4CDD8", rough=0.22, metal=0.88, coat=0.28)
    mats["copper"] = ck.make_pbr_metal("Mat_ZCM_Copper", "#D88254", rough=0.24, metal=0.84, coat=0.22)
    mats["iron"] = ck.make_pbr_metal("Mat_ZCM_Iron", "#363A42", rough=0.40, metal=0.76, coat=0.14)
    mats["white"] = ck.make_pbr_solid("Mat_ZCM_White", "#F4F6F9", rough=0.44, ao_str=0.28)
    mats["red"] = ck.make_pbr_solid("Mat_ZCM_Red", "#E03838", rough=0.38, ao_str=0.28)
    mats["check"] = make_checker_mat("Mat_ZCM_Check", "#1E2228", "#F4F6F8", scale=14.0, rough=0.42)
    mats["dark"] = ck.make_pbr_solid("Mat_ZCM_Dark", "#252930", rough=0.44, ao_str=0.34)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt, extra_mats=[mats["dark"]], squint_r=True, tongue_out=True)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, head_c + Vector((0.168, sgn * 0.042, -0.028)), (0.026, 0.072, 0.022), rot_euler=(sgn * -0.25, 0, 0), bevel_w=0.008, segs=1, mat_idx=8)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : bandeau rouge sous la marmite + collerette chef
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((0, 0, 0.095)), (0.174, 0.180, 0.042), u_seg=12, v_seg=4, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["red"]], root_col, shading_mode="smooth")

    # Mesh_Torso : tablier blanc + foulard rouge + couvercle métallique en bouclier ventral
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.42)), 0.138, 0.165), (Vector((0, 0, 0.54)), 0.142, 0.175), (Vector((0, 0, 0.65)), 0.145, 0.182), (Vector((0, 0, 0.75)), 0.134, 0.165), (Vector((0, 0, 0.83)), 0.122, 0.148)], segs=20, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.015, 0, 0.835), (0.118, 0.125, 0.042), u_seg=14, v_seg=5, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.178, 0, 0.560), (0.045, 0.145, 0.145), u_seg=16, v_seg=6, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.222, 0, 0.560), (0.025, 0.028, 0.028), u_seg=10, v_seg=5, mat_idx=2)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["white"], mats["red"], mats["steel"]], root_col, shading_mode="smooth")

    # Mesh_Arms : bras nus verts + poêle fonte (-Y) + louche acier (+Y)
    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "dark", "check", "white", "skin")
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        y = sgn * 0.195
        add_smooth_loft(bm, uv, [(Vector((0.0, y, 0.790)), 0.056, 0.056), (Vector((0.062, y * 1.02, 0.740)), 0.053, 0.053), (Vector((0.125, y * 1.04, 0.690)), 0.050, 0.050)], segs=16, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.125, y * 1.04, 0.690)), 0.048, 0.048), (Vector((0.205, y * 1.03, 0.665)), 0.045, 0.045), (Vector((0.285, y * 1.02, 0.640)), 0.042, 0.042)], segs=16, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.315, y * 1.02, 0.635), (0.050, 0.044, 0.048), u_seg=14, v_seg=7, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.32, -0.20, 0.625)), (0.14, 0.026, 0.028), bevel_w=0.005, segs=2, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.435, -0.20, 0.610), (0.125, 0.125, 0.036), u_seg=16, v_seg=6, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.35, 0.20, 0.625)), (0.19, 0.018, 0.018), bevel_w=0.004, segs=2, mat_idx=3)
    add_smooth_sphere(bm, uv, (0.455, 0.20, 0.610), (0.052, 0.052, 0.038), u_seg=12, v_seg=5, mat_idx=3)
    bpy.data.objects.remove(ob_arms, do_unlink=True)
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, [mats["white"], mats["skin"], mats["iron"], mats["steel"]], root_col, shading_mode="smooth")

    # Equip_PotHat : grande marmite inox renversée sur la tête + 2 anses cuivre soudées au bord
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 1.115)), 0.198, 0.202), (Vector((0, 0, 1.225)), 0.195, 0.199), (Vector((0, 0, 1.335)), 0.192, 0.196)], segs=22, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 1.335), (0.190, 0.194, 0.032), u_seg=16, v_seg=5, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0, sgn * 0.204, 1.225)), (0.055, 0.068, 0.030), rot_euler=(sgn * 0.25, 0, 0), bevel_w=0.008, segs=1, mat_idx=1)
    ob_eq = ck.build_final_mesh_obj("Equip_PotHat", bm, [mats["steel"], mats["copper"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieChefMetal", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Hat")
    return _finalize_zombie("ZombieChefMetal", arm_obj, parts, ob_eq, (196, 205, 216))


# ==============================================================================
# ZOMBIE 3 : ZOMBIE BARIL TOX (17 os + Equip_Barrel)
# ==============================================================================

def build_zombie_baril_tox() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieBarilTox")
    mats = zk.build_fusion_a_materials("ZBT", skin_tone="olive")
    mats["yellow"] = ck.make_chiseled_skin_mat("Mat_ZBT_Yellow", [(0.05, "#C48A10"), (0.50, "#F5BE24"), (0.95, "#FFE05E")], rough=0.36, ao_str=0.36)
    mats["black"] = ck.make_pbr_solid("Mat_ZBT_Black", "#242830", rough=0.40, ao_str=0.36)
    mats["ooze"] = ck.make_pbr_solid("Mat_ZBT_Ooze", "#8CFF2E", rough=0.14, coat=0.75, ao_str=0.08)
    mats["hazard"] = make_stripe_wave_mat("Mat_ZBT_Hazard", "#F5BE24", "#22262E", dir_mode="DIAGONAL", scale=7.0, rough=0.38)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt, extra_mats=[mats["black"], mats["ooze"]])
    # Masque à gaz à 2 filtres vert acide
    add_smooth_sphere(bm, uv, head_c + Vector((0.155, 0, -0.055)), (0.075, 0.095, 0.072), u_seg=9, v_seg=4, mat_idx=8)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, head_c + Vector((0.165, sgn * 0.088, -0.065)), (0.048, 0.048, 0.048), u_seg=8, v_seg=4, mat_idx=9)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : casque chantier noir à bande jaune
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((0, 0, 0.115)), (0.184, 0.186, 0.120), u_seg=13, v_seg=6, mat_idx=0)
    add_smooth_box(bm, uv, head_c + Vector((0.04, 0, 0.155)), (0.295, 0.056, 0.095), bevel_w=0.012, segs=1, mat_idx=1)
    add_smooth_sphere(bm, uv, head_c + Vector((0.045, 0, 0.082)), (0.210, 0.195, 0.022), u_seg=12, v_seg=3, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["black"], mats["yellow"]], root_col, shading_mode="smooth")

    # Mesh_Torso : combinaison hazmat jaune + bretelles noires + 2 fioles vertes à la ceinture
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.42)), 0.135, 0.162), (Vector((0, 0, 0.54)), 0.142, 0.172), (Vector((0, 0, 0.65)), 0.145, 0.180), (Vector((0, 0, 0.74)), 0.136, 0.165), (Vector((0, 0, 0.83)), 0.125, 0.150)], segs=20, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0, 0, 0.465)), (0.292, 0.352, 0.062), bevel_w=0.012, segs=2, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0, sgn * 0.085, 0.665)), (0.282, 0.042, 0.270), bevel_w=0.008, segs=2, mat_idx=1)
    for vx in (-0.03, 0.04):
        add_smooth_loft(bm, uv, [(Vector((0.12 + vx, -0.15, 0.43)), 0.022, 0.022), (Vector((0.12 + vx, -0.15, 0.54)), 0.022, 0.022)], segs=8, mat_idx=2)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["yellow"], mats["black"], mats["ooze"]], root_col, shading_mode="smooth")

    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "black", "yellow", "yellow", "black", kneepad_key="black")

    # Equip_Barrel : gros baril rayé jaune/noir sur l'épaule droite (-Y) écarté du visage
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [
        (Vector((-0.14, -0.32, 0.92)), 0.165, 0.165),
        (Vector((0.02, -0.32, 1.00)), 0.172, 0.172),
        (Vector((0.18, -0.32, 1.08)), 0.165, 0.165),
    ], segs=20, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.19, -0.32, 1.08), (0.045, 0.125, 0.125), u_seg=12, v_seg=5, mat_idx=1)
    for dy in (-0.08, 0.0, 0.08):
        add_smooth_loft(bm, uv, [(Vector((0.18, -0.32 + dy, 1.13)), 0.026, 0.022), (Vector((0.21, -0.32 + dy, 0.94)), 0.016, 0.014)], segs=6, mat_idx=1)
    ob_eq = ck.build_final_mesh_obj("Equip_Barrel", bm, [mats["hazard"], mats["ooze"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieBarilTox", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Chest")
    return _finalize_zombie("ZombieBarilTox", arm_obj, parts, ob_eq, (140, 255, 46))


# ==============================================================================
# ZOMBIE 4 : ZOMBIE CRYO (17 os + Equip_CryoTank)
# ==============================================================================

def build_zombie_cryo() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieCryo")
    mats = zk.build_fusion_a_materials("ZCR", skin_tone="cyan")
    mats["skin"] = ck.make_chiseled_skin_mat("Mat_ZCR_Skin", [(0.05, "#4E95B0"), (0.50, "#7EC8E0"), (0.95, "#B0EAFA")], rough=0.34, sss=0.08, ao_str=0.38)
    mats["skin_dark"] = ck.make_pbr_solid("Mat_ZCR_SkinDark", "#3B778F", rough=0.42, ao_str=0.36)
    mats["parka"] = ck.make_chiseled_skin_mat("Mat_ZCR_Parka", [(0.05, "#3E84B8"), (0.50, "#66B4EA"), (0.95, "#9AD6FF")], rough=0.40, ao_str=0.34)
    mats["navy"] = ck.make_pbr_solid("Mat_ZCR_Navy", "#273C58", rough=0.44, ao_str=0.36)
    mats["fur"] = ck.make_pbr_solid("Mat_ZCR_Fur", "#EDF4FA", rough=0.62, ao_str=0.28)
    mats["cyan"] = ck.make_pbr_solid("Mat_ZCR_Cyan", "#4EE8FF", rough=0.14, coat=0.75, ao_str=0.06)
    mats["white"] = ck.make_pbr_solid("Mat_ZCR_White", "#F4F8FC", rough=0.32, ao_str=0.22)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt, extra_mats=[mats["cyan"]])
    add_smooth_sphere(bm, uv, head_c + Vector((0.168, 0, -0.005)), (0.030, 0.032, 0.028), u_seg=8, v_seg=4, mat_idx=8)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : chapka fourrure blanc/marine + lunettes de ski cyan
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((0, 0, 0.115)), (0.184, 0.190, 0.125), u_seg=13, v_seg=6, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, head_c + Vector((0, sgn * 0.182, 0.015)), (0.120, 0.048, 0.145), bevel_w=0.012, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, head_c + Vector((0.138, 0, 0.100)), (0.062, 0.245, 0.075), bevel_w=0.014, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, head_c + Vector((0.166, 0, 0.100)), (0.024, 0.195, 0.048), bevel_w=0.006, segs=1, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["navy"], mats["fur"], mats["cyan"]], root_col, shading_mode="smooth")

    # Mesh_Torso : doudoune bleu glacier + col fourrure blanche
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.42)), 0.142, 0.168), (Vector((0, 0, 0.54)), 0.148, 0.178), (Vector((0, 0, 0.65)), 0.152, 0.186), (Vector((0, 0, 0.74)), 0.140, 0.170), (Vector((0, 0, 0.83)), 0.128, 0.155)], segs=20, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.835), (0.138, 0.155, 0.045), u_seg=14, v_seg=5, mat_idx=1)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["parka"], mats["fur"]], root_col, shading_mode="smooth")

    # Mesh_Arms : manches doudoune + pistolet cryo à cristaux de glace devant
    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "white", "navy", "parka", "navy", kneepad_key="parka")
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        y = sgn * 0.195
        add_smooth_loft(bm, uv, [(Vector((0.0, y, 0.790)), 0.056, 0.056), (Vector((0.062, y * 1.02, 0.740)), 0.054, 0.054), (Vector((0.125, y * 1.04, 0.690)), 0.052, 0.052)], segs=16, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.125, y * 1.04, 0.690)), 0.050, 0.050), (Vector((0.205, y * 0.88, 0.665)), 0.047, 0.047), (Vector((0.285, y * 0.75, 0.640)), 0.044, 0.044)], segs=16, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.310, y * 0.68, 0.635), (0.050, 0.046, 0.048), u_seg=14, v_seg=7, mat_idx=1)
    # Blaster Cryo tenu entre les deux mains
    add_smooth_box(bm, uv, Vector((0.365, 0, 0.645)), (0.245, 0.088, 0.095), bevel_w=0.016, segs=2, mat_idx=2)
    add_smooth_loft(bm, uv, [(Vector((0.48, 0, 0.645)), 0.052, 0.052), (Vector((0.57, 0, 0.645)), 0.022, 0.022)], segs=10, mat_idx=3)
    bpy.data.objects.remove(ob_arms, do_unlink=True)
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, [mats["parka"], mats["navy"], mats["white"], mats["cyan"]], root_col, shading_mode="smooth")

    # Equip_CryoTank : 2 bonbonnes cryo blanches sur le dos + manomètres cyan
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((-0.205, sgn * 0.115, 0.50)), 0.068, 0.068), (Vector((-0.205, sgn * 0.115, 0.85)), 0.068, 0.068)], segs=12, mat_idx=0)
        add_smooth_sphere(bm, uv, (-0.205, sgn * 0.115, 0.865), (0.065, 0.065, 0.045), u_seg=10, v_seg=4, mat_idx=0)
        add_smooth_sphere(bm, uv, (-0.205, sgn * 0.185, 0.725), (0.036, 0.018, 0.036), u_seg=8, v_seg=4, mat_idx=1)
    ob_eq = ck.build_final_mesh_obj("Equip_CryoTank", bm, [mats["white"], mats["cyan"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieCryo", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Chest")
    return _finalize_zombie("ZombieCryo", arm_obj, parts, ob_eq, (78, 232, 255))


# ==============================================================================
# ZOMBIE 5 : ZOMBIE ROLLER (17 os + Equip_RollerSkates)
# ==============================================================================

def build_zombie_roller() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieRoller")
    mats = zk.build_fusion_a_materials("ZRL", skin_tone="olive")
    mats["skin"] = ck.make_chiseled_skin_mat("Mat_ZRL_Skin", [(0.05, "#428E76"), (0.50, "#72C4AA"), (0.95, "#A0EAD4")], rough=0.34, ao_str=0.36)
    mats["skin_dark"] = ck.make_pbr_solid("Mat_ZRL_SkinDark", "#316E5B", rough=0.42, ao_str=0.36)
    mats["teal"] = ck.make_pbr_solid("Mat_ZRL_Teal", "#3CC2D4", rough=0.28, coat=0.22, ao_str=0.26)
    mats["pink"] = ck.make_pbr_solid("Mat_ZRL_Pink", "#EC5C78", rough=0.30, coat=0.20, ao_str=0.24)
    mats["yellow"] = ck.make_pbr_solid("Mat_ZRL_Yellow", "#FFE042", rough=0.26, coat=0.24, ao_str=0.18)
    mats["denim"] = ck.make_pbr_solid("Mat_ZRL_Denim", "#567EA8", rough=0.52, ao_str=0.34)
    mats["silver"] = ck.make_pbr_metal("Mat_ZRL_Silver", "#B8C4D0", rough=0.22, metal=0.84, coat=0.22)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt, extra_mats=[mats["pink"], mats["yellow"]], tongue_out=True)
    # Lunettes rétro triangulaires rose & jaune (avancées devant les yeux)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, head_c + Vector((0.180, sgn * 0.068, 0.028)), (0.024, 0.095, 0.052), rot_euler=(sgn * 0.22, 0, 0), bevel_w=0.006, segs=1, mat_idx=8)
    add_smooth_box(bm, uv, head_c + Vector((0.178, 0, 0.048)), (0.022, 0.215, 0.018), bevel_w=0.004, segs=1, mat_idx=9)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : casque roller turquoise à bande jaune + gros casque audio rose
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((0, 0, 0.105)), (0.186, 0.188, 0.130), u_seg=14, v_seg=6, mat_idx=0)
    add_smooth_box(bm, uv, head_c + Vector((0.01, 0, 0.158)), (0.285, 0.058, 0.105), bevel_w=0.014, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, head_c + Vector((0, sgn * 0.195, 0.025)), (0.062, 0.036, 0.065), u_seg=9, v_seg=4, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["teal"], mats["yellow"], mats["pink"]], root_col, shading_mode="smooth")

    # Mesh_Torso : tee-shirt jaune + gilet rose fluo + sac banane turquoise
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.42)), 0.130, 0.158), (Vector((0, 0, 0.65)), 0.138, 0.172), (Vector((0, 0, 0.83)), 0.118, 0.145)], segs=12, mat_idx=0)
    add_smooth_box(bm, uv, Vector((-0.045, 0, 0.650)), (0.145, 0.310, 0.315), bevel_w=0.016, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.055, sgn * 0.100, 0.650)), (0.135, 0.092, 0.310), bevel_w=0.014, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.155, 0, 0.470)), (0.075, 0.145, 0.065), bevel_w=0.012, segs=1, mat_idx=2)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["yellow"], mats["pink"], mats["teal"]], root_col, shading_mode="smooth")

    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "teal", "denim", "skin", "yellow", kneepad_key="teal", roller_boots=True)

    # Equip_RollerSkates : châssis argent + 8 roues jaunes sous les patins (gauche Foot.L / droite Foot.R)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        y = sgn * 0.095
        add_smooth_box(bm, uv, Vector((0.025, y, 0.036)), (0.165, 0.075, 0.020), bevel_w=0.004, segs=1, mat_idx=0)
        for wx in (-0.042, 0.085):
            for wy in (-0.056, 0.056):
                add_smooth_sphere(bm, uv, (wx, y + wy, 0.024), (0.024, 0.016, 0.024), u_seg=7, v_seg=3, mat_idx=1)
    ob_eq = ck.build_final_mesh_obj("Equip_RollerSkates", bm, [mats["silver"], mats["yellow"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieRoller", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Foot.L", "Foot.R")
    return _finalize_zombie("ZombieRoller", arm_obj, parts, ob_eq, (60, 194, 212))


# ==============================================================================
# ZOMBIE 6 : ZOMBIE ASPI CASH (17 os + Equip_VacuumPack)
# ==============================================================================

def build_zombie_aspi_cash() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieAspiCash")
    mats = zk.build_fusion_a_materials("ZAC", skin_tone="olive")
    mats["teal"] = ck.make_chiseled_skin_mat("Mat_ZAC_Teal", [(0.05, "#246476"), (0.50, "#3C92A8"), (0.95, "#60BED4")], rough=0.40, ao_str=0.36)
    mats["orange"] = ck.make_pbr_solid("Mat_ZAC_Orange", "#EC7848", rough=0.34, ao_str=0.28)
    mats["yellow"] = ck.make_pbr_solid("Mat_ZAC_Yellow", "#F4B430", rough=0.28, coat=0.22, ao_str=0.22)
    mats["chrome"] = ck.make_pbr_metal("Mat_ZAC_Chrome", "#CBD4DE", rough=0.18, metal=0.88, coat=0.30)
    mats["hose"] = ck.make_pbr_solid("Mat_ZAC_Hose", "#484E58", rough=0.48, ao_str=0.34)
    mats["gold"] = ck.make_pbr_metal("Mat_ZAC_Gold", "#FFD43B", rough=0.18, metal=0.90, coat=0.35)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))
    bm, uv, mlist = _make_zombie_base_head(mats, root_col, head_c, htilt)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, mlist, root_col, shading_mode="smooth")

    # Mesh_Hat : casquette ouvrier bleu sarcelle + visière orange
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, head_c + Vector((-0.008, 0, 0.135)), (0.175, 0.180, 0.105), u_seg=13, v_seg=5, mat_idx=0)
    add_smooth_box(bm, uv, head_c + Vector((0.155, 0, 0.092)), (0.135, 0.215, 0.024), bevel_w=0.008, segs=1, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["teal"], mats["orange"]], root_col, shading_mode="smooth")

    # Mesh_Torso : combinaison bleu sarcelle + poche orange
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.42)), 0.134, 0.162), (Vector((0, 0, 0.54)), 0.139, 0.170), (Vector((0, 0, 0.65)), 0.142, 0.178), (Vector((0, 0, 0.74)), 0.132, 0.162), (Vector((0, 0, 0.83)), 0.122, 0.148)], segs=20, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.138, 0.068, 0.680)), (0.032, 0.068, 0.072), bevel_w=0.006, segs=2, mat_idx=1)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["teal"], mats["orange"]], root_col, shading_mode="smooth")

    ob_arms, ob_legs = _build_zombie_std_limbs_legs(mats, root_col, "orange", "teal", "teal", "yellow")

    # Equip_VacuumPack : réservoir aspirateur orange sur le dos avec fenêtre pièces d'or + tuyau + embout entonnoir chrome devant
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((-0.22, 0, 0.48)), 0.125, 0.125), (Vector((-0.22, 0, 0.68)), 0.128, 0.128), (Vector((-0.22, 0, 0.88)), 0.125, 0.125)], segs=20, mat_idx=0)
    add_smooth_sphere(bm, uv, (-0.22, 0, 0.90), (0.122, 0.122, 0.055), u_seg=14, v_seg=5, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((-0.22, sgn * 0.125, 0.68)), (0.115, 0.032, 0.165), bevel_w=0.008, segs=2, mat_idx=3)
    add_smooth_loft(bm, uv, [
        (Vector((-0.22, -0.11, 0.50)), 0.032, 0.032),
        (Vector((-0.08, -0.22, 0.42)), 0.032, 0.032),
        (Vector((0.18, -0.20, 0.56)), 0.030, 0.030),
        (Vector((0.34, -0.06, 0.64)), 0.028, 0.028),
    ], segs=12, mat_idx=1)
    add_smooth_loft(bm, uv, [(Vector((0.34, -0.06, 0.64)), 0.030, 0.030), (Vector((0.50, 0.04, 0.67)), 0.032, 0.032), (Vector((0.60, 0.08, 0.69)), 0.088, 0.088)], segs=16, mat_idx=2)
    ob_eq = ck.build_final_mesh_obj("Equip_VacuumPack", bm, [mats["orange"], mats["hose"], mats["chrome"], mats["gold"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieAspiCash", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    _bind_equip(arm_obj, ob_eq, "Chest")
    return _finalize_zombie("ZombieAspiCash", arm_obj, parts, ob_eq, (236, 120, 72))


# ==============================================================================
# HERBES CRIARDES LOT 2 (4 Herbes < 2 400 tris, +X, minZ=0)
# ==============================================================================

def build_rougi_pousse() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("RougiPousse")
    m_green = ck.make_chiseled_skin_mat("Mat_RP_Green", [(0.05, "#4CA83A"), (0.50, "#75D254"), (0.95, "#A6F27E")], rough=0.30, sss=0.14, ao_str=0.36)
    m_mound = ck.make_chiseled_skin_mat("Mat_RP_Mound", [(0.05, "#5A3C24"), (0.50, "#7E5638"), (0.95, "#A0704C")], rough=0.60, ao_str=0.44)
    m_petal = ck.make_pbr_gradient("Mat_RP_Petal", [(0.05, "#FFF0DE"), (0.55, "#FFB6C6"), (0.95, "#F27092")], rough=0.34, sss=0.14, ao_str=0.22)
    m_blush = ck.make_pbr_solid("Mat_RP_Blush", "#FF789B", rough=0.38, ao_str=0.12)
    m_ew = ck.make_pbr_solid("Mat_RP_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_RP_EyeP", "#10161E", rough=0.04, coat=0.95, ao_str=0.04)
    m_dark = ck.make_pbr_solid("Mat_RP_Dark", "#203E1A", rough=0.38, ao_str=0.20)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.036), (0.215, 0.225, 0.055), u_seg=12, v_seg=4, mat_idx=0)
    for ri in range(5):
        a = math.radians(ri * 72.0 + 18.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.12 * ca, 0.12 * sa, 0.062)), 0.036, 0.030), (Vector((0.255 * ca, 0.255 * sa, 0.015)), 0.016, 0.014)], segs=5, mat_idx=0)
    ob_roots = ck.build_final_mesh_obj("Roots_Mound", bm, [m_mound], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.145), (0.125, 0.130, 0.095), u_seg=11, v_seg=5, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.165, 0.175, 0.150), u_seg=14, v_seg=8, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.145, sgn * 0.065, 0.308))
        add_smooth_sphere(bm, uv, ec, (0.036, 0.045, 0.046), u_seg=9, v_seg=5, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.016, sgn * -0.008, 0.002)), (0.025, 0.032, 0.034), u_seg=7, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.032, 0.008, 0.012)), (0.009, 0.011, 0.011), u_seg=5, v_seg=3, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.132, sgn * 0.100, 0.272), (0.026, 0.038, 0.024), u_seg=6, v_seg=4, mat_idx=3)
        add_smooth_box(bm, uv, ec + Vector((-0.010, sgn * 0.004, 0.056)), (0.022, 0.045, 0.011), rot_euler=(sgn * 0.28, 0, 0), bevel_w=0.003, segs=1, mat_idx=4)
    add_smooth_box(bm, uv, Vector((0.146, 0, 0.250)), (0.028, 0.056, 0.010), bevel_w=0.004, segs=1, mat_idx=4)
    ob_body = ck.build_final_mesh_obj("Body_Core", bm, [m_green, m_ew, m_ep, m_blush, m_dark], col, shading_mode="smooth")

    arms = []
    for sgn, nm in ((-1.0, "Arms_Blush_L"), (1.0, "Arms_Blush_R")):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        add_smooth_loft(bm, uv, [(Vector((0.04, sgn * 0.125, 0.185)), 0.032, 0.032), (Vector((0.145, sgn * 0.135, 0.235)), 0.038, 0.026)], segs=6, mat_idx=0)
        arms.append(ck.build_final_mesh_obj(nm, bm, [m_green], col, shading_mode="smooth"))

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for pi in range(4):
        a = math.radians(pi * 90.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_sphere(bm, uv, (0.095 * ca, 0.095 * sa, 0.425), (0.115, 0.105, 0.055), rot_euler=(sa * -0.45, ca * 0.45, a), u_seg=9, v_seg=4, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.458), (0.115, 0.115, 0.052), u_seg=10, v_seg=4, mat_idx=0)
    ob_cap = ck.build_final_mesh_obj("PetalCap", bm, [m_petal], col, shading_mode="smooth")

    explode = {"Roots_Mound": Vector((0, 0, 0)), "Body_Core": Vector((0, 0, 0.16)),
               "Arms_Blush_L": Vector((0, -0.14, 0.18)), "Arms_Blush_R": Vector((0, 0.14, 0.18)), "PetalCap": Vector((0, 0, 0.36))}
    return _finalize_herb("RougiPousse", [ob_roots, ob_body] + arms + [ob_cap], explode, (255, 130, 165), cam_dist_mult=3.35)


def build_rigol_herbe() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("RigolHerbe")
    m_head = ck.make_chiseled_skin_mat("Mat_RG_Head", [(0.05, "#8EC628"), (0.50, "#D8E832"), (0.95, "#F6F872")], rough=0.28, sss=0.14, ao_str=0.34)
    m_green = ck.make_veined_foliage_mat("Mat_RG_Green", [(0.0, "#3D8E26"), (0.5, "#68C43C"), (0.92, "#9DF068")], vein_hex="#CEFF9E")
    m_mound = ck.make_chiseled_skin_mat("Mat_RG_Mound", [(0.05, "#5A3C24"), (0.50, "#7E5638"), (0.95, "#A0704C")], rough=0.60, ao_str=0.44)
    m_white = ck.make_pbr_solid("Mat_RG_White", "#FAFCFF", rough=0.14, coat=0.40, ao_str=0.08)
    m_mouth = ck.make_pbr_solid("Mat_RG_Mouth", "#42141E", rough=0.44, ao_str=0.32)
    m_pink = ck.make_pbr_solid("Mat_RG_Pink", "#F26E84", rough=0.30, coat=0.20, ao_str=0.16)
    m_tear = ck.make_pbr_solid("Mat_RG_Tear", "#4CE0FF", rough=0.10, coat=0.80, ao_str=0.06)
    m_yellow = ck.make_pbr_solid("Mat_RG_Yellow", "#FFD828", rough=0.22, coat=0.35, ao_str=0.12)
    m_dark = ck.make_pbr_solid("Mat_RG_Dark", "#244816", rough=0.34, ao_str=0.22)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.036), (0.215, 0.225, 0.055), u_seg=12, v_seg=4, mat_idx=0)
    for ri in range(5):
        a = math.radians(ri * 72.0 + 10.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.12 * ca, 0.12 * sa, 0.062)), 0.034, 0.028), (Vector((0.250 * ca, 0.250 * sa, 0.015)), 0.014, 0.012)], segs=5, mat_idx=0)
    ob_roots = ck.build_final_mesh_obj("Roots_Mound", bm, [m_mound], col, shading_mode="smooth", ground_to_zero=True)

    # Spring_Stem : 3 anneaux ressort verts/jaunes empilés
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for idx_r, rz in enumerate((0.085, 0.145, 0.205)):
        def eval_spring(u, v, z0=rz):
            ang, ta = 2 * math.pi * u, 2 * math.pi * v
            r = 0.082 + 0.032 * math.cos(ta)
            return Vector((r * math.cos(ang), r * math.sin(ang), z0 + 0.028 * math.sin(ta)))
        add_closed_torus(bm, uv, 14, 5, eval_spring, mat_idx=idx_r % 2)
    ob_spring = ck.build_final_mesh_obj("Spring_Stem", bm, [m_green, m_head], col, shading_mode="smooth")

    # Body_Head : grosse tête jaune-vert hilare + yeux plissés + larmes de joie + large bouche dents blanches
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.365), (0.172, 0.185, 0.155), u_seg=16, v_seg=8, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.132, 0, 0.320), (0.056, 0.118, 0.058), u_seg=10, v_seg=4, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.152, 0, 0.352)), (0.036, 0.155, 0.022), bevel_w=0.006, segs=1, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.148, 0, 0.292), (0.028, 0.062, 0.020), u_seg=7, v_seg=3, mat_idx=3)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.156, sgn * 0.068, 0.398)), (0.022, 0.058, 0.014), rot_euler=(sgn * -0.18, 0, 0), bevel_w=0.004, segs=1, mat_idx=4)
        add_smooth_sphere(bm, uv, (0.140, sgn * 0.105, 0.372), (0.018, 0.024, 0.016), u_seg=6, v_seg=4, mat_idx=5)
    ob_body = ck.build_final_mesh_obj("Body_Head", bm, [m_head, m_mouth, m_white, m_pink, m_dark, m_tear], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0.02, sgn * 0.105, 0.215)), 0.028, 0.028), (Vector((0.125, sgn * 0.045, 0.155)), 0.032, 0.022)], segs=6, mat_idx=0)
    ob_arms = ck.build_final_mesh_obj("Arms_Belly", bm, [m_green], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.018, 0.505)), 0.024, 0.024), (Vector((0, sgn * 0.095, 0.595)), 0.026, 0.016), (Vector((0, sgn * 0.165, 0.540)), 0.016, 0.014)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0, sgn * 0.175, 0.535), (0.030, 0.030, 0.030), u_seg=7, v_seg=4, mat_idx=1)
    ob_ant = ck.build_final_mesh_obj("Antenna_Leaves", bm, [m_green, m_yellow], col, shading_mode="smooth")

    explode = {"Roots_Mound": Vector((0, 0, 0)), "Spring_Stem": Vector((0, 0, 0.12)), "Arms_Belly": Vector((0.12, 0, 0.16)),
               "Body_Head": Vector((0, 0, 0.30)), "Antenna_Leaves": Vector((0, 0, 0.48))}
    return _finalize_herb("RigolHerbe", [ob_roots, ob_spring, ob_body, ob_arms, ob_ant], explode, (216, 232, 50), cam_dist_mult=3.45)


def build_ronce_rage() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("RonceRage")
    m_purp = ck.make_chiseled_skin_mat("Mat_RR_Purp", [(0.05, "#5A186E"), (0.50, "#942CA8"), (0.95, "#D25AE4")], rough=0.34, ao_str=0.38)
    m_dark = ck.make_pbr_solid("Mat_RR_Dark", "#3B1848", rough=0.44, ao_str=0.36)
    m_lime = ck.make_pbr_solid("Mat_RR_Lime", "#9AE63B", rough=0.24, coat=0.25, ao_str=0.14)
    m_cryst = ck.make_pbr_solid("Mat_RR_Crystal", "#FFD43B", rough=0.12, coat=0.80, ao_str=0.05)
    m_mound = ck.make_chiseled_skin_mat("Mat_RR_Mound", [(0.05, "#5A3C24"), (0.50, "#7E5638"), (0.95, "#A0704C")], rough=0.60, ao_str=0.44)
    m_eye = ck.make_pbr_solid("Mat_RR_Eye", "#FFD82E", rough=0.14, coat=0.60, ao_str=0.06)
    m_mouth = ck.make_pbr_solid("Mat_RR_Mouth", "#3E1222", rough=0.44, ao_str=0.30)
    m_cyan = ck.make_pbr_solid("Mat_RR_Cyan", "#40D4E8", rough=0.26, coat=0.20, ao_str=0.16)
    m_white = ck.make_pbr_solid("Mat_RR_White", "#FFF5E0", rough=0.20, coat=0.30, ao_str=0.10)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.036), (0.225, 0.235, 0.055), u_seg=12, v_seg=4, mat_idx=0)
    def eval_bramble(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.145 + 0.028 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.088 + 0.024 * math.sin(ta)))
    add_closed_torus(bm, uv, 14, 5, eval_bramble, mat_idx=1)
    ob_roots = ck.build_final_mesh_obj("Roots_BrambleMound", bm, [m_mound, m_dark], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.275), (0.168, 0.185, 0.185), u_seg=14, v_seg=8, mat_idx=0)
    for sz in (0.19, 0.34):
        for sgn in (-1.0, 1.0):
            add_smooth_loft(bm, uv, [(Vector((0.02, sgn * 0.165, sz)), 0.024, 0.024), (Vector((0.02, sgn * 0.235, sz + 0.025)), 0.004, 0.004)], segs=5, mat_idx=1)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.146, sgn * 0.062, 0.312))
        add_smooth_sphere(bm, uv, ec, (0.034, 0.038, 0.036), u_seg=8, v_seg=4, mat_idx=2)
        add_smooth_box(bm, uv, ec + Vector((0.020, sgn * -0.004, 0.034)), (0.036, 0.062, 0.018), rot_euler=(sgn * -0.38, 0, 0), bevel_w=0.004, segs=1, mat_idx=5)
    add_smooth_sphere(bm, uv, (0.142, 0, 0.215), (0.048, 0.105, 0.052), u_seg=9, v_seg=4, mat_idx=3)
    add_smooth_sphere(bm, uv, (0.155, 0, 0.192), (0.028, 0.058, 0.020), u_seg=7, v_seg=3, mat_idx=4)
    for ty in (-0.06, 0.06):
        add_smooth_loft(bm, uv, [(Vector((0.172, ty, 0.248)), 0.015, 0.015), (Vector((0.172, ty, 0.212)), 0.004, 0.004)], segs=4, mat_idx=6)
    ob_body = ck.build_final_mesh_obj("Body_Rage", bm, [m_purp, m_lime, m_eye, m_mouth, m_cyan, m_dark, m_white], col, shading_mode="smooth")

    arms = []
    for sgn, nm in ((-1.0, "Arms_Fist_L"), (1.0, "Arms_Fist_R")):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.165, 0.270)), 0.046, 0.046), (Vector((0.06, sgn * 0.265, 0.255)), 0.040, 0.040), (Vector((0.10, sgn * 0.275, 0.340)), 0.044, 0.044)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.10, sgn * 0.275, 0.365), (0.052, 0.048, 0.052), u_seg=7, v_seg=4, mat_idx=0)
        arms.append(ck.build_final_mesh_obj(nm, bm, [m_purp], col, shading_mode="smooth"))

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for ci in range(5):
        a = math.radians(ci * 72.0)
        add_smooth_loft(bm, uv, [(Vector((0.06 * math.cos(a), 0.06 * math.sin(a), 0.435)), 0.032, 0.024), (Vector((0.10 * math.cos(a), 0.10 * math.sin(a), 0.525)), 0.008, 0.008)], segs=5, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.445)), 0.068, 0.068), (Vector((0, 0, 0.555)), 0.052, 0.052), (Vector((0, 0, 0.635)), 0.008, 0.008)], segs=6, mat_idx=1)
    ob_cryst = ck.build_final_mesh_obj("Crystal_Crown", bm, [m_dark, m_cryst], col, shading_mode="smooth")

    explode = {"Roots_BrambleMound": Vector((0, 0, 0)), "Body_Rage": Vector((0, 0, 0.18)),
               "Arms_Fist_L": Vector((0, -0.15, 0.22)), "Arms_Fist_R": Vector((0, 0.15, 0.22)), "Crystal_Crown": Vector((0, 0, 0.40))}
    return _finalize_herb("RonceRage", [ob_roots, ob_body] + arms + [ob_cryst], explode, (210, 90, 228), cam_dist_mult=3.40)


def build_crampon_pousse() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("CramponPousse")
    m_green = ck.make_chiseled_skin_mat("Mat_CP_Green", [(0.05, "#3E8C2C"), (0.50, "#68BA46"), (0.95, "#9AE870")], rough=0.32, ao_str=0.38)
    m_wood = ck.make_chiseled_skin_mat("Mat_CP_Wood", [(0.05, "#5A3820"), (0.50, "#845836"), (0.95, "#A8764C")], rough=0.52, ao_str=0.40)
    m_mound = ck.make_chiseled_skin_mat("Mat_CP_Mound", [(0.05, "#4E321C"), (0.50, "#704C30"), (0.95, "#926642")], rough=0.62, ao_str=0.44)
    m_band = ck.make_pbr_solid("Mat_CP_Band", "#EC5C28", rough=0.36, ao_str=0.22)
    m_leaf = ck.make_veined_foliage_mat("Mat_CP_Leaf", [(0.0, "#388422"), (0.5, "#60B838"), (0.92, "#92E460")], vein_hex="#C6FF96")
    m_ew = ck.make_pbr_solid("Mat_CP_EyeW", "#FAFCFF", rough=0.06, coat=0.55, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_CP_EyeP", "#10161E", rough=0.04, coat=0.95, ao_str=0.04)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.042), (0.255, 0.275, 0.065), u_seg=12, v_seg=4, mat_idx=0)
    for ri in range(5):
        a = math.radians(-80.0 + ri * 40.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.11 * ca, 0.11 * sa, 0.110)), 0.036, 0.032), (Vector((0.23 * ca, 0.23 * sa, 0.025)), 0.020, 0.018)], segs=5, mat_idx=1)
    ob_roots = ck.build_final_mesh_obj("Roots_GripMound", bm, [m_mound, m_wood], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.185), (0.145, 0.165, 0.115), u_seg=11, v_seg=5, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.015, 0, 0.335), (0.155, 0.168, 0.125), u_seg=12, v_seg=6, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.142, sgn * 0.056, 0.345))
        add_smooth_sphere(bm, uv, ec, (0.028, 0.036, 0.028), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.015, 0, 0)), (0.016, 0.020, 0.018), u_seg=6, v_seg=3, mat_idx=2)
    ob_body = ck.build_final_mesh_obj("Body_Buff", bm, [m_green, m_ew, m_ep], col, shading_mode="smooth")

    arms = []
    for sgn, nm in ((-1.0, "Arms_Grip_L"), (1.0, "Arms_Grip_R")):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.155, 0.270)), 0.058, 0.058), (Vector((0.04, sgn * 0.265, 0.225)), 0.054, 0.054)], segs=7, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.04, sgn * 0.265, 0.225)), 0.052, 0.052), (Vector((0.08, sgn * 0.275, 0.095)), 0.058, 0.058)], segs=7, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.085, sgn * 0.275, 0.068), (0.068, 0.062, 0.048), u_seg=8, v_seg=4, mat_idx=1)
        for dy_c in (-0.032, 0.0, 0.032):
            add_smooth_loft(bm, uv, [(Vector((0.115, sgn * 0.275 + dy_c, 0.065)), 0.016, 0.016), (Vector((0.175, sgn * 0.275 + dy_c * 1.4, 0.032)), 0.006, 0.006)], segs=5, mat_idx=1)
        arms.append(ck.build_final_mesh_obj(nm, bm, [m_green, m_wood], col, shading_mode="smooth"))

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_hb(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.152 + 0.020 * math.cos(ta)
        return Vector((0.015 + r * math.cos(ang), r * 1.04 * math.sin(ang), 0.398 + 0.028 * math.sin(ta)))
    add_closed_torus(bm, uv, 14, 5, eval_hb, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((-0.02, 0.155, 0.398)), 0.022, 0.016), (Vector((-0.09, 0.245, 0.365)), 0.014, 0.010)], segs=5, mat_idx=0)
    ob_hb = ck.build_final_mesh_obj("Headband", bm, [m_band], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for li, (lx, ly, lz) in enumerate(((0.03, 0, 0.575), (-0.03, -0.05, 0.545), (-0.03, 0.05, 0.545), (-0.08, 0, 0.515))):
        add_smooth_loft(bm, uv, [(Vector((0.0, ly * 0.4, 0.440)), 0.042, 0.024), (Vector((lx, ly, lz)), 0.014, 0.010)], segs=5, mat_idx=0)
    ob_hair = ck.build_final_mesh_obj("Leaf_Hair", bm, [m_leaf], col, shading_mode="smooth")

    explode = {"Roots_GripMound": Vector((0, 0, 0)), "Body_Buff": Vector((0, 0, 0.16)),
               "Arms_Grip_L": Vector((0, -0.15, 0.20)), "Arms_Grip_R": Vector((0, 0.15, 0.20)),
               "Headband": Vector((0, 0, 0.32)), "Leaf_Hair": Vector((0, 0, 0.46))}
    return _finalize_herb("CramponPousse", [ob_roots, ob_body] + arms + [ob_hb, ob_hair], explode, (104, 186, 70), cam_dist_mult=3.35)


# ==============================================================================
# MAIN & CLI
# ==============================================================================

BUILDERS = {
    "OignonPleureur": build_oignon_pleureur,
    "DioneeCroqueuse": build_dionee_croqueuse,
    "CitrouilleBunker": build_citrouille_bunker,
    "OrchideeAimant": build_orchidee_aimant,
    "MaisPopcorn": build_mais_popcorn,
    "ZombieBelier": build_zombie_belier,
    "ZombieChefMetal": build_zombie_chef_metal,
    "ZombieBarilTox": build_zombie_baril_tox,
    "ZombieCryo": build_zombie_cryo,
    "ZombieRoller": build_zombie_roller,
    "ZombieAspiCash": build_zombie_aspi_cash,
    "RougiPousse": build_rougi_pousse,
    "RigolHerbe": build_rigol_herbe,
    "RonceRage": build_ronce_rage,
    "CramponPousse": build_crampon_pousse,
}

GROUPS = {
    "plants": ["OignonPleureur", "DioneeCroqueuse", "CitrouilleBunker", "OrchideeAimant", "MaisPopcorn"],
    "zombies": ["ZombieBelier", "ZombieChefMetal", "ZombieBarilTox", "ZombieCryo", "ZombieRoller", "ZombieAspiCash"],
    "weeds": ["RougiPousse", "RigolHerbe", "RonceRage", "CramponPousse"],
}


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", choices=["all"] + list(BUILDERS.keys()), default="all")
    parser.add_argument("--group", choices=list(GROUPS.keys()), default=None)
    args = parser.parse_args(argv)

    if args.group:
        targets = GROUPS[args.group]
    elif args.target == "all":
        targets = list(BUILDERS.keys())
    else:
        targets = [args.target]

    summary = {}
    all_ok = True
    for t in targets:
        res = BUILDERS[t]()
        qa = res["qa"]
        ext = res["extents"]
        tris = qa["total_tris"]
        if res["type"] == "Plante":
            budget_ok = tris < 4500
        elif res["type"] == "Zombie":
            budget_ok = 4200 <= tris <= 5400
        else:
            budget_ok = tris < 2400
        ok = bool(qa["gates"]["all_10_pass"] and budget_ok)
        all_ok = all_ok and ok
        summary[t] = {
            "type": res["type"],
            "tris": tris,
            "budget_ok": budget_ok,
            "qa_10_10": qa["gates"]["all_10_pass"],
            "blend_qa_pass": qa.get("blend_qa_pass", True),
            "errors": qa["errors"],
            "size_studs": ext["size_studs"],
            "min_m": ext["min_m"],
        }
        if "bones_total" in res:
            summary[t]["bones_total"] = res["bones_total"]
            summary[t]["rig_pass"] = res["rig_pass"]

    print("LOT2_BUILD_SUMMARY:" + json.dumps(summary, indent=2))
    if not all_ok:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
