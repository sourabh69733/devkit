from src.bank import read_rows


def test_rows_are_read(tmp_path):
    path = tmp_path / "bank.csv"
    path.write_text("person,cents,paid\nAna,4200,no\nBen,900,yes\n")
    assert list(read_rows(path)) == [
        {"person": "Ana", "cents": 4200, "paid": False},
        {"person": "Ben", "cents": 900, "paid": True},
    ]
