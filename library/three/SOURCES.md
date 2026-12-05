# three.js mode assets: sources and licences

| Asset | Source | Licence | Used for |
|---|---|---|---|
| Poly Haven HDRI `cobblestone_street_night` (2k) | https://polyhaven.com/a/cobblestone_street_night | CC0 | lambretta_rain: night light + reflections |
| Poly Haven textures `painted_plaster_wall`, `white_plaster_02`, `brick_4`, `asphalt_02`, `corrugated_iron_02`, `weathered_brown_planks`, `cracked_concrete_wall` (2k) | https://polyhaven.com/textures | CC0 | lambretta_rain: facades, lane, shutters, doors, slabs |
| "Lambretta" by Antonio_Adams | https://sketchfab.com/3d-models/lambretta-6804cbb838c54f43b193aafb0069ea77 | CC-BY-4.0 (credit required) | lambretta_rain hero; credit line in godot/assets/sketchfab_lambretta/LICENSE.txt |
| "Cardboard box" by macriciox (Fab) | https://www.fab.com/listings/dcb7339a-a32f-4071-b011-38be856a847a | CC-BY-4.0 (credit required) | lambretta_rain: cartons by the shop (godot/assets/fab_cardboard_box) |
| "Garbage Bin & Trash Bags" by Glowbox3D (Fab) | https://www.fab.com/library/assets/efd369f9-b9b8-4ceb-97aa-506e8f6ed9be | CC-BY-4.0 (credit required) | lambretta_rain: the bin (godot/assets/fab_garbage_bin) |

Poly Haven files live in `library/three/polyhaven/` (git-ignored); `python pipeline/three/fetch_assets.py` downloads them
from `library/three/assets.json`. CC0: https://polyhaven.com/license (no credit required; we credit anyway).
