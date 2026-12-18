"""
Construction Blender 5.3 — Lot 1 Expansion V1 (4 Plantes, 2 Zombies, 2 Herbes).

Usage :
  blender -b -P blender/scripts/build_lot1.py -- --target all
  blender -b -P blender/scripts/build_lot1.py -- --target AloeDocteur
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
import build_pilot_trio as pilot
import common_kit as ck
import numpy as np
import preview_hud_overlay as hud
import qa_check
import zombie_kit as zk

LOT1_DIR = WORKSPACE / "blender/assets/expansion_v1/lot1"
PREVIEW_DIR = WORKSPACE / "docs/previews/expansion_v1/lot1/blender"


# ==============================================================================
# HELPERS GÉNÉRIQUES LOT 1
# ==============================================================================

def add_smooth_box(bm, uv, center, size, rot_euler=(0, 0, 0), bevel_w=0.008, segs=1, mat_idx=0):
    return pilot.add_smooth_box(bm, uv, center, size, rot_euler=rot_euler, bevel_w=bevel_w, segs=segs, mat_idx=mat_idx)


def add_closed_torus(bm, uv, u_segs, v_segs, eval_fn, mat_idx=0):
    return pilot.add_closed_torus(bm, uv, u_segs, v_segs, eval_fn, mat_idx=mat_idx)


def add_smooth_lathe(bm, uv, u_segs, v_segs, eval_fn, mat_idx=0, cap_bottom=True, cap_top=True):
    return pilot.add_smooth_lathe(bm, uv, u_segs, v_segs, eval_fn, mat_idx=mat_idx, cap_bottom=cap_bottom, cap_top=cap_top)


def add_smooth_loft(bm, uv, sections, segs=6, mat_idx=0, cap_ends=True):
    return pilot.add_smooth_loft(bm, uv, sections, segs=segs, mat_idx=mat_idx, cap_ends=cap_ends)


def add_smooth_sphere(bm, uv, center, radii, rot_euler=(0, 0, 0), u_seg=8, v_seg=5, mat_idx=0):
    return pilot.add_smooth_sphere(bm, uv, center, radii, rot_euler=rot_euler, u_seg=u_seg, v_seg=v_seg, mat_idx=mat_idx)


def make_checker_mat(name: str, hex_a: str, hex_b: str, scale: float = 10.0, rough: float = 0.28):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = rough
    tc = nt.nodes.new("ShaderNodeTexCoord")
    chk = nt.nodes.new("ShaderNodeTexChecker")
    chk.inputs["Scale"].default_value = scale
    chk.inputs["Color1"].default_value = ck.hex_rgba(hex_a)
    chk.inputs["Color2"].default_value = ck.hex_rgba(hex_b)
    nt.links.new(tc.outputs["Object"], chk.inputs["Vector"])
    nt.links.new(chk.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def make_stripe_wave_mat(name: str, hex_a: str, hex_b: str, dir_mode: str = "Z", scale: float = 10.0, rough: float = 0.36):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = rough
    tc = nt.nodes.new("ShaderNodeTexCoord")
    wav = nt.nodes.new("ShaderNodeTexWave")
    wav.wave_type = "BANDS"
    wav.bands_direction = dir_mode
    wav.wave_profile = "SAW"
    wav.inputs["Scale"].default_value = scale
    wav.inputs["Distortion"].default_value = 0.0
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    ramp.color_ramp.elements[0].position = 0.0
    ramp.color_ramp.elements[0].color = ck.hex_rgba(hex_a)
    ramp.color_ramp.elements[1].position = 0.50
    ramp.color_ramp.elements[1].color = ck.hex_rgba(hex_b)
    nt.links.new(tc.outputs["Object"], wav.inputs["Vector"])
    nt.links.new(wav.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def render_lot1_previews(
    name: str, kind_label: str, objs: list, explode_offsets: dict, preview_dir: Path, accent_rgb: tuple
) -> dict:
    preview_dir.mkdir(parents=True, exist_ok=True)
    tmp_dir = preview_dir / "_tmp"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    scene = bpy.context.scene
    res = 460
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
        hud.stamp_indicator_rgb(grid, f"{name} | {kind_label} | 4 Vues | Lot 1 | 00:00", accent_rgb=accent_rgb),
        out_4v,
    )

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    pilot._aim_cam(cam, center + Vector((dist * 0.84, -dist * 0.56, radius * 0.28)), center)
    out_3q = preview_dir / f"{name}_3q.png"
    scene.render.filepath = str(out_3q)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(out_3q, f"{name} | {kind_label} | Modele 3D | Lot 1 | 00:00", accent_rgb=accent_rgb)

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
    hud.stamp_indicator_file(out_exp, f"{name} | {kind_label} | Vue Eclatee | Lot 1 | 00:00", accent_rgb=accent_rgb)

    for ob in objs:
        ob.location = saved_locs[ob.name]
    bpy.context.view_layer.update()
    shutil.rmtree(tmp_dir, ignore_errors=True)
    return {"4views": str(out_4v), "3q": str(out_3q), "exploded": str(out_exp)}


def finalize_plant_v4(
    species: str, organs: list, explode_offsets: dict, accent_rgb: tuple,
    cam_dist_mult: float = 3.20, sockets_studs: dict | None = None
) -> dict:
    scene = bpy.context.scene
    out_dir = LOT1_DIR / species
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
    baked_maps = {}
    with bev4._isolate_render_to(set(organs)):
        for ob in organs:
            orig_n = ob.name
            ob.name = f"{orig_n.replace('_', '')}_{species}"
            try:
                bm_res = bev4.bake_organ_maps(ob, species, tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, species, bm_res)
                baked_maps[orig_n] = bm_res
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=860, ry=860)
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

    previews = render_lot1_previews(species, "Plante", organs, explode_offsets, PREVIEW_DIR, accent_rgb)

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


# ==============================================================================
# PLANTE 1 : ALOE DOCTEUR (< 4 500 tris)
# ==============================================================================

def build_aloe_docteur() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("AloeDocteur")
    m_skin = ck.make_chiseled_skin_mat("Mat_AD_Skin", [(0.05, "#37BA7E"), (0.50, "#5FE3A1"), (0.95, "#94F9C4")], rough=0.30, sss=0.14, ao_str=0.36)
    m_leaf = ck.make_veined_foliage_mat("Mat_AD_Leaf", [(0.00, "#2F9E68"), (0.50, "#5FE3A1"), (0.92, "#9EFCD0")], vein_hex="#C8FFE4")
    m_coat = ck.make_chiseled_skin_mat("Mat_AD_Coat", [(0.05, "#DCE8EE"), (0.50, "#F6FAFC"), (0.95, "#FFFFFF")], rough=0.38, ao_str=0.34)
    m_mint = ck.make_pbr_solid("Mat_AD_Mint", "#4AC49D", rough=0.34, ao_str=0.28)
    m_red = ck.make_pbr_solid("Mat_AD_Red", "#FF4E63", rough=0.24, coat=0.22, ao_str=0.18)
    m_gel = ck.make_pbr_gradient("Mat_AD_Gel", [(0.05, "#19C46C"), (0.55, "#4BFF9A"), (0.95, "#9CFFD0")], rough=0.14, sss=0.18, coat=0.65)
    m_band = pilot.make_bandaid_mat("Mat_AD_Bandaid")
    m_bpad = ck.make_pbr_solid("Mat_AD_BandaidPad", "#F2CEAE", rough=0.46, ao_str=0.20)
    m_metal = ck.make_pbr_metal("Mat_AD_Metal", "#C6D2DC", rough=0.24, metal=0.78, coat=0.20)
    m_ew = ck.make_pbr_solid("Mat_AD_EyeW", "#F8FCFF", rough=0.08, coat=0.45, ao_str=0.08)
    m_ep = ck.make_pbr_solid("Mat_AD_EyeP", "#113D48", rough=0.04, coat=0.90, ao_str=0.05)
    m_mouth = ck.make_pbr_solid("Mat_AD_Mouth", "#301018", rough=0.48, ao_str=0.25)
    m_tongue = ck.make_pbr_solid("Mat_AD_Tongue", "#FF7898", rough=0.24, coat=0.30, ao_str=0.18)
    m_cheek = ck.make_pbr_solid("Mat_AD_Cheek", "#FFA6B8", rough=0.40, ao_str=0.16)

    # 1. Base_AloeDocteur : sabots infirmiers + jambes aloe
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        yc = sgn * 0.106
        yaw = math.radians(sgn * 10.0)
        rm = Euler((0, 0, yaw), "XYZ").to_matrix()
        orig = Vector((0.014, yc, 0.0))
        tf = lambda lx, ly, lz, _o=orig, _r=rm: _o + (_r @ Vector((lx, ly, lz)))
        add_smooth_box(bm, uv, tf(0.006, 0.0, 0.014), (0.165, 0.114, 0.028), rot_euler=(0, 0, yaw), bevel_w=0.009, segs=1, mat_idx=1)
        add_smooth_sphere(bm, uv, tf(0.072, 0.0, 0.014), (0.054, 0.056, 0.014), rot_euler=(0, 0, yaw), u_seg=6, v_seg=3, mat_idx=1)
        add_smooth_box(bm, uv, tf(0.045, sgn * 0.054, 0.020), (0.048, 0.014, 0.014), rot_euler=(0, 0, yaw), bevel_w=0.003, segs=1, mat_idx=2)
        add_smooth_box(bm, uv, tf(0.0, 0.0, 0.068), (0.146, 0.106, 0.088), rot_euler=(0, 0, yaw), bevel_w=0.022, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, tf(0.064, 0.0, 0.060), (0.056, 0.054, 0.042), rot_euler=(0, 0, yaw), u_seg=6, v_seg=4, mat_idx=0)
        add_smooth_box(bm, uv, tf(-0.064, 0.0, 0.110), (0.024, 0.102, 0.024), rot_euler=(0, 0, yaw), bevel_w=0.005, segs=1, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((0, yc, 0.105)), 0.044, 0.044), (Vector((0, yc * 0.78, 0.305)), 0.046, 0.046)], segs=6, mat_idx=3)
    ob_base = ck.build_final_mesh_obj("Base_AloeDocteur", bm, [m_coat, m_mint, m_red, m_skin], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem_AloeDocteur : blouse ouverte + torse aloe + réservoir dorsal gel vert
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_inner(u, v):
        ang = 2 * math.pi * u
        r = 0.128 * (0.86 + 0.18 * math.sin(math.pi * v))
        return Vector((r * math.cos(ang), r * 1.04 * math.sin(ang), 0.268 + 0.398 * v))
    add_smooth_lathe(bm, uv, 10, 4, eval_inner, mat_idx=0)
    def eval_coat(u, v):
        ang = 2 * math.pi * u
        ca, sa = math.cos(ang), math.sin(ang)
        indent = 0.036 * max(0.0, ca - 0.55) / 0.45
        r = (0.168 - indent) * (0.95 + 0.06 * (1.0 - v))
        return Vector((r * 0.94 * ca, r * 1.06 * sa, 0.295 + 0.355 * v))
    add_smooth_lathe(bm, uv, 10, 4, eval_coat, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.100, sgn * 0.095, 0.405)), (0.028, 0.050, 0.058), rot_euler=(sgn * 0.12, 0, sgn * 0.38), bevel_w=0.005, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((0.088, sgn * 0.054, 0.610)), (0.022, 0.036, 0.072), rot_euler=(sgn * 0.22, -0.1, sgn * 0.28), bevel_w=0.004, segs=1, mat_idx=1)
        add_smooth_box(bm, uv, Vector((-0.078, sgn * 0.085, 0.540)), (0.095, 0.026, 0.165), bevel_w=0.005, segs=1, mat_idx=2)
    # Réservoir cylindrique gel vert dorsal compact
    add_smooth_loft(bm, uv, [(Vector((-0.195, 0, 0.385)), 0.062, 0.062), (Vector((-0.195, 0, 0.585)), 0.062, 0.062)], segs=8, mat_idx=3)
    add_smooth_loft(bm, uv, [(Vector((-0.195, 0, 0.578)), 0.050, 0.050), (Vector((-0.195, 0, 0.625)), 0.050, 0.050)], segs=8, mat_idx=2)
    ob_stem = ck.build_final_mesh_obj("Stem_AloeDocteur", bm, [m_skin, m_coat, m_mint, m_gel], col, shading_mode="smooth")

    # 3. Limbs_AloeDocteur : spray à droite (-Y), pansement souriant à gauche (+Y)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    # Bras D (-Y) + spray
    r_sh, r_el, r_wr = Vector((0, -0.165, 0.555)), Vector((0.02, -0.245, 0.48)), Vector((0.09, -0.275, 0.475))
    add_smooth_loft(bm, uv, [(r_sh, 0.052, 0.052), (r_el, 0.048, 0.048)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(r_el * 0.9 + r_sh * 0.1, 0.036, 0.036), (r_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.02, -0.01, 0.0)), (0.042, 0.040, 0.042), u_seg=6, v_seg=4, mat_idx=1)
    sp_c = r_wr + Vector((0.045, -0.02, -0.015))
    add_smooth_loft(bm, uv, [(sp_c + Vector((0, 0, -0.07)), 0.044, 0.044), (sp_c + Vector((0, 0, 0.04)), 0.036, 0.036)], segs=8, mat_idx=0)
    add_smooth_loft(bm, uv, [(sp_c + Vector((0, 0, 0.034)), 0.024, 0.024), (sp_c + Vector((0, 0, 0.068)), 0.024, 0.024)], segs=6, mat_idx=2)
    add_smooth_box(bm, uv, sp_c + Vector((0.012, 0, 0.092)), (0.076, 0.032, 0.042), bevel_w=0.008, segs=1, mat_idx=0)
    add_smooth_box(bm, uv, sp_c + Vector((0.054, 0, 0.092)), (0.022, 0.024, 0.026), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, sp_c + Vector((0.036, 0, 0.064)), (0.024, 0.014, 0.032), rot_euler=(0, 0.3, 0), bevel_w=0.003, segs=1, mat_idx=2)
    # Bras G (+Y) + pansement souriant
    l_sh, l_el, l_wr = Vector((0, 0.165, 0.555)), Vector((0.025, 0.245, 0.475)), Vector((0.085, 0.295, 0.485))
    add_smooth_loft(bm, uv, [(l_sh, 0.052, 0.052), (l_el, 0.048, 0.048)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(l_el * 0.9 + l_sh * 0.1, 0.036, 0.036), (l_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    add_smooth_sphere(bm, uv, l_wr + Vector((0.015, 0.01, 0.0)), (0.040, 0.038, 0.042), u_seg=6, v_seg=4, mat_idx=1)
    ba_c = l_wr + Vector((0.028, 0.015, 0.055))
    ba_rot = (math.radians(-10), math.radians(8), math.radians(15))
    ba_rm = Euler(ba_rot, "XYZ").to_matrix()
    add_smooth_box(bm, uv, ba_c, (0.024, 0.072, 0.185), rot_euler=ba_rot, bevel_w=0.009, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, ba_c + (ba_rm @ Vector((0.012, 0, 0))), (0.012, 0.058, 0.066), rot_euler=ba_rot, bevel_w=0.003, segs=1, mat_idx=4)
    for ey in (-0.014, 0.014):
        add_smooth_sphere(bm, uv, ba_c + (ba_rm @ Vector((0.020, ey, 0.012))), (0.005, 0.006, 0.006), u_seg=5, v_seg=3, mat_idx=5)
    add_smooth_box(bm, uv, ba_c + (ba_rm @ Vector((0.020, 0, -0.008))), (0.005, 0.018, 0.005), rot_euler=ba_rot, bevel_w=0.001, segs=1, mat_idx=5)
    ob_limbs = ck.build_final_mesh_obj("Limbs_AloeDocteur", bm, [m_coat, m_skin, m_red, m_band, m_bpad, m_ep], col, shading_mode="smooth")

    # 4. Core_AloeDocteur : tête ronde aloe souriante + petit pansement sur joue droite (-Y)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    hz = 0.835
    add_smooth_sphere(bm, uv, (0, 0, hz), (0.188, 0.204, 0.180), u_seg=12, v_seg=8, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ey, ez, ex = sgn * 0.072, hz + 0.022, 0.168
        add_smooth_sphere(bm, uv, (ex, ey, ez), (0.028, 0.042, 0.044), u_seg=7, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (ex + 0.018, ey, ez), (0.016, 0.024, 0.026), rot_euler=(0.03, 0, sgn * 0.02), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_sphere(bm, uv, (ex + 0.030, ey + 0.008, ez + 0.010), (0.006, 0.009, 0.009), u_seg=5, v_seg=3, mat_idx=1)
        add_smooth_box(bm, uv, Vector((ex - 0.014, ey, ez + 0.056)), (0.042, 0.052, 0.014), rot_euler=(sgn * -0.18, 0, sgn * 0.14), bevel_w=0.004, segs=1, mat_idx=2)
        if sgn > 0:
            add_smooth_sphere(bm, uv, (0.156, sgn * 0.105, hz - 0.035), (0.014, 0.028, 0.020), u_seg=5, v_seg=3, mat_idx=5)
    add_smooth_sphere(bm, uv, (0.178, 0, hz - 0.046), (0.022, 0.048, 0.032), u_seg=6, v_seg=4, mat_idx=3)
    add_smooth_sphere(bm, uv, (0.186, 0, hz - 0.056), (0.018, 0.030, 0.013), rot_euler=(0, 0.18, 0), u_seg=6, v_seg=3, mat_idx=4)
    # Petit pansement sur joue droite (-Y) sans chevauchement avec joue rose
    add_smooth_box(bm, uv, Vector((0.158, -0.098, hz - 0.038)), (0.024, 0.072, 0.026), rot_euler=(0.42, 0, -0.45), bevel_w=0.005, segs=1, mat_idx=6)
    ob_core = ck.build_final_mesh_obj("Core_AloeDocteur", bm, [m_skin, m_ew, m_ep, m_mouth, m_tongue, m_cheek, m_band], col, shading_mode="smooth")

    # 5. Head_AloeDocteur : collerette 6 feuilles aloe derrière + collier stéthoscope symétrique
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_collar(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.155 + 0.028 * math.cos(ta)
        return Vector((r * 0.94 * math.cos(ang), r * 1.04 * math.sin(ang), 0.675 + 0.026 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 5, eval_collar, mat_idx=0)
    for sgn in (-1.0, 1.0):
        for li, (r_y, r_z, tip_y, tip_z) in enumerate(((0.14, 0.72, 0.30, 0.96), (0.16, 0.70, 0.34, 0.82), (0.13, 0.67, 0.24, 0.66))):
            xo = -0.055 - 0.002 * li + 0.001 * sgn
            p0 = Vector((xo, sgn * r_y, r_z + 0.001 * sgn))
            p1 = Vector((xo - 0.030, sgn * ((r_y + tip_y) * 0.52), (r_z + tip_z) * 0.52))
            p2 = Vector((xo - 0.010, sgn * tip_y, tip_z))
            add_smooth_loft(bm, uv, [(p0, 0.028, 0.042), (p1, 0.024, 0.038), (p2, 0.008, 0.010)], segs=6, mat_idx=0)
    # Stéthoscope propre symétrique autour du col
    st_pts = []
    for k in range(9):
        a = math.radians(-145 + k * (290 / 8.0))
        st_pts.append((Vector((0.165 * math.cos(a), 0.165 * math.sin(a), 0.660 - 0.045 * max(0.0, math.cos(a)))), 0.013, 0.013))
    add_smooth_loft(bm, uv, st_pts, segs=5, mat_idx=1)
    add_smooth_sphere(bm, uv, Vector((0.168, 0.0, 0.608)), (0.016, 0.026, 0.026), u_seg=6, v_seg=4, mat_idx=2)
    ob_head = ck.build_final_mesh_obj("Head_AloeDocteur", bm, [m_leaf, m_coat, m_metal], col, shading_mode="smooth")

    # 6. Hat_AloeDocteur : calotte d'infirmier blanche + croix rouge devant
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_ncap(u, v):
        ang = 2 * math.pi * u
        r = 0.168 + 0.024 * v
        return Vector((r * 0.92 * math.cos(ang), r * 1.06 * math.sin(ang), 0.975 + 0.145 * v))
    add_smooth_lathe(bm, uv, 12, 3, eval_ncap, mat_idx=0)
    add_smooth_sphere(bm, uv, Vector((0, 0, 1.125)), (0.145, 0.165, 0.045), u_seg=10, v_seg=4, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.168, 0, 1.055)), (0.026, 0.032, 0.095), bevel_w=0.003, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.168, 0, 1.055)), (0.026, 0.095, 0.032), bevel_w=0.003, segs=1, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Hat_AloeDocteur", bm, [m_coat, m_red], col, shading_mode="smooth")

    explode = {
        "Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.22)), "Limbs": Vector((0, 0, 0.25)),
        "Head": Vector((0, 0, 0.44)), "Core": Vector((0, 0, 0.62)), "Hat": Vector((0, 0, 0.84)),
    }
    return finalize_plant_v4("AloeDocteur", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (95, 227, 161))


# ==============================================================================
# PLANTE 2 : PIMENT TURBO (< 4 500 tris)
# ==============================================================================

def build_piment_turbo() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("PimentTurbo")
    m_red = ck.make_chiseled_skin_mat("Mat_PT_Red", [(0.05, "#A81212"), (0.50, "#E82520"), (0.95, "#FF5242")], rough=0.22, sss=0.10, ao_str=0.38)
    m_black = ck.make_pbr_solid("Mat_PT_Black", "#21262E", rough=0.32, coat=0.25, ao_str=0.34)
    m_white = ck.make_pbr_solid("Mat_PT_White", "#F4F7FA", rough=0.34, ao_str=0.24)
    m_yellow = ck.make_pbr_solid("Mat_PT_Yellow", "#FFD024", rough=0.24, coat=0.30, ao_str=0.20)
    m_chk = make_checker_mat("Mat_PT_Checker", "#1B2028", "#F4F7FA", scale=18.0, rough=0.30)
    m_green = ck.make_veined_foliage_mat("Mat_PT_Green", [(0.0, "#389628"), (0.5, "#5CE044"), (0.92, "#92FF70")], vein_hex="#B4FF96")
    m_chrome = ck.make_pbr_metal("Mat_PT_Chrome", "#CFD8E3", rough=0.14, metal=0.92, coat=0.35)
    m_eye_y = ck.make_pbr_solid("Mat_PT_EyeY", "#FFE655", rough=0.12, coat=0.65, ao_str=0.05)
    m_brow = ck.make_pbr_solid("Mat_PT_Brow", "#6E0C0C", rough=0.38, ao_str=0.24)
    m_teeth = ck.make_pbr_solid("Mat_PT_Teeth", "#FAF9F5", rough=0.14, coat=0.35, ao_str=0.10)

    # 1. Base_PimentTurbo : baskets damier à semelle jaune + ailerons blancs + jambes piment
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        yc, yaw = sgn * 0.115, math.radians(sgn * 12.0)
        rm = Euler((0, 0, yaw), "XYZ").to_matrix()
        orig = Vector((0.015, yc, 0.0))
        tf = lambda lx, ly, lz, _o=orig, _r=rm: _o + (_r @ Vector((lx, ly, lz)))
        add_smooth_box(bm, uv, tf(0.005, 0, 0.014), (0.168, 0.116, 0.028), rot_euler=(0, 0, yaw), bevel_w=0.009, segs=1, mat_idx=2)
        add_smooth_sphere(bm, uv, tf(0.074, 0, 0.014), (0.056, 0.056, 0.014), rot_euler=(0, 0, yaw), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_box(bm, uv, tf(-0.004, 0, 0.070), (0.148, 0.106, 0.092), rot_euler=(0, 0, yaw), bevel_w=0.020, segs=1, mat_idx=1)
        add_smooth_sphere(bm, uv, tf(0.068, 0, 0.060), (0.054, 0.054, 0.042), rot_euler=(0, 0, yaw), u_seg=6, v_seg=4, mat_idx=3)
        # Petit aileron blanc sur le côté extérieur
        add_smooth_box(bm, uv, tf(-0.025, sgn * 0.055, 0.088), (0.055, 0.018, 0.040), rot_euler=(sgn * 0.3, -0.35, yaw), bevel_w=0.004, segs=1, mat_idx=4)
        add_smooth_loft(bm, uv, [(Vector((0, yc, 0.110)), 0.042, 0.042), (Vector((0, yc * 0.78, 0.305)), 0.044, 0.044)], segs=6, mat_idx=0)
    ob_base = ck.build_final_mesh_obj("Base_PimentTurbo", bm, [m_red, m_black, m_yellow, m_chk, m_white], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem_PimentTurbo : veste pilote noire damier + queue de piment + 4 pots échappement chrome
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_chile(u, v):
        ang = 2 * math.pi * u
        r = 0.125 * (0.85 + 0.18 * math.sin(math.pi * v))
        return Vector((r * math.cos(ang), r * 1.04 * math.sin(ang), 0.268 + 0.400 * v))
    add_smooth_lathe(bm, uv, 10, 4, eval_chile, mat_idx=0)
    def eval_jkt(u, v):
        ang = 2 * math.pi * u
        ca, sa = math.cos(ang), math.sin(ang)
        r = 0.156 + 0.012 * math.sin(math.pi * v)
        return Vector((r * 0.94 * ca, r * 1.05 * sa, 0.320 + 0.310 * v))
    add_smooth_lathe(bm, uv, 10, 3, eval_jkt, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.140, 0, 0.475)), (0.022, 0.056, 0.275), bevel_w=0.004, segs=1, mat_idx=2)
    # Petite queue de piment recourbée à l'arrière
    tail = [(Vector((-0.105, -0.02, 0.315)), 0.046, 0.046), (Vector((-0.205, -0.05, 0.340)), 0.030, 0.030), (Vector((-0.260, -0.08, 0.385)), 0.010, 0.010)]
    add_smooth_loft(bm, uv, tail, segs=6, mat_idx=0)
    # Doubles pots échappement dorsaux chrome (2 x 2 sorties)
    for sgn in (-1.0, 1.0):
        for dz in (0.0, 0.052):
            ex_pts = [
                (Vector((-0.115, sgn * 0.068, 0.435 + dz)), 0.020, 0.020),
                (Vector((-0.185, sgn * 0.095, 0.495 + dz)), 0.022, 0.022),
                (Vector((-0.215, sgn * 0.105, 0.565 + dz)), 0.024, 0.024),
            ]
            add_smooth_loft(bm, uv, ex_pts, segs=6, mat_idx=3)
    ob_stem = ck.build_final_mesh_obj("Stem_PimentTurbo", bm, [m_red, m_black, m_chk, m_chrome], col, shading_mode="smooth")

    # 3. Limbs_PimentTurbo : bras rouges + gants jaunes + 2 drapeaux à damier compacts
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        sh = Vector((0, sgn * 0.165, 0.555))
        el = Vector((0.025, sgn * 0.245, 0.490))
        wr = Vector((0.075, sgn * 0.300, 0.505))
        add_smooth_loft(bm, uv, [(sh, 0.046, 0.046), (el, 0.042, 0.042), (wr, 0.036, 0.036)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, wr + Vector((0.015, sgn * 0.018, 0.0)), (0.046, 0.044, 0.048), u_seg=6, v_seg=4, mat_idx=1)
        # Mât court + drapeau damier épais compact
        p_bot = wr + Vector((0.018, sgn * 0.022, -0.055))
        p_top = wr + Vector((0.032, sgn * 0.052, 0.220))
        add_smooth_loft(bm, uv, [(p_bot, 0.012, 0.012), (p_top, 0.011, 0.011)], segs=5, mat_idx=2)
        fc = p_top + Vector((0.0, sgn * 0.078, -0.058))
        add_smooth_box(bm, uv, fc, (0.018, 0.155, 0.115), rot_euler=(sgn * 0.12, 0.08, sgn * -0.18), bevel_w=0.004, segs=1, mat_idx=3)
    ob_limbs = ck.build_final_mesh_obj("Limbs_PimentTurbo", bm, [m_red, m_yellow, m_black, m_chk], col, shading_mode="smooth")

    # 4. Core_PimentTurbo : tête piment expressive + yeux jaunes lumineux + grand sourire
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    hz = 0.835
    add_smooth_sphere(bm, uv, (0, 0, hz), (0.175, 0.182, 0.195), u_seg=12, v_seg=8, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ey, ez, ex = sgn * 0.068, hz + 0.025, 0.152
        add_smooth_sphere(bm, uv, (ex, ey, ez), (0.028, 0.044, 0.038), u_seg=6, v_seg=4, mat_idx=1)
        add_smooth_box(bm, uv, Vector((ex + 0.006, ey, ez + 0.046)), (0.024, 0.064, 0.018), rot_euler=(sgn * 0.34, 0, sgn * 0.16), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.160, 0, hz - 0.052)), (0.030, 0.125, 0.048), bevel_w=0.012, segs=1, mat_idx=3)
    ob_core = ck.build_final_mesh_obj("Core_PimentTurbo", bm, [m_red, m_eye_y, m_brow, m_teeth], col, shading_mode="smooth")

    # 5. Head_PimentTurbo : calice vert à 5 feuilles pointues autour du cou
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_calyx(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.145 + 0.025 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.675 + 0.024 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 5, eval_calyx, mat_idx=0)
    for fi in range(5):
        ang_z = math.radians(-125 + fi * (250 / 4.0))
        if abs(ang_z) < 0.68:
            ang_z = math.copysign(0.68, ang_z if ang_z != 0 else 1.0)
        ck.add_sculpted_veined_leaf(
            bm, uv, origin=Vector((0.02 * math.cos(ang_z), 0.12 * math.sin(ang_z), 0.672 + 0.003 * fi)),
            angle_z=ang_z, length=0.195, max_hw=0.068, peak_z=0.775, end_z=0.755,
            mat_idx=0, rings_n=3, curl_roll=0.12 * (1 if fi % 2 == 0 else -1), smooth_mode="smooth",
        )
    ob_head = ck.build_final_mesh_obj("Head_PimentTurbo", bm, [m_green], col, shading_mode="smooth")

    # 6. Hat_PimentTurbo : casque ouvert rouge/blanc + bande damier + queue de piment verte sommitale (100% fermé)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.045, 0, 0.955), (0.184, 0.194, 0.156), u_seg=12, v_seg=6, mat_idx=0)
    add_smooth_box(bm, uv, Vector((-0.028, 0, 1.032)), (0.310, 0.080, 0.185), bevel_w=0.026, segs=1, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_sphere(bm, uv, (-0.040, sgn * 0.175, 0.945), (0.156, 0.058, 0.138), u_seg=8, v_seg=5, mat_idx=2)
    # Tige de piment verte recourbée au sommet
    stem_top = [(Vector((-0.01, 0, 1.095)), 0.028, 0.028), (Vector((-0.02, 0, 1.185)), 0.022, 0.022), (Vector((-0.08, 0, 1.245)), 0.018, 0.018)]
    add_smooth_loft(bm, uv, stem_top, segs=6, mat_idx=3)
    ob_hat = ck.build_final_mesh_obj("Hat_PimentTurbo", bm, [m_red, m_chk, m_white, m_green], col, shading_mode="smooth")

    explode = {
        "Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.22)), "Limbs": Vector((0, 0, 0.25)),
        "Head": Vector((0, 0, 0.42)), "Core": Vector((0, 0, 0.60)), "Hat": Vector((0, 0, 0.84)),
    }
    return finalize_plant_v4("PimentTurbo", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (232, 37, 32))


# ==============================================================================
# PLANTE 3 : TRÈFLE STONKS (< 4 500 tris)
# ==============================================================================

def build_trefle_stonks() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("TrefleStonks")
    m_green = ck.make_chiseled_skin_mat("Mat_TS_Green", [(0.05, "#288B2E"), (0.50, "#4DC43E"), (0.95, "#84F26E")], rough=0.30, sss=0.14, ao_str=0.38)
    m_leaf = ck.make_veined_foliage_mat("Mat_TS_Leaf", [(0.00, "#2A8A30"), (0.50, "#4FC842"), (0.94, "#85ED68")], vein_hex="#AEFF8A")
    m_navy = ck.make_chiseled_skin_mat("Mat_TS_Navy", [(0.05, "#19253D"), (0.50, "#283B60"), (0.95, "#3E5888")], rough=0.38, ao_str=0.36)
    m_white = ck.make_pbr_solid("Mat_TS_White", "#F4F7FA", rough=0.32, ao_str=0.22)
    m_red = ck.make_pbr_solid("Mat_TS_Red", "#E82828", rough=0.26, coat=0.20, ao_str=0.18)
    m_gold = ck.make_pbr_metal("Mat_TS_Gold", "#F5BE38", rough=0.20, metal=0.90, coat=0.30)
    m_arrow = ck.make_pbr_solid("Mat_TS_Arrow", "#3AE85A", rough=0.20, coat=0.45, ao_str=0.10)
    m_ep = ck.make_pbr_solid("Mat_TS_EyeP", "#15261A", rough=0.06, coat=0.85, ao_str=0.06)
    m_brow = ck.make_pbr_solid("Mat_TS_Brow", "#1D5E22", rough=0.36, ao_str=0.20)

    # 1. Base_TrefleStonks : socle de 7 pièces d'or + chaussures de banquier à boucle dorée + jambes pantalon
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for ci, (cx, cy, cz) in enumerate([(0, 0, 0.015), (0.14, 0.09, 0.013), (-0.12, 0.13, 0.014), (0.13, -0.11, 0.016), (-0.13, -0.10, 0.017), (0.04, 0.17, 0.022), (-0.04, -0.17, 0.024)]):
        z_lo = 0.001 * ci
        add_smooth_loft(bm, uv, [(Vector((cx, cy, z_lo)), 0.078, 0.078), (Vector((cx, cy, cz + 0.014)), 0.078, 0.078)], segs=8, mat_idx=1)
    for sgn in (-1.0, 1.0):
        yc, yaw = sgn * 0.108, math.radians(sgn * 10.0)
        rm = Euler((0, 0, yaw), "XYZ").to_matrix()
        orig = Vector((0.015, yc, 0.014))
        tf = lambda lx, ly, lz, _o=orig, _r=rm: _o + (_r @ Vector((lx, ly, lz)))
        add_smooth_box(bm, uv, tf(0.005, 0, 0.042), (0.155, 0.096, 0.062), rot_euler=(0, 0, yaw), bevel_w=0.016, segs=1, mat_idx=0)
        add_smooth_sphere(bm, uv, tf(0.070, 0, 0.040), (0.052, 0.048, 0.032), rot_euler=(0, 0, yaw), u_seg=6, v_seg=4, mat_idx=0)
        add_smooth_box(bm, uv, tf(0.048, 0, 0.074), (0.028, 0.044, 0.012), rot_euler=(0, 0, yaw), bevel_w=0.003, segs=1, mat_idx=1)
        add_smooth_loft(bm, uv, [(Vector((0, yc, 0.070)), 0.048, 0.048), (Vector((0, yc * 0.80, 0.305)), 0.050, 0.050)], segs=6, mat_idx=0)
    ob_base = ck.build_final_mesh_obj("Base_TrefleStonks", bm, [m_navy, m_gold], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem_TrefleStonks : costume bleu marine + chemise blanche + cravate rouge + boutons or
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_suit(u, v):
        ang = 2 * math.pi * u
        r = 0.148 * (0.94 + 0.10 * math.sin(math.pi * v))
        return Vector((r * 0.90 * math.cos(ang), r * 1.06 * math.sin(ang), 0.275 + 0.390 * v))
    add_smooth_lathe(bm, uv, 10, 4, eval_suit, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.095, 0, 0.590)), (0.075, 0.105, 0.125), bevel_w=0.010, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0.138, 0, 0.555)), (0.020, 0.036, 0.120), bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0.124, 0.068, 0.575)), (0.014, 0.028, 0.022), bevel_w=0.003, segs=1, mat_idx=2)
    for bz in (0.435, 0.485):
        add_smooth_sphere(bm, uv, Vector((0.136, 0, bz)), (0.010, 0.012, 0.012), u_seg=5, v_seg=3, mat_idx=3)
    ob_stem = ck.build_final_mesh_obj("Stem_TrefleStonks", bm, [m_navy, m_white, m_red, m_gold], col, shading_mode="smooth")

    # 3. Limbs_TrefleStonks : mallette dorée main D (-Y), pouce levé main G (+Y)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    # Bras D (-Y) + mallette or
    r_sh, r_el, r_wr = Vector((0, -0.160, 0.560)), Vector((0.015, -0.240, 0.470)), Vector((0.035, -0.275, 0.370))
    add_smooth_loft(bm, uv, [(r_sh, 0.048, 0.048), (r_el, 0.045, 0.045), (r_wr, 0.040, 0.040)], segs=6, mat_idx=0)
    add_smooth_sphere(bm, uv, r_wr, (0.044, 0.044, 0.020), u_seg=6, v_seg=3, mat_idx=1)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.005, 0, -0.042)), (0.040, 0.038, 0.042), u_seg=6, v_seg=4, mat_idx=2)
    bc_c = r_wr + Vector((0.015, -0.015, -0.155))
    add_smooth_box(bm, uv, bc_c, (0.165, 0.068, 0.135), bevel_w=0.012, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, bc_c + Vector((0, 0, 0.088)), (0.065, 0.024, 0.042), bevel_w=0.005, segs=1, mat_idx=0)
    # Bras G (+Y) + pouce levé
    l_sh, l_el, l_wr = Vector((0, 0.160, 0.560)), Vector((0.020, 0.245, 0.485)), Vector((0.085, 0.290, 0.520))
    add_smooth_loft(bm, uv, [(l_sh, 0.048, 0.048), (l_el, 0.045, 0.045), (l_wr, 0.040, 0.040)], segs=6, mat_idx=0)
    add_smooth_sphere(bm, uv, l_wr, (0.044, 0.044, 0.020), u_seg=6, v_seg=3, mat_idx=1)
    add_smooth_sphere(bm, uv, l_wr + Vector((0.015, 0.015, 0.022)), (0.042, 0.042, 0.044), u_seg=6, v_seg=4, mat_idx=2)
    add_smooth_sphere(bm, uv, l_wr + Vector((0.018, 0.010, 0.082)), (0.020, 0.020, 0.044), u_seg=6, v_seg=4, mat_idx=2)
    ob_limbs = ck.build_final_mesh_obj("Limbs_TrefleStonks", bm, [m_navy, m_white, m_green, m_gold], col, shading_mode="smooth")

    # 4. Core_TrefleStonks : visage confiant + yeux reflets étoiles dorées + sourire malicieux
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    hz = 0.835
    add_smooth_sphere(bm, uv, (0, 0, hz), (0.180, 0.194, 0.172), u_seg=12, v_seg=8, mat_idx=0)
    for sgn in (-1.0, 1.0):
        ey, ez, ex = sgn * 0.068, hz + 0.022, 0.158
        add_smooth_sphere(bm, uv, (ex, ey, ez), (0.026, 0.040, 0.040), u_seg=6, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (ex + 0.016, ey, ez), (0.015, 0.024, 0.024), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_sphere(bm, uv, (ex + 0.028, ey, ez), (0.008, 0.012, 0.012), u_seg=5, v_seg=3, mat_idx=3)
        add_smooth_box(bm, uv, Vector((ex - 0.014, ey, ez + 0.052)), (0.040, 0.056, 0.014), rot_euler=(sgn * 0.25, 0, sgn * 0.18), bevel_w=0.004, segs=1, mat_idx=4)
    add_smooth_box(bm, uv, Vector((0.170, 0, hz - 0.048)), (0.020, 0.088, 0.012), rot_euler=(0, 0.08, 0), bevel_w=0.004, segs=1, mat_idx=4)
    ob_core = ck.build_final_mesh_obj("Core_TrefleStonks", bm, [m_green, m_white, m_ep, m_gold, m_brow], col, shading_mode="smooth")

    # 5. Head_TrefleStonks : 4 grandes feuilles de trèfle en cœur derrière la tête
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (-0.085, 0, 0.840), (0.052, 0.068, 0.068), u_seg=8, v_seg=5, mat_idx=0)
    for la in (45, 135, 225, 315):
        rad = math.radians(la)
        cy, cz = 0.220 * math.cos(rad), 0.840 + 0.210 * math.sin(rad)
        for sub_a in (-0.16, 0.16):
            ra = rad + sub_a
            ly, lz = 0.235 * math.cos(ra), 0.840 + 0.225 * math.sin(ra)
            add_smooth_sphere(bm, uv, (-0.095, ly, lz), (0.032, 0.105, 0.105), u_seg=7, v_seg=4, mat_idx=0)
        add_smooth_loft(bm, uv, [(Vector((-0.088, 0, 0.840)), 0.024, 0.024), (Vector((-0.095, cy * 0.8, 0.840 + (cz - 0.840) * 0.8)), 0.028, 0.028)], segs=5, mat_idx=1)
    ob_head = ck.build_final_mesh_obj("Head_TrefleStonks", bm, [m_leaf, m_gold], col, shading_mode="smooth")

    # 6. Hat_TrefleStonks : haut-de-forme incliné + ruban or + flèche verte montante + monocle doré
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    hrot = (math.radians(-8), math.radians(-10), 0)
    hrm = Euler(hrot, "XYZ").to_matrix()
    horig = Vector((-0.010, -0.020, 0.990))
    htf = lambda lx, ly, lz: horig + (hrm @ Vector((lx, ly, lz)))
    add_smooth_loft(bm, uv, [(htf(0, 0, 0.0), 0.195, 0.205), (htf(0, 0, 0.022), 0.195, 0.205)], segs=12, mat_idx=0)
    add_smooth_loft(bm, uv, [(htf(0, 0, 0.018), 0.138, 0.145), (htf(0, 0, 0.068), 0.142, 0.148)], segs=12, mat_idx=1)
    add_smooth_loft(bm, uv, [(htf(0, 0, 0.064), 0.138, 0.145), (htf(0, 0, 0.215), 0.155, 0.162)], segs=12, mat_idx=0)
    # Petite flèche verte Stonks sur le côté gauche (+Y) du chapeau
    add_smooth_box(bm, uv, htf(0.110, 0.095, 0.085), (0.024, 0.028, 0.075), rot_euler=hrot, bevel_w=0.004, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, htf(0.113, 0.095, 0.125), (0.026, 0.056, 0.036), rot_euler=(hrot[0] + 0.78, hrot[1], hrot[2]), bevel_w=0.004, segs=1, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Hat_TrefleStonks", bm, [m_navy, m_gold, m_arrow], col, shading_mode="smooth")

    explode = {
        "Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
        "Head": Vector((0, 0, 0.48)), "Core": Vector((0, 0, 0.70)), "Hat": Vector((0, 0, 1.00)),
    }
    return finalize_plant_v4("TrefleStonks", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (79, 200, 66))


# ==============================================================================
# PLANTE 4 : BAMBOU SNIPER (< 4 500 tris, canon compact <= ~3.2 st forward)
# ==============================================================================

def build_bambou_sniper() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("BambouSniper")
    m_jade = ck.make_chiseled_skin_mat("Mat_BS_Jade", [(0.05, "#2F8B42"), (0.50, "#48B85C"), (0.95, "#7CE284")], rough=0.28, sss=0.10, ao_str=0.38)
    m_wood = ck.make_chiseled_skin_mat("Mat_BS_Wood", [(0.05, "#B89858"), (0.50, "#DEC482"), (0.95, "#F5DFAA")], rough=0.38, ao_str=0.32)
    m_olive = ck.make_chiseled_skin_mat("Mat_BS_Olive", [(0.05, "#2B402D"), (0.50, "#3E5C42"), (0.95, "#5A7D5B")], rough=0.50, ao_str=0.40)
    m_dark = ck.make_pbr_solid("Mat_BS_Dark", "#252B28", rough=0.46, ao_str=0.36)
    m_cyan = ck.make_pbr_solid("Mat_BS_Cyan", "#44E8FF", rough=0.10, coat=0.80, ao_str=0.05)
    m_straw = make_stripe_wave_mat("Mat_BS_Straw", "#C8A662", "#EED694", dir_mode="X", scale=14.0, rough=0.48)
    m_ew = ck.make_pbr_solid("Mat_BS_EyeW", "#FAFCFF", rough=0.08, coat=0.50, ao_str=0.08)
    m_ep = ck.make_pbr_solid("Mat_BS_EyeP", "#142118", rough=0.05, coat=0.85, ao_str=0.05)

    # 1. Base_BambouSniper : 3 jambes bambou en trépied à 120° + bottines tactiques
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.245)), 0.082, 0.082), (Vector((0, 0, 0.305)), 0.084, 0.084)], segs=8, mat_idx=0)
    for li, deg in enumerate((-55.0, 55.0, 180.0)):
        rad = math.radians(deg)
        ca, sa = math.cos(rad), math.sin(rad)
        foot = Vector((0.155 * ca, 0.155 * sa, 0.0))
        add_smooth_box(bm, uv, foot + Vector((0.02 * ca, 0.02 * sa, 0.014)), (0.135, 0.092, 0.028), rot_euler=(0, 0, rad), bevel_w=0.008, segs=1, mat_idx=3)
        add_smooth_box(bm, uv, foot + Vector((0.01 * ca, 0.01 * sa, 0.068)), (0.125, 0.086, 0.086), rot_euler=(0, 0, rad), bevel_w=0.018, segs=1, mat_idx=2)
        add_smooth_loft(bm, uv, [(foot + Vector((0, 0, 0.095)), 0.036, 0.036), (Vector((0.035 * ca, 0.035 * sa, 0.275)), 0.038, 0.038)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, Vector((0.095 * ca, 0.095 * sa, 0.185)), (0.044, 0.044, 0.018), u_seg=6, v_seg=3, mat_idx=1)
    ob_base = ck.build_final_mesh_obj("Base_BambouSniper", bm, [m_jade, m_wood, m_olive, m_dark], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Stem_BambouSniper : tige de bambou + gilet tactique à poches + carquois dorsal
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.270)), 0.088, 0.088), (Vector((0, 0, 0.675)), 0.086, 0.086)], segs=10, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.340), (0.098, 0.098, 0.022), u_seg=8, v_seg=4, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0, 0, 0.495)), (0.205, 0.235, 0.225), bevel_w=0.022, segs=1, mat_idx=2)
    for py in (-0.068, 0.0, 0.068):
        add_smooth_box(bm, uv, Vector((0.105, py, 0.425)), (0.028, 0.052, 0.064), bevel_w=0.006, segs=1, mat_idx=2)
    # Carquois dorsal incliné + 2 fléchettes
    q_bot, q_top = Vector((-0.115, -0.045, 0.440)), Vector((-0.155, -0.115, 0.675))
    add_smooth_loft(bm, uv, [(q_bot, 0.042, 0.042), (q_top, 0.048, 0.048)], segs=6, mat_idx=1)
    for dy in (-0.015, 0.015):
        add_smooth_loft(bm, uv, [(q_top + Vector((0, dy, -0.02)), 0.010, 0.010), (q_top + Vector((-0.02, dy - 0.02, 0.08)), 0.018, 0.006)], segs=5, mat_idx=3)
    ob_stem = ck.build_final_mesh_obj("Stem_BambouSniper", bm, [m_jade, m_wood, m_olive, m_dark], col, shading_mode="smooth")

    # 3. Limbs_BambouSniper : bras fins bambou + fusil-sarbacane compact (~3.1 st max forward -> X <= 0.44 m)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    r_sh, r_el, r_wr = Vector((0, -0.125, 0.565)), Vector((0.04, -0.175, 0.475)), Vector((0.125, -0.115, 0.505))
    l_sh, l_el, l_wr = Vector((0, 0.125, 0.565)), Vector((0.06, 0.185, 0.475)), Vector((0.235, 0.045, 0.515))
    for pts in ([r_sh, r_el, r_wr], [l_sh, l_el, l_wr]):
        add_smooth_loft(bm, uv, [(pts[0], 0.032, 0.032), (pts[1], 0.028, 0.028), (pts[2], 0.026, 0.026)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, pts[2], (0.034, 0.034, 0.034), u_seg=6, v_seg=3, mat_idx=0)
    # Fusil-sarbacane bambou compact (X = 0.02 .. 0.43 m => < 3.1 st total!)
    gx = Vector((0.185, -0.025, 0.525))
    add_smooth_box(bm, uv, gx + Vector((-0.115, 0, -0.015)), (0.125, 0.032, 0.068), bevel_w=0.006, segs=1, mat_idx=1)
    add_smooth_loft(bm, uv, [(gx + Vector((-0.055, 0, 0.012)), 0.024, 0.024), (gx + Vector((0.245, 0, 0.012)), 0.022, 0.022)], segs=8, mat_idx=1)
    add_smooth_loft(bm, uv, [(gx + Vector((-0.010, 0, 0.054)), 0.024, 0.024), (gx + Vector((0.120, 0, 0.054)), 0.024, 0.024)], segs=8, mat_idx=2)
    add_smooth_sphere(bm, uv, gx + Vector((0.122, 0, 0.054)), (0.012, 0.022, 0.022), u_seg=6, v_seg=3, mat_idx=3)
    ob_limbs = ck.build_final_mesh_obj("Limbs_BambouSniper", bm, [m_jade, m_wood, m_olive, m_cyan], col, shading_mode="smooth")

    # 4. Core_BambouSniper : tronçon tête bambou + œil D qui vise + œil G ouvert + brin d'herbe
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.700)), 0.112, 0.112), (Vector((0, 0, 0.995)), 0.116, 0.116)], segs=12, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.820), (0.122, 0.122, 0.020), u_seg=8, v_seg=3, mat_idx=1)
    # Œil droit (-Y) fermé en visée
    add_smooth_box(bm, uv, Vector((0.110, -0.048, 0.885)), (0.022, 0.048, 0.012), bevel_w=0.003, segs=1, mat_idx=3)
    # Œil gauche (+Y) grand ouvert
    add_smooth_sphere(bm, uv, (0.104, 0.048, 0.885), (0.024, 0.032, 0.032), u_seg=6, v_seg=4, mat_idx=2)
    add_smooth_sphere(bm, uv, (0.120, 0.048, 0.885), (0.012, 0.016, 0.016), u_seg=5, v_seg=3, mat_idx=3)
    # Sourcils + brin d'herbe dans le sourire
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.112, sgn * 0.048, 0.928)), (0.022, 0.046, 0.013), rot_euler=(sgn * 0.20, 0, 0), bevel_w=0.003, segs=1, mat_idx=3)
    add_smooth_loft(bm, uv, [(Vector((0.108, 0.025, 0.785)), 0.007, 0.007), (Vector((0.165, 0.085, 0.768)), 0.005, 0.005)], segs=5, mat_idx=0)
    ob_core = ck.build_final_mesh_obj("Core_BambouSniper", bm, [m_jade, m_wood, m_ew, m_ep], col, shading_mode="smooth")

    # 5. Head_BambouSniper : écharpe camo + cape de feuilles aux épaules
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_cowl(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.132 + 0.032 * math.cos(ta)
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.678 + 0.028 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 5, eval_cowl, mat_idx=0)
    for fi in range(5):
        ang_z = math.radians(-135 + fi * (270 / 4.0))
        if abs(ang_z) < 0.70:
            ang_z = math.copysign(0.70, ang_z if ang_z != 0 else 1.0)
        ck.add_sculpted_veined_leaf(
            bm, uv, origin=Vector((0.02 * math.cos(ang_z), 0.115 * math.sin(ang_z), 0.665 + 0.003 * fi)),
            angle_z=ang_z, length=0.165, max_hw=0.052, peak_z=0.655, end_z=0.605,
            mat_idx=1, rings_n=2, curl_roll=0.10, smooth_mode="smooth",
        )
    ob_head = ck.build_final_mesh_obj("Head_BambouSniper", bm, [m_olive, m_jade], col, shading_mode="smooth")

    # 6. Hat_BambouSniper : grand chapeau conique en paille tressée + viseur optique cyan rabattu
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_cone_hat(u, v):
        ang = 2 * math.pi * u
        r = 0.315 * (1.0 - 0.90 * v)
        z = 0.945 + 0.215 * v
        return Vector((r * math.cos(ang), r * math.sin(ang), z))
    add_smooth_lathe(bm, uv, 14, 4, eval_cone_hat, mat_idx=0)
    # Viseur optique rabattu sur le bord avant gauche (+Y)
    add_smooth_box(bm, uv, Vector((0.205, 0.115, 0.960)), (0.048, 0.032, 0.064), bevel_w=0.006, segs=1, mat_idx=1)
    add_smooth_loft(bm, uv, [(Vector((0.185, 0.115, 0.910)), 0.036, 0.036), (Vector((0.245, 0.115, 0.910)), 0.036, 0.036)], segs=8, mat_idx=1)
    add_smooth_sphere(bm, uv, (0.247, 0.115, 0.910), (0.012, 0.030, 0.030), u_seg=6, v_seg=4, mat_idx=2)
    ob_hat = ck.build_final_mesh_obj("Hat_BambouSniper", bm, [m_straw, m_dark, m_cyan], col, shading_mode="smooth")

    explode = {
        "Base": Vector((0, 0, 0)), "Stem": Vector((0, 0, 0.24)), "Limbs": Vector((0, 0, 0.28)),
        "Head": Vector((0, 0, 0.46)), "Core": Vector((0, 0, 0.68)), "Hat": Vector((0, 0, 1.00)),
    }
    sockets = {
        "Limbs": {"Attach_Center": [0, 1.8, 0], "Muzzle_R": [1.55, 1.88, 0]},
        "Core": {"Attach_Bottom": [0, 3.0, 0], "Muzzle": [0.75, 2.85, 0], "Muzzle_Core": [0.75, 2.85, 0]},
    }
    return finalize_plant_v4("BambouSniper", [ob_base, ob_stem, ob_limbs, ob_core, ob_head, ob_hat], explode, (72, 184, 92), cam_dist_mult=3.35, sockets_studs=sockets)


# ==============================================================================
# ZOMBIE 1 : ZOMBIE CATAPULTE (17 os + 5 sous-meshes + Equip_PizzaCatapult)
# ==============================================================================

def _finalize_zombie(species: str, rig_cfg: dict, arm_obj, parts: dict, equip_ob, equip_bone: str, accent_rgb: tuple) -> dict:
    scene = bpy.context.scene
    out_dir = LOT1_DIR / species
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

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    ck.setup_world_sky(scene, strength=0.52)

    gr_blend = out_dir / f"{species}_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gr_blend))

    glb_path = out_dir / f"{species}_GameReady_Rigged.glb"
    glb_bytes = bez.export_skeletal_glb(arm_obj, all_meshes, glb_path)

    portrait_path = out_dir / f"Portrait_{species}.png"
    pilot.render_portrait_512(all_meshes, portrait_path, target_offset_z=0.0, cam_dist_mult=3.15)
    previews = render_lot1_previews(
        species, "Zombie", all_meshes,
        {"Mesh_Legs": Vector((0, 0, 0)), "Mesh_Torso": Vector((0, 0, 0.25)), "Mesh_Arms": Vector((0, 0, 0.25)),
         equip_ob.name: Vector((-0.32, 0, 0.42)), "Mesh_Head": Vector((0, 0, 0.56)), "Mesh_Hat": Vector((0, 0, 0.90))},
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


def build_zombie_catapulte() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieCatapulte")
    mats = zk.build_fusion_a_materials("ZC", skin_tone="olive")
    mats["red"] = ck.make_chiseled_skin_mat("Mat_ZC_Red", [(0.05, "#B21E22"), (0.50, "#E83636"), (0.95, "#FF5E5E")], rough=0.34, ao_str=0.36)
    mats["polo"] = make_stripe_wave_mat("Mat_ZC_Polo", "#E83636", "#F8FAFC", dir_mode="Z", scale=14.0, rough=0.40)
    mats["apron"] = ck.make_pbr_solid("Mat_ZC_Apron", "#F4F6F8", rough=0.48, ao_str=0.30)
    mats["jeans"] = ck.make_chiseled_skin_mat("Mat_ZC_Jeans", [(0.05, "#23456E"), (0.50, "#38689E"), (0.95, "#5A8EC4")], rough=0.48, ao_str=0.40)
    mats["kraft"] = ck.make_pbr_solid("Mat_ZC_Kraft", "#D9A76A", rough=0.58, ao_str=0.36)
    mats["cheese"] = ck.make_pbr_solid("Mat_ZC_Cheese", "#FFD33D", rough=0.22, coat=0.35, ao_str=0.18)
    mats["steel"] = ck.make_pbr_metal("Mat_ZC_Steel", "#9AA5B2", rough=0.26, metal=0.82, coat=0.22)
    mats["harness"] = ck.make_pbr_solid("Mat_ZC_Harness", "#313842", rough=0.50, ao_str=0.36)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(5), math.radians(3), math.radians(-2))
    hrm = Euler(htilt, "XYZ").to_matrix()

    # 1. Mesh_Head : crâne olive + œil droit plissé en visée + moustache sauce tomate épaisse
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.005, 0, 0.80)), 0.060, 0.058), (Vector((0.015, 0, 0.90)), 0.056, 0.054)], segs=6, mat_idx=0)
    zk.add_rounded_block_head(bm, uv, head_c, rx=0.165, ry=0.174, rz=0.176, tilt_euler=htilt, mat_idx=0)
    zk.add_zombie_face_features(
        bm, uv, head_c, head_rx=0.165, tilt_euler=htilt, eye_scale_l=1.20, eye_scale_r=0.92,
        squint_l=False, squint_r=True, tongue_out=False,
        mat_idx_map={"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7},
    )
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, head_c + (hrm @ Vector((0.168, sgn * 0.038, -0.028))), (0.028, 0.072, 0.024), rot_euler=(sgn * -0.25, 0, sgn * 0.12), bevel_w=0.008, segs=1, mat_idx=8)
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, [mats["skin"], mats["skin_dark"], mats["eye_white"], mats["eye_pupil"], mats["eye_glint"], mats["mouth_dark"], mats["teeth"], mats["tongue"], mats["red"]], root_col, shading_mode="smooth")

    # 2. Mesh_Hat : casquette rouge livreur pizzeria
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    cap_c = head_c + Vector((-0.008, 0, 0.145))
    add_smooth_sphere(bm, uv, cap_c, (0.172, 0.176, 0.105), u_seg=10, v_seg=5, mat_idx=0)
    add_smooth_box(bm, uv, cap_c + Vector((0.145, 0, -0.025)), (0.135, 0.168, 0.020), rot_euler=(0, -0.18, 0), bevel_w=0.008, segs=1, mat_idx=0)
    add_smooth_sphere(bm, uv, cap_c + Vector((0, 0, 0.108)), (0.020, 0.020, 0.014), u_seg=6, v_seg=3, mat_idx=0)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["red"]], root_col, shading_mode="smooth")

    # 3. Mesh_Torso : polo rayé rouge/blanc + tablier blanc avec tache tomate + bassin jean
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((0, 0, 0.445)), (0.174, 0.244, 0.105), bevel_w=0.018, segs=1, mat_idx=2)
    add_smooth_box(bm, uv, Vector((0, 0, 0.625)), (0.204, 0.292, 0.352), bevel_w=0.024, segs=1, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0.020, 0, 0.790)), (0.155, 0.175, 0.042), bevel_w=0.008, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, Vector((0.106, 0, 0.460)), (0.024, 0.228, 0.155), bevel_w=0.008, segs=1, mat_idx=1)
    add_smooth_sphere(bm, uv, Vector((0.118, -0.042, 0.462)), (0.008, 0.022, 0.024), u_seg=5, v_seg=3, mat_idx=3)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.098, sgn * 0.088, 0.665)), (0.018, 0.028, 0.255), bevel_w=0.004, segs=1, mat_idx=4)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["polo"], mats["apron"], mats["jeans"], mats["red"], mats["harness"]], root_col, shading_mode="smooth")

    # 4. Mesh_Arms : bras olive + gants de four rouges matelassés + part pizza (G) + levier (D)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    l_sh, l_el, l_wr = Vector((0.006, 0.165, 0.755)), Vector((0.045, 0.225, 0.610)), Vector((0.135, 0.215, 0.640))
    add_smooth_sphere(bm, uv, l_sh, (0.056, 0.052, 0.054), u_seg=6, v_seg=4, mat_idx=1)
    add_smooth_loft(bm, uv, [(l_sh, 0.052, 0.052), (l_sh.lerp(l_el, 0.62), 0.048, 0.048)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(l_sh.lerp(l_el, 0.55), 0.036, 0.036), (l_el, 0.035, 0.035), (l_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    add_smooth_sphere(bm, uv, l_wr + Vector((0.025, 0, 0.015)), (0.056, 0.048, 0.068), u_seg=6, v_seg=4, mat_idx=2)
    # Part de pizza épaisse main G (+Y)
    pz_c = l_wr + Vector((0.055, -0.025, 0.068))
    add_smooth_box(bm, uv, pz_c, (0.145, 0.105, 0.024), rot_euler=(0.15, -0.25, 0.35), bevel_w=0.006, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, pz_c + Vector((0.005, 0, 0.012)), (0.125, 0.088, 0.014), rot_euler=(0.15, -0.25, 0.35), bevel_w=0.004, segs=1, mat_idx=4)
    # Bras D (-Y) + gant de four + poignée levier
    r_sh, r_el, r_wr = Vector((0.006, -0.165, 0.755)), Vector((0.025, -0.220, 0.600)), Vector((0.075, -0.235, 0.475))
    add_smooth_sphere(bm, uv, r_sh, (0.056, 0.052, 0.054), u_seg=6, v_seg=4, mat_idx=1)
    add_smooth_loft(bm, uv, [(r_sh, 0.052, 0.052), (r_sh.lerp(r_el, 0.62), 0.048, 0.048)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(r_sh.lerp(r_el, 0.55), 0.036, 0.036), (r_el, 0.035, 0.035), (r_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.012, -0.005, -0.015)), (0.056, 0.048, 0.068), u_seg=6, v_seg=4, mat_idx=2)
    add_smooth_loft(bm, uv, [(r_wr + Vector((-0.07, 0, 0.02)), 0.018, 0.018), (r_wr + Vector((0.09, 0, -0.04)), 0.018, 0.018)], segs=6, mat_idx=5)
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, [mats["polo"], mats["skin"], mats["red"], mats["kraft"], mats["cheese"], mats["steel"]], root_col, shading_mode="smooth")

    # 5. Mesh_Legs : jean bleu + baskets rouge/blanc
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for side in (1.0, -1.0):
        hy = side * 0.095
        add_smooth_loft(bm, uv, [(Vector((0, hy, 0.43)), 0.072, 0.070), (Vector((0.01, hy, 0.26)), 0.064, 0.062), (Vector((0.004, hy, 0.11)), 0.058, 0.058)], segs=6, mat_idx=0)
        zk.add_zombie_sneaker(bm, uv, side_sign=side, y_center=hy, x_center=0.032, yaw_deg=10.0, mat_upper=1, mat_midsole=2, mat_accent=2, mat_lace=2, mat_outsole=2, scale=0.96)
    ob_legs = ck.build_final_mesh_obj("Mesh_Legs", bm, [mats["jeans"], mats["red"], mats["apron"]], root_col, shading_mode="smooth")

    # 6. Equip_PizzaCatapult (sur Chest) : caisse rouge + bras-cuillère + boîte pizza entrouverte
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((-0.205, 0, 0.675)), (0.205, 0.275, 0.285), bevel_w=0.020, segs=1, mat_idx=0)
    add_smooth_box(bm, uv, Vector((-0.205, 0, 0.818)), (0.220, 0.288, 0.042), bevel_w=0.010, segs=1, mat_idx=0)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((-0.095, sgn * 0.088, 0.770)), (0.145, 0.028, 0.022), bevel_w=0.004, segs=1, mat_idx=1)
    # Bras-cuillère métallique + cuillère
    add_smooth_loft(bm, uv, [(Vector((-0.185, 0, 0.835)), 0.026, 0.026), (Vector((-0.245, 0, 1.065)), 0.024, 0.024)], segs=6, mat_idx=2)
    add_smooth_sphere(bm, uv, Vector((-0.255, 0, 1.095)), (0.125, 0.125, 0.036), u_seg=10, v_seg=4, mat_idx=2)
    # Boîte pizza kraft entrouverte + pizza fromage
    add_smooth_box(bm, uv, Vector((-0.245, 0, 1.145)), (0.245, 0.245, 0.036), bevel_w=0.006, segs=1, mat_idx=3)
    add_smooth_sphere(bm, uv, Vector((-0.240, 0, 1.168)), (0.105, 0.105, 0.014), u_seg=8, v_seg=3, mat_idx=4)
    add_smooth_box(bm, uv, Vector((-0.315, 0, 1.198)), (0.225, 0.245, 0.022), rot_euler=(0, 0.42, 0), bevel_w=0.005, segs=1, mat_idx=3)
    ob_eq = ck.build_final_mesh_obj("Equip_PizzaCatapult", bm, [mats["red"], mats["harness"], mats["steel"], mats["kraft"], mats["cheese"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieCatapulte", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    ob_eq.vertex_groups.clear()
    vg = ob_eq.vertex_groups.new(name="Chest")
    vg.add([v.index for v in ob_eq.data.vertices], 1.0, "REPLACE")
    ob_eq.parent = arm_obj
    mod = ob_eq.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    return _finalize_zombie("ZombieCatapulte", pilot.INFIRMIER_RIG_CFG, arm_obj, parts, ob_eq, "Chest", (232, 54, 54))


# ==============================================================================
# ZOMBIE 2 : ZOMBIE PARKOUR (17 os + 5 sous-meshes + Equip_VaultPole sur LowerArm.R)
# ==============================================================================

def build_zombie_parkour() -> dict:
    ck.reset_scene_clean()
    root_col = ck.ensure_col("ZombieParkour")
    mats = zk.build_fusion_a_materials("ZP", skin_tone="olive")
    mats["skin"] = ck.make_chiseled_skin_mat("Mat_ZP_Skin", [(0.05, "#4E8268"), (0.50, "#7DB896"), (0.95, "#A8DBC0")], rough=0.38, sss=0.06, ao_str=0.40)
    mats["tank"] = make_stripe_wave_mat("Mat_ZP_Tank", "#FFE42E", "#222834", dir_mode="DIAGONAL", scale=6.5, rough=0.36)
    mats["black"] = ck.make_pbr_solid("Mat_ZP_Black", "#222834", rough=0.42, ao_str=0.36)
    mats["blue"] = ck.make_pbr_solid("Mat_ZP_Blue", "#2EA8FF", rough=0.26, coat=0.28, ao_str=0.22)
    mats["neon_y"] = ck.make_pbr_solid("Mat_ZP_Yellow", "#FFE42E", rough=0.24, coat=0.30, ao_str=0.18)
    mats["hair"] = ck.make_pbr_solid("Mat_ZP_Hair", "#2B323C", rough=0.44, ao_str=0.38)
    mats["pole"] = make_stripe_wave_mat("Mat_ZP_Pole", "#FFE42E", "#1F242D", dir_mode="DIAGONAL", scale=9.0, rough=0.28)

    head_c = Vector((0.020, 0.0, 1.045))
    htilt = (math.radians(4), math.radians(2), math.radians(-2))

    # 1. Mesh_Head
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.005, 0, 0.80)), 0.058, 0.056), (Vector((0.015, 0, 0.90)), 0.054, 0.052)], segs=6, mat_idx=0)
    zk.add_rounded_block_head(bm, uv, head_c, rx=0.164, ry=0.172, rz=0.174, tilt_euler=htilt, mat_idx=0)
    zk.add_zombie_face_features(
        bm, uv, head_c, head_rx=0.164, tilt_euler=htilt, eye_scale_l=1.10, eye_scale_r=1.08,
        squint_l=False, squint_r=False, tongue_out=False,
        mat_idx_map={"skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3, "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7},
    )
    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, [mats["skin"], mats["skin_dark"], mats["eye_white"], mats["eye_pupil"], mats["eye_glint"], mats["mouth_dark"], mats["teeth"], mats["tongue"]], root_col, shading_mode="smooth")

    # 2. Mesh_Hat : bandeau noir/bleu électrique + touffe de cheveux hérissés gris-noir
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_band(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.170 + 0.018 * math.cos(ta)
        return Vector((head_c.x + r * 0.95 * math.cos(ang), r * 1.04 * math.sin(ang), head_c.z + 0.115 + 0.028 * math.sin(ta)))
    add_closed_torus(bm, uv, 14, 6, eval_band, mat_idx=0)
    add_smooth_sphere(bm, uv, head_c + Vector((0, 0, 0.170)), (0.145, 0.150, 0.055), u_seg=12, v_seg=5, mat_idx=1)
    for si, (sy, sz, rot_y) in enumerate(((0, 0.25, -0.35), (-0.07, 0.23, -0.25), (0.07, 0.23, -0.25), (-0.11, 0.19, -0.2), (0.11, 0.19, -0.2))):
        add_smooth_loft(bm, uv, [(head_c + Vector((0.02, sy, 0.155)), 0.048, 0.048), (head_c + Vector((-0.11, sy * 1.15, sz)), 0.014, 0.018)], segs=7, mat_idx=1)
    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, [mats["blue"], mats["hair"]], root_col, shading_mode="smooth")

    # 3. Mesh_Torso : débardeur jaune fluo à bandes diagonales noires + short noir liseré jaune (0 z-fighting!)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_box(bm, uv, Vector((0, 0, 0.445)), (0.174, 0.244, 0.105), bevel_w=0.018, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, Vector((0, 0, 0.630)), (0.196, 0.278, 0.345), bevel_w=0.024, segs=1, mat_idx=0)
    add_smooth_box(bm, uv, Vector((0, 0, 0.492)), (0.208, 0.290, 0.022), bevel_w=0.005, segs=1, mat_idx=2)
    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, [mats["tank"], mats["black"], mats["neon_y"]], root_col, shading_mode="smooth")

    # 4. Mesh_Arms : bras sportifs vert menthe + bracelets bleu électrique + mitaines noires
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for side, l_pts in ((1.0, [Vector((0.006, 0.160, 0.750)), Vector((0.06, 0.215, 0.615)), Vector((0.155, 0.190, 0.565))]),
                        (-1.0, [Vector((0.006, -0.160, 0.750)), Vector((0.02, -0.220, 0.600)), Vector((0.085, -0.190, 0.475))])):
        add_smooth_sphere(bm, uv, l_pts[0], (0.048, 0.046, 0.048), u_seg=8, v_seg=5, mat_idx=0)
        add_smooth_loft(bm, uv, [(l_pts[0], 0.038, 0.038), (l_pts[1], 0.035, 0.035), (l_pts[2], 0.032, 0.032)], segs=8, mat_idx=0)
        add_smooth_sphere(bm, uv, l_pts[2].lerp(l_pts[1], 0.25), (0.040, 0.040, 0.022), u_seg=8, v_seg=4, mat_idx=1)
        zk.add_stylized_vinyl_hand(bm, uv, l_pts[2], side_sign=side, scale=0.86, mat_idx=2)
    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, [mats["skin"], mats["blue"], mats["black"]], root_col, shading_mode="smooth")

    # 5. Mesh_Legs : jambes athlétiques + genouillères bleu électrique + baskets noir/jaune
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for side in (1.0, -1.0):
        hy = side * 0.095
        add_smooth_loft(bm, uv, [(Vector((0, hy, 0.43)), 0.068, 0.068), (Vector((0.008, hy, 0.26)), 0.056, 0.056), (Vector((0.004, hy, 0.11)), 0.050, 0.050)], segs=8, mat_idx=0)
        add_smooth_box(bm, uv, Vector((0.054, hy, 0.258)), (0.036, 0.072, 0.074), bevel_w=0.012, segs=1, mat_idx=1)
        zk.add_zombie_sneaker(bm, uv, side_sign=side, y_center=hy, x_center=0.032, yaw_deg=10.0, mat_upper=2, mat_midsole=3, mat_accent=3, mat_lace=3, mat_outsole=3, scale=0.96)
    ob_legs = ck.build_final_mesh_obj("Mesh_Legs", bm, [mats["skin"], mats["blue"], mats["black"], mats["neon_y"]], root_col, shading_mode="smooth")

    # 6. Equip_VaultPole (lié 100% à LowerArm.R) : perche diagonale jaune/noir + embout caoutchouc bleu
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    p_bot = Vector((0.045, -0.355, 0.280))
    p_top = Vector((0.205, 0.385, 0.860))
    add_smooth_loft(bm, uv, [(p_bot, 0.024, 0.024), (p_top, 0.024, 0.024)], segs=10, mat_idx=0)
    add_smooth_loft(bm, uv, [(p_bot - Vector((0.015, 0.055, 0.045)), 0.034, 0.034), (p_bot + Vector((0.008, 0.032, 0.025)), 0.030, 0.030)], segs=10, mat_idx=1)
    ob_pole = ck.build_final_mesh_obj("Equip_VaultPole", bm, [mats["pole"], mats["blue"]], root_col, shading_mode="smooth")

    arm_obj = zk.build_zombie_armature("Rig_ZombieParkour", root_col, **pilot.INFIRMIER_RIG_CFG)
    parts = {"Mesh_Head": ob_head, "Mesh_Hat": ob_hat, "Mesh_Torso": ob_torso, "Mesh_Arms": ob_arms, "Mesh_Legs": ob_legs}
    zk.bind_zombie_meshes(arm_obj, parts, pilot.INFIRMIER_RIG_CFG)
    ob_pole.vertex_groups.clear()
    vg = ob_pole.vertex_groups.new(name="LowerArm.R")
    vg.add([v.index for v in ob_pole.data.vertices], 1.0, "REPLACE")
    ob_pole.parent = arm_obj
    mod = ob_pole.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    return _finalize_zombie("ZombieParkour", pilot.INFIRMIER_RIG_CFG, arm_obj, parts, ob_pole, "LowerArm.R", (255, 228, 46))


# ==============================================================================
# HERBE 1 & 2 : PITIÉ-POUSSE (~2.2 st) & RONFL'HERBE (~2.0 st) (< 2 400 tris)
# ==============================================================================

def _finalize_herb(species: str, all_parts: list, explode_offsets: dict, accent_rgb: tuple, cam_dist_mult: float = 3.55) -> dict:
    scene = bpy.context.scene
    out_dir = LOT1_DIR / species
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

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    ck.setup_world_sky(scene, strength=0.52)

    gameready_blend = out_dir / f"{species}_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gameready_blend))
    glb_path = out_dir / f"{species}_GameReady.glb"
    glb_bytes = bev4.export_glb_selection(all_parts, glb_path)

    portrait_path = out_dir / f"Portrait_{species}.png"
    pilot.render_portrait_512(all_parts, portrait_path, target_offset_z=0.0, cam_dist_mult=cam_dist_mult)
    previews = render_lot1_previews(species, "Herbe", all_parts, explode_offsets, PREVIEW_DIR, accent_rgb)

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


def build_pitie_pousse() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("PitiePousse")
    m_mint = ck.make_chiseled_skin_mat("Mat_PP_Mint", [(0.05, "#42BA72"), (0.50, "#6DE69C"), (0.95, "#A6FCD0")], rough=0.28, sss=0.14, ao_str=0.38)
    m_leaf = ck.make_veined_foliage_mat("Mat_PP_Leaf", [(0.0, "#3CA662"), (0.5, "#68DC8E"), (0.92, "#9EF7BA")], vein_hex="#BEFFD6")
    m_mound = ck.make_chiseled_skin_mat("Mat_PP_Mound", [(0.05, "#543822"), (0.50, "#755236"), (0.95, "#986B49")], rough=0.60, ao_str=0.44)
    m_tear = ck.make_pbr_solid("Mat_PP_Tear", "#6BE0FF", rough=0.12, coat=0.75, ao_str=0.06)
    m_ew = ck.make_pbr_solid("Mat_PP_EyeW", "#FAFCFF", rough=0.06, coat=0.60, ao_str=0.06)
    m_ep = ck.make_pbr_solid("Mat_PP_EyeP", "#0F161E", rough=0.04, coat=1.0, ao_str=0.04)
    m_brow = ck.make_pbr_solid("Mat_PP_Brow", "#2B6E44", rough=0.36, ao_str=0.20)
    m_cheek = ck.make_pbr_solid("Mat_PP_Cheek", "#FF9EBA", rough=0.42, ao_str=0.16)

    # 1. Roots_Mound (~0.00..0.09)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_pmound(u, v):
        ang = 2 * math.pi * u
        r = 0.220 * (1.0 + 0.08 * math.cos(4.0 * ang)) * math.sin(math.pi * 0.5 * (1.0 - v * 0.65))
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.0 + 0.084 * v))
    add_smooth_lathe(bm, uv, 10, 3, eval_pmound, mat_idx=0)
    for ri in range(4):
        ang = math.radians(ri * 90.0 + 45.0)
        ca, sa = math.cos(ang), math.sin(ang)
        add_smooth_loft(bm, uv, [(Vector((0.09 * ca, 0.09 * sa, 0.075)), 0.038, 0.032), (Vector((0.245 * ca, 0.245 * sa, 0.016)), 0.016, 0.014)], segs=5, mat_idx=0)
    ob_roots = ck.build_final_mesh_obj("Roots_Mound", bm, [m_mound], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Body_Core : petit ventre + grosse tête ronde + grands yeux chiot larmoyants
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0, 0, 0.145), (0.125, 0.128, 0.095), u_seg=12, v_seg=6, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0, 0.315), (0.168, 0.180, 0.155), u_seg=16, v_seg=9, mat_idx=0)
    for side in (-1.0, 1.0):
        ec = Vector((0.142, side * 0.068, 0.318))
        add_smooth_sphere(bm, uv, ec, (0.044, 0.056, 0.058), rot_euler=(0.0, 0.0, side * 0.02), u_seg=11, v_seg=5, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.015, side * 0.002, 0.005)), (0.034, 0.044, 0.046), rot_euler=(0.03, 0.02, side * -0.03), u_seg=9, v_seg=5, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.038, 0.012, 0.020)), (0.012, 0.015, 0.015), u_seg=6, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec + Vector((0.016, side * 0.003, -0.043)), (0.024, 0.044, 0.014), rot_euler=(0.04, -0.03, 0.0), u_seg=7, v_seg=4, mat_idx=3)
        add_smooth_box(bm, uv, ec + Vector((-0.016, side * 0.004, 0.066)), (0.032, 0.058, 0.014), rot_euler=(side * 0.34, 0.12, side * 0.22), bevel_w=0.004, segs=1, mat_idx=4)
        add_smooth_sphere(bm, uv, (0.132, side * 0.118, 0.268), (0.020, 0.032, 0.022), u_seg=6, v_seg=4, mat_idx=5)
    add_smooth_sphere(bm, uv, (0.154, 0, 0.258), (0.018, 0.024, 0.010), rot_euler=(0, 0.12, 0), u_seg=7, v_seg=4, mat_idx=4)
    ob_body = ck.build_final_mesh_obj("Body_Core", bm, [m_mint, m_ew, m_ep, m_tear, m_brow, m_cheek], col, shading_mode="smooth")

    # 3. Arms_Pray : petits bras joints en prière sous le menton
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        add_smooth_loft(bm, uv, [(Vector((0.065, sgn * 0.112, 0.185)), 0.030, 0.030), (Vector((0.145, sgn * 0.065, 0.170)), 0.028, 0.028), (Vector((0.158, sgn * 0.022, 0.205)), 0.026, 0.026)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, (0.162, sgn * 0.020, 0.215), (0.028, 0.024, 0.030), u_seg=6, v_seg=4, mat_idx=0)
    ob_arms = ck.build_final_mesh_obj("Arms_Pray", bm, [m_mint], col, shading_mode="smooth")

    # 4 & 5. Ears_Leaves_L (+Y) & Ears_Leaves_R (-Y) : feuilles-oreilles tombantes
    ears = []
    for suf, sgn in (("L", 1.0), ("R", -1.0)):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
        pts = [
            (Vector((-0.01, sgn * 0.145, 0.395)), 0.034, 0.026),
            (Vector((-0.01, sgn * 0.228, 0.355)), 0.044, 0.028),
            (Vector((0.005, sgn * 0.255, 0.245)), 0.046, 0.022),
            (Vector((0.015, sgn * 0.268, 0.175)), 0.016, 0.010),
        ]
        add_smooth_loft(bm, uv, pts, segs=6, mat_idx=0)
        ears.append(ck.build_final_mesh_obj(f"Ears_Leaves_{suf}", bm, [m_leaf], col, shading_mode="smooth"))

    # 6. Top_Sprout : pousse-goutte bleue sommitale (~0.615 m = 2.20 studs)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0, 0, 0.455)), 0.016, 0.016), (Vector((0, 0.018, 0.540)), 0.014, 0.014)], segs=5, mat_idx=0)
    add_smooth_sphere(bm, uv, (0, 0.028, 0.568), (0.042, 0.044, 0.048), rot_euler=(-0.30, 0, 0), u_seg=7, v_seg=4, mat_idx=0)
    ob_top = ck.build_final_mesh_obj("Top_Sprout", bm, [m_tear], col, shading_mode="smooth")

    explode = {"Roots": Vector((0, 0, 0)), "Arms": Vector((0.18, 0, 0.04)), "Body": Vector((0, 0, 0.18)),
               "Ears_Leaves_L": Vector((0, 0.18, 0.22)), "Ears_Leaves_R": Vector((0, -0.18, 0.22)), "Top": Vector((0, 0, 0.42))}
    return _finalize_herb("PitiePousse", [ob_roots, ob_body, ob_arms, ears[0], ears[1], ob_top], explode, (109, 230, 156))


def build_ronfl_herbe() -> dict:
    ck.reset_scene_clean()
    col = ck.ensure_col("RonflHerbe")
    m_sage = ck.make_chiseled_skin_mat("Mat_RH_Sage", [(0.05, "#4E8D48"), (0.50, "#74B86E"), (0.95, "#A2E09A")], rough=0.34, sss=0.10, ao_str=0.40)
    m_leaf = ck.make_veined_foliage_mat("Mat_RH_Leaf", [(0.0, "#468A3E"), (0.5, "#6CC45C"), (0.92, "#9BF086")], vein_hex="#B8FFA6")
    m_choc = ck.make_chiseled_skin_mat("Mat_RH_Choc", [(0.05, "#362112"), (0.50, "#543720"), (0.95, "#724E32")], rough=0.62, ao_str=0.48)
    m_root = ck.make_pbr_solid("Mat_RH_Root", "#727D44", rough=0.48, ao_str=0.38)
    m_cap = ck.make_veined_foliage_mat("Mat_RH_Cap", [(0.0, "#5C52B5"), (0.5, "#7C72D6"), (0.95, "#A69EF0")], vein_hex="#BDB6FA")
    m_pom = ck.make_pbr_solid("Mat_RH_Pom", "#FFF0A6", rough=0.36, ao_str=0.22)
    m_bag = ck.make_pbr_solid("Mat_RH_Bag", "#B6A4D6", rough=0.38, ao_str=0.24)
    m_ew = ck.make_pbr_solid("Mat_RH_EyeW", "#F4F6FA", rough=0.12, coat=0.35, ao_str=0.10)
    m_ep = ck.make_pbr_solid("Mat_RH_EyeP", "#181E24", rough=0.06, coat=0.80, ao_str=0.06)
    m_bub = ck.make_pbr_solid("Mat_RH_Bub", "#9BE4FF", rough=0.10, coat=0.85, ao_str=0.06)

    # 1. Roots_CompostMound : large coussin chocolat + 4 pattes racines olive/brun
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_cmound(u, v):
        ang = 2 * math.pi * u
        r = 0.285 * (1.0 + 0.06 * math.cos(5 * ang)) * math.sin(math.pi * 0.5 * (1.0 - v * 0.62))
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.0 + 0.075 * v))
    add_smooth_lathe(bm, uv, 12, 3, eval_cmound, mat_idx=0)
    for deg in (38, 142, 218, 322):
        rad = math.radians(deg)
        ca, sa = math.cos(rad), math.sin(rad)
        add_smooth_loft(bm, uv, [(Vector((0.12 * ca, 0.12 * sa, 0.095)), 0.036, 0.032), (Vector((0.23 * ca, 0.23 * sa, 0.068)), 0.030, 0.026), (Vector((0.26 * ca, 0.26 * sa, 0.018)), 0.016, 0.014)], segs=5, mat_idx=1)
    ob_roots = ck.build_final_mesh_obj("Roots_CompostMound", bm, [m_choc, m_root], col, shading_mode="smooth", ground_to_zero=True)

    # 2. Body_Squish : bulbe trapu affaissé + yeux lourds mi-clos + cernes lavande + bouche ronde
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_squish(u, v):
        ang = 2 * math.pi * u
        r = 0.055 + 0.185 * (math.sin(math.pi * (0.14 + 0.80 * v)) ** 0.65) * (1.0 - 0.18 * v)
        return Vector((r * 0.96 * math.cos(ang), r * 1.08 * math.sin(ang), 0.055 + 0.305 * v))
    add_smooth_lathe(bm, uv, 16, 8, eval_squish, mat_idx=0)
    for side in (-1.0, 1.0):
        ec = Vector((0.194, side * 0.066, 0.224))
        add_smooth_sphere(bm, uv, ec + Vector((-0.006, 0, -0.010)), (0.030, 0.046, 0.034), u_seg=8, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, ec, (0.028, 0.040, 0.032), u_seg=8, v_seg=5, mat_idx=2)
        add_smooth_sphere(bm, uv, ec + Vector((0.020, 0, -0.004)), (0.014, 0.020, 0.018), u_seg=6, v_seg=4, mat_idx=3)
        add_smooth_sphere(bm, uv, ec + Vector((0.004, 0, 0.018)), (0.032, 0.044, 0.020), rot_euler=(0, math.radians(-10), 0), u_seg=8, v_seg=4, mat_idx=0)
        add_smooth_box(bm, uv, ec + Vector((-0.014, 0, 0.044)), (0.028, 0.052, 0.013), rot_euler=(side * 0.24, 0.14, 0), bevel_w=0.003, segs=1, mat_idx=4)
    add_smooth_sphere(bm, uv, (0.204, 0, 0.155), (0.020, 0.024, 0.020), u_seg=6, v_seg=4, mat_idx=3)
    ob_body = ck.build_final_mesh_obj("Body_Squish", bm, [m_sage, m_bag, m_ew, m_ep, m_root], col, shading_mode="smooth")

    # 3. Nightcap_Leaf : bonnet-feuille lavande tombant à gauche (+Y) + pompon crème (~0.56 m = 2.0 st)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    def eval_cap_brim(u, v):
        ang, ta = 2 * math.pi * u, 2 * math.pi * v
        r = 0.158 + 0.032 * math.cos(ta)
        return Vector((r * 0.96 * math.cos(ang), r * 1.06 * math.sin(ang), 0.342 + 0.026 * math.sin(ta)))
    add_closed_torus(bm, uv, 12, 5, eval_cap_brim, mat_idx=0)
    cap_pts = [
        (Vector((0, 0, 0.340)), 0.155, 0.148),
        (Vector((-0.015, 0.045, 0.445)), 0.118, 0.112),
        (Vector((-0.025, 0.155, 0.505)), 0.072, 0.068),
        (Vector((-0.025, 0.245, 0.440)), 0.036, 0.036),
    ]
    add_smooth_loft(bm, uv, cap_pts, segs=8, mat_idx=0)
    pom_c = Vector((-0.025, 0.268, 0.415))
    add_smooth_sphere(bm, uv, pom_c, (0.048, 0.048, 0.048), u_seg=7, v_seg=4, mat_idx=1)
    for k in range(4):
        a = math.radians(k * 90.0)
        add_smooth_sphere(bm, uv, pom_c + Vector((0.028 * math.cos(a), 0.024 * math.sin(a), 0.02 * math.sin(a))), (0.024, 0.024, 0.024), u_seg=5, v_seg=3, mat_idx=1)
    ob_cap = ck.build_final_mesh_obj("Nightcap_Leaf", bm, [m_cap, m_pom], col, shading_mode="smooth")

    # 4. Side_PillowLeaves : 2 larges feuilles-couette bombées de part et d'autre (+1 cm du sol)
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    for sgn in (-1.0, 1.0):
        ck.add_sculpted_veined_leaf(
            bm, uv, origin=Vector((0.01, sgn * 0.135, 0.088)),
            angle_z=math.radians(sgn * 95.0), length=0.185, max_hw=0.078, peak_z=0.085, end_z=0.048,
            mat_idx=0, rings_n=3, curl_roll=sgn * 0.08, smooth_mode="smooth",
        )
    ob_side = ck.build_final_mesh_obj("Side_PillowLeaves", bm, [m_leaf], col, shading_mode="smooth")

    # 5. SleepBubble : petite bulle opaque bleu pastel brillant collée à la bouche
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, (0.222, 0.024, 0.148), (0.036, 0.034, 0.034), u_seg=8, v_seg=5, mat_idx=0)
    ob_bub = ck.build_final_mesh_obj("SleepBubble", bm, [m_bub], col, shading_mode="smooth")

    explode = {"Roots": Vector((0, 0, 0)), "Side": Vector((0, 0, 0.08)), "Body": Vector((0, 0, 0.18)),
               "SleepBubble": Vector((0.18, 0.04, 0.18)), "Nightcap": Vector((0, 0, 0.42))}
    return _finalize_herb("RonflHerbe", [ob_roots, ob_body, ob_cap, ob_side, ob_bub], explode, (124, 114, 214), cam_dist_mult=3.65)


# ==============================================================================
# MAIN & CLI
# ==============================================================================

BUILDERS = {
    "AloeDocteur": build_aloe_docteur,
    "PimentTurbo": build_piment_turbo,
    "TrefleStonks": build_trefle_stonks,
    "BambouSniper": build_bambou_sniper,
    "ZombieCatapulte": build_zombie_catapulte,
    "ZombieParkour": build_zombie_parkour,
    "PitiePousse": build_pitie_pousse,
    "RonflHerbe": build_ronfl_herbe,
}


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", choices=["all"] + list(BUILDERS.keys()), default="all")
    args = parser.parse_args(argv)

    targets = list(BUILDERS.keys()) if args.target == "all" else [args.target]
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

    print("LOT1_BUILD_SUMMARY:" + json.dumps(summary, indent=2))
    if not all_ok:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
