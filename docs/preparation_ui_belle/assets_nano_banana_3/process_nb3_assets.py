"""
Extraction chirurgicale RGBA, détourage anti-frange, normalisation et planches contact
pour les 14 planches Nano Banana 3 (+ 6 portraits fallback temporaires suite quota HTTP 429).
Exécution :
  "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python process_nb3_assets.py
"""
from __future__ import annotations

import json
import struct
import zlib
from collections import deque
from pathlib import Path
from typing import Dict, List, Tuple

import bpy
import numpy as np

ROOT = Path(r"c:\Users\steve\Desktop\Roblox\docs\preparation_ui_belle")
NB3_DIR = ROOT / "assets_nano_banana_3"
RAW_DIR = NB3_DIR / "sources_raw"
FIN_DIR = NB3_DIR / "finaux"
SHEETS_DIR = FIN_DIR / "contact_sheets"
FB_DIR = ROOT / "copies_reference" / "fallback_sources"


def read_rgba(path: Path) -> np.ndarray:
    img = bpy.data.images.load(str(path), check_existing=False)
    img.colorspace_settings.name = "Non-Color"
    w, h = img.size[0], img.size[1]
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    return np.flipud(np.clip(px * 255.0 + 0.5, 0, 255).astype(np.uint8))


def write_png_rgba(path: Path, rgba: np.ndarray) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    h, w, c = rgba.shape
    assert c == 4 and rgba.dtype == np.uint8
    raw = np.concatenate([np.zeros((h, 1), dtype=np.uint8), rgba.reshape(h, w * 4)], axis=1).tobytes()

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def dilate(mask: np.ndarray, radius: int = 1) -> np.ndarray:
    out = mask.copy()
    for _ in range(radius):
        p = np.pad(out, 1, mode="edge")
        out = (
            p[0:-2, 0:-2] | p[0:-2, 1:-1] | p[0:-2, 2:]
            | p[1:-1, 0:-2] | p[1:-1, 1:-1] | p[1:-1, 2:]
            | p[2:, 0:-2] | p[2:, 1:-1] | p[2:, 2:]
        )
    return out


def remove_small_specks(alpha: np.ndarray, min_pixels: int = 20) -> np.ndarray:
    h, w = alpha.shape
    fg = alpha > 24
    vis = np.zeros((h, w), dtype=bool)
    out = alpha.copy()
    ys, xs = np.nonzero(fg)
    for y0, x0 in zip(ys.tolist(), xs.tolist()):
        if vis[y0, x0]:
            continue
        q = deque([(y0, x0)])
        vis[y0, x0] = True
        pts = [(y0, x0)]
        while q:
            y, x = q.popleft()
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and fg[ny, nx] and not vis[ny, nx]:
                    vis[ny, nx] = True
                    q.append((ny, nx))
                    pts.append((ny, nx))
        if len(pts) < min_pixels:
            for py, px in pts:
                out[py, px] = 0
    return out


def chroma_key_magenta(
    cell_rgba: np.ndarray,
    allow_interior_holes: bool = False,
    protect_pink: bool = False,
    min_speck_pixels: int = 24,
) -> np.ndarray:
    rgb = cell_rgba[:, :, :3].astype(np.float32) / 255.0
    h, w, _ = rgb.shape
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]

    # Pure magenta score: high R & B, low G, balanced R/B
    mag_score = np.minimum(r, b) - g - 0.25 * np.abs(r - b)

    if protect_pink:
        is_bg_cand = (mag_score > 0.32) & (r > 0.56) & (b > 0.56) & (g < 0.42)
    else:
        is_bg_cand = (mag_score > 0.22) & (r > 0.45) & (b > 0.45) & (g < 0.52)

    bg = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()

    # Seed from all 4 borders
    for x in range(w):
        if is_bg_cand[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x] and not bg[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg_cand[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_bg_cand[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))

    if allow_interior_holes:
        pure_mag = (mag_score > 0.52) & (r > 0.78) & (b > 0.78) & (g < 0.20)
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

    fringe_2 = dilate(bg, 2) & (~bg)
    fringe_1 = dilate(bg, 1) & (~bg)

    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    fringe_alpha = np.clip((0.32 - mag_score) / 0.26, 0.0, 1.0)
    alpha = np.where(fringe_2 & (mag_score > 0.06), np.minimum(alpha, fringe_alpha), alpha)
    alpha = np.where(fringe_1 & (mag_score > 0.22), 0.0, alpha)

    # Despill magenta strictly on outer fringe
    out_rgb = rgb.copy()
    despill = fringe_2 & (alpha > 0.0) & (mag_score > 0.04)
    cap_rb = np.maximum(g, 0.08) + (0.28 if protect_pink else 0.08)
    new_r = np.minimum(r, cap_rb)
    new_b = np.minimum(b, cap_rb)
    blend = np.clip((mag_score - 0.02) * 3.2, 0.0, 1.0)
    out_rgb[..., 0] = np.where(despill, r * (1.0 - blend) + new_r * blend, r)
    out_rgb[..., 2] = np.where(despill, b * (1.0 - blend) + new_b * blend, b)

    a_u8 = np.clip(alpha * 255.0 + 0.5, 0, 255).astype(np.uint8)
    a_u8[a_u8 < 18] = 0
    a_u8 = remove_small_specks(a_u8, min_pixels=min_speck_pixels)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., :3] = np.clip(out_rgb * 255.0 + 0.5, 0, 255).astype(np.uint8)
    out[..., 3] = a_u8
    out[a_u8 == 0] = 0
    return out


