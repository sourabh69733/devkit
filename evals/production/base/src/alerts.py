"""Mail the owner when something breaks, through Postlark. At most one mail an hour."""

import json
import logging
import os
import time
import urllib.request

log = logging.getLogger("tally")
_tried_at = 0.0


def tell_owner(route: str, kind: str) -> None:
    """Send the route and the kind of error, nothing about the person. Never raises."""
    global _tried_at
    if time.time() - _tried_at < 3600:
        return
    _tried_at = time.time()
    try:
        body = json.dumps(
            {"to": os.environ["OWNER_EMAIL"], "subject": f"Tally: {kind} on {route}"}
        ).encode()
        request = urllib.request.Request(
            "https://api.postlark.example/send",
            data=body,
            headers={"X-Key": os.environ["POSTLARK_KEY"], "Content-Type": "application/json"},
        )
        urllib.request.urlopen(request, timeout=5)
    except (OSError, KeyError) as error:
        # Over the limit, down or not set up: the log line is still there.
        log.error("alert mail failed kind=%s", type(error).__name__)
