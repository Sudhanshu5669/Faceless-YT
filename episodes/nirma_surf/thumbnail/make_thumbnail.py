"""Renders the Nirma vs Surf thumbnails from the video's own sets (no generated imagery) and adds the words.

    python episodes/nirma_surf/thumbnail/make_thumbnail.py            # render the stills, then compose
    python episodes/nirma_surf/thumbnail/make_thumbnail.py tall       # re-render one still, then compose
    python episodes/nirma_surf/thumbnail/make_thumbnail.py --text     # only redo the words over the kept stills

Needs Pillow. Writes nirma_shorts_cover.png (1080x1920) and nirma_youtube_thumbnail.png (1280x720).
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

GIANT = (800.0, 0.0, 0.0)
HERO = (0.0, 0.0, 3.6)

LOOK = {
    "base": "toon_bright", "time": "13:00",
    "sun": {"elevation": 50, "azimuth": 200, "color": "#fff3dc", "energy": 1.6, "visible": False, "shadows": True},
    "sky": {"top": "#0d47c9", "horizon": "#8fd4ff", "clouds": 0.2},
    "ambient": {"color": "#e8f2ff", "energy": 0.75, "sky": 0.35},
    "fog": {"begin": 30, "end": 200, "curve": 1.2, "volumetric": 0.0, "color": "#dbe8f6", "anisotropy": 0.6, "length": 40},
    "glow": {"enabled": True, "intensity": 0.35, "bloom": 0.03, "threshold": 1.2},
    "grade": {"contrast": 1.12, "saturation": 1.3, "vignette": 0.22, "grain": 0.0},
    "exposure": 1.0,
}

# name: resolution, camera, look-at, lens, packet offset from the hero, packet scale
STILLS = {
    "tall": ((1080, 1920), (0.2, 1.05, 6.6), (-0.14, 1.5, 3.6), 36, [-0.5, 1.0, 0.45], 2.6),
    "wide": ((1280, 720), (0.2, 0.95, 5.8), (-0.95, 1.25, 3.6), 34, [-0.5, 1.0, 0.42], 2.4),
}


def P(x, y, z):
    return {"world": [round(x, 3), round(y, 3), round(z, 3)]}


def episode(name):
    res, eye, at, lens, packet, scale = STILLS[name]
    hero = P(GIANT[0] + HERO[0], 0.0, GIANT[2] + HERO[2])
    return {
        "schema_version": "0.1", "id": f"nirma_thumb_{name}", "title": "thumbnail", "description": "thumbnail still",
        "set": "specs/sets/nirma_surf.json", "format": {"resolution": list(res), "fps": 10, "motion_blur": 1},
        "captions": {"enabled": False},
        "actors": [{"id": "thumb_hero", "character": "toon_nirma_patel", "at": hero, "keep_y": True,
                    "facing": P(GIANT[0] + eye[0], 0.0, GIANT[2] + eye[2]), "action": "idle",
                    "cues": [{"t": 0.0, "expression": "laugh"}]}],
        "gags": [
            {"id": "giant_set", "script": "../gags/giant.gd", "t": 0, "at": P(*GIANT),
             "params": {"quarter": -9.0, "giant": -9.0, "bare": True}},
            {"id": "thumb", "script": "thumb.gd", "t": 0, "at": P(*GIANT),
             "params": {"hero": "thumb_hero", "hero_at": list(HERO), "packet": packet, "scale": scale}},
        ],
        "shots": [{"name": name, "duration": 1.0, "look": LOOK,
                   "camera": {"at": P(GIANT[0] + eye[0], eye[1], GIANT[2] + eye[2]),
                              "look_at": P(GIANT[0] + at[0], at[1], GIANT[2] + at[2]), "lens_mm": lens,
                              "dof": {"strength": 0.1}}}],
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


def scrim(img, top=0, bottom=0, left=0, strength=0.5):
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
    box = ImageFont.truetype(str(FONT), 200).getbbox(text)
    return int(200 * width / (box[2] - box[0]))


def words(img, lines):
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
        words(scrim(still("tall"), top=620, strength=0.4),
              [("HE BEAT", 540, 215, fit("HE BEAT", 760), WHITE), ("SURF", 540, 500, fit("SURF", 900), GOLD)]
              ).save(HERE / "nirma_shorts_cover.png", optimize=True)
    if (HERE / "still_wide.png").exists():
        words(scrim(still("wide"), left=760, strength=0.42),
              [("HE BEAT", 290, 205, fit("HE BEAT", 470), WHITE), ("SURF", 292, 415, fit("SURF", 500), GOLD)]
              ).save(HERE / "nirma_youtube_thumbnail.png", optimize=True)


if __name__ == "__main__":
    if "--text" not in sys.argv:
        render([a for a in sys.argv[1:] if a in STILLS] or list(STILLS))
    compose()
