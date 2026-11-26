"""The episode's skies and grades."""

DAWN = {
    "base": "day", "time": "06:25",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.0, "wind": 0.3},
    "sun": {"elevation": 13, "azimuth": 62, "color": "#ffb878", "energy": 2.7, "softness": 0.7, "visible": False,
            "size": 1.6, "glow": 1.6, "shadows": True},
    "sky": {"top": "#4a5e8c", "horizon": "#f4a878", "clouds": 0.15},
    "ambient": {"color": "#9a8490", "energy": 0.42, "sky": 0.5},
    "fog": {"begin": 40, "end": 520, "curve": 1.4, "volumetric": 0.006, "color": "#e8b49a", "anisotropy": 0.6, "length": 90},
    "glow": {"enabled": True, "intensity": 0.7, "bloom": 0.05, "threshold": 1.1},
    "ssao": True,
    "grade": {"contrast": 1.14, "saturation": 1.08, "vignette": 0.42, "grain": 0.035},
}

NIGHT = {
    "base": "night_fog", "time": "23:05",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.1, "wind": 0.3},
    "sun": {"elevation": -20, "azimuth": 0, "color": "#000000", "energy": 0.0, "visible": False, "shadows": False},
    "moon": {"elevation": 34, "azimuth": 130, "color": "#9ab4ff", "energy": 0.75, "visible": True, "shadows": True},
    "sky": {"top": "#070b1c", "horizon": "#1c2a4a", "clouds": 0.15, "stars": 0.85},
    "ambient": {"color": "#35466e", "energy": 0.42, "sky": 0.25},
    "fog": {"begin": 60, "end": 600, "curve": 1.5, "volumetric": 0.012, "color": "#34466e", "anisotropy": 0.65, "length": 60},
    "glow": {"enabled": True, "intensity": 0.85, "bloom": 0.07, "threshold": 1.0},
    "ssao": True,
    "grade": {"contrast": 1.16, "saturation": 1.02, "vignette": 0.5, "grain": 0.045},
}


def indoor(ambient="#4a4650", energy=0.24, haze=0.018, haze_col="#c8c0b8", contrast=1.18, sat=1.02):
    """A dark interior lit only by the gag's own lamps."""
    return {
        "base": "night_fog", "time": "22:00",
        "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.0, "wind": 0.0},
        "sun": {"elevation": -20, "azimuth": 0, "color": "#000000", "energy": 0.0, "visible": False, "shadows": False},
        "moon": {"elevation": -20, "visible": False, "energy": 0.0},
        "sky": {"top": "#05070c", "horizon": "#0a0c14", "clouds": 0.0, "stars": 0.0},
        "ambient": {"color": ambient, "energy": energy, "sky": 0.0},
        "fog": {"begin": 300, "end": 900, "curve": 1.6, "volumetric": haze, "color": haze_col, "anisotropy": 0.6, "length": 26},
        "glow": {"enabled": True, "intensity": 0.8, "bloom": 0.06, "threshold": 1.05},
        "ssao": True,
        "grade": {"contrast": contrast, "saturation": sat, "vignette": 0.48, "grain": 0.04},
    }