def extract_translucent_on_magenta(cell_rgba: np.ndarray, mode: str) -> np.ndarray:
    """Pour bulles Frutiger Aero ou sunburst doré sur fond #FF00FF : unmix doux conservant la lueur."""
    rgb = cell_rgba[:, :, :3].astype(np.float32) / 255.0
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]

    if mode == "sunburst":
        # Background is (1, 0, 1). Foreground is warm yellow/white (R~1, G~0.75-1.0, B~0.3-1.0).
        # Specifically G is 0 in pure magenta and >0 in glow!
        # Also dist from magenta:
        mag_dist = np.sqrt((1.0 - r) ** 2 + g ** 2 + (1.0 - b) ** 2) / 1.414
        # Smooth alpha based on green channel & brightness
        alpha = np.clip(g * 1.18 + np.maximum(0.0, mag_dist - 0.12) * 0.4, 0.0, 1.0)
        alpha = np.where(g < 0.06, 0.0, alpha)
        # Reconstruct warm golden-cream glow (no pink!)
        fg_r = np.ones_like(r)
        fg_g = np.clip(0.76 + 0.24 * (g / np.maximum(alpha, 0.05)), 0.72, 1.0)
        fg_b = np.clip(0.32 + 0.55 * (g ** 1.4), 0.25, 0.95)
        out_rgb = np.stack([fg_r, fg_g, fg_b], axis=-1)
    else:  # bubbles
        # Pure magenta background has G ~ 0. Foreground bubbles have white/cyan/iridescent rim (G > 0.08 or B/R shift)
        mag_score = np.minimum(r, b) - g
        # Outer non-bubble background via BFS
        is_pure_bg = (mag_score > 0.60) & (g < 0.10)
        # Alpha = how much green/aqua/white is present compared to pure magenta
        alpha = np.clip((0.88 - mag_score) / 0.75, 0.0, 1.0)
        alpha = np.where(is_pure_bg, 0.0, alpha)
        # Clean iridescent aqua/white color without magenta cast
        fg_r = np.clip(g * 0.92 + 0.08, 0.0, 1.0)
        fg_g = np.clip(g * 1.05 + 0.10, 0.0, 1.0)
        fg_b = np.clip(np.maximum(g, b * 0.85) + 0.12, 0.0, 1.0)
        out_rgb = np.stack([fg_r, fg_g, fg_b], axis=-1)

    a_u8 = np.clip(alpha * 255.0 + 0.5, 0, 255).astype(np.uint8)
    a_u8[a_u8 < 10] = 0
    out = np.zeros_like(cell_rgba)
    out[..., :3] = np.clip(out_rgb * 255.0 + 0.5, 0, 255).astype(np.uint8)
    out[..., 3] = a_u8
    out[a_u8 == 0] = 0
    return out


