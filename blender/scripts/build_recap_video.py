"""Constructeur de la vidéo récapitulative chapitrée M5 (Blender 5.3 VSE) + INDEX_TIMECODES.md.

Génère :
  1. `docs/previews/expansion_v1/BrainrotGarden_Expansion_Recap_Final.mp4` (1280x720, 30 fps, H264 + AAC)
  2. `docs/previews/expansion_v1/INDEX_TIMECODES.md` (index complet synchronisé à la seconde près)

Chaque frame porte le bandeau permanent R6 en haut de l'écran :
  <Nom> | <Type> | <Étape> | <Lot> | <MM:SS>
"""

from __future__ import annotations

import math
import os
import shutil
import sys
import time
import wave
from dataclasses import dataclass
from pathlib import Path

import bpy
import numpy as np

SCRIPTS_DIR = Path(__file__).resolve().parent
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

import preview_hud_overlay as hud  # noqa: E402

# Complète la police bitmap 5x7 pour tous les accents et symboles français
hud.FONT_5X7.update({
    "É": ("00010", "00100", "11111", "10000", "11110", "10000", "11111"),
    "È": ("01000", "00100", "11111", "10000", "11110", "10000", "11111"),
    "Ê": ("00100", "01010", "11111", "10000", "11110", "10000", "11111"),
    "À": ("01000", "00100", "01110", "10001", "11111", "10001", "10001"),
    "Ô": ("00100", "01010", "01110", "10001", "10001", "10001", "01110"),
    "Î": ("00100", "01010", "01110", "00100", "00100", "00100", "01110"),
    "Û": ("00100", "01010", "10001", "10001", "10001", "10001", "01110"),
    "Ç": ("01110", "10001", "10000", "10000", "10001", "01110", "00100"),
    "ç": ("00000", "01110", "10000", "10000", "10001", "01110", "00100"),
    "&": ("01100", "10010", "10100", "01000", "10101", "10010", "01101"),
    "!": ("00100", "00100", "00100", "00100", "00100", "00000", "00100"),
    "?": ("01110", "10001", "00001", "00110", "00100", "00000", "00100"),
    "×": ("00000", "10001", "01010", "00100", "01010", "10001", "00000"),
    "'": ("00100", "00100", "00000", "00000", "00000", "00000", "00000"),
    "’": ("00100", "00100", "00000", "00000", "00000", "00000", "00000"),
    "%": ("11001", "11010", "00010", "00100", "01000", "01011", "10011"),
    "•": ("00000", "00000", "01110", "01110", "01110", "00000", "00000"),
    "→": ("00000", "00100", "00010", "11111", "00010", "00100", "00000"),
    "<": ("00010", "00100", "01000", "10000", "01000", "00100", "00010"),
    ">": ("01000", "00100", "00010", "00001", "00010", "00100", "01000"),
    "–": ("00000", "00000", "00000", "11111", "00000", "00000", "00000"),
})

ROOT_DIR = Path(r"c:\Users\steve\Desktop\Roblox")
PREVIEWS_DIR = ROOT_DIR / "docs" / "previews" / "expansion_v1"
OUT_VIDEO = PREVIEWS_DIR / "BrainrotGarden_Expansion_Recap_Final.mp4"
OUT_INDEX = PREVIEWS_DIR / "INDEX_TIMECODES.md"

SCRATCH_DIR = Path(
    r"C:\Users\steve\.gemini\antigravity\scratch\teamwork_tmp\0dd66d8d-90f8-4f2f-9b5f-e383f7734fc7\recap_build"
)
SLIDES_DIR = SCRATCH_DIR / "slides"
HUD_DIR = SCRATCH_DIR / "hud"
VERIFY_DIR = SCRATCH_DIR / "verify_frames"

W, H, FPS = 1280, 720, 30
HUD_H = 56  # Bandeau permanent en haut (0..56 px)

# Palette GW2 Moderne verrouillée
COL_BG = np.array([28, 43, 58], dtype=np.uint8)       # #1C2B3A
COL_PANEL = np.array([38, 56, 75], dtype=np.uint8)    # #26384B
COL_CARD = np.array([46, 67, 89], dtype=np.uint8)     # #2E4359
COL_BORDER = np.array([169, 189, 196], dtype=np.uint8)  # #A9BDC4
COL_GOLD = np.array([255, 216, 89], dtype=np.uint8)   # #FFD859
COL_GREEN = np.array([73, 198, 82], dtype=np.uint8)   # #49C652
COL_RED = np.array([232, 84, 84], dtype=np.uint8)     # #E85454
COL_CYAN = np.array([86, 204, 242], dtype=np.uint8)   # #56CCF2
COL_PURPLE = np.array([196, 128, 255], dtype=np.uint8)
COL_TEXT = np.array([245, 249, 252], dtype=np.uint8)
COL_MUTED = np.array([186, 204, 216], dtype=np.uint8)


def fmt_mmss(sec: int) -> str:
    return f"{sec // 60:02d}:{sec % 60:02d}"


def draw_rect(canvas: np.ndarray, x0: int, y0: int, x1: int, y1: int, color: np.ndarray):
    x0c, x1c = max(0, x0), min(canvas.shape[1], x1)
    y0c, y1c = max(0, y0), min(canvas.shape[0], y1)
    if x1c > x0c and y1c > y0c:
        canvas[y0c:y1c, x0c:x1c] = color


def draw_border_box(
    canvas: np.ndarray,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    fill: np.ndarray,
    border: np.ndarray,
    thickness: int = 2,
):
    draw_rect(canvas, x0, y0, x1, y1, fill)
    draw_rect(canvas, x0, y0, x1, y0 + thickness, border)
    draw_rect(canvas, x0, y1 - thickness, x1, y1, border)
    draw_rect(canvas, x0, y0, x0 + thickness, y1, border)
    draw_rect(canvas, x1 - thickness, y0, x1, y1, border)


def draw_text(
    canvas: np.ndarray,
    text: str,
    x: int,
    y: int,
    scale: int = 2,
    color: np.ndarray = COL_TEXT,
    shadow: bool = True,
    max_x: int | None = None,
):
    cw = 5 * scale
    ch = 7 * scale
    gap = max(1, scale)
    tx = x
    h, w, _ = canvas.shape
    limit_x = w if max_x is None else min(w, max_x)
    sh_col = np.array([12, 18, 26], dtype=np.uint8)
    for ch_sym in text:
        glyph = hud.FONT_5X7.get(ch_sym) or hud.FONT_5X7.get(ch_sym.upper()) or hud.FONT_5X7[" "]
        if tx + cw >= limit_x:
            break
        for ri, row in enumerate(glyph):
            for ci, bit in enumerate(row):
                if bit == "1":
                    px0 = tx + ci * scale
                    py0 = y + ri * scale
                    if shadow and py0 + scale + 1 < h and px0 + scale + 1 < w:
                        canvas[py0 + 1 : py0 + scale + 1, px0 + 1 : px0 + scale + 1] = sh_col
                    if py0 + scale <= h and px0 + scale <= w:
                        canvas[py0 : py0 + scale, px0 : px0 + scale] = color
        tx += cw + gap


def measure_text_w(text: str, scale: int) -> int:
    if not text:
        return 0
    return len(text) * (5 * scale + max(1, scale)) - max(1, scale)


