"""Outil réutilisable de bandeau indicateur permanent pour les previews Brainrot Garden.

Ajoute un bandeau lisible et propre sur toute image PNG ou frame GIF :
    <Name> | <Type> | <Step> | <Lot> | <Timecode>

Utilise uniquement Python stdlib + NumPy (+ `bpy.data.images` ou `png_io` pur NumPy hors Blender, zéro dépendance Pillow).
"""

from pathlib import Path
import sys
import numpy as np

try:
    import bpy  # type: ignore
except ImportError:
    bpy = None

_TEX_GEN_DIR = Path(__file__).resolve().parent.parent / "assets" / "rework_v228" / "textures_gen"
if str(_TEX_GEN_DIR) not in sys.path:
    sys.path.insert(0, str(_TEX_GEN_DIR))
import png_io as _png_io  # noqa: E402

# Police bitmap 5x7 complète (majuscules, minuscules mappées ou supportées, chiffres, ponctuation)
FONT_5X7: dict[str, tuple[str, ...]] = {
    " ": ("00000", "00000", "00000", "00000", "00000", "00000", "00000"),
    "|": ("00100", "00100", "00100", "00100", "00100", "00100", "00100"),
    "-": ("00000", "00000", "00000", "11111", "00000", "00000", "00000"),
    "_": ("00000", "00000", "00000", "00000", "00000", "00000", "11111"),
    ":": ("00000", "00100", "00100", "00000", "00100", "00100", "00000"),
    ".": ("00000", "00000", "00000", "00000", "00000", "01100", "01100"),
    ",": ("00000", "00000", "00000", "00000", "00100", "00100", "01000"),
    "/": ("00001", "00010", "00100", "00100", "01000", "10000", "00000"),
    "+": ("00000", "00100", "00100", "11111", "00100", "00100", "00000"),
    "(": ("00010", "00100", "01000", "01000", "01000", "00100", "00010"),
    ")": ("01000", "00100", "00010", "00010", "00010", "00100", "01000"),
    "0": ("01110", "10001", "10011", "10101", "11001", "10001", "01110"),
    "1": ("00100", "01100", "00100", "00100", "00100", "00100", "01110"),
    "2": ("01110", "10001", "00001", "00110", "01000", "10000", "11111"),
    "3": ("11110", "00001", "00001", "01110", "00001", "00001", "11110"),
    "4": ("00010", "00110", "01010", "10010", "11111", "00010", "00010"),
    "5": ("11111", "10000", "11110", "00001", "00001", "10001", "01110"),
    "6": ("00110", "01000", "10000", "11110", "10001", "10001", "01110"),
    "7": ("11111", "00001", "00010", "00100", "01000", "01000", "01000"),
    "8": ("01110", "10001", "10001", "01110", "10001", "10001", "01110"),
    "9": ("01110", "10001", "10001", "01111", "00001", "00010", "01100"),
    "A": ("01110", "10001", "10001", "11111", "10001", "10001", "10001"),
    "B": ("11110", "10001", "10001", "11110", "10001", "10001", "11110"),
    "C": ("01110", "10001", "10000", "10000", "10000", "10001", "01110"),
    "D": ("11100", "10010", "10001", "10001", "10001", "10010", "11100"),
    "E": ("11111", "10000", "10000", "11110", "10000", "10000", "11111"),
    "F": ("11111", "10000", "10000", "11110", "10000", "10000", "10000"),
    "G": ("01110", "10001", "10000", "10111", "10001", "10001", "01111"),
    "H": ("10001", "10001", "10001", "11111", "10001", "10001", "10001"),
    "I": ("01110", "00100", "00100", "00100", "00100", "00100", "01110"),
    "J": ("00111", "00010", "00010", "00010", "10010", "10010", "01100"),
    "K": ("10001", "10010", "10100", "11000", "10100", "10010", "10001"),
    "L": ("10000", "10000", "10000", "10000", "10000", "10000", "11111"),
    "M": ("10001", "11011", "10101", "10101", "10001", "10001", "10001"),
    "N": ("10001", "11001", "10101", "10011", "10001", "10001", "10001"),
    "O": ("01110", "10001", "10001", "10001", "10001", "10001", "01110"),
    "P": ("11110", "10001", "10001", "11110", "10000", "10000", "10000"),
    "Q": ("01110", "10001", "10001", "10001", "10101", "10010", "01101"),
    "R": ("11110", "10001", "10001", "11110", "10100", "10010", "10001"),
    "S": ("01111", "10000", "10000", "01110", "00001", "00001", "11110"),
    "T": ("11111", "00100", "00100", "00100", "00100", "00100", "00100"),
    "U": ("10001", "10001", "10001", "10001", "10001", "10001", "01110"),
    "V": ("10001", "10001", "10001", "10001", "10001", "01010", "00100"),
    "W": ("10001", "10001", "10001", "10101", "10101", "11011", "10001"),
    "X": ("10001", "10001", "01010", "00100", "01010", "10001", "10001"),
    "Y": ("10001", "10001", "01010", "00100", "00100", "00100", "00100"),
    "Z": ("11111", "00001", "00010", "00100", "01000", "10000", "11111"),
    "a": ("00000", "00000", "01110", "00001", "01111", "10001", "01111"),
    "b": ("10000", "10000", "11110", "10001", "10001", "10001", "11110"),
    "c": ("00000", "00000", "01110", "10001", "10000", "10001", "01110"),
    "d": ("00001", "00001", "01111", "10001", "10001", "10001", "01111"),
    "e": ("00000", "00000", "01110", "10001", "11111", "10000", "01110"),
    "f": ("00110", "01001", "01000", "11100", "01000", "01000", "01000"),
    "g": ("00000", "00000", "01111", "10001", "01111", "00001", "01110"),
    "h": ("10000", "10000", "11110", "10001", "10001", "10001", "10001"),
    "i": ("00100", "00000", "01100", "00100", "00100", "00100", "01110"),
    "j": ("00010", "00000", "00110", "00010", "00010", "10010", "01100"),
    "k": ("10000", "10000", "10010", "10100", "11000", "10100", "10010"),
    "l": ("01100", "00100", "00100", "00100", "00100", "00100", "01110"),
    "m": ("00000", "00000", "11010", "10101", "10101", "10001", "10001"),
    "n": ("00000", "00000", "11110", "10001", "10001", "10001", "10001"),
    "o": ("00000", "00000", "01110", "10001", "10001", "10001", "01110"),
    "p": ("00000", "00000", "11110", "10001", "11110", "10000", "10000"),
    "q": ("00000", "00000", "01111", "10001", "01111", "00001", "00001"),
    "r": ("00000", "00000", "10110", "11001", "10000", "10000", "10000"),
    "s": ("00000", "00000", "01111", "10000", "01110", "00001", "11110"),
    "t": ("01000", "01000", "11100", "01000", "01000", "01001", "00110"),
    "u": ("00000", "00000", "10001", "10001", "10001", "10011", "01101"),
    "v": ("00000", "00000", "10001", "10001", "10001", "01010", "00100"),
    "w": ("00000", "00000", "10001", "10001", "10101", "10101", "01010"),
    "x": ("00000", "00000", "10001", "01010", "00100", "01010", "10001"),
    "y": ("00000", "00000", "10001", "10001", "01111", "00001", "01110"),
    "z": ("00000", "00000", "11111", "00010", "00100", "01000", "11111"),
    "é": ("00010", "00100", "01110", "10001", "11111", "10000", "01110"),
    "è": ("01000", "00100", "01110", "10001", "11111", "10000", "01110"),
    "ê": ("00100", "01010", "01110", "10001", "11111", "10000", "01110"),
    "à": ("01000", "00100", "01110", "00001", "01111", "10001", "01111"),
}


