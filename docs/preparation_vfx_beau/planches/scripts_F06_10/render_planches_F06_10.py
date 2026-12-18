"""
render_planches_F06_10.py
===============================================================================
Script Blender 5.3 headless générant les 5 planches comparatives 1600×900 (_v2) :
  - planche_F06_herbe_criarde.png
  - planche_F07_recompenses.png
  - planche_F08_labo_3d.png
  - planche_F09_coup_de_jus.png
  - planche_F10_meteo_frutiger_aero.png

Règles strictes appliquées :
  • Aucun label prématuré [RETENU] / RETENU (comparatif neutre A vs B).
  • Zéro chemin de texture fictif (100 % aligné sur TEXTURES_MANIFEST.json).
  • F06 : Couronne 5 pointes visible sur TruffeRoi + anneau contenu hors voie zombie.
  • F07 : Faisceau LootCapsule fin & translucide (0 occlusion zombie).
  • F08 : 6 pilules projetées ExplodedLabel_* + double hélice LabFusion + FB_ShockRingCartoon_4x4.
  • F09 : Redesign complet _v2 (2 anneaux orbitaux ±18°, FB_JuiceOverdrive_4x4, TR_SonicRibbon, Rate 6/3).
  • F10 : Bulles Frutiger Aero verre translucide Y=6..18, sol 100 % mat-velouté, Metalness=0 verrouillé.
===============================================================================
"""

import math
import os
import bpy
import bmesh
from mathutils import Euler, Vector

OUTPUT_DIR = r"c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau\planches"
FONT_BOLD_PATH = r"C:\Windows\Fonts\arialbd.ttf"
FONT_REG_PATH = r"C:\Windows\Fonts\arial.ttf"

CAM_DIST = 5.0
HUD_HALF_W = 2.000
HUD_HALF_H = 1.125


