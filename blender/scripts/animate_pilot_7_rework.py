import math
import os
import re
import sys
import bpy
import bmesh
from bpy_extras import anim_utils
from mathutils import Euler, Matrix, Quaternion, Vector

ROOT = r"c:\Users\steve\Desktop\Roblox"
PILOT_DIR = os.path.join(ROOT, "blender", "assets", "rework_v228", "pilot")
OUT_LUA = os.path.join(ROOT, "src", "shared", "PlantAnimationClips.luau")
OUT_MP4 = os.path.join(ROOT, "docs", "previews", "rework_v228", "pilot", "Blender_Pilot7_Preview.mp4")

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28  # 3.57142857

JOINT_PIVOTS = {
    "Root": (Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.28))),
    "Base": (Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.28))),
    "Stem": (Vector((0.0, 0.0, 0.28)), Vector((0.0, 0.0, 0.672))),
    "Limbs": (Vector((0.0, 0.0, 0.5012)), Vector((0.0, 0.0, 0.72))),
    "Core": (Vector((0.0, 0.0, 0.84)), Vector((0.0, 0.0, 1.06))),
    "Head": (Vector((0.0, 0.0, 0.672)), Vector((0.0, 0.0, 1.022))),
    "Hat": (Vector((0.0, 0.0, 1.022)), Vector((0.0, 0.0, 1.24))),
}

BONE_PARENTS = {
    "Root": None,
    "Base": "Root",
    "Stem": "Base",
    "Limbs": "Stem",
    "Core": "Stem",
    "Head": "Core",
    "Hat": "Head",
}

ORGAN_ORDER = ["Base", "Stem", "Limbs", "Core", "Head", "Hat"]

PILOT_PLANTS = [
    "RafflesiaToxique",
    "PimentTurbo",
    "BambouSniper",
    "DioneeCroqueuse",
    "MaisPopcorn",
    "LotusCristal",
]


def clean_scene():
    bpy.ops.wm.read_homefile(use_empty=False, use_factory_startup=True)
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    return scene


def append_pilot_organ(species_name: str, slot: str, target_col):
    blend_path = os.path.join(PILOT_DIR, species_name, f"{species_name}_winner.blend")
    obj_name = f"Organ_{slot}"
    with bpy.data.libraries.load(blend_path, link=False) as (df, dt):
        if obj_name not in df.objects:
            raise RuntimeError(f"Object {obj_name} missing in {blend_path}")
        dt.objects = [obj_name]
    obj = dt.objects[0]
    target_col.objects.link(obj)
    if obj.matrix_basis != Matrix.Identity(4):
        obj.data.transform(obj.matrix_basis)
        obj.matrix_basis = Matrix.Identity(4)
    return obj


def build_rigged_plant(species_name: str, y_offset: float, col):
    arm_data = bpy.data.armatures.new(f"{species_name}_ArmData")
    arm_obj = bpy.data.objects.new(f"{species_name}_Armature", arm_data)
    arm_obj.location = Vector((0.0, y_offset, 0.0))
    col.objects.link(arm_obj)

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
        for bname in ["Root"] + ORGAN_ORDER:
            head, tail = JOINT_PIVOTS[bname]
            eb = ebones.new(bname)
            eb.head = head
            eb.tail = tail
            eb.roll = 0.0
            eb.use_deform = True
            created[bname] = eb
        for bname, pname in BONE_PARENTS.items():
            if pname:
                created[bname].parent = created[pname]
                created[bname].use_connect = False
        bpy.ops.object.mode_set(mode="OBJECT")
    arm_obj.select_set(False)

    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    for slot in ORGAN_ORDER:
        obj = append_pilot_organ(species_name, slot, col)
        obj.name = f"{species_name}_{slot}"
        obj.parent = arm_obj
        obj.location = Vector((0.0, 0.0, 0.0))
        obj.vertex_groups.clear()
        vg = obj.vertex_groups.new(name=slot)
        v_indices = [v.index for v in obj.data.vertices]
        if v_indices:
            vg.add(v_indices, 1.0, "REPLACE")
        for m in list(obj.modifiers):
            if m.type == "ARMATURE":
                obj.modifiers.remove(m)
        mod = obj.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm_obj
        mod.use_vertex_groups = True

    return arm_obj


def create_action_with_slot(arm_obj, action_name: str):
    act = bpy.data.actions.new(name=action_name)
    act.use_fake_user = True
    if not arm_obj.animation_data:
        arm_obj.animation_data_create()
    arm_obj.animation_data.action = act
    slot = None
    if hasattr(act, "slots"):
        slot = act.slots.new(id_type="OBJECT", name=arm_obj.name)
        arm_obj.animation_data.action_slot = slot
    bag = anim_utils.action_ensure_channelbag_for_slot(act, slot)
    return act, slot, bag


