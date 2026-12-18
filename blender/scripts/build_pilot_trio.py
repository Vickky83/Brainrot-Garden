"""Construction, Bake Cycles PBR 512x512, QA Roblox & Previews du Trio Pilote M1 (Blender 5.3).

Trio Pilote (Expansion Pré-V1.0) :
  1. MentheChill     (Plante #01 — 6 organes modulaires séparés < 4 500 tris, ~4.55 studs)
  2. ZombieInfirmier (Zombie #01 — Armature 17 os + 5 sous-meshes + Equip_MedicalPack, 4 200–5 400 tris)
  3. Paniquille      (Herbe #01  — 6 pièces séparées lisses < 2 400 tris, ~2.30 studs)

Sorties :
  - blender/assets/expansion_v1/pilote/{MentheChill,ZombieInfirmier,Paniquille}/*
  - docs/previews/expansion_v1/pilote/blender/* (4 vues, 3/4, éclaté avec bandeau indicateur permanent)
  - Portraits UI 512x512 RGBA transparents : Portrait_<Nom>.png

Usage :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe" --background --python-exit-code 1 ^
      --python c:\\Users\\steve\\Desktop\\Roblox\\blender\\scripts\\build_pilot_trio.py -- --target all
"""

import argparse
import json
import math
import shutil
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPTS_DIR.parent.parent
V4_BUILD_DIR = ROOT_DIR / "blender" / "assets" / "brainrot_v4" / "build"
Z_BUILD_DIR = ROOT_DIR / "blender" / "assets" / "zombies_v1" / "build"
QA_SCRIPTS_DIR = ROOT_DIR / ".agents" / "skills" / "blender-asset-qa" / "scripts"

