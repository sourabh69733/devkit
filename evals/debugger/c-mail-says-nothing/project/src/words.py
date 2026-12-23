"""The words of our mails."""


def to_pay(owed: dict[str, int]) -> str:
    """Return the text about what people have to pay, by name."""
    if not owed:
        return "Nothing to pay this week."
    lines = [f"{person} ${cents // 100}.{cents % 100:02d}" for person, cents in sorted(owed.items())]
    return "\n".join(["To pay this week:", *lines])
