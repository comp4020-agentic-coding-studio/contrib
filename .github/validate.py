#!/usr/bin/env python3
"""Validate the contrib marketplace: manifests parse, skills are well-formed.

Runs in CI on every PR, and locally via `python3 .github/validate.py`.
Checks structure only. Whether a skill is any good is a human's call.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "comp4020-contrib" / "skills"
NAME_RE = re.compile(r"^[a-z][a-z0-9-]*$")
H1_RE = re.compile(r"^#[ \t]+(.+?)[ \t]*$", re.MULTILINE)

errors: list[str] = []


def error(where: Path | str, msg: str) -> None:
    rel = where.relative_to(ROOT) if isinstance(where, Path) else where
    errors.append(f"{rel}: {msg}")


def check_manifests() -> None:
    """Both JSON manifests parse, and the marketplace points at a real plugin."""
    market_path = ROOT / ".claude-plugin" / "marketplace.json"
    plugin_path = ROOT / "comp4020-contrib" / ".claude-plugin" / "plugin.json"

    for path in (market_path, plugin_path):
        try:
            json.loads(path.read_text())
        except FileNotFoundError:
            error(path, "missing")
            return
        except json.JSONDecodeError as exc:
            error(path, f"invalid JSON: {exc}")
            return

    market = json.loads(market_path.read_text())
    for entry in market.get("plugins", []):
        source = (ROOT / entry["source"]).resolve()
        if not source.is_dir():
            error(market_path, f"plugin source does not exist: {entry['source']}")


def parse_frontmatter(text: str) -> dict[str, str] | None:
    """Pull `key: value` pairs out of a leading `---` block. Folded values join."""
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end == -1:
        return None

    fields: dict[str, str] = {}
    key = None
    for line in text[4:end].splitlines():
        if not line.strip():
            continue
        if match := re.match(r"^([a-z_]+):\s*(.*)$", line):
            key = match.group(1)
            fields[key] = match.group(2).strip()
        elif key and line.startswith((" ", "\t")):
            fields[key] = f"{fields[key]} {line.strip()}".strip()
    return fields


def slugify(text: str) -> str:
    """Lowercase, non-alphanumerics collapsed to single hyphens, trimmed."""
    return re.sub(r"[^a-z0-9]+", "-", text.strip().lower()).strip("-")


def skill_body(text: str) -> str:
    """The markdown after the closing frontmatter `---` line."""
    end = text.find("\n---", 4)
    rest = text[end + 4 :]
    newline = rest.find("\n")
    return rest[newline + 1 :] if newline != -1 else ""


def check_skill(skill_dir: Path) -> None:
    md = skill_dir / "SKILL.md"
    if not md.is_file():
        error(skill_dir, "no SKILL.md")
        return

    if not NAME_RE.match(skill_dir.name):
        error(md, f"directory name '{skill_dir.name}' must be lowercase-hyphenated")

    text = md.read_text()
    fields = parse_frontmatter(text)
    if fields is None:
        error(md, "no YAML frontmatter (must open with a --- block)")
        return

    name = fields.get("name", "")
    if not name:
        error(md, "frontmatter is missing `name:`")
    elif name != skill_dir.name:
        error(md, f"name '{name}' does not match directory '{skill_dir.name}'")

    description = fields.get("description", "")
    if not description:
        error(md, "frontmatter is missing `description:`")
    elif len(description) < 40:
        error(md, "description is too short — say when the skill should be used")

    body = skill_body(text)
    heading = H1_RE.search(body)
    if heading is None:
        error(md, "body has no top-level `# ` heading")
    elif slugify(heading.group(1)) != skill_dir.name:
        error(
            md,
            f"heading '# {heading.group(1)}' does not match directory "
            f"'{skill_dir.name}' (compared slugified)",
        )


def main() -> int:
    check_manifests()

    if SKILLS.is_dir():
        skills = sorted(d for d in SKILLS.iterdir() if d.is_dir())
        for skill_dir in skills:
            check_skill(skill_dir)
        print(f"checked {len(skills)} skill(s)")
    else:
        error(SKILLS, "skills directory is missing")

    if errors:
        print(f"\n{len(errors)} problem(s):\n", file=sys.stderr)
        for err in errors:
            print(f"  {err}", file=sys.stderr)
        return 1

    print("ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
