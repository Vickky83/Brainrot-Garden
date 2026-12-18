"""Usine Blender 5.3.1 ISOLÉE — Bake 30 FPS + Vidéos MP4 (Refonte Animations V2).

SÉCURITÉ STRICTE (ZERO IMPACT JEU) :
  - Lit UNIQUEMENT les copies isolées dans `docs/preparation_animations_belles/copies_ref/rigs/`.
  - Écrit UNIQUEMENT dans `docs/preparation_animations_belles/` :
      * `prototypes_luau/PlantAnimationClips_V2.luau` (clips bakés 30 FPS des 6 plantes pilotes)
      * `blender_bake_v2/blends/<Personnage>_baked_v2.blend` (8 scènes .blend animées)
      * `previews_video/01..08_<Personnage>.mp4` + `00_TOUS_LES_8_PERSONNAGES_SHOWCASE.mp4`
  - Ne touche JAMAIS à `src/`, `blender/`, `archive/`, `SESSION_HANDOFF.md` ni `Jardin1212`.

Usage :
  blender.exe -b -P bake_and_render_v2.py -- --mode bake-plants
  blender.exe -b -P bake_and_render_v2.py -- --mode render-plant --target RafflesiaToxique
  blender.exe -b -P bake_and_render_v2.py -- --mode zombie
  blender.exe -b -P bake_and_render_v2.py -- --mode paniquille
  blender.exe -b -P bake_and_render_v2.py -- --mode showcase
"""

import argparse
import json
import math
import os
import sys
import bpy
from bpy_extras import anim_utils
from mathutils import Euler, Matrix, Quaternion, Vector

ROOT_PREP = r"c:\Users\steve\Desktop\Roblox\docs\preparation_animations_belles"
RIGS_DIR = os.path.join(ROOT_PREP, "copies_ref", "rigs")
BAKE_DIR = os.path.join(ROOT_PREP, "blender_bake_v2")
BLENDS_DIR = os.path.join(BAKE_DIR, "blends")
VIDEO_DIR = os.path.join(ROOT_PREP, "previews_video")
OUT_LUA = os.path.join(ROOT_PREP, "prototypes_luau", "PlantAnimationClips_V2.luau")

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28  # 3.57142857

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

PILOT_PLANTS = [
    ("01", "RafflesiaToxique", "RAFFLESIA TOXIQUE"),
    ("02", "PimentTurbo", "PIMENT TURBO"),
    ("03", "BambouSniper", "BAMBOU SNIPER"),
    ("04", "DioneeCroqueuse", "DIONEE CROQUEUSE"),
    ("05", "MaisPopcorn", "MAIS POPCORN"),
    ("06", "LotusCristal", "LOTUS CRISTAL"),
]
PLANT_META = {sp: (idx, label) for idx, sp, label in PILOT_PLANTS}

SPECIES_BLENDS = {
    "RafflesiaToxique": ("RafflesiaToxique", "RafflesiaToxique_final.blend"),
    "PimentTurbo": ("PimentTurbo", "PimentTurbo_final.blend"),
    "BambouSniper": ("BambouSniper", "BambouSniper_final.blend"),
    "DioneeCroqueuse": ("DioneeCroqueuse", "DioneeCroqueuse_final.blend"),
    "MaisPopcorn": ("MaisPopcorn", "MaisPopcorn_final.blend"),
    "LotusCristal": ("LotusCristal", "LotusCristal_final.blend"),
    "ZombieBasique": ("ZombieBasique", "ZombieBasique_final.blend"),
    "Paniquille": ("Paniquille", "Paniquille_master.blend"),
}

DEFORM_BONES_ZOMBIE = (
    "Pelvis",
    "Spine",
    "Chest",
    "Neck",
    "Head",
    "Hat",
    "UpperArm.L",
    "LowerArm.L",
    "UpperArm.R",
    "LowerArm.R",
    "Thigh.L",
    "Shin.L",
    "Foot.L",
    "Thigh.R",
    "Shin.R",
    "Foot.R",
)


# ==============================================================================
# UTILITAIRES SCÈNE, TEXTURES & RENDU VIDÉO
# ==============================================================================

def make_simple_material(name: str, rgba, roughness=0.5, emission_rgba=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name)
    if hasattr(mat, "use_nodes"):
        mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Roughness"].default_value = roughness
        if emission_rgba is not None and "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emission_rgba
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def remap_object_textures_to_copies(obj, species_folder: str):
    """Redirige toutes les textures de `obj` vers `copies_ref/rigs/<species>/textures/`."""
    tex_dir = os.path.join(RIGS_DIR, species_folder, "textures")
    if not os.path.isdir(tex_dir) or not obj or obj.type != "MESH":
        return
    seen = set()
    for mat in obj.data.materials:
        if not mat or not getattr(mat, "use_nodes", False) or not mat.node_tree:
            continue
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image and node.image.filepath:
                img = node.image
                if img.name in seen:
                    continue
                base = os.path.basename(img.filepath.replace("\\", "/"))
                cand = os.path.join(tex_dir, base)
                if os.path.isfile(cand):
                    if img.users > 1:
                        img = img.copy()
                        node.image = img
                    img.filepath = cand
                    img.reload()
                    seen.add(img.name)


def reset_studio_scene(w=768, h=512, floor_radius=1.15, floor_loc=(0.0, 0.0, -0.011)):
    bpy.ops.wm.read_homefile(use_empty=False, use_factory_startup=True)
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
    if hasattr(scene, "eevee"):
        scene.eevee.taa_render_samples = 8
    scene.render.resolution_x = w
    scene.render.resolution_y = h
    scene.render.resolution_percentage = 100
    scene.view_settings.view_transform = "Standard"

    # Fond bleu-ardoise profond GW2 Moderne (#1C2B3A en linéaire)
    world = bpy.data.worlds.new("AnimV2_World")
    scene.world = world
    if hasattr(world, "use_nodes"):
        world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.0116, 0.0252, 0.0423, 1.0)
        bg.inputs["Strength"].default_value = 1.0

    # Socle studio discret + anneau néon fin
    bpy.ops.mesh.primitive_cylinder_add(vertices=56, radius=floor_radius, depth=0.02, location=floor_loc)
    fl = bpy.context.active_object
    fl.name = "Studio_Pedestal"
    fl.data.materials.append(make_simple_material("PedestalMat", (0.024, 0.045, 0.072, 1.0), roughness=0.65))

    bpy.ops.mesh.primitive_torus_add(
        major_radius=floor_radius * 0.96,
        minor_radius=0.012,
        major_segments=56,
        minor_segments=10,
        location=(floor_loc[0], floor_loc[1], 0.004),
    )
    ring = bpy.context.active_object
    ring.name = "Studio_PedestalRing"
    ring.data.materials.append(
        make_simple_material(
            "PedestalRingMat",
            (0.45, 0.72, 0.80, 1.0),
            roughness=0.3,
            emission_rgba=(0.45, 0.82, 0.92, 1.0),
            emission_strength=0.65,
        )
    )

    # Éclairage 4 points propre
    for lname, loc, target, energy, color, size in [
        ("KeyLight", (2.8, -2.4, 3.2), (0, 0, 0.6), 290, (1.0, 0.97, 0.92), 3.0),
        ("FillLight", (-1.8, -2.6, 1.8), (0, 0, 0.6), 175, (0.74, 0.88, 1.0), 3.2),
        ("RimLight", (-2.4, 2.2, 2.6), (0, 0, 0.65), 220, (0.58, 0.92, 1.0), 2.5),
        ("FrontUp", (2.2, 1.8, 1.4), (0, 0, 0.55), 120, (0.92, 0.96, 1.0), 2.8),
    ]:
        ld = bpy.data.lights.new(lname, type="AREA")
        ld.energy = energy
        ld.color = color
        ld.size = size
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        lo.rotation_euler = (Vector(target) - lo.location).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lo)

    cd = bpy.data.cameras.new("StudioCam")
    cd.lens = 40.0
    co = bpy.data.objects.new("StudioCam", cd)
    scene.collection.objects.link(co)
    scene.camera = co
    return scene


def frame_camera(scene, target, cam_dir_unit: Vector, distance: float, lens: float = 40.0):
    cam = scene.camera
    cam.data.lens = lens
    cam.location = Vector(target) + cam_dir_unit.normalized() * distance
    cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()


def attach_camera_hud_banner(scene, title_text: str):
    """Ajoute un bandeau texte 3D lisible verrouillé à la caméra (mis à jour frame par frame)."""
    cam = scene.camera
    # Barre ardoise sombre en haut de l'écran (caméra locale : -Z devant, +Y haut)
    z_dist = -1.20
    # Hauteur demi-champ pour lens=40mm, sensor_width=36mm, aspect=w/h
    aspect = scene.render.resolution_x / float(scene.render.resolution_y)
    half_w = (abs(z_dist) * 18.0) / cam.data.lens
    half_h = half_w / aspect

    bpy.ops.mesh.primitive_plane_add(size=1.0)
    bar = bpy.context.active_object
    bar.name = "HUD_TopBar"
    bar.parent = cam
    bar.location = Vector((0.0, half_h * 0.86, z_dist - 0.005))
    bar.scale = Vector((half_w * 2.02, half_h * 0.28, 1.0))
    bar.data.materials.append(
        make_simple_material(
            "HUD_BarMat",
            (0.012, 0.022, 0.036, 1.0),
            roughness=0.9,
            emission_rgba=(0.015, 0.028, 0.045, 1.0),
            emission_strength=0.95,
        )
    )

    # Texte principal (Nom du personnage)
    t_title = bpy.data.curves.new(name="HUD_TitleCurve", type="FONT")
    t_title.body = title_text
    t_title.align_x = "LEFT"
    t_title.align_y = "CENTER"
    t_title.size = half_h * 0.088
    o_title = bpy.data.objects.new("HUD_Title", t_title)
    o_title.parent = cam
    o_title.location = Vector((-half_w * 0.94, half_h * 0.89, z_dist))
    o_title.data.materials.append(
        make_simple_material(
            "HUD_TitleMat",
            (1.0, 0.85, 0.35, 1.0),
            roughness=0.2,
            emission_rgba=(1.0, 0.85, 0.35, 1.0),
            emission_strength=1.2,
        )
    )
    scene.collection.objects.link(o_title)

    # Texte dynamique d'état (mis à jour par frame_change_pre)
    t_state = bpy.data.curves.new(name="HUD_StateCurve", type="FONT")
    t_state.body = "IDLE"
    t_state.align_x = "RIGHT"
    t_state.align_y = "CENTER"
    t_state.size = half_h * 0.084
    o_state = bpy.data.objects.new("HUD_State", t_state)
    o_state.parent = cam
    o_state.location = Vector((half_w * 0.94, half_h * 0.89, z_dist))
    o_state.data.materials.append(
        make_simple_material(
            "HUD_StateMat",
            (0.35, 0.92, 1.0, 1.0),
            roughness=0.2,
            emission_rgba=(0.35, 0.92, 1.0, 1.0),
            emission_strength=1.25,
        )
    )
    scene.collection.objects.link(o_state)

    # Sous-titre discret en bas de l'écran
    t_sub = bpy.data.curves.new(name="HUD_SubCurve", type="FONT")
    t_sub.body = "Brainrot Garden • Bake 30 FPS V2 (Isole)"
    t_sub.align_x = "CENTER"
    t_sub.align_y = "CENTER"
    t_sub.size = half_h * 0.068
    o_sub = bpy.data.objects.new("HUD_Sub", t_sub)
    o_sub.parent = cam
    o_sub.location = Vector((0.0, -half_h * 0.92, z_dist))
    o_sub.data.materials.append(
        make_simple_material(
            "HUD_SubMat",
            (0.66, 0.74, 0.77, 1.0),
            roughness=0.2,
            emission_rgba=(0.66, 0.74, 0.77, 1.0),
            emission_strength=0.9,
        )
    )
    scene.collection.objects.link(o_sub)
    return o_state


def configure_mp4_output(scene, out_mp4: str, f_start: int, f_end: int):
    scene.frame_start = f_start
    scene.frame_end = f_end
    if hasattr(scene.render.image_settings, "media_type"):
        scene.render.image_settings.media_type = "VIDEO"
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format = "MPEG4"
    scene.render.ffmpeg.codec = "H264"
    scene.render.ffmpeg.constant_rate_factor = "MEDIUM"
    scene.render.ffmpeg.ffmpeg_preset = "GOOD"
    scene.render.filepath = out_mp4
    os.makedirs(os.path.dirname(out_mp4), exist_ok=True)


# ==============================================================================
# CHARGEMENT RIGS & OUTILS KEYFRAMES BLENDER 5.3 (SLOTS + CHANNELBAGS)
# ==============================================================================

def create_action_with_slot(target_obj, action_name: str):
    act = bpy.data.actions.new(name=action_name)
    act.use_fake_user = True
    if not target_obj.animation_data:
        target_obj.animation_data_create()
    target_obj.animation_data.action = act
    slot = None
    if hasattr(act, "slots"):
        slot = act.slots.new(id_type="OBJECT", name=target_obj.name)
        target_obj.animation_data.action_slot = slot
    bag = anim_utils.action_ensure_channelbag_for_slot(act, slot)
    return act, slot, bag


def load_plant_rig_from_copy(species: str, scene, loc_offset=Vector((0.0, 0.0, 0.0))):
    folder, bname = SPECIES_BLENDS[species]
    blend_path = os.path.join(RIGS_DIR, folder, bname)
    pivots = dict(DEFAULT_PIVOTS)
    with bpy.data.libraries.load(blend_path, link=False) as (df, dt):
        dt.objects = [n for n in df.objects if "Attach" in n]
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
            eb = ebones.new(slot)
            eb.head = head
            eb.tail = head + Vector((0.0, 0.0, 0.22))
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

    for slot in ORGAN_ORDER:
        oname = f"Organ_{slot}"
        with bpy.data.libraries.load(blend_path, link=False) as (df, dt):
            if oname not in df.objects:
                raise RuntimeError(f"{oname} introuvable dans {blend_path}")
            dt.objects = [oname]
        obj = dt.objects[0]
        scene.collection.objects.link(obj)
        remap_object_textures_to_copies(obj, folder)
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

    return arm_obj


