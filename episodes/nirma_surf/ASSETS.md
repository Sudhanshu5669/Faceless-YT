# nirma_surf: assets

## Built in Blender (`blender/`, output in `incoming/nirma_surf/blender/`, git-ignored; rebuild with the command in each script)

| Model | Script | Notes |
|---|---|---|
| `bicycle.glb` | `blender/bicycle.py` | Indian black roadster, rear carrier, rod brakes, sprung leather saddle, brass bell, headlamp, chain guard, folded kickstand. 1.78 m long, 28-inch wheels. Forward +X (glTF +X), up +Y. |

`bicycle.glb` nodes: `bicycle` > `body` > `wheel_r` (spin about local Y), `steer` (turns about the head-tube axis) > `wheel_f`
(spin about local Y), `crank` (spin about local Y). Anchors: `carrier_top` (stack packets here), `saddle_top`, `grip_l`, `grip_r`
(hand targets), `pedal_l`, `pedal_r` (foot targets), `bell_lever`, `ground`. Materials by name (override in Godot): `paint`,
`chrome`, `steel_dark`, `rubber`, `leather`, `brass`, `glass`, `red`. Plain PBR materials (no baked vertex colours).

## Downloaded (CC0, imported 2026-12-02, see `library/logos/SOURCES.md`)

- `kenney_furniture`: `televisionVintage`, `radio`, `ceilingFan`, `lampRoundTable`, `lampSquareCeiling`, `cardboardBoxClosed/Open`,
  `books`, `bookcaseClosed`, `cabinetTelevision`, `sideTable`, `table*`, `chair*`, `doorway*`, `wall*`, `rug*`, `plantSmall*`.
- `kenney_commercial`: `building-skyscraper-a..e`, `building-a..n`, `low-detail-building-*`, awnings.
- Logos: `library/logos/nirma_surf/nirma.svg` (public domain, trademarked), `surf_excel.svg` (today's Surf Excel, fair use; anachronistic for 1969-1988).
