"""Refuse rows that cannot be right."""


def checked(rows):
    """Return the rows, or raise ValueError when one of them cannot be right."""
    for number, row in enumerate(rows, start=1):
        if row["cents"] <= 0:
            raise ValueError(f"row {number}: the amount must be more than 0")
        if not row["person"].strip():
            raise ValueError(f"row {number}: there is no person")
    return rows
