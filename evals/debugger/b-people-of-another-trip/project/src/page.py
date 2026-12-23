"""The page of a trip."""


def trip_page(trip: dict) -> str:
    """Return the page of a trip as text."""
    people = ", ".join(sorted(trip["people"])) or "nobody yet"
    return f"{trip['name']}\nPeople: {people}\nBills: {len(trip['bills'])}"
