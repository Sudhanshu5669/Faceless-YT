"""Builds episodes/purulia/audio/lib/ (git-ignored) from the downloaded packs in incoming/.

    python episodes/purulia/make_audio.py

Sound effects: Sonniss GDC 2026 Game Audio Bundle (licence v2.0: commercial use in our video, no attribution; the raw
sounds may not be redistributed, so they never enter git). Music: Scott Buckley, "Unraveling", CC BY 4.0 (credit in
the description: incoming/music_doom/LICENSE.txt). Same cutting rules as bombay_gold/make_audio.py.
"""
import importlib.util
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
_spec = importlib.util.spec_from_file_location("bombay_audio", ROOT / "episodes" / "bombay_gold" / "make_audio.py")
base = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(base)
OUT = HERE / "audio" / "lib"
SR = base.SR

# name: (pack folder fragment, file fragment, mode, seconds)   mode: "onset" | "loud" | start second
SFX = {
    "boom_big": ("Trailer Booms", "011", "onset", 5.0),
    "boom_mid": ("Trailer Booms", "075", "onset", 4.0),
    "boom_far": ("Trailer Booms", "214", "onset", 4.0),
    "whoosh": ("Ultra Transitions", "Woosh Sweep Slide", "onset", 1.5),
    "braam_creepy": ("Ultra Transitions", "Transition Braam Slow Dark", "onset", 5.0),
    "drop": ("Bass Drops & Downers Vol. 2", "Slow 07", "onset", 3.0),
    "impact_sweep": ("Colossal Impacts", "Impact Cut Sweep", "onset", 3.0),
    "plane_cabin": ("", "Airplane Interior Small Plane Cruise", 3.0, 14.0),
    "jet": ("Air Designed", "Blast Off Clean", "onset", 4.0),
    "crickets": ("", "Forest Crickets, Birds", 3.0, 14.0),
    "meadow": ("Highlands of Norway", "Meadow Pipits", 3.0, 14.0),
    "walla": ("Crowds Walla and Everyday", "Metro Station Entrance Hall", 3.0, 10.0),
    "thud": ("Moaning Metal", "Metal Hit Thud", "onset", 2.5),
    "metal_slam": ("Haunting Ambiences Vol. 3", "Metal Bangs, Metal Hits", "onset", 2.5),
    "wood_hit": ("Haunting Ambiences Vol. 3", "Wooden Hit, Dark", "onset", 2.0),
    "latch": ("Lock And Mechanism", "Click Deep Mechanism Latch", "onset", 1.2),
    "switch": ("USA Hotel", "LightSwitch_On05", "onset", 1.0),
    "newspaper": ("Paper Foley", "Newspaper Static", "loud", 1.2),
    "paper": ("Paper Foley", "A4 Printing Paper", "onset", 1.2),
    "phone": ("Antique Telephone", "Pick Up & Drop", "onset", 1.8),
    "suitcase": ("Antique Luggage", "Suitcase Being Locked", "onset", 1.2),
    "clock_tick": ("Antique Clocks", "Crooked Antique Clock", "onset", 3.0),
    "train": ("", "TrainInterior09", 3.0, 5.0),
    "skid": ("Cars - Mad Mustang", "Tire Skids on Gravel", "onset", 2.5),
    "cloth": ("Foley T-Shirt", "ClothMovement24", "onset", 1.0),
    "water": ("Campfire - Bonfire", "Putting Out Fire", "onset", 1.6),
}


def find(pack: str, frag: str) -> Path:
    for d in sorted(base.SON.iterdir()):
        if pack in d.name:
            for f in sorted(d.rglob("*.wav")):
                if frag in f.name:
                    return f
    raise SystemExit(f"ERROR: no file matching {pack!r} / {frag!r} in {base.SON}")


def main() -> int:
    for name, (pack, frag, mode, secs) in SFX.items():
        x = base.decode(find(pack, frag), 1)
        n = int(secs * SR)
        if mode == "onset":
            peak = np.max(np.abs(x)) or 1.0
            i0 = max(0, int(np.argmax(np.abs(x) > 0.12 * peak)) - int(0.01 * SR))
        elif mode == "loud":
            n = min(n, x.size - 1)
            c = np.concatenate([[0.0], np.cumsum(x * x)])
            i0 = int(np.argmax(c[n:] - c[:-n]))
        else:
            i0 = min(int(float(mode) * SR), max(0, x.size - n))
        seg = x[i0:i0 + n].copy()
        fade = min(int(0.3 * SR), seg.size)
        seg[-fade:] *= np.linspace(1.0, 0.0, fade)
        peak = np.max(np.abs(seg)) or 1.0
        base.write(OUT / "sfx" / f"{name}.wav", seg / peak * 0.9, 1)
        print(f"sfx   {name:14} {seg.size / SR:5.1f} s")
    music = base.decode(base.MUS / "Unraveling.mp3", 2)
    base.write(OUT / "music" / "unraveling.wav", music.reshape(-1), 2)
    m = music.mean(axis=1)
    blocks = m[: m.size // (SR * 8) * SR * 8].reshape(-1, SR * 8)
    print("music rms per 8 s:", " ".join(f"{v:.2f}" for v in np.sqrt((blocks ** 2).mean(axis=1))))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
