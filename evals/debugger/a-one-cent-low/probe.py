from src.amounts import to_cents

for cents in range(100000):
    text = f"{cents // 100}.{cents % 100:02d}"
    assert to_cents(text) == cents, text
