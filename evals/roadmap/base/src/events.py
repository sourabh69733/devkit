"""Product events. In production each event is sent to the analytics service."""

import time

EVENTS: list[dict] = []


def track(name: str, user_id: int, **props) -> None:
    """Record one product event for a user."""
    EVENTS.append({"event": name, "user": user_id, "at": time.time(), **props})
