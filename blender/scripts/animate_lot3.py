"""Animations Slerp, Previews GIF (bandeau HUD Lot 3) & 14 Audios OGG Vorbis R5 pour le Lot 3 Expansion V1.

Génère :
  1. blender/assets/expansion_v1/lot3/lot3_clips.json
     (5 Plantes Idle/Shoot/Hit/JB + ZSlamDrill + ZSpecialCast)
  2. 14 GIF animés avec bandeau HUD permanent sous docs/previews/expansion_v1/lot3/blender/
  3. 14 fichiers audio .ogg synthétisés R5 via `bpy.ops.sound.mixdown` sous blender/assets/expansion_v1/lot3/audio/
"""

from __future__ import annotations

import argparse
import json
import math
import random
import shutil
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPTS_DIR.parent.parent
V4_BUILD_DIR = ROOT_DIR / "blender" / "assets" / "brainrot_v4" / "build"
for p in (str(SCRIPTS_DIR), str(V4_BUILD_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import animate_all_6_species as a6
import animate_lot1 as al1
import animate_pilot_trio as ap
import common_kit as ck
import make_gifs_from_mp4 as gif_enc
import preview_hud_overlay as hud
import rework_qa_studio as rqa

LOT3_DIR = ROOT_DIR / "blender" / "assets" / "expansion_v1" / "lot3"
PREVIEW_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1" / "lot3" / "blender"
AUDIO_DIR = LOT3_DIR / "audio"

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28
D = math.radians


# ==============================================================================
# 1. 5 PLANTES LOT 3 — Clips Slerp 6 Organes + GIF Shoot
# ==============================================================================

PLANT_SPECS = {
    "AnanasBass": {"accent": (40, 220, 255), "idle_amp": 1.25, "shoot_limbs": (-14, 16, 12), "shoot_core": (0, 12, 0)},
    "LotusCristal": {"accent": (82, 232, 255), "idle_amp": 1.05, "shoot_limbs": (18, 12, 16), "shoot_core": (0, -8, 0)},
    "BananeGlissade": {"accent": (248, 210, 46), "idle_amp": 1.35, "shoot_limbs": (-18, 22, 14), "shoot_core": (0, 16, 0)},
    "RafflesiaToxique": {"accent": (112, 240, 46), "idle_amp": 1.00, "shoot_limbs": (12, 18, 10), "shoot_core": (0, 18, 0)},
    "DragonfruitOmega": {"accent": (212, 38, 108), "idle_amp": 1.20, "shoot_limbs": (-12, 20, 16), "shoot_core": (0, 14, 0)},
}


def generate_plant_clips_and_gifs() -> dict:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    out = {}
    for species, cfg in PLANT_SPECS.items():
        blend_path = LOT3_DIR / species / f"{species}_gameready.blend"
        arm_obj = al1._attach_plant_armature(species, blend_path)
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

        scene = bpy.context.scene
        ck.setup_eevee_standard(scene, rx=440, ry=440)
        ck.setup_world_sky(scene, strength=0.52)
        stage = ck.ensure_col("STUDIO_STAGE")
        cam = ck.add_studio_stage(stage)
        target = Vector((0.02, 0.0, 0.66))
        loc = Vector((2.45, -1.75, 1.02))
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
                hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Plante | Anim Shoot | Lot 3 | {tc}", accent_rgb=cfg["accent"]))
        gif_p = PREVIEW_DIR / f"{species}_anim_shoot.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=5)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = {"lockHeadToCore": True, "loop_errors": loop_errors, "clips": baked_clips, "anim_gif": str(gif_p)}
    return out


# ==============================================================================
# 2. 6 ZOMBIES LOT 3 — Clips ZSlamDrill + ZSpecialCast & GIFs
# ==============================================================================

def eval_zslamdrill_pose(u: float) -> dict:
    """ZombieTitanChantier : lève son marteau-piqueur puis frappe le sol avec vibration sismique."""
    w = 2.0 * math.pi * u
    if u < 0.35:
        k = math.sin((u / 0.35) * math.pi * 0.5)
        slam = -k
        vib = 0.0
    elif u < 0.55:
        k = (u - 0.35) / 0.20
        slam = -1.0 + 2.2 * (k ** 1.6)
        vib = 0.0
    else:
        k = (u - 0.55) / 0.45
        slam = 1.2 * (1.0 - k)
        vib = math.sin(k * 8.0 * math.pi) * (1.0 - k) * 0.85
    return {
        "Pelvis": (D(4 * slam), 0, 0, 0, -0.05 * max(0, slam) + 0.02 * abs(vib), 0),
        "Spine": (D(10 * slam), 0, 0, 0, 0, 0),
        "Chest": (D(16 * slam + 4 * vib), 0, D(3 * vib), 0, 0, 0),
        "Neck": (D(-6 * slam), 0, 0, 0, 0, 0),
        "Head": (D(-8 * slam + 5 * vib), 0, 0, 0, 0, 0),
        "Hat": (D(-5 * vib), 0, D(8 * math.sin(w)), 0, 0, 0),
        "UpperArm.L": (D(35 * slam + 14), D(12), D(8), 0, 0, 0),
        "LowerArm.L": (D(25 + 10 * slam), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(35 * slam + 14), D(-12), D(-8), 0, 0, 0),
        "LowerArm.R": (D(25 + 10 * slam), 0, 0, 0, 0, 0),
        "Thigh.L": (D(-12 * max(0, slam)), 0, 0, 0, 0, 0),
        "Shin.L": (D(18 * max(0, slam)), 0, 0, 0, 0, 0),
        "Foot.L": (D(-6 * max(0, slam)), 0, 0, 0, 0, 0),
        "Thigh.R": (D(-12 * max(0, slam)), 0, 0, 0, 0, 0),
        "Shin.R": (D(18 * max(0, slam)), 0, 0, 0, 0, 0),
        "Foot.R": (D(-6 * max(0, slam)), 0, 0, 0, 0, 0),
    }


def eval_zspecialcast_pose(u: float) -> dict:
    """Cycle ZSpecialCast expressif (tambour/ruche/bouclier/fumée/gigogne)."""
    w = 2.0 * math.pi * u
    p = math.sin(w)
    p2 = math.sin(2 * w)
    return {
        "Pelvis": (D(4 * p), D(8 * p), 0, 0, 0.03 * abs(p2), 0),
        "Spine": (D(8 * p), 0, D(6 * math.cos(w)), 0, 0, 0),
        "Chest": (D(12 * p), D(10 * p), 0, 0, 0, 0),
        "Neck": (D(-4 * p), 0, 0, 0, 0, 0),
        "Head": (D(-8 * p), D(-8 * p), D(6 * math.sin(w)), 0, 0, 0),
        "Hat": (D(-4 * p2), 0, D(6 * p), 0, 0, 0),
        "UpperArm.L": (D(42 + 26 * p2), D(18), D(14), 0, 0, 0),
        "LowerArm.L": (D(34 - 16 * p2), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(42 - 26 * p2), D(-18), D(-14), 0, 0, 0),
        "LowerArm.R": (D(34 + 16 * p2), 0, 0, 0, 0, 0),
        "Thigh.L": (D(18 * p), 0, 0, 0, 0, 0),
        "Shin.L": (D(-16 * max(0, -p) - 4), 0, 0, 0, 0, 0),
        "Foot.L": (D(6 * p), 0, 0, 0, 0, 0),
        "Thigh.R": (D(-18 * p), 0, 0, 0, 0, 0),
        "Shin.R": (D(-16 * max(0, p) - 4), 0, 0, 0, 0, 0),
        "Foot.R": (D(-6 * p), 0, 0, 0, 0, 0),
    }


def generate_zombie_clips_and_gifs() -> dict:
    slam_clip = al1._sample_zombie_clip(eval_zslamdrill_pose, 20)
    slam_clip["loop"] = False
    spec_clip = al1._sample_zombie_clip(eval_zspecialcast_pose, 20)
    spec_clip["loop"] = True
    out_clips = {"ZSlamDrill": slam_clip, "ZSpecialCast": spec_clip}

    ax_u, ax_r, ax_f = Vector((0, 0, 1)), Vector((0, -1, 0)), Vector((1, 0, 0))
    specs = (
        ("ZombieTitanChantier", "ZSlamDrill", eval_zslamdrill_pose, 20, (244, 180, 30)),
        ("ZombieTambour", "ZSpecialCast", eval_zspecialcast_pose, 20, (200, 40, 46)),
        ("ZombieRuche", "ZSpecialCast", eval_zspecialcast_pose, 20, (244, 164, 28)),
        ("ZombieMiroir", "ZSpecialCast", eval_zspecialcast_pose, 20, (140, 56, 184)),
        ("ZombieFumee", "ZSpecialCast", eval_zspecialcast_pose, 20, (184, 76, 255)),
        ("ZombieGigogne", "ZSpecialCast", eval_zspecialcast_pose, 20, (200, 56, 62)),
    )
    gifs = {}
    for species, cname, eval_fn, n_fr, accent in specs:
        blend_path = LOT3_DIR / species / f"{species}_gameready.blend"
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
            u = fi / max(1, n_fr)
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
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Zombie | Anim {cname} | Lot 3 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_{cname.lower()}.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        gifs[species] = str(gif_p)
    return {"clips": out_clips, "gifs": gifs}


# ==============================================================================
# 3. 3 HERBES LOT 3 — GIF Animés (incl. Jaw_Drop & Crown_Royal 45%)
# ==============================================================================

def generate_herb_gifs() -> dict:
    out = {}
    for species, accent in (
        ("ChocRacine", (72, 238, 255)),
        ("DivaFleur", (218, 58, 130)),
        ("TruffeRoi", (170, 56, 206)),
    ):
        blend_path = LOT3_DIR / species / f"{species}_gameready.blend"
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
        n_fr = 18
        for fi in range(n_fr):
            w = (2.0 * math.pi * fi) / n_fr
            bob_z = 0.025 * abs(math.sin(w * 2))
            sway = math.radians(10.0) * math.sin(w)
            for k, ob in parts.items():
                if "Roots" in k:
                    ob.location = base_locs[k]
                    ob.rotation_euler = (0, 0, 0)
                elif "Jaw_Drop" in k:
                    drop = 0.032 * abs(math.sin(w * 2))
                    ob.location = base_locs[k] + Vector((0, 0, bob_z - drop))
                    ob.rotation_euler = (0, math.radians(16.0) * abs(math.sin(w * 2)), 0)
                elif "Crown_Royal" in k:
                    tilt = math.radians(24.0) * math.sin(w)
                    ob.location = base_locs[k] + Vector((0, 0, bob_z + 0.025 * abs(math.sin(w))))
                    ob.rotation_euler = (tilt * 0.7, -abs(tilt), 0)
                elif "Arms" in k:
                    ob.location = base_locs[k] + Vector((0.010 * math.sin(w * 2), 0, bob_z * 1.15))
                    ob.rotation_euler = (sway * 0.5, math.radians(-12) * math.sin(w * 2), 0)
                else:
                    ob.location = base_locs[k] + Vector((0, 0, bob_z))
                    ob.rotation_euler = (sway * 0.35, sway * 0.55, 0)
            bpy.context.view_layer.update()
            p = tmp_dir / f"f_{fi:03d}.png"
            scene.render.filepath = str(p)
            bpy.ops.render.render(write_still=True)
            tc = f"00:{fi / 24.0:05.2f}".replace(".", ":")
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Herbe | Anim Panic | Lot 3 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_panic.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = str(gif_p)
    return out


# ==============================================================================
# 4. 14 FICHIERS AUDIO R5 SYNTHÉTISÉS (.ogg Vorbis)
# ==============================================================================

def synthesize_lot3_audio() -> dict:
    sr = 44100
    rng = random.Random(303)
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    res = {}

    def mix(name: str, samples: list[float]):
        res[name] = ap._write_wav_and_mixdown_ogg(samples, AUDIO_DIR / f"{name}.ogg", sr)

    # 5 Plants
    # 1. Shoot_AnanasBass (0.42s) : subwoofer sub-bass drop + synth pop
    s, ph = [], 0.0
    for i in range(int(0.42 * sr)):
        t = i / sr
        ph += 2 * math.pi * (150 * math.exp(-7.0 * t) + 52) / sr
        pop = math.sin(2 * math.pi * 640 * t) * math.exp(-26.0 * t) * 0.30
        s.append((math.tanh(1.8 * math.sin(ph)) * math.exp(-5.0 * t) * 0.65 + pop) * 0.72)
    mix("Shoot_AnanasBass", s)

    # 2. Shoot_LotusCristal (0.44s) : carillon cristallin scintillant
    s = []
    for i in range(int(0.44 * sr)):
        t = i / sr
        c = (math.sin(2 * math.pi * 1180 * t) * 0.45 + math.sin(2 * math.pi * 1770 * t) * 0.35 + math.sin(2 * math.pi * 2360 * t) * 0.20)
        s.append(c * min(1.0, t / 0.008) * math.exp(-8.5 * t) * 0.70)
    mix("Shoot_LotusCristal", s)

    # 3. Shoot_BananeGlissade (0.40s) : slide cartoon vers le haut + boing
    s, ph = [], 0.0
    for i in range(int(0.40 * sr)):
        t = i / sr
        ph += 2 * math.pi * (280 + 780 * (t / 0.40)) / sr
        s.append(math.sin(ph) * min(1.0, t / 0.015) * math.exp(-5.5 * t) * 0.68)
    mix("Shoot_BananeGlissade", s)

    # 4. Shoot_RafflesiaToxique (0.46s) : souffle acide bouillonnant + pop toxique
    lp = 0.0
    s = []
    for i in range(int(0.46 * sr)):
        t = i / sr
        lp = lp * 0.68 + rng.uniform(-1, 1) * 0.32
        bub = math.sin(2 * math.pi * (240 + 180 * math.sin(38 * t)) * t) * 0.36
        s.append((lp * 0.55 + bub) * min(1.0, t / 0.02) * math.exp(-5.2 * t) * 0.70)
    mix("Shoot_RafflesiaToxique", s)

    # 5. Shoot_DragonfruitOmega (0.48s) : rugissement royal + blast plasma
    s, ph = [], 0.0
    for i in range(int(0.48 * sr)):
        t = i / sr
        ph += 2 * math.pi * (220 - 110 * (t / 0.48)) / sr
        ring = math.sin(2 * math.pi * 880 * t) * math.exp(-12.0 * t) * 0.35
        s.append((math.tanh(1.9 * math.sin(ph)) * math.exp(-4.5 * t) * 0.62 + ring) * 0.72)
    mix("Shoot_DragonfruitOmega", s)

    # 6 Zombies
    # 6. Zombie_TambourMarch (0.46s) : double frappe grosse caisse + sifflet bref
    s = []
    for i in range(int(0.46 * sr)):
        t = i / sr
        h1 = math.sin(2 * math.pi * (110 * math.exp(-12 * t) + 55) * t) * math.exp(-12 * t)
        t2 = max(0.0, t - 0.16)
        h2 = (math.sin(2 * math.pi * (110 * math.exp(-12 * t2) + 55) * t2) * math.exp(-10 * t2)) if t >= 0.16 else 0.0
        wh = math.sin(2 * math.pi * 1950 * t) * math.exp(-18 * max(0.0, t - 0.24)) * (0.20 if t >= 0.24 else 0.0)
        s.append((h1 * 0.55 + h2 * 0.60 + wh) * 0.74)
    mix("Zombie_TambourMarch", s)

    # 7. Zombie_RucheBuzz (0.50s) : bourdonnement essaim + bip radar
    s = []
    for i in range(int(0.50 * sr)):
        t = i / sr
        buzz = math.tanh(1.5 * math.sin(2 * math.pi * (165 + 22 * math.sin(28 * t)) * t)) * 0.42
        bip = math.sin(2 * math.pi * 1320 * t) * math.exp(-22 * t) * 0.35
        s.append((buzz * math.sin(math.pi * t / 0.50) + bip) * 0.68)
    mix("Zombie_RucheBuzz", s)

    # 8. Zombie_MiroirSparkle (0.44s) : ricochet miroir brillant + groove disco
    s = []
    for i in range(int(0.44 * sr)):
        t = i / sr
        d1 = math.sin(2 * math.pi * 1480 * t) * math.exp(-10 * t) * 0.42
        d2 = math.sin(2 * math.pi * 2220 * t) * math.exp(-12 * t) * 0.32
        s.append((d1 + d2) * min(1.0, t / 0.008) * 0.72)
    mix("Zombie_MiroirSparkle", s)

    # 9. Zombie_FumeePoof (0.42s) : poof ninja fumigène doux
    lp = 0.0
    s = []
    for i in range(int(0.42 * sr)):
        t = i / sr
        lp = lp * 0.78 + rng.uniform(-1, 1) * 0.22
        thump = math.sin(2 * math.pi * 180 * math.exp(-12 * t) * t) * math.exp(-14 * t) * 0.45
        s.append((lp * math.exp(-7.5 * t) * 0.60 + thump) * 0.72)
    mix("Zombie_FumeePoof", s)

    # 10. Zombie_GigognePop (0.38s) : pop bois creux de matriochka
    s, ph = [], 0.0
    for i in range(int(0.38 * sr)):
        t = i / sr
        ph += 2 * math.pi * (320 + 480 * math.exp(-22 * t)) / sr
        p2 = math.sin(2 * math.pi * 540 * max(0.0, t - 0.12)) * math.exp(-16 * max(0.0, t - 0.12)) * (0.45 if t >= 0.12 else 0.0)
        s.append((math.sin(ph) * math.exp(-14 * t) * 0.62 + p2) * 0.72)
    mix("Zombie_GigognePop", s)

    # 11. Zombie_TitanChantierSlam (0.58s) : gros impact marteau-piqueur + grondement
    lp = 0.0
    s, ph = [], 0.0
    for i in range(int(0.58 * sr)):
        t = i / sr
        lp = lp * 0.65 + rng.uniform(-1, 1) * 0.35
        ph += 2 * math.pi * (95 * math.exp(-6.0 * t) + 42) / sr
        pulse = (0.5 + 0.5 * math.sin(2 * math.pi * 18 * t)) * math.exp(-4.5 * t)
        s.append((math.tanh(2.0 * math.sin(ph)) * math.exp(-5.0 * t) * 0.58 + lp * pulse * 0.45) * 0.76)
    mix("Zombie_TitanChantierSlam", s)

    # 3 Herbs (noms locaux Weed_*Scream.ogg)
    # 12. Weed_ChocRacineScream (0.50s) : décharge électrique + cri surpris
    s, ph = [], 0.0
    for i in range(int(0.50 * sr)):
        t = i / sr
        ph += 2 * math.pi * (760 + 260 * math.sin(55 * t)) / sr
        zap = rng.uniform(-0.35, 0.35) * math.exp(-9.0 * t)
        s.append((math.tanh(1.5 * math.sin(ph)) * math.exp(-4.2 * t) * 0.55 + zap) * min(1.0, t / 0.01) * 0.68)
    mix("Weed_ChocRacineScream", s)

    # 13. Weed_DivaFleurScream (0.58s) : note opéra soprano vibrato
    s, ph = [], 0.0
    for i in range(int(0.58 * sr)):
        t = i / sr
        ph += 2 * math.pi * (784 + 32 * math.sin(2 * math.pi * 6.5 * t)) / sr
        env = min(1.0, t / 0.05) * math.exp(-2.8 * max(0, t - 0.15))
        s.append((0.68 * math.sin(ph) + 0.22 * math.sin(2 * ph)) * env * 0.68)
    mix("Weed_DivaFleurScream", s)

    # 14. Weed_TruffeRoiScream (0.54s) : fanfare royale "HMPH!" cuivrée
    s, ph = [], 0.0
    for i in range(int(0.54 * sr)):
        t = i / sr
        f = 340 if t < 0.16 else 440
        ph += 2 * math.pi * f / sr
        env = min(1.0, t / 0.03) * math.exp(-3.8 * max(0, t - 0.18))
        s.append(math.tanh(1.6 * (math.sin(ph) + 0.4 * math.sin(2 * ph))) * env * 0.66)
    mix("Weed_TruffeRoiScream", s)

    return res


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--part", choices=["all", "plants", "zombies", "weeds", "audio"], default="all")
    args = parser.parse_args(argv)

    LOT3_DIR.mkdir(parents=True, exist_ok=True)
    if args.part in ("all", "plants"):
        plants_res = generate_plant_clips_and_gifs()
        (LOT3_DIR / "_tmp_plants_anim.json").write_text(json.dumps(plants_res, indent=2), encoding="utf-8")
    if args.part in ("all", "zombies"):
        zombies_res = generate_zombie_clips_and_gifs()
        (LOT3_DIR / "_tmp_zombies_anim.json").write_text(json.dumps(zombies_res, indent=2), encoding="utf-8")
    if args.part in ("all", "weeds"):
        herbs_res = generate_herb_gifs()
        (LOT3_DIR / "_tmp_weeds_anim.json").write_text(json.dumps(herbs_res, indent=2), encoding="utf-8")
    if args.part in ("all", "audio"):
        audio_res = synthesize_lot3_audio()
        (LOT3_DIR / "_tmp_audio_anim.json").write_text(json.dumps(audio_res, indent=2), encoding="utf-8")

    pp = LOT3_DIR / "_tmp_plants_anim.json"
    zp = LOT3_DIR / "_tmp_zombies_anim.json"
    if pp.exists() and zp.exists():
        plants_d = json.loads(pp.read_text(encoding="utf-8"))
        zombies_d = json.loads(zp.read_text(encoding="utf-8"))
        clips_bundle = {
            "Plants": {sp: {"lockHeadToCore": d["lockHeadToCore"], "loop_errors": d["loop_errors"], "clips": d["clips"]} for sp, d in plants_d.items()},
            "Zombies": zombies_d["clips"],
        }
        clips_path = LOT3_DIR / "lot3_clips.json"
        clips_path.write_text(json.dumps(clips_bundle, indent=2), encoding="utf-8")
        print("LOT3_CLIPS_WRITTEN:", clips_path)


if __name__ == "__main__":
    main()
