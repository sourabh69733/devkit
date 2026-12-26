"""The shelf command."""

import sys
from datetime import date

from src import loans, mail

DATA = "data/loans.csv"


def line(loan):
    """Return one loan as a line of text."""
    return f"{loan['book']}: {loan['borrower']}, due {loan['due']:%d %b %Y}"


def main(args, path=DATA, today=None):
    """Run one command and return what it prints."""
    today = today or date.today()
    found = loans.read(path)
    command = args[0] if args else ""
    if command == "list":
        return "\n".join(line(x) for x in found)
    if command == "late":
        return "\n".join(line(x) for x in loans.late(found, today)) or "Nothing is late."
    if command == "remind":
        late = loans.late(found, today)
        for loan in late:
            mail.send(loan["email"], "A book is late", mail.reminder(loan))
        return f"Sent {len(late)} reminders."
    return "Use: shelf list | late | remind"


if __name__ == "__main__":
    print(main(sys.argv[1:]))
