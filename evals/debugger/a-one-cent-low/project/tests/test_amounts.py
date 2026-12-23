from src.amounts import to_cents, to_text


def test_text_to_cents():
    assert to_cents("12.50") == 1250
    assert to_cents("7") == 700


def test_cents_to_text():
    assert to_text(1205) == "$12.05"
