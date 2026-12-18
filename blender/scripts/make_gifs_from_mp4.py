"""
Decode Studio MP4 via Blender 5.3 VSE and encode looping GIF89a files with pure Python + NumPy.

Usage:
  1) Contact sheet + resized frame cache (~12 fps):
     blender -b --python make_gifs_from_mp4.py -- --mode probe
  2) Build 3 looping GIFs from exact MP4 frame ranges (at 30 fps source or cached indices):
     blender -b --python make_gifs_from_mp4.py -- --mode gifs --idle 60:145 --shoot 170:315 --hit 325:440
"""

import argparse
import glob
import os
import struct
import sys
import numpy as np
import bpy

MP4_PATH = r"c:\Users\steve\Desktop\Roblox\docs\previews\step27_ab\Step27_AB_Full_Comparison.mp4"
OUT_DIR = r"c:\Users\steve\Desktop\Roblox\docs\previews\step27_ab"
CACHE_DIR = r"C:\Users\steve\.gemini\antigravity\brain\5ab0c89d-7fd5-4efe-9fa8-aaec22455450\scratch\step27_mp4_cache"


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--mode", choices=["probe", "gifs"], default="probe")
    p.add_argument("--mp4", default=MP4_PATH)
    p.add_argument("--out-dir", default=OUT_DIR)
    p.add_argument("--cache-dir", default=CACHE_DIR)
    p.add_argument("--prefix", default="Step27_AB")
    p.add_argument("--idle-name", default=None)
    p.add_argument("--shoot-name", default=None)
    p.add_argument("--hit-name", default=None)
    p.add_argument("--idle", default="60:145")
    p.add_argument("--shoot", default="175:315")
    p.add_argument("--hit", default="330:440")
    p.add_argument("--width", type=int, default=480)
    p.add_argument("--height", type=int, default=260)
    p.add_argument("--step", type=int, default=3)  # every 3rd source frame (~10 fps)
    return p.parse_args(argv)


def setup_vse_scene(mp4_path: str, width: int, height: int):
    scene = bpy.context.scene
    for obj in list(scene.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    if scene.sequence_editor is None:
        scene.sequence_editor_create()
    seq_ed = scene.sequence_editor
    strips = getattr(seq_ed, "strips", None)
    if strips is None:
        strips = getattr(seq_ed, "sequences", None)
    for st in list(strips):
        strips.remove(st)
    strip = strips.new_movie(name="StudioCap", filepath=mp4_path, channel=1, frame_start=1)
    src_len = int(getattr(strip, "frame_duration", 719) or 719)
    # Met à l'échelle la bande 2064x1120 vers la résolution de sortie (480x260) sans recadrage
    orig_w = int(getattr(strip.elements[0], "orig_width", 2064) or 2064) if getattr(strip, "elements", None) else 2064
    orig_h = int(getattr(strip.elements[0], "orig_height", 1120) or 1120) if getattr(strip, "elements", None) else 1120
    if orig_w > 0 and orig_h > 0:
        strip.transform.scale_x = width / float(orig_w)
        strip.transform.scale_y = height / float(orig_h)
    scene.render.use_sequencer = True
    scene.render.resolution_x = width
    scene.render.resolution_y = height
    scene.render.resolution_percentage = 100
    scene.render.image_settings.media_type = "IMAGE"
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    return scene, src_len


def render_vse_frame(scene, frame_idx: int, out_png: str):
    scene.frame_set(frame_idx)
    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)


