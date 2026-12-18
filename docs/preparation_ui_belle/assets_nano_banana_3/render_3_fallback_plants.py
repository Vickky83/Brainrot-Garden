"""
Rendu transparent RGBA (film_transparent=True) de BananeGlissade et DragonfruitOmega
avec réassociation des textures copiées dans copies_reference/fallback_sources/.
"""
import math
from pathlib import Path
import bpy
from mathutils import Vector

FB_DIR = Path(r"c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle\copies_reference\fallback_sources")
OUT_DIR = Path(r"c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle\assets_nano_banana_3\finaux\portraits\plants")

TARGETS = [
    ("BananeGlissade_final.blend", "Portrait_BananeGlissade.png", FB_DIR / "tex_banane"),
    ("DragonfruitOmega_final.blend", "Portrait_DragonfruitOmega.png", FB_DIR / "tex_dragon"),
]

for blend_name, out_name, tex_dir in TARGETS:
    bpy.ops.wm.open_mainfile(filepath=str(FB_DIR / blend_name))
    # Remap missing candB_* images to albedo_cartoon.png / normal_map.png / roughness_map.png / metallic_map.png
    for img in bpy.data.images:
        n = img.name.lower()
        fp = img.filepath.lower()
        if "albedo" in n or "albedo" in fp:
            p = tex_dir / "albedo_cartoon.png"
            if p.exists():
                img.filepath = str(p)
                img.reload()
        elif "normal" in n or "normal" in fp:
            p = tex_dir / "normal_map.png"
            if p.exists():
                img.filepath = str(p)
                img.reload()
        elif "rough" in n or "rough" in fp:
            p = tex_dir / "roughness_map.png"
            if p.exists():
                img.filepath = str(p)
                img.reload()
        elif "metal" in n or "metal" in fp:
            p = tex_dir / "metallic_map.png"
            if p.exists():
                img.filepath = str(p)
                img.reload()

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in scene.render.bl_rna.properties["engine"].enum_items] else "CYCLES"
    scene.render.film_transparent = True
    scene.render.resolution_x = 320
    scene.render.resolution_y = 320
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"

    mesh_objs = [o for o in bpy.data.objects if o.type == "MESH" and not any(k in o.name.lower() for k in ("floor", "ground", "backdrop", "plane", "studio", "shadow"))]
    for o in bpy.data.objects:
        if o.type == "MESH" and o not in mesh_objs:
            o.hide_render = True

    coords = [o.matrix_world @ Vector(c) for o in mesh_objs for c in o.bound_box]
    mn = Vector((min(c.x for c in coords), min(c.y for c in coords), min(c.z for c in coords)))
    mx = Vector((max(c.x for c in coords), max(c.y for c in coords), max(c.z for c in coords)))
    center = (mn + mx) * 0.5
    bust_center = Vector((center.x, center.y, mn.z + (mx.z - mn.z) * 0.55))
    size = max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)

    cam_data = bpy.data.cameras.new("PortraitCam")
    cam_data.lens = 50
    cam = bpy.data.objects.new("PortraitCam", cam_data)
    scene.collection.objects.link(cam)
    dist = size * 1.42
    cam.location = bust_center + Vector((dist * 0.72, -dist * 0.68, dist * 0.20))
    cam.rotation_euler = (bust_center - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam

    # Add soft studio fill light so textures pop clearly
    for old_l in [o for o in bpy.data.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(old_l, do_unlink=True)
    ld1 = bpy.data.lights.new("Key", type="SUN")
    ld1.energy = 2.8
    lo1 = bpy.data.objects.new("Key", ld1)
    scene.collection.objects.link(lo1)
    lo1.rotation_euler = (math.radians(40), math.radians(15), math.radians(-30))
    ld2 = bpy.data.lights.new("Fill", type="SUN")
    ld2.energy = 1.4
    lo2 = bpy.data.objects.new("Fill", ld2)
    scene.collection.objects.link(lo2)
    lo2.rotation_euler = (math.radians(20), math.radians(-20), math.radians(140))

    scene.render.filepath = str(OUT_DIR / out_name)
    bpy.ops.render.render(write_still=True)
    print("Rendered textured transparent bust:", out_name)
