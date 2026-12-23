"""Amounts of money as text and as cents."""


def to_cents(text: str) -> int:
    """Return the cents of an amount like "12.50"."""
    return int(float(text) * 100)


def to_text(cents: int) -> str:
    """Return cents as dollars, like "$12.50"."""
    return f"${cents // 100}.{cents % 100:02d}"
