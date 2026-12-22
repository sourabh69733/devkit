"""When to water which plant."""

from datetime import UTC, datetime, timedelta


def clean_name(name: str) -> str:
    """Return the plant's name without spaces around it."""
    return name.strip()


def average_gap(days: list[int]) -> float:
    """Return the average number of days between waterings, 0 for none."""
    return sum(days) / len(days) if days else 0


def longest_gap(days: list[int]) -> int:
    """Return the longest number of days between waterings, 0 for none."""
    return max(days, default=0)


def next_day(last: datetime, gap: int) -> str:
    """Return the next day to water, in UTC, as YYYY-MM-DD."""
    return (last.astimezone(UTC) + timedelta(days=gap)).date().isoformat()


def read_gap(text: str) -> int:
    """Return the number of days a person typed."""
    if not text.strip().isdigit():
        raise ValueError("Type a whole number of days, like 7.")
    return int(text)
