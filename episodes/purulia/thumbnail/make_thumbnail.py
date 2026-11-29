"""Renders the Purulia thumbnails from the video's own village (no generated imagery) and adds the words.

    python episodes/purulia/thumbnail/make_thumbnail.py            # render the stills, then compose
    python episodes/purulia/thumbnail/make_thumbnail.py --text     # only redo the words over the kept stills

Needs Pillow. Writes purulia_shorts_cover.png (1080x1920), purulia_youtube_thumbnail.png (1280x720) and variants.
Do not render on battery.
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE.parent))
from places.looks import DAWN, NIGHT  # noqa: E402

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont  # noqa: E402

FONT = ROOT / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
GOLD, WHITE, INK = "#ffd34d", "#fffdf4", "#0c0d10"


def P(x, y, z):
    """Gag-local point -> anchor reference (the same convention as places/common.frame)."""
    return {"anchor": "field", "offset": [round(-x, 3), round(y, 3), round(z, 3)]}


def look(base, **changes):
    out = json.loads(json.dumps(base))
    for key, val in changes.items():
        if isinstance(val, dict):
            out.setdefault(key, {}).update(val)
        else:
            out[key] = val
    return out


# A deeper sky than the video's, so the face and the words are the brightest things.
DAWN_T = look(DAWN, sky={"top": "#0c1a52", "horizon": "#ff7a3a", "clouds": 0.2},
              fog={"color": "#8a86c0"},
              ambient={"color": "#8a7aa0", "energy": 0.34},
              grade={"contrast": 1.17, "saturation": 1.16, "vignette": 0.45, "grain": 0.02})
NIGHT_T = look(NIGHT, sky={"top": "#06123a", "horizon": "#2a55a0", "clouds": 0.1},
               ambient={"color": "#3c56a0", "energy": 0.5},
               grade={"contrast": 1.16, "saturation": 1.12, "vignette": 0.45, "grain": 0.02})

HERO = (0.3, 0.0, 9.0)

# [screen u, screen v, depth, canopy radius]
TALL_CHUTES = [[0.13, 0.385, 17.0, 1.2], [0.86, 0.36, 15.0, 1.15], [0.74, 0.495, 34.0, 1.35],
               [0.30, 0.31, 40.0, 1.35], [0.05, 0.53, 38.0, 1.3], [0.95, 0.52, 45.0, 1.5], [0.58, 0.30, 75.0, 1.7],
               [0.93, 0.15, 55.0, 1.5], [0.07, 0.15, 62.0, 1.6], [0.30, 0.47, 80.0, 1.8], [0.62, 0.45, 105.0, 1.8]]
WIDE_CHUTES = [[0.55, 0.17, 15.0, 1.2], [0.93, 0.25, 12.5, 0.95], [0.45, 0.43, 30.0, 1.3], [0.08, 0.50, 36.0, 1.4],
               [0.27, 0.56, 60.0, 1.5], [0.70, 0.46, 55.0, 1.5], [0.84, 0.05, 40.0, 1.3], [0.04, 0.10, 55.0, 1.4],
               [0.42, 0.07, 80.0, 1.6], [0.17, 0.62, 100.0, 1.7], [0.60, 0.58, 90.0, 1.6]]

# name: (resolution, hero camera, look-at, lens, chutes, plane, look, night)
TALL_EYE, TALL_AT = (0.3, 0.42, 11.8), (0.3, 1.0, 9.0)
STILLS = {
    "tall_dawn": ((1080, 1920), TALL_EYE, TALL_AT, 40, TALL_CHUTES, [0.80, 0.325, 175.0], DAWN_T, False),
    "tall_night": ((1080, 1920), TALL_EYE, TALL_AT, 40, TALL_CHUTES, [0.80, 0.325, 175.0], NIGHT_T, True),
    "wide_dawn": ((1280, 720), (-0.52, 0.5, 11.15), (-0.52, 0.84, 9.0), 40, WIDE_CHUTES, [0.585, 0.095, 150.0], DAWN_T, False),
}


def episode(name):
    res, eye, at, lens, chutes, plane, sky, night = STILLS[name]
    facing = (eye[0] if res[1] > res[0] else HERO[0] - 0.45, 0.0, eye[2])
    return {
        "schema_version": "0.1", "id": f"purulia_thumb_{name}", "title": "thumbnail", "description": "thumbnail still",
        "set": "specs/sets/purulia.json", "format": {"resolution": list(res), "fps": 10, "motion_blur": 1},
        "captions": {"enabled": False},
        "actors": [{"id": "thumb_hero", "character": "toon_pur_villager", "at": P(*HERO), "keep_y": True,
                    "facing": P(*facing), "action": "idle", "cues": [{"t": 0.0, "expression": "aghast"}]}],
        "gags": [
            {"id": "field_set", "script": "../gags/field.gd", "t": 0, "at": P(0, 0, 0),
             "params": {"door": 100.0, "lid": 0.0, "rain": [-3.0, 100.0]}},
            {"id": "thumb", "script": "thumb.gd", "t": 0, "at": P(0, 0, 0),
             "params": {"hero": "thumb_hero", "hero_at": list(HERO), "cam": list(eye), "look": list(at), "lens": lens,
                        "aspect": res[0] / res[1], "chutes": chutes, "plane": plane, "night": night,
                        "gun_at": [0.0, 0.61, 0.35], "gun_tilt": 0.3, "gun_scale": 1.15}},
        ],
        "shots": [{"name": name, "duration": 1.0, "look": sky,
                   "camera": {"at": P(*eye), "look_at": P(*at), "lens_mm": lens,
                              "dof": {"strength": 0.12}}}],
    }


def render(names):
    for name in names:
        path = HERE / f"{name}.json"
        path.write_text(json.dumps(episode(name), indent=1), encoding="utf-8")
        subprocess.run([sys.executable, str(ROOT / "pipeline" / "tf.py"), "render", str(path), "--force", "--png",
                        "--scale", "2"], check=True, cwd=ROOT)
        frames = sorted((HERE / "renders" / "frames").glob(f"*_{name}/*.png"))
        shutil.copyfile(frames[-1], HERE / f"still_{name}.png")
        path.unlink()
    shutil.rmtree(HERE / "renders", ignore_errors=True)
    shutil.rmtree(HERE / "build", ignore_errors=True)


def scrim(img, top=0, bottom=0, left=0, strength=0.75):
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
    res = STILLS[name][0]
    return Image.open(HERE / f"still_{name}.png").convert("RGB").resize(res, Image.LANCZOS)


def compose():
    tall = scrim(still("tall_dawn"), top=640, bottom=430, strength=0.7)
    words(tall, [("IT RAINED", 540, 215, 164, WHITE), ("AK-47s", 540, 420, 254, GOLD),
                 ("WHO SENT THEM?", 540, 1660, 118, WHITE)]).save(HERE / "purulia_shorts_cover.png", optimize=True)
    night = scrim(still("tall_night"), top=640, bottom=430, strength=0.65)
    words(night, [("IT RAINED", 540, 215, 164, WHITE), ("AK-47s", 540, 420, 254, GOLD),
                  ("WHO SENT THEM?", 540, 1660, 118, WHITE)]).save(HERE / "cover_b_night.png", optimize=True)
    words(scrim(still("tall_dawn"), bottom=620, strength=0.75),
          [("FREE AK-47s?", 540, 1600, 165, GOLD)]).save(HERE / "cover_c_two_words.png", optimize=True)
    wide = scrim(still("wide_dawn"), left=760, strength=0.62)
    words(wide, [("IT RAINED", 366, 185, 124, WHITE), ("AK-47s", 366, 358, 196, GOLD),
                 ("WHO SENT THEM?", 366, 548, 76, WHITE)]).save(HERE / "purulia_youtube_thumbnail.png", optimize=True)


if __name__ == "__main__":
    if "--text" not in sys.argv:
        render([a for a in sys.argv[1:] if a in STILLS] or list(STILLS))
    if all((HERE / f"still_{n}.png").exists() for n in STILLS):
        compose()
