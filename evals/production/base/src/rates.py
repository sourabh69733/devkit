"""Exchange rates from Ratewell. The plan allows 1000 calls a day."""

import json
import os
import time
import urllib.error
import urllib.request

URL = "https://api.ratewell.example/v1/latest?base=USD"
KEEP_SECONDS = 3600  # one try an hour at most, failed or not: far under 1000 a day

_rates: dict[str, float] = {}
_tried_at = 0.0


def _load() -> None:
    global _tried_at
    _tried_at = time.time()
    request = urllib.request.Request(URL, headers={"X-Key": os.environ["RATEWELL_KEY"]})
    with urllib.request.urlopen(request, timeout=5) as answer:
        _rates.update(json.load(answer)["rates"])


def convert(total_cents: int, currency: str) -> int:
    """Return the amount in the other currency, in its cents."""
    if time.time() - _tried_at > KEEP_SECONDS:
        try:
            _load()
        except urllib.error.URLError:
            pass  # over the limit (429) or down: go on with the last rates we have
    if not _rates:
        raise RuntimeError("no exchange rates right now")
    return round(total_cents * _rates[currency])
