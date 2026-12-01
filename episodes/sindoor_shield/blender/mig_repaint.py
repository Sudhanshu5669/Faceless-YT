"""Repaint the MiG-29 (Rifeor, CC BY) from Soviet to Indian Air Force markings (pure Python: PIL + scipy).

    python episodes/sindoor_shield/blender/mig_repaint.py

Copies incoming/sindoor_shield/sketchfab/mig29/ to incoming/sindoor_shield/blender/mig29_iaf/ and edits the textures:
- the red stars on the wings -> IAF roundels (saffron ring, white ring, green disc);
- the red star on the fin -> painted out (IAF fins carry the tricolour fin flash, not a roundel; left plain);
- the blue "72" on the air intakes -> IAF roundels (where IAF MiG-29s carry them).
Each marking is found by colour (red / blue with its white outline), painted over with the median colour of the ring
around it, then the roundel is drawn at its centre, anti-aliased.
"""
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

REPO = Path(__file__).resolve().parents[3]
SRC = REPO / "incoming" / "sindoor_shield" / "sketchfab" / "mig29"
DST = REPO / "incoming" / "sindoor_shield" / "blender" / "mig29_iaf"
SAFFRON, WHITE, GREEN = (255, 153, 51), (245, 245, 240), (19, 136, 8)
Image.MAX_IMAGE_PIXELS = None


def blobs(mask, min_area, grow):
    """Connected marking blobs (grown by `grow` px so digits and outlines merge): [(cy, cx, radius)]."""
    big = ndimage.binary_dilation(mask, iterations=grow)
    lab, n = ndimage.label(big)
    out = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        area = int((lab[sl] == i).sum())
        if area < min_area:
            continue
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        cy, cx, r = (sl[0].start + sl[0].stop) / 2, (sl[1].start + sl[1].stop) / 2, max(h, w) / 2 - grow * 0.5
        # Only the national markings (big); skip small red stencils; merge blobs sharing a centre (star + outline).
        if r < 150 or any(abs(cy - o[0]) < 40 and abs(cx - o[1]) < 40 for o in out):
            continue
        out.append((cy, cx, r))
    return out


def paint_out(img, cy, cx, r):
    """Erase a disc by diffusion: the surrounding colours flow inward (camouflage edges stay continuous)."""
    a = np.asarray(img, dtype=np.float32).copy()
    H, W = a.shape[:2]
    R = int(r * 1.6) + 2
    y0, y1, x0, x1 = max(0, int(cy) - R - 4), min(H, int(cy) + R + 4), max(0, int(cx) - R - 4), min(W, int(cx) + R + 4)
    crop = a[y0:y1, x0:x1]
    yy, xx = np.mgrid[y0:y1, x0:x1]
    hole = (yy - cy) ** 2 + (xx - cx) ** 2 < (r * 1.15) ** 2
    # Start from the ring's median (never the marking's own colour), then diffuse coarse-to-fine.
    ring = (~hole) & ((yy - cy) ** 2 + (xx - cx) ** 2 < (r * 1.5) ** 2)
    crop[hole] = np.median(crop[ring], axis=0)
    for step in (8, 4, 2, 1):
        small = crop[::step, ::step].copy()
        hs = hole[::step, ::step]
        n = min(4000, int((r * 1.15 / step) ** 2 * 0.6) + 30) if step == 8 else 60
        for _ in range(n):
            pad = np.pad(small, ((1, 1), (1, 1), (0, 0)), mode="edge")
            avg = (pad[:-2, 1:-1] + pad[2:, 1:-1] + pad[1:-1, :-2] + pad[1:-1, 2:]) / 4
            small[hs] = avg[hs]
        up = np.repeat(np.repeat(small, step, 0), step, 1)[:crop.shape[0], :crop.shape[1]]
        crop[hole] = up[hole]
    a[y0:y1, x0:x1] = crop
    img.paste(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)))


def roundel(img, cy, cx, r):
    """The IAF roundel, drawn 4x and downsampled for clean edges."""
    s = 4
    size = int(r * 2 * s) + 8
    tile = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(tile)
    c = size / 2
    for frac, col in ((1.0, SAFFRON), (2 / 3, WHITE), (1 / 3, GREEN)):
        rr = r * s * frac
        d.ellipse((c - rr, c - rr, c + rr, c + rr), fill=col + (255,))
    tile = tile.resize((size // s, size // s), Image.LANCZOS)
    img.paste(tile, (int(cx - tile.width / 2), int(cy - tile.height / 2)), tile)


def red_mask(a):
    return (a[..., 0] > 120) & (a[..., 0] > a[..., 1] + 60) & (a[..., 0] > a[..., 2] + 60)


def blue_mask(a):
    return (a[..., 2] > 100) & (a[..., 2] > a[..., 0] + 50) & (a[..., 2] > a[..., 1] + 25)


def edit(name, mask_fn, min_area, grow, action, scale_r=1.0, erase=1.0):
    path = DST / "textures" / name
    img = Image.open(path).convert("RGB")
    a = np.asarray(img, dtype=np.int16)
    found = blobs(mask_fn(a), min_area, grow)
    for cy, cx, r in found:
        r *= scale_r
        paint_out(img, cy, cx, r * erase)
        if action == "roundel":
            roundel(img, cy, cx, r * 0.98)
    fmt = "JPEG" if path.suffix.lower() in (".jpg", ".jpeg") else "PNG"
    img.save(path, fmt, **({"quality": 93} if fmt == "JPEG" else {}))
    print(f"{name}: {len(found)} marking(s) -> {action}")


def main():
    # Overwrite in place (always from the untouched source), so a held-open folder never blocks a rerun.
    shutil.copytree(SRC, DST, ignore=shutil.ignore_patterns("*.zip"), dirs_exist_ok=True)
    edit("Wing_baseColor.jpeg", red_mask, 4000, 6, "roundel", 1.1)
    edit("Keel_baseColor.jpeg", red_mask, 4000, 6, "paint_out", 1.1, 1.3)
    edit("Air_intake_baseColor.jpeg", blue_mask, 4000, 30, "roundel", 0.75, 1.35)


if __name__ == "__main__":
    main()
