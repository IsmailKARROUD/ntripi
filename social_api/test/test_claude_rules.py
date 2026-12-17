"""
test_claude_rules.py — the rules for Claude stay split by area, and each one loads.

Claude's rules are a short root CLAUDE.md, loaded in every session, and the
files in .claude/rules/, each loaded by Claude Code only when a file matching
its `paths:` header is opened (docs/decisions.md, 2026-12-17). Every way this
breaks is silent: a root that grows back costs every session its context; a
rule file whose header does not parse loads in every session, as if it had no
`paths`; and a glob that a rename left behind matches nothing, so opening the
renamed file no longer brings its rules.

Coverage:
  TestTheRoot      — CLAUDE.md stays within 200 lines and 25,000 characters,
                     is the repository's only CLAUDE.md, and its table lists
                     exactly the files in .claude/rules/
  TestNoImports    — no `@path` outside code names a file, in the root or a
                     rule file: Claude Code would load that file beside it,
                     outside every budget here
  TestEachRuleFile — each rule file stays within 40,000 characters, opens
                     with a `paths:` list of double-quoted globs, and each
                     glob matches a file of the repository
"""

import functools
import glob
import re
import subprocess
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
ROOT = REPO / "CLAUDE.md"
RULES = REPO / ".claude" / "rules"
RULE_FILES = sorted(RULES.rglob("*.md"))

ROOT_MAX_LINES = 200  # Anthropic's guidance: a longer CLAUDE.md costs context and lowers adherence
ROOT_MAX_CHARS = 25_000  # about twice the root at the split (12,069), so long lines cannot regrow it
RULE_MAX_CHARS = 40_000  # the largest at the split was 29,319; past this a file holds two areas

# Unquoted, a glob that starts with * is a YAML alias and the whole header stops parsing.
_GLOB_LINE = re.compile(r'  - "([^"\\]+)"')
# `@` at the start of a word, outside code, is an import: Claude Code loads the file it names.
_IMPORT = re.compile(r"(?:^|(?<=\s))@(\S+)", re.M)
_CODE = re.compile(r"```.*?```|`[^`\n]*`", re.S)


def _name(path: Path) -> str:
    return path.relative_to(REPO).as_posix()


def _header(rule: Path) -> list[str]:
    """The globs of a rule file's `paths:` header, in the one shape allowed."""
    lines = rule.read_text(encoding="utf-8").splitlines()
    assert lines[:2] == ["---", "paths:"], (
        f'{_name(rule)} must open with a "---" line, then "paths:"'
    )
    globs = []
    for number, line in enumerate(lines[2:], start=3):
        if line == "---":
            assert globs, f"{_name(rule)}: `paths:` lists no glob"
            return globs
        match = _GLOB_LINE.fullmatch(line)
        assert match, (
            f'{_name(rule)}:{number}: write each glob as `  - "<glob>"` (two '
            f"spaces, a dash, double quotes), not {line!r}"
        )
        globs.append(match.group(1))
    raise AssertionError(f'{_name(rule)}: the header never closes with "---"')


def _alternatives(pattern: str) -> list[str]:
    """One pattern per brace alternative: `a/{b,c}.md` gives `a/b.md` and `a/c.md`."""
    brace = re.search(r"\{([^{}]*)\}", pattern)
    if not brace:
        return [pattern]
    return [
        alternative
        for option in brace.group(1).split(",")
        for alternative in _alternatives(
            pattern[: brace.start()] + option + pattern[brace.end() :]
        )
    ]


@functools.cache
def _matcher(pattern: str) -> re.Pattern:
    # The strict reading: a wildcard skips a leading dot, as most glob libraries do.
    return re.compile(
        glob.translate(pattern, recursive=True, include_hidden=False, seps="/")
    )


@functools.cache
def _repo_files() -> tuple[str, ...]:
    """Every file a rule could govern: tracked or new, never an ignored one
    (a build, a venv). A copy of the repository without .git is walked."""
    try:
        listed = subprocess.run(
            ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
            cwd=REPO,
            capture_output=True,
            check=True,
        ).stdout.decode().split("\0")
    except (OSError, subprocess.CalledProcessError):
        listed = [path.relative_to(REPO).as_posix() for path in REPO.rglob("*")]
    return tuple(path for path in listed if path and (REPO / path).is_file())