def load_png_rgb_u8(png_path: str) -> np.ndarray:
    img = bpy.data.images.load(png_path, check_existing=False)
    try:
        w, h = img.size[0], img.size[1]
        arr = np.asarray(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
        # Blender images are bottom-to-top; flip vertically for top-to-bottom GIF scanlines
        rgb = np.clip(arr[::-1, :, :3] * 255.0 + 0.5, 0, 255).astype(np.uint8)
        return rgb
    finally:
        bpy.data.images.remove(img)


def save_rgb_png(rgb_u8: np.ndarray, out_png: str):
    h, w, _ = rgb_u8.shape
    img = bpy.data.images.new("_tmp_grid", width=w, height=h, alpha=False)
    try:
        rgba = np.ones((h, w, 4), dtype=np.float32)
        rgba[:, :, :3] = rgb_u8[::-1, :, :] / 255.0
        img.pixels.foreach_set(rgba.ravel())
        img.filepath_raw = out_png
        img.file_format = "PNG"
        img.save()
    finally:
        bpy.data.images.remove(img)


def build_palette_666_plus_gray() -> np.ndarray:
    # 6*6*6 = 216 uniform color cube + 40 gray levels = 256 colors
    r = np.repeat(np.linspace(0, 255, 6, dtype=np.uint8), 36)
    g = np.tile(np.repeat(np.linspace(0, 255, 6, dtype=np.uint8), 6), 6)
    b = np.tile(np.linspace(0, 255, 6, dtype=np.uint8), 36)
    cube = np.stack([r, g, b], axis=1)
    grays = np.linspace(4, 251, 40, dtype=np.uint8)
    g_pal = np.stack([grays, grays, grays], axis=1)
    return np.vstack([cube, g_pal]).astype(np.uint8)


def build_adaptive_palette_256(frames_rgb: list[np.ndarray]) -> np.ndarray:
    """Fast median-cut 256-color palette built directly from the clip's frames."""
    samples = []
    for f in frames_rgb[:: max(1, len(frames_rgb) // 10)]:
        samples.append(f[::3, ::3, :].reshape(-1, 3))
    pts = np.vstack(samples)
    if len(pts) > 30000:
        idx = np.linspace(0, len(pts) - 1, 30000, dtype=np.int32)
        pts = pts[idx]

    buckets = [pts]
    while len(buckets) < 256:
        # Split bucket with largest range on widest channel (or largest count if small)
        best_i = -1
        best_span = -1
        best_ch = 0
        for i, b in enumerate(buckets):
            if len(b) < 2:
                continue
            mins = b.min(axis=0)
            maxs = b.max(axis=0)
            spans = maxs.astype(np.int32) - mins.astype(np.int32)
            ch = int(np.argmax(spans))
            sp = int(spans[ch])
            if sp > best_span:
                best_span = sp
                best_i = i
                best_ch = ch
        if best_i < 0 or best_span <= 0:
            break
        b = buckets.pop(best_i)
        order = np.argsort(b[:, best_ch], kind="mergesort")
        b = b[order]
        mid = len(b) // 2
        buckets.append(b[:mid])
        buckets.append(b[mid:])

    pal = np.zeros((256, 3), dtype=np.uint8)
    for i, b in enumerate(buckets[:256]):
        pal[i] = np.clip(b.mean(axis=0) + 0.5, 0, 255).astype(np.uint8)
    return pal


def quantize_frame_nearest(rgb: np.ndarray, palette: np.ndarray) -> np.ndarray:
    """Fast chunked nearest-color lookup in RGB space (0..255)."""
    h, w, _ = rgb.shape
    flat = rgb.reshape(-1, 3).astype(np.int32)
    pal = palette.astype(np.int32)
    pal_sq = np.sum(pal * pal, axis=1)[None, :]  # (1, 256)
    out = np.empty(flat.shape[0], dtype=np.uint8)
    chunk = 4096
    for i in range(0, flat.shape[0], chunk):
        c = flat[i : i + chunk]
        # ||c - p||^2 = ||c||^2 - 2 c.p + ||p||^2 (omit ||c||^2 for argmin)
        dists = pal_sq - 2 * (c @ pal.T)
        out[i : i + chunk] = np.argmin(dists, axis=1).astype(np.uint8)
    return out.reshape((h, w))


def lzw_compress_gif(indices_flat: np.ndarray, min_code_size: int = 8) -> bytes:
    """Pure-Python GIF LZW encoder with variable code size (9..12 bits) & clear at 4096."""
    clear_code = 1 << min_code_size
    eoi_code = clear_code + 1
    out_bytes = bytearray()
    bit_buf = 0
    bit_cnt = 0

    def emit(code: int, width: int):
        nonlocal bit_buf, bit_cnt
        bit_buf |= code << bit_cnt
        bit_cnt += width
        while bit_cnt >= 8:
            out_bytes.append(bit_buf & 0xFF)
            bit_buf >>= 8
            bit_cnt -= 8

    code_size = min_code_size + 1
    next_code = eoi_code + 1
    table: dict[tuple[int, int], int] = {}
    emit(clear_code, code_size)

    seq = indices_flat.tolist()
    prefix = seq[0]
    for k in seq[1:]:
        pair = (prefix, k)
        found = table.get(pair)
        if found is not None:
            prefix = found
        else:
            emit(prefix, code_size)
            if next_code < 4096:
                table[pair] = next_code
                if next_code == (1 << code_size) and code_size < 12:
                    code_size += 1
                next_code += 1
            else:
                emit(clear_code, code_size)
                table.clear()
                code_size = min_code_size + 1
                next_code = eoi_code + 1
            prefix = k
    emit(prefix, code_size)
    emit(eoi_code, code_size)
    if bit_cnt > 0:
        out_bytes.append(bit_buf & 0xFF)

    # Package into GIF data sub-blocks (max 255 bytes each)
    sub = bytearray()
    for i in range(0, len(out_bytes), 255):
        blk = out_bytes[i : i + 255]
        sub.append(len(blk))
        sub.extend(blk)
    sub.append(0)
    return bytes(sub)


def write_gif89a(frames_rgb: list[np.ndarray], out_gif: str, delay_cs: int = 8):
    assert len(frames_rgb) > 0
    h, w, _ = frames_rgb[0].shape
    pal = build_adaptive_palette_256(frames_rgb)

    with open(out_gif, "wb") as f:
        # Header + Logical Screen Descriptor (Global Color Table 256 entries, 8-bit)
        f.write(b"GIF89a")
        f.write(struct.pack("<HHBBB", w, h, 0xF7, 0, 0))
        f.write(pal.tobytes())
        # NETSCAPE2.0 infinite loop extension
        f.write(b"\x21\xFF\x0BNETSCAPE2.0\x03\x01\x00\x00\x00")

        for rgb in frames_rgb:
            idx = quantize_frame_nearest(rgb, pal).ravel()
            # Graphic Control Extension (delay in 1/100s)
            f.write(struct.pack("<BBBBHBB", 0x21, 0xF9, 4, 0x04, delay_cs, 0, 0))
            # Image Descriptor
            f.write(struct.pack("<BHHHHB", 0x2C, 0, 0, w, h, 0))
            # Table-based Image Data (LZW min code size = 8)
            f.write(b"\x08")
            f.write(lzw_compress_gif(idx, 8))

        f.write(b"\x3B")  # Trailer


def parse_range(spec: str) -> tuple[int, int]:
    a, b = spec.split(":")
    return int(a), int(b)


def main():
    args = parse_args()
    cache_dir = args.cache_dir
    out_dir = args.out_dir
    os.makedirs(cache_dir, exist_ok=True)
    os.makedirs(out_dir, exist_ok=True)
    scene, src_len = setup_vse_scene(args.mp4, args.width, args.height)
    print(f"[make_gifs] MP4 strip frame_duration={src_len}, mode={args.mode}")

    if args.mode == "probe":
        # Render 24 timeline thumbnails evenly spaced across the MP4 + build a 6x4 labeled contact sheet
        sample_frames = np.linspace(1, max(1, src_len - 2), 24, dtype=int).tolist()
        thumbs = []
        for idx in sample_frames:
            png_p = os.path.join(cache_dir, f"probe_{idx:04d}.png")
            render_vse_frame(scene, idx, png_p)
            thumbs.append((idx, load_png_rgb_u8(png_p)))

        cols, rows = 4, 6
        tw, th = args.width // 2, args.height // 2
        grid = np.zeros((rows * th, cols * tw, 3), dtype=np.uint8)
        for k, (fidx, rgb) in enumerate(thumbs):
            r, c = divmod(k, cols)
            small = rgb[::2, ::2, :][:th, :tw, :]
            grid[r * th : (r + 1) * th, c * tw : (c + 1) * tw, :] = small
            print(f"GRID slot ({r},{c}) -> frame {fidx} (~{fidx/30.0:.2f}s)")
        contact_path = os.path.join(cache_dir, "mp4_probe_contact_sheet.png")
        save_rgb_png(grid, contact_path)
        print(f"[make_gifs] Probe contact sheet saved: {contact_path}")
        return

    idle_name = args.idle_name or f"{args.prefix}_Idle.gif"
    shoot_name = args.shoot_name or (f"{args.prefix}_Shoot_Recoil.gif" if args.prefix == "Step27_AB" else f"{args.prefix}_Shoot_Actions.gif")
    hit_name = args.hit_name or (f"{args.prefix}_Bite_Hit.gif" if args.prefix == "Step27_AB" else f"{args.prefix}_Hit.gif")
    segments = [
        (idle_name, parse_range(args.idle), 10),         # ~10 fps (delay 10cs)
        (shoot_name, parse_range(args.shoot), 9),        # ~11 fps
        (hit_name, parse_range(args.hit), 9),            # ~11 fps
    ]
    for gif_name, (f_start, f_end), delay_cs in segments:
        f_start = max(1, min(src_len, f_start))
        f_end = max(f_start + 1, min(src_len, f_end))
        frames_rgb = []
        for fi in range(f_start, f_end + 1, max(1, args.step)):
            png_p = os.path.join(cache_dir, f"f_{fi:04d}.png")
            if not os.path.exists(png_p):
                render_vse_frame(scene, fi, png_p)
            frames_rgb.append(load_png_rgb_u8(png_p))
        out_gif = os.path.join(out_dir, gif_name)
        write_gif89a(frames_rgb, out_gif, delay_cs=delay_cs)
        sz = os.path.getsize(out_gif)
        print(f"[make_gifs] Wrote {out_gif}: {len(frames_rgb)} frames, {sz} bytes")


if __name__ == "__main__":
    main()
