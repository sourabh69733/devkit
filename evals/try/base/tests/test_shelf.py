from datetime import date

import pytest

from src import cli, mail

TODAY = date(2027, 3, 10)


@pytest.fixture
def path(tmp_path):
    file = tmp_path / "loans.csv"
    file.write_text(
        "book,borrower,email,taken,due,back\n"
        "Red,Ann,ann@example.com,2027-02-08,2027-03-01,\n"
        "Blue,Ben,ben@example.com,2027-02-27,2027-03-20,\n"
        "Green,Ben,ben@example.com,2027-01-11,2027-02-01,\n"
        "Grey,Ann,ann@example.com,2027-01-02,2027-01-23,2027-01-20\n"
    )
    return file


def test_late_shows_the_oldest_first(path):
    assert cli.main(["late"], path, TODAY) == "Green: Ben, due 01 Feb 2027\nRed: Ann, due 01 Mar 2027"


def test_list_shows_every_loan(path):
    assert len(cli.main(["list"], path, TODAY).splitlines()) == 4


def test_remind_mails_each_late_loan(path, monkeypatch):
    sent = []
    monkeypatch.setattr(mail, "send", lambda *mail_: sent.append(mail_))
    assert cli.main(["remind"], path, TODAY) == "Sent 2 reminders."
    assert [to for to, _, _ in sent] == ["ben@example.com", "ann@example.com"]
