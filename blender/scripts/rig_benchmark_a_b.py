"""
Étape 27 — Option B : Armature Canonique 6 Os + Keyframes PvZ GW2 dans Blender 5.3
===================================================================================
Ce script :
  1. Charge sans modifier les masters *_v4_master.blend deux plantes témoins :
     - PistoSigma (pur)
     - Hybrid_TournesolBomba (TournesolSkibidi + Limbs de BombaBrainrot)
  2. Crée pour chacune une Armature canonique à 6 os (Root -> Base -> Stem -> Limbs/Core/Head -> Hat)
     et lie rigidement (1.0) chaque organe MeshPart à son os.
  3. Anime 3 clips expressifs PvZ GW2 (Idle boucle, Shoot/Throw, Hit) via l'API Blender 5.3 channelbags.
  4. Vérifie 0 sommet non pondéré + continuité de boucle (max_delta < 0.05 deg).
  5. Sauvegarde le .blend, exporte les .fbx Roblox, génère optionB_keyframes.json +
     src/shared/OptionBKeyframeClips.luau, et rend ContactSheet PNG + Preview MP4.
"""

import os
import json
import math
import bpy
from mathutils import Vector, Euler, Quaternion, Matrix
from bpy_extras import anim_utils

BASE_DIR = r"c:\Users\steve\Desktop\Roblox\blender\assets\brainrot_v4"
OUT_BENCH = os.path.join(BASE_DIR, "benchmark_ab")
OUT_PREVIEWS = r"c:\Users\steve\Desktop\Roblox\docs\previews\step27_ab"
OUT_LUA = r"c:\Users\steve\Desktop\Roblox\src\shared\OptionBKeyframeClips.luau"

SCALE_TO_STUDS = 1.0 / 0.28  # 3.57142857...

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

BONE_PARENTS = {
    "Root": None,
    "Base": "Root",
    "Stem": "Base",
    "Limbs": "Stem",
    "Core": "Stem",
    "Head": "Stem",
    "Hat": "Head",
}

ORGAN_ORDER = ["Base", "Stem", "Limbs", "Core", "Head", "Hat"]


def clean_scene():
    bpy.ops.wm.read_homefile(use_empty=False, use_factory_startup=True)
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    scene.render.fps = 24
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
    # Normalise transform directement sur les données mesh (zéro dépendance context bpy.ops)
    if obj.matrix_basis != Matrix.Identity(4):
        obj.data.transform(obj.matrix_basis)
        obj.matrix_basis = Matrix.Identity(4)
    return obj


def build_rigged_plant(name: str, parts_spec: dict, y_offset: float, col):
    arm_data = bpy.data.armatures.new(f"{name}_ArmData")
    arm_obj = bpy.data.objects.new(f"{name}_Armature", arm_data)
    arm_obj.location = Vector((0.0, y_offset, 0.0))
    col.objects.link(arm_obj)

    bpy.context.view_layer.update()
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    with bpy.context.temp_override(object=arm_obj, active_object=arm_obj, selected_objects=[arm_obj], selected_editable_objects=[arm_obj]):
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

    # Append & rigid skin each organ mesh
    organ_objs = {}
    unweighted_total = 0
    for slot in ORGAN_ORDER:
        src_sp = parts_spec[slot]
        obj = append_organ(src_sp, slot, col)
        obj.name = f"{name}_{slot}"
        obj.parent = arm_obj
        obj.location = Vector((0.0, 0.0, 0.0))

        # Vertex group rigide 1.0 sur l'os du même nom
        obj.vertex_groups.clear()
        vg = obj.vertex_groups.new(name=slot)
        v_indices = [v.index for v in obj.data.vertices]
        if v_indices:
            vg.add(v_indices, 1.0, "REPLACE")
        # Armature modifier
        for m in list(obj.modifiers):
            if m.type == "ARMATURE":
                obj.modifiers.remove(m)
        mod = obj.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm_obj
        mod.use_vertex_groups = True

        # Vérification 0 sommet non pondéré
        for v in obj.data.vertices:
            if not v.groups or sum(g.weight for g in v.groups) < 0.99:
                unweighted_total += 1
        organ_objs[slot] = obj

    return arm_obj, organ_objs, unweighted_total


