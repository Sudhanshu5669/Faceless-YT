"""The user's first review pass, authored against the existing narrated cut."""


def apply(shots, gags, actors, sfx, *, P, W, at, hostel, night):
    def gate(name):
        return {"shot": name}

    def driven(shot, source, lens, **extra):
        shots[shot].update(camera={"at": source + ".camera", "look_at": source + ".focus", "lens_mm": lens}, **extra)

    def scene(name, script, start, end, origin, params):
        gags.append({"id": name, "script": f"gags/{script}.gd", "t": start, "until": end,
                     "at": P(*origin), "params": params})

    def sky(name, shot, end, mode, origin, **params):
        scene(name, "revision_sky", gate(shot), end, origin, {"mode": mode, **params})

    def ink(time, center=(0.50, 0.41), frames=2, invert=True):
        return {"t": time, "center": list(center), "frames": frames, "invert": invert, "threshold": 0.30}

    def recoil(time, amount):
        return {"t": time, "amount": amount}

    def sound(name, time, gain):
        sfx.append({"sound": name, "at": time, "gain": gain})

    def time_ref(line, word, offset=0.0, occurrence=1):
        return W(line, word, offset, occurrence)

    bright_night = {
        **night, "time": "19:48",
        "ambient": {"color": "#99b6f3", "energy": 1.05, "sky": 0.38},
        "fog": {"begin": 18, "end": 160, "curve": 1.25, "volumetric": 0.008, "color": "#536b9a"},
        "glow": {"enabled": True, "intensity": 0.72, "bloom": 0.05, "threshold": 1.02},
        "exposure": 1.14,
    }
    end = gate("night_one")
    duel_origin = (2060.0, 0.0, 0.0)
    firing, catching = W("l3b", "firing"), W("l3c", "catching")
    flurry = (-0.13, 0.0, 0.108, 0.212, 0.309, 0.403, 0.491, 0.575, 0.654, 0.728, 0.847, 0.975, 1.102, 1.218)
    contacts = [W("l3b", "firing", offset) for offset in flurry] + [catching]
    scene("deflection_duel", "duel", gate("ops_room"), end, duel_origin,
          {"firing": firing, "catching": catching, "contacts": contacts})
    for ident, char, sign in [("duel_left", "toon_ss_opposing_soldier", -1), ("duel_right", "toon_jawan_c", 1)]:
        actors.append({"id": ident, "character": char, "at": P(*at(duel_origin, sign * 0.73, 0, 0)),
                       "facing": P(*at(duel_origin, -sign, 0, 0)), "shown": [[gate("ops_room"), end]],
                       "action": "idle", "cues": [{"t": firing, "expression": "determined"}]})
    driven("ops_room", "deflection_duel", 28, look=bright_night,
           impacts=[ink(W("l3b", "firing", 0.403), (0.50, 0.49), 2, invert=False),
                    ink(catching, (0.50, 0.49), 2)],
           shake=[recoil(firing, 0.23), recoil(W("l3b", "firing", 0.403), 0.39), recoil(catching, 0.7)])
    shots["ops_room"].pop("whip_in", None)
    replaced_sfx = {"l3b", "l3c", "l4b", "l7b", "l9a", "l11a", "l11b", "l13c"}
    sfx[:] = [s for s in sfx if not isinstance(s["at"], dict) or s["at"].get("line") not in replaced_sfx]
    for n, offset in enumerate(flurry):
        if n % 2 == 0:
            sound("whoosh", W("l3b", "firing", offset - 0.034), -18)
        else:
            sound("thud", W("l3b", "firing", offset + 0.006), -22)
    sound("thud", catching, -7)

    sky("first_wave", "night_one_map", gate("radar"), "rush", (2240.0, 84.0, 0.0), count=7, pace=33.0)
    driven("night_one_map", "first_wave", 36, look=bright_night,
           shake=[recoil(W("l4b", "Drones", 0.09), 0.19), recoil(W("l4b", "missiles"), 0.31)])
    sound("whoosh", W("l4b", "Drones", -0.04), -8)
    sound("whoosh", W("l4b", "missiles", -0.03), -9)
    sky("tracked_wave", "akashteer", gate("golden_temple"), "screen", (2420.0, 84.0, 0.0),
        count=7, pace=33.0, mark=W("l5b", "Akashteer"))
    driven("akashteer", "tracked_wave", 44, look=bright_night)
    sound("ding", W("l5b", "Akashteer", 0.025), -14)

    # The static field and hero models already exist. Use two views of that set.
    launch, split, launch_payoff = W("l7a", "Akash"), W("l7b", "L-70"), W("l7c", "down")
    for gag in gags:
        if gag["id"] == "set_amritsar_fire":
            gag["params"]["paths"] = []
            gag["params"]["stage_fire"] = split
        if gag["id"] == "burst_amritsar_fire":
            gag["params"].update(size=2.95, cinematic=True)
    scene("launch_close", "launch_panel", gate("amritsar_fire"), gate("lpu_watch"), (720.0, 0.0, 0.0),
          {"launch": launch, "split": split, "payoff": launch_payoff})
    driven("amritsar_fire", "launch_close", 27, look=bright_night,
           shake=[recoil(launch, 0.86), recoil(W("l7b", "guns"), 0.36), recoil(W("l7c", "down", 0.026), 0.7)])

    watch, race = W("l8", "watch"), W("l8", "race")
    scene("eye_macro", "eye_insert", watch, gate("lpu_flash"), (2600.0, 12.0, 0.0), {"cut": watch, "race": race})
    scene("watch_coverage", "coverage", gate("lpu_watch"), gate("lpu_flash"), hostel, {"edit": [
        {"at": gate("lpu_watch"), "from": [[10.6, 13.0, 20.7], [-1, 7.3, -3.7]],
         "to": [[4.5, 9.5, 10.6], [-0.8, 10.7, -3.7]]},
        {"at": watch, "anchor": "eye_macro"},
    ]})
    driven("lpu_watch", "watch_coverage", 29)
    # Retain the hostel lighting and cheering cast. The big blasts are on the sky stage.
    gags[:] = [g for g in gags if not g["id"].startswith("hostel_burst_")]
    flash_words = [time_ref("l9a", "Flash", occurrence=i) for i in (1, 2, 3)]
    blast_hits = [time_ref("l9a", "Flash", offset, i) for i, offset in enumerate((0.036, 0.036, 0.026), 1)]
    cheers = W("l9c", "students")
    sky("hostel_sky", "lpu_flash", cheers, "lpu", (2785.0, 76.0, 0.0), count=3, hits=blast_hits,
        wide=W("l9b", "one"), blast_scale=3.6)
    scene("hostel_flash_coverage", "coverage", gate("lpu_flash"), gate("night_two"), hostel, {"edit": [
        {"at": gate("lpu_flash"), "anchor": "hostel_sky"},
        {"at": cheers, "from": [[3.0, 7.8, 6.9], [-0.6, 7.62, -3.64]],
         "to": [[2.0, 7.3, 5.8], [-0.45, 7.42, -3.64]]},
    ]})
    driven("lpu_flash", "hostel_flash_coverage", 30, look=bright_night,
           impacts=[ink(flash_words[0], (0.45, 0.54), invert=False),
                    ink(flash_words[1], (0.59, 0.48), invert=False), ink(flash_words[2], (0.72, 0.44), 3)],
           shake=[recoil(t, strength) for t, strength in zip(blast_hits, (0.53, 0.67, 0.86))])
    for i in range(1, 4):
        sound("thud", W("l9a", "Flash", 0.058, i), -6 + i)
        sound("glass_bang", W("l9a", "Flash", 0.066, i), -12 + i)
    sound("rip", W("l9b", "one", 0.10), -16)

    spit = W("l11a", "spit")
    jam_hits = [W("l11a", "spit", 0.034), W("l11a", "five", 0.053),
                W("l11a", "shells", 0.082), W("l11a", "second", 0.019)]
    sky("jam_sky", "guns_jam", gate("night_three"), "jam", (2960.0, 84.0, 0.0), count=8, pace=24.0,
        hits=jam_hits, drop=W("l11b", "jammed"), wide=W("l11a", "five"), blast_scale=2.75)
    driven("guns_jam", "jam_sky", 30, look=bright_night, impacts=[ink(spit, (0.50, 0.49))],
           shake=[recoil(t, 0.59 if i == 0 else 0.35) for i, t in enumerate(jam_hits)])
    sound("whoosh", W("l11a", "spit", -0.16), -11)
    for hit in jam_hits:
        sound("thud", hit, -10)
    sound("rip", W("l11b", "jammed"), -14)

    missile_origin = (3140.0, 94.0, 0.0)
    sky("night_three_flight", "night_three", gate("sirsa"), "missile", missile_origin, count=1, pace=43.0)
    driven("night_three", "night_three_flight", 32, look=bright_night, shake=[recoil(W("l12b", "missile"), 0.18)])
    four = W("l13b", "four")
    shot_down = W("l13c", "shot")
    sirsa_hit = W("l13c", "shot", 0.028)
    scene("sirsa_flight", "revision_sky", four, gate("claim_tv"), missile_origin,
          {"mode": "sirsa", "count": 1, "pace": 43.0, "hits": [sirsa_hit], "blast_scale": 4.1})
    scene("sirsa_edit", "coverage", gate("sirsa"), gate("claim_tv"), (1440.0, 0.0, 0.0), {"edit": [
        {"at": gate("sirsa"), "from": [[-8.2, 2.5, 13.6], [-0.7, 3.2, -4.1]],
         "to": [[-2.6, 2.65, 11.2], [0.0, 3.1, -5.1]]},
        {"at": four, "anchor": "sirsa_flight"},
    ]})
    driven("sirsa", "sirsa_edit", 32, impacts=[ink(shot_down, (0.50, 0.51), 3)],
           slowmo={"from": shot_down, "to": W("l13c", "shot", 0.14), "rate": 0.23},
           shake=[recoil(sirsa_hit, 0.88)])
    sound("whoosh", W("l13b", "four", -0.068), -10)
    sound("glass_bang", W("l13c", "shot", 0.068), -7)
    sound("thud", W("l13c", "shot", 0.084), -4)
