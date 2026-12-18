"""Animations Slerp, Previews GIF (bandeau HUD Lot 2) & 15 Audios OGG Vorbis R5 pour le Lot 2 Expansion V1.

Génère :
  1. blender/assets/expansion_v1/lot2/lot2_clips.json
     (5 Plantes Idle/Shoot/Hit/JB + ZombieBelier ZRamCharge)
  2. 15 GIF animés avec bandeau HUD permanent sous docs/previews/expansion_v1/lot2/blender/
  3. 15 fichiers audio .ogg synthétisés R5 via `bpy.ops.sound.mixdown` sous blender/assets/expansion_v1/lot2/audio/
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
import animate_zombies_v1 as az
import common_kit as ck
import make_gifs_from_mp4 as gif_enc
import preview_hud_overlay as hud
import rework_qa_studio as rqa

LOT2_DIR = ROOT_DIR / "blender" / "assets" / "expansion_v1" / "lot2"
PREVIEW_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1" / "lot2" / "blender"
AUDIO_DIR = LOT2_DIR / "audio"

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28
D = math.radians


# ==============================================================================
# 1. 5 PLANTES LOT 2 — Clips Slerp 6 Organes + GIF Shoot
# ==============================================================================

PLANT_SPECS = {
    "OignonPleureur": {"accent": (101, 217, 255), "idle_amp": 1.15, "shoot_limbs": (10, -8, 12), "shoot_core": (0, 14, 0)},
    "DioneeCroqueuse": {"accent": (236, 77, 138), "idle_amp": 1.25, "shoot_limbs": (-10, 14, 0), "shoot_core": (0, 20, 0)},
    "CitrouilleBunker": {"accent": (228, 112, 28), "idle_amp": 0.75, "shoot_limbs": (6, 12, -8), "shoot_core": (0, 10, 0)},
    "OrchideeAimant": {"accent": (236, 78, 168), "idle_amp": 1.20, "shoot_limbs": (14, 10, 14), "shoot_core": (0, 12, 0)},
    "MaisPopcorn": {"accent": (246, 194, 34), "idle_amp": 1.30, "shoot_limbs": (-12, 16, 10), "shoot_core": (0, 14, 0)},
}


def generate_plant_clips_and_gifs() -> dict:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    out = {}
    for species, cfg in PLANT_SPECS.items():
        blend_path = LOT2_DIR / species / f"{species}_gameready.blend"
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
                hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Plante | Anim Shoot | Lot 2 | {tc}", accent_rgb=cfg["accent"])
            )
        gif_p = PREVIEW_DIR / f"{species}_anim_shoot.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=5)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = {"lockHeadToCore": True, "loop_errors": loop_errors, "clips": baked_clips, "anim_gif": str(gif_p)}
    return out


# ==============================================================================
# 2. 6 ZOMBIES LOT 2 — Clip ZRamCharge + 6 GIFs
# ==============================================================================

def eval_zramcharge_pose(u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    """ZRamCharge (ZombieBelier) : charge lourde tête baissée avec porte de frigo en avant."""
    w = 2.0 * math.pi * u
    stride = math.sin(w)
    bob = abs(math.cos(w))
    return {
        "Pelvis": (D(18 + 4 * bob), D(6 * stride), D(-4 * stride), 0.03 * bob, -0.04 * (1 - bob), 0),
        "Spine": (D(14 + 3 * bob), D(-5 * stride), 0, 0, 0, 0),
        "Chest": (D(16 + 4 * bob), D(-6 * stride), 0, 0, 0, 0),
        "Neck": (D(-12), 0, 0, 0, 0, 0),
        "Head": (D(-14), D(4 * stride), 0, 0, 0, 0),
        "Hat": (D(-4 * bob), 0, 0, 0, 0, 0),
        "UpperArm.L": (D(22), D(8), D(6), 0, 0, 0),
        "LowerArm.L": (D(36), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(22), D(-8), D(-6), 0, 0, 0),
        "LowerArm.R": (D(36), 0, 0, 0, 0, 0),
        "Thigh.L": (D(36 * stride + 10), 0, 0, 0, 0, 0),
        "Shin.L": (D(-28 * max(0, -stride) - 14), 0, 0, 0, 0, 0),
        "Foot.L": (D(12 * stride), 0, 0, 0, 0, 0),
        "Thigh.R": (D(-36 * stride + 10), 0, 0, 0, 0, 0),
        "Shin.R": (D(-28 * max(0, stride) - 14), 0, 0, 0, 0, 0),
        "Foot.R": (D(-12 * stride), 0, 0, 0, 0, 0),
    }


def eval_zwalk_simple_pose(u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    w = 2.0 * math.pi * u
    s = math.sin(w)
    b = abs(math.cos(w))
    return {
        "Pelvis": (D(6 + 3 * b), D(7 * s), D(5 * s), 0, -0.025 * (1 - b), 0),
        "Spine": (D(6), D(-5 * s), D(-4 * s), 0, 0, 0),
        "Chest": (D(6), D(-7 * s), D(-4 * s), 0, 0, 0),
        "Neck": (D(-4), 0, 0, 0, 0, 0),
        "Head": (D(-6 + 4 * b), D(6 * s), D(5 * math.cos(w)), 0, 0, 0),
        "Hat": (D(-3 * b), 0, 0, 0, 0, 0),
        "UpperArm.L": (D(26 - 14 * s), D(8), D(6), 0, 0, 0),
        "LowerArm.L": (D(22), 0, 0, 0, 0, 0),
        "UpperArm.R": (D(26 + 14 * s), D(-8), D(-6), 0, 0, 0),
        "LowerArm.R": (D(22), 0, 0, 0, 0, 0),
        "Thigh.L": (D(28 * s), 0, 0, 0, 0, 0),
        "Shin.L": (D(-26 * max(0, -s) - 6), 0, 0, 0, 0, 0),
        "Foot.L": (D(10 * s), 0, 0, 0, 0, 0),
        "Thigh.R": (D(-28 * s), 0, 0, 0, 0, 0),
        "Shin.R": (D(-26 * max(0, s) - 6), 0, 0, 0, 0, 0),
        "Foot.R": (D(-10 * s), 0, 0, 0, 0, 0),
    }


def generate_zombie_clips_and_gifs() -> dict:
    ram_clip = al1._sample_zombie_clip(eval_zramcharge_pose, 18)
    ram_clip["loop"] = True
    out_clips = {"ZRamCharge": ram_clip}

    ax_u, ax_r, ax_f = Vector((0, 0, 1)), Vector((0, -1, 0)), Vector((1, 0, 0))
    specs = (
        ("ZombieBelier", "ZRamCharge", eval_zramcharge_pose, 18, (245, 194, 27)),
        ("ZombieChefMetal", "ZWalk", eval_zwalk_simple_pose, 20, (196, 205, 216)),
        ("ZombieBarilTox", "ZWalk", eval_zwalk_simple_pose, 20, (140, 255, 46)),
        ("ZombieCryo", "ZWalk", eval_zwalk_simple_pose, 20, (78, 232, 255)),
        ("ZombieRoller", "ZWalk", eval_zwalk_simple_pose, 20, (60, 194, 212)),
        ("ZombieAspiCash", "ZWalk", eval_zwalk_simple_pose, 20, (236, 120, 72)),
    )
    gifs = {}
    for species, cname, eval_fn, n_fr, accent in specs:
        blend_path = LOT2_DIR / species / f"{species}_gameready.blend"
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
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Zombie | Anim {cname} | Lot 2 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_{cname.lower()}.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        gifs[species] = str(gif_p)
    return {"clips": out_clips, "gifs": gifs}


# ==============================================================================
# 3. 4 HERBES LOT 2 — GIF Animés
# ==============================================================================

def generate_herb_gifs() -> dict:
    out = {}
    for species, accent in (
        ("RougiPousse", (255, 130, 165)),
        ("RigolHerbe", (216, 232, 50)),
        ("RonceRage", (210, 90, 228)),
        ("CramponPousse", (104, 186, 70)),
    ):
        blend_path = LOT2_DIR / species / f"{species}_gameready.blend"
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
            bob_z = 0.022 * abs(math.sin(w * 2))
            sway = math.radians(10.0) * math.sin(w)
            for k, ob in parts.items():
                if "Roots" in k:
                    ob.location = base_locs[k]
                    ob.rotation_euler = (0, 0, 0)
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
            frames_rgb.append(hud.stamp_indicator_rgb(hud.load_rgb_png(p), f"{species} | Herbe | Anim Panic | Lot 2 | {tc}", accent_rgb=accent))
        gif_p = PREVIEW_DIR / f"{species}_anim_panic.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out[species] = str(gif_p)
    return out


# ==============================================================================
# 4. 15 FICHIERS AUDIO R5 SYNTHÉTISÉS (.ogg Vorbis)
# ==============================================================================

def _synth_tone(fn, dur: float, sr: int = 44100) -> list[float]:
    n = int(dur * sr)
    return [max(-0.95, min(0.95, fn(i / sr, sr))) for i in range(n)]


def synthesize_lot2_audio() -> dict:
    sr = 44100
    rng = random.Random(202)
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    res = {}

    def mix(name: str, samples: list[float]):
        res[name] = ap._write_wav_and_mixdown_ogg(samples, AUDIO_DIR / f"{name}.ogg", sr)

    # 5 Plants
    # 1. Shoot_OignonPleureur (0.40s) : splash lacrymal liquide + léger couinement
    lp = 0.0
    s = []
    for i in range(int(0.40 * sr)):
        t = i / sr
        lp = lp * 0.72 + rng.uniform(-1, 1) * 0.28
        drop = math.sin(2 * math.pi * (720 - 380 * (t / 0.40)) * t) * math.exp(-9.0 * t)
        s.append((lp * math.exp(-6.5 * t) * 0.55 + drop * 0.42) * 0.72)
    mix("Shoot_OignonPleureur", s)

    # 2. Shoot_DioneeCroqueuse (0.34s) : claquement de mâchoire sec + grondement
    s = []
    for i in range(int(0.34 * sr)):
        t = i / sr
        snap = rng.uniform(-1, 1) * math.exp(-32.0 * t) * 0.75
        chomp = math.sin(2 * math.pi * (220 - 110 * (t / 0.34)) * t) * math.exp(-11.0 * t) * 0.55
        s.append((snap + chomp) * 0.75)
    mix("Shoot_DioneeCroqueuse", s)

    # 3. Shoot_CitrouilleBunker (0.42s) : coup lourd métallique sur bouclier
    s = []
    for i in range(int(0.42 * sr)):
        t = i / sr
        clang = (math.sin(2 * math.pi * 290 * t) + 0.5 * math.sin(2 * math.pi * 462 * t)) * math.exp(-9.5 * t)
        thud = math.sin(2 * math.pi * (120 * math.exp(-12 * t)) * t) * math.exp(-14.0 * t)
        s.append((clang * 0.48 + thud * 0.52) * 0.72)
    mix("Shoot_CitrouilleBunker", s)

    # 4. Shoot_OrchideeAimant (0.40s) : impulsion magnétique FM descendante/montante
    s, ph = [], 0.0
    for i in range(int(0.40 * sr)):
        t = i / sr
        ph += 2 * math.pi * (440 + 680 * math.sin(math.pi * t / 0.40)) / sr
        s.append((0.55 * math.sin(ph) + 0.20 * math.sin(2.5 * ph)) * math.exp(-6.5 * t) * 0.70)
    mix("Shoot_OrchideeAimant", s)

    # 5. Shoot_MaisPopcorn (0.32s) : double pop sec de maïs éclaté
    s = []
    for i in range(int(0.32 * sr)):
        t = i / sr
        p1 = math.sin(2 * math.pi * 560 * t) * math.exp(-28.0 * t)
        p2 = (math.sin(2 * math.pi * 680 * max(0, t - 0.11)) * math.exp(-26.0 * max(0, t - 0.11))) if t > 0.11 else 0.0
        n_pop = rng.uniform(-1, 1) * (math.exp(-36 * t) + (math.exp(-36 * max(0, t - 0.11)) if t > 0.11 else 0.0)) * 0.35
        s.append((p1 * 0.55 + p2 * 0.55 + n_pop) * 0.75)
    mix("Shoot_MaisPopcorn", s)

    # 6 Zombies
    # 6. Zombie_BelierCharge (0.50s) : grondement lourd + choc métallique porte frigo
    s, ph = [], 0.0
    for i in range(int(0.50 * sr)):
        t = i / sr
        ph += 2 * math.pi * (110 + 90 * math.exp(-6 * t)) / sr
        hit = math.sin(2 * math.pi * 240 * t) * math.exp(-10 * t) * 0.45
        s.append((math.tanh(1.6 * math.sin(ph)) * math.exp(-4.5 * t) * 0.55 + hit) * 0.74)
    mix("Zombie_BelierCharge", s)

    # 7. Zombie_ChefMetalClang (0.44s) : bang marmite inox résonnant
    s = []
    for i in range(int(0.44 * sr)):
        t = i / sr
        c = (math.sin(2 * math.pi * 640 * t) + 0.6 * math.sin(2 * math.pi * 1020 * t) + 0.35 * math.sin(2 * math.pi * 1580 * t)) * math.exp(-8.5 * t)
        s.append(c * 0.45)
    mix("Zombie_ChefMetalClang", s)

    # 8. Zombie_BarilToxSplash (0.48s) : glouglou toxique + éclaboussure acide
    s, lp, ph = [], 0.0, 0.0
    for i in range(int(0.48 * sr)):
        t = i / sr
        lp = lp * 0.76 + rng.uniform(-1, 1) * 0.24
        ph += 2 * math.pi * (280 + 220 * math.sin(2 * math.pi * 16 * t)) / sr
        s.append((lp * math.exp(-5.0 * t) * 0.5 + math.sin(ph) * math.exp(-6.5 * t) * 0.35) * 0.72)
    mix("Zombie_BarilToxSplash", s)

    # 9. Zombie_CryoFreeze (0.46s) : souffle givré cristallin
    s, hp = [], 0.0
    for i in range(int(0.46 * sr)):
        t = i / sr
        hp = rng.uniform(-1, 1) * 0.45
        ice = (math.sin(2 * math.pi * 1760 * t) + 0.5 * math.sin(2 * math.pi * 2340 * t)) * math.exp(-9.0 * t) * 0.35
        s.append((hp * math.exp(-5.5 * t) * 0.45 + ice) * 0.70)
    mix("Zombie_CryoFreeze", s)

    # 10. Zombie_RollerDash (0.42s) : glissement roulettes + sifflet synthé
    s, ph = [], 0.0
    for i in range(int(0.42 * sr)):
        t = i / sr
        ph += 2 * math.pi * (320 + 480 * (t / 0.42)) / sr
        whir = math.sin(ph) * math.sin(math.pi * min(1.0, t / 0.42)) * 0.45
        roll = rng.uniform(-1, 1) * (0.18 + 0.12 * math.sin(2 * math.pi * 28 * t)) * math.exp(-4.0 * t)
        s.append((whir + roll) * 0.72)
    mix("Zombie_RollerDash", s)

    # 11. Zombie_AspiCashVac (0.48s) : aspiration aspirateur + cliquetis pièce
    s, ph = [], 0.0
    for i in range(int(0.48 * sr)):
        t = i / sr
        ph += 2 * math.pi * (160 + 260 * (t / 0.48)) / sr
        vac = (0.38 * math.tanh(1.5 * math.sin(ph)) + 0.20 * rng.uniform(-1, 1)) * math.sin(math.pi * min(1.0, t / 0.48))
        coin = (math.sin(2 * math.pi * 1980 * max(0, t - 0.24)) * math.exp(-16 * max(0, t - 0.24))) if t > 0.24 else 0.0
        s.append((vac + coin * 0.45) * 0.70)
    mix("Zombie_AspiCashVac", s)

    # 4 Herbs
    # 12. Weed_RougiPousseScream (0.50s) : petit couinement timide montant
    s, ph = [], 0.0
    for i in range(int(0.50 * sr)):
        t = i / sr
        ph += 2 * math.pi * (620 + 180 * math.sin(math.pi * t / 0.50)) / sr
        s.append(math.sin(ph) * min(1.0, t / 0.04) * math.exp(-3.8 * max(0, t - 0.10)) * 0.58)
    mix("Weed_RougiPousseScream", s)

    # 13. Weed_RigolHerbeScream (0.56s) : rire saccadé "hahaha" rapide
    s, ph = [], 0.0
    for i in range(int(0.56 * sr)):
        t = i / sr
        ph += 2 * math.pi * (520 + 140 * math.sin(2 * math.pi * 9.5 * t)) / sr
        pulse = max(0.15, math.sin(2 * math.pi * 7.5 * t))
        s.append(math.sin(ph) * pulse * math.exp(-2.8 * max(0, t - 0.15)) * 0.60)
    mix("Weed_RigolHerbeScream", s)

    # 14. Weed_RonceRageScream (0.54s) : cri rageux grognant grave-aigu
    s, ph = [], 0.0
    for i in range(int(0.54 * sr)):
        t = i / sr
        ph += 2 * math.pi * (240 + 280 * min(1.0, t / 0.20) - 80 * max(0, (t - 0.25) / 0.29)) / sr
        s.append(math.tanh(2.2 * math.sin(ph)) * min(1.0, t / 0.03) * math.exp(-3.5 * max(0, t - 0.15)) * 0.58)
    mix("Weed_RonceRageScream", s)

    # 15. Weed_CramponPousseScream (0.50s) : cri d'effort "HMPH!" ferme
    s, ph = [], 0.0
    for i in range(int(0.50 * sr)):
        t = i / sr
        ph += 2 * math.pi * (190 + 120 * math.exp(-7.0 * t)) / sr
        s.append((0.60 * math.tanh(1.5 * math.sin(ph)) + 0.20 * math.sin(2 * ph)) * min(1.0, t / 0.03) * math.exp(-4.5 * max(0, t - 0.08)) * 0.65)
    mix("Weed_CramponPousseScream", s)

    return res


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--part", choices=["all", "plants", "zombies", "weeds", "audio"], default="all")
    args = parser.parse_args(argv)

    LOT2_DIR.mkdir(parents=True, exist_ok=True)
    if args.part in ("all", "plants"):
        plants_res = generate_plant_clips_and_gifs()
        (LOT2_DIR / "_tmp_plants_anim.json").write_text(json.dumps(plants_res, indent=2), encoding="utf-8")
    if args.part in ("all", "zombies"):
        zombies_res = generate_zombie_clips_and_gifs()
        (LOT2_DIR / "_tmp_zombies_anim.json").write_text(json.dumps(zombies_res, indent=2), encoding="utf-8")
    if args.part in ("all", "weeds"):
        herbs_res = generate_herb_gifs()
        (LOT2_DIR / "_tmp_weeds_anim.json").write_text(json.dumps(herbs_res, indent=2), encoding="utf-8")
    if args.part in ("all", "audio"):
        audio_res = synthesize_lot2_audio()
        (LOT2_DIR / "_tmp_audio_anim.json").write_text(json.dumps(audio_res, indent=2), encoding="utf-8")

    # Assemble lot2_clips.json if plants & zombies partials exist
    pp = LOT2_DIR / "_tmp_plants_anim.json"
    zp = LOT2_DIR / "_tmp_zombies_anim.json"
    if pp.exists() and zp.exists():
        plants_d = json.loads(pp.read_text(encoding="utf-8"))
        zombies_d = json.loads(zp.read_text(encoding="utf-8"))
        clips_bundle = {
            "Plants": {sp: {"lockHeadToCore": d["lockHeadToCore"], "loop_errors": d["loop_errors"], "clips": d["clips"]} for sp, d in plants_d.items()},
            "Zombies": zombies_d["clips"],
        }
        clips_path = LOT2_DIR / "lot2_clips.json"
        clips_path.write_text(json.dumps(clips_bundle, indent=2), encoding="utf-8")
        print("LOT2_CLIPS_WRITTEN:", clips_path)


if __name__ == "__main__":
    main()
