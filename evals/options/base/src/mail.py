"""Mail. In production the outbox is sent every few minutes."""

OUTBOX: list[dict] = []


def send(to: str, subject: str, text: str) -> None:
    """Put one mail in the outbox."""
    OUTBOX.append({"to": to, "subject": subject, "text": text})