def insert_plant_bone_key(arm_obj, bag, bone_name: str, frame: int, deg_xyz=(0.0, 0.0, 0.0), loc_xyz=(0.0, 0.0, 0.0), prev_quats=None):
    pb = arm_obj.pose.bones[bone_name]
    r_bone = pb.bone.matrix_local.to_3x3()
    r_bone_inv = r_bone.inverted()
    q_world = Euler((math.radians(deg_xyz[0]), math.radians(deg_xyz[1]), math.radians(deg_xyz[2])), "XYZ").to_quaternion()
    m_local = r_bone_inv @ q_world.to_matrix() @ r_bone
    q = m_local.to_quaternion().normalized()
    if prev_quats is not None and bone_name in prev_quats:
        if q.dot(prev_quats[bone_name]) < 0.0:
            q = -q
    if prev_quats is not None:
        prev_quats[bone_name] = q.copy()

    v_local = r_bone_inv @ Vector(loc_xyz)
    pb.rotation_quaternion = q
    pb.location = v_local

    for idx in range(4):
        path = pb.path_from_id("rotation_quaternion")
        fc = bag.fcurves.find(path, index=idx) or bag.fcurves.ensure(path, index=idx, group_name=bone_name)
        kp = fc.keyframe_points.insert(frame, q[idx], options={"FAST"})
        kp.interpolation = "BEZIER"
        kp.handle_left_type = "AUTO_CLAMPED"
        kp.handle_right_type = "AUTO_CLAMPED"

    for idx in range(3):
        path = pb.path_from_id("location")
        fc = bag.fcurves.find(path, index=idx) or bag.fcurves.ensure(path, index=idx, group_name=bone_name)
        kp = fc.keyframe_points.insert(frame, v_local[idx], options={"FAST"})
        kp.interpolation = "BEZIER"
        kp.handle_left_type = "AUTO_CLAMPED"
        kp.handle_right_type = "AUTO_CLAMPED"


def author_periodic_plant_clip(arm_obj, action_name: str, n_frames: int, wave_fn, lock_head=False):
    act, slot, bag = create_action_with_slot(arm_obj, action_name)
    period = n_frames - 1
    step = max(3, period // 10)
    frames = list(range(1, n_frames, step))
    if frames[-1] != n_frames:
        frames.append(n_frames)
    ext_frames = [frames[-2] - period] + frames + [frames[1] + period]
    prev_quats = {}
    for f in ext_frames:
        phase = ((f - 1) / float(period)) * (math.pi * 2.0)
        poses = wave_fn(phase)
        for bname in ORGAN_ORDER:
            if lock_head and bname == "Head":
                deg, loc = ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0))
            else:
                deg, loc = poses.get(bname, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
            insert_plant_bone_key(arm_obj, bag, bname, f, deg, loc, prev_quats)
    return (act, slot, 1, n_frames, True)


def author_plant_keyframes(arm_obj, action_name: str, n_frames: int, keyframes_spec, is_loop=False, lock_head=False):
    act, slot, bag = create_action_with_slot(arm_obj, action_name)
    prev_quats = {}
    for frame, pose_map in keyframes_spec:
        for bname in ORGAN_ORDER:
            if lock_head and bname == "Head":
                deg, loc = ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0))
            else:
                deg, loc = pose_map.get(bname, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
            insert_plant_bone_key(arm_obj, bag, bname, frame, deg, loc, prev_quats)
    return (act, slot, 1, n_frames, is_loop)


def reset_arm_pose(arm_obj):
    for pb in arm_obj.pose.bones:
        pb.location = Vector((0.0, 0.0, 0.0))
        pb.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))
        pb.scale = Vector((1.0, 1.0, 1.0))


# ==============================================================================
# AUTHORING DES 6 PLANTES PILOTES — CANDIDATES RETENUES V2 (JUICE NIV. 4)
# ==============================================================================

