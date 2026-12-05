"""Build Bhopal's cover and thumbnail from clean Godot shot frames."""

from io import BytesIO
from pathlib import Path
import subprocess

from PIL import Image, ImageDraw, ImageEnhance, ImageFont, ImageOps


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RAW = HERE.parent / "review" / "shot_loop" / "raw"
FONT = ROOT / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
INK = "#090c13"
IVORY = "#fff4df"
AMBER = "#ffbd68"


def still(clip: str, time: float) -> Image.Image:
    png = subprocess.check_output(
        ["ffmpeg", "-v", "error", "-ss", str(time), "-i", str(RAW / clip),
         "-frames:v", "1", "-c:v", "png", "-f", "image2pipe", "-"]
    )
    return Image.open(BytesIO(png)).convert("RGB")


def title(image, text, position, width, colour, anchor="lt"):
    measure = ImageFont.truetype(str(FONT), 200)
    font = ImageFont.truetype(str(FONT), round(200 * width / measure.getlength(text)))
    edge = max(3, round(font.size * 0.042))
    draw = ImageDraw.Draw(image)
    x, y = position
    draw.text((x + 2, y + edge + 2), text, font=font, anchor=anchor, fill=INK,
              stroke_width=edge + 2, stroke_fill=INK)
    draw.text(position, text, font=font, anchor=anchor, fill=colour,
              stroke_width=edge, stroke_fill=INK)


def portrait(cloud):
    image = ImageEnhance.Brightness(cloud).enhance(1.17)
    title(image, "BHOPAL", (540, 360), 887, IVORY, anchor="mt")
    title(image, "ALL FOUR FAILED", (540, 548), 737, AMBER, anchor="mt")
    return image


def landscape(cloud, plant):
    size = (1280, 720)
    plume = ImageOps.fit(cloud, (650, 720), centering=(1.0, 0.57))
    plume = ImageEnhance.Brightness(plume).enhance(1.24)
    factory = ImageOps.fit(plant, (740, 720), centering=(0.5, 0.50))
    factory = ImageEnhance.Brightness(factory).enhance(0.70)
    image = Image.new("RGB", size, INK)
    image.paste(factory, (0, 0))
    mask = Image.new("L", plume.size)
    draw = ImageDraw.Draw(mask)
    for x in range(plume.width):
        draw.line((x, 0, x, 720), fill=min(255, round(255 * x / 110)))
    image.paste(plume, (630, 0), mask)
    shade = Image.new("L", size)
    draw = ImageDraw.Draw(shade)
    for x in range(675):
        draw.line((x, 0, x, 720), fill=round(115 * (1 - x / 675)))
    image = Image.composite(Image.new("RGB", size, INK), image, shade)
    title(image, "BHOPAL", (50, 202), 555, IVORY)
    title(image, "ALL FOUR FAILED", (55, 332), 500, AMBER)
    return image


if __name__ == "__main__":
    cloud = still("41_cloud.mp4", 1.3)
    plant = still("03_h_night.mp4", 0.55)
    portrait(cloud).save(HERE / "bhopal_shorts_cover.png", optimize=True)
    landscape(cloud, plant).save(HERE / "bhopal_youtube_thumbnail.png", optimize=True)
