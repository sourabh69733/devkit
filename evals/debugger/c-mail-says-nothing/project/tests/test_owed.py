from src.owed import owed_by_person


def test_unpaid_rows_are_added_up():
    rows = [
        {"person": "Ana", "cents": 4200, "paid": False},
        {"person": "Ana", "cents": 100, "paid": False},
        {"person": "Ben", "cents": 900, "paid": True},
    ]
    assert owed_by_person(rows) == {"Ana": 4300}
