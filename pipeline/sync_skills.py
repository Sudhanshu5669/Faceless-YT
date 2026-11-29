"""Keep the project's agent skills identical for every coding agent.

    python pipeline/sync_skills.py           # copy the newer side of every file to the other side
    python pipeline/sync_skills.py --check   # list differences, exit 1 if any (run by the tests)

Claude Code reads skills from `.claude/skills/<name>/SKILL.md`; Codex and Google Antigravity read the open Agent Skills
location `.agents/skills/<name>/SKILL.md`. Git symlinks are off on this Windows checkout, so each skill is kept as two
identical copies. Edit either copy, then run this script: for each file the more recently modified side wins. A file
that exists on only one side is copied across (delete a file on both sides to remove it).
"""
import filecmp
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SIDES = (ROOT / ".claude" / "skills", ROOT / ".agents" / "skills")


def _files(base: Path) -> set:
    if not base.exists():
        return set()
    return {p.relative_to(base) for p in base.rglob("*") if p.is_file() and "__pycache__" not in p.parts}


def differences() -> list:
    """Relative paths that are missing on one side or differ in content."""
    a, b = SIDES
    out = []
    for rel in sorted(_files(a) | _files(b), key=str):
        pa, pb = a / rel, b / rel
        if not pa.exists() or not pb.exists() or not filecmp.cmp(pa, pb, shallow=False):
            out.append(rel)
    return out


def sync() -> int:
    a, b = SIDES
    n = 0
    for rel in differences():
        pa, pb = a / rel, b / rel
        if not pb.exists() or (pa.exists() and pa.stat().st_mtime >= pb.stat().st_mtime):
            src, dst = pa, pb
        else:
            src, dst = pb, pa
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        print(f"{src.relative_to(ROOT)} -> {dst.relative_to(ROOT)}")
        n += 1
    print(f"skills in sync ({n} file(s) copied)")
    return 0


def main(argv: list) -> int:
    if "--check" in argv:
        diff = differences()
        for rel in diff:
            print(f"differs: {rel}")
        if diff:
            print("run: python pipeline/sync_skills.py")
            return 1
        print("skills in sync")
        return 0
    return sync()


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
