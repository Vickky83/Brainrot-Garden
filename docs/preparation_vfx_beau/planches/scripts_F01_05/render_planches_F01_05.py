"""
render_planches_F01_05.py — Rendu Blender 5.3 Headless des 6 Planches Comparatives M2 (F01-F05)
Passe _v2 / _v3 :
  - Zéro mention prématurée [RETENU] / (RETENU) dans les en-têtes (neutralité A vs B).
  - Chargement direct des vraies textures PNG finales (flipbooks 4x4, trails, sprites, icônes).
  - Refontes visuelles complètes : F01 traînée effilée, F02.1 flammes FB_CartoonFireBlast_4x4,
    F02.3 flaque translucide, F02.4 Toxique v3 sans brouillard, F02.5 Aimant double arc sinusoïdal,
    F02.6 Cristal ricochet + SP_PrismaticGlint, F02.7 Sonic 3-lignes + OignonPleureur larmes,
    F02.9 Rafflesia cône bulles sans chevauchement texte, F02.10 Lotus hexagone pétales +20%,
    F02.11 Piment 4 voisins N/S/E/O, F02.12 Bambou pierce=2, F02.13 MaisPopcorn 4 tirs + stun,
    F02.14 Dionee 1 sprite horizontal SP_ChompBiteArc + 4 crocs, F03 badges PNG + ChefMetal/Miroir/Fumee,
    F04 IC_CashSpark + BarilTox violet #732DB9, F05 contraste TELEGRAPHE + 3 étoiles + BossVignetteOverlay.

Exécution :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe" -b -P render_planches_F01_05.py
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector

OUT_DIR = r"c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau\planches"
TEX_ROOT = r"c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau\textures\finales"
os.makedirs(OUT_DIR, exist_ok=True)

FONT_PATH = r"C:\Windows\Fonts\segoeuib.ttf"
if not os.path.exists(FONT_PATH):
    FONT_PATH = r"C:\Windows\Fonts\arialbd.ttf"

LOADED_FONT = None
IMAGE_CACHE = {}


def tex_path(subpath):
    return os.path.join(TEX_ROOT, subpath)


def get_font():
    global LOADED_FONT
    if LOADED_FONT is None and os.path.exists(FONT_PATH):
        LOADED_FONT = bpy.data.fonts.load(FONT_PATH)
    return LOADED_FONT


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    global LOADED_FONT, IMAGE_CACHE
    LOADED_FONT = None
    IMAGE_CACHE = {}


def load_img(path):
    if path in IMAGE_CACHE:
        return IMAGE_CACHE[path]
    img = bpy.data.images.load(path, check_existing=True)
    img.alpha_mode = "STRAIGHT"
    IMAGE_CACHE[path] = img
    return img


def make_mat(name, color, roughness=0.55, metallic=0.0, emission=0.0, alpha=1.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    nodes.clear()

    out = nodes.new("ShaderNodeOutputMaterial")
    if emission > 0.0 and alpha >= 0.99:
        em = nodes.new("ShaderNodeEmission")
        em.inputs["Color"].default_value = (color[0], color[1], color[2], 1.0)
        em.inputs["Strength"].default_value = emission
        links.new(em.outputs["Emission"], out.inputs["Surface"])
    elif alpha < 0.99:
        mix = nodes.new("ShaderNodeMixShader")
        transp = nodes.new("ShaderNodeBsdfTransparent")
        if emission > 0.0:
            shader = nodes.new("ShaderNodeEmission")
            shader.inputs["Color"].default_value = (color[0], color[1], color[2], 1.0)
            shader.inputs["Strength"].default_value = emission
            links.new(shader.outputs["Emission"], mix.inputs[2])
        else:
            shader = nodes.new("ShaderNodeBsdfPrincipled")
            shader.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
            shader.inputs["Roughness"].default_value = roughness
            links.new(shader.outputs["BSDF"], mix.inputs[2])
        mix.inputs["Fac"].default_value = alpha
        links.new(transp.outputs["BSDF"], mix.inputs[1])
        links.new(mix.outputs["Shader"], out.inputs["Surface"])
        if hasattr(mat, "blend_method"):
            mat.blend_method = "BLEND"
    else:
        bsdf = nodes.new("ShaderNodeBsdfPrincipled")
        bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def make_tex_mat(name, img_path, tint=(1.0, 1.0, 1.0, 1.0), emission=1.8, alpha_mult=1.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    nodes.clear()

    out = nodes.new("ShaderNodeOutputMaterial")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = load_img(img_path)
    tex.extension = "CLIP"

    mix_col = nodes.new("ShaderNodeMixRGB")
    mix_col.blend_type = "MULTIPLY"
    mix_col.inputs["Fac"].default_value = 1.0
    mix_col.inputs["Color2"].default_value = (tint[0], tint[1], tint[2], 1.0)

    em = nodes.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = emission

    math_a = nodes.new("ShaderNodeMath")
    math_a.operation = "MULTIPLY"
    math_a.inputs[1].default_value = alpha_mult

    transp = nodes.new("ShaderNodeBsdfTransparent")
    mix_sh = nodes.new("ShaderNodeMixShader")

    links.new(tex.outputs["Color"], mix_col.inputs["Color1"])
    links.new(mix_col.outputs["Color"], em.inputs["Color"])
    links.new(tex.outputs["Alpha"], math_a.inputs[0])
    links.new(math_a.outputs["Value"], mix_sh.inputs["Fac"])
    links.new(transp.outputs["BSDF"], mix_sh.inputs[1])
    links.new(em.outputs["Emission"], mix_sh.inputs[2])
    links.new(mix_sh.outputs["Shader"], out.inputs["Surface"])

    if hasattr(mat, "blend_method"):
        mat.blend_method = "BLEND"
    return mat


def add_sprite_quad(
    name,
    loc,
    size_xy,
    img_path,
    tint=(1.0, 1.0, 1.0, 1.0),
    rot=(math.radians(78), 0, 0),
    emission=1.8,
    alpha_mult=1.0,
    grid4x4_cell=None,
    parent=None,
    flip_x=False,
):
    w, h = size_xy[0] * 0.5, size_xy[1] * 0.5
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm = bmesh.new()
    v0 = bm.verts.new((-w, -h, 0.0))
    v1 = bm.verts.new((w, -h, 0.0))
    v2 = bm.verts.new((w, h, 0.0))
    v3 = bm.verts.new((-w, h, 0.0))
    face = bm.faces.new((v0, v1, v2, v3))
    uv_layer = bm.loops.layers.uv.new("UVMap")

    if grid4x4_cell is not None:
        col, row = grid4x4_cell
        u0 = col * 0.25 + 0.005
        u1 = (col + 1) * 0.25 - 0.005
        v_top = 1.0 - row * 0.25 - 0.005
        v_bot = 1.0 - (row + 1) * 0.25 + 0.005
    else:
        u0, u1 = 0.0, 1.0
        v_bot, v_top = 0.0, 1.0

    if flip_x:
        u0, u1 = u1, u0

    uvs = [(u0, v_bot), (u1, v_bot), (u1, v_top), (u0, v_top)]
    for loop, uv in zip(face.loops, uvs):
        loop[uv_layer].uv = uv

    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    obj.location = loc
    obj.rotation_euler = rot
    obj.visible_shadow = False
    mat = make_tex_mat(f"{name}_Mat", img_path, tint=tint, emission=emission, alpha_mult=alpha_mult)
    obj.data.materials.append(mat)
    bpy.context.collection.objects.link(obj)
    if parent:
        obj.parent = parent
    return obj


def add_curved_ribbon(
    name,
    points,
    width_start,
    width_end,
    img_path,
    tint=(1.0, 1.0, 1.0, 1.0),
    emission=1.9,
    alpha_mult=0.9,
    normal_vec=(0, -1, 0.35),
):
    """Construit un ruban/traînée fuselé et texturé le long d'une polyligne 3D."""
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")
    nrm = Vector(normal_vec).normalized()
    n = len(points)
    ring_verts = []

    for i, pt in enumerate(points):
        t = i / max(1, n - 1)
        p = Vector(pt)
        if i == 0:
            tang = (Vector(points[1]) - p).normalized()
        elif i == n - 1:
            tang = (p - Vector(points[i - 1])).normalized()
        else:
            tang = (Vector(points[i + 1]) - Vector(points[i - 1])).normalized()
        side = tang.cross(nrm)
        if side.length < 1e-4:
            side = Vector((0, 0, 1))
        else:
            side.normalize()
        half_w = (width_start * (1.0 - t) + width_end * t) * 0.5
        va = bm.verts.new(p - side * half_w)
        vb = bm.verts.new(p + side * half_w)
        ring_verts.append((va, vb, t))

    for i in range(n - 1):
        va0, vb0, t0 = ring_verts[i]
        va1, vb1, t1 = ring_verts[i + 1]
        f = bm.faces.new((va0, va1, vb1, vb0))
        uvs = [(t0, 0.0), (t1, 0.0), (t1, 1.0), (t0, 1.0)]
        for loop, uv in zip(f.loops, uvs):
            loop[uv_layer].uv = uv

    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.visible_shadow = False
    mat = make_tex_mat(f"{name}_Mat", img_path, tint=tint, emission=emission, alpha_mult=alpha_mult)
    obj.data.materials.append(mat)
    bpy.context.collection.objects.link(obj)
    return obj


def add_box(name, loc, scale, mat, rot=(0, 0, 0), parent=None, shadow=True):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.visible_shadow = shadow
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def add_cyl(name, loc, radius, depth, mat, rot=(0, 0, 0), verts=24, parent=None, shadow=True):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.visible_shadow = shadow
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def add_sphere(name, loc, radius, mat, scale=(1, 1, 1), segs=18, parent=None, shadow=True):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=12, radius=radius, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.visible_shadow = shadow
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def add_cone(name, loc, r1, r2, depth, mat, rot=(0, 0, 0), verts=6, parent=None, shadow=True):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, radius2=r2, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.visible_shadow = shadow
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    return obj


