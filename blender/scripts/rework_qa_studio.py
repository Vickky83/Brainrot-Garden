"""Outil QA & GIF universel — Rework 3D Brainrot Garden (Blender 5.3).

Génère automatiquement pour n'importe quel .blend (plante 6 organes, zombie riggé, herbe, décor, prop) :
  1. Planche 4 vues orthogonales/3D : Face (+X), Dos (-X), Côté (+Y), Dessus (+Z) + vue 3/4 héro (`*_4views.png`)
  2. GIF Turntable 360° bouclé (`*_turntable.gif`, 24 frames, 12 FPS)
  3. GIF d'animation (ex. Idle, Shoot/Attack, Hit, Walk, Death) depuis un fichier d'animation ou une pose procédurale
  4. Conversion directe d'une capture MP4 Roblox Studio (lumière réelle du jeu) en GIF haute qualité (`--mode mp4_to_gif`)

Réutilise l'encodeur GIF89a pur Python + NumPy de `make_gifs_from_mp4.py` (zéro dépendance externe).
"""

import argparse
import json
import math
import os
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Euler, Vector

SCRIPTS_DIR = Path(__file__).resolve().parent
V4_BUILD_DIR = Path(r"c:\Users\steve\Desktop\Roblox\blender\assets\brainrot_v4\build")
for p in (str(SCRIPTS_DIR), str(V4_BUILD_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import common_kit as ck  # noqa: E402
import make_gifs_from_mp4 as gif_enc  # noqa: E402


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    p = argparse.ArgumentParser(description="Brainrot Garden 3D Rework QA & GIF Generator")
    p.add_argument("--mode", choices=["4views", "turntable", "anim_gif", "mp4_to_gif"], required=True)
    p.add_argument("--blend", default=None, help="Chemin du .blend à inspecter")
    p.add_argument("--out", required=True, help="Chemin du PNG ou GIF de sortie")
    p.add_argument("--mp4", default=None, help="Chemin du MP4 source (mode mp4_to_gif)")
    p.add_argument("--range", default="1:120", help="Plage frames start:end (mode mp4_to_gif ou anim_gif)")
    p.add_argument("--step", type=int, default=2, help="Pas d'échantillonnage frames")
    p.add_argument("--res", type=int, default=420, help="Résolution par vue / frame GIF")
    p.add_argument("--frames", type=int, default=24, help="Nombre de frames turntable")
    p.add_argument("--delay-cs", type=int, default=8, help="Délai GIF en 1/100 s")
    p.add_argument("--action", default=None, help="Nom de l'Action Blender (mode anim_gif)")
    p.add_argument("--height", type=int, default=0, help="Hauteur optionnelle (mode mp4_to_gif)")
    p.add_argument("--exclude-prefix", default="Studio,Key,Fill,Rim,Cam", help="Préfixes objets décor à exclure de la BBox")
    return p.parse_args(argv)


def get_subject_meshes(exclude_prefixes: tuple[str, ...]):
    meshes = []
    for o in bpy.context.scene.objects:
        if o.type != "MESH":
            continue
        if any(o.name.startswith(pref) for pref in exclude_prefixes):
            continue
        if any("Stage" in c.name or "STUDIO" in c.name or "glTF_not_exported" in c.name for c in o.users_collection):
            continue
        meshes.append(o)
    return meshes


def compute_bounds(meshes):
    mins = Vector((1e9, 1e9, 1e9))
    maxs = Vector((-1e9, -1e9, -1e9))
    deps = bpy.context.evaluated_depsgraph_get()
    for ob in meshes:
        ev = ob.evaluated_get(deps)
        me = ev.to_mesh()
        mw = ob.matrix_world
        for v in me.vertices:
            co = mw @ v.co
            mins.x = min(mins.x, co.x)
            mins.y = min(mins.y, co.y)
            mins.z = min(mins.z, co.z)
            maxs.x = max(maxs.x, co.x)
            maxs.y = max(maxs.y, co.y)
            maxs.z = max(maxs.z, co.z)
        ev.to_mesh_clear()
    center = (mins + maxs) * 0.5
    size = maxs - mins
    radius = max(size.x, size.y, size.z, 0.2) * 0.5
    return mins, maxs, center, size, radius


def ensure_clean_studio_cam(scene, res_x: int, res_y: int, radius: float = 1.0):
    ck.setup_eevee_standard(scene, rx=res_x, ry=res_y)
    ck.setup_world_sky(scene, strength=0.88 if radius > 1.8 else 0.56)
    stage_col = ck.ensure_col("QA_Stage")
    # Supprime anciennes caméras/lumières de stage si doublons
    cam = bpy.data.objects.get("QA_Cam")
    if cam is None:
        cam_data = bpy.data.cameras.new("QA_Cam")
        cam_data.lens = 50.0
        cam_data.clip_end = max(1000.0, radius * 30.0)
        cam = bpy.data.objects.new("QA_Cam", cam_data)
        ck.link_obj(cam, stage_col)
    else:
        cam.data.clip_end = max(1000.0, radius * 30.0)
    scene.camera = cam
    # Vérifie si un éclairage existe déjà
    has_lights = any(o.type == "LIGHT" for o in scene.objects)
    if not has_lights:
        if radius > 1.8:
            # Éclairage SUN extérieur lumineux pour les grands bâtiments & kits de parcelles (> 4 m)
            sun_key = bpy.data.lights.new("QA_SunKey", type="SUN")
            sun_key.energy = 3.4
            sun_key.angle = math.radians(6.0)
            sun_key.color = (1.0, 0.96, 0.90)
            o_key = bpy.data.objects.new("QA_SunKey", sun_key)
            o_key.rotation_euler = Euler((math.radians(48), math.radians(15), math.radians(-38)), "XYZ")
            ck.link_obj(o_key, stage_col)

            sun_fill = bpy.data.lights.new("QA_SunFill", type="SUN")
            sun_fill.energy = 1.4
            sun_fill.angle = math.radians(18.0)
            sun_fill.color = (0.78, 0.88, 1.0)
            o_fill = bpy.data.objects.new("QA_SunFill", sun_fill)
            o_fill.rotation_euler = Euler((math.radians(52), math.radians(-20), math.radians(145)), "XYZ")
            ck.link_obj(o_fill, stage_col)

            # Grand sol mat neutre adapté à la taille de la structure
            bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=max(8.0, radius * 2.4), depth=0.04, location=(0, 0, -0.025))
            fl = bpy.context.active_object
            fl.name = "StudioFloor"
            for c in list(fl.users_collection):
                c.objects.unlink(fl)
            stage_col.objects.link(fl)
            m_fl = bpy.data.materials.new("QA_LargeFloorMat")
            m_fl.use_nodes = True
            bsdf = m_fl.node_tree.nodes.get("Principled BSDF")
            if bsdf:
                bsdf.inputs["Base Color"].default_value = (0.20, 0.25, 0.30, 1.0)
                bsdf.inputs["Roughness"].default_value = 0.85
            fl.data.materials.append(m_fl)
        else:
            ck.add_studio_stage(stage_col, floor_radius=6.0)
        scene.camera = cam
    return cam


def aim_cam(cam, loc: Vector, target: Vector):
    cam.location = loc
    cam.rotation_euler = (target - loc).normalized().to_track_quat("-Z", "Y").to_euler()


def render_4views_sheet(blend_path: str, out_png: str, res: int, exclude_prefixes: tuple[str, ...]):
    bpy.ops.wm.open_mainfile(filepath=blend_path)
    scene = bpy.context.scene
    meshes = get_subject_meshes(exclude_prefixes)
    if not meshes:
        raise RuntimeError(f"No subject meshes found in {blend_path}")
    mins, maxs, center, size, radius = compute_bounds(meshes)
    dist = max(radius * 4.4, 1.8)
    cam = ensure_clean_studio_cam(scene, res, res, radius=radius)

    tmp_dir = Path(out_png).parent / "_tmp_qa_4v"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    # 4 vues demandées : Face (+X), Dos (-X), Côté (+Y), Dessus (+Z) + 3/4 héros -> grille 2x2 + 3/4 séparé!
    views = [
        ("front", center + Vector((dist, 0.0, radius * 0.12))),
        ("back", center + Vector((-dist, 0.0, radius * 0.12))),
        ("side", center + Vector((0.0, -dist, radius * 0.12))),
        ("top", center + Vector((dist * 0.22, -dist * 0.12, dist * 1.05))),
    ]
    imgs = []
    for tag, loc in views:
        aim_cam(cam, loc, center)
        p = str(tmp_dir / f"{tag}.png")
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        imgs.append(gif_enc.load_png_rgb_u8(p))

    # Assemble grille 2x2 (Face | Dos / Côté | Dessus)
    grid = np.zeros((res * 2, res * 2, 3), dtype=np.uint8)
    grid[0:res, 0:res] = imgs[0]
    grid[0:res, res : res * 2] = imgs[1]
    grid[res : res * 2, 0:res] = imgs[2]
    grid[res : res * 2, res : res * 2] = imgs[3]
    Path(out_png).parent.mkdir(parents=True, exist_ok=True)
    gif_enc.save_rgb_png(grid, out_png)

    # Rend également une vue 3/4 héro à côté
    hero_png = str(Path(out_png).with_name(Path(out_png).stem.replace("_4views", "_3q") + ".png"))
    if hero_png == out_png:
        hero_png = str(Path(out_png).with_name(Path(out_png).stem + "_3q.png"))
    aim_cam(cam, center + Vector((dist * 0.82, -dist * 0.58, radius * 0.45)), center)
    scene.render.filepath = hero_png
    bpy.ops.render.render(write_still=True)

    tris = sum(sum(max(0, len(poly.vertices) - 2) for poly in m.data.polygons) for m in meshes)
    print("QA_4VIEWS_OK:" + json.dumps({
        "blend": blend_path,
        "out_4views": out_png,
        "out_3q": hero_png,
        "meshes": len(meshes),
        "total_tris": tris,
        "size_m": [round(size.x, 3), round(size.y, 3), round(size.z, 3)],
        "size_studs": [round(size.x / 0.28, 3), round(size.y / 0.28, 3), round(size.z / 0.28, 3)],
        "min_z_m": round(mins.z, 4),
    }))


def render_turntable_gif(blend_path: str, out_gif: str, res: int, n_frames: int, delay_cs: int, exclude_prefixes: tuple[str, ...]):
    bpy.ops.wm.open_mainfile(filepath=blend_path)
    scene = bpy.context.scene
    meshes = get_subject_meshes(exclude_prefixes)
    if not meshes:
        raise RuntimeError(f"No subject meshes found in {blend_path}")
    mins, maxs, center, size, radius = compute_bounds(meshes)
    dist = max(radius * 4.2, 1.8)
    cam = ensure_clean_studio_cam(scene, res, res, radius=radius)

    tmp_dir = Path(out_gif).parent / "_tmp_turn"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    frames_rgb = []
    for i in range(n_frames):
        ang = 2.0 * math.pi * (i / n_frames)
        loc = center + Vector((dist * math.cos(ang), -dist * math.sin(ang), radius * 0.42))
        aim_cam(cam, loc, center)
        p = str(tmp_dir / f"t_{i:03d}.png")
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        frames_rgb.append(gif_enc.load_png_rgb_u8(p))

    Path(out_gif).parent.mkdir(parents=True, exist_ok=True)
    gif_enc.write_gif89a(frames_rgb, out_gif, delay_cs=delay_cs)
    print(f"QA_TURNTABLE_OK: {out_gif} ({n_frames} frames, {os.path.getsize(out_gif)} bytes)")


def render_anim_gif(blend_path: str, out_gif: str, res: int, frame_range: str, step: int, delay_cs: int, action_name: str | None, exclude_prefixes: tuple[str, ...]):
    bpy.ops.wm.open_mainfile(filepath=blend_path)
    scene = bpy.context.scene
    if action_name:
        act = bpy.data.actions.get(action_name)
        if act:
            for ob in scene.objects:
                if ob.type == "ARMATURE":
                    if ob.animation_data is None:
                        ob.animation_data_create()
                    ob.animation_data.action = act
                    break
    f0, f1 = [int(x) for x in frame_range.split(":")]
    scene.frame_set(f0)
    meshes = get_subject_meshes(exclude_prefixes)
    mins, maxs, center, size, radius = compute_bounds(meshes)
    dist = max(radius * 4.3, 1.8)
    cam = ensure_clean_studio_cam(scene, res, res, radius=radius)
    aim_cam(cam, center + Vector((dist * 0.80, -dist * 0.62, radius * 0.36)), center)

    tmp_dir = Path(out_gif).parent / "_tmp_anim"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    frames_rgb = []
    for fi in range(f0, f1 + 1, max(1, step)):
        scene.frame_set(fi)
        p = str(tmp_dir / f"a_{fi:04d}.png")
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        frames_rgb.append(gif_enc.load_png_rgb_u8(p))

    Path(out_gif).parent.mkdir(parents=True, exist_ok=True)
    gif_enc.write_gif89a(frames_rgb, out_gif, delay_cs=delay_cs)
    print(f"QA_ANIM_GIF_OK: {out_gif} ({len(frames_rgb)} frames, {os.path.getsize(out_gif)} bytes)")


def convert_mp4_to_gif(mp4_path: str, out_gif: str, width: int, height: int, frame_range: str, step: int, delay_cs: int):
    h = height if height > 0 else int(round(width * 9 / 16))
    scene, src_len = gif_enc.setup_vse_scene(mp4_path, width, h)
    f0, f1 = [int(x) for x in frame_range.split(":")]
    f0 = max(1, min(src_len, f0))
    f1 = max(f0 + 1, min(src_len, f1))
    tmp_dir = Path(out_gif).parent / "_tmp_mp4"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    frames_rgb = []
    for fi in range(f0, f1 + 1, max(1, step)):
        p = str(tmp_dir / f"m_{fi:04d}.png")
        gif_enc.render_vse_frame(scene, fi, p)
        frames_rgb.append(gif_enc.load_png_rgb_u8(p))
    Path(out_gif).parent.mkdir(parents=True, exist_ok=True)
    gif_enc.write_gif89a(frames_rgb, out_gif, delay_cs=delay_cs)
    print(f"QA_MP4_GIF_OK: {out_gif} ({len(frames_rgb)} frames, {os.path.getsize(out_gif)} bytes, src_len={src_len})")


def main():
    args = parse_args()
    excl = tuple(x.strip() for x in args.exclude_prefix.split(",") if x.strip())
    if args.mode == "4views":
        render_4views_sheet(args.blend, args.out, args.res, excl)
    elif args.mode == "turntable":
        render_turntable_gif(args.blend, args.out, args.res, args.frames, args.delay_cs, excl)
    elif args.mode == "anim_gif":
        render_anim_gif(args.blend, args.out, args.res, args.range, args.step, args.delay_cs, args.action, excl)
    elif args.mode == "mp4_to_gif":
        convert_mp4_to_gif(args.mp4, args.out, args.res, args.height, args.range, args.step, args.delay_cs)


if __name__ == "__main__":
    main()
