"""three.js mode: film three.js scenes (headless Chrome, GPU) and build forma models.

    tf three still SCENE [--t 2.5 | --times 0,2,4]   one still or a contact sheet -> output/three/
    tf three render SCENE [--seconds 8]              a clip -> output/three/<scene>.mp4
    tf forma NAME | --all                            library/forma/NAME.forma -> NAME.glb + NAME.png preview

An episode shot plays a three.js scene with  "three": {"scene": "three/hook.js", "t0": 0, "params": {}}
(path relative to the episode folder, or repo-relative from library/). `tf render` and `tf shot` film that
shot with three.js at the shot's duration and use it in place of the Godot picture. See docs/THREE_SPEC.md.
"""
from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
THREE_DIR = ROOT / "pipeline" / "three"
FORMA_DIR = ROOT / "library" / "forma"
FORMA_PKG = "forma-3d@0.4.5"  # pinned: scripts are written against this version's language
OUT = ROOT / "output" / "three"
SHOT_KEYS = {"scene", "t0", "params", "look", "seed"}


def _node(cfg: dict) -> str:
    return shutil.which(cfg.get("node", "node")) or cfg.get("node", "node")


def _ensure_deps(cfg: dict) -> None:
    if not (THREE_DIR / "node_modules" / "three").exists():
        print("[TownForge] installing the three.js mode's packages (pipeline/three: three, puppeteer-core)")
        npm = shutil.which("npm") or "npm"
        subprocess.run([npm, "install", "--no-audit", "--no-fund"], cwd=str(THREE_DIR), check=True, shell=sys.platform == "win32")


def render(cfg: dict, scene: Path, out: Path, *, seconds: float | None = None, still: float | None = None,
           times: str | None = None, width: int = 1080, height: int = 1920, fps: int = 30, t0: float = 0.0,
           seed: int = 1, params: dict | None = None, look=None, vcodec: list[str] | None = None) -> int:
    """Run pipeline/three/render.mjs. Returns its exit code (errors are printed, never ignored)."""
    _ensure_deps(cfg)
    scene = scene.resolve()
    if not scene.exists():
        print(f"ERROR: no three.js scene at {scene}", file=sys.stderr)
        return 1
    try:
        rel = scene.relative_to(ROOT)
    except ValueError:
        print(f"ERROR: three.js scenes must live inside the repository ({scene})", file=sys.stderr)
        return 1
    cmd = [_node(cfg), str(THREE_DIR / "render.mjs"), "--scene", rel.as_posix(), "--out", str(out),
           "--width", str(width), "--height", str(height), "--fps", str(fps), "--t0", str(t0), "--seed", str(seed),
           "--params", json.dumps(params or {}), "--ffmpeg", shutil.which(cfg["ffmpeg"]) or cfg["ffmpeg"]]
    if cfg.get("chrome"):
        cmd += ["--chrome", cfg["chrome"]]
    if vcodec:
        cmd += ["--vcodec", "|".join(vcodec)]
    if seconds is not None:
        cmd += ["--seconds", str(seconds)]
    if still is not None:
        cmd += ["--still", str(still)]
    if times:
        cmd += ["--times", times]
    if look:
        cmd += ["--look", look if isinstance(look, str) else json.dumps(look)]
    return subprocess.run(cmd, cwd=str(ROOT)).returncode


def cmd_three(cfg: dict, args, video_codec) -> int:
    scene = Path(args.scene)
    if not scene.is_absolute():
        scene = (ROOT / scene) if (ROOT / scene).exists() else (ROOT / "library" / "three" / "scenes" / scene)
    if scene.suffix != ".js":
        scene = scene.with_suffix(".js")
    params = json.loads(args.params) if args.params else None
    w, h = (int(v) for v in args.size.split("x"))
    OUT.mkdir(parents=True, exist_ok=True)
    if args.three_command == "still":
        if args.times:
            out = Path(args.out) if args.out else OUT / f"{scene.stem}_sheet.png"
            return render(cfg, scene, out, times=args.times, width=w, height=h, seed=args.seed, params=params, look=args.look)
        out = Path(args.out) if args.out else OUT / f"{scene.stem}_{args.t:g}.png"
        return render(cfg, scene, out, still=args.t, width=w, height=h, seed=args.seed, params=params, look=args.look)
    out = Path(args.out) if args.out else OUT / f"{scene.stem}.mp4"
    return render(cfg, scene, out, seconds=args.seconds, width=w, height=h, fps=args.fps, seed=args.seed, t0=args.t0,
                  params=params, look=args.look, vcodec=video_codec(cfg))


def add_parsers(sub) -> None:
    tp = sub.add_parser("three", help="three.js mode: stills and clips of a three.js scene (docs/THREE_SPEC.md)")
    tsub = tp.add_subparsers(dest="three_command", required=True)
    for name in ("still", "render"):
        p = tsub.add_parser(name, help="one still / a contact sheet" if name == "still" else "a video clip")
        p.add_argument("scene", help="scene .js (repo path, or a name in library/three/scenes/)")
        p.add_argument("--size", default="1080x1920", help="output WxH (default 1080x1920, 9:16)")
        p.add_argument("--seed", type=int, default=1)
        p.add_argument("--params", help="JSON object passed to setup(tf, params)")
        p.add_argument("--look", help="look name or JSON override (default: the scene's meta.look)")
        p.add_argument("--out")
        if name == "still":
            p.add_argument("--t", type=float, default=0.0, help="scene time of the still")
            p.add_argument("--times", help="comma-separated times -> one contact sheet")
        else:
            p.add_argument("--seconds", type=float, help="length (default: the scene's meta.seconds)")
            p.add_argument("--t0", type=float, default=0.0, help="scene time of the first frame")
            p.add_argument("--fps", type=int, default=30)
    fp = sub.add_parser("forma", help="build forma models: library/forma/NAME.forma -> NAME.glb + NAME.png")
    fp.add_argument("names", nargs="*", help="model names (default with --all: every .forma file)")
    fp.add_argument("--all", action="store_true")


