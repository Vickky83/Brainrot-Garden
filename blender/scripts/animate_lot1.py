"""Animations Slerp, Previews GIF (bandeau HUD Lot 1) & 8 Audios OGG Vorbis R5 pour le Lot 1 Expansion V1.

Génère :
  1. blender/assets/expansion_v1/lot1/lot1_clips.json (AloeDocteur, PimentTurbo, TrefleStonks, BambouSniper + ZLobThrow, ZPoleVault)
  2. 8 GIF animés avec bandeau HUD permanent sous docs/previews/expansion_v1/lot1/blender/
  3. 8 fichiers audio .ogg synthétisés R5 via `bpy.ops.sound.mixdown` sous blender/assets/expansion_v1/lot1/audio/
"""

from __future__ import annotations

import json
import math
import random
import shutil
import struct
import sys
import wave
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPTS_DIR.parent.parent
V4_BUILD_DIR = ROOT_DIR / "blender" / "assets" / "brainrot_v4" / "build"
for p in (str(SCRIPTS_DIR), str(V4_BUILD_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import animate_all_6_species as a6
import animate_pilot_trio as ap
import animate_zombies_v1 as az
import common_kit as ck
import make_gifs_from_mp4 as gif_enc
import preview_hud_overlay as hud
import rework_qa_studio as rqa

LOT1_DIR = ROOT_DIR / "blender" / "assets" / "expansion_v1" / "lot1"
PREVIEW_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1" / "lot1" / "blender"
AUDIO_DIR = LOT1_DIR / "audio"

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28
D = math.radians


# ==============================================================================
# 1. 4 PLANTES LOT 1 — Clips Slerp 6 Organes + GIF Shoot
# ==============================================================================

PLANT_SPECS = {
    "AloeDocteur": {
        "accent": (95, 227, 161),
        "idle_amp": 1.15,
        "shoot_limbs": (8, -6, 12),
        "shoot_core": (0, 12, 0),
    },
    "PimentTurbo": {
        "accent": (232, 37, 32),
        "idle_amp": 1.45,
        "shoot_limbs": (14, 10, -14),
        "shoot_core": (0, 16, 0),
    },
    "TrefleStonks": {
        "accent": (79, 200, 66),
        "idle_amp": 1.00,
        "shoot_limbs": (10, 8, 10),
        "shoot_core": (0, 10, 0),
    },
    "BambouSniper": {
        "accent": (72, 184, 92),
        "idle_amp": 0.75,
        "shoot_limbs": (-8, 14, 0),
        "shoot_core": (0, -8, 0),
    },
}


def _attach_plant_armature(species: str, blend_path: Path):
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    col = bpy.data.collections.get(species) or scene.collection

    arm_data = bpy.data.armatures.new(f"{species}_ArmData")
    arm_obj = bpy.data.objects.new(f"{species}_Armature", arm_data)
    col.objects.link(arm_obj)

    bpy.ops.object.select_all(action="DESELECT")
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    ebones = arm_data.edit_bones
    created = {}
    for bname in ["Root"] + a6.ORGAN_ORDER:
        h, t = a6.JOINT_PIVOTS[bname]
        eb = ebones.new(bname)
        eb.head, eb.tail, eb.roll, eb.use_deform = h, t, 0.0, True
        created[bname] = eb
    for bname, pname in a6.BONE_PARENTS.items():
        if pname:
            created[bname].parent = created[pname]
            created[bname].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    for slot in a6.ORGAN_ORDER:
        ob = bpy.data.objects.get(f"{slot}_{species}")
        if ob is None:
            raise RuntimeError(f"Missing {slot}_{species} in {blend_path}")
        ob.parent = arm_obj
        ob.vertex_groups.clear()
        vg = ob.vertex_groups.new(name=slot)
        vg.add([v.index for v in ob.data.vertices], 1.0, "REPLACE")
        for m in list(ob.modifiers):
            if m.type == "ARMATURE":
                ob.modifiers.remove(m)
        mod = ob.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm_obj
        mod.use_vertex_groups = True
    return arm_obj


def generate_plant_clips_and_gifs() -> dict:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    out = {}
    for species, cfg in PLANT_SPECS.items():
        blend_path = LOT1_DIR / species / f"{species}_gameready.blend"
        arm_obj = _attach_plant_armature(species, blend_path)
        amp = cfg["idle_amp"]

        def idle_fn(w, _a=amp):
            return {
                "Base": ((1.3 * _a * math.sin(w), 0.0, 1.4 * _a * math.cos(w)), (0, 0, 0.004 * math.sin(w * 2))),
                "Stem": ((2.2 * _a * math.sin(w - 0.3), 1.6 * _a * math.sin(w * 2), 1.8 * _a * math.cos(w - 0.3)), (0, 0, 0)),
                "Limbs": ((1.8 * _a * math.sin(w * 2 - 0.4), 3.4 * _a * math.sin(w), 0.0), (0, 0, 0.005 * math.sin(w))),
                "Core": ((-1.3 * _a * math.sin(w - 0.6), 1.8 * _a * math.cos(w * 2 - 0.3), -1.0 * _a * math.cos(w)), (0, 0, 0)),
                "Head": ((0.0, 0.0, 0.0), (0, 0, 0)),
                "Hat": ((2.0 * _a * math.sin(w - 1.0), -2.4 * _a * math.cos(w - 1.0), 2.0 * _a * math.sin(w * 0.5)), (0, 0, 0.005 * math.sin(w * 2 - 0.8))),
            }

        def jb_fn(w, _a=amp):
            return {
                "Base": ((2.4 * _a * math.sin(w * 2), 0.0, 2.8 * _a * math.cos(w)), (0, 0, 0.009 * math.sin(w * 2))),
                "Stem": ((3.4 * _a * math.sin(w), 4.6 * _a * math.sin(w * 2), 3.0 * _a * math.cos(w)), (0, 0, 0)),
                "Limbs": ((4.4 * _a * math.sin(w * 2), 7.2 * _a * math.sin(w), 0.0), (0, 0, 0.011 * math.sin(w * 2))),
                "Core": ((-2.2 * _a * math.sin(w), 4.0 * _a * math.cos(w * 2), -1.8 * _a * math.cos(w)), (0, 0, 0)),
                "Head": ((0.0, 0.0, 0.0), (0, 0, 0)),
                "Hat": ((3.4 * _a * math.sin(w - 0.5), -5.8 * _a * math.sin(w * 2 - 0.5), 3.8 * _a * math.cos(w)), (0, 0, 0.011 * math.sin(w * 2 - 0.4))),
            }

        sl = cfg["shoot_limbs"]
        sc = cfg["shoot_core"]
        actions_map = {
            "Idle": a6.author_periodic_idle(arm_obj, f"{species}_Idle", 60, idle_fn),
            "Shoot": a6.author_action_clip(
                arm_obj, f"{species}_Shoot", 20,
                [
                    (1, {}),
                    (5, {"Base": ((0, -2, 0), (-0.004, 0, -0.010)), "Stem": ((0, -7, 0), (0, 0, -0.008)), "Core": ((0, -9, 0), (-0.010, 0, 0)), "Limbs": ((0, -5, 0), (0, 0, 0)), "Hat": ((0, -6, 0), (0, 0, 0))}),
                    (8, {"Base": ((0, 3, 0), (0.008, 0, 0.006)), "Stem": ((0, 9, 0), (0.010, 0, 0.005)), "Core": (sc, (0.022, 0, 0)), "Limbs": (sl, (0, 0, 0)), "Hat": ((0, -11, 0), (0, 0, 0))}),
                    (13, {"Base": ((0, -2, 0), (-0.005, 0, -0.004)), "Stem": ((0, -6, 0), (-0.006, 0, 0)), "Core": ((0, -6, 0), (-0.010, 0, 0)), "Hat": ((0, 11, 0), (0, 0, 0))}),
                    (17, {"Stem": ((0, 2, 0), (0, 0, 0)), "Core": ((0, 2, 0), (0, 0, 0)), "Hat": ((0, -4, 0), (0, 0, 0))}),
                    (20, {}),
                ],
            ),
            "Hit": a6.author_action_clip(
                arm_obj, f"{species}_Hit", 13,
                [
                    (1, {}),
                    (4, {"Base": ((0, 0, 0), (0, 0, -0.012)), "Stem": ((4, -10, 4), (0, 0, 0)), "Core": ((-4, -8, -4), (0, 0, 0)), "Limbs": ((6, -6, 6), (0, 0, 0)), "Hat": ((-5, 11, 5), (0, 0, 0.008))}),
                    (8, {"Stem": ((-2, 4, -2), (0, 0, 0)), "Core": ((2, 3, 2), (0, 0, 0)), "Hat": ((3, -6, -2), (0, 0, 0))}),
                    (13, {}),
                ],
            ),
            "JB": a6.author_periodic_idle(arm_obj, f"{species}_JB", 24, jb_fn),
        }

        baked_clips, loop_errors = a6.bake_species_clips(arm_obj, actions_map)

        # Rendu GIF Shoot (440x440)
        scene = bpy.context.scene
        ck.setup_eevee_standard(scene, rx=440, ry=440)
        ck.setup_world_sky(scene, strength=0.52)
        stage = ck.ensure_col("STUDIO_STAGE")
        cam = ck.add_studio_stage(stage)
        target = Vector((0.02, 0.0, 0.66))
        loc = Vector((2.35, -1.65, 1.00))
        cam.location = loc
        cam.rotation_euler = (target - loc).normalized().to_track_quat("-Z", "Y").to_euler()

        act_shoot, slot_shoot, f0, f1, _ = actions_map["Shoot"]
        arm_obj.animation_data.action = act_shoot
        if hasattr(arm_obj.animation_data, "action_slot") and slot_shoot is not None:
            arm_obj.animation_data.action_slot = slot_shoot

        tmp_dir = PREVIEW_DIR / f"_tmp_{species}_gif"
        tmp_dir.mkdir(parents=True, exist_ok=True)
        frames_rgb = []
        for fi in range(f0, f1 + 1):
            scene.frame_set(fi)
            bpy.context.view_layer.update()
            p = tmp_dir / f"f_{fi:03d}.png"
            scene.render.filepath = str(p)
            bpy.ops.render.render(write_still=True)
            tc = f"00:{(fi - f0) / FPS:05.2f}".replace(".", ":")
            frames_rgb.append(
                hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Plante | Anim Shoot | Lot 1 | {tc}", accent_rgb=cfg["accent"])
            )
        gif_p = PREVIEW_DIR / f"{species}_anim_shoot.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=5)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = {"lockHeadToCore": True, "loop_errors": loop_errors, "clips": baked_clips, "anim_gif": str(gif_p)}
    return out


# ==============================================================================
# 2. 2 ZOMBIES LOT 1 — Clips ZLobThrow & ZPoleVault + GIFs
# ==============================================================================

def eval_zlobthrow_pose(u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    """ZLobThrow (ZombieCatapulte) : se penche en arrière en chargeant le levier (LowerArm.R),
    puis catapulte le buste vers l'avant pour projeter une boîte pizza en cloche."""
    wind = az._piecewise(u, [(0.0, 0.0), (0.34, -1.0), (0.56, 1.0), (0.78, 0.45), (1.0, 0.0)])
    lob = az._piecewise(u, [(0.0, 0.0), (0.32, 0.0), (0.54, 1.0), (0.76, 0.6), (1.0, 0.0)])
    return {
        "Pelvis": (D(-6 - 10 * wind), D(4 * wind), 0, 0.04 * lob, -0.025 * abs(wind), 0),
        "Spine": (D(-6 - 14 * wind), D(6 * wind), 0, 0, 0, 0),
        "Chest": (D(-6 - 18 * wind), D(8 * wind), 0, 0, 0, 0),
        "Neck": (D(5 + 8 * wind), 0, 0, 0, 0, 0),
        "Head": (D(6 + 10 * wind), D(-5 * wind), D(3 * lob), 0, 0, 0),
        "Hat": (D(-2 * lob), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(18 - 44 * wind), D(-10 * wind), D(-14), 0, 0, 0),
        "LowerArm.R": (D(32 - 38 * wind), 0, 0, 0, 0, 0),
        "UpperArm.L": (D(45 + 32 * lob), D(12), D(16), 0, 0, 0),
        "LowerArm.L": (D(38 + 20 * lob), 0, 0, 0, 0, 0),
        "Thigh.L": (D(10 - 14 * wind), 0, 0, 0, 0, 0),
        "Shin.L": (D(-16 * abs(wind)), 0, 0, 0, 0, 0),
        "Foot.L": (D(8 * abs(wind)), 0, 0, 0, 0, 0),
        "Thigh.R": (D(-10 + 12 * wind), 0, 0, 0, 0, 0),
        "Shin.R": (D(-12 * abs(wind)), 0, 0, 0, 0, 0),
        "Foot.R": (D(6 * abs(wind)), 0, 0, 0, 0, 0),
    }


def eval_zpolevault_pose(u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    """ZPoleVault (ZombieParkour) : plante la perche devant, bondit jambes groupées haut (0.28..0.70),
    bascule par-dessus la plante mur et retombe proprement au sol."""
    arc = math.sin(math.pi * max(0.0, min(1.0, (u - 0.14) / 0.72))) if 0.14 <= u <= 0.86 else 0.0
    tuck = az._piecewise(u, [(0.0, 0.0), (0.18, 0.2), (0.48, 1.0), (0.80, 0.4), (1.0, 0.0)])
    pitch_body = az._piecewise(u, [(0.0, 0.0), (0.22, -0.5), (0.50, 0.8), (0.82, 0.2), (1.0, 0.0)])
    return {
        "Pelvis": (D(-10 + 24 * pitch_body), 0, 0, 0.06 * arc, 0.28 * arc, 0),
        "Spine": (D(-8 + 14 * pitch_body), 0, 0, 0, 0, 0),
        "Chest": (D(-6 + 16 * pitch_body), 0, 0, 0, 0, 0),
        "Neck": (D(6 - 6 * pitch_body), 0, 0, 0, 0, 0),
        "Head": (D(8 - 8 * pitch_body), 0, 0, 0, 0, 0),
        "Hat": (D(-4 * arc), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(35 + 65 * tuck), D(-12), D(-10), 0, 0, 0),
        "LowerArm.R": (D(28 + 38 * tuck), 0, 0, 0, 0, 0),
        "UpperArm.L": (D(40 + 55 * tuck), D(14), D(14), 0, 0, 0),
        "LowerArm.L": (D(35 + 32 * tuck), 0, 0, 0, 0, 0),
        "Thigh.L": (D(18 + 75 * tuck), 0, 0, 0, 0, 0),
        "Shin.L": (D(-18 - 85 * tuck), 0, 0, 0, 0, 0),
        "Foot.L": (D(-10 * tuck), 0, 0, 0, 0, 0),
        "Thigh.R": (D(10 + 68 * tuck), 0, 0, 0, 0, 0),
        "Shin.R": (D(-14 - 80 * tuck), 0, 0, 0, 0, 0),
        "Foot.R": (D(-10 * tuck), 0, 0, 0, 0, 0),
    }


def _sample_zombie_clip(eval_fn, n_frames: int = 24) -> dict:
    sample_indices = list(range(0, n_frames, 2))
    if sample_indices[-1] != n_frames - 1:
        sample_indices.append(n_frames - 1)
    tracks = {}
    for bname in az.DEFORM_BONES:
        samples = []
        for fi in sample_indices:
            u = fi / max(1, n_frames - 1)
            p, y, r, fx, uz, ry = eval_fn(u).get(bname, (0, 0, 0, 0, 0, 0))
            if bname == "Pelvis" and (abs(fx) > 1e-4 or abs(uz) > 1e-4 or abs(ry) > 1e-4):
                samples.append([round(p, 4), round(y, 4), round(r, 4), round(fx * SCALE_TO_STUDS, 4), round(uz * SCALE_TO_STUDS, 4), round(ry * SCALE_TO_STUDS, 4)])
            else:
                samples.append([round(p, 4), round(y, 4), round(r, 4)])
        tracks[bname] = samples
    return {"duration": round(n_frames / 30.0, 4), "loop": False, "hold": False, "samples": len(sample_indices), "tracks": tracks}


def generate_zombie_clips_and_gifs() -> dict:
    out_clips = {
        "ZLobThrow": _sample_zombie_clip(eval_zlobthrow_pose, 24),
        "ZPoleVault": _sample_zombie_clip(eval_zpolevault_pose, 26),
    }
    ax_u, ax_r, ax_f = Vector((0, 0, 1)), Vector((0, -1, 0)), Vector((1, 0, 0))
    gifs = {}
    for species, cname, eval_fn, n_fr, accent in (
        ("ZombieCatapulte", "ZLobThrow", eval_zlobthrow_pose, 24, (232, 54, 54)),
        ("ZombieParkour", "ZPoleVault", eval_zpolevault_pose, 26, (255, 228, 46)),
    ):
        blend_path = LOT1_DIR / species / f"{species}_gameready.blend"
        bpy.ops.wm.open_mainfile(filepath=str(blend_path))
        scene = bpy.context.scene
        ck.setup_eevee_standard(scene, rx=440, ry=440)
        ck.setup_world_sky(scene, strength=0.52)
        arm_obj = next(o for o in scene.objects if o.type == "ARMATURE")
        meshes = [o for o in scene.objects if o.type == "MESH"]
        _mn, _mx, center, _sz, radius = rqa.compute_bounds(meshes)
        stage = ck.ensure_col("STUDIO_STAGE")
        cam = ck.add_studio_stage(stage)
        dist = max(2.2, radius * 3.9)
        rqa.aim_cam(cam, center + Vector((dist * 0.78, -dist * 0.60, radius * 0.28)), center)

        tmp_dir = PREVIEW_DIR / f"_tmp_{species}_{cname}"
        tmp_dir.mkdir(parents=True, exist_ok=True)
        idxs = list(range(0, n_fr, 2))
        if idxs[-1] != n_fr - 1:
            idxs.append(n_fr - 1)
        frames_rgb = []
        for k, fi in enumerate(idxs):
            u = fi / max(1, n_fr - 1)
            pdict = eval_fn(u)
            for pb in arm_obj.pose.bones:
                vals = pdict.get(pb.name)
                if not vals:
                    pb.matrix_basis = Matrix.Identity(4)
                    continue
                pitch, yaw, roll, fwd, up, right = vals
                q = pb.bone.matrix_local.to_3x3()
                qt = q.transposed()
                rmod = Matrix.Rotation(yaw, 3, ax_u) @ Matrix.Rotation(pitch, 3, ax_r) @ Matrix.Rotation(roll, 3, ax_f)
                tmod = Vector((fwd, -right, up))
                pb.matrix_basis = Matrix.Translation(qt @ tmod) @ (qt @ rmod @ q).to_4x4()
            bpy.context.view_layer.update()
            p = tmp_dir / f"f_{k:03d}.png"
            scene.render.filepath = str(p)
            bpy.ops.render.render(write_still=True)
            tc = f"00:{fi / 30.0:05.2f}".replace(".", ":")
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Zombie | Anim {cname} | Lot 1 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_{cname.lower()}.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        gifs[species] = str(gif_p)
    return {"clips": out_clips, "gifs": gifs}


# ==============================================================================
# 3. 2 HERBES LOT 1 — GIF Animés (PitiePousse & RonflHerbe)
# ==============================================================================

def generate_herb_gifs() -> dict:
    out = {}
    for species, mode, accent in (
        ("PitiePousse", "panic", (109, 230, 156)),
        ("RonflHerbe", "snore", (124, 114, 214)),
    ):
        blend_path = LOT1_DIR / species / f"{species}_gameready.blend"
        bpy.ops.wm.open_mainfile(filepath=str(blend_path))
        scene = bpy.context.scene
        ck.setup_eevee_standard(scene, rx=440, ry=440)
        ck.setup_world_sky(scene, strength=0.52)
        parts = {o.name: o for o in scene.objects if o.type == "MESH"}
        base_locs = {k: ob.location.copy() for k, ob in parts.items()}
        _mn, _mx, center, _sz, radius = rqa.compute_bounds(list(parts.values()))
        stage = ck.ensure_col("STUDIO_STAGE")
        cam = ck.add_studio_stage(stage)
        dist = max(1.15, radius * 3.8)
        rqa.aim_cam(cam, center + Vector((dist * 0.84, -dist * 0.56, radius * 0.30)), center)

        tmp_dir = PREVIEW_DIR / f"_tmp_{species}_gif"
        tmp_dir.mkdir(parents=True, exist_ok=True)
        frames_rgb = []
        n_fr = 24
        for fi in range(n_fr):
            w = (2.0 * math.pi * fi) / n_fr
            if mode == "panic":
                bob_z = 0.024 * abs(math.sin(w * 2))
                shiver_y = 0.012 * math.sin(w * 4)
                tilt = math.radians(10.0) * math.sin(w * 2)
                for k, ob in parts.items():
                    if "Roots" in k:
                        ob.location = base_locs[k]
                        ob.rotation_euler = (0, 0, 0)
                    elif "Ears_Leaves_L" in k:
                        ob.location = base_locs[k] + Vector((0, 0.015 * abs(math.sin(w * 2)), bob_z))
                        ob.rotation_euler = (math.radians(-16) * math.sin(w * 2), 0, 0)
                    elif "Ears_Leaves_R" in k:
                        ob.location = base_locs[k] + Vector((0, -0.015 * abs(math.sin(w * 2)), bob_z))
                        ob.rotation_euler = (math.radians(16) * math.sin(w * 2), 0, 0)
                    elif "Arms" in k:
                        ob.location = base_locs[k] + Vector((0.008 * math.sin(w * 4), shiver_y, bob_z * 1.15))
                        ob.rotation_euler = (0, math.radians(-10) * math.sin(w * 2), 0)
                    else:
                        ob.location = base_locs[k] + Vector((0, shiver_y, bob_z))
                        ob.rotation_euler = (tilt * 0.35, tilt * 0.65, 0)
            else:
                breathe = 0.5 + 0.5 * math.sin(w)
                squish_z = 1.0 - 0.10 * breathe
                squish_xy = 1.0 + 0.06 * breathe
                for k, ob in parts.items():
                    if "Roots" in k or "Side" in k:
                        ob.location = base_locs[k]
                        ob.scale = (1, 1, 1)
                    elif "SleepBubble" in k:
                        s_b = 0.65 + 0.55 * breathe
                        ob.location = base_locs[k] + Vector((0.012 * breathe, 0, -0.012 * breathe))
                        ob.scale = (s_b, s_b, s_b)
                    elif "Nightcap" in k:
                        ob.location = base_locs[k] + Vector((0, 0, -0.022 * breathe))
                        ob.rotation_euler = (math.radians(8) * breathe, 0, 0)
                    else:
                        ob.location = base_locs[k]
                        ob.scale = (squish_xy, squish_xy, squish_z)
            bpy.context.view_layer.update()
            p = tmp_dir / f"f_{fi:03d}.png"
            scene.render.filepath = str(p)
            bpy.ops.render.render(write_still=True)
            tc = f"00:{fi / 24.0:05.2f}".replace(".", ":")
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Herbe | Anim {mode.title()} | Lot 1 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_{mode}.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=5)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = str(gif_p)
    return out


# ==============================================================================
# 4. 8 FICHIERS AUDIO R5 SYNTHÉTISÉS (.ogg Vorbis)
# ==============================================================================

def synthesize_lot1_audio() -> dict:
    sr = 44100
    rng = random.Random(101)
    res = {}

    # 1. Shoot_AloeDocteur.ogg (~0.38s) : pschitt doux de gel + tintement soin
    n = int(0.38 * sr)
    s1 = []
    lp = 0.0
    for i in range(n):
        t = i / sr
        lp = lp * 0.78 + (rng.uniform(-1, 1) * 0.22)
        env = math.sin(math.pi * min(1.0, t / 0.10)) * math.exp(-5.0 * t)
        chime = 0.34 * math.sin(2 * math.pi * (880 + 420 * (t / 0.38)) * t) * math.exp(-8.5 * t)
        s1.append((0.75 * lp * env + chime) * 0.72)
    res["Shoot_AloeDocteur"] = ap._write_wav_and_mixdown_ogg(s1, AUDIO_DIR / "Shoot_AloeDocteur.ogg", sr)

    # 2. Shoot_PimentTurbo.ogg (~0.36s) : vrombissement turbo + pop piment sec
    n = int(0.36 * sr)
    s2 = []
    ph = 0.0
    for i in range(n):
        t = i / sr
        freq = 240 + 520 * (t / 0.36)
        ph += 2 * math.pi * freq / sr
        pop = rng.uniform(-1, 1) * math.exp(-26.0 * t) * 0.45
        rev = 0.42 * math.tanh(1.8 * math.sin(ph)) * math.exp(-5.5 * max(0, t - 0.04))
        s2.append((pop + rev) * 0.75)
    res["Shoot_PimentTurbo"] = ap._write_wav_and_mixdown_ogg(s2, AUDIO_DIR / "Shoot_PimentTurbo.ogg", sr)

    # 3. Shoot_TrefleStonks.ogg (~0.42s) : double tintement pièce d'or + clochette Stonks
    n = int(0.42 * sr)
    s3 = []
    for i in range(n):
        t = i / sr
        c1 = math.sin(2 * math.pi * 1318.5 * t) * math.exp(-12.0 * t)
        c2 = (math.sin(2 * math.pi * 1760.0 * max(0, t - 0.09)) * math.exp(-11.0 * max(0, t - 0.09))) if t > 0.09 else 0.0
        s3.append((c1 * 0.55 + c2 * 0.65) * 0.68)
    res["Shoot_TrefleStonks"] = ap._write_wav_and_mixdown_ogg(s3, AUDIO_DIR / "Shoot_TrefleStonks.ogg", sr)

    # 4. Shoot_BambouSniper.ogg (~0.34s) : souffle sec sarbacane + sifflement fléchette
    n = int(0.34 * sr)
    s4 = []
    ph = 0.0
    for i in range(n):
        t = i / sr
        thump = math.sin(2 * math.pi * (280 * math.exp(-18 * t)) * t) * math.exp(-18.0 * t) * 0.6
        ph += 2 * math.pi * (1650 - 750 * (t / 0.34)) / sr
        whist = math.sin(ph) * math.exp(-10.0 * max(0, t - 0.03)) * 0.35
        s4.append((thump + whist + rng.uniform(-1, 1) * math.exp(-28.0 * t) * 0.25) * 0.72)
    res["Shoot_BambouSniper"] = ap._write_wav_and_mixdown_ogg(s4, AUDIO_DIR / "Shoot_BambouSniper.ogg", sr)

    # 5. Zombie_CatapulteLob.ogg (~0.52s) : claquement élastique de catapulte + whoosh grave
    n = int(0.52 * sr)
    s5 = []
    lp = 0.0
    ph = 0.0
    for i in range(n):
        t = i / sr
        ph += 2 * math.pi * (140 + 180 * math.exp(-8 * t)) / sr
        twang = math.sin(ph) * math.exp(-7.5 * t) * 0.58
        lp = lp * 0.88 + rng.uniform(-1, 1) * 0.12
        whoosh = lp * math.sin(math.pi * min(1.0, t / 0.50)) * 0.75
        s5.append((twang + whoosh) * 0.75)
    res["Zombie_CatapulteLob"] = ap._write_wav_and_mixdown_ogg(s5, AUDIO_DIR / "Zombie_CatapulteLob.ogg", sr)

    # 6. Zombie_ParkourVault.ogg (~0.48s) : boing élastique perche + souffle de saut
    n = int(0.48 * sr)
    s6 = []
    ph = 0.0
    for i in range(n):
        t = i / sr
        freq = 180 + 360 * math.sin(math.pi * min(1.0, t / 0.35))
        ph += 2 * math.pi * freq / sr
        boing = math.sin(ph) * math.exp(-6.5 * t) * 0.60
        air = rng.uniform(-1, 1) * 0.15 * math.sin(math.pi * min(1.0, t / 0.48))
        s6.append((boing + air) * 0.72)
    res["Zombie_ParkourVault"] = ap._write_wav_and_mixdown_ogg(s6, AUDIO_DIR / "Zombie_ParkourVault.ogg", sr)

    # 7. Weed_PitiePousseScream.ogg (~0.56s) : couinement suppliant tremblant mignon
    n = int(0.56 * sr)
    s7 = []
    ph = 0.0
    for i in range(n):
        t = i / sr
        f = 580 + 140 * math.sin(2 * math.pi * 11 * t) - 160 * (t / 0.56)
        ph += 2 * math.pi * f / sr
        env = min(1.0, t / 0.04) * math.exp(-3.2 * max(0, t - 0.10))
        s7.append((0.55 * math.sin(ph) + 0.18 * math.sin(2 * ph)) * env * 0.72)
    res["Weed_PitiePousseScream"] = ap._write_wav_and_mixdown_ogg(s7, AUDIO_DIR / "Weed_PitiePousseScream.ogg", sr)

    # 8. Weed_RonflHerbeScream.ogg (~0.62s) : ronflement grave -> bâillement surpris
    n = int(0.62 * sr)
    s8 = []
    ph = 0.0
    for i in range(n):
        t = i / sr
        f = 135 + 165 * min(1.0, max(0, (t - 0.20) / 0.25)) - 90 * max(0, (t - 0.45) / 0.17)
        ph += 2 * math.pi * f / sr
        env = min(1.0, t / 0.05) * math.exp(-2.8 * max(0, t - 0.25))
        s8.append((0.60 * math.sin(ph) + 0.22 * math.sin(3 * ph)) * env * 0.72)
    res["Weed_RonflHerbeScream"] = ap._write_wav_and_mixdown_ogg(s8, AUDIO_DIR / "Weed_RonflHerbeScream.ogg", sr)

    return res


def main():
    plants_res = generate_plant_clips_and_gifs()
    zombies_res = generate_zombie_clips_and_gifs()
    herbs_res = generate_herb_gifs()
    audio_res = synthesize_lot1_audio()

    clips_bundle = {
        "Plants": {sp: {"lockHeadToCore": d["lockHeadToCore"], "loop_errors": d["loop_errors"], "clips": d["clips"]} for sp, d in plants_res.items()},
        "Zombies": zombies_res["clips"],
    }
    clips_path = LOT1_DIR / "lot1_clips.json"
    clips_path.write_text(json.dumps(clips_bundle, indent=2), encoding="utf-8")

    summary = {
        "lot1_clips_json": str(clips_path),
        "plant_gifs": {sp: d["anim_gif"] for sp, d in plants_res.items()},
        "zombie_gifs": zombies_res["gifs"],
        "herb_gifs": herbs_res,
        "audio": audio_res,
    }
    print("LOT1_ANIM_SUMMARY:" + json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
