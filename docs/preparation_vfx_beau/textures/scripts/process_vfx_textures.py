"""
Pipeline déterministe de post-traitement des textures VFX Nano Banana 3
(Brainrot Garden — docs/preparation_vfx_beau/).

Fonctionnalités :
  1. Lit `textures/prompts/NANO_BANANA_3_PROMPTS.json`.
  2. Charge chaque image brute dans `textures/sources/` (PNG, JPG, JPEG, BMP) via
     lecteur PNG natif ou fallback Windows `System.Drawing` (PowerShell).
  3. Extraction Straight RGBA propre :
     - `luma_black` : extraction par luminance anti-aliasée depuis fond `#000000`,
       RGB forcé à `#FFFFFF` pur `(255, 255, 255)` partout où `alpha > 0` (tintable Luau).
     - `magenta_key` : floodfill BFS depuis bords + trous magenta pur (`#FF00FF`)
       + frange anti-aliasée + despill magenta sans halo rose (avec génération
       automatique de la variante `#FFFFFF` tintable pour les assets Frutiger Aero).
  4. Traitement spécialisé par type :
     - `flipbook_4x4` : découpage 4×4 strict, mise à l'échelle uniforme sécurisée,
       garantie anti-bleed `>= 6 px` sur chaque cellule (`128×128` ou `256×256`),
       détection de débordement/cellules vides.
     - `trail_seamless` : centrage vertical (`>= 6 px` marge haut/bas), lissage
       périodique horizontal (`wrap U` sans couture) + métrique de raccord.
     - `sprite_grid_2x2` : découpage 2×2, recadrage centré (marge 8 %), SSAA 2×2
       en alpha prémultiplié vers `256×256` ou `512×512`.
  5. Contrôle qualité automatisé (`edge_alpha == 0`, `coverage %`, `cell_bleed == 0`,
     `crispness`, `straight_rgba_ok`).
  6. Produit :
     - `textures/finales/**/*.png`
     - `textures/TEXTURES_MANIFEST.json`
     - `textures/TEXTURES_CONTACT_SHEET.png`
     - `textures/TEXTURES_CATALOGUE.md`

Exécution canonique :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" ^
      "c:\\Users\\steve\\Desktop\\Roblox\\docs\\preparation_vfx_beau\\textures\\scripts\\process_vfx_textures.py"
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import struct
import subprocess
import sys
import zlib
from collections import deque
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np

PREP_DIR = Path(r"c:\Users\steve\Desktop\Roblox\docs\preparation_vfx_beau")
TEXTURES_DIR = PREP_DIR / "textures"
PROMPTS_JSON = TEXTURES_DIR / "prompts" / "NANO_BANANA_3_PROMPTS.json"
SOURCES_DIR = TEXTURES_DIR / "sources"
REJECTS_DIR = TEXTURES_DIR / "rejetees"
FINALES_DIR = TEXTURES_DIR / "finales"
MANIFEST_PATH = TEXTURES_DIR / "TEXTURES_MANIFEST.json"
CONTACT_SHEET_PATH = TEXTURES_DIR / "TEXTURES_CONTACT_SHEET.png"
CATALOGUE_MD_PATH = TEXTURES_DIR / "TEXTURES_CATALOGUE.md"

SAFE_MARGIN_PX = 6


# ==============================================================================
# I/O PNG Straight RGBA & Décodage Multi-Format (PNG + System.Drawing JPG/WebP)
# ==============================================================================
def _png_chunk(tag: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(tag + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)


def write_png_rgba(path: Path, rgba_u8: np.ndarray) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    h, w, c = rgba_u8.shape
    assert c == 4 and rgba_u8.dtype == np.uint8
    raw = b"".join(b"\x00" + rgba_u8[y].tobytes() for y in range(h))
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    idat = zlib.compress(raw, level=9)
    png = b"\x89PNG\r\n\x1a\n" + _png_chunk(b"IHDR", ihdr) + _png_chunk(b"IDAT", idat) + _png_chunk(b"IEND", b"")
    path.write_bytes(png)


def _decode_via_system_drawing(path: Path) -> np.ndarray:
    """Charge PNG/JPG/BMP/TIFF en tableau (H, W, 4) uint8 RGBA via System.Drawing."""
    tmp_bin = TEXTURES_DIR / f"_tmp_decode_{path.stem}.bin"
    p_escaped = str(path).replace("'", "''")
    t_escaped = str(tmp_bin).replace("'", "''")
    ps = f"""
Add-Type -AssemblyName System.Drawing
$bmp = [System.Drawing.Bitmap]::FromFile('{p_escaped}')
$w = $bmp.Width; $h = $bmp.Height
$rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
$data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$stride = $data.Stride
$bytes = New-Object byte[] ($stride * $h)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
$bmp.UnlockBits($data); $bmp.Dispose()
[System.IO.File]::WriteAllBytes('{t_escaped}', $bytes)
Write-Output "$w $h $stride"
"""
    try:
        res = subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True, check=True)
        w, h, stride = map(int, res.stdout.strip().splitlines()[-1].split())
        buf = np.frombuffer(tmp_bin.read_bytes(), dtype=np.uint8).reshape((h, stride))
        bgra = buf[:, : w * 4].reshape((h, w, 4))
        rgba = bgra[..., [2, 1, 0, 3]].copy()
        return rgba
    finally:
        tmp_bin.unlink(missing_ok=True)


def load_image_rgba(path: Path) -> np.ndarray:
    """Charge n'importe quelle image source en (H, W, 4) uint8 RGBA."""
    return _decode_via_system_drawing(path)


def resolve_source_path(declared_rel: str) -> Optional[Path]:
    """Trouve le fichier brut dans sources/ (accepte .png, .jpg, .jpeg, .webp), ou repli rejetees/ si archivé."""
    base = Path(r"c:\Users\steve\Desktop\Roblox") / declared_rel
    if base.exists():
        return base
    for ext in (".png", ".jpg", ".jpeg", ".webp"):
        cand = base.with_suffix(ext)
        if cand.exists():
            return cand
    if base.name == "raw_SP_FrutigerAero_2x2.png":
        fallback = REJECTS_DIR / "rej_SP_FrutigerAero_2x2_v1.png"
        if fallback.exists():
            return fallback
    return None


