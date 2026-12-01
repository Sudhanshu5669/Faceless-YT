"""Clean the RAM UAV (SpinoCactus, CC BY) of its product lettering (pure Python: PIL + numpy).

    python episodes/sindoor_shield/blender/drone_repaint.py

Copies incoming/sindoor_shield/sketchfab/ram_uav/ to incoming/sindoor_shield/blender/ram_uav_clean/ and paints out:
the white "RAMUAV" on the wing (Dron_Krilo) and the small red lettering on the body (Dron_Tijelo). The drone stands in
for the Turkish YIHA-type loitering munitions, so it must carry no other product's name. Masked pixels are filled by
diffusion from their surroundings.
"""
import shutil
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

REPO = Path(__file__).resolve().parents[3]
SRC = REPO / "incoming" / "sindoor_shield" / "sketchfab" / "ram_uav"
DST = REPO / "incoming" / "sindoor_shield" / "blender" / "ram_uav_clean"


def inpaint(a, mask, iters=400):
    a = a.astype(np.float32)
    mask = ndimage.binary_dilation(mask, iterations=3)
    a[mask] = np.median(a[ndimage.binary_dilation(mask, iterations=8) & ~mask], axis=0)
    for _ in range(iters):
        pad = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode="edge")
        avg = (pad[:-2, 1:-1] + pad[2:, 1:-1] + pad[1:-1, :-2] + pad[1:-1, 2:]) / 4
        a[mask] = avg[mask]
    return np.clip(a, 0, 255).astype(np.uint8), int(mask.sum())


def edit(name, mask_fn):
    """Paint out the masked lettering in the material's base colour and in its normal map (it is embossed there)."""
    base = DST / "textures" / f"{name}_baseColor.png"
    rgb0 = np.asarray(Image.open(SRC / "textures" / base.name).convert("RGB")).astype(np.int16)
    mask = mask_fn(rgb0)
    for path in (base, DST / "textures" / f"{name}_normal.png", DST / "textures" / f"{name}_metallicRoughness.png"):
        if not path.exists():
            continue
        im = Image.open(path)
        rgb = np.asarray(im.convert("RGB"))
        m = mask if mask.shape == rgb.shape[:2] else np.asarray(
            Image.fromarray(mask.astype(np.uint8) * 255).resize(rgb.shape[1::-1])) > 127
        out, n = inpaint(rgb, m)
        res = Image.fromarray(out)
        if im.mode == "RGBA":
            res.putalpha(im.getchannel("A"))
        res.save(path)
        print(f"{path.name}: {n} px painted out")


def main():
    # Overwrite in place (always from the untouched source), so a held-open folder never blocks a rerun.
    shutil.copytree(SRC, DST, ignore=shutil.ignore_patterns("*.zip"), dirs_exist_ok=True)
    edit("Dron_Krilo", lambda a: a.min(axis=2) > 120)
    edit("Dron_Pokrov", lambda a: (a[..., 0] > 70) & (a[..., 0] > a[..., 1] + 25) & (a[..., 0] > a[..., 2] + 25))
    edit("Dron_Tijelo", lambda a: (a[..., 0] > 70) & (a[..., 0] > a[..., 1] + 25) & (a[..., 0] > a[..., 2] + 25))


if __name__ == "__main__":
    main()
