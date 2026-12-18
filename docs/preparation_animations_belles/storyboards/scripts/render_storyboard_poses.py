"""Script Blender 5.3.1 headless — Rendu déterministe des poses clés pour Storyboards M2A.

Sécurité stricte :
  - Lit UNIQUEMENT les copies isolées dans `copies_ref/rigs/`.
  - Ne modifie ni ne sauvegarde aucun `.blend` source ou copié.
  - Écrit uniquement les vignettes PNG dans `storyboards/_renders/`.

Usage :
  & "C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe" -b -P storyboards/scripts/render_storyboard_poses.py
"""

import math
import os
import sys
import bpy
from mathutils import Euler, Matrix, Quaternion, Vector

ROOT_PREP = r"c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"
RIGS_DIR = os.path.join(ROOT_PREP, "copies_ref", "rigs")
DEFAULT_OUT = os.path.join(ROOT_PREP, "storyboards", "_renders")

ORGAN_ORDER = ["Base", "Stem", "Limbs", "Core", "Head", "Hat"]
BONE_PARENTS = {
    "Root": None,
    "Base": "Root",
    "Stem": "Base",
    "Limbs": "Stem",
    "Core": "Stem",
    "Head": "Core",
    "Hat": "Head",
}

DEFAULT_PIVOTS = {
    "Root": Vector((0.0, 0.0, 0.0)),
    "Base": Vector((0.0, 0.0, 0.0)),
    "Stem": Vector((0.0, 0.0, 0.25)),
    "Limbs": Vector((0.0, 0.0, 0.50)),
    "Core": Vector((0.0, 0.0, 0.72)),
    "Head": Vector((0.0, 0.0, 0.68)),
    "Hat": Vector((0.0, 0.0, 0.98)),
}

SPECIES_BLENDS = {
    "RafflesiaToxique": ("RafflesiaToxique", "RafflesiaToxique_final.blend"),
    "PimentTurbo": ("PimentTurbo", "PimentTurbo_final.blend"),
    "BambouSniper": ("BambouSniper", "BambouSniper_final.blend"),
    "DioneeCroqueuse": ("DioneeCroqueuse", "DioneeCroqueuse_final.blend"),
    "MaisPopcorn": ("MaisPopcorn", "MaisPopcorn_final.blend"),
    "LotusCristal": ("LotusCristal", "LotusCristal_final.blend"),
    "ZombieBasique": ("ZombieBasique", "ZombieBasique_final.blend"),
    "Paniquille": ("Paniquille", "Paniquille_master.blend"),
    "ZombieBoss": ("ZombieBoss", "ZombieBoss_Baked.blend"),
}


def remap_object_textures_to_copies(obj, species_folder: str):
    """Redirige uniquement les textures utilisees par `obj` vers `copies_ref/rigs/<species>/textures/`."""
    tex_dir = os.path.join(RIGS_DIR, species_folder, "textures")
    if not os.path.isdir(tex_dir) or not obj or obj.type != "MESH":
        return
    seen_imgs = set()
    for mat in obj.data.materials:
        if not mat or not getattr(mat, "use_nodes", False) or not mat.node_tree:
            continue
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image and node.image.filepath:
                img = node.image
                if img.name in seen_imgs:
                    continue
                base = os.path.basename(img.filepath.replace("\\", "/"))
                cand = os.path.join(tex_dir, base)
                if os.path.isfile(cand):
                    # Duplique l'image si une autre espece partage le meme nom (ex: candA_albedo.png)
                    if img.users > 1:
                        img = img.copy()
                        node.image = img
                    img.filepath = cand
                    img.reload()
                    seen_imgs.add(img.name)


def reset_clean_scene(w: int = 480, h: int = 300, bg_linear=(0.0116, 0.0252, 0.0423), floor_linear=(0.022, 0.040, 0.064)):
    bpy.ops.wm.read_homefile(use_empty=False, use_factory_startup=True)
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    scene.render.engine = "BLENDER_EEVEE"
    if hasattr(scene, "eevee"):
        scene.eevee.taa_render_samples = 16
    scene.render.resolution_x = w
    scene.render.resolution_y = h
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"

    world = bpy.data.worlds.new("SB_World")
    scene.world = world
    if hasattr(world, "use_nodes"):
        world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (bg_linear[0], bg_linear[1], bg_linear[2], 1.0)
        bg.inputs["Strength"].default_value = 1.0

    # Socle discret sous le personnage
    bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=1.05, depth=0.02, location=(0.0, 0.0, -0.011))
    fl = bpy.context.active_object
    fl.name = "SB_Floor"
    mat = make_simple_material("SB_FloorMat", (floor_linear[0], floor_linear[1], floor_linear[2], 1.0), roughness=0.68)
    fl.data.materials.append(mat)

    # Eclairage studio 3 points propre
    for lname, loc, target, energy, color, size in [
        ("SB_Key", (2.8, -2.4, 3.2), (0, 0, 0.6), 280, (1.0, 0.97, 0.92), 3.0),
        ("SB_Fill", (-1.6, -2.6, 1.8), (0, 0, 0.6), 165, (0.72, 0.88, 1.0), 3.2),
        ("SB_Rim", (-2.4, 2.0, 2.6), (0, 0, 0.65), 210, (0.58, 0.92, 1.0), 2.5),
        ("SB_FrontUp", (2.2, 1.8, 1.4), (0, 0, 0.55), 115, (0.92, 0.96, 1.0), 2.8),
    ]:
        ld = bpy.data.lights.new(lname, type="AREA")
        ld.energy = energy
        ld.color = color
        ld.size = size
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        lo.rotation_euler = (Vector(target) - lo.location).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lo)

    cd = bpy.data.cameras.new("SB_Cam")
    cd.lens = 40.0
    co = bpy.data.objects.new("SB_Cam", cd)
    scene.collection.objects.link(co)
    scene.camera = co
    return scene


def make_simple_material(name: str, base_rgba, roughness=0.45, emission_rgba=None, emission_strength=0.0, alpha=1.0):
    mat = bpy.data.materials.new(name)
    if hasattr(mat, "use_nodes"):
        mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = base_rgba
        bsdf.inputs["Roughness"].default_value = roughness
        if "Alpha" in bsdf.inputs:
            bsdf.inputs["Alpha"].default_value = alpha
        if emission_rgba is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emission_rgba
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def load_plant_rig(species: str, scene, loc_offset=Vector((0.0, 0.0, 0.0)), organ_sources=None):
    """Charge une plante 6 organes depuis `copies_ref/rigs/` et construit son Armature hiérarchique."""
    organ_sources = organ_sources or {slot: species for slot in ORGAN_ORDER}

    # Lit d'abord les pivots exacts de l'espèce principale
    folder, bname = SPECIES_BLENDS[species]
    main_blend = os.path.join(RIGS_DIR, folder, bname)
    pivots = dict(DEFAULT_PIVOTS)
    with bpy.data.libraries.load(main_blend, link=False) as (df, dt):
        attach_names = [n for n in df.objects if "Attach" in n]
        dt.objects = attach_names
    for o in dt.objects:
        if o is None:
            continue
        nm = o.name
        if nm in ("Stem_Attach_Bottom", "Organ_Stem_Attach_Bottom"):
            pivots["Stem"] = o.location.copy()
        elif nm in ("Limbs_Attach_Bottom", "Organ_Limbs_Attach_Bottom", "Organ_Limbs_Attach_Center"):
            pivots["Limbs"] = o.location.copy()
        elif nm in ("Core_Attach_Bottom", "Organ_Core_Attach_Center"):
            pivots["Core"] = o.location.copy()
        elif nm in ("Head_Attach_Bottom", "Organ_Head_Attach_Bottom"):
            pivots["Head"] = o.location.copy()
        elif nm in ("Hat_Attach_Bottom", "Organ_Hat_Attach_Bottom", "Attach_Hat"):
            pivots["Hat"] = o.location.copy()
        bpy.data.objects.remove(o, do_unlink=True)

    arm_data = bpy.data.armatures.new(f"{species}_ArmData")
    arm_obj = bpy.data.objects.new(f"{species}_Armature", arm_data)
    arm_obj.location = loc_offset
    scene.collection.objects.link(arm_obj)

    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    with bpy.context.temp_override(
        object=arm_obj,
        active_object=arm_obj,
        selected_objects=[arm_obj],
        selected_editable_objects=[arm_obj],
    ):
        bpy.ops.object.mode_set(mode="EDIT")
        ebones = arm_data.edit_bones
        created = {}
        for slot in ["Root"] + ORGAN_ORDER:
            head = pivots[slot]
            tail = head + Vector((0.0, 0.0, 0.22))
            eb = ebones.new(slot)
            eb.head = head
            eb.tail = tail
            eb.roll = 0.0
            eb.use_deform = True
            created[slot] = eb
        for slot, pname in BONE_PARENTS.items():
            if pname:
                created[slot].parent = created[pname]
                created[slot].use_connect = False
        bpy.ops.object.mode_set(mode="OBJECT")
    arm_obj.select_set(False)

    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    meshes = {}
    for slot in ORGAN_ORDER:
        src_sp = organ_sources.get(slot, species)
        sfolder, sbname = SPECIES_BLENDS[src_sp]
        sblend = os.path.join(RIGS_DIR, sfolder, sbname)
        oname = f"Organ_{slot}"
        with bpy.data.libraries.load(sblend, link=False) as (df, dt):
            if oname not in df.objects:
                raise RuntimeError(f"{oname} introuvable dans {sblend}")
            dt.objects = [oname]
        obj = dt.objects[0]
        scene.collection.objects.link(obj)
        remap_object_textures_to_copies(obj, sfolder)
        if obj.matrix_basis != Matrix.Identity(4):
            obj.data.transform(obj.matrix_basis)
            obj.matrix_basis = Matrix.Identity(4)
        obj.name = f"{species}_{slot}"
        obj.parent = arm_obj
        obj.location = Vector((0.0, 0.0, 0.0))
        obj.vertex_groups.clear()
        vg = obj.vertex_groups.new(name=slot)
        v_idx = [v.index for v in obj.data.vertices]
        if v_idx:
            vg.add(v_idx, 1.0, "REPLACE")
        for m in list(obj.modifiers):
            if m.type == "ARMATURE":
                obj.modifiers.remove(m)
        mod = obj.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm_obj
        mod.use_vertex_groups = True
        meshes[slot] = obj

    return arm_obj, meshes