def set_bone_key(arm_obj, bag, bone_name: str, frame: int, world_deg_xyz=(0.0, 0.0, 0.0), world_loc_xyz=(0.0, 0.0, 0.0)):
    """Pose un os avec des angles (Roll_X, Pitch_Y, Yaw_Z) et translation exprimés en espace Monde-Plante (+X avant, +Y gauche, +Z haut)."""
    pb = arm_obj.pose.bones[bone_name]
    r_bone = pb.bone.matrix_local.to_3x3()
    r_bone_inv = r_bone.inverted()
    q_world = Euler((math.radians(world_deg_xyz[0]), math.radians(world_deg_xyz[1]), math.radians(world_deg_xyz[2])), "XYZ").to_quaternion()
    # Convertit rotation & translation Monde-Plante vers l'espace local PoseBone
    m_local = r_bone_inv @ q_world.to_matrix() @ r_bone
    q = m_local.to_quaternion().normalized()
    v_local = r_bone_inv @ Vector(world_loc_xyz)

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
        kp = fc.keyframe_points.insert(frame, pb.location[idx], options={"FAST"})
        kp.interpolation = "BEZIER"
        kp.handle_left_type = "AUTO_CLAMPED"
        kp.handle_right_type = "AUTO_CLAMPED"


def reset_pose(arm_obj):
    for pb in arm_obj.pose.bones:
        pb.location = Vector((0.0, 0.0, 0.0))
        pb.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))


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


def author_pisto_actions(arm_obj):
    actions = {}

    # 1. IDLE (1..25 boucle exacte) — S-wave fière & rebond élastique GW2
    act, slot, bag = create_action_with_slot(arm_obj, "PistoSigma_Idle")
    for f, b_deg, s_deg, c_deg, l_deg, h_deg, hat_deg, b_z in [
        (1,  (0, 0, 0),    (0, 2, 0),    (0, -1, 0),   (0, 0, 0),    (0, 0, 0),   (0, 0, 0),    0.0),
        (7,  (2, -1, 2),   (2, 5, 3),    (-1, -4, 2),  (0, 3, 2),    (2, 3, 2),   (3, -6, 4),   0.012),
        (13, (0, 0, 0),    (0, 0, 0),    (0, 2, 0),    (0, -2, 0),   (0, 0, 0),   (0, 5, 0),   -0.014),
        (19, (-2, -1, -2), (-2, 5, -3),  (1, -4, -2),  (0, 3, -2),   (-2, 3, -2), (-3, -6, -4), 0.012),
        (25, (0, 0, 0),    (0, 2, 0),    (0, -1, 0),   (0, 0, 0),    (0, 0, 0),   (0, 0, 0),    0.0),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, b_deg, (0, 0, b_z))
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, (0, 0, 0))
        set_bone_key(arm_obj, bag, "Core", f, c_deg, (0, 0, 0))
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, (0, 0, 0))
        set_bone_key(arm_obj, bag, "Head", f, h_deg, (0, 0, 0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, (0, 0, 0))
    actions["Idle"] = (act, slot, 1, 25, True)

    # 2. SHOOT (1..19) — Anticipation -> Coup de tête bouche GW2 -> Recul ressort + fouetté feuille
    act, slot, bag = create_action_with_slot(arm_obj, "PistoSigma_Shoot")
    for f, b_deg, b_loc, s_deg, s_loc, c_deg, c_loc, l_deg, h_deg, hat_deg in [
        (1,  (0,0,0),    (0,0,0),      (0,0,0),     (0,0,0),      (0,0,0),    (0,0,0),     (0,0,0),    (0,0,0),   (0,0,0)),
        (4,  (0,-4,0),   (-0.01,0,-0.02), (0,-12,0), (0,0,-0.018), (0,-16,0),  (-0.02,0,0), (0,-6,0),   (0,-8,0),  (0,-12,0)), # Squash / Windup
        (6,  (0,5,0),    (0.02,0,0.012), (0,14,0),   (0.02,0,0.015), (0,24,0), (0.045,0,0), (0,10,8),   (0,10,0),  (0,-18,0)), # SNAP FIRING (+X)
        (9,  (0,-5,0),   (-0.015,0,-0.01), (0,-14,0),(-0.015,0,-0.01),(0,-18,0),(-0.03,0,0),(0,-8,-5),  (0,-10,0), (0,22,0)),  # Recoil + Hat whip
        (13, (0,2,0),    (0,0,0.005),  (0,6,0),     (0,0,0),      (0,7,0),    (0.01,0,0),  (0,3,0),    (0,4,0),   (0,-10,0)), # Overshoot
        (16, (0,-1,0),   (0,0,0),      (0,-2,0),    (0,0,0),      (0,-3,0),   (0,0,0),     (0,0,0),    (0,-2,0),  (0,4,0)),   # Settle
        (19, (0,0,0),    (0,0,0),      (0,0,0),     (0,0,0),      (0,0,0),    (0,0,0),     (0,0,0),    (0,0,0),   (0,0,0)),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, b_deg, b_loc)
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, s_loc)
        set_bone_key(arm_obj, bag, "Core", f, c_deg, c_loc)
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Head", f, h_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, (0,0,0))
    actions["Shoot"] = (act, slot, 1, 19, False)

    # 3. HIT (1..13) — Morsure zombie
    act, slot, bag = create_action_with_slot(arm_obj, "PistoSigma_Hit")
    for f, s_deg, c_deg, l_deg, hat_deg, b_z in [
        (1,  (0,0,0),    (0,0,0),    (0,0,0),    (0,0,0),    0.0),
        (3,  (6,-16,6),  (-6,-18,-8),(10,-10,12),(-8,16,8), -0.025),
        (6,  (-5,9,-5),  (5,10,6),   (-6,6,-8),  (6,-16,-6), 0.01),
        (9,  (2,-4,2),   (-2,-4,-2), (2,0,2),    (-3,7,3),  -0.005),
        (13, (0,0,0),    (0,0,0),    (0,0,0),    (0,0,0),    0.0),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, (0,0,0), (0,0,b_z))
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Core", f, c_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Head", f, (0,0,0), (0,0,0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, (0,0,0))
    actions["Hit"] = (act, slot, 1, 13, False)
    return actions