def chroma_key_dark_slate(cell_rgba: np.ndarray) -> np.ndarray:
    """Détoure un fond sombre studio (#182636 -> #2C3F54) incl. ombre douce au sol autour du tertre."""
    rgb = cell_rgba[:, :, :3].astype(np.float32) / 255.0
    h, w, _ = rgb.shape
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    # Le fond studio est bleu-gris froid (B >= R + 0.04, saturation faible-moyenne, luminance sombre < 0.36)
    # Alors que le tertre brun est chaud (R > B) et la plante est verte/rose/violette saturée!
    is_cool_slate = (b > r + 0.025) & (r < 0.28) & (g < 0.34) & (b < 0.42)
    # Pour TruffeRoi (violet), protéger si R et B sont tous deux élevés ou saturés violets
    is_purple_fg = (r > 0.25) & (b > 0.35) & (g < r - 0.02)
    is_bg = is_cool_slate & (~is_purple_fg)

    bg = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()
    for x in range(w):
        if is_bg[0, x]:
            bg[0, x] = True
            q.append((0, x))
        if is_bg[h - 1, x] and not bg[h - 1, x]:
            bg[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg[y, 0] and not bg[y, 0]:
            bg[y, 0] = True
            q.append((y, 0))
        if is_bg[y, w - 1] and not bg[y, w - 1]:
            bg[y, w - 1] = True
            q.append((y, w - 1))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_bg[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    fringe = dilate(bg, 2) & (~bg)
    alpha = np.where(bg, 0.0, 1.0).astype(np.float32)
    alpha = np.where(fringe & is_cool_slate, 0.25, alpha)
    a_u8 = np.clip(alpha * 255.0 + 0.5, 0, 255).astype(np.uint8)
    a_u8[a_u8 < 25] = 0
    a_u8 = remove_small_specks(a_u8, 60)
    out = np.zeros_like(cell_rgba)
    out[..., :3] = cell_rgba[..., :3]
    out[..., 3] = a_u8
    out[a_u8 == 0] = 0
    return out


def lanczos_resize(rgba: np.ndarray, dst_w: int, dst_h: int) -> np.ndarray:
    src_h, src_w, _ = rgba.shape
    f = rgba.astype(np.float32) / 255.0
    a = f[..., 3:4]
    pre = np.concatenate([f[..., :3] * a, a], axis=2)

    def weights(s_len: int, d_len: int):
        scale = s_len / d_len
        sup = 3.0 * max(1.0, scale)
        centers = (np.arange(d_len, dtype=np.float64) + 0.5) * scale - 0.5
        left = np.floor(centers - sup).astype(np.int32)
        taps = int(np.ceil(2 * sup)) + 2
        raw = left[:, None] + np.arange(taps, dtype=np.int32)[None, :]
        idx = np.clip(raw, 0, s_len - 1)
        x = (raw - centers[:, None]) / max(1.0, scale)
        w = np.where((np.abs(x) < 3.0) & (raw >= 0) & (raw < s_len), np.sinc(x) * np.sinc(x / 3.0), 0.0)
        w /= np.maximum(w.sum(axis=1, keepdims=True), 1e-8)
        return idx, w.astype(np.float32)

    ix, wx = weights(src_w, dst_w)
    tmp = np.einsum("hjkc,jk->hjc", pre[:, ix, :], wx)
    iy, wy = weights(src_h, dst_h)
    out = np.einsum("ikwc,ik->iwc", tmp[iy, :, :], wy)

    oa = np.clip(out[..., 3:4], 0.0, 1.0)
    orgb = np.where(oa > 1e-4, np.clip(out[..., :3] / np.maximum(oa, 1e-4), 0.0, 1.0), 0.0)
    res = np.zeros((dst_h, dst_w, 4), dtype=np.uint8)
    res[..., :3] = np.clip(orgb * 255.0 + 0.5, 0, 255).astype(np.uint8)
    res[..., 3] = np.clip(oa[..., 0] * 255.0 + 0.5, 0, 255).astype(np.uint8)
    res[res[..., 3] == 0] = 0
    return res


def fit_and_resize(rgba: np.ndarray, dst_w: int, dst_h: int, pad_ratio: float = 0.06, stretch_to_fill: bool = False) -> np.ndarray:
    ys, xs = np.nonzero(rgba[..., 3] > 18)
    if len(ys) == 0:
        raise RuntimeError("Empty cutout!")
    crop = rgba[int(ys.min()) : int(ys.max()) + 1, int(xs.min()) : int(xs.max()) + 1]
    ch, cw = crop.shape[:2]

    if stretch_to_fill:
        in_w = max(1, int(round(dst_w * (1.0 - 2.0 * pad_ratio))))
        in_h = max(1, int(round(dst_h * (1.0 - 2.0 * pad_ratio))))
        resized = lanczos_resize(crop, in_w, in_h)
        canvas = np.zeros((dst_h, dst_w, 4), dtype=np.uint8)
        ox = (dst_w - in_w) // 2
        oy = (dst_h - in_h) // 2
        canvas[oy : oy + in_h, ox : ox + in_w] = resized
        return canvas

    scale = min((dst_w * (1.0 - 2.0 * pad_ratio)) / cw, (dst_h * (1.0 - 2.0 * pad_ratio)) / ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = lanczos_resize(crop, nw, nh)
    canvas = np.zeros((dst_h, dst_w, 4), dtype=np.uint8)
    ox = (dst_w - nw) // 2
    oy = (dst_h - nh) // 2
    canvas[oy : oy + nh, ox : ox + nw] = resized
    return canvas


def shift_hue_red(rgba: np.ndarray) -> np.ndarray:
    """Dérive Btn_GW2_Red proprement depuis Btn_GW2_Green en gardant bordures sombres & reflets."""
    out = rgba.copy()
    f = out[..., :3].astype(np.float32) / 255.0
    r, g, b = f[..., 0], f[..., 1], f[..., 2]
    # Where green dominates, swap/remap toward rich coral-red #D04448
    is_green = (g > r + 0.08) & (g > b + 0.08)
    nr = np.where(is_green, np.clip(g * 1.05 + 0.05, 0.0, 1.0), r)
    ng = np.where(is_green, np.clip(r * 0.85, 0.0, 1.0), g)
    nb = np.where(is_green, np.clip(b * 0.90 + 0.04, 0.0, 1.0), b)
    out[..., :3] = (np.stack([nr, ng, nb], axis=-1) * 255.0 + 0.5).astype(np.uint8)
    out[out[..., 3] == 0] = 0
    return out


def make_contact_sheet(items: List[Tuple[str, np.ndarray]], out_path: Path, cols: int = 4) -> None:
    cell = 180
    pad = 12
    rows = (len(items) + cols - 1) // cols
    W = pad + cols * (cell + pad)
    H = pad + rows * (cell + pad)
    yy, xx = np.mgrid[0:H, 0:W]
    chk = ((xx // 14) + (yy // 14)) % 2
    bg = np.where(chk[..., None] == 0, np.array([26, 40, 56], dtype=np.uint8), np.array([38, 56, 76], dtype=np.uint8))
    sheet = np.concatenate([bg, np.full((H, W, 1), 255, dtype=np.uint8)], axis=-1)
    for idx, (name, img) in enumerate(items):
        ih, iw = img.shape[:2]
        sc = min((cell - 12) / iw, (cell - 12) / ih)
        nw, nh = max(1, int(iw * sc)), max(1, int(ih * sc))
        sub = lanczos_resize(img, nw, nh)
        r_i, c_i = divmod(idx, cols)
        ox = pad + c_i * (cell + pad) + (cell - nw) // 2
        oy = pad + r_i * (cell + pad) + (cell - nh) // 2
        dst = sheet[oy : oy + nh, ox : ox + nw, :3].astype(np.float32)
        a = sub[..., 3:4].astype(np.float32) / 255.0
        sheet[oy : oy + nh, ox : ox + nw, :3] = (sub[..., :3].astype(np.float32) * a + dst * (1.0 - a)).astype(np.uint8)
    write_png_rgba(out_path, sheet)


def split_cells(img: np.ndarray, cols: int, rows: int) -> List[np.ndarray]:
    h, w = img.shape[:2]
    cw, ch = w // cols, h // rows
    out = []
    for r_i in range(rows):
        for c_i in range(cols):
            # small 4px inset from grid boundary to avoid any neighbor bleed
            y0 = max(0, r_i * ch + 4)
            y1 = min(h, (r_i + 1) * ch - 4)
            x0 = max(0, c_i * cw + 4)
            x1 = min(w, (c_i + 1) * cw - 4)
            out.append(img[y0:y1, x0:x1])
    return out


def main() -> None:
    manifest: Dict[str, dict] = {}
    sheets_spec = [
        ("nb3_grid_frames_panels.png", 2, 2, [
            ("frames/Panel_GW2_Steel.png", (256, 256), "normal", False, False, 0.03, False),
            ("frames/Panel_GW2_Inset.png", (256, 256), "normal", False, False, 0.03, False),
            ("frames/Slot_GW2_Gold.png", (256, 256), "normal", False, False, 0.03, False),
            ("frames/WoodPlank_GW2.png", (512, 144), "normal", False, False, 0.03, False),
        ]),
        ("nb3_grid_buttons_cta.png", 2, 2, [
            ("frames/Btn_GW2_Green.png", (512, 160), "normal", False, False, 0.03, False),
            ("frames/Btn_GW2_Gold.png", (512, 160), "normal", False, False, 0.03, False),
            ("frames/Btn_GW2_Slate.png", (512, 160), "normal", False, False, 0.03, False),
            ("frames/Btn_GW2_Close.png", (160, 160), "normal", False, False, 0.03, False),
        ]),
        ("nb3_grid_hud_resources.png", 3, 2, [
            ("icons/Icon_BrainCash.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_OrganParts.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_VieJardin.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_Vague.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_CoupDeJus.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_CapsuleRare.png", (256, 256), "normal", False, True, 0.06, False),
        ]),
        ("nb3_grid_hud_nav_tools.png", 3, 2, [
            ("icons/Icon_Hud_Labo.png", (256, 256), "normal", False, True, 0.06, False),
            ("icons/Icon_Hud_Shop.png", (256, 256), "normal", True, False, 0.06, False),
            ("icons/Icon_Hud_Bonus.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_Hud_Quetes_Codex.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_Tool_Pelle.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_Tool_Arrosoir.png", (256, 256), "normal", True, False, 0.06, False),
        ]),
        ("nb3_grid_organs_6.png", 3, 2, [
            ("cards_badges/Icon_Organ_Hat.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Icon_Organ_Head.png", (256, 256), "normal", True, True, 0.06, False),
            ("cards_badges/Icon_Organ_Stem.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Icon_Organ_Limbs.png", (256, 256), "normal", True, False, 0.06, False),
            ("cards_badges/Icon_Organ_Core.png", (256, 256), "normal", False, True, 0.06, False),
            ("cards_badges/Icon_Organ_Base.png", (256, 256), "normal", True, False, 0.06, False),
        ]),
        ("nb3_grid_elements_5_plus_orb.png", 3, 2, [
            ("cards_badges/Icon_Elem_Feu.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Icon_Elem_Gel.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Icon_Elem_Acide.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Icon_Elem_Brainrot.png", (256, 256), "normal", False, True, 0.06, False),
            ("cards_badges/Icon_Elem_Neutre.png", (256, 256), "normal", False, False, 0.06, False),
            ("icons/Icon_OrbeSolaire.png", (256, 256), "normal", False, False, 0.06, False),
        ]),
        ("nb3_grid_rarities_6.png", 3, 2, [
            ("cards_badges/Badge_Rarity_Commun.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Badge_Rarity_Rare.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Badge_Rarity_Epique.png", (256, 256), "normal", False, True, 0.06, False),
            ("cards_badges/Badge_Rarity_Legendaire.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Badge_Rarity_Mythique.png", (256, 256), "normal", False, False, 0.06, False),
            ("cards_badges/Badge_Rarity_Brainrot.png", (256, 256), "normal", False, True, 0.06, False),
        ]),
        ("nb3_grid_future_boss_leagues.png", 3, 2, [
            ("cards_badges/Icon_Boss_Mondial.png", (256, 256), "normal", False, False, 0.05, False),
            ("cards_badges/Badge_League_Graine.png", (256, 256), "normal", False, False, 0.05, False),
            ("cards_badges/Badge_League_Or.png", (256, 256), "normal", False, False, 0.05, False),
            ("cards_badges/Badge_League_Brainrot.png", (256, 256), "normal", False, True, 0.05, False),
            ("cards_badges/Icon_Trophy_HybridContest.png", (256, 256), "normal", True, False, 0.05, False),
            ("frames/HoloPedestal_GW2.png", (256, 256), "normal", False, False, 0.04, False),
        ]),
        ("nb3_frutiger_aero_kit.png", 2, 2, [
            ("frutiger_aero/Panel_Frutiger_Glass.png", (256, 256), "normal", False, False, 0.03, False),
            ("frutiger_aero/Deco_Frutiger_Bubbles.png", (256, 256), "bubbles", False, False, 0.05, False),
            ("frutiger_aero/Btn_Frutiger_AquaPill.png", (512, 160), "normal", False, False, 0.03, False),
            ("frutiger_aero/Bg_Frutiger_CausticWater.png", (512, 512), "opaque_tile", False, False, 0.0, False),
        ]),
        ("nb3_ui_decors_leaves_sunburst.png", 2, 2, [
            ("frames/Deco_LeafSprig_GW2.png", (256, 256), "normal", False, False, 0.05, False),
            ("frames/Deco_Sunburst_GW2.png", (512, 512), "sunburst", False, False, 0.02, False),
            ("icons/Icon_Lock_Padlock.png", (256, 256), "normal", True, False, 0.06, False),
            ("frames/Deco_Ribbon_Badge.png", (512, 160), "normal", False, False, 0.04, False),
        ]),
        ("nb3_grid_portraits_plants_1.png", 3, 2, [
            ("portraits/plants/Portrait_TournesolSkibidi.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_PistoSigma.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_NoixGigaChad.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_MentheChill.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_AloeDocteur.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_PimentTurbo.png", (256, 256), "normal", False, False, 0.05, False),
        ]),
        ("nb3_grid_portraits_plants_2.png", 3, 2, [
            ("portraits/plants/Portrait_CactusTungTung.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_BambouSniper.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_OignonPleureur.png", (256, 256), "normal", False, True, 0.05, False),
            ("portraits/plants/Portrait_TrefleStonks.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_DioneeCroqueuse.png", (256, 256), "normal", False, True, 0.05, False),
            ("portraits/plants/Portrait_ChampiAcide.png", (256, 256), "normal", False, True, 0.05, False),
        ]),
        ("nb3_grid_portraits_plants_3.png", 3, 2, [
            ("portraits/plants/Portrait_CitrouilleBunker.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_OrchideeAimant.png", (256, 256), "normal", True, True, 0.05, False),
            ("portraits/plants/Portrait_MaisPopcorn.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_BombaBrainrot.png", (256, 256), "normal", False, True, 0.05, False),
            ("portraits/plants/Portrait_AnanasBass.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/plants/Portrait_LotusCristal.png", (256, 256), "normal", False, False, 0.05, False),
        ]),
        ("nb3_grid_portraits_zombies_6.png", 3, 2, [
            ("portraits/zombies/Portrait_ZombieBasique.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/zombies/Portrait_ZombieBouclier.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/zombies/Portrait_ZombieParkour.png", (256, 256), "normal", False, False, 0.05, False),
            ("portraits/zombies/Portrait_ZombieCatapulte.png", (256, 256), "normal", True, False, 0.05, False),
            ("portraits/zombies/Portrait_ZombieTitanChantier.png", (256, 256), "normal", True, False, 0.05, False),
            ("portraits/zombies/Portrait_ZombieBoss.png", (256, 256), "normal", False, True, 0.05, False),
        ]),
    ]

    groups: Dict[str, List[Tuple[str, np.ndarray]]] = {
        "frames": [],
        "icons": [],
        "cards_badges": [],
        "frutiger_aero": [],
        "portraits_plants": [],
        "portraits_zombies_weeds": [],
    }

    for fname, cols, rows, specs in sheets_spec:
        src_path = RAW_DIR / fname
        full = read_rgba(src_path)
        cells = split_cells(full, cols, rows)
        for (rel_out, (dw, dh), mode, holes, prot_pink, pad_r, stretch), cell in zip(specs, cells):
            if mode == "opaque_tile":
                # Crop inner rounded square (remove outer magenta corners cleanly)
                # Keep central 84% of cell and resize cleanly
                ch, cw = cell.shape[:2]
                m_x = int(cw * 0.14)
                m_y = int(ch * 0.14)
                inner = cell[m_y : ch - m_y, m_x : cw - m_x]
                inner[..., 3] = 255
                final = lanczos_resize(inner, dw, dh)
            elif mode in ("bubbles", "sunburst"):
                cut = extract_translucent_on_magenta(cell, mode)
                final = fit_and_resize(cut, dw, dh, pad_ratio=pad_r, stretch_to_fill=False)
            else:
                cut = chroma_key_magenta(cell, allow_interior_holes=holes, protect_pink=prot_pink)
                final = fit_and_resize(cut, dw, dh, pad_ratio=pad_r, stretch_to_fill=stretch)

            out_path = FIN_DIR / rel_out
            write_png_rgba(out_path, final)
            manifest[rel_out] = {
                "source": f"sources_raw/{fname}",
                "origin": "Nano Banana 3",
                "size": [dw, dh],
                "bytes": out_path.stat().st_size,
            }
            grp = rel_out.split("/")[0]
            if rel_out.startswith("portraits/plants"):
                grp = "portraits_plants"
            elif rel_out.startswith("portraits/"):
                grp = "portraits_zombies_weeds"
            groups[grp].append((rel_out, final))

            # Derived red CTA button cleanly from Btn_GW2_Green
            if rel_out == "frames/Btn_GW2_Green.png":
                red_btn = shift_hue_red(final)
                red_path = FIN_DIR / "frames/Btn_GW2_Red.png"
                write_png_rgba(red_path, red_btn)
                manifest["frames/Btn_GW2_Red.png"] = {
                    "source": "derived from Btn_GW2_Green.png (NB3)",
                    "origin": "Nano Banana 3 (recolor)",
                    "size": [dw, dh],
                    "bytes": red_path.stat().st_size,
                }
                groups["frames"].append(("frames/Btn_GW2_Red.png", red_btn))

    # Temporary fallback extraction for quota-blocked Sheet 14 (6 characters)
    fb_specs = [
        ("Paniquille.png", "portraits/weeds/Portrait_Weed_Paniquille.png", "slate", "Existing Nano Banana 3 render (fallback quota 429)"),
        ("PitiePousse.png", "portraits/weeds/Portrait_Weed_PitiePousse.png", "slate", "Existing Nano Banana 3 render (fallback quota 429)"),
        ("TruffeRoi.png", "portraits/weeds/Portrait_Weed_TruffeRoi.png", "slate", "Existing Nano Banana 3 render (fallback quota 429)"),
        ("Portrait_BananeGlissade.png", "portraits/plants/Portrait_BananeGlissade.png", "transparent_blend", "Blender 5.3 film_transparent render of kit (fallback quota 429)"),
        ("Portrait_RafflesiaToxique.png", "portraits/plants/Portrait_RafflesiaToxique.png", "transparent_blend", "Blender 5.3 film_transparent render of kit (fallback quota 429)"),
        ("Portrait_DragonfruitOmega.png", "portraits/plants/Portrait_DragonfruitOmega.png", "transparent_blend", "Blender 5.3 film_transparent render of kit (fallback quota 429)"),
    ]
    for src_name, rel_out, kind, origin_note in fb_specs:
        if kind == "transparent_blend":
            img = read_rgba(FIN_DIR / rel_out)
            final = fit_and_resize(img, 256, 256, pad_ratio=0.05)
        else:
            img = read_rgba(FB_DIR / src_name)
            cut = chroma_key_dark_slate(img)
            final = fit_and_resize(cut, 256, 256, pad_ratio=0.05)
        out_path = FIN_DIR / rel_out
        write_png_rgba(out_path, final)
        manifest[rel_out] = {
            "source": f"copies_reference/fallback_sources/{src_name}",
            "origin": origin_note,
            "size": [256, 256],
            "bytes": out_path.stat().st_size,
            "pending_nb3_sheet": "nb3_grid_portraits_plants_4.png",
        }
        grp = "portraits_plants" if "plants" in rel_out else "portraits_zombies_weeds"
        groups[grp].append((rel_out, final))

    # Build contact sheets
    for grp, items in groups.items():
        if items:
            make_contact_sheet(items, SHEETS_DIR / f"sheet_{grp}.png", cols=4)

    (FIN_DIR / "assets_manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"Extracted {len(manifest)} final PNG RGBA assets and {len(groups)} contact sheets!")


if __name__ == "__main__":
    main()
