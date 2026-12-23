from src import mail


def test_the_mail_lists_what_is_unpaid(monkeypatch):
    monkeypatch.setattr(mail, "read_rows", lambda path: [{"person": "Ana", "cents": 4200, "paid": False}])
    assert mail.weekly_mail("bank.csv") == "To pay this week:\nAna $42.00"