def hex_to_rgba(hex_str: str, alpha: float = 1.0):
    h = hex_str.lstrip("#")
    r = int(h[0:2], 16) / 255.0
    g = int(h[2:4], 16) / 255.0
    b = int(h[4:6], 16) / 255.0

    def s2l(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    return (s2l(r), s2l(g), s2l(b), alpha)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def get_font(bold: bool = True):
    path = FONT_BOLD_PATH if (bold and os.path.exists(FONT_BOLD_PATH)) else FONT_REG_PATH
    if os.path.exists(path):
        return bpy.data.fonts.load(path, check_existing=True)
    return None


def make_unlit_mat(name: str, hex_col: str, alpha: float = 1.0, strength: float = 1.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    rgba = hex_to_rgba(hex_col, 1.0)
    if alpha < 0.999:
        mat.blend_method = "BLEND"
        mix = nt.nodes.new("ShaderNodeMixShader")
        transp = nt.nodes.new("ShaderNodeBsdfTransparent")
        em = nt.nodes.new("ShaderNodeEmission")
        em.inputs["Color"].default_value = rgba
        em.inputs["Strength"].default_value = strength
        mix.inputs["Fac"].default_value = alpha
        nt.links.new(transp.outputs["BSDF"], mix.inputs[1])
        nt.links.new(em.outputs["Emission"], mix.inputs[2])
        nt.links.new(mix.outputs["Shader"], out.inputs["Surface"])
    else:
        em = nt.nodes.new("ShaderNodeEmission")
        em.inputs["Color"].default_value = rgba
        em.inputs["Strength"].default_value = strength
        nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
    return mat


def make_velvet_mat(name: str, hex_col: str, roughness: float = 0.84, emission_str: float = 0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    rgba = hex_to_rgba(hex_col, 1.0)
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Specular IOR Level"].default_value = 0.18
    if emission_str > 0.0:
        bsdf.inputs["Emission Color"].default_value = rgba
        bsdf.inputs["Emission Strength"].default_value = emission_str
    return mat


def make_glow_mat(name: str, hex_col: str, strength: float = 2.6, alpha: float = 0.88):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    rgba = hex_to_rgba(hex_col, 1.0)
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = 0.25
    bsdf.inputs["Emission Color"].default_value = rgba
    bsdf.inputs["Emission Strength"].default_value = strength
    if alpha < 0.999:
        mat.blend_method = "BLEND"
        bsdf.inputs["Alpha"].default_value = alpha
    return mat


def make_frutiger_glass_bubble_mat(name: str, hex_col: str = "#68EEFF"):
    """Shader bulle Frutiger Aero vitrée : centre très transparent (0.14) + bord Fresnel irisé glossy."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.blend_method = "BLEND"
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    lw = nt.nodes.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.28

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.05
    ramp.color_ramp.elements[0].color = (0.14, 0.14, 0.14, 1.0)
    ramp.color_ramp.elements[1].position = 0.82
    ramp.color_ramp.elements[1].color = (0.86, 0.86, 0.86, 1.0)

    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    rgba = hex_to_rgba(hex_col, 1.0)
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = 0.03
    bsdf.inputs["Specular IOR Level"].default_value = 1.0
    bsdf.inputs["Coat Weight"].default_value = 1.0
    bsdf.inputs["Coat Roughness"].default_value = 0.02
    bsdf.inputs["Emission Color"].default_value = rgba
    bsdf.inputs["Emission Strength"].default_value = 1.15

    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(lw.outputs["Facing"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mix.inputs["Fac"])
    nt.links.new(transp.outputs["BSDF"], mix.inputs[1])
    nt.links.new(bsdf.outputs["BSDF"], mix.inputs[2])
    nt.links.new(mix.outputs["Shader"], out.inputs["Surface"])
    return mat


def set_no_shadow(obj):
    if hasattr(obj, "visible_shadow"):
        obj.visible_shadow = False
    return obj


def add_mesh_box(name: str, loc, size, mat, parent=None, rot=(0, 0, 0), no_shadow=False):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if no_shadow:
        set_no_shadow(obj)
    return obj


def add_mesh_cyl(name: str, loc, radius: float, depth: float, mat, parent=None, rot=(0, 0, 0), verts: int = 32, no_shadow=False):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    for poly in obj.data.polygons:
        poly.use_smooth = True
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if no_shadow:
        set_no_shadow(obj)
    return obj


def add_mesh_ring(name: str, loc, major_r: float, minor_r: float, mat, parent=None, rot=(0, 0, 0), no_shadow=True):
    bpy.ops.mesh.primitive_torus_add(
        major_segments=48,
        minor_segments=16,
        major_radius=major_r,
        minor_radius=minor_r,
        location=loc,
        rotation=rot,
    )
    obj = bpy.context.active_object
    obj.name = name
    for poly in obj.data.polygons:
        poly.use_smooth = True
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if no_shadow:
        set_no_shadow(obj)
    return obj


def add_mesh_sphere(name: str, loc, radius: float, mat, parent=None, scale=(1, 1, 1), no_shadow=False):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=radius, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    for poly in obj.data.polygons:
        poly.use_smooth = True
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if no_shadow:
        set_no_shadow(obj)
    return obj


def add_mesh_cone(name: str, loc, r1: float, r2: float, depth: float, mat, parent=None, rot=(0, 0, 0), verts: int = 16, no_shadow=False):
    bpy.ops.mesh.primitive_cone_add(
        vertices=verts, radius1=r1, radius2=r2, depth=depth, location=loc, rotation=rot
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.data.materials.append(mat)
    if parent:
        obj.parent = parent
    if no_shadow:
        set_no_shadow(obj)
    return obj


def add_star4_mesh(name: str, loc, outer_r: float, inner_r: float, thick: float, mat, rot=(0, 0, 0)):
    """Étoile facettée à 4 branches (SP_PrismaticGlint / VFXMesh_ImpactBurst) orientée face caméra."""
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm = bmesh.new()
    front = bm.verts.new((0, -thick, 0))
    back = bm.verts.new((0, thick, 0))
    ring = []
    for i in range(8):
        ang = (i / 8.0) * math.pi * 2.0
        rad = outer_r if (i % 2 == 0) else inner_r
        ring.append(bm.verts.new((math.cos(ang) * rad, 0.0, math.sin(ang) * rad)))
    for i in range(8):
        nxt = (i + 1) % 8
        bm.faces.new((front, ring[i], ring[nxt]))
        bm.faces.new((back, ring[nxt], ring[i]))
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.data.materials.append(mat)
    set_no_shadow(obj)
    return obj


def add_ribbon_strip(name: str, pts, w_start: float, w_end: float, mat):
    """Ruban traînée 3D lisse (TR_CleanStreak / TR_SonicRibbon)."""
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm = bmesh.new()
    rows = []
    n = len(pts)
    for idx, p in enumerate(pts):
        t = idx / max(1, n - 1)
        hw = 0.5 * (w_start * (1.0 - t) + w_end * t)
        v_top = bm.verts.new((p[0], p[1], p[2] + hw))
        v_bot = bm.verts.new((p[0], p[1], p[2] - hw))
        rows.append((v_top, v_bot))
    for i in range(n - 1):
        bm.faces.new((rows[i][0], rows[i + 1][0], rows[i + 1][1], rows[i][1]))
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    set_no_shadow(obj)
    return obj


def add_hud_rect(cam, name: str, cx: float, cy: float, w: float, h: float, z_off: float, mat):
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm = bmesh.new()
    hw, hh = w * 0.5, h * 0.5
    v1 = bm.verts.new((-hw, -hh, 0.0))
    v2 = bm.verts.new((hw, -hh, 0.0))
    v3 = bm.verts.new((hw, hh, 0.0))
    v4 = bm.verts.new((-hw, hh, 0.0))
    bm.faces.new((v1, v2, v3, v4))
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = cam
    obj.location = Vector((cx, cy, -CAM_DIST + z_off))
    obj.data.materials.append(mat)
    return obj


def add_hud_text(
    cam,
    name: str,
    text: str,
    x: float,
    y: float,
    size: float,
    hex_col: str = "#FFFFFF",
    align_x: str = "LEFT",
    align_y: str = "CENTER",
    bold: bool = True,
    z_off: float = 0.02,
):
    curve = bpy.data.curves.new(name + "_Curve", type="FONT")
    curve.body = text
    curve.size = size
    curve.align_x = align_x
    curve.align_y = align_y
    font = get_font(bold)
    if font:
        curve.font = font
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    obj.parent = cam
    obj.location = Vector((x, y, -CAM_DIST + z_off))
    obj.data.materials.append(make_unlit_mat(name + "_Mat", hex_col, 1.0, 1.0))
    return obj


def setup_world_and_camera():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.eevee.taa_render_samples = 24

    world = bpy.data.worlds.new("BG_World")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = hex_to_rgba("#1A2938", 1.0)
    bg.inputs["Strength"].default_value = 0.85

    sun_data = bpy.data.lights.new("KeySun", type="SUN")
    sun_data.energy = 2.6
    sun_data.color = (1.0, 0.97, 0.92)
    sun = bpy.data.objects.new("KeySun", sun_data)
    bpy.context.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(48), math.radians(-18), math.radians(28)), "XYZ")

    fill_data = bpy.data.lights.new("FillArea", type="AREA")
    fill_data.energy = 280.0
    fill_data.size = 14.0
    fill_data.color = (0.72, 0.88, 1.0)
    fill = bpy.data.objects.new("FillArea", fill_data)
    bpy.context.collection.objects.link(fill)
    fill.location = Vector((-6.0, -8.0, 8.0))
    fill.rotation_euler = Euler((math.radians(58), 0, math.radians(-30)), "XYZ")

    cam_data = bpy.data.cameras.new("BoardCam")
    cam_data.lens = 45.0
    cam_data.sensor_width = 36.0
    cam_data.clip_start = 0.1
    cam_data.clip_end = 200.0
    cam = bpy.data.objects.new("BoardCam", cam_data)
    bpy.context.collection.objects.link(cam)
    cam.location = Vector((0.0, -15.6, 6.4))
    direction = Vector((0.0, 0.0, 1.35)) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    return cam


def build_base_garden_stage():
    """Crée les deux parcelles mat-veloutées (Agent A gauche, Agent B droite) + séparateur central."""
    mat_grass_a = make_velvet_mat("VelvetGrassA", "#3D9A4E", roughness=0.86)
    mat_grass_b = make_velvet_mat("VelvetGrassB", "#44AD57", roughness=0.84)
    mat_soil = make_velvet_mat("VelvetSoil", "#5C4332", roughness=0.90)
    mat_border = make_velvet_mat("SteelBorder", "#A9BDC4", roughness=0.58)
    mat_divider = make_glow_mat("CenterDivider", "#A9BDC4", strength=1.2, alpha=0.85)

    for idx, (cx, gmat) in enumerate([(-3.65, mat_grass_a), (3.65, mat_grass_b)]):
        add_mesh_box(f"PlotBase_{idx}", (cx, 0.0, 0.0), (5.9, 5.0, 0.4), gmat)
        add_mesh_box(f"PlotRim_{idx}", (cx, 0.0, -0.22), (6.2, 5.3, 0.16), mat_border)
        add_mesh_box(f"LaneSoil_{idx}", (cx + 1.35, 0.0, 0.21), (2.2, 4.6, 0.05), mat_soil)

    add_mesh_box("WorldDivider", (0.0, 0.0, 1.8), (0.05, 5.8, 4.2), mat_divider, no_shadow=True)


def add_stylized_plant(loc, scale=1.0, hex_head="#5AFF50", hex_pot="#C87E4E", lean_y=0.0):
    """Plante 6 organes simplifiée mat-veloutée (face +X)."""
    x, y, z = loc
    m_pot = make_velvet_mat("PlantPot", hex_pot, roughness=0.85)
    m_stem = make_velvet_mat("PlantStem", "#3B9E44", roughness=0.82)
    m_head = make_velvet_mat("PlantHead", hex_head, roughness=0.78)
    m_eye = make_velvet_mat("PlantEye", "#111A22", roughness=0.45)

    add_mesh_cyl("P_Base", (x, y, z + 0.25 * scale), 0.42 * scale, 0.45 * scale, m_pot)
    add_mesh_cyl("P_Stem", (x + lean_y * 0.08, y, z + 0.72 * scale), 0.15 * scale, 0.65 * scale, m_stem, rot=(0, lean_y * 0.3, 0))
    add_mesh_sphere("P_Head", (x + lean_y * 0.18, y, z + 1.25 * scale), 0.45 * scale, m_head)
    add_mesh_cyl(
        "P_Snout",
        (x + 0.42 * scale + lean_y * 0.20, y, z + 1.22 * scale),
        0.16 * scale,
        0.38 * scale,
        m_head,
        rot=(0, math.radians(90) + lean_y * 0.15, 0),
    )
    add_mesh_sphere("P_EyeL", (x + 0.22 * scale + lean_y * 0.18, y + 0.22 * scale, z + 1.42 * scale), 0.09 * scale, m_eye)
    add_mesh_sphere("P_EyeR", (x + 0.22 * scale + lean_y * 0.18, y - 0.22 * scale, z + 1.42 * scale), 0.09 * scale, m_eye)


def add_stylized_zombie(loc, scale=1.0, hex_skin="#8B63D9"):
    """Zombie stylisé mat-velouté (face -X) pour valider la lisibilité du combat."""
    x, y, z = loc
    m_suit = make_velvet_mat("Z_Suit", "#2C3D4F", roughness=0.84)
    m_skin = make_velvet_mat("Z_Skin", hex_skin, roughness=0.80)
    m_eye = make_glow_mat("Z_Eye", "#FFE359", strength=1.8)

    add_mesh_box("Z_Legs", (x, y, z + 0.42 * scale), (0.34 * scale, 0.48 * scale, 0.75 * scale), m_suit)
    add_mesh_box("Z_Torso", (x, y, z + 1.12 * scale), (0.42 * scale, 0.62 * scale, 0.72 * scale), m_suit)
    add_mesh_box("Z_Head", (x, y, z + 1.75 * scale), (0.46 * scale, 0.46 * scale, 0.48 * scale), m_skin)
    add_mesh_box(
        "Z_ArmL",
        (x - 0.36 * scale, y + 0.36 * scale, z + 1.25 * scale),
        (0.55 * scale, 0.16 * scale, 0.16 * scale),
        m_skin,
    )
    add_mesh_box(
        "Z_ArmR",
        (x - 0.36 * scale, y - 0.36 * scale, z + 1.25 * scale),
        (0.55 * scale, 0.16 * scale, 0.16 * scale),
        m_skin,
    )
    add_mesh_sphere("Z_Eye", (x - 0.24 * scale, y + 0.12 * scale, z + 1.80 * scale), 0.06 * scale, m_eye)


def build_common_hud(cam, family_id: str, title: str, subtitle: str, specs_lines, mobile_note: str, sw_hexes):
    """Construit les bandeaux GW2 Moderne STRICTEMENT NEUTRES (zéro [RETENU]) + Safe-Frame 800×360."""
    m_steel = make_unlit_mat("HUD_Steel", "#A9BDC4")
    m_slate = make_unlit_mat("HUD_Slate", "#1C2B3A")
    m_slate_in = make_unlit_mat("HUD_SlateInner", "#26384B")
    m_slate_btn = make_unlit_mat("HUD_BtnSlate", "#33495F")
    m_slate_b = make_unlit_mat("HUD_BtnSlateB", "#2C495C")
    m_gold = make_unlit_mat("HUD_Gold", "#FFD859")
    m_green = make_unlit_mat("HUD_Green", "#49C652")
    m_div = make_unlit_mat("HUD_Div", "#A9BDC4", alpha=0.85)

    # 1. Bandeau supérieur (neutre : aucune sélection prématurée)
    add_hud_rect(cam, "TopBar_Frame", 0.0, 0.985, 3.92, 0.245, 0.005, m_steel)
    add_hud_rect(cam, "TopBar_Bg", 0.0, 0.985, 3.88, 0.215, 0.010, m_slate)
    add_hud_rect(cam, "TopBar_Badge", -1.68, 0.985, 0.36, 0.15, 0.015, m_green)
    add_hud_text(cam, "Txt_FamID", family_id, -1.68, 0.985, 0.088, "#102014", "CENTER", "CENTER", True, 0.025)
    add_hud_text(cam, "Txt_Title", title, -1.44, 1.022, 0.070, "#FFD859", "LEFT", "CENTER", True, 0.025)
    add_hud_text(cam, "Txt_Sub", subtitle, -1.44, 0.946, 0.043, "#D7E6EE", "LEFT", "CENTER", False, 0.025)
    add_hud_rect(cam, "TopBar_TargetPill", 1.46, 0.985, 0.88, 0.135, 0.015, m_slate_btn)
    add_hud_text(cam, "Txt_Target", "NIVEAU 4 • COMPARATIF A vs B", 1.46, 0.985, 0.039, "#FFD859", "CENTER", "CENTER", True, 0.025)

    # 2. Étiquettes Colonnes Agent A vs Agent B strictement neutres
    add_hud_rect(cam, "CenterHudLine", 0.0, 0.14, 0.012, 1.42, 0.008, m_div)
    add_hud_rect(cam, "Pill_AgentA", -1.00, 0.79, 1.28, 0.105, 0.010, m_slate_btn)
    add_hud_text(cam, "Txt_AgentA", "AGENT A — Fidèle amélioré", -1.00, 0.79, 0.045, "#E3EEF4", "CENTER", "CENTER", True, 0.02)

    add_hud_rect(cam, "Pill_AgentB", 1.00, 0.79, 1.42, 0.105, 0.010, m_slate_b)
    add_hud_text(cam, "Txt_AgentB", "AGENT B (_v2) — Spectaculaire lisible", 1.00, 0.79, 0.043, "#FFD859", "CENTER", "CENTER", True, 0.02)

    # 3. Encart Bas-Gauche : Chronologie, Couleurs Hex & Budgets
    add_hud_rect(cam, "BotL_Frame", -1.00, -0.835, 1.92, 0.51, 0.005, m_steel)
    add_hud_rect(cam, "BotL_Bg", -1.00, -0.835, 1.88, 0.48, 0.010, m_slate)
    add_hud_text(cam, "BotL_Head", "CHRONOLOGIE, TEXTURES & BUDGETS MOBILE", -1.89, -0.648, 0.044, "#FFD859", "LEFT", "CENTER", True, 0.022)
    for idx, line in enumerate(specs_lines[:5]):
        add_hud_text(cam, f"BotL_Line_{idx}", line, -1.89, -0.715 - idx * 0.068, 0.035, "#E6F1F7", "LEFT", "CENTER", False, 0.022)
    for s_idx, hx in enumerate(sw_hexes[:5]):
        sx = -1.85 + s_idx * 0.36
        add_hud_rect(cam, f"Swatch_{s_idx}", sx, -1.035, 0.08, 0.045, 0.018, make_unlit_mat(f"Sw_{s_idx}", hx))
        add_hud_text(cam, f"SwTxt_{s_idx}", hx, sx + 0.055, -1.035, 0.030, "#CFE0EA", "LEFT", "CENTER", False, 0.022)

    # 4. Encart Bas-Droite : SAFE-FRAME MOBILE 800×360
    add_hud_rect(cam, "BotR_Frame", 1.00, -0.835, 1.92, 0.51, 0.005, m_steel)
    add_hud_rect(cam, "BotR_Bg", 1.00, -0.835, 1.88, 0.48, 0.010, m_slate)
    add_hud_text(cam, "BotR_Head", "CHECK SAFE-FRAME MOBILE 800×360 (HUD GW2)", 0.11, -0.648, 0.042, "#FFD859", "LEFT", "CENTER", True, 0.022)

    sf_cx, sf_cy, sf_w, sf_h = 1.42, -0.875, 0.88, 0.396
    add_hud_rect(cam, "SF_Border", sf_cx, sf_cy, sf_w + 0.022, sf_h + 0.022, 0.014, m_gold)
    add_hud_rect(cam, "SF_Viewport", sf_cx, sf_cy, sf_w, sf_h, 0.018, make_unlit_mat("SF_Grass", "#3A8F4B"))
    add_hud_rect(cam, "SF_TopBar", sf_cx, sf_cy + 0.165, sf_w - 0.03, 0.045, 0.022, m_slate_in)
    add_hud_rect(cam, "SF_Launch", sf_cx + 0.33, sf_cy + 0.165, 0.15, 0.034, 0.025, m_green)
    for b in range(3):
        add_hud_rect(cam, f"SF_Left_{b}", sf_cx - 0.38, sf_cy + 0.06 - b * 0.065, 0.09, 0.05, 0.022, m_slate_btn)
    add_hud_rect(cam, "SF_Menu", sf_cx + 0.38, sf_cy + 0.05, 0.09, 0.05, 0.022, m_slate_btn)
    add_hud_rect(cam, "SF_Plant", sf_cx - 0.14, sf_cy - 0.05, 0.075, 0.09, 0.023, make_unlit_mat("SFP", "#5AFF50"))
    add_hud_rect(cam, "SF_Zombie", sf_cx + 0.18, sf_cy - 0.04, 0.065, 0.12, 0.023, make_unlit_mat("SFZ", "#9E6EFF"))
    add_hud_rect(cam, "SF_VfxZone", sf_cx + 0.02, sf_cy - 0.02, 0.16, 0.12, 0.024, make_unlit_mat("SFV", sw_hexes[0], alpha=0.50))

    add_hud_text(cam, "SF_Lbl", "800×360 : 0 occlusion boutons/zombies", sf_cx, sf_cy - 0.168, 0.026, "#FFFFFF", "CENTER", "CENTER", True, 0.026)
    add_hud_text(cam, "SF_Note1", "• Safe-frame 705×280 respecté", 0.11, -0.735, 0.034, "#D7E6EE", "LEFT", "CENTER", False, 0.022)
    add_hud_text(cam, "SF_Note2", mobile_note, 0.11, -0.805, 0.034, "#49C652", "LEFT", "CENTER", True, 0.022)
    add_hud_text(cam, "SF_Note3", "• Base terrain mat-veloutée", 0.11, -0.875, 0.034, "#D7E6EE", "LEFT", "CENTER", False, 0.022)
    add_hud_text(cam, "SF_Note4", "  (Roughness 0.72–0.92, Metal=0)", 0.11, -0.935, 0.031, "#A9BDC4", "LEFT", "CENTER", False, 0.022)
    add_hud_text(cam, "SF_Note5", "• Retour au calme <= 5.0 s", 0.11, -1.005, 0.034, "#FFD859", "LEFT", "CENTER", True, 0.022)


def add_royal_crown(loc, scale=1.0, rot=(0.0, 0.0, 0.0)):
    """Couronne 5 pointes sculptée pour TruffeRoi (visible en flip 360° à u=0.45)."""
    m_gold = make_velvet_mat("RoyalCrownGold", "#FFD43A", roughness=0.35, emission_str=0.45)
    m_gem = make_glow_mat("RoyalCrownGem", "#C05CFF", strength=2.6)
    pivot = bpy.data.objects.new("TruffeCrownPivot", None)
    bpy.context.collection.objects.link(pivot)
    pivot.location = Vector(loc)
    pivot.rotation_euler = Euler(rot, "XYZ")

    add_mesh_cyl("CrownBand", (0, 0, 0), 0.30 * scale, 0.13 * scale, m_gold, parent=pivot, verts=16, no_shadow=True)
    for k in range(5):
        ang = (k / 5.0) * math.pi * 2.0
        px = math.cos(ang) * 0.22 * scale
        py = math.sin(ang) * 0.22 * scale
        add_mesh_cone(f"CrownSpike_{k}", (px, py, 0.18 * scale), 0.095 * scale, 0.015 * scale, 0.28 * scale, m_gold, parent=pivot, verts=8, no_shadow=True)
    add_mesh_sphere("CrownGem", (0.29 * scale, 0, 0.02 * scale), 0.075 * scale, m_gem, parent=pivot, no_shadow=True)
    return pivot


def render_f06():
    clear_scene()
    cam = setup_world_and_camera()
    build_base_garden_stage()

    # Côté Agent A (gauche) : Paniquille simple + anneau terre
    add_stylized_plant((-4.8, -0.7, 0.2), scale=0.85, hex_head="#74E85C")
    add_stylized_zombie((-2.1, -0.4, 0.2), scale=0.9)
    m_weed_a = make_velvet_mat("WeedA", "#74E85C", roughness=0.80)
    m_ring_a = make_glow_mat("RingA", "#B88A52", strength=1.5, alpha=0.58)
    add_mesh_cyl("WeedStemA", (-3.5, 0.2, 0.75), 0.16, 0.9, m_weed_a)
    add_mesh_sphere("WeedHeadA", (-3.5, 0.2, 1.32), 0.36, m_weed_a)
    add_mesh_ring("SoilRingA", (-3.5, 0.2, 0.26), 0.85, 0.05, m_ring_a, no_shadow=True)

    # Côté Agent B (droite) : TruffeRoi avec vraie couronne en flip 360° à u=0.45 + CramponPousse 50%
    add_stylized_plant((2.15, -0.75, 0.2), scale=0.85, hex_head="#5AFF50")
    add_stylized_zombie((5.15, -0.4, 0.2), scale=0.9)
    m_king = make_velvet_mat("TruffeBody", "#7C4B9E", roughness=0.82)
    m_king_cap = make_velvet_mat("TruffeCap", "#C05CFF", roughness=0.78)
    m_ring_gold = make_glow_mat("TruffeRingB", "#FFD841", strength=2.4, alpha=0.52)
    m_glint = make_glow_mat("TruffeGlintB", "#FFF29A", strength=3.0, alpha=0.90)
    m_trail = make_unlit_mat("TruffeTrailB", "#C05CFF", alpha=0.55, strength=2.2)
    m_crampon = make_velvet_mat("CramponOrange", "#EE8030", roughness=0.80)
    m_crampon_ring = make_glow_mat("CramponStepRing", "#FFCE52", strength=2.0, alpha=0.58)

    # TruffeRoi en vol spin squash-stretch (0.38 s) centrée à X=3.00 (anneau 0.72 strictement hors voie zombie!)
    add_mesh_sphere("TruffeBody", (3.00, 0.15, 1.85), 0.42, m_king, scale=(0.86, 0.86, 1.22))
    add_mesh_sphere("TruffeHat", (3.00, 0.15, 2.24), 0.36, m_king_cap, scale=(1.12, 1.12, 0.55))
    add_royal_crown((3.14, 0.15, 2.76), scale=0.95, rot=(0.45, -1.05, 0.25))

    # Anneau FB_ShockRingCartoon_4x4 contenu sous la truffe (r=0.72 -> 3.00+0.72=3.72 < 3.90 voie zombie)
    add_mesh_ring("SoilRingB", (3.00, 0.15, 0.26), 0.72, 0.050, m_ring_gold, no_shadow=True)
    # Ruban vrille TR_CleanStreak
    trail_pts = [(3.00 + math.cos(i * 0.7) * 0.55, 0.15 + math.sin(i * 0.7) * 0.45, 0.75 + i * 0.22) for i in range(6)]
    add_ribbon_strip("WeedSpinRibbonB", trail_pts, 0.30, 0.04, m_trail)

    # Étoiles SP_PrismaticGlint 4 branches + mini-éclats (remplace les triangles blancs plats)
    for k in range(5):
        ang = (k / 5.0) * math.pi * 2.0
        add_star4_mesh(
            f"TruffeStar_{k}",
            (3.00 + math.cos(ang) * 0.88, 0.05, 2.42 + math.sin(ang) * 0.48),
            0.18,
            0.05,
            0.04,
            m_glint,
            rot=(0.0, ang * 0.4, 0.0),
        )

    # CramponPousse à côté (orange #EE8030, Hold 0.75 s, palier 50 %)
    add_mesh_cyl("CramponStem", (2.35, 1.05, 0.52), 0.16, 0.62, m_crampon)
    add_mesh_sphere("CramponHead", (2.35, 1.05, 0.92), 0.28, m_crampon)
    add_mesh_ring("CramponRing", (2.35, 1.05, 0.26), 0.62, 0.04, m_crampon_ring, no_shadow=True)

    build_common_hud(
        cam,
        "F06",
        "F06 — HERBE CRIARDE ARRACHÉE (10 HERBES)",
        "Hold 0.28–0.85 s • Restauration 0.0000 st si annulation • Spin client 0.38 s",
        [
            "• 10 herbes : CramponPousse (0.75s, palier 50%) & TruffeRoi (flip couronne u=0.45)",
            "• Annulation Hold : Pivot exact restauré 0.0000 st + 0 particule résiduelle",
            "• Arrachage : LocalTransparencyModifier=1 + spin 0.38 s + 2 billboards fusionnés",
            "• Textures : IC_ScreamBurst.png, FB_ShockRingCartoon_4x4.png, SP_PrismaticGlint",
            "• Audio vérifié : Weed_PaniquilleScream..Weed_TruffeRoiScream | Cull 90 st, 28/14 BB",
        ],
        "• 2 billboards IC_ScreamBurst",
        ["#74E85C", "#EE8030", "#52E0FF", "#C05CFF", "#FFD841"],
    )

    bpy.context.scene.render.filepath = os.path.join(OUTPUT_DIR, "planche_F06_herbe_criarde.png")
    bpy.ops.render.render(write_still=True)


def render_f07():
    clear_scene()
    cam = setup_world_and_camera()
    build_base_garden_stage()

    # Agent A : 3 orbes verts en ligne droite
    add_stylized_plant((-4.9, 0.4, 0.2), scale=0.85)
    add_stylized_zombie((-2.0, 0.0, 0.2), scale=0.9)
    m_orb_g = make_glow_mat("OrbGreen", "#5AFF76", strength=2.6)
    for i in range(3):
        t = i / 2.0
        add_mesh_sphere(f"OrbA_{i}", (-4.4 + t * 1.7, -0.6, 0.8 + t * 0.4), 0.20, m_orb_g, no_shadow=True)

    # Agent B (_v2 corrigé) : BrainCash + GoldenHarvest + Organe double anneau cyan + LootCapsule mince translucide
    add_stylized_plant((2.05, 0.35, 0.2), scale=0.85)
    add_stylized_zombie((5.25, -0.35, 0.2), scale=0.9)
    m_gold = make_glow_mat("OrbGold", "#FFD43A", strength=2.8)
    m_cyan = make_glow_mat("OrbCyan", "#46E4FF", strength=2.8)
    m_beam_slender = make_unlit_mat("CapsuleBeamSlender", "#FFD644", alpha=0.28, strength=2.0)
    m_beam_core = make_unlit_mat("CapsuleBeamCore", "#FFF5B8", alpha=0.45, strength=2.6)
    m_cyan_beam = make_unlit_mat("OrganBeamSlender", "#46E4FF", alpha=0.24, strength=2.0)
    m_ribbon = make_unlit_mat("RibbonTrail", "#5AFF76", alpha=0.55, strength=2.2)

    # Arc parabolique 2.20 st avec ruban TR_CleanStreak vers propriétaire (isOwner=true)
    arc_pts = []
    for i in range(7):
        alpha = i / 6.0
        arc_pts.append((2.15 + alpha * 1.55, -0.85 + alpha * 0.35, 0.72 + math.sin(alpha * math.pi) * 2.05))
    add_ribbon_strip("CashArcRibbon", arc_pts, 0.22, 0.05, m_ribbon)
    add_mesh_sphere("BrainCashB", (2.92, -0.68, 2.77), 0.25, m_orb_g, no_shadow=True)
    add_mesh_sphere("GoldenHarvestB", (2.55, -0.95, 1.78), 0.30, m_gold, no_shadow=True)
    add_star4_mesh("GoldenGlint", (2.55, -1.05, 2.25), 0.20, 0.05, 0.03, m_gold)

    # Orbe Organe cyan + DOUBLE anneau gyroscopique + faisceau mince translucide
    add_mesh_sphere("OrganOrbB", (3.55, 0.65, 1.50), 0.24, m_cyan, no_shadow=True)
    add_mesh_ring("OrganCyanRingOuter", (3.55, 0.65, 1.50), 0.54, 0.036, m_cyan, rot=(0.65, 0.2, 0.0))
    add_mesh_ring("OrganCyanRingInner", (3.55, 0.65, 1.50), 0.40, 0.028, m_cyan, rot=(-0.65, -0.35, 0.0))
    add_mesh_cone("OrganBeamThin", (3.55, 0.65, 2.55), 0.14, 0.04, 2.1, m_cyan_beam, verts=16, no_shadow=True)

    # LootCapsule rare : faisceau fin & translucide (Width 1.90->0.65, Transparency 0.28->0.85->1.0) -> 0 occlusion zombie!
    add_mesh_cyl("CapsuleBody", (4.30, 1.35, 0.58), 0.28, 0.60, m_gold, verts=16)
    add_mesh_ring("CapsuleHaloRing", (4.30, 1.35, 0.28), 0.56, 0.04, m_gold)
    add_mesh_cone("CapsuleBeamOuter", (4.30, 1.35, 2.35), 0.22, 0.075, 3.3, m_beam_slender, verts=20, no_shadow=True)
    add_mesh_cone("CapsuleBeamCore", (4.30, 1.35, 1.85), 0.08, 0.02, 2.3, m_beam_core, verts=16, no_shadow=True)
    for k in range(4):
        add_star4_mesh(
            f"CapsuleGlint_{k}",
            (4.30 + ((k % 2) * 2 - 1) * 0.28, 1.25, 1.25 + k * 0.52),
            0.16,
            0.04,
            0.03,
            m_gold,
        )

    build_common_hud(
        cam,
        "F07",
        "F07 — RÉCOMPENSES, ORBES & LOOT CAPSULE",
        "BrainCash • GoldenHarvest • Organe double anneau • LootCapsule faisceau fin",
        [
            "• Vol magnétique 2.20 st (isOwner == true) • Organe : 2 anneaux gyro + TR_BeamTexture",
            "• LootCapsule 2.5 s : faisceau fin translucide (1.90->0.65, 0.28..1.0) • <= 5 HL",
            "• HUD Badge : UIScale mis en cache + debounce 0.24 s (plafond strict <= 1.26x)",
            "• Textures : TR_BeamTexture, TR_CleanStreak, IC_CashSpark, SP_PrismaticGlint",
            "• Audio vérifié : Orb_Collect, Organ_Collect, UI_CapsuleRare | Leger sans trails",
        ],
        "• UIScale <= 1.26x + 0 occlusion",
        ["#5AFF76", "#FFD43A", "#46E4FF", "#A272FF", "#FFFFFF"],
    )

    bpy.context.scene.render.filepath = os.path.join(OUTPUT_DIR, "planche_F07_recompenses.png")
    bpy.ops.render.render(write_still=True)


def render_f08():
    clear_scene()
    cam = setup_world_and_camera()
    build_base_garden_stage()

    m_slate_vp = make_velvet_mat("LabViewport", "#1C2B3A", roughness=0.76)
    m_frame_vp = make_velvet_mat("LabFrame", "#A9BDC4", roughness=0.52)
    m_organ_g = make_velvet_mat("OrgGreen", "#5AFF50", roughness=0.78)
    m_organ_b = make_velvet_mat("OrgBlue", "#41D7FF", roughness=0.78)
    m_dna = make_glow_mat("DNACollar", "#00F0FF", strength=2.9)
    m_gold_dna = make_glow_mat("DNAGold", "#FFD859", strength=3.0)
    m_lab_beam = make_unlit_mat("LabFusionBeam", "#27D7FF", alpha=0.30, strength=2.2)

    # Agent A (gauche) : ViewportFrame simple
    add_mesh_box("LabBackA", (-3.6, 0.9, 1.9), (4.0, 0.25, 3.0), m_slate_vp)
    add_mesh_cyl("OrgA_Base", (-3.6, 0.4, 0.8), 0.4, 0.4, m_organ_g)
    add_mesh_cyl("OrgA_Stem", (-3.6, 0.4, 1.4), 0.16, 0.6, m_organ_g)
    add_mesh_sphere("OrgA_Core", (-3.6, 0.4, 2.05), 0.36, m_organ_g)
    add_mesh_sphere("OrgA_Head", (-3.6, 0.4, 2.65), 0.32, m_organ_b)

    # Agent B (droite) : ViewportFrame GW2 (0 ParticleEmitter) + 6 organes + GraftBridge_* + 6 pilules ExplodedLabel_*
    add_mesh_box("LabFrameB", (2.95, 1.1, 1.95), (4.25, 0.2, 3.20), m_frame_vp)
    add_mesh_box("LabBackB", (2.95, 0.96, 1.95), (4.00, 0.2, 2.95), m_slate_vp)
    add_mesh_cyl("OrgB_Base", (2.95, 0.3, 0.72), 0.40, 0.34, m_organ_g)
    add_mesh_cyl("OrgB_Stem", (2.95, 0.3, 1.25), 0.15, 0.46, m_organ_g)
    add_mesh_sphere("OrgB_Core", (2.95, 0.3, 1.85), 0.36, m_organ_b)
    add_mesh_box("OrgB_Limbs", (3.85, 0.3, 1.85), (0.52, 0.22, 0.22), m_organ_b)
    add_mesh_sphere("OrgB_Head", (2.95, 0.3, 2.50), 0.34, m_organ_g)
    add_mesh_cone("OrgB_Hat", (2.95, 0.3, 3.02), 0.36, 0.05, 0.34, m_gold_dna, verts=16)

    # Colliers ADN GraftBridge_* + Triple anneau évidé + 8 étoiles facettées 3D VFXMesh_ImpactBurst
    add_mesh_ring("Bridge_1", (2.95, 0.3, 1.54), 0.30, 0.045, m_dna)
    add_mesh_ring("Bridge_2", (2.95, 0.3, 2.18), 0.32, 0.045, m_dna)
    add_mesh_ring("DNATriple_1", (2.95, 0.3, 1.95), 0.98, 0.032, m_gold_dna, rot=(0.4, 0.5, 0.2))
    add_mesh_ring("DNATriple_2", (2.95, 0.3, 1.95), 1.15, 0.032, m_dna, rot=(-0.4, 0.3, 0.6))
    for i in range(6):
        ang = (i / 6.0) * math.pi * 2.0
        add_star4_mesh(
            f"Star3D_{i}",
            (2.95 + math.cos(ang) * 1.25, 0.12, 1.95 + math.sin(ang) * 0.85),
            0.14,
            0.045,
            0.04,
            m_gold_dna,
            rot=(0.0, ang * 0.5, 0.0),
        )

    # Table LabFusion monde à droite : socle + double hélice VFXMesh_DNAHelix + faisceau TR_BeamTexture
    add_mesh_cyl("WorldLabTable", (5.55, -0.45, 0.55), 0.56, 0.7, m_frame_vp, verts=20)
    add_mesh_ring("WorldFusionRing", (5.55, -0.45, 0.95), 0.52, 0.04, m_dna)
    add_mesh_cone("WorldFusionBeam", (5.55, -0.45, 2.10), 0.28, 0.12, 2.3, m_lab_beam, verts=20, no_shadow=True)
    for h in range(4):
        z_h = 1.15 + h * 0.38
        ang = h * 0.9
        add_mesh_sphere(f"HelixA_{h}", (5.55 + math.cos(ang) * 0.26, -0.45 + math.sin(ang) * 0.26, z_h), 0.07, m_dna, no_shadow=True)
        add_mesh_sphere(f"HelixB_{h}", (5.55 - math.cos(ang) * 0.26, -0.45 - math.sin(ang) * 0.26, z_h), 0.07, m_gold_dna, no_shadow=True)

    build_common_hud(
        cam,
        "F08",
        "F08 — LABO 3D : ÉCLATEMENT, GREFFE & NAISSANCE HYBRIDE",
        "RÈGLE MOTEUR : 0 ParticleEmitter dans ViewportFrame (3D Mesh/Tween + UI projetée)",
        [
            "• Éclatement : 0.06 s micro-tremble + Back.Out + 6 pilules ExplodedLabel_*",
            "• Greffe : VFXMesh_ShockRing + squash 3D + pulse cascade GraftBridge_* (0.26 s)",
            "• Naissance : triple anneau ADN 3D + 12 facettes VFXMesh_ImpactBurst (6 en Leger)",
            "• Monde LabFusion : VFXMesh_DNAHelix + TR_BeamTexture + FB_ShockRingCartoon_4x4",
            "• Zéro modification UI/gameplay/rigs • Audio : Lab_Explode/Graft/HybridBirth",
        ],
        "• 0 ParticleEmitter en VP",
        ["#00F0FF", "#5AFF50", "#FFD859", "#1C2B3A", "#A9BDC4"],
    )

    # 6 pilules projetées ExplodedLabel_* affichées proprement dans le ViewportFrame Agent B (sans chevauchement)
    m_pill_bg = make_unlit_mat("PillBg", "#1C2B3A", alpha=0.95)
    m_pill_edge = make_unlit_mat("PillEdge", "#00F0FF")
    m_tick = make_unlit_mat("PillTick", "#A9BDC4", alpha=0.80)
    pills_spec = [
        ("Hat", 0.34, 0.56, 0.19, 0.56, "#FFD859"),
        ("Head", 0.34, 0.42, 0.19, 0.42, "#5AFF50"),
        ("Limbs", 1.18, 0.31, 0.98, 0.27, "#41D7FF"),
        ("Core", 0.34, 0.27, 0.19, 0.24, "#41D7FF"),
        ("Stem", 0.34, 0.13, 0.19, 0.11, "#5AFF50"),
        ("Base", 0.34, -0.01, 0.19, -0.02, "#A9BDC4"),
    ]
    for pname, px, py, tx, ty, col_hex in pills_spec:
        add_hud_rect(cam, f"ExplPillEd_{pname}", px, py, 0.23, 0.068, 0.020, m_pill_edge)
        add_hud_rect(cam, f"ExplPillBg_{pname}", px, py, 0.218, 0.056, 0.022, m_pill_bg)
        add_hud_text(cam, f"ExplPillTxt_{pname}", pname, px, py, 0.032, col_hex, "CENTER", "CENTER", True, 0.026)
        # Trait de rappel vers l'organe
        mx = 0.5 * (px + tx)
        my = 0.5 * (py + ty)
        add_hud_rect(cam, f"ExplTick_{pname}", mx, my, abs(px - tx) * 0.65, 0.008, 0.019, m_tick)

    bpy.context.scene.render.filepath = os.path.join(OUTPUT_DIR, "planche_F08_labo_3d.png")
    bpy.ops.render.render(write_still=True)


def render_f09():
    clear_scene()
    cam = setup_world_and_camera()
    build_base_garden_stage()

    # Agent A (gauche) : 2 plantes + anneau vert simple
    add_stylized_plant((-4.6, 0.6, 0.2), scale=0.85)
    add_stylized_plant((-4.6, -0.9, 0.2), scale=0.85)
    add_stylized_zombie((-2.0, -0.2, 0.2), scale=0.9)
    m_aura_a = make_glow_mat("JuiceRingA", "#62E87A", strength=1.7, alpha=0.58)
    add_mesh_ring("JuiceWaveA", (-4.4, -0.1, 0.26), 1.45, 0.05, m_aura_a)

    # Agent B (_v2 REDESIGN COMPLET) : 3 plantes survoltées avec double anneau orbital ±18°,
    # étoiles FB_JuiceOverdrive_4x4 / SP_PrismaticGlint par élément et projectiles TR_SonicRibbon!
    plant_specs = [
        ((2.15, 1.15, 0.2), "#5AFF88", "#FFD43A", "#27D7FF"),   # Neutre / Or-Cyan
        ((2.15, -0.05, 0.2), "#FF6928", "#FF6928", "#FFF0A8"),  # Feu
        ((2.15, -1.25, 0.2), "#73E1FF", "#73E1FF", "#FFFFFF"),  # Gel
    ]
    for idx, (pc, head_hex, r1_hex, r2_hex) in enumerate(plant_specs):
        add_stylized_plant(pc, scale=0.85, hex_head=head_hex, lean_y=0.35)
        m_r1 = make_glow_mat(f"OrbRingA_{idx}", r1_hex, strength=2.6, alpha=0.72)
        m_r2 = make_glow_mat(f"OrbRingB_{idx}", r2_hex, strength=2.8, alpha=0.78)
        cx, cy, cz = pc[0], pc[1], pc[2] + 0.92
        # Double anneau orbital VFXMesh_ShockRing incliné strictement à +18° et -18°
        add_mesh_ring(f"OrbitalPlus18_{idx}", (cx, cy, cz), 0.72, 0.032, m_r1, rot=(math.radians(18), 0.25, 0.0))
        add_mesh_ring(f"OrbitalMinus18_{idx}", (cx, cy, cz), 0.60, 0.026, m_r2, rot=(math.radians(-18), -0.35, 0.0))
        # Éclats FB_JuiceOverdrive_4x4 / SP_PrismaticGlint en étoile 4 branches (zéro confetti plat!)
        for k in range(3):
            ang = (k / 3.0) * math.pi * 2.0 + idx * 0.5
            add_star4_mesh(
                f"OverdriveStar_{idx}_{k}",
                (cx + math.cos(ang) * 0.58, cy + math.sin(ang) * 0.35, cz + 0.45 + k * 0.20),
                0.15,
                0.042,
                0.03,
                m_r2,
            )

    add_stylized_zombie((5.20, -0.05, 0.2), scale=0.9)

    # Phase 2 : Onde d'activation crantée au sol FB_ShockRingCartoon_4x4 (0..0.35 s, translucide)
    m_gold_wave = make_glow_mat("JuiceWaveB", "#FFD43A", strength=2.5, alpha=0.55)
    m_cyan_wave = make_glow_mat("JuiceCyanB", "#27D7FF", strength=2.6, alpha=0.60)
    add_mesh_ring("ShockwaveOuter", (2.85, -0.05, 0.26), 1.95, 0.05, m_gold_wave)
    add_mesh_ring("ShockwaveInner", (2.85, -0.05, 0.27), 1.25, 0.04, m_cyan_wave)

    # Phase 3 : Projectiles boostés en vol avec traînées sinusoïdales TR_SonicRibbon vers le zombie!
    m_proj_fire = make_glow_mat("BoostProjFire", "#FF6928", strength=3.0)
    m_rib_fire = make_unlit_mat("SonicRibbonFire", "#FFD43A", alpha=0.65, strength=2.5)
    m_proj_ice = make_glow_mat("BoostProjIce", "#73E1FF", strength=3.0)
    m_rib_ice = make_unlit_mat("SonicRibbonIce", "#73E1FF", alpha=0.65, strength=2.5)

    rib1 = [(2.6 + i * 0.32, -0.05 + math.sin(i * 1.4) * 0.12, 1.22) for i in range(6)]
    add_ribbon_strip("SonicTrail_Fire", rib1, 0.26, 0.04, m_rib_fire)
    add_mesh_sphere("BoostBullet_Fire", rib1[-1], 0.16, m_proj_fire, no_shadow=True)

    rib2 = [(2.55 + i * 0.28, -1.10 + math.sin(i * 1.4) * 0.10, 1.18) for i in range(5)]
    add_ribbon_strip("SonicTrail_Ice", rib2, 0.22, 0.04, m_rib_ice)
    add_mesh_sphere("BoostBullet_Ice", rib2[-1], 0.14, m_proj_ice, no_shadow=True)

    build_common_hud(
        cam,
        "F09",
        "F09 — COUP DE JUS / SURVOLTAGE (4.0 S • 0 HIGHLIGHT)",
        "Jauge 100/100 -> Onde 0..0.35 s -> Orbites ±18° & TR_SonicRibbon -> Fin 0.25+0.14 s",
        [
            "• RÈGLE STRICTE : 0 Highlight (budget 31 préservé) • Son : Plant_Fertilize",
            "• [RECOMMANDATION FUTURE NON APPLIQUÉE] : clé dédiée Juice_Activate",
            "• 0.35–3.75 s : 2x VFXMesh_ShockRing (±18°) + FB_JuiceOverdrive_4x4 (Rate 6/s | 3/s)",
            "• Projectiles boostés : TR_SonicRibbon (burst <= 6, cap parcelle <= 45/s sur 15–20 pl.)",
            "• 3.75–4.00+ s : contraction anneaux 0.25 s + micro-flash 0.14 s -> 0 résidu",
        ],
        "• 0 Highlight, Rate 6/3, ±18°",
        ["#FFD43A", "#27D7FF", "#FF6928", "#73E1FF", "#A5FF37"],
    )

    bpy.context.scene.render.filepath = os.path.join(OUTPUT_DIR, "planche_F09_coup_de_jus.png")
    bpy.ops.render.render(write_still=True)


def render_f10():
    clear_scene()
    cam = setup_world_and_camera()
    build_base_garden_stage()

    # Agent A (gauche) : pluie simple + gouttes droites sur pelouse mat-veloutée
    add_stylized_plant((-4.6, -0.5, 0.2), scale=0.85)
    add_stylized_zombie((-2.0, -0.3, 0.2), scale=0.9)
    m_drop_a = make_unlit_mat("DropA", "#41D7FF", alpha=0.52, strength=1.8)
    for i in range(10):
        rx = -5.3 + (i % 5) * 0.78
        ry = -1.2 + (i // 5) * 1.8
        rz = 1.6 + (i % 3) * 0.75
        add_mesh_cyl(f"RainDropA_{i}", (rx, ry, rz), 0.025, 0.42, m_drop_a, no_shadow=True)

    # Agent B (_v2 corrigé) : pelouse 100 % mat-veloutée exposée + bordures fines catégories (Metalness=0 verrouillé)
    cat_trims = [
        ("BrainrotCore", (1.45, 1.55, 0.22), "#5AFF50", 0.82),
        ("FrutigerAero", (2.65, 1.55, 0.22), "#62E87A", 0.78),
        ("Cyberpunk", (1.45, -1.55, 0.22), "#00F0FF", 0.76),  # Metalness=0 strictement verrouillé!
        ("Cristal", (2.65, -1.55, 0.22), "#E8FAFF", 0.76),
    ]
    for cname, ploc, chex, rough in cat_trims:
        trim_mat = make_velvet_mat(f"Trim_{cname}", chex, roughness=rough, emission_str=0.06)
        add_mesh_box(f"CatTrim_{cname}", ploc, (1.05, 0.26, 0.04), trim_mat)

    add_stylized_plant((2.25, 0.0, 0.20), scale=0.85, hex_head="#62E87A")
    add_stylized_zombie((5.15, -0.2, 0.20), scale=0.9)

    # Bulles Frutiger Aero vitrées, glossy et translucides dans la bande haute Y=6..18 (au-dessus du combat!)
    m_glass_cyan = make_frutiger_glass_bubble_mat("GlassBubbleCyan", "#41D7FF")
    m_glass_mint = make_frutiger_glass_bubble_mat("GlassBubbleMint", "#74FFB8")
    m_glass_viol = make_frutiger_glass_bubble_mat("GlassBubbleViol", "#CD78FF")
    m_spec_hi = make_unlit_mat("BubbleHighlight", "#FFFFFF", alpha=0.82, strength=2.4)
    m_glint = make_glow_mat("GlintB", "#FFF4B2", strength=2.8, alpha=0.88)
    m_drop_b = make_unlit_mat("DropB", "#41D7FF", alpha=0.45, strength=2.0)

    bubbles = [
        ((1.85, 0.85, 2.75), 0.34, m_glass_cyan),
        ((2.95, 1.15, 3.15), 0.44, m_glass_mint),
        ((4.05, 0.75, 2.90), 0.38, m_glass_cyan),
        ((4.95, 1.05, 3.25), 0.32, m_glass_viol),
        ((2.50, -0.95, 2.68), 0.28, m_glass_cyan),
        ((3.85, -1.05, 3.00), 0.36, m_glass_mint),
    ]
    for idx, (bloc, br, bmat) in enumerate(bubbles):
        add_mesh_sphere(f"FrutigerBubble_{idx}", bloc, br, bmat, no_shadow=True)
        # Reflet fenêtre glossy blanc caractéristique Frutiger Aero
        add_mesh_sphere(
            f"BubbleSpec_{idx}",
            (bloc[0] - br * 0.32, bloc[1] - br * 0.55, bloc[2] + br * 0.34),
            br * 0.22,
            m_spec_hi,
            scale=(1.1, 0.35, 0.75),
            no_shadow=True,
        )

    # Gouttes inclinées SP_WaterDroplet_Clean + étoiles 4 branches SP_PrismaticGlint (0 ombre portée!)
    for d in range(8):
        dx = 1.75 + (d % 4) * 1.05
        dy = -0.85 + (d // 4) * 1.75
        dz = 2.05 + (d % 2) * 0.65
        add_mesh_cyl(f"DropB_{d}", (dx, dy, dz), 0.022, 0.48, m_drop_b, rot=(0.1, 0.16, 0.0), no_shadow=True)
        if d % 2 == 0:
            add_star4_mesh(f"GlintStar_{d}", (dx + 0.32, dy, dz + 0.32), 0.13, 0.036, 0.025, m_glint)

    build_common_hud(
        cam,
        "F10",
        "F10 — 10 MÉTÉOS, 4 CATÉGORIES & FRUTIGER AERO",
        "Remplace Texture = [VIDE] dans WeatherVisuals • Sol mat-velouté (0.72–0.92, Metal=0)",
        [
            "• 6 Locales + 4 Globales • Catégories : FB_PeaPop_4x4 (BrainrotCore), Metalness=0",
            "• Bulles glossy vitrées (SP_FrutigerBubble_Prism, FB_FrutigerBubbles_4x4) en Y=6..18",
            "• Mode Léger : catEm.Enabled = false (allowAmbientCategoryParticles = false)",
            "• Clamp double météo strict : cumul <= 34/s (Élevé) | <= 15/s (Léger) • Cull 90 st",
            "• Audio : Weather_Alert, Amb_Rain, Amb_Storm (Weather_SolarOverdrive [FUTUR])",
        ],
        "• Bulles vitrées Y=6..18",
        ["#41D7FF", "#62E87A", "#5AFF50", "#FF41A5", "#FFD43A"],
    )

    bpy.context.scene.render.filepath = os.path.join(OUTPUT_DIR, "planche_F10_meteo_frutiger_aero.png")
    bpy.ops.render.render(write_still=True)


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    render_f06()
    render_f07()
    render_f08()
    render_f09()
    render_f10()
    print("ALL_5_PLANCHES_RENDERED_OK")


if __name__ == "__main__":
    main()
