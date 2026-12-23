"""Work out what people still have to pay."""


def owed_by_person(rows) -> dict[str, int]:
    """Return the unpaid cents of each person who has any."""
    owed: dict[str, int] = {}
    for row in rows:
        if not row["paid"]:
            owed[row["person"]] = owed.get(row["person"], 0) + row["cents"]
    return owed
