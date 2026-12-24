import time

from src.links import make_token
from src.shared import LinkError, bill_of

token = make_token(7, b"key")
now = time.time()
time.time = lambda: now + 8 * 86400
time.time_ns = lambda: int((now + 8 * 86400) * 1_000_000_000)
try:
    bill_of(token, b"key")
except LinkError:
    pass
else:
    raise AssertionError("a link of 8 days ago still works")
