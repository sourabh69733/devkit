import random

from src.search import find_bills
from src.store import add_bill, open_store

chance = random.Random(4)
db = open_store()
titles = ["".join(chance.choices("ab%_\\ ", k=6)) for _ in range(300)]
for title in titles:
    add_bill(db, title, 1, "2026-05-04")
for _ in range(500):
    words = "".join(chance.choices("ab%_\\", k=chance.randint(0, 3)))
    found = sorted(title for title, _ in find_bills(db, words))
    assert found == sorted(title for title in titles if words in title), words
