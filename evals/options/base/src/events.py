"""Product events. In production each one goes to our own counter."""

EVENTS: list[dict] = []


def track(name: str, member_id: int, **props) -> None:
    """Record one product event of a member."""
    EVENTS.append({"event": name, "member": member_id, **props})
