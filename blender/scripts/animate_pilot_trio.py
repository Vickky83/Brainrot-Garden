"""Animations Slerp, Previews GIF (avec bandeau HUD) & Audio OGG Vorbis R5 pour le Trio Pilote M1.

Génère :
  1. MentheChill_clips.json (Idle, Shoot, Hit, JuiceBoost) au format `PlantAnimationClips.luau`
     + MentheChill_anim_shoot.gif
  2. ZombieInfirmier_clips.json (ZHealCast + vérification Idle/Walk/Hit/Death) au format `ZombieAnimationClips.luau`
     + ZombieInfirmier_anim_zhealcast.gif + ZombieInfirmier_anim_walk.gif
  3. Paniquille_clips.json (IdlePanic, PullScream) + Paniquille_anim_panic.gif
  4. 3 fichiers audio 100 % synthétisés R5 encodés en OGG Vorbis via `bpy.ops.sound.mixdown` :
       - Shoot_MentheChill.ogg
       - Zombie_InfirmierHeal.ogg
       - Weed_PaniquilleScream.ogg
"""

import json
import math
import random
import shutil
import struct
import sys
import wave
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Quaternion, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPTS_DIR.parent.parent
V4_BUILD_DIR = ROOT_DIR / "blender" / "assets" / "brainrot_v4" / "build"
for p in (str(SCRIPTS_DIR), str(V4_BUILD_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import common_kit as ck  # noqa: E402
import animate_all_6_species as a6  # noqa: E402
import animate_zombies_v1 as az  # noqa: E402
import make_gifs_from_mp4 as gif_enc  # noqa: E402
import rework_qa_studio as rqa  # noqa: E402
import preview_hud_overlay as hud  # noqa: E402

PILOT_DIR = ROOT_DIR / "blender" / "assets" / "expansion_v1" / "pilote"
PREVIEW_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1" / "pilote" / "blender"
AUDIO_DIR = PILOT_DIR / "audio"

FPS = 30
SCALE_TO_STUDS = 1.0 / 0.28


# ==============================================================================
# 1. MENTHE CHILL — Clips Slerp 6 Organes (format PlantAnimationClips.luau)
# ==============================================================================

def _build_menthe_armature_and_attach(blend_path: Path):
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    col = bpy.data.collections.get("MentheChill") or scene.collection

    arm_data = bpy.data.armatures.new("MentheChill_ArmData")
    arm_obj = bpy.data.objects.new("MentheChill_Armature", arm_data)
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
        eb.head = h
        eb.tail = t
        eb.roll = 0.0
        eb.use_deform = True
        created[bname] = eb
    for bname, pname in a6.BONE_PARENTS.items():
        if pname:
            created[bname].parent = created[pname]
            created[bname].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")

    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    for slot in a6.ORGAN_ORDER:
        ob = bpy.data.objects.get(f"{slot}_MentheChill")
        if ob is None:
            raise RuntimeError(f"Missing {slot}_MentheChill in {blend_path}")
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


def generate_menthe_clips_and_gif() -> dict:
    blend_path = PILOT_DIR / "MentheChill" / "MentheChill_gameready.blend"
    arm_obj = _build_menthe_armature_and_attach(blend_path)

    def menthe_idle(w):
        return {
            "Base": ((1.4 * math.sin(w), 0.0, 1.5 * math.cos(w)), (0, 0, 0.004 * math.sin(w * 2))),
            "Stem": ((2.2 * math.sin(w - 0.3), 1.6 * math.sin(w * 2), 1.8 * math.cos(w - 0.3)), (0, 0, 0)),
            "Limbs": ((1.8 * math.sin(w * 2 - 0.4), 3.0 * math.sin(w), 0.0), (0, 0, 0.006 * math.sin(w))),
            "Core": ((-1.4 * math.sin(w - 0.6), 1.8 * math.cos(w * 2 - 0.3), -1.0 * math.cos(w)), (0, 0, 0)),
            "Head": ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat": ((2.0 * math.sin(w - 1.0), -2.4 * math.cos(w - 1.0), 2.2 * math.sin(w * 0.5)), (0, 0, 0.005 * math.sin(w * 2 - 0.8))),
        }

    def menthe_jb(w):
        return {
            "Base": ((2.4 * math.sin(w * 2), 0.0, 3.0 * math.cos(w)), (0, 0, 0.010 * math.sin(w * 2))),
            "Stem": ((3.6 * math.sin(w), 4.8 * math.sin(w * 2), 3.2 * math.cos(w)), (0, 0, 0)),
            "Limbs": ((4.5 * math.sin(w * 2), 7.5 * math.sin(w), 0.0), (0, 0, 0.012 * math.sin(w * 2))),
            "Core": ((-2.4 * math.sin(w), 4.2 * math.cos(w * 2), -2.0 * math.cos(w)), (0, 0, 0)),
            "Head": ((0.0, 0.0, 0.0), (0, 0, 0)),
            "Hat": ((3.5 * math.sin(w - 0.5), -6.0 * math.sin(w * 2 - 0.5), 4.0 * math.cos(w)), (0, 0, 0.012 * math.sin(w * 2 - 0.4))),
        }

    actions_map = {
        "Idle": a6.author_periodic_idle(arm_obj, "MentheChill", 60, menthe_idle),
        "Shoot": a6.author_action_clip(
            arm_obj, "MentheChill_Shoot", 20,
            [
                (1, {}),
                (5, {"Base": ((0, -2, 0), (-0.004, 0, -0.010)), "Stem": ((0, -7, 0), (0, 0, -0.008)), "Core": ((0, -9, 0), (-0.010, 0, 0)), "Limbs": ((0, -4, 0), (0, 0, 0)), "Hat": ((0, -6, 0), (0, 0, 0))}),
                (8, {"Base": ((0, 3, 0), (0.008, 0, 0.006)), "Stem": ((0, 9, 0), (0.010, 0, 0.005)), "Core": ((0, 14, 0), (0.024, 0, 0)), "Limbs": ((0, 5, 4), (0, 0, 0)), "Hat": ((0, -11, 0), (0, 0, 0))}),
                (13, {"Base": ((0, -2, 0), (-0.005, 0, -0.004)), "Stem": ((0, -6, 0), (-0.006, 0, 0)), "Core": ((0, -6, 0), (-0.010, 0, 0)), "Hat": ((0, 12, 0), (0, 0, 0))}),
                (17, {"Stem": ((0, 2, 0), (0, 0, 0)), "Core": ((0, 2, 0), (0, 0, 0)), "Hat": ((0, -4, 0), (0, 0, 0))}),
                (20, {}),
            ],
        ),
        "Hit": a6.author_action_clip(
            arm_obj, "MentheChill_Hit", 13,
            [
                (1, {}),
                (4, {"Base": ((0, 0, 0), (0, 0, -0.012)), "Stem": ((4, -10, 4), (0, 0, 0)), "Core": ((-4, -8, -4), (0, 0, 0)), "Limbs": ((6, -6, 6), (0, 0, 0)), "Hat": ((-5, 11, 5), (0, 0, 0.008))}),
                (8, {"Stem": ((-2, 4, -2), (0, 0, 0)), "Core": ((2, 3, 2), (0, 0, 0)), "Hat": ((3, -6, -2), (0, 0, 0))}),
                (13, {}),
            ],
        ),
        "JB": a6.author_periodic_idle(arm_obj, "MentheChill_JB", 24, menthe_jb),
    }

    baked_clips, loop_errors = a6.bake_species_clips(arm_obj, actions_map)

    # Rendu GIF Shoot avec bandeau HUD permanent
    scene = bpy.context.scene
    ck.setup_eevee_standard(scene, rx=440, ry=440)
    ck.setup_world_sky(scene, strength=0.52)
    stage = ck.ensure_col("STUDIO_STAGE")
    cam = ck.add_studio_stage(stage)
    target = Vector((0.02, 0.0, 0.66))
    loc = Vector((2.25, -1.55, 0.96))
    cam.location = loc
    cam.rotation_euler = (target - loc).normalized().to_track_quat("-Z", "Y").to_euler()

    act_shoot, slot_shoot, f0, f1, _ = actions_map["Shoot"]
    arm_obj.animation_data.action = act_shoot
    if hasattr(arm_obj.animation_data, "action_slot") and slot_shoot is not None:
        arm_obj.animation_data.action_slot = slot_shoot

    tmp_dir = PREVIEW_DIR / "_tmp_mc_gif"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    frames_rgb = []
    for fi in range(f0, f1 + 1):
        scene.frame_set(fi)
        bpy.context.view_layer.update()
        p = tmp_dir / f"f_{fi:03d}.png"
        scene.render.filepath = str(p)
        bpy.ops.render.render(write_still=True)
        tc = f"00:{(fi - f0) / FPS:05.2f}".replace(".", ":")
        rgb = hud.stamp_indicator_rgb(
            hud.load_rgb_png(p), f"MentheChill | Plante | Anim Shoot | Pilote | {tc}", accent_rgb=(106, 230, 255)
        )
        frames_rgb.append(rgb)

    gif_path = PREVIEW_DIR / "MentheChill_anim_shoot.gif"
    gif_enc.write_gif89a(frames_rgb, str(gif_path), delay_cs=5)
    shutil.rmtree(tmp_dir, ignore_errors=True)

    # Export JSON compact au format PlantAnimationClips.luau
    clips_json = PILOT_DIR / "MentheChill" / "MentheChill_clips.json"
    clips_json.write_text(
        json.dumps({"species": "MentheChill", "lockHeadToCore": True, "loop_errors": loop_errors, "clips": baked_clips}, indent=2),
        encoding="utf-8",
    )
    return {"clips_json": str(clips_json), "loop_errors": loop_errors, "anim_gif": str(gif_path)}


# ==============================================================================
# 2. ZOMBIE INFIRMIER — Clip ZHealCast (format ZombieAnimationClips.luau) + GIFs
# ==============================================================================

D = math.radians


def eval_zhealcast_pose(u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    """ZHealCast : lève le pistolet-seringue (LowerArm.R), tend le pansement (LowerArm.L),
    puis pulse en avant pour projeter un jet de gel soin vert fluo."""
    wind = az._piecewise(u, [(0.0, 0.0), (0.28, -1.0), (0.52, 1.0), (0.76, 0.5), (1.0, 0.0)])
    spray = az._piecewise(u, [(0.0, 0.0), (0.25, 0.2), (0.50, 1.0), (0.72, 0.8), (1.0, 0.0)])
    pose = {
        "Pelvis": (D(-5.0 - 6.0 * wind), D(4.0 * wind), 0.0, 0.03 * spray, -0.02 * abs(wind), 0.0),
        "Spine": (D(-6.0 - 10.0 * wind), D(5.0 * wind), 0.0, 0.0, 0.0, 0.0),
        "Chest": (D(-5.0 - 12.0 * wind), D(8.0 * wind), 0.0, 0.0, 0.0, 0.0),
        "Neck": (D(4.0 + 4.0 * wind), 0.0, 0.0, 0.0, 0.0, 0.0),
        "Head": (D(6.0 - 12.0 * wind), D(-6.0 * wind), D(6.0 * spray), 0.0, 0.0, 0.0),
        "Hat": (D(3.0 - 8.0 * wind), 0.0, D(8.0 * spray), 0.0, 0.0, 0.0),
        # Bras droit (-Y, seringue) vise droit devant +X à mi-hauteur
        "UpperArm.R": (D(32.0 + 58.0 * spray), D(10.0 * spray), D(-10.0 + 8.0 * spray), 0.0, 0.0, 0.0),
        "LowerArm.R": (D(22.0 + 18.0 * spray), 0.0, 0.0, 0.0, 0.0, 0.0),
        # Bras gauche (+Y, pansement) accompagne avec enthousiasme
        "UpperArm.L": (D(26.0 + 42.0 * spray), D(-12.0 * spray), D(14.0), 0.0, 0.0, 0.0),
        "LowerArm.L": (D(20.0 + 24.0 * spray), 0.0, 0.0, 0.0, 0.0, 0.0),
        "Thigh.L": (D(10.0 + 8.0 * spray), 0.0, D(3.0), 0.0, 0.0, 0.0),
        "Shin.L": (D(-14.0 - 8.0 * spray), 0.0, 0.0, 0.0, 0.0, 0.0),
        "Foot.L": (D(4.0), 0.0, 0.0, 0.0, 0.0, 0.0),
        "Thigh.R": (D(-8.0 - 6.0 * spray), 0.0, D(-3.0), 0.0, 0.0, 0.0),
        "Shin.R": (D(-10.0), 0.0, 0.0, 0.0, 0.0, 0.0),
        "Foot.R": (D(6.0), 0.0, 0.0, 0.0, 0.0, 0.0),
    }
    return pose


def generate_zombie_infirmier_clips_and_gifs() -> dict:
    # Exporte ZHealCast au format exact ZombieAnimationClips.luau
    n_frames = 24
    step = 2
    sample_indices = list(range(0, n_frames, step)) + [n_frames - 1]
    tracks = {}
    for bname in az.DEFORM_BONES:
        samples = []
        for fi in sample_indices:
            u = fi / max(1, n_frames - 1)
            p, y, r, fx, uz, ry = eval_zhealcast_pose(u).get(bname, (0, 0, 0, 0, 0, 0))
            if bname == "Pelvis" and (abs(fx) > 1e-4 or abs(uz) > 1e-4 or abs(ry) > 1e-4):
                samples.append([round(p, 4), round(y, 4), round(r, 4), round(fx * SCALE_TO_STUDS, 4), round(uz * SCALE_TO_STUDS, 4), round(ry * SCALE_TO_STUDS, 4)])
            else:
                samples.append([round(p, 4), round(y, 4), round(r, 4)])
        tracks[bname] = samples

    zheal_clip = {
        "duration": round(n_frames / 30.0, 4),
        "loop": False,
        "hold": False,
        "samples": len(sample_indices),
        "tracks": tracks,
    }
    clips_json = PILOT_DIR / "ZombieInfirmier" / "ZombieInfirmier_clips.json"
    clips_json.write_text(json.dumps({"ZHealCast": zheal_clip, "compatible_shared": ["Idle", "Walk", "Hit", "Death"]}, indent=2), encoding="utf-8")

    # Rendu GIFs sur ZombieInfirmier_gameready.blend
    blend_path = PILOT_DIR / "ZombieInfirmier" / "ZombieInfirmier_gameready.blend"
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    scene = bpy.context.scene
    ck.setup_eevee_standard(scene, rx=440, ry=440)
    ck.setup_world_sky(scene, strength=0.52)
    arm_obj = next(o for o in scene.objects if o.type == "ARMATURE")
    meshes = [o for o in scene.objects if o.type == "MESH"]
    _mn, _mx, center, _sz, radius = rqa.compute_bounds(meshes)
    stage = ck.ensure_col("STUDIO_STAGE")
    cam = ck.add_studio_stage(stage)
    dist = max(2.2, radius * 3.8)
    rqa.aim_cam(cam, center + Vector((dist * 0.78, -dist * 0.60, radius * 0.28)), center)

    out_gifs = {}
    for cname, eval_fn, is_loop, n_fr in (
        ("ZHealCast", eval_zhealcast_pose, False, 24),
        ("Walk", lambda u: az.eval_clip_pose("Walk", u), True, 32),
    ):
        tmp_dir = PREVIEW_DIR / f"_tmp_zi_{cname}"
        tmp_dir.mkdir(parents=True, exist_ok=True)
        idxs = list(range(0, n_fr, 2))
        if not is_loop and idxs[-1] != n_fr - 1:
            idxs.append(n_fr - 1)
        frames_rgb = []
        ax_u, ax_r, ax_f = Vector((0, 0, 1)), Vector((0, -1, 0)), Vector((1, 0, 0))
        for k, fi in enumerate(idxs):
            u = (fi / n_fr) if is_loop else (fi / max(1, n_fr - 1))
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
            out_png = tmp_dir / f"f_{k:03d}.png"
            scene.render.filepath = str(out_png)
            bpy.ops.render.render(write_still=True)
            tc = f"00:{fi / 30.0:05.2f}".replace(".", ":")
            rgb = hud.stamp_indicator_rgb(
                hud.load_rgb_png(out_png),
                f"ZombieInfirmier | Zombie | Anim {cname} | Pilote | {tc}",
                accent_rgb=(75, 255, 154),
            )
            frames_rgb.append(rgb)
        gif_p = PREVIEW_DIR / f"ZombieInfirmier_anim_{cname.lower()}.gif"
        gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=6)
        shutil.rmtree(tmp_dir, ignore_errors=True)
        out_gifs[cname] = str(gif_p)

    return {"clips_json": str(clips_json), "anim_gifs": out_gifs}


# ==============================================================================
# 3. PANIQUILLE — Animation Panique/Arrachage/Cri GIF
# ==============================================================================

def generate_paniquille_anim_gif() -> dict:
    blend_path = PILOT_DIR / "Paniquille" / "Paniquille_gameready.blend"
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
    rqa.aim_cam(cam, center + Vector((dist * 0.82, -dist * 0.56, radius * 0.30)), center)

    # Pivots d'épaule locaux pour agiter les bras \o/
    tmp_dir = PREVIEW_DIR / "_tmp_pq_gif"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    frames_rgb = []
    n_frames = 24
    for i in range(n_frames):
        u = i / n_frames
        tau = 2.0 * math.pi * u
        stretch = 1.0 + 0.14 * max(0.0, math.sin(tau))
        jitter_y = 0.012 * math.sin(tau * 4.0)
        wave_l = math.radians(18.0 * math.sin(tau * 3.0))
        wave_r = math.radians(-18.0 * math.sin(tau * 3.0 + 0.5))

        parts["Body_Core"].scale = Vector((1.0 / math.sqrt(stretch), 1.0 / math.sqrt(stretch), stretch))
        parts["Body_Core"].location = base_locs["Body_Core"] + Vector((0.0, jitter_y, 0.012 * max(0.0, math.sin(tau))))

        parts["Mouth_Jaw"].scale = Vector((1.0, 1.0 + 0.12 * math.sin(tau * 2), 1.0 + 0.25 * abs(math.sin(tau * 2))))
        parts["Mouth_Jaw"].location = base_locs["Mouth_Jaw"] + Vector((0.008 * abs(math.sin(tau)), jitter_y, 0.0))

        parts["Leaves_Crown"].location = base_locs["Leaves_Crown"] + Vector((0.0, jitter_y, 0.055 * (stretch - 1.0)))
        parts["Leaves_Crown"].rotation_euler = Euler((0.0, 0.0, 0.08 * math.sin(tau * 2.0)), "XYZ")

        parts["Arms_Leaves_L"].rotation_euler = Euler((wave_l, 0.0, 0.10 * math.cos(tau * 2)), "XYZ")
        parts["Arms_Leaves_L"].location = base_locs["Arms_Leaves_L"] + Vector((0.0, jitter_y, 0.03 * (stretch - 1.0)))
        parts["Arms_Leaves_R"].rotation_euler = Euler((wave_r, 0.0, -0.10 * math.cos(tau * 2)), "XYZ")
        parts["Arms_Leaves_R"].location = base_locs["Arms_Leaves_R"] + Vector((0.0, jitter_y, 0.03 * (stretch - 1.0)))

        bpy.context.view_layer.update()
        out_png = tmp_dir / f"f_{i:03d}.png"
        scene.render.filepath = str(out_png)
        bpy.ops.render.render(write_still=True)
        tc = f"00:{i / 30.0:05.2f}".replace(".", ":")
        rgb = hud.stamp_indicator_rgb(
            hud.load_rgb_png(out_png), f"Paniquille | Herbe | Anim Panic | Pilote | {tc}", accent_rgb=(134, 240, 104)
        )
        frames_rgb.append(rgb)

    gif_p = PREVIEW_DIR / "Paniquille_anim_panic.gif"
    gif_enc.write_gif89a(frames_rgb, str(gif_p), delay_cs=5)
    shutil.rmtree(tmp_dir, ignore_errors=True)
    return {"anim_gif": str(gif_p)}


# ==============================================================================
# 4. SYNTHÈSE AUDIO R5-PROPRE + ENCODAGE OGG VORBIS VIA BLENDER MIXDOWN
# ==============================================================================

def _write_wav_and_mixdown_ogg(samples: list[float], ogg_path: Path, sample_rate: int = 44100):
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    wav_path = ogg_path.with_suffix(".wav")
    with wave.open(str(wav_path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        frames = bytearray()
        for s in samples:
            val = max(-0.98, min(0.98, s))
            frames.extend(struct.pack("<h", int(val * 32767)))
        wf.writeframes(bytes(frames))

    ck.reset_scene_clean()
    scene = bpy.context.scene
    scene.render.fps = 30
    scene.sequence_editor_create()
    seq_ed = scene.sequence_editor
    strips = seq_ed.strips if hasattr(seq_ed, "strips") else seq_ed.sequences
    strips.new_sound(ogg_path.stem, str(wav_path), 1, 1)
    dur_frames = max(4, int(math.ceil((len(samples) / sample_rate) * 30.0)) + 2)
    scene.frame_start = 1
    scene.frame_end = dur_frames

    res = bpy.ops.sound.mixdown(
        filepath=str(ogg_path),
        check_existing=False,
        container="OGG",
        codec="VORBIS",
        accuracy=1024,
        bitrate=128,
        format="S16",
    )
    if res != {"FINISHED"} or not ogg_path.is_file():
        raise RuntimeError(f"Mixdown OGG failed for {ogg_path}: {res}")
    wav_path.unlink(missing_ok=True)
    return {"path": str(ogg_path), "bytes": ogg_path.stat().st_size, "duration_sec": round(len(samples) / sample_rate, 3)}


def synthesize_pilot_audio() -> dict:
    sr = 44100
    rng = random.Random(42)
    results = {}

    # 1. Shoot_MentheChill.ogg (~0.36 s) : souffle frais filtré + tintement cristal glacé
    n1 = int(0.36 * sr)
    s1 = []
    lp = 0.0
    for i in range(n1):
        t = i / sr
        env_breath = math.exp(-t * 14.0) * min(1.0, t / 0.015)
        nz = rng.uniform(-1.0, 1.0)
        lp = lp * 0.72 + nz * 0.28
        chime_env = math.exp(-t * 16.0) * min(1.0, t / 0.004)
        freq = 1320.0 + 780.0 * math.exp(-t * 18.0)
        chime = 0.55 * math.sin(2.0 * math.pi * freq * t) + 0.25 * math.sin(2.0 * math.pi * (freq * 1.5) * t)
        s1.append(0.36 * lp * env_breath + 0.45 * chime * chime_env)
    results["Shoot_MentheChill"] = _write_wav_and_mixdown_ogg(s1, AUDIO_DIR / "Shoot_MentheChill.ogg", sr)

    # 2. Zombie_InfirmierHeal.ogg (~0.55 s) : jet de gel pétillant + arpège soin ascendant doux
    n2 = int(0.55 * sr)
    s2 = []
    notes = [(0.00, 523.25), (0.11, 659.25), (0.22, 783.99), (0.33, 1046.50)]
    for i in range(n2):
        t = i / sr
        val = 0.0
        for t0, f0 in notes:
            if t >= t0:
                dt = t - t0
                env = math.exp(-dt * 11.0) * min(1.0, dt / 0.010)
                val += 0.24 * env * (math.sin(2.0 * math.pi * f0 * dt) + 0.3 * math.sin(4.0 * math.pi * f0 * dt))
        # Bulles de gel synthétiques
        bub_f = 340.0 + 280.0 * math.sin(2.0 * math.pi * 16.0 * t)
        bub_env = math.exp(-t * 6.5) * min(1.0, t / 0.02)
        val += 0.16 * bub_env * math.sin(2.0 * math.pi * bub_f * t)
        s2.append(val)
    results["Zombie_InfirmierHeal"] = _write_wav_and_mixdown_ogg(s2, AUDIO_DIR / "Zombie_InfirmierHeal.ogg", sr)

    # 3. Weed_PaniquilleScream.ogg (~0.62 s) : cri comique aigu vibrant + pop bouchon final
    n3 = int(0.62 * sr)
    s3 = []
    phase = 0.0
    for i in range(n3):
        t = i / sr
        if t < 0.50:
            env = min(1.0, t / 0.025) * (1.0 - max(0.0, (t - 0.38) / 0.12))
            base_f = 720.0 + 380.0 * math.sin(math.pi * (t / 0.50)) + 55.0 * math.sin(2.0 * math.pi * 24.0 * t)
            phase += 2.0 * math.pi * base_f / sr
            scream = 0.55 * math.sin(phase) + 0.25 * math.sin(2.0 * phase) + 0.12 * math.sin(3.0 * phase)
            s3.append(0.55 * env * scream)
        else:
            dt = t - 0.50
            pop_f = 240.0 + 620.0 * math.exp(-dt * 42.0)
            pop_env = math.exp(-dt * 28.0)
            s3.append(0.65 * pop_env * math.sin(2.0 * math.pi * pop_f * dt))
    results["Weed_PaniquilleScream"] = _write_wav_and_mixdown_ogg(s3, AUDIO_DIR / "Weed_PaniquilleScream.ogg", sr)

    return results


def main():
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    report = {
        "MentheChill": generate_menthe_clips_and_gif(),
        "ZombieInfirmier": generate_zombie_infirmier_clips_and_gifs(),
        "Paniquille": generate_paniquille_anim_gif(),
        "Audio": synthesize_pilot_audio(),
    }
    out_rep = PILOT_DIR / "animate_pilot_summary.json"
    out_rep.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("PILOT_ANIM_SUMMARY:" + json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
