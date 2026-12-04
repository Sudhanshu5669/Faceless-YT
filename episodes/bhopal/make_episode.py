"""Generates episodes/bhopal/episode.json (run after editing; never hand-edit the JSON).

    python episodes/bhopal/make_episode.py

Stage 0 (2026-12-04): narration + lines + one placeholder shot per beat, enough for `tf voice bhopal` to record and
time the approved script v2 (script.md, angle B, approved by the user on 2026-12-04). The shots themselves are
rendered in **Blender** for this episode (the user, 2026-12-04: "lets try this one in blender"); the word times that
`tf voice` writes to build/ drive the Blender cameras and cues (blender/README.md).
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

# (line id, text, inline style tag, shot). Tags used sparingly: restraint, real deaths. Only tense / whispers / sighs
# (other tags have been read aloud by the TTS). One beat = one shot (beats.md).
SCRIPT = [
    ("l1", "The Bhopal pesticide plant had four safety systems to stop a poison gas leak.", "", "hook"),
    ("l2", "The night it leaked, not one of them worked.", "tense", "hook"),
    ("l3", "Inside tank 610 sit forty-two tonnes of methyl isocyanate, a gas twice as heavy as air.", "", "tank"),
    ("l4", "If it ever leaks, it won't rise. It will roll through the streets.", "", "sketch"),
    ("l5", "In 1982, a local reporter, Rajkumar Keswani, warns the city in print. Three times.", "", "sketch"),
    ("l6", "\"Bhopal is sitting at the mouth of a volcano.\"", "", "volcano"),
    ("l7", "Nobody listens. His own friends call him crazy.", "", "volcano"),
    ("l8", "The second of December, 1984: water gets into tank 610.", "tense", "water"),
    ("l9", "The gas starts to heat up.", "", "water"),
    ("l10", "Safety system one was meant to keep it cold. To save money, it's been switched off.", "", "cooling"),
    ("l11", "At eleven, the pressure gauge reads five times normal.", "tense", "gauge"),
    ("l12", "The operators decide the gauge is broken.", "", "gauge"),
    ("l13", "Just after half past twelve, a safety valve bursts. The gas pours out.", "tense", "burst"),
    ("l14", "Safety system two, the scrubber that should neutralise it, is on standby.", "", "scrubber"),
    ("l15", "Safety system three, the flare tower that should burn it, is waiting for a new pipe.", "", "flare"),
    ("l16", "Safety system four, the water sprays, can't reach the top of the stack.", "", "sprays"),
    ("l17", "At ten to one, the siren sounds. Then someone switches it off.", "tense", "siren"),
    ("l18", "The cloud slides over the sleeping city, low, just as Keswani wrote it would.", "whispers", "cloud"),
    ("l19", "He ties wet handkerchiefs over his family's faces and gets them out on two scooters.", "", "escape"),
    ("l20", "More than half a million people breathe it.", "", "dawn"),
    ("l21", "Officially, 3,787 die. Other counts pass sixteen thousand.", "", "dawn"),
    ("l22", "The next year, Keswani becomes the youngest person ever to win a national journalism award.", "", "award"),
    ("l23", "He says he might be the first to win it for such a spectacular failure.", "sighs", "award"),
    ("l24", "Twenty-five years later, seven of the company's Indian officials are convicted.", "", "verdict"),
    ("l25", "Two years each. Out on bail the same day.", "", "verdict"),
]

NARRATION = {
    "model": "gemini-3.8-flash-lite-tts",
    "voice": "Charon",
    "single_take": True,
    "inline_tags": True,
    "max_pause": 0.35,
    "speed": 1.05,
    "style": "",
    "script": [t for _, t, _, _ in SCRIPT],
    "script_styles": [s for _, _, s, _ in SCRIPT],
}


def build() -> dict:
    shots, lines, seen = [], [], set()
    for lid, text, style, shot in SCRIPT:
        if shot not in seen:
            seen.add(shot)
            shots.append({"name": shot, "duration": "fit",
                          "camera": {"at": {"world": [0, 1.6, 6]}, "look_at": {"world": [0, 1.4, 0]}, "lens_mm": 30}})
        lines.append({"id": lid, "shot": shot, "at": 0.0, "text": text, "style": style})
    return {
        "schema_version": "0.1", "id": "bhopal",
        "title": "Every Safeguard Was Off: the Night of Bhopal",
        "description": "On the night of 2-3 December 1984, methyl isocyanate leaked from Union Carbide's pesticide plant "
                       "in Bhopal. Four safety systems failed; a local reporter had warned the city two years earlier.",
        # Placeholder set for the Godot validator; the pictures come from Blender (blender/).
        "set": "specs/sets/blackwood.json", "look": "toon_bright",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "captions": {"enabled": True, "max_words": 2, "style": "toon"},
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