def add_ring(name, loc, r_outer, thickness, mat, rot=(0, 0, 0), segs=32):
    bpy.ops.mesh.primitive_torus_add(
        major_segments=segs,
        minor_segments=10,
        major_radius=r_outer,
        minor_radius=thickness,
        location=loc,
        rotation=rot,
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = (1.0, 1.0, 0.25)
    obj.visible_shadow = False
    obj.data.materials.append(mat)
    return obj


def add_hex_petal_ring(name, loc, r_outer, mat_p, mat_s):
    for i in range(6):
        ang = i * (math.pi / 3.0)
        px = loc[0] + math.cos(ang) * r_outer * 0.85
        py = loc[1] + math.sin(ang) * r_outer * 0.85
        add_box(
            f"{name}_P{i}",
            (px, py, loc[2]),
            (r_outer * 0.72, 0.16, 0.04),
            mat_p if i % 2 == 0 else mat_s,
            rot=(0, 0, ang + math.pi * 0.5),
            shadow=False,
        )


def add_text_3d(name, text_str, loc, size, mat, align_x="CENTER", rot=(0, 0, 0), parent=None):
    curve = bpy.data.curves.new(name=name + "_Curve", type="FONT")
    curve.body = text_str
    curve.size = size
    curve.align_x = align_x
    curve.align_y = "CENTER"
    font = get_font()
    if font:
        curve.font = font
    obj = bpy.data.objects.new(name, curve)
    obj.location = loc
    obj.rotation_euler = rot
    obj.visible_shadow = False
    obj.data.materials.append(mat)
    bpy.context.collection.objects.link(obj)
    if parent:
        obj.parent = parent
    return obj


def setup_world_and_camera(cam_loc=(0, -14.5, 6.8), target=(0, 0, 1.2), ortho_scale=15.0):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 720
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 32

    world = bpy.data.worlds.new("BG_World")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.075, 0.115, 0.165, 1.0)
        bg.inputs[1].default_value = 1.0

    key_data = bpy.data.lights.new("KeyLight", type="SUN")
    key_data.energy = 3.2
    key_obj = bpy.data.objects.new("KeyLight", key_data)
    key_obj.rotation_euler = (math.radians(48), math.radians(15), math.radians(-28))
    bpy.context.collection.objects.link(key_obj)

    fill_data = bpy.data.lights.new("FillLight", type="AREA")
    fill_data.energy = 120.0
    fill_data.size = 18.0
    fill_obj = bpy.data.objects.new("FillLight", fill_data)
    fill_obj.location = (0, -12, 10)
    fill_obj.rotation_euler = (math.radians(55), 0, 0)
    bpy.context.collection.objects.link(fill_obj)

    cam_data = bpy.data.cameras.new("MainCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ortho_scale
    cam_obj = bpy.data.objects.new("MainCam", cam_data)
    cam_obj.location = cam_loc
    direction = Vector(target) - Vector(cam_loc)
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(cam_obj)
    scene.camera = cam_obj
    return cam_obj


def add_mobile_safe_overlay(cam_obj, title_text, subtitle_text, ortho_scale=15.0, boss_vignette=False):
    w = ortho_scale
    h = ortho_scale * (720.0 / 1600.0)
    d = -2.0

    m_hud_bg = make_mat("HUD_Bg", (0.11, 0.17, 0.24, 1.0), emission=0.85, alpha=0.88)
    m_hud_gold = make_mat("HUD_Gold", (1.0, 0.85, 0.34, 1.0), emission=1.1, alpha=0.92)
    m_hud_green = make_mat("HUD_Green", (0.29, 0.78, 0.32, 1.0), emission=1.0, alpha=0.92)
    m_hud_cyan = make_mat("HUD_Cyan", (0.30, 0.88, 1.0, 1.0), emission=1.3, alpha=0.75)
    m_txt_w = make_mat("TXT_White", (0.96, 0.98, 1.0, 1.0), emission=1.5)
    m_txt_g = make_mat("TXT_Gold", (1.0, 0.86, 0.35, 1.0), emission=1.5)
    m_txt_dark = make_mat("TXT_Dark", (0.12, 0.15, 0.18, 1.0), emission=1.0)
    m_div = make_mat("HUD_Div", (0.66, 0.74, 0.77, 1.0), emission=1.0, alpha=0.75)

    # Preview BossVignetteOverlay (Transparency >= 0.76 -> alpha <= 0.24 sur bordure HUD)
    if boss_vignette:
        m_vig_p = make_mat("BossVigPurple", (0.65, 0.29, 1.0, 1.0), emission=1.1, alpha=0.14)
        m_vig_a = make_mat("BossVigAmber", (1.0, 0.55, 0.16, 1.0), emission=1.1, alpha=0.12)
        add_box("Vig_L", (-w * 0.47, 0, d - 0.05), (w * 0.06, h * 0.98, 0.01), m_vig_p, parent=cam_obj, shadow=False)
        add_box("Vig_R", (w * 0.47, 0, d - 0.05), (w * 0.06, h * 0.98, 0.01), m_vig_p, parent=cam_obj, shadow=False)
        add_box("Vig_T", (0, h * 0.47, d - 0.05), (w * 0.88, h * 0.06, 0.01), m_vig_a, parent=cam_obj, shadow=False)
        add_box("Vig_B", (0, -h * 0.47, d - 0.05), (w * 0.88, h * 0.06, 0.01), m_vig_a, parent=cam_obj, shadow=False)
        add_text_3d(
            "Vig_Tag",
            "BossVignetteOverlay (Transp >= 0.76 Eleve / >= 0.86 Leger)",
            (w * 0.485, h * 0.465, d + 0.02),
            h * 0.020,
            make_mat("VigTxt", (0.82, 0.58, 1.0, 1.0), emission=1.5),
            align_x="RIGHT",
            parent=cam_obj,
        )

    top_h = h * 0.115
    top_y = h * 0.5 - top_h * 0.5 - h * 0.018
    add_box("HUD_TopBar", (0, top_y, d), (w * 0.64, top_h, 0.02), m_hud_bg, parent=cam_obj, shadow=False)
    add_text_3d("HUD_Title", title_text, (0, top_y + top_h * 0.12, d + 0.02), h * 0.042, m_txt_g, parent=cam_obj)
    add_text_3d("HUD_Sub", subtitle_text, (0, top_y - h * 0.026, d + 0.02), h * 0.025, m_txt_w, parent=cam_obj)

    add_text_3d(
        "HUD_SafeTag",
        "MOBILE 800x360 SAFE FRAME  |  0 OCCLUSION",
        (-w * 0.485, h * 0.465, d + 0.02),
        h * 0.022,
        m_hud_cyan,
        align_x="LEFT",
        parent=cam_obj,
    )

    btn_s = h * 0.105
    bx_l = -w * 0.455
    for idx, lbl in enumerate(["LABO", "SHOP", "BONUS"]):
        by = h * 0.18 - idx * (btn_s * 1.25)
        mat = m_hud_gold if idx == 2 else m_hud_bg
        tmat = m_txt_dark if idx == 2 else m_txt_w
        add_box(f"HUD_BtnL_{idx}", (bx_l, by, d), (btn_s * 1.15, btn_s, 0.02), mat, parent=cam_obj, shadow=False)
        add_text_3d(f"HUD_BtnLT_{idx}", lbl, (bx_l, by, d + 0.02), h * 0.022, tmat, parent=cam_obj)

    bx_r = w * 0.455
    add_box("HUD_MenuR", (bx_r, h * 0.18, d), (btn_s * 1.15, btn_s, 0.02), m_hud_bg, parent=cam_obj, shadow=False)
    add_text_3d("HUD_MenuRT", "MENU", (bx_r, h * 0.18, d + 0.02), h * 0.022, m_txt_w, parent=cam_obj)
    add_box("HUD_WaveBtn", (bx_r - w * 0.02, -h * 0.36, d), (w * 0.13, h * 0.095, 0.02), m_hud_green, parent=cam_obj, shadow=False)
    add_text_3d("HUD_WaveBtnT", "VAGUE", (bx_r - w * 0.02, -h * 0.36, d + 0.02), h * 0.025, m_txt_w, parent=cam_obj)

    hb_h = h * 0.125
    hb_y = -h * 0.5 + hb_h * 0.5 + h * 0.02
    add_box("HUD_Hotbar", (0, hb_y, d), (w * 0.52, hb_h, 0.02), m_hud_bg, parent=cam_obj, shadow=False)
    for slot_i in range(5):
        sx = (slot_i - 2) * (w * 0.088)
        smat = m_hud_gold if slot_i == 1 else m_hud_bg
        add_box(f"HUD_Slot_{slot_i}", (sx, hb_y, d + 0.01), (w * 0.072, hb_h * 0.78, 0.02), smat, parent=cam_obj, shadow=False)

    add_box("HUD_RailT", (0, h * 0.494, d), (w * 0.99, h * 0.008, 0.01), m_hud_cyan, parent=cam_obj, shadow=False)
    add_box("HUD_RailB", (0, -h * 0.494, d), (w * 0.99, h * 0.008, 0.01), m_hud_cyan, parent=cam_obj, shadow=False)
    add_box("HUD_RailL", (-w * 0.496, 0, d), (w * 0.004, h * 0.99, 0.01), m_hud_cyan, parent=cam_obj, shadow=False)
    add_box("HUD_RailR", (w * 0.496, 0, d), (w * 0.004, h * 0.99, 0.01), m_hud_cyan, parent=cam_obj, shadow=False)
    return m_div


def build_lawn_strip(center_x, center_y, tiles_x=6, tiles_y=2, tile_size=1.35):
    m_g1 = make_mat("Grass1", (0.24, 0.55, 0.22, 1.0), roughness=0.8)
    m_g2 = make_mat("Grass2", (0.30, 0.64, 0.27, 1.0), roughness=0.8)
    for ix in range(tiles_x):
        for iy in range(tiles_y):
            tx = center_x + (ix - (tiles_x - 1) * 0.5) * tile_size
            ty = center_y + (iy - (tiles_y - 1) * 0.5) * tile_size
            mat = m_g1 if (ix + iy) % 2 == 0 else m_g2
            add_box(f"Tile_{ix}_{iy}", (tx, ty, -0.05), (tile_size * 0.97, tile_size * 0.97, 0.1), mat)


def build_plant_proxy(name, pos, body_col, accent_col, scale=1.0, style="shooter"):
    x, y, z = pos
    m_pot = make_mat(f"{name}_Pot", (0.58, 0.36, 0.22, 1.0), roughness=0.6)
    m_stem = make_mat(f"{name}_Stem", (0.22, 0.68, 0.26, 1.0), roughness=0.5)
    m_body = make_mat(f"{name}_Body", body_col, roughness=0.4)
    m_acc = make_mat(f"{name}_Acc", accent_col, roughness=0.35, emission=0.3)

    add_cyl(f"{name}_Base", (x, y, z + 0.22 * scale), 0.38 * scale, 0.44 * scale, m_pot)
    add_cyl(f"{name}_Stem", (x, y, z + 0.62 * scale), 0.12 * scale, 0.48 * scale, m_stem)
    add_sphere(f"{name}_Core", (x, y, z + 1.02 * scale), 0.36 * scale, m_body, (1.1, 0.95, 1.0))

    if style == "champi":
        add_cone(f"{name}_Hat", (x, y, z + 1.38 * scale), 0.56 * scale, 0.18 * scale, 0.34 * scale, m_acc, verts=12)
        add_cyl(f"{name}_CanL", (x + 0.32 * scale, y - 0.24 * scale, z + 0.95 * scale), 0.09 * scale, 0.42 * scale, m_acc, (0, math.pi * 0.5, 0))
    elif style == "sniper":
        add_cyl(f"{name}_Barrel", (x + 0.58 * scale, y, z + 1.04 * scale), 0.06 * scale, 0.85 * scale, m_acc, (0, math.pi * 0.5, 0))
    elif style == "dionee":
        add_sphere(f"{name}_Jaw", (x + 0.15 * scale, y, z + 1.15 * scale), 0.38 * scale, m_body, (1.3, 1.0, 0.75))
    elif style == "lotus":
        for p_i in range(4):
            ang = p_i * (math.pi * 0.5) + 0.4
            add_cone(f"{name}_Pet{p_i}", (x + math.cos(ang) * 0.25 * scale, y + math.sin(ang) * 0.25 * scale, z + 1.25 * scale), 0.20 * scale, 0.03 * scale, 0.34 * scale, m_acc, verts=5)
    elif style == "piment":
        add_cone(f"{name}_Pod", (x + 0.12 * scale, y, z + 1.12 * scale), 0.28 * scale, 0.06 * scale, 0.65 * scale, m_body, (0, math.radians(65), 0), verts=10)
    else:
        add_cyl(f"{name}_Snout", (x + 0.38 * scale, y, z + 1.04 * scale), 0.16 * scale, 0.34 * scale, m_acc, (0, math.pi * 0.5, 0))


def build_zombie_proxy(
    name,
    pos,
    skin_col=(0.45, 0.72, 0.42, 1.0),
    outfit_col=(0.25, 0.30, 0.40, 1.0),
    scale=1.0,
    shield=False,
    cone=False,
    boss=False,
    titan=False,
    pot=False,
    mirror=False,
    ninja=False,
):
    x, y, z = pos
    m_skin = make_mat(f"{name}_Skin", skin_col, roughness=0.55)
    m_cloth = make_mat(f"{name}_Cloth", outfit_col, roughness=0.6)
    add_box(f"{name}_Legs", (x, y, z + 0.35 * scale), (0.28 * scale, 0.36 * scale, 0.70 * scale), m_cloth)
    add_box(f"{name}_Torso", (x, y, z + 0.92 * scale), (0.34 * scale, 0.52 * scale, 0.55 * scale), m_cloth)
    add_sphere(f"{name}_Head", (x - 0.05 * scale, y, z + 1.42 * scale), 0.28 * scale, m_skin)
    add_box(f"{name}_ArmL", (x - 0.35 * scale, y - 0.28 * scale, z + 1.00 * scale), (0.50 * scale, 0.14 * scale, 0.14 * scale), m_skin)

    if shield:
        m_sh = make_mat(f"{name}_Shield", (0.25, 0.78, 0.96, 1.0), roughness=0.3, metallic=0.6)
        add_box(f"{name}_FrontShield", (x - 0.45 * scale, y, z + 0.88 * scale), (0.10 * scale, 0.68 * scale, 0.98 * scale), m_sh)
    if cone:
        m_cone = make_mat(f"{name}_Cone", (0.98, 0.52, 0.12, 1.0), roughness=0.45)
        add_cone(f"{name}_ConeHat", (x - 0.05 * scale, y, z + 1.82 * scale), 0.26 * scale, 0.05 * scale, 0.45 * scale, m_cone, verts=12)
    if pot:
        m_pot = make_mat(f"{name}_PotMetal", (0.68, 0.76, 0.86, 1.0), roughness=0.22, metallic=0.88)
        add_cyl(f"{name}_ChefPot", (x - 0.05 * scale, y, z + 1.66 * scale), 0.32 * scale, 0.30 * scale, m_pot)
    if mirror:
        m_mir = make_mat(f"{name}_Mir", (0.64, 0.95, 1.0, 1.0), roughness=0.12, metallic=0.85, emission=0.4)
        add_box(f"{name}_MirShield", (x - 0.42 * scale, y, z + 0.92 * scale), (0.08 * scale, 0.62 * scale, 0.86 * scale), m_mir)
    if ninja:
        m_nin = make_mat(f"{name}_Ninja", (0.36, 0.28, 0.52, 1.0), roughness=0.5)
        add_cyl(f"{name}_Band", (x - 0.05 * scale, y, z + 1.50 * scale), 0.30 * scale, 0.12 * scale, m_nin)
    if boss:
        m_crown = make_mat(f"{name}_Crown", (0.65, 0.28, 1.0, 1.0), emission=1.2)
        add_cone(f"{name}_BossHornL", (x - 0.05 * scale, y - 0.24 * scale, z + 1.75 * scale), 0.10 * scale, 0.02 * scale, 0.35 * scale, m_crown)
        add_cone(f"{name}_BossHornR", (x - 0.05 * scale, y + 0.24 * scale, z + 1.75 * scale), 0.10 * scale, 0.02 * scale, 0.35 * scale, m_crown)
    if titan:
        m_helm = make_mat(f"{name}_Helm", (1.0, 0.66, 0.14, 1.0), roughness=0.35)
        add_sphere(f"{name}_HardHat", (x - 0.05 * scale, y, z + 1.56 * scale), 0.32 * scale, m_helm, (1.1, 1.1, 0.6))
        m_drill = make_mat(f"{name}_Drill", (0.35, 0.38, 0.42, 1.0), metallic=0.8)
        add_cone(f"{name}_Hammer", (x - 0.65 * scale, y, z + 0.72 * scale), 0.20 * scale, 0.04 * scale, 0.90 * scale, m_drill, (0, math.pi, 0))


def add_panel_header(title, x_center, y_top, z_pos, accent_col):
    m_bg = make_mat(f"HdrBg_{title}", (0.14, 0.21, 0.29, 1.0), emission=0.85)
    m_txt = make_mat(f"HdrTxt_{title}", accent_col, emission=1.6)
    add_box(f"HdrPlate_{title}", (x_center, y_top, z_pos - 0.05), (5.2, 0.08, 0.50), m_bg, shadow=False)
    add_text_3d(f"HdrLabel_{title}", title, (x_center, y_top - 0.06, z_pos - 0.03), 0.24, m_txt, rot=(math.radians(78), 0, 0))


def add_label_pill(name, text_str, loc, size, txt_col, bg_width=3.2, bg_height=0.34, rot=(math.radians(78), 0, 0)):
    m_bg = make_mat(name + "_Bg", (0.09, 0.13, 0.19, 1.0), emission=0.85, alpha=0.92)
    m_txt = make_mat(name + "_Txt", txt_col, emission=1.6)
    add_box(name + "_Plate", (loc[0], loc[1] + 0.04, loc[2] - 0.02), (bg_width, 0.05, bg_height), m_bg, rot=(rot[0] - math.radians(90), 0, 0), shadow=False)
    add_text_3d(name + "_Label", text_str, loc, size, m_txt, rot=rot)


# ==============================================================================
# PLANCHE 1 : F01 — Tir normal de plante (Traînée effilée + textures réelles)
# ==============================================================================
def render_planche_f01():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -13.2, 5.2), target=(0, 0, 0.9), ortho_scale=15.5)
    add_mobile_safe_overlay(cam, "F01 — TIR NORMAL DE PLANTE", "0 ShockRing sur H  |  0 Shake  |  0 Highlight  |  Comparatif A vs B", ortho_scale=15.5)

    m_green = (0.35, 1.0, 0.31, 1.0)
    m_white = (1.0, 1.0, 1.0, 1.0)
    m_div = make_mat("DivF01", (0.65, 0.75, 0.80, 1.0), emission=0.9)
    add_box("CenterDiv", (0, 0, 0.8), (0.06, 4.0, 2.2), m_div, shadow=False)

    for side_idx, (cx, label, is_b) in enumerate([(-3.6, "AGENT A : FIDELE AMELIORE", False), (3.6, "AGENT B : DIRECTIONNEL GW2", True)]):
        build_lawn_strip(cx, 0.0, tiles_x=5, tiles_y=2, tile_size=1.28)
        add_panel_header(label, cx, -1.6, 2.75, (0.45, 0.9, 1.0, 1.0) if not is_b else (1.0, 0.85, 0.34, 1.0))

        px = cx - 2.1
        zx = cx + 2.0
        build_plant_proxy(f"Pisto_{side_idx}", (px, 0, 0), (0.28, 0.88, 0.25, 1.0), m_green, scale=0.95)
        build_zombie_proxy(f"Zom_{side_idx}", (zx, 0, 0), scale=0.95)

        # Muzzle Flash : vrai flipbook FB_MuzzleStar_4x4 + aiguilles SP_ShardDiamond
        add_sprite_quad(f"MuzStar_{side_idx}", (px + 0.72, -0.08, 1.04), (0.95 if is_b else 0.75, 0.95 if is_b else 0.75), tex_path("flipbooks/FB_MuzzleStar_4x4.png"), tint=m_green, grid4x4_cell=(1, 1), emission=2.2)
        if is_b:
            for k in range(3):
                add_sprite_quad(f"MuzNeed_{side_idx}_{k}", (px + 1.15 + k * 0.14, -0.10, 0.92 + k * 0.12), (0.36, 0.24), tex_path("sprites/SP_ShardDiamond.png"), tint=m_white, emission=2.3)

        # Traînée fuselée translucide TR_CleanStreak (WidthScale 1.0 -> 0, zéro gros tube opaque!)
        pts = [(px + 1.15 + t * 1.95, -0.05, 1.04) for t in [0.0, 0.25, 0.5, 0.75, 1.0]]
        add_curved_ribbon(f"Streak_{side_idx}", pts, 0.10, 0.44 if is_b else 0.36, tex_path("trails/TR_CleanStreak.png"), tint=m_green, emission=2.0, alpha_mult=0.72)
        if is_b:
            add_curved_ribbon(f"StreakCore_{side_idx}", pts[1:], 0.04, 0.18, tex_path("trails/TR_CleanStreak.png"), tint=m_white, emission=2.5, alpha_mult=0.88)
        add_sphere(f"Pea_{side_idx}", (px + 3.12, 0, 1.04), 0.17, make_mat(f"PeaM_{side_idx}", m_green, emission=1.9), shadow=False)

        # Impact "H" : FB_PeaPop_4x4 + SP_ShockStarburst + SP_ShardDiamond (0 ShockRing!)
        add_sprite_quad(f"ImpPop_{side_idx}", (zx - 0.38, -0.12, 1.05), (1.10 if is_b else 0.85, 1.10 if is_b else 0.85), tex_path("flipbooks/FB_PeaPop_4x4.png"), tint=m_green, grid4x4_cell=(1, 1), emission=2.1)
        if is_b:
            add_sprite_quad(f"ImpStar_{side_idx}", (zx - 0.32, -0.16, 1.05), (0.88, 0.88), tex_path("sprites/SP_ShockStarburst.png"), tint=m_white, emission=2.5)
            for k in range(3):
                add_sprite_quad(f"ImpSh_{side_idx}_{k}", (zx - 0.58 - k * 0.10, -0.14, 0.82 + k * 0.24), (0.34, 0.24), tex_path("sprites/SP_ShardDiamond.png"), tint=m_green, emission=2.2)

        # Label placé proprement sous les dalles (aucun chevauchement)
        add_label_pill(
            f"Tag0_{side_idx}",
            "0 ShockRing sur H  |  FB_MuzzleStar + TR_CleanStreak + FB_PeaPop",
            (cx, -1.72, 0.06),
            0.15,
            (0.90, 0.97, 1.0, 1.0),
            bg_width=5.4,
            bg_height=0.28,
        )

    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F01_tir_normal.png")
    bpy.ops.render.render(write_still=True)


