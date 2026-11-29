"""Builds episodes/mona_lisa/audio/lib/ (git-ignored) from the downloaded packs in incoming/.

    python episodes/mona_lisa/make_audio.py

Sound effects: Sonniss GDC 2026 Game Audio Bundle (licence v2.0: commercial use in our video, no attribution; the raw
sounds may not be redistributed, so they never enter git). The glass "tink" of a knuckle on a pane is synthesised here
(a few inharmonic partials with a fast decay). Music: Kevin MacLeod, "Sneaky Snitch" (incompetech.com), CC BY 4.0:
credit line in the description (incoming/music_monalisa/LICENSE.txt).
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
MUSIC_DIR = ROOT / "incoming" / "music_monalisa"

# name: (pack folder fragment, file fragment, mode, seconds)   mode: "onset" | "loud" | start second
SFX = {
    "gallery_amb": ("Grand Central Station", "MainHallAmbience03B", 4.0, 20.0),
    "latch": ("Antique Luggage", "Suitcase Being Locked", "onset", 1.0),
    "cloth": ("Foley T-Shirt", "ClothMovement24", "onset", 1.0),
    "paper": ("Paper Foley", "A4 Printing Paper", "onset", 1.2),
    "clock_tick": ("Antique Clocks", "Crooked Antique Clock", "onset", 4.0),
    "bell": ("Church Bells", "Near Distance", "onset", 6.0),
    "street_amb": ("Urban Life Exteriors", "City Courtyard Calm", 3.0, 16.0),
    "whoosh": ("Ultra Transitions", "Woosh Sweep Slide", "onset", 1.5),
}


def glass_tink(seconds: float = 1.2) -> np.ndarray:
    """A knuckle on a framed pane: a dull knock, then a short bright ring (inharmonic partials)."""
    t = np.arange(int(seconds * SR)) / SR
    ring = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d)
               for f, a, d in [(2210, 0.5, 9.0), (3380, 0.32, 12.0), (4930, 0.2, 16.0), (6950, 0.1, 22.0)])
    rng = np.random.default_rng(1911)
    knock = rng.normal(0, 1, t.size) * np.exp(-t * 90.0)
    knock = np.convolve(knock, np.ones(12) / 12, mode="same") * 0.9 + np.sin(2 * np.pi * 180 * t) * np.exp(-t * 40) * 0.6
    x = ring * 0.7 + knock
    return x / np.max(np.abs(x)) * 0.9


def main() -> int:
    for name, (pack, frag, mode, secs) in SFX.items():
        try:
            x = base.decode(base.find(pack, frag), 1)
        except SystemExit as e:
            print(f"skip  {name}: {e}")
            continue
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
    base.write(OUT / "sfx" / "glass_tink.wav", glass_tink(), 1)
    print("sfx   glass_tink      1.2 s (synthesised)")
    mp3 = sorted(MUSIC_DIR.glob("*.mp3")) if MUSIC_DIR.exists() else []
    if mp3:
        music = base.decode(mp3[0], 2)
        base.write(OUT / "music" / "sneaky_snitch.wav", music.reshape(-1), 2)
        print(f"music sneaky_snitch {music.shape[0] / SR:6.1f} s  ({mp3[0].name})")
    else:
        print("music: incoming/music_monalisa/*.mp3 not there yet")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
