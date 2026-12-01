"""Create the brief whistled phrase used in the freight bay."""
import math
import wave
from array import array
from pathlib import Path


def make_whistle(path: Path) -> None:
    rate = 48000
    samples = array("h")
    phase = 0.0
    for frequency, duration in ((690, 0.32), (835, 0.24), (760, 0.29), (605, 0.44)):
        for index in range(round(rate * duration)):
            t = index / rate
            pitch = frequency + 8 * math.sin(math.tau * 5 * t) - 24 * math.exp(-25 * t)
            phase += math.tau * pitch / rate
            envelope = min(1, t / 0.045, (duration - t) / 0.065)
            samples.append(round(9200 * envelope * (math.sin(phase) + 0.105 * math.sin(2 * phase))))
        samples.extend([0] * round(0.040 * rate))
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as output:
        output.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        output.writeframes(samples.tobytes())
