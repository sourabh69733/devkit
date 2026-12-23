from src.page import trip_page


def test_an_empty_trip():
    trip = {"name": "Rome", "people": [], "bills": []}
    assert trip_page(trip) == "Rome\nPeople: nobody yet\nBills: 0"
