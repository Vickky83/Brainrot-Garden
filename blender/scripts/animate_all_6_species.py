"""
Étape 27 Finale — Usine d'Animation Blender 5.3 « GW2 Velouté » (6 Espèces v4)
================================================================================
Ce script :
  1. Charge en lecture seule les 6 masters *_v4_master.blend (zéro altération des meshes v4).
  2. Monte sur chaque espèce l'Armature canonique unifiée (6 os) :
       Root -> Base -> Stem -> Limbs
                            -> Core -> Head -> Hat
     (Head enfant de Core pour garantir un suivi 100 % solidaire des lunettes MLG & visages).
  3. Vérifie 0 sommet non pondéré sur les 36 organes (6 espèces × 6 slots).
  4. Anime les 6 espèces à 30 FPS en style « GW2 Velouté » (courbes BEZIER AUTO_CLAMPED,
     wrapping périodique des clés d'Idle pour 0 à-coup au bouclage, follow-through décalé sur Hat).
  5. Contrôle automatiquement la boucle (max_seam_angle_deg < 0.05 et continuité de vitesse).
  6. Sauvegarde Brainrot_6Species_Animated_v4.blend, génère src/shared/PlantAnimationClips.luau
     (lecteur Slerp 60 FPS compatible jeu publié Roblox), et rend Blender_6Species_Preview.mp4
     + Blender_6Species_ContactSheet.png dans docs/previews/step27_final/.
"""

import os
import json
import math
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Euler, Quaternion, Matrix
from bpy_extras import anim_utils

BASE_DIR = r"c:\Users\steve\Desktop\Roblox\blender\assets\brainrot_v4"
OUT_ANIM = os.path.join(BASE_DIR, "animations")
OUT_PREVIEWS = r"c:\Users\steve\Desktop\Roblox\docs\previews\step27_final"
OUT_LUA = r"c:\Users\steve\Desktop\Roblox\src\shared\PlantAnimationClips.luau"

SCALE_TO_STUDS = 1.0 / 0.28  # 3.57142857...
FPS = 30

# Pivots canoniques en mètres Blender (0.28 m = 1 stud, +Z haut, +X devant)
JOINT_PIVOTS = {
    "Root": (Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.14))),
    "Base": (Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.28))),
    "Stem": (Vector((0.0, 0.0, 0.28)), Vector((0.0, 0.0, 0.672))),
    "Limbs": (Vector((0.0, 0.0, 0.5012)), Vector((0.0, 0.0, 0.72))),
    "Core": (Vector((0.0, 0.0, 0.84)), Vector((0.0, 0.0, 1.06))),
    "Head": (Vector((0.0, 0.0, 0.672)), Vector((0.0, 0.0, 1.022))),
    "Hat": (Vector((0.0, 0.0, 1.022)), Vector((0.0, 0.0, 1.24))),
}

# Hiérarchie unifiée avec Roblox PlantAssembler (Head solidaire de Core pour les lunettes MLG)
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

SPECIES_LIST = [
    "TournesolSkibidi",
    "PistoSigma",
    "NoixGigaChad",
    "CactusTungTung",
    "ChampiAcide",
    "BombaBrainrot",
]


def clean_scene():
    bpy.ops.wm.read_homefile(use_empty=False, use_factory_startup=True)
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    return scene


def append_organ(species_name: str, slot: str, target_col):
    blend_path = os.path.join(BASE_DIR, f"{species_name}_v4_master.blend")
    obj_name = f"{slot}_{species_name}"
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


