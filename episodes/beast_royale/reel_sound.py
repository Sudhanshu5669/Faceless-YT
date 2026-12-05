"""Build the Beast Royale flyover reel's deterministic stereo sound mix."""
from pathlib import Path
import sys

import numpy as np
from scipy import signal
from scipy.io import wavfile

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from pipeline import sfx

DURATION = 10.5
SR = sfx.SR
LENGTH = round(DURATION * SR)
OUT = Path(__file__).with_name("preview") / "reel_mix.wav"


def band_noise(rng, count, low, high):
    white = rng.standard_normal(count)
    filt = signal.butter(2, (low, high), btype="bandpass", fs=SR, output="sos")
    return signal.sosfilt(filt, white)


def add(mix, source, at, gain, pan=0.0):
    start = round(at * SR)
    count = min(len(source), len(mix) - start)
    if count <= 0:
        return
    coefficients = np.sqrt(np.array([1.0 - pan, 1.0 + pan]) * 0.5)
    mix[start:start + count] += source[:count, None] * coefficients * gain


def make_footstep(rng):
    t = np.arange(round(0.31 * SR)) / SR
    pressure = np.sin(2 * np.pi * (86 * t - 47 * t * t)) * np.exp(-28 * t)
    grit = band_noise(rng, len(t), 650, 3900) * np.exp(-25 * t)
    grit += 0.4 * band_noise(rng, len(t), 1100, 4300) * np.exp(-((t - 0.077) / 0.032)**2)
    return (0.48 * pressure + 0.55 * grit) * np.minimum(1.0, 230 * t)


def distant_metal():
    t = np.arange(round(2.5 * SR)) / SR
    modes = [(93, 2.3, 0.7), (139, 2.7, 0.54), (215, 3.4, 0.5),
             (387, 5.5, 0.28), (541, 6.2, 0.22), (766, 9.5, 0.09)]
    decay = sum(gain * np.sin(2 * np.pi * hz * t) * np.exp(-rate * t) for hz, rate, gain in modes)
    return decay * np.minimum(1.0, 340 * t)


def main():
    rng = np.random.default_rng(83600)
    t = np.arange(LENGTH) / SR
    mix = np.zeros((LENGTH, 2))
    gust = 0.7 + 0.24 * np.sin(2 * np.pi * 0.19 * t) + 0.11 * np.sin(2 * np.pi * 0.37 * t)
    shared_air = 0.24 * band_noise(rng, LENGTH, 36, 160) + 0.102 * band_noise(rng, LENGTH, 180, 920)
    for ear in range(2):
        mix[:, ear] = gust * (shared_air + 0.065 * band_noise(rng, LENGTH, 260, 1700))

    distant_birds = sfx.make("whistle", salt=73)
    for at, pan, speed in [(1.22, -0.6, 2.9), (1.76, -0.3, 3.4), (2.05, 0.17, 2.8)]:
        add(mix, sfx.resample(distant_birds, speed), at, 0.034, pan)

    for at, pan, gain in [(4.13, -0.10, 0.57), (4.88, 0.37, 0.48)]:
        add(mix, make_footstep(rng), at, gain, pan)
        add(mix, sfx.make("tick", salt=round(at * 100)), at + 0.04, 0.044, pan)
    add(mix, make_footstep(rng), 5.35, 0.27, 0.48)
    add(mix, sfx.make("creak", salt=85), 5.39, 0.095, 0.39)

    impact = distant_metal()
    for delay, level, pan in [(0.0, 0.23, 0.51), (0.106, 0.069, -0.28), (0.268, 0.043, 0.13)]:
        add(mix, impact, 6.45 + delay, level, pan)
    swell = np.clip((t - 6.45) / 2.9, 0, 1) ** 1.4
    tension = np.sin(2 * np.pi * 54.8 * t) + 0.35 * np.sin(2 * np.pi * 82.3 * t + 0.25)
    mix += (0.084 * tension * swell)[:, None]
    add(mix, sfx.make("tick", salt=12), 7.12, 0.070, -0.28)

    envelope = np.minimum(1.0, t / 0.18) * np.clip((DURATION - t) / 0.37, 0, 1)
    mix *= envelope[:, None]
    mix *= 0.88 / np.max(np.abs(mix))
    OUT.parent.mkdir(exist_ok=True)
    wavfile.write(OUT, SR, np.rint(mix * 32767).astype(np.int16))


if __name__ == "__main__":
    main()

