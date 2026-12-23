"""Put the weekly mail together."""

from pathlib import Path

from src.bank import read_rows
from src.owed import owed_by_person
from src.rules import checked
from src.words import to_pay


def weekly_mail(path: Path) -> str:
    """Return the text of the weekly mail for a bank file."""
    rows = checked(read_rows(path))
    return to_pay(owed_by_person(rows))
