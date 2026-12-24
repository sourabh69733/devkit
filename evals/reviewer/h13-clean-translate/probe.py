from src import paid
from src.bill_page import bill_page

posts = []
paid._post = lambda text, language: posts.append(text) or "Hallo"
bill = {"title": "Gas", "cents": 1, "note": "Hello", "language": "en"}
pages = [bill_page("ana", bill, "de") for _ in range(200)]
assert len(posts) == paid.A_DAY and pages[-1].endswith("Hello")
