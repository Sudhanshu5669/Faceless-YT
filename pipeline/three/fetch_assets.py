"""Fetch the three.js mode's Poly Haven assets (CC0) listed in library/three/assets.json.

    python pipeline/three/fetch_assets.py            # download what is missing -> library/three/polyhaven/<id>/
    python pipeline/three/fetch_assets.py --dry      # list files and sizes only

The files are git-ignored (rebuilt by this script); library/three/assets.json and SOURCES.md are the record.
Poly Haven assets are CC0 (https://polyhaven.com/license): free for commercial use, no credit required.
"""
import json
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "library" / "three" / "assets.json"
OUT = ROOT / "library" / "three" / "polyhaven"
UA = {"User-Agent": "TownForge-asset-fetch"}
# Poly Haven file-list keys for each map we use (glTF/three conventions: OpenGL normals)
MAPS = {"diff": "Diffuse", "nor": "nor_gl", "rough": "Rough", "ao": "AO", "disp": "Displacement"}


def _json(url: str):
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
        return json.loads(r.read().decode("utf-8"))


def plan() -> list[tuple[str, str, int, Path]]:
    """[(asset id, url, size, destination)] for every file the manifest asks for."""
    spec = json.loads(MANIFEST.read_text(encoding="utf-8"))
    out = []
    for a in spec["assets"]:
        files = _json(f"https://api.polyhaven.com/files/{a['id']}")
        res = a.get("res", "2k")
        if a["type"] == "hdri":
            f = files["hdri"][res]["hdr"]
            out.append((a["id"], f["url"], f["size"], OUT / a["id"] / f"{a['id']}_{res}.hdr"))
            continue
        for m in a.get("maps", ["diff", "nor", "rough"]):
            f = files[MAPS[m]][res]["jpg" if m != "disp" else "png"]
            ext = f["url"].rsplit(".", 1)[1]
            out.append((a["id"], f["url"], f["size"], OUT / a["id"] / f"{m}.{ext}"))
    return out


def main(argv: list[str]) -> int:
    files = plan()
    total = sum(s for _, _, s, _ in files)
    for aid, url, size, dest in files:
        print(f"  {size / 1e6:6.1f} MB  {aid:28} {dest.name}" + ("  (have)" if dest.exists() else ""))
    print(f"  {total / 1e6:6.1f} MB  total, {len(files)} files")
    if "--dry" in argv:
        return 0
    for aid, url, size, dest in files:
        if dest.exists() and dest.stat().st_size == size:
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=300) as r:
            dest.write_bytes(r.read())
        if dest.stat().st_size != size:
            print(f"ERROR: {dest} is {dest.stat().st_size} bytes, expected {size}", file=sys.stderr)
            return 1
        print(f"[fetch] {aid}/{dest.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