def build_actions_for_plant(species: str, arm_obj) -> dict:
    acts = {}

    if species == "RafflesiaToxique":
        # Pilote 1 — Bruiser lourd : respiration caïd 2.10s (64f), Head corolle vivante (pure), Limbs contrepoids bfn-38
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((1.5 * s1, 1.2 * s2, 1.8 * c1), (0.0, 0.0, -0.008 * abs(s1))),
                "Stem": ((3.2 * s1, 4.2 * math.sin(w - 0.35), 2.8 * c1), (0.0, 0.0, 0.008 * s2)),
                "Limbs": ((5.5 * math.sin(w - 0.4), -6.0 * s1, 4.5 * c1), (0.0, 0.0, 0.014 * s2)),
                "Core": ((-2.2 * s1, 3.8 * math.sin(w - 0.55), -2.0 * c1), (0.0, 0.0, 0.006 * s2)),
                "Head": ((0.0, 4.5 * math.sin(w - 0.65), 2.5 * s1), (0.0, 0.0, 0.008 * s2)),
                "Hat": ((3.8 * math.sin(w - 1.05), -5.0 * math.cos(w - 0.95), 6.0 * s1), (0.0, 0.0, 0.015 * math.sin(2 * w - 0.8))),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "RafflesiaToxique_Idle", 64, idle_w, lock_head=False)
        acts["Shoot"] = author_plant_keyframes(
            arm_obj, "RafflesiaToxique_Shoot", 21,
            [
                (1, {}),
                (4, {"Base": ((0, -4, 0), (0, 0, -0.028)), "Stem": ((0, -15, 0), (-0.022, 0, -0.020)), "Limbs": ((8, -12, 10), (-0.012, 0, -0.012)), "Core": ((0, -10, 0), (-0.008, 0, -0.010)), "Head": ((0, -8, 0), (0, 0, 0)), "Hat": ((0, 12, 0), (-0.008, 0, -0.006))}),
                (8, {"Base": ((0, 4, 0), (0.006, 0, 0.014)), "Stem": ((0, 17, 0), (0.030, 0, 0.014)), "Limbs": ((-14, -20, -14), (-0.024, 0, 0.010)), "Core": ((0, 15, 0), (0.022, 0, 0.010)), "Head": ((0, 10, 0), (0.010, 0, 0.006)), "Hat": ((0, -16, 0), (-0.012, 0, 0.028))}),
                (13, {"Base": ((0, 0, 0), (0, 0, -0.006)), "Stem": ((0, -5, 0), (-0.006, 0, 0)), "Limbs": ((5, 6, 4), (0, 0, 0)), "Core": ((0, -4, 0), (0, 0, 0)), "Head": ((0, -3, 0), (0, 0, 0)), "Hat": ((0, 9, 0), (0, 0, 0.012))}),
                (21, {}),
            ],
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "RafflesiaToxique_Special", 25,
            [
                (1, {}),
                (5, {"Base": ((0, -5, 0), (0, 0, -0.032)), "Stem": ((0, -16, 0), (-0.015, 0, -0.020)), "Limbs": ((16, -24, 14), (-0.018, 0, 0.012)), "Core": ((0, -10, 0), (0, 0, -0.01)), "Head": ((0, -10, 0), (0, 0, 0)), "Hat": ((0, 14, 0), (0, 0, -0.008))}),
                (10, {"Base": ((0, 4, 0), (0, 0, 0.018)), "Stem": ((0, 12, 0), (0.020, 0, 0.016)), "Limbs": ((-22, 26, -20), (0.032, 0, 0.024)), "Core": ((0, 12, 0), (0.014, 0, 0.010)), "Head": ((0, 12, 0), (0, 0, 0.014)), "Hat": ((0, -18, 12), (0, 0, 0.042))}),
                (16, {"Stem": ((0, -6, 0), (0, 0, 0)), "Limbs": ((10, -10, 10), (-0.012, 0, 0)), "Core": ((0, -4, 0), (0, 0, 0)), "Hat": ((0, 10, -8), (0, 0, 0.015))}),
                (25, {}),
            ],
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "RafflesiaToxique_Hit", 14,
            [
                (1, {}),
                (4, {"Base": ((0, -3, 0), (0, 0, -0.016)), "Stem": ((-8, -17, -6), (-0.024, 0, 0)), "Limbs": ((12, -12, 12), (0, 0, 0.01)), "Core": ((-6, -12, 0), (0, 0, 0)), "Head": ((6, -8, -8), (0, 0, 0)), "Hat": ((12, 16, 10), (0, 0, 0.028))}),
                (9, {"Stem": ((3, 5, 3), (0.006, 0, 0)), "Limbs": ((-4, 4, -4), (0, 0, 0)), "Hat": ((-5, -7, -4), (0, 0, 0.008))}),
                (14, {}),
            ],
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "RafflesiaToxique_JuiceBoost", 26,
            lambda w: {
                "Base": ((0.0, 2.5 * math.sin(w), 0.0), (0.0, 0.0, -0.020 * abs(math.sin(w)))),
                "Stem": ((5.0 * math.sin(w), 10.0 * math.sin(2 * w), 4.0 * math.cos(w)), (0.012 * math.sin(2 * w), 0.0, 0.022 * abs(math.sin(w)))),
                "Limbs": ((-14.0 * math.sin(2 * w), -14.0 + 12.0 * math.cos(2 * w), -16.0 * math.sin(w)), (0.0, 0.0, 0.032 * abs(math.sin(w)))),
                "Core": ((0.0, 8.0 * math.sin(2 * w - 0.3), 0.0), (0.0, 0.0, 0.012 * abs(math.sin(w)))),
                "Head": ((0.0, 9.0 * math.sin(2 * w - 0.4), 6.0 * math.cos(w)), (0.0, 0.0, 0.014 * abs(math.sin(w)))),
                "Hat": ((8.0 * math.sin(2 * w - 0.9), -12.0 * math.sin(2 * w - 0.9), 14.0 * math.sin(w)), (0.0, 0.0, 0.040 * abs(math.sin(w - 0.3)))),
            },
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "RafflesiaToxique_Death", 24,
            [
                (1, {}),
                (5, {"Base": ((0, 0, 0), (0, 0, 0.012)), "Stem": ((8, -16, 10), (0, 0, 0.02)), "Limbs": ((18, -16, 18), (0, 0, 0.025)), "Hat": ((12, 18, 20), (0, 0, 0.045))}),
                (14, {"Base": ((0, 0, 0), (0, 0, -0.04)), "Stem": ((28, 36, -24), (0.03, 0, -0.10)), "Limbs": ((22, 26, -18), (0, 0, -0.06)), "Core": ((14, 24, 14), (0, 0, -0.05)), "Head": ((12, 22, -16), (0, 0, -0.03)), "Hat": ((22, 34, 48), (0.04, 0, -0.08))}),
                (24, {"Base": ((0, 0, 0), (0, 0, -0.05)), "Stem": ((34, 46, -28), (0.04, 0, -0.14)), "Limbs": ((26, 32, -22), (0, 0, -0.08)), "Core": ((18, 30, 18), (0, 0, -0.06)), "Head": ((16, 26, -18), (0, 0, -0.04)), "Hat": ((28, 42, 62), (0.05, 0, -0.10))}),
            ],
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "RafflesiaToxique_Victory", 49,
            [
                (1, {}),
                (8, {"Base": ((0, 0, 0), (0, 0, -0.024)), "Stem": ((0, -10, 0), (0, 0, -0.016)), "Limbs": ((10, -12, 10), (0, 0, -0.01)), "Hat": ((0, 8, 0), (0, 0, -0.008))}),
                (16, {"Base": ((0, 0, 0), (0, 0, 0.022)), "Stem": ((0, -8, 6), (0, 0, 0.032)), "Limbs": ((-26, 16, -28), (0, 0, 0.062)), "Core": ((0, -12, 6), (0, 0, 0.022)), "Head": ((0, -10, 0), (0, 0, 0.015)), "Hat": ((0, -14, 14), (0, 0, 0.052))}),
                (26, {"Base": ((0, 0, 0), (0, 0, -0.012)), "Stem": ((0, 4, -8), (0, 0, 0.004)), "Limbs": ((-14, 10, 14), (0, 0, 0.025)), "Core": ((0, -4, -8), (0, 0, 0.008)), "Hat": ((0, 6, -12), (0, 0, 0.018))}),
                (36, {"Base": ((0, 0, 0), (0, 0, 0.024)), "Stem": ((0, -10, 0), (0, 0, 0.035)), "Limbs": ((-28, 18, -26), (0, 0, 0.068)), "Core": ((0, -14, 0), (0, 0, 0.024)), "Head": ((0, -12, 0), (0, 0, 0.016)), "Hat": ((0, -16, 0), (0, 0, 0.058))}),
                (49, {}),
            ],
        )

    elif species == "PimentTurbo":
        # Pilote 2 — Sprinter V8 nerveux : ralenti rapide 1.15s (35f), penché avant, drapeaux vifs, tir claqué 0.46s
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((2.2 * s1, 0.0, 2.0 * c1), (0.0, 0.0, 0.014 * abs(s1))),
                "Stem": ((4.0 * s1, 5.5 + 3.2 * s2, 3.8 * c1), (0.008, 0.0, 0.012 * s2)),
                "Limbs": ((10.5 * s2, 9.0 * s1, 9.0 * c1), (0.0, 0.0, 0.016 * s2)),
                "Core": ((-3.0 * s1, 4.5 + 3.5 * c1, 2.5 * s2), (0.0, 0.0, 0.008 * s2)),
                "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
                "Hat": ((4.5 * math.sin(w - 0.6), -4.5 * math.cos(w - 0.6), 5.0 * s2), (0.0, 0.0, 0.018 * math.sin(2 * w - 0.5))),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "PimentTurbo_Idle", 36, idle_w, lock_head=True)
        acts["Shoot"] = author_plant_keyframes(
            arm_obj, "PimentTurbo_Shoot", 15,
            [
                (1, {}),
                (3, {"Base": ((0, -4, 0), (0, 0, -0.020)), "Stem": ((0, -14, 0), (-0.018, 0, -0.014)), "Limbs": ((14, -20, 14), (-0.016, 0, 0)), "Core": ((0, -10, 0), (0, 0, 0)), "Hat": ((0, 10, 0), (0, 0, -0.008))}),
                (6, {"Base": ((0, 4, 0), (0.008, 0, 0.016)), "Stem": ((0, 18, 0), (0.032, 0, 0.014)), "Limbs": ((-18, 22, -16), (0.022, 0, 0.018)), "Core": ((0, 14, 0), (0.016, 0, 0.010)), "Hat": ((0, -14, 0), (-0.010, 0, 0.028))}),
                (10, {"Stem": ((0, -5, 0), (-0.006, 0, 0)), "Limbs": ((6, -6, 6), (0, 0, 0)), "Hat": ((0, 8, 0), (0, 0, 0.012))}),
                (15, {}),
            ],
            lock_head=True,
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "PimentTurbo_Special", 19,
            [
                (1, {}),
                (4, {"Base": ((0, 0, 0), (0, 0, -0.022)), "Stem": ((0, -12, 0), (0, 0, -0.012)), "Limbs": ((22, -16, 28), (0, 0, 0.022)), "Hat": ((0, 12, 0), (0, 0, -0.006))}),
                (8, {"Base": ((0, 0, 0), (0, 0, 0.032)), "Stem": ((8, 10, 14), (0, 0, 0.036)), "Limbs": ((-26, 24, -32), (0, 0, 0.056)), "Core": ((0, 8, 12), (0, 0, 0.020)), "Hat": ((-8, -14, -14), (0, 0, 0.048))}),
                (13, {"Base": ((0, 0, 0), (0, 0, 0.014)), "Stem": ((-8, 6, -14), (0, 0, 0.016)), "Limbs": ((24, 20, 30), (0, 0, 0.044)), "Hat": ((8, -6, 12), (0, 0, 0.030))}),
                (19, {}),
            ],
            lock_head=True,
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "PimentTurbo_Hit", 12,
            [
                (1, {}),
                (4, {"Base": ((0, 0, 0), (0, 0, -0.014)), "Stem": ((-10, -18, -8), (-0.022, 0, 0)), "Limbs": ((18, -14, 18), (0, 0, 0.016)), "Core": ((-6, -10, 0), (0, 0, 0)), "Hat": ((14, 18, 14), (0, 0, 0.034))}),
                (8, {"Stem": ((4, 6, 4), (0.006, 0, 0)), "Hat": ((-6, -8, -6), (0, 0, 0.012))}),
                (12, {}),
            ],
            lock_head=True,
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "PimentTurbo_JuiceBoost", 18,
            lambda w: {
                "Base": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.022 * abs(math.sin(w)))),
                "Stem": ((6.0 * math.sin(w), 22.0 + 4.5 * math.sin(2 * w), 5.0 * math.cos(w)), (0.028, 0.0, 0.024 * abs(math.sin(w)))),
                "Limbs": ((18.0 * math.sin(2 * w), -24.0 + 10.0 * math.cos(2 * w), 22.0 * math.cos(w)), (-0.018, 0.0, 0.020 * math.sin(2 * w))),
                "Core": ((0.0, 10.0 + 4.0 * math.sin(2 * w), 0.0), (0.012, 0.0, 0.010 * abs(math.sin(w)))),
                "Hat": ((-6.0 * math.sin(w), -16.0 + 5.0 * math.cos(2 * w), 8.0 * math.sin(2 * w)), (-0.010, 0.0, 0.032 * abs(math.sin(w - 0.3)))),
            },
            lock_head=True,
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "PimentTurbo_Death", 22,
            [
                (1, {}),
                (6, {"Base": ((0, 0, 90), (0, 0, 0.05)), "Stem": ((14, -18, 90), (0, 0, 0.05)), "Limbs": ((28, 16, 40), (0, 0, 0.04)), "Hat": ((18, 22, 60), (0, 0, 0.07))}),
                (14, {"Base": ((0, 0, 175), (0, 0, -0.02)), "Stem": ((32, 34, 175), (0.02, 0, -0.08)), "Limbs": ((20, 28, -30), (0, 0, -0.04)), "Hat": ((26, 36, 120), (0.05, 0, -0.04))}),
                (22, {"Base": ((0, 0, 180), (0, 0, -0.04)), "Stem": ((40, 44, 180), (0.03, 0, -0.12)), "Limbs": ((26, 32, -36), (0, 0, -0.06)), "Hat": ((34, 42, 135), (0.06, 0, -0.06))}),
            ],
            lock_head=True,
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "PimentTurbo_Victory", 49,
            [
                (1, {}),
                (7, {"Base": ((0, 0, 0), (0, 0, -0.026)), "Stem": ((0, -14, 0), (0, 0, -0.018)), "Limbs": ((16, -16, 16), (0, 0, 0))}),
                (16, {"Base": ((0, 0, 180), (0, 0, 0.14)), "Stem": ((0, -12, 0), (0, 0, 0.06)), "Limbs": ((-30, 22, -34), (0, 0, 0.07)), "Hat": ((0, -16, 0), (0, 0, 0.05))}),
                (25, {"Base": ((0, 0, 360), (0, 0, -0.018)), "Stem": ((0, 8, 0), (0, 0, -0.01)), "Limbs": ((24, 18, 30), (0, 0, 0.04)), "Hat": ((0, 12, 0), (0, 0, 0.015))}),
                (34, {"Base": ((0, 0, 360), (0, 0, 0.03)), "Stem": ((8, -8, 12), (0, 0, 0.03)), "Limbs": ((-28, 22, -30), (0, 0, 0.06)), "Hat": ((-8, -10, -10), (0, 0, 0.04))}),
                (41, {"Base": ((0, 0, 360), (0, 0, 0.02)), "Stem": ((-8, -8, -12), (0, 0, 0.02)), "Limbs": ((26, 22, 28), (0, 0, 0.05)), "Hat": ((8, -8, 10), (0, 0, 0.035))}),
                (49, {"Base": ((0, 0, 360), (0, 0, 0.0))}),
            ],
            lock_head=True,
        )

    elif species == "BambouSniper":
        # Pilote 3 — Tireur d'élite zen : veille calme 2.20s (66f), balayage yaw ±5.5°, recul sec Limbs + 35% Stem + Hat lag
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((0.6 * s1, 0.0, 0.8 * c1), (0.0, 0.0, 0.0)),
                "Stem": ((1.5 * s1, 1.8 * s2, 5.5 * s1), (0.0, 0.0, 0.005 * s2)),
                "Limbs": ((1.4 * c1, 2.0 * s2, 5.5 * s1), (0.006 * s2, 0.0, 0.005 * s2)),
                "Core": ((0.0, 1.2 * s2, 2.0 * s1), (0.0, 0.0, 0.0)),
                "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
                "Hat": ((1.6 * math.sin(w - 0.8), 4.5 + 1.8 * math.cos(w - 0.8), 3.0 * math.sin(w - 0.6)), (0.0, 0.0, 0.006 * s2)),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "BambouSniper_Idle", 67, idle_w, lock_head=True)
        acts["Shoot"] = author_plant_keyframes(
            arm_obj, "BambouSniper_Shoot", 19,
            [
                (1, {}),
                # Anticipation : scope lock calme et tendu
                (3, {"Stem": ((0, 3.5, 0), (0.006, 0, -0.004)), "Limbs": ((0, 3.0, 0), (0.012, 0, 0)), "Hat": ((0, -3.5, 0), (0, 0, -0.004))}),
                # Tir : recul sec sur Limbs (-18 deg, -0.048m) + report 35% sur Stem (-9 deg)
                (6, {"Base": ((0, -2, 0), (-0.004, 0, -0.006)), "Stem": ((0, -9.5, -3), (-0.016, 0, 0)), "Limbs": ((4, -18.5, -6), (-0.048, 0, 0.012)), "Core": ((0, -5, 0), (-0.006, 0, 0)), "Hat": ((0, 11.5, 3), (-0.010, 0, 0.016))}),
                # Overshoot amorti + lag du chapeau conique
                (12, {"Stem": ((0, 2.5, 1), (0.004, 0, 0)), "Limbs": ((0, 4.0, 2), (0.010, 0, 0)), "Hat": ((0, -6.5, -2), (0.005, 0, 0.008))}),
                (19, {}),
            ],
            lock_head=True,
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "BambouSniper_Special", 24,
            [
                (1, {}),
                (5, {"Base": ((0, -3, 0), (0, 0, -0.016)), "Stem": ((0, 7, -4), (0.014, 0, -0.012)), "Limbs": ((-6, 6, -4), (0.022, 0, -0.006)), "Hat": ((0, -8, 4), (0, 0, -0.006))}),
                (9, {"Base": ((0, -4, 0), (-0.010, 0, -0.010)), "Stem": ((0, -15, -8), (-0.028, 0, 0.006)), "Limbs": ((10, -26, -12), (-0.068, 0, 0.022)), "Core": ((0, -10, -5), (-0.012, 0, 0)), "Hat": ((6, 18, 8), (-0.016, 0, 0.028))}),
                (16, {"Stem": ((0, 3, 2), (0.005, 0, 0)), "Limbs": ((-4, 6, 4), (0.012, 0, 0)), "Hat": ((-3, -9, -4), (0.006, 0, 0.012))}),
                (24, {}),
            ],
            lock_head=True,
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "BambouSniper_Hit", 13,
            [
                (1, {}),
                (4, {"Stem": ((-6, -14, -5), (-0.018, 0, 0)), "Limbs": ((8, -10, 8), (-0.014, 0, 0.008)), "Core": ((-4, -8, 0), (0, 0, 0)), "Hat": ((10, 16, 8), (0, 0, 0.026))}),
                (9, {"Stem": ((2, 4, 2), (0.004, 0, 0)), "Hat": ((-4, -6, -3), (0, 0, 0.008))}),
                (13, {}),
            ],
            lock_head=True,
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "BambouSniper_JuiceBoost", 22,
            lambda w: {
                "Base": ((0.0, 0.0, 0.0), (0.0, 0.0, -0.010 * abs(math.sin(w)))),
                "Stem": ((2.0 * math.sin(w), 6.0 + 3.0 * math.sin(2 * w), 4.0 * math.cos(w)), (0.012, 0.0, 0.008 * math.sin(2 * w))),
                "Limbs": ((3.0 * math.sin(2 * w), -4.0 * math.sin(2 * w), 4.0 * math.cos(w)), (0.018 + 0.014 * math.sin(2 * w), 0.0, 0.010 * math.sin(2 * w))),
                "Core": ((0.0, 4.0, 0.0), (0.006, 0.0, 0.0)),
                "Hat": ((3.0 * math.sin(w - 0.6), -7.0 + 3.0 * math.cos(2 * w), 5.0 * math.sin(w - 0.5)), (0.0, 0.0, 0.018 * abs(math.sin(w)))),
            },
            lock_head=True,
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "BambouSniper_Death", 22,
            [
                (1, {}),
                (6, {"Stem": ((0, -14, -8), (-0.01, 0, 0.01)), "Limbs": ((8, -16, -12), (0, 0, 0.015)), "Hat": ((8, 16, 12), (0, 0, 0.035))}),
                (14, {"Base": ((0, 0, 0), (0, 0, -0.03)), "Stem": ((8, 32, 10), (0.02, 0, -0.08)), "Limbs": ((12, 28, -14), (0, 0, -0.05)), "Hat": ((14, 38, -18), (0.04, 0, -0.06))}),
                (22, {"Base": ((0, 0, 0), (0, 0, -0.04)), "Stem": ((10, 44, 12), (0.03, 0, -0.12)), "Limbs": ((16, 36, -16), (0, 0, -0.07)), "Hat": ((18, 46, -22), (0.05, 0, -0.09))}),
            ],
            lock_head=True,
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "BambouSniper_Victory", 49,
            [
                (1, {}),
                (10, {"Stem": ((0, -6, 8), (0, 0, 0.016)), "Limbs": ((-14, -22, 14), (-0.014, 0, 0.036)), "Core": ((0, -4, 6), (0, 0, 0.008)), "Hat": ((0, -8, -4), (0, 0, 0.018))}),
                (22, {"Stem": ((0, 8, 6), (0, 0, 0.012)), "Limbs": ((-18, -28, 18), (-0.016, 0, 0.044)), "Core": ((0, 6, 4), (0, 0, 0.006)), "Hat": ((4, 16, -8), (0.010, 0, 0.012))}),
                (35, {"Stem": ((0, -5, -4), (0, 0, 0.018)), "Limbs": ((-14, -20, 12), (-0.012, 0, 0.032)), "Hat": ((-4, -10, 6), (0, 0, 0.024))}),
                (49, {}),
            ],
            lock_head=True,
        )

    elif species == "DioneeCroqueuse":
        # Pilote 4 — Prédateur punk : garde de boxeur 1.40s (42f), morsure C-curve + mastication 3 actes + crête punk
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((1.8 * s1, 0.0, 2.0 * c1), (0.0, 0.0, -0.010 * abs(s1))),
                "Stem": ((4.0 * s1, 4.5 * s2, 4.5 * c1), (0.0, 0.0, 0.012 * s2)),
                "Limbs": ((7.5 * s1, 8.5 * s2, 6.5 * c1), (0.010 * s2, 0.0, 0.018 * s2)),
                "Core": ((-3.5 * s1, 5.5 * math.sin(w - 0.4), 3.0 * c1), (0.0, 0.0, 0.010 * s2)),
                "Head": ((0.0, 5.5 * math.sin(w * 2 - 0.5), 3.5 * s1), (0.0, 0.0, 0.008 * s2)),
                "Hat": ((5.5 * math.sin(w - 0.8), -6.5 * math.cos(w - 0.8), 6.0 * s1), (0.0, 0.0, 0.016 * math.sin(2 * w - 0.7))),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "DioneeCroqueuse_Idle", 43, idle_w, lock_head=False)
        # Morsure fouet (Acte I 0.52s) + 3 mâchonnements rythmiques (Acte II) + déglutition (Acte III)
        acts["Shoot"] = author_plant_keyframes(
            arm_obj, "DioneeCroqueuse_Shoot", 54,
            [
                (1, {}),
                # Anticipation C-curve tendue en arrière
                (4, {"Base": ((0, -5, 0), (0, 0, -0.026)), "Stem": ((0, -18, -4), (-0.032, 0, -0.016)), "Limbs": ((12, -16, 12), (-0.018, 0, 0)), "Core": ((0, -16, 0), (-0.014, 0, 0)), "Head": ((0, -12, 0), (0, 0, 0)), "Hat": ((0, 16, 0), (-0.012, 0, 0.008))}),
                # Acte I : Fente fouet +X morsure!
                (9, {"Base": ((0, 6, 0), (0.014, 0, 0.014)), "Stem": ((0, 24, 4), (0.048, 0, 0.014)), "Limbs": ((-18, -18, -18), (-0.024, 0, 0.016)), "Core": ((0, 24, 0), (0.032, 0, 0.012)), "Head": ((0, 14, 0), (0.016, 0, 0.008)), "Hat": ((0, -22, 0), (-0.018, 0, 0.034))}),
                # Acte II : Mâchonnement asymétrique gauche/droite (3 cycles expressifs)
                (16, {"Stem": ((8, 6, -6), (0.012, 0, -0.010)), "Core": ((10, 10, -8), (0, 0, -0.008)), "Head": ((6, 8, -6), (0, 0, 0)), "Limbs": ((10, 12, 8), (0, 0, 0.01)), "Hat": ((-10, -8, 10), (0, 0, 0.016))}),
                (23, {"Stem": ((-8, -4, 6), (0.008, 0, 0.012)), "Core": ((-10, -8, 8), (0, 0, 0.012)), "Head": ((-6, -6, 6), (0, 0, 0.008)), "Limbs": ((-10, -8, -8), (0, 0, 0.015)), "Hat": ((10, 10, -10), (0, 0, 0.022))}),
                (30, {"Stem": ((7, 6, -5), (0.010, 0, -0.008)), "Core": ((8, 8, -6), (0, 0, -0.006)), "Head": ((5, 6, -4), (0, 0, 0)), "Limbs": ((8, 8, 6), (0, 0, 0.01)), "Hat": ((-8, -6, 8), (0, 0, 0.014))}),
                (37, {"Stem": ((-6, -4, 5), (0.004, 0, 0.008)), "Core": ((-7, -6, 6), (0, 0, 0.008)), "Head": ((-4, -5, 4), (0, 0, 0.006)), "Hat": ((8, 8, -8), (0, 0, 0.018))}),
                # Acte III : Déglutition satisfaite + lag crête punk -> retour calme
                (44, {"Base": ((0, 0, 0), (0, 0, -0.018)), "Stem": ((0, -10, 0), (0, 0, -0.016)), "Core": ((0, -12, 0), (0, 0, -0.012)), "Head": ((0, -8, 0), (0, 0, -0.008)), "Hat": ((0, 14, 0), (0, 0, 0.022))}),
                (49, {"Stem": ((0, 5, 0), (0, 0, 0.008)), "Core": ((0, 6, 0), (0, 0, 0.006)), "Hat": ((0, -8, 0), (0, 0, 0.012))}),
                (54, {}),
            ],
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "DioneeCroqueuse_Special", 21,
            [
                (1, {}),
                (5, {"Base": ((0, 0, 0), (0, 0, -0.024)), "Stem": ((-10, -20, -14), (-0.024, 0, -0.014)), "Limbs": ((18, -18, 18), (0, 0, 0.018)), "Core": ((-8, -16, -12), (0, 0, 0)), "Hat": ((12, 16, 14), (0, 0, 0.016))}),
                (10, {"Base": ((0, 0, 0), (0.012, 0, 0.010)), "Stem": ((14, 26, 18), (0.044, 0, 0.006)), "Limbs": ((-22, 22, -22), (0.028, 0, 0.018)), "Core": ((12, 24, 16), (0.026, 0, 0.006)), "Head": ((8, 12, 10), (0.012, 0, 0)), "Hat": ((-16, -22, -18), (-0.014, 0, 0.036))}),
                (15, {"Stem": ((-4, -6, -6), (0, 0, 0)), "Hat": ((6, 10, 8), (0, 0, 0.014))}),
                (21, {}),
            ],
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "DioneeCroqueuse_Hit", 13,
            [
                (1, {}),
                (4, {"Stem": ((-9, -16, -8), (-0.022, 0, 0)), "Limbs": ((16, -12, 16), (0, 0, 0.014)), "Core": ((-8, -12, -6), (0, 0, 0)), "Hat": ((14, 18, 12), (0, 0, 0.032))}),
                (9, {"Stem": ((3, 5, 3), (0.005, 0, 0)), "Hat": ((-6, -8, -5), (0, 0, 0.010))}),
                (13, {}),
            ],
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "DioneeCroqueuse_JuiceBoost", 20,
            lambda w: {
                "Base": ((0.0, 0.0, 0.0), (0.0, 0.0, -0.020 * abs(math.sin(w)))),
                "Stem": ((8.0 * math.sin(w), 12.0 * math.sin(2 * w), 10.0 * math.cos(w)), (0.018 * math.sin(2 * w), 0.0, 0.022 * abs(math.sin(w)))),
                "Limbs": ((16.0 * math.sin(2 * w), 14.0 * math.cos(2 * w), 16.0 * math.sin(w)), (0.0, 0.0, 0.026 * abs(math.sin(w)))),
                "Core": ((-6.0 * math.sin(w), 14.0 * math.sin(2 * w - 0.25), 8.0 * math.cos(w)), (0.0, 0.0, 0.014 * abs(math.sin(w)))),
                "Head": ((0.0, 12.0 * math.sin(2 * w - 0.35), 6.0 * math.sin(w)), (0.0, 0.0, 0.010 * abs(math.sin(w)))),
                "Hat": ((12.0 * math.sin(2 * w - 0.8), -16.0 * math.sin(2 * w - 0.8), 14.0 * math.cos(w)), (0.0, 0.0, 0.036 * abs(math.sin(w - 0.3)))),
            },
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "DioneeCroqueuse_Death", 22,
            [
                (1, {}),
                (6, {"Stem": ((0, -24, 16), (0, 0, 0.03)), "Core": ((0, -20, 14), (0, 0, 0.02)), "Limbs": ((20, -14, 20), (0, 0, 0.03)), "Hat": ((14, 22, 24), (0, 0, 0.05))}),
                (14, {"Base": ((0, 0, 0), (0, 0, -0.04)), "Stem": ((24, 38, -28), (0.02, 0, -0.10)), "Core": ((18, 28, -20), (0, 0, -0.05)), "Limbs": ((22, 28, -18), (0, 0, -0.06)), "Hat": ((26, 36, -34), (0.04, 0, -0.07))}),
                (22, {"Base": ((0, 0, 0), (0, 0, -0.05)), "Stem": ((32, 48, -36), (0.03, 0, -0.14)), "Core": ((24, 34, -24), (0, 0, -0.07)), "Limbs": ((26, 34, -22), (0, 0, -0.08)), "Hat": ((32, 42, -44), (0.05, 0, -0.10))}),
            ],
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "DioneeCroqueuse_Victory", 49,
            [
                (1, {}),
                (8, {"Base": ((0, 0, 0), (0, 0, -0.026)), "Stem": ((0, -10, 0), (0, 0, -0.016)), "Core": ((0, -8, 0), (0, 0, 0)), "Limbs": ((14, -14, 14), (0, 0, 0))}),
                (18, {"Base": ((0, 0, 0), (0, 0, 0.026)), "Stem": ((0, -18, 8), (0, 0, 0.038)), "Core": ((0, -24, 6), (0, 0, 0.028)), "Head": ((0, -14, 0), (0, 0, 0.016)), "Limbs": ((-26, 18, -28), (0, 0, 0.064)), "Hat": ((0, 22, 10), (0, 0, 0.052))}),
                (28, {"Stem": ((6, 10, -8), (0, 0, 0.006)), "Core": ((6, 12, -6), (0, 0, 0.004)), "Limbs": ((14, 12, 16), (0, 0, 0.022)), "Hat": ((-8, -10, -8), (0, 0, 0.018))}),
                (38, {"Base": ((0, 0, 0), (0, 0, 0.028)), "Stem": ((0, -20, -6), (0, 0, 0.042)), "Core": ((0, -26, -6), (0, 0, 0.030)), "Head": ((0, -16, 0), (0, 0, 0.018)), "Limbs": ((-28, 20, -30), (0, 0, 0.068)), "Hat": ((0, 24, -10), (0, 0, 0.058))}),
                (49, {}),
            ],
        )

    elif species == "MaisPopcorn":
        # Pilote 5 — Showbiz Cinéma : groove 1.50s (45f), Head STRICTEMENT VERROUILLÉ (0° lunettes 3D!), Akimbo ShootL & ShootR
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((1.6 * s1, 0.0, 2.2 * c1), (0.0, 0.0, 0.014 * abs(s1))),
                "Stem": ((4.5 * s1, 3.0 * s2, 5.0 * c1), (0.0, 0.0, 0.014 * s2)),
                "Limbs": ((8.0 * s1, 6.5 * s2, 8.5 * c1), (0.0, 0.0, 0.018 * s2)),
                "Core": ((-2.5 * s1, 2.5 * c1, 3.5 * s1), (0.0, 0.0, 0.006 * s2)),
                "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),  # VERROUILLÉ STRICT!
                "Hat": ((4.0 * math.sin(w - 0.7), -5.0 * math.cos(w - 0.7), 7.5 * s1), (0.0, 0.0, 0.024 * abs(math.sin(w - 0.3)))),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "MaisPopcorn_Idle", 46, idle_w, lock_head=True)
        # Alternance Akimbo ShootL (Muzzle_L) et ShootR (Muzzle_R)
        acts["ShootL"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_ShootL", 15,
            [
                (1, {}),
                (3, {"Base": ((0, 0, 0), (0, 0, -0.016)), "Stem": ((0, -6, -6), (0, 0, -0.008)), "Limbs": ((6, -8, -10), (0, 0, 0)), "Hat": ((0, 6, 4), (0, 0, -0.005))}),
                (6, {"Base": ((0, 0, 0), (0, 0, 0.012)), "Stem": ((4, 8, -11), (0.014, 0.010, 0.010)), "Limbs": ((12, -16, -20), (-0.020, 0.018, 0.010)), "Core": ((0, 5, -7), (0, 0, 0.006)), "Hat": ((-6, -8, 10), (0, 0, 0.032))}),
                (10, {"Stem": ((0, -3, 3), (0, 0, 0)), "Limbs": ((-4, 4, 6), (0, 0, 0)), "Hat": ((4, 6, -5), (0, 0, 0.014))}),
                (15, {}),
            ],
            lock_head=True,
        )
        acts["ShootR"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_ShootR", 15,
            [
                (1, {}),
                (3, {"Base": ((0, 0, 0), (0, 0, -0.016)), "Stem": ((0, -6, 6), (0, 0, -0.008)), "Limbs": ((-6, -8, 10), (0, 0, 0)), "Hat": ((0, 6, -4), (0, 0, -0.005))}),
                (6, {"Base": ((0, 0, 0), (0, 0, 0.012)), "Stem": ((-4, 8, 11), (0.014, -0.010, 0.010)), "Limbs": ((-12, -16, 20), (-0.020, -0.018, 0.010)), "Core": ((0, 5, 7), (0, 0, 0.006)), "Hat": ((6, -8, -10), (0, 0, 0.032))}),
                (10, {"Stem": ((0, -3, -3), (0, 0, 0)), "Limbs": ((4, 4, -6), (0, 0, 0)), "Hat": ((-4, 6, 5), (0, 0, 0.014))}),
                (15, {}),
            ],
            lock_head=True,
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_Special", 20,
            [
                (1, {}),
                (4, {"Base": ((0, 0, 0), (0, 0, -0.026)), "Stem": ((0, -12, 0), (0, 0, -0.016)), "Limbs": ((16, -16, 16), (0, 0, -0.008)), "Hat": ((0, 10, 0), (0, 0, -0.010))}),
                (9, {"Base": ((0, 0, 0), (0, 0, 0.026)), "Stem": ((0, 14, 0), (0.020, 0, 0.026)), "Limbs": ((-16, 22, -18), (0.026, 0, 0.034)), "Core": ((0, 10, 0), (0.012, 0, 0.020)), "Hat": ((0, -14, 18), (0, 0, 0.072))}),
                (14, {"Stem": ((0, -4, 0), (0, 0, 0)), "Limbs": ((6, -6, 6), (0, 0, 0)), "Hat": ((0, 8, -10), (0, 0, 0.026))}),
                (20, {}),
            ],
            lock_head=True,
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0, 0, 0), (0, 0, -0.018)), "Stem": ((-8, -16, -6), (-0.018, 0, 0)), "Limbs": ((14, -14, 14), (0, 0, 0.012)), "Core": ((10, -8, 0), (0, 0, 0)), "Hat": ((12, 16, 10), (0, 0, 0.044))}),
                (9, {"Stem": ((3, 5, 3), (0.004, 0, 0)), "Core": ((-4, 4, 0), (0, 0, 0)), "Hat": ((-5, -6, -5), (0, 0, 0.014))}),
                (13, {}),
            ],
            lock_head=True,
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "MaisPopcorn_JuiceBoost", 18,
            lambda w: {
                "Base": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.028 * abs(math.sin(w)))),
                "Stem": ((8.0 * math.sin(w), 6.0 * math.sin(2 * w), 10.0 * math.cos(w)), (0.0, 0.0, 0.024 * abs(math.sin(w)))),
                "Limbs": ((16.0 * math.sin(2 * w), 14.0 * math.cos(2 * w), 18.0 * math.sin(w)), (0.0, 0.0, 0.032 * abs(math.sin(w)))),
                "Core": ((-5.0 * math.sin(w), 6.0 * math.sin(2 * w), 8.0 * math.cos(w)), (0.0, 0.0, 0.012 * abs(math.sin(w)))),
                "Hat": ((10.0 * math.sin(2 * w - 0.6), -12.0 * math.cos(2 * w - 0.6), 16.0 * math.sin(w)), (0.0, 0.0, 0.062 * abs(math.sin(w - 0.25)))),
            },
            lock_head=True,
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_Death", 22,
            [
                (1, {}),
                (6, {"Base": ((0, 0, 0), (0, 0, 0.04)), "Stem": ((10, -16, 20), (0, 0, 0.03)), "Limbs": ((24, -18, 24), (0, 0, 0.04)), "Hat": ((14, 18, 32), (0, 0, 0.095))}),
                (14, {"Base": ((0, 0, 0), (0, 0, -0.04)), "Stem": ((26, 36, -34), (0.02, 0, -0.10)), "Limbs": ((20, 28, -24), (0, 0, -0.06)), "Hat": ((28, 34, -44), (0.05, 0, -0.06))}),
                (22, {"Base": ((0, 0, 0), (0, 0, -0.05)), "Stem": ((34, 46, -42), (0.03, 0, -0.14)), "Limbs": ((26, 34, -30), (0, 0, -0.08)), "Hat": ((34, 42, -56), (0.06, 0, -0.09))}),
            ],
            lock_head=True,
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "MaisPopcorn_Victory", 49,
            [
                (1, {}),
                (8, {"Base": ((0, 0, 0), (0, 0, -0.022)), "Stem": ((0, -8, 0), (0, 0, -0.012)), "Limbs": ((10, -10, 10), (0, 0, 0))}),
                (18, {"Base": ((0, 0, 0), (0, 0, 0.024)), "Stem": ((10, -8, 14), (0, 0, 0.028)), "Limbs": ((-22, 18, -24), (0, 0, 0.048)), "Core": ((-6, -6, 14), (0, 0, 0.018)), "Hat": ((6, -10, -14), (0, 0, 0.052))}),
                (30, {"Base": ((0, 0, 0), (0, 0, 0.024)), "Stem": ((-10, -8, -14), (0, 0, 0.028)), "Limbs": ((22, 18, 24), (0, 0, 0.048)), "Core": ((6, -6, -14), (0, 0, 0.018)), "Hat": ((-6, -10, 14), (0, 0, 0.052))}),
                (40, {"Base": ((0, 0, 0), (0, 0, 0.030)), "Stem": ((8, -10, 10), (0, 0, 0.034)), "Limbs": ((-20, 22, -20), (0, 0, 0.058)), "Core": ((0, -8, 12), (0, 0, 0.022)), "Hat": ((0, -14, 18), (0, 0, 0.068))}),
                (49, {}),
            ],
            lock_head=True,
        )

    elif species == "LotusCristal":
        # Pilote 6 — Support élégant : courbe en S lente 2.40s (72f), halo Hat ±14° miroitement flat shading, ouverture radiale
        def idle_w(w):
            s1, c1 = math.sin(w), math.cos(w)
            s2 = math.sin(2.0 * w)
            return {
                "Base": ((0.8 * s1, 0.0, 1.0 * c1), (0.0, 0.0, 0.006 * s2)),
                "Stem": ((3.4 * s1, 3.8 * math.sin(w - 0.35), 3.2 * c1), (0.0, 0.0, 0.014 * s2)),
                "Limbs": ((6.0 * math.sin(w - 0.45), 7.5 * math.cos(w - 0.3), 4.5 * s1), (0.0, 0.0, 0.024 * math.sin(w - 0.2))),
                "Core": ((-2.4 * s1, -2.5 * math.sin(w - 0.6), 2.5 * c1), (0.0, 0.0, 0.010 * s2)),
                "Head": ((0.0, 3.2 * math.sin(w - 0.7), 3.0 * s1), (0.0, 0.0, 0.010 * s2)),
                "Hat": ((3.0 * math.sin(w - 1.0), 3.0 * math.cos(w - 1.0), 14.0 * s1), (0.0, 0.0, 0.036 + 0.020 * math.sin(w - 0.5))),
            }

        acts["Idle"] = author_periodic_plant_clip(arm_obj, "LotusCristal_Idle", 73, idle_w, lock_head=False)
        acts["Shoot"] = author_plant_keyframes(
            arm_obj, "LotusCristal_Shoot", 23,
            [
                (1, {}),
                (5, {"Base": ((0, 0, 0), (0, 0, -0.014)), "Stem": ((0, -10, 0), (-0.010, 0, -0.012)), "Limbs": ((16, -14, 12), (0, 0, 0.014)), "Core": ((0, -6, 0), (0, 0, 0)), "Head": ((0, -6, 0), (0, 0, 0)), "Hat": ((0, 6, -10), (0, 0, 0.020))}),
                (11, {"Base": ((0, 0, 0), (0, 0, 0.016)), "Stem": ((0, 12, 0), (0.018, 0, 0.026)), "Limbs": ((-18, 20, -14), (0.024, 0, 0.036)), "Core": ((0, 10, 0), (0.010, 0, 0.016)), "Head": ((0, 8, 0), (0, 0, 0.012)), "Hat": ((0, -10, 16), (0, 0, 0.056))}),
                (17, {"Stem": ((0, -3, 0), (0, 0, 0.008)), "Limbs": ((6, -4, 6), (0, 0, 0.014)), "Hat": ((0, 5, -6), (0, 0, 0.034))}),
                (23, {}),
            ],
        )
        acts["Special"] = author_plant_keyframes(
            arm_obj, "LotusCristal_Special", 26,
            [
                (1, {}),
                (6, {"Base": ((0, 0, 0), (0, 0, -0.014)), "Stem": ((0, -8, 0), (0, 0, -0.010)), "Limbs": ((20, -12, 18), (0, 0, 0.010)), "Hat": ((0, 6, -16), (0, 0, 0.022))}),
                (13, {"Base": ((0, 0, 0), (0, 0, 0.024)), "Stem": ((0, 6, 0), (0, 0, 0.048)), "Limbs": ((-22, 16, -24), (0, 0, 0.062)), "Core": ((0, -6, 0), (0, 0, 0.030)), "Head": ((0, -6, 0), (0, 0, 0.024)), "Hat": ((0, -6, 26), (0, 0, 0.088))}),
                (20, {"Stem": ((0, -3, 0), (0, 0, 0.020)), "Limbs": ((-8, 6, -8), (0, 0, 0.028)), "Hat": ((0, 4, 10), (0, 0, 0.048))}),
                (26, {}),
            ],
        )
        acts["Hit"] = author_plant_keyframes(
            arm_obj, "LotusCristal_Hit", 14,
            [
                (1, {}),
                (4, {"Stem": ((-6, -13, -6), (-0.016, 0, 0)), "Limbs": ((10, -10, 10), (0, 0, 0.014)), "Core": ((-4, -6, 0), (0, 0, 0)), "Hat": ((8, 12, 10), (0, 0, 0.034))}),
                (9, {"Stem": ((3, 5, 3), (0.004, 0, 0)), "Limbs": ((-4, 4, -4), (0, 0, 0.008)), "Hat": ((-4, -6, -6), (0, 0, 0.018))}),
                (14, {}),
            ],
        )
        acts["JuiceBoost"] = author_periodic_plant_clip(
            arm_obj, "LotusCristal_JuiceBoost", 28,
            lambda w: {
                "Base": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.012 * math.sin(w))),
                "Stem": ((5.0 * math.sin(w), 5.0 * math.cos(w), 6.0 * math.sin(w)), (0.0, 0.0, 0.044 + 0.022 * math.sin(2 * w))),
                "Limbs": ((-16.0 + 10.0 * math.sin(2 * w), 14.0 * math.cos(w), -16.0 + 10.0 * math.cos(2 * w)), (0.0, 0.0, 0.056 + 0.024 * math.sin(w))),
                "Core": ((0.0, -4.0 + 4.0 * math.sin(2 * w), 5.0 * math.cos(w)), (0.0, 0.0, 0.024 + 0.012 * math.sin(2 * w))),
                "Head": ((0.0, 5.0 * math.sin(w), 6.0 * math.cos(w)), (0.0, 0.0, 0.020)),
                "Hat": ((5.0 * math.sin(w - 0.6), 5.0 * math.cos(w - 0.6), 26.0 * math.sin(w)), (0.0, 0.0, 0.088 + 0.028 * math.sin(2 * w - 0.5))),
            },
        )
        acts["Death"] = author_plant_keyframes(
            arm_obj, "LotusCristal_Death", 24,
            [
                (1, {}),
                (7, {"Stem": ((0, -8, 12), (0, 0, 0.028)), "Limbs": ((20, -14, 18), (0, 0, 0.02)), "Hat": ((8, 10, 22), (0, 0, 0.052))}),
                (15, {"Base": ((0, 0, 0), (0, 0, -0.02)), "Stem": ((12, 24, -18), (0.01, 0, -0.08)), "Limbs": ((26, 18, 22), (0, 0, -0.06)), "Core": ((8, 18, -12), (0, 0, -0.05)), "Hat": ((14, 24, -26), (0.02, 0, -0.08))}),
                (24, {"Base": ((0, 0, 0), (0, 0, -0.03)), "Stem": ((16, 32, -24), (0.02, 0, -0.12)), "Limbs": ((32, 24, 28), (0, 0, -0.09)), "Core": ((12, 22, -16), (0, 0, -0.07)), "Hat": ((18, 30, -34), (0.03, 0, -0.12))}),
            ],
        )
        acts["Victory"] = author_plant_keyframes(
            arm_obj, "LotusCristal_Victory", 49,
            [
                (1, {}),
                (12, {"Base": ((0, 0, 0), (0, 0, 0.018)), "Stem": ((0, -8, 8), (0, 0, 0.044)), "Limbs": ((-20, 14, -22), (0, 0, 0.056)), "Core": ((0, -6, 6), (0, 0, 0.026)), "Hat": ((0, -6, 22), (0, 0, 0.082))}),
                (26, {"Base": ((0, 0, 0), (0, 0, 0.008)), "Stem": ((0, 18, 0), (0.018, 0, 0.012)), "Limbs": ((-24, 16, -24), (0, 0, 0.034)), "Core": ((0, 12, 0), (0, 0, 0.008)), "Head": ((0, 10, 0), (0, 0, 0)), "Hat": ((0, 12, -18), (0, 0, 0.056))}),
                (38, {"Base": ((0, 0, 0), (0, 0, 0.022)), "Stem": ((0, -6, -8), (0, 0, 0.046)), "Limbs": ((-18, 16, -18), (0, 0, 0.058)), "Core": ((0, -6, -6), (0, 0, 0.024)), "Hat": ((0, -8, 24), (0, 0, 0.086))}),
                (49, {}),
            ],
        )

    return acts


