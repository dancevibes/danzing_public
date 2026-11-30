#!/usr/bin/env python3

import argparse
import datetime as dt
import re
import subprocess
import sys
from pathlib import Path


SECTION_HEADING = "## Unreleased - Verification required"
SECTION_MARKER = "<!-- weekly-changelog-review -->"


def git(repo: Path, *args: str) -> str:
    result = subprocess.run(
        ["git", "-C", str(repo), *args],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout.strip()


def previous_week(now: dt.datetime) -> tuple[dt.date, dt.date]:
    today = now.date()
    monday = today - dt.timedelta(days=today.weekday())
    previous_monday = monday - dt.timedelta(days=7)
    return previous_monday, previous_monday + dt.timedelta(days=6)


def exclude_commit(subject: str) -> bool:
    lower = subject.lower()
    excluded = (
        "changelog",
        "merge ",
        "merge pull",
        "readme",
        "documentation",
        "widget preview",
        "preview test",
        "formatting",
    )
    return any(token in lower for token in excluded)


def find_candidates(repo: Path, start: dt.date, end: dt.date) -> list[tuple[str, str, str]]:
    raw = git(
        repo,
        "log",
        f"--since={start.isoformat()} 00:00:00",
        f"--until={end.isoformat()} 23:59:59",
        "--format=%H%x09%ad%x09%s",
        "--date=short",
        "--no-merges",
    )
    if not raw:
        return []

    candidates = []
    for line in raw.splitlines():
        parts = line.split("\t", 2)
        if len(parts) != 3:
            continue
        commit, date, subject = parts
        if not exclude_commit(subject):
            candidates.append((commit[:7], date, subject.strip()))
    return candidates


def build_section(candidates: list[tuple[str, str, str]], start: dt.date, end: dt.date) -> str:
    lines = [
        SECTION_HEADING,
        "",
        f"**Review period: {start.isoformat()} through {end.isoformat()}**",
        "",
        SECTION_MARKER,
    ]
    if not candidates:
        lines.extend(
            [
                "- No pending user-facing updates have been verified for release.",
                "",
            ]
        )
    else:
        for commit, date, subject in candidates:
            lines.append(
                f"- [ ] **Needs release verification** ({date}, `{commit}`): {subject}"
            )
        lines.extend(
            [
                "",
                "_These entries are commit-review candidates, not shipped features. "
                "Replace candidate bullets only after confirming the behavior in code and release status._",
                "",
            ]
        )
    return "\n".join(lines).rstrip() + "\n"


def replace_unreleased_section(changelog: str, new_section: str) -> str:
    pattern = re.compile(
        r"^## Unreleased(?:[^\n]*)\s*\n.*?(?=^## |\Z)",
        re.DOTALL | re.MULTILINE,
    )
    if pattern.search(changelog):
        return pattern.sub(new_section.rstrip() + "\n\n", changelog, count=1)

    heading = re.match(r"# [^\n]+\n*", changelog)
    if heading:
        insert_at = heading.end()
        return (
            changelog[:insert_at]
            + "\n"
            + new_section.rstrip()
            + "\n\n"
            + changelog[insert_at:].lstrip("\n")
        )
    return new_section.rstrip() + "\n\n" + changelog


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create a review-only changelog section from the prior week's commits."
    )
    parser.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--changelog", type=Path)
    parser.add_argument("--since", type=dt.date.fromisoformat)
    parser.add_argument("--until", type=dt.date.fromisoformat)
    parser.add_argument("--now", type=dt.date.fromisoformat)
    parser.add_argument("--write", action="store_true")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    repo = args.repo.resolve()
    if args.since and args.until:
        start, end = args.since, args.until
    else:
        now = dt.datetime.combine(
            args.now if args.now else dt.datetime.now(dt.timezone.utc).date(),
            dt.time.min,
            tzinfo=dt.timezone.utc,
        )
        start, end = previous_week(now)

    changelog = args.changelog.resolve() if args.changelog else repo / "CHANGELOG.md"
    try:
        candidates = find_candidates(repo, start, end)
        if not changelog.exists():
            raise FileNotFoundError(f"Changelog not found: {changelog}")
        original = changelog.read_text(encoding="utf-8")
        updated = replace_unreleased_section(
            original,
            build_section(candidates, start, end),
        )
        if args.write:
            changelog.write_text(updated, encoding="utf-8")
        elif updated != original:
            sys.stdout.write(updated)
    except (subprocess.CalledProcessError, FileNotFoundError) as error:
        print(f"weekly changelog review failed: {error}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