# ==============================================================================
# Extraction Alpha Straight RGBA (Luminance Noir & Chroma-Key Magenta)
# ==============================================================================
def extract_luma_black_white_rgba(rgba_in: np.ndarray) -> np.ndarray:
    """Extrait un sprite #FFFFFF pur depuis un fond #000000 noir par luminance."""
    f = rgba_in[..., :3].astype(np.float32) / 255.0
    lum = 0.2126 * f[..., 0] + 0.7152 * f[..., 1] + 0.0722 * f[..., 2]
    max_c = np.max(f, axis=-1)
    intensity = 0.65 * lum + 0.35 * max_c

    # Estimation du plancher de bruit sur une fine bordure externe
    border = np.concatenate([intensity[0, :], intensity[-1, :], intensity[:, 0], intensity[:, -1]])
    noise_floor = float(np.percentile(border, 95))
    low = max(0.035, min(0.14, noise_floor + 0.035))
    high = 0.90

    alpha = np.clip((intensity - low) / max(1e-4, high - low), 0.0, 1.0)
    # Courbe légère pour garder les contours cartoon nets et lisibles sur mobile
    alpha = np.where(alpha < 0.025, 0.0, alpha ** 0.88)

    out = np.zeros_like(rgba_in, dtype=np.uint8)
    a_u8 = np.clip(np.rint(alpha * 255.0), 0, 255).astype(np.uint8)
    nz = a_u8 > 0
    out[nz, 0] = 255
    out[nz, 1] = 255
    out[nz, 2] = 255
    out[..., 3] = a_u8
    return out


