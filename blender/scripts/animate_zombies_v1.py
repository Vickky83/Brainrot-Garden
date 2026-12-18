"""Usine d'animations squelettiques Blender 5.3 -> Roblox Studio pour tous les Zombies (17 os).

Convention Model-Space 100 % isomorphe entre Blender (+X avant, +Z haut, -Y droite)
et Roblox (-X avant, +Y haut, -Z droite) :
  - pitch (rad) autour de +Droite :
      * membres vers le bas (Bras/Jambes) : +pitch = balance vers l'AVANT, -pitch = vers l'ARRIÈRE
      * buste/tête vers le haut (Pelvis..Hat) : -pitch = penche en AVANT, +pitch = penche en ARRIÈRE
  - yaw (rad) autour de +Haut : +yaw = tourne vers la GAUCHE
  - roll (rad) autour de +Avant : +roll = penche le haut vers la DROITE
  - pos (mètres dans Blender, studs via 1/0.28 dans Roblox) : (fwd, up, right) sur Pelvis uniquement.

Usage :
  1. Exporter src/shared/ZombieAnimationClips.luau :
     blender.exe -b -P animate_zombies_v1.py -- --export-luau
  2. Rendre les GIFs de vérification sur un .blend zombie :
     blender.exe -b -P animate_zombies_v1.py -- --blend ZombieBasique_master.blend --species ZombieBasique --clips Walk,Bite,Hit,Death --out-dir ...
"""

import argparse
import math
import shutil
import struct
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