# ==============================================================================
# BAKE ROBLOX LUAU (`PlantAnimationClips_V2.luau`)
# ==============================================================================

def blender_to_roblox_vec(v: Vector) -> list:
    return [round(v.x * SCALE_TO_STUDS, 5), round(v.z * SCALE_TO_STUDS, 5), round(-v.y * SCALE_TO_STUDS, 5)]


def blender_to_roblox_quat(q: Quaternion) -> list:
    return [round(q.x, 6), round(q.z, 6), round(-q.y, 6), round(q.w, 6)]


def round4(x: float) -> float:
    v = round(x, 4)
    return 0.0 if v == -0.0 else v


def bake_plant_actions_to_dict(arm_obj, actions_map: dict):
    arm_obj.animation_data.action = None
    reset_arm_pose(arm_obj)
    bpy.context.view_layer.update()
    baked_clips = {}
    loop_errors = {}

    for clip_name, (act, slot, f_start, f_end, is_loop) in actions_map.items():
        arm_obj.animation_data.action = act
        if hasattr(arm_obj.animation_data, "action_slot") and slot is not None:
            arm_obj.animation_data.action_slot = slot

        frames_data = []
        prev_q_rbx = {}
        for f in range(f_start, f_end + 1):
            bpy.context.scene.frame_set(f)
            bpy.context.view_layer.update()
            bones_pose = {}
            for bname in ORGAN_ORDER:
                pb = arm_obj.pose.bones[bname]
                pname = BONE_PARENTS[bname]
                m_pose = pb.matrix
                m_rest = pb.bone.matrix_local
                if pname:
                    mp_pose = arm_obj.pose.bones[pname].matrix
                    mp_rest = arm_obj.pose.bones[pname].bone.matrix_local
                    rel_pose = mp_pose.inverted() @ m_pose
                    rel_rest = mp_rest.inverted() @ m_rest
                    r_parent = mp_rest.to_3x3()
                    delta_rot_mat = r_parent @ (rel_pose.to_3x3() @ rel_rest.to_3x3().inverted()) @ r_parent.inverted()
                    delta_pos_world = r_parent @ (rel_pose.translation - rel_rest.translation)
                else:
                    delta_rot_mat = m_pose.to_3x3() @ m_rest.to_3x3().inverted()
                    delta_pos_world = m_pose.translation - m_rest.translation

                dq = delta_rot_mat.to_quaternion().normalized()
                q_arr = blender_to_roblox_quat(dq)
                q_rbx = Quaternion((q_arr[3], q_arr[0], q_arr[1], q_arr[2]))
                if bname in prev_q_rbx and q_rbx.dot(prev_q_rbx[bname]) < 0.0:
                    q_arr = [-q_arr[0], -q_arr[1], -q_arr[2], -q_arr[3]]
                    q_rbx = -q_rbx
                prev_q_rbx[bname] = q_rbx.copy()
                bones_pose[bname] = {
                    "p": blender_to_roblox_vec(delta_pos_world),
                    "q": q_arr,
                }
            frames_data.append({"t": round((f - f_start) / float(FPS), 5), "bones": bones_pose})

        if is_loop and len(frames_data) >= 4:
            max_deg = 0.0
            f0 = frames_data[0]["bones"]
            flast = frames_data[-1]["bones"]
            for bname in ORGAN_ORDER:
                q0 = Quaternion((f0[bname]["q"][3], f0[bname]["q"][0], f0[bname]["q"][1], f0[bname]["q"][2]))
                ql = Quaternion((flast[bname]["q"][3], flast[bname]["q"][0], flast[bname]["q"][1], flast[bname]["q"][2]))
                max_deg = max(max_deg, math.degrees(q0.rotation_difference(ql).angle))
            loop_errors[clip_name] = round(max_deg, 4)

        baked_clips[clip_name] = {
            "fps": FPS,
            "loop": is_loop,
            "duration": round((f_end - f_start) / float(FPS), 5),
            "frames": frames_data,
        }
    return baked_clips, loop_errors


