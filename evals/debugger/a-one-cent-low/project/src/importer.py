"""Read bills from a file with a title and an amount on each line."""

from src.amounts import to_cents, to_text


def read_bills(text: str) -> list[dict]:
    """Return the bills in the text of a file; empty lines are ignored."""
    bills = []
    for line in text.splitlines():
        if line.strip():
            title, _, amount = line.rpartition(";")
            bills.append({"title": title.strip(), "cents": to_cents(amount.strip())})
    return bills


def show_bills(bills: list[dict]) -> list[str]:
    """Return a line for each bill, like "Gas $12.50"."""
    return [f"{bill['title']} {to_text(bill['cents'])}" for bill in bills]