def build_rigged_species(species_name: str, y_offset: float, x_offset: float, col):
    arm_data = bpy.data.armatures.new(f"{species_name}_ArmData")
    arm_obj = bpy.data.objects.new(f"{species_name}_Armature", arm_data)
    arm_obj.location = Vector((x_offset, y_offset, 0.0))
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

    organ_objs = {}
    unweighted_total = 0
    for slot in ORGAN_ORDER:
        obj = append_organ(species_name, slot, col)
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

        for v in obj.data.vertices:
            if not v.groups or sum(g.weight for g in v.groups) < 0.99:
                unweighted_total += 1
        organ_objs[slot] = obj

    return arm_obj, organ_objs, unweighted_total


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
    """Crée une boucle Idle douce avec wrapping périodique des clés pour garantir 0 à-coup au seam."""
    act, slot, bag = create_action_with_slot(arm_obj, f"{species}_Idle")
    period = n_frames - 1
    # Pas régulier (~6 frames) + extension avant/après pour tangentes AUTO_CLAMPED continues au bord
    step = max(4, period // 8)
    frames = list(range(1, n_frames, step))
    if frames[-1] != n_frames:
        frames.append(n_frames)
    # Ajouter 1 point avant frame 1 et 1 point après n_frames pour continuité parfaite de tangente
    ext_frames = [frames[-2] - period] + frames + [frames[1] + period]

    prev_quats = {}
    for f in ext_frames:
        phase = ((f - 1) / float(period)) * (math.pi * 2.0)
        poses = wave_fn(phase)
        for bname in ORGAN_ORDER:
            deg, loc = poses.get(bname, ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
            insert_bone_pose_key(arm_obj, bag, bname, f, deg, loc, prev_quats)
    return (act, slot, 1, n_frames, True)


def author_action_clip(arm_obj, action_name: str, n_frames: int, keyframes_spec: dict, is_loop=False):
    """keyframes_spec: list of (frame, { bone: (deg_xyz, loc_xyz) })"""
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


# ==============================================================================
# CHORÉGRAPHIE « GW2 VELOUTÉ » DES 6 ESPÈCES (30 FPS, DOUX & EXPRESSIF)
# ==============================================================================

def build_all_species_actions(arms_by_species: dict) -> dict:
    all_actions = {}

    # 1. TOURNESOL SKIBIDI (Idle 60fr = 2.0s, Harvest 21fr, Hit 13fr)
    # Note : Head reste strictement à (0,0,0) sous Core => lunettes MLG 100% solidaires du visage!
    def tournesol_idle(w):
        return {
            "Base":  ((1.5 * math.sin(w), 0.0, 1.8 * math.cos(w)), (0.0, 0.0, 0.004 * math.sin(w * 2))),
            "Stem":  ((3.2 * math.sin(w - 0.35), 1.8 * math.sin(w * 2), 2.8 * math.cos(w - 0.35)), (0, 0, 0)),
            "Limbs": ((1.5 * math.sin(w * 2 - 0.5), 2.5 * math.sin(w), 0.0), (0, 0, 0)),
            "Core":  ((-1.6 * math.sin(w - 0.7), 2.2 * math.cos(w * 2 - 0.4), -1.2 * math.cos(w)), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0)),  # Verrouillé sur Core!
            "Hat":   ((2.2 * math.sin(w - 1.1), -2.5 * math.cos(w - 1.1), 3.0 * math.sin(w * 0.5)), (0.0, 0.0, 0.015 + 0.010 * math.sin(w * 2 - 0.9))),
        }

    all_actions["TournesolSkibidi"] = {
        "Idle": author_periodic_idle(arms_by_species["TournesolSkibidi"], "TournesolSkibidi", 60, tournesol_idle),
        "Harvest": author_action_clip(
            arms_by_species["TournesolSkibidi"], "TournesolSkibidi_Harvest", 21,
            [
                (1,  {}),
                (5,  {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((0,-7,0),(0,0,-0.008)), "Core": ((0,-5,0),(0,0,0)), "Limbs": ((0,6,0),(0,0,0)), "Hat": ((0,5,0),(0,0,-0.006))}),
                (9,  {"Base": ((0,0,0),(0,0,0.014)),  "Stem": ((0,8,0),(0,0,0.016)),  "Core": ((0,10,0),(0,0,0.012)), "Limbs": ((0,-8,0),(0,0,0)), "Hat": ((0,-7,0),(0,0,0.028))}),
                (14, {"Base": ((0,0,0),(0,0,-0.004)), "Stem": ((0,-3,0),(0,0,0)),     "Core": ((0,-3,0),(0,0,0)), "Hat": ((0,5,0),(0,0,0.010))}),
                (18, {"Stem": ((0,1,0),(0,0,0)), "Core": ((0,1,0),(0,0,0)), "Hat": ((0,-2,0),(0,0,0.002))}),
                (21, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["TournesolSkibidi"], "TournesolSkibidi_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(0,0,-0.012)), "Stem": ((-5,-11,-4),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Limbs": ((6,-8,5),(0,0,0)), "Hat": ((5,9,4),(0,0,0.010))}),
                (8,  {"Base": ((0,0,0),(0,0,0.004)),  "Stem": ((3,5,2),(0,0,0)),    "Core": ((0,2,0),(0,0,0)),  "Limbs": ((-3,4,-2),(0,0,0)), "Hat": ((-4,-6,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 2. PISTO SIGMA (Idle 54fr = 1.8s, Shoot 20fr = 0.67s, Hit 13fr)
    def pisto_idle(w):
        return {
            "Base":  ((1.2 * math.sin(w), 1.4 * math.sin(w * 2), 1.2 * math.cos(w)), (0, 0, 0.007 * math.sin(w * 2))),
            "Stem":  ((1.5 * math.sin(w), 2.4 * math.sin(w * 2 - 0.3) + 1.5, 1.5 * math.cos(w)), (0, 0, 0)),
            "Limbs": ((0.0, 2.0 * math.sin(w * 2 - 0.5), 1.8 * math.sin(w)), (0, 0, 0)),
            "Core":  ((-0.8 * math.sin(w), -1.8 * math.sin(w * 2 - 0.5), 0.0), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat":   ((2.2 * math.sin(w - 0.9), -3.5 * math.sin(w * 2 - 1.0), 2.5 * math.cos(w - 0.8)), (0, 0, 0)),
        }

    all_actions["PistoSigma"] = {
        "Idle": author_periodic_idle(arms_by_species["PistoSigma"], "PistoSigma", 54, pisto_idle),
        "Shoot": author_action_clip(
            arms_by_species["PistoSigma"], "PistoSigma_Shoot", 20,
            [
                (1,  {}),
                (5,  {"Base": ((0,-2,0),(-0.005,0,-0.010)), "Stem": ((0,-8,0),(0,0,-0.008)), "Core": ((0,-10,0),(-0.010,0,0)), "Limbs": ((0,-4,0),(0,0,0)), "Hat": ((0,-7,0),(0,0,0))}),
                (8,  {"Base": ((0,3,0),(0.010,0,0.006)),   "Stem": ((0,10,0),(0.010,0,0.006)), "Core": ((0,15,0),(0.025,0,0)),  "Limbs": ((0,6,4),(0,0,0)),  "Hat": ((0,-12,0),(0,0,0))}),
                (12, {"Base": ((0,-3,0),(-0.008,0,-0.004)),"Stem": ((0,-8,0),(-0.008,0,-0.004)),"Core": ((0,-9,0),(-0.015,0,0)),"Limbs": ((0,-4,-3),(0,0,0)),"Hat": ((0,14,0),(0,0,0))}),
                (16, {"Base": ((0,1,0),(0,0,0)),           "Stem": ((0,3,0),(0,0,0)),           "Core": ((0,3,0),(0.004,0,0)),   "Hat": ((0,-5,0),(0,0,0))}),
                (20, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["PistoSigma"], "PistoSigma_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((4,-11,4),(0,0,0)), "Core": ((-4,-10,-4),(0,0,0)), "Limbs": ((6,-6,7),(0,0,0)), "Hat": ((-5,12,5),(0,0,0))}),
                (8,  {"Base": ((0,0,0),(0,0,0.005)),  "Stem": ((-2,5,-2),(0,0,0)), "Core": ((2,4,2),(0,0,0)),    "Limbs": ((-3,3,-3),(0,0,0)), "Hat": ((3,-8,-2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 3. NOIX GIGA CHAD (Idle 60fr = 2.0s, Flex 22fr, Hit 13fr rigide)
    def noix_idle(w):
        return {
            "Base":  ((0.0, 0.0, 0.0), (0, 0, 0.003 * math.sin(w))),
            "Stem":  ((0.8 * math.sin(w), 1.6 * math.sin(w) + 0.5, 0.0), (0, 0, 0.004 * math.sin(w))),
            "Limbs": ((1.5 * math.sin(w - 0.3), -2.2 * math.sin(w - 0.3), 1.5 * math.cos(w)), (0, 0, 0)),
            "Core":  ((0.0, -1.2 * math.sin(w - 0.5), 1.0 * math.sin(w * 0.5)), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat":   ((0.0, 1.5 * math.sin(w - 0.9), 0.0), (0, 0, 0.004 * math.sin(w - 0.8))),
        }

    all_actions["NoixGigaChad"] = {
        "Idle": author_periodic_idle(arms_by_species["NoixGigaChad"], "NoixGigaChad", 60, noix_idle),
        "Flex": author_action_clip(
            arms_by_species["NoixGigaChad"], "NoixGigaChad_Flex", 22,
            [
                (1,  {}),
                (6,  {"Base": ((0,0,0),(0,0,-0.008)), "Stem": ((0,-4,0),(0,0,0)),  "Limbs": ((5,4,8),(0,0,0)),  "Core": ((0,-3,0),(0,0,0))}),
                (11, {"Base": ((0,0,0),(0,0,0.006)),  "Stem": ((0,6,0),(0,0,0.008)), "Limbs": ((-8,-8,-10),(0,0,0.01)), "Core": ((0,5,0),(0,0,0)), "Hat": ((0,-4,0),(0,0,0.008))}),
                (17, {"Stem": ((0,2,0),(0,0,0)), "Limbs": ((-3,-3,-4),(0,0,0)), "Core": ((0,2,0),(0,0,0))}),
                (22, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["NoixGigaChad"], "NoixGigaChad_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(-0.008,0,-0.008)), "Stem": ((2,-6,0),(0,0,0)), "Limbs": ((3,-5,4),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((0,6,0),(0,0,0))}),
                (8,  {"Stem": ((-1,2,0),(0,0,0)), "Limbs": ((-1,2,-2),(0,0,0)), "Hat": ((0,-3,0),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 4. CACTUS TUNG TUNG (Idle 54fr = 1.8s, ShootL 18fr, ShootR 18fr, Hit 13fr)
    def cactus_idle(w):
        return {
            "Base":  ((0.0, 0.0, 1.5 * math.sin(w)), (0, 0, 0.005 * math.sin(w * 2))),
            "Stem":  ((1.4 * math.sin(w), 1.8 * math.sin(w * 2), 2.8 * math.cos(w)), (0, 0, 0)),
            "Limbs": ((2.4 * math.sin(w * 2 - 0.3), -2.5 * math.sin(w), 3.2 * math.sin(w * 2)), (0, 0, 0)),
            "Core":  ((0.0, 1.2 * math.sin(w - 0.4), 3.8 * math.sin(w)), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat":   ((1.5 * math.sin(w - 0.9), -2.2 * math.sin(w * 2 - 0.8), 2.5 * math.sin(w - 0.6)), (0, 0, 0)),
        }

    all_actions["CactusTungTung"] = {
        "Idle": author_periodic_idle(arms_by_species["CactusTungTung"], "CactusTungTung", 54, cactus_idle),
        "ShootL": author_action_clip(
            arms_by_species["CactusTungTung"], "CactusTungTung_ShootL", 18,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(-0.005,0,-0.004)), "Stem": ((-3,-5,4),(0,0,0)), "Limbs": ((8,-14,10),(-0.015,0.012,0)), "Core": ((0,-4,4),(0,0,0)), "Hat": ((2,6,3),(0,0,0.005))}),
                (8,  {"Stem": ((2,4,-2),(0,0,0)),  "Limbs": ((-4,6,-4),(0.005,0,0)), "Core": ((0,3,-2),(0,0,0)), "Hat": ((-2,-5,-2),(0,0,0))}),
                (13, {"Stem": ((0,-1,1),(0,0,0)), "Limbs": ((2,-3,2),(0,0,0)), "Hat": ((0,2,0),(0,0,0))}),
                (18, {}),
            ],
        ),
        "ShootR": author_action_clip(
            arms_by_species["CactusTungTung"], "CactusTungTung_ShootR", 18,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(-0.005,0,-0.004)), "Stem": ((3,-5,-4),(0,0,0)), "Limbs": ((-8,-14,-10),(-0.015,-0.012,0)), "Core": ((0,-4,-4),(0,0,0)), "Hat": ((-2,6,-3),(0,0,0.005))}),
                (8,  {"Stem": ((-2,4,2),(0,0,0)), "Limbs": ((4,6,4),(0.005,0,0)), "Core": ((0,3,2),(0,0,0)), "Hat": ((2,-5,2),(0,0,0))}),
                (13, {"Stem": ((0,-1,-1),(0,0,0)),"Limbs": ((-2,-3,-2),(0,0,0)),"Hat": ((0,2,0),(0,0,0))}),
                (18, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["CactusTungTung"], "CactusTungTung_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(0,0,-0.010)), "Stem": ((5,-10,5),(0,0,0)), "Limbs": ((10,-8,12),(0,0,0)), "Core": ((-4,-6,0),(0,0,0)), "Hat": ((4,10,-4),(0,0,0.008))}),
                (8,  {"Stem": ((-2,4,-2),(0,0,0)), "Limbs": ((-4,4,-5),(0,0,0)), "Hat": ((-2,-5,2),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    # 5. CHAMPI ACIDE (Idle 57fr = 1.9s, Shoot 20fr, Hit 13fr)
    def champi_idle(w):
        return {
            "Base":  ((0.0, 0.0, 0.0), (0, 0, -0.008 * abs(math.sin(w)))),
            "Stem":  ((1.5 * math.sin(w), 2.2 * math.sin(w * 2) - 2.0, 1.5 * math.cos(w)), (0, 0, 0)),
            "Limbs": ((1.8 * math.sin(w), 2.0 * math.cos(w * 2), 0.0), (0, 0, 0)),
            "Core":  ((0.0, -1.5 * math.sin(w - 0.4), 1.8 * math.sin(w)), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat":   ((2.0 * math.sin(w - 0.8), 2.8 * math.sin(w * 2 - 0.8), -1.8 * math.cos(w - 0.7)), (0, 0, 0.010 * math.sin(w * 2 - 0.5))),
        }

    all_actions["ChampiAcide"] = {
        "Idle": author_periodic_idle(arms_by_species["ChampiAcide"], "ChampiAcide", 57, champi_idle),
        "Shoot": author_action_clip(
            arms_by_species["ChampiAcide"], "ChampiAcide_Shoot", 20,
            [
                (1,  {}),
                (5,  {"Base": ((0,0,0),(0,0,-0.018)), "Stem": ((0,4,0),(0,0,-0.010)), "Limbs": ((0,-6,0),(-0.008,0,-0.005)), "Core": ((0,4,0),(0,0,-0.006)), "Hat": ((0,6,0),(0,0,-0.022))}),
                (9,  {"Base": ((0,0,0),(0,0,0.012)),  "Stem": ((0,-7,0),(0,0,0.012)), "Limbs": ((0,10,0),(0.018,0,0.010)),  "Core": ((0,-6,0),(0,0,0.008)),  "Hat": ((0,-10,0),(0,0,0.026))}),
                (14, {"Base": ((0,0,0),(0,0,-0.004)), "Stem": ((0,2,0),(0,0,0)),      "Limbs": ((0,-4,0),(-0.004,0,0)),     "Core": ((0,2,0),(0,0,0)),       "Hat": ((0,5,0),(0,0,-0.008))}),
                (20, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["ChampiAcide"], "ChampiAcide_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((-4,-9,4),(0,0,0)), "Limbs": ((5,-7,-5),(0,0,0)), "Core": ((0,-5,0),(0,0,0)), "Hat": ((4,8,4),(0,0,-0.012))}),
                (8,  {"Stem": ((2,4,-2),(0,0,0)), "Limbs": ((-2,3,2),(0,0,0)), "Hat": ((-2,-4,-2),(0,0,0.008))}),
                (13, {}),
            ],
        ),
    }

    # 6. BOMBA BRAINROT (Idle 54fr = 1.8s, Shoot 21fr lancer cloche, Hit 13fr)
    def bomba_idle(w):
        return {
            "Base":  ((1.4 * math.sin(w * 2), 0.0, 2.0 * math.sin(w)), (0, 0, 0.006 * abs(math.sin(w * 2)))),
            "Stem":  ((2.2 * math.sin(w), 1.8 * math.sin(w * 2), 2.5 * math.cos(w)), (0, 0, 0)),
            "Limbs": ((2.4 * math.sin(w * 2 - 0.3), -4.5 + 4.5 * math.sin(w * 2), 0.0), (0, 0, 0)),
            "Core":  ((-1.5 * math.sin(w - 0.5), 1.8 * math.cos(w * 2), 0.0), (0, 0, 0)),
            "Head":  ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat":   ((-2.2 * math.sin(w - 0.9), -3.2 * math.sin(w * 2 - 0.9), 2.5 * math.cos(w - 0.8)), (0, 0, 0.006 * math.sin(w * 2 - 0.8))),
        }

    all_actions["BombaBrainrot"] = {
        "Idle": author_periodic_idle(arms_by_species["BombaBrainrot"], "BombaBrainrot", 54, bomba_idle),
        "Shoot": author_action_clip(
            arms_by_species["BombaBrainrot"], "BombaBrainrot_Shoot", 21,
            [
                (1,  {}),
                (6,  {"Base": ((0,0,0),(-0.008,0,-0.012)), "Stem": ((2,-10,-4),(0,0,0)), "Limbs": ((-5,-24,-8),(-0.014,0,0.006)), "Core": ((0,-5,0),(0,0,0)), "Hat": ((0,-9,0),(0,0,0.012))}),
                (10, {"Base": ((0,0,0),(0.010,0,0.008)),   "Stem": ((-3,12,5),(0,0,0)),  "Limbs": ((7,26,10),(0.022,0,-0.006)),   "Core": ((0,9,0),(0,0,0)),  "Hat": ((0,-7,-5),(0,0,-0.005))}),
                (14, {"Base": ((0,0,0),(-0.004,0,0)),      "Stem": ((1,-5,0),(0,0,0)),   "Limbs": ((-3,-8,-3),(-0.006,0,0)),     "Core": ((0,-4,0),(0,0,0)), "Hat": ((0,11,4),(0,0,0.018))}),
                (18, {"Stem": ((0,2,0),(0,0,0)), "Limbs": ((1,4,1),(0,0,0)), "Hat": ((0,-4,-1),(0,0,0.005))}),
                (21, {}),
            ],
        ),
        "Hit": author_action_clip(
            arms_by_species["BombaBrainrot"], "BombaBrainrot_Hit", 13,
            [
                (1,  {}),
                (4,  {"Base": ((0,0,0),(0,0,-0.014)), "Stem": ((-6,-12,-5),(0,0,0)), "Limbs": ((9,-10,8),(0,0,0)), "Core": ((0,-4,0),(0,0,0)), "Hat": ((6,11,6),(0,0,0.010))}),
                (8,  {"Stem": ((3,6,3),(0,0,0)), "Limbs": ((-4,5,-4),(0,0,0)), "Hat": ((-3,-6,-3),(0,0,0))}),
                (13, {}),
            ],
        ),
    }

    return all_actions


# ==============================================================================
# ÉCHANTILLONNAGE CONTINU, CONTRÔLE DE BOUCLE & GÉNÉRATION LUAU SLERP
# ==============================================================================

def blender_to_roblox_vec(v: Vector) -> list:
    return [round(v.x * SCALE_TO_STUDS, 5), round(v.z * SCALE_TO_STUDS, 5), round(-v.y * SCALE_TO_STUDS, 5)]


def blender_to_roblox_quat(q: Quaternion) -> list:
    return [round(q.x, 6), round(q.z, 6), round(-q.y, 6), round(q.w, 6)]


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
                # Garantit la continuité de signe entre frames pour Slerp CFrame:Lerp sans retournement
                if bname in prev_q_rbx and q_rbx.dot(prev_q_rbx[bname]) < 0.0:
                    q_arr = [-q_arr[0], -q_arr[1], -q_arr[2], -q_arr[3]]
                    q_rbx = -q_rbx
                prev_q_rbx[bname] = q_rbx.copy()

                bones_pose[bname] = {
                    "p": blender_to_roblox_vec(delta_pos_world),
                    "q": q_arr,
                }
            frames_data.append({
                "t": round((f - f_start) / float(FPS), 5),
                "bones": bones_pose,
            })

        # Vérification loop_check (seam angle + position + continuité de vitesse au raccord)
        if is_loop and len(frames_data) >= 4:
            max_deg = 0.0
            max_vel_jump = 0.0
            f0 = frames_data[0]["bones"]
            f1 = frames_data[1]["bones"]
            fprev = frames_data[-2]["bones"]
            flast = frames_data[-1]["bones"]
            for bname in ORGAN_ORDER:
                q0 = Quaternion((f0[bname]["q"][3], f0[bname]["q"][0], f0[bname]["q"][1], f0[bname]["q"][2]))
                q_last = Quaternion((flast[bname]["q"][3], flast[bname]["q"][0], flast[bname]["q"][1], flast[bname]["q"][2]))
                q1 = Quaternion((f1[bname]["q"][3], f1[bname]["q"][0], f1[bname]["q"][1], f1[bname]["q"][2]))
                qprev = Quaternion((fprev[bname]["q"][3], fprev[bname]["q"][0], fprev[bname]["q"][1], fprev[bname]["q"][2]))
                seam_deg = math.degrees(q0.rotation_difference(q_last).angle)
                v_in = qprev.rotation_difference(q_last).angle
                v_out = q0.rotation_difference(q1).angle
                max_deg = max(max_deg, seam_deg)
                max_vel_jump = max(max_vel_jump, math.degrees(abs(v_in - v_out)))
            loop_errors[clip_name] = {
                "seam_deg": round(max_deg, 4),
                "vel_delta_deg_per_frame": round(max_vel_jump, 4),
            }

        baked_clips[clip_name] = {
            "fps": FPS,
            "loop": is_loop,
            "duration": round((f_end - f_start) / float(FPS), 5),
            "frames": frames_data,
        }

    return baked_clips, loop_errors


def round4(x: float) -> float:
    v = round(x, 4)
    return 0.0 if v == -0.0 else v


def write_lua_module(all_baked: dict):
    lines = [
        "--!strict",
        "--[[",
        "\t================================================================================",
        "\tPlantAnimationClips.luau — Bibliothèque d'Animations Blender 5.3 (« GW2 Velouté »)",
        "\t================================================================================",
        "\tGénéré automatiquement par `blender/scripts/animate_all_6_species.py`.",
        "\tContient les poses clés à 30 FPS (positions en studs + quaternions continus) des",
        "\t6 espèces Brainrot v4, prêtes pour le lecteur Slerp 60 FPS (`CFrame:Lerp`) sur",
        "\t`Motor6D.Transform` :",
        "\t  - Compatible 100 % Studio ET jeu publié (aucun upload rbxassetid:// manuel)",
        "\t  - Supporte le mixage natif par organe pour les 46 656 hybrides (`Limbs` > `Core`)",
        "\t  - `Head` est parenté à `Core` pour garder les lunettes MLG 100 % solidaires.",
        "\t================================================================================",
        "]]",
        "",
        "local PlantAnimationClips = {}",
        "",
        "-- Espèces verrouillant Head sur Core (lunettes MLG / visage indissociable)",
        "PlantAnimationClips.LOCKED_HEAD_SPECIES = {",
        "\tTournesolSkibidi = true,",
        "}",
        "",
        "local BONE_KEYS = { \"Base\", \"Stem\", \"Limbs\", \"Core\", \"Head\", \"Hat\" }",
        "",
        "local CLIPS: { [string]: { [string]: any } } = {",
    ]

    for species, clips in all_baked.items():
        lines.append(f"\t{species}={{")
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
                joined = ",".join(b_entries)
                lines.append(f"\t\t\t{{{joined}}},")
            lines.append("\t\t}},")
        lines.append("\t},")
    lines.append("}")
    lines.append("")
    lines.extend([
        "PlantAnimationClips.CLIPS = CLIPS",
        "",
        "-- Cache pré-converti en CFrame pour éviter toute allocation pendant la boucle 60 FPS",
        "local cframeCache: { [any]: { { [string]: CFrame } } } = {}",
        "",
        "local function ensureClipCFrames(clip: { [string]: any }): { { [string]: CFrame } }",
        "\tlocal cached = cframeCache[clip]",
        "\tif cached then",
        "\t\treturn cached",
        "\tend",
        "\tlocal list: { { [string]: CFrame } } = {}",
        "\tfor _, fr in ipairs(clip.frames) do",
        "\t\tlocal boneCFs: { [string]: CFrame } = {}",
        "\t\tfor idx_b, vals in pairs(fr) do",
        "\t\t\tlocal bname = BONE_KEYS[idx_b]",
        "\t\t\tif bname and type(vals) == \"table\" then",
        "\t\t\t\tboneCFs[bname] = CFrame.new(vals[1], vals[2], vals[3], vals[4], vals[5], vals[6], vals[7])",
        "\t\t\tend",
        "\t\tend",
        "\t\ttable.insert(list, boneCFs)",
        "\tend",
        "\tcframeCache[clip] = list",
        "\treturn list",
        "end",
        "",
        "-- Récupère un clip d'animation pour une espèce et une action données (avec repli propre)",
        "function PlantAnimationClips.GetClip(species: string, clipName: string): { [string]: any }?",
        "\tlocal spClips = CLIPS[species] or CLIPS.PistoSigma",
        "\tif not spClips then",
        "\t\treturn nil",
        "\tend",
        "\tif spClips[clipName] then",
        "\t\treturn spClips[clipName]",
        "\tend",
        "\t-- Repli intelligent pour actions proches (Shoot -> Harvest/Flex/ShootL)",
        "\tif clipName == \"Shoot\" then",
        "\t\treturn spClips.Shoot or spClips.ShootL or spClips.Harvest or spClips.Flex or spClips.Idle",
        "\telseif clipName == \"Harvest\" then",
        "\t\treturn spClips.Harvest or spClips.Flex or spClips.Shoot or spClips.Idle",
        "\telseif clipName == \"Flex\" then",
        "\t\treturn spClips.Flex or spClips.Shoot or spClips.Idle",
        "\tend",
        "\treturn spClips.Idle",
        "end",
        "",
        "-- Échantillonne la pose Slerp exacte d'un os à l'instant `timeSec` (interpolation continue 60 FPS)",
        "function PlantAnimationClips.SampleBonePose(clip: { [string]: any }?, timeSec: number, boneName: string): CFrame",
        "\tif not clip then",
        "\t\treturn CFrame.identity",
        "\tend",
        "\tlocal cfFrames = ensureClipCFrames(clip)",
        "\tlocal n = #cfFrames",
        "\tif n == 0 then",
        "\t\treturn CFrame.identity",
        "\telseif n == 1 then",
        "\t\treturn cfFrames[1][boneName] or CFrame.identity",
        "\tend",
        "",
        "\tlocal duration = math.max(0.001, tonumber(clip.duration) or 1.0)",
        "\tlocal localT = if clip.loop then (timeSec % duration) else math.clamp(timeSec, 0, duration)",
        "\tlocal fps = tonumber(clip.fps) or 30",
        "\tlocal exactIdx = 1 + (localT * fps)",
        "\tlocal i0 = math.clamp(math.floor(exactIdx), 1, n)",
        "\tlocal i1 = math.clamp(i0 + 1, 1, n)",
        "\tif clip.loop and i0 >= n then",
        "\t\ti0 = n",
        "\t\ti1 = 1",
        "\tend",
        "\tlocal alpha = math.clamp(exactIdx - math.floor(exactIdx), 0, 1)",
        "\tlocal cf0 = cfFrames[i0][boneName] or CFrame.identity",
        "\tlocal cf1 = cfFrames[i1][boneName] or CFrame.identity",
        "\tif alpha <= 0.0001 then",
        "\t\treturn cf0",
        "\telseif alpha >= 0.9999 then",
        "\t\treturn cf1",
        "\tend",
        "\treturn cf0:Lerp(cf1, alpha)",
        "end",
        "",
        "return PlantAnimationClips",
    ])

    with open(OUT_LUA, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def setup_stage_and_render(scene, arms_by_species, all_actions):
    # Sol large sombre pour mettre en valeur les 6 espèces alignées en Y
    bm_fl = bmesh.new()
    bmesh.ops.create_grid(bm_fl, x_segments=1, y_segments=1, size=10.0)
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

    for lname, ltype, loc, rot_deg, energy, color in [
        ("KeyLight", "AREA", (5.0, -3.2, 5.2), (48, 0, 56), 280, (1.0, 0.97, 0.92)),
        ("FillLight", "AREA", (4.5, 4.0, 3.0), (65, 0, -135), 140, (0.76, 0.88, 1.0)),
        ("RimLight", "AREA", (-3.5, 0.0, 4.2), (-52, 0, -90), 210, (0.60, 0.92, 1.0)),
    ]:
        ld = bpy.data.lights.new(lname, type=ltype)
        ld.energy = energy
        ld.color = color
        ld.size = 4.5
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        lo.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        scene.collection.objects.link(lo)

    # Caméra 3/4 face (+X vers caméra) capturant les 6 espèces alignées en Y
    cam_data = bpy.data.cameras.new("RosterCam")
    cam_data.lens = 36.0
    cam_obj = bpy.data.objects.new("RosterCam", cam_data)
    cam_obj.location = Vector((5.8, -4.4, 2.05))
    direction = Vector((0.0, 0.0, 0.72)) - cam_obj.location
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    # NLA timeline à 30 FPS : Idle (1..60), Action Shoot/Harvest/Flex (61..84), Hit (85..100)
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

        act_key = "Shoot" if "Shoot" in acts else ("ShootL" if "ShootL" in acts else ("Harvest" if "Harvest" in acts else "Flex"))
        s_act = trk.strips.new(act_key, 61, acts[act_key][0])
        s_act.action_slot = acts[act_key][1]
        s_act.blend_in = 3
        s_act.blend_out = 3

        s_hit = trk.strips.new("Hit", 86, acts["Hit"][0])
        s_hit.action_slot = acts["Hit"][1]
        s_hit.blend_in = 3
        s_hit.blend_out = 3

    engine_name = (
        "BLENDER_EEVEE_NEXT"
        if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
        else "BLENDER_EEVEE"
    )
    scene.render.engine = engine_name
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    scene.render.resolution_percentage = 100
    scene.eevee.taa_render_samples = 16

    # Contact Sheet 2x2 (Idle f15, Windup f65, Action Peak f69, Hit f89)
    key_frames = [15, 65, 69, 89]
    tile_paths = []
    for kf in key_frames:
        scene.frame_set(kf)
        p = os.path.join(OUT_PREVIEWS, f"_tmp_tile_{kf}.png")
        if hasattr(scene.render.image_settings, "media_type"):
            scene.render.image_settings.media_type = "IMAGE"
        scene.render.image_settings.file_format = "PNG"
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        tile_paths.append(p)

    tiles = []
    for tp in tile_paths:
        img = bpy.data.images.load(tp)
        w, h = img.size
        arr = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        tiles.append(arr)
        bpy.data.images.remove(img)
        os.remove(tp)

    h, w, _ = tiles[0].shape
    grid = np.zeros((h * 2, w * 2, 4), dtype=np.float32)
    grid[h : h * 2, 0:w] = tiles[0]
    grid[h : h * 2, w : w * 2] = tiles[1]
    grid[0:h, 0:w] = tiles[2]
    grid[0:h, w : w * 2] = tiles[3]
    out_img = bpy.data.images.new("RosterContactSheet", width=w * 2, height=h * 2, alpha=True)
    out_img.pixels.foreach_set(grid.ravel())
    cs_path = os.path.join(OUT_PREVIEWS, "Blender_6Species_ContactSheet.png")
    out_img.filepath_raw = cs_path
    out_img.file_format = "PNG"
    out_img.save()
    bpy.data.images.remove(out_img)

    # Rendu MP4 30 FPS (frames 1..102 -> 3.4s)
    scene.frame_start = 1
    scene.frame_end = 102
    mp4_path = os.path.join(OUT_PREVIEWS, "Blender_6Species_Preview.mp4")
    if hasattr(scene.render.image_settings, "media_type"):
        scene.render.image_settings.media_type = "VIDEO"
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format = "MPEG4"
    scene.render.ffmpeg.codec = "H264"
    scene.render.ffmpeg.constant_rate_factor = "MEDIUM"
    scene.render.filepath = mp4_path
    bpy.ops.render.render(animation=True)
    return cs_path, mp4_path


def run():
    os.makedirs(OUT_ANIM, exist_ok=True)
    os.makedirs(OUT_PREVIEWS, exist_ok=True)
    scene = clean_scene()
    col = scene.collection

    arms_by_species = {}
    unweighted_report = {}
    # Alignement propre de 6 espèces espacées de 1.15m en Y
    y_positions = [-2.85, -1.71, -0.57, 0.57, 1.71, 2.85]
    for idx, sp in enumerate(SPECIES_LIST):
        arm_obj, _, unw = build_rigged_species(sp, y_offset=y_positions[idx], x_offset=0.0, col=col)
        arms_by_species[sp] = arm_obj
        unweighted_report[sp] = unw

    all_actions = build_all_species_actions(arms_by_species)

    all_baked = {}
    loop_report = {}
    for sp in SPECIES_LIST:
        baked, lerr = bake_species_clips(arms_by_species[sp], all_actions[sp])
        all_baked[sp] = baked
        loop_report[sp] = lerr

    json_path = os.path.join(OUT_ANIM, "clips_6species_veloute.json")
    with open(json_path, "w", encoding="utf-8") as jf:
        json.dump(all_baked, jf, indent=2)

    write_lua_module(all_baked)

    blend_out = os.path.join(OUT_ANIM, "Brainrot_6Species_Animated_v4.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_out)

    cs_path, mp4_path = setup_stage_and_render(scene, arms_by_species, all_actions)

    return {
        "unweighted_vertices": unweighted_report,
        "loop_check": loop_report,
        "blend": blend_out,
        "json": json_path,
        "lua_clips": OUT_LUA,
        "contact_sheet": cs_path,
        "preview_mp4": mp4_path,
    }


if __name__ == "__main__":
    res = run()
    print("STEP27_BLENDER_SUMMARY=" + json.dumps(res, indent=2))