def write_plant_clips_v2_luau(all_baked: dict, all_loop_errors: dict):
    lines = [
        "--!strict",
        "--[[",
        "\t================================================================================",
        "\tPlantAnimationClips_V2.luau — Clips 30 FPS Bakés depuis Blender 5.3.1 (ISOLÉ)",
        "\t================================================================================",
        "\tPROTOTYPE ISOLÉ — NE MODIFIE PAS `src/shared/PlantAnimationClips.luau`.",
        "\tGénéré par `docs/preparation_animations_belles/blender_bake_v2/bake_and_render_v2.py`",
        "\tsur les copies de rigs `copies_ref/rigs/` (6 plantes pilotes V2, Juice Niv. 4).",
        "\tFormat strictement compatible avec `PlantAnimationController.luau` :",
        "\t  [slotIdx] = { px, py, pz, qx, qy, qz, qw } (studs & quaternions Roblox).",
        "\t================================================================================",
        "]]",
        "",
        "local PlantAnimationClipsV2 = {}",
        "",
        'PlantAnimationClipsV2.ORGAN_ORDER = { "Base", "Stem", "Limbs", "Core", "Head", "Hat" }',
        "",
        "-- Verrouillage strict de Head sur Core (lunettes 3D MaisPopcorn = non négociable).",
        "-- RafflesiaToxique, DioneeCroqueuse et LotusCristal déverrouillent Head en plante pure.",
        "PlantAnimationClipsV2.LOCKED_HEAD_SPECIES = {",
        "\tPimentTurbo = true,",
        "\tBambouSniper = true,",
        "\tMaisPopcorn = true,",
        "}",
        "",
        "-- stylua: ignore start",
        "PlantAnimationClipsV2.CLIPS = {",
    ]
    for _, sp, _ in PILOT_PLANTS:
        lines.append(f"\t{sp} = {{")
        for clip_name, cdata in all_baked[sp].items():
            loop_str = "true" if cdata["loop"] else "false"
            lines.append(
                f"\t\t{clip_name} = {{ fps = {cdata['fps']}, loop = {loop_str}, duration = {cdata['duration']}, frames = {{"
            )
            for fr in cdata["frames"]:
                b_entries = []
                for idx_b, bname in enumerate(ORGAN_ORDER, start=1):
                    bp = fr["bones"][bname]
                    p = [round4(v) for v in bp["p"]]
                    q = [round4(v) for v in bp["q"]]
                    is_zero_p = abs(p[0]) < 2e-4 and abs(p[1]) < 2e-4 and abs(p[2]) < 2e-4
                    is_id_q = abs(q[0]) < 2e-4 and abs(q[1]) < 2e-4 and abs(q[2]) < 2e-4 and abs(abs(q[3]) - 1.0) < 2e-4
                    if not (is_zero_p and is_id_q):
                        b_entries.append(f"[{idx_b}]={{{p[0]},{p[1]},{p[2]},{q[0]},{q[1]},{q[2]},{q[3]}}}")
                lines.append("\t\t\t{" + ",".join(b_entries) + "},")
            lines.append("\t\t} },")
        lines.append("\t},")
    lines.append("}")
    lines.append("-- stylua: ignore end")
    lines.append("")
    lines.append("return PlantAnimationClipsV2")
    lines.append("")

    os.makedirs(os.path.dirname(OUT_LUA), exist_ok=True)
    with open(OUT_LUA, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))

    meta_path = os.path.join(BAKE_DIR, "bake_summary.json")
    with open(meta_path, "w", encoding="utf-8") as mf:
        json.dump(
            {
                "fps": FPS,
                "species": {
                    sp: {
                        "clips": {k: {"frames": len(v["frames"]), "duration": v["duration"], "loop": v["loop"]} for k, v in all_baked[sp].items()},
                        "loop_seam_deg": all_loop_errors[sp],
                    }
                    for _, sp, _ in PILOT_PLANTS
                },
            },
            mf,
            indent=2,
        )
    print(f"EXPORTED_LUA={OUT_LUA}")