# ---------------------------------------------------------------- forma

def cmd_forma(cfg: dict, args) -> int:
    names = [p.stem for p in sorted(FORMA_DIR.glob("*.forma"))] if args.all else args.names
    if not names:
        print("ERROR: name a model (library/forma/NAME.forma) or pass --all", file=sys.stderr)
        return 2
    npx = shutil.which("npx") or "npx"
    for n in names:
        src = FORMA_DIR / f"{n}.forma"
        if not src.exists():
            print(f"ERROR: no {src}", file=sys.stderr)
            return 1
        r = subprocess.run([npx, "-y", FORMA_PKG, "eval", "--scene", "--strict", "--critique", "--out", f"{n}.glb",
                            "--render", f"{n}.png", "--view", "iso", src.name], cwd=str(FORMA_DIR),
                           capture_output=True, text=True, shell=sys.platform == "win32")
        print((r.stdout + r.stderr).strip())
        if r.returncode != 0:
            print(f"ERROR: forma failed on {src.name} (exit {r.returncode})", file=sys.stderr)
            return r.returncode
        print(f"[TownForge] forma {n} -> library/forma/{n}.glb (+ {n}.png)")
    return 0


# ---------------------------------------------------------------- episodes

def shot_specs(ep: dict) -> dict:
    """{shot name: three spec} for shots filmed by three.js."""
    return {s["name"]: s["three"] for s in ep.get("shots", []) if isinstance(s, dict) and "three" in s}


def validate_shot(spec, episode_dir: Path) -> list[str]:
    if not isinstance(spec, dict) or not isinstance(spec.get("scene"), str):
        return ["three must be {\"scene\": \"three/NAME.js\", \"t0\", \"params\", \"look\", \"seed\"}"]
    errs = [f"three: unknown key '{k}' (known: {', '.join(sorted(SHOT_KEYS))})" for k in spec if k not in SHOT_KEYS]
    if not scene_path(spec, episode_dir).exists():
        errs.append(f"three: no scene file {scene_path(spec, episode_dir)}")
    return errs


def scene_path(spec: dict, episode_dir: Path) -> Path:
    s = spec["scene"]
    return (ROOT / s) if s.startswith("library/") else (episode_dir / s)


def film_shots(cfg: dict, ep: dict, episode_dir: Path, shots: list[tuple[str, str, float]], dest: Path,
               fps: int, resolution: list[int], vcodec: list[str]) -> int:
    """Film every three.js shot in `shots` ([(name, clip key, duration)]) to dest/<key>.mp4, replacing the
    Godot picture of that shot."""
    specs = shot_specs(ep)
    for name, key, dur in shots:
        spec = specs.get(name)
        if not spec:
            continue
        errs = validate_shot(spec, episode_dir)
        if errs:
            for e in errs:
                print(f"ERROR: shot {name}: {e}", file=sys.stderr)
            return 1
        print(f"[TownForge] shot {name}: filming with three.js ({spec['scene']}, {dur:.2f} s)")
        code = render(cfg, scene_path(spec, episode_dir), dest / f"{key}.mp4", seconds=dur, width=resolution[0],
                      height=resolution[1], fps=fps, t0=float(spec.get("t0", 0)), seed=int(spec.get("seed", 1)),
                      params=spec.get("params"), look=spec.get("look"), vcodec=vcodec)
        if code != 0:
            return code
    return 0


def storyboard_stills(cfg: dict, ep: dict, episode_dir: Path, out: Path, only: list[str]) -> int:
    """Replace the Godot storyboard stills (<NN>_<shot>_<a|b|c>.png: start, middle, end) of three.js shots."""
    import struct
    fps = int(ep.get("format", {}).get("fps", 30))
    for shot in ep.get("shots", []):
        name, spec = shot.get("name"), shot.get("three")
        if not spec or (only and name not in only):
            continue
        errs = validate_shot(spec, episode_dir)
        if errs:
            for e in errs:
                print(f"ERROR: shot {name}: {e}", file=sys.stderr)
            return 1
        stills = sorted(out.glob(f"[0-9]*_{name}_[abc].png"))
        if len(stills) != 3:
            continue
        w, h = struct.unpack(">II", stills[0].read_bytes()[16:24])  # PNG IHDR
        res = ep.get("format", {}).get("resolution", [1080, 1920])
        dur, t0 = float(shot["duration"]), float(spec.get("t0", 0))
        for still, t in zip(stills, (0.0, dur / 2, max(0.0, dur - 1 / fps))):
            # Film at the episode's size (a pixel look keeps its real pixel size), then shrink to the still's size.
            full = still.with_name(still.stem + "_full.png")
            code = render(cfg, scene_path(spec, episode_dir), full, still=t0 + t, width=res[0], height=res[1],
                          seed=int(spec.get("seed", 1)), params=spec.get("params"), look=spec.get("look"))
            if code != 0:
                return code
            subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-i", str(full), "-vf", f"scale={w}:{h}:flags=area",
                            "-pix_fmt", "rgb24", str(still)], check=True)
            full.unlink()
    return 0
