"""Renders the Operation Sindoor thumbnails from the video's own Adampur (no generated imagery) and adds the words.

    python episodes/sindoor_shield/thumbnail/make_thumbnail.py            # render the stills, then compose
    python episodes/sindoor_shield/thumbnail/make_thumbnail.py tall       # re-render one still, then compose
    python episodes/sindoor_shield/thumbnail/make_thumbnail.py --text     # only redo the words over the kept stills

Needs Pillow. Writes sindoor_shorts_cover.png (1080x1920) and sindoor_youtube_thumbnail.png (1280x720).
Do not render on battery.
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
FONT = ROOT / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
GOLD, WHITE, INK = "#ffd34d", "#fffdf4", "#0c0d10"

# The video's Adampur morning, pushed to one saturated blue so the face, the orange vest and the words carry.
LOOK = {
    "base": "toon_bright", "time": "10:20",
    "sun": {"elevation": 34, "azimuth": 25, "color": "#fff0d2", "energy": 1.7, "shadows": True, "visible": False},
    "sky": {"top": "#0636b8", "horizon": "#5cc4ff", "clouds": 0.12},
    "ambient": {"color": "#d6e4ff", "energy": 0.72, "sky": 0.3},
    "weather": {"clouds": 0.12, "wind": 0.35},
    "fog": {"begin": 40, "end": 280, "curve": 1.2, "volumetric": 0.002, "color": "#a8d4f5", "anisotropy": 0.4, "length": 40},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.03, "threshold": 1.25},
    "ssao": True,
    "exposure": 0.98,
    "grade": {"contrast": 1.12, "saturation": 1.34, "vignette": 0.2, "grain": 0.0},
}

HERO = (0.0, 0.46, 0.3)

# name: resolution, camera, look-at, lens, tricolour [screen u, screen v, depth, width in metres]
STILLS = {
    "tall": ((1080, 1920), (0.8, 1.15, 3.5), (0.01, 1.64, 0.3), 53, [0.205, 0.39, 7.0, 0.88]),
    "wide": ((1280, 720), (-0.15, 1.2, 2.75), (-0.66, 1.48, 0.3), 56, [0.925, 0.2, 7.0, 0.9]),
}


def P(x, y, z):
    return {"world": [round(x, 3), round(y, 3), round(z, 3)]}


def episode(name):
    res, eye, at, lens, flag = STILLS[name]
    params = {"hero": "thumb_hero", "hero_at": list(HERO), "cam": list(eye), "look": list(at), "lens": lens,
              "aspect": res[0] / res[1], "flag": flag}
    return {
        "schema_version": "0.1", "id": f"sindoor_thumb_{name}", "title": "thumbnail", "description": "thumbnail still",
        "set": "specs/sets/sindoor_shield.json", "format": {"resolution": list(res), "fps": 10, "motion_blur": 1},
        "captions": {"enabled": False},
        "actors": [{"id": "thumb_hero", "character": "toon_ss_modi", "at": P(*HERO), "keep_y": True,
                    "facing": P(eye[0] * 0.6, HERO[1], eye[2]), "action": "idle_formal",
                    "cues": [{"t": 0.0, "expression": "happy"}]}],
        "gags": [
            {"id": "adampur", "script": "../gags/adampur.gd", "t": 0, "at": P(0, 0, 0), "params": {"raise": 86}},
            {"id": "thumb", "script": "thumb.gd", "t": 0, "at": P(0, 0, 0), "params": params},
        ],
        "shots": [{"name": name, "duration": 1.0, "look": LOOK,
                   "camera": {"at": P(*eye), "look_at": P(*at), "lens_mm": lens, "dof": {"strength": 0.1}}}],
    }


def render(names):
    for name in names:
        path = HERE / f"{name}.json"
        path.write_text(json.dumps(episode(name), indent=1), encoding="utf-8")
        subprocess.run([sys.executable, str(ROOT / "pipeline" / "tf.py"), "render", str(path), "--force", "--png",
                        "--scale", "2", "--shots", name], check=True, cwd=ROOT)
        frames = sorted((HERE / "renders" / "frames").glob(f"*_{name}/*.png"))
        shutil.copyfile(frames[-1], HERE / f"still_{name}.png")
        path.unlink()
    shutil.rmtree(HERE / "renders", ignore_errors=True)
    shutil.rmtree(HERE / "build", ignore_errors=True)


def scrim(img, top=0, bottom=0, left=0, strength=0.7):
    """Darken the edges the words sit on."""
    w, h = img.size
    dark = Image.new("RGB", img.size, "#05060c")
    mask = Image.new("L", img.size, 0)
    draw = ImageDraw.Draw(mask)
    for y in range(top):
        draw.line([(0, y), (w, y)], fill=int(255 * strength * (1 - y / top) ** 1.3))
    for y in range(bottom):
        draw.line([(0, h - 1 - y), (w, h - 1 - y)], fill=int(255 * strength * (1 - y / bottom) ** 1.3))
    if left:
        side = Image.new("L", img.size, 0)
        sd = ImageDraw.Draw(side)
        for x in range(left):
            sd.line([(x, 0), (x, h)], fill=int(255 * strength * (1 - x / left) ** 0.9))
        mask = ImageChops.lighter(mask, side)
    return Image.composite(dark, img, mask)


def fit(text, width):
    """The font size at which `text` is `width` pixels wide."""
    box = ImageFont.truetype(str(FONT), 200).getbbox(text)
    return int(200 * width / (box[2] - box[0]))


def words(img, lines):
    """lines: (text, centre x, centre y, size, colour). A thick ink outline over a soft drop shadow."""
    shadow = Image.new("RGBA", img.size)
    ink = Image.new("RGBA", img.size)
    sd, td = ImageDraw.Draw(shadow), ImageDraw.Draw(ink)
    for text, x, y, size, colour in lines:
        font = ImageFont.truetype(str(FONT), size)
        edge = max(5, round(size * 0.075))
        sd.text((x, y + size * 0.075), text, font=font, anchor="mm", fill=(0, 0, 0, 220), stroke_width=edge + 3,
                stroke_fill=(0, 0, 0, 220))
        td.text((x, y), text, font=font, anchor="mm", fill=colour, stroke_width=edge, stroke_fill=INK)
    out = Image.alpha_composite(img.convert("RGBA"), shadow.filter(ImageFilter.GaussianBlur(14)))
    return Image.alpha_composite(out, ink).convert("RGB")


def still(name):
    return Image.open(HERE / f"still_{name}.png").convert("RGB").resize(STILLS[name][0], Image.LANCZOS)


def compose():
    if (HERE / "still_tall.png").exists():
        words(scrim(still("tall"), top=640, strength=0.38),
              [("S-400", 540, 255, fit("S-400", 780), WHITE),
               ("DESTROYED?", 540, 525, fit("DESTROYED?", 960), GOLD)]
              ).save(HERE / "sindoor_shorts_cover.png", optimize=True)
    if (HERE / "still_wide.png").exists():
        words(scrim(still("wide"), left=800, strength=0.45),
              [("S-400", 360, 255, fit("S-400", 470), WHITE),
               ("DESTROYED?", 360, 450, fit("DESTROYED?", 620), GOLD)]
              ).save(HERE / "sindoor_youtube_thumbnail.png", optimize=True)


if __name__ == "__main__":
    if "--text" not in sys.argv:
        render([a for a in sys.argv[1:] if a in STILLS] or list(STILLS))
    compose()
