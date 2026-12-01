"""A cartoon fly buzz (synthesised, no licence needed): a 2.4 s buzzing pass that wavers and fades."""
import math
import wave
from array import array
from pathlib import Path


def make_buzz(path: Path, seconds: float = 2.4) -> None:
    rate = 48000
    out = array("h")
    phase = 0.0
    for i in range(int(rate * seconds)):
        t = i / rate
        f = 205 + 35 * math.sin(math.tau * 3.1 * t) + 18 * math.sin(math.tau * 7.7 * t)
        phase += math.tau * f / rate
        saw = 2 * ((phase / math.tau) % 1.0) - 1          # buzzy sawtooth
        am = 0.65 + 0.35 * math.sin(math.tau * 11 * t)    # wing flutter
        env = min(1.0, t / 0.06) * min(1.0, (seconds - t) / 0.5) * (0.75 + 0.25 * math.sin(math.tau * 0.9 * t))
        out.append(int(7000 * env * am * saw))
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        w.writeframes(out.tobytes())