def apply_plant_pose(arm_obj, pose_map: dict, scale_map: dict = None):
    """Applique une pose hiérarchique aux 6 organes (deg=(rollX, pitchY, yawZ), loc=(fwdX, leftY, upZ))."""
    scale_map = scale_map or {}
    for pb in arm_obj.pose.bones:
        pb.location = Vector((0.0, 0.0, 0.0))
        pb.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))
        pb.scale = Vector((1.0, 1.0, 1.0))

    for slot in ORGAN_ORDER:
        if slot not in pose_map and slot not in scale_map:
            continue
        pb = arm_obj.pose.bones.get(slot)
        if pb is None:
            continue
        deg_xyz, loc_xyz = pose_map.get(slot, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
        r_bone = pb.bone.matrix_local.to_3x3()
        r_bone_inv = r_bone.inverted()
        q_world = Euler((math.radians(deg_xyz[0]), math.radians(deg_xyz[1]), math.radians(deg_xyz[2])), "XYZ").to_quaternion()
        m_local = r_bone_inv @ q_world.to_matrix() @ r_bone
        pb.rotation_quaternion = m_local.to_quaternion().normalized()
        pb.location = r_bone_inv @ Vector(loc_xyz)
        if slot in scale_map:
            pb.scale = Vector(scale_map[slot])


def load_zombie_rig(species: str, scene):
    """Charge un zombie riggé 17 os (`ZombieBasique` ou `ZombieBoss`) depuis `copies_ref/rigs/`."""
    folder, bname = SPECIES_BLENDS[species]
    blend_path = os.path.join(RIGS_DIR, folder, bname)
    with bpy.data.libraries.load(blend_path, link=False) as (df, dt):
        dt.objects = [n for n in df.objects if n in ("Armature", "Mesh_Body")]
    arm_obj = None
    mesh_obj = None
    for o in dt.objects:
        if o is None:
            continue
        scene.collection.objects.link(o)
        if o.type == "ARMATURE":
            arm_obj = o
        elif o.type == "MESH":
            mesh_obj = o
    if mesh_obj:
        remap_object_textures_to_copies(mesh_obj, folder)
    return arm_obj, mesh_obj


def apply_zombie_pose(arm_obj, pose_dict: dict, forward_axis="-X"):
    """Applique la pose Model-Space exacte (identique à `animate_zombies_v1.py` & `Bone.Transform`)."""
    if forward_axis == "-X":
        # ZombieBasique : Avant = -X, Haut = +Z, Droite = +Y (Wait: -X forward, +Z up -> F x U = (-1,0,0)x(0,0,1) = (0,1,0) = +Y? Let's verify!)
        # Dans animate_zombies_v1.py : mesh face -X mais eval_clip_pose utilise ax_u=(0,0,1), ax_r=(0,-1,0), ax_f=(1,0,0)
        # car ZombieBasique Armature rest pose utilise le repère +X avant / -Y droite dans animate_zombies_v1.py!
        ax_u = Vector((0.0, 0.0, 1.0))
        ax_r = Vector((0.0, -1.0, 0.0))
        ax_f = Vector((1.0, 0.0, 0.0))
    else:
        # ZombieBoss (-Y avant, +Z haut, -X droite)
        ax_u = Vector((0.0, 0.0, 1.0))
        ax_r = Vector((-1.0, 0.0, 0.0))
        ax_f = Vector((0.0, -1.0, 0.0))

    for pb in arm_obj.pose.bones:
        vals = pose_dict.get(pb.name)
        if not vals:
            pb.matrix_basis = Matrix.Identity(4)
            continue
        pitch_deg, yaw_deg, roll_deg, fwd, up, right = vals
        pitch = math.radians(pitch_deg)
        yaw = math.radians(yaw_deg)
        roll = math.radians(roll_deg)
        q = pb.bone.matrix_local.to_3x3()
        qt = q.transposed()
        r_model = Matrix.Rotation(yaw, 3, ax_u) @ Matrix.Rotation(pitch, 3, ax_r) @ Matrix.Rotation(roll, 3, ax_f)
        r_local = qt @ r_model @ q
        if forward_axis == "-X":
            t_model = Vector((fwd, -right, up))
        else:
            t_model = Vector((-right, -fwd, up))
        t_local = qt @ t_model
        pb.matrix_basis = Matrix.Translation(t_local) @ r_local.to_4x4()


def load_paniquille(scene):
    """Charge Paniquille_master.blend (5 sous-meshes) et configure des pivots propres."""
    folder, bname = SPECIES_BLENDS["Paniquille"]
    blend_path = os.path.join(RIGS_DIR, folder, bname)
    keep = ("Roots_Mound", "Body_Core", "Mouth_Jaw", "Arms_Leaves_L", "Arms_Leaves_R", "Leaves_Crown")
    with bpy.data.libraries.load(blend_path, link=False) as (df, dt):
        dt.objects = [n for n in df.objects if n in keep]
    parts = {}
    for o in dt.objects:
        if o is None:
            continue
        scene.collection.objects.link(o)
        parts[o.name] = o
        remap_object_textures_to_copies(o, folder)

    # Crée un parent pivot global pour la plante arrachée
    root_emp = bpy.data.objects.new("PQ_Root", None)
    root_emp.location = Vector((0.0, 0.0, 0.0))
    scene.collection.objects.link(root_emp)
    for nm, obj in parts.items():
        if nm != "Roots_Mound":
            obj.parent = root_emp
    parts["PQ_Root"] = root_emp
    return parts


def add_ring_3d(scene, loc, radius=0.55, thickness=0.035, color=(0.35, 0.90, 1.0, 1.0), rot_deg=(0, 0, 0), alpha=1.0):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=radius,
        minor_radius=thickness,
        major_segments=48,
        minor_segments=12,
        location=loc,
        rotation=tuple(math.radians(a) for a in rot_deg),
    )
    tor = bpy.context.active_object
    mat = make_simple_material("RingMat", color, roughness=0.25, emission_rgba=color, emission_strength=0.65, alpha=alpha)
    tor.data.materials.append(mat)
    return tor


def add_spark_shard(scene, loc, size=0.07, color=(1.0, 0.85, 0.30, 1.0), rot_deg=(45, 30, 45)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=size, location=loc)
    obj = bpy.context.active_object
    obj.scale = (0.7, 0.7, 1.8)
    obj.rotation_euler = tuple(math.radians(a) for a in rot_deg)
    mat = make_simple_material("ShardMat", color, roughness=0.2, emission_rgba=color, emission_strength=0.75)
    obj.data.materials.append(mat)
    return obj


def add_bubble(scene, loc, radius=0.09, color=(0.45, 0.95, 1.0, 1.0), alpha=0.55):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=radius, location=loc)
    obj = bpy.context.active_object
    mat = make_simple_material("BubbleMat", color, roughness=0.08, emission_rgba=color, emission_strength=0.9, alpha=alpha)
    obj.data.materials.append(mat)
    return obj


def frame_camera(scene, target, cam_dir_unit: Vector, distance: float, lens: float = 40.0):
    cam = scene.camera
    cam.data.lens = lens
    cam.location = Vector(target) + cam_dir_unit.normalized() * distance
    cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()


def render_png(scene, out_path: str):
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bpy.context.view_layer.update()
    scene.render.filepath = out_path
    bpy.ops.render.render(write_still=True)
    print(f"RENDERED: {out_path}")


# ==============================================================================
# POSE DEFINITIONS (SB_01 .. SB_11 + REJET_01 .. REJET_03)
# ==============================================================================

def render_plant_sheet(out_dir: str, species: str, panels: list, cam_target=(0.04, 0.0, 0.58), cam_dir=(0.76, -0.62, 0.25), cam_dist=2.75):
    for idx, pspec in enumerate(panels, start=1):
        scene = reset_clean_scene()
        arm, meshes = load_plant_rig(species, scene)
        apply_plant_pose(arm, pspec.get("pose", {}), pspec.get("scale"))
        if pspec.get("detach_head"):
            # Pose rejetée : détache visuellement les lunettes/tête du Core pour illustrer le bug !
            meshes["Head"].location = Vector(pspec["detach_head"])
        for fx in pspec.get("fx", []):
            fx(scene)
        if pspec.get("white_flash"):
            for m in meshes.values():
                for mat in m.data.materials:
                    bsdf = mat.node_tree.nodes.get("Principled BSDF")
                    if bsdf:
                        bsdf.inputs["Base Color"].default_value = (1.0, 1.0, 1.0, 1.0)
                        bsdf.inputs["Emission Color"].default_value = (1.0, 1.0, 1.0, 1.0)
                        bsdf.inputs["Emission Strength"].default_value = 3.0
        t = pspec.get("cam_target", cam_target)
        d = pspec.get("cam_dist", cam_dist)
        cdir = pspec.get("cam_dir", cam_dir)
        frame_camera(scene, t, Vector(cdir), d)
        render_png(scene, os.path.join(out_dir, f"p{idx}.png"))


