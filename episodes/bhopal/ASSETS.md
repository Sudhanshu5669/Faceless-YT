# bhopal: assets

Requested in `beats.md`; the user answered "yes for all" on 2026-12-04. Everything below was downloaded that day.

| Asset | Where | Licence / credit | Notes |
|---|---|---|---|
| PBR Industrial Asset Pack (rubberduck, OpenGameArt) | pack `oga_industrial` (`incoming/oga_industrial_rubberduck.zip`; raw download and .blend in `incoming/bhopal/oga_industrial/`) | CC0, no credit | 59 pieces exported from the .blend in Blender 5.1 as glTF with shared textures: pipes 01-11, tanks (`big_tank`, `tank`, `tank_2`, `tank_capsule`, `tank_sphere` + holder, `tank_control_panel`), `smokestack` (31 m), `tower` (40 m), `tower_2`, `control_terminal`, `station`, concrete paths and railings, ladders, vents, garages, a container. Dressing only; the hero pieces are built from photos. |
| Lambretta (Antonio_Adams / AAdams3112, Sketchfab) | pack `sketchfab_lambretta` (`incoming/sketchfab_lambretta_aadams3112.zip`) | **CC BY 4.0: credit line required in the description** (in `pipeline/asset_packs.json`) | Converted: 1.06 m tall (a Lambretta Li), wheels on the ground, **front toward -X**. Weathered blue-grey paint, white-wall tyres, a "200" side badge (Jet 200): keep the badge away from close-ups or cover it, since the Indian scooters were Li 150s. A second one, recoloured, for his brother. |
| Union Carbide logo | `library/logos/bhopal/union_carbide.svg` | Wikimedia Commons, marked public domain (`library/logos/SOURCES.md`) | The white-on-blue hexagon wordmark. Check plant photos for how the 1984 gate sign was lettered before using it. |
| Siren | `incoming/bhopal/freesound/382611_1999691.mp3` | CC0 (Freesound, nooly) | Picked: steady wail with a natural wind-down. Sources and the unused candidates: `incoming/bhopal/freesound/SOURCES.md`. |
| Two-stroke scooter | `incoming/bhopal/freesound/158891_2559395.mp3`, `448130_2573247.mp3` | CC0 (Freesound, druki / derjuli) | Kick-start, idle, ride away. |
| Factory-gate crowd (Calcutta) | `incoming/bhopal/freesound/417625_8177280.mp3` | CC0 (Freesound, Martin.Sadoux) | Candidate bed for the basti. |

The Freesound files are the public HQ previews (MP3); the WAV originals need a Freesound login (the user's to do, if
ever needed). Other sounds come from the Sonniss GDC 2026 bundle already on disk (`incoming/sonniss_gdc2026/`).
- **Avoid:** `oga_industrial/container` (French lettering "DÉMÉNAGEMENTS"); the cylinder textures on `tank_capsule`, `tank_sphere`, `vent_*` streak (background only). `oga_industrial/tank` (horizontal, on saddles) is the closest shape to E610.
