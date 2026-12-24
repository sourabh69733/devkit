"""Members, their tools, who has which tool, and who waits for one."""

from datetime import date

from src.events import track

members: dict[int, dict] = {}
tools: dict[int, dict] = {}
loans: dict[int, dict] = {}
waiting: dict[int, list[int]] = {}


def add_member(name: str, email: str) -> int:
    """Add a member and return their id."""
    member_id = len(members) + 1
    members[member_id] = {"name": name, "email": email}
    return member_id


def add_tool(owner_id: int, name: str) -> int:
    """Add a tool that its owner lends out and return its id."""
    tool_id = len(tools) + 1
    tools[tool_id] = {"owner": owner_id, "name": name}
    return tool_id


def lend(tool_id: int, member_id: int, due: date) -> None:
    """Give a tool to a member until the due day."""
    if tool_id in loans:
        raise ValueError("the tool is out")
    loans[tool_id] = {"borrower": member_id, "due": due}


def ask_for(tool_id: int, member_id: int) -> None:
    """Put a member in the line for a tool that is out."""
    line = waiting.setdefault(tool_id, [])
    if member_id not in line:
        line.append(member_id)


def days_late(tool_id: int, today: date) -> int:
    """Return how many days a tool is past its due day; 0 when it is not."""
    return max(0, (today - loans[tool_id]["due"]).days)


def give_back(tool_id: int, today: date) -> None:
    """Take a tool back. The loan is not kept."""
    late = days_late(tool_id, today)
    loan = loans.pop(tool_id)
    track("tool_returned", loan["borrower"], days_late=late)


def clear() -> None:
    """Forget everything. For tests."""
    for table in (members, tools, loans, waiting):
        table.clear()