def build_all_renders(out_root: str):
    # --------------------------------------------------------------------------
    # SB_01 : RafflesiaToxique
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_01_RafflesiaToxique"),
        "RafflesiaToxique",
        [
            {   # 1. Idle Respiration Lourde
                "pose": {
                    "Base": ((1.5, 0.0, 2.0), (0, 0, 0.0)),
                    "Stem": ((2.5, 4.0, 3.0), (0, 0, 0.0)),
                    "Limbs": ((4.0, -5.0, 5.0), (0, 0, 0.01)),
                    "Core": ((-2.0, 3.0, -2.0), (0, 0, 0.0)),
                    "Hat": ((3.0, -4.0, 6.0), (0, 0, 0.012)),
                }
            },
            {   # 2. Anticipation Compression Ressort
                "pose": {
                    "Base": ((0.0, -3.0, 0.0), (0, 0, -0.025)),
                    "Stem": ((0.0, -14.0, 0.0), (-0.02, 0, -0.02)),
                    "Limbs": ((8.0, -16.0, 10.0), (-0.02, 0, -0.01)),
                    "Core": ((0.0, -9.0, 0.0), (0, 0, -0.01)),
                    "Hat": ((0.0, 10.0, 0.0), (0, 0, 0.012)),
                }
            },
            {   # 3. Attaque Souffle Toxique (+X)
                "pose": {
                    "Base": ((0.0, 4.0, 0.0), (0, 0, 0.012)),
                    "Stem": ((0.0, 16.0, 0.0), (0.025, 0, 0.012)),
                    "Limbs": ((-14.0, -18.0, -12.0), (-0.02, 0, 0.01)),
                    "Core": ((0.0, 14.0, 0.0), (0.02, 0, 0.008)),
                    "Hat": ((0.0, -15.0, 0.0), (-0.01, 0, 0.026)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.48, 0.02, 0.88), 0.07, (0.35, 1.0, 0.35, 1.0), (20, 45, 10)),
                    lambda s: add_spark_shard(s, (0.62, -0.10, 0.92), 0.055, (0.75, 1.0, 0.35, 1.0), (60, 15, 40)),
                    lambda s: add_spark_shard(s, (0.58, 0.12, 0.82), 0.05, (0.35, 1.0, 0.35, 1.0), (10, 75, 25)),
                ],
            },
            {   # 4. Speciale Double Canons + Recul
                "pose": {
                    "Base": ((0.0, -2.0, 0.0), (0, 0, -0.015)),
                    "Stem": ((0.0, -8.0, 12.0), (-0.015, 0, 0.0)),
                    "Limbs": ((-18.0, -22.0, -14.0), (-0.04, 0, 0.02)),
                    "Core": ((0.0, 6.0, -8.0), (0, 0, 0.01)),
                    "Hat": ((0.0, -12.0, 10.0), (0, 0, 0.025)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.56, 0.56, 0.52), 0.06, (0.45, 1.0, 0.35, 1.0), (30, 60, 20)),
                    lambda s: add_spark_shard(s, (0.56, -0.56, 0.52), 0.06, (0.45, 1.0, 0.35, 1.0), (50, 20, 70)),
                ],
            },
            {   # 5. Degats (Hit) & Ralentissement
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.015)),
                    "Stem": ((-7.0, -16.0, -6.0), (-0.015, 0, -0.01)),
                    "Limbs": ((10.0, -12.0, 12.0), (0, 0, 0.0)),
                    "Core": ((0.0, -8.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((9.0, 14.0, 8.0), (0, 0, 0.020)),
                }
            },
            {   # 6. Victoire Flex / PDeath
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.015)),
                    "Stem": ((0.0, -6.0, 0.0), (0, 0, 0.02)),
                    "Limbs": ((-22.0, 14.0, -24.0), (0, 0, 0.06)),
                    "Core": ((0.0, -10.0, 6.0), (0, 0, 0.02)),
                    "Hat": ((0.0, 8.0, -10.0), (0, 0, 0.035)),
                },
                "fx": [
                    lambda s: add_ring_3d(s, (0.0, 0.0, 0.05), 0.62, 0.02, (0.30, 0.90, 0.45, 1.0), (0, 0, 0)),
                ],
            },
        ],
        cam_target=(0.04, 0.0, 0.66),
        cam_dist=3.05,
    )

    # --------------------------------------------------------------------------
    # SB_02 : PimentTurbo
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_02_PimentTurbo"),
        "PimentTurbo",
        [
            {   # 1. Idle Engine Rev
                "pose": {
                    "Base": ((2.0, 4.0, 2.0), (0, 0, 0.008)),
                    "Stem": ((3.0, 6.0, 3.0), (0, 0, 0.0)),
                    "Limbs": ((8.0, 4.0, 10.0), (0, 0, 0.012)),
                    "Core": ((0.0, 5.0, -3.0), (0, 0, 0.0)),
                    "Hat": ((2.0, -4.0, 4.0), (0, 0, 0.010)),
                }
            },
            {   # 2. Apparition & Move Spin
                "pose": {
                    "Base": ((0.0, 0.0, 18.0), (0, 0, 0.08)),
                    "Stem": ((4.0, 10.0, 22.0), (0, 0, 0.05)),
                    "Limbs": ((-14.0, 12.0, 16.0), (0, 0, 0.04)),
                    "Core": ((0.0, 8.0, 14.0), (0, 0, 0.03)),
                    "Hat": ((-5.0, -8.0, -18.0), (0, 0, 0.06)),
                },
                "fx": [lambda s: add_ring_3d(s, (0.0, 0.0, 0.14), 0.52, 0.02, (1.0, 0.80, 0.25, 1.0))],
            },
            {   # 3. Anticipation Aero Tuck
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.022)),
                    "Stem": ((0.0, -14.0, 0.0), (-0.02, 0, -0.02)),
                    "Limbs": ((12.0, -20.0, 16.0), (-0.02, 0, 0.01)),
                    "Core": ((0.0, -10.0, 0.0), (0, 0, -0.01)),
                    "Hat": ((0.0, 10.0, 0.0), (0, 0, -0.01)),
                }
            },
            {   # 4. Attaque Turbo Shot + Recul
                "pose": {
                    "Base": ((0.0, 2.0, 0.0), (0, 0, 0.016)),
                    "Stem": ((0.0, 16.0, 0.0), (0.025, 0, 0.015)),
                    "Limbs": ((-18.0, 22.0, -18.0), (0.02, 0, 0.02)),
                    "Core": ((0.0, 12.0, 0.0), (0.015, 0, 0.01)),
                    "Hat": ((0.0, -12.0, 0.0), (-0.015, 0, 0.026)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.42, 0.0, 0.78), 0.06, (1.0, 0.55, 0.15, 1.0), (15, 40, 20)),
                    lambda s: add_spark_shard(s, (-0.34, 0.08, 1.05), 0.05, (0.35, 0.90, 1.0, 1.0), (45, 15, 65)),
                ],
            },
            {   # 5. Coup de Jus / Low Dash (+24 deg)
                "pose": {
                    "Base": ((0.0, 6.0, 0.0), (0, 0, 0.01)),
                    "Stem": ((0.0, 22.0, 0.0), (0.04, 0, -0.01)),
                    "Limbs": ((10.0, -24.0, 20.0), (-0.03, 0, 0.01)),
                    "Core": ((0.0, 14.0, 0.0), (0.02, 0, 0.01)),
                    "Hat": ((0.0, -8.0, 0.0), (-0.02, 0, 0.02)),
                },
                "fx": [
                    lambda s: add_ring_3d(s, (-0.18, 0.0, 0.85), 0.36, 0.02, (0.30, 0.92, 1.0, 1.0), (0, 72, 0)),
                    lambda s: add_spark_shard(s, (-0.42, -0.1, 0.95), 0.06, (1.0, 0.85, 0.25, 1.0)),
                ],
            },
            {   # 6. Victoire Backflip / Flags Up
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.04)),
                    "Stem": ((0.0, -14.0, 12.0), (0, 0, 0.05)),
                    "Limbs": ((-26.0, 8.0, -22.0), (0, 0, 0.05)),
                    "Core": ((0.0, -12.0, -8.0), (0, 0, 0.02)),
                    "Hat": ((0.0, 14.0, 10.0), (0, 0, 0.04)),
                }
            },
        ],
        cam_target=(0.02, 0.0, 0.62),
        cam_dist=2.95,
    )

    # --------------------------------------------------------------------------
    # SB_03 : BambouSniper
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_03_BambouSniper"),
        "BambouSniper",
        [
            {   # 1. Idle Zen Focus
                "pose": {
                    "Base": ((0.8, 0.0, 1.0), (0, 0, 0.0)),
                    "Stem": ((1.5, 3.0, 2.0), (0, 0, 0.0)),
                    "Limbs": ((0.0, 4.0, 2.0), (0, 0, 0.005)),
                    "Core": ((0.0, -2.0, 2.0), (0, 0, 0.0)),
                    "Hat": ((2.0, 5.0, 0.0), (0, 0, 0.004)),
                }
            },
            {   # 2. Anticipation Scope Lock
                "pose": {
                    "Stem": ((0.0, 6.0, 0.0), (0.012, 0, 0.0)),
                    "Limbs": ((0.0, 8.0, 0.0), (0.015, 0, 0.0)),
                    "Core": ((0.0, 5.0, 0.0), (0.005, 0, 0.0)),
                    "Hat": ((0.0, -5.0, 0.0), (0, 0, 0.006)),
                }
            },
            {   # 3. Attaque Recul Fusil (Limbs + 35% Stem)
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.008)),
                    "Stem": ((0.0, -10.0, -4.0), (-0.016, 0, 0.0)),
                    "Limbs": ((0.0, -18.0, 6.0), (-0.036, 0, 0.012)),
                    "Core": ((0.0, -7.0, 0.0), (-0.010, 0, 0.0)),
                    "Hat": ((0.0, 9.0, 0.0), (-0.005, 0, 0.020)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.76, -0.02, 0.56), 0.05, (0.35, 0.92, 1.0, 1.0), (0, 90, 0)),
                    lambda s: add_spark_shard(s, (0.88, -0.02, 0.56), 0.04, (1.0, 0.85, 0.30, 1.0), (0, 90, 45)),
                ],
            },
            {   # 4. Overshoot & Hat Lag
                "pose": {
                    "Stem": ((0.0, 4.0, 2.0), (0.005, 0, 0.0)),
                    "Limbs": ((0.0, 6.0, -2.0), (0.008, 0, 0.0)),
                    "Hat": ((0.0, -6.0, 4.0), (0, 0, 0.010)),
                }
            },
            {   # 5. Degats & Garde Ralentie
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.012)),
                    "Stem": ((-6.0, -14.0, -5.0), (-0.01, 0, -0.01)),
                    "Limbs": ((8.0, -10.0, 8.0), (0, 0, 0.0)),
                    "Core": ((0.0, -6.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((10.0, 14.0, 6.0), (0, 0, 0.020)),
                }
            },
            {   # 6. Victoire Garde d'Honneur
                "pose": {
                    "Stem": ((0.0, -4.0, 0.0), (0, 0, 0.01)),
                    "Limbs": ((0.0, -32.0, 10.0), (0, 0, 0.04)),
                    "Core": ((0.0, -4.0, -6.0), (0, 0, 0.01)),
                    "Hat": ((0.0, -4.0, 4.0), (0, 0, 0.015)),
                }
            },
        ],
        cam_target=(0.08, 0.0, 0.62),
        cam_dist=2.95,
    )

    # --------------------------------------------------------------------------
    # SB_04 : DioneeCroqueuse
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_04_DioneeCroqueuse"),
        "DioneeCroqueuse",
        [
            {   # 1. Idle Punk Panting
                "pose": {
                    "Base": ((2.0, 2.0, 2.0), (0, 0, 0.008)),
                    "Stem": ((3.0, 4.0, 4.0), (0, 0, 0.0)),
                    "Limbs": ((7.0, 5.0, 8.0), (0, 0, 0.008)),
                    "Core": ((0.0, 4.0, 5.0), (0, 0, 0.0)),
                    "Hat": ((3.0, 0.0, 6.0), (0, 0, 0.010)),
                }
            },
            {   # 2. Anticipation Repli en C
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.022)),
                    "Stem": ((0.0, -16.0, 0.0), (-0.022, 0, -0.015)),
                    "Limbs": ((10.0, -18.0, 10.0), (-0.015, 0, 0.0)),
                    "Core": ((0.0, -14.0, 0.0), (0, 0, -0.01)),
                    "Hat": ((0.0, 10.0, 0.0), (0, 0, -0.008)),
                }
            },
            {   # 3. Attaque Morsure Fouet (+X)
                "pose": {
                    "Base": ((0.0, 4.0, 0.0), (0, 0, 0.018)),
                    "Stem": ((0.0, 22.0, 0.0), (0.036, 0, 0.015)),
                    "Limbs": ((-16.0, -22.0, -16.0), (-0.02, 0, 0.015)),
                    "Core": ((0.0, 22.0, 0.0), (0.032, 0, 0.018)),
                    "Hat": ((0.0, -16.0, 0.0), (-0.01, 0, 0.028)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.48, 0.0, 0.85), 0.07, (1.0, 0.35, 0.75, 1.0), (20, 45, 30)),
                    lambda s: add_spark_shard(s, (0.58, 0.12, 0.92), 0.055, (1.0, 0.85, 0.30, 1.0), (50, 10, 60)),
                ],
            },
            {   # 4. Overshoot & Crest Whip
                "pose": {
                    "Stem": ((0.0, -6.0, 4.0), (0, 0, 0.0)),
                    "Core": ((0.0, -6.0, -4.0), (0, 0, 0.0)),
                    "Hat": ((0.0, 12.0, 6.0), (0, 0, 0.014)),
                }
            },
            {   # 5. Degats Hit Knockback
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.015)),
                    "Stem": ((-7.0, -16.0, -6.0), (-0.015, 0, 0.0)),
                    "Limbs": ((10.0, -12.0, 8.0), (0, 0, 0.0)),
                    "Core": ((0.0, -10.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((8.0, 14.0, 6.0), (0, 0, 0.020)),
                }
            },
            {   # 6. Victoire Sky Yawn
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.01)),
                    "Stem": ((0.0, -14.0, 0.0), (0, 0, 0.02)),
                    "Limbs": ((-18.0, 10.0, -18.0), (0, 0, 0.03)),
                    "Core": ((0.0, -24.0, 0.0), (0, 0, 0.03)),
                    "Hat": ((0.0, 10.0, 0.0), (0, 0, 0.025)),
                }
            },
        ],
        cam_target=(0.04, 0.0, 0.64),
        cam_dist=3.05,
    )

    # --------------------------------------------------------------------------
    # SB_05 : MaisPopcorn (LOCKED_HEAD_SPECIES = true -> Head stays (0,0,0)!)
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_05_MaisPopcorn"),
        "MaisPopcorn",
        [
            {   # 1. Idle Pop-Pop (LOCKED_HEAD)
                "pose": {
                    "Base": ((1.5, 3.0, 2.0), (0, 0, 0.008)),
                    "Stem": ((2.5, 4.0, 3.0), (0, 0, 0.0)),
                    "Limbs": ((0.0, 6.0, 7.0), (0, 0, 0.01)),
                    "Core": ((0.0, 3.0, -2.0), (0, 0, 0.0)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((2.0, 4.0, 0.0), (0, 0, 0.014)),
                }
            },
            {   # 2. ShootL (Akimbo Gauche)
                "pose": {
                    "Stem": ((0.0, -7.0, -12.0), (0, 0, 0.0)),
                    "Limbs": ((12.0, -14.0, -18.0), (-0.018, 0.015, 0.0)),
                    "Core": ((0.0, 3.0, -6.0), (0, 0, 0.0)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((0.0, 5.0, 8.0), (0, 0, 0.020)),
                },
                "fx": [lambda s: add_spark_shard(s, (0.36, 0.36, 0.50), 0.055, (1.0, 0.85, 0.25, 1.0))],
            },
            {   # 3. ShootR (Akimbo Droit)
                "pose": {
                    "Stem": ((0.0, -7.0, 12.0), (0, 0, 0.0)),
                    "Limbs": ((-12.0, -14.0, 18.0), (-0.018, -0.015, 0.0)),
                    "Core": ((0.0, 3.0, 6.0), (0, 0, 0.0)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((0.0, 5.0, -8.0), (0, 0, 0.020)),
                },
                "fx": [lambda s: add_spark_shard(s, (0.36, -0.36, 0.50), 0.055, (1.0, 0.85, 0.25, 1.0))],
            },
            {   # 4. Speciale Pop-Stun + Hat Pop
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.02)),
                    "Stem": ((0.0, 10.0, 0.0), (0.015, 0, 0.025)),
                    "Limbs": ((0.0, 16.0, 0.0), (0.02, 0, 0.025)),
                    "Core": ((0.0, 8.0, 0.0), (0, 0, 0.02)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((0.0, -8.0, 12.0), (0, 0, 0.055)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.05, 0.15, 1.05), 0.05, (1.0, 0.92, 0.35, 1.0)),
                    lambda s: add_spark_shard(s, (0.05, -0.15, 1.05), 0.05, (0.35, 0.92, 1.0, 1.0)),
                ],
            },
            {   # 5. Degats Hit + Juice Boost
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.016)),
                    "Stem": ((-6.0, -14.0, -5.0), (-0.01, 0, 0.0)),
                    "Limbs": ((10.0, -12.0, 9.0), (0, 0, 0.0)),
                    "Core": ((0.0, -6.0, 0.0), (0, 0, 0.0)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((8.0, 12.0, 6.0), (0, 0, 0.025)),
                }
            },
            {   # 6. Victoire Disco Star
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.012)),
                    "Stem": ((8.0, -6.0, 10.0), (0, 0, 0.02)),
                    "Limbs": ((-16.0, 12.0, -14.0), (0, 0, 0.03)),
                    "Core": ((-6.0, -4.0, 12.0), (0, 0, 0.015)),
                    "Head": ((0.0, 0.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((4.0, 4.0, -10.0), (0, 0, 0.030)),
                }
            },
        ],
        cam_target=(0.04, 0.0, 0.56),
        cam_dist=2.70,
    )

    # --------------------------------------------------------------------------
    # SB_06 : LotusCristal
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "SB_06_LotusCristal"),
        "LotusCristal",
        [
            {   # 1. Idle S-Curve Levitation
                "pose": {
                    "Base": ((0.8, 0.0, 1.0), (0, 0, 0.005)),
                    "Stem": ((3.0, 4.0, 3.0), (0, 0, 0.008)),
                    "Limbs": ((4.0, 6.0, 3.0), (0, 0, 0.016)),
                    "Core": ((-2.0, -2.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((2.0, 0.0, 4.0), (0, 0, 0.028)),
                }
            },
            {   # 2. Anticipation Crystal Gather
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.012)),
                    "Stem": ((0.0, -9.0, 0.0), (0, 0, -0.010)),
                    "Limbs": ((14.0, -12.0, 0.0), (0, 0, 0.015)),
                    "Core": ((0.0, -5.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((0.0, 5.0, 0.0), (0, 0, 0.012)),
                }
            },
            {   # 3. Attaque Tir Gel + Ouverture
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, 0.014)),
                    "Stem": ((0.0, 11.0, 0.0), (0.014, 0, 0.020)),
                    "Limbs": ((-16.0, 18.0, 0.0), (0.022, 0, 0.030)),
                    "Core": ((0.0, 9.0, 0.0), (0, 0, 0.012)),
                    "Hat": ((0.0, -8.0, 0.0), (0, 0, 0.042)),
                },
                "fx": [
                    lambda s: add_spark_shard(s, (0.35, 0.0, 0.78), 0.055, (0.35, 0.92, 1.0, 1.0)),
                    lambda s: add_ring_3d(s, (0.02, 0.0, 1.08), 0.24, 0.015, (0.45, 0.95, 1.0, 1.0)),
                ],
            },
            {   # 4. Soin / Boost Radial Crown (Harvest)
                "pose": {
                    "Stem": ((0.0, 6.0, 0.0), (0, 0, 0.035)),
                    "Limbs": ((-14.0, 12.0, -14.0), (0, 0, 0.045)),
                    "Core": ((0.0, -4.0, 0.0), (0, 0, 0.022)),
                    "Hat": ((0.0, -4.0, 18.0), (0, 0, 0.065)),
                },
                "fx": [
                    lambda s: add_ring_3d(s, (0.02, 0.0, 0.78), 0.56, 0.016, (0.35, 0.95, 1.0, 1.0), (15, 0, 0)),
                    lambda s: add_ring_3d(s, (0.02, 0.0, 0.78), 0.56, 0.016, (1.0, 0.85, 0.35, 1.0), (-15, 25, 0)),
                ],
            },
            {   # 5. Degats & Ralentissement
                "pose": {
                    "Base": ((0.0, 0.0, 0.0), (0, 0, -0.01)),
                    "Stem": ((-5.0, -12.0, -5.0), (0, 0, 0.0)),
                    "Limbs": ((8.0, -10.0, 8.0), (0, 0, 0.0)),
                    "Core": ((0.0, -5.0, 0.0), (0, 0, 0.0)),
                    "Hat": ((6.0, 10.0, 6.0), (0, 0, 0.020)),
                }
            },
            {   # 6. Victoire Crystal Bow
                "pose": {
                    "Stem": ((0.0, 12.0, 0.0), (0, 0, 0.015)),
                    "Limbs": ((-10.0, -10.0, 10.0), (0, 0, 0.035)),
                    "Core": ((0.0, 8.0, 0.0), (0, 0, 0.015)),
                    "Hat": ((0.0, -6.0, 0.0), (0, 0, 0.048)),
                }
            },
        ],
        cam_target=(0.02, 0.0, 0.58),
        cam_dist=2.75,
    )

    # --------------------------------------------------------------------------
    # SB_07 : ZombieBasique (17 os Mesh_Body continu)
    # --------------------------------------------------------------------------
    z_panels = [
        {   # 1. Idle & Spawn Asymetrique
            "pose": {
                "Pelvis": (-5, 4, 4, 0, 0, 0),
                "Spine": (-7, 4, 3, 0, 0, 0),
                "Chest": (-5, -5, 3, 0, 0, 0),
                "Neck": (6, 0, -3, 0, 0, 0),
                "Head": (8, 8, 9, 0, 0, 0),
                "Hat": (4, 0, 6, 0, 0, 0),
                "UpperArm.L": (34, -6, 10, 0, 0, 0),
                "LowerArm.L": (26, 0, 0, 0, 0, 0),
                "UpperArm.R": (16, 6, -12, 0, 0, 0),
                "LowerArm.R": (18, 0, 0, 0, 0, 0),
                "Thigh.L": (8, 0, 3, 0, 0, 0),
                "Shin.L": (-14, 0, 0, 0, 0, 0),
                "Foot.L": (6, 0, 0, 0, 0, 0),
                "Thigh.R": (-6, 0, -3, 0, 0, 0),
                "Shin.R": (-10, 0, 0, 0, 0, 0),
                "Foot.R": (6, 0, 0, 0, 0, 0),
            }
        },
        {   # 2. Walk Shambling
            "pose": {
                "Pelvis": (-8, 8, 6, 0, 0.015, 0.015),
                "Spine": (-8, -5, -4, 0, 0, 0),
                "Chest": (-6, -10, -3, 0, 0, 0),
                "Neck": (7, 4, 4, 0, 0, 0),
                "Head": (9, 6, 8, 0, 0, 0),
                "UpperArm.L": (68, -6, 10, 0, 0, 0),
                "LowerArm.L": (24, 0, 0, 0, 0, 0),
                "UpperArm.R": (46, 6, -10, 0, 0, 0),
                "LowerArm.R": (16, 0, 0, 0, 0, 0),
                "Thigh.L": (34, 0, 3, 0, 0, 0),
                "Shin.L": (-42, 0, 0, 0, 0, 0),
                "Foot.L": (8, 0, 0, 0, 0, 0),
                "Thigh.R": (-30, 0, -3, 0, 0, 0),
                "Shin.R": (-14, 0, 0, 0, 0, 0),
                "Foot.R": (14, 0, 0, 0, 0, 0),
            }
        },
        {   # 3. Anticipate & Bite Lunge
            "pose": {
                "Pelvis": (-15, 0, 0, 0.06, -0.025, 0),
                "Spine": (-18, 0, 0, 0, 0, 0),
                "Chest": (-20, 6, 0, 0, 0, 0),
                "Neck": (-6, 0, 0, 0, 0, 0),
                "Head": (-18, -4, 8, 0, 0, 0),
                "UpperArm.L": (95, -14, -4, 0, 0, 0),
                "LowerArm.L": (46, 0, 0, 0, 0, 0),
                "UpperArm.R": (95, 14, 4, 0, 0, 0),
                "LowerArm.R": (46, 0, 0, 0, 0, 0),
                "Thigh.L": (24, 0, 4, 0, 0, 0),
                "Shin.L": (-28, 0, 0, 0, 0, 0),
                "Thigh.R": (-18, 0, -4, 0, 0, 0),
                "Shin.R": (-14, 0, 0, 0, 0, 0),
            }
        },
        {   # 4. Hit Flinch ZHit + Coral Tint Flash (0 Highlight!)
            "pose": {
                "Pelvis": (10, -8, 4, -0.05, -0.015, 0),
                "Spine": (16, -6, 0, 0, 0, 0),
                "Chest": (18, 10, -6, 0, 0, 0),
                "Neck": (14, 0, 0, 0, 0, 0),
                "Head": (24, 14, -12, 0, 0, 0),
                "UpperArm.L": (78, 0, 38, 0, 0, 0),
                "LowerArm.L": (40, 0, 0, 0, 0, 0),
                "UpperArm.R": (70, 0, -38, 0, 0, 0),
                "LowerArm.R": (36, 0, 0, 0, 0, 0),
                "Thigh.L": (10, 0, 0, 0, 0, 0),
                "Shin.L": (-14, 0, 0, 0, 0, 0),
            },
            "tint": (1.0, 0.41, 0.35, 1.0),  # Corail Charte Niv 4 (255,105,90)
            "fx": [lambda s: add_spark_shard(s, (-0.30, 0.0, 0.95), 0.05, (1.0, 0.45, 0.35, 1.0))],
        },
        {   # 5. Frozen & Buff React
            "pose": {
                "Pelvis": (-10, 0, 6, 0, -0.03, 0),
                "Spine": (-12, 0, 4, 0, 0, 0),
                "Chest": (-10, 0, -4, 0, 0, 0),
                "Head": (12, -10, 12, 0, 0, 0),
                "UpperArm.L": (48, 22, -18, 0, 0, 0),
                "LowerArm.L": (75, 0, 0, 0, 0, 0),
                "UpperArm.R": (48, -22, 18, 0, 0, 0),
                "LowerArm.R": (75, 0, 0, 0, 0, 0),
                "Thigh.L": (18, 0, 4, 0, 0, 0),
                "Shin.L": (-28, 0, 0, 0, 0, 0),
                "Thigh.R": (14, 0, -4, 0, 0, 0),
                "Shin.R": (-24, 0, 0, 0, 0, 0),
            },
            "tint": (0.37, 0.88, 1.0, 1.0),  # Cyan gel
        },
        {   # 6. ZDeath Chute Dos + Shrink-Pop
            "pose": {
                "Pelvis": (78, 12, 8, -0.18, -0.32, 0),
                "Spine": (10, 0, 0, 0, 0, 0),
                "Chest": (8, -10, 0, 0, 0, 0),
                "Neck": (12, 0, 0, 0, 0, 0),
                "Head": (18, 18, 22, 0, 0, 0),
                "UpperArm.L": (35, 0, 68, 0, 0, 0),
                "LowerArm.L": (25, 0, 0, 0, 0, 0),
                "UpperArm.R": (28, 0, -64, 0, 0, 0),
                "LowerArm.R": (20, 0, 0, 0, 0, 0),
                "Thigh.L": (22, 0, 14, 0, 0, 0),
                "Shin.L": (-24, 0, 0, 0, 0, 0),
                "Thigh.R": (14, 0, -14, 0, 0, 0),
                "Shin.R": (-16, 0, 0, 0, 0, 0),
            },
            "fx": [
                lambda s: add_ring_3d(s, (0.12, 0.0, 0.08), 0.55, 0.02, (1.0, 0.82, 0.30, 1.0)),
                lambda s: add_spark_shard(s, (-0.15, 0.25, 0.35), 0.05, (1.0, 0.82, 0.30, 1.0)),
            ],
            "cam_target": (0.05, 0.0, 0.40),
            "cam_dist": 2.95,
        },
    ]
    for idx, pspec in enumerate(z_panels, start=1):
        scene = reset_clean_scene()
        arm, mesh = load_zombie_rig("ZombieBasique", scene)
        apply_zombie_pose(arm, pspec["pose"], forward_axis="-X")
        if "tint" in pspec and mesh:
            for mat in mesh.data.materials:
                bsdf = mat.node_tree.nodes.get("Principled BSDF")
                if bsdf:
                    bsdf.inputs["Emission Color"].default_value = pspec["tint"]
                    bsdf.inputs["Emission Strength"].default_value = 0.65
        for fx in pspec.get("fx", []):
            fx(scene)
        # Camera devant -X (3/4 avant gauche/droite pour voir visage et langue!)
        frame_camera(
            scene,
            pspec.get("cam_target", (-0.02, 0.0, 0.64)),
            Vector((-0.78, -0.62, 0.24)),
            pspec.get("cam_dist", 2.80),
        )
        render_png(scene, os.path.join(out_root, "SB_07_ZombieBasique", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # SB_08 : Herbes Criardes (Paniquille 6 etats)
    # --------------------------------------------------------------------------
    pq_panels = [
        {   # 1. Idle Fremissant
            "rot": (0, 2, -2), "loc": (0, 0, 0), "scale": (1.02, 1.02, 0.96),
            "jaw_rot": (0, 4, 0), "armL": (0, 5, 10), "armR": (0, 5, -10),
        },
        {   # 2. Cri (Hold 0.35s)
            "rot": (0, -8, 0), "loc": (0, 0, 0.04), "scale": (0.94, 0.94, 1.12),
            "jaw_rot": (0, 38, 0), "armL": (-18, -10, 24), "armR": (18, -10, -24),
            "fx": [lambda s: add_ring_3d(s, (0.28, 0.0, 0.35), 0.26, 0.015, (1.0, 0.85, 0.30, 1.0), (0, 90, 0))],
        },
        {   # 3. Panique Rasante (Cancel -> 0.0000st)
            "rot": (14, 10, -10), "loc": (0, 0, -0.04), "scale": (1.12, 1.12, 0.86),
            "jaw_rot": (0, 42, 0), "armL": (25, 22, 35), "armR": (-25, -22, -35),
        },
        {   # 4. Arrachage Vrille (0.38s)
            "rot": (10, -14, 145), "loc": (0, 0, 0.28), "scale": (0.86, 0.86, 1.24),
            "jaw_rot": (0, 45, 0), "armL": (-28, 0, 45), "armR": (28, 0, -45),
            "fx": [lambda s: add_ring_3d(s, (0.0, 0.0, 0.05), 0.55, 0.022, (0.76, 0.54, 0.32, 1.0))],
        },
        {   # 5. Recompense SparkleBubble + Orbes
            "rot": (0, -6, 220), "loc": (0, 0, 0.38), "scale": (1.18, 1.18, 0.85),
            "jaw_rot": (0, 25, 0), "armL": (-20, 0, 30), "armR": (20, 0, -30),
            "fx": [
                lambda s: add_bubble(s, (0.28, 0.25, 0.65), 0.08, (1.0, 0.86, 0.30, 1.0), 0.85),
                lambda s: add_bubble(s, (-0.24, -0.28, 0.72), 0.075, (0.35, 0.92, 1.0, 1.0), 0.85),
                lambda s: add_spark_shard(s, (0.12, -0.20, 0.88), 0.05, (1.0, 0.9, 0.4, 1.0)),
                lambda s: add_spark_shard(s, (-0.18, 0.22, 0.52), 0.05, (0.45, 0.95, 1.0, 1.0)),
            ],
        },
        {   # 6. Disparition Shrink-Pop
            "rot": (0, 0, 310), "loc": (0, 0, 0.42), "scale": (0.28, 0.28, 0.28),
            "jaw_rot": (0, 10, 0), "armL": (0, 0, 0), "armR": (0, 0, 0),
            "fx": [
                lambda s: add_ring_3d(s, (0.0, 0.0, 0.42), 0.35, 0.015, (0.45, 0.95, 1.0, 1.0), (20, 20, 0)),
                lambda s: add_spark_shard(s, (0.22, 0.15, 0.52), 0.04, (1.0, 0.9, 0.4, 1.0)),
            ],
        },
    ]
    for idx, spec in enumerate(pq_panels, start=1):
        scene = reset_clean_scene()
        parts = load_paniquille(scene)
        root_emp = parts["PQ_Root"]
        root_emp.location = Vector(spec["loc"])
        root_emp.rotation_euler = tuple(math.radians(a) for a in spec["rot"])
        root_emp.scale = Vector(spec["scale"])
        parts["Mouth_Jaw"].rotation_euler = tuple(math.radians(a) for a in spec["jaw_rot"])
        parts["Arms_Leaves_L"].rotation_euler = tuple(math.radians(a) for a in spec["armL"])
        parts["Arms_Leaves_R"].rotation_euler = tuple(math.radians(a) for a in spec["armR"])
        for fx in spec.get("fx", []):
            fx(scene)
        frame_camera(scene, (0.0, 0.0, 0.56 if idx >= 4 else 0.46), Vector((0.76, -0.62, 0.26)), 2.65 if idx >= 4 else 2.25)
        render_png(scene, os.path.join(out_root, "SB_08_HerbesCriardes", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # SB_09 : Labo Vue Eclatee, Greffe & Naissance Hybride
    # --------------------------------------------------------------------------
    lab_offsets = {
        "Base": Vector((0.0, 0.10, -0.15)),
        "Stem": Vector((-0.12, 0.18, 0.02)),
        "Core": Vector((0.40, 0.0, 0.13)),
        "Limbs": Vector((0.07, -0.48, 0.07)),
        "Head": Vector((-0.10, 0.0, 0.34)),
        "Hat": Vector((0.0, 0.0, 0.54)),
    }
    for idx in range(1, 7):
        scene = reset_clean_scene()
        if idx <= 3:
            arm, meshes = load_plant_rig("MaisPopcorn", scene)
        else:
            # Greffe Limbs de PimentTurbo / Naissance Hybride multi-organes!
            srcs = (
                {"Base": "MaisPopcorn", "Stem": "MaisPopcorn", "Core": "MaisPopcorn", "Limbs": "PimentTurbo", "Head": "MaisPopcorn", "Hat": "MaisPopcorn"}
                if idx == 4
                else {"Base": "RafflesiaToxique", "Stem": "BambouSniper", "Core": "MaisPopcorn", "Limbs": "PimentTurbo", "Head": "MaisPopcorn", "Hat": "LotusCristal"}
            )
            arm, meshes = load_plant_rig("MaisPopcorn", scene, organ_sources=srcs)

        if idx == 1:
            # Hero Framing 22 deg assemble
            arm.rotation_euler = (0, 0, math.radians(22))
            frame_camera(scene, (0.02, 0.0, 0.56), Vector((0.76, -0.62, 0.25)), 2.55)
        elif idx == 2:
            # Vue Eclatee Back.Out
            for slot, off in lab_offsets.items():
                meshes[slot].location = off
            frame_camera(scene, (0.06, -0.05, 0.78), Vector((0.78, -0.60, 0.24)), 3.95)
        elif idx == 3:
            # Greffe Out : Pullback + sortie tournoyante Limbs + anneau cyan 3D
            for slot, off in lab_offsets.items():
                meshes[slot].location = off
            meshes["Limbs"].location = lab_offsets["Limbs"] + Vector((0.35, -0.45, 0.28))
            meshes["Limbs"].rotation_euler = (math.radians(16), math.radians(32), math.radians(95))
            add_ring_3d(scene, (0.07, -0.48, 0.52), 0.34, 0.018, (0.35, 0.90, 1.0, 1.0), (15, 70, 0))
            frame_camera(scene, (0.08, -0.15, 0.78), Vector((0.78, -0.60, 0.24)), 4.05)
        elif idx == 4:
            # Greffe In : PimentTurbo Limbs entre en overshoot + anneau or 3D
            for slot, off in lab_offsets.items():
                meshes[slot].location = off
            meshes["Limbs"].location = lab_offsets["Limbs"] + Vector((0.05, -0.04, 0.03))
            meshes["Limbs"].scale = (1.16, 1.16, 0.86)
            add_ring_3d(scene, (0.07, -0.48, 0.52), 0.38, 0.022, (1.0, 0.85, 0.34, 1.0), (15, 70, 0))
            frame_camera(scene, (0.06, -0.10, 0.78), Vector((0.78, -0.60, 0.24)), 3.95)
        elif idx == 5:
            # Naissance Hybride : Convergence spirale
            for s_i, slot in enumerate(ORGAN_ORDER):
                ang = s_i * 1.05
                meshes[slot].location = Vector((0.22 * math.cos(ang), 0.22 * math.sin(ang), 0.08 * s_i))
                meshes[slot].rotation_euler = (0, 0, math.radians(35 - s_i * 12))
            add_ring_3d(scene, (0.0, 0.0, 0.60), 0.68, 0.018, (0.35, 0.90, 1.0, 1.0), (18, 12, 0))
            frame_camera(scene, (0.02, 0.0, 0.62), Vector((0.76, -0.62, 0.25)), 3.15)
        else:
            # Hybride Verrouille : Triple anneau ADN 3D & Eclats Or
            add_ring_3d(scene, (0.0, 0.0, 0.62), 0.64, 0.022, (1.0, 0.85, 0.34, 1.0), (18, 8, 0))
            add_ring_3d(scene, (0.0, 0.0, 0.62), 0.64, 0.022, (0.35, 0.90, 1.0, 1.0), (-18, -8, 0))
            add_ring_3d(scene, (0.0, 0.0, 0.62), 0.72, 0.018, (1.0, 0.94, 0.55, 1.0), (26, 45, 0))
            for k in range(6):
                a = k * (math.pi / 3.0)
                add_spark_shard(scene, (0.72 * math.cos(a), 0.72 * math.sin(a), 0.55 + 0.18 * (k % 2)), 0.05, (1.0, 0.85, 0.35, 1.0))
            frame_camera(scene, (0.02, 0.0, 0.64), Vector((0.76, -0.62, 0.25)), 3.05)

        render_png(scene, os.path.join(out_root, "SB_09_Labo_Greffe_Hybride", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # SB_10 : Boss Stomp, Coup de Jus & Orbes
    # --------------------------------------------------------------------------
    for idx in range(1, 7):
        scene = reset_clean_scene()
        if idx == 1:
            # 1. Coup de Jus 4s (PimentTurbo survolte)
            arm, _ = load_plant_rig("PimentTurbo", scene)
            apply_plant_pose(arm, {
                "Base": ((0, 5, 0), (0, 0, 0.015)),
                "Stem": ((0, 20, 0), (0.03, 0, 0.01)),
                "Limbs": ((12, -22, 16), (0, 0, 0.02)),
                "Core": ((0, 14, 0), (0.02, 0, 0.01)),
                "Hat": ((0, -10, 0), (-0.01, 0, 0.028)),
            })
            add_ring_3d(scene, (-0.15, 0.0, 0.82), 0.42, 0.02, (0.35, 0.92, 1.0, 1.0), (0, 75, 0))
            add_spark_shard(scene, (-0.36, 0.12, 0.95), 0.06, (1.0, 0.85, 0.30, 1.0))
            add_spark_shard(scene, (-0.32, -0.14, 0.72), 0.055, (0.35, 0.92, 1.0, 1.0))
            frame_camera(scene, (0.0, 0.0, 0.62), Vector((0.76, -0.62, 0.25)), 2.95)
        elif idx == 2:
            # 2. Boss Arrivee (Heavy Wide Stance)
            arm, _ = load_zombie_rig("ZombieBoss", scene)
            apply_zombie_pose(arm, {
                "Pelvis": (-6, 0, 0, 0, -0.04, 0),
                "Spine": (-8, 0, 0, 0, 0, 0),
                "Chest": (-6, 0, 0, 0, 0, 0),
                "Head": (8, 5, 0, 0, 0, 0),
                "UpperArm.L": (25, -10, 22, 0, 0, 0),
                "LowerArm.L": (24, 0, 0, 0, 0, 0),
                "UpperArm.R": (25, 10, -22, 0, 0, 0),
                "LowerArm.R": (24, 0, 0, 0, 0, 0),
                "Thigh.L": (12, 0, 10, 0, 0, 0),
                "Shin.L": (-18, 0, 0, 0, 0, 0),
                "Thigh.R": (12, 0, -10, 0, 0, 0),
                "Shin.R": (-18, 0, 0, 0, 0, 0),
            }, forward_axis="-Y")
            add_ring_3d(scene, (0.0, 0.0, 0.04), 0.92, 0.03, (0.65, 0.30, 1.0, 1.0))
            add_ring_3d(scene, (0.0, 0.0, 0.05), 0.68, 0.02, (1.0, 0.85, 0.34, 1.0))
            frame_camera(scene, (0.0, 0.0, 1.08), Vector((0.62, -0.78, 0.22)), 4.6)
        elif idx == 3:
            # 3. Boss Stomp Windup (Levee massive)
            arm, _ = load_zombie_rig("ZombieBoss", scene)
            apply_zombie_pose(arm, {
                "Pelvis": (14, 0, 0, 0, 0.07, 0),
                "Spine": (12, 0, 0, 0, 0, 0),
                "Chest": (14, 0, 0, 0, 0, 0),
                "Head": (16, 0, 0, 0, 0, 0),
                "UpperArm.L": (140, 0, 24, 0, 0, 0),
                "LowerArm.L": (45, 0, 0, 0, 0, 0),
                "UpperArm.R": (140, 0, -24, 0, 0, 0),
                "LowerArm.R": (45, 0, 0, 0, 0, 0),
                "Thigh.L": (36, 0, 8, 0, 0, 0),
                "Shin.L": (-48, 0, 0, 0, 0, 0),
                "Thigh.R": (6, 0, -8, 0, 0, 0),
                "Shin.R": (-14, 0, 0, 0, 0, 0),
            }, forward_axis="-Y")
            frame_camera(scene, (0.0, 0.0, 1.18), Vector((0.62, -0.78, 0.22)), 4.9)
        elif idx == 4:
            # 4. Boss Stomp Slam + Double ShockRing
            arm, _ = load_zombie_rig("ZombieBoss", scene)
            apply_zombie_pose(arm, {
                "Pelvis": (-14, 0, 0, 0.05, -0.11, 0),
                "Spine": (-16, 0, 0, 0, 0, 0),
                "Chest": (-18, 0, 0, 0, 0, 0),
                "Head": (-8, 0, 5, 0, 0, 0),
                "UpperArm.L": (58, -12, -10, 0, 0, 0),
                "LowerArm.L": (38, 0, 0, 0, 0, 0),
                "UpperArm.R": (58, 12, 10, 0, 0, 0),
                "LowerArm.R": (38, 0, 0, 0, 0, 0),
                "Thigh.L": (28, 0, 8, 0, 0, 0),
                "Shin.L": (-36, 0, 0, 0, 0, 0),
                "Thigh.R": (12, 0, -8, 0, 0, 0),
                "Shin.R": (-22, 0, 0, 0, 0, 0),
            }, forward_axis="-Y")
            add_ring_3d(scene, (0.0, 0.0, 0.04), 1.05, 0.032, (0.65, 0.30, 1.0, 1.0))
            add_ring_3d(scene, (0.0, 0.0, 0.05), 0.78, 0.024, (1.0, 0.85, 0.34, 1.0))
            frame_camera(scene, (0.0, 0.0, 1.02), Vector((0.62, -0.78, 0.25)), 4.7)
        elif idx == 5:
            # 5. Plante etourdie + Orbes BrainCash & Gear (arc 2.20st)
            arm, _ = load_plant_rig("MaisPopcorn", scene, loc_offset=Vector((-0.35, 0.0, 0.0)))
            apply_plant_pose(arm, {
                "Stem": ((8.0, -10.0, -8.0), (0, 0, -0.01)),
                "Core": ((-6.0, -6.0, 10.0), (0, 0, 0)),
                "Hat": ((10.0, 12.0, -14.0), (0, 0, 0.02)),
            })
            # Orbe BrainCash (Or/Vert) + Orbe Organe Cyan
            add_bubble(scene, (0.35, -0.18, 0.75), 0.14, (0.35, 0.95, 0.45, 1.0), 0.95)
            add_bubble(scene, (0.58, 0.22, 0.92), 0.13, (0.35, 0.92, 1.0, 1.0), 0.95)
            add_ring_3d(scene, (0.58, 0.22, 0.92), 0.22, 0.016, (0.35, 0.92, 1.0, 1.0), (35, 20, 0))
            add_spark_shard(scene, (-0.35, 0.18, 1.08), 0.045, (1.0, 0.86, 0.30, 1.0))
            add_spark_shard(scene, (-0.35, -0.18, 1.08), 0.045, (1.0, 0.86, 0.30, 1.0))
            frame_camera(scene, (0.08, 0.0, 0.62), Vector((0.76, -0.62, 0.25)), 2.95)
        else:
            # 6. Retour au calme strict (+5s : 0 VFX residuel)
            arm, _ = load_plant_rig("MaisPopcorn", scene)
            apply_plant_pose(arm, {})
            frame_camera(scene, (0.02, 0.0, 0.56), Vector((0.76, -0.62, 0.25)), 2.75)

        render_png(scene, os.path.join(out_root, "SB_10_BossStomp_CoupDeJus_Orbes", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # SB_11 : Variantes Futures Frutiger Aero
    # --------------------------------------------------------------------------
    fa_panels = [
        {   # 1. Idle Aquatique (Buoyant Float)
            "pose": {
                "Base": ((1.0, 0.0, 1.0), (0, 0, 0.008)),
                "Stem": ((4.0, 5.0, 4.0), (0, 0, 0.012)),
                "Limbs": ((6.0, 8.0, 5.0), (0, 0, 0.025)),
                "Hat": ((3.0, 0.0, 6.0), (0, 0, 0.042)),
            },
            "fx": [
                lambda s: add_bubble(s, (0.28, -0.25, 0.85), 0.07, (0.40, 0.94, 1.0, 1.0), 0.60),
                lambda s: add_bubble(s, (-0.22, 0.28, 0.96), 0.055, (0.75, 0.98, 1.0, 1.0), 0.60),
            ],
        },
        {   # 2. Anticipation Elastique (Compression goutte d'eau)
            "pose": {
                "Base": ((0.0, 0.0, 0.0), (0, 0, -0.018)),
                "Stem": ((0.0, -12.0, 0.0), (0, 0, -0.018)),
                "Limbs": ((16.0, -14.0, 0.0), (0, 0, -0.012)),
                "Core": ((0.0, -6.0, 0.0), (0, 0, -0.010)),
                "Hat": ((0.0, 8.0, 0.0), (0, 0, -0.012)),
            },
            "fx": [lambda s: add_ring_3d(s, (0.0, 0.0, 0.05), 0.56, 0.016, (0.40, 0.94, 1.0, 1.0))],
        },
        {   # 3. Action Onde Verre/Eau (+X)
            "pose": {
                "Base": ((0.0, 3.0, 0.0), (0, 0, 0.018)),
                "Stem": ((0.0, 14.0, 0.0), (0.018, 0, 0.028)),
                "Limbs": ((-18.0, 20.0, 0.0), (0.026, 0, 0.036)),
                "Core": ((0.0, 10.0, 0.0), (0, 0, 0.016)),
                "Hat": ((0.0, -10.0, 0.0), (0, 0, 0.055)),
            },
            "fx": [
                lambda s: add_ring_3d(s, (0.38, 0.0, 0.72), 0.28, 0.018, (0.40, 0.94, 1.0, 1.0), (0, 85, 0)),
                lambda s: add_bubble(s, (0.46, 0.08, 0.75), 0.065, (0.45, 0.95, 1.0, 1.0), 0.70),
                lambda s: add_bubble(s, (0.58, -0.06, 0.70), 0.05, (1.0, 0.92, 0.45, 1.0), 0.75),
            ],
        },
        {   # 4. Overshoot Gelatineux & Hat Lag 0.045s
            "pose": {
                "Stem": ((0.0, -6.0, 5.0), (0, 0, 0.010)),
                "Limbs": ((6.0, -8.0, -6.0), (0, 0, 0.018)),
                "Hat": ((0.0, 10.0, -8.0), (0, 0, 0.048)),
            },
            "fx": [lambda s: add_bubble(s, (0.12, -0.22, 1.04), 0.06, (0.45, 0.96, 1.0, 1.0), 0.65)],
        },
        {   # 5. Contraste Lumineux Frutiger Aero (Fond clair aqua-ciel)
            "bg": (0.42, 0.76, 0.92),
            "floor": (0.32, 0.65, 0.84),
            "pose": {
                "Stem": ((2.0, 4.0, 0.0), (0, 0, 0.015)),
                "Limbs": ((-10.0, 10.0, 0.0), (0, 0, 0.025)),
                "Hat": ((0.0, 0.0, 8.0), (0, 0, 0.036)),
            },
            "fx": [
                lambda s: add_ring_3d(s, (0.02, 0.0, 0.74), 0.54, 0.018, (0.08, 0.45, 0.85, 1.0), (15, 0, 0)),
                lambda s: add_bubble(s, (0.30, 0.20, 0.82), 0.07, (0.15, 0.62, 0.95, 1.0), 0.75),
            ],
        },
        {   # 6. Zero Rig Change & CFrame.identity Reset
            "pose": {},
            "fx": [lambda s: add_ring_3d(s, (0.0, 0.0, 0.04), 0.58, 0.016, (0.30, 0.88, 0.45, 1.0))],
        },
    ]
    for idx, pspec in enumerate(fa_panels, start=1):
        bg = pspec.get("bg", (0.0116, 0.0252, 0.0423))
        fl = pspec.get("floor", (0.022, 0.040, 0.064))
        scene = reset_clean_scene(bg_linear=bg, floor_linear=fl)
        arm, _ = load_plant_rig("LotusCristal", scene)
        apply_plant_pose(arm, pspec["pose"])
        for fx in pspec.get("fx", []):
            fx(scene)
        frame_camera(scene, (0.02, 0.0, 0.58), Vector((0.76, -0.62, 0.25)), 2.75)
        render_png(scene, os.path.join(out_root, "SB_11_FrutigerAero_Variantes", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # REJET_01 : Rafflesia Statue Raide & ScaleTo casse
    # --------------------------------------------------------------------------
    render_plant_sheet(
        os.path.join(out_root, "REJET_01_Rafflesia_Statue_Raide"),
        "RafflesiaToxique",
        [
            {"pose": {}},  # 1. Idle statue 0 deg
            {"pose": {"Core": ((0, 12, 0), (0.02, 0, 0))}},  # 2. Tir sans anticipation ni contrepoids
            {"pose": {}, "scale": {"Base": (1.35, 1.35, 0.65), "Stem": (1.35, 1.35, 0.65), "Core": (1.35, 1.35, 0.65), "Head": (1.35, 1.35, 0.65)}},  # 3. ScaleTo interdit!
            {"pose": {"Hat": ((0, 0, 0), (0, 0, 0.14))}},  # 4. Hat qui flotte sans suivre
        ],
        cam_target=(0.04, 0.0, 0.66),
        cam_dist=3.05,
    )

    # --------------------------------------------------------------------------
    # REJET_02 : Dionee/Mais Head Drift & Brouillard Bloquant
    # --------------------------------------------------------------------------
    for idx in range(1, 5):
        scene = reset_clean_scene()
        if idx in (1, 2):
            arm, meshes = load_plant_rig("MaisPopcorn", scene)
            if idx == 1:
                # Head drift bug (lunettes décollées du visage!)
                apply_plant_pose(arm, {"Core": ((0, 18, 0), (0.05, 0, 0)), "Head": ((0, -24, 18), (-0.08, 0.12, 0.08))})
            else:
                # Tir normal pollué par fumée grise opaque + énorme ShockRing interdit
                apply_plant_pose(arm, {})
                add_bubble(scene, (0.35, 0.0, 0.60), 0.48, (0.32, 0.34, 0.36, 1.0), 0.98)
                add_ring_3d(scene, (0.0, 0.0, 0.05), 0.95, 0.045, (1.0, 0.25, 0.25, 1.0))
            frame_camera(scene, (0.04, 0.0, 0.56), Vector((0.76, -0.62, 0.25)), 2.75)
        else:
            arm, meshes = load_plant_rig("DioneeCroqueuse", scene)
            if idx == 3:
                # Coup sec rigide sans arc en C ni contrepoids
                apply_plant_pose(arm, {"Head": ((0, 22, 0), (0, 0, 0))})
            else:
                # Flash blanc pur (1,1,1) interdit
                apply_plant_pose(arm, {})
                for m in meshes.values():
                    for mat in m.data.materials:
                        bsdf = mat.node_tree.nodes.get("Principled BSDF")
                        if bsdf:
                            bsdf.inputs["Base Color"].default_value = (1, 1, 1, 1)
                            bsdf.inputs["Emission Color"].default_value = (1, 1, 1, 1)
                            bsdf.inputs["Emission Strength"].default_value = 3.5
            frame_camera(scene, (0.04, 0.0, 0.64), Vector((0.76, -0.62, 0.25)), 3.05)
        render_png(scene, os.path.join(out_root, "REJET_02_HeadDrift_Et_VFX_Bloquant", f"p{idx}.png"))

    # --------------------------------------------------------------------------
    # REJET_03 : ZombieBasique Robot Symetrique & Flash Blanc
    # --------------------------------------------------------------------------
    z_rejet = [
        {"pose": {}},  # 1. T-pose / Idle symétrique raide
        {"pose": {"Thigh.L": (22, 0, 0, 0, 0, 0), "Thigh.R": (-22, 0, 0, 0, 0, 0)}},  # 2. Marche jambes tendues sans flexion genoux ni bras
        {"pose": {}, "white_flash": True},  # 3. Flash blanc pur (1,1,1) interdit
        {"pose": {"Pelvis": (0, 0, 0, 0, 0, 0)}, "hide_mesh": True},  # 4. Disparition sèche sans ZDeath ni shrink-pop
    ]
    for idx, pspec in enumerate(z_rejet, start=1):
        scene = reset_clean_scene()
        arm, mesh = load_zombie_rig("ZombieBasique", scene)
        apply_zombie_pose(arm, pspec["pose"], forward_axis="-X")
        if pspec.get("white_flash") and mesh:
            for mat in mesh.data.materials:
                bsdf = mat.node_tree.nodes.get("Principled BSDF")
                if bsdf:
                    bsdf.inputs["Base Color"].default_value = (1.0, 1.0, 1.0, 1.0)
                    bsdf.inputs["Emission Color"].default_value = (1.0, 1.0, 1.0, 1.0)
                    bsdf.inputs["Emission Strength"].default_value = 3.5
        if pspec.get("hide_mesh") and mesh:
            mesh.hide_render = True
        frame_camera(scene, (-0.02, 0.0, 0.64), Vector((-0.78, -0.62, 0.24)), 2.80)
        render_png(scene, os.path.join(out_root, "REJET_03_ZombieBasique_Symetrique_Et_Sec", f"p{idx}.png"))


if __name__ == "__main__":
    out_dir = DEFAULT_OUT
    if "--" in sys.argv:
        args = sys.argv[sys.argv.index("--") + 1 :]
        if "--out-dir" in args:
            out_dir = args[args.index("--out-dir") + 1]
    build_all_renders(out_dir)
    print(f"ALL_STORYBOARD_RENDERS_OK -> {out_dir}")
