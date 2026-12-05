#!/usr/bin/env python3
"""TownForge pipeline CLI.

  python pipeline/tf.py test                         run Godot + Python tests
  python pipeline/tf.py validate SPEC                validate a spec (no window)
  python pipeline/tf.py preview-set SPEC [options]   render preview stills + contact sheet
  python pipeline/tf.py explore [SPEC] [options]     open the fly-through window
  python pipeline/tf.py storyboard EPISODE           start/mid/end still of every shot -> storyboard.png
  python pipeline/tf.py voice EPISODE                cached narration + timing table, no render
  python pipeline/tf.py review prepare EPISODE       render the approval board (environment, characters, voice, shots)
  python pipeline/tf.py review serve EPISODE         open the approval page in the browser
  python pipeline/tf.py review notes EPISODE         what the user approved / asked to change
  python pipeline/tf.py render EPISODE [--draft]     render an episode to MP4 with sound and captions (--draft: half size, 15 fps)
  python pipeline/tf.py library                      list looks, shot templates and views
  python pipeline/tf.py look save NAME FILE          validate a look and save it to library/looks/
  python pipeline/tf.py assets import                incoming/*.zip -> godot/assets -> Godot import -> catalog
  python pipeline/tf.py assets catalog [--pack ID]   rebuild library/catalog.json + thumbnails only

EPISODE is episodes/<id>/episode.json or just <id>. Output goes to episodes/<id>/renders/
(final) or episodes/<id>/preview/ (draft animatic, storyboard).

Options for preview-set / explore:
  --look NAME  --time HH:MM  --weather fog=0.8,rain=0.5  --seed N

Godot / FFmpeg paths come from config.local.json at the repo root
(see config.example.json) or the TOWNFORGE_GODOT environment variable.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import time
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

ROOT = Path(__file__).resolve().parent.parent
GODOT_PROJECT = ROOT / "godot"
DEFAULT_SPEC = "specs/sets/blackwood.json"
GODOT_TIMEOUT_S = 300


def load_config() -> dict:
    cfg = {"godot": "godot", "godot_gui": None, "ffmpeg": "ffmpeg"}
    local = ROOT / "config.local.json"
    if local.exists():
        cfg.update(json.loads(local.read_text(encoding="utf-8")))
    if os.environ.get("TOWNFORGE_GODOT"):
        cfg["godot"] = os.environ["TOWNFORGE_GODOT"]
    if not cfg.get("godot_gui"):
        cfg["godot_gui"] = cfg["godot"]
    return cfg


def run_godot(cfg: dict, user_args: list[str], *, headless: bool = False,
              script: str | None = None, pre_args: list[str] | None = None,
              timeout: int = GODOT_TIMEOUT_S) -> int:
    """Run Godot, stream its [TownForge] lines and errors, return the exit code."""
    cmd = [cfg["godot"], "--path", str(GODOT_PROJECT), *(pre_args or [])]
    if headless:
        cmd.append("--headless")
    if script:
        cmd += ["--script", script]
    if user_args:
        cmd += ["--", *user_args]
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8",
                              errors="replace", timeout=timeout)
    except subprocess.TimeoutExpired:
        print(f"ERROR: Godot did not finish within {timeout}s "
              "(a script error can leave the window open)", file=sys.stderr)
        return 124
    output = proc.stdout + proc.stderr
    for line in output.splitlines():
        if "Unreferenced static string" in line or "string_name.cpp" in line:
            continue  # engine shutdown noise
        if ("[TownForge]" in line or "ERROR" in line or "SCRIPT" in line or line.startswith("   at:")
                or line.startswith("  PASS") or line.startswith("  FAIL") or line.startswith("  - ")
                or line.startswith("        ")):
            print(line)
    if proc.returncode != 0 and "[TownForge]" not in output:
        print(output[-3000:])
    if script and "[TownForge] tests:" not in output:
        print("ERROR: the Godot test runner did not finish (see errors above)", file=sys.stderr)
        return proc.returncode or 1
    return proc.returncode


def contact_sheet(cfg: dict, stills: list[Path], out: Path, tile_w: int = 360) -> None:
    if not stills:
        return
    cmd = [cfg["ffmpeg"], "-y", "-loglevel", "error"]
    for s in stills:
        cmd += ["-i", str(s)]
    scaled = "".join(f"[{i}:v]scale={tile_w}:-1[v{i}];" for i in range(len(stills)))
    inputs = "".join(f"[v{i}]" for i in range(len(stills)))
    if len(stills) == 1:
        graph = f"[0:v]scale={tile_w}:-1[out]"
    else:
        graph = f"{scaled}{inputs}hstack=inputs={len(stills)}[out]"
    cmd += ["-filter_complex", graph, "-map", "[out]", "-frames:v", "1", str(out)]
    subprocess.run(cmd, check=True)


def cmd_test(cfg: dict, _args) -> int:
    code = run_godot(cfg, [], headless=True, script="res://tests/run_tests.gd")
    print("[TownForge] running Python tests")
    py_tests = str(ROOT / "tests" / "python")
    suite = unittest.defaultTestLoader.discover(py_tests, top_level_dir=py_tests)
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    return code or (0 if result.wasSuccessful() else 1)


def cmd_validate(cfg: dict, args) -> int:
    path = (ROOT / args.spec) if not Path(args.spec).is_absolute() else Path(args.spec)
    if path.exists() and "shots" in _read_json(path):
        # Episodes: resolve voice timing, then resolve every camera against the
        # built set (needs a renderer).
        resolved, _ = resolve_episode(path)
        return run_godot(cfg, ["--episode", str(resolved)], pre_args=["--quit-after", "2000"])
    return run_godot(cfg, ["--spec", args.spec, "--validate"], headless=True)


# --- episodes ---------------------------------------------------------------

def episode_path(ref: str) -> Path:
    p = Path(ref)
    if not p.is_absolute():
        p = ROOT / p
    if p.is_dir():
        p = p / "episode.json"
    if not p.exists() and (ROOT / "episodes" / ref / "episode.json").exists():
        p = ROOT / "episodes" / ref / "episode.json"
    if not p.exists():
        raise SystemExit(f"ERROR: no episode at {ref} (expected episodes/<id>/episode.json)")
    return p


def resolve_episode(path: Path, verbose: bool = True) -> tuple[Path, dict]:
    """Voice first: synthesize + time the narration, size "fit" shots, resolve time
    references. Writes episodes/<id>/build/episode.resolved.json for Godot."""
    import episode_audio
    res = episode_audio.resolve(path, verbose=verbose)
    out = path.parent / "build" / "episode.resolved.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(res["episode"], indent=2), encoding="utf-8")
    return out, res


def cmd_voice(cfg: dict, args) -> int:
    resolve_episode(episode_path(args.episode))
    return 0


def _episode_frames(ep: dict, fps: int, blur: int = 1) -> int:
    """Total rendered frames; mirrors Episode.timeline() (cumulative rounding in output frames, times blur)."""
    blur = max(1, blur)
    out_fps, t, total = fps / blur, 0.0, 0
    for s in ep.get("shots", []):
        d = float(s["duration"])
        total += max(1, round((t + d) * out_fps) - round(t * out_fps)) * blur
        t += d
    return total


_CODEC: list[str] | None = None


def _which(exe: str) -> str:
    """Absolute path of a tool (Godot starts ffmpeg itself and may not search PATH)."""
    import shutil
    return shutil.which(exe) or exe


def video_codec(cfg: dict) -> list[str]:
    """H.264 encoder args: the GPU (NVENC) when this ffmpeg and machine have it, else x264 on the CPU.
    config.local.json "video_encoder": "nvenc" | "x264" forces one."""
    global _CODEC
    if _CODEC is None:
        want = cfg.get("video_encoder", "auto")
        nvenc = want == "nvenc"
        if want == "auto":
            try:  # a 1-frame test encode: the encoder can be listed but have no GPU behind it
                nvenc = subprocess.run([cfg["ffmpeg"], "-loglevel", "error", "-f", "lavfi", "-i", "color=c=black:s=256x256:d=0.1",
                                        "-c:v", "h264_nvenc", "-f", "null", "-"], capture_output=True, timeout=30).returncode == 0
            except (OSError, subprocess.TimeoutExpired):
                nvenc = False
        _CODEC = (["-c:v", "h264_nvenc", "-preset", "p5", "-tune", "hq", "-rc", "vbr", "-cq", "19", "-b:v", "0"] if nvenc
                  else ["-c:v", "libx264", "-preset", "medium", "-crf", "18"])
    return list(_CODEC)


def encode_frames(cfg: dict, frames_dir: Path, fps: int, out: Path, blur: int = 1) -> None:
    """Frames -> H.264. With blur > 1 the frames were rendered at fps * blur and every
    output frame is the average of `blur` sub-frames: real motion blur (whip pans)."""
    out.parent.mkdir(parents=True, exist_ok=True)
    # Match the streaming encoder: average the samples within each output frame.
    vf = ["-vf", f"tmix=frames={blur},trim=start_frame={blur - 1},setpts=PTS-STARTPTS,framestep={blur}"] if blur > 1 else []
    subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-framerate", str(fps * blur),
                    "-i", str(frames_dir / "%05d.png"), *vf, *video_codec(cfg), "-pix_fmt", "yuv420p", "-r", str(fps), "-movflags", "+faststart",
                    str(out)], check=True)


def concat_videos(cfg: dict, parts: list[Path], out: Path) -> None:
    listing = out.with_suffix(".txt")
    listing.write_text("".join(f"file '{p.as_posix()}'\n" for p in parts), encoding="utf-8")
    subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-f", "concat", "-safe", "0",
                    "-i", str(listing), "-c", "copy", "-movflags", "+faststart", str(out)], check=True)
    listing.unlink()


def cmd_render(cfg: dict, args) -> int:
    path = episode_path(args.episode)
    if not args.draft and not getattr(args, "force", False) and _shot_log(path).exists():
        log = _read_json(_shot_log(path))
        _, res0 = resolve_episode(path, verbose=False)
        missing = [s["name"] for s in res0["shots"] if log.get(s["name"], {}).get("status") != "approved"]
        if missing:
            print("ERROR: the final render needs every shot approved in the shot loop (tf shot EPISODE --status). "
                  f"Not yet: {', '.join(missing)}\n(--force skips this check)", file=sys.stderr)
            return 1
    elif not args.draft and not getattr(args, "force", False):
        import review
        missing = review.unapproved(path)
        if missing:
            print("ERROR: the final render needs every review item approved (tf review serve). Not yet:\n  - "
                  + "\n  - ".join(missing[:20]) + ("\n  ..." if len(missing) > 20 else "")
                  + "\n(--draft renders anyway; --force skips this check)", file=sys.stderr)
            return 1
    resolved, res = resolve_episode(path)
    ep = _read_json(resolved)
    ep_id = ep.get("id", path.parent.name)
    fps = int(ep.get("format", {}).get("fps", 30))
    scale = 1.0
    root = path.parent / "renders"
    blur = max(1, int(ep.get("format", {}).get("motion_blur", 1)))
    if args.draft:
        fps, scale, root, blur = 15, 0.5, path.parent / "preview" / "animatic", 1
    if getattr(args, "scale", None):
        scale = float(args.scale)
    frames_root = root / "frames"
    only = [s for s in (args.shots or "").split(",") if s]
    for d in frames_root.glob("[0-9]*_*"):
        if not only or d.name.split("_", 1)[1] in only:
            for f in d.glob("*.png"):
                f.unlink()
    if getattr(args, "remix", False):
        return _remix(cfg, res, root, ep_id, fps, args.draft)
    rfps = fps * blur  # rendered frame rate (sub-frames when motion blur is on)
    total = _episode_frames(ep, rfps, blur) + 40 * len(ep.get("shots", []))
    user = ["--episode", str(resolved), "--frames", str(frames_root), "--fps", str(rfps), "--scale", str(scale)]
    if only:
        user += ["--shots", ",".join(only)]
    # Default: Godot pipes raw frames straight into ffmpeg (no PNGs); --png keeps the frames on disk.
    stream = not getattr(args, "png", False)
    if stream:
        user += ["--stream", str(root / "shots"), "--ffmpeg", _which(cfg["ffmpeg"]), "--vcodec", "|".join(video_codec(cfg)),
                 "--blur", str(blur), "--out_fps", str(fps)]
    print(f"[TownForge] rendering {ep_id}: {len(ep.get('shots', []))} shots, "
          f"{_episode_frames(ep, rfps, blur)} frames at {rfps} fps" + (f" ({blur} sub-frames each)" if blur > 1 else ""))
    code = run_godot(cfg, user, pre_args=["--fixed-fps", str(rfps), "--disable-vsync", "--quit-after", str(total + 600)],
                     timeout=600 + total * 2)
    if code != 0:
        return code
    timeline = _read_json(frames_root / "timeline.json")
    import three_mode
    three_specs = three_mode.shot_specs(ep)
    parts = []
    for shot in timeline["shots"]:
        part = root / "shots" / f"{shot['dir']}.mp4"
        if shot["name"] in three_specs:  # filmed by three.js in place of the Godot picture (docs/THREE_SPEC.md)
            if not only or shot["name"] in only or not part.exists():
                code = three_mode.film_shots(cfg, ep, path.parent, [(shot["name"], shot["dir"], shot["frames"] / rfps)],
                                             root / "shots", fps, timeline["resolution"], video_codec(cfg))
                if code != 0:
                    return code
            parts.append(part)
            continue
        if stream:
            if not part.exists() or part.stat().st_size < 1000:
                if only and shot["name"] not in only:
                    print(f"[TownForge] shot {shot['name']} has never been rendered; "
                          "run without --shots to assemble the full video")
                    return 0
                print(f"ERROR: shot {shot['name']}: no video at {part}", file=sys.stderr)
                return 1
            parts.append(part)
            continue
        d = frames_root / shot["dir"]
        n = len(list(d.glob("*.png")))
        if n != shot["frames"]:
            if only and shot["name"] not in only:
                print(f"[TownForge] shot {shot['name']} has never been rendered; "
                      "run without --shots to assemble the full video")
                return 0
            print(f"ERROR: shot {shot['name']}: expected {shot['frames']} frames, found {n}", file=sys.stderr)
            return 1
        part = root / "shots" / f"{shot['dir']}.mp4"
        if not only or shot["name"] in only or not part.exists():
            encode_frames(cfg, d, fps, part, blur)
        parts.append(part)
    out = root / (f"{ep_id}_animatic.mp4" if args.draft else f"{ep_id}.mp4")
    secs = sum(float(s["duration"]) for s in timeline["shots"])
    has_sound = bool(res["lines"] or res["sfx"] or res["ambience"])
    if not has_sound:
        concat_videos(cfg, parts, out)
    else:
        concat_videos(cfg, parts, root / f"{ep_id}_picture.mp4")
        return _remix(cfg, res, root, ep_id, fps, args.draft)
    print(f"[TownForge] video -> {out} ({timeline['resolution'][0]}x{timeline['resolution'][1]}, "
          f"{fps} fps, {secs:.1f} s)")
    return 0


def _remix(cfg: dict, res: dict, root: Path, ep_id: str, fps: int, draft: bool) -> int:
    """Soundtrack + captions over the rendered picture (no Godot run)."""
    import episode_audio
    picture = root / f"{ep_id}_picture.mp4"
    timeline_path = root / "frames" / "timeline.json"
    if not picture.exists() or not timeline_path.exists():
        print(f"ERROR: no rendered picture at {picture}; run render without --remix first", file=sys.stderr)
        return 1
    timeline = _read_json(timeline_path)
    pic_secs = sum(float(s["duration"]) for s in timeline["shots"])
    if abs(pic_secs - res["duration"]) > 0.05:
        print(f"ERROR: the narration timing changed ({res['duration']:.2f} s vs the rendered {pic_secs:.2f} s); "
              "render the picture again (without --remix)", file=sys.stderr)
        return 1
    out = root / (f"{ep_id}_animatic.mp4" if draft else f"{ep_id}.mp4")
    audio = episode_audio.mix(res, root / "mix.wav", cfg["ffmpeg"])
    res["resolution"] = timeline["resolution"]
    captions = None
    if res["lines"] and res["captions"].get("enabled", True):
        captions = episode_audio.write_captions(res, root / "captions.ass")
    episode_audio.finish(cfg["ffmpeg"], picture, audio, captions, out, res["end_black"], fps, video_codec(cfg),
                         res.get("overlays"))
    lufs = episode_audio.measure_lufs(cfg["ffmpeg"], out)
    print(f"[TownForge] sound: {len(res['lines'])} lines, {len(res['sfx'])} effects, "
          f"{len(res['ambience'])} beds, {lufs:.1f} LUFS" + (", captions burned in" if captions else ""))
    print(f"[TownForge] video -> {out} ({timeline['resolution'][0]}x{timeline['resolution'][1]}, "
          f"{fps} fps, {pic_secs + res['end_black']:.1f} s)")
    return 0


def cmd_review(cfg: dict, args) -> int:
    import review
    path = episode_path(args.episode)
    if args.action == "prepare":
        gates = [g for g in (args.gate or "").split(",") if g] or None
        review.prepare(cfg, path, gates)
        return 0
    if args.action == "serve":
        review.serve(path, args.port, not args.no_browser)
        return 0
    print(review.notes(path))
    return 0


# --- framing check and the shot-by-shot loop ---------------------------------------------------

def _framing(cfg: dict, resolved: Path, out_json: Path, shots: str = "") -> list[dict]:
    user = ["--episode", str(resolved), "--framing", str(out_json)] + (["--shots", shots] if shots else [])
    if out_json.exists():
        out_json.unlink()
    code = run_godot(cfg, user, pre_args=["--fixed-fps", "30", "--quit-after", "100000"], timeout=1800)
    if code != 0 or not out_json.exists():
        raise SystemExit("ERROR: the framing check failed")
    return _read_json(out_json)


def _print_framing(issues: list[dict]) -> None:
    if not issues:
        print("[TownForge] framing: every reveal stays inside the 9:16 frame")
        return
    for it in issues:
        when = "cut off as it appears, " if it["first"] else ""
        print(f"[TownForge] framing: {it['shot']}: '{it['id']}' {when}off-frame ({it['side']}) "
              f"{it['off'] * 100:.0f}% of its time on screen ({it['from']:.1f}-{it['to']:.1f} s)")


def cmd_framing(cfg: dict, args) -> int:
    """Every reveal that appears in a shot must stay inside the 9:16 frame while it is on screen."""
    path = episode_path(args.episode)
    resolved, _ = resolve_episode(path, verbose=False)
    issues = _framing(cfg, resolved, path.parent / "build" / "framing.json", args.shots or "")
    _print_framing(issues)
    return 1 if issues else 0


SHOT_STATUSES = ("approved", "changes", "rejected")


def _shot_log(path: Path) -> Path:
    return path.parent / "review" / "shot_decisions.json"


def cmd_shot(cfg: dict, args) -> int:
    """The shot-by-shot loop: render shots as full-size clips with their sound and captions (+ a
    frame strip and the framing check) for the user to approve; or record their verdict."""
    import episode_audio
    import shot_loop
    path = episode_path(args.episode)
    if args.serve:
        shot_loop.write_index(path, resolve_episode(path, verbose=False)[1])
        shot_loop.serve(path, args.port, not args.no_browser)
        return 0
    log_path = _shot_log(path)
    log = _read_json(log_path) if log_path.exists() else {}
    if args.status or args.decide:
        resolved, res = resolve_episode(path, verbose=False)
        shot_loop.write_index(path, res)
        names = [s["name"] for s in res["shots"]]
        if args.decide:
            if not args.names:
                print("ERROR: name the shot(s) to decide on", file=sys.stderr)
                return 2
            for n in args.names.split(","):
                if n not in names:
                    print(f"ERROR: no shot '{n}' (shots: {', '.join(names)})", file=sys.stderr)
                    return 2
                log[n] = shot_loop.decide(path, n, args.decide, args.note or "", shot_loop.fingerprint(res, n))
        done = sum(1 for n in names if log.get(n, {}).get("status") == "approved")
        print(f"[TownForge] shots approved: {done}/{len(names)}")
        for i, n in enumerate(names):
            d = log.get(n)
            mark = d["status"] if d else "-"
            print(f"  {i:02d} {n:16} {mark}" + (f"  ({d['note']})" if d and d.get("note") else ""))
        return 0
    if not args.names:
        print("ERROR: name the shot(s) to render, e.g. tf shot jio_story open", file=sys.stderr)
        return 2
    resolved, res = resolve_episode(path, verbose=False)
    shot_loop.write_index(path, res)
    ep = _read_json(resolved)
    by_name = {s["name"]: (i, s) for i, s in enumerate(res["shots"])}
    want = args.names.split(",")
    for n in want:
        if n not in by_name:
            print(f"ERROR: no shot '{n}'", file=sys.stderr)
            return 2
    out = path.parent / "review" / "shot_loop"
    out.mkdir(parents=True, exist_ok=True)
    fmt = ep.get("format", {})
    if args.final:
        fps, blur = int(fmt.get("fps", 30)), max(1, int(fmt.get("motion_blur", 1)))
    else:
        fps, blur = 30, 1
    rfps = fps * blur
    raw = out / "raw"
    issues_path = out / "framing.json"
    user = ["--episode", str(resolved), "--frames", str(out / "work"), "--fps", str(rfps), "--scale", "1.0",
            "--shots", ",".join(want), "--stream", str(raw), "--ffmpeg", _which(cfg["ffmpeg"]),
            "--vcodec", "|".join(video_codec(cfg)), "--blur", str(blur), "--out_fps", str(fps),
            "--framing", str(issues_path)]
    frames = sum(max(1, round(float(by_name[n][1]["duration"]) * rfps)) for n in want)
    code = run_godot(cfg, user, pre_args=["--fixed-fps", str(rfps), "--disable-vsync", "--quit-after", str(frames + 2000)],
                     timeout=600 + frames * 2)
    if code != 0:
        return code
    import three_mode
    code = three_mode.film_shots(cfg, ep, path.parent, [(n, f"{by_name[n][0]:02d}_{n}", float(by_name[n][1]["duration"])) for n in want],
                                 raw, fps, fmt.get("resolution", [1080, 1920]), video_codec(cfg))
    if code != 0:
        return code
    # Sound and captions for the whole episode once, then each clip takes its slice.
    audio = episode_audio.mix(res, out / "mix.wav", cfg["ffmpeg"])
    res["resolution"] = fmt.get("resolution", [1080, 1920])
    captions = episode_audio.write_captions(res, out / "captions.ass") if res["lines"] else None
    fonts = out / "fonts"
    fonts.mkdir(exist_ok=True)
    font = ROOT / "godot" / "fonts" / "lilita_one" / "LilitaOne-Regular.ttf"
    if font.exists() and not (fonts / font.name).exists():
        (fonts / font.name).write_bytes(font.read_bytes())
    for n in want:
        i, sh = by_name[n]
        key = f"{i:02d}_{n}"
        edit, dur = float(sh["edit"]), float(sh["duration"])
        vf = f"setpts=PTS+{edit:.3f}/TB,ass=captions.ass:fontsdir=fonts,setpts=PTS-STARTPTS" if captions else "null"
        clip = out / f"{key}.mp4"
        shot_loop.archive_clip(path, key)
        subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-i", str((raw / f"{key}.mp4").resolve()),
                        "-ss", f"{edit:.3f}", "-t", f"{dur:.3f}", "-i", str(audio.resolve()), "-vf", vf,
                        "-map", "0:v:0", "-map", "1:a:0", *video_codec(cfg), "-pix_fmt", "yuv420p",
                        "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(clip.resolve())],
                       check=True, cwd=str(out))
        strip = out / f"{key}_strip.png"
        cols = max(4, min(10, int(dur * 3)))
        subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-i", str(clip), "-vf",
                        f"fps={cols / max(dur, 0.1):.4f},scale=216:-1,tile={cols}x1:padding=4:color=black",
                        "-frames:v", "1", str(strip)], check=True)
        lines = [ln for ln in res["lines"] if ln["shot"] == n]
        issues = [x for x in (_read_json(issues_path) if issues_path.exists() else []) if x["shot"] == n]
        shot_loop.record_render(path, key, {"key": key, "name": n, "duration": dur, "edit": edit,
                                            "text": " ".join(ln["text"] for ln in lines), "final": bool(args.final),
                                            "fps": fps, "fingerprint": shot_loop.fingerprint(res, n), "framing": issues})
        print(f"[TownForge] shot {key}: {dur:.2f} s  \"{' '.join(ln['text'] for ln in lines)}\"")
        print(f"[TownForge]   clip  -> {clip}")
        print(f"[TownForge]   strip -> {strip}")
        st = log.get(n, {}).get("status")
        if st:
            print(f"[TownForge]   previous verdict: {st}" + (f" ({log[n]['note']})" if log[n].get("note") else ""))
    _print_framing(_read_json(issues_path) if issues_path.exists() else [])
    return 0


def cmd_props(cfg: dict, args) -> int:
    """Search the imported model catalog before building a prop from primitives."""
    cat = _read_json(ROOT / "library" / "catalog.json")
    words = [w.lower() for w in args.query]
    hits = []
    for m in cat.get("models", []):
        hay = " ".join([m["id"], m.get("name", ""), m.get("category", ""), " ".join(m.get("tags", []))]).lower()
        if all(w in hay for w in words):
            hits.append(m)
    for m in hits[: args.limit]:
        sz = "x".join(f"{v:.2f}" for v in m.get("size", []))
        print(f"{m['id']:58} {m.get('category', ''):10} {sz:18} {m.get('thumb', '')}")
    print(f"[TownForge] {len(hits)} model(s) match {' '.join(args.query)!r}"
          + (f" (showing {args.limit})" if len(hits) > args.limit else "")
          + ". Use one as a reveal: {\"prop\": \"<id>\"} (docs/REVEALS_SPEC.md), or in a gag via KitDB.")
    return 0


def cmd_storyboard(cfg: dict, args) -> int:
    path = episode_path(args.episode)
    resolved, _ = resolve_episode(path)
    ep = _read_json(resolved)
    out = path.parent / "preview" / "storyboard"
    out.mkdir(parents=True, exist_ok=True)
    for f in out.glob("*.png"):
        f.unlink()
    only = [s for s in (getattr(args, "shots", None) or "").split(",") if s]
    n_shots = len(only) if only else len(ep.get("shots", []))
    extra = (["--shots", ",".join(only)] if only else []) + (["--scale", str(args.scale)] if getattr(args, "scale", None) else [])
    code = run_godot(cfg, ["--episode", str(resolved), "--storyboard", str(out)] + extra,
                     pre_args=["--fixed-fps", "30", "--quit-after", str(1000 + 100 * n_shots)],
                     timeout=300 + 20 * n_shots)
    if code != 0:
        return code
    import three_mode
    code = three_mode.storyboard_stills(cfg, ep, path.parent, out, only)
    if code != 0:
        return code
    # Shot numbers grow past 99 in long-form episodes: match any digits, sort by number then still.
    stills = sorted(out.glob("[0-9]*_*_[abc].png"), key=lambda f: (int(f.name.split("_", 1)[0]), f.name[-5]))
    if len(stills) != 3 * n_shots:
        print(f"ERROR: expected {3 * n_shots} storyboard stills, got {len(stills)}", file=sys.stderr)
        return 1
    # One row per shot: start | middle | end.
    seq = out / "_seq"
    seq.mkdir(exist_ok=True)
    for i, s in enumerate(stills):
        (seq / f"{i:04d}.png").write_bytes(s.read_bytes())
    sheet = path.parent / "preview" / "storyboard.png"
    subprocess.run([cfg["ffmpeg"], "-y", "-loglevel", "error", "-framerate", "1", "-i", str(seq / "%04d.png"),
                    "-vf", f"scale=200:-1,tile=3x{n_shots}:padding=4:color=white", "-frames:v", "1", str(sheet)],
                   check=True)
    for f in seq.glob("*.png"):
        f.unlink()
    seq.rmdir()
    print(f"[TownForge] storyboard -> {sheet} (one row per shot: start, middle, end)")
    return 0


def _overrides(args) -> list[str]:
    out = []
    if getattr(args, "look", None):
        out += ["--look", args.look]
    if getattr(args, "seed", None) is not None:
        out += ["--seed", str(args.seed)]
    if getattr(args, "time", None):
        out += ["--time", args.time]
    if getattr(args, "weather", None):
        out += ["--weather", args.weather]
    return out


def _read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def cmd_library(_cfg: dict, _args) -> int:
    """Print what the director can use: looks, shot templates, named views."""
    print("LOOKS (library/looks) - use as \"look\": \"<id>\" or {\"base\": \"<id>\", ...overrides}")
    for path in sorted((ROOT / "library" / "looks").glob("*.json")):
        look = _read_json(path)
        bits = []
        if "base" in look:
            bits.append(f"base {look['base'] if isinstance(look['base'], str) else 'inline'}")
        if "time" in look:
            bits.append(f"time {look['time']}")
        if look.get("weather"):
            bits.append("weather " + ",".join(f"{k}={v}" for k, v in look["weather"].items()))
        tags = ",".join(look.get("tags", []))
        print(f"  {path.stem:<18} {look.get('description', '')}")
        print(f"  {'':<18} [{'; '.join(bits)}]{('  tags: ' + tags) if tags else ''}")
    print("\nSHOT TEMPLATES (library/shots) - use as {\"template\": \"<id>\", \"subject\": \"<anchor>\"}")
    for path in sorted((ROOT / "library" / "shots").glob("*.json")):
        shot = _read_json(path)
        print(f"  {path.stem:<18} {shot.get('description', '')}")
    print("\nKITS (library/kits) - set param \"kit\": \"<id>\" (or \"primitive\"), \"season\": summer|autumn|winter|dead|dead_winter")
    for path in sorted((ROOT / "library" / "kits").glob("*.json")):
        print(f"  {path.stem:<18} {_read_json(path).get('description', '')}")
    cat_path = ROOT / "library" / "catalog.json"
    if cat_path.exists():
        from collections import Counter
        models = _read_json(cat_path)["models"]
        counts = Counter(m["category"] for m in models)
        print(f"\nCATALOG (library/catalog.json) - {len(models)} models: " + ", ".join(f"{k} {v}" for k, v in counts.most_common()))
    print("\nCHARACTERS (library/characters) - actor \"character\": \"<id>\"")
    for path in sorted((ROOT / "library" / "characters").glob("*.json")):
        print(f"  {path.stem:<18} {_read_json(path).get('description', '')}")
    acts_path = ROOT / "library" / "actions.json"
    if acts_path.exists():
        acts = _read_json(acts_path)["actions"]
        moving = [f"{k} ({v['speed']} m/s)" for k, v in acts.items() if v.get("gait")]
        standing = [k + (f" (freeze marks: {', '.join(v['marks'])})" if v.get("marks") else "")
                    for k, v in acts.items() if not v.get("gait")]
        print("\nACTIONS (library/actions.json)")
        print("  standing: " + ", ".join(standing))
        print("  moving (route gaits): " + ", ".join(moving))
    print("\nNAMED VIEWS - use as \"<view>\" or {\"view\": \"<view>\", ...overrides}")
    print("  aerial, street, house[:house_N], intersection, entrance")
    return 0


def _godot_import(cfg: dict) -> int:
    print("[TownForge] Godot import (first run can take a few minutes)...")
    proc = subprocess.run([cfg["godot"], "--headless", "--path", str(GODOT_PROJECT), "--import"],
                          capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800)
    errors = [l for l in (proc.stdout + proc.stderr).splitlines() if "ERROR" in l]
    for line in errors[:20]:
        print(line)
    return proc.returncode or (1 if errors else 0)


def _catalog(cfg: dict, pack: str | None) -> int:
    print("[TownForge] building catalog + thumbnails...")
    extra = ["--", "--pack", pack] if pack else []
    proc = subprocess.run([cfg["godot"], "--path", str(GODOT_PROJECT), "res://tools/catalog.tscn", *extra],
                          capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=1800)
    out = proc.stdout + proc.stderr
    for line in out.splitlines():
        if "[TownForge]" in line or "SCRIPT ERROR" in line:
            print(line)
    return proc.returncode


def cmd_assets(cfg: dict, args) -> int:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import assets
    if args.assets_command == "import":
        for r in assets.extract_all():
            print(f"[TownForge] {r['id']:<26} {r['status']:<8} {r['files']} files")
        code = _godot_import(cfg)
        if code != 0:
            return code
        return _catalog(cfg, None)
    return _catalog(cfg, args.pack)


def cmd_look_save(cfg: dict, args) -> int:
    """Save a look object (a .json file holding a look, or a spec with an inline look)."""
    src = _read_json(Path(args.file))
    look = src.get("look", src) if isinstance(src.get("look"), dict) else src
    if not isinstance(look, dict):
        print("ERROR: no look object found in", args.file, file=sys.stderr)
        return 1
    name = args.name
    dest = ROOT / "library" / "looks" / f"{name}.json"
    if dest.exists() and not args.force:
        print(f"ERROR: {dest.relative_to(ROOT)} exists (use --force to replace it)", file=sys.stderr)
        return 1
    look = {"id": name, **{k: v for k, v in look.items() if k != "id"}}
    if args.description:
        look["description"] = args.description
    if not look.get("description"):
        print("ERROR: a saved look needs a description (--description \"...\")", file=sys.stderr)
        return 1
    previous = dest.read_text(encoding="utf-8") if dest.exists() else None
    dest.write_text(json.dumps(look, indent=2) + "\n", encoding="utf-8")
    code = run_godot(cfg, ["--spec", DEFAULT_SPEC, "--look", name, "--validate"], headless=True)
    if code != 0:
        if previous is None:
            dest.unlink()
        else:
            dest.write_text(previous, encoding="utf-8")
        print("ERROR: look is invalid; nothing saved", file=sys.stderr)
        return code
    print(f"[TownForge] saved look '{name}' -> {dest.relative_to(ROOT)}")
    return 0


def cmd_preview_set(cfg: dict, args) -> int:
    spec_path = (ROOT / args.spec) if not Path(args.spec).is_absolute() else Path(args.spec)
    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    set_id = spec.get("set", {}).get("id", spec_path.stem)
    look = args.look or spec.get("look", "look")
    if not isinstance(look, str):
        look = look.get("id", "inline")
    if args.time:
        look += "_t" + args.time.replace(":", "")
    if args.weather:
        look += "_" + args.weather.replace("=", "").replace(",", "_").replace(".", "")
    seed = args.seed if args.seed is not None else spec.get("set", {}).get("seed")
    out = Path(args.out) if args.out else ROOT / "output" / "previews" / f"{set_id}_s{seed}_{look}"
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.png"):
        old.unlink()
    views = spec.get("preview", {}).get("views", ["aerial", "street", "house", "intersection", "entrance"])
    # Frame budget: if a script error stops the run before it quits, Godot
    # still exits instead of leaving a window open.
    budget = 600 + 60 * len(views)
    code = run_godot(cfg, ["--spec", str(spec_path), "--stills", str(out), *_overrides(args)],
                     pre_args=["--quit-after", str(budget)])
    if code != 0:
        return code
    stills = sorted(p for p in out.glob("[0-9]*_*.png"))
    if len(stills) != len(views):
        print(f"ERROR: expected {len(views)} stills, got {len(stills)} (see errors above)", file=sys.stderr)
        return 1
    sheet = out / "contact_sheet.png"
    contact_sheet(cfg, stills, sheet)
    print(f"[TownForge] contact sheet -> {sheet}")
    return 0


def cmd_clip(cfg: dict, args) -> int:
    """Cut a real clip into an episode: frames for library:clip_screen + its audio for an sfx.
    episodes/<id>/clips/<name>/00001.jpg..., clip.json (fps, frames, size, source); episodes/<id>/audio/clip_<name>.wav."""
    ep_dir = episode_path(args.episode).parent
    src = Path(args.source)
    if not src.exists():
        print(f"ERROR: no such video: {src}", file=sys.stderr)
        return 2
    if not args.name.replace("_", "").isalnum():
        print("ERROR: clip name: letters, digits and _ only", file=sys.stderr)
        return 2
    if args.to <= args.start:
        print("ERROR: --to must be after --from", file=sys.stderr)
        return 2
    out = ep_dir / "clips" / args.name
    out.mkdir(parents=True, exist_ok=True)
    for f in out.glob("*.jpg"):
        f.unlink()
    dur = args.to - args.start
    ff = cfg["ffmpeg"]
    subprocess.run([ff, "-y", "-loglevel", "error", "-ss", f"{args.start:.3f}", "-t", f"{dur:.3f}", "-i", str(src),
                    "-vf", f"fps={args.fps},scale={args.width}:-2", "-q:v", "3", str(out / "%05d.jpg")], check=True)
    frames = sorted(out.glob("*.jpg"))
    if not frames:
        print("ERROR: ffmpeg produced no frames (check --from/--to)", file=sys.stderr)
        return 1
    probe = subprocess.run([ff, "-hide_banner", "-i", str(frames[0])], capture_output=True, text=True).stderr
    import re as _re
    m = _re.search(r", (\d+)x(\d+)", probe)
    w, h = (int(m.group(1)), int(m.group(2))) if m else (args.width, args.width * 9 // 16)
    audio = None
    if not args.no_audio:
        (ep_dir / "audio").mkdir(exist_ok=True)
        audio = ep_dir / "audio" / f"clip_{args.name}.wav"
        r = subprocess.run([ff, "-y", "-loglevel", "error", "-ss", f"{args.start:.3f}", "-t", f"{dur:.3f}", "-i", str(src),
                            "-vn", "-ac", "1", "-ar", "48000", "-c:a", "pcm_s16le", str(audio)])
        if r.returncode != 0 or not audio.exists():
            audio = None
    meta = {"fps": args.fps, "frames": len(frames), "size": [w, h], "source": args.credit or src.name,
            "from": args.start, "to": args.to}
    (out / "clip.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
    rel = out.relative_to(ROOT).as_posix()
    print(f"[TownForge] clip {args.name}: {len(frames)} frames {w}x{h} at {args.fps} fps -> {rel}")
    print(f'  gag:   {{"script": "library:clip_screen", "params": {{"clip": "{rel}", "start": <time>, "device": "tablet"}}}}')
    if audio:
        print(f'  sound: {{"file": "audio/{audio.name}", "at": <same time>}} in "sfx"')
    print("  Record where it came from in the episode's SOURCES.md (AGENTS.md rule 4).")
    return 0


def cmd_explore(cfg: dict, args) -> int:
    cmd = [cfg["godot_gui"], "--path", str(GODOT_PROJECT), "--", "--spec", args.spec, *_overrides(args)]
    subprocess.Popen(cmd)
    print("[TownForge] explore window launched")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="tf", description="TownForge pipeline")
    sub = ap.add_subparsers(dest="command", required=True)
    sub.add_parser("test", help="run Godot + Python tests")
    v = sub.add_parser("validate", help="validate a spec")
    v.add_argument("spec")
    for name, helptext in (("preview-set", "render preview stills + contact sheet"),
                           ("explore", "open the interactive fly-through window")):
        p = sub.add_parser(name, help=helptext)
        p.add_argument("spec", nargs="?", default=DEFAULT_SPEC)
        p.add_argument("--look", help="override the spec's look (e.g. day, dusk, night_fog)")
        p.add_argument("--seed", type=int, help="override the set seed")
        p.add_argument("--time", help="time of day on top of the look, e.g. 03:33")
        p.add_argument("--weather", help="weather on top of the look, e.g. fog=0.8,rain=0.5")
        if name == "preview-set":
            p.add_argument("--out", help="output directory (default output/previews/<set>_s<seed>_<look>)")
    rp = sub.add_parser("render", help="render an episode to MP4")
    rp.add_argument("episode", help="episodes/<id>/episode.json or <id>")
    rp.add_argument("--draft", action="store_true", help="half resolution, 15 fps animatic in preview/")
    rp.add_argument("--shots", help="re-render only these shots (comma-separated names)")
    rp.add_argument("--remix", action="store_true", help="rebuild only the sound and captions over the rendered picture")
    rp.add_argument("--force", action="store_true", help="final render even if review items are not approved")
    rp.add_argument("--scale", type=float, help="resolution scale (e.g. 0.5 for a quick look at full frame rate)")
    rp.add_argument("--png", action="store_true", help="save every frame as a PNG (default: stream frames straight to ffmpeg)")
    pp = sub.add_parser("props", help="search the model catalog (find an existing prop before building one)")
    pp.add_argument("query", nargs="+", help="words that must all match (id, name, category, tags)")
    pp.add_argument("--limit", type=int, default=40)
    fr = sub.add_parser("framing", help="check that every reveal stays inside the 9:16 frame")
    fr.add_argument("episode")
    fr.add_argument("--shots", help="only these shots (comma-separated)")
    sp = sub.add_parser("shot", help="shot-by-shot loop: render shot clips for approval, or record a verdict")
    sp.add_argument("episode")
    sp.add_argument("names", nargs="?", help="shot name(s), comma-separated")
    sp.add_argument("--final", action="store_true", help="the episode's own fps and motion blur (default: 30 fps, no blur)")
    sp.add_argument("--decide", choices=SHOT_STATUSES, help="record the user's verdict on the named shot(s)")
    sp.add_argument("--note", help="the user's note with the verdict")
    sp.add_argument("--status", action="store_true", help="list every shot and its verdict")
    sp.add_argument("--serve", action="store_true", help="open the shot loop in the browser (watch, decide, render)")
    sp.add_argument("--port", type=int, default=8770)
    sp.add_argument("--no-browser", action="store_true")
    rv = sub.add_parser("review", help="approval board: prepare, serve, notes")
    rv.add_argument("action", choices=["prepare", "serve", "notes"])
    rv.add_argument("episode", help="episodes/<id>/episode.json or <id>")
    rv.add_argument("--gate", help="prepare only these gates: env,cast,voice,shots")
    rv.add_argument("--port", type=int, default=8765)
    rv.add_argument("--no-browser", action="store_true")
    vp = sub.add_parser("voice", help="synthesize + time the narration, print the timing table")
    vp.add_argument("episode", help="episodes/<id>/episode.json or <id>")
    sb = sub.add_parser("storyboard", help="start/mid/end stills of every shot")
    sb.add_argument("episode", help="episodes/<id>/episode.json or <id>")
    sb.add_argument("--shots", help="only these shots (comma-separated)")
    sb.add_argument("--scale", type=float, help="still size as a fraction of the episode resolution (default 1/3)")
    cl = sub.add_parser("clip", help="cut a real video clip into an episode (frames for library:clip_screen + audio)")
    cl.add_argument("episode", help="episodes/<id>/episode.json or <id>")
    cl.add_argument("name", help="clip name (letters, digits, _)")
    cl.add_argument("source", help="the source video file")
    cl.add_argument("--from", dest="start", type=float, required=True, help="start in the source (seconds)")
    cl.add_argument("--to", type=float, required=True, help="end in the source (seconds)")
    cl.add_argument("--fps", type=int, default=30)
    cl.add_argument("--width", type=int, default=720, help="frame width in pixels")
    cl.add_argument("--credit", help="source / credit line stored in clip.json")
    cl.add_argument("--no-audio", action="store_true")
    sub.add_parser("library", help="list looks, shot templates and views")
    lk = sub.add_parser("look", help="manage looks")
    lk_sub = lk.add_subparsers(dest="look_command", required=True)
    save = lk_sub.add_parser("save", help="validate a look object and save it to library/looks/")
    save.add_argument("name")
    save.add_argument("file", help="JSON file with a look object (or a spec with an inline look)")
    save.add_argument("--description")
    save.add_argument("--force", action="store_true", help="replace an existing look")
    asp = sub.add_parser("assets", help="import downloaded asset packs")
    asp_sub = asp.add_subparsers(dest="assets_command", required=True)
    asp_sub.add_parser("import", help="extract incoming/*.zip, run Godot import, rebuild catalog")
    cat = asp_sub.add_parser("catalog", help="rebuild library/catalog.json and thumbnails")
    cat.add_argument("--pack", help="only this pack")
    import three_mode
    three_mode.add_parsers(sub)
    args = ap.parse_args(argv)
    cfg = load_config()
    if args.command == "assets":
        return cmd_assets(cfg, args)
    if args.command == "look":
        return cmd_look_save(cfg, args)
    if args.command == "three":
        return three_mode.cmd_three(cfg, args, video_codec)
    if args.command == "forma":
        return three_mode.cmd_forma(cfg, args)
    handlers = {"test": cmd_test, "validate": cmd_validate, "library": cmd_library,
                "preview-set": cmd_preview_set, "explore": cmd_explore,
                "render": cmd_render, "storyboard": cmd_storyboard, "voice": cmd_voice, "review": cmd_review,
                "framing": cmd_framing, "shot": cmd_shot, "props": cmd_props, "clip": cmd_clip}
    return handlers[args.command](cfg, args)


if __name__ == "__main__":
    sys.exit(main())