def author_hybrid_actions(arm_obj):
    actions = {}

    # 1. IDLE (1..25 boucle) — Tournesol dansant + Bras dynamite énergétique
    act, slot, bag = create_action_with_slot(arm_obj, "TournesolBomba_Idle")
    for f, b_deg, s_deg, l_deg, c_deg, h_deg, hat_loc, hat_deg in [
        (1,  (0,0,0),    (0,0,0),    (0,-4,0),   (0,0,0),   (0,0,0),    (0,0,0.0),    (0,0,0)),
        (7,  (2,0,3),    (4,2,4),    (3,-10,4),  (-2,0,-2), (3,3,2),    (0,0,0.026),  (2,0,-6)),
        (13, (0,0,0),    (0,-2,0),   (0,2,0),    (0,2,0),   (0,-2,0),   (0,0,0.005),  (0,0,0)),
        (19, (-2,0,-3),  (-4,2,-4),  (-3,-10,-4),(2,0,2),   (-3,3,-2),  (0,0,0.026),  (-2,0,6)),
        (25, (0,0,0),    (0,0,0),    (0,-4,0),   (0,0,0),   (0,0,0),    (0,0,0.0),    (0,0,0)),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, b_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Core", f, c_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Head", f, h_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, hat_loc)
    actions["Idle"] = (act, slot, 1, 25, True)

    # 2. SHOOT (1..19) — Lancer en cloche dynamique de la dynamite par Limbs BombaBrainrot
    # Note : Core et Head tournent solidairement (Core jamais en retrait derrière les pétales)
    act, slot, bag = create_action_with_slot(arm_obj, "TournesolBomba_Shoot")
    for f, b_loc, s_deg, l_deg, l_loc, c_deg, h_deg, hat_deg, hat_loc in [
        (1,  (0,0,0),       (0,0,0),    (0,0,0),       (0,0,0),        (0,0,0),   (0,0,0),    (0,0,0),   (0,0,0)),
        (4,  (0,0,-0.018),  (4,-14,-6), (-8,-34,-12),  (-0.02,0,0.01), (0,-6,0),  (0,-8,0),   (0,-14,0), (0,0,0.02)),
        (6,  (0.015,0,0.01),(-4,16,8),  (10,36,14),    (0.035,0,-0.01),(0,14,2),  (0,12,2),   (0,-10,-8),(0,0,-0.01)),
        (9,  (-0.01,0,0),   (2,-9,0),   (-4,-12,-4),   (-0.01,0,0),    (0,-6,0),  (0,-7,0),   (0,16,6),  (0,0,0.035)),
        (13, (0,0,0),       (0,4,0),    (2,7,2),       (0,0,0),        (0,4,0),   (0,4,0),    (0,-7,-2), (0,0,0.01)),
        (16, (0,0,0),       (0,-2,0),   (0,-2,0),      (0,0,0),        (0,-1,0),  (0,-2,0),   (0,3,0),   (0,0,0)),
        (19, (0,0,0),       (0,0,0),    (0,0,0),       (0,0,0),        (0,0,0),   (0,0,0),    (0,0,0),   (0,0,0)),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, (0,0,0), b_loc)
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, l_loc)
        set_bone_key(arm_obj, bag, "Core", f, c_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Head", f, h_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, hat_loc)
    actions["Shoot"] = (act, slot, 1, 19, False)

    # 3. HIT (1..13) — Secousse morsure sur TournesolBomba (Head & Core solidaires sous Stem pour 0 clipping MLG)
    act, slot, bag = create_action_with_slot(arm_obj, "TournesolBomba_Hit")
    for f, s_deg, l_deg, c_deg, h_deg, hat_deg, b_z in [
        (1,  (0,0,0),     (0,0,0),    (0,0,0), (0,0,0), (0,0,0),    0.0),
        (3,  (-10,-20,-8),(14,-16,12),(0,0,0), (0,0,0), (10,14,10),-0.022),
        (6,  (6,10,5),    (-8,10,-8), (0,0,0), (0,0,0), (-8,-10,-8),0.012),
        (9,  (-2,-4,-2),  (3,-4,3),   (0,0,0), (0,0,0), (3,4,3),   -0.004),
        (13, (0,0,0),     (0,0,0),    (0,0,0), (0,0,0), (0,0,0),    0.0),
    ]:
        set_bone_key(arm_obj, bag, "Base", f, (0,0,0), (0,0,b_z))
        set_bone_key(arm_obj, bag, "Stem", f, s_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Limbs", f, l_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Core", f, c_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Head", f, h_deg, (0,0,0))
        set_bone_key(arm_obj, bag, "Hat", f, hat_deg, (0,0,0))
    actions["Hit"] = (act, slot, 1, 13, False)
    return actions


def blender_to_roblox_vec(v: Vector) -> list:
    # (x, y, z)_blender -> (x, z, -y)_roblox * SCALE_TO_STUDS
    return [round(v.x * SCALE_TO_STUDS, 5), round(v.z * SCALE_TO_STUDS, 5), round(-v.y * SCALE_TO_STUDS, 5)]


def blender_to_roblox_quat(q: Quaternion) -> list:
    # Rotation propre det=+1 : (qx, qy, qz, qw)_blender -> (qx, qz, -qy, qw)_roblox
    return [round(q.x, 6), round(q.z, 6), round(-q.y, 6), round(q.w, 6)]


def bake_actions_for_roblox(arm_obj, actions_map: dict):
    # Enregistre les matrices relatives de repos (sans rotation d'os dans Armature rest)
    arm_obj.animation_data.action = None
    reset_pose(arm_obj)
    bpy.context.view_layer.update()

    # Rest world bone origins (toutes les orientations restent alignées sur monde pour matcher nos Motor6D sans rotation)
    baked_clips = {}
    loop_errors = {}

    for clip_name, (act, slot, f_start, f_end, is_loop) in actions_map.items():
        arm_obj.animation_data.action = act
        if hasattr(arm_obj.animation_data, "action_slot") and slot is not None:
            arm_obj.animation_data.action_slot = slot
        frames_data = []
        for f in range(f_start, f_end + 1):
            bpy.context.scene.frame_set(f)
            bpy.context.view_layer.update()
            bones_pose = {}
            for bname in ORGAN_ORDER:
                pb = arm_obj.pose.bones[bname]
                # Delta local par rapport à la rest pose de l'os (notre armature a edit_bone orienté monde vertical +Z,
                # mais pour garantir exactitude indépendante du roll, utilisons pb.matrix_basis dans l'espace os -> monde)
                # Plus fiable: m_world_bone = arm_obj.matrix_world @ pb.matrix
                # Parent: m_world_parent = arm_obj.matrix_world @ parent_pb.matrix
                # En rest: m_rest_bone = arm_obj.matrix_world @ pb.bone.matrix_local
                # Delta pose du joint dans l'espace Monde-Plante aligné (+X avant, +Y gauche, +Z haut):
                pname = BONE_PARENTS[bname]
                m_pose = pb.matrix
                m_rest = pb.bone.matrix_local
                if pname:
                    mp_pose = arm_obj.pose.bones[pname].matrix
                    mp_rest = arm_obj.pose.bones[pname].bone.matrix_local
                    # Transform relatif dans l'espace du parent en pose vs rest:
                    rel_pose = mp_pose.inverted() @ m_pose
                    rel_rest = mp_rest.inverted() @ m_rest
                    # Delta du joint exprimé dans l'espace monde plante (sans roll d'os):
                    # R_bone_world = (arm * pb.bone.matrix_local).to_3x3()
                    r_bone = m_rest.to_3x3()
                    r_parent = mp_rest.to_3x3()
                    delta_rot_mat = r_parent @ (rel_pose.to_3x3() @ rel_rest.to_3x3().inverted()) @ r_parent.inverted()
                    delta_pos_world = r_parent @ (rel_pose.translation - rel_rest.translation)
                else:
                    delta_rot_mat = m_pose.to_3x3() @ m_rest.to_3x3().inverted()
                    delta_pos_world = m_pose.translation - m_rest.translation

                dq = delta_rot_mat.to_quaternion().normalized()
                bones_pose[bname] = {
                    "p": blender_to_roblox_vec(delta_pos_world),
                    "q": blender_to_roblox_quat(dq),
                }
            frames_data.append({
                "t": round((f - f_start) / 24.0, 5),
                "bones": bones_pose,
            })

        if is_loop and len(frames_data) >= 2:
            max_deg = 0.0
            f0 = frames_data[0]["bones"]
            f1 = frames_data[-1]["bones"]
            for bname in ORGAN_ORDER:
                q0 = Quaternion((f0[bname]["q"][3], f0[bname]["q"][0], f0[bname]["q"][1], f0[bname]["q"][2]))
                q1 = Quaternion((f1[bname]["q"][3], f1[bname]["q"][0], f1[bname]["q"][1], f1[bname]["q"][2]))
                diff_deg = math.degrees(q0.rotation_difference(q1).angle)
                max_deg = max(max_deg, diff_deg)
            loop_errors[clip_name] = round(max_deg, 4)

        baked_clips[clip_name] = {
            "fps": 24,
            "loop": is_loop,
            "duration": round((f_end - f_start) / 24.0, 5),
            "frames": frames_data,
        }

    return baked_clips, loop_errors


def write_lua_module(all_baked: dict):
    lines = [
        "--!strict",
        "--[[",
        "\tOptionBKeyframeClips.luau — Clips d'animation Blender 5.3 (Armature 6 os -> Roblox Animator)",
        "\tGénéré automatiquement par blender/scripts/rig_benchmark_a_b.py (Étape 27 Benchmark A/B).",
        "\tNote : Reconstruit des KeyframeSequence natives Roblox et les enregistre via AnimationClipProvider",
        "\tpour comparer l'animation Blender keyframe fidèle contre l'animation procédurale Motor6D (Option A).",
        "]]",
        "",
        "local AnimationClipProvider = game:GetService(\"AnimationClipProvider\")",
        "",
        "local OptionBKeyframeClips = {}",
        "",
        "local ORGAN_PARENTS: { [string]: string } = {",
        "\tBase = \"Root\",",
        "\tStem = \"Base\",",
        "\tLimbs = \"Stem\",",
        "\tCore = \"Stem\",",
        "\tHead = \"Stem\",",
        "\tHat = \"Head\",",
        "}",
        "",
        "local CLIPS_DATA: { [string]: { [string]: any } } = {",
    ]

    for char_key, clips in all_baked.items():
        lines.append(f"\t{char_key} = {{")
        for clip_name, cdata in clips.items():
            loop_str = "true" if cdata["loop"] else "false"
            lines.append(f"\t\t{clip_name} = {{")
            lines.append(f"\t\t\tloop = {loop_str},")
            lines.append(f"\t\t\tframes = {{")
            for fr in cdata["frames"]:
                b_entries = []
                for bname in ORGAN_ORDER:
                    bp = fr["bones"][bname]
                    p = bp["p"]
                    q = bp["q"]
                    # Filtre les quasi-identités pour alléger le module Luau tout en gardant 100% fidélité
                    is_zero_p = abs(p[0]) < 1e-4 and abs(p[1]) < 1e-4 and abs(p[2]) < 1e-4
                    is_id_q = abs(q[0]) < 1e-4 and abs(q[1]) < 1e-4 and abs(q[2]) < 1e-4 and abs(abs(q[3]) - 1.0) < 1e-4
                    if not (is_zero_p and is_id_q):
                        b_entries.append(
                            f"{bname} = {{{p[0]},{p[1]},{p[2]},{q[0]},{q[1]},{q[2]},{q[3]}}}"
                        )
                joined = ", ".join(b_entries)
                lines.append(f"\t\t\t\t{{ t = {fr['t']}, b = {{ {joined} }} }},")
            lines.append("\t\t\t},")
            lines.append("\t\t},")
        lines.append("\t},")
    lines.append("}")
    lines.append("")
    lines.extend([
        "local registeredIds: { [string]: string } = {}",
        "",
        "local function buildKeyframeSequence(clipKey: string, spec: { [string]: any }): KeyframeSequence",
        "\tlocal seq = Instance.new(\"KeyframeSequence\")",
        "\tseq.Name = \"OptionB_\" .. clipKey",
        "\tseq.Loop = spec.loop == true",
        "\tseq.Priority = if spec.loop then Enum.AnimationPriority.Idle else Enum.AnimationPriority.Action",
        "",
        "\tfor _, fr in ipairs(spec.frames) do",
        "\t\tlocal kf = Instance.new(\"Keyframe\")",
        "\t\tkf.Time = fr.t",
        "",
        "\t\tlocal rootPose = Instance.new(\"Pose\")",
        "\t\trootPose.Name = \"Root\"",
        "\t\trootPose.Weight = 1",
        "\t\trootPose.Parent = kf",
        "",
        "\t\tlocal poses: { [string]: Pose } = { Root = rootPose }",
        "\t\tfor _, organName in ipairs({ \"Base\", \"Stem\", \"Limbs\", \"Core\", \"Head\", \"Hat\" }) do",
        "\t\t\tlocal p = Instance.new(\"Pose\")",
        "\t\t\tp.Name = organName",
        "\t\t\tp.Weight = 1",
        "\t\t\tlocal vals = fr.b[organName]",
        "\t\t\tif vals then",
        "\t\t\t\tp.CFrame = CFrame.new(vals[1], vals[2], vals[3], vals[4], vals[5], vals[6], vals[7])",
        "\t\t\telse",
        "\t\t\t\tp.CFrame = CFrame.identity",
        "\t\t\tend",
        "\t\t\tp.EasingStyle = Enum.PoseEasingStyle.Linear",
        "\t\t\tp.Parent = poses[ORGAN_PARENTS[organName]] or rootPose",
        "\t\t\tposes[organName] = p",
        "\t\tend",
        "",
        "\t\tkf.Parent = seq",
        "\tend",
        "\treturn seq",
        "end",
        "",
        "-- Enregistre un clip (ou récupère son ID rbxassetid:// temporaire en mémoire) pour Animator:LoadAnimation",
        "function OptionBKeyframeClips.GetAnimationId(charKey: string, clipName: string): string?",
        "\tlocal key = charKey .. \"_\" .. clipName",
        "\tif registeredIds[key] then",
        "\t\treturn registeredIds[key]",
        "\tend",
        "\tlocal charClips = CLIPS_DATA[charKey]",
        "\tlocal spec = if charClips then charClips[clipName] else nil",
        "\tif not spec then",
        "\t\treturn nil",
        "\tend",
        "\tlocal seq = buildKeyframeSequence(key, spec)",
        "\tlocal ok, animId = pcall(function()",
        "\t\treturn AnimationClipProvider:RegisterAnimationClip(seq)",
        "\tend)",
        "\tif ok and type(animId) == \"string\" and animId ~= \"\" then",
        "\t\tregisteredIds[key] = animId",
        "\t\treturn animId",
        "\tend",
        "\twarn(\"[OptionBKeyframeClips] RegisterAnimationClip échec pour \" .. key .. \": \" .. tostring(animId))",
        "\treturn nil",
        "end",
        "",
        "-- Retourne les clés disponibles (ex: { 'PistoSigma', 'TournesolBomba' })",
        "function OptionBKeyframeClips.GetCharacterKey(plantId: string, organs: { [string]: string }?): string",
        "\tlocal limbsSp = if type(organs) == \"table\" and type(organs.Limbs) == \"string\" then organs.Limbs else plantId",
        "\tif plantId == \"TournesolSkibidi\" and limbsSp == \"BombaBrainrot\" then",
        "\t\treturn \"TournesolBomba\"",
        "\tend",
        "\tif plantId == \"PistoSigma\" then",
        "\t\treturn \"PistoSigma\"",
        "\tend",
        "\tif limbsSp == \"BombaBrainrot\" then",
        "\t\treturn \"TournesolBomba\"",
        "\tend",
        "\treturn \"PistoSigma\"",
        "end",
        "",
        "return OptionBKeyframeClips",
    ])

    with open(OUT_LUA, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def setup_stage_and_render(scene, pisto_arm, hybrid_arm, pisto_actions, hybrid_actions):
    # Sol sombre stylisé (bmesh pur, sans bpy.ops)
    import bmesh
    bm_fl = bmesh.new()
    bmesh.ops.create_grid(bm_fl, x_segments=1, y_segments=1, size=6.0)
    me_fl = bpy.data.meshes.new("BenchmarkFloorMesh")
    bm_fl.to_mesh(me_fl)
    bm_fl.free()
    floor = bpy.data.objects.new("BenchmarkFloor", me_fl)
    floor.location = Vector((0, 0, -0.002))
    scene.collection.objects.link(floor)
    mat_floor = bpy.data.materials.new("BenchFloorMat")
    mat_floor.use_nodes = True
    bsdf = mat_floor.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (0.04, 0.055, 0.085, 1.0)
        bsdf.inputs["Roughness"].default_value = 0.55
    floor.data.materials.append(mat_floor)

    # World sky soft
    world = bpy.data.worlds.new("BenchWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.08, 0.11, 0.16, 1.0)
        bg.inputs["Strength"].default_value = 1.1

    # Lumières
    for lname, ltype, loc, rot_deg, energy, color in [
        ("KeyLight", "AREA", (2.8, -1.6, 3.2), (48, 0, 56), 140, (1.0, 0.96, 0.90)),
        ("FillLight", "AREA", (2.4, 2.2, 1.8), (65, 0, -135), 70, (0.72, 0.85, 1.0)),
        ("RimLight", "AREA", (-2.2, 0.0, 2.6), (-52, 0, -90), 110, (0.55, 0.90, 1.0)),
    ]:
        ld = bpy.data.lights.new(lname, type=ltype)
        ld.energy = energy
        ld.color = color
        if ltype == "AREA":
            ld.size = 2.5
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        lo.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        scene.collection.objects.link(lo)

    # Caméra en 3/4 profil pour voir clairement le tangage +X (avant) / -X (arrière) et les deux plantes
    cam_data = bpy.data.cameras.new("BenchCam")
    cam_data.lens = 42.0
    cam_obj = bpy.data.objects.new("BenchCam", cam_data)
    cam_obj.location = Vector((2.75, -1.95, 1.18))
    direction = Vector((0.05, 0.0, 0.64)) - cam_obj.location
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    # Configure NLA strips sur chaque armature : Idle x2 (1..48), Shoot (49..67), Pause (68..74), Hit (75..87)
    for arm_obj, acts in [(pisto_arm, pisto_actions), (hybrid_arm, hybrid_actions)]:
        ad = arm_obj.animation_data
        ad.action = None
        for t in list(ad.nla_tracks):
            ad.nla_tracks.remove(t)
        trk = ad.nla_tracks.new()
        trk.name = "DemoSequence"

        s_idle1 = trk.strips.new("Idle1", 1, acts["Idle"][0])
        s_idle1.action_slot = acts["Idle"][1]
        s_idle1.repeat = 2.0

        s_shoot = trk.strips.new("Shoot", 50, acts["Shoot"][0])
        s_shoot.action_slot = acts["Shoot"][1]
        s_shoot.blend_in = 2
        s_shoot.blend_out = 2

        s_hit = trk.strips.new("Hit", 74, acts["Hit"][0])
        s_hit.action_slot = acts["Hit"][1]
        s_hit.blend_in = 2
        s_hit.blend_out = 2

    # Rendu EEVEE rapide
    engine_name = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
    scene.render.engine = engine_name
    scene.render.resolution_x = 854
    scene.render.resolution_y = 480
    scene.render.resolution_percentage = 100
    scene.eevee.taa_render_samples = 16

    # 1) Contact Sheet PNG (4 frames clés: f7 Idle, f53 Windup, f55 Throw/Snap, f76 Hit)
    key_frames = [7, 53, 55, 76]
    tile_paths = []
    for kf in key_frames:
        scene.frame_set(kf)
        p = os.path.join(OUT_PREVIEWS, f"_tmp_tile_{kf}.png")
        scene.render.image_settings.file_format = "PNG"
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        tile_paths.append(p)

    # Assemble 2x2 Contact Sheet via Blender Image API (0 dépendance externe!)
    import numpy as np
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
    grid[h:h*2, 0:w] = tiles[0]     # top-left (Idle)
    grid[h:h*2, w:w*2] = tiles[1]   # top-right (Windup)
    grid[0:h, 0:w] = tiles[2]       # bottom-left (Shoot Peak)
    grid[0:h, w:w*2] = tiles[3]     # bottom-right (Hit)
    out_img = bpy.data.images.new("ContactSheet", width=w * 2, height=h * 2, alpha=True)
    out_img.pixels.foreach_set(grid.ravel())
    cs_path = os.path.join(OUT_PREVIEWS, "Blender_OptionB_ContactSheet.png")
    out_img.filepath_raw = cs_path
    out_img.file_format = "PNG"
    out_img.save()
    bpy.data.images.remove(out_img)

    # 2) Rendu MP4 Option B Blender (frames 1..88, 24 fps -> 3.6s propre)
    scene.frame_start = 1
    scene.frame_end = 88
    mp4_path = os.path.join(OUT_PREVIEWS, "Blender_OptionB_Preview.mp4")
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
    os.makedirs(OUT_BENCH, exist_ok=True)
    os.makedirs(OUT_PREVIEWS, exist_ok=True)
    scene = clean_scene()
    col = scene.collection

    pisto_arm, _, u1 = build_rigged_plant(
        "PistoSigma", {s: "PistoSigma" for s in ORGAN_ORDER}, y_offset=0.55, col=col
    )
    hybrid_arm, _, u2 = build_rigged_plant(
        "TournesolBomba",
        {
            "Base": "TournesolSkibidi",
            "Stem": "TournesolSkibidi",
            "Core": "TournesolSkibidi",
            "Head": "TournesolSkibidi",
            "Hat": "TournesolSkibidi",
            "Limbs": "BombaBrainrot",
        },
        y_offset=-0.55,
        col=col,
    )

    pisto_actions = author_pisto_actions(pisto_arm)
    hybrid_actions = author_hybrid_actions(hybrid_arm)

    pisto_baked, p_loop = bake_actions_for_roblox(pisto_arm, pisto_actions)
    hybrid_baked, h_loop = bake_actions_for_roblox(hybrid_arm, hybrid_actions)

    all_baked = {"PistoSigma": pisto_baked, "TournesolBomba": hybrid_baked}
    json_path = os.path.join(OUT_BENCH, "optionB_keyframes.json")
    with open(json_path, "w", encoding="utf-8") as jf:
        json.dump(all_baked, jf, indent=2)

    write_lua_module(all_baked)

    # Save .blend
    blend_out = os.path.join(OUT_BENCH, "Step27_OptionB_Rigged_v4.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_out)

    # Export FBX par personnage (sélection stricte armature + ses 6 organes avec temp_override)
    fbx_paths = {}
    for cname, arm_obj in [("PistoSigma", pisto_arm), ("TournesolBomba", hybrid_arm)]:
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        sel_objs = [arm_obj] + list(arm_obj.children)
        for o in sel_objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = arm_obj
        fbx_out = os.path.join(OUT_BENCH, f"{cname}_OptionB_Rigged.fbx")
        with bpy.context.temp_override(active_object=arm_obj, object=arm_obj, selected_objects=sel_objs):
            bpy.ops.export_scene.fbx(
                filepath=fbx_out,
                use_selection=True,
                apply_scale_options="FBX_SCALE_UNITS",
                bake_anim=True,
                bake_anim_use_nla_strips=False,
                bake_anim_use_all_actions=True,
                add_leaf_bones=False,
                mesh_smooth_type="FACE",
            )
        fbx_paths[cname] = fbx_out

    cs_path, mp4_path = setup_stage_and_render(scene, pisto_arm, hybrid_arm, pisto_actions, hybrid_actions)

    return {
        "unweighted_vertices": {"PistoSigma": u1, "TournesolBomba": u2},
        "loop_errors_deg": {"PistoSigma": p_loop, "TournesolBomba": h_loop},
        "blend": blend_out,
        "fbx": fbx_paths,
        "json": json_path,
        "lua_clips": OUT_LUA,
        "contact_sheet": cs_path,
        "preview_mp4": mp4_path,
    }


if __name__ == "__main__":
    res = run()
    print(json.dumps(res, indent=2))
