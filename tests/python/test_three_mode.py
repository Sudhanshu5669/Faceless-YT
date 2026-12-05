"""three.js mode: episode shot specs, validation, and determinism rules for scenes (docs/THREE_SPEC.md)."""
import re
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "pipeline"))
import three_mode  # noqa: E402

SCENES = sorted((ROOT / "library" / "three" / "scenes").glob("*.js"))
RUNTIME = ROOT / "pipeline" / "three" / "runtime" / "tf.js"


class ShotSpecs(unittest.TestCase):
    def test_only_three_shots_are_listed(self):
        ep = {"shots": [{"name": "a"}, {"name": "b", "three": {"scene": "library/three/scenes/level_crossing.js"}}]}
        self.assertEqual(list(three_mode.shot_specs(ep)), ["b"])

    def test_valid_library_scene(self):
        spec = {"scene": "library/three/scenes/level_crossing.js", "t0": 1, "params": {}, "look": "filmic", "seed": 2}
        self.assertEqual(three_mode.validate_shot(spec, ROOT / "episodes" / "x"), [])

    def test_episode_relative_scene(self):
        p = three_mode.scene_path({"scene": "three/hook.js"}, ROOT / "episodes" / "demo")
        self.assertEqual(p, ROOT / "episodes" / "demo" / "three" / "hook.js")

    def test_errors_are_loud(self):
        errs = three_mode.validate_shot({"scene": "three/missing.js", "speed": 2}, ROOT / "episodes" / "x")
        self.assertTrue(any("unknown key 'speed'" in e for e in errs))
        self.assertTrue(any("no scene file" in e for e in errs))
        self.assertTrue(three_mode.validate_shot("level_crossing.js", ROOT))

    def test_demo_episode_uses_a_real_scene(self):
        import json
        ep = json.loads((ROOT / "episodes" / "three_demo" / "episode.json").read_text(encoding="utf-8"))
        for name, spec in three_mode.shot_specs(ep).items():
            self.assertEqual(three_mode.validate_shot(spec, ROOT / "episodes" / "three_demo"), [], name)


class Determinism(unittest.TestCase):
    """Same scene + seed -> same frames: no global randomness or clock in scenes or the runtime."""

    def test_no_wall_clock_or_global_random(self):
        bad = re.compile(r"Math\.random|Date\.now|new Date|performance\.now|requestAnimationFrame")
        for f in SCENES + [RUNTIME]:
            text = f.read_text(encoding="utf-8")
            code = "\n".join(line.split("//", 1)[0] for line in text.splitlines())
            self.assertIsNone(bad.search(code), f"{f.name}: use tf.rng(stream) and the frame time t")

    def test_scenes_export_the_contract(self):
        for f in SCENES:
            text = f.read_text(encoding="utf-8")
            self.assertIn("export async function setup", text, f.name)
            self.assertRegex(text, r"export const meta = \{", f.name)

    def test_forma_models_have_their_glb(self):
        for src in (ROOT / "library" / "forma").glob("*.forma"):
            self.assertTrue(src.with_suffix(".glb").exists(), f"run: python pipeline/tf.py forma {src.stem}")


@unittest.skipUnless(shutil.which("node"), "node not installed")
class Syntax(unittest.TestCase):
    def test_js_parses(self):
        for f in SCENES + [RUNTIME, ROOT / "pipeline" / "three" / "render.mjs"]:
            # scenes are ES modules: check them as .mjs via stdin
            r = subprocess.run(["node", "--check", "--input-type=module"], input=f.read_text(encoding="utf-8"),
                               capture_output=True, text=True, encoding="utf-8")
            self.assertEqual(r.returncode, 0, f"{f.name}: {r.stderr}")


if __name__ == "__main__":
    unittest.main()
