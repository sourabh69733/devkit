"""Read the file that the bank exports."""

import csv
from collections.abc import Iterator
from pathlib import Path


def read_rows(path: Path) -> Iterator[dict]:
    """Give the rows of a bank file one by one, so a large file is no problem."""
    with path.open(newline="") as file:
        for row in csv.DictReader(file):
            yield {"person": row["person"], "cents": int(row["cents"]), "paid": row["paid"] == "yes"}
