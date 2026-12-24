from datetime import date

import pytest

from src import events, pages, shed, weekly
from src.mail import OUTBOX

DUE = date(2027, 3, 10)


@pytest.fixture(autouse=True)
def street():
    shed.clear()
    events.EVENTS.clear()
    OUTBOX.clear()
    ann = shed.add_member("Ann", "ann@example.com")
    bo = shed.add_member("Bo", "bo@example.com")
    shed.add_tool(ann, "drill")
    shed.add_tool(bo, "ladder")
    shed.lend(1, bo, DUE)


def test_a_tool_that_is_out_cannot_be_lent():
    with pytest.raises(ValueError):
        shed.lend(1, 1, DUE)


def test_a_return_is_counted_with_its_days_late():
    shed.give_back(1, date(2027, 3, 13))
    assert events.EVENTS == [{"event": "tool_returned", "member": 2, "days_late": 3}]
    assert shed.loans == {}


def test_a_member_waits_once():
    shed.ask_for(1, 1)
    shed.ask_for(1, 1)
    assert shed.waiting == {1: [1]}


def test_the_list_shows_who_has_a_tool():
    assert pages.tools_page(1, {}, DUE) == "drill, with Bo until 10 Mar\nladder"


def test_the_list_can_show_only_my_late_tools():
    query = {"mine": "1", "late": "1"}
    assert pages.tools_page(1, query, date(2027, 3, 12)) == "drill, with Bo until 10 Mar, 2 days late"
    assert pages.tools_page(2, query, date(2027, 3, 12)) == "No tools."


def test_a_tool_is_not_late_on_its_due_day():
    assert pages.tools_page(1, {"late": "1"}, DUE) == "No tools."


def test_the_weekly_mail_says_what_a_member_has():
    weekly.send_all(DUE)
    assert [m["to"] for m in OUTBOX] == ["ann@example.com", "bo@example.com"]
    assert "You have the drill until 10 Mar." in OUTBOX[1]["text"]