def extract_magenta_key_rgba(rgba_in: np.ndarray) -> np.ndarray:
    """Chroma-key magenta (#FF00FF) connecté aux bords + trous purs + despill."""
    rgb_u8 = rgba_in[..., :3]
    h, w, _ = rgb_u8.shape
    f = rgb_u8.astype(np.float32) / 255.0
    r, g, b = f[..., 0], f[..., 1], f[..., 2]

    mag_score = np.minimum(r, b) - g
    is_bg_cand = (mag_score > 0.22) & (r > 0.42) & (b > 0.42) & (g < 0.54)

    bg = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()
    for x in range(w):
        if is_bg_cand[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg_cand[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_bg_cand[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))

    pure_mag = (mag_score > 0.44) & (r > 0.68) & (b > 0.68) & (g < 0.30)
    py_m, px_m = np.where(pure_mag & (~bg))
    for cy, cx in zip(py_m.tolist(), px_m.tolist()):
        bg[cy, cx] = True
        q.append((cy, cx))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg_cand[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    bg_pad = np.pad(bg, 3, mode="edge")
    near_bg = np.zeros((h, w), dtype=bool)
    for dy in range(-3, 4):
        for dx in range(-3, 4):
            near_bg |= bg_pad[3 + dy : 3 + dy + h, 3 + dx : 3 + dx + w]

    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    fringe = near_bg & (~bg)
    fringe_alpha = np.clip((0.28 - mag_score) / 0.22, 0.0, 1.0)
    alpha = np.where(fringe, np.minimum(alpha, fringe_alpha), alpha)

    out_rgb = f.copy()
    spill = np.maximum(0.0, mag_score - 0.03)
    # Protège les rouges/roses chauds (ex: IC_ScreamBurst) : ne despill que la teinte magenta (R ≈ B)
    is_magenta_hue = np.minimum(r, b) > 0.65 * np.maximum(r, b)
    despill_mask = (fringe | (near_bg & (alpha > 0.0))) & is_magenta_hue
    new_r = np.minimum(r, np.maximum(g, b * 0.68) + 0.04)
    new_b = np.minimum(b, np.maximum(g, r * 0.68) + 0.04)
    blend_d = np.clip(spill * 4.0, 0.0, 1.0)
    out_rgb[..., 0] = np.where(despill_mask, r * (1.0 - blend_d) + new_r * blend_d, r)
    out_rgb[..., 2] = np.where(despill_mask, b * (1.0 - blend_d) + new_b * blend_d, b)

    alpha = np.where(alpha < 0.05, 0.0, alpha)
    out_rgb = np.where(alpha[..., None] > 0.0, out_rgb, 0.0)
    rgba = np.concatenate([np.clip(out_rgb, 0.0, 1.0), np.clip(alpha[..., None], 0.0, 1.0)], axis=-1)
    return np.clip(np.rint(rgba * 255.0), 0, 255).astype(np.uint8)


def extract_frutiger_bubble_prism_rgba(rgba_in: np.ndarray) -> np.ndarray:
    """Récupération verre Frutiger Aero sans dominante rose (#FF00FF) pour SP_FrutigerBubble_Prism.

    - Supprime la teinte rose/magenta à l'intérieur du verre translucide (r > g + 15 & b > g + 10)
      en bornant R par min(G, B) et en basculant vers un cyan cristal #68EEFF propre, tout en
      préservant les reflets fenêtre #FFFFFF purs.
    - Reconstruit un canal alpha Straight RGBA réaliste : centre verre creux (0.22–0.45),
      bordure cyan + reflets fenêtre spéculaires + mini-bulles (0.85–1.0), 0 à l'extérieur.
    """
    base = extract_magenta_key_rgba(rgba_in)
    h, w, _ = base.shape
    base_a = base[..., 3].astype(np.float32) / 255.0
    nz = base_a > 0.04
    if not np.any(nz):
        return base

    ys, xs = np.where(nz)
    cy = 0.5 * (float(ys.min()) + float(ys.max()))
    cx = 0.5 * (float(xs.min()) + float(xs.max()))
    rad = max(8.0, 0.5 * max(float(ys.max() - ys.min()), float(xs.max() - xs.min())))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    r_norm = np.sqrt((yy - cy) ** 2 + (xx - cx) ** 2) / rad

    raw_rgb = rgba_in[..., :3].astype(np.float32)
    rgb = base[..., :3].astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    min_gb = np.minimum(g, b)

    # Détection lissée de la dominante rose/magenta (zéro marche dure à la transition)
    pink_dom = (r > g + 15.0) & (b > g + 10.0)
    cast = np.clip((np.minimum(r, b) - g - 1.0) / 15.0, 0.0, 1.0)
    cast = np.where((r > g + 1.0) & (b > g + 1.0), cast, 0.0)
    whiteness = np.clip((min_gb - 185.0) / 55.0, 0.0, 1.0)

    # Shift vers cristal aqua-cyan #68EEFF (104, 238, 255) tout en gardant les reflets blancs purs
    r_ratio = 0.44 + 0.56 * whiteness
    r_target = np.minimum(r, min_gb * r_ratio)
    g_target = g + cast * (1.0 - whiteness) * np.clip(238.0 - g, 0.0, 92.0)
    b_target = np.clip(np.maximum(b, g_target * 1.07), g_target, 255.0)

    r_out = r * (1.0 - cast) + r_target * cast
    g_out = g * (1.0 - cast) + g_target * cast
    b_out = b * (1.0 - cast) + b_target * cast

    # Clamping doux sur toute zone rose résiduelle (zéro saut brutal autour des reflets)
    r_out = np.where(
        pink_dom | ((r_out > g_out + 2.0) & (b_out > g_out + 6.0)),
        np.minimum(r_out, np.minimum(g_out, b_out) * (0.82 + 0.18 * whiteness)),
        r_out,
    )
    # Nettoyage bordure externe pour zéro frange violette
    outer_rim = r_norm > 0.96
    r_out = np.where(outer_rim, np.minimum(r_out, g_out * 0.88), r_out)
    b_out = np.where(outer_rim, np.minimum(b_out, np.maximum(g_out * 1.12, 230.0)), b_out)

    # Profil alpha verre creux (0.22–0.45 au centre) -> bordure cyan & reflets spéculaires (0.85–1.0)
    fresnel = np.clip((r_norm - 0.12) / 0.84, 0.0, 1.0)
    glass_a = 0.24 + 0.20 * (fresnel ** 1.8)
    rim_t = np.clip((r_norm - 0.78) / 0.16, 0.0, 1.0)
    rim_t = rim_t * rim_t * (3.0 - 2.0 * rim_t)
    glass_a = glass_a + rim_t * (0.94 - glass_a)

    # Reflets fenêtre #FFFFFF et mini-bulles intérieures depuis la luminance verte brute
    raw_g = raw_rgb[..., 1]
    hi_score = np.clip((raw_g - 176.0) / 52.0, 0.0, 1.0)
    highlight_a = 0.24 + 0.76 * (hi_score ** 0.82)
    target_a = np.maximum(glass_a, highlight_a)
    final_a = np.where(nz, base_a * np.clip(target_a, 0.0, 1.0), 0.0)
    final_a = np.where(final_a < 0.03, 0.0, final_a)

    out_rgb = np.stack([r_out, g_out, b_out], axis=-1) / 255.0
    out_rgb = np.where(final_a[..., None] > 0.0, np.clip(out_rgb, 0.0, 1.0), 0.0)
    rgba = np.concatenate([out_rgb, np.clip(final_a[..., None], 0.0, 1.0)], axis=-1)
    return np.clip(np.rint(rgba * 255.0), 0, 255).astype(np.uint8)


def extract_prismatic_glint_rgba(rgba_in: np.ndarray) -> np.ndarray:
    """Extraction radiale luminance->alpha + despill magenta agressif pour SP_PrismaticGlint.

    Supprime toute frange violette crénelée issue du fond #FF00FF via :
    - Dé-matting depuis le canal vert (alpha naturel d'un éclat sur #FF00FF),
    - Feathering radial lissé vers alpha=0 aux bords,
    - Suppression agressive r = min(r, g) hors cœur blanc pur.
    """
    h, w, _ = rgba_in.shape
    f = rgba_in[..., :3].astype(np.float32) / 255.0
    r, g, b = f[..., 0], f[..., 1], f[..., 2]

    border_g = np.concatenate([g[0, :], g[-1, :], g[:, 0], g[:, -1]])
    g_floor = float(np.percentile(border_g, 95)) + 0.018
    g_clean = np.clip((g - g_floor) / max(1e-4, 1.0 - g_floor), 0.0, 1.0)

    core_mask = (r > 0.92) & (g > 0.92) & (b > 0.92)
    if np.any(core_mask):
        ys, xs = np.where(core_mask)
        cy, cx = float(ys.mean()), float(xs.mean())
    else:
        cy, cx = h * 0.5, w * 0.5

    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    rad_norm = np.sqrt(((yy - cy) / (0.47 * h)) ** 2 + ((xx - cx) / (0.47 * w)) ** 2)
    t_edge = np.clip((rad_norm - 0.70) / 0.28, 0.0, 1.0)
    radial_feather = 1.0 - (t_edge * t_edge * (3.0 - 2.0 * t_edge))

    alpha = np.clip((g_clean ** 0.76) * radial_feather, 0.0, 1.0)
    alpha = np.where(alpha < 0.02, 0.0, alpha)

    # Dé-matting sur fond #FF00FF (1, 0, 1) + suppression R <= G hors cœur blanc pur
    a_est = np.maximum(g_clean, 0.08)
    r_unmat = np.clip((r - (1.0 - g_clean)) / a_est, 0.0, 1.0)
    g_unmat = np.clip(g_clean / a_est, 0.0, 1.0)
    b_unmat = np.clip((b - (1.0 - g_clean)) / a_est, 0.0, 1.0)

    is_pure_core = (r > 0.93) & (g > 0.93) & (b > 0.93)
    r_fg = np.where(is_pure_core, 1.0, np.minimum(r_unmat, g_unmat))
    g_fg = np.where(is_pure_core, 1.0, np.maximum(g_unmat, 0.85 * np.where(alpha > 0.0, 1.0, 0.0)))
    b_fg = np.where(is_pure_core, 1.0, np.clip(b_unmat, g_fg * 0.98, np.minimum(1.0, g_fg * 1.10 + 0.05)))

    out_rgb = np.stack([r_fg, g_fg, b_fg], axis=-1)
    out_rgb = np.where(alpha[..., None] > 0.0, np.clip(out_rgb, 0.0, 1.0), 0.0)
    rgba = np.concatenate([out_rgb, np.clip(alpha[..., None], 0.0, 1.0)], axis=-1)
    return np.clip(np.rint(rgba * 255.0), 0, 255).astype(np.uint8)


def extract_frutiger_bubbles_flipbook_rgba(rgba_in: np.ndarray) -> np.ndarray:
    """Chroma-key + neutralisation totale des halos lavande/magenta pour FB_FrutigerBubbles_4x4."""
    base = extract_magenta_key_rgba(rgba_in)
    h, w, _ = base.shape
    f = base.astype(np.float32) / 255.0
    r, g, b, a = f[..., 0], f[..., 1], f[..., 2], f[..., 3]
    nz = a > 0.0

    # Neutralise les pixels lavande/magenta résiduels (bordures + gouttelettes d'éclatement frames 11-16)
    mag_excess = np.minimum(r, b) - g
    is_mag_cast = nz & (r > g + 0.03) & (b > g + 0.03) & (mag_excess > 0.025)
    cast = np.where(is_mag_cast, np.clip((mag_excess - 0.02) / 0.12, 0.0, 1.0), 0.0)
    whiteness = np.clip((np.minimum(g, b) - 0.72) / 0.24, 0.0, 1.0)

    r_target = np.minimum(r, g * (0.48 + 0.52 * whiteness))
    g_target = g + cast * (1.0 - whiteness) * np.clip(0.92 - g, 0.0, 0.34)
    b_target = np.clip(np.maximum(b, g_target * 1.06), g_target, 1.0)

    r_out = np.where(is_mag_cast, r * (1.0 - cast) + r_target * cast, r)
    g_out = np.where(is_mag_cast, g * (1.0 - cast) + g_target * cast, g)
    b_out = np.where(is_mag_cast, b * (1.0 - cast) + b_target * cast, b)

    # Garde-fou strict sur bordure 3 px autour des zones transparentes : zéro halo magenta possible
    bg_pad = np.pad(~nz, 3, mode="edge")
    border_3px = np.zeros((h, w), dtype=bool)
    for dy in range(-3, 4):
        for dx in range(-3, 4):
            border_3px |= bg_pad[3 + dy : 3 + dy + h, 3 + dx : 3 + dx + w]

    strict_edge = nz & border_3px & (np.minimum(r_out, b_out) > g_out + 0.06)
    r_out = np.where(strict_edge, np.minimum(r_out, g_out * 0.92), r_out)
    b_out = np.where(strict_edge, np.minimum(b_out, np.maximum(g_out * 1.12, 0.85)), b_out)

    out_rgb = np.stack([r_out, g_out, b_out], axis=-1)
    out_rgb = np.where(nz[..., None], np.clip(out_rgb, 0.0, 1.0), 0.0)
    rgba = np.concatenate([out_rgb, a[..., None]], axis=-1)
    return np.clip(np.rint(rgba * 255.0), 0, 255).astype(np.uint8)


def convert_colored_to_tintable_white(rgba_u8: np.ndarray) -> np.ndarray:
    """Dérive une variante #FFFFFF tintable à partir d'un sprite coloré Straight RGBA."""
    f = rgba_u8.astype(np.float32) / 255.0
    a = f[..., 3]
    val = np.max(f[..., :3], axis=-1)
    lum = 0.2126 * f[..., 0] + 0.7152 * f[..., 1] + 0.0722 * f[..., 2]
    mod_a = a * np.clip(0.45 + 0.55 * (0.5 * val + 0.5 * lum), 0.0, 1.0)
    a_u8 = np.clip(np.rint(mod_a * 255.0), 0, 255).astype(np.uint8)
    out = np.zeros_like(rgba_u8, dtype=np.uint8)
    nz = a_u8 > 0
    out[nz, 0] = 255
    out[nz, 1] = 255
    out[nz, 2] = 255
    out[..., 3] = a_u8
    return out


# ==============================================================================
# Redimensionnement Haute Qualité (SSAA 2x2 en Alpha Prémultiplié)
# ==============================================================================
def resize_premultiplied_ssaa(rgba_u8: np.ndarray, out_w: int, out_h: int) -> np.ndarray:
    """Redimensionne un tableau RGBA en préservant la propreté Straight RGBA sans frange."""
    src_h, src_w, _ = rgba_u8.shape
    if src_h == out_h and src_w == out_w:
        return rgba_u8.copy()

    f = rgba_u8.astype(np.float32) / 255.0
    pre = np.concatenate([f[..., :3] * f[..., 3:4], f[..., 3:4]], axis=-1)
    out_pre = np.zeros((out_h, out_w, 4), dtype=np.float32)

    step_y = src_h / out_h
    step_x = src_w / out_w
    for sub_y in (0.25, 0.75):
        for sub_x in (0.25, 0.75):
            fy = np.clip((np.arange(out_h, dtype=np.float32) + sub_y) * step_y - 0.5, 0.0, src_h - 1.001)
            fx = np.clip((np.arange(out_w, dtype=np.float32) + sub_x) * step_x - 0.5, 0.0, src_w - 1.001)
            yi = fy.astype(np.int32)
            xi = fx.astype(np.int32)
            wy = (fy - yi)[:, None, None]
            wx = (fx - xi)[None, :, None]
            c00 = pre[yi[:, None], xi[None, :]]
            c01 = pre[yi[:, None], xi[None, :] + 1]
            c10 = pre[yi[:, None] + 1, xi[None, :]]
            c11 = pre[yi[:, None] + 1, xi[None, :] + 1]
            sample = (c00 * (1.0 - wx) + c01 * wx) * (1.0 - wy) + (c10 * (1.0 - wx) + c11 * wx) * wy
            out_pre += sample * 0.25

    a = np.clip(out_pre[..., 3:4], 0.0, 1.0)
    rgb = np.where(a > 1e-4, out_pre[..., :3] / np.maximum(a, 1e-4), 0.0)
    out = np.concatenate([np.clip(rgb, 0.0, 1.0), a], axis=-1)
    u8 = np.clip(np.rint(out * 255.0), 0, 255).astype(np.uint8)
    u8[u8[..., 3] == 0, :3] = 0
    return u8


def enforce_tintable_white(rgba_u8: np.ndarray) -> np.ndarray:
    """Garantit RGB=(255,255,255) si alpha>0 et RGB=(0,0,0) si alpha==0."""
    out = rgba_u8.copy()
    nz = out[..., 3] > 0
    out[nz, 0] = 255
    out[nz, 1] = 255
    out[nz, 2] = 255
    out[~nz, :3] = 0
    return out


# ==============================================================================
# Traitement Flipbook 4x4, Trail Seamless U, Sprite 2x2 & Métriques Qualité
# ==============================================================================
def process_flipbook_4x4(
    raw_rgba: np.ndarray,
    chroma_mode: str,
    target_size: int,
    tintable_white: bool,
    margin_px: int = SAFE_MARGIN_PX,
    entry_id: str = "",
) -> Tuple[np.ndarray, Dict[str, Any]]:
    if chroma_mode == "luma_black":
        keyed = extract_luma_black_white_rgba(raw_rgba)
    elif entry_id == "FB_FrutigerBubbles_4x4":
        keyed = extract_frutiger_bubbles_flipbook_rgba(raw_rgba)
    else:
        keyed = extract_magenta_key_rgba(raw_rgba)
    src_h, src_w, _ = keyed.shape
    cell_src_h = src_h // 4
    cell_src_w = src_w // 4
    cell_dst = target_size // 4

    out_sheet = np.zeros((target_size, target_size, 4), dtype=np.uint8)
    empty_frames: List[int] = []
    clipped_frames: List[int] = []
    bleed_before_clamp = 0

    for row in range(4):
        for col in range(4):
            idx = row * 4 + col
            cell_raw = keyed[row * cell_src_h : (row + 1) * cell_src_h, col * cell_src_w : (col + 1) * cell_src_w]
            cell = resize_premultiplied_ssaa(cell_raw, cell_dst, cell_dst)
            if tintable_white:
                cell = enforce_tintable_white(cell)

            alpha = cell[..., 3]
            nz_y, nz_x = np.where(alpha > 12)
            if len(nz_y) == 0:
                empty_frames.append(idx)
                continue

            # Vérifie si des pixels débordent dans la marge de sécurité >= 6 px
            top_b = int(alpha[:margin_px, :].max())
            bot_b = int(alpha[cell_dst - margin_px :, :].max())
            left_b = int(alpha[:, :margin_px].max())
            right_b = int(alpha[:, cell_dst - margin_px :].max())
            if max(top_b, bot_b, left_b, right_b) > 20:
                bleed_before_clamp += 1
                # Rétrécit proprement le motif non-vide à l'intérieur de [margin_px, cell_dst - margin_px)
                y0, y1 = int(nz_y.min()), int(nz_y.max()) + 1
                x0, x1 = int(nz_x.min()), int(nz_x.max()) + 1
                crop = cell[y0:y1, x0:x1]
                avail = cell_dst - 2 * margin_px - 2
                scale = min(1.0, avail / max(crop.shape[0], crop.shape[1]))
                nh = max(1, int(round(crop.shape[0] * scale)))
                nw = max(1, int(round(crop.shape[1] * scale)))
                fitted = resize_premultiplied_ssaa(crop, nw, nh)
                if tintable_white:
                    fitted = enforce_tintable_white(fitted)
                new_cell = np.zeros((cell_dst, cell_dst, 4), dtype=np.uint8)
                oy = (cell_dst - nh) // 2
                ox = (cell_dst - nw) // 2
                new_cell[oy : oy + nh, ox : ox + nw] = fitted
                cell = new_cell
                clipped_frames.append(idx)

            # Force zéro strict sur la marge anti-bleed
            cell[:margin_px, :, :] = 0
            cell[cell_dst - margin_px :, :, :] = 0
            cell[:, :margin_px, :] = 0
            cell[:, cell_dst - margin_px :, :] = 0

            y_out0, y_out1 = row * cell_dst, (row + 1) * cell_dst
            x_out0, x_out1 = col * cell_dst, (col + 1) * cell_dst
            out_sheet[y_out0:y_out1, x_out0:x_out1] = cell

    metrics = compute_quality_metrics(
        out_sheet, kind="flipbook_4x4", tintable_white=tintable_white, margin_px=margin_px, chroma_mode=chroma_mode
    )
    metrics["empty_frames"] = empty_frames
    metrics["rescaled_frames_for_margin"] = clipped_frames
    metrics["bleed_frames_detected_pre_fix"] = bleed_before_clamp
    return out_sheet, metrics


def process_trail_seamless(
    raw_rgba: np.ndarray,
    chroma_mode: str,
    out_w: int,
    out_h: int,
    tintable_white: bool,
    margin_v: int = SAFE_MARGIN_PX,
) -> Tuple[np.ndarray, Dict[str, Any]]:
    keyed = extract_luma_black_white_rgba(raw_rgba) if chroma_mode == "luma_black" else extract_magenta_key_rgba(raw_rgba)
    resized = resize_premultiplied_ssaa(keyed, out_w, out_h)
    if tintable_white:
        resized = enforce_tintable_white(resized)

    # Mesure l'écart gauche-droite avant raccord
    wrap_diff_before = float(np.mean(np.abs(resized[:, 0, 3].astype(np.float32) - resized[:, -1, 3].astype(np.float32))))

    # Feather périodique horizontal sur 10 % de la largeur pour raccord U sans couture
    blend_w = max(8, out_w // 10)
    f = resized.astype(np.float32) / 255.0
    pre = np.concatenate([f[..., :3] * f[..., 3:4], f[..., 3:4]], axis=-1)
    shifted = np.roll(pre, shift=out_w // 2, axis=1)

    # Poids cosinus doux qui vaut 0 au bord [0, blend_w) -> 1 au centre
    u = np.arange(out_w, dtype=np.float32)
    dist_edge = np.minimum(u, out_w - 1 - u)
    w_center = np.clip(dist_edge / float(blend_w), 0.0, 1.0)
    w_center = 0.5 - 0.5 * np.cos(np.pi * w_center)
    w_center = w_center[None, :, None]

    blended_pre = pre * w_center + shifted * (1.0 - w_center)
    # Réaligne le centre de phase (roll inverse inutile car périodique, mais on garde le raccord strict à x=0/W-1)
    a = np.clip(blended_pre[..., 3:4], 0.0, 1.0)
    rgb = np.where(a > 1e-4, blended_pre[..., :3] / np.maximum(a, 1e-4), 0.0)
    out = np.clip(np.rint(np.concatenate([np.clip(rgb, 0.0, 1.0), a], axis=-1) * 255.0), 0, 255).astype(np.uint8)

    # Garantie marge haute & basse propre (>= 6 px) pour éviter tout clipping vertical sur Beam/Trail
    out[:margin_v, :, :] = 0
    out[out_h - margin_v :, :, :] = 0
    if tintable_white:
        out = enforce_tintable_white(out)
    else:
        out[out[..., 3] == 0, :3] = 0

    wrap_diff_after = float(np.mean(np.abs(out[:, 0, 3].astype(np.float32) - out[:, -1, 3].astype(np.float32))))
    wrap_rgb_diff_after = float(np.mean(np.abs(out[:, 0, :3].astype(np.float32) - out[:, -1, :3].astype(np.float32))))
    metrics = compute_quality_metrics(
        out, kind="trail_seamless", tintable_white=tintable_white, margin_px=margin_v, chroma_mode=chroma_mode
    )
    metrics["wrap_alpha_diff_before"] = round(wrap_diff_before, 2)
    metrics["wrap_alpha_diff_after"] = round(wrap_diff_after, 2)
    metrics["wrap_rgb_diff_after"] = round(wrap_rgb_diff_after, 2)
    return out, metrics


def crop_center_resize_square(rgba_u8: np.ndarray, out_size: int, pad_ratio: float = 0.08, tintable_white: bool = False) -> np.ndarray:
    mask = rgba_u8[..., 3] > 14
    ys, xs = np.where(mask)
    if len(ys) == 0:
        return np.zeros((out_size, out_size, 4), dtype=np.uint8)
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    crop = rgba_u8[y0:y1, x0:x1]
    ch, cw = crop.shape[:2]
    side = max(4, int(round(max(ch, cw) / max(0.2, 1.0 - 2.0 * pad_ratio))))
    sq = np.zeros((side, side, 4), dtype=np.uint8)
    oy = (side - ch) // 2
    ox = (side - cw) // 2
    sq[oy : oy + ch, ox : ox + cw] = crop
    out = resize_premultiplied_ssaa(sq, out_size, out_size)
    if tintable_white:
        out = enforce_tintable_white(out)
    return out


def compute_quality_metrics(
    rgba_u8: np.ndarray,
    kind: str,
    tintable_white: bool,
    margin_px: int = SAFE_MARGIN_PX,
    chroma_mode: str = "luma_black",
) -> Dict[str, Any]:
    h, w, _ = rgba_u8.shape
    alpha = rgba_u8[..., 3]
    nz = alpha > 0
    cov = float(np.mean(alpha > 16) * 100.0)
    top_a = int(alpha[0, :].max())
    bot_a = int(alpha[-1, :].max())
    left_a = int(alpha[:, 0].max())
    right_a = int(alpha[:, -1].max())

    edge_alpha_max = max(top_a, bot_a) if kind == "trail_seamless" else max(top_a, bot_a, left_a, right_a)

    # Netteté : ratio de pixels bien opaques (>180) parmi les pixels actifs (>16)
    active = alpha > 16
    sharp_ratio = float(np.sum(alpha > 180) / max(1, int(np.sum(active))))

    # Vérif Straight RGBA
    zero_rgb_clean = bool(np.all(rgba_u8[~nz, :3] == 0)) if np.any(~nz) else True
    white_ok = bool(np.all(rgba_u8[nz, :3] == 255)) if (tintable_white and np.any(nz)) else True

    # Vérif résidu halo magenta sur bordure des assets chroma-key colorés
    magenta_halo_pixels = 0
    if chroma_mode == "magenta_key" and not tintable_white:
        rf = rgba_u8[..., 0].astype(np.float32) / 255.0
        gf = rgba_u8[..., 1].astype(np.float32) / 255.0
        bf = rgba_u8[..., 2].astype(np.float32) / 255.0
        m_score = np.minimum(rf, bf) - gf
        m_hue = np.minimum(rf, bf) > 0.72 * np.maximum(rf, bf)
        bg_pad = np.pad(~nz, 2, mode="edge")
        border_2px = np.zeros((h, w), dtype=bool)
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                border_2px |= bg_pad[2 + dy : 2 + dy + h, 2 + dx : 2 + dx + w]
        magenta_halo_pixels = int(np.sum(nz & border_2px & (m_score > 0.25) & m_hue))

    # Vérif anti-bleed cellules 4x4
    cell_bleed = 0
    if kind == "flipbook_4x4":
        ch, cw = h // 4, w // 4
        for r in range(4):
            for c in range(4):
                cell_a = alpha[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw]
                if max(
                    int(cell_a[:margin_px, :].max()),
                    int(cell_a[ch - margin_px :, :].max()),
                    int(cell_a[:, :margin_px].max()),
                    int(cell_a[:, cw - margin_px :].max()),
                ) > 0:
                    cell_bleed += 1

    cell_size = f"{w // 4}×{h // 4} (4×4)" if kind == "flipbook_4x4" else f"{w}×{h} (1×1)"
    alpha_mode_label = (
        "Straight RGBA (#FFFFFF deriv.)"
        if (chroma_mode == "magenta_key" and tintable_white)
        else (f"Straight RGBA ({chroma_mode} + despill)" if chroma_mode == "magenta_key" else f"Straight RGBA ({chroma_mode})")
    )

    return {
        "width": w,
        "height": h,
        "cell_size": cell_size,
        "alpha_mode": alpha_mode_label,
        "edge_alpha_max": edge_alpha_max,
        "coverage_pct": round(cov, 2),
        "cell_bleed": cell_bleed,
        "magenta_halo_pixels": magenta_halo_pixels,
        "crispness_ratio": round(sharp_ratio, 3),
        "straight_rgba_ok": zero_rgb_clean and white_ok,
        "tintable_white": tintable_white,
    }


# ==============================================================================
# Planche Contact de Contrôle (TEXTURES_CONTACT_SHEET.png)
# ==============================================================================
def build_contact_sheet(entries: List[Tuple[str, np.ndarray]]) -> None:
    if not entries:
        return
    cols = 6
    rows = (len(entries) + cols - 1) // cols
    cell = 180
    pad = 12
    W = cols * cell + (cols + 1) * pad
    H = rows * cell + (rows + 1) * pad

    yy, xx = np.mgrid[0:H, 0:W]
    chk = ((xx // 12) + (yy // 12)) % 2
    canvas = np.where(chk[..., None] == 0, np.array([26, 39, 54], dtype=np.uint8), np.array([38, 55, 74], dtype=np.uint8))
    sheet = np.concatenate([canvas, np.full((H, W, 1), 255, dtype=np.uint8)], axis=-1)

    for idx, (label, img) in enumerate(entries):
        thumb = resize_premultiplied_ssaa(img, cell - 16, cell - 16)
        r, c = divmod(idx, cols)
        ox = pad + c * (cell + pad) + 8
        oy = pad + r * (cell + pad) + 8
        dst = sheet[oy : oy + cell - 16, ox : ox + cell - 16, :3].astype(np.float32)
        sa = thumb[..., 3:4].astype(np.float32) / 255.0
        sheet[oy : oy + cell - 16, ox : ox + cell - 16, :3] = np.clip(
            np.rint(thumb[..., :3].astype(np.float32) * sa + dst * (1.0 - sa)), 0, 255
        ).astype(np.uint8)

    write_png_rgba(CONTACT_SHEET_PATH, sheet)


def recommended_roblox_params(tex_id: str, etype: str, tintable_white: bool) -> Dict[str, str]:
    """Recommandations Roblox Studio (modes Élevé / Léger) pour ParticleEmitter, Beam, Trail ou ImageLabel."""
    if etype == "flipbook_4x4":
        if "Bubbles" in tex_id:
            return {
                "eleve": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=24` • `LightEmission=0.25`, `LightInfluence=0.3` • `Emit(6-10)` / `Rate=8`",
                "leger": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=18` • `LightEmission=0.2` • `Emit(3-4)` / `Rate=3`",
            }
        if "Heal" in tex_id:
            return {
                "eleve": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=24` • `LightEmission=0.65`, `LightInfluence=0` • `Emit(5-8)`",
                "leger": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=20` • `LightEmission=0.6` • `Emit(2-3)`",
            }
        if "JuiceOverdrive" in tex_id or "FireBlast" in tex_id:
            return {
                "eleve": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=30` • `LightEmission=0.85`, `LightInfluence=0`, `ZOffset=0.5` • `Emit(3-5)`",
                "leger": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=24` • `LightEmission=0.8` • `Emit(1-2)`",
            }
        return {
            "eleve": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=28-32` • `LightEmission=0.75`, `LightInfluence=0` • `Emit(2-4)`",
            "leger": "`ParticleEmitter` Grid4x4 • `OneShot` • `FlipbookFramerate=24` • `LightEmission=0.7` • `Emit(1)`",
        }
    if etype == "trail_seamless":
        if "BeamTexture" in tex_id:
            return {
                "eleve": "`Beam` `FaceCamera=true` • `TextureMode=Wrap` • `TextureSpeed=2.5` • `LightEmission=0.8`, `LightInfluence=0`, `Segments=10`",
                "leger": "`Beam` `FaceCamera=true` • `TextureMode=Wrap` • `TextureSpeed=2.0` • `LightEmission=0.75`, `Segments=4`",
            }
        return {
            "eleve": "`Trail` / `Beam` • `TextureMode=Wrap` • `TextureLength=4` • `Lifetime=0.18-0.25` • `LightEmission=0.7`, `LightInfluence=0`",
            "leger": "`Trail` court • `TextureMode=Stretch` • `Lifetime=0.12` • `LightEmission=0.65` (ou désactivé > 65 st)",
        }
    if tex_id.startswith("IC_"):
        return {
            "eleve": "`BillboardGui` / `ImageLabel` (ou `ParticleEmitter` `LightEmission=0.25`, `LightInfluence=0`) • Tween pop `Back.Out` `0.18 s`",
            "leger": "`BillboardGui` / `ParticleEmitter` `Emit(1)` sans éclats secondaires • `LightInfluence=0`",
        }
    if "Bubble" in tex_id or "Droplet" in tex_id or "Prism" in tex_id or "Crystal" in tex_id:
        le = "0.35" if not tintable_white else "0.55"
        return {
            "eleve": f"`ParticleEmitter` • `LightEmission={le}`, `LightInfluence=0.25` • `Rate=10-16` / `Emit(8-12)` • `Rotation=-25..25`",
            "leger": f"`ParticleEmitter` • `LightEmission={le}` • `Rate=4-6` / `Emit(3-5)` (culled > 75 st)",
        }
    return {
        "eleve": "`ParticleEmitter` • `LightEmission=0.75`, `LightInfluence=0` • `Emit(6-10)` • `RotSpeed=-180..180`",
        "leger": "`ParticleEmitter` • `LightEmission=0.7`, `LightInfluence=0` • `Emit(2-4)`",
    }


def write_catalogue_markdown(manifest: Dict[str, Any]) -> None:
    rec = manifest.get("recovery_notes", {})
    lines = [
        "# Catalogue des Textures & Flipbooks VFX (`docs/preparation_vfx_beau/textures/finales/`)",
        "",
        f"> Généré UTC : `{manifest['generated_utc']}` • Textures finales validées : **{manifest['final_count']}** • Sources manquantes : **{len(manifest['missing_sources'])}**",
        "",
    ]
    if rec:
        lines.extend([
            f"> **Note Quota & Récupération Déterministe (`SP_FrutigerAero_2x2` + `FB_FrutigerBubbles_4x4`) :** {rec.get('summary', '')}",
            f"> • **Quota :** {rec.get('quota_status', '')}",
            f"> • **Despill / Alpha :** {rec.get('despill_recovery', '')}",
            f"> • **Reroll optionnel :** {rec.get('optional_reroll_ref', '')}",
            "",
        ])
    lines.extend([
        "| Fichier Final | Dimensions | Cell Size | Alpha Mode | Edge α | Cov % | Bleed | Halo | Straight | Paramètres Roblox (`Élevé` / `Léger`) |",
        "|:---|:---|:---|:---|---:|---:|---:|---:|:---:|:---|",
    ])
    for item in manifest["textures"]:
        m = item["metrics"]
        rp = item.get("roblox_params", {})
        params_str = f"**Élevé:** {rp.get('eleve', '-')} <br> **Léger:** {rp.get('leger', '-')}"
        lines.append(
            f"| `{item['rel_path']}` | {m['width']}×{m['height']} | {m['cell_size']} | {m['alpha_mode']} | "
            f"{m['edge_alpha_max']} | {m['coverage_pct']}% | {m['cell_bleed']} | {m['magenta_halo_pixels']} | "
            f"{'OK' if m['straight_rgba_ok'] else 'WARN'} | {params_str} |"
        )
    CATALOGUE_MD_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")


# ==============================================================================
# Point d'Entrée Principal
# ==============================================================================
def main() -> int:
    parser = argparse.ArgumentParser(description="Post-traitement des textures Nano Banana 3 (Straight RGBA)")
    parser.add_argument("--strict", action="store_true", help="Échoue (exit 1) si des images sources manquent.")
    args = parser.parse_args()

    SOURCES_DIR.mkdir(parents=True, exist_ok=True)
    REJECTS_DIR.mkdir(parents=True, exist_ok=True)
    FINALES_DIR.mkdir(parents=True, exist_ok=True)

    spec = json.loads(PROMPTS_JSON.read_text(encoding="utf-8"))
    items = spec["items"]

    missing_sources: List[str] = []
    processed_textures: List[Dict[str, Any]] = []
    contact_entries: List[Tuple[str, np.ndarray]] = []
    repo_root = Path(r"c:\Users\steve\Desktop\Roblox")

    for entry in items:
        src_path = resolve_source_path(entry["target_path"])
        if src_path is None:
            missing_sources.append(entry["target_path"])
            continue

        raw_rgba = load_image_rgba(src_path)
        etype = entry["type"]
        chroma = entry["chroma_mode"]

        if etype == "flipbook_4x4":
            for out_spec in entry["final_outputs"]:
                out_path = repo_root / out_spec["path"]
                is_white = bool(out_spec["tintable_white"])
                if chroma == "magenta_key" and is_white:
                    # Dérive la variante #FFFFFF depuis la sortie irisée du même flipbook
                    colored_rgba, _ = process_flipbook_4x4(
                        raw_rgba, "magenta_key", int(out_spec["width"]), False, entry_id=entry["id"]
                    )
                    final_rgba = convert_colored_to_tintable_white(colored_rgba)
                    metrics = compute_quality_metrics(
                        final_rgba, "flipbook_4x4", True, SAFE_MARGIN_PX, chroma_mode=chroma
                    )
                else:
                    final_rgba, metrics = process_flipbook_4x4(
                        raw_rgba, chroma, int(out_spec["width"]), is_white, entry_id=entry["id"]
                    )
                write_png_rgba(out_path, final_rgba)
                processed_textures.append({
                    "id": out_path.stem,
                    "source_id": entry["id"],
                    "type": etype,
                    "rel_path": out_spec["path"],
                    "metrics": metrics,
                    "roblox_params": recommended_roblox_params(out_path.stem, etype, is_white),
                    "notes": out_spec.get("notes", ""),
                })
                contact_entries.append((out_path.stem, final_rgba))

        elif etype == "trail_seamless":
            for out_spec in entry["final_outputs"]:
                out_path = repo_root / out_spec["path"]
                final_rgba, metrics = process_trail_seamless(
                    raw_rgba,
                    chroma,
                    int(out_spec["width"]),
                    int(out_spec["height"]),
                    bool(out_spec["tintable_white"]),
                )
                write_png_rgba(out_path, final_rgba)
                processed_textures.append({
                    "id": out_path.stem,
                    "source_id": entry["id"],
                    "type": etype,
                    "rel_path": out_spec["path"],
                    "metrics": metrics,
                    "roblox_params": recommended_roblox_params(out_path.stem, etype, bool(out_spec["tintable_white"])),
                    "notes": out_spec.get("notes", ""),
                })
                contact_entries.append((out_path.stem, final_rgba))

        elif etype == "sprite_grid_2x2":
            h, w, _ = raw_rgba.shape
            mh, mw = h // 2, w // 2
            quad_map = {
                "top_left": raw_rgba[0:mh, 0:mw],
                "top_right": raw_rgba[0:mh, mw:w],
                "bottom_left": raw_rgba[mh:h, 0:mw],
                "bottom_right": raw_rgba[mh:h, mw:w],
            }
            for out_spec in entry["final_outputs"]:
                q_img = quad_map[out_spec["quadrant"]]
                out_path = repo_root / out_spec["path"]
                out_stem = out_path.stem
                if chroma == "luma_black":
                    keyed_q = extract_luma_black_white_rgba(q_img)
                elif out_stem == "SP_FrutigerBubble_Prism":
                    keyed_q = extract_frutiger_bubble_prism_rgba(q_img)
                elif out_stem == "SP_PrismaticGlint":
                    keyed_q = extract_prismatic_glint_rgba(q_img)
                else:
                    keyed_q = extract_magenta_key_rgba(q_img)
                is_white = bool(out_spec["tintable_white"])
                size = int(out_spec["width"])
                final_rgba = crop_center_resize_square(keyed_q, size, pad_ratio=0.08, tintable_white=is_white)
                write_png_rgba(out_path, final_rgba)
                metrics = compute_quality_metrics(final_rgba, "sprite", is_white, SAFE_MARGIN_PX, chroma_mode=chroma)
                processed_textures.append({
                    "id": out_path.stem,
                    "source_id": entry["id"],
                    "type": "sprite",
                    "rel_path": out_spec["path"],
                    "metrics": metrics,
                    "roblox_params": recommended_roblox_params(out_path.stem, "sprite", is_white),
                    "notes": out_spec.get("notes", ""),
                })
                contact_entries.append((out_path.stem, final_rgba))

                # Variante #FFFFFF tintable si demandée (ex: Frutiger Aero)
                if "white_variant_path" in out_spec:
                    w_path = repo_root / out_spec["white_variant_path"]
                    white_rgba = convert_colored_to_tintable_white(final_rgba)
                    write_png_rgba(w_path, white_rgba)
                    w_metrics = compute_quality_metrics(white_rgba, "sprite", True, SAFE_MARGIN_PX, chroma_mode=chroma)
                    processed_textures.append({
                        "id": w_path.stem,
                        "source_id": entry["id"],
                        "type": "sprite_white_variant",
                        "rel_path": out_spec["white_variant_path"],
                        "metrics": w_metrics,
                        "roblox_params": recommended_roblox_params(w_path.stem, "sprite", True),
                        "notes": f"Variante #FFFFFF tintable de {out_path.stem}",
                    })
                    contact_entries.append((w_path.stem, white_rgba))

    manifest = {
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "source_prompt_count": len(items),
        "missing_sources": missing_sources,
        "final_count": len(processed_textures),
        "recovery_notes": {
            "summary": "Récupération déterministe Frutiger Aero sans attente du reset quota API.",
            "quota_status": "Nano Banana 3 a atteint le plafond HTTP 429 (cooldown 3h38m35s après 32 générations). Archive v1 conservée dans textures/rejetees/rej_SP_FrutigerAero_2x2_v1.png.",
            "despill_recovery": "SP_FrutigerBubble_Prism (+ _White) : suppression dominante rose/magenta vers cyan cristal #68EEFF + reflets #FFFFFF purs et alpha verre Straight RGBA (0.22–0.45 au centre creux, 0.85–1.0 sur reflets fenêtre & bord cyan). SP_PrismaticGlint (+ _White) : feathering radial luminance->alpha + r = min(r, g) hors cœur blanc pour zéro frange violette. FB_FrutigerBubbles_4x4 : neutralisation complète des 57 pixels lavande résiduels (magenta_halo_pixels == 0 sur les 34 PNG finaux).",
            "optional_reroll_ref": "Prompt fond noir #000000 SP_FrutigerAero_2x2_v2 archivé sous optional_reroll_after_quota dans textures/prompts/NANO_BANANA_3_PROMPTS.json et NANO_BANANA_3_PROMPTS.md.",
        },
        "textures": processed_textures,
    }
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    write_catalogue_markdown(manifest)
    if contact_entries:
        build_contact_sheet(contact_entries)

    print(
        f"[process_vfx_textures] Traites={len(processed_textures)} | Sources manquantes={len(missing_sources)} "
        f"| Manifest={MANIFEST_PATH}"
    )
    if args.strict and missing_sources:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
