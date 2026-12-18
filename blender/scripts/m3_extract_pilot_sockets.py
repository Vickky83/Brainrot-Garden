import json
import math
import os
import subprocess
import sys

ROOT = r"c:\Users\steve\Desktop\Roblox"
PILOT_DIR = os.path.join(ROOT, "blender", "assets", "rework_v228", "pilot")
BLENDER_EXE = r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"
SCALE = 1.0 / 0.28  # 3.5714285714285716

PLANTS = [
    "RafflesiaToxique",
    "PimentTurbo",
    "BambouSniper",
    "DioneeCroqueuse",
    "MaisPopcorn",
    "LotusCristal",
]
SLOTS = ["Base", "Stem", "Limbs", "Core", "Head", "Hat"]


def run_worker():
    import bpy
    from mathutils import Vector

    def clean_socket_name(raw_name: str, slot: str) -> str:
        s = raw_name
        if "." in s:
            base, tail = s.rsplit(".", 1)
            if tail.isdigit():
                s = base
        if s.startswith("Organ_"):
            s = s[len("Organ_") :]
        prefix = slot + "_"
        if s.startswith(prefix):
            s = s[len(prefix) :]
        return s

    out_plants = {}
    for sp in PLANTS:
        blend_path = os.path.join(PILOT_DIR, sp, f"{sp}_winner.blend")
        bpy.ops.wm.open_mainfile(filepath=blend_path)
        bpy.context.view_layer.update()

        sp_data = {"blend": blend_path, "organs": {}}
        # Index organ mesh objects
        organ_objs = {}
        for obj in bpy.data.objects:
            if obj.type == "MESH" and obj.name.startswith("Organ_"):
                slot = obj.name[len("Organ_") :]
                if slot in SLOTS:
                    organ_objs[slot] = obj

        for slot, mobj in organ_objs.items():
            mw = mobj.matrix_world
            corners = [mw @ Vector(c) for c in mobj.bound_box]
            xs = [c.x for c in corners]
            ys = [c.y for c in corners]
            zs = [c.z for c in corners]
            cx = 0.5 * (min(xs) + max(xs))
            cy = 0.5 * (min(ys) + max(ys))
            cz = 0.5 * (min(zs) + max(zs))
            sx = max(xs) - min(xs)
            sy = max(ys) - min(ys)
            sz = max(zs) - min(zs)

            # Collect child EMPTY sockets (and any unparented matching slot prefix)
            sockets = {}
            for obj in bpy.data.objects:
                if obj.type != "EMPTY":
                    continue
                if obj.parent == mobj or (
                    obj.parent is None
                    and (
                        obj.name.startswith(f"Organ_{slot}_")
                        or obj.name.startswith(f"{slot}_")
                    )
                ):
                    sname = clean_socket_name(obj.name, slot)
                    wpos = obj.matrix_world.translation
                    dx = wpos.x - cx
                    dy = wpos.y - cy
                    dz = wpos.z - cz
                    # Roblox MeshPart has CFrame.Angles(0, math.pi, 0):
                    # Blender +X -> World +X -> Local -X (because rotated 180° around Y)
                    # Blender +Z -> World +Y -> Local +Y
                    # Blender +Y -> World -Z -> Local +Z (rotated 180° around Y flips -Z to +Z!)
                    local_pos = [-dx * SCALE, dz * SCALE, dy * SCALE]
                    world_roblox = [wpos.x * SCALE, wpos.z * SCALE, -wpos.y * SCALE]
                    sockets[sname] = {
                        "rawName": obj.name,
                        "blenderWorld": [round(wpos.x, 6), round(wpos.y, 6), round(wpos.z, 6)],
                        "robloxWorld": [round(v, 5) for v in world_roblox],
                        "robloxLocalInMeshPart": [round(v, 5) for v in local_pos],
                    }

            sp_data["organs"][slot] = {
                "blenderCenter": [round(cx, 6), round(cy, 6), round(cz, 6)],
                "blenderSize": [round(sx, 6), round(sy, 6), round(sz, 6)],
                "robloxCenter": [round(cx * SCALE, 5), round(cz * SCALE, 5), round(-cy * SCALE, 5)],
                "robloxSize": [round(sx * SCALE, 5), round(sz * SCALE, 5), round(sy * SCALE, 5)],
                "sockets": sockets,
            }
        out_plants[sp] = sp_data

    # Extract ZombieBasique bounds & bones
    z_blend = os.path.join(PILOT_DIR, "ZombieBasique", "ZombieBasique_winner.blend")
    bpy.ops.wm.open_mainfile(filepath=z_blend)
    bpy.context.view_layer.update()
    z_meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    z_arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    z_min = Vector((1e9, 1e9, 1e9))
    z_max = Vector((-1e9, -1e9, -1e9))
    for mo in z_meshes:
        for c in mo.bound_box:
            wc = mo.matrix_world @ Vector(c)
            z_min.x = min(z_min.x, wc.x)
            z_min.y = min(z_min.y, wc.y)
            z_min.z = min(z_min.z, wc.z)
            z_max.x = max(z_max.x, wc.x)
            z_max.y = max(z_max.y, wc.y)
            z_max.z = max(z_max.z, wc.z)
    bones_info = {}
    if z_arms:
        arm = z_arms[0]
        for b in arm.data.bones:
            wh = arm.matrix_world @ b.head_local
            wt = arm.matrix_world @ b.tail_local
            bones_info[b.name] = {
                "parent": b.parent.name if b.parent else None,
                "blenderHead": [round(wh.x, 6), round(wh.y, 6), round(wh.z, 6)],
                "robloxHead": [round(wh.x * SCALE, 5), round(wh.z * SCALE, 5), round(-wh.y * SCALE, 5)],
                "blenderTail": [round(wt.x, 6), round(wt.y, 6), round(wt.z, 6)],
            }
    out_zombie = {
        "blend": z_blend,
        "meshes": [m.name for m in z_meshes],
        "blenderMin": [round(z_min.x, 6), round(z_min.y, 6), round(z_min.z, 6)],
        "blenderMax": [round(z_max.x, 6), round(z_max.y, 6), round(z_max.z, 6)],
        "robloxSize": [
            round((z_max.x - z_min.x) * SCALE, 5),
            round((z_max.z - z_min.z) * SCALE, 5),
            round((z_max.y - z_min.y) * SCALE, 5),
        ],
        "bones": bones_info,
    }

    with open(os.path.join(PILOT_DIR, "pilot_sockets_all6.json"), "w", encoding="utf-8") as f:
        json.dump(out_plants, f, indent=2)
    with open(os.path.join(PILOT_DIR, "pilot_zombie_bounds.json"), "w", encoding="utf-8") as f:
        json.dump(out_zombie, f, indent=2)
    print("EXTRACT_OK plants=", len(out_plants), "zombie_bones=", len(bones_info))


if __name__ == "__main__":
    if "--worker" in sys.argv:
        run_worker()
    else:
        res = subprocess.run(
            [BLENDER_EXE, "--background", "--python-exit-code", "1", "--python", __file__, "--", "--worker"],
            capture_output=True,
            text=True,
            check=False,
        )
        print(res.stdout)
        if res.returncode != 0:
            print(res.stderr)
            sys.exit(res.returncode)
