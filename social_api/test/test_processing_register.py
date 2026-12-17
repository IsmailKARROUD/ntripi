"""
test_processing_register.py — docs/reference/processing-register.md stays true.

The register is the GDPR Art. 30 record of processing and, once Ntripi is run
from Morocco, the content of its CNDP declaration (Law 09-08 Art. 15). A register
that misses a table or a processor misstates both, so a new table or a new line
in Privacy §5 fails here until the register says what it holds and who gets it.
"""

from pathlib import Path

import app.models  # noqa: F401 — registers every model on Base.metadata
from app.constants.legal import en
from app.database import Base

REGISTER = Path(__file__).resolve().parents[2] / "docs" / "reference" / "processing-register.md"


def _register() -> str:
    return REGISTER.read_text(encoding="utf-8")


def _privacy_section_5_processors() -> list[str]:
    """The names Privacy §5 lists, each the text before " — " on its line."""
    body = en.PRIVACY
    start = body.index("5. WHO ELSE RECEIVES YOUR DATA")
    end = body.index("\n6. ", start)
    names = []
    for line in body[start:end].splitlines()[1:]:
        if " — " in line:
            name = line.split(" — ", 1)[0].strip()
            if name and len(name) <= 60:
                names.append(name)
    return names


def test_every_table_is_in_the_register():
    text = _register()
    missing = sorted(t for t in Base.metadata.tables if f"`{t}`" not in text)
    assert not missing, (
        f"say what these tables hold, and how long, in {REGISTER.name}: {missing}"
    )


def test_every_processor_the_privacy_policy_names_is_in_the_register():
    names = _privacy_section_5_processors()
    # The parse must still find the list: §5 named fourteen on 2026-12-15.
    assert len(names) >= 10, names
    text = _register()
    missing = [name for name in names if f"| {name} |" not in text]
    assert not missing, (
        f"add these processors to the table in {REGISTER.name}, under the exact "
        f"name Privacy §5 gives them: {missing}"
    )