def stamp_indicator_rgb(
    rgb_u8: np.ndarray,
    text: str,
    accent_rgb: tuple[int, int, int] = (255, 216, 89),
    position: str = "bottom",
) -> np.ndarray:
    """Incruste un bandeau permanent GW2 `#1C2B3A` bordé `#A9BDC4` sur une image RGB uint8."""
    out = rgb_u8.copy()
    h, w, _ = out.shape

    scale = max(1, min(3, w // 360))
    if w >= 900 and scale < 2:
        scale = 2
    char_w = 5 * scale
    char_h = 7 * scale
    gap = 1 * scale

    # Réduit automatiquement l'échelle si la chaîne est plus large que l'image
    while scale > 1 and (len(text) * (char_w + gap) + 28 * scale) > (w - 16):
        scale -= 1
        char_w = 5 * scale
        char_h = 7 * scale
        gap = 1 * scale

    text_w = len(text) * (char_w + gap) - gap
    pad_x = 10 * scale
    pad_y = 6 * scale
    accent_w = 5 * scale
    box_w = min(w - 12, text_w + pad_x * 2 + accent_w + 8 * scale)
    box_h = char_h + pad_y * 2

    x0 = 8
    y0 = (h - box_h - 8) if position == "bottom" else 8
    x1 = min(w, x0 + box_w)
    y1 = min(h, y0 + box_h)

    # Fond bleu-ardoise profond translucide (alpha ~ 0.86)
    roi = out[y0:y1, x0:x1].astype(np.float32)
    bg = np.array([24.0, 38.0, 54.0], dtype=np.float32)
    out[y0:y1, x0:x1] = np.clip(roi * 0.14 + bg * 0.86, 0, 255).astype(np.uint8)

    # Bordure acier-menthe GW2 (#A9BDC4)
    bdr = np.array([169, 189, 196], dtype=np.uint8)
    bt = max(1, scale)
    out[y0 : y0 + bt, x0:x1] = bdr
    out[y1 - bt : y1, x0:x1] = bdr
    out[y0:y1, x0 : x0 + bt] = bdr
    out[y0:y1, x1 - bt : x1] = bdr

    # Barre accent verticale à gauche
    ax0 = x0 + bt + 3 * scale
    ax1 = min(x1 - bt, ax0 + accent_w)
    ay0 = y0 + bt + 2 * scale
    ay1 = y1 - bt - 2 * scale
    out[ay0:ay1, ax0:ax1] = np.array(accent_rgb, dtype=np.uint8)

    # Rendu du texte blanc-crème net avec légère ombre portée
    tx = ax1 + 6 * scale
    ty = y0 + pad_y
    fg = np.array([245, 249, 252], dtype=np.uint8)
    sh = np.array([10, 16, 24], dtype=np.uint8)

    for ch in text:
        glyph = FONT_5X7.get(ch) or FONT_5X7.get(ch.upper()) or FONT_5X7[" "]
        if tx + char_w >= x1 - 4:
            break
        for row_i, row_str in enumerate(glyph):
            for col_i, bit in enumerate(row_str):
                if bit == "1":
                    px0 = tx + col_i * scale
                    py0 = ty + row_i * scale
                    if py0 + scale + 1 < y1 and px0 + scale + 1 < x1:
                        out[py0 + 1 : py0 + scale + 1, px0 + 1 : px0 + scale + 1] = sh
                    if py0 + scale <= y1 and px0 + scale <= x1:
                        out[py0 : py0 + scale, px0 : px0 + scale] = fg
        tx += char_w + gap
    return out


def stamp_indicator_file(png_path: str | Path, text: str, accent_rgb: tuple[int, int, int] = (255, 216, 89), position: str = "bottom"):
    """Charge un PNG (RGB ou RGBA), incruste le bandeau permanent et ré-enregistre."""
    p = Path(png_path)
    if bpy is not None:
        img = bpy.data.images.load(str(p), check_existing=False)
        try:
            w, h = img.size[0], img.size[1]
            arr = np.asarray(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
            rgb = np.clip(arr[::-1, :, :3] * 255.0 + 0.5, 0, 255).astype(np.uint8)
            alpha = arr[::-1, :, 3:4].copy()
            stamped = stamp_indicator_rgb(rgb, text, accent_rgb=accent_rgb, position=position)
            rgba_out = np.concatenate([stamped.astype(np.float32) / 255.0, alpha], axis=2)
            img.pixels.foreach_set(rgba_out[::-1, :, :].ravel())
            img.filepath_raw = str(p)
            img.file_format = "PNG"
            img.save()
        finally:
            bpy.data.images.remove(img)
    else:
        raw, _ = _png_io.read_png_raw(p)
        rgb = raw[:, :, :3]
        stamped = stamp_indicator_rgb(rgb, text, accent_rgb=accent_rgb, position=position)
        if raw.shape[2] == 4:
            out_arr = np.concatenate([stamped, raw[:, :, 3:4]], axis=2)
            _png_io.write_rgba_png(p, out_arr)
        else:
            _png_io.write_rgb_png(p, stamped)


def save_rgb_png(rgb_u8: np.ndarray, out_png: str | Path):
    if bpy is not None:
        h, w, _ = rgb_u8.shape
        img = bpy.data.images.new("_tmp_hud_rgb", width=w, height=h, alpha=False)
        try:
            rgba = np.ones((h, w, 4), dtype=np.float32)
            rgba[:, :, :3] = rgb_u8[::-1, :, :] / 255.0
            img.pixels.foreach_set(rgba.ravel())
            img.filepath_raw = str(out_png)
            img.file_format = "PNG"
            img.save()
        finally:
            bpy.data.images.remove(img)
    else:
        _png_io.write_rgb_png(out_png, rgb_u8)


def load_rgb_png(png_path: str | Path) -> np.ndarray:
    if bpy is not None:
        img = bpy.data.images.load(str(png_path), check_existing=False)
        try:
            w, h = img.size[0], img.size[1]
            arr = np.asarray(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
            return np.clip(arr[::-1, :, :3] * 255.0 + 0.5, 0, 255).astype(np.uint8)
        finally:
            bpy.data.images.remove(img)
    return _png_io.read_png_rgb(png_path)


def draw_text_rgb(
    rgb_u8: np.ndarray,
    text: str,
    x: int,
    y: int,
    scale: int = 2,
    fg_rgb: tuple[int, int, int] = (245, 249, 252),
    shadow_rgb: tuple[int, int, int] | None = (10, 16, 24),
) -> np.ndarray:
    """Dessine une chaîne bitmap 5x7 nette sur `rgb_u8` aux coordonnées (x, y)."""
    h, w, _ = rgb_u8.shape
    char_w = 5 * scale
    gap = 1 * scale
    fg = np.array(fg_rgb, dtype=np.uint8)
    sh = np.array(shadow_rgb, dtype=np.uint8) if shadow_rgb is not None else None
    tx = int(x)
    ty = int(y)
    for ch in text:
        glyph = FONT_5X7.get(ch) or FONT_5X7.get(ch.upper()) or FONT_5X7[" "]
        if tx + char_w >= w:
            break
        for row_i, row_str in enumerate(glyph):
            for col_i, bit in enumerate(row_str):
                if bit == "1":
                    px0 = tx + col_i * scale
                    py0 = ty + row_i * scale
                    if px0 < 0 or py0 < 0:
                        continue
                    if sh is not None and py0 + scale + 1 <= h and px0 + scale + 1 <= w:
                        rgb_u8[py0 + 1 : py0 + scale + 1, px0 + 1 : px0 + scale + 1] = sh
                    if py0 + scale <= h and px0 + scale <= w:
                        rgb_u8[py0 : py0 + scale, px0 : px0 + scale] = fg
        tx += char_w + gap
    return rgb_u8


def resize_rgb_bilinear(rgb_u8: np.ndarray, target_w: int, target_h: int) -> np.ndarray:
    """Redimensionne une image RGB uint8 en bilinéaire pur NumPy avec conservation de netteté."""
    src_h, src_w, _ = rgb_u8.shape
    if src_h == target_h and src_w == target_w:
        return rgb_u8.copy()
    u = np.linspace(0.0, src_w - 1.0, target_w, dtype=np.float32)[None, :]
    v = np.linspace(0.0, src_h - 1.0, target_h, dtype=np.float32)[:, None]
    x0 = np.floor(u).astype(np.int32)
    y0 = np.floor(v).astype(np.int32)
    x1 = np.minimum(x0 + 1, src_w - 1)
    y1 = np.minimum(y0 + 1, src_h - 1)
    fx = (u - x0)[:, :, None]
    fy = (v - y0)[:, :, None]
    src = rgb_u8.astype(np.float32)
    out = (src[y0, x0] * (1.0 - fx) + src[y0, x1] * fx) * (1.0 - fy) + (
        src[y1, x0] * (1.0 - fx) + src[y1, x1] * fx
    ) * fy
    return np.clip(out + 0.5, 0, 255).astype(np.uint8)


def _letterbox_panel(img_rgb: np.ndarray, panel_w: int, panel_h: int, bg_rgb=(28, 43, 58)) -> np.ndarray:
    sh, sw, _ = img_rgb.shape
    scale = min(panel_w / max(1, sw), panel_h / max(1, sh))
    nw = max(1, int(round(sw * scale)))
    nh = max(1, int(round(sh * scale)))
    resized = resize_rgb_bilinear(img_rgb, nw, nh)
    canvas = np.empty((panel_h, panel_w, 3), dtype=np.uint8)
    canvas[:, :] = np.array(bg_rgb, dtype=np.uint8)
    ox = (panel_w - nw) // 2
    oy = (panel_h - nh) // 2
    canvas[oy : oy + nh, ox : ox + nw] = resized
    return canvas


def build_5col_comparison_sheet(
    panel_paths: list[str | Path | None],
    headers: list[str],
    out_png: str | Path,
    title_text: str,
    panel_size: int = 480,
) -> Path:
    """Assemble une planche comparative 5 colonnes avec en-têtes GW2 et bandeau HUD permanent."""
    if len(panel_paths) != 5 or len(headers) != 5:
        raise ValueError("build_5col_comparison_sheet attend exactement 5 panneaux et 5 en-têtes")

    header_h = 44
    footer_h = 54
    border = 4
    col_w = panel_size
    total_w = col_w * 5 + border * 6
    total_h = header_h + panel_size + footer_h + border * 2

    sheet = np.empty((total_h, total_w, 3), dtype=np.uint8)
    sheet[:, :] = np.array([28, 43, 58], dtype=np.uint8)  # #1C2B3A ardoise GW2
    steel = np.array([169, 189, 196], dtype=np.uint8)  # #A9BDC4 acier-menthe

    # Bordures extérieures et séparateurs verticaux
    sheet[0:border, :] = steel
    sheet[-border:, :] = steel
    for idx in range(6):
        bx = idx * (col_w + border)
        sheet[:, bx : bx + border] = steel

    header_accents = [
        (169, 189, 196),
        (190, 190, 200),
        (235, 95, 95),
        (95, 205, 255),
        (255, 216, 89),
    ]

    for i, (p_path, hdr) in enumerate(zip(panel_paths, headers)):
        x0 = border + i * (col_w + border)
        y_hdr = border
        y_img = border + header_h

        # Bandeau en-tête de colonne
        sheet[y_hdr : y_hdr + header_h, x0 : x0 + col_w] = np.array([38, 56, 75], dtype=np.uint8)
        sheet[y_hdr + header_h - 3 : y_hdr + header_h, x0 : x0 + col_w] = np.array(header_accents[i], dtype=np.uint8)
        draw_text_rgb(sheet, hdr, x0 + 14, y_hdr + 13, scale=2, fg_rgb=header_accents[i])

        if p_path is not None and Path(p_path).is_file():
            raw, _ = _png_io.read_png_raw(p_path)
            if raw.shape[2] == 4:
                # Composite proprement sur fond bleu-ardoise si portrait/PNG transparent
                a = raw[:, :, 3:4].astype(np.float32) / 255.0
                bg = np.array([28.0, 43.0, 58.0], dtype=np.float32)
                rgb = np.clip(raw[:, :, :3].astype(np.float32) * a + bg * (1.0 - a), 0, 255).astype(np.uint8)
            else:
                rgb = raw[:, :, :3]
            panel = _letterbox_panel(rgb, col_w, panel_size)
        else:
            panel = np.empty((panel_size, col_w, 3), dtype=np.uint8)
            panel[:, :] = np.array([24, 34, 46], dtype=np.uint8)
            draw_text_rgb(panel, "ABSENT / N.A.", max(12, col_w // 2 - 90), panel_size // 2 - 10, scale=2, fg_rgb=(220, 120, 120))

        sheet[y_img : y_img + panel_size, x0 : x0 + col_w] = panel

    sheet = stamp_indicator_rgb(sheet, title_text, accent_rgb=(255, 216, 89), position="bottom")
    _png_io.write_rgb_png(out_png, sheet)
    return Path(out_png)
