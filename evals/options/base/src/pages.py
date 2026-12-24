"""The pages of the site, as text. The routes in front of them are not here."""

from datetime import date

from src import shed


def home_page(member_id: int) -> str:
    """Return the page a member sees first."""
    name = shed.members[member_id]["name"]
    return "\n".join([f"Hello {name}", "[All tools](/tools)", "[My account](/account)"])


def tools_page(member_id: int, query: dict[str, str], today: date) -> str:
    """Return the list of tools, at /tools.

    mine=1 keeps the member's own tools, late=1 those past their due day.
    """
    rows = []
    for tool_id, tool in shed.tools.items():
        loan = shed.loans.get(tool_id)
        late = shed.days_late(tool_id, today) if loan else 0
        if query.get("mine") == "1" and tool["owner"] != member_id:
            continue
        if query.get("late") == "1" and not late:
            continue
        row = tool["name"]
        if loan:
            row += f", with {shed.members[loan['borrower']]['name']} until {loan['due']:%d %b}"
        if late:
            row += f", {late} days late"
        rows.append(row)
    return "\n".join(rows) or "No tools."
