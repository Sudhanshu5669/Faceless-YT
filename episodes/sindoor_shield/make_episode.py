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


def build() -> dict:
    shots, seen = [], set()
    for _, _, _, shot in SCRIPT:
        if shot not in seen:
            seen.add(shot)
            shots.append({"name": shot, "duration": "fit", "camera": {"at": [0, 1.6, 6], "look_at": [0, 1.4, 0]}})
    return {
        "schema_version": "0.1",
        "id": "sindoor_shield",
        "title": "India's sky has layers (Operation Sindoor air defence)",
        "set": "specs/sets/pokhran.json",
        "look": {"base": "toon_bright", "time": "13:00"},
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "lines": [{"id": i, "text": t, "style": s, "shot": sh} for i, t, s, sh in SCRIPT],
        "captions": {"style": "toon", "max_words": 2, "position": 0.78},
        "music": MUSIC,
        "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
