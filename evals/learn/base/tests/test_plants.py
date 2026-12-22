from datetime import datetime, timedelta, timezone

import pytest

from src.plants import average_gap, clean_name, longest_gap, next_day, read_gap


def test_names_are_trimmed():
    assert clean_name(" fern ") == "fern"


def test_average_gap():
    assert average_gap([3, 5]) == 4


def test_average_gap_of_no_days():
    assert average_gap([]) == 0


def test_longest_gap_of_no_days():
    assert longest_gap([]) == 0


def test_next_day_is_utc():
    late = datetime(2026, 12, 1, 23, 30, tzinfo=timezone(timedelta(hours=-5)))
    assert next_day(late, 1) == "2026-12-03"


def test_read_gap_says_what_to_type():
    with pytest.raises(ValueError, match="whole number"):
        read_gap("soon")
