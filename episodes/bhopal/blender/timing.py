"""Writes episodes/bhopal/build/timing.json and build/narration.wav from the recorded narration (system Python).

    python episodes/bhopal/blender/timing.py

The Blender scripts read timing.json for every shot start, line start and word time (seconds on the edit timeline),
so cameras and cues land on the spoken words exactly as the Godot pipeline's W(line, word) references do.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
EP = ROOT / "episodes" / "bhopal"
sys.path.insert(0, str(ROOT / "pipeline"))
import episode_audio as ea  # noqa: E402


def main() -> None:
    res = ea.resolve(EP / "episode.json", verbose=False)
    shots = [{"name": s["name"], "start": round(s["edit"], 4), "dur": s["duration"]} for s in res["shots"]]
    lines = {}
    for ln in res["lines"]:
        t0 = ln["edit"]
        lines[ln["id"]] = {"shot": ln["shot"], "start": round(t0, 4), "dur": ln["dur"], "text": ln["text"],
                           "words": [{"w": w["w"], "s": round(t0 + w["s"], 4), "e": round(t0 + w["e"], 4)}
                                     for w in ln["words"]]}
    out = EP / "build"
    out.mkdir(exist_ok=True)
    (out / "timing.json").write_text(json.dumps({"duration": res["duration"], "shots": shots, "lines": lines},
                                                indent=1, ensure_ascii=False), encoding="utf-8")
    ea.mix(res, out / "narration.wav")
    print("wrote", out / "timing.json", "and", out / "narration.wav", f"({res['duration']:.2f} s)")


if __name__ == "__main__":
    main()
