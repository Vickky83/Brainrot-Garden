"""
Générateur Blender 5.3 du gabarit de calibration Brainrot Garden (Étape 21).
Produit :
  - blender/templates/Plant_Calibration_Template_v1.blend
  - blender/exports/calibration/CalibrationWitness_Full.glb
  - blender/exports/calibration/{Base,Stem,Core,Head,Limbs,Hat}_CalibrationWitness.glb
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector

STUD_TO_M = 0.28

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
TEMPLATE_PATH = os.path.join(ROOT_DIR, "templates", "Plant_Calibration_Template_v1.blend")
EXPORT_DIR = os.path.join(ROOT_DIR, "exports", "calibration")


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0


def ensure_collection(name: str, parent=None):
    col = bpy.data.collections.new(name)
    if parent is None:
        bpy.context.scene.collection.children.link(col)
    else:
        parent.children.link(col)
    return col


def make_material(name: str, srgb_color, metallic=0.0, roughness=0.45, emission=None, emission_strength=0.0):
    def to_linear(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        lin = (to_linear(srgb_color[0]), to_linear(srgb_color[1]), to_linear(srgb_color[2]), 1.0)
        bsdf.inputs["Base Color"].default_value = lin
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        if emission is not None and "Emission Color" in bsdf.inputs:
            elin = (to_linear(emission[0]), to_linear(emission[1]), to_linear(emission[2]), 1.0)
            bsdf.inputs["Emission Color"].default_value = elin
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def create_mesh_object(name: str, bm: bmesh.types.BMesh, col, mat, location=(0.0, 0.0, 0.0)):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(mesh)
    bm.free()

    for poly in mesh.polygons:
        poly.use_smooth = True

    obj = bpy.data.objects.new(name, mesh)
    obj.location = Vector(location)
    if mat:
        mesh.materials.append(mat)
    col.objects.link(obj)
    return obj


def create_empty(name: str, col, parent_obj, local_pos_m):
    empty = bpy.data.objects.new(name, None)
    empty.empty_display_type = "ARROWS"
    empty.empty_display_size = 0.06
    col.objects.link(empty)
    empty.parent = parent_obj
    empty.location = Vector(local_pos_m)
    return empty


def build_guides(col):
    guide_mat = make_material("Mat_Calibration_Guide", (0.25, 0.85, 0.45), roughness=0.8)
    arrow_mat = make_material("Mat_Calibration_ForwardX", (1.0, 0.25, 0.35), roughness=0.5)

    # Case de jardin 7.6 x 7.6 studs = 2.128 x 2.128 m
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= 7.6 * STUD_TO_M
        v.co.y *= 7.6 * STUD_TO_M
        v.co.z = (v.co.z * 0.02) - 0.01
    tile = create_mesh_object("Guide_Tile_7p6_Studs", bm, col, guide_mat)
    tile.display_type = "WIRE"

    # Fleche indiquant +X (cote Zombies)
    bm_a = bmesh.new()
    bmesh.ops.create_cone(bm_a, cap_ends=True, cap_tris=True, segments=12, radius1=0.09, radius2=0.0, depth=0.35)
    for v in bm_a.verts:
        # Oriente le cone vers +X
        x_old, z_old = v.co.x, v.co.z
        v.co.x = z_old + 1.15
        v.co.z = -x_old + 0.08
    create_mesh_object("Guide_Forward_PlusX", bm_a, col, arrow_mat)

    # Gabarit hauteur max 5 studs = 1.40 m
    bm_h = bmesh.new()
    bmesh.ops.create_cube(bm_h, size=1.0)
    for v in bm_h.verts:
        v.co.x *= 4.0 * STUD_TO_M
        v.co.y *= 4.0 * STUD_TO_M
        v.co.z = (v.co.z + 0.5) * (5.0 * STUD_TO_M)
    frame = create_mesh_object("Guide_MaxHeight_5Studs", bm_h, col, guide_mat)
    frame.display_type = "WIRE"


def append_squashed_uvsphere(bm, u_seg, v_seg, scale_xyz, offset_xyz):
    res = bmesh.ops.create_uvsphere(bm, u_segments=u_seg, v_segments=v_seg, radius=0.5)
    sx, sy, sz = scale_xyz
    ox, oy, oz = offset_xyz
    for v in res["verts"]:
        v.co = Vector((v.co.x * sx + ox, v.co.y * sy + oy, v.co.z * sz + oz))


def append_cylinder_segment(bm, segs, radius_bottom, radius_top, height, z_offset=0.0, rings=5):
    ring_verts = []
    for r in range(rings + 1):
        t = r / rings
        rad = radius_bottom * (1.0 - t) + radius_top * t
        z = z_offset + t * height
        loop = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            loop.append(bm.verts.new((math.cos(ang) * rad, math.sin(ang) * rad, z)))
        ring_verts.append(loop)

    for r in range(rings):
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((ring_verts[r][s], ring_verts[r][sn], ring_verts[r + 1][sn], ring_verts[r + 1][s]))

    bm.faces.new(list(reversed(ring_verts[0])))
    bm.faces.new(ring_verts[-1])


def append_torus(bm, major_r, minor_r, major_seg, minor_seg, offset_xyz=(0.0, 0.0, 0.0), rot_y=0.0):
    ox, oy, oz = offset_xyz
    cos_y, sin_y = math.cos(rot_y), math.sin(rot_y)
    grid = []
    for i in range(major_seg):
        theta = (i / major_seg) * math.tau
        ct, st = math.cos(theta), math.sin(theta)
        ring = []
        for j in range(minor_seg):
            phi = (j / minor_seg) * math.tau
            cp, sp = math.cos(phi), math.sin(phi)
            x0 = (major_r + minor_r * cp) * ct
            y0 = (major_r + minor_r * cp) * st
            z0 = minor_r * sp
            xr = x0 * cos_y + z0 * sin_y + ox
            yr = y0 + oy
            zr = -x0 * sin_y + z0 * cos_y + oz
            ring.append(bm.verts.new((xr, yr, zr)))
        grid.append(ring)

    for i in range(major_seg):
        inext = (i + 1) % major_seg
        for j in range(minor_seg):
            jnext = (j + 1) % minor_seg
            bm.faces.new((grid[i][j], grid[inext][j], grid[inext][jnext], grid[i][jnext]))


def build_base_organ(col, origin_m):
    # Base: 0.80 studs haut (0.224 m), 3.1 studs diametre (0.868 m), minZ = 0.0
    bm = bmesh.new()
    append_cylinder_segment(bm, segs=28, radius_bottom=0.43, radius_top=0.30, height=0.224, z_offset=0.0, rings=5)
    # 4 contreforts de racines autour du socle
    for i in range(4):
        ang = i * (math.pi * 0.5) + math.pi * 0.25
        res = bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.14)
        for v in res["verts"]:
            vx = v.co.x * 1.4
            vy = v.co.y * 0.75
            vz = (v.co.z + 0.14) * 0.48
            rx = vx * math.cos(ang) - vy * math.sin(ang) + math.cos(ang) * 0.34
            ry = vx * math.sin(ang) + vy * math.cos(ang) + math.sin(ang) * 0.34
            v.co = Vector((rx, ry, max(0.0, vz)))

    mat = make_material("Mat_Witness_Base", (0.48, 0.31, 0.19), roughness=0.72)
    obj = create_mesh_object("Base_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Bottom", col, obj, (0.0, 0.0, 0.0))
    create_empty("Attach_Top", col, obj, (0.0, 0.0, 0.80 * STUD_TO_M))
    return obj


def build_stem_organ(col, origin_m):
    # Stem: 1.70 studs haut (0.476 m)
    bm = bmesh.new()
    append_cylinder_segment(bm, segs=28, radius_bottom=0.11, radius_top=0.088, height=0.476, z_offset=0.0, rings=6)
    append_torus(bm, major_r=0.105, minor_r=0.025, major_seg=20, minor_seg=8, offset_xyz=(0.0, 0.0, 0.252))

    mat = make_material("Mat_Witness_Stem", (0.24, 0.72, 0.30), roughness=0.52)
    obj = create_mesh_object("Stem_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Bottom", col, obj, (0.0, 0.0, 0.0))
    create_empty("Attach_Core", col, obj, (0.35 * STUD_TO_M, 0.0, 0.90 * STUD_TO_M))
    create_empty("Attach_Limbs", col, obj, (0.0, 0.0, 0.95 * STUD_TO_M))
    create_empty("Attach_Left", col, obj, (0.0, 0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Right", col, obj, (0.0, -0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Top", col, obj, (0.0, 0.0, 1.70 * STUD_TO_M))
    return obj


def build_core_organ(col, origin_m):
    # Core: gemme energetique orientee +X
    bm = bmesh.new()
    append_squashed_uvsphere(bm, 18, 10, (0.14, 0.24, 0.28), (0.0, 0.0, 0.0))
    append_torus(bm, major_r=0.135, minor_r=0.026, major_seg=18, minor_seg=8, offset_xyz=(0.02, 0.0, 0.0), rot_y=math.pi * 0.5)

    mat = make_material("Mat_Witness_Core", (0.20, 0.90, 1.0), roughness=0.25, emission=(0.20, 0.90, 1.0), emission_strength=1.2)
    obj = create_mesh_object("Core_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Bottom", col, obj, (0.0, 0.0, 0.0))
    return obj


def build_limbs_organ(col, origin_m):
    # Limbs: 2 feuilles asymetriques +/-Y (Z dans Roblox)
    bm = bmesh.new()
    for side in (-1.0, 1.0):
        res = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=0.5)
        for v in res["verts"]:
            vx = v.co.x * 0.22
            vy = v.co.y * 0.44 + side * 0.28
            vz = v.co.z * 0.08 + abs(v.co.y) * 0.09
            v.co = Vector((vx, vy, vz))

    mat = make_material("Mat_Witness_Limbs", (0.36, 0.85, 0.28), roughness=0.45)
    obj = create_mesh_object("Limbs_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Center", col, obj, (0.0, 0.0, 0.0))
    return obj


def build_head_organ(col, origin_m):
    # Head: tete bulbeuse + canon oriente vers +X + Muzzle asymetrique
    bm = bmesh.new()
    # Tete principale (z de 0 a 0.434 m)
    append_squashed_uvsphere(bm, 20, 10, (0.48, 0.45, 0.44), (0.0, 0.0, 0.22))
    # Canon pointant en +X jusqu'a x = 0.434 m (1.55 studs)
    res_barrel = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=16, radius1=0.11, radius2=0.14, depth=0.24)
    for v in res_barrel["verts"]:
        vx = v.co.z + 0.314
        vy = v.co.y
        vz = -v.co.x + 0.2184
        v.co = Vector((vx, vy, vz))
    # Deux yeux stylises orientes +X
    for y_eye in (-0.11, 0.11):
        append_squashed_uvsphere(bm, 10, 6, (0.06, 0.06, 0.07), (0.19, y_eye, 0.32))

    mat = make_material("Mat_Witness_Head", (0.29, 0.88, 0.34), roughness=0.38)
    obj = create_mesh_object("Head_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Bottom", col, obj, (0.0, 0.0, 0.0))
    create_empty("Attach_Hat", col, obj, (0.0, 0.0, 1.55 * STUD_TO_M))
    create_empty("Muzzle", col, obj, (1.55 * STUD_TO_M, 0.0, 0.78 * STUD_TO_M))
    return obj


def build_hat_organ(col, origin_m):
    # Hat: couronne Brainrot stylisee
    bm = bmesh.new()
    append_torus(bm, major_r=0.19, minor_r=0.045, major_seg=22, minor_seg=8, offset_xyz=(0.0, 0.0, 0.045))
    for i in range(4):
        ang = i * (math.pi * 0.5)
        res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=True, segments=10, radius1=0.055, radius2=0.0, depth=0.14)
        for v in res["verts"]:
            v.co.x += math.cos(ang) * 0.19
            v.co.y += math.sin(ang) * 0.19
            v.co.z += 0.12

    mat = make_material("Mat_Witness_Hat", (1.0, 0.80, 0.18), metallic=0.35, roughness=0.28, emission=(1.0, 0.75, 0.15), emission_strength=0.45)
    obj = create_mesh_object("Hat_CalibrationWitness", bm, col, mat, origin_m)
    create_empty("Attach_Bottom", col, obj, (0.0, 0.0, 0.0))
    return obj


def export_single_organ(obj, filepath):
    saved_loc = obj.location.copy()
    obj.location = Vector((0.0, 0.0, 0.0))
    bpy.context.view_layer.update()

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    for child in obj.children:
        child.select_set(True)
    bpy.context.view_layer.objects.active = obj

    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
    )

    obj.location = saved_loc
    bpy.context.view_layer.update()


def export_assembled_plant(organ_objs, filepath):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in organ_objs:
        obj.select_set(True)
        for child in obj.children:
            child.select_set(True)
    bpy.context.view_layer.objects.active = organ_objs[0]

    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
    )


def main():
    os.makedirs(os.path.dirname(TEMPLATE_PATH), exist_ok=True)
    os.makedirs(EXPORT_DIR, exist_ok=True)

    clear_scene()

    col_guides = ensure_collection("00_Calibration_Guides")
    col_base = ensure_collection("01_Base")
    col_stem = ensure_collection("02_Stem")
    col_core = ensure_collection("03_Core")
    col_head = ensure_collection("04_Head")
    col_limbs = ensure_collection("05_Limbs")
    col_hat = ensure_collection("06_Hat")

    build_guides(col_guides)

    base_pos = Vector((0.0, 0.0, 0.0))
    stem_pos = Vector((0.0, 0.0, 0.80 * STUD_TO_M))
    core_pos = stem_pos + Vector((0.35 * STUD_TO_M, 0.0, 0.90 * STUD_TO_M))
    limbs_pos = stem_pos + Vector((0.0, 0.0, 0.95 * STUD_TO_M))
    head_pos = stem_pos + Vector((0.0, 0.0, 1.70 * STUD_TO_M))
    hat_pos = head_pos + Vector((0.0, 0.0, 1.55 * STUD_TO_M))

    base_obj = build_base_organ(col_base, base_pos)
    stem_obj = build_stem_organ(col_stem, stem_pos)
    core_obj = build_core_organ(col_core, core_pos)
    limbs_obj = build_limbs_organ(col_limbs, limbs_pos)
    head_obj = build_head_organ(col_head, head_pos)
    hat_obj = build_hat_organ(col_hat, hat_pos)

    all_organs = [base_obj, stem_obj, core_obj, limbs_obj, head_obj, hat_obj]

    bpy.ops.wm.save_as_mainfile(filepath=TEMPLATE_PATH)

    export_assembled_plant(all_organs, os.path.join(EXPORT_DIR, "CalibrationWitness_Full.glb"))
    for obj in all_organs:
        export_single_organ(obj, os.path.join(EXPORT_DIR, f"{obj.name}.glb"))

    print("Calibration template and GLB exports generated successfully.")


if __name__ == "__main__":
    main()
