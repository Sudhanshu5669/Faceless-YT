"""Builds the episode's screen pictures into incoming/sindoor_shield/tex/ (git-ignored; rerun after a model change).

    python episodes/sindoor_shield/make_textures.py

flag_india.png the national flag (3:2, 24-spoke chakra) for the flagpoles.
tv_claim.png   the dhaba TV on the night of 10 May 2025: a news bulletin of Pakistan's claim (paraphrased, no channel
               branding, no invented quote): the S-400 picture (our Blender render) under a red BREAKING band.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = Path(__file__).resolve().parents[2]
SRC = REPO / "incoming" / "sindoor_shield" / "blender"
OUT = REPO / "incoming" / "sindoor_shield" / "tex"
FONT = REPO / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
BODY = REPO / "godot" / "fonts" / "baloo2" / "Baloo2.ttf"


def tv_claim():
    W, H = 1600, 900
    pic = Image.open(SRC / "s400_preview_0.png").convert("RGB")
    # Crop to the launcher and grade it like broadcast footage (warmer, contrast, slight softness).
    pic = pic.crop((540, 150, 1400, 631)).resize((W, int(W * 481 / 860)))
    pic = Image.eval(pic, lambda v: int(min(255, max(0, (v - 128) * 1.18 + 128))))
    img = Image.new("RGB", (W, H), (12, 14, 20))
    img.paste(pic.filter(ImageFilter.GaussianBlur(0.6)), (0, 0))
    d = ImageDraw.Draw(img)
    big = ImageFont.truetype(str(FONT), 86)
    mid = ImageFont.truetype(str(FONT), 58)
    small = ImageFont.truetype(str(BODY), 40)
    # Lower third: a red BREAKING tab, the white headline bar, a dark ticker.
    d.rectangle((0, 560, W, 900), fill=(14, 16, 24))
    d.rectangle((0, 585, 360, 680), fill=(214, 24, 30))
    d.text((28, 588), "BREAKING", font=mid, fill=(255, 255, 255))
    d.rectangle((0, 680, W, 800), fill=(245, 245, 242))
    d.text((30, 688), "PAKISTAN CLAIMS: S-400 DESTROYED", font=big, fill=(20, 20, 26))
    d.rectangle((0, 800, W, 900), fill=(20, 40, 90))
    d.text((30, 818), "Claim: strike on Adampur air base, Punjab  •  10 May 2025", font=small, fill=(230, 236, 250))
    d.rectangle((W - 230, 30, W - 40, 100), fill=(214, 24, 30))
    d.text((W - 205, 34), "LIVE", font=mid, fill=(255, 255, 255))
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / "tv_claim.png")
    print("wrote", OUT / "tv_claim.png")


def flag_india():
    """The national flag, 3:2: saffron / white / green, the 24-spoke navy Ashoka Chakra (diameter 3/4 of the white band)."""
    import math
    W, H = 1500, 1000
    img = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(img)
    for i, col in enumerate(((255, 103, 31), (255, 255, 255), (4, 106, 56))):
        d.rectangle((0, i * H // 3, W, (i + 1) * H // 3), fill=col)
    navy, cx, cy = (6, 3, 141), W / 2, H / 2
    R = (H / 3) * 0.75 / 2
    d.ellipse((cx - R, cy - R, cx + R, cy + R), outline=navy, width=int(R * 0.09))
    d.ellipse((cx - R * 0.17, cy - R * 0.17, cx + R * 0.17, cy + R * 0.17), fill=navy)
    for k in range(24):
        a = 2 * math.pi * k / 24
        d.line((cx, cy, cx + math.cos(a) * R * 0.95, cy + math.sin(a) * R * 0.95), fill=navy, width=max(2, int(R * 0.035)))
    img.save(OUT / "flag_india.png")
    print("wrote", OUT / "flag_india.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    tv_claim()
    flag_india()
