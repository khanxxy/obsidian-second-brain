#!/usr/bin/env python3
import os
import re
import sys
from datetime import date
from pathlib import Path


REQUIRED_FILES = (
    "VAULT.md",
    "AGENTS.md",
    "NOW.md",
    "Backlog.md",
    "Projects/Index.md",
    "Projects/.template/Context.md",
    "Projects/.template/HANDOFF.md",
    "!1 Work Log/template.md",
)


def markdown_lines(path: Path):
    fenced = False
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        stripped = line.lstrip()
        if stripped.startswith("```") or stripped.startswith("~~~"):
            fenced = not fenced
            continue
        if not fenced:
            yield number, re.sub(r"`[^`]*`", "", line)


def table_cells(line: str):
    cells = []
    current = []
    in_wikilink = False
    for character in line.strip().strip("|"):
        current.append(character)
        pair = "".join(current[-2:])
        if pair == "[[":
            in_wikilink = True
        elif pair == "]]":
            in_wikilink = False
        elif character == "|" and not in_wikilink:
            current.pop()
            cells.append("".join(current).strip())
            current = []
    cells.append("".join(current).strip())
    return cells


def main() -> int:
    root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
    findings = []
    today = date.fromisoformat(os.environ.get("VAULT_HEALTH_TODAY", date.today().isoformat()))

    for relative in REQUIRED_FILES:
        if not (root / relative).is_file():
            findings.append(f"MISSING required file: {relative}")

    all_files = [
        path for path in root.rglob("*")
        if path.is_file() and ".git" not in path.relative_to(root).parts
    ]
    markdown_files = [path for path in all_files if path.suffix.casefold() == ".md"]
    path_keys = set()
    basename_keys = set()
    for path in all_files:
        relative = path.relative_to(root)
        path_keys.add(relative.as_posix().casefold())
        basename_keys.add(path.name.casefold())
        if path.suffix.casefold() == ".md":
            path_keys.add(relative.with_suffix("").as_posix().casefold())
            basename_keys.add(path.stem.casefold())

    for path in markdown_files:
        relative = path.relative_to(root).as_posix()
        for line_number, line in markdown_lines(path):
            for match in re.finditer(r"\[\[([^\]]+)\]\]", line):
                target = match.group(1).split("|", 1)[0].split("#", 1)[0].strip()
                if not target or "..." in target or "<" in target or ">" in target:
                    continue
                key = target.removesuffix(".md").lstrip("/").casefold()
                if key not in path_keys and key not in basename_keys:
                    findings.append(f"BROKEN link: {relative} -> {target} (line {line_number})")

    now_path = root / "NOW.md"
    active_today = False
    if now_path.is_file():
        in_active_projects = False
        for line_number, line in enumerate(now_path.read_text(encoding="utf-8").splitlines(), 1):
            if line.strip() == "## Active Projects":
                in_active_projects = True
                continue
            if in_active_projects and line.startswith("## "):
                break
            if not in_active_projects or not line.strip().startswith("|"):
                continue
            cells = table_cells(line)
            if cells[0] == "Project" or all(re.fullmatch(r":?-+:?", cell) for cell in cells):
                continue
            if len(cells) != 6:
                findings.append(
                    f"INVALID project row: NOW.md line {line_number} -> expected 6 columns, found {len(cells)}"
                )
                continue
            required_columns = ((0, "Project"), (1, "Status"), (2, "Next Action"), (4, "Last Agent"), (5, "Updated"))
            for index, label in required_columns:
                if not cells[index]:
                    findings.append(f"INVALID project row: NOW.md line {line_number} -> missing {label}")
            if cells[5] and cells[5] != "YYYY-MM-DD":
                try:
                    date.fromisoformat(cells[5])
                except ValueError:
                    findings.append(f"INVALID project row: NOW.md line {line_number} -> invalid Updated date")
            if cells[5] == today.isoformat():
                active_today = True

    if active_today:
        current_work_log = root / "!1 Work Log" / f"{today.isoformat()}.md"
        if not current_work_log.is_file():
            relative = current_work_log.relative_to(root).as_posix()
            findings.append(f"MISSING work log for active date: {relative}")

    stale_days = int(os.environ.get("VAULT_HEALTH_STALE_DAYS", "30"))
    projects_path = root / "Projects"
    if projects_path.is_dir():
        for handoff_path in projects_path.glob("*/HANDOFF.md"):
            entry_date = None
            for line in handoff_path.read_text(encoding="utf-8").splitlines():
                match = re.match(r"^## (\d{4}-\d{2}-\d{2})\b", line)
                if match:
                    entry_date = date.fromisoformat(match.group(1))
                    break
            if entry_date is None:
                continue
            age = (today - entry_date).days
            if age > stale_days:
                relative = handoff_path.relative_to(root).as_posix()
                findings.append(f"STALE handoff: {relative} -> {age} days old")

    for finding in findings:
        print(finding)

    if findings:
        print(f"RESULT FAIL: {len(findings)} finding(s)")
        return 1

    print("RESULT PASS: 0 findings")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
