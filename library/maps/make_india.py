"""India outline (exterior rings, [lon, lat]) from a GeoJSON file: python -I library/maps/make_india.py SRC.geojson library/maps/india.json"""
import json
import sys
from pathlib import Path

TOLERANCE = 0.035     # degrees, about 4 km
MIN_AREA = 0.0008     # square degrees: keeps the island chains, drops sandbanks


def area(ring):
    return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(ring, ring[1:] + ring[:1]))) / 2


def thin(points):
    """Douglas-Peucker on an open line."""
    keep = {0, len(points) - 1}
    stack = [(0, len(points) - 1)]
    while stack:
        i, j = stack.pop()
        (ax, ay), (bx, by) = points[i], points[j]
        length = ((bx - ax) ** 2 + (by - ay) ** 2) ** 0.5
        best, far = 0.0, None
        for k in range(i + 1, j):
            px, py = points[k]
            if length < 1e-9:
                d = ((px - ax) ** 2 + (py - ay) ** 2) ** 0.5
            else:
                d = abs((bx - ax) * (ay - py) - (ax - px) * (by - ay)) / length
            if d > best:
                best, far = d, k
        if far is not None and best > TOLERANCE:
            keep.add(far)
            stack += [(i, far), (far, j)]
    return [points[k] for k in sorted(keep)]


def crosses(a, b, c, d):
    def side(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    return side(a, b, c) * side(a, b, d) <= 0 and side(c, d, a) * side(c, d, b) < 0


def untangle(ring):
    """Simplifying a creek can make the outline cross itself, which cannot be filled: cut those tiny loops."""
    found = True
    while found:
        found = False
        n = len(ring)
        for i in range(n):
            for j in range(i + 2, min(i + 12, n - 1)):
                if crosses(ring[i], ring[i + 1], ring[j], ring[j + 1]):
                    del ring[i + 1: j + 1]
                    found = True
                    break
            if found:
                break
    return ring


def rings(node):
    kind = node.get("type")
    if kind == "FeatureCollection":
        for f in node["features"]:
            yield from rings(f)
    elif kind == "Feature":
        yield from rings(node["geometry"])
    elif kind == "Polygon":
        yield node["coordinates"][0]
    elif kind == "MultiPolygon":
        for part in node["coordinates"]:
            yield part[0]
    else:
        raise SystemExit(f"unexpected GeoJSON type: {kind}")


out = []
for ring in rings(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))):
    ring = [(float(p[0]), float(p[1])) for p in ring]
    if ring[0] == ring[-1]:
        ring = ring[:-1]
    size = area(ring)
    if size < MIN_AREA:
        continue
    far = max(range(len(ring)), key=lambda k: (ring[k][0] - ring[0][0]) ** 2 + (ring[k][1] - ring[0][1]) ** 2)
    closed = thin(ring[: far + 1])[:-1] + thin(ring[far:] + ring[:1])[:-1]
    if size < 0.02:
        closed = ring[:: max(1, len(ring) // 12)]
    closed = untangle([[round(x, 3), round(y, 3)] for x, y in closed])
    if len(closed) >= 3:
        twice = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(closed, closed[1:] + closed[:1]))
        out.append((size, closed if twice < 0 else closed[::-1]))     # clockwise in lon/lat for the slab builder
out.sort(key=lambda r: -r[0])
with open(sys.argv[2], "w", encoding="utf-8", newline="") as f:
    print(json.dumps({"rings": [r for _, r in out]}, separators=(",", ":")), file=f)
lons = [p[0] for _, r in out for p in r]
lats = [p[1] for _, r in out for p in r]
print(f"{len(out)} rings, {sum(len(r) for _, r in out)} points, lon {min(lons)}..{max(lons)}, lat {min(lats)}..{max(lats)}")
