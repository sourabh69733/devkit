from datetime import date

from src import limits, model
from src.summary import summary

calls = []
model.write = lambda prompt: calls.append(prompt) or "ok"
for _ in range(100):
    summary("ana", [("Pizza", 2450)], date(2026, 5, 4))
assert len(calls) == limits.A_DAY, len(calls)