V4_BUILD_DIR = Path(r"c:\Users\steve\Desktop\Roblox\blender\assets\brainrot_v4\build")
SCRIPTS_DIR = Path(r"c:\Users\steve\Desktop\Roblox\blender\scripts")
for p in (str(V4_BUILD_DIR), str(SCRIPTS_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import common_kit as ck  # noqa: E402
import rework_qa_studio as rqa  # noqa: E402

LUAU_OUT = Path(r"c:\Users\steve\Desktop\Roblox\src\shared\ZombieAnimationClips.luau")

DEFORM_BONES = (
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

D = math.radians


def _smoothstep(a: float, b: float, x: float) -> float:
    if abs(b - a) < 1e-6:
        return 1.0 if x >= b else 0.0
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


def _lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def _piecewise(t: float, keys: list[tuple[float, float]]) -> float:
    """Interpolation douce par smoothstep entre keyframes (t in [0, 1])."""
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(len(keys) - 1):
        t0, v0 = keys[i]
        t1, v1 = keys[i + 1]
        if t <= t1:
            return _lerp(v0, v1, _smoothstep(t0, t1, t))
    return keys[-1][1]


def eval_clip_pose(clip_name: str, u: float) -> dict[str, tuple[float, float, float, float, float, float]]:
    """Retourne pour chaque os (pitch, yaw, roll, fwd_m, up_m, right_m) en Model-Space pour u in [0, 1]."""
    tau = 2.0 * math.pi * u
    s1 = math.sin(tau)
    c1 = math.cos(tau)
    s2 = math.sin(2.0 * tau)
    c2 = math.cos(2.0 * tau)

    pose: dict[str, tuple[float, float, float, float, float, float]] = {}

    if clip_name == "Idle":
        pose["Pelvis"] = (D(-3.0 + 1.5 * s1), D(2.0 * s1), D(2.5 * c1), 0.0, 0.010 * s2, 0.008 * c1)
        pose["Spine"] = (D(-5.0 + 2.0 * s1), D(2.5 * s1), D(2.0 * c1), 0.0, 0.0, 0.0)
        pose["Chest"] = (D(-4.0 - 2.0 * c1), D(-3.0 * s1), D(1.5 * s1), 0.0, 0.0, 0.0)
        pose["Neck"] = (D(4.0 + 2.0 * s1), 0.0, D(-2.0 * c1), 0.0, 0.0, 0.0)
        pose["Head"] = (D(4.0 + 3.5 * c1), D(5.0 * s1), D(4.5 * c1), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(2.0 * s1), 0.0, D(3.0 * s1), 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(24.0 + 7.0 * s1), D(-4.0), D(8.0 + 3.0 * c1), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(22.0 + 5.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(18.0 - 7.0 * s1), D(4.0), D(-8.0 - 3.0 * c1), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(20.0 - 5.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.L"] = (D(4.0 + 2.0 * c1), 0.0, D(2.0), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(-8.0 - 2.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(4.0), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(-3.0 - 2.0 * c1), 0.0, D(-2.0), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(-6.0 + 2.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(3.0), 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "Walk":
        # Démarche shambling PvZ / Vinyl Chaos Pop : bras tendus, hanches roulantes, pas bien nets
        bob = 0.024 * abs(s1) - 0.012
        pose["Pelvis"] = (D(-6.0 - 2.5 * c2), D(8.0 * s1), D(6.0 * c1), 0.0, bob, 0.016 * c1)
        pose["Spine"] = (D(-7.0 - 2.0 * c2), D(-5.0 * s1), D(-3.5 * c1), 0.0, 0.0, 0.0)
        pose["Chest"] = (D(-6.0 + 2.0 * s2), D(-9.0 * s1), D(-3.0 * c1), 0.0, 0.0, 0.0)
        pose["Neck"] = (D(6.0 + 3.0 * c2), D(4.0 * s1), D(3.0 * c1), 0.0, 0.0, 0.0)
        pose["Head"] = (D(7.0 + 4.0 * s2), D(6.0 * c1), D(7.5 * s1), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(4.5 * c2), 0.0, D(6.0 * c1), 0.0, 0.0, 0.0)
        # Bras tendus vers l'avant (classic zombie reach) avec léger balancier déphasé
        pose["UpperArm.L"] = (D(62.0 - 14.0 * s1), D(-6.0), D(8.0 + 4.0 * c1), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(22.0 + 8.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(56.0 + 14.0 * s1), D(6.0), D(-8.0 - 4.0 * c1), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(18.0 - 8.0 * c1), 0.0, 0.0, 0.0, 0.0, 0.0)
        # Jambes : foulée propre, genou plié uniquement vers l'arrière (-pitch)
        th_l = 32.0 * s1 + 4.0
        sh_l = -max(0.0, 38.0 * math.sin(tau - 0.85)) - 6.0
        ft_l = -14.0 * c1 + 4.0
        th_r = -32.0 * s1 + 4.0
        sh_r = -max(0.0, 38.0 * math.sin(tau + math.pi - 0.85)) - 6.0
        ft_r = 14.0 * c1 + 4.0
        pose["Thigh.L"] = (D(th_l), 0.0, D(2.5), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(sh_l), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(ft_l), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(th_r), 0.0, D(-2.5), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(sh_r), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(ft_r), 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "Run":
        # Sprint agressif pour ZombieSprinter / ZombieMini / ZombieTresor
        bob = 0.042 * abs(s1) - 0.018
        pose["Pelvis"] = (D(-14.0 - 4.0 * c2), D(12.0 * s1), D(5.0 * c1), 0.0, bob, 0.012 * c1)
        pose["Spine"] = (D(-10.0 - 3.0 * c2), D(-8.0 * s1), D(-4.0 * c1), 0.0, 0.0, 0.0)
        pose["Chest"] = (D(-8.0 + 3.0 * s2), D(-14.0 * s1), D(-3.0 * c1), 0.0, 0.0, 0.0)
        pose["Neck"] = (D(12.0 + 4.0 * c2), D(6.0 * s1), 0.0, 0.0, 0.0, 0.0)
        pose["Head"] = (D(12.0 + 5.0 * s2), D(7.0 * c1), D(6.0 * s1), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(7.0 * c2), 0.0, D(6.0 * c1), 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(-46.0 * s1 + 12.0), D(-8.0), D(10.0), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(68.0 - 16.0 * s1), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(46.0 * s1 + 12.0), D(8.0), D(-10.0), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(68.0 + 16.0 * s1), 0.0, 0.0, 0.0, 0.0, 0.0)
        th_l = 48.0 * s1 + 8.0
        sh_l = -max(0.0, 62.0 * math.sin(tau - 0.75)) - 10.0
        ft_l = -18.0 * c1
        th_r = -48.0 * s1 + 8.0
        sh_r = -max(0.0, 62.0 * math.sin(tau + math.pi - 0.75)) - 10.0
        ft_r = 18.0 * c1
        pose["Thigh.L"] = (D(th_l), 0.0, D(3.0), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(sh_l), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(ft_l), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(th_r), 0.0, D(-3.0), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(sh_r), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(ft_r), 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "Bite":
        # Anticipation arrière -> coup de mâchoire + griffes en avant -> retour
        lunge = _piecewise(u, [(0.0, 0.0), (0.28, -1.0), (0.55, 1.0), (0.75, 0.6), (1.0, 0.0)])
        arms_grab = _piecewise(u, [(0.0, 0.4), (0.25, 0.1), (0.55, 1.0), (1.0, 0.4)])
        pose["Pelvis"] = (D(-6.0 - 8.0 * lunge), 0.0, 0.0, 0.06 * lunge, -0.025 * abs(lunge), 0.0)
        pose["Spine"] = (D(-6.0 - 12.0 * lunge), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Chest"] = (D(-6.0 - 14.0 * lunge), D(6.0 * lunge), 0.0, 0.0, 0.0, 0.0)
        pose["Neck"] = (D(-6.0 * lunge), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Head"] = (D(-16.0 * lunge), D(-4.0 * lunge), D(8.0 * lunge), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(-10.0 * lunge), 0.0, D(6.0 * lunge), 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(35.0 + 62.0 * arms_grab), D(-14.0 * arms_grab), D(14.0 - 16.0 * arms_grab), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(18.0 + 30.0 * arms_grab), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(35.0 + 62.0 * arms_grab), D(14.0 * arms_grab), D(-14.0 + 16.0 * arms_grab), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(18.0 + 30.0 * arms_grab), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.L"] = (D(14.0 + 10.0 * lunge), 0.0, D(3.0), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(-18.0 - 8.0 * abs(lunge)), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(6.0), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(-10.0 - 8.0 * lunge), 0.0, D(-3.0), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(-12.0), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(8.0), 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "Hit":
        # Recul sec vers l'arrière sur impact de projectile
        recoil = _piecewise(u, [(0.0, 0.0), (0.25, 1.0), (0.65, 0.25), (1.0, 0.0)])
        pose["Pelvis"] = (D(8.0 * recoil), D(-8.0 * recoil), D(4.0 * recoil), -0.05 * recoil, -0.015 * recoil, 0.0)
        pose["Spine"] = (D(14.0 * recoil), D(-6.0 * recoil), 0.0, 0.0, 0.0, 0.0)
        pose["Chest"] = (D(16.0 * recoil), D(10.0 * recoil), D(-6.0 * recoil), 0.0, 0.0, 0.0)
        pose["Neck"] = (D(12.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Head"] = (D(22.0 * recoil), D(14.0 * recoil), D(-12.0 * recoil), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(18.0 * recoil), 0.0, D(-15.0 * recoil), 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(45.0 + 32.0 * recoil), 0.0, D(10.0 + 28.0 * recoil), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(20.0 + 20.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(45.0 + 24.0 * recoil), 0.0, D(-10.0 - 28.0 * recoil), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(20.0 + 18.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.L"] = (D(8.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(-12.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(-6.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(-10.0 * recoil), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "Death":
        # Chute cartoon théâtrale sur le dos + rebond final
        fall = _piecewise(u, [(0.0, 0.0), (0.22, 0.18), (0.72, 1.0), (0.86, 0.94), (1.0, 1.0)])
        kick = _piecewise(u, [(0.0, 0.0), (0.55, 1.0), (0.85, 0.35), (1.0, 0.15)])
        pose["Pelvis"] = (D(82.0 * fall), D(12.0 * fall), D(8.0 * fall), -0.22 * fall, -0.34 * fall, 0.0)
        pose["Spine"] = (D(10.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Chest"] = (D(8.0 * fall), D(-10.0 * fall), 0.0, 0.0, 0.0, 0.0)
        pose["Neck"] = (D(12.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Head"] = (D(18.0 * fall), D(18.0 * fall), D(22.0 * fall), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(32.0 * fall), 0.0, D(28.0 * fall), 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(35.0 * fall), 0.0, D(68.0 * fall), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(25.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(28.0 * fall), 0.0, D(-64.0 * fall), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(20.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.L"] = (D(28.0 * kick), 0.0, D(14.0 * fall), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(-32.0 * kick), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(-15.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(16.0 * kick), 0.0, D(-14.0 * fall), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(-20.0 * kick), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(-15.0 * fall), 0.0, 0.0, 0.0, 0.0, 0.0)

    elif clip_name == "BossStomp":
        # Levée massive des bras + écrasement sismique au sol (onde de choc Boss!)
        wind = _piecewise(u, [(0.0, 0.0), (0.38, 1.0), (0.58, -0.75), (0.78, -0.55), (1.0, 0.0)])
        slam = _piecewise(u, [(0.0, 0.0), (0.38, 0.0), (0.56, 1.0), (0.78, 0.65), (1.0, 0.0)])
        pose["Pelvis"] = (D(14.0 * wind - 12.0 * slam), 0.0, 0.0, 0.05 * slam, 0.07 * max(0.0, wind) - 0.11 * slam, 0.0)
        pose["Spine"] = (D(12.0 * wind - 16.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Chest"] = (D(14.0 * wind - 18.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Neck"] = (D(10.0 * wind), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Head"] = (D(16.0 * wind - 8.0 * slam), 0.0, D(5.0 * slam), 0.0, 0.0, 0.0)
        pose["Hat"] = (D(12.0 * wind - 10.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.L"] = (D(35.0 + 108.0 * max(0.0, wind) + 25.0 * slam), D(-12.0 * slam), D(24.0 * max(0.0, wind) - 10.0 * slam), 0.0, 0.0, 0.0)
        pose["LowerArm.L"] = (D(26.0 + 28.0 * max(0.0, wind) + 18.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["UpperArm.R"] = (D(35.0 + 108.0 * max(0.0, wind) + 25.0 * slam), D(12.0 * slam), D(-24.0 * max(0.0, wind) + 10.0 * slam), 0.0, 0.0, 0.0)
        pose["LowerArm.R"] = (D(26.0 + 28.0 * max(0.0, wind) + 18.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.L"] = (D(34.0 * max(0.0, wind) + 28.0 * slam), 0.0, D(8.0), 0.0, 0.0, 0.0)
        pose["Shin.L"] = (D(-46.0 * max(0.0, wind) - 36.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.L"] = (D(12.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Thigh.R"] = (D(10.0 * slam), 0.0, D(-8.0), 0.0, 0.0, 0.0)
        pose["Shin.R"] = (D(-22.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)
        pose["Foot.R"] = (D(10.0 * slam), 0.0, 0.0, 0.0, 0.0, 0.0)

    return pose


CLIP_SPECS = {
    "Idle":      {"frames": 32, "fps": 30, "loop": True,  "hold": False},
    "Walk":      {"frames": 32, "fps": 30, "loop": True,  "hold": False},
    "Run":       {"frames": 20, "fps": 30, "loop": True,  "hold": False},
    "Bite":      {"frames": 22, "fps": 30, "loop": False, "hold": False},
    "Hit":       {"frames": 14, "fps": 30, "loop": False, "hold": False},
    "Death":     {"frames": 24, "fps": 30, "loop": False, "hold": True},
    "BossStomp": {"frames": 30, "fps": 30, "loop": False, "hold": False},
}


def apply_pose_to_armature(arm_obj, clip_name: str, u: float):
    """Applique la pose Model-Space sur les PoseBones de l'armature Blender (0 déchirure)."""
    pose_dict = eval_clip_pose(clip_name, u)
    ax_u = Vector((0.0, 0.0, 1.0))
    ax_r = Vector((0.0, -1.0, 0.0))
    ax_f = Vector((1.0, 0.0, 0.0))

    for pb in arm_obj.pose.bones:
        vals = pose_dict.get(pb.name)
        if not vals:
            pb.matrix_basis = Matrix.Identity(4)
            continue
        pitch, yaw, roll, fwd, up, right = vals
        # Rest orientation in Armature space
        q = pb.bone.matrix_local.to_3x3()
        qt = q.transposed()
        r_model = Matrix.Rotation(yaw, 3, ax_u) @ Matrix.Rotation(pitch, 3, ax_r) @ Matrix.Rotation(roll, 3, ax_f)
        r_local = qt @ r_model @ q
        t_model = Vector((fwd, -right, up))
        t_local = qt @ t_model
        pb.matrix_basis = Matrix.Translation(t_local) @ r_local.to_4x4()


def export_luau_clips(out_path: Path):
    """Génère src/shared/ZombieAnimationClips.luau (compact, --!strict, commenté en français)."""
    lines = [
        "--!strict",
        "--[[",
        "\t================================================================================",
        "\tZombieAnimationClips.luau — Clips Squelettiques Blender 5.3 (17 os Armature)",
        "\t================================================================================",
        "\tGénéré automatiquement par blender/scripts/animate_zombies_v1.py.",
        "\tChaque keyframe stocke les angles Model-Space (pitch, yaw, roll en radians)",
        "\tet la translation Pelvis (fwd, up, right en studs) pour un Slerp 60 FPS exact",
        "\tsur Bone.Transform dans src/client/modules/ZombieAnimationController.luau.",
        "\t================================================================================",
        "]]",
        "",
        "export type BoneSample = { number } -- { pitch, yaw, roll, fwd?, up?, right? }",
        "export type ClipDef = {",
        "\tduration: number,",
        "\tloop: boolean,",
        "\thold: boolean,",
        "\tsamples: number,",
        "\ttracks: { [string]: { BoneSample } },",
        "}",
        "",
        "local ZombieAnimationClips = {}",
        "",
        "ZombieAnimationClips.BONE_NAMES = {",
        '\t"Pelvis", "Spine", "Chest", "Neck", "Head", "Hat",',
        '\t"UpperArm.L", "LowerArm.L", "UpperArm.R", "LowerArm.R",',
        '\t"Thigh.L", "Shin.L", "Foot.L", "Thigh.R", "Shin.R", "Foot.R",',
        "}",
        "",
        "-- stylua: ignore start",
        "local CLIPS: { [string]: ClipDef } = {",
    ]

    scale_to_studs = 1.0 / 0.28
    for cname, spec in CLIP_SPECS.items():
        n_frames = spec["frames"]
        step = 2
        sample_indices = list(range(0, n_frames, step))
        if not spec["loop"] and sample_indices[-1] != n_frames - 1:
            sample_indices.append(n_frames - 1)
        n_samples = len(sample_indices)
        dur = round(n_frames / spec["fps"], 4)

        lines.append(f"\t{cname} = {{")
        lines.append(f"\t\tduration = {dur},")
        lines.append(f"\t\tloop = {'true' if spec['loop'] else 'false'},")
        lines.append(f"\t\thold = {'true' if spec['hold'] else 'false'},")
        lines.append(f"\t\tsamples = {n_samples},")
        lines.append("\t\ttracks = {")

        for bname in DEFORM_BONES:
            row_strs = []
            for fi in sample_indices:
                u = (fi / n_frames) if spec["loop"] else (fi / max(1, n_frames - 1))
                vals = eval_clip_pose(cname, u).get(bname, (0.0, 0.0, 0.0, 0.0, 0.0, 0.0))
                p, y, r, fx, uz, ry = vals
                if bname == "Pelvis" and (abs(fx) > 1e-4 or abs(uz) > 1e-4 or abs(ry) > 1e-4):
                    row_strs.append(
                        f"{{{p:.3f},{y:.3f},{r:.3f},{fx * scale_to_studs:.3f},{uz * scale_to_studs:.3f},{ry * scale_to_studs:.3f}}}"
                    )
                else:
                    row_strs.append(f"{{{p:.3f},{y:.3f},{r:.3f}}}")
            lines.append(f'\t\t\t["{bname}"] = {{ {", ".join(row_strs)} }},')

        lines.append("\t\t},")
        lines.append("\t},")

    lines.append("}")
    lines.append("-- stylua: ignore end")
    lines.append("")
    lines.append("ZombieAnimationClips.CLIPS = CLIPS")
    lines.append("")
    lines.append("return ZombieAnimationClips")
    lines.append("")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines), encoding="utf-8")
    print(f"ZOMBIE_CLIPS_LUAU_OK: {out_path} ({len(CLIP_SPECS)} clips)")


def render_zombie_anim_gifs(blend_path: Path, species: str, clips: list[str], out_dir: Path, res: int = 440):
    """Rend les GIFs d'animation squelettique Blender pour valider les poids & articulations."""
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    scene = bpy.context.scene
    ck.setup_eevee_standard(scene, rx=res, ry=res)
    ck.setup_world_sky(scene, strength=0.50)

    arm_obj = next((o for o in scene.objects if o.type == "ARMATURE"), None)
    if arm_obj is None:
        raise RuntimeError(f"No Armature found in {blend_path}")

    meshes = rqa.get_subject_meshes(("Studio", "Key", "Fill", "Rim", "Cam"))
    _mins, _maxs, center, _size, radius = rqa.compute_bounds(meshes)

    cam = rqa.ensure_clean_studio_cam(scene, res, res)
    dist = max(2.2, radius * 4.1)
    # 3/4 avant-droit pour bien voir visage, bras et jambes en mouvement
    cam_loc = center + Vector((dist * 0.78, -dist * 0.62, radius * 0.30))
    rqa.aim_cam(cam, cam_loc, center)

    out_dir.mkdir(parents=True, exist_ok=True)
    tmp_dir = out_dir / "_tmp_zanim"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    for cname in clips:
        spec = CLIP_SPECS[cname]
        n_frames = spec["frames"]
        step = 2
        frame_indices = list(range(0, n_frames, step))
        if not spec["loop"] and frame_indices[-1] != n_frames - 1:
            frame_indices.append(n_frames - 1)
        if spec["hold"]:
            frame_indices.extend([n_frames - 1] * 4)

        frames_rgb = []
        for idx, fi in enumerate(frame_indices):
            u = (fi / n_frames) if spec["loop"] else (fi / max(1, n_frames - 1))
            apply_pose_to_armature(arm_obj, cname, u)
            bpy.context.view_layer.update()
            out_png = str(tmp_dir / f"{cname}_{idx:03d}.png")
            scene.render.filepath = out_png
            bpy.ops.render.render(write_still=True)
            frames_rgb.append(rqa.gif_enc.load_png_rgb_u8(out_png))

        gif_path = out_dir / f"{species}_anim_{cname.lower()}.gif"
        rqa.gif_enc.write_gif89a(frames_rgb, str(gif_path), delay_cs=7)
        print(f"ZOMBIE_ANIM_GIF_OK: {gif_path} ({len(frames_rgb)} frames, {gif_path.stat().st_size} bytes)")

    shutil.rmtree(tmp_dir, ignore_errors=True)


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    p = argparse.ArgumentParser(description="Brainrot Zombies Skeletal Animator + Luau Exporter")
    p.add_argument("--export-luau", action="store_true")
    p.add_argument("--blend", type=str, default="")
    p.add_argument("--species", type=str, default="ZombieBasique")
    p.add_argument("--clips", type=str, default="Walk,Bite,Hit,Death")
    p.add_argument("--out-dir", type=str, default="")
    p.add_argument("--res", type=int, default=440)
    return p.parse_args(argv)


if __name__ == "__main__":
    args = parse_args()
    if args.export_luau:
        export_luau_clips(LUAU_OUT)
    if args.blend and args.out_dir:
        clip_list = [c.strip() for c in args.clips.split(",") if c.strip()]
        render_zombie_anim_gifs(Path(args.blend), args.species, clip_list, Path(args.out_dir), res=args.res)