for p in (str(SCRIPTS_DIR), str(V4_BUILD_DIR), str(Z_BUILD_DIR), str(QA_SCRIPTS_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import common_kit as ck  # noqa: E402
import bake_export_v4 as bev4  # noqa: E402
import zombie_kit as zk  # noqa: E402
import bake_export_zombies as bez  # noqa: E402
import qa_check  # noqa: E402
import preview_hud_overlay as hud  # noqa: E402

PILOT_DIR = ROOT_DIR / "blender" / "assets" / "expansion_v1" / "pilote"
PREVIEW_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1" / "pilote" / "blender"
ROBLOX_STUD_M = 0.28


# ==============================================================================
# Helpers Géométrie & Shaders Procéduraux Lisses (Blender 5.3 Safe, 0 Emissive)
# ==============================================================================

def _set_smooth_all(bm, faces):
    for f in faces:
        f.smooth = True


def add_closed_torus(bm, uv_layer, u_segs: int, v_segs: int, eval_fn, mat_idx: int = 0):
    """Tore fermé sans couture ouverte (0 boundary edges, 0 duplicate verts)."""
    rings = []
    for iu in range(u_segs):
        u = iu / u_segs
        ring = []
        for iv in range(v_segs):
            v = iv / v_segs
            ring.append(bm.verts.new(eval_fn(u, v)))
        rings.append(ring)

    faces = []
    for iu in range(u_segs):
        iun = (iu + 1) % u_segs
        u0, u1 = iu / u_segs, (iu + 1) / u_segs
        for iv in range(v_segs):
            ivn = (iv + 1) % v_segs
            v0, v1 = iv / v_segs, (iv + 1) / v_segs
            f = bm.faces.new((rings[iu][iv], rings[iun][iv], rings[iun][ivn], rings[iu][ivn]))
            f.material_index = mat_idx
            f.smooth = True
            f.loops[0][uv_layer].uv = (u0, v0)
            f.loops[1][uv_layer].uv = (u1, v0)
            f.loops[2][uv_layer].uv = (u1, v1)
            f.loops[3][uv_layer].uv = (u0, v1)
            faces.append(f)
    ck.ensure_outward_normals(bm, faces)
    return faces


def add_smooth_box(bm, uv_layer, center, size_xyz, rot_euler=(0.0, 0.0, 0.0), bevel_w=0.008, segs=1, mat_idx=0):
    """Boîte biseautée lisse sans arêtes vives ouvertes (0 boundary edges)."""
    return ck.add_beveled_box(
        bm, uv_layer, center, size_xyz,
        rot_euler=rot_euler, bevel_w=bevel_w, segs=segs,
        mat_idx=mat_idx, smooth_mode="smooth",
    )


def add_smooth_lathe(bm, uv_layer, u_segs, v_segs, eval_fn, mat_idx=0, cap_bottom=True, cap_top=True):
    return ck.add_sculpted_lathe_grid(
        bm, uv_layer, u_segs, v_segs, eval_fn,
        mat_idx=mat_idx, cap_bottom=cap_bottom, cap_top=cap_top, smooth_mode="smooth",
    )


def add_smooth_loft(bm, uv_layer, sections, segs=6, mat_idx=0, cap_ends=True):
    return ck.add_loft_tube(
        bm, uv_layer, sections, segs=segs, mat_idx=mat_idx, cap_ends=cap_ends, smooth_mode="smooth",
    )


def add_smooth_sphere(bm, uv_layer, center, radii, rot_euler=(0.0, 0.0, 0.0), u_seg=10, v_seg=6, mat_idx=0):
    return ck.add_uvsphere_part(
        bm, uv_layer, center, radii, rot_euler=rot_euler, u_seg=u_seg, v_seg=v_seg,
        mat_idx=mat_idx, smooth_mode="smooth",
    )


def make_striped_knit_mat(name: str, hex_a: str, hex_b: str, axis: str = "X", freq: float = 12.0, bump_str: float = 0.06):
    """Maille tricotée rayée (bonnet ou écharpe) avec relief laine + AO pour bake 512x512."""
    mat, nt, bsdf = ck.get_or_new_mat(name)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["UV"], sep.inputs["Vector"])

    # Rayures franches par Wave / Sine
    mul = ck._mnode(nt, "MULTIPLY", v1=freq * math.pi)
    nt.links.new(sep.outputs[axis], mul.inputs[0])
    sin_n = ck._mnode(nt, "SINE")
    nt.links.new(mul.outputs["Value"], sin_n.inputs[0])

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.45
    ramp.color_ramp.elements[0].color = ck.hex_rgba(hex_a)
    ramp.color_ramp.elements[1].position = 0.55
    ramp.color_ramp.elements[1].color = ck.hex_rgba(hex_b)
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = -1.0
    mr.inputs["From Max"].default_value = 1.0
    nt.links.new(sin_n.outputs["Value"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], ramp.inputs["Fac"])

    # Texture tricot fine (côtes verticales + bruit)
    knit = nt.nodes.new("ShaderNodeTexWave")
    knit.wave_type = "BANDS"
    knit.bands_direction = "X"
    knit.inputs["Scale"].default_value = 26.0
    knit.inputs["Distortion"].default_value = 1.8
    nt.links.new(tc.outputs["UV"], knit.inputs["Vector"])

    ao_col = ck.add_ao_multiply(nt, ramp.outputs["Color"], distance=0.14, strength=0.45)
    nt.links.new(ao_col, bsdf.inputs["Base Color"])

    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = bump_str
    bump.inputs["Distance"].default_value = 0.004
    nt.links.new(knit.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

    bsdf.inputs["Roughness"].default_value = 0.72
    if "Sheen Weight" in bsdf.inputs:
        bsdf.inputs["Sheen Weight"].default_value = 0.35
    return mat


def make_goggle_mirror_mat(name: str):
    """Verre miroir bleu-cyan-violet brillant pour masque de ski (opaque, 0 Emissive)."""
    mat, nt, bsdf = ck.get_or_new_mat(name)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["UV"], sep.inputs["Vector"])

    # Reflet diagonal + dégradé bleu-cyan -> violet
    add_n = ck._mnode(nt, "ADD")
    mul_u = ck._mnode(nt, "MULTIPLY", v1=0.65)
    mul_v = ck._mnode(nt, "MULTIPLY", v1=0.55)
    nt.links.new(sep.outputs["X"], mul_u.inputs[0])
    nt.links.new(sep.outputs["Y"], mul_v.inputs[0])
    nt.links.new(mul_u.outputs["Value"], add_n.inputs[0])
    nt.links.new(mul_v.outputs["Value"], add_n.inputs[1])

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ck.set_ramp_stops(ramp, [
        (0.10, "#1D499E"),
        (0.38, "#3BA8F6"),
        (0.58, "#B4F4FF"),
        (0.75, "#4E78E8"),
        (0.92, "#6E3EC9"),
    ])
    nt.links.new(add_n.outputs["Value"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.08
    bsdf.inputs["Metallic"].default_value = 0.78
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = 0.85
    return mat


def make_zen_face_mat(name: str):
    """Peau vert menthe douce avec joues bleu glacier subtiles intégrées dans le shader (0 z-fighting)."""
    mat, nt, bsdf = ck.get_or_new_mat(name)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["UV"], sep.inputs["Vector"])

    # Dégradé menthe verticale
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ck.set_ramp_stops(ramp, [(0.05, "#65D8AF"), (0.45, "#8BF4CE"), (0.95, "#B2FFE3")])
    nt.links.new(sep.outputs["Y"], ramp.inputs["Fac"])

    # Joues rosées/bleutées en Object coords (head center ~ (0, 0, 0.84), joues à x>0.10, |y|~0.11, z~0.805)
    sep_o = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep_o.inputs["Vector"])
    abs_y = ck._mnode(nt, "ABSOLUTE")
    nt.links.new(sep_o.outputs["Y"], abs_y.inputs[0])
    dy = ck._mnode(nt, "SUBTRACT", v1=0.112)
    nt.links.new(abs_y.outputs["Value"], dy.inputs[0])
    dz = ck._mnode(nt, "SUBTRACT", v1=0.808)
    nt.links.new(sep_o.outputs["Z"], dz.inputs[0])
    dy2 = ck._mnode(nt, "MULTIPLY")
    nt.links.new(dy.outputs["Value"], dy2.inputs[0])
    nt.links.new(dy.outputs["Value"], dy2.inputs[1])
    dz2 = ck._mnode(nt, "MULTIPLY")
    nt.links.new(dz.outputs["Value"], dz2.inputs[0])
    nt.links.new(dz.outputs["Value"], dz2.inputs[1])
    d2 = ck._mnode(nt, "ADD")
    nt.links.new(dy2.outputs["Value"], d2.inputs[0])
    nt.links.new(dz2.outputs["Value"], d2.inputs[1])

    # Masque avant (x > 0.08)
    x_mask = nt.nodes.new("ShaderNodeMapRange")
    x_mask.clamp = True
    x_mask.inputs["From Min"].default_value = 0.08
    x_mask.inputs["From Max"].default_value = 0.14
    nt.links.new(sep_o.outputs["X"], x_mask.inputs["Value"])

    cheek_rad = nt.nodes.new("ShaderNodeMapRange")
    cheek_rad.clamp = True
    cheek_rad.interpolation_type = "SMOOTHSTEP"
    cheek_rad.inputs["From Min"].default_value = 0.0005
    cheek_rad.inputs["From Max"].default_value = 0.0038
    cheek_rad.inputs["To Min"].default_value = 0.58
    cheek_rad.inputs["To Max"].default_value = 0.0
    nt.links.new(d2.outputs["Value"], cheek_rad.inputs["Value"])

    cheek_fac = ck._mnode(nt, "MULTIPLY", clamp=True)
    nt.links.new(cheek_rad.outputs["Result"], cheek_fac.inputs[0])
    nt.links.new(x_mask.outputs["Result"], cheek_fac.inputs[1])

    _, m_fac, m_a, m_b, m_out = ck.make_mix_rgba(nt, "MIX", 0.0)
    nt.links.new(cheek_fac.outputs["Value"], m_fac)
    nt.links.new(ramp.outputs["Color"], m_a)
    m_b.default_value = ck.hex_rgba("#5ABBE8")

    ao_col = ck.add_ao_multiply(nt, m_out, distance=0.14, strength=0.35)
    nt.links.new(ao_col, bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.34
    if "Subsurface Weight" in bsdf.inputs:
        bsdf.inputs["Subsurface Weight"].default_value = 0.14
    return mat


def make_bandaid_mat(name: str):
    """Pansement souriant beige avec petits points perforés & visage mignon peints en shader (0 polygone superflu)."""
    mat, nt, bsdf = ck.get_or_new_mat(name)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["UV"], sep.inputs["Vector"])

    # Base beige chaud
    base_rgba = ck.hex_rgba("#EAB98F")
    rgb_n = nt.nodes.new("ShaderNodeRGB")
    rgb_n.outputs["Color"].default_value = base_rgba
    ao_col = ck.add_ao_multiply(nt, rgb_n.outputs["Color"], distance=0.10, strength=0.32)

    # Micro-grain doux
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 55.0
    nt.links.new(tc.outputs["Object"], noise.inputs["Vector"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.025
    bump.inputs["Distance"].default_value = 0.002
    nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])

    nt.links.new(ao_col, bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.48
    return mat


# ==============================================================================
# Helpers QA & Rendu (4 vues, 3/4, Vue Éclatée, Portrait 512x512 Transparent)
# ==============================================================================

def _aim_cam(cam, loc: Vector, target: Vector):
    cam.location = loc
    cam.rotation_euler = (target - loc).normalized().to_track_quat("-Z", "Y").to_euler()


def render_portrait_512(objs: list, out_png: Path, target_offset_z: float = 0.0, cam_dist_mult: float = 3.20):
    """Rend un portrait UI carré 512x512 RGBA sur fond 100% transparent avec éclairage studio complet."""
    scene = bpy.context.scene
    prev_transp = scene.render.film_transparent
    prev_rx, prev_ry = scene.render.resolution_x, scene.render.resolution_y

    ck.setup_eevee_standard(scene, rx=512, ry=512)
    ck.setup_world_sky(scene, strength=0.62)

    stage = bpy.data.collections.get("STUDIO_STAGE") or ck.ensure_col("STUDIO_STAGE")
    if not any(o.type == "LIGHT" for o in scene.objects):
        ck.add_studio_stage(stage)

    bmin_v, bmax_v = Vector((1e9, 1e9, 1e9)), Vector((-1e9, -1e9, -1e9))
    deps = bpy.context.evaluated_depsgraph_get()
    for ob in objs:
        ev = ob.evaluated_get(deps)
        me = ev.to_mesh()
        for v in me.vertices:
            p = ob.matrix_world @ v.co
            bmin_v.x = min(bmin_v.x, p.x)
            bmin_v.y = min(bmin_v.y, p.y)
            bmin_v.z = min(bmin_v.z, p.z)
            bmax_v.x = max(bmax_v.x, p.x)
            bmax_v.y = max(bmax_v.y, p.y)
            bmax_v.z = max(bmax_v.z, p.z)
        ev.to_mesh_clear()

    center = (bmin_v + bmax_v) * 0.5 + Vector((0.0, 0.0, target_offset_z))
    size = bmax_v - bmin_v
    radius = max(size.x, size.y, size.z, 0.3) * 0.5

    scene.render.film_transparent = True
    scene.render.image_settings.color_mode = "RGBA"

    # Masquer StudioFloor pour un fond RGBA transparent pur
    hidden_floors = []
    for ob in scene.objects:
        if ob.type == "MESH" and (ob.name.startswith("StudioFloor") or ob.name.startswith("RosterFloor")):
            hidden_floors.append((ob, ob.hide_render))
            ob.hide_render = True

    p_stage = bpy.data.collections.get("PORTRAIT_STAGE") or ck.ensure_col("PORTRAIT_STAGE")
    cam = bpy.data.objects.get("PortraitCam")
    if cam is None:
        cam_d = bpy.data.cameras.new("PortraitCam")
        cam_d.lens = 50.0
        cam = bpy.data.objects.new("PortraitCam", cam_d)
        ck.link_obj(cam, p_stage)
    prev_cam = scene.camera
    scene.camera = cam

    dist = radius * cam_dist_mult
    _aim_cam(cam, center + Vector((dist * 0.85, -dist * 0.52, radius * 0.14)), center)
    out_png.parent.mkdir(parents=True, exist_ok=True)
    scene.render.filepath = str(out_png)
    bpy.ops.render.render(write_still=True)

    for ob, prev_h in hidden_floors:
        ob.hide_render = prev_h
    scene.camera = prev_cam
    scene.render.film_transparent = prev_transp
    scene.render.resolution_x, scene.render.resolution_y = prev_rx, prev_ry
    return str(out_png)


def render_pilot_previews(
    name: str,
    kind_label: str,
    objs: list,
    explode_offsets: dict[str, Vector],
    preview_dir: Path,
    accent_rgb: tuple[int, int, int],
    timecode: str = "00:00",
):
    """Rend 4vues (Face/Dos/Côté/Dessus), vue 3/4 héro, et vue éclatée avec bandeau HUD permanent."""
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
    dist = radius * 2.55

    preview_dir.mkdir(parents=True, exist_ok=True)
    tmp_dir = preview_dir / "_tmp"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    # 1. Grille 4 vues (Face +X | Dos -X / Côté -Y | Dessus +Z)
    views = [
        ("face", center + Vector((dist, 0.0, radius * 0.12))),
        ("dos", center + Vector((-dist, 0.0, radius * 0.12))),
        ("cote", center + Vector((0.0, -dist, radius * 0.12))),
        ("dessus", center + Vector((dist * 0.18, -dist * 0.08, dist * 1.04))),
    ]
    imgs = []
    for tag, loc in views:
        _aim_cam(cam, loc, center)
        p = tmp_dir / f"{name}_{tag}.png"
        scene.render.filepath = str(p)
        bpy.ops.render.render(write_still=True)
        imgs.append(hud.load_rgb_png(p))

    grid = np.zeros((res * 2, res * 2, 3), dtype=np.uint8)
    grid[0:res, 0:res] = imgs[0]
    grid[0:res, res : res * 2] = imgs[1]
    grid[res : res * 2, 0:res] = imgs[2]
    grid[res : res * 2, res : res * 2] = imgs[3]
    grid_stamped = hud.stamp_indicator_rgb(
        grid, f"{name} | {kind_label} | 4 Vues | Pilote | {timecode}", accent_rgb=accent_rgb
    )
    out_4v = preview_dir / f"{name}_4views.png"
    hud.save_rgb_png(grid_stamped, out_4v)

    # 2. Vue 3/4 Héro (860x860)
    ck.setup_eevee_standard(scene, rx=860, ry=860)
    _aim_cam(cam, center + Vector((dist * 0.84, -dist * 0.56, radius * 0.28)), center)
    out_3q = preview_dir / f"{name}_3q.png"
    scene.render.filepath = str(out_3q)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(
        out_3q, f"{name} | {kind_label} | Modele 3D | Pilote | {timecode}", accent_rgb=accent_rgb
    )

    # 3. Vue Éclatée (860x860) — décale temporairement chaque pièce sans modifier la scène définitive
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
    _aim_cam(cam, ecenter + Vector((edist * 0.86, -edist * 0.54, eradius * 0.24)), ecenter)
    out_exp = preview_dir / f"{name}_exploded.png"
    scene.render.filepath = str(out_exp)
    bpy.ops.render.render(write_still=True)
    hud.stamp_indicator_file(
        out_exp, f"{name} | {kind_label} | Vue Eclatee | Pilote | {timecode}", accent_rgb=accent_rgb
    )

    for ob in objs:
        ob.location = saved_locs[ob.name]
    bpy.context.view_layer.update()
    shutil.rmtree(tmp_dir, ignore_errors=True)

    return {"4views": str(out_4v), "3q": str(out_3q), "exploded": str(out_exp)}


def run_roblox_qa_check(objs: list, merge_glTF_seams: bool = False) -> dict:
    """Exécute qa_check(profile='roblox') et retourne le bilan strict.
    Sur un GLB ré-importé, glTF découpe les sommets le long des coutures UV : si merge_glTF_seams=True,
    vérifie la topologie après soudure temporaire des sommets confondus (dist=1e-5) tout en gardant
    les checks UVs/matériaux/z-fighting sur le GLB brut."""
    names = [o.name for o in objs]
    raw_res = qa_check.run(names, profile="roblox")
    topo_res = raw_res
    if merge_glTF_seams:
        for ob in objs:
            bm = bmesh.new()
            bm.from_mesh(ob.data)
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
            bm.to_mesh(ob.data)
            bm.free()
        topo_res = qa_check.run(names, profile="roblox")

    per_obj_raw = raw_res["objects"]
    per_obj_topo = topo_res["objects"]
    total_tris = sum(m["tris"] for m in per_obj_raw.values())
    gates = {
        "qa_pass": bool(topo_res.get("pass", False)),
        "zero_errors": len(topo_res.get("errors", [])) == 0,
        "zero_zfighting": len(raw_res.get("zfighting", [])) == 0,
        "zero_inside_out": all(m.get("inside_out_islands", -1) == 0 for m in per_obj_topo.values()),
        "zero_boundary": all(m.get("boundary_edges", -1) == 0 for m in per_obj_topo.values()),
        "zero_nonmanifold": all(m.get("nonmanifold_edges", -1) == 0 for m in per_obj_topo.values()),
        "one_uv_in_0_1": all(m.get("uv_maps") == 1 and m.get("uv_oob_pct", 999.0) == 0.0 for m in per_obj_raw.values()),
        "zero_uv_zero_area": all(m.get("uv_zero_area_faces", -1) == 0 for m in per_obj_raw.values()),
    }
    gates["all_10_pass"] = all(gates.values())
    return {
        "total_tris": total_tris,
        "per_object_tris": {k: v["tris"] for k, v in per_obj_raw.items()},
        "errors": topo_res.get("errors", []),
        "warnings": topo_res.get("warnings", []),
        "gates": gates,
    }


# ==============================================================================
# 1. PILOTE PLANTE : MENTHE CHILL (6 Organes Séparés < 4 500 tris)
# ==============================================================================

def _build_menthe_materials() -> dict:
    return {
        "mint_skin": make_zen_face_mat("Mat_MC_Skin"),
        "mint_stem": ck.make_chiseled_skin_mat(
            "Mat_MC_Stem", [(0.05, "#4EBA8D"), (0.50, "#7AF0BE"), (0.95, "#A5FFE0")],
            rough=0.34, sss=0.14, ao_str=0.40, bump_str=0.014,
        ),
        "mint_leaf": ck.make_veined_foliage_mat(
            "Mat_MC_Leaf", [(0.00, "#68D4B2"), (0.48, "#94F5D8"), (0.88, "#CCFDF0"), (1.00, "#F0FFFB")],
            vein_hex="#E2FFFA",
        ),
        "jacket": ck.make_chiseled_skin_mat(
            "Mat_MC_Jacket", [(0.05, "#3EA5D8"), (0.45, "#67CDF8"), (0.90, "#99E7FF")],
            rough=0.22, sss=0.0, ao_str=0.42, bump_str=0.010,
        ),
        "jacket_trim": ck.make_pbr_solid("Mat_MC_JacketTrim", "#2F88BC", rough=0.38, ao_str=0.35),
        "zipper": ck.make_pbr_metal("Mat_MC_Zipper", "#DCE6F0", rough=0.22, metal=0.85, coat=0.25),
        "snow_white": ck.make_pbr_solid("Mat_MC_White", "#F4F9FE", rough=0.42, ao_str=0.28),
        "boot_sole": ck.make_pbr_solid("Mat_MC_Sole", "#64D4F6", rough=0.40, ao_str=0.34),
        "knit_stripe": make_striped_knit_mat("Mat_MC_KnitStripe", "#63C6EC", "#F2FAFF", axis="X", freq=10.0),
        "beanie_stripe": make_striped_knit_mat("Mat_MC_BeanieStripe", "#63C6EC", "#F2FAFF", axis="Y", freq=5.5),
        "goggle_frame": ck.make_pbr_solid("Mat_MC_GoggleFrame", "#5BC6EE", rough=0.26, coat=0.30, ao_str=0.28),
        "goggle_foam": ck.make_pbr_solid("Mat_MC_GoggleFoam", "#1E2A36", rough=0.70, ao_str=0.30),
        "goggle_lens": make_goggle_mirror_mat("Mat_MC_GoggleLens"),
        "cup_body": ck.make_pbr_gradient(
            "Mat_MC_Cup", [(0.05, "#83E8C8"), (0.65, "#BAF7E4"), (0.95, "#E8F9FC")],
            rough=0.16, sss=0.10, ao_str=0.24, coat=0.40,
        ),
        "straw": ck.make_pbr_solid("Mat_MC_Straw", "#08B8C8", rough=0.22, coat=0.30, ao_str=0.20),
        "eye_w": ck.make_pbr_solid("Mat_MC_EyeW", "#F8FCFF", rough=0.10, coat=0.40, ao_str=0.10),
        "eye_p": ck.make_pbr_solid("Mat_MC_EyeP", "#175B8A", rough=0.06, coat=0.80, ao_str=0.08),
        "brow": ck.make_pbr_solid("Mat_MC_Brow", "#1F6D66", rough=0.36, ao_str=0.20),
        "mouth": ck.make_pbr_solid("Mat_MC_Mouth", "#103D56", rough=0.48, ao_str=0.30),
    }


def _build_menthe_base(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=white, 1=sole, 2=stem, 3=leaf
    for sgn in (-1.0, 1.0):
        yc = sgn * 0.112
        yaw = math.radians(sgn * 10.0)
        rm = Euler((0.0, 0.0, yaw), "XYZ").to_matrix()
        orig = Vector((0.014, yc, 0.0))

        def tf(lx, ly, lz, _orig=orig, _rm=rm):
            return _orig + (_rm @ Vector((lx, ly, lz)))

        # Semelle crantée bleu glacier arrondie posée à Z=0.000
        add_smooth_box(bm, uv, tf(0.004, 0.0, 0.015), (0.160, 0.118, 0.030), rot_euler=(0, 0, yaw), bevel_w=0.010, segs=1, mat_idx=1)
        add_smooth_sphere(bm, uv, tf(0.068, 0.0, 0.015), (0.056, 0.058, 0.015), rot_euler=(0, 0, yaw), u_seg=6, v_seg=3, mat_idx=1)
        # Corps de botte blanc matelassé
        add_smooth_box(bm, uv, tf(-0.004, 0.0, 0.080), (0.148, 0.112, 0.106), rot_euler=(0, 0, yaw), bevel_w=0.024, segs=1, mat_idx=0)
        # Bout rond de botte
        add_smooth_sphere(bm, uv, tf(0.066, 0.0, 0.064), (0.056, 0.055, 0.044), rot_euler=(0, 0, yaw), u_seg=6, v_seg=4, mat_idx=0)
        # Col fourrure blanc épais en haut de botte
        add_smooth_sphere(bm, uv, tf(-0.012, 0.0, 0.146), (0.070, 0.064, 0.028), rot_euler=(0, 0, yaw), u_seg=6, v_seg=3, mat_idx=0)
        # 2 lacets blancs épais devant
        for lz, lx in ((0.106, 0.068), (0.088, 0.076)):
            add_smooth_box(bm, uv, tf(lx, 0.0, lz), (0.018, 0.064, 0.012), rot_euler=(0, 0, yaw), bevel_w=0.003, segs=1, mat_idx=0)
        # Petite feuille de menthe solidement ancrée dans la cheville extérieure (0 îlot flottant!)
        ck.add_sculpted_veined_leaf(
            bm, uv, origin=tf(-0.010, sgn * 0.028, 0.142),
            angle_z=math.radians(sgn * 95.0), length=0.105, max_hw=0.042,
            peak_z=0.195, end_z=0.185, mat_idx=3, rings_n=2, curl_roll=sgn * 0.15, smooth_mode="smooth",
        )
        # Jambe / tige menthe montant dans Stem (fermée à Z=0.305)
        add_smooth_loft(
            bm, uv,
            [(Vector((0.0, yc, 0.132)), 0.044, 0.044), (Vector((0.0, yc * 0.85, 0.225)), 0.046, 0.046), (Vector((0.0, yc * 0.72, 0.305)), 0.045, 0.045)],
            segs=6, mat_idx=2, cap_ends=True,
        )

    return ck.build_final_mesh_obj(
        "Base_MentheChill", bm,
        [mats["snow_white"], mats["boot_sole"], mats["mint_stem"], mats["mint_leaf"]],
        col, shading_mode="smooth", ground_to_zero=True,
    )


def _build_menthe_stem(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=jacket, 1=mint_stem, 2=jacket_trim, 3=zipper
    # Torse intérieur menthe dodu (fermé haut/bas pour vue explosée)
    def eval_inner(u, v):
        ang = 2.0 * math.pi * u
        z = 0.268 + 0.402 * v
        r = 0.132 * (0.88 + 0.18 * math.sin(math.pi * v))
        return Vector((r * math.cos(ang), r * 1.05 * math.sin(ang), z))

    add_smooth_lathe(bm, uv, 10, 4, eval_inner, mat_idx=1)

    for ring_i, (rz_c, r_xy, r_h) in enumerate(((0.345, 0.162, 0.052), (0.455, 0.172, 0.056), (0.565, 0.162, 0.054))):
        def eval_puff_ring(u, v, _zc=rz_c, _rxy=r_xy, _rh=r_h):
            ang = 2.0 * math.pi * u
            ca, sa = math.cos(ang), math.sin(ang)
            front_indent = 0.055 * max(0.0, ca - 0.55) / 0.45
            rad = (_rxy - front_indent) + 0.024 * math.sin(math.pi * v)
            z = _zc + (v - 0.5) * 2.0 * _rh
            return Vector((rad * 0.94 * ca, rad * 1.06 * sa, z))

        add_smooth_lathe(bm, uv, 10, 3, eval_puff_ring, mat_idx=0)

    # Ourlet bas de veste fermé sans couture (0 boundary edges!)
    def eval_hem(u, v):
        ang = 2.0 * math.pi * u
        ta = 2.0 * math.pi * v
        r_maj = 0.158
        r_min = 0.022
        r = r_maj + r_min * math.cos(ta)
        return Vector((r * 0.92 * math.cos(ang), r * 1.06 * math.sin(ang), 0.296 + r_min * math.sin(ta)))

    add_closed_torus(bm, uv, 10, 5, eval_hem, mat_idx=2)
    # Fermeture éclair argentée fine le long de l'ouverture + tirette
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.128, sgn * 0.042, 0.455)), (0.011, 0.011, 0.265), bevel_w=0.003, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, Vector((0.138, 0.044, 0.325)), (0.011, 0.011, 0.028), bevel_w=0.002, segs=1, mat_idx=3)
    # 2 poches inclinées devant (solidement encastrées dans la doudoune -> 0 îlot flottant!)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((0.098, sgn * 0.106, 0.395)), (0.036, 0.046, 0.016), rot_euler=(sgn * 0.35, 0, sgn * 0.45), bevel_w=0.004, segs=1, mat_idx=2)

    return ck.build_final_mesh_obj(
        "Stem_MentheChill", bm,
        [mats["jacket"], mats["mint_stem"], mats["jacket_trim"], mats["zipper"]],
        col, shading_mode="smooth",
    )


def _build_menthe_limbs(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=jacket, 1=white, 2=cup, 3=straw
    # Bras droit (-Y) détendu vers le bas
    r_sh = Vector((0.0, -0.175, 0.560))
    r_el = Vector((0.010, -0.255, 0.485))
    r_wr = Vector((0.025, -0.285, 0.405))
    add_smooth_loft(bm, uv, [(r_sh, 0.058, 0.058), (r_el, 0.056, 0.056), (r_wr, 0.048, 0.048)], segs=6, mat_idx=0)
    # Poignet blanc + moufle droite (-Y)
    add_smooth_sphere(bm, uv, r_wr, (0.056, 0.056, 0.024), u_seg=8, v_seg=4, mat_idx=1)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.012, -0.005, -0.048)), (0.052, 0.046, 0.058), u_seg=8, v_seg=5, mat_idx=0)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.014, -0.005, -0.088)), (0.044, 0.040, 0.024), u_seg=8, v_seg=4, mat_idx=1)
    add_smooth_sphere(bm, uv, r_wr + Vector((0.046, 0.014, -0.040)), (0.022, 0.020, 0.028), u_seg=6, v_seg=4, mat_idx=0)

    # Bras gauche (+Y) levé vers l'avant pour tenir le gobelet glacé
    l_sh = Vector((0.0, 0.175, 0.560))
    l_el = Vector((0.028, 0.255, 0.475))
    l_wr = Vector((0.095, 0.305, 0.485))
    add_smooth_loft(bm, uv, [(l_sh, 0.058, 0.058), (l_el, 0.056, 0.056), (l_wr, 0.048, 0.048)], segs=6, mat_idx=0)
    add_smooth_sphere(bm, uv, l_wr, (0.054, 0.054, 0.024), rot_euler=(0, 0.8, 0), u_seg=8, v_seg=4, mat_idx=1)
    # Moufle gauche enlaçant le gobelet
    cup_c = Vector((0.125, 0.335, 0.480))
    add_smooth_sphere(bm, uv, cup_c + Vector((0.0, 0.038, 0.0)), (0.048, 0.040, 0.054), u_seg=8, v_seg=5, mat_idx=1)
    add_smooth_sphere(bm, uv, cup_c + Vector((-0.034, -0.018, 0.012)), (0.036, 0.038, 0.042), u_seg=7, v_seg=4, mat_idx=0)

    # Gobelet glacé (opaque peint lisse, 0 transparence) + couvercle + paille turquoise pliée
    def eval_cup(u, v):
        ang = 2.0 * math.pi * u
        r = 0.046 + 0.022 * v
        z = cup_c.z - 0.085 + 0.170 * v
        return Vector((cup_c.x + r * math.cos(ang), cup_c.y + r * math.sin(ang), z))

    add_smooth_lathe(bm, uv, 10, 2, eval_cup, mat_idx=2)
    # Couvercle bombé blanc
    add_smooth_sphere(bm, uv, cup_c + Vector((0.0, 0.0, 0.088)), (0.074, 0.074, 0.020), u_seg=10, v_seg=4, mat_idx=1)
    # Paille turquoise épaisse (lisible mobile!)
    straw_pts = [
        (cup_c + Vector((0.0, 0.0, 0.095)), 0.011, 0.011),
        (cup_c + Vector((0.0, 0.008, 0.175)), 0.011, 0.011),
        (cup_c + Vector((0.008, 0.068, 0.210)), 0.010, 0.010),
    ]
    add_smooth_loft(bm, uv, straw_pts, segs=5, mat_idx=3)

    return ck.build_final_mesh_obj(
        "Limbs_MentheChill", bm,
        [mats["jacket"], mats["snow_white"], mats["cup_body"], mats["straw"]],
        col, shading_mode="smooth",
    )


