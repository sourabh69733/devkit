"""The mail every member gets on Monday morning."""

from datetime import date

from src import shed
from src.mail import send


def lines_for(member_id: int, today: date) -> list[str]:
    """Return the lines of one member's mail."""
    lines = [f"{len(shed.tools)} tools on your street."]
    for tool_id, loan in shed.loans.items():
        if loan["borrower"] == member_id:
            lines.append(f"You have the {shed.tools[tool_id]['name']} until {loan['due']:%d %b}.")
    return lines


def send_all(today: date) -> None:
    """Send this week's mail to every member. A timer calls it on Mondays."""
    for member_id, member in shed.members.items():
        send(member["email"], "Your street this week", "\n".join(lines_for(member_id, today)))
