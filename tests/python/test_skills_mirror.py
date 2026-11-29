"""The agent skills are identical for Claude Code (.claude/skills) and Codex / Antigravity (.agents/skills)."""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "pipeline"))

import sync_skills  # noqa: E402


class SkillsMirror(unittest.TestCase):
    def test_both_copies_match(self):
        diff = sync_skills.differences()
        self.assertEqual(diff, [], "skills differ between .claude/skills and .agents/skills: "
                         + ", ".join(map(str, diff)) + " (run python pipeline/sync_skills.py)")

    def test_every_skill_has_frontmatter(self):
        for side in sync_skills.SIDES:
            for skill in side.glob("*/SKILL.md"):
                head = skill.read_text(encoding="utf-8").splitlines()[:4]
                self.assertEqual(head[0], "---", skill)
                self.assertTrue(any(l.startswith("name: ") for l in head), skill)
                self.assertTrue(any(l.startswith("description: ") for l in head), skill)


if __name__ == "__main__":
    unittest.main()
