"""
Construction Blender 5.3 — Lot 3 Expansion V1 (5 Plantes, 6 Zombies incl. Titan Chantier, 3 Herbes = 14 personnages).

Usage :
  blender -b -P blender/scripts/build_lot3.py -- --target all
  blender -b -P blender/scripts/build_lot3.py -- --group plants
  blender -b -P blender/scripts/build_lot3.py -- --group zombies
  blender -b -P blender/scripts/build_lot3.py -- --group weeds
  blender -b -P blender/scripts/build_lot3.py -- --target AnanasBass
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
from mathutils import Euler, Matrix, Vector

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

LOT3_DIR = WORKSPACE / "blender/assets/expansion_v1/lot3"
PREVIEW_DIR = WORKSPACE / "docs/previews/expansion_v1/lot3/blender"


# ==============================================================================
# HELPERS PARTAGÉS LOT 3
# ==============================================================================

add_smooth_box = lot1.add_smooth_box
add_closed_torus = lot1.add_closed_torus
add_smooth_lathe = lot1.add_smooth_lathe
add_smooth_loft = lot1.add_smooth_loft
add_smooth_sphere = lot1.add_smooth_sphere
make_checker_mat = lot1.make_checker_mat
make_stripe_wave_mat = lot1.make_stripe_wave_mat


def render_lot3_previews(
    name: str, kind_label: str, objs: list, explode_offsets: dict, preview_dir: Path, accent_rgb: tuple
) -> dict:
    """Rend 4 Vues, 3/4, Vue Éclatée avec bandeau HUD permanent Lot 3."""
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
        hud.stamp_indicator_rgb(grid, f"{name} | {kind_label} | 4 Vues | Lot 3 | 00:00", accent_rgb=accent_rgb),
        out_4v,
    )

    ck.setup_eevee_standard(scene, rx=840, ry=840)
    pilot._aim_cam(cam, center + Vector((dist * 0.84, -dist * 0.56, radius * 0.28)), center)
    out_3q = preview_dir / f"{name}_3q.png"
    scene.render.filepath = str(out_3q)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(out_3q, f"{name} | {kind_label} | Modele 3D | Lot 3 | 00:00", accent_rgb=accent_rgb)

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
    hud.stamp_indicator_file(out_exp, f"{name} | {kind_label} | Vue Eclatee | Lot 3 | 00:00", accent_rgb=accent_rgb)

    for ob in objs:
        ob.location = saved_locs[ob.name]
    bpy.context.view_layer.update()
    shutil.rmtree(tmp_dir, ignore_errors=True)
    return {"4views": str(out_4v), "3q": str(out_3q), "exploded": str(out_exp)}


def finalize_plant_lot3(
    species: str, organs: list, explode_offsets: dict, accent_rgb: tuple,
    cam_dist_mult: float = 3.25, sockets_studs: dict | None = None
) -> dict:
    scene = bpy.context.scene
    out_dir = LOT3_DIR / species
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
    previews = render_lot3_previews(species, "Plante", organs, explode_offsets, PREVIEW_DIR, accent_rgb)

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


def _finalize_zombie_lot3(species: str, arm_obj, parts: dict, equip_ob, accent_rgb: tuple, cam_dist_mult: float = 3.15) -> dict:
    scene = bpy.context.scene
    out_dir = LOT3_DIR / species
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
    pilot.render_portrait_512(all_meshes, portrait_path, target_offset_z=0.0, cam_dist_mult=cam_dist_mult)
    previews = render_lot3_previews(
        species, "Zombie", all_meshes,
        {
            "Mesh_Legs": Vector((0, 0, 0)),
            "Mesh_Torso": Vector((0, 0, 0.24)),
            "Mesh_Arms": Vector((0, 0, 0.24)),
            equip_ob.name: Vector((0.34 if ("Drum" in equip_ob.name or "Jackhammer" in equip_ob.name or "Shield" in equip_ob.name) else -0.32, 0, 0.42)),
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


def _finalize_herb_lot3(species: str, all_parts: list, explode_offsets: dict, accent_rgb: tuple, cam_dist_mult: float = 3.35) -> dict:
    scene = bpy.context.scene
    out_dir = LOT3_DIR / species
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
    previews = render_lot3_previews(species, "Herbe", all_parts, explode_offsets, PREVIEW_DIR, accent_rgb)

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


def _skin_equip_bone(equip_ob, arm_obj, bone_name: str):
    equip_ob.vertex_groups.clear()
    vg = equip_ob.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in equip_ob.data.vertices], 1.0, "REPLACE")
    equip_ob.parent = arm_obj
    equip_ob.matrix_parent_inverse = arm_obj.matrix_world.inverted()
    mod = equip_ob.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    mod.use_vertex_groups = True


# ==============================================================================
# PLANTE 1 : ANANAS BASS (< 4 500 tris)
# ==============================================================================

def build_ananas_bass() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("AnanasBass")
    m_pine = ck.make_chiseled_skin_mat("Mat_AB_Pine", [(0.05, "#A8620C"), (0.50, "#E8981E"), (0.95, "#FFC94A")], rough=0.32, ao_str=0.38, bump_str=0.025)
    m_leaf = ck.make_veined_foliage_mat("Mat_AB_Leaf", [(0.0, "#317D20"), (0.5, "#59B536"), (0.92, "#92E45E")], vein_hex="#BAFF8C")
    m_black = ck.make_pbr_solid("Mat_AB_Black", "#1D2129", rough=0.30, coat=0.22, ao_str=0.34)
    m_dark = ck.make_pbr_solid("Mat_AB_Dark", "#323A46", rough=0.34, ao_str=0.30)
    m_cyan = ck.make_pbr_solid("Mat_AB_Cyan", "#28DCFF", rough=0.14, coat=0.65, ao_str=0.06)
    m_gold = ck.make_pbr_solid("Mat_AB_Gold", "#F5B832", rough=0.28, coat=0.18, ao_str=0.22)
    m_tooth = ck.make_pbr_solid("Mat_AB_Tooth", "#FAFCFF", rough=0.16, coat=0.35, ao_str=0.10)

    # 1. Base : sneakers noires semelle cyan + lacets or + chevilles ananas
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.025, sgn * 0.115, 0.022)), (0.205, 0.112, 0.044), bevel_w=0.008, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, Vector((0.015, sgn * 0.115, 0.098)), (0.185, 0.102, 0.118), bevel_w=0.014, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.065, sgn * 0.115, 0.078), (0.062, 0.056, 0.046), u_seg=8, v_seg=4, mat_idx=0)
        for lz in (0.095, 0.125):
            add_smooth_box(bm, uv, Vector((0.098, sgn * 0.115, lz)), (0.042, 0.076, 0.014), bevel_w=0.004, segs=1, mat_idx=3)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.115, 0.155)), 0.046, 0.046), (Vector((0, sgn * 0.105, 0.285)), 0.054, 0.054)], segs=7, mat_idx=1)
    add_smooth_sphere(bm, uv, (0, 0, 0.295), (0.115, 0.125, 0.040), u_seg=9, v_seg=4, mat_idx=1)
    ob_base = ck.build_final_mesh_obj("Base_AnanasBass", bm, [m_black, m_pine, m_cyan, m_gold], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : gros corps ananas + caisson de basse subwoofer sur le ventre
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_pine_body(u, v):
        ang = 2 * math.pi * u
        r = 0.140 + 0.072 * math.sin(math.pi * v)
        return Vector((r * math.cos(ang), r * 1.06 * math.sin(ang), 0.285 + 0.370 * v))
    add_smooth_lathe(bm, uv, 14, 5, eval_pine_body, mat_idx=0)
    # Subwoofer frontal
    add_smooth_loft(bm, uv, [(Vector((0.155, 0, 0.470)), 0.142, 0.142), (Vector((0.205, 0, 0.470)), 0.132, 0.132)], segs=12, mat_idx=1)
    def eval_sub_ring(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.104 + 0.015 * math.cos(ta)
        return Vector((0.210 + 0.015 * math.sin(ta), r * math.cos(ang), 0.470 + r * math.sin(ang)))
    add_closed_torus(bm, uv, 12, 5, eval_sub_ring, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.200, 0, 0.470), (0.025, 0.088, 0.088), u_seg=10, v_seg=4, mat_idx=3)
    add_smooth_sphere(bm, uv, (0.218, 0, 0.470), (0.020, 0.044, 0.044), u_seg=8, v_seg=4, mat_idx=1)
    ob_stem = ck.build_final_mesh_obj("Stem_AnanasBass", bm, [m_pine, m_black, m_cyan, m_dark], col, shading_mode="smooth")

    # 3. Limbs : bras ananas + gros brassards haut-parleurs cyan aux avant-bras + mitaines
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.185, 0.575)), 0.052, 0.052), (Vector((0.03, sgn * 0.275, 0.460)), 0.048, 0.048), (Vector((0.09, sgn * 0.295, 0.355)), 0.044, 0.044)], segs=7, mat_idx=0)
        # Brassard speaker
        add_smooth_box(bm, uv, Vector((0.068, sgn * 0.305, 0.415)), (0.105, 0.095, 0.095), rot_euler=(sgn * 0.2, 0.1, 0), bevel_w=0.012, segs=1, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.118, sgn * 0.315, 0.415), (0.018, 0.042, 0.042), u_seg=8, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, (0.126, sgn * 0.315, 0.415), (0.012, 0.024, 0.024), u_seg=6, v_seg=3, mat_idx=1)
        # Mitaine noire + bout des doigts ananas
        add_smooth_sphere(bm, uv, (0.105, sgn * 0.295, 0.335), (0.054, 0.050, 0.054), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.115, sgn * 0.295, 0.295), (0.036, 0.038, 0.028), u_seg=6, v_seg=3, mat_idx=0)
    ob_limbs = ck.build_final_mesh_obj("Limbs_AnanasBass", bm, [m_pine, m_black, m_cyan], col, shading_mode="smooth")

    # 4. Core : tête ananas + visière lunettes LED cyan + casque audio latéral + grand sourire
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_pine_head(u, v):
        ang = 2 * math.pi * u
        r = 0.088 + 0.068 * math.sin(math.pi * (0.12 + 0.78 * v))
        return Vector((r * math.cos(ang), r * 1.04 * math.sin(ang), 0.655 + 0.275 * v))
    add_smooth_lathe(bm, uv, 14, 5, eval_pine_head, mat_idx=0)
    # Visière noire + barre néon cyan + écouteurs oreilles
    add_smooth_box(bm, uv, Vector((0.125, 0, 0.825)), (0.065, 0.285, 0.062), bevel_w=0.012, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.155, 0, 0.832)), (0.018, 0.255, 0.020), bevel_w=0.005, segs=1, mat_idx=2)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0.015, sgn * 0.165, 0.825), (0.048, 0.032, 0.048), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.015, sgn * 0.185, 0.825), (0.028, 0.014, 0.028), u_seg=6, v_seg=3, mat_idx=2)
    # Grand sourire blanc
    add_smooth_box(bm, uv, Vector((0.140, 0, 0.735)), (0.030, 0.132, 0.040), bevel_w=0.010, segs=1, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_AnanasBass", bm, [m_pine, m_black, m_cyan, m_tooth], col, shading_mode="smooth")

    # 5. Head : collerette de feuilles vertes + 2 gros enceintes d'épaule connectées aux feuilles
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.655), (0.138, 0.145, 0.028), u_seg=10, v_seg=4, mat_idx=0)
    for li in range(8):
        a = math.radians(li * 45.0 + 22.5)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((0.105 * ca, 0.105 * sa, 0.660)), 0.042, 0.024),
            (Vector((0.205 * ca, 0.215 * sa, 0.735)), 0.034, 0.014),
            (Vector((0.265 * ca, 0.280 * sa, 0.770)), 0.008, 0.008),
        ], segs=5, mat_idx=0)
    # Enceintes d'épaule fixées dans le col vert
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.02, sgn * 0.215, 0.680)), (0.125, 0.115, 0.105), rot_euler=(sgn * 0.22, 0, 0), bevel_w=0.014, segs=1, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.082, sgn * 0.215, 0.680), (0.018, 0.046, 0.046), u_seg=8, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, (0.092, sgn * 0.215, 0.680), (0.012, 0.026, 0.026), u_seg=6, v_seg=3, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_AnanasBass", bm, [m_leaf, m_black, m_cyan], col, shading_mode="smooth")

    # 6. Hat : bandeau audio noir/cyan + panache royal de feuilles d'ananas
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.915)), 0.105, 0.108), (Vector((0, 0, 0.968)), 0.100, 0.102)], segs=12, mat_idx=1)
    def eval_band_cyan(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.106 + 0.008 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.942 + 0.008 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 4, eval_band_cyan, mat_idx=2)
    for ring, (r0, r1, z1) in enumerate(((0.025, 0.065, 1.240), (0.065, 0.165, 1.155))):
        n_l = 6 if ring == 0 else 8
        for li in range(n_l):
            a = math.radians(li * (360.0 / n_l) + ring * 22.0)
            ca, sa = math.cos(a), math.sin(a)
            add_smooth_loft(bm, uv, [
                (Vector((r0 * ca, r0 * sa, 0.955)), 0.036, 0.024),
                (Vector((r1 * ca, r1 * sa, z1)), 0.008, 0.008),
            ], segs=5, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Hat_AnanasBass", bm, [m_leaf, m_black, m_cyan], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.56)), "Head": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 1.00))}
    return finalize_plant_lot3("AnanasBass", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (40, 220, 255), cam_dist_mult=3.30)


# ==============================================================================
# PLANTE 2 : LOTUS CRISTAL (< 4 500 tris)
# ==============================================================================

def build_lotus_cristal() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("LotusCristal")
    m_lily = ck.make_veined_foliage_mat("Mat_LC_Lily", [(0.0, "#248C86"), (0.5, "#46BFA8"), (0.92, "#7AE6CD")], vein_hex="#AEFFF0")
    m_ice = ck.make_chiseled_skin_mat("Mat_LC_Ice", [(0.05, "#4FAAD8"), (0.50, "#90DCFA"), (0.95, "#DDF7FF")], rough=0.14, sss=0.16, ao_str=0.22)
    m_pearl = ck.make_chiseled_skin_mat("Mat_LC_Pearl", [(0.05, "#BFD4E6"), (0.55, "#ECF5FC"), (0.95, "#FFFFFF")], rough=0.18, sss=0.12, ao_str=0.24)
    m_sapph = ck.make_pbr_solid("Mat_LC_Sapphire", "#2396F3", rough=0.10, coat=0.75, ao_str=0.10)
    m_glow = ck.make_pbr_solid("Mat_LC_Glow", "#45EEFF", rough=0.08, coat=0.80, ao_str=0.04)
    m_dark = ck.make_pbr_solid("Mat_LC_Dark", "#1F4478", rough=0.24, ao_str=0.20)

    # 1. Base : nénuphar turquoise à bordure cristal + socle calice facetté
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.0)), 0.300, 0.300), (Vector((0, 0, 0.048)), 0.320, 0.320), (Vector((0, 0, 0.062)), 0.295, 0.295)], segs=14, mat_idx=0)
    for ri in range(12):
        a = math.radians(ri * 30.0)
        add_smooth_sphere(bm, uv, (0.305 * math.cos(a), 0.305 * math.sin(a), 0.056), (0.048, 0.048, 0.028), rot_euler=(0, 0, a), u_seg=6, v_seg=3, mat_idx=1)
    # Calice cristal central
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.050)), 0.145, 0.145), (Vector((0, 0, 0.165)), 0.072, 0.072), (Vector((0, 0, 0.290)), 0.128, 0.128)], segs=8, mat_idx=1)
    ob_base = ck.build_final_mesh_obj("Base_LotusCristal", bm, [m_lily, m_ice], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : buste blanc nacré élancé avec corset saphir
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.285)), 0.102, 0.118), (Vector((0, 0, 0.435)), 0.068, 0.082), (Vector((0, 0, 0.610)), 0.088, 0.112), (Vector((0, 0, 0.665)), 0.042, 0.042)], segs=10, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.375)), 0.078, 0.092), (Vector((0, 0, 0.485)), 0.074, 0.090)], segs=8, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.075, 0, 0.560), (0.022, 0.036, 0.048), u_seg=6, v_seg=4, mat_idx=1)
    ob_stem = ck.build_final_mesh_obj("Stem_LotusCristal", bm, [m_pearl, m_sapph], col, shading_mode="smooth")

    # 3. Limbs : bras gracieux tenant 2 cristaux cyan posés sur la paume (zéro flottant!)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [
            (Vector((0, sgn * 0.105, 0.585)), 0.034, 0.034),
            (Vector((0.02, sgn * 0.215, 0.455)), 0.028, 0.028),
            (Vector((0.05, sgn * 0.325, 0.555)), 0.026, 0.026),
        ], segs=7, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.055, sgn * 0.345, 0.565), (0.038, 0.045, 0.022), u_seg=7, v_seg=3, mat_idx=0)
        # Cristal cyan connecté directement dans la paume
        add_smooth_loft(bm, uv, [
            (Vector((0.055, sgn * 0.345, 0.570)), 0.014, 0.014),
            (Vector((0.055, sgn * 0.345, 0.635)), 0.038, 0.032),
            (Vector((0.055, sgn * 0.345, 0.705)), 0.006, 0.006),
        ], segs=6, mat_idx=1)
    ob_limbs = ck.build_final_mesh_obj("Limbs_LotusCristal", bm, [m_pearl, m_glow], col, shading_mode="smooth")

    # 4. Core : visage blanc nacré serein + grands yeux cyan lumineux + gemme frontale
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.790), (0.125, 0.132, 0.138), u_seg=14, v_seg=7, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.106, sgn * 0.054, 0.785))
        add_smooth_sphere(bm, uv, ec, (0.026, 0.038, 0.028), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_box(bm, uv, ec + Vector((0.006, sgn * 0.004, 0.028)), (0.026, 0.056, 0.010), rot_euler=(sgn * -0.18, 0, 0), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.118, 0, 0.858), (0.014, 0.018, 0.028), u_seg=6, v_seg=3, mat_idx=1)
    add_smooth_box(bm, uv, (0.104, 0, 0.718), (0.022, 0.044, 0.010), bevel_w=0.004, segs=1, mat_idx=2)
    ob_core = ck.build_final_mesh_obj("Core_LotusCristal", bm, [m_pearl, m_glow, m_dark], col, shading_mode="smooth")

    # 5. Head : grand éventail de 7 pétales de lotus de glace derrière la tête
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.02, 0, 0.665), (0.095, 0.105, 0.024), u_seg=10, v_seg=3, mat_idx=0)
    for ang_d, rad in ((-65, 0.24), (-32, 0.27), (0, 0.29), (32, 0.27), (65, 0.24), (-95, 0.21), (95, 0.21)):
        a = math.radians(ang_d)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((-0.055, 0.06 * sa, 0.790 + 0.04 * ca)), 0.048, 0.022),
            (Vector((-0.075, rad * 0.78 * sa, 0.805 + rad * 0.78 * ca)), 0.072, 0.026),
            (Vector((-0.085, rad * sa, 0.815 + rad * ca)), 0.010, 0.008),
        ], segs=6, mat_idx=0 if abs(ang_d) < 70 else 1)
    ob_head = ck.build_final_mesh_obj("Head_LotusCristal", bm, [m_ice, m_pearl], col, shading_mode="smooth")

    # 6. Hat : diadème 3 cristaux saphir + halo cristal connecté à la pointe centrale (zéro flottant!)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_crown_band(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.118 + 0.012 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.905 + 0.012 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 4, eval_crown_band, mat_idx=0)
    for dy, h in ((0.0, 0.165), (-0.068, 0.110), (0.068, 0.110)):
        add_smooth_loft(bm, uv, [(Vector((0.065, dy, 0.905)), 0.026, 0.024), (Vector((0.065, dy, 0.905 + h)), 0.005, 0.005)], segs=5, mat_idx=1)
    # Strut discret reliant le pic arrière au halo
    add_smooth_loft(bm, uv, [(Vector((-0.04, 0, 0.910)), 0.012, 0.012), (Vector((-0.095, 0, 1.135)), 0.010, 0.010)], segs=5, mat_idx=0)
    def eval_halo(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.105 + 0.014 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 1.135 + 0.014 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 4, eval_halo, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Hat_LotusCristal", bm, [m_sapph, m_glow, m_ice], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.56)), "Head": Vector((0, 0, 0.76)), "Hat": Vector((0, 0, 1.04))}
    return finalize_plant_lot3("LotusCristal", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (82, 232, 255), cam_dist_mult=3.35)


# ==============================================================================
# PLANTE 3 : BANANE GLISSADE (< 4 500 tris, axe vertical droit!)
# ==============================================================================

def build_banane_glissade() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("BananeGlissade")
    m_ban_out = ck.make_chiseled_skin_mat("Mat_BG_BanOut", [(0.05, "#D9A818"), (0.50, "#F8D22E"), (0.95, "#FFE875")], rough=0.30, sss=0.12, ao_str=0.34)
    m_ban_in = ck.make_chiseled_skin_mat("Mat_BG_BanIn", [(0.05, "#E8DBA8"), (0.55, "#FFF4CE"), (0.95, "#FFFDF2")], rough=0.36, sss=0.14, ao_str=0.28)
    m_teal = ck.make_pbr_solid("Mat_BG_Teal", "#2BAEC0", rough=0.36, ao_str=0.32)
    m_coral = ck.make_pbr_solid("Mat_BG_Coral", "#EC6462", rough=0.36, ao_str=0.28)
    m_wood = ck.make_chiseled_skin_mat("Mat_BG_Wood", [(0.05, "#9A6438"), (0.50, "#C48A56"), (0.95, "#DEB07E")], rough=0.38, ao_str=0.34)
    m_metal = ck.make_pbr_metal("Mat_BG_Metal", "#BAC4D0", rough=0.24, metal=0.84)
    m_ew = ck.make_pbr_solid("Mat_BG_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_BG_EyeP", "#1C1410", rough=0.08, coat=0.85, ao_str=0.06)

    # 1. Base : skateboard bois + roulettes + sneakers cyan/corail + jambes jaunes droites
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((0, 0, 0.082)), (0.520, 0.195, 0.024), bevel_w=0.008, segs=1, mat_idx=0)
    for tx in (-0.165, 0.165):
        add_smooth_box(bm, uv, Vector((tx, 0, 0.055)), (0.048, 0.140, 0.032), bevel_w=0.006, segs=1, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((tx, -0.098, 0.036)), 0.012, 0.012), (Vector((tx, 0.098, 0.036)), 0.012, 0.012)], segs=6, mat_idx=1)
        for ty in (-0.095, 0.095):
            add_smooth_loft(bm, uv, [(Vector((tx, ty - 0.018, 0.032)), 0.032, 0.032), (Vector((tx, ty + 0.018, 0.032)), 0.032, 0.032)], segs=8, mat_idx=5)
    for sx, sy in ((0.105, -0.042), (-0.115, 0.042)):
        add_smooth_box(bm, uv, Vector((sx, sy, 0.120)), (0.145, 0.095, 0.050), bevel_w=0.010, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, Vector((sx + 0.046, sy, 0.114)), (0.056, 0.084, 0.034), bevel_w=0.008, segs=1, mat_idx=3)
        add_smooth_loft(bm, uv, [(Vector((sx, sy, 0.142)), 0.032, 0.032), (Vector((0.0, sy * 1.4, 0.310)), 0.036, 0.036)], segs=6, mat_idx=4)
    add_smooth_sphere(bm, uv, (0, 0, 0.315), (0.095, 0.105, 0.035), u_seg=9, v_seg=4, mat_idx=4)
    ob_base = ck.build_final_mesh_obj("Base_BananeGlissade", bm, [m_wood, m_metal, m_teal, m_coral, m_ban_out, m_ban_in], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : banane verticale droite + sweat à capuche ouvert cyan/corail
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.305)), 0.088, 0.095), (Vector((0, 0, 0.485)), 0.105, 0.115), (Vector((0, 0, 0.665)), 0.092, 0.102)], segs=10, mat_idx=0)
    # Sweat ouvert gauche/droite + dos + ourlet corail (épaisseurs décalées zéro z-fighting)
    add_smooth_box(bm, uv, Vector((-0.046, 0, 0.485)), (0.112, 0.244, 0.256), bevel_w=0.016, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.052, sgn * 0.088, 0.485)), (0.088, 0.082, 0.266), bevel_w=0.014, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0, 0, 0.362)), (0.224, 0.268, 0.036), bevel_w=0.008, segs=1, mat_idx=2)
    ob_stem = ck.build_final_mesh_obj("Stem_BananeGlissade", bm, [m_ban_out, m_teal, m_coral], col, shading_mode="smooth")

    # 3. Limbs : manches cyan + poignets corail + main droite shaka + main gauche tenant mini banane
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    # Droit (-Y) shaka
    add_smooth_loft(bm, uv, [(Vector((0, -0.135, 0.575)), 0.042, 0.042), (Vector((0.04, -0.235, 0.480)), 0.038, 0.038), (Vector((0.11, -0.255, 0.445)), 0.036, 0.036)], segs=7, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.118, -0.258, 0.442), (0.040, 0.040, 0.024), u_seg=7, v_seg=3, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.148, -0.265, 0.445), (0.042, 0.036, 0.040), u_seg=7, v_seg=4, mat_idx=2)
    # Gauche (+Y) tenant mini peau de banane (Muzzle_Throw)
    add_smooth_loft(bm, uv, [(Vector((0, 0.135, 0.575)), 0.042, 0.042), (Vector((0.04, 0.235, 0.495)), 0.038, 0.038), (Vector((0.11, 0.245, 0.582)), 0.036, 0.036)], segs=7, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.115, 0.245, 0.596), (0.040, 0.040, 0.024), u_seg=7, v_seg=3, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.135, 0.245, 0.628), (0.038, 0.038, 0.042), u_seg=7, v_seg=4, mat_idx=2)
    add_smooth_loft(bm, uv, [(Vector((0.145, 0.245, 0.642)), 0.026, 0.026), (Vector((0.155, 0.245, 0.720)), 0.020, 0.020)], segs=6, mat_idx=2)
    for pi in range(3):
        a = math.radians(pi * 120.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [(Vector((0.155 + 0.012 * ca, 0.245 + 0.012 * sa, 0.715)), 0.013, 0.012), (Vector((0.155 + 0.048 * ca, 0.245 + 0.048 * sa, 0.695)), 0.008, 0.008)], segs=4, mat_idx=2)
    ob_limbs = ck.build_final_mesh_obj("Limbs_BananeGlissade", bm, [m_teal, m_coral, m_ban_out], col, shading_mode="smooth")

    # 4. Core : chair de banane droite verticale + visage malicieux
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.655)), 0.088, 0.095), (Vector((0, 0, 0.805)), 0.092, 0.098), (Vector((0, 0, 0.945)), 0.084, 0.090)], segs=12, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.082, sgn * 0.038, 0.835))
        add_smooth_sphere(bm, uv, ec, (0.024, 0.028, 0.030), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.018, sgn * -0.003, 0)), (0.012, 0.014, 0.016), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_box(bm, uv, ec + Vector((0.005, 0, 0.035)), (0.022, 0.048, 0.014), rot_euler=(sgn * 0.16, 0, 0), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.086, 0, 0.755)), (0.022, 0.084, 0.028), bevel_w=0.008, segs=1, mat_idx=1)
    ob_core = ck.build_final_mesh_obj("Core_BananeGlissade", bm, [m_ban_in, m_ew, m_ep], col, shading_mode="smooth")

    # 5. Head : collerette + 4 pétales de peau de banane recourbés
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.665), (0.098, 0.105, 0.026), u_seg=10, v_seg=3, mat_idx=0)
    for pi in range(4):
        a = math.radians(pi * 90.0 + 45.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((0.085 * ca, 0.085 * sa, 0.665)), 0.042, 0.020),
            (Vector((0.175 * ca, 0.175 * sa, 0.735)), 0.038, 0.014),
            (Vector((0.235 * ca, 0.235 * sa, 0.675)), 0.016, 0.010),
        ], segs=5, mat_idx=0 if pi % 2 == 0 else 1)
    ob_head = ck.build_final_mesh_obj("Head_BananeGlissade", bm, [m_ban_out, m_ban_in], col, shading_mode="smooth")

    # 6. Hat : bonnet côtelé corail + lunettes de soleil cyan
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.005, 0, 0.995), (0.098, 0.104, 0.098), u_seg=12, v_seg=5, mat_idx=0)
    def eval_beanie_cuff(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.096 + 0.022 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.945 + 0.022 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 4, eval_beanie_cuff, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.104, sgn * 0.048, 0.975)), (0.024, 0.072, 0.046), bevel_w=0.006, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.116, sgn * 0.048, 0.975)), (0.014, 0.054, 0.030), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.108, 0, 0.985)), (0.018, 0.045, 0.012), bevel_w=0.003, segs=1, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Hat_BananeGlissade", bm, [m_coral, m_teal, m_ep], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Head": Vector((0, 0, 0.50)), "Core": Vector((0, 0, 0.74)), "Hat": Vector((0, 0, 1.02))}
    return finalize_plant_lot3("BananeGlissade", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (248, 210, 46), cam_dist_mult=3.30)


# ==============================================================================
# PLANTE 4 : RAFFLÉSIA TOXIQUE (< 4 500 tris, largeur <= 5.5 studs!)
# ==============================================================================

def build_rafflesia_toxique() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("RafflesiaToxique")
    m_root = ck.make_chiseled_skin_mat("Mat_RT_Root", [(0.05, "#3E261A"), (0.50, "#66402B"), (0.95, "#8C5B3E")], rough=0.46, ao_str=0.42)
    m_petal = ck.make_chiseled_skin_mat("Mat_RT_Petal", [(0.05, "#6E1828"), (0.50, "#A62E3C"), (0.95, "#D24A56")], rough=0.38, sss=0.10, ao_str=0.36)
    m_spot = ck.make_pbr_solid("Mat_RT_Spot", "#EED69C", rough=0.34, ao_str=0.20)
    m_toxic = ck.make_pbr_solid("Mat_RT_Toxic", "#70F02E", rough=0.18, coat=0.45, ao_str=0.08)
    m_eye = ck.make_pbr_solid("Mat_RT_Eye", "#E8FF30", rough=0.10, coat=0.70, ao_str=0.05)
    m_tooth = ck.make_pbr_solid("Mat_RT_Tooth", "#FFF6DC", rough=0.20, coat=0.30, ao_str=0.12)

    # 1. Base : 6 racines noueuses + pustules vertes toxiques
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.0)), 0.145, 0.145), (Vector((0, 0, 0.250)), 0.120, 0.120)], segs=10, mat_idx=0)
    for ri in range(6):
        a = math.radians(ri * 60.0 + 15.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((0.08 * ca, 0.08 * sa, 0.145)), 0.058, 0.052),
            (Vector((0.23 * ca, 0.23 * sa, 0.055)), 0.036, 0.032),
            (Vector((0.36 * ca, 0.36 * sa, 0.015)), 0.014, 0.014),
        ], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.20 * ca, 0.20 * sa, 0.095), (0.032, 0.032, 0.026), u_seg=6, v_seg=3, mat_idx=1)
    ob_base = ck.build_final_mesh_obj("Base_RafflesiaToxique", bm, [m_root, m_toxic], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : tronc bordeaux nervuré + veines toxiques vert fluo
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.235)), 0.128, 0.128), (Vector((0, 0, 0.425)), 0.105, 0.112), (Vector((0, 0, 0.625)), 0.122, 0.128)], segs=10, mat_idx=0)
    for vi in range(4):
        a = math.radians(vi * 70.0 - 105.0)
        add_smooth_loft(bm, uv, [
            (Vector((0.115 * math.cos(a), 0.115 * math.sin(a), 0.275)), 0.016, 0.016),
            (Vector((0.105 * math.cos(a + 0.18), 0.105 * math.sin(a + 0.18), 0.445)), 0.018, 0.018),
            (Vector((0.115 * math.cos(a), 0.115 * math.sin(a), 0.595)), 0.014, 0.014),
        ], segs=5, mat_idx=1)
    ob_stem = ck.build_final_mesh_obj("Stem_RafflesiaToxique", bm, [m_petal, m_toxic], col, shading_mode="smooth")

    # 3. Limbs : bras lianes épineuses + 2 gros canons toxiques (Muzzle_L / Muzzle_R)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [
            (Vector((0, sgn * 0.115, 0.545)), 0.044, 0.044),
            (Vector((0.05, sgn * 0.245, 0.435)), 0.038, 0.038),
            (Vector((0.14, sgn * 0.305, 0.475)), 0.042, 0.042),
        ], segs=7, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.14, sgn * 0.305, 0.475)), 0.068, 0.068), (Vector((0.28, sgn * 0.315, 0.485)), 0.082, 0.082)], segs=8, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.25, sgn * 0.315, 0.485)), 0.058, 0.058), (Vector((0.35, sgn * 0.318, 0.488)), 0.064, 0.064)], segs=8, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.345, sgn * 0.318, 0.488), (0.018, 0.046, 0.046), u_seg=7, v_seg=3, mat_idx=2)
    ob_limbs = ck.build_final_mesh_obj("Limbs_RafflesiaToxique", bm, [m_petal, m_toxic, m_eye], col, shading_mode="smooth")

    # 4. Core : tête bordeaux menaçante + yeux jaunes + gueule acide à crocs
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0.025, 0, 0.805), (0.145, 0.155, 0.145), u_seg=12, v_seg=6, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.142, sgn * 0.056, 0.845))
        add_smooth_sphere(bm, uv, ec, (0.030, 0.036, 0.032), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_box(bm, uv, ec + Vector((0.005, sgn * -0.004, 0.030)), (0.032, 0.054, 0.016), rot_euler=(sgn * 0.25, 0, 0), bevel_w=0.004, segs=1, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.145, 0, 0.748), (0.035, 0.085, 0.052), u_seg=9, v_seg=4, mat_idx=2)
    for ty in (-0.055, 0.055):
        add_smooth_loft(bm, uv, [(Vector((0.165, ty, 0.722)), 0.014, 0.014), (Vector((0.168, ty, 0.762)), 0.004, 0.004)], segs=4, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_RafflesiaToxique", bm, [m_petal, m_eye, m_toxic, m_tooth], col, shading_mode="smooth")

    # 5. Head : 5 pétales géants tachetés crème (largeur bornée ~4.8 studs <= 5.5!)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_raf_collar(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.168 + 0.042 * math.cos(ta)
        return Vector((0.025 + 0.045 * math.sin(ta), r * math.cos(ang), 0.805 + r * math.sin(ang)))
    add_closed_torus(bm, uv, 14, 5, eval_raf_collar, mat_idx=0)
    for pi in range(5):
        a = math.radians(90.0 + pi * 72.0)
        ca, sa = math.cos(a), math.sin(a)
        p_pos = Vector((-0.025, 0.345 * ca, 0.805 + 0.315 * sa))
        add_smooth_sphere(bm, uv, p_pos, (0.052, 0.195, 0.185), rot_euler=(a, 0.12, 0), u_seg=9, v_seg=4, mat_idx=0)
        for sd in (-0.075, 0.0, 0.075):
            add_smooth_sphere(bm, uv, Vector((0.025, p_pos.y + sd * sa, p_pos.z + sd * ca)), (0.022, 0.036, 0.036), u_seg=6, v_seg=3, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_RafflesiaToxique", bm, [m_petal, m_spot], col, shading_mode="smooth")

    # 6. Hat : couronne verte toxique à 4 cornes + 3 spores lumineuses
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.015, 0, 0.945)), 0.110, 0.110), (Vector((0.015, 0, 1.005)), 0.125, 0.125)], segs=10, mat_idx=0)
    for hi in range(4):
        a = math.radians(hi * 90.0 + 45.0)
        add_smooth_loft(bm, uv, [(Vector((0.015 + 0.095 * math.cos(a), 0.095 * math.sin(a), 0.995)), 0.028, 0.028), (Vector((0.015 + 0.118 * math.cos(a), 0.118 * math.sin(a), 1.095)), 0.006, 0.006)], segs=5, mat_idx=1)
    for sy, sz in ((0.0, 1.185), (-0.085, 1.135), (0.085, 1.135)):
        add_smooth_loft(bm, uv, [(Vector((0.015, sy * 0.5, 0.995)), 0.016, 0.016), (Vector((0.015, sy, sz)), 0.012, 0.012)], segs=5, mat_idx=1)
        add_smooth_sphere(bm, uv, (0.015, sy, sz + 0.025), (0.036, 0.036, 0.036), u_seg=7, v_seg=4, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Hat_RafflesiaToxique", bm, [m_toxic, m_petal], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Head": Vector((0, 0, 0.52)), "Core": Vector((0.28, 0, 0.60)), "Hat": Vector((0, 0, 0.96))}
    return finalize_plant_lot3("RafflesiaToxique", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (112, 240, 46), cam_dist_mult=3.45)


# ==============================================================================
# PLANTE 5 : DRAGONFRUIT OMEGA (< 4 500 tris)
# ==============================================================================

def build_dragonfruit_omega() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("DragonfruitOmega")
    m_pink = ck.make_chiseled_skin_mat("Mat_DF_Pink", [(0.05, "#8C1248"), (0.50, "#D4266C"), (0.95, "#FA5698")], rough=0.28, sss=0.10, ao_str=0.36)
    m_lime = ck.make_veined_foliage_mat("Mat_DF_Lime", [(0.0, "#469E18"), (0.5, "#78D82C"), (0.92, "#B4FF5E")], vein_hex="#DCFF9C")
    m_white = ck.make_chiseled_skin_mat("Mat_DF_White", [(0.05, "#D6DCE4"), (0.55, "#F6F8FC"), (0.95, "#FFFFFF")], rough=0.28, ao_str=0.26)
    m_gold = ck.make_pbr_metal("Mat_DF_Gold", "#F5BE32", rough=0.20, metal=0.88, coat=0.28)
    m_eye = ck.make_pbr_solid("Mat_DF_Eye", "#FFCA28", rough=0.10, coat=0.75, ao_str=0.05)
    m_orb = ck.make_pbr_solid("Mat_DF_Orb", "#CC6BFF", rough=0.10, coat=0.80, ao_str=0.04)

    # 1. Base : sneakers royales magenta/or + ailettes vertes + jambes armure magenta
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.025, sgn * 0.125, 0.022)), (0.215, 0.115, 0.044), bevel_w=0.008, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, Vector((0.015, sgn * 0.125, 0.098)), (0.185, 0.104, 0.118), bevel_w=0.014, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.068, sgn * 0.125, 0.078), (0.064, 0.056, 0.046), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((-0.01, sgn * 0.175, 0.095)), 0.024, 0.014), (Vector((-0.09, sgn * 0.210, 0.145)), 0.008, 0.008)], segs=4, mat_idx=3)
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.125, 0.155)), 0.052, 0.052), (Vector((0, sgn * 0.105, 0.305)), 0.062, 0.062)], segs=7, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.315), (0.122, 0.140, 0.045), u_seg=10, v_seg=4, mat_idx=0)
    ob_base = ck.build_final_mesh_obj("Base_DragonfruitOmega", bm, [m_pink, m_gold, m_white, m_lime], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem : torse musclé magenta + plastron blanc à graines + ceinture d'or
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.305)), 0.118, 0.135), (Vector((0, 0, 0.485)), 0.142, 0.175), (Vector((0, 0, 0.645)), 0.120, 0.145)], segs=10, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.108, 0, 0.505)), (0.072, 0.220, 0.195), bevel_w=0.018, segs=1, mat_idx=1)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.345)), 0.128, 0.148), (Vector((0, 0, 0.395)), 0.132, 0.152)], segs=10, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.138, 0, 0.370), (0.028, 0.045, 0.048), u_seg=7, v_seg=4, mat_idx=2)
    ob_stem = ck.build_final_mesh_obj("Stem_DragonfruitOmega", bm, [m_pink, m_white, m_gold], col, shading_mode="smooth")

    # 3. Limbs : bras musclés + gantelets d'or + pointes vertes + orbes plasma posés dans les mains
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.155, 0.585)), 0.062, 0.062), (Vector((0.03, sgn * 0.265, 0.470)), 0.056, 0.056), (Vector((0.11, sgn * 0.305, 0.385)), 0.048, 0.048)], segs=7, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0.055, sgn * 0.280, 0.440)), 0.058, 0.058), (Vector((0.105, sgn * 0.302, 0.390)), 0.054, 0.054)], segs=8, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((0.060, sgn * 0.325, 0.445)), 0.022, 0.016), (Vector((0.040, sgn * 0.365, 0.505)), 0.008, 0.008)], segs=4, mat_idx=2)
        add_smooth_sphere(bm, uv, (0.130, sgn * 0.312, 0.365), (0.055, 0.050, 0.052), u_seg=8, v_seg=4, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.155, sgn * 0.312, 0.388), (0.044, 0.044, 0.044), u_seg=8, v_seg=4, mat_idx=3)
    ob_limbs = ck.build_final_mesh_obj("Limbs_DragonfruitOmega", bm, [m_pink, m_gold, m_lime, m_orb], col, shading_mode="smooth")

    # 4. Core : mâchoire héroïque magenta + yeux ambre-or + sourcils verts + joues blanches
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((0.008, 0, 0.805)), (0.245, 0.255, 0.250), bevel_w=0.055, segs=2, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.125, sgn * 0.055, 0.830))
        add_smooth_sphere(bm, uv, ec, (0.026, 0.036, 0.026), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_box(bm, uv, ec + Vector((0.004, sgn * 0.006, 0.032)), (0.034, 0.062, 0.018), rot_euler=(sgn * 0.22, 0, 0), bevel_w=0.005, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, Vector((0.105, sgn * 0.082, 0.770)), (0.042, 0.052, 0.065), bevel_w=0.010, segs=1, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_DragonfruitOmega", bm, [m_pink, m_eye, m_lime, m_white], col, shading_mode="smooth")

    # 5. Head : crinière royale d'écailles magenta à pointes lime + épaulières or
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.665), (0.125, 0.135, 0.030), u_seg=10, v_seg=4, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (0.01, sgn * 0.175, 0.665), (0.092, 0.095, 0.052), u_seg=8, v_seg=4, mat_idx=2)
    for fi in range(7):
        a = math.radians(-105.0 + fi * 35.0)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_loft(bm, uv, [
            (Vector((-0.055, 0.105 * sa, 0.745 + 0.06 * ca)), 0.048, 0.022),
            (Vector((-0.095, 0.245 * sa, 0.795 + 0.14 * ca)), 0.056, 0.018),
            (Vector((-0.115, 0.305 * sa, 0.835 + 0.18 * ca)), 0.014, 0.010),
        ], segs=5, mat_idx=0 if fi % 2 == 0 else 1)
    ob_head = ck.build_final_mesh_obj("Head_DragonfruitOmega", bm, [m_pink, m_lime, m_gold], col, shading_mode="smooth")

    # 6. Hat : couronne d'or royale + 2 cornes dragon courbes magenta/lime
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.01, 0, 0.925)), 0.102, 0.102), (Vector((0.01, 0, 0.995)), 0.118, 0.118)], segs=10, mat_idx=0)
    for ci in range(5):
        a = math.radians(ci * 72.0)
        add_smooth_loft(bm, uv, [(Vector((0.01 + 0.105 * math.cos(a), 0.105 * math.sin(a), 0.990)), 0.024, 0.024), (Vector((0.01 + 0.112 * math.cos(a), 0.112 * math.sin(a), 1.075)), 0.006, 0.006)], segs=4, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [
            (Vector((0.0, sgn * 0.105, 0.935)), 0.038, 0.038),
            (Vector((-0.02, sgn * 0.175, 1.025)), 0.028, 0.028),
            (Vector((-0.03, sgn * 0.155, 1.135)), 0.008, 0.008),
        ], segs=6, mat_idx=1 if sgn < 0 else 2)
    ob_hat = ck.build_final_mesh_obj("Hat_DragonfruitOmega", bm, [m_gold, m_pink, m_lime], col, shading_mode="smooth")

    explode = {"Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
               "Core": Vector((0, 0, 0.56)), "Head": Vector((0, 0, 0.72)), "Hat": Vector((0, 0, 1.02))}
    return finalize_plant_lot3("DragonfruitOmega", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (212, 38, 108), cam_dist_mult=3.35)


# ==============================================================================
# HELPERS ZOMBIES LOT 3 (Fusion A + 17 os + 5 sous-meshes + Equip_*)
# ==============================================================================

def _make_zombie_base_mats(prefix: str, skin_tone: str = "olive") -> dict:
    mats = zk.build_fusion_a_materials(prefix, skin_tone=skin_tone)
    return mats


def _build_zombie_rig_base(
    species: str,
    mats_head: list,
    mats_hat: list,
    mats_torso: list,
    mats_arms: list,
    mats_legs: list,
    mats_equip: list,
    bm_head,
    bm_hat,
    bm_torso,
    bm_arms,
    bm_legs,
    bm_equip,
    equip_name: str,
    equip_bone: str,
    accent_rgb: tuple,
    arm_cfg: dict | None = None,
    cam_dist_mult: float = 3.15,
) -> dict:
    col = ck.ensure_col(species)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm_head, mats_head, col, shading_mode="smooth")
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm_hat, mats_hat, col, shading_mode="smooth")
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm_torso, mats_torso, col, shading_mode="smooth")
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm_arms, mats_arms, col, shading_mode="smooth")
    ob_legs = ck.build_final_mesh_obj("Mesh_Legs", bm_legs, mats_legs, col, shading_mode="smooth", ground_to_zero=True)
    ob_equip = ck.build_final_mesh_obj(equip_name, bm_equip, mats_equip, col, shading_mode="smooth")

    dz = -min((ob_legs.matrix_world @ v.co).z for v in ob_legs.data.vertices)
    if abs(dz) > 1e-5:
        for ob in (ob_head, ob_hat, ob_torso, ob_arms, ob_legs, ob_equip):
            ob.location.z += dz
            bpy.context.view_layer.update()

    cfg = {
        "pelvis_z": 0.44, "chest_z": 0.78, "neck_z": 0.85, "head_top_z": 1.18, "hat_top_z": 1.32,
        "shoulder_y": 0.19, "elbow_z": 0.58, "hand_z": 0.40, "hip_y": 0.105, "knee_z": 0.24, "ankle_z": 0.08,
    }
    if arm_cfg:
        cfg.update(arm_cfg)
    arm_obj = zk.build_zombie_armature(f"{species}_Armature", col, **cfg)
    parts = {
        "Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs
    }
    zk.bind_zombie_meshes(arm_obj, parts, cfg)
    _skin_equip_bone(ob_equip, arm_obj, equip_bone)
    return _finalize_zombie_lot3(species, arm_obj, parts, ob_equip, accent_rgb, cam_dist_mult=cam_dist_mult)


def _add_standard_torso(bm, uv, m_shirt: int, m_collar: int, m_belt: int, m_buckle: int, scale: float = 1.0):
    s = scale
    add_smooth_loft(bm, uv, [
        (Vector((0, 0, 0.42 * s)), 0.115 * s, 0.145 * s),
        (Vector((0, 0, 0.55 * s)), 0.123 * s, 0.160 * s),
        (Vector((0, 0, 0.68 * s)), 0.125 * s, 0.166 * s),
        (Vector((0, 0, 0.81 * s)), 0.112 * s, 0.155 * s),
    ], segs=20, mat_idx=m_shirt)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.79 * s)), 0.075 * s, 0.085 * s), (Vector((0, 0, 0.87 * s)), 0.068 * s, 0.072 * s)], segs=14, mat_idx=m_collar)
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.45 * s)), 0.126 * s, 0.156 * s), (Vector((0, 0, 0.50 * s)), 0.127 * s, 0.157 * s)], segs=18, mat_idx=m_belt)
    add_smooth_box(bm, uv, Vector((0.125 * s, 0, 0.475 * s)), (0.024 * s, 0.062 * s, 0.048 * s), bevel_w=0.005 * s, segs=2, mat_idx=m_buckle)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.105 * s, sgn * 0.075 * s, 0.70 * s)), (0.028 * s, 0.056 * s, 0.058 * s), bevel_w=0.006 * s, segs=2, mat_idx=m_collar)


def _add_standard_legs(bm, uv, m_pants: int, m_knee: int, m_boot: int, m_sole: int, m_lace: int, scale: float = 1.0, hip_y: float = 0.105):
    s = scale
    add_smooth_sphere(bm, uv, (0, 0, 0.43 * s), (0.112 * s, 0.152 * s, 0.068 * s), u_seg=14, v_seg=6, mat_idx=m_pants)
    for sgn in (-1.0, 1.0):
        y = sgn * hip_y * s
        add_smooth_loft(bm, uv, [
            (Vector((0, y, 0.42 * s)), 0.066 * s, 0.066 * s),
            (Vector((0.01 * s, y, 0.25 * s)), 0.057 * s, 0.057 * s),
            (Vector((0, y, 0.095 * s)), 0.052 * s, 0.052 * s),
        ], segs=14, mat_idx=m_pants)
        add_smooth_box(bm, uv, Vector((0.058 * s, y, 0.245 * s)), (0.034 * s, 0.072 * s, 0.062 * s), bevel_w=0.009 * s, segs=2, mat_idx=m_knee)
        zk.add_zombie_sneaker(
            bm, uv, sgn, y_center=y, x_center=0.022 * s, yaw_deg=8.0,
            mat_upper=m_boot, mat_midsole=m_sole, mat_accent=m_boot, mat_lace=m_lace, mat_outsole=m_sole, scale=s,
        )


# ==============================================================================
# ZOMBIE 1 : ZOMBIE TAMBOUR (4 200 - 5 400 tris)
# ==============================================================================

def build_zombie_tambour() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZT", "olive")
    m_red = ck.make_pbr_solid("Mat_ZT_Red", "#C8282E", rough=0.34, ao_str=0.32)
    m_blue = ck.make_pbr_solid("Mat_ZT_Blue", "#284E96", rough=0.36, ao_str=0.34)
    m_cream = ck.make_pbr_solid("Mat_ZT_Cream", "#F2EAD4", rough=0.38, ao_str=0.26)
    m_white = ck.make_pbr_solid("Mat_ZT_White", "#F4F7FC", rough=0.30, ao_str=0.22)
    m_wood = ck.make_pbr_solid("Mat_ZT_Wood", "#8C5832", rough=0.40, ao_str=0.32)
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"], zm["gold"]]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.0, 0.0, 1.015))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.165, 0.175, 0.178, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.165, eye_scale_l=1.10, eye_scale_r=1.02, tongue_out=False, mat_idx_map=face_map)
    # Sifflet doré ancré solidement dans la bouche
    add_smooth_box(bm_h, uvh, Vector((0.148, 0.015, 0.922)), (0.068, 0.028, 0.026), bevel_w=0.004, segs=1, mat_idx=8)

    # Shako bleu/or + plumet rouge
    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.125)), 0.165, 0.168), (Vector((0, 0, 1.335)), 0.178, 0.180)], segs=14, mat_idx=0)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.120)), 0.172, 0.175), (Vector((0, 0, 1.148)), 0.172, 0.175)], segs=12, mat_idx=1)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.315)), 0.182, 0.184), (Vector((0, 0, 1.342)), 0.182, 0.184)], segs=12, mat_idx=1)
    add_smooth_box(bm_hat, uv_hat, Vector((0.115, 0, 1.115)), (0.145, 0.240, 0.022), bevel_w=0.004, segs=1, mat_idx=3)
    add_smooth_sphere(bm_hat, uv_hat, (0.175, 0, 1.255), (0.024, 0.024, 0.024), u_seg=6, v_seg=4, mat_idx=1)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0.145, 0, 1.295)), 0.036, 0.028), (Vector((0.135, 0, 1.445)), 0.044, 0.032), (Vector((0.115, 0, 1.505)), 0.012, 0.012)], segs=6, mat_idx=2)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 1, 2, 1, 1.0)
    for bz in (0.56, 0.63, 0.70):
        add_smooth_sphere(bm_t, uv_t, (0.155, 0, bz), (0.032, 0.020, 0.020), u_seg=6, v_seg=3, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm_t, uv_t, Vector((0, sgn * 0.165, 0.795)), (0.115, 0.092, 0.036), bevel_w=0.008, segs=1, mat_idx=1)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm_a, uv_a, [(Vector((0, sgn * 0.185, 0.765)), 0.052, 0.052), (Vector((0.06, sgn * 0.235, 0.595)), 0.046, 0.046), (Vector((0.14, sgn * 0.225, 0.665)), 0.042, 0.042)], segs=12, mat_idx=0)
        add_smooth_sphere(bm_a, uv_a, (0.145, sgn * 0.225, 0.672), (0.046, 0.046, 0.024), u_seg=10, v_seg=5, mat_idx=1)
        add_smooth_sphere(bm_a, uv_a, (0.165, sgn * 0.220, 0.695), (0.044, 0.044, 0.046), u_seg=10, v_seg=6, mat_idx=2)
        # Baguettes de tambour
        add_smooth_loft(bm_a, uv_a, [(Vector((0.165, sgn * 0.220, 0.665)), 0.012, 0.012), (Vector((0.205, sgn * 0.185, 0.855)), 0.010, 0.010)], segs=8, mat_idx=3)
        add_smooth_sphere(bm_a, uv_a, (0.208, sgn * 0.182, 0.865), (0.024, 0.024, 0.026), u_seg=8, v_seg=5, mat_idx=0)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 2, 3, 1, 1.0)

    # Equip_BassDrum (Chest)
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm_e, uv_e, [(Vector((0.185, -0.105, 0.505)), 0.138, 0.138), (Vector((0.235, 0.065, 0.505)), 0.138, 0.138)], segs=12, mat_idx=0)
    for dy, dx in ((-0.102, 0.188), (0.062, 0.232)):
        add_smooth_loft(bm_e, uv_e, [(Vector((dx - 0.010, dy - 0.012, 0.505)), 0.146, 0.146), (Vector((dx + 0.010, dy + 0.012, 0.505)), 0.146, 0.146)], segs=12, mat_idx=1)
    add_smooth_box(bm_e, uv_e, Vector((0.135, 0.02, 0.645)), (0.085, 0.245, 0.024), rot_euler=(0.35, 0.15, 0), bevel_w=0.004, segs=1, mat_idx=3)

    return _build_zombie_rig_base(
        "ZombieTambour",
        head_mats, [m_blue, zm["gold"], m_red, zm["mlg_black"]],
        [m_red, zm["gold"], m_white], [m_red, zm["gold"], m_white, m_wood],
        [m_blue, zm["gold"], zm["boot_dark"], m_cream], [m_cream, m_red, zm["gold"], m_white],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_BassDrum", "Chest", (200, 40, 46),
    )


# ==============================================================================
# ZOMBIE 2 : ZOMBIE RUCHE (4 200 - 5 400 tris)
# ==============================================================================

def build_zombie_ruche() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZR", "olive")
    m_amber = ck.make_pbr_solid("Mat_ZR_Amber", "#F4A41C", rough=0.28, coat=0.25, ao_str=0.28)
    m_glow = ck.make_pbr_solid("Mat_ZR_Glow", "#FF8C1A", rough=0.14, coat=0.65, ao_str=0.06)
    m_grey = ck.make_pbr_solid("Mat_ZR_Grey", "#2E343E", rough=0.38, ao_str=0.36)
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"], zm["chrome"], m_glow]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.0, 0.0, 1.015))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.165, 0.175, 0.178, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.165, eye_scale_l=1.08, eye_scale_r=1.05, tongue_out=False, mat_idx_map=face_map)
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm_h, uvh, [(Vector((0.125, sgn * 0.064, 1.028)), 0.056, 0.056), (Vector((0.175, sgn * 0.064, 1.028)), 0.056, 0.056)], segs=10, mat_idx=8)
    add_smooth_box(bm_h, uvh, Vector((0.0, 0, 1.028)), (0.285, 0.345, 0.030), bevel_w=0.006, segs=1, mat_idx=9)

    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm_hat, uv_hat, (-0.01, 0, 1.075), (0.188, 0.192, 0.165), u_seg=12, v_seg=5, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm_hat, uv_hat, (-0.01, sgn * 0.192, 1.015), (0.048, 0.026, 0.052), u_seg=7, v_seg=4, mat_idx=0)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((-0.02, 0, 1.225)), 0.018, 0.018), (Vector((0.01, 0, 1.315)), 0.075, 0.075)], segs=9, mat_idx=1)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0.01, 0, 1.305)), 0.014, 0.014), (Vector((0.045, 0, 1.375)), 0.012, 0.012)], segs=6, mat_idx=1)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 0, 1, 2, 1.0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm_t, uv_t, Vector((0.095, sgn * 0.085, 0.62)), (0.045, 0.045, 0.135), bevel_w=0.006, segs=1, mat_idx=1)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        fz = 0.56 if sgn > 0 else 0.42
        add_smooth_loft(bm_a, uv_a, [(Vector((0, sgn * 0.185, 0.765)), 0.048, 0.048), (Vector((0.02, sgn * 0.235, 0.585)), 0.042, 0.042), (Vector((0.10, sgn * 0.225, fz)), 0.038, 0.038)], segs=8, mat_idx=0)
        add_smooth_sphere(bm_a, uv_a, (0.115, sgn * 0.225, fz), (0.046, 0.046, 0.046), u_seg=8, v_seg=5, mat_idx=1)
        zk.add_stylized_vinyl_hand(bm_a, uv_a, Vector((0.115, sgn * 0.225, fz - 0.01)), sgn, scale=0.88, mat_idx=1)
    # Télécommande drone dans main gauche
    add_smooth_box(bm_a, uv_a, Vector((0.165, 0.215, 0.615)), (0.038, 0.115, 0.135), rot_euler=(0, -0.35, 0), bevel_w=0.008, segs=1, mat_idx=2)
    add_smooth_box(bm_a, uv_a, Vector((0.182, 0.215, 0.635)), (0.014, 0.085, 0.072), rot_euler=(0, -0.35, 0), bevel_w=0.004, segs=1, mat_idx=3)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 0, 2, 2, 1.0)

    # Equip_HivePack (Chest dorsal)
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    add_smooth_box(bm_e, uv_e, Vector((-0.185, 0, 0.645)), (0.155, 0.225, 0.245), bevel_w=0.022, segs=1, mat_idx=0)
    add_smooth_box(bm_e, uv_e, Vector((-0.195, 0, 0.625)), (0.170, 0.165, 0.155), bevel_w=0.012, segs=1, mat_idx=1)
    for dy in (-0.065, 0.0, 0.065):
        add_smooth_sphere(bm_e, uv_e, (-0.195, dy, 0.775), (0.038, 0.034, 0.038), u_seg=7, v_seg=4, mat_idx=2)

    return _build_zombie_rig_base(
        "ZombieRuche",
        head_mats, [m_grey, m_glow],
        [m_grey, m_amber, zm["chrome"]], [zm["skin"], m_amber, m_grey, m_glow],
        [m_grey, m_amber, m_glow], [m_amber, m_grey, m_glow],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_HivePack", "Chest", (244, 164, 28),
    )


# ==============================================================================
# ZOMBIE 3 : ZOMBIE MIROIR (4 200 - 5 400 tris)
# ==============================================================================

def build_zombie_miroir() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZM", "olive")
    m_white = ck.make_pbr_solid("Mat_ZM_White", "#F2F5FA", rough=0.28, ao_str=0.26)
    m_purp = ck.make_pbr_solid("Mat_ZM_Purp", "#8C38B8", rough=0.24, coat=0.35, ao_str=0.28)
    m_afro = ck.make_chiseled_skin_mat("Mat_ZM_Afro", [(0.05, "#2C2236"), (0.50, "#4B3A5C"), (0.95, "#6A547E")], rough=0.48, ao_str=0.40)
    m_mir = ck.make_pbr_metal("Mat_ZM_Mirror", "#D8E4F0", rough=0.10, metal=0.95, coat=0.45)
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"], zm["gold"]]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.0, 0.0, 1.015))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.165, 0.175, 0.178, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.165, eye_scale_l=1.10, eye_scale_r=0.92, squint_r=True, tongue_out=False, mat_idx_map=face_map)
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm_h, uvh, [(Vector((0.158, sgn * 0.068, 1.028)), 0.056, 0.056), (Vector((0.182, sgn * 0.068, 1.028)), 0.056, 0.056)], segs=5, mat_idx=8)
    add_smooth_box(bm_h, uvh, Vector((0.170, 0, 1.030)), (0.014, 0.052, 0.012), bevel_w=0.003, segs=1, mat_idx=8)

    # Afro disco + peigne d'or
    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm_hat, uv_hat, (-0.015, 0, 1.155), (0.225, 0.255, 0.205), u_seg=12, v_seg=6, mat_idx=0)
    for ci in range(8):
        a = math.radians(ci * 45.0)
        add_smooth_sphere(bm_hat, uv_hat, (-0.015 + 0.185 * math.cos(a), 0.215 * math.sin(a), 1.145), (0.072, 0.072, 0.072), u_seg=7, v_seg=4, mat_idx=0)
    add_smooth_box(bm_hat, uv_hat, Vector((-0.02, 0.185, 1.325)), (0.022, 0.088, 0.095), rot_euler=(0.35, 0, 0), bevel_w=0.005, segs=1, mat_idx=1)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 1, 0, 2, 1.0)
    add_smooth_sphere(bm_t, uv_t, (0.132, 0, 0.655), (0.042, 0.044, 0.044), u_seg=8, v_seg=4, mat_idx=2)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    # Droit (-Y) levé disco
    add_smooth_loft(bm_a, uv_a, [(Vector((0, -0.185, 0.765)), 0.048, 0.048), (Vector((0.02, -0.265, 0.825)), 0.044, 0.044), (Vector((0.05, -0.295, 0.945)), 0.040, 0.040)], segs=12, mat_idx=0)
    add_smooth_sphere(bm_a, uv_a, (0.055, -0.295, 0.975), (0.046, 0.042, 0.052), u_seg=12, v_seg=6, mat_idx=2)
    # Gauche (+Y) tenant bouclier
    add_smooth_loft(bm_a, uv_a, [(Vector((0, 0.185, 0.765)), 0.048, 0.048), (Vector((0.06, 0.245, 0.595)), 0.044, 0.044), (Vector((0.15, 0.235, 0.565)), 0.040, 0.040)], segs=12, mat_idx=0)
    add_smooth_sphere(bm_a, uv_a, (0.165, 0.235, 0.565), (0.044, 0.044, 0.046), u_seg=12, v_seg=6, mat_idx=2)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 2, 0, 3, 1.0)

    # Equip_MirrorShield (LowerArm.L)
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    add_smooth_box(bm_e, uv_e, Vector((0.205, 0.255, 0.545)), (0.042, 0.265, 0.345), rot_euler=(0, 0, -0.25), bevel_w=0.018, segs=1, mat_idx=0)
    add_smooth_box(bm_e, uv_e, Vector((0.222, 0.258, 0.545)), (0.024, 0.215, 0.285), rot_euler=(0, 0, -0.25), bevel_w=0.010, segs=1, mat_idx=1)
    add_smooth_sphere(bm_e, uv_e, (0.235, 0.262, 0.545), (0.024, 0.085, 0.115), rot_euler=(0, 0, -0.25), u_seg=8, v_seg=4, mat_idx=2)

    return _build_zombie_rig_base(
        "ZombieMiroir",
        head_mats, [m_afro, zm["gold"]],
        [m_white, m_purp, zm["gold"]], [m_white, m_purp, zm["skin"]],
        [m_white, m_purp, m_mir, zm["gold"]], [m_purp, zm["gold"], m_mir],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_MirrorShield", "LowerArm.L", (140, 56, 184),
    )


# ==============================================================================
# ZOMBIE 4 : ZOMBIE FUMÉE (4 200 - 5 400 tris)
# ==============================================================================

def build_zombie_fumee() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZF", "mint")
    m_navy = ck.make_pbr_solid("Mat_ZF_Navy", "#2E304A", rough=0.40, ao_str=0.38)
    m_red = ck.make_pbr_solid("Mat_ZF_Red", "#D43632", rough=0.34, ao_str=0.28)
    m_purp = ck.make_pbr_solid("Mat_ZF_Purp", "#B84CFF", rough=0.14, coat=0.65, ao_str=0.06)
    m_wrap = ck.make_pbr_solid("Mat_ZF_Wrap", "#686E82", rough=0.42, ao_str=0.30)
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"], m_navy]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.0, 0.0, 1.015))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.165, 0.175, 0.178, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.165, eye_scale_l=1.12, eye_scale_r=0.88, squint_r=True, tongue_out=False, mat_idx_map=face_map)
    add_smooth_loft(bm_h, uvh, [(Vector((0, 0, 0.865)), 0.168, 0.172), (Vector((0, 0, 0.945)), 0.170, 0.174)], segs=12, mat_idx=8)

    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm_hat, uv_hat, (-0.015, 0, 1.072), (0.190, 0.196, 0.160), u_seg=13, v_seg=5, mat_idx=0)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.080)), 0.198, 0.204), (Vector((0, 0, 1.128)), 0.194, 0.200)], segs=15, mat_idx=1)
    add_smooth_box(bm_hat, uv_hat, Vector((0.186, 0, 1.104)), (0.022, 0.115, 0.044), bevel_w=0.005, segs=1, mat_idx=2)
    for dy in (-0.02, 0.02):
        add_smooth_loft(bm_hat, uv_hat, [(Vector((-0.18, 0.03, 1.095 + dy)), 0.018, 0.016), (Vector((-0.31, 0.09, 1.055 + dy)), 0.024, 0.010)], segs=4, mat_idx=1)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 1, 2, 2, 1.0)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        fz = 0.64 if sgn < 0 else 0.42
        add_smooth_loft(bm_a, uv_a, [(Vector((0, sgn * 0.185, 0.765)), 0.048, 0.048), (Vector((0.04, sgn * 0.245, 0.585)), 0.044, 0.044), (Vector((0.12, sgn * 0.235, fz)), 0.038, 0.038)], segs=12, mat_idx=0)
        add_smooth_sphere(bm_a, uv_a, (0.125, sgn * 0.235, fz), (0.046, 0.044, 0.048), u_seg=10, v_seg=6, mat_idx=1)
        zk.add_stylized_vinyl_hand(bm_a, uv_a, Vector((0.125, sgn * 0.235, fz - 0.01)), sgn, scale=0.88, mat_idx=1)
    add_smooth_sphere(bm_a, uv_a, (0.155, -0.235, 0.695), (0.062, 0.062, 0.062), u_seg=9, v_seg=5, mat_idx=2)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 2, 3, 3, 1.0)

    # Equip_SmokeBelt (Pelvis)
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm_e, uv_e, [(Vector((0, 0, 0.436)), 0.146, 0.176), (Vector((0, 0, 0.514)), 0.148, 0.178)], segs=15, mat_idx=0)
    add_smooth_box(bm_e, uv_e, Vector((0.145, -0.105, 0.474)), (0.048, 0.072, 0.056), bevel_w=0.008, segs=1, mat_idx=0)
    add_smooth_sphere(bm_e, uv_e, (0.115, 0.145, 0.434), (0.044, 0.044, 0.048), u_seg=8, v_seg=4, mat_idx=1)
    add_smooth_sphere(bm_e, uv_e, (0.015, 0.175, 0.428), (0.044, 0.044, 0.048), u_seg=9, v_seg=4, mat_idx=1)

    return _build_zombie_rig_base(
        "ZombieFumee",
        head_mats, [m_navy, m_red, zm["chrome"]],
        [m_navy, m_wrap, m_red], [m_navy, m_wrap, m_purp],
        [m_navy, m_wrap, zm["boot_dark"], m_purp], [m_red, m_purp],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_SmokeBelt", "Pelvis", (184, 76, 255),
    )


# ==============================================================================
# ZOMBIE 5 : ZOMBIE GIGOGNE (4 200 - 5 400 tris, matriochka bois rouge/or)
# ==============================================================================

def build_zombie_gigogne() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZG", "olive")
    m_wood_red = ck.make_chiseled_skin_mat("Mat_ZG_Red", [(0.05, "#7E161E"), (0.50, "#B82830"), (0.95, "#DF4248")], rough=0.22, ao_str=0.34)
    m_wood_in = ck.make_pbr_solid("Mat_ZG_WoodIn", "#EAD5AF", rough=0.36, ao_str=0.24)
    m_bow = ck.make_pbr_solid("Mat_ZG_Bow", "#42B4C8", rough=0.32, coat=0.22, ao_str=0.22)
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"]]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.02, 0.0, 1.005))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.165, 0.175, 0.178, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.165, eye_scale_l=1.08, eye_scale_r=1.04, tongue_out=False, mat_idx_map=face_map)

    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm_hat, uv_hat, (-0.035, 0, 1.025), (0.195, 0.220, 0.215), u_seg=12, v_seg=6, mat_idx=0)
    def eval_hood_rim(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.172 + 0.024 * math.cos(ta)
        return Vector((0.065 + 0.024 * math.sin(ta), r * math.cos(ang), 1.015 + r * math.sin(ang)))
    add_closed_torus(bm_hat, uv_hat, 12, 4, eval_hood_rim, mat_idx=1)
    add_smooth_sphere(bm_hat, uv_hat, (0.04, -0.205, 0.965), (0.045, 0.055, 0.055), u_seg=7, v_seg=4, mat_idx=2)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 1, 2, 2, 0.95)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm_a, uv_a, [(Vector((0, sgn * 0.245, 0.745)), 0.052, 0.052), (Vector((0.02, sgn * 0.285, 0.565)), 0.048, 0.048), (Vector((0.05, sgn * 0.285, 0.435)), 0.044, 0.044)], segs=12, mat_idx=0)
        add_smooth_sphere(bm_a, uv_a, (0.055, sgn * 0.285, 0.405), (0.055, 0.050, 0.058), u_seg=12, v_seg=6, mat_idx=1)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 1, 2, 2, 0.95, hip_y=0.115)

    # Equip_MatryoshkaShell (Chest) : grande coque ovoïde rouge bois + joint d'or central + motif floral
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    def eval_shell(u, v):
        ang = 2 * math.pi * u
        r = 0.145 + 0.125 * math.sin(math.pi * (0.15 + 0.72 * v))
        return Vector((r * math.cos(ang), r * 1.02 * math.sin(ang), 0.285 + 0.575 * v))
    add_smooth_lathe(bm_e, uv_e, 18, 8, eval_shell, mat_idx=0)
    add_smooth_loft(bm_e, uv_e, [(Vector((0, 0, 0.545)), 0.278, 0.286), (Vector((0, 0, 0.575)), 0.279, 0.287)], segs=18, mat_idx=1)
    add_smooth_sphere(bm_e, uv_e, (0.265, 0, 0.655), (0.022, 0.052, 0.062), u_seg=10, v_seg=5, mat_idx=2)
    add_smooth_sphere(bm_e, uv_e, (0.265, 0, 0.465), (0.022, 0.052, 0.058), u_seg=10, v_seg=5, mat_idx=3)

    return _build_zombie_rig_base(
        "ZombieGigogne",
        head_mats, [m_wood_red, m_wood_in, m_bow],
        [m_wood_red, zm["skin"], zm["gold"]], [zm["skin"], m_bow],
        [zm["skin"], m_wood_red, zm["gold"]], [m_wood_red, zm["gold"], m_wood_in, m_bow],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_MatryoshkaShell", "Chest", (200, 56, 62),
    )


# ==============================================================================
# ZOMBIE 6 : ZOMBIE TITAN CHANTIER (Mini-Boss ~6.2 studs = 1.736 m, < 6 500 tris!)
# ==============================================================================

def build_zombie_titan_chantier() -> dict:
    ck.reset_scene_clean()
    zm = _make_zombie_base_mats("ZTC", "olive")
    m_vest = ck.make_pbr_solid("Mat_ZTC_Vest", "#F4B41E", rough=0.34, coat=0.22, ao_str=0.32)
    m_stripe = make_stripe_wave_mat("Mat_ZTC_Stripe", "#F4B41E", "#1A1E26", dir_mode="Z", scale=9.0, rough=0.34)
    m_beacon = ck.make_pbr_solid("Mat_ZTC_Beacon", "#FF6814", rough=0.12, coat=0.80, ao_str=0.05)
    m_steel = ck.make_pbr_metal("Mat_ZTC_Steel", "#56606E", rough=0.26, metal=0.86, coat=0.22)
    m_eye = ck.make_pbr_solid("Mat_ZTC_Eye", "#FFE438", rough=0.10, coat=0.75, ao_str=0.05)
    S = 1.35
    face_map = {"skin": 0, "skin_dark": 1, "eye_white": 8, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7}
    head_mats = [zm["skin"], zm["skin_dark"], zm["eye_white"], zm["eye_pupil"], zm["eye_glint"], zm["mouth_dark"], zm["teeth"], zm["tongue"], m_eye]

    bm_h = bmesh.new(); uvh = bm_h.loops.layers.uv.new("UVMap")
    hc = Vector((0.0, 0.0, 1.375))
    zk.add_rounded_block_head(bm_h, uvh, hc, 0.195, 0.215, 0.210, mat_idx=0)
    zk.add_zombie_face_features(bm_h, uvh, hc, 0.195, eye_scale_l=0.95, eye_scale_r=0.95, squint_l=True, squint_r=True, tongue_out=False, mat_idx_map=face_map)

    # Casque de chantier jaune + gyrophare orange sommet (~1.73 m = ~6.18 studs!)
    bm_hat = bmesh.new(); uv_hat = bm_hat.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm_hat, uv_hat, (0.0, 0, 1.505), (0.218, 0.230, 0.145), u_seg=16, v_seg=7, mat_idx=0)
    add_smooth_box(bm_hat, uv_hat, Vector((0.125, 0, 1.480)), (0.165, 0.305, 0.026), bevel_w=0.008, segs=2, mat_idx=0)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.615)), 0.062, 0.062), (Vector((0, 0, 1.650)), 0.056, 0.056)], segs=12, mat_idx=1)
    add_smooth_loft(bm_hat, uv_hat, [(Vector((0, 0, 1.645)), 0.048, 0.048), (Vector((0, 0, 1.725)), 0.038, 0.038)], segs=12, mat_idx=2)

    bm_t = bmesh.new(); uv_t = bm_t.loops.layers.uv.new("UVMap")
    _add_standard_torso(bm_t, uv_t, 0, 1, 2, 3, S)
    # Épaulières d'acier à pointes
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm_t, uv_t, (0, sgn * 0.245, 1.085), (0.145, 0.120, 0.100), u_seg=12, v_seg=6, mat_idx=3)
        for sx in (-0.055, 0.0, 0.055):
            add_smooth_loft(bm_t, uv_t, [(Vector((sx, sgn * 0.245, 1.155)), 0.024, 0.024), (Vector((sx * 1.1, sgn * 0.275, 1.230)), 0.006, 0.006)], segs=5, mat_idx=3)

    bm_a = bmesh.new(); uv_a = bm_a.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm_a, uv_a, [(Vector((0, sgn * 0.275, 1.045)), 0.088, 0.088), (Vector((0.08, sgn * 0.315, 0.805)), 0.074, 0.074), (Vector((0.22, sgn * 0.245, 0.655)), 0.064, 0.064)], segs=12, mat_idx=0)
        add_smooth_sphere(bm_a, uv_a, (0.245, sgn * 0.225, 0.645), (0.068, 0.068, 0.068), u_seg=10, v_seg=6, mat_idx=1)

    bm_l = bmesh.new(); uv_l = bm_l.loops.layers.uv.new("UVMap")
    _add_standard_legs(bm_l, uv_l, 0, 1, 2, 3, 2, S, hip_y=0.118)

    # Equip_Jackhammer (Chest) : énorme marteau-piqueur jaune & acier devant le torse
    bm_e = bmesh.new(); uv_e = bm_e.loops.layers.uv.new("UVMap")
    add_smooth_box(bm_e, uv_e, Vector((0.265, 0, 0.665)), (0.145, 0.425, 0.055), bevel_w=0.010, segs=2, mat_idx=0)
    add_smooth_box(bm_e, uv_e, Vector((0.265, 0, 0.565)), (0.165, 0.165, 0.205), bevel_w=0.018, segs=2, mat_idx=1)
    add_smooth_loft(bm_e, uv_e, [(Vector((0.265, 0, 0.470)), 0.062, 0.062), (Vector((0.265, 0, 0.245)), 0.048, 0.048)], segs=12, mat_idx=0)
    add_smooth_loft(bm_e, uv_e, [(Vector((0.265, 0, 0.245)), 0.024, 0.024), (Vector((0.265, 0, 0.035)), 0.016, 0.024)], segs=10, mat_idx=2)

    return _build_zombie_rig_base(
        "ZombieTitanChantier",
        head_mats, [m_vest, m_steel, m_beacon],
        [m_stripe, zm["leather"], zm["leather"], m_steel], [zm["skin"], m_vest],
        [zm["pants_dark"], m_vest, m_steel, m_beacon], [m_steel, m_vest, zm["chrome"]],
        bm_h, bm_hat, bm_t, bm_a, bm_l, bm_e, "Equip_Jackhammer", "Chest", (244, 180, 30),
        arm_cfg={
            "pelvis_z": 0.44 * S, "chest_z": 0.78 * S, "neck_z": 0.85 * S, "head_top_z": 1.18 * S, "hat_top_z": 1.28 * S,
            "shoulder_y": 0.20 * S, "elbow_z": 0.58 * S, "hand_z": 0.46 * S, "hip_y": 0.118 * S, "knee_z": 0.24 * S, "ankle_z": 0.08 * S,
        },
        cam_dist_mult=3.25,
    )


# ==============================================================================
# 3 HERBES LOT 3 (< 2 400 tris chacune)
# ==============================================================================

def build_choc_racine() -> dict:
    """ChocRacine (~2.9 st = ~0.81 m) — yeux soucoupes, Jaw_Drop articulée, DNA_Antenna à 2 tiges."""
    ck.reset_scene_clean()
    col = ck.ensure_col("ChocRacine")
    m_rock = ck.make_chiseled_skin_mat("Mat_CR_Rock", [(0.05, "#3E4352"), (0.50, "#5C6378"), (0.95, "#7C869E")], rough=0.50, ao_str=0.42)
    m_bulb = ck.make_chiseled_skin_mat("Mat_CR_Bulb", [(0.05, "#28287A"), (0.50, "#4448AC"), (0.95, "#6E74DA")], rough=0.30, sss=0.12, ao_str=0.36)
    m_cyan = ck.make_pbr_solid("Mat_CR_Cyan", "#48EEFF", rough=0.12, coat=0.70, ao_str=0.05)
    m_yel = ck.make_pbr_solid("Mat_CR_Yel", "#FFE448", rough=0.18, coat=0.35, ao_str=0.14)
    m_ew = ck.make_pbr_solid("Mat_CR_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_CR_EyeP", "#10141C", rough=0.04, coat=0.95, ao_str=0.04)
    m_mouth = ck.make_pbr_solid("Mat_CR_Mouth", "#261224", rough=0.48, ao_str=0.32)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.048), (0.265, 0.275, 0.072), u_seg=12, v_seg=4, mat_idx=0)
    for fi in range(6):
        a = math.radians(fi * 60.0)
        add_smooth_loft(bm, uv, [(Vector((0.08 * math.cos(a), 0.08 * math.sin(a), 0.082)), 0.024, 0.016), (Vector((0.23 * math.cos(a), 0.23 * math.sin(a), 0.042)), 0.014, 0.012)], segs=4, mat_idx=1)
    ob_mound = ck.build_final_mesh_obj("Roots_CrackedMound", bm, [m_rock, m_cyan], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.305), (0.175, 0.195, 0.235), u_seg=14, v_seg=7, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.168, sgn * 0.066, 0.345))
        add_smooth_sphere(bm, uv, ec - Vector((0.022, 0, 0)), (0.044, 0.066, 0.068), u_seg=9, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec, (0.040, 0.052, 0.054), u_seg=9, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.036, sgn * -0.004, 0)), (0.012, 0.016, 0.016), u_seg=6, v_seg=3, mat_idx=3)
        add_smooth_box(bm, uv, ec + Vector((0.002, sgn * 0.005, 0.068)), (0.024, 0.064, 0.018), rot_euler=(sgn * 0.22, 0, 0), bevel_w=0.005, segs=1, mat_idx=4)
    add_smooth_sphere(bm, uv, (0.150, 0, 0.215), (0.042, 0.072, 0.058), u_seg=8, v_seg=4, mat_idx=5)
    ob_body = ck.build_final_mesh_obj("Body_Bulb", bm, [m_bulb, m_yel, m_ew, m_ep, m_rock, m_mouth], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0.145, 0, 0.148), (0.045, 0.075, 0.032), u_seg=8, v_seg=4, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.165, 0, 0.165), (0.024, 0.048, 0.016), u_seg=6, v_seg=3, mat_idx=1)
    ob_jaw = ck.build_final_mesh_obj("Jaw_Drop", bm, [m_bulb, m_ew], col, shading_mode="smooth")

    arms = []
    for tag, sgn in (("L", 1.0), ("R", -1.0)):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.180, 0.235)), 0.038, 0.038), (Vector((0.03, sgn * 0.275, 0.195)), 0.026, 0.026)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.035, sgn * 0.285, 0.192), (0.032, 0.036, 0.028), u_seg=6, v_seg=3, mat_idx=1)
        arms.append(ck.build_final_mesh_obj(f"Arms_Shock_{tag}", bm, [m_bulb, m_cyan], col, shading_mode="smooth"))

    # Crown_Lightning + DNA_Antenna ancrée par 2 tiges
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for dy, dz, m_b in ((-0.125, 0.62, 0), (-0.075, 0.66, 1), (0.075, 0.66, 1), (0.125, 0.62, 0)):
        add_smooth_loft(bm, uv, [(Vector((0, dy * 0.65, 0.495)), 0.032, 0.024), (Vector((0, dy, dz)), 0.010, 0.010)], segs=5, mat_idx=m_b)
    for dy in (-0.038, 0.038):
        add_smooth_loft(bm, uv, [(Vector((0, dy, 0.515)), 0.016, 0.016), (Vector((0, dy * 0.7, 0.625)), 0.014, 0.014)], segs=5, mat_idx=0)
    def eval_dna_ring(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.075 + 0.016 * math.cos(ta)
        return Vector((0.016 * math.sin(ta), r * math.cos(ang), 0.705 + r * math.sin(ang)))
    add_closed_torus(bm, uv, 12, 4, eval_dna_ring, mat_idx=0)
    def eval_dna_gold(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.075 + 0.024 * math.sin(6 * ang) + 0.011 * math.cos(ta)
        return Vector((0.022 * math.cos(6 * ang) + 0.011 * math.sin(ta), r * math.cos(ang), 0.705 + r * math.sin(ang)))
    add_closed_torus(bm, uv, 14, 4, eval_dna_gold, mat_idx=1)
    ob_crown = ck.build_final_mesh_obj("Crown_Lightning", bm, [m_cyan, m_yel], col, shading_mode="smooth")

    parts = [ob_mound, ob_body, ob_jaw] + arms + [ob_crown]
    return _finalize_herb_lot3(
        "ChocRacine", parts,
        {"Roots": Vector((0, 0, 0)), "Body": Vector((0, 0, 0.14)), "Jaw": Vector((0.10, 0, 0.04)), "Arms": Vector((0, 0, 0.14)), "Crown": Vector((0, 0, 0.34))},
        (72, 238, 255),
    )


def build_diva_fleur() -> dict:
    """DivaFleur (~3.2 st = ~0.90 m) — tige/visage champagne or, boa 7 pétales magenta/or, lunettes papillon & diadème."""
    ck.reset_scene_clean()
    col = ck.ensure_col("DivaFleur")
    m_soil = ck.make_chiseled_skin_mat("Mat_DV_Soil", [(0.05, "#4E301E"), (0.50, "#75482E"), (0.95, "#966042")], rough=0.52, ao_str=0.42)
    m_gold = ck.make_pbr_metal("Mat_DV_Gold", "#E8BE5E", rough=0.22, metal=0.72, coat=0.28)
    m_mag = ck.make_chiseled_skin_mat("Mat_DV_Mag", [(0.05, "#9A1C56"), (0.50, "#DA3A82"), (0.95, "#FA74AE")], rough=0.28, sss=0.10, ao_str=0.30)
    m_leaf = ck.make_veined_foliage_mat("Mat_DV_Leaf", [(0.0, "#387C24"), (0.5, "#5FB038"), (0.92, "#92E05E")], vein_hex="#C0FF92")
    m_ruby = ck.make_pbr_solid("Mat_DV_Ruby", "#E8224C", rough=0.12, coat=0.75, ao_str=0.10)
    m_ew = ck.make_pbr_solid("Mat_DV_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_DV_EyeP", "#141018", rough=0.04, coat=0.95, ao_str=0.04)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.048), (0.255, 0.265, 0.068), u_seg=12, v_seg=4, mat_idx=0)
    for ri in range(6):
        a = math.radians(ri * 60.0)
        add_smooth_loft(bm, uv, [(Vector((0.08 * math.cos(a), 0.08 * math.sin(a), 0.115)), 0.026, 0.024), (Vector((0.22 * math.cos(a), 0.22 * math.sin(a), 0.032)), 0.012, 0.012)], segs=5, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((0.09 * math.cos(a + 0.4), 0.09 * math.sin(a + 0.4), 0.135)), 0.028, 0.016), (Vector((0.18 * math.cos(a + 0.4), 0.18 * math.sin(a + 0.4), 0.155)), 0.010, 0.010)], segs=4, mat_idx=2)
    ob_mound = ck.build_final_mesh_obj("Roots_GoldMound", bm, [m_soil, m_gold, m_leaf], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.115)), 0.095, 0.095), (Vector((0, 0, 0.345)), 0.082, 0.086), (Vector((0.02, 0, 0.565)), 0.105, 0.115), (Vector((0.02, 0, 0.725)), 0.075, 0.085)], segs=12, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.112, sgn * 0.044, 0.595))
        add_smooth_sphere(bm, uv, ec, (0.024, 0.032, 0.030), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.016, sgn * -0.003, 0)), (0.012, 0.014, 0.016), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_box(bm, uv, ec + Vector((0.005, sgn * 0.004, 0.028)), (0.022, 0.046, 0.012), rot_euler=(sgn * -0.20, 0, 0), bevel_w=0.003, segs=1, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.112, 0, 0.505), (0.026, 0.036, 0.046), u_seg=7, v_seg=4, mat_idx=3)
    ob_body = ck.build_final_mesh_obj("Body_StemFace", bm, [m_gold, m_ew, m_ep, m_ruby], col, shading_mode="smooth")

    arms = []
    for tag, sgn, z_end in (("L", 1.0, 0.38), ("R", -1.0, 0.58)):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        add_smooth_loft(bm, uv, [(Vector((0, sgn * 0.095, 0.425)), 0.030, 0.030), (Vector((0.02, sgn * 0.195, 0.435)), 0.026, 0.026), (Vector((0.04, sgn * 0.165, z_end)), 0.024, 0.024)], segs=6, mat_idx=0)
        arms.append(ck.build_final_mesh_obj(f"Arms_Diva_{tag}", bm, [m_leaf], col, shading_mode="smooth"))

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.018, 0, 0.595), (0.045, 0.135, 0.145), u_seg=10, v_seg=4, mat_idx=1)
    for pi in range(7):
        a = math.radians(-50.0 + pi * 46.6)
        ca, sa = math.cos(a), math.sin(a)
        add_smooth_sphere(bm, uv, (-0.032, 0.215 * ca, 0.605 + 0.210 * sa), (0.028, 0.095, 0.085), rot_euler=(a, 0, 0), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (-0.022, 0.215 * ca, 0.605 + 0.210 * sa), (0.030, 0.078, 0.068), rot_euler=(a, 0, 0), u_seg=8, v_seg=4, mat_idx=0)
    ob_boa = ck.build_final_mesh_obj("Opera_Collar", bm, [m_mag, m_gold], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.105, sgn * 0.048, 0.665)), (0.026, 0.068, 0.038), rot_euler=(sgn * -0.18, 0, 0), bevel_w=0.006, segs=1, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.108, 0, 0.665)), (0.018, 0.045, 0.012), bevel_w=0.003, segs=1, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((0.045, 0, 0.715)), 0.042, 0.068), (Vector((0.045, 0, 0.855)), 0.014, 0.024)], segs=6, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.068, 0, 0.785), (0.018, 0.026, 0.042), u_seg=6, v_seg=4, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Hat_TiaraGlasses", bm, [m_gold, m_ruby], col, shading_mode="smooth")

    parts = [ob_mound, ob_body] + arms + [ob_boa, ob_hat]
    return _finalize_herb_lot3(
        "DivaFleur", parts,
        {"Roots": Vector((0, 0, 0)), "Body": Vector((0, 0, 0.14)), "Arms": Vector((0, 0, 0.14)), "Opera": Vector((-0.14, 0, 0.24)), "Hat": Vector((0, 0, 0.42))},
        (218, 58, 130),
    )


def build_truffe_roi() -> dict:
    """TruffeRoi (~3.5 st = ~0.98 m) — truffe pourpre royale, cape velours, chapeau cyan, Crown_Royal."""
    ck.reset_scene_clean()
    col = ck.ensure_col("TruffeRoi")
    m_soil = ck.make_chiseled_skin_mat("Mat_TR_Soil", [(0.05, "#4E301E"), (0.50, "#75482E"), (0.95, "#966042")], rough=0.52, ao_str=0.42)
    m_purp = ck.make_chiseled_skin_mat("Mat_TR_Purp", [(0.05, "#4C2E78"), (0.50, "#7A4CB4"), (0.95, "#A676DE")], rough=0.34, sss=0.12, ao_str=0.36)
    m_cap = ck.make_chiseled_skin_mat("Mat_TR_Cap", [(0.05, "#741B92"), (0.50, "#AA38CE"), (0.95, "#D66CF6")], rough=0.28, sss=0.10, ao_str=0.30)
    m_gill = ck.make_pbr_solid("Mat_TR_Gill", "#48F0FF", rough=0.14, coat=0.60, ao_str=0.06)
    m_cape = ck.make_pbr_solid("Mat_TR_Cape", "#9A1C3E", rough=0.42, ao_str=0.34)
    m_gold = ck.make_pbr_metal("Mat_TR_Gold", "#F5C238", rough=0.20, metal=0.88, coat=0.30)
    m_ew = ck.make_pbr_solid("Mat_TR_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_TR_EyeP", "#14101C", rough=0.04, coat=0.95, ao_str=0.04)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.045), (0.315, 0.325, 0.068), u_seg=12, v_seg=4, mat_idx=0)
    for ni in range(5):
        a = math.radians(ni * 72.0 + 18.0)
        add_smooth_sphere(bm, uv, (0.21 * math.cos(a), 0.21 * math.sin(a), 0.088), (0.044, 0.038, 0.032), u_seg=6, v_seg=3, mat_idx=1)
    ob_mound = ck.build_final_mesh_obj("Roots_GoldNuggetMound", bm, [m_soil, m_gold], col, shading_mode="smooth", ground_to_zero=True)

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0.02, sgn * 0.095, 0.075)), 0.048, 0.048), (Vector((0, sgn * 0.095, 0.215)), 0.056, 0.056)], segs=7, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.355), (0.165, 0.175, 0.215), u_seg=12, v_seg=6, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ec = Vector((0.148, sgn * 0.052, 0.455))
        add_smooth_sphere(bm, uv, ec, (0.024, 0.032, 0.026), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.016, sgn * -0.003, 0)), (0.012, 0.014, 0.014), u_seg=6, v_seg=3, mat_idx=2)
    def eval_monocle(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.042 + 0.007 * math.cos(ta)
        return Vector((0.168 + 0.007 * math.sin(ta), -0.052 + r * math.cos(ang), 0.455 + r * math.sin(ang)))
    add_closed_torus(bm, uv, 10, 4, eval_monocle, mat_idx=3)
    add_smooth_loft(bm, uv, [(Vector((0.166, -0.012, 0.455)), 0.008, 0.008), (Vector((0.142, 0.0, 0.455)), 0.008, 0.008)], segs=4, mat_idx=3)
    add_smooth_loft(bm, uv, [(Vector((0.166, -0.092, 0.455)), 0.008, 0.008), (Vector((0.115, -0.135, 0.455)), 0.008, 0.008)], segs=4, mat_idx=3)
    add_smooth_box(bm, uv, Vector((0.155, 0, 0.395)), (0.022, 0.078, 0.022), bevel_w=0.006, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.168, 0.026, 0.395)), (0.018, 0.024, 0.020), bevel_w=0.004, segs=1, mat_idx=3)
    ob_body = ck.build_final_mesh_obj("Body_Royal", bm, [m_purp, m_ew, m_ep, m_gold], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((0.155, 0, 0.295)), (0.088, 0.215, 0.082), bevel_w=0.024, segs=1, mat_idx=0)
    ob_arms = ck.build_final_mesh_obj("Arms_Crossed", bm, [m_purp], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((-0.055, 0, 0.395)), 0.145, 0.185), (Vector((-0.115, 0, 0.105)), 0.175, 0.265)], segs=10, mat_idx=0)
    add_smooth_loft(bm, uv, [(Vector((-0.115, 0, 0.095)), 0.182, 0.272), (Vector((-0.115, 0, 0.125)), 0.180, 0.270)], segs=10, mat_idx=1)
    ob_cape = ck.build_final_mesh_obj("Royal_Cape", bm, [m_cape, m_gold], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.655), (0.315, 0.325, 0.165), u_seg=14, v_seg=6, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.542), (0.242, 0.252, 0.055), u_seg=11, v_seg=4, mat_idx=1)
    for si in range(6):
        a = math.radians(si * 60.0)
        add_smooth_sphere(bm, uv, (0.205 * math.cos(a), 0.205 * math.sin(a), 0.715), (0.046, 0.046, 0.032), u_seg=6, v_seg=3, mat_idx=2)
    ob_cap = ck.build_final_mesh_obj("Cap_Truffle", bm, [m_cap, m_gill, m_gold], col, shading_mode="smooth")

    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.785)), 0.125, 0.125), (Vector((0, 0, 0.875)), 0.145, 0.145)], segs=12, mat_idx=0)
    for ci in range(5):
        a = math.radians(ci * 72.0)
        add_smooth_loft(bm, uv, [(Vector((0.132 * math.cos(a), 0.132 * math.sin(a), 0.865)), 0.026, 0.026), (Vector((0.138 * math.cos(a), 0.138 * math.sin(a), 0.965)), 0.008, 0.008)], segs=4, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.138 * math.cos(a), 0.138 * math.sin(a), 0.972), (0.018, 0.018, 0.018), u_seg=5, v_seg=3, mat_idx=0)
    add_smooth_sphere(bm, uv, (0.138, 0, 0.845), (0.022, 0.026, 0.036), u_seg=6, v_seg=3, mat_idx=1)
    ob_crown = ck.build_final_mesh_obj("Crown_Royal", bm, [m_gold, m_gill], col, shading_mode="smooth")

    parts = [ob_mound, ob_body, ob_arms, ob_cape, ob_cap, ob_crown]
    return _finalize_herb_lot3(
        "TruffeRoi", parts,
        {"Roots": Vector((0, 0, 0)), "Body": Vector((0, 0, 0.12)), "Arms": Vector((0.12, 0, 0.12)), "Cape": Vector((-0.14, 0, 0.12)), "Cap": Vector((0, 0, 0.28)), "Crown": Vector((0, 0, 0.48))},
        (170, 56, 206),
    )


# ==============================================================================
# DISPATCH & CLI LOT 3
# ==============================================================================

BUILDERS = {
    "AnanasBass": build_ananas_bass,
    "LotusCristal": build_lotus_cristal,
    "BananeGlissade": build_banane_glissade,
    "RafflesiaToxique": build_rafflesia_toxique,
    "DragonfruitOmega": build_dragonfruit_omega,
    "ZombieTambour": build_zombie_tambour,
    "ZombieRuche": build_zombie_ruche,
    "ZombieMiroir": build_zombie_miroir,
    "ZombieFumee": build_zombie_fumee,
    "ZombieGigogne": build_zombie_gigogne,
    "ZombieTitanChantier": build_zombie_titan_chantier,
    "ChocRacine": build_choc_racine,
    "DivaFleur": build_diva_fleur,
    "TruffeRoi": build_truffe_roi,
}

GROUPS = {
    "plants": ["AnanasBass", "LotusCristal", "BananeGlissade", "RafflesiaToxique", "DragonfruitOmega"],
    "zombies": ["ZombieTambour", "ZombieRuche", "ZombieMiroir", "ZombieFumee", "ZombieGigogne", "ZombieTitanChantier"],
    "weeds": ["ChocRacine", "DivaFleur", "TruffeRoi"],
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
            budget_ok = (tris < 6500 and tris >= 4200) if t == "ZombieTitanChantier" else (4200 <= tris <= 5400)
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

    print("LOT3_BUILD_SUMMARY:" + json.dumps(summary, indent=2))
    if not all_ok:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
