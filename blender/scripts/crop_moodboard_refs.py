"""
Découpe proprement Tournesol Skibidi et Pisto-Sigma depuis
moodboard_fusion/images/v1_02_plantes_3d_roster.jpg (1344x756)
en 2 PNG carrés 512x512 sur fond dégradé naturel sans débordement voisin.
"""

import os
import bpy
import numpy as np

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC_PATH = os.path.abspath(os.path.join(ROOT_DIR, "..", "moodboard_fusion", "images", "v1_02_plantes_3d_roster.jpg"))
OUT_DIR = os.path.join(ROOT_DIR, "refs")


def resize_bilinear(src: np.ndarray, out_h: int, out_w: int) -> np.ndarray:
    in_h, in_w, ch = src.shape
    ys = np.linspace(0, in_h - 1, out_h, dtype=np.float32)
    xs = np.linspace(0, in_w - 1, out_w, dtype=np.float32)
    y0 = np.floor(ys).astype(np.int32)
    x0 = np.floor(xs).astype(np.int32)
    y1 = np.minimum(y0 + 1, in_h - 1)
    x1 = np.minimum(x0 + 1, in_w - 1)
    wy = (ys - y0)[:, None, None]
    wx = (xs - x0)[None, :, None]

    top = src[y0][:, x0] * (1.0 - wx) + src[y0][:, x1] * wx
    bot = src[y1][:, x0] * (1.0 - wx) + src[y1][:, x1] * wx
    return top * (1.0 - wy) + bot * wy


def make_square_ref(src_arr: np.ndarray, bg_col_strip: np.ndarray, x0: int, x1: int, y_top0: int, y_top1: int, out_path: str, name: str):
    H, W, _ = src_arr.shape
    # Conversion y_top -> indices bas-vers-haut Blender
    r0 = max(0, H - y_top1)
    r1 = min(H, H - y_top0)
    crop = src_arr[r0:r1, x0:x1, :].copy()
    bg_slice = bg_col_strip[r0:r1, :].copy()  # shape (ch, 4)

    ch, cw, _ = crop.shape
    side = max(ch, cw) + 32
    canvas = np.zeros((side, side, 4), dtype=np.float32)

    # Remplit tout le fond carre avec le degrade vertical naturel du moodboard
    y_pad_top = (side - ch) // 2
    y_pad_bot = side - ch - y_pad_top
    top_col = bg_slice[-1:, :]
    bot_col = bg_slice[0:1, :]
    full_bg_col = np.vstack([
        np.repeat(bot_col, y_pad_top, axis=0),
        bg_slice,
        np.repeat(top_col, y_pad_bot, axis=0),
    ])
    canvas[:, :, :] = full_bg_col[:, None, :]

    x_off = (side - cw) // 2
    # Fondu doux de 8px sur les bords gauche/droit/haut/bas de l'insert
    alpha_mask = np.ones((ch, cw), dtype=np.float32)
    fade = 10
    for k in range(fade):
        w = (k + 1) / (fade + 1)
        alpha_mask[:, k] = np.minimum(alpha_mask[:, k], w)
        alpha_mask[:, cw - 1 - k] = np.minimum(alpha_mask[:, cw - 1 - k], w)
        alpha_mask[k, :] = np.minimum(alpha_mask[k, :], w)
        alpha_mask[ch - 1 - k, :] = np.minimum(alpha_mask[ch - 1 - k], w)

    target_patch = canvas[y_pad_top:y_pad_top + ch, x_off:x_off + cw, :]
    canvas[y_pad_top:y_pad_top + ch, x_off:x_off + cw, :] = (
        target_patch * (1.0 - alpha_mask[..., None]) + crop * alpha_mask[..., None]
    )

    out_512 = resize_bilinear(canvas, 512, 512).astype(np.float32)
    out_512[..., 3] = 1.0

    out_img = bpy.data.images.new(name, width=512, height=512, alpha=True)
    out_img.colorspace_settings.name = "sRGB"
    out_img.pixels.foreach_set(np.ascontiguousarray(out_512, dtype=np.float32).ravel())
    out_img.filepath_raw = out_path
    out_img.file_format = "PNG"
    out_img.save()


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    img = bpy.data.images.load(SRC_PATH)
    w, h = img.size[0], img.size[1]
    arr = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))

    # Bande de fond pure tout a gauche (x=6..14) moyennée horizontalement
    bg_col_strip = np.mean(arr[:, 6:14, :], axis=1)

    make_square_ref(
        arr, bg_col_strip,
        x0=28, x1=238, y_top0=235, y_top1=585,
        out_path=os.path.join(OUT_DIR, "TournesolSkibidi_ref.png"),
        name="TournesolSkibidi_ref",
    )
    make_square_ref(
        arr, bg_col_strip,
        x0=244, x1=412, y_top0=270, y_top1=570,
        out_path=os.path.join(OUT_DIR, "PistoSigma_ref.png"),
        name="PistoSigma_ref",
    )
    print("Cropped 512x512 reference images saved cleanly.")


if __name__ == "__main__":
    main()
