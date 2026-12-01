# sindoor_shield: asset request (2026-12-01)

Our catalog has no military models. Sketchfab search (downloadable, licence and description read for each).
Download target: `incoming/sindoor_shield/sketchfab/` (glTF/GLB). All CC BY 4.0: credit line in the video description.

## Approved (user, 2026-12-01; the user downloads them from Sketchfab)

| Need (script line) | Model | Author | Faces | Licence | Notes |
|---|---|---|---|---|---|
| Golden Temple (6, 7) | [Golden Temple Amritsar](https://sketchfab.com/3d-models/f1d25df7f2f841209ae81468241a15d4) | sanjaysinghfazilka | 956k | CC BY | hero set; we add the sarovar water, causeway, lights, sangat |
| S-400 launcher (13, 14, 17) | [s-400](https://sketchfab.com/3d-models/3458009aa5df425f9bd3e1651709d54d) | sami1230 | 1.07M | CC BY | "made in Blender", untextured: we paint it olive in Godot; decimate in Blender |
| Akash launcher (7) | [Akash Air defence](https://sketchfab.com/3d-models/9203b581632f49db9ebceee61ad4d51c) | UttamChejara | 1.94M | CC BY | the real Indian system; decimate in Blender |
| MRSAM / Barak-8 (13) | [Barak 8 air defence system](https://sketchfab.com/3d-models/663ee44ba3a54bb5ac5eb68e3a847f66) | ANIMATIONRO | 13k | CC BY | author: "air defence system of india … free" |
| MiG-29 at Adampur (2, 17) | [Mig 29 (9-13)](https://sketchfab.com/3d-models/2c8a8f454fa04a8b914aa9a227f67bbe) | Rifeor | 899k | CC BY | high quality, ArtStation author; repaint IAF grey |
| Fixed-wing kamikaze drone, YIHA stand-in (10, 13) | [RAM UAV](https://sketchfab.com/3d-models/d2ac624b602c42b7a5d3805e8a3bfb54) | SpinoCactus | 10k | CC BY | small pusher-prop loitering munition, the same class as YIHA-III |
| Rotor drone, Songar stand-in (4, 10) | [Realistic FPV Kamikaze Drone](https://sketchfab.com/3d-models/cd3a5d5aef7041d7a324fe1939cd5e54) | loundzzz | 25k | CC BY | quadcopter; we hang a payload under it |
| Radar (5) | [ZIL157 P-15 Flat Face radar](https://sketchfab.com/3d-models/372a9b60ec134ed29b881ac6de57e7aa) | JLabus | 550k | CC BY | "Blender + Substance": a rotating truck radar (India used P-15/P-18 class) |

## Rejected (provenance or licence)

- Chenzoss S-400 / Akash / Barak / S-300 (exactly 120k faces, no description: looks AI-generated).
- 42manako radars ("Not my model", "generated with Tripo AI"); ammar_ssr Bofors ("not mine").
- noe-3d Bofors L/70 photogrammetry (CC BY-NC: no monetised use). bohmerang MiG-29 (CC BY-NC).

## After download (2026-12-01)

All eight downloaded and sorted into `incoming/sindoor_shield/sketchfab/<name>/` (zip + license.txt kept).
- **S-400: textured** by `blender/s400_texture.py` -> `incoming/sindoor_shield/blender/s400.glb`: real size (14.6 m),
  cab to +X, the canister erector on its own hinge node `erector` (rotate about Y, negative raises), materials paint /
  rubber / glass / metal with the weathering (deep olive, AO grime, low dust, edge wear, streaks) baked into the
  vertex colours (COLOR_0; a UV atlas of 400k faces made microscopic islands). In Godot add a fine triplanar paint
  grain on `paint`.
- **Barak-8: rejected** (a crude box of tubes on a stand); the MRSAM launcher is built in Blender (`mrsam.py`).
- **MiG-29:** Soviet red stars and "72" in its textures: repaint as an IAF jet (roundel, grey, serial) before use.
- **RAM UAV:** "RAMUAV" lettering on the wing texture: paint it out.
- Golden Temple (the Harmandir Sahib building only, one texture), Akash (camo truck, three white missiles), FPV
  drone, P-15 radar: usable as they are.
- Tools: `blender/model_inspect.py` (size, materials, preview still), `blender/views.py` (ortho views).

## Ready for Godot (2026-12-01): `incoming/sindoor_shield/blender/`

| File | Made by | Notes |
|---|---|---|
| `s400.glb` | `s400_texture.py` | textured, 14.6 m, node `erector` (hinge, -Y rotation raises) |
| `mrsam.glb` | `mrsam.py` | built: 8x8 truck, 8 canisters 2x4, node `erector`, jacks down |
| `l70.glb` | `l70.py` | built: nodes `traverse` (Y) / `elevate` (barrel), weathered |
| `akash.glb` | `decimate.py` 0.2, x5 | 388k faces, 9.5 m |
| `golden_temple.glb` | `decimate.py` 0.4, x25 | 382k faces, 25 x 14.6 x 13 m (the Harmandir Sahib building) |
| `mig29_iaf/scene.gltf` | `mig_repaint.py` | IAF roundels on wings + intakes, fin star removed, 899k faces (decimate if slow) |
| `ram_uav_clean/scene.gltf` | `drone_repaint.py` | no lettering (wing, body, cover; colour + normal + roughness) |
| sketchfab `fpv_drone`, `p15_radar` | as downloaded | |

The S-400, MRSAM and L-70 share one weathering (s400_texture.py: densify, Cycles AO bake into a blurred "ao" layer,
procedural olive / grime / dust / edge wear / streaks baked into COLOR_0).

## Open

- **L-70 gun (7, 11): BUILT** (user, 2026-12-01: "build the L-70 in blender"): `blender/l70.py` ->
  `incoming/sindoor_shield/blender/l70.glb` (+ `--preview` still). Nodes `traverse` / `elevate` for aiming.
- **Ballistic missile (12-13):** seen as a burning streak at night; build a slim Fatah-like body from primitives.
- Cast: `toon_modi`, `toon_jawan_a..d` exist. New: IAF crew, LPU students (if the clip is verified), Air Marshal Bharti.
