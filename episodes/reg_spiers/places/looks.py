"""Skies, atmospheric looks, and grades for Reg Spiers (1964)."""

LONDON_RAIN = {
    "base": "storm_night", "time": "22:30",
    "weather": {"fog": 0.25, "rain": 0.0, "clouds": 0.45, "wind": 0.35},
    "sun": {"elevation": -20, "azimuth": 0, "color": "#000000", "energy": 0.0, "visible": False, "shadows": False},
    "moon": {"elevation": 28, "azimuth": 140, "color": "#7c98d8", "energy": 0.55, "visible": True, "shadows": True},
    "sky": {"top": "#090f1e", "horizon": "#1c283e", "clouds": 0.5, "stars": 0.15},
    "ambient": {"color": "#2c3648", "energy": 0.34, "sky": 0.22},
    "fog": {"begin": 18, "end": 280, "curve": 1.35, "volumetric": 0.018, "color": "#28344a", "anisotropy": 0.65, "length": 55},
    "glow": {"enabled": True, "intensity": 0.9, "bloom": 0.08, "threshold": 0.95},
    "ssao": True,
    "grade": {"contrast": 1.18, "saturation": 1.04, "vignette": 0.5, "grain": 0.045},
}

BOMBAY_NOON = {
    "base": "day", "time": "13:15",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.06, "wind": 0.35},
    "sun": {"elevation": 36, "azimuth": 190, "color": "#fff4d8", "energy": 3.4, "softness": 0.25, "visible": True,
            "size": 4.2, "glow": 2.6, "shadows": True},
    "sky": {"top": "#3566a8", "horizon": "#f2dab0", "clouds": 0.12},
    "ambient": {"color": "#a88d68", "energy": 0.52, "sky": 0.45},
    "fog": {"begin": 45, "end": 520, "curve": 1.4, "volumetric": 0.008, "color": "#f4dcac", "anisotropy": 0.72, "length": 110},
    "glow": {"enabled": True, "intensity": 0.95, "bloom": 0.09, "threshold": 1.0},
    "ssao": True,
    "grade": {"contrast": 1.22, "saturation": 1.14, "vignette": 0.44, "grain": 0.04},
}


def indoor(ambient="#3e3028", energy=0.22, haze=0.025, haze_col="#d8b488", contrast=1.2, sat=1.08):
    """Enclosed interior lit only by practical lights and sun slits."""
    return {
        "base": "night_fog", "time": "22:00",
        "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.0, "wind": 0.0},
        "sun": {"elevation": -20, "azimuth": 0, "color": "#000000", "energy": 0.0, "visible": False, "shadows": False},
        "moon": {"elevation": -20, "visible": False, "energy": 0.0},
        "sky": {"top": "#040508", "horizon": "#090b10", "clouds": 0.0, "stars": 0.0},
        "ambient": {"color": ambient, "energy": energy, "sky": 0.0},
        "fog": {"begin": 260, "end": 800, "curve": 1.5, "volumetric": haze, "color": haze_col, "anisotropy": 0.65, "length": 22},
        "glow": {"enabled": True, "intensity": 0.9, "bloom": 0.08, "threshold": 0.95},
        "ssao": True,
        "grade": {"contrast": 1.2, "saturation": sat, "vignette": 0.52, "grain": 0.045},
    }
