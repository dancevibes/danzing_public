import datetime as dt
import subprocess
import tempfile
import unittest
from pathlib import Path

import weekly_changelog_review as review


class WeeklyChangelogReviewTests(unittest.TestCase):
    def run_git(self, repo: Path, *args: str) -> None:
        subprocess.run(
            ["git", "-C", str(repo), *args],
            check=True,
            capture_output=True,
            text=True,
        )

    def test_replaces_unreleased_section_without_touching_history(self):
        original = "# Changelog\n\n## Unreleased - old\n\n- old\n\n## 2026-11-22\n\n- shipped\n"
        section = review.build_section(
            [("abc1234", "2026-11-23", "Improve calendar navigation")],
            dt.date(2026, 11, 23),
            dt.date(2026, 11, 29),
        )
        updated = review.replace_unreleased_section(original, section)
        self.assertIn("## 2026-11-22", updated)
        self.assertIn("- shipped", updated)
        self.assertIn("Improve calendar navigation", updated)
        self.assertNotIn("- old", updated)

    def test_excludes_changelog_and_preview_commits(self):
        self.assertTrue(review.exclude_commit("changelog updated"))
        self.assertTrue(review.exclude_commit("widget previews working"))
        self.assertFalse(review.exclude_commit("add checklist library"))

    def test_finds_candidates_in_git_history(self):
        with tempfile.TemporaryDirectory() as directory:
            repo = Path(directory)
            self.run_git(repo, "init")
            self.run_git(repo, "config", "user.email", "test@example.com")
            self.run_git(repo, "config", "user.name", "Test")
            (repo / "CHANGELOG.md").write_text("# Changelog\n", encoding="utf-8")
            (repo / "app.txt").write_text("feature", encoding="utf-8")
            self.run_git(repo, "add", ".")
            self.run_git(repo, "commit", "-m", "Add checklist library")
            candidates = review.find_candidates(
                repo,
                dt.date.today(),
                dt.date.today(),
            )
            self.assertEqual(len(candidates), 1)


if __name__ == "__main__":
    unittest.main()