def insert_bone_pose_key(arm_obj, bag, bone_name: str, frame: int, deg_xyz=(0.0, 0.0, 0.0), loc_xyz=(0.0, 0.0, 0.0), prev_quats=None):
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
    bpy.context.scene.frame_set(frame)

    for idx in range(4):
        path = pb.path_from_id("rotation_quaternion")
        fc = bag.fcurves.find(path, index=idx)
        if fc is None:
            fc = bag.fcurves.ensure(path, index=idx, group_name=bone_name)
        kp = fc.keyframe_points.insert(frame, q[idx], options={"FAST"})
        kp.interpolation = "BEZIER"
        kp.handle_left_type = "AUTO_CLAMPED"
        kp.handle_right_type = "AUTO_CLAMPED"

    for idx in range(3):
        path = pb.path_from_id("location")
        fc = bag.fcurves.find(path, index=idx)
        if fc is None:
            fc = bag.fcurves.ensure(path, index=idx, group_name=bone_name)
        kp = fc.keyframe_points.insert(frame, v_local[idx], options={"FAST"})
        kp.interpolation = "BEZIER"
        kp.handle_left_type = "AUTO_CLAMPED"
        kp.handle_right_type = "AUTO_CLAMPED"


def author_periodic_idle(arm_obj, species: str, n_frames: int, wave_fn):
    act, slot, bag = create_action_with_slot(arm_obj, f"{species}_Idle")
    period = n_frames - 1
    step = max(4, period // 8)
    frames = list(range(1, n_frames, step))
    if frames[-1] != n_frames:
        frames.append(n_frames)
    ext_frames = [frames[-2] - period] + frames + [frames[1] + period]
    prev_quats = {}
    for f in ext_frames:
        phase = ((f - 1) / float(period)) * (math.pi * 2.0)
        poses = wave_fn(phase)
        for bname in ORGAN_ORDER:
            deg, loc = poses.get(bname, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
            insert_bone_pose_key(arm_obj, bag, bname, f, deg, loc, prev_quats)
    return (act, slot, 1, n_frames, True)


def author_action_clip(arm_obj, action_name: str, n_frames: int, keyframes_spec, is_loop=False):
    act, slot, bag = create_action_with_slot(arm_obj, action_name)
    prev_quats = {}
    for frame, pose_map in keyframes_spec:
        for bname in ORGAN_ORDER:
            deg, loc = pose_map.get(bname, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
            insert_bone_pose_key(arm_obj, bag, bname, frame, deg, loc, prev_quats)
    return (act, slot, 1, n_frames, is_loop)


def reset_pose(arm_obj):
    for pb in arm_obj.pose.bones:
        pb.location = Vector((0.0, 0.0, 0.0))
        pb.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))


def build_pilot_actions(arms_by_species: dict) -> dict:
    all_actions = {}

    # 1. RAFFLESIA TOXIQUE (Bruiser lourd à canons toxiques + couronne spore)
    def rafflesia_idle(w):
        return {
            "Base": ((1.4 * math.sin(w), 0.0, 1.4 * math.cos(w)), (0.0, 0.0, 0.005 * math.sin(w * 2))),
            "Stem": ((2.6 * math.sin(w - 0.3), 1.6 * math.sin(w * 2), 2.2 * math.cos(w - 0.3)), (0.0, 0.0, 0.0)),
            "Limbs": ((3.5 * math.sin(w * 2 - 0.4), 4.0 * math.sin(w), 2.0 * math.cos(w)), (0.0, 0.0, 0.006 * math.sin(w * 2))),
            "Core": ((-1.8 * math.sin(w - 0.6), 2.0 * math.cos(w - 0.4), 0.0), (0.0, 0.0, 0.0)),
            "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((2.0 * math.sin(w - 1.0), -2.2 * math.cos(w - 1.0), 3.0 * math.sin(w)), (0.0, 0.0, 0.008 * math.sin(w * 2 - 0.8))),
        }

    all_actions["RafflesiaToxique"] = {
        "Idle": author_periodic_idle(arms_by_species["RafflesiaToxique"], "RafflesiaToxique", 54, rafflesia_idle),
        "Shoot": author_action_clip(
            arms_by_species["RafflesiaToxique"], "RafflesiaToxique_Shoot", 21,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((0,-10,0),(-0.010,0,0)), "Limbs": ((0,-12,0),(-0.012,0,0)), "Core": ((0,-6,0),(0,0,0)), "Hat": ((0,7,0),(0,0,-0.006))}),
                (8, {"Base": ((0,0,0),(0,0,0.010)), "Stem": ((0,11,0),(0.012,0,0.010)), "Limbs": ((0,15,0),(0.020,0,0.008)), "Core": ((0,10,0),(0.010,0,0.006)), "Hat": ((0,-10,0),(0,0,0.020))}),
                (14, {"Stem": ((0,-3,0),(0,0,0)), "Limbs": ((0,-4,0),(0,0,0)), "Core": ((0,-3,0),(0,0,0)), "Hat": ((0,4,0),(0,0,0.005))}),
                (21, {}),
            ],
        ),
        "Special": author_action_clip(
            arms_by_species["RafflesiaToxique"], "RafflesiaToxique_Special", 24,
            [
                (1, {}),
                (5, {"Base": ((0,0,0),(0,0,-0.018)), "Stem": ((0,-12,0),(0,0,-0.010)), "Limbs": ((10,-14,10),(0,0,0)), "Core": ((0,-8,0),(0,0,0)), "Hat": ((0,9,0),(0,0,-0.008))}),
                (10, {"Base": ((0,0,0),(0,0,0.018)), "Stem": ((0,14,0),(0,0,0.016)), "Limbs": ((-18,16,-18),(0,0,0.020)), "Core": ((0,14,0),(0,0,0.014)), "Hat": ((0,-14,0),(0,0,0.028))}),
                (17, {"Stem": ((0,-4,0),(0,0,0)), "Limbs": ((5,-4,5),(0,0,0)), "Hat": ((0,6,0),(0,0,0.008))}),
                (24, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["RafflesiaToxique"], "RafflesiaToxique_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.012)), "Stem": ((-6,-11,-5),(0,0,0)), "Limbs": ((8,-9,6),(0,0,0)), "Core": ((0,-5,0),(0,0,0)), "Hat": ((6,10,5),(0,0,0.012))}),
                (8, {"Stem": ((3,5,2),(0,0,0)), "Limbs": ((-3,4,-2),(0,0,0)), "Hat": ((-3,-5,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 2. PIMENT TURBO (Nerveux rapide + drapeaux à damier + casque racing)
    def piment_idle(w):
        return {
            "Base": ((2.0 * math.sin(w * 2), 2.5 * math.sin(w), 1.8 * math.cos(w)), (0.0, 0.0, 0.010 * abs(math.sin(w * 2)))),
            "Stem": ((2.5 * math.sin(w), 3.0 * math.sin(w * 2), 2.8 * math.cos(w - 0.3)), (0.0, 0.0, 0.0)),
            "Limbs": ((6.0 * math.sin(w * 2), 0.0, 7.0 * math.cos(w * 2)), (0.0, 0.0, 0.006 * math.sin(w * 2))),
            "Core": ((0.0, 4.5 * math.sin(w - 0.4), 0.0), (0.0, 0.0, 0.0)),
            "Head": ((-1.0 * math.sin(w), -2.0 * math.sin(w - 0.4), 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((1.5 * math.sin(w - 0.8), 2.0 * math.cos(w), 0.0), (0.0, 0.0, 0.005 * math.sin(w * 2))),
        }

    all_actions["PimentTurbo"] = {
        "Idle": author_periodic_idle(arms_by_species["PimentTurbo"], "PimentTurbo", 42, piment_idle),
        "Shoot": author_action_clip(
            arms_by_species["PimentTurbo"], "PimentTurbo_Shoot", 18,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.012)), "Stem": ((0,-10,0),(0,0,-0.008)), "Limbs": ((10,-15,12),(0,0,0.012)), "Core": ((0,-7,0),(0,0,0)), "Hat": ((0,6,0),(0,0,-0.006))}),
                (8, {"Base": ((0,0,0),(0,0,0.016)), "Stem": ((0,14,0),(0.014,0,0.012)), "Limbs": ((-16,18,-14),(0.012,0,0.016)), "Core": ((0,10,0),(0,0,0.008)), "Hat": ((0,-8,0),(0,0,0.018))}),
                (13, {"Stem": ((0,-4,0),(0,0,0)), "Limbs": ((4,-5,4),(0,0,0)), "Hat": ((0,3,0),(0,0,0.004))}),
                (18, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["PimentTurbo"], "PimentTurbo_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((-7,-13,-5),(0,0,0)), "Limbs": ((12,-10,10),(0,0,0)), "Core": ((0,-6,0),(0,0,0)), "Hat": ((7,11,6),(0,0,0.012))}),
                (8, {"Stem": ((3,6,2),(0,0,0)), "Limbs": ((-4,4,-4),(0,0,0)), "Hat": ((-3,-5,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 3. BAMBOU SNIPER (Calme précis, lunette + recul sec du fusil)
    def bambou_idle(w):
        return {
            "Base": ((0.8 * math.sin(w), 0.0, 0.8 * math.cos(w)), (0.0, 0.0, 0.003 * math.sin(w * 2))),
            "Stem": ((1.4 * math.sin(w - 0.2), 2.8 * math.sin(w), 1.2 * math.cos(w)), (0.0, 0.0, 0.0)),
            "Limbs": ((0.0, 3.2 * math.sin(w - 0.3), 1.4 * math.cos(w * 2)), (0.0, 0.0, 0.004 * math.sin(w * 2))),
            "Core": ((0.0, -2.5 * math.sin(w - 0.5), 1.2 * math.sin(w)), (0.0, 0.0, 0.0)),
            "Head": ((0.0, 1.5 * math.sin(w - 0.5), 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((1.4 * math.sin(w - 0.8), 1.8 * math.cos(w - 0.6), 0.0), (0.0, 0.0, 0.004 * math.sin(w * 2))),
        }

    all_actions["BambouSniper"] = {
        "Idle": author_periodic_idle(arms_by_species["BambouSniper"], "BambouSniper", 60, bambou_idle),
        "Shoot": author_action_clip(
            arms_by_species["BambouSniper"], "BambouSniper_Shoot", 20,
            [
                (1, {}),
                (4, {"Stem": ((0,5,0),(0.006,0,0)), "Limbs": ((0,6,0),(0.008,0,0)), "Core": ((0,4,0),(0,0,0)), "Hat": ((0,-2,0),(0,0,0))}),
                (7, {"Base": ((0,0,0),(0,0,-0.006)), "Stem": ((0,-9,0),(-0.012,0,0)), "Limbs": ((0,-14,0),(-0.022,0,0.006)), "Core": ((0,-6,0),(-0.008,0,0)), "Hat": ((0,7,0),(0,0,0.014))}),
                (13, {"Stem": ((0,3,0),(0,0,0)), "Limbs": ((0,4,0),(0.004,0,0)), "Hat": ((0,-3,0),(0,0,0.004))}),
                (20, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["BambouSniper"], "BambouSniper_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.010)), "Stem": ((-5,-12,-4),(0,0,0)), "Limbs": ((6,-9,4),(0,0,0)), "Core": ((0,-5,0),(0,0,0)), "Hat": ((8,12,5),(0,0,0.015))}),
                (8, {"Stem": ((2,5,2),(0,0,0)), "Hat": ((-4,-6,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 4. DIONEE CROQUEUSE (Prédateur punk bondissant, énorme mâchoire + crête)
    def dionee_idle(w):
        return {
            "Base": ((1.6 * math.sin(w), 1.8 * math.sin(w * 2), 1.8 * math.cos(w)), (0.0, 0.0, 0.006 * abs(math.sin(w)))),
            "Stem": ((2.4 * math.sin(w - 0.3), 2.5 * math.sin(w * 2), 2.4 * math.cos(w - 0.3)), (0.0, 0.0, 0.0)),
            "Limbs": ((4.5 * math.sin(w * 2), 3.0 * math.sin(w), 4.0 * math.cos(w)), (0.0, 0.0, 0.005 * math.sin(w * 2))),
            "Core": ((0.0, 2.2 * math.sin(w - 0.5), 3.2 * math.cos(w - 0.4)), (0.0, 0.0, 0.0)),
            "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((2.0 * math.sin(w - 0.8), 0.0, 3.0 * math.cos(w - 0.8)), (0.0, 0.0, 0.006 * math.sin(w * 2))),
        }

    all_actions["DioneeCroqueuse"] = {
        "Idle": author_periodic_idle(arms_by_species["DioneeCroqueuse"], "DioneeCroqueuse", 48, dionee_idle),
        "Shoot": author_action_clip(
            arms_by_species["DioneeCroqueuse"], "DioneeCroqueuse_Shoot", 20,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.016)), "Stem": ((0,-12,0),(-0.012,0,-0.008)), "Limbs": ((8,-14,8),(0,0,0)), "Core": ((0,-10,0),(0,0,0)), "Hat": ((0,6,0),(0,0,-0.006))}),
                (8, {"Base": ((0,0,0),(0,0,0.014)), "Stem": ((0,16,0),(0.022,0,0.012)), "Limbs": ((-12,18,-12),(0.014,0,0.010)), "Core": ((0,16,0),(0.018,0,0.012)), "Hat": ((0,-12,0),(0,0,0.022))}),
                (14, {"Stem": ((0,-4,0),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((0,5,0),(0,0,0.006))}),
                (20, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["DioneeCroqueuse"], "DioneeCroqueuse_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.012)), "Stem": ((-6,-12,-5),(0,0,0)), "Limbs": ((8,-9,6),(0,0,0)), "Core": ((0,-6,0),(0,0,0)), "Hat": ((6,10,5),(0,0,0.012))}),
                (8, {"Stem": ((3,5,2),(0,0,0)), "Hat": ((-3,-5,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 5. MAIS POPCORN (Akimbo Dual Pop-Guns : ShootL + ShootR + Harvest/Idle rebondissant)
    def mais_idle(w):
        return {
            "Base": ((1.4 * math.sin(w), 2.0 * math.sin(w * 2), 1.6 * math.cos(w)), (0.0, 0.0, 0.006 * math.sin(w * 2))),
            "Stem": ((2.0 * math.sin(w - 0.3), 3.2 * math.sin(w), 2.0 * math.cos(w - 0.3)), (0.0, 0.0, 0.0)),
            "Limbs": ((0.0, 4.0 * math.sin(w * 2), 5.0 * math.cos(w)), (0.0, 0.0, 0.007 * math.sin(w * 2))),
            "Core": ((0.0, -2.0 * math.sin(w - 0.5), 0.0), (0.0, 0.0, 0.0)),
            "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((1.6 * math.sin(w - 0.9), 2.5 * math.cos(w - 0.9), 0.0), (0.0, 0.0, 0.010 * abs(math.sin(w * 2)))),
        }

    all_actions["MaisPopcorn"] = {
        "Idle": author_periodic_idle(arms_by_species["MaisPopcorn"], "MaisPopcorn", 48, mais_idle),
        "ShootL": author_action_clip(
            arms_by_species["MaisPopcorn"], "MaisPopcorn_ShootL", 16,
            [
                (1, {}),
                (4, {"Stem": ((0,-5,-9),(0,0,0)), "Limbs": ((10,-12,-14),(-0.012,0.010,0)), "Core": ((0,2,-4),(0,0,0)), "Hat": ((0,4,5),(0,0,0.014))}),
                (9, {"Stem": ((0,3,5),(0,0,0)), "Limbs": ((-4,6,6),(0,0,0)), "Hat": ((0,-2,-2),(0,0,0.004))}),
                (16, {}),
            ],
        ),
        "ShootR": author_action_clip(
            arms_by_species["MaisPopcorn"], "MaisPopcorn_ShootR", 16,
            [
                (1, {}),
                (4, {"Stem": ((0,-5,9),(0,0,0)), "Limbs": ((-10,-12,14),(-0.012,-0.010,0)), "Core": ((0,2,4),(0,0,0)), "Hat": ((0,4,-5),(0,0,0.014))}),
                (9, {"Stem": ((0,3,-5),(0,0,0)), "Limbs": ((4,6,-6),(0,0,0)), "Hat": ((0,-2,2),(0,0,0.004))}),
                (16, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["MaisPopcorn"], "MaisPopcorn_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.012)), "Stem": ((-5,-12,-4),(0,0,0)), "Limbs": ((8,-9,7),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((6,10,5),(0,0,0.016))}),
                (8, {"Stem": ((3,5,2),(0,0,0)), "Hat": ((-3,-5,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 6. LOTUS CRISTAL (Élégance flottante, gestes fluides des bras cristal + aura couronne)
    def lotus_idle(w):
        return {
            "Base": ((0.6 * math.sin(w), 0.0, 0.6 * math.cos(w)), (0.0, 0.0, 0.004 * math.sin(w * 2))),
            "Stem": ((2.2 * math.sin(w - 0.4), 2.5 * math.sin(w), 2.0 * math.cos(w - 0.4)), (0.0, 0.0, 0.005 * math.sin(w * 2))),
            "Limbs": ((3.5 * math.sin(w), 4.0 * math.cos(w), 2.5 * math.sin(w * 2)), (0.0, 0.0, 0.010 * math.sin(w * 2 - 0.4))),
            "Core": ((-1.2 * math.sin(w - 0.6), -1.5 * math.sin(w), 0.0), (0.0, 0.0, 0.0)),
            "Head": ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),
            "Hat": ((1.5 * math.sin(w - 1.1), 0.0, 2.0 * math.cos(w - 1.1)), (0.0, 0.0, 0.014 + 0.008 * math.sin(w * 2))),
        }

    all_actions["LotusCristal"] = {
        "Idle": author_periodic_idle(arms_by_species["LotusCristal"], "LotusCristal", 60, lotus_idle),
        "Shoot": author_action_clip(
            arms_by_species["LotusCristal"], "LotusCristal_Shoot", 22,
            [
                (1, {}),
                (5, {"Base": ((0,0,0),(0,0,-0.008)), "Stem": ((0,-7,0),(0,0,-0.006)), "Limbs": ((12,-10,0),(0,0,0.012)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((0,4,0),(0,0,0.008))}),
                (10, {"Base": ((0,0,0),(0,0,0.012)), "Stem": ((0,9,0),(0.010,0,0.014)), "Limbs": ((-14,16,0),(0.016,0,0.022)), "Core": ((0,7,0),(0,0,0.008)), "Hat": ((0,-6,0),(0,0,0.028))}),
                (16, {"Stem": ((0,-3,0),(0,0,0)), "Limbs": ((4,-4,0),(0,0,0.006)), "Hat": ((0,2,0),(0,0,0.008))}),
                (22, {}),
            ],
        ),
        "Harvest": author_action_clip(
            arms_by_species["LotusCristal"], "LotusCristal_Harvest", 22,
            [
                (1, {}),
                (6, {"Stem": ((0,-6,0),(0,0,-0.006)), "Limbs": ((8,-8,0),(0,0,0.014)), "Hat": ((0,0,0),(0,0,0.016))}),
                (11, {"Stem": ((0,8,0),(0,0,0.016)), "Limbs": ((-10,10,0),(0,0,0.028)), "Core": ((0,6,0),(0,0,0.010)), "Hat": ((0,-4,0),(0,0,0.036))}),
                (17, {"Stem": ((0,-2,0),(0,0,0)), "Hat": ((0,2,0),(0,0,0.010))}),
                (22, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["LotusCristal"], "LotusCristal_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0,0,0),(0,0,-0.008)), "Stem": ((-4,-10,-4),(0,0,0)), "Limbs": ((6,-8,6),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((4,8,4),(0,0,0.014))}),
                (8, {"Stem": ((2,4,2),(0,0,0)), "Hat": ((-2,-4,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    return all_actions


def blender_to_roblox_vec(v: Vector) -> list:
    return [round(v.x * SCALE_TO_STUDS, 5), round(v.z * SCALE_TO_STUDS, 5), round(-v.y * SCALE_TO_STUDS, 5)]


def blender_to_roblox_quat(q: Quaternion) -> list:
    return [round(q.x, 6), round(q.z, 6), round(-q.y, 6), round(q.w, 6)]


def round4(x: float) -> float:
    v = round(x, 4)
    return 0.0 if v == -0.0 else v


def bake_species_clips(arm_obj, actions_map: dict):
    arm_obj.animation_data.action = None
    reset_pose(arm_obj)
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


def format_species_lua_block(species: str, clips: dict) -> str:
    lines = [f"\t{species}={{"]
    for clip_name, cdata in clips.items():
        loop_str = "true" if cdata["loop"] else "false"
        lines.append(f"\t\t{clip_name}={{fps={cdata['fps']},loop={loop_str},duration={cdata['duration']},frames={{")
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
        lines.append("\t\t}},")
    lines.append("\t},")
    return "\n".join(lines) + "\n"


def update_lua_file(all_baked: dict):
    with open(OUT_LUA, "r", encoding="utf-8") as f:
        src = f.read()

    # Supprime toute ancienne entrée de nos 6 espèces pilotes si elle existe déjà
    for sp in PILOT_PLANTS:
        pat = re.compile(rf"\n\t{re.escape(sp)}=\{{.*?\n\t\}},", re.DOTALL)
        src = pat.sub("", src)

    # Insère les 6 blocs juste avant la fermeture de CLIPS (`\n}\n-- stylua: ignore end`)
    marker = "\n}\n-- stylua: ignore end"
    if marker not in src:
        raise RuntimeError(f"Marker not found in {OUT_LUA}")

    new_blocks = "".join(format_species_lua_block(sp, all_baked[sp]) for sp in PILOT_PLANTS)
    # Assure verrouillage de Head sur Core pour RafflesiaToxique/DioneeCroqueuse/MaisPopcorn/LotusCristal
    for lock_sp in ("DioneeCroqueuse", "MaisPopcorn", "LotusCristal"):
        if f"{lock_sp} = true" not in src:
            src = src.replace(
                "\tRafflesiaToxique = true,",
                f"\tRafflesiaToxique = true,\n\t{lock_sp} = true,",
            )

    src = src.replace(marker, "\n" + new_blocks.rstrip("\n") + marker, 1)
    with open(OUT_LUA, "w", encoding="utf-8", newline="\n") as f:
        f.write(src)

    import json
    blocks_map = {sp: format_species_lua_block(sp, all_baked[sp]).rstrip("\n") for sp in PILOT_PLANTS}
    with open(os.path.join(PILOT_DIR, "pilot_6_clips_blocks.json"), "w", encoding="utf-8") as jf:
        json.dump(blocks_map, jf, indent=2)


def append_zombie_into_stage(col):
    z_blend = os.path.join(PILOT_DIR, "ZombieBasique", "ZombieBasique_winner.blend")
    with bpy.data.libraries.load(z_blend, link=False) as (df, dt):
        dt.objects = [n for n in df.objects if not n.startswith("Floor") and not n.startswith("Backdrop")]
    arm = None
    for o in dt.objects:
        if o is None or o.type in ("CAMERA", "LIGHT"):
            continue
        col.objects.link(o)
        if o.type == "ARMATURE":
            arm = o
        elif o.type == "EMPTY":
            o.hide_viewport = True
            o.hide_render = True
    if arm:
        arm.location = Vector((0.0, 4.5, 0.0))
        arm.rotation_euler = Euler((0.0, 0.0, math.pi), "XYZ")
        # Anime brièvement le bras/tête/jambes de ZombieBasique pour la vidéo Blender
        for pb in arm.pose.bones:
            pb.rotation_mode = "XYZ"
        act, slot, bag = create_action_with_slot(arm, "ZombieBasique_Showcase")
        keyframes = [
            (1, {"Pelvis": (-5, 0, 0), "Head": (6, 4, 4), "UpperArm.L": (55, -5, 10), "UpperArm.R": (50, 5, -10), "Thigh.L": (15, 0, 0), "Thigh.R": (-15, 0, 0)}),
            (25, {"Pelvis": (-7, 6, 4), "Head": (8, -6, -5), "UpperArm.L": (42, -5, 12), "UpperArm.R": (66, 5, -12), "Thigh.L": (-24, 0, 0), "Thigh.R": (24, 0, 0)}),
            (50, {"Pelvis": (-5, -6, -4), "Head": (5, 6, 5), "UpperArm.L": (68, -5, 8), "UpperArm.R": (42, 5, -8), "Thigh.L": (24, 0, 0), "Thigh.R": (-24, 0, 0)}),
            (72, {"Pelvis": (-14, 0, 0), "Chest": (-14, 0, 0), "Head": (-14, 0, 8), "UpperArm.L": (92, -12, -4), "UpperArm.R": (92, 12, 4), "Thigh.L": (18, 0, 0), "Thigh.R": (-12, 0, 0)}),
            (86, {"Pelvis": (8, -8, 4), "Chest": (14, 8, -5), "Head": (20, 12, -10), "UpperArm.L": (72, 0, 28), "UpperArm.R": (68, 0, -28)}),
            (96, {"Pelvis": (-5, 0, 0), "Head": (6, 4, 4), "UpperArm.L": (55, -5, 10), "UpperArm.R": (50, 5, -10), "Thigh.L": (15, 0, 0), "Thigh.R": (-15, 0, 0)}),
        ]
        for frame, bmap in keyframes:
            bpy.context.scene.frame_set(frame)
            for bname, degs in bmap.items():
                pb = arm.pose.bones.get(bname)
                if not pb:
                    continue
                pb.rotation_euler = Euler([math.radians(a) for a in degs], "XYZ")
                for idx in range(3):
                    path = pb.path_from_id("rotation_euler")
                    fc = bag.fcurves.find(path, index=idx) or bag.fcurves.ensure(path, index=idx, group_name=bname)
                    kp = fc.keyframe_points.insert(frame, pb.rotation_euler[idx], options={"FAST"})
                    kp.interpolation = "BEZIER"
        ad = arm.animation_data
        ad.action = None
        trk = ad.nla_tracks.new()
        st = trk.strips.new("ZShowcase", 1, act)
        st.action_slot = slot
    return arm


def render_showcase_mp4(scene, arms_by_species, all_actions):
    bm_fl = bmesh.new()
    bmesh.ops.create_grid(bm_fl, x_segments=1, y_segments=1, size=9.0)
    me_fl = bpy.data.meshes.new("RosterFloorMesh")
    bm_fl.to_mesh(me_fl)
    bm_fl.free()
    floor = bpy.data.objects.new("RosterFloor", me_fl)
    floor.location = Vector((0, 0, -0.002))
    scene.collection.objects.link(floor)
    mat_fl = bpy.data.materials.new("RosterFloorMat")
    mat_fl.use_nodes = True
    bsdf = mat_fl.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (0.045, 0.06, 0.095, 1.0)
        bsdf.inputs["Roughness"].default_value = 0.55
    floor.data.materials.append(mat_fl)

    world = bpy.data.worlds.new("RosterWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.10, 0.14, 0.21, 1.0)
        bg.inputs["Strength"].default_value = 1.2

    for lname, loc, rot_deg, energy, color in [
        ("KeyLight", (6.5, -4.0, 5.5), (48, 0, 56), 480, (1.0, 0.97, 0.93)),
        ("FillLight", (5.5, 5.0, 3.2), (65, 0, -135), 240, (0.76, 0.88, 1.0)),
        ("RimLight", (-4.5, 0.0, 4.5), (-52, 0, -90), 320, (0.65, 0.92, 1.0)),
    ]:
        ld = bpy.data.lights.new(lname, type="AREA")
        ld.energy = energy
        ld.color = color
        ld.size = 5.5
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        lo.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        scene.collection.objects.link(lo)

    cam_d = bpy.data.cameras.new("RosterCam")
    cam_d.lens = 34.0
    cam_o = bpy.data.objects.new("RosterCam", cam_d)
    cam_o.location = Vector((11.4, 0.0, 2.15))
    cam_o.rotation_euler = (Vector((0.0, 0.0, 0.68)) - cam_o.location).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(cam_o)
    scene.camera = cam_o

    for sp, arm_obj in arms_by_species.items():
        acts = all_actions[sp]
        ad = arm_obj.animation_data
        ad.action = None
        for t in list(ad.nla_tracks):
            ad.nla_tracks.remove(t)
        trk = ad.nla_tracks.new()
        trk.name = "PreviewSeq"
        s_idle = trk.strips.new("Idle", 1, acts["Idle"][0])
        s_idle.action_slot = acts["Idle"][1]
        s_idle.frame_end = 60
        act_key = "Shoot" if "Shoot" in acts else "ShootL"
        s_act = trk.strips.new(act_key, 61, acts[act_key][0])
        s_act.action_slot = acts[act_key][1]
        s_act.blend_in = 3
        s_act.blend_out = 3
        s_hit = trk.strips.new("Hit", 83, acts["Hit"][0])
        s_hit.action_slot = acts["Hit"][1]
        s_hit.blend_in = 3
        s_hit.blend_out = 3

    scene.render.engine = (
        "BLENDER_EEVEE_NEXT"
        if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
        else "BLENDER_EEVEE"
    )
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 600
    scene.render.resolution_percentage = 100
    scene.frame_start = 1
    scene.frame_end = 96
    if hasattr(scene.render.image_settings, "media_type"):
        scene.render.image_settings.media_type = "VIDEO"
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format = "MPEG4"
    scene.render.ffmpeg.codec = "H264"
    scene.render.ffmpeg.constant_rate_factor = "MEDIUM"
    scene.render.filepath = OUT_MP4
    os.makedirs(os.path.dirname(OUT_MP4), exist_ok=True)
    bpy.ops.render.render(animation=True)


def main():
    scene = clean_scene()
    col = scene.collection
    y_positions = [-4.5, -3.0, -1.5, 0.0, 1.5, 3.0]
    arms = {}
    for sp, y_off in zip(PILOT_PLANTS, y_positions):
        arms[sp] = build_rigged_plant(sp, y_off, col)

    all_actions = build_pilot_actions(arms)
    all_baked = {}
    for sp in PILOT_PLANTS:
        baked, loop_err = bake_species_clips(arms[sp], all_actions[sp])
        all_baked[sp] = baked
        print(f"BAKED {sp}: clips={list(baked.keys())} loop_seam_deg={loop_err}")

    update_lua_file(all_baked)
    print(f"UPDATED_LUA={OUT_LUA}")

    append_zombie_into_stage(col)
    if "--no-video" not in sys.argv:
        render_showcase_mp4(scene, arms, all_actions)
        print(f"RENDERED_MP4={OUT_MP4}")


if __name__ == "__main__":
    main()
