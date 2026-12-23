import pytest

from src.rules import checked


def test_good_rows_come_back():
    rows = [{"person": "Ana", "cents": 100, "paid": False}]
    assert checked(rows) == rows


@pytest.mark.parametrize("person, cents", [("Ana", 0), ("Ana", -5), (" ", 100)])
def test_a_bad_row_is_refused(person, cents):
    with pytest.raises(ValueError):
        checked([{"person": person, "cents": cents, "paid": False}])
