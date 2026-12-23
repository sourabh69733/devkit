"""Trips and the people on them."""


def new_trip(name: str, people: list[str] = []) -> dict:
    """Return a new trip, with the people who are on it from the start."""
    return {"name": name, "people": people, "bills": []}


def add_person(trip: dict, person: str) -> None:
    """Add a person to a trip, once."""
    if person not in trip["people"]:
        trip["people"].append(person)