# ==============================================================================
# PLANCHE 2 : F02 (Lot 1) — 5 Éléments (Feu, Gel, Acide, Toxique v3, Aimant)
# ==============================================================================
def render_planche_f02_elements():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -14.8, 7.2), target=(0, 0, 0.8), ortho_scale=18.4)
    add_mobile_safe_overlay(cam, "F02 (PARTIE 1/2) — 5 ELEMENTS : FEU, GEL, ACIDE, TOXIQUE, AIMANT", "Agent A (haut) vs Agent B (bas — Toxique v3 sans brouillard)", ortho_scale=18.4)

    elements = [
        ("1. FEU (Bomba X)", (1.0, 0.41, 0.16, 1.0), (1.0, 0.94, 0.66, 1.0), "feu"),
        ("2. GEL (Menthe)", (0.42, 0.90, 1.0, 1.0), (1.0, 1.0, 1.0, 1.0), "gel"),
        ("3. ACIDE (Champi)", (0.65, 1.0, 0.22, 1.0), (0.96, 1.0, 0.67, 1.0), "acide"),
        ("4. TOXIQUE (v3)", (0.65, 1.0, 0.22, 1.0), (0.68, 0.27, 0.89, 1.0), "tox"),
        ("5. AIMANT (Orchidee)", (0.93, 0.28, 0.70, 1.0), (0.47, 0.92, 1.0, 1.0), "aimant"),
    ]

    m_lbl = make_mat("F02_Lbl", (0.95, 0.98, 1.0, 1.0), emission=1.5)
    m_lbl_a = make_mat("F02_LblA", (0.55, 0.88, 1.0, 1.0), emission=1.5)
    m_lbl_b = make_mat("F02_LblB", (1.0, 0.85, 0.34, 1.0), emission=1.5)

    add_text_3d("RowA_Lbl", "AGENT A", (-7.15, 1.55, 1.05), 0.23, m_lbl_a, rot=(math.radians(74), 0, 0))
    add_text_3d("RowB_Lbl", "AGENT B", (-7.15, -1.65, 1.05), 0.23, m_lbl_b, rot=(math.radians(74), 0, 0))

    for idx, (title, p_col, s_col, kind) in enumerate(elements):
        cx = (idx - 2) * 2.80 + 0.35
        add_text_3d(f"ColTitle_{idx}", title, (cx, 1.55, 2.55), 0.20, m_lbl, rot=(math.radians(74), 0, 0))

        for row_idx, (ry, is_b) in enumerate([(1.55, False), (-1.65, True)]):
            build_lawn_strip(cx, ry, tiles_x=2, tiles_y=1, tile_size=1.22)
            px = cx - 0.78
            zx = cx + 0.78
            build_plant_proxy(f"P_{idx}_{row_idx}", (px, ry, 0), p_col, s_col, scale=0.65, style="champi" if kind == "acide" else "shooter")
            build_zombie_proxy(f"Z_{idx}_{row_idx}", (zx, ry, 0), scale=0.65, shield=(kind == "aimant"))

            m_p = make_mat(f"MP_{idx}_{row_idx}", p_col, emission=1.8, alpha=0.82)
            m_s = make_mat(f"MS_{idx}_{row_idx}", s_col, emission=2.1, alpha=0.85)
            m_ring = make_mat(f"MR_{idx}_{row_idx}", p_col, emission=1.5, alpha=0.34 if kind == "acide" else 0.72)

            if kind == "feu":
                # Vraies flammes stylisées FB_CartoonFireBlast_4x4 + cœur #FFF0A8 + FB_ShockRingCartoon_4x4
                add_ring(f"R_{idx}_{row_idx}", (zx, ry, 0.04), 0.95 if is_b else 0.75, 0.06, m_ring)
                add_sprite_quad(f"Fire1_{idx}_{row_idx}", (zx - 0.05, ry - 0.14, 0.78), (1.35 if is_b else 1.05, 1.35 if is_b else 1.05), tex_path("flipbooks/FB_CartoonFireBlast_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), emission=2.2, alpha_mult=0.88)
                add_sprite_quad(f"FireCore_{idx}_{row_idx}", (zx - 0.05, ry - 0.18, 0.74), (0.72 if is_b else 0.55, 0.72 if is_b else 0.55), tex_path("sprites/SP_ShockStarburst.png"), tint=s_col, emission=2.6)
                if is_b:
                    add_ring(f"R2_{idx}_{row_idx}", (zx, ry, 0.08), 0.65, 0.045, m_s)
                    for k in range(3):
                        add_sprite_quad(f"FSh_{idx}_{row_idx}_{k}", (zx - 0.35 + k * 0.30, ry - 0.16, 1.15 - (k % 2) * 0.25), (0.30, 0.22), tex_path("sprites/SP_ShardDiamond.png"), tint=s_col, emission=2.3)

            elif kind == "gel":
                pts = [(px + 0.35 + t * 1.15, ry - 0.05, 0.68) for t in [0, 0.5, 1.0]]
                add_curved_ribbon(f"GelTr_{idx}_{row_idx}", pts, 0.08, 0.24, tex_path("trails/TR_GelTrail.png"), tint=p_col, emission=2.0, alpha_mult=0.82)
                add_sprite_quad(f"IceFb_{idx}_{row_idx}", (zx - 0.05, ry - 0.14, 0.68), (0.95 if is_b else 0.75, 0.95 if is_b else 0.75), tex_path("flipbooks/FB_IceCristalShatter_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), emission=2.1)
                for k in range(3 if is_b else 2):
                    add_sprite_quad(f"IceSp_{idx}_{row_idx}_{k}", (zx - 0.18 + k * 0.22, ry - 0.16, 0.42 + (k % 2) * 0.22), (0.32, 0.32), tex_path("sprites/SP_CrystalFacet_White.png"), tint=s_col, emission=2.2)
                if is_b:
                    add_ring(f"Rg_{idx}_{row_idx}", (zx, ry, 0.04), 0.72, 0.04, m_ring)

            elif kind == "acide":
                # Flaque acide nettement translucide (alpha=0.28 -> Transparency >= 0.56, gazon visible dessous!)
                m_puddle_tr = make_mat(f"PudTr_{idx}_{row_idx}", p_col, emission=1.1, alpha=0.28)
                add_cyl(f"Pud_{idx}_{row_idx}", (zx, ry, 0.025), 0.72, 0.03, m_puddle_tr, shadow=False)
                pts = [(px + 0.35 + t * 1.15, ry - 0.05, 0.70 + math.sin(t * math.pi) * 0.35) for t in [0, 0.25, 0.5, 0.75, 1.0]]
                add_curved_ribbon(f"AcTr_{idx}_{row_idx}", pts, 0.08, 0.24, tex_path("trails/TR_AcidTrail.png"), tint=p_col, emission=1.9, alpha_mult=0.78)
                add_sprite_quad(f"AcBub_{idx}_{row_idx}", (zx, ry - 0.14, 0.64), (1.05 if is_b else 0.80, 1.05 if is_b else 0.80), tex_path("flipbooks/FB_AcidToxicBubble_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), emission=2.0, alpha_mult=0.82)
                if is_b:
                    add_ring(f"Ra_{idx}_{row_idx}", (zx, ry, 0.05), 0.74, 0.045, make_mat(f"RaM_{idx}", p_col, emission=1.6, alpha=0.55))

            elif kind == "tox":
                # Toxique v3 : bulles bicolores lime #A5FF37 + violet #AE44E2 translucides (0 brouillard, 0 anneau beige fade)
                m_ring_lime = make_mat(f"RtL_{idx}_{row_idx}", p_col, emission=1.7, alpha=0.55)
                m_ring_vio = make_mat(f"RtV_{idx}_{row_idx}", s_col, emission=1.8, alpha=0.58)
                add_ring(f"Rt_{idx}_{row_idx}", (zx, ry, 0.04), 0.70, 0.04, m_ring_lime)
                if is_b:
                    add_ring(f"Rt2_{idx}_{row_idx}", (zx, ry, 0.06), 0.52, 0.04, m_ring_vio)
                    pts = [(px + 0.35 + t * 1.15, ry - 0.04, 0.64) for t in [0, 0.5, 1.0]]
                    add_curved_ribbon(f"TxTr_{idx}_{row_idx}", pts, 0.07, 0.22, tex_path("trails/TR_AcidTrail.png"), tint=p_col, emission=1.8, alpha_mult=0.72)
                bub_count = 4 if is_b else 2
                for k in range(bub_count):
                    col_k = p_col if k % 2 == 0 else s_col
                    add_sprite_quad(
                        f"TxBub_{idx}_{row_idx}_{k}",
                        (zx - 0.24 + k * 0.17, ry - 0.15, 0.50 + (k % 2) * 0.30),
                        (0.54 if is_b else 0.42, 0.54 if is_b else 0.42),
                        tex_path("flipbooks/FB_AcidToxicBubble_4x4.png"),
                        tint=col_k,
                        grid4x4_cell=((k + 1) % 4, 1),
                        emission=2.1,
                        alpha_mult=0.68,
                    )
                if is_b:
                    add_text_3d(f"TxTag_{idx}_{row_idx}", "ANTI-SOIN", (zx, ry - 0.10, 1.32), 0.13, make_mat(f"TxTM_{idx}_{row_idx}", s_col, emission=1.8), rot=(math.radians(74), 0, 0))

            elif kind == "aimant":
                # Aimant : A = rayon droit unique ; B = DOUBLE arc sinusoïdal CurveSize ±1.4 + IC_ShieldBreak
                if is_b:
                    pts1 = [(px + 0.30 + t * 1.25, ry - 0.05, 0.72 + math.sin(t * math.pi * 2.0) * 0.32) for t in [i / 8.0 for i in range(9)]]
                    pts2 = [(px + 0.30 + t * 1.25, ry - 0.05, 0.72 - math.sin(t * math.pi * 2.0) * 0.32) for t in [i / 8.0 for i in range(9)]]
                    add_curved_ribbon(f"MagArc1_{idx}_{row_idx}", pts1, 0.18, 0.14, tex_path("trails/TR_BeamTexture.png"), tint=s_col, emission=2.3, alpha_mult=0.92)
                    add_curved_ribbon(f"MagArc2_{idx}_{row_idx}", pts2, 0.16, 0.12, tex_path("trails/TR_BeamTexture.png"), tint=p_col, emission=2.1, alpha_mult=0.88)
                    add_sprite_quad(f"MagGl_{idx}_{row_idx}", (zx - 0.28, ry - 0.15, 0.78), (0.68, 0.68), tex_path("flipbooks/FB_MagnetGlitchArc_4x4.png"), tint=s_col, grid4x4_cell=(1, 1), emission=2.2)
                    add_sprite_quad(f"MagIc_{idx}_{row_idx}", (zx - 0.25, ry - 0.15, 1.25), (0.36, 0.36), tex_path("icons/IC_ShieldBreak.png"), emission=1.8)
                else:
                    pts = [(px + 0.30 + t * 1.25, ry - 0.05, 0.74) for t in [0, 0.5, 1.0]]
                    add_curved_ribbon(f"MagStr_{idx}_{row_idx}", pts, 0.16, 0.14, tex_path("trails/TR_BeamTexture.png"), tint=s_col, emission=1.9, alpha_mult=0.85)
                    add_sprite_quad(f"MagGl_{idx}_{row_idx}", (zx - 0.28, ry - 0.15, 0.78), (0.52, 0.52), tex_path("flipbooks/FB_MagnetGlitchArc_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), emission=1.9)

    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F02_elements_feu_gel_acide_tox_aimant.png")
    bpy.ops.render.render(write_still=True)


# ==============================================================================
# PLANCHE 3 : F02 (Lot 2) — 9 Plantes & Zones Spéciales (v2/v3 différenciées)
# ==============================================================================
def render_planche_f02_plantes():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -13.8, 11.2), target=(0, 0.0, 0.3), ortho_scale=20.4)
    add_mobile_safe_overlay(cam, "F02 (PARTIE 2/2) — 9 PLANTES & ZONES SPECIALES", "Cristal, Sonic (Ananas+Oignon), Popcorn, Rafflesia v3, Lotus v2, Piment, Bambou x2, Mais 4-tirs, Dionee (A vs B)", ortho_scale=20.4)

    plants_9 = [
        ("CRISTAL (RICOCHET)", (0.52, 0.91, 1.0, 1.0), (0.70, 0.59, 1.0, 1.0)),
        ("SONIC (3-LIGNES | OIGNON)", (1.0, 0.77, 0.15, 1.0), (0.89, 0.68, 0.96, 1.0)),
        ("POPCORN (AOE STUN)", (1.0, 0.81, 0.20, 1.0), (1.0, 0.41, 0.16, 1.0)),
        ("RAFFLESIA (v3 CONE)", (0.65, 1.0, 0.22, 1.0), (0.68, 0.27, 0.89, 1.0)),
        ("LOTUS (HEX +20% ZONE)", (0.52, 0.91, 1.0, 1.0), (0.70, 0.59, 1.0, 1.0)),
        ("PIMENT (4 VOISINS NSEO)", (1.0, 0.24, 0.18, 1.0), (1.0, 0.83, 0.16, 1.0)),
        ("BAMBOU SNIPER (PIERCE x2)", (0.27, 0.91, 1.0, 1.0), (0.28, 0.72, 0.36, 1.0)),
        ("MAIS POPCORN (4e TIR 1.25x)", (1.0, 0.77, 0.14, 1.0), (1.0, 0.50, 0.13, 1.0)),
        ("DIONEE (CROQUE x1 +4.5s)", (0.92, 0.27, 0.50, 1.0), (0.65, 1.0, 0.22, 1.0)),
    ]

    m_lbl = make_mat("P9_Lbl", (0.96, 0.98, 1.0, 1.0), emission=1.5)
    m_tag = make_mat("P9_Tag", (1.0, 0.85, 0.34, 1.0), emission=1.6)
    m_tag_bg = make_mat("P9_TagBg", (0.12, 0.18, 0.25, 1.0), emission=0.85)
    m_gold = make_mat("P9_Gold", (1.0, 0.85, 0.22, 1.0), emission=2.1)

    for idx, (title, p_col, s_col) in enumerate(plants_9):
        col_i = idx % 3
        row_i = idx // 3
        cx = (col_i - 1) * 5.05
        cy = (1 - row_i) * 3.15 + 0.22

        build_lawn_strip(cx, cy, tiles_x=3, tiles_y=1, tile_size=1.22)
        # Bandeau titre nettement en dessous pour zéro collision avec anneaux
        add_box(f"P9_Bg_{idx}", (cx, cy - 1.02, 0.12), (3.55, 0.34, 0.04), m_tag_bg, shadow=False)
        add_text_3d(f"P9_T_{idx}", title + "  (A | B)", (cx, cy - 1.02, 0.17), 0.155, m_tag, rot=(math.radians(52), 0, 0))

        for side, sx, is_b in [("A", cx - 1.08, False), ("B", cx + 1.08, True)]:
            p_style = (
                "sniper"
                if "BAMBOU" in title
                else "dionee"
                if "DIONEE" in title
                else "lotus"
                if "LOTUS" in title
                else "piment"
                if "PIMENT" in title
                else "shooter"
            )
            px = sx - 0.58
            zx = sx + 0.52
            build_plant_proxy(f"P9_{idx}_{side}", (px, cy, 0), p_col, s_col, scale=0.45, style=p_style)
            build_zombie_proxy(f"Z9_{idx}_{side}", (zx, cy, 0), scale=0.45)

            m_p = make_mat(f"M9p_{idx}_{side}", p_col, emission=1.8, alpha=0.55 if "RAFFLESIA" in title else 0.72)
            m_s = make_mat(f"M9s_{idx}_{side}", s_col, emission=2.0, alpha=0.72)

            if "CRISTAL" in title:
                # 2e zombie pour montrer le ricochet anguleux <= 10 st + SP_PrismaticGlint
                z2x, z2y = zx + 0.35, cy + 0.36
                build_zombie_proxy(f"Z9cr2_{idx}_{side}", (z2x, z2y, 0), scale=0.38)
                pts_r = [(px + 0.15, cy, 0.48), (zx, cy, 0.48), (z2x, z2y, 0.48)]
                add_curved_ribbon(f"CrBm_{idx}_{side}", pts_r, 0.14, 0.10, tex_path("trails/TR_BeamTexture.png"), tint=p_col if not is_b else s_col, emission=2.2, alpha_mult=0.90, normal_vec=(0, -0.5, 0.85))
                if is_b:
                    add_sprite_quad(f"CrGl1_{idx}_{side}", (zx, cy - 0.08, 0.62), (0.48, 0.48), tex_path("sprites/SP_PrismaticGlint.png"), rot=(math.radians(52), 0, 0), emission=2.3)
                    add_sprite_quad(f"CrGl2_{idx}_{side}", (z2x, z2y - 0.08, 0.56), (0.42, 0.42), tex_path("sprites/SP_CrystalFacet_Prism.png"), rot=(math.radians(52), 0, 0), emission=2.3)

            elif "SONIC" in title:
                if not is_b:
                    add_ring(f"So9A_{idx}", (sx + 0.1, cy, 0.42), 0.38, 0.035, m_p, rot=(0, math.radians(75), 0))
                else:
                    # 3 vagues TR_SonicRibbon AnanasBass + mini OignonPleureur lavande larmes SP_WaterDroplet_Clean
                    for lane_i, dy in enumerate([-0.32, 0.0, 0.32]):
                        pts_s = [(px + 0.15 + t * 0.95, cy + dy * (0.4 + t * 0.8), 0.42) for t in [0, 0.5, 1.0]]
                        add_curved_ribbon(f"SoRib_{idx}_{lane_i}", pts_s, 0.08, 0.20, tex_path("trails/TR_SonicRibbon.png"), tint=p_col, emission=2.1, alpha_mult=0.82)
                    # Mini OignonPleureur lavande + gouttes SP_WaterDroplet_Clean
                    build_plant_proxy(f"Oig_{idx}", (sx - 0.55, cy + 0.42, 0), s_col, (0.57, 0.88, 1.0, 1.0), scale=0.30)
                    for d_i in range(3):
                        add_sprite_quad(f"Tear_{idx}_{d_i}", (sx - 0.15 + d_i * 0.22, cy + 0.36, 0.42 - d_i * 0.08), (0.22, 0.22), tex_path("sprites/SP_WaterDroplet_Clean.png"), rot=(math.radians(52), 0, 0), emission=2.0)

            elif "POPCORN (" in title:
                add_ring(f"Po9_{idx}_{side}", (zx, cy, 0.04), 0.52, 0.04, m_p)
                add_sprite_quad(f"PopFb_{idx}_{side}", (zx, cy - 0.08, 0.52), (0.72 if is_b else 0.55, 0.72 if is_b else 0.55), tex_path("flipbooks/FB_PopcornBurst_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), rot=(math.radians(52), 0, 0), emission=2.1)
                if is_b:
                    add_sprite_quad(f"PopSt_{idx}_{side}", (zx, cy - 0.10, 0.55), (0.52, 0.52), tex_path("sprites/SP_ShockStarburst.png"), tint=(1, 1, 1, 1), rot=(math.radians(52), 0, 0), emission=2.4)

            elif "RAFFLESIA" in title:
                # Cône directionnel +X de 4 bulles translucides FB_AcidToxicBubble_4x4 + filets TR_AcidTrail + arc anti-soin (ZÉRO triangle plat, ZÉRO chevauchement label!)
                add_ring(f"Rf9_{idx}_{side}", (zx, cy + 0.08, 0.04), 0.46, 0.035, m_s)
                for j_i, dy in enumerate([-0.14, 0.0, 0.14]):
                    pts_rf = [(px + 0.15, cy, 0.44), (px + 0.85, cy + dy, 0.46)]
                    add_curved_ribbon(f"RfTr_{idx}_{side}_{j_i}", pts_rf, 0.06, 0.14, tex_path("trails/TR_AcidTrail.png"), tint=p_col if j_i != 1 else s_col, emission=1.9, alpha_mult=0.72)
                for b_i in range(4 if is_b else 2):
                    col_b = p_col if b_i % 2 == 0 else s_col
                    add_sprite_quad(f"RfBub_{idx}_{side}_{b_i}", (px + 0.35 + b_i * 0.18, cy - 0.08 + (b_i % 2 - 0.5) * 0.16, 0.45 + (b_i % 2) * 0.14), (0.36, 0.36), tex_path("flipbooks/FB_AcidToxicBubble_4x4.png"), tint=col_b, grid4x4_cell=(b_i % 4, 1), rot=(math.radians(52), 0, 0), emission=2.0, alpha_mult=0.68)

            elif "LOTUS" in title:
                # Différencié de Cristal : anneau hexagonal pétales sol (Transparency>=0.55) + 3 SP_PrismaticGlint lévitants + indicateur "+20%"
                m_hp = make_mat(f"LotP_{idx}_{side}", p_col, emission=1.7, alpha=0.42)
                m_hs = make_mat(f"LotS_{idx}_{side}", s_col, emission=1.7, alpha=0.42)
                add_hex_petal_ring(f"LotHex_{idx}_{side}", (zx, cy + 0.06, 0.04), 0.58 if is_b else 0.46, m_hp, m_hs)
                if is_b:
                    for g_i in range(3):
                        ang = g_i * (2.0 * math.pi / 3.0)
                        add_sprite_quad(f"LotGl_{idx}_{side}_{g_i}", (zx + math.cos(ang) * 0.35, cy + math.sin(ang) * 0.22, 0.55 + g_i * 0.16), (0.34, 0.34), tex_path("sprites/SP_PrismaticGlint.png"), rot=(math.radians(52), 0, 0), emission=2.3)
                    add_text_3d(f"Lot20_{idx}_{side}", "+20%", (zx, cy - 0.05, 1.05), 0.16, make_mat(f"LotTxt_{idx}", p_col, emission=1.9), rot=(math.radians(52), 0, 0))

            elif "PIMENT" in title:
                # Rouge vif #FF3E2E + aura cardinale sur les 4 voisins N/S/E/O en B!
                pts_pi = [(px + 0.15, cy, 0.46), (zx - 0.05, cy, 0.46)]
                add_curved_ribbon(f"PiTr_{idx}_{side}", pts_pi, 0.06, 0.22, tex_path("trails/TR_CleanStreak.png"), tint=p_col, emission=2.2, alpha_mult=0.88)
                add_sprite_quad(f"PiFl_{idx}_{side}", (zx - 0.10, cy - 0.08, 0.50), (0.58, 0.58), tex_path("flipbooks/FB_CartoonFireBlast_4x4.png"), tint=p_col, grid4x4_cell=(1, 1), rot=(math.radians(52), 0, 0), emission=2.2)
                if is_b:
                    m_card = make_mat(f"PiCard_{idx}", p_col, emission=1.8, alpha=0.45)
                    for n_i, (dx, dy) in enumerate([(0.48, 0), (-0.48, 0), (0, 0.38), (0, -0.38)]):
                        add_ring(f"PiN_{idx}_{n_i}", (px + dx, cy + dy, 0.04), 0.22, 0.025, m_card)
                    add_text_3d(f"Pi25_{idx}", "+25% NSEO", (px, cy - 0.04, 0.92), 0.12, make_mat(f"PiT_{idx}", p_col, emission=1.9), rot=(math.radians(52), 0, 0))

            elif "BAMBOU" in title:
                # Double traversée (pierce = 2) : 2 zombies en file + laser fin TR_BeamTexture
                z2x = zx + 0.46
                build_zombie_proxy(f"Z9b2_{idx}_{side}", (z2x, cy, 0), scale=0.42)
                pts_b = [(px + 0.25, cy, 0.48), (z2x + 0.12, cy, 0.48)]
                add_curved_ribbon(f"BmLas_{idx}_{side}", pts_b, 0.11, 0.05, tex_path("trails/TR_BeamTexture.png"), tint=p_col, emission=2.4, alpha_mult=0.92)
                if is_b:
                    add_sprite_quad(f"Sn1_{idx}_{side}", (zx, cy - 0.08, 0.50), (0.34, 0.34), tex_path("sprites/SP_ShardDiamond.png"), tint=(1, 1, 1, 1), rot=(math.radians(52), 0, 0), emission=2.4)
                    add_sprite_quad(f"Sn2_{idx}_{side}", (z2x, cy - 0.08, 0.50), (0.34, 0.34), tex_path("sprites/SP_ShardDiamond.png"), tint=p_col, rot=(math.radians(52), 0, 0), emission=2.4)

            elif "MAIS POPCORN" in title:
                # Rythme 4 tirs : 3 points charge dorée sur canon + grain 1.25x au 4e tir + 3 étoiles stun bien visibles
                for c_i in range(3):
                    add_sphere(f"MaisCh_{idx}_{side}_{c_i}", (px + 0.04 + c_i * 0.14, cy - 0.14, 0.78), 0.065, m_gold, shadow=False)
                # Projectile beurre 1.25x au 4e tir
                pts_m = [(px + 0.22, cy, 0.48), (zx - 0.22, cy, 0.48)]
                add_curved_ribbon(f"MaisTr_{idx}_{side}", pts_m, 0.08, 0.24, tex_path("trails/TR_CleanStreak.png"), tint=s_col, emission=2.1, alpha_mult=0.85)
                add_sphere(f"MaisK4_{idx}_{side}", (zx - 0.22, cy, 0.48), 0.125, m_gold, shadow=False)
                add_sprite_quad(f"MaisPop_{idx}_{side}", (zx, cy - 0.08, 0.52), (0.76 if is_b else 0.56, 0.76 if is_b else 0.56), tex_path("flipbooks/FB_PopcornBurst_4x4.png"), tint=p_col, grid4x4_cell=(2, 1), rot=(math.radians(52), 0, 0), emission=2.2)
                # 3 étoiles de stun nettement visibles au-dessus du zombie
                for st_i, sx_off in enumerate([-0.24, 0.0, 0.24]):
                    sz_off = 1.12 if st_i == 1 else 1.02
                    add_sprite_quad(f"MaisSt_{idx}_{side}_{st_i}", (zx + sx_off, cy - 0.06, sz_off), (0.24, 0.24), tex_path("sprites/SP_ShockStarburst.png"), tint=(1.0, 0.88, 0.25, 1.0), rot=(math.radians(52), 0, 0), emission=2.5)

            elif "DIONEE" in title:
                # 1 SEUL sprite horizontal SP_ChompBiteArc (contient déjà mâchoires sup+inf!) + 4 crocs #A5FF37 + badge 4.5s
                add_sprite_quad(f"Chomp_{idx}_{side}", (zx - 0.15, cy - 0.10, 0.50), (0.78 if is_b else 0.62, 0.68 if is_b else 0.54), tex_path("sprites/SP_ChompBiteArc.png"), tint=p_col, rot=(math.radians(52), 0, 0), emission=2.2)
                if is_b:
                    for f_i in range(4):
                        add_sprite_quad(f"Fang_{idx}_{side}_{f_i}", (zx - 0.22 + (f_i % 2) * 0.22, cy - 0.12, 0.34 + (f_i // 2) * 0.32), (0.24, 0.18), tex_path("sprites/SP_ShardDiamond.png"), tint=s_col, rot=(math.radians(52), 0, 0), emission=2.3)
                add_text_3d(f"Chew_{idx}_{side}", "4.5s", (px, cy - 0.04, 0.82), 0.12, make_mat(f"ChewT_{idx}_{side}", s_col, emission=1.8), rot=(math.radians(52), 0, 0))

    add_text_3d("F02_Note", "Zones sol translucides (>=0.52) & <=0.42s  |  SP_ChompBiteArc x1  |  Mais 4e tir 1.25x + 3 etoiles", (0, -4.65, 0.15), 0.16, m_lbl, rot=(math.radians(52), 0, 0))
    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F02_plantes_cristal_sonic_popcorn_rafflesia_lotus_piment_bambou_mais_dionee.png")
    bpy.ops.render.render(write_still=True)


# ==============================================================================
# PLANCHE 4 : F03 — Zombie touché (H / Crit / S Brisé / Miroir / ChefMetal / Fumee)
# ==============================================================================
def render_planche_f03():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -14.8, 5.8), target=(0, 0, 1.0), ortho_scale=17.5)
    add_mobile_safe_overlay(cam, "F03 — ZOMBIE TOUCHE (H, CRIT, S BRISE, MIROIR, CHEF METAL, FUMEE)", "0 Highlight  |  Flash SurfaceAppearance.Color 0.075s  |  Badges PNG IC_CritStarBadge & IC_ShieldBreak", ortho_scale=17.5)

    m_div = make_mat("DivF03", (0.65, 0.75, 0.80, 1.0), emission=0.9)
    add_box("CenterDiv", (0, 0, 0.8), (0.06, 4.2, 2.3), m_div, shadow=False)

    for side_idx, (cx, label, is_b) in enumerate([(-4.15, "AGENT A : FIDELE AMELIORE", False), (4.15, "AGENT B : CONTRASTE GW2", True)]):
        build_lawn_strip(cx, 0.0, tiles_x=6, tiles_y=2, tile_size=1.22)
        add_panel_header(label, cx, -1.65, 2.85, (0.45, 0.9, 1.0, 1.0) if not is_b else (1.0, 0.85, 0.34, 1.0))

        cases = [
            ("H", cx - 2.75, (0.95, 0.42, 0.35, 1.0), (1.0, 0.41, 0.35, 1.0), "25", None, "h"),
            ("CRIT", cx - 1.38, (0.96, 0.78, 0.35, 1.0), (1.0, 0.84, 0.33, 1.0), "CRIT 72!", "icons/IC_CritStarBadge.png", "crit"),
            ("S BRISE", cx, (0.38, 0.85, 0.98, 1.0), (0.37, 0.88, 1.0, 1.0), "BRISE!", "icons/IC_ShieldBreak.png", "shield"),
            ("MIROIR", cx + 1.38, (0.58, 0.88, 0.96, 1.0), (0.64, 0.96, 1.0, 1.0), "REFLET!", None, "mirror"),
            ("CHEF/FUM", cx + 2.75, (0.65, 0.62, 0.72, 1.0), (0.72, 0.65, 0.92, 1.0), "ESQUIVE!" if is_b else "CLANG!", None, "chef_fum"),
        ]
        for cname, zx, tint_skin, fx_col, pop_txt, icon_sub, arch in cases:
            build_zombie_proxy(
                f"Z3_{side_idx}_{cname}",
                (zx, 0.15, 0),
                skin_col=tint_skin,
                scale=0.78,
                shield=(arch == "shield"),
                cone=(arch == "crit"),
                mirror=(arch == "mirror"),
                pot=(arch == "chef_fum" and not is_b),
                ninja=(arch == "chef_fum" and is_b),
            )
            if arch in ("crit", "shield"):
                add_ring(f"R3_{side_idx}_{cname}", (zx, 0.15, 0.04), 0.66, 0.045, make_mat(f"MR3_{side_idx}_{cname}", fx_col, emission=1.6, alpha=0.68))

            if arch == "shield" and is_b:
                add_sprite_quad(f"ShFb_{side_idx}", (zx - 0.34, -0.05, 0.92), (0.88, 0.88), tex_path("flipbooks/FB_IceCristalShatter_4x4.png"), tint=fx_col, grid4x4_cell=(1, 1), emission=2.2)
                for k in range(4):
                    add_sprite_quad(f"Fc3_{side_idx}_{k}", (zx - 0.42 + (k % 2) * 0.20, -0.10, 0.55 + k * 0.20), (0.28, 0.28), tex_path("sprites/SP_CrystalFacet_White.png"), tint=fx_col, emission=2.3)
            elif arch == "mirror" and is_b:
                add_sprite_quad(f"MirGl_{side_idx}", (zx - 0.30, -0.10, 0.95), (0.72, 0.72), tex_path("sprites/SP_PrismaticGlint.png"), emission=2.4)
            elif arch == "chef_fum" and is_b:
                add_sprite_quad(f"FumSp_{side_idx}", (zx - 0.12, -0.10, 0.92), (0.82, 0.82), tex_path("flipbooks/FB_AcidToxicBubble_4x4.png"), tint=(0.66, 0.59, 0.82, 1.0), grid4x4_cell=(2, 1), emission=1.6, alpha_mult=0.45)
            else:
                add_sprite_quad(f"Imp3_{side_idx}_{cname}", (zx - 0.28, -0.10, 0.90), (0.68 if is_b else 0.50, 0.68 if is_b else 0.50), tex_path("sprites/SP_ShockStarburst.png" if is_b else "flipbooks/FB_PeaPop_4x4.png"), tint=fx_col, grid4x4_cell=None if is_b else (1, 1), emission=2.2)

            if icon_sub:
                add_sprite_quad(f"Badge3_{side_idx}_{cname}", (zx - 0.34, 0.15, 1.88), (0.34, 0.34), tex_path(icon_sub), emission=1.8)
            add_text_3d(f"PopT3_{side_idx}_{cname}", pop_txt, (zx + (0.14 if icon_sub else 0.0), 0.15, 1.88), 0.16, make_mat(f"Pop3_{side_idx}_{cname}", fx_col, emission=1.7), rot=(math.radians(78), 0, 0))
            add_label_pill(f"SubT3_{side_idx}_{cname}", cname, (zx, -1.55, 0.06), 0.13, (0.94, 0.97, 1.0, 1.0), bg_width=1.22, bg_height=0.25)

    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F03_zombie_touche.png")
    bpy.ops.render.render(write_still=True)


# ==============================================================================
# PLANCHE 5 : F04 — Zombie mort (Standard D, Tresor IC_CashSpark, BarilTox Violet, Gigogne)
# ==============================================================================
def render_planche_f04():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -14.0, 5.6), target=(0, 0, 1.0), ortho_scale=16.5)
    add_mobile_safe_overlay(cam, "F04 — ZOMBIE MORT (D, TRESOR, BARIL TOX, GIGOGNE)", "Shrink-pop 0.18s  |  0 Gore  |  IC_CashSpark Tresor  |  BarilTox Lime+Violet #732DB9  |  Scission Gigogne", ortho_scale=16.5)

    m_div = make_mat("DivF04", (0.65, 0.75, 0.80, 1.0), emission=0.9)
    add_box("CenterDiv", (0, 0, 0.8), (0.06, 4.2, 2.3), m_div, shadow=False)

    violet = (0.45, 0.18, 0.73, 1.0)
    for side_idx, (cx, label, is_b) in enumerate([(-3.85, "AGENT A : FIDELE AMELIORE", False), (3.85, "AGENT B : VANQUISH GW2", True)]):
        build_lawn_strip(cx, 0.0, tiles_x=5, tiles_y=2, tile_size=1.28)
        add_panel_header(label, cx, -1.65, 2.85, (0.45, 0.9, 1.0, 1.0) if not is_b else (1.0, 0.85, 0.34, 1.0))

        mort_cases = [
            ("Standard D", cx - 2.2, (0.57, 0.92, 0.51, 1.0), "KO!", 0.42),
            ("ZombieTresor", cx - 0.75, (1.0, 0.88, 0.21, 1.0), "+$", 0.45),
            ("BarilTox", cx + 0.75, (0.60, 0.96, 0.23, 1.0), "ANTI-SOIN", 0.42),
            ("Gigogne 1->2", cx + 2.2, (1.0, 0.61, 0.90, 1.0), "SPLIT x2", 0.42),
        ]
        for mname, zx, col, tag_txt, sc in mort_cases:
            build_zombie_proxy(f"Z4_{side_idx}_{mname}", (zx, 0.15, 0), scale=sc)
            add_ring(f"R4_{side_idx}_{mname}", (zx, 0.15, 0.04), 0.68, 0.045, make_mat(f"MR4_{side_idx}_{mname}", col, emission=1.6, alpha=0.56 if mname == "BarilTox" else 0.75))

            if mname == "BarilTox":
                # Accent secondaire violet #732DB9 + bulles FB_AcidToxicBubble_4x4
                add_ring(f"R4v_{side_idx}", (zx, 0.15, 0.07), 0.48, 0.04, make_mat(f"MR4v_{side_idx}", violet, emission=1.8, alpha=0.68))
                add_sprite_quad(f"BtBub_{side_idx}", (zx, -0.05, 0.78), (0.82, 0.82), tex_path("flipbooks/FB_AcidToxicBubble_4x4.png"), tint=violet if is_b else col, grid4x4_cell=(1, 1), emission=2.0, alpha_mult=0.72)
            elif mname == "ZombieTresor":
                # Vraies icônes IC_CashSpark en fontaine + à côté du popup +$
                for k in range(5 if is_b else 3):
                    add_sprite_quad(f"CoinSp_{side_idx}_{k}", (zx + (k - 2) * 0.20, -0.05, 0.92 + (k % 2) * 0.24), (0.32, 0.32), tex_path("icons/IC_CashSpark.png"), emission=1.9)
                add_sprite_quad(f"TagIc_{side_idx}", (zx - 0.22, 0.15, 1.56), (0.30, 0.30), tex_path("icons/IC_CashSpark.png"), emission=1.9)
            elif mname == "Gigogne 1->2":
                add_sprite_quad(f"GigPop_{side_idx}", (zx, -0.05, 0.78), (0.78, 0.78), tex_path("flipbooks/FB_PopcornBurst_4x4.png"), tint=col, grid4x4_cell=(1, 1), emission=2.1)
                if is_b:
                    build_zombie_proxy(f"Z4mL_{side_idx}", (zx - 0.40, -0.2, 0), skin_col=col, scale=0.28)
                    build_zombie_proxy(f"Z4mR_{side_idx}", (zx + 0.40, -0.2, 0), skin_col=col, scale=0.28)
                    add_sprite_quad(f"GigShL_{side_idx}", (zx - 0.36, -0.10, 0.55), (0.32, 0.22), tex_path("sprites/SP_ShardDiamond.png"), tint=col, emission=2.2)
                    add_sprite_quad(f"GigShR_{side_idx}", (zx + 0.36, -0.10, 0.55), (0.32, 0.22), tex_path("sprites/SP_ShardDiamond.png"), tint=col, emission=2.2)
            else:
                add_sprite_quad(f"StdPop_{side_idx}", (zx, -0.05, 0.76), (0.78 if is_b else 0.62, 0.78 if is_b else 0.62), tex_path("flipbooks/FB_PeaPop_4x4.png"), tint=col, grid4x4_cell=(1, 1), emission=2.0)

            add_text_3d(f"Tag4_{side_idx}_{mname}", tag_txt, (zx + (0.12 if mname == "ZombieTresor" else 0.0), 0.15, 1.56), 0.16, make_mat(f"TM4_{side_idx}_{mname}", violet if (mname == "BarilTox" and is_b) else col, emission=1.7), rot=(math.radians(78), 0, 0))
            add_label_pill(f"Sub4_{side_idx}_{mname}", mname, (zx, -1.55, 0.06), 0.125, (0.94, 0.97, 1.0, 1.0), bg_width=1.35, bg_height=0.25)

    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F04_zombie_mort.png")
    bpy.ops.render.render(write_still=True)


# ==============================================================================
# PLANCHE 6 : F05 — Boss & Mini-Boss (Contraste Télégraphe + 3 étoiles + Vignette)
# ==============================================================================
def render_planche_f05():
    clear_scene()
    cam = setup_world_and_camera(cam_loc=(0, -14.8, 6.2), target=(0, 0, 1.1), ortho_scale=17.0)
    add_mobile_safe_overlay(
        cam,
        "F05 — BOSS & MINI-BOSS TITAN CHANTIER",
        "Shake 0.38-0.40 Eleve ONLY (0 Leger)  |  Vignette >=0.76/0.86  |  Telegraphe Sol Titan 2 cases",
        ortho_scale=17.0,
        boss_vignette=True,
    )

    m_div = make_mat("DivF05", (0.65, 0.75, 0.80, 1.0), emission=0.9)
    add_box("CenterDiv", (0, 0, 0.9), (0.06, 4.4, 2.6), m_div, shadow=False)

    purple = (0.65, 0.29, 1.0, 1.0)
    magenta = (1.0, 0.23, 0.66, 1.0)
    gold = (1.0, 0.84, 0.33, 1.0)
    amber = (1.0, 0.55, 0.16, 1.0)

    for side_idx, (cx, label, is_b) in enumerate([(-3.95, "AGENT A : FIDELE AMELIORE", False), (3.95, "AGENT B : BOSS & TELEGRAPHE TITAN", True)]):
        build_lawn_strip(cx, 0.0, tiles_x=5, tiles_y=2, tile_size=1.32)
        add_panel_header(label, cx, -1.75, 3.22, (0.45, 0.9, 1.0, 1.0) if not is_b else gold)

        bx = cx + 1.45
        px = cx - 2.15
        build_plant_proxy(f"StunPlant_{side_idx}", (px, 0.35, 0), (0.35, 1.0, 0.31, 1.0), gold, scale=0.82)
        build_zombie_proxy(f"Boss_{side_idx}", (bx, 0.35, 0), skin_col=(0.45, 0.28, 0.65, 1.0), outfit_col=(0.20, 0.14, 0.32, 1.0), scale=1.22, boss=True)

        add_ring(f"BR1_{side_idx}", (bx, 0.35, 0.04), 1.45, 0.07, make_mat(f"MBR1_{side_idx}", purple, emission=1.7, alpha=0.78))
        add_ring(f"BR2_{side_idx}", (bx, 0.35, 0.08), 1.02, 0.05, make_mat(f"MBR2_{side_idx}", magenta, emission=1.8, alpha=0.80))
        pts_bb = [(bx, 0.35, 0.58), (px, 0.35, 0.58)]
        add_curved_ribbon(f"BossBm_{side_idx}", pts_bb, 0.32, 0.22, tex_path("trails/TR_BeamTexture.png"), tint=magenta, emission=2.1, alpha_mult=0.85)
        if is_b:
            pts_col = [(bx, 0.35, 0.2), (bx, 0.35, 2.55)]
            add_curved_ribbon(f"BossCol_{side_idx}", pts_col, 0.52, 0.16, tex_path("trails/TR_BeamTexture.png"), tint=purple, emission=2.1, alpha_mult=0.78)

        # 3 vraies étoiles de stun nettes espacées en X + badge IC_CritStarBadge en B (vs 2 simples en A)
        star_offsets = [(-0.44, 1.62), (0.0, 1.76), (0.44, 1.62)] if is_b else [(-0.30, 1.66), (0.30, 1.66)]
        for s_i, (sx_off, sz_off) in enumerate(star_offsets):
            add_sprite_quad(f"StunS_{side_idx}_{s_i}", (px + sx_off, 0.15, sz_off), (0.34, 0.34), tex_path("sprites/SP_ShockStarburst.png"), tint=gold, emission=2.3)
        if is_b:
            add_sprite_quad(f"StunBd_{side_idx}", (px - 0.58, 0.35, 2.08), (0.34, 0.34), tex_path("icons/IC_CritStarBadge.png"), emission=1.9)
        add_text_3d(f"StunTxt_{side_idx}", "ETOURDIE!", (px + (0.14 if is_b else 0.0), 0.35, 2.08), 0.17, make_mat(f"StT_{side_idx}", gold, emission=1.8), rot=(math.radians(78), 0, 0))

        # Mini-Boss Titan Chantier : A = 0 télégraphe (conforme audit), B = Télégraphe 2 cases + label très contrasté
        tx = cx + 0.15
        ty = -0.95
        build_zombie_proxy(f"Titan_{side_idx}", (tx + 1.1, ty, 0), skin_col=(0.55, 0.50, 0.42, 1.0), outfit_col=(0.78, 0.45, 0.14, 1.0), scale=0.95, titan=True)
        add_ring(f"TitR_{side_idx}", (tx + 0.1, ty, 0.04), 0.92, 0.055, make_mat(f"MTR_{side_idx}", amber, emission=1.7, alpha=0.72))
        if is_b:
            add_box(f"TitWarn_{side_idx}", (tx - 0.55, ty, 0.03), (2.25, 0.85, 0.04), make_mat(f"MTW_{side_idx}", amber, emission=1.4, alpha=0.32), shadow=False)
            for d_i in range(4):
                add_sprite_quad(f"Deb_{side_idx}_{d_i}", (tx - 0.25 + d_i * 0.28, ty - 0.12, 0.65 + (d_i % 2) * 0.26), (0.32, 0.24), tex_path("sprites/SP_ShardDiamond.png"), tint=amber, emission=2.2)
            # Label haute lisibilité placé PROPREMENT sous la zone danger (zéro chevauchement anneau!)
            add_label_pill(
                f"WarnLbl_{side_idx}",
                "TELEGRAPHE 2 CASES (1.0s)",
                (tx - 0.45, ty - 0.88, 0.08),
                0.14,
                gold,
                bg_width=2.85,
                bg_height=0.26,
            )
        else:
            add_label_pill(
                f"NoWarnLbl_{side_idx}",
                "0 TELEGRAPHE SOL (VETO A)",
                (tx - 0.45, ty - 0.88, 0.08),
                0.135,
                (1.0, 0.42, 0.36, 1.0),
                bg_width=2.85,
                bg_height=0.26,
            )

    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "planche_F05_boss_miniboss.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    render_planche_f01()
    render_planche_f02_elements()
    render_planche_f02_plantes()
    render_planche_f03()
    render_planche_f04()
    render_planche_f05()
    print("DONE: 6 planches F01-F05 rendered in", OUT_DIR)
