"""Generates episodes/sindoor_shield/episode.json (run after editing; never hand-edit the JSON).

    python episodes/sindoor_shield/make_episode.py

Stage 0 (2026-12-01): narration + lines + one placeholder shot per beat, enough for `tf voice` to record and time the
approved script v2 (script.md). Shots get their places, gags and cameras as they are built, one at a time.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

# (line id, text, inline style tag, shot). Tags: only tense / excited / whispers / sighs / mischievously:
# "serious" and "proud" were read aloud by the TTS on 2026-12-01.
# One beat = one shot name (beats.md); a beat's sentences are split into
# phrases so each can carry its own delivery and so captions and cues can point at them.
SCRIPT = [
    ("l1", "Pakistan said it destroyed India's S-400.", "", "hook_tv"),
    ("l2", "Three days later, Modi stood right in front of it.", "mischievously", "adampur_hook"),
    ("l3a", "Because for three nights,", "tense", "ops_room"),
    ("l3b", "Pakistan kept firing,", "", "ops_room"),
    ("l3c", "and India kept catching.", "excited", "ops_room"),
    ("l4a", "Night one.", "tense", "night_one"),
    ("l4b", "Drones and missiles at fifteen Indian military bases,", "", "night_one"),
    ("l4c", "from Srinagar to Bhuj.", "", "night_one"),
    ("l5a", "India's radars see every one.", "", "akashteer"),
    ("l5b", "The Army's network, Akashteer,", "excited", "akashteer"),
    ("l5c", "hands each target to the nearest gun.", "", "akashteer"),
    ("l6a", "Then Pakistan aims at something that isn't a base at all.", "tense", "golden_temple"),
    ("l6b", "The Golden Temple.", "whispers", "golden_temple"),
    ("l7a", "Over Amritsar, Akash missiles, made in India,", "excited", "amritsar_fire"),
    ("l7b", "and L-70 guns fire into the dark.", "excited", "amritsar_fire"),
    ("l7c", "The Army says every drone and missile came down.", "", "amritsar_fire"),
    ("l8", "Near Jalandhar, students at LPU watch from their hostel as lights race across the sky.", "tense", "lpu_watch"),
    ("l9a", "Flash. Flash. Flash.", "excited", "lpu_flash"),
    ("l9b", "Blown apart in the air, one after another.", "", "lpu_flash"),
    ("l9c", "And the students are cheering.", "excited", "lpu_flash"),
    ("l10a", "Night two.", "tense", "night_two"),
    ("l10b", "Three to four hundred drones, at thirty-six places,", "", "night_two"),
    ("l10c", "from Leh to Sir Creek.", "", "night_two"),
    ("l10d", "Many of them Turkish.", "", "night_two"),
    ("l11a", "Guns from a 1950s design spit five shells a second.", "excited", "guns_jam"),
    ("l11b", "Other drones are jammed until they fall.", "", "guns_jam"),
    ("l12a", "Night three.", "tense", "night_three"),
    ("l12b", "A ballistic missile streaks toward Delhi.", "", "night_three"),
    ("l13a", "India's long-range layer is waiting:", "", "sirsa"),
    ("l13b", "MRSAM, and the S-400, which reaches four hundred kilometres.", "", "sirsa"),
    ("l13c", "The missile is shot down over Sirsa.", "excited", "sirsa"),
    ("l14", "So Pakistan announces it destroyed that S-400, at Adampur.", "mischievously", "claim_tv"),
    ("l15", "That evening: ceasefire.", "sighs", "ceasefire"),
    ("l16a", "Two days later, the Air Force lays out what it shot down.", "", "briefing"),
    ("l16b", "Turkish drones. Pieces of a Chinese missile.", "", "briefing"),
    ("l17a", "And that destroyed S-400?", "mischievously", "adampur_end"),
    ("l17b", "Modi went to Adampur, and stood right in front of it.", "excited", "adampur_end"),
]

NARRATION = {
    "model": "gemini-3.8-flash-lite-tts",
    "voice": "Charon",
    "single_take": True,
    "inline_tags": True,
    "max_pause": 0.25,
    "speed": 1.1,
    "style": "",
    "script": [t for _, t, _, _ in SCRIPT],
    "script_styles": [s for _, _, s, _ in SCRIPT],
}


# Music: NCS "Montagem Toma" (130 BPM). Track landmarks (s): drop 1 14.52, breakdown 30.92, drop 2 43.42, breakdown
# 74.77, drop 3 87.48. Word times from the 2026-12-01 take: "catching" 8.57, "Flash" 37.11, "ceasefire" 67.95,
# l16a 68.67, "front" (l17b) 77.08. Re-derive both offsets after any retake.
#   cue A from 0, offset 14.52 - 8.57 = 5.95: drop 1 on "catching", the breakdown right after "The Golden Temple",
#     the build under Amritsar and the LPU students, drop 2 on "Flash" (43.42 - 5.95 = 37.47), cut on "ceasefire".
#   cue B from l16a, offset 87.48 - (77.08 - 68.67) = 79.07: the breakdown under the briefing, drop 3 on "front".
MUSIC = [
    {"file": "audio/lib/music/montagem_toma.wav", "at": 0.0, "offset": 5.95,
     "until": {"line": "l15", "word": "ceasefire", "edge": "end", "offset": 0.15},
     "gain": -13, "fade_in": 0.0, "fade_out": 0.35, "duck": 0.55},
    {"file": "audio/lib/music/montagem_toma.wav", "at": {"line": "l16a"}, "offset": 79.07,
     "gain": -13, "fade_in": 0.6, "fade_out": 0.8, "duck": 0.55},
]


def P(x, y, z):
    return {"world": [x, y, z]}


def W(line, word=None, offset=0.0):
    r = {"line": line}
    if word is not None:
        r["word"] = word
    if offset:
        r["offset"] = offset
    return r


def cam(at, look, mm, dof=0.0, **kw):
    c = {"at": P(*at), "look_at": P(*look), "lens_mm": mm, **kw}
    if dof:
        c["dof"] = {"strength": dof}
    return c


# --- places (world origins far apart so no place sees another) -----------------------------------------------------
ADAMPUR = (0.0, 0.0, 0.0)
DHABA = (3000.0, 0.0, 0.0)


def at(origin, x, y, z):
    return (origin[0] + x, origin[1] + y, origin[2] + z)


# Adampur, morning of 13 May: high bright sun from behind the S-400 (south-east, toward the camera's left) so the
# canisters and Modi carry a rim; warm haze over the apron for depth; saturated, high key (toon_bright).
ADAMPUR_LOOK = {
    "base": "toon_bright", "time": "10:20",
    "sun": {"elevation": 30, "azimuth": 195, "color": "#ffe9c8", "energy": 1.7, "shadows": True, "visible": True},
    "ambient": {"color": "#ffe2c2", "energy": 0.62, "sky": 0.22},
    "weather": {"clouds": 0.3, "wind": 0.35},
    "fog": {"begin": 40, "end": 260, "curve": 1.2, "volumetric": 0.004, "color": "#f3dcb6", "anisotropy": 0.6, "length": 40},
    "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.2},
    "ssao": True,
    "grade": {"contrast": 1.08, "saturation": 1.25, "vignette": 0.12, "grain": 0.0},
}
# The dhaba, night of 10 May: deep blue night, the shed lit warm, the TV cool. Colourful, never murky.
DHABA_LOOK = {
    "base": "toon_drama", "time": "22:40",
    "ambient": {"color": "#8fa4d8", "energy": 0.42, "sky": 0.15},
    "fog": {"begin": 12, "end": 70, "curve": 1.1, "volumetric": 0.02, "color": "#6f7fa8"},
    "glow": {"enabled": True, "intensity": 0.7, "bloom": 0.06, "threshold": 1.0},
    "grade": {"contrast": 1.06, "saturation": 1.25, "vignette": 0.16, "grain": 0.0},
    "exposure": 1.12,
}


def hook():
    """Lines 1-2: the claim on a dhaba TV, then through the screen to Adampur, where Modi stands before the S-400."""
    D = lambda x, y, z: at(DHABA, x, y, z)
    A = lambda x, y, z: at(ADAMPUR, x, y, z)
    tv = D(0.6, 2.55, -2.45)
    shots = [
        # Over the trucker's shoulder, pushing into the TV until the screen fills the frame (we go through it).
        {"name": "hook_tv", "duration": "fit", "look": DHABA_LOOK,
         "camera": {"from": cam(D(2.7, 1.85, 4.6), D(0.0, 1.7, -2.2), 24, 0.18),
                    "to": cam(D(0.6, 2.42, 0.55), tv, 30, 0.12), "ease": "in"}},
        # Low behind the airmen's berets, craning up past Modi on the dais to the raised canisters behind him.
        # The famous frame: low in the corridor between the airmen, Modi on the dais facing us, the raised canisters
        # towering straight up behind him; the camera sinks and tilts up as he is named, landing on "in front of it".
        {"name": "adampur_hook", "duration": "fit", "look": ADAMPUR_LOOK, "flash_in": 0.16, "hold": 0.35,
         "camera": {"from": cam(A(0.35, 1.35, 7.2), A(0.0, 1.9, 0.0), 26, 0.2),
                    "to": cam(A(0.15, 0.66, 2.9), A(0.05, 4.0, -6.0), 20, 0.12), "ease": "in_out"}},
    ]
    gags = [
        {"id": "dhaba", "script": "gags/dhaba.gd", "t": 0, "at": P(*DHABA), "params": {"flicker": 0.12}},
        {"id": "adampur", "script": "gags/adampur.gd", "t": 0, "at": P(*ADAMPUR), "params": {"raise": 86, "key": [0.0, 1.5, 0.3]}},
    ]
    actors = [
        # The dhaba: two truckers watching, the owner at his stove.
        {"id": "trucker", "character": "toon_ss_trucker_a", "at": P(*D(1.05, 0, 1.35)), "facing": P(*D(0.6, 0, -2.4)),
         "action": "idle", "shown": [[0.0, {"shot": "adampur_hook"}]],
         "cues": [{"t": 0.0, "expression": "neutral"}, {"t": W("l1", "destroyed"), "expression": "shocked"}]},
        {"id": "trucker_2", "character": "toon_ss_trucker_b", "at": P(*D(-0.9, 0, 0.6)), "facing": P(*D(0.6, 0, -2.4)),
         "action": "fold_arms", "shown": [[0.0, {"shot": "adampur_hook"}]],
         "cues": [{"t": 0.0, "expression": "side_eye"}]},
        {"id": "owner", "character": "toon_ss_dhaba_owner", "at": P(*D(-2.3, 0, -1.25)), "facing": P(*D(-2.2, 0, -1.9)),
         "action": "interact", "shown": [[0.0, {"shot": "adampur_hook"}]]},
        # Adampur: Modi on the dais, an officer beside him, the airmen filling the apron in front.
        {"id": "modi", "character": "toon_ss_modi", "at": P(*A(0.0, 0.46, 0.3)), "keep_y": True, "facing": P(*A(0.5, 0.46, 10)),
         "action": "idle_formal", "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]],
         "cues": [{"t": {"shot": "adampur_hook"}, "expression": "determined"},
                  {"t": W("l2", "front", -0.1), "expression": "smug"}]},
        {"id": "officer", "character": "toon_ss_iaf_officer", "at": P(*A(-2.0, 0.46, -0.3)), "keep_y": True,
         "facing": P(*A(-1.5, 0.46, 10)), "action": "idle_formal",
         "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]},
    ]
    # An honour line at attention behind the dais, and the launcher crew by the S-400.
    for i in range(10):
        x = -6.4 + i * 1.42 + (0.0 if i < 5 else 0.0)
        if abs(x) < 1.2:
            continue
        actors.append({"id": f"guard_{i}", "character": ["toon_ss_airman_a", "toon_ss_airman_b", "toon_ss_airman_c", "toon_ss_airman_d"][i % 4],
                       "at": P(*A(x, 0, -3.4)), "facing": P(*A(x, 0, 10)), "action": "idle_formal",
                       "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    for i, (x, z, fx, fz) in enumerate([(4.0, -6.0, 6.0, -8.0), (7.2, -5.6, 8.0, -8.0), (-3.0, -6.4, -1.0, -9.0)]):
        actors.append({"id": f"crew_{i}", "character": "toon_jawan_" + "abc"[i], "at": P(*A(x, 0, z)),
                       "facing": P(*A(fx, 0, fz)), "action": "idle", "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    # Two blocks of airmen either side of a corridor (the camera's path), facing the dais.
    for i, (x0, z0, w, d, n) in enumerate([(-8.0, 3.2, 6.6, 7.5, 30), (1.4, 3.2, 6.6, 7.5, 30)]):
        actors.append({"id": f"airmen_{i}", "character": "toon_ss_airman_a", "at": P(*A(x0 + w / 2, 0, z0 + d / 2)),
                       "facing": P(*A(0, 0, 0)), "action": "idle_formal",
                       "crowd": {"count": n, "area": [w, d], "spacing": 1.1,
                                 "characters": ["toon_ss_airman_a", "toon_ss_airman_b", "toon_ss_airman_c", "toon_ss_airman_d"]},
                       "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    return shots, gags, actors


def build() -> dict:
    hook_shots, gags, actors = hook()
    shots, seen = list(hook_shots), {s["name"] for s in hook_shots}
    for _, _, _, shot in SCRIPT:
        if shot not in seen:
            seen.add(shot)
            shots.append({"name": shot, "duration": "fit", "camera": cam((0, 1.6, 6), (0, 1.4, 0), 30)})
    return {
        "schema_version": "0.1",
        "id": "sindoor_shield",
        "title": "India's sky has layers (Operation Sindoor air defence)",
        "set": "specs/sets/sindoor_shield.json",
        "look": {"base": "toon_bright", "time": "13:00"},
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "lines": [{"id": i, "text": t, "style": s, "shot": sh} for i, t, s, sh in SCRIPT],
        "captions": {"style": "toon", "max_words": 2, "position": 0.78},
        "music": MUSIC,
        "actors": actors,
        "gags": gags,
        "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