# ==============================================================================
# NLA SEQUENCER & RENDU VIDÉO INDIVIDUEL PLANTE
# ==============================================================================

def build_plant_reel_timeline(arm_obj, actions_map: dict, species: str):
    """Assemble toutes les Actions bakées sur la piste NLA avec transitions douces + retourne les labels par frame."""
    ad = arm_obj.animation_data
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    trk = ad.nla_tracks.new()
    trk.name = "V2_Reel"

    seq = []
    # 1. Idle (1 boucle)
    seq.append(("Idle", "1/7  IDLE", 1))
    # 2. Attaque (2 tirs ou ShootL+ShootR pour MaisPopcorn)
    if species == "MaisPopcorn":
        seq.append(("ShootL", "2/7  ATTAQUE AKIMBO L", 1))
        seq.append(("ShootR", "2/7  ATTAQUE AKIMBO R", 1))
    else:
        lbl = "2/7  MORSURE + CHEW (3 ACTES)" if species == "DioneeCroqueuse" else "2/7  ATTAQUE"
        seq.append(("Shoot", lbl, 1))
    # 3. Spéciale
    seq.append(("Special", "3/7  SPECIALE", 1))
    # 4. Coup de Jus (2 boucles rapides)
    seq.append(("JuiceBoost", "4/7  COUP DE JUS (4s)", 2))
    # 5. Dégâts
    seq.append(("Hit", "5/7  DEGATS (HIT)", 1))
    # 6. Mort
    seq.append(("Death", "6/7  MORT (PDEATH)", 1))
    # 7. Victoire
    seq.append(("Victory", "7/7  VICTOIRE", 1))

    cursor = 1
    segments = []
    for clip_key, label, repeat_count in seq:
        act, slot, f_s, f_e, _ = actions_map[clip_key]
        clip_len = f_e - f_s + 1
        st = trk.strips.new(f"{clip_key}_{cursor}", cursor, act)
        if hasattr(st, "action_slot") and slot is not None:
            st.action_slot = slot
        st.repeat = repeat_count
        st.frame_end = cursor + clip_len * repeat_count - 1
        st.blend_in = 3 if cursor > 1 else 0
        st.blend_out = 3
        st.extrapolation = "NOTHING"
        segments.append((cursor, int(st.frame_end), label))
        cursor = int(st.frame_end) + 2

    return 1, cursor - 2, segments


def install_hud_state_updater(o_state, segments):
    bpy.app.handlers.frame_change_pre.clear()

    def _on_frame(scene):
        f = scene.frame_current
        chosen = segments[-1][2]
        for s0, s1, lbl in segments:
            if s0 <= f <= s1:
                chosen = lbl
                break
        o_state.data.body = chosen

    bpy.app.handlers.frame_change_pre.append(_on_frame)
    _on_frame(bpy.context.scene)


def mode_bake_plants():
    os.makedirs(BLENDS_DIR, exist_ok=True)
    all_baked = {}
    all_loop_errors = {}
    for idx_str, sp, label in PILOT_PLANTS:
        scene = reset_studio_scene()
        arm = load_plant_rig_from_copy(sp, scene)
        acts = build_actions_for_plant(sp, arm)
        baked, loop_err = bake_plant_actions_to_dict(arm, acts)
        all_baked[sp] = baked
        all_loop_errors[sp] = loop_err

        # Place la timeline NLA complète dans le .blend pour inspection facile par Victoria
        f_start, f_end, _ = build_plant_reel_timeline(arm, acts, sp)
        scene.frame_start = f_start
        scene.frame_end = f_end
        cam_dist = 2.85 if sp == "RafflesiaToxique" else 2.68
        frame_camera(scene, (0.04, 0.0, 0.56), Vector((0.76, -0.62, 0.25)), cam_dist)

        out_blend = os.path.join(BLENDS_DIR, f"{sp}_baked_v2.blend")
        bpy.ops.wm.save_as_mainfile(filepath=out_blend)
        print(f"BAKED_PLANT={sp} clips={list(baked.keys())} loop_seam_deg={loop_err} blend={out_blend}")

    write_plant_clips_v2_luau(all_baked, all_loop_errors)


def mode_render_plant(species: str):
    idx_str, label = PLANT_META[species]
    scene = reset_studio_scene(w=768, h=512)
    arm = load_plant_rig_from_copy(species, scene)
    acts = build_actions_for_plant(species, arm)
    f_start, f_end, segments = build_plant_reel_timeline(arm, acts, species)

    cam_dist = 2.95 if species == "RafflesiaToxique" else 2.72
    cam_target = (0.04, 0.0, 0.56) if species != "LotusCristal" else (0.02, 0.0, 0.60)
    frame_camera(scene, cam_target, Vector((0.76, -0.62, 0.25)), cam_dist)
    o_state = attach_camera_hud_banner(scene, label)
    install_hud_state_updater(o_state, segments)

    out_mp4 = os.path.join(VIDEO_DIR, f"{idx_str}_{species}.mp4")
    configure_mp4_output(scene, out_mp4, f_start, f_end)
    bpy.ops.render.render(animation=True)
    print(f"RENDERED_MP4={out_mp4} frames={f_end - f_start + 1}")


# ==============================================================================
# ZOMBIE BASIQUE (17 OS CONTINU) — BAKE + .BLEND + MP4
# ==============================================================================

def _smoothstep(a: float, b: float, x: float) -> float:
    if abs(b - a) < 1e-6:
        return 1.0 if x >= b else 0.0
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


def _piecewise(t: float, keys) -> float:
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(len(keys) - 1):
        t0, v0 = keys[i]
        t1, v1 = keys[i + 1]
        if t <= t1:
            u = _smoothstep(t0, t1, t)
            return v0 + (v1 - v0) * u
    return keys[-1][1]