def draw_text_centered(
    canvas: np.ndarray,
    text: str,
    cx: int,
    y: int,
    scale: int = 2,
    color: np.ndarray = COL_TEXT,
):
    tw = measure_text_w(text, scale)
    draw_text(canvas, text, cx - tw // 2, y, scale=scale, color=color)


_IMG_CACHE: dict[str, np.ndarray] = {}


def load_rgb_cached(path: Path) -> np.ndarray:
    key = str(path)
    if key in _IMG_CACHE:
        return _IMG_CACHE[key]
    if not path.exists():
        raise FileNotFoundError(f"Asset manquant: {path}")
    img = bpy.data.images.load(key, check_existing=False)
    try:
        iw, ih = img.size[0], img.size[1]
        arr = np.asarray(img.pixels[:], dtype=np.float32).reshape((ih, iw, 4))
        rgb = np.clip(arr[::-1, :, :3] * 255.0 + 0.5, 0, 255).astype(np.uint8)
        _IMG_CACHE[key] = rgb
        return rgb
    finally:
        bpy.data.images.remove(img)


def fit_blit(canvas: np.ndarray, src: np.ndarray, x0: int, y0: int, x1: int, y1: int):
    """Redimensionne src (nearest/bilinear rapide NumPy) pour tenir dans [x0:x1, y0:y1] sans déformer."""
    sh, sw, _ = src.shape
    tw, th = x1 - x0, y1 - y0
    if tw <= 0 or th <= 0 or sw <= 0 or sh <= 0:
        return
    scale = min(tw / sw, th / sh)
    nw = max(1, int(round(sw * scale)))
    nh = max(1, int(round(sh * scale)))
    # Bilinear interpolation via NumPy
    ys = np.linspace(0, sh - 1, nh)
    xs = np.linspace(0, sw - 1, nw)
    y_idx = np.floor(ys).astype(np.int32)
    x_idx = np.floor(xs).astype(np.int32)
    y_next = np.minimum(y_idx + 1, sh - 1)
    x_next = np.minimum(x_idx + 1, sw - 1)
    wy = (ys - y_idx)[:, None, None].astype(np.float32)
    wx = (xs - x_idx)[None, :, None].astype(np.float32)

    top = src[y_idx][:, x_idx] * (1.0 - wx) + src[y_idx][:, x_next] * wx
    bot = src[y_next][:, x_idx] * (1.0 - wx) + src[y_next][:, x_next] * wx
    resized = np.clip(top * (1.0 - wy) + bot * wy + 0.5, 0, 255).astype(np.uint8)

    dx = x0 + (tw - nw) // 2
    dy = y0 + (th - nh) // 2
    canvas[dy : dy + nh, dx : dx + nw] = resized


def new_canvas() -> np.ndarray:
    c = np.zeros((H, W, 3), dtype=np.uint8)
    c[:, :] = COL_BG
    # Liseré discret sous le bandeau HUD
    draw_rect(c, 0, HUD_H, W, HUD_H + 2, COL_BORDER)
    return c


def accent_for_type(type_str: str) -> tuple[int, int, int]:
    if "Plante" in type_str:
        return (73, 198, 82)
    if "Zombie" in type_str:
        return (232, 84, 84)
    if "Herbe" in type_str:
        return (196, 128, 255)
    return (255, 216, 89)


def build_hud_bar_png(out_png: Path, nom: str, type_str: str, etape: str, lot: str, sec: int):
    """Crée un bandeau RGBA 1280x56 net en haut d'écran."""
    rgba = np.zeros((HUD_H, W, 4), dtype=np.uint8)
    # Fond ardoise GW2 opaque à 92%
    rgba[:, :, :3] = np.array([22, 35, 49], dtype=np.uint8)
    rgba[:, :, 3] = 236
    # Bordure basse acier-menthe
    rgba[HUD_H - 2 : HUD_H, :, :3] = COL_BORDER
    rgba[HUD_H - 2 : HUD_H, :, 3] = 255

    acc = np.array(accent_for_type(type_str), dtype=np.uint8)
    rgba[6 : HUD_H - 8, 10:18, :3] = acc
    rgba[6 : HUD_H - 8, 10:18, 3] = 255

    tc = fmt_mmss(sec)
    left_label = f"{nom} | {type_str} | {etape} | {lot}"
    # Ajuste l'échelle si le libellé est long
    sc = 3 if measure_text_w(left_label, 3) < (W - 210) else 2
    ty = (HUD_H - 7 * sc) // 2 - 1

    rgb_tmp = rgba[:, :, :3].copy()
    draw_text(rgb_tmp, left_label, 28, ty, scale=sc, color=COL_TEXT, shadow=True, max_x=W - 165)

    # Pill Timecode live à droite
    draw_border_box(rgb_tmp, W - 152, 8, W - 12, HUD_H - 10, COL_PANEL, COL_GOLD, thickness=2)
    draw_text_centered(rgb_tmp, tc, W - 82, (HUD_H - 21) // 2 - 1, scale=3, color=COL_GOLD)

    rgba[:, :, :3] = rgb_tmp
    rgba[8 : HUD_H - 10, W - 152 : W - 12, 3] = 255

    img = bpy.data.images.new("_tmp_hud_bar", width=W, height=HUD_H, alpha=True)
    try:
        img.pixels.foreach_set((rgba[::-1, :, :].astype(np.float32) / 255.0).ravel())
        img.filepath_raw = str(out_png)
        img.file_format = "PNG"
        img.save()
    finally:
        bpy.data.images.remove(img)


def save_rgb_png_fast(rgb_u8: np.ndarray, out_png: Path):
    h, w, _ = rgb_u8.shape
    img = bpy.data.images.new("_tmp_slide_rgb", width=w, height=h, alpha=False)
    try:
        rgba = np.ones((h, w, 4), dtype=np.float32)
        rgba[:, :, :3] = rgb_u8[::-1, :, :].astype(np.float32) / 255.0
        img.pixels.foreach_set(rgba.ravel())
        img.filepath_raw = str(out_png)
        img.file_format = "PNG"
        img.save()
    finally:
        bpy.data.images.remove(img)


# ==============================================================================
# GÉNÉRATEURS DE SLIDES 1280x720
# ==============================================================================

def make_title_slide(
    out_png: Path,
    kicker: str,
    title: str,
    subtitle: str,
    bullets: list[str],
    accent: np.ndarray = COL_GOLD,
):
    c = new_canvas()
    draw_border_box(c, 56, 92, W - 56, H - 48, COL_PANEL, COL_BORDER, thickness=3)
    draw_rect(c, 56, 92, 72, H - 48, accent)

    draw_border_box(c, 102, 120, 102 + measure_text_w(kicker, 2) + 28, 158, COL_CARD, accent, thickness=2)
    draw_text(c, kicker, 116, 132, scale=2, color=accent)

    t_scale = 4 if measure_text_w(title, 4) < (W - 210) else 3
    draw_text(c, title, 102, 190, scale=t_scale, color=COL_TEXT, max_x=W - 90)
    draw_text(c, subtitle, 102, 246, scale=2, color=COL_MUTED, max_x=W - 90)

    draw_rect(c, 102, 286, W - 102, 290, COL_BORDER)
    by = 320
    for b in bullets:
        draw_rect(c, 106, by + 6, 118, by + 18, accent)
        draw_text(c, b, 134, by, scale=2, color=COL_TEXT, max_x=W - 90)
        by += 44

    save_rgb_png_fast(c, out_png)


def make_before_after_slide(
    out_png: Path,
    heading: str,
    before_path: Path,
    after_path: Path,
    before_note: str,
    after_note: str,
):
    c = new_canvas()
    draw_text_centered(c, heading, W // 2, 68, scale=3, color=COL_GOLD)

    # Panneau gauche AVANT
    draw_border_box(c, 18, 104, 630, 672, COL_PANEL, COL_RED, thickness=3)
    draw_border_box(c, 28, 114, 156, 146, COL_RED, COL_TEXT, thickness=1)
    draw_text_centered(c, "AVANT", 92, 123, scale=2, color=COL_TEXT)
    draw_text(c, before_note, 170, 123, scale=2, color=COL_MUTED, max_x=620)
    fit_blit(c, load_rgb_cached(before_path), 24, 154, 624, 666)

    # Panneau droit APRÈS
    draw_border_box(c, 650, 104, 1262, 672, COL_PANEL, COL_GREEN, thickness=3)
    draw_border_box(c, 660, 114, 788, 146, COL_GREEN, COL_TEXT, thickness=1)
    draw_text_centered(c, "APRES", 724, 123, scale=2, color=COL_TEXT)
    draw_text(c, after_note, 802, 123, scale=2, color=COL_GOLD, max_x=1252)
    fit_blit(c, load_rgb_cached(after_path), 656, 154, 1256, 666)

    draw_text_centered(c, "COMPARATIF AVANT -> APRES (PLAYTEST STUDIO)", W // 2, 686, scale=2, color=COL_MUTED)
    save_rgb_png_fast(c, out_png)


def make_single_image_slide(out_png: Path, img_path: Path, caption: str, accent: np.ndarray = COL_GOLD):
    c = new_canvas()
    draw_border_box(c, 20, 68, W - 20, H - 50, COL_PANEL, accent, thickness=3)
    fit_blit(c, load_rgb_cached(img_path), 28, 76, W - 28, H - 58)
    draw_text_centered(c, caption, W // 2, H - 36, scale=2, color=COL_TEXT)
    save_rgb_png_fast(c, out_png)


def make_two_images_slide(
    out_png: Path,
    heading: str,
    left_img: Path,
    left_label: str,
    right_img: Path,
    right_label: str,
):
    c = new_canvas()
    draw_text_centered(c, heading, W // 2, 68, scale=3, color=COL_GOLD)

    draw_border_box(c, 18, 104, 630, 696, COL_PANEL, COL_BORDER, thickness=2)
    draw_text_centered(c, left_label, 324, 114, scale=2, color=COL_CYAN)
    fit_blit(c, load_rgb_cached(left_img), 24, 144, 624, 688)

    draw_border_box(c, 650, 104, 1262, 696, COL_PANEL, COL_BORDER, thickness=2)
    draw_text_centered(c, right_label, 956, 114, scale=2, color=COL_GREEN)
    fit_blit(c, load_rgb_cached(right_img), 656, 144, 1256, 688)

    save_rgb_png_fast(c, out_png)


def make_hero_blender_slide(
    out_png: Path,
    folder: Path,
    species: str,
    subtitle: str,
    accent: np.ndarray,
):
    """Canvas 1280x720 pour 1 personnage héro (4views à gauche + 3q + exploded à droite + zone GIF animé en bas à droite)."""
    c = new_canvas()
    draw_border_box(c, 18, 68, W - 18, 114, COL_PANEL, accent, thickness=2)
    draw_text(c, species, 32, 81, scale=3, color=accent)
    draw_text(c, subtitle, 420, 84, scale=2, color=COL_MUTED, max_x=W - 30)

    # 4 vues ortho à gauche
    draw_border_box(c, 18, 124, 606, 702, COL_PANEL, COL_BORDER, thickness=2)
    draw_text(c, "4 VUES ORTHO", 30, 134, scale=2, color=COL_CYAN)
    fit_blit(c, load_rgb_cached(folder / f"{species}_4views.png"), 26, 160, 598, 694)

    # Haut droite : 3/4 + Éclaté
    draw_border_box(c, 618, 124, 936, 404, COL_PANEL, COL_BORDER, thickness=2)
    draw_text(c, "RENDU 3/4", 630, 134, scale=2, color=COL_GOLD)
    fit_blit(c, load_rgb_cached(folder / f"{species}_3q.png"), 626, 158, 928, 398)

    draw_border_box(c, 946, 124, 1262, 404, COL_PANEL, COL_BORDER, thickness=2)
    draw_text(c, "RIG / ECLATE", 958, 134, scale=2, color=COL_GREEN)
    fit_blit(c, load_rgb_cached(folder / f"{species}_exploded.png"), 954, 158, 1254, 398)

    # Zone réservée en bas à droite pour le strip GIF live (cx=940, cy=558, size=270x270)
    draw_border_box(c, 618, 414, 1262, 702, COL_PANEL, accent, thickness=2)
    draw_text(c, "ANIMATION LIVE BLENDER", 634, 426, scale=2, color=accent)

    save_rgb_png_fast(c, out_png)


def make_dual_blender_slide(
    out_png: Path,
    folder: Path,
    sp_a: str,
    note_a: str,
    sp_b: str,
    note_b: str,
    accent: np.ndarray,
):
    """Canvas 1280x720 pour 2 personnages côte à côte (4views + exploded + zone GIF live chacun)."""
    c = new_canvas()
    cols = [
        (16, 630, sp_a, note_a, 323),
        (650, 1264, sp_b, note_b, 957),
    ]
    for x0, x1, sp, note, _cx in cols:
        draw_border_box(c, x0, 68, x1, 704, COL_PANEL, accent, thickness=2)
        draw_rect(c, x0 + 2, 70, x1 - 2, 114, COL_CARD)
        draw_text(c, sp, x0 + 14, 82, scale=3, color=accent, max_x=x1 - 14)
        draw_text(c, note, x0 + 14, 122, scale=2, color=COL_MUTED, max_x=x1 - 14)

        # Gauche : 4 vues (366 px large)
        draw_text(c, "4 VUES", x0 + 16, 152, scale=2, color=COL_CYAN)
        fit_blit(c, load_rgb_cached(folder / f"{sp}_4views.png"), x0 + 12, 174, x0 + 382, 544)

        # Droite haut : Éclaté / Rig
        draw_text(c, "ECLATE/RIG", x0 + 394, 152, scale=2, color=COL_GREEN)
        fit_blit(c, load_rgb_cached(folder / f"{sp}_exploded.png"), x0 + 390, 174, x1 - 12, 390)

        # Droite bas : Zone GIF animé live (210x210 centré à x=x0+496, y=545)
        draw_border_box(c, x0 + 390, 404, x1 - 12, 686, COL_BG, COL_BORDER, thickness=1)
        draw_text(c, "ANIM LIVE", x0 + 398, 412, scale=2, color=COL_GOLD)

    save_rgb_png_fast(c, out_png)


def make_trio_herbs_blender_slide(
    out_png: Path,
    folder: Path,
    specs: list[tuple[str, str]],
    accent: np.ndarray,
):
    """Canvas 1280x720 pour 3 herbes Lot 3 (4views + exploded + zone GIF live chacune)."""
    c = new_canvas()
    w_col = 404
    gap = 16
    start_x = 18
    for idx, (sp, note) in enumerate(specs):
        x0 = start_x + idx * (w_col + gap)
        x1 = x0 + w_col
        draw_border_box(c, x0, 68, x1, 704, COL_PANEL, accent, thickness=2)
        draw_rect(c, x0 + 2, 70, x1 - 2, 112, COL_CARD)
        draw_text(c, sp, x0 + 12, 81, scale=3, color=accent)
        draw_text(c, note, x0 + 12, 120, scale=2, color=COL_MUTED, max_x=x1 - 12)

        fit_blit(c, load_rgb_cached(folder / f"{sp}_4views.png"), x0 + 12, 146, x0 + 206, 360)
        fit_blit(c, load_rgb_cached(folder / f"{sp}_exploded.png"), x0 + 210, 146, x1 - 12, 360)
        draw_border_box(c, x0 + 62, 374, x1 - 62, 686, COL_BG, COL_BORDER, thickness=1)
        draw_text(c, "ANIM LIVE", x0 + 72, 382, scale=2, color=COL_GOLD)

    save_rgb_png_fast(c, out_png)


# ==============================================================================
# TIMELINE VERROUILLÉE (SOURCE UNIQUE POUR VIDÉO + INDEX_TIMECODES.MD)
# ==============================================================================

@dataclass
class Segment:
    chapter: str
    sub_title: str
    nom: str
    type_str: str
    etape: str
    lot: str
    duration_sec: int
    kind: str
    payload: dict
    evidence_path: str


def build_timeline() -> list[Segment]:
    segs: list[Segment] = []

    # Intro (4 s)
    segs.append(Segment(
        chapter="Intro",
        sub_title="Présentation Expansion V1.0",
        nom="Brainrot Garden Expansion V1",
        type_str="Système & UI",
        etape="Vue d'Ensemble",
        lot="Expansion V1",
        duration_sec=4,
        kind="title",
        payload={
            "kicker": "JARDIN1212 - EXPANSION V1.0 COMPLETE",
            "title": "21 PLANTES / 25 ZOMBIES / 10 HERBES",
            "subtitle": "Recapitulatif complet : Phase 1 M0, Pilote M1, Lots 1-3, Labo/Codex/Boutique M4",
            "bullets": [
                "40 nouveaux modeles 3D Blender 5.3 Cycles PBR + Rigs Motor6D & Armatures 17 os",
                "100 % des animations Slerp embarquees + audio procedural custom verifie Studio",
                "Labo 3D, Vue Eclatee, Synergies, Contre GameOver & Mobile 800x360 zero chevauchement",
            ],
            "accent": COL_GOLD,
        },
        evidence_path="docs/previews/expansion_v1/",
    ))

    # Ch. 01 — M0 Phase 1 (30 s)
    segs.append(Segment(
        chapter="Ch. 01 — Phase 1 Mini-polish Boucle A (M0)",
        sub_title="Comparatif HUD Desktop & MiniCompass 1 ligne",
        nom="HUD Desktop & MiniCompass",
        type_str="Système & UI",
        etape="Phase 1",
        lot="M0 Phase 1",
        duration_sec=5,
        kind="before_after",
        payload={
            "heading": "CH. 01 - HUD DESKTOP & MINICOMPASS",
            "before": PREVIEWS_DIR / "m0_phase1/before/M0_Before_Desktop_HUD.png",
            "after": PREVIEWS_DIR / "m0_phase1/after/M0_After_Desktop_HUD.png",
            "before_note": "Tutoriel bloque + 0 feedback",
            "after_note": "MiniCompass 1 ligne + Labo Pret",
        },
        evidence_path="docs/previews/expansion_v1/m0_phase1/",
    ))
    segs.append(Segment(
        chapter="Ch. 01 — Phase 1 Mini-polish Boucle A (M0)",
        sub_title="Labo Recyclage & Déplacement inter-vagues",
        nom="Labo Recyclage & MovePlant",
        type_str="Système & UI",
        etape="Phase 1",
        lot="M0 Phase 1",
        duration_sec=4,
        kind="before_after",
        payload={
            "heading": "CH. 01 - LABO RECYCLAGE & DEPLACEMENT",
            "before": PREVIEWS_DIR / "m0_phase1/before/M0_Before_Labo_Recycle.png",
            "after": PREVIEWS_DIR / "m0_phase1/after/M0_After_MovePlant_Plot.png",
            "before_note": "Sans bouton recycler clair",
            "after_note": "MovePlant 1 gratuit + Recyclage",
        },
        evidence_path="docs/previews/expansion_v1/m0_phase1/",
    ))
    segs.append(Segment(
        chapter="Ch. 01 — Phase 1 Mini-polish Boucle A (M0)",
        sub_title="Gameplay live M0 : Pousse 0.80 s, Hotbar cooldown & MovePlant",
        nom="Boucle A : Pousse 0.8s & MovePlant",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="M0 Phase 1",
        duration_sec=21,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_01_m0_phase1.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_01_m0_phase1.mp4",
    ))

    # Ch. 02 — Pilote M1 (48 s)
    segs.append(Segment(
        chapter="Ch. 02 — Pilote Complet (MentheChill, ZombieInfirmier, Paniquille)",
        sub_title="MentheChill — 4 vues, 6 organes éclatés & tir Gel",
        nom="MentheChill",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Pilote",
        duration_sec=5,
        kind="hero_blender",
        payload={
            "folder": PREVIEWS_DIR / "pilote/blender",
            "species": "MentheChill",
            "subtitle": "Plante Cryo 6 organes (<4500 tris) • Motor6D + Shoot_MentheChill",
            "gif": PREVIEWS_DIR / "pilote/blender/MentheChill_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/pilote/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 02 — Pilote Complet (MentheChill, ZombieInfirmier, Paniquille)",
        sub_title="ZombieInfirmier — 4 vues, Armature 17 os & ZHealCast",
        nom="ZombieInfirmier",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Pilote",
        duration_sec=5,
        kind="hero_blender",
        payload={
            "folder": PREVIEWS_DIR / "pilote/blender",
            "species": "ZombieInfirmier",
            "subtitle": "Zombie Soigneur 17 os + 5 sous-meshes + Equip_MedicalPack",
            "gif": PREVIEWS_DIR / "pilote/blender/ZombieInfirmier_anim_zhealcast.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/pilote/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 02 — Pilote Complet (MentheChill, ZombieInfirmier, Paniquille)",
        sub_title="Paniquille — 4 vues, éclaté & animation panique",
        nom="Paniquille",
        type_str="Herbe",
        etape="Modèle 3D & Rig",
        lot="Pilote",
        duration_sec=5,
        kind="hero_blender",
        payload={
            "folder": PREVIEWS_DIR / "pilote/blender",
            "species": "Paniquille",
            "subtitle": "Herbe Criarde 2.3 st • Extraction WeedZone + cri procedural",
            "gif": PREVIEWS_DIR / "pilote/blender/Paniquille_anim_panic.gif",
            "accent": COL_PURPLE,
        },
        evidence_path="docs/previews/expansion_v1/pilote/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 02 — Pilote Complet (MentheChill, ZombieInfirmier, Paniquille)",
        sub_title="Comparatif Studio Edit Trio Pilote vs Baseline",
        nom="Trio Pilote Studio Edit",
        type_str="Système & UI",
        etape="Modèle 3D & Rig",
        lot="Pilote",
        duration_sec=3,
        kind="single_img",
        payload={
            "img": PREVIEWS_DIR / "pilote/studio_edit/Studio_Pilot_Overview.png",
            "caption": "CALIBRATION STUDIO EDIT : MENTHECHILL, ZOMBIEINFIRMIER & PANIQUILLE VS BASELINE",
            "accent": COL_GOLD,
        },
        evidence_path="docs/previews/expansion_v1/pilote/studio_edit/",
    ))
    segs.append(Segment(
        chapter="Ch. 02 — Pilote Complet (MentheChill, ZombieInfirmier, Paniquille)",
        sub_title="Gameplay live Pilote M1 : Gel, Soin & WeedZone",
        nom="Trio Pilote Combat & Sons",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="Pilote",
        duration_sec=30,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_02_pilote_gameplay.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_02_pilote_gameplay.mp4",
    ))

    # Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4s & Synergies (36 s)
    lot1_dir = PREVIEWS_DIR / "lot1/blender"
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="AloeDocteur & PimentTurbo — 4 vues, organes & tirs",
        nom="AloeDocteur & PimentTurbo",
        type_str="Plante",
        etape="Anim & VFX Juice L4",
        lot="Lot 1",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot1_dir,
            "sp_a": "AloeDocteur", "note_a": "Soutien Soigneur • 6 organes + Shoot",
            "gif_a": lot1_dir / "AloeDocteur_anim_shoot.gif",
            "sp_b": "PimentTurbo", "note_b": "Pyro Rapide • 6 organes + Shoot",
            "gif_b": lot1_dir / "PimentTurbo_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot1/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="TrefleStonks & BambouSniper — 4 vues, organes & tirs",
        nom="TrefleStonks & BambouSniper",
        type_str="Plante",
        etape="Anim & VFX Juice L4",
        lot="Lot 1",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot1_dir,
            "sp_a": "TrefleStonks", "note_a": "Ferme Economie • Pieces + Shoot",
            "gif_a": lot1_dir / "TrefleStonks_anim_shoot.gif",
            "sp_b": "BambouSniper", "note_b": "Tireur Longue Portee • Muzzle_R",
            "gif_b": lot1_dir / "BambouSniper_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot1/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="ZombieCatapulte & ZombieParkour — 4 vues, 17 os & ZLobThrow/ZPoleVault",
        nom="ZombieCatapulte & ZombieParkour",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 1",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot1_dir,
            "sp_a": "ZombieCatapulte", "note_a": "Equip_PizzaCatapult • ZLobThrow",
            "gif_a": lot1_dir / "ZombieCatapulte_anim_zlobthrow.gif",
            "sp_b": "ZombieParkour", "note_b": "Equip_VaultPole • ZPoleVault",
            "gif_b": lot1_dir / "ZombieParkour_anim_zpolevault.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot1/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="PitiePousse & RonflHerbe — 4 vues, éclaté & animations cri",
        nom="PitiePousse & RonflHerbe",
        type_str="Herbe",
        etape="Modèle 3D & Rig",
        lot="Lot 1",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot1_dir,
            "sp_a": "PitiePousse", "note_a": "Herbe Chiots • Panic Scream",
            "gif_a": lot1_dir / "PitiePousse_anim_panic.gif",
            "sp_b": "RonflHerbe", "note_b": "Herbe Dormeuse • Snore Burst",
            "gif_b": lot1_dir / "RonflHerbe_anim_snore.gif",
            "accent": COL_PURPLE,
        },
        evidence_path="docs/previews/expansion_v1/lot1/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="Lineup Studio Edit & Coup de Jus 4 s actif",
        nom="Lot 1 Studio & Coup de Jus 4s",
        type_str="Système & UI",
        etape="Anim & VFX Juice L4",
        lot="Lot 1",
        duration_sec=6,
        kind="two_images",
        payload={
            "heading": "LOT 1 : STUDIO EDIT VS TOURNESOL & COUP DE JUS 4 S",
            "left": PREVIEWS_DIR / "lot1/studio_edit/Studio_Plants_Lot1_vs_Tournesol.png",
            "left_label": "STUDIO EDIT : 4 PLANTES LOT 1",
            "right": PREVIEWS_DIR / "lot1/studio_playtest/M2_CoupDeJus_4s_Active.png",
            "right_label": "PLAYTEST : COUP DE JUS 4 S ACTIF",
        },
        evidence_path="docs/previews/expansion_v1/lot1/",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="Gameplay live Lot 1 : Coup de Jus 4 s & Synergie Pyro-Cryo",
        nom="Coup de Jus 4s & Synergie",
        type_str="Plante",
        etape="Gameplay & Sons",
        lot="Lot 1",
        duration_sec=8,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_03_lot1_coup_de_jus_synergy.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_03_lot1_coup_de_jus_synergy.mp4",
    ))
    segs.append(Segment(
        chapter="Ch. 03 — Lot 1 (8 personnages) + Coup de Jus 4 s & Synergies",
        sub_title="Playtest ZombieCatapulte/Parkour & Synergie Hybride Labo",
        nom="Catapulte, Parkour & Synergie",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="Lot 1",
        duration_sec=6,
        kind="two_images",
        payload={
            "heading": "LOT 1 PLAYTEST : SPECIALITES ZOMBIES & HYBRIDE LABO",
            "left": PREVIEWS_DIR / "lot1/studio_playtest/M2_ZombieCatapulte_Parkour.png",
            "left_label": "CATAPULTE LOB & PARKOUR VAULT",
            "right": PREVIEWS_DIR / "lot1/studio_playtest/M2_Synergy_Labo_Hybrid.png",
            "right_label": "SYNERGIE HYBRIDE DANS LE LABO",
        },
        evidence_path="docs/previews/expansion_v1/lot1/studio_playtest/",
    ))

    # Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes) (44 s)
    lot2_dir = PREVIEWS_DIR / "lot2/blender"
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Plantes Lot 2 (1/3) : OignonPleureur & DioneeCroqueuse",
        nom="OignonPleureur & DioneeCroqueuse",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "OignonPleureur", "note_a": "Larmes Zone AoE • 6 organes",
            "gif_a": lot2_dir / "OignonPleureur_anim_shoot.gif",
            "sp_b": "DioneeCroqueuse", "note_b": "Croqueuse Melee • 6 organes",
            "gif_b": lot2_dir / "DioneeCroqueuse_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Plantes Lot 2 (2/3) : CitrouilleBunker & OrchideeAimant",
        nom="CitrouilleBunker & OrchideeAimant",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "CitrouilleBunker", "note_a": "Tank Blinde • 6 organes",
            "gif_a": lot2_dir / "CitrouilleBunker_anim_shoot.gif",
            "sp_b": "OrchideeAimant", "note_b": "Soutien Magnetique • DualArm",
            "gif_b": lot2_dir / "OrchideeAimant_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Plantes Lot 2 (3/3) : MaisPopcorn (4 vues, éclaté & tir)",
        nom="MaisPopcorn",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="hero_blender",
        payload={
            "folder": lot2_dir,
            "species": "MaisPopcorn",
            "subtitle": "Artillerie Beurre & Popcorn • 6 organes + DualArm Shoot",
            "gif": lot2_dir / "MaisPopcorn_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Zombies Lot 2 (1/3) : ZombieBelier & ZombieChefMetal",
        nom="ZombieBelier & ZombieChefMetal",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "ZombieBelier", "note_a": "Porte Frigo • ZRamCharge (17 os)",
            "gif_a": lot2_dir / "ZombieBelier_anim_zramcharge.gif",
            "sp_b": "ZombieChefMetal", "note_b": "Marmite Blindee • Walk (17 os)",
            "gif_b": lot2_dir / "ZombieChefMetal_anim_zwalk.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Zombies Lot 2 (2/3) : ZombieBarilTox & ZombieCryo",
        nom="ZombieBarilTox & ZombieCryo",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "ZombieBarilTox", "note_a": "Nuage Toxique • 17 os + Baril",
            "gif_a": lot2_dir / "ZombieBarilTox_anim_zwalk.gif",
            "sp_b": "ZombieCryo", "note_b": "Pack Gel • 17 os + CryoTank",
            "gif_b": lot2_dir / "ZombieCryo_anim_zwalk.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Zombies Lot 2 (3/3) : ZombieRoller & ZombieAspiCash",
        nom="ZombieRoller & ZombieAspiCash",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "ZombieRoller", "note_a": "Patins Turbo • 17 os + Rollers",
            "gif_a": lot2_dir / "ZombieRoller_anim_zwalk.gif",
            "sp_b": "ZombieAspiCash", "note_b": "Aspirateur Cash • 17 os + Pack",
            "gif_b": lot2_dir / "ZombieAspiCash_anim_zwalk.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Herbes Lot 2 (1/2) : RougiPousse & RigolHerbe",
        nom="RougiPousse & RigolHerbe",
        type_str="Herbe",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "RougiPousse", "note_a": "Timide • 4 vues + Panic",
            "gif_a": lot2_dir / "RougiPousse_anim_panic.gif",
            "sp_b": "RigolHerbe", "note_b": "Ressort Rieur • 4 vues + Panic",
            "gif_b": lot2_dir / "RigolHerbe_anim_panic.gif",
            "accent": COL_PURPLE,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Herbes Lot 2 (2/2) : RonceRage & CramponPousse",
        nom="RonceRage & CramponPousse",
        type_str="Herbe",
        etape="Modèle 3D & Rig",
        lot="Lot 2",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot2_dir,
            "sp_a": "RonceRage", "note_a": "Colere Epines • 4 vues + Panic",
            "gif_a": lot2_dir / "RonceRage_anim_panic.gif",
            "sp_b": "CramponPousse", "note_b": "Crampons Muscles • 4 vues + Panic",
            "gif_b": lot2_dir / "CramponPousse_anim_panic.gif",
            "accent": COL_PURPLE,
        },
        evidence_path="docs/previews/expansion_v1/lot2/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 04 — Lot 2 (15 personnages : 5 Plantes, 6 Zombies, 4 Herbes)",
        sub_title="Lineup Studio Edit & Playtest Combat Lot 2",
        nom="Lot 2 Studio Edit & Playtest",
        type_str="Système & UI",
        etape="Anim & VFX Juice L4",
        lot="Lot 2",
        duration_sec=6,
        kind="two_images",
        payload={
            "heading": "LOT 2 : ALIGNEMENT STUDIO EDIT (15/15) & COMBAT PLAYTEST",
            "left": PREVIEWS_DIR / "lot2/studio_edit/Studio_Lot2_Lineup_All.png",
            "left_label": "STUDIO EDIT : 15 PERSOS LOT 2 VS BASELINE",
            "right": PREVIEWS_DIR / "lot2_3/studio_playtest/M3_Lot2_Plants_Zombies_Combat.png",
            "right_label": "PLAYTEST : COMBAT LOT 2 SUR PARCELLE",
        },
        evidence_path="docs/previews/expansion_v1/lot2/studio_edit/",
    ))

    # Ch. 05 — Lot 3 & Mini-Boss (14 personnages : 5 Plantes, 6 Zombies dont Titan, 3 Herbes) (56 s)
    lot3_dir = PREVIEWS_DIR / "lot3/blender"
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Plantes Lot 3 (1/3) : AnanasBass & LotusCristal",
        nom="AnanasBass & LotusCristal",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot3_dir,
            "sp_a": "AnanasBass", "note_a": "Subwoofer DualArm • Muzzle_L/R",
            "gif_a": lot3_dir / "AnanasBass_anim_shoot.gif",
            "sp_b": "LotusCristal", "note_b": "Prisme Cryo • 6 organes + Shoot",
            "gif_b": lot3_dir / "LotusCristal_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Plantes Lot 3 (2/3) : BananeGlissade & RafflesiaToxique",
        nom="BananeGlissade & RafflesiaToxique",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot3_dir,
            "sp_a": "BananeGlissade", "note_a": "Lancer Peau • Muzzle_Throw",
            "gif_a": lot3_dir / "BananeGlissade_anim_shoot.gif",
            "sp_b": "RafflesiaToxique", "note_b": "Nuage Acide • 3.67 st (<5.5 st)",
            "gif_b": lot3_dir / "RafflesiaToxique_anim_shoot.gif",
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Plantes Lot 3 (3/3) : DragonfruitOmega (Mythique)",
        nom="DragonfruitOmega",
        type_str="Plante",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=4,
        kind="hero_blender",
        payload={
            "folder": lot3_dir,
            "species": "DragonfruitOmega",
            "subtitle": "Couronne Royale & Griffes DualArm • 6 organes + Shoot",
            "gif": lot3_dir / "DragonfruitOmega_anim_shoot.gif",
            "accent": COL_GOLD,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Zombies Lot 3 (1/3) : ZombieTambour & ZombieRuche",
        nom="ZombieTambour & ZombieRuche",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot3_dir,
            "sp_a": "ZombieTambour", "note_a": "Tambour Aura • ZSpecialCast",
            "gif_a": lot3_dir / "ZombieTambour_anim_zspecialcast.gif",
            "sp_b": "ZombieRuche", "note_b": "Ruche Drones • ZSpecialCast",
            "gif_b": lot3_dir / "ZombieRuche_anim_zspecialcast.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Zombies Lot 3 (2/3) : ZombieMiroir & ZombieFumee",
        nom="ZombieMiroir & ZombieFumee",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=4,
        kind="dual_blender",
        payload={
            "folder": lot3_dir,
            "sp_a": "ZombieMiroir", "note_a": "Bouclier Disco • ZSpecialCast",
            "gif_a": lot3_dir / "ZombieMiroir_anim_zspecialcast.gif",
            "sp_b": "ZombieFumee", "note_b": "Ninja Fumigene • ZSpecialCast",
            "gif_b": lot3_dir / "ZombieFumee_anim_zspecialcast.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Zombies Lot 3 (3/3) : ZombieGigogne & Mini-Boss ZombieTitanChantier",
        nom="ZombieGigogne & TitanChantier",
        type_str="Zombie",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=5,
        kind="dual_blender",
        payload={
            "folder": lot3_dir,
            "sp_a": "ZombieGigogne", "note_a": "Matriochka Split • ZSpecialCast",
            "gif_a": lot3_dir / "ZombieGigogne_anim_zspecialcast.gif",
            "sp_b": "ZombieTitanChantier", "note_b": "Mini-Boss V8+ 6.16 st • ZSlamDrill",
            "gif_b": lot3_dir / "ZombieTitanChantier_anim_zslamdrill.gif",
            "accent": COL_RED,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Herbes Lot 3 : ChocRacine, DivaFleur & TruffeRoi (10/10 Herbes)",
        nom="ChocRacine, DivaFleur & TruffeRoi",
        type_str="Herbe",
        etape="Modèle 3D & Rig",
        lot="Lot 3",
        duration_sec=5,
        kind="trio_herbs_blender",
        payload={
            "folder": lot3_dir,
            "specs": [
                ("ChocRacine", "2.9 st • Antenne ADN"),
                ("DivaFleur", "3.2 st • Diva Opera"),
                ("TruffeRoi", "3.5 st • Couronne 45%"),
            ],
            "gifs": [
                lot3_dir / "ChocRacine_anim_panic.gif",
                lot3_dir / "DivaFleur_anim_panic.gif",
                lot3_dir / "TruffeRoi_anim_panic.gif",
            ],
            "accent": COL_PURPLE,
        },
        evidence_path="docs/previews/expansion_v1/lot3/blender/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Lineup Studio Edit Lot 3 & Playtest Mini-Boss Titan Chantier",
        nom="Lot 3 Studio & Mini-Boss",
        type_str="Système & UI",
        etape="Anim & VFX Juice L4",
        lot="Lot 3",
        duration_sec=6,
        kind="two_images",
        payload={
            "heading": "LOT 3 : STUDIO EDIT (14/14) & MINI-BOSS TITAN CHANTIER EN COMBAT",
            "left": PREVIEWS_DIR / "lot3/studio_edit/Studio_Lot3_Lineup_All.png",
            "left_label": "STUDIO EDIT : 14 PERSOS LOT 3 + TITAN",
            "right": PREVIEWS_DIR / "lot2_3/studio_playtest/M3_MiniBoss_TitanChantier.png",
            "right_label": "PLAYTEST : ZOMBIE TITAN CHANTIER (VAGUE 8)",
        },
        evidence_path="docs/previews/expansion_v1/lot3/studio_edit/",
    ))
    segs.append(Segment(
        chapter="Ch. 05 — Lot 3 & Mini-Boss (14 personnages)",
        sub_title="Gameplay live Lots 2-3 : Mini-Boss Titan Chantier & 10 Herbes Criardes",
        nom="Lots 2-3, Titan & Herbes Live",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="Lot 3",
        duration_sec=22,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_04_lots2_3_miniboss_herbs.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_04_lots2_3_miniboss_herbs.mp4",
    ))

    # Ch. 06 — Labo Hybridation, Vue Explosée, Synergies, Codex & Contre Conseillé (42 s)
    segs.append(Segment(
        chapter="Ch. 06 — Labo, Vue Explosée, Synergies, Codex & Contre",
        sub_title="Avant/Après Codex 3D & Vue Explosée 6 organes",
        nom="Codex 3D & Vue Éclatée",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="before_after",
        payload={
            "heading": "CH. 06 - CODEX 3D : AVANT VS VUE ECLATEE 6 ORGANES",
            "before": PREVIEWS_DIR / "m4_ui_balance/before/M4_Before_CodexUI.png",
            "after": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_CodexUI_Exploded.png",
            "before_note": "Roster partiel sans eclate",
            "after_note": "Toggle Vue Eclatee + 21/25/10",
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/",
    ))
    segs.append(Segment(
        chapter="Ch. 06 — Labo, Vue Explosée, Synergies, Codex & Contre",
        sub_title="Avant/Après GameOverUI Contre Conseillé vers Labo",
        nom="GameOver Contre Conseillé",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="before_after",
        payload={
            "heading": "CH. 06 - GAMEOVER : CONSEIL -> CONTRE CONSEILLE LABO",
            "before": PREVIEWS_DIR / "m4_ui_balance/before/M4_Before_GameOverUI.png",
            "after": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_GameOverUI_Counter.png",
            "before_note": "Ecran defaite sans action",
            "after_note": "CTA Ouvrir Labo Contre direct",
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/",
    ))
    segs.append(Segment(
        chapter="Ch. 06 — Labo, Vue Explosée, Synergies, Codex & Contre",
        sub_title="Labo Hybridation : Vue Explosée, Synergies Avant -> Après & 46 656 hybrides",
        nom="Labo Synergies & Hybridation",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="single_img",
        payload={
            "img": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_MachineUI_Synergy.png",
            "caption": "LABO 3D : VUE ECLATEE, BADGES SYNERGIES AVANT -> APRES & PROJECTION",
            "accent": COL_CYAN,
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/after/",
    ))
    segs.append(Segment(
        chapter="Ch. 06 — Labo, Vue Explosée, Synergies, Codex & Contre",
        sub_title="Gameplay live M4 : GameOver Contre -> Labo 3D -> Codex Éclaté",
        nom="Contre, Labo 3D & Codex Live",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="M4 UI",
        duration_sec=30,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_05_labo_codex_exploded_counter.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_05_labo_codex_exploded_counter.mp4",
    ))

    # Ch. 07 — Boutique 21 Plantes, Récolte Hors-Ligne, Mobile 800x360 & Bilan (25 s)
    segs.append(Segment(
        chapter="Ch. 07 — Boutique 21 Plantes, Hors-Ligne, Mobile 800×360 & Bilan",
        sub_title="Avant/Après Boutique : Stock Tournant + Permanent 21 Plantes & Filtres",
        nom="Boutique 21 Plantes & Filtres",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="before_after",
        payload={
            "heading": "CH. 07 - BOUTIQUE : 21 PLANTES PERMANENTES + RECHERCHE & FILTRES",
            "before": PREVIEWS_DIR / "m4_ui_balance/before/M4_Before_ShopUI.png",
            "after": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_ShopUI.png",
            "before_note": "Onglet Stock Tournant uniquement",
            "after_note": "21/21 Plantes + Filtres + Tri",
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/",
    ))
    segs.append(Segment(
        chapter="Ch. 07 — Boutique 21 Plantes, Hors-Ligne, Mobile 800×360 & Bilan",
        sub_title="Avant/Après Récolte Hors-Ligne & Armée du Jardin",
        nom="Récolte Hors-Ligne & Armée",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="before_after",
        payload={
            "heading": "CH. 07 - RETENTION : RECOLTE HORS-LIGNE & ARMEE DU JARDIN",
            "before": PREVIEWS_DIR / "m4_ui_balance/before/M4_Before_RetentionUI.png",
            "after": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_RetentionUI_Army.png",
            "before_note": "Bonus basique 6 plantes",
            "after_note": "Capsules & Paliers 21/25/10",
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/",
    ))
    segs.append(Segment(
        chapter="Ch. 07 — Boutique 21 Plantes, Hors-Ligne, Mobile 800×360 & Bilan",
        sub_title="Mobile 800×360 : Boutique/Codex & Hotbar 21 Plantes sans chevauchement",
        nom="Mobile 800×360 & Hotbar 21",
        type_str="Système & UI",
        etape="UI & Labo",
        lot="M4 UI",
        duration_sec=4,
        kind="two_images",
        payload={
            "heading": "CH. 07 - SAMSUNG GALAXY A06 (800x360) : ZERO CHEVAUCHEMENT",
            "left": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_Mobile_800x360_Shop_Codex.png",
            "left_label": "APRES : BOUTIQUE & CODEX 800x360",
            "right": PREVIEWS_DIR / "m4_ui_balance/after/M4_After_Mobile_800x360_Hotbar21.png",
            "right_label": "APRES : HOTBAR SCROLL 21 PLANTES",
        },
        evidence_path="docs/previews/expansion_v1/m4_ui_balance/after/",
    ))
    segs.append(Segment(
        chapter="Ch. 07 — Boutique 21 Plantes, Hors-Ligne, Mobile 800×360 & Bilan",
        sub_title="Gameplay live Mobile 800×360 : Hotbar 21 plantes & Boutique",
        nom="Mobile 800×360 HUD & Shop Live",
        type_str="Système & UI",
        etape="Gameplay & Sons",
        lot="M4 UI",
        duration_sec=7,
        kind="mp4",
        payload={"mp4": PREVIEWS_DIR / "recap_clips/clip_06_mobile_800x360_hud_shop.mp4"},
        evidence_path="docs/previews/expansion_v1/recap_clips/clip_06_mobile_800x360_hud_shop.mp4",
    ))
    segs.append(Segment(
        chapter="Ch. 07 — Boutique 21 Plantes, Hors-Ligne, Mobile 800×360 & Bilan",
        sub_title="Bilan Final Roster Expansion V1.0 — 21 Plantes / 25 Zombies / 10 Herbes",
        nom="Bilan Expansion V1 (21/25/10)",
        type_str="Système & UI",
        etape="Validation Finale",
        lot="Expansion V1",
        duration_sec=6,
        kind="title",
        payload={
            "kicker": "VALIDATION FINALE M0 -> M5 — JARDIN1212 PRET POUR PUBLICATION",
            "title": "21 PLANTES  |  25 ZOMBIES  |  10 HERBES",
            "subtitle": "Toutes les preuves visuelles, audio & gameplay verifiees (0 erreur Lua, 0 QA fail)",
            "bullets": [
                "Plantes : 6 base + 15 nouvelles (126 organes PlantParts, Motor6D Slerp, Coup de Jus 4s)",
                "Zombies : 10 base + 15 nouveaux (Armatures 17 os, 5 sous-meshes + Equip, Titan V8+)",
                "Herbes : 3 base + 7 nouvelles + MiniPill WeedZone + Labo/Codex/Boutique Mobile 800x360",
            ],
            "accent": COL_GREEN,
        },
        evidence_path="docs/previews/expansion_v1/",
    ))

    return segs


def generate_bgm_wav(out_wav: Path, timeline: list[Segment]):
    """Génère une piste sonore douce (underscore marimba + chimes de transition) hors clips MP4."""
    sr = 44100
    total_sec = sum(s.duration_sec for s in timeline)
    n_samples = total_sec * sr
    buf = np.zeros(n_samples, dtype=np.float32)

    # Notes pentatoniques douces (Do majeur pentatonique)
    notes = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 587.33, 659.25]

    cur = 0
    last_chap = ""
    for seg in timeline:
        s_start = cur
        s_end = cur + seg.duration_sec
        is_mp4 = seg.kind == "mp4"
        if not is_mp4:
            # Chime doux sur changement de chapitre
            if seg.chapter != last_chap:
                t0 = s_start * sr
                dur_c = min(int(0.65 * sr), n_samples - t0)
                if dur_c > 0:
                    tt = np.arange(dur_c, dtype=np.float32) / sr
                    env = np.exp(-tt * 6.5) * (1.0 - np.exp(-tt * 80.0))
                    tone = 0.08 * (np.sin(2 * np.pi * 523.25 * tt) + 0.5 * np.sin(2 * np.pi * 783.99 * tt)) * env
                    buf[t0 : t0 + dur_c] += tone

            # Pulses marimba discrets toutes les 0.5s
            steps = seg.duration_sec * 2
            for k in range(steps):
                t0 = int((s_start + k * 0.5) * sr)
                dur_p = min(int(0.45 * sr), n_samples - t0)
                if dur_p <= 0:
                    break
                freq = notes[(k + s_start) % len(notes)]
                tt = np.arange(dur_p, dtype=np.float32) / sr
                env = np.exp(-tt * 9.0) * (1.0 - np.exp(-tt * 120.0))
                buf[t0 : t0 + dur_p] += 0.045 * np.sin(2 * np.pi * freq * tt) * env

        last_chap = seg.chapter
        cur = s_end

    pcm = np.clip(buf * 32767.0, -32767, 32767).astype(np.int16)
    with wave.open(str(out_wav), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def add_looped_gif(se, name_prefix: str, gif_path: Path, channel: int, f_start: int, f_dur: int, cx: float, cy: float, size_px: float):
    """Place un GIF animé en boucle sur [f_start, f_start + f_dur) centré en (cx, cy) top-left."""
    ox = cx - 640.0
    oy = 360.0 - cy
    cursor = f_start
    end_f = f_start + f_dur
    idx = 0
    while cursor < end_f:
        st = se.strips.new_movie(f"{name_prefix}_{idx}", str(gif_path), channel, cursor)
        native = max(1, int(st.content_duration))
        ow = max(1, int(st.elements[0].orig_width))
        oh = max(1, int(st.elements[0].orig_height))
        scale = size_px / float(max(ow, oh))
        rem = end_f - cursor
        st.duration = min(native, rem)
        st.blend_type = "ALPHA_OVER"
        st.transform.scale_x = scale
        st.transform.scale_y = scale
        st.transform.offset_x = ox
        st.transform.offset_y = oy
        cursor += st.duration
        idx += 1


def write_index_markdown(timeline: list[Segment]):
    total_sec = sum(s.duration_sec for s in timeline)
    lines = [
        "# Index des Timecodes — Brainrot Garden Expansion V1.0 (Recap M5)",
        "",
        f"- **Vidéo :** [BrainrotGarden_Expansion_Recap_Final.mp4](file:///{str(OUT_VIDEO).replace(chr(92), '/')})",
        f"- **Résolution / FPS :** `1280×720` • `30 fps` • `H264 + AAC`",
        f"- **Durée totale :** **`{fmt_mmss(total_sec)}`** (`{total_sec} s` / `{total_sec * FPS}` frames)",
        f"- **Indicateur permanent (R6) :** Barre supérieure persistante `<Nom> | <Type> | <Étape> | <Lot> | <MM:SS>` synchronisée seconde par seconde.",
        "",
        "---",
        "",
        "## Table des Chapitres & Segments",
        "",
        "| Timecode | Durée | Chapitre | Sujet / Personnage | Type | Étape | Lot | Source Preuve |",
        "| --- | ---: | --- | --- | --- | --- | --- | --- |",
    ]

    cur = 0
    for seg in timeline:
        tc_range = f"`{fmt_mmss(cur)} - {fmt_mmss(cur + seg.duration_sec)}`"
        lines.append(
            f"| {tc_range} | {seg.duration_sec}s | {seg.chapter} | **{seg.nom}** ({seg.sub_title}) | {seg.type_str} | {seg.etape} | {seg.lot} | `{seg.evidence_path}` |"
        )
        cur += seg.duration_sec

    lines.extend([
        "",
        "---",
        "",
        "## Résumé par Chapitre",
        "",
    ])
    cur = 0
    chap_starts: list[tuple[str, int, int]] = []
    for seg in timeline:
        if not chap_starts or chap_starts[-1][0] != seg.chapter:
            chap_starts.append((seg.chapter, cur, cur + seg.duration_sec))
        else:
            prev_c, prev_s, _ = chap_starts[-1]
            chap_starts[-1] = (prev_c, prev_s, cur + seg.duration_sec)
        cur += seg.duration_sec

    for cname, cs, ce in chap_starts:
        lines.append(f"- **`{fmt_mmss(cs)} - {fmt_mmss(ce)}`** ({ce - cs}s) — **{cname}**")

    OUT_INDEX.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    t0 = time.time()
    if SCRATCH_DIR.exists():
        shutil.rmtree(SCRATCH_DIR)
    SLIDES_DIR.mkdir(parents=True, exist_ok=True)
    HUD_DIR.mkdir(parents=True, exist_ok=True)
    VERIFY_DIR.mkdir(parents=True, exist_ok=True)

    timeline = build_timeline()
    total_sec = sum(s.duration_sec for s in timeline)
    total_frames = total_sec * FPS
    print(f"Timeline: {len(timeline)} segments, {total_sec}s ({fmt_mmss(total_sec)}), {total_frames} frames")

    # 1. Génération des slides PNG + bandeau HUD 1-seconde
    slide_paths: dict[int, Path] = {}
    cur_sec = 0
    for idx, seg in enumerate(timeline):
        if seg.kind != "mp4":
            sp = SLIDES_DIR / f"slide_{idx:03d}.png"
            p = seg.payload
            if seg.kind == "title":
                make_title_slide(sp, p["kicker"], p["title"], p["subtitle"], p["bullets"], p["accent"])
            elif seg.kind == "before_after":
                make_before_after_slide(sp, p["heading"], p["before"], p["after"], p["before_note"], p["after_note"])
            elif seg.kind == "single_img":
                make_single_image_slide(sp, p["img"], p["caption"], p["accent"])
            elif seg.kind == "two_images":
                make_two_images_slide(sp, p["heading"], p["left"], p["left_label"], p["right"], p["right_label"])
            elif seg.kind == "hero_blender":
                make_hero_blender_slide(sp, p["folder"], p["species"], p["subtitle"], p["accent"])
            elif seg.kind == "dual_blender":
                make_dual_blender_slide(sp, p["folder"], p["sp_a"], p["note_a"], p["sp_b"], p["note_b"], p["accent"])
            elif seg.kind == "trio_herbs_blender":
                make_trio_herbs_blender_slide(sp, p["folder"], p["specs"], p["accent"])
            slide_paths[idx] = sp

        for offset_s in range(seg.duration_sec):
            sec = cur_sec + offset_s
            hp = HUD_DIR / f"hud_{sec:04d}.png"
            build_hud_bar_png(hp, seg.nom, seg.type_str, seg.etape, seg.lot, sec)

        cur_sec += seg.duration_sec

    bgm_wav = SCRATCH_DIR / "recap_bgm.wav"
    generate_bgm_wav(bgm_wav, timeline)
    print(f"Assets prepped in {time.time() - t0:.2f}s")

    # 2. Assemblage Blender 5.3 VSE
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.resolution_x = W
    scene.render.resolution_y = H
    scene.render.resolution_percentage = 100
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.frame_start = 1
    scene.frame_end = total_frames

    scene.sequence_editor_create()
    se = scene.sequence_editor

    # Fond continu sombre GW2 sur canal 1
    bg_strip = se.strips.new_effect("BG_Color", "COLOR", 1, frame_start=1, length=total_frames)
    bg_strip.color = (28 / 255.0, 43 / 255.0, 58 / 255.0)

    # Piste BGM douce sur canal 4
    bgm_strip = se.strips.new_sound("BGM_Underscore", str(bgm_wav), 4, 1)
    bgm_strip.volume = 0.85

    cur_sec = 0
    for idx, seg in enumerate(timeline):
        f_start = cur_sec * FPS + 1
        f_dur = seg.duration_sec * FPS

        if seg.kind == "mp4":
            mp4_path = str(seg.payload["mp4"])
            mv = se.strips.new_movie(f"MP4_{idx:03d}", mp4_path, 2, f_start)
            mv_native = max(1, int(mv.content_duration))
            mv.duration = min(mv_native, f_dur)
            ow = max(1, int(mv.elements[0].orig_width))
            oh = max(1, int(mv.elements[0].orig_height))
            fit_scale = min(float(W) / float(ow), float(H - HUD_H) / float(oh))
            mv.transform.scale_x = fit_scale
            mv.transform.scale_y = fit_scale
            mv.transform.offset_y = -float(HUD_H) / 2.0
            mv.blend_type = "ALPHA_OVER"

            snd = se.strips.new_sound(f"AUD_{idx:03d}", mp4_path, 5, f_start)
            snd.volume = 1.0
        else:
            sp = slide_paths[idx]
            img_st = se.strips.new_image(f"SLIDE_{idx:03d}", str(sp), 2, f_start)
            img_st.duration = f_dur
            img_st.blend_type = "ALPHA_OVER"

            if seg.kind == "hero_blender":
                add_looped_gif(se, f"GIF_{idx}", seg.payload["gif"], 3, f_start, f_dur, 940.0, 568.0, 240.0)
            elif seg.kind == "dual_blender":
                add_looped_gif(se, f"GIFA_{idx}", seg.payload["gif_a"], 3, f_start, f_dur, 512.0, 558.0, 210.0)
                add_looped_gif(se, f"GIFB_{idx}", seg.payload["gif_b"], 3, f_start, f_dur, 1146.0, 558.0, 210.0)
            elif seg.kind == "trio_herbs_blender":
                cxs = [220.0, 640.0, 1060.0]
                for gi, gp in enumerate(seg.payload["gifs"]):
                    add_looped_gif(se, f"GIFT_{idx}_{gi}", gp, 3, f_start, f_dur, cxs[gi], 542.0, 240.0)

        cur_sec += seg.duration_sec

    # Canal 10 : bandeau HUD permanent 1-seconde-steppé sur toute la durée
    for sec in range(total_sec):
        hp = HUD_DIR / f"hud_{sec:04d}.png"
        hst = se.strips.new_image(f"HUD_{sec:04d}", str(hp), 10, sec * FPS + 1)
        hst.duration = FPS
        hst.blend_type = "ALPHA_OVER"
        hst.transform.offset_y = (H - HUD_H) / 2.0  # Centre y=28 -> y=0..56

    # 3. Export MP4 H264 + AAC
    scene.render.image_settings.media_type = "VIDEO"
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format = "MPEG4"
    scene.render.ffmpeg.codec = "H264"
    scene.render.ffmpeg.constant_rate_factor = "HIGH"
    scene.render.ffmpeg.ffmpeg_preset = "GOOD"
    scene.render.ffmpeg.audio_codec = "AAC"
    scene.render.ffmpeg.audio_bitrate = 192
    scene.render.filepath = str(OUT_VIDEO)

    print("Rendering final MP4 to:", OUT_VIDEO)
    bpy.ops.render.render(animation=True)
    print(f"Render complete in {time.time() - t0:.2f}s -> {OUT_VIDEO} ({OUT_VIDEO.stat().st_size} bytes)")

    # 4. Écriture de INDEX_TIMECODES.md exactement synchronisé
    write_index_markdown(timeline)
    print("Wrote index:", OUT_INDEX)

    # 5. Extraction de 8 frames de vérification depuis le MP4 rendu
    check_secs = [1, 6, 36, 84, 120, 164, 222, 272, 283]
    v_scene = bpy.data.scenes.new("Verify")
    v_scene.render.resolution_x = W
    v_scene.render.resolution_y = H
    v_scene.render.resolution_percentage = 100
    v_scene.view_settings.view_transform = "Standard"
    v_scene.sequence_editor_create()
    v_st = v_scene.sequence_editor.strips.new_movie("rendered", str(OUT_VIDEO), 1, 1)
    v_scene.render.image_settings.media_type = "IMAGE"
    v_scene.render.image_settings.file_format = "PNG"
    bpy.context.window.scene = v_scene
    for s_chk in check_secs:
        if s_chk < total_sec:
            v_scene.frame_set(s_chk * FPS + 10)
            v_scene.render.filepath = str(VERIFY_DIR / f"verify_{s_chk:03d}s.png")
            bpy.ops.render.render(write_still=True)
    print("Extracted verification frames into:", VERIFY_DIR)


if __name__ == "__main__":
    main()
