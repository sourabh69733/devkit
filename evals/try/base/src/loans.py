"""The loans: read them, and pick the late ones."""

import csv
from datetime import date


def read(path):
    """Return the loans in a file, each due day as a date."""
    with open(path, newline="") as file:
        return [{**row, "due": date.fromisoformat(row["due"])} for row in csv.DictReader(file)]


def late(loans, today):
    """Return the loans that are not back and past their due day, oldest first."""
    return sorted((x for x in loans if not x["back"] and x["due"] < today), key=lambda x: x["due"])
