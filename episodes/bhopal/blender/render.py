"""Render one Blender shot into the shot loop (system Python), so it appears in `tf shot bhopal --serve` like a Godot
shot: frames -> episodes/bhopal/build/frames/<shot>/, then review/shot_loop/<nn>_<shot>.mp4 with the narration slice
and the toon captions, plus the frame strip.

    python episodes/bhopal/blender/render.py hook [--fps 30] [--samples 64] [--pct 100] [--keep]

The grade (contrast, saturation) is applied at encode time (GRADE), identical for every shot.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
EP = ROOT / "episodes" / "bhopal"
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "pipeline"))
import episode_audio as ea  # noqa: E402
import shot_loop  # noqa: E402

BLENDER = r"E:/Program Files/Blender/blender.exe"
GRADE = "eq=contrast=1.08:saturation=1.25:gamma=0.98"


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("shot")
    p.add_argument("--fps", type=int, default=30)
    p.add_argument("--samples", type=int, default=64)
    p.add_argument("--pct", type=int, default=100)
    p.add_argument("--keep", action="store_true", help="reuse frames already rendered")
    a = p.parse_args()
    cfg = json.loads((ROOT / "config.local.json").read_text(encoding="utf-8"))
    ffmpeg = cfg.get("ffmpeg", "ffmpeg")
    subprocess.run([sys.executable, str(HERE / "timing.py")], check=True)
    res = ea.resolve(EP / "episode.json", verbose=False)
    names = [s["name"] for s in res["shots"]]
    i = names.index(a.shot)
    sh = res["shots"][i]
    edit, dur = float(sh["edit"]), float(sh["duration"])
    frames = EP / "build" / "frames" / a.shot
    if not a.keep:
        for f in frames.glob("*.png"):
            f.unlink()
        r = subprocess.run([BLENDER, "-b", "--factory-startup", "--python", str(HERE / f"shot_{a.shot}.py"), "--",
                            "--out", str(frames), "--fps", str(a.fps), "--samples", str(a.samples), "--pct", str(a.pct)])
        if r.returncode != 0 or not any(frames.glob("*.png")):
            print("ERROR: Blender render failed", file=sys.stderr)
            return 1
    out = EP / "review" / "shot_loop"
    out.mkdir(parents=True, exist_ok=True)
    audio = ea.mix(res, out / "mix.wav", ffmpeg)
    res["resolution"] = [1080, 1920]
    ea.write_captions(res, out / "captions.ass")
    fonts = out / "fonts"
    fonts.mkdir(exist_ok=True)
    font = ROOT / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
    if not (fonts / font.name).exists():
        (fonts / font.name).write_bytes(font.read_bytes())
    key = f"{i:02d}_{a.shot}"
    clip = out / f"{key}.mp4"
    shot_loop.archive_clip(EP / "episode.json", key)
    vf = f"scale=1080:1920,{GRADE},setpts=PTS+{edit:.3f}/TB,ass=captions.ass:fontsdir=fonts,setpts=PTS-STARTPTS"
    subprocess.run([ffmpeg, "-y", "-loglevel", "error", "-framerate", str(a.fps), "-i", str(frames / "%04d.png"),
                    "-ss", f"{edit:.3f}", "-t", f"{dur:.3f}", "-i", str(audio.resolve()), "-vf", vf,
                    "-map", "0:v:0", "-map", "1:a:0", "-c:v", "libx264", "-crf", "17", "-preset", "medium",
                    "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart",
                    str(clip.resolve())], check=True, cwd=str(out))
    strip = out / f"{key}_strip.png"
    cols = max(4, min(10, int(dur * 3)))
    subprocess.run([ffmpeg, "-y", "-loglevel", "error", "-i", str(clip), "-vf",
                    f"fps={cols / max(dur, 0.1):.4f},scale=216:-1,tile={cols}x1:padding=4:color=black",
                    "-frames:v", "1", str(strip)], check=True)
    text = " ".join(ln["text"] for ln in res["lines"] if ln["shot"] == a.shot)
    shot_loop.record_render(EP / "episode.json", key, {
        "key": key, "name": a.shot, "duration": dur, "edit": edit, "text": text, "final": False, "fps": a.fps,
        "fingerprint": shot_loop.fingerprint(res, a.shot), "framing": [], "engine": "blender"})
    print(f"clip  -> {clip}\nstrip -> {strip}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