def eval_zombie_v2_pose(clip: str, u: float) -> dict:
    """Évalue la pose Model-Space exacte (pitch, yaw, roll en degrés ; fwd, up, right en m) pour ZombieBasique V2."""
    tau = 2.0 * math.pi * u
    s1, c1 = math.sin(tau), math.cos(tau)
    s2, c2 = math.sin(2.0 * tau), math.cos(2.0 * tau)
    p = {}

    if clip == "Idle":
        # Déséquilibre cassé GW1/GW2 : genoux toujours fléchis (Shin <= 0), bras L > bras R, tête penchée
        p["Pelvis"] = (-5.0 + 1.8 * s1, 4.0 + 2.5 * s1, 4.0 + 2.5 * c1, 0.0, 0.010 * s2, 0.008 * c1)
        p["Spine"] = (-7.0 + 2.2 * s1, 4.0 + 2.5 * s1, 3.0 + 2.0 * c1, 0.0, 0.0, 0.0)
        p["Chest"] = (-5.0 - 2.2 * c1, -5.0 - 3.0 * s1, 3.0 + 1.5 * s1, 0.0, 0.0, 0.0)
        p["Neck"] = (6.0 + 2.2 * s1, 0.0, -3.0 - 2.0 * c1, 0.0, 0.0, 0.0)
        p["Head"] = (8.0 + 4.0 * c1, 8.0 + 6.0 * s1, 9.0 + 5.0 * c1, 0.0, 0.0, 0.0)
        p["Hat"] = (4.0 + 2.5 * s1, 0.0, 6.0 + 3.5 * s1, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (34.0 + 8.0 * s1, -6.0, 10.0 + 4.0 * c1, 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (26.0 + 6.0 * c1, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (16.0 - 8.0 * s1, 6.0, -12.0 - 4.0 * c1, 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (18.0 - 6.0 * c1, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.L"] = (8.0 + 2.5 * c1, 0.0, 3.0, 0.0, 0.0, 0.0)
        p["Shin.L"] = (-14.0 - 2.5 * c1, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Foot.L"] = (6.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (-6.0 - 2.5 * c1, 0.0, -3.0, 0.0, 0.0, 0.0)
        p["Shin.R"] = (-10.0 + 2.5 * c1, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Foot.R"] = (6.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip == "Walk":
        # Walk_V2 : boiterie asymétrique 56/44 %, bras tendus L68°/R48°, genoux toujours <= 0°
        # Phase déformée 56/44 %
        u_asym = (u / 0.56) * 0.5 if u < 0.56 else 0.5 + ((u - 0.56) / 0.44) * 0.5
        ta = 2.0 * math.pi * u_asym
        sa, ca = math.sin(ta), math.cos(ta)
        sa2, ca2 = math.sin(2.0 * ta), math.cos(2.0 * ta)
        bob = 0.026 * abs(sa) - 0.012
        p["Pelvis"] = (-8.0 - 3.0 * ca2, 9.0 * sa, 7.0 * ca + 1.5, 0.0, bob, 0.020 * ca)
        p["Spine"] = (-8.5 - 2.5 * ca2, -5.5 * sa, -4.0 * ca, 0.0, 0.0, 0.0)
        p["Chest"] = (-6.5 + 2.5 * sa2, -10.5 * sa, -3.5 * ca, 0.0, 0.0, 0.0)
        p["Neck"] = (7.5 + 3.5 * ca2, 4.5 * sa, 4.0 * ca, 0.0, 0.0, 0.0)
        p["Head"] = (9.0 + 4.5 * sa2, 7.5 * ca, 9.5 * sa, 0.0, 0.0, 0.0)
        p["Hat"] = (5.0 * ca2, 0.0, 7.0 * ca, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (68.0 - 16.0 * sa, -6.0, 10.0 + 5.0 * ca, 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (24.0 + 9.0 * ca, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (48.0 + 16.0 * sa, 6.0, -10.0 - 5.0 * ca, 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (16.0 - 9.0 * ca, 0.0, 0.0, 0.0, 0.0, 0.0)
        th_l = 35.0 * sa + 5.0
        sh_l = -max(0.0, 42.0 * math.sin(ta - 0.85)) - 6.0
        th_r = -30.0 * sa + 3.0
        sh_r = -max(0.0, 28.0 * math.sin(ta + math.pi - 0.85)) - 6.0
        p["Thigh.L"] = (th_l, 0.0, 3.0, 0.0, 0.0, 0.0)
        p["Shin.L"] = (min(0.0, sh_l), 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Foot.L"] = (-14.0 * ca + 5.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (th_r, 0.0, -3.0, 0.0, 0.0, 0.0)
        p["Shin.R"] = (min(0.0, sh_r), 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Foot.R"] = (14.0 * ca + 5.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip == "Bite":
        # Anticipation tenaille (0..0.28) -> plongeon +0.075m & morsure secouée (0.28..0.68) -> retour
        fwd = _piecewise(u, [(0.0, 0.0), (0.24, -0.045), (0.46, 0.075), (0.68, 0.055), (1.0, 0.0)])
        up = _piecewise(u, [(0.0, 0.0), (0.24, -0.025), (0.46, -0.020), (1.0, 0.0)])
        torso = _piecewise(u, [(0.0, -5.0), (0.24, 12.0), (0.46, -24.0), (0.66, -18.0), (1.0, -5.0)])
        head_shake = 12.0 * math.sin((u - 0.44) * 28.0) if 0.42 <= u <= 0.72 else 0.0
        arm_p = _piecewise(u, [(0.0, 34.0), (0.24, 118.0), (0.46, 82.0), (0.68, 92.0), (1.0, 34.0)])
        p["Pelvis"] = (torso * 0.6, 0.0, 0.0, fwd, up, 0.0)
        p["Spine"] = (torso * 0.7, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Chest"] = (torso * 0.85, head_shake * 0.4, 0.0, 0.0, 0.0, 0.0)
        p["Neck"] = (-torso * 0.3, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Head"] = (torso * 0.8, head_shake, head_shake * 0.6, 0.0, 0.0, 0.0)
        p["Hat"] = (torso * 0.5, -head_shake * 0.7, head_shake * 0.8, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (arm_p, -16.0, -6.0, 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (48.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (arm_p, 16.0, 6.0, 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (48.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.L"] = (22.0, 0.0, 4.0, 0.0, 0.0, 0.0)
        p["Shin.L"] = (-28.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (-16.0, 0.0, -4.0, 0.0, 0.0, 0.0)
        p["Shin.R"] = (-16.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip == "Hit":
        k = _piecewise(u, [(0.0, 0.0), (0.28, 1.0), (0.65, -0.15), (1.0, 0.0)])
        p["Pelvis"] = (12.0 * k, -10.0 * k, 5.0 * k, -0.055 * k, -0.015 * abs(k), 0.0)
        p["Spine"] = (16.0 * k, -6.0 * k, 0.0, 0.0, 0.0, 0.0)
        p["Chest"] = (18.0 * k, 12.0 * k, -6.0 * k, 0.0, 0.0, 0.0)
        p["Neck"] = (14.0 * k, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Head"] = (28.0 * k, 16.0 * k, -14.0 * k, 0.0, 0.0, 0.0)
        p["Hat"] = (24.0 * k, -12.0 * k, 16.0 * k, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (34.0 + 48.0 * k, 0.0, 10.0 + 34.0 * k, 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (26.0 + 18.0 * k, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (18.0 + 52.0 * k, 0.0, -10.0 - 34.0 * k, 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (20.0 + 18.0 * k, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.L"] = (10.0, 0.0, 3.0, 0.0, 0.0, 0.0)
        p["Shin.L"] = (-14.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (-6.0, 0.0, -3.0, 0.0, 0.0, 0.0)
        p["Shin.R"] = (-10.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip == "ZReact":
        # Double-flex bancal de champion (bfn-45) + regard fier vers son biceps gauche!
        k = _piecewise(u, [(0.0, 0.0), (0.28, 1.0), (0.72, 1.0), (1.0, 0.0)])
        pulse = 1.0 + 0.14 * math.sin((u - 0.28) * 18.0) if 0.28 <= u <= 0.72 else 1.0
        p["Pelvis"] = (-4.0 + 10.0 * k, 6.0 * k, -6.0 * k, 0.0, 0.025 * k, 0.0)
        p["Spine"] = (-4.0 + 12.0 * k, 8.0 * k, -5.0 * k, 0.0, 0.0, 0.0)
        p["Chest"] = (-4.0 + 14.0 * k, 10.0 * k, -4.0 * k, 0.0, 0.0, 0.0)
        p["Head"] = (6.0 + 6.0 * k, 24.0 * k, 12.0 * k, 0.0, 0.0, 0.0)
        p["Hat"] = (4.0 * k, -8.0 * k, 10.0 * k, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (24.0 + 62.0 * k * pulse, 0.0, 10.0 + 64.0 * k, 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (20.0 + 78.0 * k * pulse, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (16.0 + 48.0 * k * pulse, 0.0, -10.0 - 52.0 * k, 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (16.0 + 66.0 * k * pulse, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.L"] = (14.0 * k + 6.0, 0.0, 8.0 * k, 0.0, 0.0, 0.0)
        p["Shin.L"] = (-16.0 - 6.0 * k, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (-6.0 - 8.0 * k, 0.0, -8.0 * k, 0.0, 0.0, 0.0)
        p["Shin.R"] = (-12.0 - 6.0 * k, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip == "Death":
        # Pop initial (0..0.24) -> chute théâtrale désaxée dos en X (0.24..0.78) -> maintien avant shrink
        fall = _piecewise(u, [(0.0, 0.0), (0.22, -0.15), (0.74, 1.0), (0.84, 0.96), (1.0, 1.0)])
        up = _piecewise(u, [(0.0, 0.0), (0.22, 0.11), (0.74, -0.34), (0.84, -0.30), (1.0, -0.34)])
        fwd = _piecewise(u, [(0.0, 0.0), (0.22, -0.05), (0.74, -0.22), (1.0, -0.22)])
        p["Pelvis"] = (84.0 * fall, 14.0 * fall, 8.0 * fall, fwd, up, 0.0)
        p["Spine"] = (12.0 * fall, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Chest"] = (10.0 * fall, -12.0 * fall, 0.0, 0.0, 0.0, 0.0)
        p["Neck"] = (12.0 * fall, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Head"] = (18.0 * fall, 18.0 * fall, 22.0 * fall, 0.0, 0.0, 0.0)
        p["UpperArm.L"] = (35.0, 0.0, 10.0 + 62.0 * max(0.0, fall), 0.0, 0.0, 0.0)
        p["LowerArm.L"] = (24.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["UpperArm.R"] = (28.0, 0.0, -10.0 - 58.0 * max(0.0, fall), 0.0, 0.0, 0.0)
        p["LowerArm.R"] = (20.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.L"] = (22.0 * max(0.0, fall), 0.0, 14.0 * max(0.0, fall), 0.0, 0.0, 0.0)
        p["Shin.L"] = (-24.0 * max(0.0, fall) - 6.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        p["Thigh.R"] = (14.0 * max(0.0, fall), 0.0, -14.0 * max(0.0, fall), 0.0, 0.0, 0.0)
        p["Shin.R"] = (-16.0 * max(0.0, fall) - 6.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    return p


def load_zombie_from_copy(scene):
    folder, bname = SPECIES_BLENDS["ZombieBasique"]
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
    if arm_obj:
        for pb in arm_obj.pose.bones:
            pb.rotation_mode = "QUATERNION"
    return arm_obj, mesh_obj


def bake_zombie_action(arm_obj, clip_name: str, n_frames: int):
    act, slot, bag = create_action_with_slot(arm_obj, f"ZombieBasique_{clip_name}")
    # ZombieBasique fait face à -X, Haut = +Z -> Droite = F x U = (-1,0,0) x (0,0,1) = (0,+1,0) !
    ax_u = Vector((0.0, 0.0, 1.0))
    ax_r = Vector((0.0, 1.0, 0.0))
    ax_f = Vector((-1.0, 0.0, 0.0))
    prev_quats = {}

    for f in range(1, n_frames + 1):
        u = (f - 1) / float(max(1, n_frames - 1))
        pose_dict = eval_zombie_v2_pose(clip_name, u)
        for bname in DEFORM_BONES_ZOMBIE:
            pb = arm_obj.pose.bones.get(bname)
            if pb is None:
                continue
            vals = pose_dict.get(bname, (0, 0, 0, 0, 0, 0))
            pitch_deg, yaw_deg, roll_deg, fwd, up, right = vals
            q_rest = pb.bone.matrix_local.to_3x3()
            qt = q_rest.transposed()
            r_model = (
                Matrix.Rotation(math.radians(yaw_deg), 3, ax_u)
                @ Matrix.Rotation(math.radians(pitch_deg), 3, ax_r)
                @ Matrix.Rotation(math.radians(roll_deg), 3, ax_f)
            )
            r_local = qt @ r_model @ q_rest
            q = r_local.to_quaternion().normalized()
            if bname in prev_quats and q.dot(prev_quats[bname]) < 0.0:
                q = -q
            prev_quats[bname] = q.copy()
            t_local = qt @ Vector((-fwd, right, up))

            for idx in range(4):
                path = pb.path_from_id("rotation_quaternion")
                fc = bag.fcurves.find(path, index=idx) or bag.fcurves.ensure(path, index=idx, group_name=bname)
                kp = fc.keyframe_points.insert(f, q[idx], options={"FAST"})
                kp.interpolation = "LINEAR"
            for idx in range(3):
                path = pb.path_from_id("location")
                fc = bag.fcurves.find(path, index=idx) or bag.fcurves.ensure(path, index=idx, group_name=bname)
                kp = fc.keyframe_points.insert(f, t_local[idx], options={"FAST"})
                kp.interpolation = "LINEAR"
    return (act, slot, 1, n_frames)


def mode_zombie():
    os.makedirs(BLENDS_DIR, exist_ok=True)
    scene = reset_studio_scene(w=768, h=512)
    arm, mesh = load_zombie_from_copy(scene)

    clips = {
        "Idle": bake_zombie_action(arm, "Idle", 37),      # 1.20s
        "Walk": bake_zombie_action(arm, "Walk", 35),      # 1.133s
        "Bite": bake_zombie_action(arm, "Bite", 22),      # 0.70s
        "Hit": bake_zombie_action(arm, "Hit", 12),        # 0.36s lisible en vidéo
        "ZReact": bake_zombie_action(arm, "ZReact", 26),  # 0.83s
        "Death": bake_zombie_action(arm, "Death", 30),    # 0.96s
    }

    ad = arm.animation_data
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    trk = ad.nla_tracks.new()
    trk.name = "ZombieV2_Reel"

    seq = [
        ("Idle", "1/6  IDLE ASYMETRIQUE", 1),
        ("Walk", "2/6  WALK_V2 56/44%", 2),
        ("Bite", "3/6  MORSURE BITE", 1),
        ("Hit", "4/6  DEGATS ZHIT", 2),
        ("ZReact", "5/6  VICTOIRE FLEX", 1),
        ("Death", "6/6  MORT ZDEATH", 1),
    ]
    cursor = 1
    segments = []
    death_end = 1
    for key, lbl, rep in seq:
        act, slot, f_s, f_e = clips[key]
        clen = f_e - f_s + 1
        st = trk.strips.new(f"Z_{key}", cursor, act)
        if hasattr(st, "action_slot") and slot is not None:
            st.action_slot = slot
        st.repeat = rep
        st.frame_end = cursor + clen * rep - 1
        st.blend_in = 3 if cursor > 1 else 0
        st.blend_out = 3
        segments.append((cursor, int(st.frame_end), lbl))
        if key == "Death":
            death_end = int(st.frame_end)
        cursor = int(st.frame_end) + 2

    # Shrink-pop progressif sur les 6 dernières frames de Death (0.18s)
    f_end = death_end + 6
    arm.scale = Vector((1.0, 1.0, 1.0))
    arm.keyframe_insert(data_path="scale", frame=1)
    arm.keyframe_insert(data_path="scale", frame=death_end - 4)
    arm.scale = Vector((0.02, 0.02, 0.02))
    arm.keyframe_insert(data_path="scale", frame=f_end)

    frame_camera(scene, (-0.02, 0.0, 0.62), Vector((-0.78, -0.62, 0.24)), 2.85)
    scene.frame_start = 1
    scene.frame_end = f_end
    out_blend = os.path.join(BLENDS_DIR, "ZombieBasique_baked_v2.blend")
    bpy.ops.wm.save_as_mainfile(filepath=out_blend)

    o_state = attach_camera_hud_banner(scene, "ZOMBIE BASIQUE (17 OS)")
    install_hud_state_updater(o_state, segments)
    out_mp4 = os.path.join(VIDEO_DIR, "07_ZombieBasique.mp4")
    configure_mp4_output(scene, out_mp4, 1, f_end)
    bpy.ops.render.render(animation=True)
    print(f"BAKED_AND_RENDERED_ZOMBIE={out_mp4} blend={out_blend} frames={f_end}")


# ==============================================================================
# PANIQUILLE (HERBE CRIARDE 6 ÉTATS) — BAKE + .BLEND + MP4
# ==============================================================================

def load_paniquille_from_copy(scene):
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

    root_emp = bpy.data.objects.new("PQ_Root", None)
    root_emp.location = Vector((0.0, 0.0, 0.0))
    scene.collection.objects.link(root_emp)
    for nm, obj in parts.items():
        if nm != "Roots_Mound":
            obj.parent = root_emp
    parts["PQ_Root"] = root_emp
    return parts


def mode_paniquille():
    os.makedirs(BLENDS_DIR, exist_ok=True)
    scene = reset_studio_scene(w=768, h=512)
    parts = load_paniquille_from_copy(scene)
    root = parts["PQ_Root"]
    jaw = parts["Mouth_Jaw"]
    armL = parts["Arms_Leaves_L"]
    armR = parts["Arms_Leaves_R"]
    crown = parts["Leaves_Crown"]

    # 180 frames = 6 secondes, 6 états de 30 frames chacun (super clair!)
    segments = [
        (1, 35, "1/6  IDLE FREMISSANT"),
        (36, 70, "2/6  PANIQUE RASANTE"),
        (71, 105, "3/6  CRI (HOLD 0.35s)"),
        (106, 132, "4/6  ARRACHAGE VRILLE"),
        (133, 158, "5/6  RECOMPENSE POP"),
        (159, 178, "6/6  DISPARITION SHRINK"),
    ]

    for f in range(1, 179):
        t = (f - 1) / float(FPS)
        loc = Vector((0.0, 0.0, 0.0))
        rot = Vector((0.0, 0.0, 0.0))
        sc = Vector((1.0, 1.0, 1.0))
        j_rot = Vector((0.0, 0.0, 0.0))
        aL = Vector((0.0, 0.0, 0.0))
        aR = Vector((0.0, 0.0, 0.0))
        c_rot = Vector((0.0, 0.0, 0.0))

        if f <= 35:
            # 1. Idle frémissant double harmonique
            u = (f - 1) / 34.0
            w = 2.0 * math.pi * u * 2.0
            rot = Vector((3.0 * math.sin(w), 4.0 * math.cos(w), 5.0 * math.sin(w * 0.5)))
            sc = Vector((1.0 + 0.04 * math.sin(w), 1.0 + 0.04 * math.sin(w), 1.0 - 0.05 * math.sin(w)))
            j_rot = Vector((0.0, 3.0 + 2.0 * math.sin(w), 0.0))
            aL = Vector((0.0, 4.0 * math.sin(w), 6.0 + 5.0 * math.cos(w)))
            aR = Vector((0.0, 4.0 * math.sin(w + 1.2), -6.0 - 5.0 * math.cos(w + 1.2)))
            c_rot = Vector((0.0, 0.0, 6.0 * math.sin(w)))
        elif f <= 70:
            # 2. Panique : tassement bas + tremblement rapide ±14° + petits sauts
            u = (f - 36) / 34.0
            sh = math.sin(u * 26.0)
            loc = Vector((0.025 * sh, 0.025 * math.cos(u * 22.0), -0.03 + 0.05 * abs(math.sin(u * 12.0))))
            rot = Vector((14.0 * sh, 10.0 * math.cos(u * 18.0), -12.0 * sh))
            sc = Vector((1.12, 1.12, 0.86))
            j_rot = Vector((0.0, 8.0 + 4.0 * abs(sh), 0.0))
            aL = Vector((12.0 * sh, 10.0, 14.0))
            aR = Vector((-12.0 * sh, 10.0, -14.0))
            c_rot = Vector((8.0 * sh, 0.0, 12.0 * sh))
        elif f <= 105:
            # 3. Cri (Hold traction vers le haut + vibration intense)
            u = (f - 71) / 34.0
            vib = math.sin(u * 38.0)
            loc = Vector((0.012 * vib, 0.012 * math.cos(u * 32.0), 0.08 * u))
            rot = Vector((5.0 * vib, -10.0 * u, 6.0 * vib))
            sc = Vector((1.0 - 0.10 * u, 1.0 - 0.10 * u, 1.0 + 0.18 * u))
            j_rot = Vector((0.0, 10.0 + 3.0 * vib, 0.0))
            aL = Vector((-10.0, -6.0, 14.0 + 6.0 * vib))
            aR = Vector((10.0, -6.0, -14.0 - 6.0 * vib))
            c_rot = Vector((0.0, -8.0 * u, 10.0 * vib))
        elif f <= 132:
            # 4. Arrachage : envol en vrille +260° & stretch 1.28x
            u = (f - 106) / 26.0
            loc = Vector((0.0, 0.0, 0.08 + 0.42 * math.sin(u * math.pi * 0.65)))
            rot = Vector((12.0 * (1.0 - u), -14.0 * (1.0 - u), 260.0 * u))
            sc = Vector((0.84, 0.84, 1.28 - 0.10 * u))
            j_rot = Vector((0.0, 10.0, 0.0))
            aL = Vector((-12.0, 0.0, 18.0))
            aR = Vector((12.0, 0.0, -18.0))
            c_rot = Vector((0.0, 0.0, 18.0 * u))
        elif f <= 158:
            # 5. Récompense : rebond pop aérien squash/stretch joyeux
            u = (f - 133) / 25.0
            pop = math.sin(u * math.pi * 2.0) * math.exp(-u * 1.5)
            loc = Vector((0.0, 0.0, 0.44 + 0.06 * pop))
            rot = Vector((0.0, -6.0 * pop, 260.0 + 140.0 * u))
            sc = Vector((1.12 + 0.14 * pop, 1.12 + 0.14 * pop, 0.88 - 0.14 * pop))
            j_rot = Vector((0.0, 6.0, 0.0))
            aL = Vector((-8.0, 0.0, 14.0))
            aR = Vector((8.0, 0.0, -14.0))
        else:
            # 6. Disparition shrink-pop propre 1.0 -> 0.02
            u = (f - 159) / 19.0
            s_val = max(0.02, (1.0 - u) ** 1.8)
            loc = Vector((0.0, 0.0, 0.44 + 0.08 * u))
            rot = Vector((0.0, 0.0, 400.0 + 180.0 * u))
            sc = Vector((s_val, s_val, s_val))
            j_rot = Vector((0.0, 4.0, 0.0))

        root.location = loc
        root.rotation_euler = Euler((math.radians(rot.x), math.radians(rot.y), math.radians(rot.z)), "XYZ")
        root.scale = sc
        jaw.rotation_euler = Euler((math.radians(j_rot.x), math.radians(j_rot.y), math.radians(j_rot.z)), "XYZ")
        armL.rotation_euler = Euler((math.radians(aL.x), math.radians(aL.y), math.radians(aL.z)), "XYZ")
        armR.rotation_euler = Euler((math.radians(aR.x), math.radians(aR.y), math.radians(aR.z)), "XYZ")
        crown.rotation_euler = Euler((math.radians(c_rot.x), math.radians(c_rot.y), math.radians(c_rot.z)), "XYZ")

        for obj in (root, jaw, armL, armR, crown):
            obj.keyframe_insert(data_path="location", frame=f)
            obj.keyframe_insert(data_path="rotation_euler", frame=f)
            obj.keyframe_insert(data_path="scale", frame=f)

    frame_camera(scene, (0.0, 0.0, 0.44), Vector((0.76, -0.62, 0.25)), 2.55)
    scene.frame_start = 1
    scene.frame_end = 178
    out_blend = os.path.join(BLENDS_DIR, "Paniquille_baked_v2.blend")
    bpy.ops.wm.save_as_mainfile(filepath=out_blend)

    o_state = attach_camera_hud_banner(scene, "PANIQUILLE (HERBE CRIARDE)")
    install_hud_state_updater(o_state, segments)
    out_mp4 = os.path.join(VIDEO_DIR, "08_Paniquille_HerbeCriarde.mp4")
    configure_mp4_output(scene, out_mp4, 1, 178)
    bpy.ops.render.render(animation=True)
    print(f"BAKED_AND_RENDERED_PANIQUILLE={out_mp4} blend={out_blend}")


# ==============================================================================
# MASTER SHOWCASE — LES 8 PERSONNAGES ENSEMBLE (1280x640, 30 FPS)
# ==============================================================================

def mode_showcase():
    scene = reset_studio_scene(w=1280, h=640, floor_radius=6.2, floor_loc=(0.0, 0.0, -0.011))
    # Étend l'éclairage pour toute la scène de groupe
    for obj in list(bpy.data.objects):
        if obj.type == "LIGHT":
            obj.data.energy *= 2.8
            obj.data.size *= 2.2
            obj.location *= 2.0

    # Place les 6 plantes pilotes sur Y = [-4.2, -2.8, -1.4, 0.0, 1.4, 2.8]
    y_plants = [-4.2, -2.8, -1.4, 0.0, 1.4, 2.8]
    for (_, sp, _), y_off in zip(PILOT_PLANTS, y_plants):
        arm = load_plant_rig_from_copy(sp, scene, loc_offset=Vector((0.0, y_off, 0.0)))
        acts = build_actions_for_plant(sp, arm)
        ad = arm.animation_data
        ad.action = None
        trk = ad.nla_tracks.new()
        trk.name = "Showcase"
        # Idle (1..54) -> Shoot (55..84) -> Special (85..112) -> Victory (113..160)
        s1 = trk.strips.new("Idle", 1, acts["Idle"][0])
        if hasattr(s1, "action_slot"):
            s1.action_slot = acts["Idle"][1]
        s1.repeat = 2
        s1.frame_end = 54
        atk_k = "ShootL" if sp == "MaisPopcorn" else "Shoot"
        s2 = trk.strips.new(atk_k, 55, acts[atk_k][0])
        if hasattr(s2, "action_slot"):
            s2.action_slot = acts[atk_k][1]
        s2.blend_in = 3
        s2.blend_out = 3
        s2.frame_end = 84
        s3 = trk.strips.new("Special", 85, acts["Special"][0])
        if hasattr(s3, "action_slot"):
            s3.action_slot = acts["Special"][1]
        s3.blend_in = 3
        s3.blend_out = 3
        s3.frame_end = 112
        s4 = trk.strips.new("Victory", 113, acts["Victory"][0])
        if hasattr(s4, "action_slot"):
            s4.action_slot = acts["Victory"][1]
        s4.blend_in = 3
        s4.frame_end = 160

    # Ajoute ZombieBasique à droite (Y = 4.2, tourné vers +X pour regarder la caméra)
    z_arm, _ = load_zombie_from_copy(scene)
    z_arm.location = Vector((0.0, 4.2, 0.0))
    z_arm.rotation_euler = Euler((0.0, 0.0, math.pi), "XYZ")
    z_walk = bake_zombie_action(z_arm, "Walk", 35)
    z_bite = bake_zombie_action(z_arm, "Bite", 22)
    z_react = bake_zombie_action(z_arm, "ZReact", 26)
    zad = z_arm.animation_data
    zad.action = None
    ztrk = zad.nla_tracks.new()
    zs1 = ztrk.strips.new("Walk", 1, z_walk[0])
    if hasattr(zs1, "action_slot"):
        zs1.action_slot = z_walk[1]
    zs1.repeat = 2
    zs1.frame_end = 68
    zs2 = ztrk.strips.new("Bite", 69, z_bite[0])
    if hasattr(zs2, "action_slot"):
        zs2.action_slot = z_bite[1]
    zs2.blend_in = 3
    zs2.frame_end = 112
    zs3 = ztrk.strips.new("ZReact", 113, z_react[0])
    if hasattr(zs3, "action_slot"):
        zs3.action_slot = z_react[1]
    zs3.blend_in = 3
    zs3.repeat = 2
    zs3.frame_end = 160

    # Ajoute Paniquille au premier plan gauche bien cadré (X = 1.15, Y = -4.45)
    pq = load_paniquille_from_copy(scene)
    pq["Roots_Mound"].location = Vector((1.15, -4.45, 0.0))
    pq_root = pq["PQ_Root"]
    for f in range(1, 161):
        u = (f - 1) / 30.0
        sh = math.sin(u * 14.0)
        pq_root.location = Vector((1.15, -4.45, 0.04 * abs(math.sin(u * 7.0))))
        pq_root.rotation_euler = Euler((math.radians(8 * sh), math.radians(6 * math.cos(u * 10)), math.radians(10 * sh)), "XYZ")
        pq["Mouth_Jaw"].rotation_euler = Euler((0.0, math.radians(6 + 5 * abs(sh)), 0.0), "XYZ")
        pq_root.keyframe_insert("location", frame=f)
        pq_root.keyframe_insert("rotation_euler", frame=f)
        pq["Mouth_Jaw"].keyframe_insert("rotation_euler", frame=f)

    frame_camera(scene, (0.0, -0.25, 0.62), Vector((1.0, -0.04, 0.16)), 11.6, lens=35.0)
    o_state = attach_camera_hud_banner(scene, "SHOWCASE 8 PERSONNAGES — BAKE V2")
    install_hud_state_updater(
        o_state,
        [
            (1, 54, "PHASE 1 : IDLE & WALK_V2"),
            (55, 84, "PHASE 2 : ATTAQUES & MORSURE"),
            (85, 112, "PHASE 3 : CAPACITES SPECIALES"),
            (113, 160, "PHASE 4 : VICTOIRES & REACTIONS"),
        ],
    )
    out_mp4 = os.path.join(VIDEO_DIR, "00_TOUS_LES_8_PERSONNAGES_SHOWCASE.mp4")
    configure_mp4_output(scene, out_mp4, 1, 160)
    bpy.ops.render.render(animation=True)
    print(f"RENDERED_SHOWCASE={out_mp4}")


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", required=True, choices=["bake-plants", "render-plant", "zombie", "paniquille", "showcase"])
    parser.add_argument("--target", default="RafflesiaToxique")
    args = parser.parse_args(argv)

    if args.mode == "bake-plants":
        mode_bake_plants()
    elif args.mode == "render-plant":
        mode_render_plant(args.target)
    elif args.mode == "zombie":
        mode_zombie()
    elif args.mode == "paniquille":
        mode_paniquille()
    elif args.mode == "showcase":
        mode_showcase()


if __name__ == "__main__":
    main()
