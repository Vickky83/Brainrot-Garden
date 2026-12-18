"""
Générateur Blender 5.3 sculpté + textures UV peintes (PNG 1024x1024) pour l'Étape 22 :
  - TournesolSkibidi (visage doré souriant, lunettes 3D noires brillantes à reflets blancs,
    24 pétales sculptés en double couronne, halo doré incliné, base/tige/feuilles nervurées)
  - PistoSigma (tête + museau trompette creux vers +X, yeux expressifs à double reflet,
    sourcils asymétriques Sigma, mèche arrière, bras-feuilles croisés, haut-de-forme couronne)

Sorties :
  - blender/templates/TournesolSkibidi_v1.blend
  - blender/templates/PistoSigma_v1.blend
  - blender/exports/step22/*_Kit6.glb + 12 organes .glb + *_Atlas.png
  - blender/renders/step22_blender_preview.png (EEVEE 1280x720)
"""

import math
import os
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Euler

STUD_TO_M = 0.28

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
TEMPLATES_DIR = os.path.join(ROOT_DIR, "templates")
EXPORT_DIR = os.path.join(ROOT_DIR, "exports", "step22")
RENDER_PATH = os.path.join(ROOT_DIR, "renders", "step22_blender_preview.png")

ATLAS_SIZE = 1024


# ---------------------------------------------------------------------------
# Utilitaires textures procédurales numpy -> Image Blender packée
# ---------------------------------------------------------------------------

def set_quad(arr: np.ndarray, qx: int, qy: int, fn):
    """Remplit un quadrant (512x512) où qx in {0,1}, qy in {0=bas, 1=haut}."""
    half = ATLAS_SIZE // 2
    x0, x1 = qx * half, (qx + 1) * half
    y0, y1 = qy * half, (qy + 1) * half
    lin = np.linspace(0.0, 1.0, half, dtype=np.float32)
    u, v = np.meshgrid(lin, lin)  # v=0 bas du quadrant, v=1 haut du quadrant
    rgba = fn(u, v)
    arr[y0:y1, x0:x1, :] = np.clip(rgba, 0.0, 1.0)


def blend_layer(base: np.ndarray, color_rgb, mask: np.ndarray):
    m = np.clip(mask, 0.0, 1.0)[..., None]
    col = np.array(color_rgb, dtype=np.float32)[None, None, :]
    base[..., :3] = base[..., :3] * (1.0 - m) + col * m
    return base


