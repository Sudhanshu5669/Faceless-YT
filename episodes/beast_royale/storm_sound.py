"""Deterministic sound design for the Day Four storm escape."""
import json
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 48000
ROOT = Path(__file__).with_name("preview")
rng = np.random.default_rng(401736)
time = np.arange(6 * SR) / SR
mix = np.zeros((len(time), 2))


def noise(length, low, high):
    white = rng.standard_normal(length)
    filt = signal.butter(2, (low, high), btype="bandpass", fs=SR, output="sos")
    return signal.sosfilt(filt, white)


def place(wave, start, gain, pan=0.0):
    first = round(start * SR)
    count = min(len(wave), len(mix) - first)
    if count > 0:
        stereo = np.sqrt((1.0 + np.array([-pan, pan])) / 2)
        mix[first:first + count] += wave[:count, None] * stereo * gain


def main():
    sheet = noise(len(time), 190, 3200)
    subterranean = noise(len(time), 32, 156)
    for channel in range(2):
        angle = channel * 0.65
        gust = 0.66 + 0.21 * np.sin(2 * np.pi * 0.19 * time + angle) + 0.07 * np.sin(2 * np.pi * 0.58 * time)
        mix[:, channel] = (0.16 * sheet + 0.46 * subterranean + 0.18 * noise(len(time), 1080, 5400)) * gust
    motif = np.sin(2 * np.pi * 52.9 * time) + 0.36 * np.sin(2 * np.pi * 79.2 * time + 0.8)
    mix[:] += (0.043 * motif * np.clip((time - 0.5) / 3.9, 0, 1))[:, None]

    contacts = json.loads((ROOT / "storm_footfalls.json").read_text(encoding="utf-8"))
    for index, when in enumerate(contacts):
        t = np.arange(round(0.47 * SR)) / SR
        upward = noise(len(t), 170, 1900) * np.exp(-18*t)
        spatters = noise(len(t), 480, 3630) * np.exp(-((t-0.085)/0.06)**2)
        pressure = np.sin(2*np.pi*(102*t-93*t*t))*np.exp(-32*t)
        foot = (0.39*upward + 0.27*spatters + 0.26*pressure)*np.minimum(1.0, 240*t)
        place(foot, when, 0.40 + 0.11*(index%3), -0.20 + (index%2)*0.29)
    for when, pan in [(0.83,0.68),(2.12,-0.48),(3.13,0.27),(4.44,-0.14)]:
        t = np.arange(round(0.38 * SR)) / SR
        cloth = noise(len(t), 115, 1100) * np.sin(np.pi*t/0.38)**2
        place(cloth,when,0.09,pan)

    t = np.arange(round(2.6 * SR)) / SR
    roll = (0.92 * noise(len(t),25,159) + 0.28 * noise(len(t),107,480)) * (1-np.exp(-16*t)) * np.exp(-1.65*t)
    place(roll,3.96,0.68,-0.35)
    place(roll,4.14,0.29,0.58)

    envelope = np.minimum(1.0, time/0.14)*np.clip((6-time)/0.23,0,1)
    mix[:] *= envelope[:,None]
    peak = np.max(np.abs(mix))
    if peak > 0.0:
        mix[:] *= 0.86/peak
    wavfile.write(ROOT / "storm_mix.wav", SR, np.rint(mix*32767).astype(np.int16))


if __name__ == "__main__":
    main()

