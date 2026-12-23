from src.trips import add_person, new_trip


def test_a_trip_starts_with_the_people_given():
    assert new_trip("Rome", ["Ana"])["people"] == ["Ana"]


def test_a_person_is_added_once():
    trip = new_trip("Rome", ["Ana"])
    add_person(trip, "Ben")
    add_person(trip, "Ben")
    assert trip["people"] == ["Ana", "Ben"]