def build_tournesol_atlas(filepath: str) -> bpy.types.Image:
    arr = np.ones((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)

    # Q1 (haut-gauche qx=0, qy=1): Visage doré souriant (moitie gauche u<0.55) + Lunettes noires brillantes (u>=0.58)
    def q1_face_glasses(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        # Visage chaud miel-doré centré en (0.30, 0.50)
        fu = (u - 0.28) / 0.28
        fv = (v - 0.50) / 0.45
        rad = np.sqrt(fu * fu + fv * fv)
        t = np.clip(rad, 0.0, 1.0)
        # Degrade centre doré clair -> bord ambre chaud
        c_center = np.array([1.00, 0.89, 0.36], dtype=np.float32)
        c_edge = np.array([0.84, 0.43, 0.06], dtype=np.float32)
        out[..., :3] = c_center[None, None, :] * (1.0 - t[..., None] ** 1.4) + c_edge[None, None, :] * (t[..., None] ** 1.4)

        # Joues rosées douces
        cheek_l = np.exp(-(((u - 0.16) / 0.055) ** 2 + ((v - 0.41) / 0.045) ** 2))
        cheek_r = np.exp(-(((u - 0.40) / 0.055) ** 2 + ((v - 0.41) / 0.045) ** 2))
        out = blend_layer(out, (0.98, 0.50, 0.28), 0.45 * np.maximum(cheek_l, cheek_r))

        # Sourire confiant sous les lunettes
        su = (u - 0.28) / 0.12
        sv_smile = 0.36 + 0.075 * (su * su)
        smile_dist = np.abs(v - sv_smile) + np.maximum(0.0, np.abs(su) - 1.0) * 0.5
        smile_mask = np.clip(1.0 - (smile_dist - 0.011) / 0.008, 0.0, 1.0)
        out = blend_layer(out, (0.28, 0.10, 0.02), smile_mask)

        # Bande dédiée Lunettes Wayfarer (u >= 0.56) : noir glossy + double reflet blanc diagonal net
        g_mask = (u >= 0.56).astype(np.float32)
        g_col = np.zeros_like(out[..., :3])
        g_col[..., 0] = 0.06
        g_col[..., 1] = 0.07
        g_col[..., 2] = 0.10
        # Reflets blancs obliques nets facon Deal With It
        lu = (u - 0.56) / 0.44
        diag1 = np.abs((lu - 0.28) * 1.1 - (v - 0.52) * 0.9)
        diag2 = np.abs((lu - 0.52) * 1.1 - (v - 0.52) * 0.9)
        streak1 = (diag1 < 0.032) & (lu > 0.10) & (lu < 0.85) & (v > 0.16) & (v < 0.84)
        streak2 = (diag2 < 0.016) & (lu > 0.15) & (lu < 0.88) & (v > 0.18) & (v < 0.82)
        ref_mask = np.where(streak1 | streak2, 0.92, 0.0).astype(np.float32)
        g_col = g_col * (1.0 - ref_mask[..., None]) + np.array([0.96, 0.98, 1.0], dtype=np.float32) * ref_mask[..., None]
        out[..., :3] = out[..., :3] * (1.0 - g_mask[..., None]) + g_col * g_mask[..., None]
        return out

    # Q2 (haut-droite qx=1, qy=1): Pétales dorés nervurés + bande Or Halo (u > 0.72)
    def q2_petals_halo(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        # Degrade vertical base orange (#F08310) -> milieu or (#FFD426) -> pointe claire (#FFF794)
        c_bot = np.array([0.92, 0.45, 0.05], dtype=np.float32)
        c_mid = np.array([1.00, 0.82, 0.16], dtype=np.float32)
        c_top = np.array([1.00, 0.96, 0.58], dtype=np.float32)
        mid_t = np.clip(v * 1.8, 0.0, 1.0)[..., None]
        top_t = np.clip((v - 0.5) * 2.0, 0.0, 1.0)[..., None]
        petal_col = c_bot * (1.0 - mid_t) + c_mid * mid_t
        petal_col = petal_col * (1.0 - top_t) + c_top * top_t
        # Nervure centrale subtile
        vein = np.exp(-(((u - 0.35) / 0.05) ** 2)) * 0.16
        petal_col = petal_col * (1.0 - vein[..., None]) + np.array([1.0, 0.98, 0.75], dtype=np.float32) * vein[..., None]
        out[..., :3] = petal_col

        # Zone Halo doré brillant (u >= 0.72)
        halo_mask = (u >= 0.72).astype(np.float32)
        spec = 0.5 + 0.5 * np.sin(v * math.pi * 2.0)
        halo_col = np.array([1.0, 0.78, 0.14], dtype=np.float32) * (1.0 - 0.35 * spec[..., None]) + np.array([1.0, 0.97, 0.68], dtype=np.float32) * (0.35 * spec[..., None])
        out[..., :3] = out[..., :3] * (1.0 - halo_mask[..., None]) + halo_col * halo_mask[..., None]
        return out

    # Q3 (bas-gauche qx=0, qy=0): Feuilles & Tige vert vif nervurées
    def q3_foliage(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        c_base = np.array([0.16, 0.54, 0.13], dtype=np.float32)
        c_mid = np.array([0.36, 0.80, 0.20], dtype=np.float32)
        c_tip = np.array([0.58, 0.93, 0.32], dtype=np.float32)
        t = np.clip(v, 0.0, 1.0)[..., None]
        col = c_base * (1.0 - t) + c_mid * t
        col = col * (1.0 - t * 0.45) + c_tip * (t * 0.45)
        # Nervure centrale vert tendre sur moitie feuille (u < 0.55)
        midrib = np.exp(-(((u - 0.28) / 0.025) ** 2)) * (u < 0.55)
        col = col * (1.0 - midrib[..., None] * 0.55) + np.array([0.74, 0.98, 0.44], dtype=np.float32) * (midrib[..., None] * 0.55)
        out[..., :3] = col
        return out

    # Q4 (bas-droite qx=1, qy=0): Coeur solaire lumineux
    def q4_core(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        r = np.clip(np.sqrt(((u - 0.5) * 2.0) ** 2 + ((v - 0.5) * 2.0) ** 2), 0.0, 1.0)[..., None]
        c_in = np.array([1.0, 0.98, 0.65], dtype=np.float32)
        c_out = np.array([1.0, 0.62, 0.08], dtype=np.float32)
        out[..., :3] = c_in * (1.0 - r) + c_out * r
        return out

    set_quad(arr, 0, 1, q1_face_glasses)
    set_quad(arr, 1, 1, q2_petals_halo)
    set_quad(arr, 0, 0, q3_foliage)
    set_quad(arr, 1, 0, q4_core)

    img = bpy.data.images.new("TournesolSkibidi_Atlas", width=ATLAS_SIZE, height=ATLAS_SIZE, alpha=True)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(arr.ravel())
    img.filepath_raw = filepath
    img.file_format = "PNG"
    img.save()
    img.pack()
    return img


def build_pisto_atlas(filepath: str) -> bpy.types.Image:
    arr = np.ones((ATLAS_SIZE, ATLAS_SIZE, 4), dtype=np.float32)

    # Q1 (haut-gauche qx=0, qy=1): Peau verte pomme (u < 0.45) + Oeil brillant anime/PvZ (u >= 0.48)
    def q1_skin_eyes(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        # Degrade peau vert pomme lumineux
        c_dark = np.array([0.19, 0.58, 0.12], dtype=np.float32)
        c_light = np.array([0.52, 0.90, 0.24], dtype=np.float32)
        t = np.clip(v * 0.85 + 0.1, 0.0, 1.0)[..., None]
        out[..., :3] = c_dark * (1.0 - t) + c_light * t

        # Demi-sourire confiant zone peau (u in [0.08, 0.40], v around 0.25)
        su = (u - 0.24) / 0.11
        sv = 0.24 + 0.05 * (su * su) + 0.025 * su
        sm_dist = np.abs(v - sv) + np.maximum(0.0, np.abs(su) - 1.0) * 0.5
        out = blend_layer(out, (0.09, 0.28, 0.05), np.clip(1.0 - (sm_dist - 0.01) / 0.008, 0.0, 1.0))

        # Zone Oeil haute definition (u >= 0.48 -> centre (0.74, 0.50))
        eye_area = (u >= 0.48).astype(np.float32)
        eu = (u - 0.74) / 0.24
        ev = (v - 0.50) / 0.44
        er = np.sqrt(eu * eu + ev * ev)
        # Sclere blanc cassé doux sur les bords
        eye_col = np.ones_like(out[..., :3]) * np.clip(1.0 - er[..., None] ** 3 * 0.18, 0.75, 1.0)
        # Iris vert-emeraude sombre + grosse pupille noire
        iris_m = np.clip(1.0 - (er - 0.62) / 0.05, 0.0, 1.0)
        pupil_m = np.clip(1.0 - (er - 0.46) / 0.04, 0.0, 1.0)
        eye_col = eye_col * (1.0 - iris_m[..., None]) + np.array([0.08, 0.22, 0.08], dtype=np.float32) * iris_m[..., None]
        eye_col = eye_col * (1.0 - pupil_m[..., None]) + np.array([0.03, 0.04, 0.05], dtype=np.float32) * pupil_m[..., None]
        # Double reflet blanc brillant
        sp1 = np.exp(-(((u - 0.80) / 0.055) ** 2 + ((v - 0.62) / 0.075) ** 2))
        sp2 = np.exp(-(((u - 0.67) / 0.03) ** 2 + ((v - 0.39) / 0.04) ** 2))
        shine = np.clip(sp1 * 1.4 + sp2 * 1.1, 0.0, 1.0)[..., None]
        eye_col = eye_col * (1.0 - shine) + np.array([1.0, 1.0, 1.0], dtype=np.float32) * shine
        out[..., :3] = out[..., :3] * (1.0 - eye_area[..., None]) + eye_col * eye_area[..., None]
        return out

    # Q2 (haut-droite qx=1, qy=1): Canon trompette (v>0.38 vert -> v<0.38 interieur sombre abyssal)
    def q2_barrel(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        c_lip = np.array([0.48, 0.88, 0.22], dtype=np.float32)
        c_mid = np.array([0.24, 0.66, 0.14], dtype=np.float32)
        c_deep = np.array([0.03, 0.10, 0.03], dtype=np.float32)
        # Degrade sombre profond a l'interieur (v < 0.42) -> levre vert vif a l'exterieur (v >= 0.42)
        t_ext = np.clip((v - 0.42) / 0.58, 0.0, 1.0)[..., None]
        col = c_mid * (1.0 - t_ext) + c_lip * t_ext
        in_mask = np.clip((0.46 - v) / 0.12, 0.0, 1.0)[..., None]
        col = col * (1.0 - in_mask) + c_deep * in_mask
        out[..., :3] = col
        return out

    # Q3 (bas-gauche qx=0, qy=0): Feuilles, tige & bras croisés verts nervurés
    def q3_foliage(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        c_dark = np.array([0.14, 0.48, 0.11], dtype=np.float32)
        c_bright = np.array([0.44, 0.85, 0.22], dtype=np.float32)
        t = np.clip(v, 0.0, 1.0)[..., None]
        col = c_dark * (1.0 - t) + c_bright * t
        midrib = np.exp(-(((u - 0.28) / 0.025) ** 2)) * (u < 0.55)
        col = col * (1.0 - midrib[..., None] * 0.5) + np.array([0.66, 0.96, 0.36], dtype=np.float32) * (midrib[..., None] * 0.5)
        out[..., :3] = col
        return out

    # Q4 (bas-droite qx=1, qy=0): Chapeau Or Brainrot (u<0.55) + Coeur Plasma Cyan-Vert (u>=0.55)
    def q4_hat_core(u, v):
        out = np.ones((u.shape[0], u.shape[1], 4), dtype=np.float32)
        # Or metallisé + bande cyan au milieu (v in [0.22, 0.38])
        gold = np.array([0.98, 0.76, 0.16], dtype=np.float32) * (0.85 + 0.15 * np.sin(v * math.pi * 2.0)[..., None])
        band_m = ((v >= 0.22) & (v <= 0.38)).astype(np.float32)[..., None]
        hat_col = gold * (1.0 - band_m) + np.array([0.18, 0.86, 0.96], dtype=np.float32) * band_m

        # Coeur plasma cyan-emeraude pour u >= 0.55
        core_area = (u >= 0.55).astype(np.float32)[..., None]
        cu = (u - 0.775) / 0.22
        cv = (v - 0.50) / 0.45
        cr = np.clip(np.sqrt(cu * cu + cv * cv), 0.0, 1.0)[..., None]
        core_col = np.array([0.68, 1.0, 0.95], dtype=np.float32) * (1.0 - cr) + np.array([0.08, 0.78, 0.52], dtype=np.float32) * cr
        out[..., :3] = hat_col * (1.0 - core_area) + core_col * core_area
        return out

    set_quad(arr, 0, 1, q1_skin_eyes)
    set_quad(arr, 1, 1, q2_barrel)
    set_quad(arr, 0, 0, q3_foliage)
    set_quad(arr, 1, 0, q4_hat_core)

    img = bpy.data.images.new("PistoSigma_Atlas", width=ATLAS_SIZE, height=ATLAS_SIZE, alpha=True)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(arr.ravel())
    img.filepath_raw = filepath
    img.file_format = "PNG"
    img.save()
    img.pack()
    return img


# ---------------------------------------------------------------------------
# Utilitaires maillage sculpté + UV propres
# ---------------------------------------------------------------------------

def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0


def make_atlas_material(name: str, atlas_img: bpy.types.Image, roughness=0.42, metallic=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    tex_node = nt.nodes.new("ShaderNodeTexImage")
    tex_node.image = atlas_img
    tex_node.location = (-320, 260)
    nt.links.new(tex_node.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    return mat


def quad_uv(qx: int, qy: int, lu: float, lv: float):
    pad = 0.02
    u = qx * 0.5 + pad + max(0.0, min(1.0, lu)) * (0.5 - 2 * pad)
    v = qy * 0.5 + pad + max(0.0, min(1.0, lv)) * (0.5 - 2 * pad)
    return (u, v)


def finalize_mesh(name: str, bm: bmesh.types.BMesh, uv_layer, col, mat, origin_m):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(mesh)
    bm.free()
    for p in mesh.polygons:
        p.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    obj.location = Vector(origin_m)
    if mat:
        mesh.materials.append(mat)
    col.objects.link(obj)
    return obj


def create_empty(name: str, col, parent_obj, local_pos_m):
    empty = bpy.data.objects.new(name, None)
    empty.empty_display_type = "ARROWS"
    empty.empty_display_size = 0.05
    col.objects.link(empty)
    empty.parent = parent_obj
    empty.location = Vector(local_pos_m)
    return empty


def add_sculpted_leaf(bm, uv_layer, qx, qy, base_pos, dir_vec, length, width, arch_height, stations=6, ring_pts=6, fold=0.025):
    """Ajoute une feuille 3D fermée (manifold), arquée et pointue vers la pointe."""
    fwd = dir_vec.normalized()
    up_ref = Vector((0, 0, 1)) if abs(fwd.z) < 0.9 else Vector((1, 0, 0))
    side = fwd.cross(up_ref).normalized()
    up = side.cross(fwd).normalized()

    rings = []
    # Base col
    for s in range(stations):
        t = s / (stations - 1)
        # Profil largeur feuille (s'elargit au tiers puis pointe)
        w = width * math.sin(min(1.0, t * 0.92 + 0.08) * math.pi) * (1.0 - 0.15 * t)
        w = max(0.006, w)
        thick = 0.022 * (1.0 - 0.72 * t)
        arch = math.sin(t * math.pi * 0.88) * arch_height - (t ** 2) * (arch_height * 0.35)
        center = Vector(base_pos) + fwd * (t * length) + up * arch

        loop = []
        for r in range(ring_pts):
            ang = (r / ring_pts) * math.tau
            ca, sa = math.cos(ang), math.sin(ang)
            v_fold = abs(ca) * fold * (1.0 - 0.5 * t)
            pos = center + side * (ca * w) + up * (sa * thick + v_fold)
            loop.append((bm.verts.new(pos), 0.28 + ca * 0.22, t))
        rings.append(loop)

    # Pointes fermees base et extremite
    cap_start = bm.verts.new(Vector(base_pos) - fwd * 0.01)
    cap_end = bm.verts.new(Vector(base_pos) + fwd * (length + 0.012) - up * (arch_height * 0.15))

    for s in range(stations - 1):
        for r in range(ring_pts):
            rn = (r + 1) % ring_pts
            v00, u00, t00 = rings[s][r]
            v01, u01, t01 = rings[s][rn]
            v11, u11, t11 = rings[s + 1][rn]
            v10, u10, t10 = rings[s + 1][r]
            f = bm.faces.new((v00, v01, v11, v10))
            f.loops[0][uv_layer].uv = quad_uv(qx, qy, u00, t00)
            f.loops[1][uv_layer].uv = quad_uv(qx, qy, u01, t01)
            f.loops[2][uv_layer].uv = quad_uv(qx, qy, u11, t11)
            f.loops[3][uv_layer].uv = quad_uv(qx, qy, u10, t10)

    for r in range(ring_pts):
        rn = (r + 1) % ring_pts
        v0, u0, t0 = rings[0][r]
        v1, u1, t1 = rings[0][rn]
        f = bm.faces.new((cap_start, v1, v0))
        for lp in f.loops:
            lp[uv_layer].uv = quad_uv(qx, qy, 0.28, 0.05)

        ve0, ue0, te0 = rings[-1][r]
        ve1, ue1, te1 = rings[-1][rn]
        f2 = bm.faces.new((ve0, ve1, cap_end))
        for lp in f2.loops:
            lp[uv_layer].uv = quad_uv(qx, qy, 0.28, 0.98)


def add_curved_tube(bm, uv_layer, qx, qy, points_radii, segs=12, u_range=(0.6, 0.95), v_range=(0.05, 0.95), cap_ends=True):
    rings = []
    n = len(points_radii)
    for i, (pt, rad) in enumerate(points_radii):
        p = Vector(pt)
        if i == 0:
            tan = (Vector(points_radii[1][0]) - p).normalized()
        elif i == n - 1:
            tan = (p - Vector(points_radii[i - 1][0])).normalized()
        else:
            tan = (Vector(points_radii[i + 1][0]) - Vector(points_radii[i - 1][0])).normalized()
        ref = Vector((1, 0, 0)) if abs(tan.x) < 0.85 else Vector((0, 1, 0))
        ax1 = tan.cross(ref).normalized()
        ax2 = tan.cross(ax1).normalized()
        t = i / max(1, n - 1)
        lv = v_range[0] + t * (v_range[1] - v_range[0])
        ring = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            lu = u_range[0] + (s / segs) * (u_range[1] - u_range[0])
            pos = p + (ax1 * math.cos(ang) + ax2 * math.sin(ang)) * rad
            ring.append((bm.verts.new(pos), lu, lv))
        rings.append(ring)

    for i in range(n - 1):
        for s in range(segs):
            sn = (s + 1) % segs
            v00, u00, lv00 = rings[i][s]
            v01, u01, lv01 = rings[i][sn]
            v11, u11, lv11 = rings[i + 1][sn]
            v10, u10, lv10 = rings[i + 1][s]
            f = bm.faces.new((v00, v01, v11, v10))
            f.loops[0][uv_layer].uv = quad_uv(qx, qy, u00, lv00)
            f.loops[1][uv_layer].uv = quad_uv(qx, qy, u01, lv01)
            f.loops[2][uv_layer].uv = quad_uv(qx, qy, u11, lv11)
            f.loops[3][uv_layer].uv = quad_uv(qx, qy, u10, lv10)

    if cap_ends:
        f_bot = bm.faces.new([item[0] for item in reversed(rings[0])])
        for lp in f_bot.loops:
            lp[uv_layer].uv = quad_uv(qx, qy, 0.75, v_range[0])
        f_top = bm.faces.new([item[0] for item in rings[-1]])
        for lp in f_top.loops:
            lp[uv_layer].uv = quad_uv(qx, qy, 0.75, v_range[1])


def add_box(bm, uv_layer, qx, qy, center, size_xyz, rot_euler=(0, 0, 0), u_range=(0.1, 0.4), v_range=(0.1, 0.4)):
    res = bmesh.ops.create_cube(bm, size=1.0)
    verts = res["verts"]
    rot_m = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    sx, sy, sz = size_xyz
    c = Vector(center)
    for v in verts:
        local = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        v.co = c + (rot_m @ local)
    u0, u1 = u_range
    v0, v1 = v_range
    for f in bm.faces:
        if all(v in verts for v in f.verts):
            uvs = [quad_uv(qx, qy, u0, v0), quad_uv(qx, qy, u1, v0), quad_uv(qx, qy, u1, v1), quad_uv(qx, qy, u0, v1)]
            for idx, lp in enumerate(f.loops):
                lp[uv_layer].uv = uvs[idx % 4]


def add_uv_sphere(bm, uv_layer, qx, qy, u_segs, v_segs, center, scale_xyz, uv_fn):
    res = bmesh.ops.create_uvsphere(bm, u_segments=u_segs, v_segments=v_segs, radius=0.5)
    verts = set(res["verts"])
    sx, sy, sz = scale_xyz
    c = Vector(center)
    for v in res["verts"]:
        v.co = c + Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
    for f in bm.faces:
        if all(v in verts for v in f.verts):
            for lp in f.loops:
                lu, lv = uv_fn(lp.vert.co - c)
                lp[uv_layer].uv = quad_uv(qx, qy, lu, lv)


def add_torus(bm, uv_layer, qx, qy, major_r, minor_r, major_seg, minor_seg, center, rot_euler=(0, 0, 0), u_range=(0.75, 0.95), v_range=(0.1, 0.9)):
    rot_m = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    c = Vector(center)
    grid = []
    for i in range(major_seg):
        theta = (i / major_seg) * math.tau
        ct, st = math.cos(theta), math.sin(theta)
        ring = []
        for j in range(minor_seg):
            phi = (j / minor_seg) * math.tau
            cp, sp = math.cos(phi), math.sin(phi)
            local = Vector(((major_r + minor_r * cp) * ct, (major_r + minor_r * cp) * st, minor_r * sp))
            ring.append(bm.verts.new(c + (rot_m @ local)))
        grid.append(ring)
    u0, u1 = u_range
    v0, v1 = v_range
    for i in range(major_seg):
        inext = (i + 1) % major_seg
        for j in range(minor_seg):
            jnext = (j + 1) % minor_seg
            f = bm.faces.new((grid[i][j], grid[inext][j], grid[inext][jnext], grid[i][jnext]))
            lv = v0 + (i / major_seg) * (v1 - v0)
            lv2 = v0 + ((i + 1) / major_seg) * (v1 - v0)
            f.loops[0][uv_layer].uv = quad_uv(qx, qy, u0, lv)
            f.loops[1][uv_layer].uv = quad_uv(qx, qy, u1, lv)
            f.loops[2][uv_layer].uv = quad_uv(qx, qy, u1, lv2)
            f.loops[3][uv_layer].uv = quad_uv(qx, qy, u0, lv2)


# ---------------------------------------------------------------------------
# TOURNESOL SKIBIDI (6 Organes 400-900 tris chacun)
# ---------------------------------------------------------------------------

def build_tournesol_skibidi(atlas_img: bpy.types.Image):
    col = bpy.data.collections.new("TournesolSkibidi")
    bpy.context.scene.collection.children.link(col)
    mat = make_atlas_material("Mat_TournesolSkibidi_Atlas", atlas_img, roughness=0.38)

    base_origin = Vector((0.0, 0.0, 0.0))
    stem_origin = Vector((0.0, 0.0, 0.80 * STUD_TO_M))
    core_origin = stem_origin + Vector((0.35 * STUD_TO_M, 0.0, 0.90 * STUD_TO_M))
    limbs_origin = stem_origin + Vector((0.0, 0.0, 0.95 * STUD_TO_M))
    head_origin = stem_origin + Vector((0.0, 0.0, 1.70 * STUD_TO_M))
    hat_origin = head_origin + Vector((0.0, 0.0, 1.55 * STUD_TO_M))

    # 1) BASE : Col + 5 feuilles-racines nervurées et courbées (minZ >= 0)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 0, 0, [((0, 0, 0.0), 0.145), ((0, 0, 0.11), 0.105), ((0, 0, 0.224), 0.088)], segs=16, u_range=(0.65, 0.92))
    for i in range(5):
        ang = i * (math.tau / 5.0)
        d = Vector((math.cos(ang), math.sin(ang), 0.0))
        add_sculpted_leaf(bm, uv, 0, 0, d * 0.07 + Vector((0, 0, 0.035)), d, length=0.39, width=0.145, arch_height=0.055, stations=6, ring_pts=6, fold=0.018)
    for v in bm.verts:
        if v.co.z < 0.0:
            v.co.z = 0.0
    base_obj = finalize_mesh("Base_TournesolSkibidi", bm, uv, col, mat, base_origin)
    create_empty("Attach_Bottom", col, base_obj, (0, 0, 0))
    create_empty("Attach_Top", col, base_obj, (0, 0, 0.80 * STUD_TO_M))

    # 2) STEM : Tige élégante courbée en S + collerette de 6 sépales
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 0, 0, [
        ((0.00, 0.0, 0.000), 0.082),
        ((-0.02, 0.0, 0.120), 0.072),
        ((-0.03, 0.0, 0.240), 0.068),
        ((-0.01, 0.0, 0.360), 0.066),
        ((0.00, 0.0, 0.476), 0.078),
    ], segs=18, u_range=(0.65, 0.92))
    for i in range(6):
        ang = i * (math.tau / 6.0)
        d = Vector((math.cos(ang), math.sin(ang), -0.25)).normalized()
        add_sculpted_leaf(bm, uv, 0, 0, Vector((0, 0, 0.42)), d, length=0.15, width=0.06, arch_height=0.015, stations=4, ring_pts=6, fold=0.01)
    stem_obj = finalize_mesh("Stem_TournesolSkibidi", bm, uv, col, mat, stem_origin)
    create_empty("Attach_Bottom", col, stem_obj, (0, 0, 0))
    create_empty("Attach_Core", col, stem_obj, (0.35 * STUD_TO_M, 0, 0.90 * STUD_TO_M))
    create_empty("Attach_Limbs", col, stem_obj, (0, 0, 0.95 * STUD_TO_M))
    create_empty("Attach_Left", col, stem_obj, (0, 0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Right", col, stem_obj, (0, -0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Top", col, stem_obj, (0, 0, 1.70 * STUD_TO_M))

    # 3) CORE : Médaillon solaire doré (bezel + gemme bombée)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_torus(bm, uv, 1, 1, major_r=0.115, minor_r=0.024, major_seg=18, minor_seg=8, center=(0, 0, 0), rot_euler=(0, math.pi * 0.5, 0), u_range=(0.76, 0.95))
    add_uv_sphere(bm, uv, 1, 0, 16, 8, (0.01, 0, 0), (0.09, 0.21, 0.21), lambda p: (0.5 + p.y / 0.22, 0.5 + p.z / 0.22))
    core_obj = finalize_mesh("Core_TournesolSkibidi", bm, uv, col, mat, core_origin)
    create_empty("Attach_Bottom", col, core_obj, (0, 0, 0))

    # 4) LIMBS : 2 grandes feuilles latérales souples +/-Y (budget ~520 tris)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    for side in (-1.0, 1.0):
        add_sculpted_leaf(bm, uv, 0, 0, Vector((0, side * 0.04, 0)), Vector((0.18, side, 0.22)), length=0.38, width=0.145, arch_height=0.05, stations=10, ring_pts=10, fold=0.02)
    limbs_obj = finalize_mesh("Limbs_TournesolSkibidi", bm, uv, col, mat, limbs_origin)
    create_empty("Attach_Center", col, limbs_obj, (0, 0, 0))

    # 5) HEAD : Visage rond doré (+X) + 24 pétales double-couronne + Lunettes 3D noires brillantes + dos vert
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    hc = Vector((0.02, 0.0, 0.225))
    # Coussin facial +X (lu dans [0.02, 0.50] = visage souriant; face arriere vers foliage Q3)
    res = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=0.5)
    face_verts = set(res["verts"])
    for v in res["verts"]:
        v.co = hc + Vector((v.co.x * 0.21, v.co.y * 0.42, v.co.z * 0.42))
    for f in bm.faces:
        if all(v in face_verts for v in f.verts):
            if f.calc_center_median().x >= hc.x - 0.02:
                for lp in f.loops:
                    p = lp.vert.co - hc
                    lu = 0.28 - (p.y / 0.21) * 0.20
                    lv = 0.50 + (p.z / 0.21) * 0.36
                    lp[uv].uv = quad_uv(0, 1, lu, lv)
            else:
                for lp in f.loops:
                    lp[uv].uv = quad_uv(0, 0, 0.28, 0.35)

    # 24 Petales 3D sculptes en double couronne decalee autour de l'axe +X
    def add_petal(angle, layer_idx):
        # Chaque petale est un coussin losange ferme a 10 faces/tris (7 verts) -> 24*10 = 240 tris!
        r_base = 0.175
        r_tip = 0.395 if layer_idx == 0 else 0.365
        x_tilt = -0.025 if layer_idx == 0 else 0.015
        w_half = 0.064
        thick = 0.022
        radial = Vector((0.0, math.cos(angle), math.sin(angle)))
        tang = Vector((0.0, -math.sin(angle), math.cos(angle)))
        fwd = Vector((1.0, 0.0, 0.0))

        p_base = hc + radial * r_base + fwd * x_tilt
        p_mid = hc + radial * ((r_base + r_tip) * 0.52) + fwd * (x_tilt + 0.018)
        p_tip = hc + radial * r_tip + fwd * (x_tilt - 0.015)

        vb = bm.verts.new(p_base)
        vl = bm.verts.new(p_mid - tang * w_half)
        vr = bm.verts.new(p_mid + tang * w_half)
        vf = bm.verts.new(p_mid + fwd * thick)
        vk = bm.verts.new(p_mid - fwd * thick)
        vt = bm.verts.new(p_tip)

        # 8 triangles fermés propres par petale! (24 * 8 = 192 tris)
        tri_specs = [
            ((vb, vr, vf), [(0.35, 0.05), (0.62, 0.52), (0.35, 0.52)]),
            ((vb, vf, vl), [(0.35, 0.05), (0.35, 0.52), (0.08, 0.52)]),
            ((vf, vr, vt), [(0.35, 0.52), (0.62, 0.52), (0.35, 0.98)]),
            ((vl, vf, vt), [(0.08, 0.52), (0.35, 0.52), (0.35, 0.98)]),
            ((vb, vk, vr), [(0.35, 0.05), (0.35, 0.52), (0.62, 0.52)]),
            ((vb, vl, vk), [(0.35, 0.05), (0.08, 0.52), (0.35, 0.52)]),
            ((vr, vk, vt), [(0.62, 0.52), (0.35, 0.52), (0.35, 0.98)]),
            ((vk, vl, vt), [(0.35, 0.52), (0.08, 0.52), (0.35, 0.98)]),
        ]
        for vs, uvs in tri_specs:
            f = bm.faces.new(vs)
            for idx, lp in enumerate(f.loops):
                lp[uv].uv = quad_uv(1, 1, uvs[idx][0], uvs[idx][1])

    for idx in range(12):
        add_petal(idx * (math.tau / 12.0), 0)
        add_petal((idx + 0.5) * (math.tau / 12.0), 1)

    # Lunettes de soleil 3D Wayfarer (mappées sur bande Q1 u in [0.60, 0.96])
    gx = hc.x + 0.095
    add_box(bm, uv, 0, 1, (gx, 0.0, hc.z + 0.048), (0.032, 0.30, 0.022), u_range=(0.60, 0.68), v_range=(0.15, 0.35))
    for y_lens in (-0.078, 0.078):
        add_box(bm, uv, 0, 1, (gx, y_lens, hc.z + 0.025), (0.030, 0.115, 0.082), u_range=(0.60, 0.96), v_range=(0.18, 0.85))
    # Branches sur les tempes
    for side in (-1.0, 1.0):
        add_box(bm, uv, 0, 1, (gx - 0.05, side * 0.155, hc.z + 0.048), (0.11, 0.018, 0.02), u_range=(0.60, 0.68), v_range=(0.15, 0.35))

    head_obj = finalize_mesh("Head_TournesolSkibidi", bm, uv, col, mat, head_origin)
    create_empty("Attach_Bottom", col, head_obj, (0, 0, 0))
    create_empty("Attach_Hat", col, head_obj, (0, 0, 1.55 * STUD_TO_M))
    create_empty("Muzzle", col, head_obj, (0.35, 0, 0.22))

    # 6) HAT : Halo doré incliné + 4 petites étoiles
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_torus(bm, uv, 1, 1, major_r=0.175, minor_r=0.032, major_seg=24, minor_seg=8, center=(0, 0, 0.09), rot_euler=(0.08, -0.18, 0.0), u_range=(0.76, 0.96))
    for i in range(4):
        ang = i * (math.pi * 0.5) + math.pi * 0.25
        add_uv_sphere(bm, uv, 1, 1, 6, 4, (math.cos(ang) * 0.175, math.sin(ang) * 0.175, 0.09), (0.04, 0.04, 0.06), lambda p: (0.85, 0.5))
    hat_obj = finalize_mesh("Hat_TournesolSkibidi", bm, uv, col, mat, hat_origin)
    create_empty("Attach_Bottom", col, hat_obj, (0, 0, 0))

    blend_path = os.path.join(TEMPLATES_DIR, "TournesolSkibidi_v1.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    return col, [base_obj, stem_obj, core_obj, limbs_obj, head_obj, hat_obj]


# ---------------------------------------------------------------------------
# PISTO SIGMA (6 Organes 400-900 tris chacun)
# ---------------------------------------------------------------------------

def build_pisto_sigma(atlas_img: bpy.types.Image):
    col = bpy.data.collections.new("PistoSigma")
    bpy.context.scene.collection.children.link(col)
    mat = make_atlas_material("Mat_PistoSigma_Atlas", atlas_img, roughness=0.38)

    base_origin = Vector((0.0, 0.0, 0.0))
    stem_origin = Vector((0.0, 0.0, 0.80 * STUD_TO_M))
    core_origin = stem_origin + Vector((0.35 * STUD_TO_M, 0.0, 0.90 * STUD_TO_M))
    limbs_origin = stem_origin + Vector((0.0, 0.0, 0.95 * STUD_TO_M))
    head_origin = stem_origin + Vector((0.0, 0.0, 1.70 * STUD_TO_M))
    hat_origin = head_origin + Vector((0.0, 0.0, 1.55 * STUD_TO_M))

    # 1) BASE : 4 larges feuilles-racines nervurées + col
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 0, 0, [((0, 0, 0.0), 0.15), ((0, 0, 0.11), 0.105), ((0, 0, 0.224), 0.092)], segs=16, u_range=(0.65, 0.92))
    for i in range(4):
        ang = i * (math.pi * 0.5) + math.pi * 0.25
        d = Vector((math.cos(ang), math.sin(ang), 0.0))
        add_sculpted_leaf(bm, uv, 0, 0, d * 0.06 + Vector((0, 0, 0.04)), d, length=0.41, width=0.175, arch_height=0.06, stations=7, ring_pts=6, fold=0.022)
    for v in bm.verts:
        if v.co.z < 0.0:
            v.co.z = 0.0
    base_obj = finalize_mesh("Base_PistoSigma", bm, uv, col, mat, base_origin)
    create_empty("Attach_Bottom", col, base_obj, (0, 0, 0))
    create_empty("Attach_Top", col, base_obj, (0, 0, 0.80 * STUD_TO_M))

    # 2) STEM : Tige athlétique + collerette feuille
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 0, 0, [
        ((0.00, 0.0, 0.000), 0.095),
        ((-0.02, 0.0, 0.140), 0.082),
        ((0.00, 0.0, 0.280), 0.088),
        ((0.01, 0.0, 0.390), 0.078),
        ((0.00, 0.0, 0.476), 0.092),
    ], segs=18, u_range=(0.65, 0.92))
    add_torus(bm, uv, 0, 0, major_r=0.098, minor_r=0.028, major_seg=18, minor_seg=8, center=(0, 0, 0.435), u_range=(0.62, 0.92))
    stem_obj = finalize_mesh("Stem_PistoSigma", bm, uv, col, mat, stem_origin)
    create_empty("Attach_Bottom", col, stem_obj, (0, 0, 0))
    create_empty("Attach_Core", col, stem_obj, (0.35 * STUD_TO_M, 0, 0.90 * STUD_TO_M))
    create_empty("Attach_Limbs", col, stem_obj, (0, 0, 0.95 * STUD_TO_M))
    create_empty("Attach_Left", col, stem_obj, (0, 0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Right", col, stem_obj, (0, -0.55 * STUD_TO_M, 0.95 * STUD_TO_M))
    create_empty("Attach_Top", col, stem_obj, (0, 0, 1.70 * STUD_TO_M))

    # 3) CORE : Coeur plasma emeraude-cyan (UV strictement dans zone >= 0.58)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_torus(bm, uv, 0, 0, major_r=0.11, minor_r=0.025, major_seg=18, minor_seg=8, center=(0, 0, 0), rot_euler=(0, math.pi * 0.5, 0), u_range=(0.65, 0.92))
    add_uv_sphere(bm, uv, 1, 0, 16, 8, (0.01, 0, 0), (0.09, 0.20, 0.20), lambda p: (max(0.58, min(0.96, 0.77 + p.y / 0.65)), max(0.10, min(0.90, 0.50 + p.z / 0.24))))
    core_obj = finalize_mesh("Core_PistoSigma", bm, uv, col, mat, core_origin)
    create_empty("Attach_Bottom", col, core_obj, (0, 0, 0))

    # 4) LIMBS : Bras-feuilles croises confiants facon Sigma au-dessus du Core (budget ~520 tris)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 0, 0, [
        ((0.00, 0.08, 0.08), 0.040),
        ((0.06, 0.16, 0.10), 0.044),
        ((0.14, 0.13, 0.12), 0.046),
        ((0.17, 0.00, 0.125), 0.044),
        ((0.16, -0.09, 0.13), 0.040),
    ], segs=16, u_range=(0.65, 0.92))
    add_curved_tube(bm, uv, 0, 0, [
        ((0.00, -0.08, 0.08), 0.040),
        ((0.07, -0.16, 0.11), 0.044),
        ((0.16, -0.12, 0.135), 0.046),
        ((0.19, 0.00, 0.14), 0.044),
        ((0.18, 0.10, 0.145), 0.040),
    ], segs=16, u_range=(0.65, 0.92))
    for side in (-1.0, 1.0):
        add_sculpted_leaf(bm, uv, 0, 0, Vector((-0.01, side * 0.07, 0.08)), Vector((-0.2, side, 0.35)), length=0.18, width=0.07, arch_height=0.025, stations=6, ring_pts=8)
    limbs_obj = finalize_mesh("Limbs_PistoSigma", bm, uv, col, mat, limbs_origin)
    create_empty("Attach_Center", col, limbs_obj, (0, 0, 0))

    # 5) HEAD : Crane posé sur le col (z min = 0) + Canon trompette creux +X + Yeux + Sourcils Sigma + Meche arriere
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    # Petit col bas de tete (z = 0..0.06) pour souder proprement a Stem.Attach_Top sans interstice
    add_curved_tube(bm, uv, 0, 1, [((-0.01, 0, 0.0), 0.078), ((-0.01, 0, 0.065), 0.090)], segs=12, u_range=(0.10, 0.38), v_range=(0.35, 0.65))
    hc = Vector((-0.02, 0.0, 0.215))
    add_uv_sphere(bm, uv, 0, 1, 16, 10, hc, (0.40, 0.36, 0.36), lambda p: (0.24 - (p.y / 0.42) * 0.16, 0.50 + (p.z / 0.42) * 0.35))

    # Canon trompette creux vers +X : v de 0.96 (exterieur vert vif) vers 0.04 (fond sombre abyssal)
    add_curved_tube(bm, uv, 1, 1, [
        ((0.11, 0.0, 0.215), 0.095),
        ((0.23, 0.0, 0.218), 0.082),
        ((0.36, 0.0, 0.218), 0.145),
        ((0.434, 0.0, 0.218), 0.160),
        ((0.430, 0.0, 0.218), 0.112),
        ((0.34, 0.0, 0.218), 0.085),
        ((0.22, 0.0, 0.218), 0.055),
    ], segs=14, u_range=(0.15, 0.85), v_range=(0.96, 0.04), cap_ends=True)

    # 2 Yeux 3D brillants (mappes sur zone Oeil Q1 u in [0.50, 0.98])
    for side in (-1.0, 1.0):
        ec = Vector((0.145, side * 0.092, 0.295))
        res_e = bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.5)
        ev = set(res_e["verts"])
        for v in res_e["verts"]:
            v.co = ec + Vector((v.co.x * 0.075, v.co.y * 0.105, v.co.z * 0.115))
        for f in bm.faces:
            if all(v in ev for v in f.verts):
                for lp in f.loops:
                    p = lp.vert.co - ec
                    lu = 0.74 - (p.y / 0.055) * 0.20
                    lv = 0.50 + (p.z / 0.060) * 0.40
                    lp[uv].uv = quad_uv(0, 1, lu, lv)

    # 2 Sourcils Sigma asymetriques (1 froncant confiant, 1 arque)
    add_box(bm, uv, 0, 1, (0.165, 0.092, 0.355), (0.04, 0.105, 0.028), rot_euler=(0.24, 0.0, 0.0), u_range=(0.05, 0.15), v_range=(0.1, 0.2))
    add_box(bm, uv, 0, 1, (0.165, -0.092, 0.365), (0.04, 0.105, 0.028), rot_euler=(-0.12, 0.0, 0.0), u_range=(0.05, 0.15), v_range=(0.1, 0.2))

    # Meche / feuille arriere courbee (-X)
    add_sculpted_leaf(bm, uv, 0, 0, Vector((-0.18, 0.0, 0.32)), Vector((-0.85, 0.0, 0.55)), length=0.21, width=0.072, arch_height=0.035, stations=4, ring_pts=6)

    head_obj = finalize_mesh("Head_PistoSigma", bm, uv, col, mat, head_origin)
    create_empty("Attach_Bottom", col, head_obj, (0, 0, 0))
    create_empty("Attach_Hat", col, head_obj, (0, 0, 1.55 * STUD_TO_M))
    create_empty("Muzzle", col, head_obj, (1.55 * STUD_TO_M, 0, 0.78 * STUD_TO_M))

    # 6) HAT : Mini haut-de-forme couronne dore Brainrot + bande cyan + petit halo (budget ~560 tris)
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    add_curved_tube(bm, uv, 1, 0, [((0, 0, 0.0), 0.155), ((0, 0, 0.026), 0.155)], segs=22, u_range=(0.05, 0.45), v_range=(0.55, 0.90))
    add_curved_tube(bm, uv, 1, 0, [
        ((0, 0, 0.024), 0.105),
        ((0, 0, 0.065), 0.108),
        ((0, 0, 0.145), 0.128),
    ], segs=22, u_range=(0.05, 0.45), v_range=(0.20, 0.85))
    add_torus(bm, uv, 1, 0, major_r=0.145, minor_r=0.018, major_seg=22, minor_seg=8, center=(0, 0, 0.19), rot_euler=(0.06, -0.14, 0), u_range=(0.05, 0.45), v_range=(0.60, 0.90))
    hat_obj = finalize_mesh("Hat_PistoSigma", bm, uv, col, mat, hat_origin)
    create_empty("Attach_Bottom", col, hat_obj, (0, 0, 0))

    blend_path = os.path.join(TEMPLATES_DIR, "PistoSigma_v1.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    return col, [base_obj, stem_obj, core_obj, limbs_obj, head_obj, hat_obj]


# ---------------------------------------------------------------------------
# Export GLB & Rendu Studio EEVEE
# ---------------------------------------------------------------------------

def export_species_glbs(species: str, organ_objs):
    kit_path = os.path.join(EXPORT_DIR, f"{species}_Kit6.glb")
    bpy.ops.object.select_all(action="DESELECT")
    for obj in organ_objs:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = organ_objs[0]
    bpy.ops.export_scene.gltf(
        filepath=kit_path,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )

    for obj in organ_objs:
        saved = obj.location.copy()
        obj.location = Vector((0, 0, 0))
        bpy.context.view_layer.update()
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.export_scene.gltf(
            filepath=os.path.join(EXPORT_DIR, f"{obj.name}.glb"),
            export_format="GLB",
            use_selection=True,
            export_yup=True,
            export_apply=True,
            export_materials="EXPORT",
            export_image_format="AUTO",
        )
        obj.location = saved
    bpy.context.view_layer.update()


def render_preview(sunflower_objs, pisto_objs):
    # Décale Tournesol à gauche (-Y Blender) et Pisto à droite (+Y Blender) en vue 3/4 face +X
    for o in sunflower_objs:
        o.location.y -= 0.62
    for o in pisto_objs:
        o.location.y += 0.62
    bpy.context.view_layer.update()

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 720
    scene.render.filepath = RENDER_PATH

    world = bpy.data.worlds.new("PreviewWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.38, 0.68, 0.94, 1.0)
        bg.inputs["Strength"].default_value = 1.15

    # Sol vert gazon doux
    bm_g = bmesh.new()
    bmesh.ops.create_grid(bm_g, x_segments=2, y_segments=2, size=6.0)
    m_g = bpy.data.meshes.new("PreviewGround")
    bm_g.to_mesh(m_g)
    bm_g.free()
    mat_g = bpy.data.materials.new("Mat_PreviewGround")
    mat_g.use_nodes = True
    mat_g.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.28, 0.62, 0.24, 1.0)
    mat_g.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.85
    m_g.materials.append(mat_g)
    g_obj = bpy.data.objects.new("PreviewGround", m_g)
    g_obj.location = (0, 0, -0.002)
    scene.collection.objects.link(g_obj)

    # Lumieres 3 points
    def add_light(name, ltype, loc, rot_deg, energy, color=(1, 1, 1)):
        ld = bpy.data.lights.new(name, type=ltype)
        ld.energy = energy
        ld.color = color
        lo = bpy.data.objects.new(name, ld)
        lo.location = loc
        lo.rotation_euler = tuple(math.radians(a) for a in rot_deg)
        scene.collection.objects.link(lo)

    add_light("KeySun", "SUN", (3.0, -2.0, 5.0), (42, 20, -35), 2.8, (1.0, 0.96, 0.88))
    add_light("FillLight", "AREA", (2.5, 2.2, 2.0), (68, 0, 125), 55.0, (0.72, 0.86, 1.0))
    add_light("RimLight", "AREA", (-2.2, 0.0, 2.6), (-50, 0, -90), 80.0, (1.0, 0.95, 0.78))

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.lens = 42
    cam_obj = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    cam_pos = Vector((3.15, -0.25, 1.15))
    target = Vector((0.08, 0.0, 0.62))
    cam_obj.location = cam_pos
    cam_obj.rotation_euler = (target - cam_pos).to_track_quat("-Z", "Y").to_euler()

    bpy.ops.render.render(write_still=True)


def main():
    os.makedirs(TEMPLATES_DIR, exist_ok=True)
    os.makedirs(EXPORT_DIR, exist_ok=True)
    os.makedirs(os.path.dirname(RENDER_PATH), exist_ok=True)

    # 1. Tournesol Skibidi
    clear_scene()
    sun_atlas = build_tournesol_atlas(os.path.join(EXPORT_DIR, "TournesolSkibidi_Atlas.png"))
    _, sun_objs = build_tournesol_skibidi(sun_atlas)
    export_species_glbs("TournesolSkibidi", sun_objs)

    # 2. Pisto Sigma
    clear_scene()
    pisto_atlas = build_pisto_atlas(os.path.join(EXPORT_DIR, "PistoSigma_Atlas.png"))
    _, pisto_objs = build_pisto_sigma(pisto_atlas)
    export_species_glbs("PistoSigma", pisto_objs)

    # 3. Scene combinee pour rendu controle EEVEE
    clear_scene()
    sun_atlas2 = bpy.data.images.load(os.path.join(EXPORT_DIR, "TournesolSkibidi_Atlas.png"))
    sun_atlas2.colorspace_settings.name = "sRGB"
    _, sun_objs2 = build_tournesol_skibidi(sun_atlas2)

    pisto_atlas2 = bpy.data.images.load(os.path.join(EXPORT_DIR, "PistoSigma_Atlas.png"))
    pisto_atlas2.colorspace_settings.name = "sRGB"
    _, pisto_objs2 = build_pisto_sigma(pisto_atlas2)

    render_preview(sun_objs2, pisto_objs2)
    print("Step 22 sculpt, exports, and EEVEE preview render completed cleanly.")


if __name__ == "__main__":
    main()
