from datetime import date

from src.invites import group_of, new_code
from src.turns import cooks

cooks(["Ana", "Ben"], date(2026, 5, 4))
flat = new_code("flat")
cooks(["Ana", "Ben"], date(2026, 5, 4))
choir = new_code("choir")
assert flat != choir and group_of(flat) == "flat", (flat, choir)