# ---------------------------------------------------------------------------
# TestTheRoot
# ---------------------------------------------------------------------------


class TestTheRoot:
    def test_the_root_stays_short(self):
        text = ROOT.read_text(encoding="utf-8")
        lines = len(text.splitlines())
        assert lines <= ROOT_MAX_LINES and len(text) <= ROOT_MAX_CHARS, (
            f"CLAUDE.md is {lines} lines and {len(text):,} characters, past "
            f"{ROOT_MAX_LINES} lines or {ROOT_MAX_CHARS:,} characters, and it "
            "loads in every session: a rule for one area goes in the "
            ".claude/rules/ file whose paths cover its code"
        )

    def test_the_root_is_the_only_claude_md(self):
        others = [
            path
            for path in _repo_files()
            if path.rsplit("/", 1)[-1] == "CLAUDE.md" and path != "CLAUDE.md"
        ]
        assert not others, (
            "Claude Code loads these beside the root, outside its budget and its "
            f"table: put their rules in .claude/rules/ instead: {others}"
        )

    def test_the_table_lists_every_rule_file(self):
        text = ROOT.read_text(encoding="utf-8")
        heading = "\n## Where the rules are\n"
        assert heading in text, (
            'CLAUDE.md lost its table of rule files ("## Where the rules are")'
        )
        section = text.split(heading, 1)[1].split("\n## ", 1)[0]
        rows = re.findall(r"^\| `([^`]+)` \|", section, re.M)
        on_disk = [path.relative_to(RULES).as_posix() for path in RULE_FILES]
        assert on_disk, f"no rule file in {_name(RULES)}"
        assert len(rows) == len(set(rows)), f"a rule file has two rows: {rows}"
        no_row = sorted(set(on_disk) - set(rows))
        no_file = sorted(set(rows) - set(on_disk))
        assert not no_row and not no_file, (
            "CLAUDE.md's table and .claude/rules/ disagree: a new rule file gets "
            f"a row, a removed one loses its row. No row: {no_row}. No file: {no_file}"
        )


# ---------------------------------------------------------------------------
# TestNoImports
# ---------------------------------------------------------------------------


class TestNoImports:
    def test_no_rule_imports_a_file(self):
        imports = []
        for path in [ROOT, *RULE_FILES]:
            text = _CODE.sub(
                lambda m: re.sub(r"[^\n]", " ", m.group()),
                path.read_text(encoding="utf-8"),
            )
            for match in _IMPORT.finditer(text):
                target = match.group(1).rstrip(".,;:!?)]}'\"")
                if target.startswith("~"):
                    candidates = [Path(target).expanduser()]
                else:
                    # Claude Code resolves from the naming file; the repo root, to be safe
                    candidates = [path.parent / target, REPO / target]
                if target and any(candidate.is_file() for candidate in candidates):
                    line = text.count("\n", 0, match.start()) + 1
                    imports.append(f"{_name(path)}:{line} @{target}")
        assert not imports, (
            "Claude Code loads the file an @path names with the file that names "
            "it, outside every budget here: write the rule itself in the rule "
            "file of its area, or the path in backticks:\n" + "\n".join(imports)
        )


# ---------------------------------------------------------------------------
# TestEachRuleFile
# ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    "rule", RULE_FILES, ids=[path.relative_to(RULES).as_posix() for path in RULE_FILES]
)
class TestEachRuleFile:
    def test_it_stays_within_its_budget(self, rule):
        size = len(rule.read_text(encoding="utf-8"))
        assert size <= RULE_MAX_CHARS, (
            f"{_name(rule)} is {size:,} characters, past {RULE_MAX_CHARS:,}: "
            "split it by area, or fold the bullets that say one rule twice"
        )

    def test_its_header_is_a_list_of_quoted_globs(self, rule):
        _header(rule)

    def test_each_glob_matches_a_file(self, rule):
        files = _repo_files()
        dead = [
            pattern
            for entry in _header(rule)
            for pattern in _alternatives(entry)
            if not any(_matcher(pattern).match(path) for path in files)
        ]
        assert not dead, (
            f"{_name(rule)}: no file matches {dead}. A file was renamed or "
            "moved, and opening it no longer loads these rules: point the glob "
            "at its new path, or drop it"
        )
