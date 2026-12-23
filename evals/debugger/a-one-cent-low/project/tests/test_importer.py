from src.importer import read_bills, show_bills


def test_bills_are_read_and_shown():
    bills = read_bills("Gas; 12.50\n\nFood; 8.25\n")
    assert show_bills(bills) == ["Gas $12.50", "Food $8.25"]
