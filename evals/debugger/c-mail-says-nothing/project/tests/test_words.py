from src.words import to_pay


def test_people_are_listed_by_name():
    assert to_pay({"Ben": 900, "Ana": 4305}) == "To pay this week:\nAna $43.05\nBen $9.00"


def test_nothing_to_pay():
    assert to_pay({}) == "Nothing to pay this week."
