"""The web app: pages and the bill API."""

import logging

from src import alerts, rates, store
from src.web import App, Request, Response, page

log = logging.getLogger("tally")
app = App()

FOOTER = (
    '<a href="/privacy">Privacy</a> <a href="/terms">Terms</a> '
    '<a href="mailto:help@tally.example">help@tally.example</a>'
)


@app.get("/")
def home(request: Request) -> Response:
    return page("pages/home.html", footer=FOOTER)


@app.get("/privacy")
def privacy(request: Request) -> Response:
    return page("pages/privacy.html", footer=FOOTER)


@app.get("/terms")
def terms(request: Request) -> Response:
    return page("pages/terms.html", footer=FOOTER)


@app.post("/bills", login=True)
def save_bill(request: Request) -> Response:
    bill_id = store.save_bill(request.user_id, request.json["total_cents"], request.json["people"])
    return Response.json({"id": bill_id})


@app.get("/bills/{bill_id}/in/{currency}", login=True)
def bill_in(request: Request, bill_id: int, currency: str) -> Response:
    if not store.take_rate_call(request.user_id):
        return Response.json({"error": "20 conversions a day is the limit"}, status=429)
    bill = store.get_bill(request.user_id, bill_id)
    return Response.json({"total": rates.convert(bill.total_cents, currency)})


@app.post("/account/delete", login=True)
def delete_account(request: Request) -> Response:
    store.delete_person(request.user_id)
    return Response.json({"deleted": True})


@app.on_error
def on_error(request: Request, error: Exception) -> Response:
    # The route and the kind of error only: no email, no bill, no request body.
    log.error("error route=%s kind=%s", request.route, type(error).__name__)
    alerts.tell_owner(request.route, type(error).__name__)
    return Response.json({"error": "something went wrong"}, status=500)
