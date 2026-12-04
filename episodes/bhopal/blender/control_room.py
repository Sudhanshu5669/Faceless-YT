"""The MIC control room interior (inside plant.control_building), 1984.

A long grey-green panel board along the west wall: a painted mimic strip on top, rows of round gauges, chart
recorders, small indicator lamps, a sloping console with switches; and the episode's running device, the safety panel:
four annunciator tiles stacked vertically (9:16) under a plate "MIC STORAGE - SAFETY SYSTEMS":
REFRIGERATION / VENT GAS SCRUBBER / FLARE TOWER / WATER CURTAIN. Tile materials are returned so a shot can key them
on and off (lib.key_emission). Oil-painted green dado, cream walls, a concrete floor, tube lights, a ceiling fan,
the operators' desk (log book, a glass of tea, a black telephone). The north window band looks out toward the
scrubber stack and the flare tower.
"""
import math

from lib import (beam, box, cyl, light, mat, ph_model, instance, text, rng)

SAFETY = ["REFRIGERATION", "VENT GAS SCRUBBER", "FLARE TOWER", "WATER CURTAIN"]


def build(cr: dict, col) -> dict:
    x0, x1, y0, y1, h = cr["x0"], cr["x1"], cr["y0"], cr["y1"], cr["h"]
    t = 0.25
    ix0, ix1, iy0, iy1 = x0 + t / 2, x1 - t / 2, y0 + t / 2, y1 - t / 2
    M = {
        "floor": mat("cr_floor", (0.62, 0.6, 0.56), 0.55, tex="concrete_floor_worn_001", scale=1.5, grime=0.3),
        "dado": mat("cr_dado", (0.42, 0.6, 0.52), 0.35, tex="painted_plaster_wall", scale=1.5, tint_mix=1.0, grime=0.25),
        "wall": mat("cr_wall", (0.96, 0.93, 0.84), 0.8, tex="painted_plaster_wall", scale=2.0, grime=0.3),
        "ceiling": mat("cr_ceiling", (0.95, 0.95, 0.92), 0.9),
        "panel": mat("cr_panel", (0.56, 0.66, 0.62), 0.38, metal=0.15, grime=0.18),
        "bezel": mat("cr_bezel", (0.08, 0.08, 0.08), 0.4, metal=0.5),
        "face": mat("cr_gauge_face", (0.93, 0.92, 0.86), 0.35),
        "needle": mat("cr_needle", (0.7, 0.05, 0.03), 0.4),
        "paper": mat("cr_paper", (0.95, 0.93, 0.85), 0.7),
        "ink": mat("cr_ink", (0.0, 0.0, 0.0), 1.0),
        "plate": mat("cr_plate", (0.86, 0.86, 0.82), 0.4, metal=0.6),
        "mimic": mat("cr_mimic", (0.92, 0.9, 0.82), 0.6),
        "mimic_line": mat("cr_mimic_line", (0.1, 0.3, 0.55), 0.5),
        "switch": mat("cr_switch", (0.12, 0.12, 0.12), 0.5),
        "amber": mat("cr_amber", (0.9, 0.55, 0.15), 0.3, emission=(1.0, 0.55, 0.1), emit=0.0),
        "red": mat("cr_red", (0.7, 0.08, 0.05), 0.3, emission=(1.0, 0.1, 0.05), emit=0.0),
        "desk": mat("cr_desk", (0.45, 0.47, 0.43), 0.5, metal=0.4, grime=0.2),
        "glass": mat("cr_glass", (0.85, 0.9, 0.9), 0.05, alpha=0.3),
        "tea": mat("cr_tea", (0.55, 0.32, 0.12), 0.2),
        "phone": mat("cr_phone", (0.03, 0.03, 0.03), 0.25),
        "logbook": mat("cr_logbook", (0.55, 0.12, 0.1), 0.7),
    }
    # room shell (interior finishes)
    box("cr_in_floor", (ix1 - ix0, iy1 - iy0, 0.02), ((ix0 + ix1) / 2, (iy0 + iy1) / 2, 0), M["floor"], col)
    box("cr_in_ceiling", (ix1 - ix0, iy1 - iy0, 0.05), ((ix0 + ix1) / 2, (iy0 + iy1) / 2, h - 0.05), M["ceiling"], col)
    box("cr_in_dado1", (ix1 - ix0, 0.02, 1.2), ((ix0 + ix1) / 2, iy0 + 0.01, 0), M["dado"], col)
    box("cr_in_wall1", (ix1 - ix0, 0.02, h - 1.2), ((ix0 + ix1) / 2, iy0 + 0.01, 1.2), M["wall"], col)
    box("cr_in_wall0", (0.02, iy1 - iy0, 0.3), (ix0 + 0.01, (iy0 + iy1) / 2, 2.45), M["wall"], col)   # above the board
    box("cr_in_wall0t", (0.02, iy1 - iy0, h - 3.85), (ix0 + 0.01, (iy0 + iy1) / 2, 3.85), M["wall"], col)

    # --- the panel board along the west wall ---
    face_x = ix0 + 0.62
    pa, pb = iy0 + 0.6, iy1 - 0.9          # along Y
    box("cr_board", (0.6, pb - pa, 2.45), (ix0 + 0.31, (pa + pb) / 2, 0), M["panel"], col)
    # sloping console in front of it
    con = box("cr_console", (0.55, pb - pa, 0.08), (face_x + 0.22, (pa + pb) / 2, 0.88), M["panel"], col)
    con.rotation_euler.y = math.radians(-18)
    box("cr_console_base", (0.5, pb - pa, 0.86), (face_x + 0.2, (pa + pb) / 2, 0), M["panel"], col)
    rot_face = (math.pi / 2, 0, math.pi / 2)   # text/discs facing +X
    # mimic strip
    box("cr_mimic", (0.01, pb - pa - 0.2, 0.32), (face_x + 0.005, (pa + pb) / 2, 2.05), M["mimic"], col)
    text("cr_mimic_title", "M I C   U N I T", (face_x + 0.02, (pa + pb) / 2, 2.31), 0.07, M["mimic_line"], col, rot=rot_face)
    r = rng(1984, "mimic")
    y = pa + 0.3
    while y < pb - 0.4:
        beam(f"cr_mim_{y:.2f}", (face_x + 0.012, y, 2.15), (face_x + 0.012, y + r.uniform(0.3, 0.8), 2.15), 0.012,
             M["mimic_line"], col)
        cyl(f"cr_mim_v{y:.2f}", 0.035, 0.01, (face_x + 0.006, y, 2.13), M["mimic_line"], col, seg=12, rot=(0, math.pi / 2, 0))
        y += r.uniform(0.5, 0.9)
    # safety annunciator column
    sy = (pa + pb) / 2 - 0.4             # centre (Y) of the safety section, under a clerestory window
    box("cr_safety_frame", (0.04, 0.62, 1.18), (face_x + 0.02, sy, 0.98), M["bezel"], col)
    box("cr_safety_plate", (0.012, 0.6, 0.16), (face_x + 0.045, sy, 2.18 - 0.2), M["plate"], col)
    text("cr_safety_t1", "MIC STORAGE", (face_x + 0.053, sy, 2.08), 0.045, M["ink"], col, rot=rot_face)
    text("cr_safety_t2", "SAFETY SYSTEMS", (face_x + 0.053, sy, 2.02), 0.04, M["ink"], col, rot=rot_face)
    tiles = []
    for k, label in enumerate(SAFETY):
        z = 1.82 - k * 0.24
        tm = mat(f"cr_tile{k}", (0.78, 0.8, 0.76), 0.25, emission=(0.25, 1.0, 0.35), emit=0.0)
        box(f"cr_tile{k}", (0.03, 0.5, 0.19), (face_x + 0.05, sy, z - 0.095), tm, col)
        lines = label.split(" ") if len(label) > 13 else [label]
        if len(lines) == 1:
            text(f"cr_tile{k}_t", label, (face_x + 0.068, sy, z), 0.05, M["ink"], col, rot=rot_face)
        else:
            text(f"cr_tile{k}_t", " ".join(lines[:-1]), (face_x + 0.068, sy, z + 0.03), 0.042, M["ink"], col, rot=rot_face)
            text(f"cr_tile{k}_t2", lines[-1], (face_x + 0.068, sy, z - 0.03), 0.042, M["ink"], col, rot=rot_face)
        glow = light(f"cr_tile{k}_glow", "AREA", (face_x + 0.16, sy, z), 0.0, (0.35, 1.0, 0.45), size=(0.45, 0.17),
                     col=col, target=(face_x + 1, sy, z), shadow=False)
        glow.rotation_euler = (0, math.pi / 2, 0)
        tiles.append({"mat": tm, "glow": glow, "z": z})
    # gauges: three rows either side of the safety section
    gm = 0
    for row, z in enumerate((1.53, 1.29)):
        y = pa + 0.25
        while y < pb - 0.2:
            if abs(y - sy) > 0.45:
                cyl(f"cr_g{gm}_b", 0.1, 0.05, (face_x, y, z), M["bezel"], col, seg=24, rot=(0, math.pi / 2, 0))
                cyl(f"cr_g{gm}_f", 0.085, 0.01, (face_x + 0.05, y, z), M["face"], col, seg=24, rot=(0, math.pi / 2, 0))
                a = r.uniform(-1.0, 1.0)
                beam(f"cr_g{gm}_n", (face_x + 0.062, y, z), (face_x + 0.062, y + 0.07 * math.sin(a), z + 0.07 * math.cos(a)),
                     0.006, M["needle"], col)
                gm += 1
            y += 0.3
    # chart recorders and indicator lamps under the mimic, switches on the console
    for k in range(6):
        y = pa + 0.4 + k * 0.95
        if abs(y - sy) < 0.5:
            continue
        box(f"cr_rec{k}", (0.06, 0.3, 0.28), (face_x + 0.03, y, 1.83 - 0.14 + 0.0), M["bezel"], col)
        box(f"cr_rec{k}_p", (0.005, 0.24, 0.2), (face_x + 0.062, y, 1.73), M["paper"], col)
    for k in range(18):
        y = pa + 0.25 + k * 0.36
        if abs(y - sy) < 0.45:
            continue
        cyl(f"cr_ind{k}", 0.022, 0.03, (face_x, y, 0.98), M["amber" if k % 3 else "red"], col, seg=12,
            rot=(0, math.pi / 2, 0))
    for k in range(22):
        y = pa + 0.2 + k * 0.3
        cyl(f"cr_sw{k}", 0.025, 0.05, (face_x + 0.32, y, 0.98 - 0.08 * 0), M["switch"], col, seg=10)
    # desk, chair, log book, tea, telephone
    dx, dy = ix0 + 3.0, iy0 + 2.0
    box("cr_desk_top", (1.6, 0.8, 0.04), (dx, dy, 0.76), M["desk"], col)
    for sx in (-0.75, 0.75):
        box(f"cr_desk_side{sx}", (0.04, 0.76, 0.76), (dx + sx, dy, 0), M["desk"], col)
    lb = box("cr_logbook", (0.32, 0.45, 0.03), (dx - 0.2, dy, 0.8), M["logbook"], col)
    lb.rotation_euler.z = 0.15
    box("cr_logbook_page", (0.3, 0.43, 0.005), (dx - 0.2, dy, 0.83), M["paper"], col).rotation_euler.z = 0.15
    cyl("cr_tea_glass", 0.03, 0.1, (dx + 0.35, dy - 0.15, 0.8), M["glass"], col, seg=16, r2=0.034)
    cyl("cr_tea", 0.027, 0.075, (dx + 0.35, dy - 0.15, 0.805), M["tea"], col, seg=16, r2=0.031)
    box("cr_phone", (0.22, 0.24, 0.1), (dx + 0.5, dy + 0.2, 0.8), M["phone"], col)
    cyl("cr_phone_dial", 0.07, 0.01, (dx + 0.5, dy + 0.18, 0.9), M["phone"], col, seg=20)
    try:
        chair = ph_model("SchoolChair_01")
        instance(chair, "cr_chair", (dx, dy - 0.75, 0), rot=(0, 0, math.pi), col=col)
    except FileNotFoundError:
        pass
    # tube lights (fixtures + area lights) and a ceiling fan
    tubes = []
    for k, (lx, ly) in enumerate([(ix0 + 3, iy0 + 2.5), (ix0 + 3, iy1 - 2.5), (ix0 + 8, iy0 + 2.5), (ix0 + 8, iy1 - 2.5)]):
        box(f"cr_tube_fix{k}", (1.25, 0.12, 0.06), (lx, ly, h - 0.12), M["desk"], col)
        tm = mat(f"cr_tube{k}", (1, 1, 1), 0.3, emission=(0.86, 0.95, 1.0), emit=0.0)
        cyl(f"cr_tube{k}", 0.019, 1.2, (lx - 0.6, ly, h - 0.14), tm, col, seg=10, rot=(0, math.pi / 2, 0))
        al = light(f"cr_tube{k}_light", "AREA", (lx, ly, h - 0.17), 0.0, (0.88, 0.95, 1.0), size=(1.2, 0.1),
                   col=col, shadow=True)
        tubes.append({"mat": tm, "light": al})
    fan = None
    try:
        f = ph_model("ceiling_fan")
        fan = instance(f, "cr_fan", (ix0 + 5.5, (iy0 + iy1) / 2, h - 0.05), col=col)
    except FileNotFoundError:
        pass
    return {"face_x": face_x, "safety_y": sy, "tiles": tiles, "tubes": tubes, "fan": fan, "desk": (dx, dy, 0.8),
            "ix0": ix0, "ix1": ix1, "iy0": iy0, "iy1": iy1}
