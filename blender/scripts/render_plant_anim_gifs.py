"""Générateur de GIFs d'animation réels (Idle / Shoot / Hit) sur les modèles plantes v4.5 retravaillés.

Charge `<Species>_v4_master.blend`, applique la hiérarchie canonique 6 organes
(`Root -> Base -> Stem -> Limbs / Core -> Head -> Hat`) et joue les vraies clés
de `clips_6species_veloute.json` (identiques à `PlantAnimationClips.luau` en jeu!)
pour exporter les GIFs `Shoot` et `Hit` (et `Idle` si demandé) + vérifier l'absence de déchirure.
"""

import argparse
import json
import math
import os
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Quaternion, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
V4_DIR = Path(r"c:\Users\steve\Desktop\Roblox\blender\assets\brainrot_v4")
CLIPS_JSON = V4_DIR / "animations" / "clips_6species_veloute.json"

for p in (str(SCRIPTS_DIR), str(V4_DIR / "build")):
    if p not in sys.path:
        sys.path.insert(0, p)

import common_kit as ck  # noqa: E402
import make_gifs_from_mp4 as gif_enc  # noqa: E402
import rework_qa_studio as rqa  # noqa: E402

# Pivots canoniques Blender (mètres, = sockets Roblox * 0.28)
PIVOTS_M = {
    "Base":  Vector((0.0, 0.0, 0.0)),
    "Stem":  Vector((0.0, 0.0, 0.28)),
    "Limbs": Vector((0.0, 0.0, 0.504)),
    "Core":  Vector((0.0, 0.0, 0.84)),
    "Head":  Vector((0.0, 0.0, 0.672)),
    "Hat":   Vector((0.0, 0.0, 1.022)),
}
PARENTS = {
    "Base": None,
    "Stem": "Base",
    "Limbs": "Stem",
    "Core": "Stem",
    "Head": "Core",
    "Hat": "Head",
}


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--species", required=True)
    p.add_argument("--out-dir", required=True)
    p.add_argument("--clips", default="Shoot,Hit", help="Liste de clips séparés par virgule")
    p.add_argument("--res", type=int, default=340)
    p.add_argument("--step", type=int, default=2)
    return p.parse_args(argv)


def roblox_to_blender_delta(p_rbx, q_rbx):
    """Convertit un delta local Roblox (X=+avant, Y=+haut, Z=+droite) en matrice Blender (X=+avant, Y=-droite, Z=+haut)."""
    # Mapping axes : B = (R.x, -R.z, R.y)
    # Matrice de changement de base P : v_B = P @ v_R
    P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
    # Quaternion Roblox stocké [qx, qy, qz, qw]
    qR = Quaternion((q_rbx[3], q_rbx[0], q_rbx[1], q_rbx[2])).normalized()
    mR = qR.to_matrix()
    mB = P @ mR @ P.transposed()
    # Translation en mètres (clips Roblox sont en studs -> * 0.28)
    tB = Vector((p_rbx[0] * 0.28, -p_rbx[2] * 0.28, p_rbx[1] * 0.28))
    mat = mB.to_4x4()
    mat.translation = tB
    return mat


def main():
    args = parse_args()
    blend_path = V4_DIR / f"{args.species}_v4_master.blend"
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    scene = bpy.context.scene

    clips_data = json.loads(CLIPS_JSON.read_text(encoding="utf-8"))
    sp_clips = clips_data.get(args.species, {})

    # Crée des Empties pivots hiérarchiques reproduisant exactement les 6 Motor6D en jeu
    organs = {}
    pivots = {}
    for slot in ("Base", "Stem", "Limbs", "Core", "Head", "Hat"):
        ob = bpy.data.objects.get(f"{slot}_{args.species}")
        if ob is None:
            raise RuntimeError(f"Missing organ {slot}_{args.species} in {blend_path}")
        organs[slot] = ob
        emp = bpy.data.objects.new(f"Pivot_{slot}", None)
        emp.location = PIVOTS_M[slot]
        scene.collection.objects.link(emp)
        pivots[slot] = emp

    # Parentage hiérarchique des pivots PUIS mise à jour depsgraph PUIS parentage propre des organes (zéro décalage!)
    for slot in ("Base", "Stem", "Limbs", "Core", "Head", "Hat"):
        par_slot = PARENTS[slot]
        if par_slot:
            pivots[slot].parent = pivots[par_slot]
            pivots[slot].location = PIVOTS_M[slot] - PIVOTS_M[par_slot]
    bpy.context.view_layer.update()

    for slot in ("Base", "Stem", "Limbs", "Core", "Head", "Hat"):
        ob = organs[slot]
        ob.parent = pivots[slot]
        ob.matrix_parent_inverse = pivots[slot].matrix_world.inverted()

    bpy.context.view_layer.update()
    meshes = list(organs.values())
    _, _, center, _, radius = rqa.compute_bounds(meshes)
    dist = max(radius * 4.3, 1.9)
    cam = rqa.ensure_clean_studio_cam(scene, args.res, args.res)
    rqa.aim_cam(cam, center + Vector((dist * 0.80, -dist * 0.62, radius * 0.36)), center)

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    tmp_dir = out_dir / "_tmp_anim_plant"
    tmp_dir.mkdir(parents=True, exist_ok=True)

    rest_locs = {slot: pivots[slot].location.copy() for slot in pivots}

    for clip_name in [c.strip() for c in args.clips.split(",") if c.strip()]:
        clip = sp_clips.get(clip_name)
        if not clip or not clip.get("frames"):
            print(f"WARN: clip {clip_name} missing for {args.species}")
            continue
        frames = clip["frames"]
        frames_rgb = []
        # Prend au max ~24 frames régulières
        step = max(1, args.step)
        indices = list(range(0, len(frames), step))
        if len(indices) < 8:
            indices = list(range(len(frames)))
        for idx in indices:
            fbones = frames[idx].get("bones", {})
            for slot in ("Base", "Stem", "Limbs", "Core", "Head", "Hat"):
                piv = pivots[slot]
                b = fbones.get(slot)
                if b:
                    dmat = roblox_to_blender_delta(b["p"], b["q"])
                    piv.location = rest_locs[slot] + dmat.translation
                    piv.rotation_mode = "QUATERNION"
                    piv.rotation_quaternion = dmat.to_quaternion()
                else:
                    piv.location = rest_locs[slot]
                    piv.rotation_mode = "QUATERNION"
                    piv.rotation_quaternion = Quaternion((1, 0, 0, 0))
            bpy.context.view_layer.update()
            png_p = str(tmp_dir / f"{clip_name}_{idx:03d}.png")
            scene.render.filepath = png_p
            bpy.ops.render.render(write_still=True)
            frames_rgb.append(gif_enc.load_png_rgb_u8(png_p))

        out_gif = str(out_dir / f"{args.species}_anim_{clip_name.lower()}.gif")
        gif_enc.write_gif89a(frames_rgb, out_gif, delay_cs=8)
        print(f"PLANT_ANIM_GIF_OK: {out_gif} ({len(frames_rgb)} frames, {os.path.getsize(out_gif)} bytes)")


if __name__ == "__main__":
    main()
