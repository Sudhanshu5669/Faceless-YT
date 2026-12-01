"""Builds episodes/sindoor_shield/audio/lib/ (git-ignored): the licensed music, fetched from its official source.

    python episodes/sindoor_shield/make_audio.py

Music: MXZI, SK3TCH01, X972 - "Montagem Toma" (NCS, 2025). Free in independent creators' videos, monetised included;
credit in the description; no changes beyond cutting it to fit; never uploaded on its own. See SOURCES.md.
"""
import subprocess
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
MUSIC = HERE / "audio" / "lib" / "music"
TRACKS = {"montagem_toma": "https://ncs.io/api/download/montagemtoma"}


def main() -> int:
    MUSIC.mkdir(parents=True, exist_ok=True)
    for name, url in TRACKS.items():
        mp3 = MUSIC / f"{name}.mp3"
        if not mp3.exists():
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(req) as r:
                mp3.write_bytes(r.read())
        wav = MUSIC / f"{name}.wav"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", str(mp3), "-ac", "2", "-ar", "48000",
                        "-c:a", "pcm_s16le", str(wav)], check=True)
        print(f"{wav.relative_to(HERE)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