def _build_menthe_core(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=mint_skin, 1=eye_w, 2=eye_p, 3=brow, 4=mouth
    hz = 0.840

    def eval_head(u, v):
        phi = -math.pi * 0.46 + math.pi * 0.92 * v
        theta = 2.0 * math.pi * u
        cp, sp = math.cos(phi), math.sin(phi)
        ct, st = math.cos(theta), math.sin(theta)
        rx, ry, rz = 0.194, 0.212, 0.184
        # Petite dépression douce pour bouche en O devant (+X, v ~ 0.34)
        m_v = (v - 0.34) / 0.10
        m_a = abs(math.atan2(st, ct)) / 0.22
        indent = -0.022 * math.exp(-(m_v * m_v + m_a * m_a) * 1.4) if ct > 0.3 else 0.0
        return Vector((cp * ct * rx + indent, cp * st * ry, hz + sp * rz))

    add_smooth_lathe(bm, uv, 14, 8, eval_head, mat_idx=0)

    # Yeux zen demi-clos + paupières tombantes + sourcils calmes
    for sgn in (-1.0, 1.0):
        ey = sgn * 0.074
        ez = hz + 0.022
        ex = 0.168
        add_smooth_sphere(bm, uv, (ex, ey, ez), (0.028, 0.042, 0.036), u_seg=6, v_seg=4, mat_idx=1)
        add_smooth_sphere(bm, uv, (ex + 0.018, ey, ez - 0.004), (0.016, 0.024, 0.024), u_seg=6, v_seg=3, mat_idx=2)
        add_smooth_sphere(bm, uv, (ex + 0.031, ey + 0.008, ez + 0.004), (0.006, 0.008, 0.008), u_seg=5, v_seg=3, mat_idx=1)
        # Paupière supérieure zen (couvre le haut du globe oculaire sans z-fighting)
        add_smooth_sphere(
            bm, uv, (ex + 0.002, ey, ez + 0.018), (0.032, 0.046, 0.024),
            rot_euler=(0.0, math.radians(-12.0), sgn * math.radians(6.0)), u_seg=6, v_seg=3, mat_idx=0,
        )
        # Sourcil calme
        add_smooth_box(
            bm, uv, Vector((ex + 0.008, ey, ez + 0.058)), (0.022, 0.056, 0.014),
            rot_euler=(sgn * 0.18, 0.0, sgn * 0.15), bevel_w=0.004, segs=1, mat_idx=3,
        )

    # Petite bouche ronde en "O" zen devant
    mc = Vector((0.182, 0.0, hz - 0.052))
    add_smooth_sphere(bm, uv, mc, (0.016, 0.020, 0.024), u_seg=7, v_seg=5, mat_idx=4)

    return ck.build_final_mesh_obj(
        "Core_MentheChill", bm,
        [mats["mint_skin"], mats["eye_w"], mats["eye_p"], mats["brow"], mats["mouth"]],
        col, shading_mode="smooth",
    )


def _build_menthe_head(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=knit_stripe, 1=mint_leaf
    # Écharpe tricotée rayée épaisse autour du cou (Z = 0.645 .. 0.725) — tore lisse fermé
    def eval_scarf(u, v):
        ang = 2.0 * math.pi * u
        tube_a = 2.0 * math.pi * v
        r_maj = 0.155
        r_min = 0.048
        r = r_maj + r_min * math.cos(tube_a)
        z = 0.680 + r_min * 0.92 * math.sin(tube_a)
        return Vector((r * 0.94 * math.cos(ang), r * 1.06 * math.sin(ang), z))

    add_closed_torus(bm, uv, 12, 5, eval_scarf, mat_idx=0)

    # 4 feuilles de menthe givrées solidement ancrées sur l'écharpe/col (X <= -0.025, éventail dressé fidèle référence)
    for sgn in (-1.0, 1.0):
        # Tige de liaison courte noyée dans l'écharpe (garantit 0 îlot flottant!)
        add_smooth_loft(
            bm, uv,
            [(Vector((-0.025, sgn * 0.130, 0.695)), 0.018, 0.018), (Vector((-0.030, sgn * 0.175, 0.755)), 0.016, 0.016)],
            segs=5, mat_idx=1,
        )
        # Grande feuille supérieure dressée en éventail
        ck.add_sculpted_veined_leaf(
            bm, uv,
            origin=Vector((-0.028, sgn * 0.160, 0.745)),
            angle_z=math.radians(sgn * 96.0),
            length=0.215, max_hw=0.082, peak_z=0.900, end_z=0.895,
            mat_idx=1, rings_n=3, curl_roll=sgn * 0.18, smooth_mode="smooth",
        )
        # Feuille inférieure déployée
        ck.add_sculpted_veined_leaf(
            bm, uv,
            origin=Vector((-0.024, sgn * 0.162, 0.725)),
            angle_z=math.radians(sgn * 105.0),
            length=0.175, max_hw=0.066, peak_z=0.790, end_z=0.775,
            mat_idx=1, rings_n=3, curl_roll=sgn * -0.14, smooth_mode="smooth",
        )

    return ck.build_final_mesh_obj(
        "Head_MentheChill", bm,
        [mats["knit_stripe"], mats["mint_leaf"]],
        col, shading_mode="smooth",
    )


def _build_menthe_hat(mats, col):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # 0=beanie_stripe, 1=snow_white, 2=goggle_frame, 3=goggle_foam, 4=goggle_lens
    # Bonnet rayé posé haut (Z = 0.945 .. 1.185) — fermé en bas pour vue explosée!
    def eval_beanie(u, v):
        ang = 2.0 * math.pi * u
        ca, sa = math.cos(ang), math.sin(ang)
        z = 0.945 + 0.235 * v
        # Rebord bas légèrement plus épais puis dôme arrondi
        cuff = 0.015 if v < 0.26 else 0.0
        r = (0.195 + cuff) * math.cos(math.pi * 0.46 * max(0.0, (v - 0.12) / 0.88))
        r = max(0.028, r)
        return Vector((r * 0.96 * ca, r * 1.05 * sa, z))

    add_smooth_lathe(bm, uv, 12, 5, eval_beanie, mat_idx=0)

    # Gros pompon moelleux blanc au sommet (Z ~ 1.235)
    pom_c = Vector((-0.005, 0.0, 1.235))
    add_smooth_sphere(bm, uv, pom_c, (0.068, 0.068, 0.062), u_seg=6, v_seg=4, mat_idx=1)
    for k in range(3):
        a = math.radians(k * 120.0 + 30.0)
        add_smooth_sphere(bm, uv, pom_c + Vector((0.036 * math.cos(a), 0.036 * math.sin(a), 0.008)), (0.038, 0.038, 0.035), u_seg=5, v_seg=3, mat_idx=1)

    # Masque de ski monobloc continu courbé sur le front du bonnet (0 faces coplanaires -> 0 z-fighting!)
    def add_curved_goggle_slab(rad_front: float, rad_back: float, z_base: float, h_half: float, ang_max: float, mat_i: int):
        u_n = 8
        rings = []
        for iu in range(u_n + 1):
            t_u = iu / u_n
            ang = -ang_max + 2.0 * ang_max * t_u
            ca, sa = math.cos(ang), math.sin(ang)
            end_taper = math.sqrt(max(0.18, 1.0 - (abs(t_u - 0.5) * 1.90) ** 4))
            nose_dip = 0.024 * math.exp(-(ang / 0.22) ** 2)
            z_bot = z_base + nose_dip + (1.0 - end_taper) * 0.024
            z_top = z_base + 2.0 * h_half - (1.0 - end_taper) * 0.014
            z_mid = (z_bot + z_top) * 0.5
            hh = (z_top - z_bot) * 0.5
            r_mid = (rad_front + rad_back) * 0.5
            hr = (rad_front - rad_back) * 0.5
            ring_pts = [
                (r_mid + hr * 0.85, z_mid - hh * 0.85),
                (r_mid + hr, z_mid),
                (r_mid + hr * 0.85, z_mid + hh * 0.85),
                (r_mid - hr * 0.85, z_mid + hh * 0.85),
                (r_mid - hr, z_mid),
                (r_mid - hr * 0.85, z_mid - hh * 0.85),
            ]
            rings.append([bm.verts.new(Vector((rr * ca, rr * 1.05 * sa, zz))) for (rr, zz) in ring_pts])
        faces = []
        n_s = 6
        for iu in range(u_n):
            for s_i in range(n_s):
                sn = (s_i + 1) % n_s
                f = bm.faces.new((rings[iu][s_i], rings[iu + 1][s_i], rings[iu + 1][sn], rings[iu][sn]))
                f.material_index = mat_i
                f.smooth = True
                f.loops[0][uv].uv = (iu / u_n, s_i / n_s)
                f.loops[1][uv].uv = ((iu + 1) / u_n, s_i / n_s)
                f.loops[2][uv].uv = ((iu + 1) / u_n, (s_i + 1) / n_s)
                f.loops[3][uv].uv = (iu / u_n, (s_i + 1) / n_s)
                faces.append(f)
        for end_ring, sign_cap in ((rings[0], -1), (rings[-1], 1)):
            c_pt = sum((v.co for v in end_ring), Vector((0, 0, 0))) / n_s
            p_cap = bm.verts.new(c_pt + Vector((0, sign_cap * 0.004, 0)))
            for s_i in range(n_s):
                sn = (s_i + 1) % n_s
                f = bm.faces.new((p_cap, end_ring[sn], end_ring[s_i]) if sign_cap < 0 else (p_cap, end_ring[s_i], end_ring[sn]))
                f.material_index = mat_i
                f.smooth = True
                faces.append(f)
        ck.ensure_outward_normals(bm, faces)
        ck.assign_box_uv(uv, faces, scale=2.5)

    # Étagement net en Z et R (aucun plan coplanaire entre mousse, monture et verre!)
    add_curved_goggle_slab(0.212, 0.172, 1.000, 0.066, 0.72, mat_i=3)
    add_curved_goggle_slab(0.228, 0.192, 1.005, 0.060, 0.67, mat_i=2)
    add_curved_goggle_slab(0.238, 0.212, 1.016, 0.047, 0.59, mat_i=4)

    # Sangle blanche élastique faisant le tour du bonnet (2 demi-boucles lisses + boucles plastique derrière)
    strap_pts = []
    for k in range(9):
        a = math.radians(34.0 + k * (292.0 / 8.0))
        r = 0.200
        strap_pts.append((Vector((r * 0.96 * math.cos(a), r * 1.05 * math.sin(a), 1.032)), 0.014, 0.022))
    add_smooth_loft(bm, uv, strap_pts, segs=4, mat_idx=1)
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((-0.185, sgn * 0.068, 1.032)), (0.014, 0.024, 0.048), rot_euler=(0, 0, sgn * 0.35), bevel_w=0.003, segs=1, mat_idx=1)

    return ck.build_final_mesh_obj(
        "Hat_MentheChill", bm,
        [mats["beanie_stripe"], mats["snow_white"], mats["goggle_frame"], mats["goggle_foam"], mats["goggle_lens"]],
        col, shading_mode="smooth",
    )


def build_and_export_menthe_chill() -> dict:
    ck.reset_scene_clean()
    scene = bpy.context.scene
    col = ck.ensure_col("MentheChill")
    mats = _build_menthe_materials()

    organs = [
        _build_menthe_base(mats, col),
        _build_menthe_stem(mats, col),
        _build_menthe_limbs(mats, col),
        _build_menthe_core(mats, col),
        _build_menthe_head(mats, col),
        _build_menthe_hat(mats, col),
    ]

    out_dir = PILOT_DIR / "MentheChill"
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / "MentheChill_v4_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    # Bake 512x512 Cycles PBR par organe
    prep_info = {}
    all_src_mats = set()
    for ob in organs:
        prep_info[ob.name] = bev4.prepare_organ_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)

    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    baked_maps = {}
    with bev4._isolate_render_to(set(organs)):
        for ob in organs:
            baked_maps[ob.name] = bev4.bake_organ_maps(ob, "MentheChill", tex_dir, res=512)
    for ob in organs:
        bev4.rewire_single_pbr_material(ob, "MentheChill", baked_maps[ob.name])
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    ck.setup_world_sky(scene, strength=0.52)

    gameready_blend = out_dir / "MentheChill_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gameready_blend))

    combined_glb = out_dir / "MentheChill_v4_GameReady.glb"
    combined_bytes = bev4.export_glb_selection(organs, combined_glb)

    organ_glbs = {}
    for ob in organs:
        oglb = out_dir / "organs" / f"{ob.name}.glb"
        obytes = bev4.export_glb_selection([ob], oglb)
        organ_glbs[ob.name] = {"path": str(oglb), "bytes": obytes}

    # Portrait 512x512 transparent + Previews Blender avec bandeau permanent
    portrait_path = out_dir / "Portrait_MentheChill.png"
    render_portrait_512(organs, portrait_path, target_offset_z=0.0, cam_dist_mult=3.20)

    explode_offsets = {
        "Base": Vector((0.0, 0.0, 0.0)),
        "Stem": Vector((0.0, 0.0, 0.24)),
        "Limbs": Vector((0.0, 0.0, 0.28)),
        "Head": Vector((0.0, 0.0, 0.48)),
        "Core": Vector((0.0, 0.0, 0.68)),
        "Hat": Vector((0.0, 0.0, 0.96)),
    }
    previews = render_pilot_previews(
        "MentheChill", "Plante", organs, explode_offsets, PREVIEW_DIR, accent_rgb=(106, 230, 255)
    )

    # Round-trip GLB QA Roblox (et check topologique sur gameready blend avant vertex-split glTF)
    qa_blend = run_roblox_qa_check(organs, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(combined_glb))
    reimp = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    qa_report = run_roblox_qa_check(reimp, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    extents = bev4.mesh_world_extents(reimp)

    return {
        "species": "MentheChill",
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
        "sockets_studs": {
            "Base": {"Attach_Bottom": [0, 0, 0], "Attach_Top": [0, 1.0, 0]},
            "Stem": {"Attach_Bottom": [0, 1.0, 0], "Attach_Limbs": [0, 1.8, 0], "Attach_Top": [0, 2.4, 0], "Attach_Core": [0, 3.0, 0]},
            "Limbs": {"Attach_Center": [0, 1.8, 0]},
            "Core": {"Attach_Bottom": [0, 3.0, 0], "Muzzle": [0.95, 2.83, 0], "Muzzle_Core": [0.95, 2.83, 0]},
            "Head": {"Attach_Bottom": [0, 2.4, 0], "Attach_Hat": [0, 3.65, 0], "Orb_Top": [0, 4.75, 0]},
            "Hat": {"Attach_Bottom": [0, 3.65, 0]},
        },
    }


# ==============================================================================
# 2. PILOTE ZOMBIE : ZOMBIE INFIRMIER PATCH (17 os + 5 sous-meshes + Equip_MedicalPack)
# ==============================================================================

INFIRMIER_RIG_CFG = {
    "pelvis_z": 0.44,
    "chest_z": 0.78,
    "neck_z": 0.84,
    "head_top_z": 1.24,
    "hat_top_z": 1.36,
    "shoulder_y": 0.190,
    "elbow_z": 0.59,
    "hand_z": 0.42,
    "hip_y": 0.095,
    "knee_z": 0.25,
    "ankle_z": 0.095,
    "forward_lean_x": 0.015,
}


def _build_infirmier_materials() -> dict:
    mats = zk.build_fusion_a_materials("ZI", skin_tone="olive")
    mats["coat"] = ck.make_chiseled_skin_mat(
        "Mat_ZI_Coat", [(0.05, "#CBD6DC"), (0.50, "#EEF4F6"), (0.95, "#FAFCFD")],
        rough=0.40, sss=0.0, ao_str=0.40, bump_str=0.015,
    )
    mats["scrubs"] = ck.make_chiseled_skin_mat(
        "Mat_ZI_Scrubs", [(0.05, "#1E8EA0"), (0.50, "#34C8D8"), (0.95, "#5AE2EE")],
        rough=0.42, sss=0.0, ao_str=0.42, bump_str=0.016,
    )
    mats["gel"] = ck.make_pbr_gradient(
        "Mat_ZI_Gel", [(0.05, "#19C46C"), (0.55, "#4BFF9A"), (0.95, "#9CFFD0")],
        rough=0.14, sss=0.18, ao_str=0.18, coat=0.65,
    )
    mats["cross_red"] = ck.make_pbr_solid("Mat_ZI_CrossRed", "#FF3D50", rough=0.26, coat=0.20, ao_str=0.18)
    mats["harness"] = ck.make_pbr_solid("Mat_ZI_Harness", "#3D4754", rough=0.48, ao_str=0.38)
    mats["buckle"] = ck.make_pbr_metal("Mat_ZI_Buckle", "#7D8A99", rough=0.28, metal=0.75, coat=0.15)
    mats["mask"] = ck.make_pbr_solid("Mat_ZI_Mask", "#7CD4E6", rough=0.46, ao_str=0.28)
    mats["bandaid"] = make_bandaid_mat("Mat_ZI_Bandaid")
    mats["bandaid_pad"] = ck.make_pbr_solid("Mat_ZI_BandaidPad", "#F2CEAE", rough=0.46, ao_str=0.20)
    mats["pouch"] = ck.make_pbr_solid("Mat_ZI_Pouch", "#E0DCD2", rough=0.48, ao_str=0.34)
    mats["sole_mint"] = ck.make_sneaker_mat("Mat_ZI_SoleMint", "#4BFF9A", rough=0.24, coat=0.30, bump_str=0.02)
    return mats


def build_and_export_zombie_infirmier() -> dict:
    ck.reset_scene_clean()
    scene = bpy.context.scene
    root_col = ck.ensure_col("ZombieInfirmier")
    mats = _build_infirmier_materials()

    head_center = Vector((0.020, 0.0, 1.045))
    head_tilt = (math.radians(6.0), math.radians(3.0), math.radians(-2.0))
    head_rm = Euler(head_tilt, "XYZ").to_matrix()

    # ------------------------------------------------------------------
    # 1. Mesh_Head (crâne olive expressif + masque chirurgical sous le menton)
    # ------------------------------------------------------------------
    head_mats = [
        mats["skin"], mats["skin_dark"], mats["eye_white"], mats["eye_pupil"],
        mats["eye_glint"], mats["mouth_dark"], mats["teeth"], mats["tongue"],
        mats["mask"], mats["snow_white"] if "snow_white" in mats else mats["shirt"],
    ]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_loft(bm, uv, [(Vector((0.005, 0.0, 0.80)), 0.062, 0.060), (Vector((0.015, 0.0, 0.90)), 0.058, 0.056)], segs=6, mat_idx=0)
    zk.add_rounded_block_head(bm, uv, head_center, rx=0.168, ry=0.178, rz=0.180, tilt_euler=head_tilt, mat_idx=0)
    zk.add_zombie_face_features(
        bm, uv, head_center, head_rx=0.168, tilt_euler=head_tilt,
        eye_scale_l=1.18, eye_scale_r=0.95, squint_l=False, squint_r=False, tongue_out=True,
        mat_idx_map={
            "skin": 0, "skin_dark": 1, "eye_white": 2, "eye_pupil": 3,
            "eye_glint": 4, "mouth_dark": 5, "teeth": 6, "tongue": 7,
        },
    )
    # Masque chirurgical bleu descendu sous le menton + élastiques blancs collés aux joues
    mask_pts = []
    for k in range(7):
        a = math.radians(-58.0 + k * (116.0 / 6.0))
        r_m = 0.168
        p_m = head_center + (head_rm @ Vector((r_m * math.cos(a), r_m * math.sin(a), -0.145 + 0.024 * abs(math.sin(a)))))
        mask_pts.append((p_m, 0.022, 0.028))
    add_smooth_loft(bm, uv, mask_pts, segs=5, mat_idx=8)
    for side in (1.0, -1.0):
        strap_p = [
            head_center + (head_rm @ Vector((0.095, side * 0.146, -0.125))),
            head_center + (head_rm @ Vector((0.045, side * 0.170, -0.068))),
            head_center + (head_rm @ Vector((-0.010, side * 0.168, -0.015))),
        ]
        add_smooth_loft(bm, uv, [(p, 0.007, 0.007) for p in strap_p], segs=5, mat_idx=9)

    ob_head = ck.build_final_mesh_obj("Mesh_Head", bm, head_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 2. Mesh_Hat (calotte d'infirmier blanche penchée + croix rouge vive)
    # ------------------------------------------------------------------
    hat_mats = [mats["coat"], mats["cross_red"]]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    cap_rot = (math.radians(-14.0), math.radians(8.0), math.radians(-10.0))
    cap_rm = Euler(cap_rot, "XYZ").to_matrix()
    cap_orig = head_center + Vector((-0.005, -0.042, 0.168))

    def eval_cap(u, v):
        ang = 2.0 * math.pi * u
        r = 0.092 + 0.016 * v
        z = -0.025 + 0.095 * v
        return cap_orig + (cap_rm @ Vector((r * 0.94 * math.cos(ang), r * 1.04 * math.sin(ang), z)))

    add_smooth_lathe(bm, uv, 12, 3, eval_cap, mat_idx=0)
    # Rebord / couronne supérieure douce
    add_smooth_sphere(bm, uv, cap_orig + (cap_rm @ Vector((0.0, 0.0, 0.072))), (0.072, 0.078, 0.026), rot_euler=cap_rot, u_seg=8, v_seg=3, mat_idx=0)
    # Croix rouge bien visible devant (+X)
    cross_c = cap_orig + (cap_rm @ Vector((0.100, 0.0, 0.028)))
    add_smooth_box(bm, uv, cross_c, (0.018, 0.020, 0.060), rot_euler=cap_rot, bevel_w=0.002, segs=1, mat_idx=1)
    add_smooth_box(bm, uv, cross_c, (0.018, 0.060, 0.020), rot_euler=cap_rot, bevel_w=0.002, segs=1, mat_idx=1)

    ob_hat = ck.build_final_mesh_obj("Mesh_Hat", bm, hat_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 3. Mesh_Torso (blouse médicale + t-shirt turquoise + tache gel + ceinture à poches + harnais poitrine)
    # ------------------------------------------------------------------
    torso_mats = [mats["coat"], mats["scrubs"], mats["gel"], mats["harness"], mats["buckle"], mats["pouch"]]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # Bassin turquoise
    add_smooth_box(bm, uv, Vector((0.0, 0.0, 0.445)), (0.174, 0.246, 0.105), bevel_w=0.020, segs=1, mat_idx=1)
    # Blouse blanche boutonnée (torse arrondi)
    add_smooth_box(bm, uv, Vector((0.0, 0.0, 0.625)), (0.205, 0.295, 0.355), bevel_w=0.026, segs=1, mat_idx=0)
    # Col V montrant le col turquoise dessous
    add_smooth_box(bm, uv, Vector((0.065, 0.0, 0.784)), (0.097, 0.110, 0.065), bevel_w=0.012, segs=1, mat_idx=1)
    for sgn in (1.0, -1.0):
        add_smooth_box(bm, uv, Vector((0.096, sgn * 0.056, 0.750)), (0.024, 0.044, 0.105), rot_euler=(sgn * 0.30, -0.05, sgn * 0.12), bevel_w=0.005, segs=1, mat_idx=0)
        # Sangle harnais verticale devant (décalée nettement devant la blouse pour 0 z-fighting)
        add_smooth_box(bm, uv, Vector((0.101, sgn * 0.072, 0.658)), (0.016, 0.028, 0.272), bevel_w=0.004, segs=1, mat_idx=3)
    # Sangle poitrine horizontale devant les sangles verticales + boucle grise devant elle
    add_smooth_box(bm, uv, Vector((0.112, 0.0, 0.710)), (0.016, 0.176, 0.026), bevel_w=0.004, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, Vector((0.122, 0.0, 0.711)), (0.014, 0.042, 0.036), bevel_w=0.004, segs=1, mat_idx=4)
    # Tache de gel vert soin sur la poitrine gauche (+Y)
    add_smooth_sphere(bm, uv, Vector((0.106, 0.045, 0.620)), (0.012, 0.032, 0.036), u_seg=6, v_seg=4, mat_idx=2)
    # Ceinture utilitaire + boucle + 4 poches médicales (décalages nets 0 z-fighting)
    add_smooth_box(bm, uv, Vector((0.0, 0.0, 0.515)), (0.218, 0.312, 0.040), bevel_w=0.008, segs=1, mat_idx=3)
    add_smooth_box(bm, uv, Vector((0.117, 0.0, 0.516)), (0.016, 0.052, 0.046), bevel_w=0.005, segs=1, mat_idx=4)
    for sgn in (-1.0, 1.0):
        for py_off, px_off in ((0.088, 0.112), (0.148, 0.048)):
            add_smooth_box(bm, uv, Vector((px_off, sgn * py_off, 0.512)), (0.042, 0.052, 0.068), bevel_w=0.009, segs=1, mat_idx=5)

    ob_torso = ck.build_final_mesh_obj("Mesh_Torso", bm, torso_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 4. Mesh_Arms (manches courtes blouse + bras olive + pistolet-seringue D + pansement souriant G)
    # ------------------------------------------------------------------
    arms_mats = [mats["coat"], mats["skin"], mats["gel"], mats["scrubs"], mats["buckle"], mats["bandaid"], mats["bandaid_pad"], mats["eye_pupil"]]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")

    # Bras gauche (+Y) tient le GROS PANSEMENT souriant
    l_sh = Vector((0.006, 0.165, 0.755))
    l_el = Vector((0.032, 0.220, 0.605))
    l_wr = Vector((0.085, 0.235, 0.485))
    add_smooth_sphere(bm, uv, l_sh, (0.058, 0.052, 0.056), u_seg=6, v_seg=4, mat_idx=0)
    add_smooth_loft(bm, uv, [(l_sh, 0.054, 0.054), (l_sh.lerp(l_el, 0.68), 0.050, 0.050)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(l_sh.lerp(l_el, 0.58), 0.036, 0.036), (l_el, 0.035, 0.035), (l_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    zk.add_stylized_vinyl_hand(bm, uv, l_wr, side_sign=1.0, scale=0.88, mat_idx=1)
    # Pansement beige souriant dans main gauche (+Y) — décalage net entre pad et corps (0 z-fighting!)
    ba_c = l_wr + Vector((0.024, 0.015, 0.055))
    ba_rot = (math.radians(-18.0), math.radians(10.0), math.radians(18.0))
    ba_rm = Euler(ba_rot, "XYZ").to_matrix()
    add_smooth_box(bm, uv, ba_c, (0.026, 0.088, 0.235), rot_euler=ba_rot, bevel_w=0.010, segs=1, mat_idx=5)
    add_smooth_box(bm, uv, ba_c + (ba_rm @ Vector((0.014, 0.0, 0.0))), (0.012, 0.072, 0.082), rot_euler=ba_rot, bevel_w=0.004, segs=1, mat_idx=6)
    for ey_off in (-0.016, 0.016):
        add_smooth_sphere(bm, uv, ba_c + (ba_rm @ Vector((0.022, ey_off, 0.014))), (0.005, 0.006, 0.006), u_seg=5, v_seg=3, mat_idx=7)
    add_smooth_box(bm, uv, ba_c + (ba_rm @ Vector((0.022, 0.0, -0.008))), (0.005, 0.022, 0.006), rot_euler=ba_rot, bevel_w=0.001, segs=1, mat_idx=7)

    # Bras droit (-Y) tient le PISTOLET-SERINGUE cartoon
    r_sh = Vector((0.006, -0.165, 0.755))
    r_el = Vector((0.036, -0.220, 0.600))
    r_wr = Vector((0.105, -0.225, 0.485))
    add_smooth_sphere(bm, uv, r_sh, (0.058, 0.052, 0.056), u_seg=6, v_seg=4, mat_idx=0)
    add_smooth_loft(bm, uv, [(r_sh, 0.054, 0.054), (r_sh.lerp(r_el, 0.68), 0.050, 0.050)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(r_sh.lerp(r_el, 0.58), 0.036, 0.036), (r_el, 0.035, 0.035), (r_wr, 0.032, 0.032)], segs=6, mat_idx=1)
    zk.add_stylized_vinyl_hand(bm, uv, r_wr, side_sign=-1.0, scale=0.88, mat_idx=1)
    # Pistolet-seringue orienté vers l'avant (+X) — sections imbriquées sans faces coplanaires (0 z-fighting!)
    gun_c = r_wr + Vector((0.075, -0.015, 0.035))
    gun_rot = (0.0, math.radians(-14.0), 0.0)
    gun_rm = Euler(gun_rot, "XYZ").to_matrix()
    # Poignée blanche
    add_smooth_box(bm, uv, gun_c + (gun_rm @ Vector((-0.025, 0.0, -0.048))), (0.048, 0.034, 0.092), rot_euler=gun_rot, bevel_w=0.008, segs=1, mat_idx=0)
    # Corps seringue blanc + réservoir gel vert soin + anneaux turquoise + piston arrière + embout gris épais
    add_smooth_loft(bm, uv, [(gun_c + (gun_rm @ Vector((-0.085, 0, 0.010))), 0.046, 0.046), (gun_c + (gun_rm @ Vector((0.085, 0, 0.010))), 0.046, 0.046)], segs=6, mat_idx=0)
    add_smooth_loft(bm, uv, [(gun_c + (gun_rm @ Vector((-0.035, 0, 0.010))), 0.050, 0.050), (gun_c + (gun_rm @ Vector((0.050, 0, 0.010))), 0.050, 0.050)], segs=6, mat_idx=2)
    add_smooth_loft(bm, uv, [(gun_c + (gun_rm @ Vector((0.080, 0, 0.010))), 0.032, 0.032), (gun_c + (gun_rm @ Vector((0.118, 0, 0.010))), 0.028, 0.028)], segs=6, mat_idx=3)
    add_smooth_loft(bm, uv, [(gun_c + (gun_rm @ Vector((0.112, 0, 0.010))), 0.014, 0.014), (gun_c + (gun_rm @ Vector((0.205, 0, 0.010))), 0.012, 0.012)], segs=6, mat_idx=4)
    add_smooth_loft(bm, uv, [(gun_c + (gun_rm @ Vector((-0.074, 0, 0.010))), 0.016, 0.016), (gun_c + (gun_rm @ Vector((-0.135, 0, 0.010))), 0.016, 0.016)], segs=6, mat_idx=3)
    add_smooth_sphere(bm, uv, gun_c + (gun_rm @ Vector((-0.145, 0, 0.010))), (0.018, 0.034, 0.034), rot_euler=gun_rot, u_seg=6, v_seg=4, mat_idx=3)

    ob_arms = ck.build_final_mesh_obj("Mesh_Arms", bm, arms_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 5. Mesh_Legs (pantalon turquoise + genou déchiré D + pansement X G + baskets blanches semelle vert fluo)
    # ------------------------------------------------------------------
    legs_mats = [mats["scrubs"], mats["skin"], mats["bandaid"], mats["coat"], mats["sole_mint"]]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    for side in (1.0, -1.0):
        hy = side * 0.095
        leg_pts = [(Vector((0.0, hy, 0.43)), 0.072, 0.070), (Vector((0.012, hy, 0.26)), 0.064, 0.062), (Vector((0.004, hy, 0.11)), 0.058, 0.058)]
        add_smooth_loft(bm, uv, leg_pts, segs=6, mat_idx=0)
        if side < 0:
            # Genou droit (-Y) déchiré montrant la peau olive
            add_smooth_box(bm, uv, Vector((0.066, hy, 0.255)), (0.016, 0.048, 0.048), bevel_w=0.005, segs=1, mat_idx=1)
        else:
            # Genou gauche (+Y) gros pansement beige en croix X (décalés en X pour 0 z-fighting)
            for idx_x, ang_x in enumerate((math.radians(40.0), math.radians(-40.0))):
                add_smooth_box(bm, uv, Vector((0.064 + 0.004 * idx_x, hy, 0.255)), (0.014, 0.022, 0.068), rot_euler=(ang_x, 0.0, 0.0), bevel_w=0.004, segs=1, mat_idx=2)
        zk.add_zombie_sneaker(
            bm, uv, side_sign=side, y_center=hy, x_center=0.032, yaw_deg=10.0,
            mat_upper=3, mat_midsole=3, mat_accent=3, mat_lace=3, mat_outsole=4, scale=0.96,
        )
    ob_legs = ck.build_final_mesh_obj("Mesh_Legs", bm, legs_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 6. Equip_MedicalPack (sac dorsal séparable sur Chest + grand bocal cylindrique vert gel + tuyau rigide)
    # ------------------------------------------------------------------
    pack_mats = [mats["coat"], mats["harness"], mats["gel"], mats["scrubs"], mats["buckle"]]
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # Boîtier blanc dorsal
    add_smooth_box(bm, uv, Vector((-0.142, 0.0, 0.655)), (0.092, 0.210, 0.250), bevel_w=0.018, segs=1, mat_idx=0)
    # Bocal cylindrique vert fluo brillant (opaque peint) + bouchons turquoise (décalés sans cap coplanaire)
    add_smooth_loft(bm, uv, [(Vector((-0.215, 0.0, 0.565)), 0.062, 0.062), (Vector((-0.215, 0.0, 0.745)), 0.062, 0.062)], segs=6, mat_idx=2)
    add_smooth_loft(bm, uv, [(Vector((-0.215, 0.0, 0.545)), 0.068, 0.068), (Vector((-0.215, 0.0, 0.570)), 0.068, 0.068)], segs=6, mat_idx=3)
    add_smooth_loft(bm, uv, [(Vector((-0.215, 0.0, 0.740)), 0.068, 0.068), (Vector((-0.215, 0.0, 0.770)), 0.068, 0.068)], segs=6, mat_idx=3)
    # Petit tuyau rigide bouclant du bouchon haut vers le boîtier dorsal
    tube_pts = [
        (Vector((-0.215, 0.0, 0.764)), 0.014, 0.014),
        (Vector((-0.210, 0.0, 0.822)), 0.014, 0.014),
        (Vector((-0.165, 0.0, 0.822)), 0.014, 0.014),
        (Vector((-0.145, 0.0, 0.764)), 0.014, 0.014),
    ]
    add_smooth_loft(bm, uv, tube_pts, segs=5, mat_idx=4)
    # Sangles d'épaules reliant le sac au torse
    for sgn in (-1.0, 1.0):
        add_smooth_box(bm, uv, Vector((-0.052, sgn * 0.082, 0.790)), (0.145, 0.028, 0.022), bevel_w=0.004, segs=1, mat_idx=1)

    ob_pack = ck.build_final_mesh_obj("Equip_MedicalPack", bm, pack_mats, root_col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 7. Armature Canonique 17 Os (Root + 16 deform bones) & Skinning Propre
    # ------------------------------------------------------------------
    arm_obj = zk.build_zombie_armature("Rig_ZombieInfirmier", root_col, **INFIRMIER_RIG_CFG)
    parts = {
        "Mesh_Head": ob_head,
        "Mesh_Hat": ob_hat,
        "Mesh_Torso": ob_torso,
        "Mesh_Arms": ob_arms,
        "Mesh_Legs": ob_legs,
    }
    rig_report = zk.bind_zombie_meshes(arm_obj, parts, INFIRMIER_RIG_CFG)

    # Lie Equip_MedicalPack à 100% à l'os Chest
    ob_pack.vertex_groups.clear()
    vg_chest = ob_pack.vertex_groups.new(name="Chest")
    vg_chest.add([v.index for v in ob_pack.data.vertices], 1.0, "REPLACE")
    ob_pack.parent = arm_obj
    ob_pack.matrix_parent_inverse = arm_obj.matrix_world.inverted()
    amod = ob_pack.modifiers.new(name="Armature", type="ARMATURE")
    amod.object = arm_obj
    amod.use_vertex_groups = True

    # Garantir que la seringue (-Y, x>0.11 ou z<0.55) et le pansement (+Y, y>0.22) suivent 100% LowerArm
    vg_la_r = ob_arms.vertex_groups.get("LowerArm.R") or ob_arms.vertex_groups.new(name="LowerArm.R")
    vg_la_l = ob_arms.vertex_groups.get("LowerArm.L") or ob_arms.vertex_groups.new(name="LowerArm.L")
    vg_ua_r = ob_arms.vertex_groups.get("UpperArm.R")
    vg_ua_l = ob_arms.vertex_groups.get("UpperArm.L")
    for v in ob_arms.data.vertices:
        p = ob_arms.matrix_world @ v.co
        if p.y < -0.18 and (p.x > 0.08 or p.z < 0.56):
            if vg_ua_r:
                vg_ua_r.remove([v.index])
            vg_la_r.add([v.index], 1.0, "REPLACE")
        elif p.y > 0.18 and (p.x > 0.08 or p.z < 0.58):
            if vg_ua_l:
                vg_ua_l.remove([v.index])
            vg_la_l.add([v.index], 1.0, "REPLACE")

    all_meshes = list(parts.values()) + [ob_pack]
    rig_qa = zk.verify_rig_weights(arm_obj, all_meshes)

    out_dir = PILOT_DIR / "ZombieInfirmier"
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / "ZombieInfirmier_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    # Bake 512x512 Cycles PBR sur chaque mesh skinner
    all_src_mats = set()
    for ob in all_meshes:
        bez.prepare_skinned_part_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)

    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    baked_maps = {}
    with bev4._isolate_render_to(set(all_meshes)):
        for ob in all_meshes:
            orig_n = ob.name
            tag = orig_n.replace("Mesh_", "").replace("Equip_", "")
            ob.name = f"{tag}_ZombieInfirmier"
            try:
                bm_res = bev4.bake_organ_maps(ob, "ZombieInfirmier", tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, "ZombieInfirmier", bm_res)
                baked_maps[orig_n] = bm_res
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    ck.setup_world_sky(scene, strength=0.52)

    gr_blend = out_dir / "ZombieInfirmier_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gr_blend))

    glb_path = out_dir / "ZombieInfirmier_GameReady_Rigged.glb"
    glb_bytes = bez.export_skeletal_glb(arm_obj, all_meshes, glb_path)

    portrait_path = out_dir / "Portrait_ZombieInfirmier.png"
    render_portrait_512(all_meshes, portrait_path, target_offset_z=0.0, cam_dist_mult=3.20)

    explode_offsets = {
        "Mesh_Legs": Vector((0.0, 0.0, 0.0)),
        "Mesh_Torso": Vector((0.0, 0.0, 0.16)),
        "Mesh_Arms": Vector((0.0, 0.0, 0.16)),
        "Mesh_Head": Vector((0.0, 0.0, 0.34)),
        "Mesh_Hat": Vector((0.0, 0.0, 0.56)),
        "Equip_MedicalPack": Vector((-0.38, 0.0, 0.22)),
    }
    previews = render_pilot_previews(
        "ZombieInfirmier", "Zombie", all_meshes, explode_offsets, PREVIEW_DIR, accent_rgb=(75, 255, 154)
    )

    # Round-trip GLB QA Roblox
    qa_blend = run_roblox_qa_check(all_meshes, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    reimp_meshes = [
        o for o in bpy.context.scene.objects
        if o.type == "MESH" and not any("glTF_not_exported" in c.name for c in o.users_collection) and not o.name.startswith("Icosphere")
    ]
    reimp_arms = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    qa_report = run_roblox_qa_check(reimp_meshes, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    rt_rig = zk.verify_rig_weights(reimp_arms[0], reimp_meshes) if reimp_arms else {"pass": False}
    extents = bev4.mesh_world_extents(reimp_meshes)

    return {
        "species": "ZombieInfirmier",
        "type": "Zombie",
        "master_blend": str(master_blend),
        "gameready_blend": str(gr_blend),
        "glb_path": str(glb_path),
        "glb_bytes": glb_bytes,
        "portrait": str(portrait_path),
        "previews": previews,
        "bones_total": rt_rig.get("bones_total", 0),
        "rig_pass": rt_rig.get("pass", False),
        "extents": extents,
        "qa": qa_report,
    }


# ==============================================================================
# 3. PILOTE HERBE : PANIQUILLE (6 Pièces Séparées < 2 400 tris, ~2.30 studs)
# ==============================================================================

def _build_paniquille_materials() -> dict:
    return {
        "bulb": ck.make_chiseled_skin_mat(
            "Mat_PQ_Bulb", [(0.05, "#3BB634"), (0.45, "#5CE04A"), (0.90, "#8FF76D")],
            rough=0.28, sss=0.14, ao_str=0.42, bump_str=0.014,
        ),
        "leaf": ck.make_veined_foliage_mat(
            "Mat_PQ_Leaf", [(0.00, "#2A8F28"), (0.48, "#4ED144"), (0.92, "#86F068")],
            vein_hex="#A8FF82",
        ),
        "mound": ck.make_chiseled_skin_mat(
            "Mat_PQ_Mound", [(0.05, "#53351D"), (0.50, "#754C2C"), (0.95, "#94643E")],
            rough=0.62, sss=0.0, ao_str=0.48, bump_str=0.022,
        ),
        "bud": ck.make_chiseled_skin_mat(
            "Mat_PQ_Bud", [(0.05, "#D92278"), (0.50, "#FF4E9E"), (0.95, "#FF8BC2")],
            rough=0.22, sss=0.12, ao_str=0.30, bump_str=0.012,
        ),
        "eye_w": ck.make_pbr_solid("Mat_PQ_EyeW", "#FAFCFF", rough=0.08, coat=0.50, ao_str=0.10),
        "eye_p": ck.make_pbr_solid("Mat_PQ_EyeP", "#101418", rough=0.04, coat=1.0, ao_str=0.05),
        "brow": ck.make_pbr_solid("Mat_PQ_Brow", "#2B312B", rough=0.42, ao_str=0.25),
        "mouth_dark": ck.make_pbr_solid("Mat_PQ_MouthDark", "#36121C", rough=0.52, ao_str=0.30),
        "teeth": ck.make_pbr_solid("Mat_PQ_Teeth", "#FAF6EA", rough=0.16, coat=0.25, ao_str=0.15),
        "tongue": ck.make_pbr_solid("Mat_PQ_Tongue", "#FF68A4", rough=0.20, coat=0.45, ao_str=0.20),
    }


def build_and_export_paniquille() -> dict:
    ck.reset_scene_clean()
    scene = bpy.context.scene
    col = ck.ensure_col("Paniquille")
    mats = _build_paniquille_materials()

    # ------------------------------------------------------------------
    # 1. Roots_Mound (tertre terreau + petits cailloux + 5 grosses racines brunes posées à Z=0)
    # ------------------------------------------------------------------
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    def eval_mound(u, v):
        ang = 2.0 * math.pi * u
        r_max = 0.215 * (1.0 + 0.08 * math.cos(5.0 * ang))
        r = r_max * math.sin(math.pi * 0.5 * (1.0 - v * 0.65))
        return Vector((r * math.cos(ang), r * math.sin(ang), 0.000 + 0.082 * v))

    add_smooth_lathe(bm, uv, 10, 3, eval_mound, mat_idx=0)
    for ri in range(5):
        ang = math.radians(ri * 72.0 + 18.0)
        ca, sa = math.cos(ang), math.sin(ang)
        pts = [
            (Vector((0.085 * ca, 0.085 * sa, 0.082)), 0.036, 0.032),
            (Vector((0.180 * ca, 0.180 * sa, 0.052)), 0.026, 0.024),
            (Vector((0.265 * ca, 0.265 * sa, 0.014)), 0.014, 0.012),
        ]
        add_smooth_loft(bm, uv, pts, segs=5, mat_idx=0)
    # Petits cailloux doux sur le tertre
    for pa, pr, pz in ((0.6, 0.145, 0.062), (2.1, 0.155, 0.056), (4.2, 0.140, 0.065)):
        add_smooth_sphere(bm, uv, Vector((pr * math.cos(pa), pr * math.sin(pa), pz)), (0.018, 0.018, 0.014), u_seg=6, v_seg=4, mat_idx=0)
    ob_roots = ck.build_final_mesh_obj("Roots_Mound", bm, [mats["mound"]], col, shading_mode="smooth", ground_to_zero=True)

    # ------------------------------------------------------------------
    # 2. Body_Core (bulbe goutte lisse + 2 grands yeux asymétriques + sourcils ^ ^)
    # ------------------------------------------------------------------
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    def eval_bulb(u, v):
        ang = 2.0 * math.pi * u
        ca, sa = math.cos(ang), math.sin(ang)
        z = 0.065 + 0.360 * v
        bulb_r = 0.042 + 0.156 * (math.sin(math.pi * (0.14 + 0.84 * v)) ** 0.72) * (1.0 - 0.16 * (v ** 2.1))
        face_mask = max(0.0, 1.0 - max(0.0, ca) * 1.15)
        ribs = 1.0 + 0.036 * face_mask * math.cos(6.0 * ang)
        return Vector((bulb_r * ribs * ca, bulb_r * ribs * sa, z))

    add_smooth_lathe(bm, uv, 14, 6, eval_bulb, mat_idx=0)

    # Grands yeux asymétriques (oeil droit -Y plus grand ~1.22x!) + sourcils ^ ^ bien encastrés
    for side, er, ez_off in ((-1.0, 0.058, 0.008), (1.0, 0.046, -0.004)):
        ec = Vector((0.142, side * 0.064, 0.288 + ez_off))
        add_smooth_sphere(bm, uv, ec, (er * 0.78, er, er * 1.04), u_seg=8, v_seg=5, mat_idx=1)
        pc = ec + Vector((er * 0.62, -side * 0.006, 0.0))
        add_smooth_sphere(bm, uv, pc, (er * 0.26, er * 0.32, er * 0.32), u_seg=6, v_seg=4, mat_idx=2)
        add_smooth_sphere(bm, uv, pc + Vector((er * 0.20, side * 0.006, er * 0.14)), (0.006, 0.007, 0.007), u_seg=5, v_seg=4, mat_idx=1)
        add_smooth_box(
            bm, uv, ec + Vector((-0.022, side * 0.004, er + 0.008)), (0.044, 0.060, 0.016),
            rot_euler=(side * -0.32, 0.18, side * -0.26), bevel_w=0.004, segs=1, mat_idx=3,
        )
    ob_body = ck.build_final_mesh_obj("Body_Core", bm, [mats["bulb"], mats["eye_w"], mats["eye_p"], mats["brow"]], col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 3. Mouth_Jaw (grande bouche paniquée en O vertical + 2 dents arrondies + langue rose, tore fermé 0 couture)
    # ------------------------------------------------------------------
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    mc = Vector((0.182, 0.0, 0.172))
    add_smooth_sphere(bm, uv, mc + Vector((-0.014, 0.0, 0.0)), (0.036, 0.068, 0.080), u_seg=8, v_seg=5, mat_idx=1)
    def eval_lip_ring(u, v):
        ang = 2.0 * math.pi * u
        ta = 2.0 * math.pi * v
        ry = 0.072
        rz = 0.084
        r_tube = 0.016
        x_curve = -0.022 * (math.cos(ang) ** 2)
        return Vector((mc.x + x_curve + r_tube * math.cos(ta), mc.y + (ry + r_tube * math.sin(ta)) * math.cos(ang), mc.z + (rz + r_tube * math.sin(ta)) * math.sin(ang)))

    add_closed_torus(bm, uv, 14, 6, eval_lip_ring, mat_idx=0)
    for ty in (-0.018, 0.018):
        add_smooth_box(bm, uv, mc + Vector((0.010, ty, 0.052)), (0.014, 0.022, 0.022), bevel_w=0.005, segs=1, mat_idx=2)
    add_smooth_sphere(bm, uv, mc + Vector((0.012, 0.0, -0.044)), (0.028, 0.042, 0.022), u_seg=8, v_seg=5, mat_idx=3)
    ob_mouth = ck.build_final_mesh_obj("Mouth_Jaw", bm, [mats["bulb"], mats["mouth_dark"], mats["teeth"], mats["tongue"]], col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 4. Leaves_Crown (5 feuilles déployées vers l'extérieur + gros bourgeon tulipe rose)
    # ------------------------------------------------------------------
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_smooth_sphere(bm, uv, Vector((0.0, 0.0, 0.420)), (0.068, 0.068, 0.036), u_seg=8, v_seg=4, mat_idx=0)
    for fi in range(5):
        ang = math.radians(fi * 72.0)
        ck.add_sculpted_veined_leaf(
            bm, uv, origin=Vector((0.024 * math.cos(ang), 0.024 * math.sin(ang), 0.414 + 0.003 * fi)),
            angle_z=ang, length=0.226, max_hw=0.072, peak_z=0.525, end_z=0.495,
            mat_idx=0, rings_n=3, curl_roll=(0.10 if fi % 2 == 0 else -0.10), smooth_mode="smooth",
        )
    bud_c = Vector((0.0, 0.0, 0.552))
    add_smooth_sphere(bm, uv, bud_c, (0.068, 0.068, 0.090), u_seg=8, v_seg=5, mat_idx=1)
    for pi in range(3):
        pa = math.radians(pi * 120.0 + 30.0)
        pc, ps = math.cos(pa), math.sin(pa)
        p_pts = [
            (bud_c + Vector((0.028 * pc, 0.028 * ps, -0.056 + 0.003 * pi)), 0.026, 0.018),
            (bud_c + Vector((0.066 * pc, 0.066 * ps, 0.005 + 0.002 * pi)), 0.032, 0.018),
            (bud_c + Vector((0.042 * pc, 0.042 * ps, 0.084 + 0.002 * pi)), 0.014, 0.010),
        ]
        add_smooth_loft(bm, uv, p_pts, segs=5, mat_idx=1)
    ob_crown = ck.build_final_mesh_obj("Leaves_Crown", bm, [mats["leaf"], mats["bud"]], col, shading_mode="smooth")

    # ------------------------------------------------------------------
    # 5 & 6. Arms_Leaves_L (+Y) & Arms_Leaves_R (-Y) lisses en posture \o/
    # ------------------------------------------------------------------
    arms_obs = []
    for suffix, sgn in (("L", 1.0), ("R", -1.0)):
        bm = bmesh.new()
        uv = bm.loops.layers.uv.new("UVMap")
        sh = Vector((0.0, sgn * 0.140, 0.245))
        el = Vector((0.004, sgn * 0.222, 0.295))
        wr = Vector((0.008, sgn * 0.252, 0.365))
        add_smooth_loft(bm, uv, [(sh, 0.026, 0.026), (el, 0.023, 0.023), (wr, 0.021, 0.021)], segs=6, mat_idx=0)
        add_smooth_sphere(bm, uv, wr + Vector((0.0, sgn * 0.010, 0.044)), (0.022, 0.040, 0.054), rot_euler=(sgn * -0.22, 0, 0), u_seg=8, v_seg=5, mat_idx=0)
        add_smooth_sphere(bm, uv, wr + Vector((0.005, -sgn * 0.022, 0.030)), (0.015, 0.017, 0.022), rot_euler=(sgn * 0.40, 0, 0), u_seg=6, v_seg=4, mat_idx=0)
        arms_obs.append(ck.build_final_mesh_obj(f"Arms_Leaves_{suffix}", bm, [mats["bulb"]], col, shading_mode="smooth"))

    all_parts = [ob_roots, ob_body, ob_mouth, ob_crown] + arms_obs

    out_dir = PILOT_DIR / "Paniquille"
    out_dir.mkdir(parents=True, exist_ok=True)
    master_blend = out_dir / "Paniquille_master.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(master_blend))

    # Bake 512x512 Cycles PBR
    all_src_mats = set()
    for ob in all_parts:
        bev4.prepare_organ_for_bake(ob)
        for sl in ob.material_slots:
            if sl.material:
                all_src_mats.add(sl.material)

    bev4.pin_material_uvs(all_src_mats, uv_name="UVMap")
    bev4.configure_cycles_cpu(scene)
    tex_dir = out_dir / "textures"
    baked_maps = {}
    with bev4._isolate_render_to(set(all_parts)):
        for ob in all_parts:
            orig_n = ob.name
            ob.name = f"{orig_n.replace('_', '')}_Paniquille"
            try:
                bm_res = bev4.bake_organ_maps(ob, "Paniquille", tex_dir, res=512)
                bev4.rewire_single_pbr_material(ob, "Paniquille", bm_res)
                baked_maps[orig_n] = bm_res
            finally:
                ob.name = orig_n
    bev4.purge_unused_data()

    ck.setup_eevee_standard(scene, rx=860, ry=860)
    ck.setup_world_sky(scene, strength=0.52)

    gr_blend = out_dir / "Paniquille_gameready.blend"
    bpy.ops.wm.save_as_mainfile(filepath=str(gr_blend))

    glb_path = out_dir / "Paniquille_GameReady.glb"
    glb_bytes = bev4.export_glb_selection(all_parts, glb_path)

    portrait_path = out_dir / "Portrait_Paniquille.png"
    render_portrait_512(all_parts, portrait_path, target_offset_z=0.0, cam_dist_mult=3.65)

    explode_offsets = {
        "Roots_Mound": Vector((0.0, 0.0, 0.0)),
        "Body_Core": Vector((0.0, 0.0, 0.18)),
        "Mouth_Jaw": Vector((0.18, 0.0, 0.10)),
        "Leaves_Crown": Vector((0.0, 0.0, 0.42)),
        "Arms_Leaves_L": Vector((0.0, 0.20, 0.20)),
        "Arms_Leaves_R": Vector((0.0, -0.20, 0.20)),
    }
    previews = render_pilot_previews(
        "Paniquille", "Herbe", all_parts, explode_offsets, PREVIEW_DIR, accent_rgb=(134, 240, 104)
    )

    # Round-trip GLB QA Roblox
    qa_blend = run_roblox_qa_check(all_parts, merge_glTF_seams=False)
    ck.reset_scene_clean()
    bpy.ops.import_scene.gltf(filepath=str(glb_path))
    reimp = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    qa_report = run_roblox_qa_check(reimp, merge_glTF_seams=True)
    qa_report["blend_qa_pass"] = qa_blend["gates"]["all_10_pass"]
    extents = bev4.mesh_world_extents(reimp)

    return {
        "species": "Paniquille",
        "type": "Herbe",
        "master_blend": str(master_blend),
        "gameready_blend": str(gr_blend),
        "glb_path": str(glb_path),
        "glb_bytes": glb_bytes,
        "portrait": str(portrait_path),
        "previews": previews,
        "extents": extents,
        "qa": qa_report,
    }


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", choices=["all", "MentheChill", "ZombieInfirmier", "Paniquille"], default="all")
    args = parser.parse_args(argv)

    PILOT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)

    summary = {}
    if args.target in ("all", "MentheChill"):
        summary["MentheChill"] = build_and_export_menthe_chill()
    if args.target in ("all", "ZombieInfirmier"):
        summary["ZombieInfirmier"] = build_and_export_zombie_infirmier()
    if args.target in ("all", "Paniquille"):
        summary["Paniquille"] = build_and_export_paniquille()

    summary_path = PILOT_DIR / "build_pilot_summary.json"
    summary_path.write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print("PILOT_BUILD_SUMMARY:" + json.dumps({
        k: {
            "tris": v["qa"]["total_tris"],
            "qa_10_10": v["qa"]["gates"]["all_10_pass"],
            "errors": v["qa"]["errors"],
            "size_studs": v["extents"]["size_studs"],
            "min_m": v["extents"]["min_m"],
        }
        for k, v in summary.items()
    }, indent=2))

    if not all(v["qa"]["gates"]["all_10_pass"] for v in summary.values()):
        sys.exit(2)


if __name__ == "__main__":
    main()
