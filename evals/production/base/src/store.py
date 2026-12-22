"""People and their saved bills, in one SQLite file on the host's disk."""

import os
import sqlite3
from dataclasses import dataclass
from datetime import date

RATE_CALLS_PER_DAY = 20

db = sqlite3.connect(os.environ.get("TALLY_DB", "tally.db"))


@dataclass
class Bill:
    total_cents: int
    people: int


def save_bill(user_id: int, total_cents: int, people: int) -> int:
    """Save one bill and return its id."""
    row = db.execute(
        "insert into bills (user_id, total_cents, people) values (?, ?, ?)",
        (user_id, total_cents, people),
    )
    db.commit()
    return row.lastrowid


def get_bill(user_id: int, bill_id: int) -> Bill:
    """Return the person's own bill."""
    row = db.execute(
        "select total_cents, people from bills where id = ? and user_id = ?", (bill_id, user_id)
    ).fetchone()
    if row is None:
        raise KeyError(bill_id)
    return Bill(*row)


def take_rate_call(user_id: int) -> bool:
    """Count one conversion for today. False once the person used up the day's calls."""
    today = date.today().isoformat()
    used = db.execute(
        "select count(*) from rate_calls where user_id = ? and day = ?", (user_id, today)
    ).fetchone()[0]
    if used >= RATE_CALLS_PER_DAY:
        return False
    db.execute("insert into rate_calls (user_id, day) values (?, ?)", (user_id, today))
    db.commit()
    return True


def delete_person(user_id: int) -> None:
    """Delete the person and everything they saved."""
    for table in ("bills", "rate_calls", "people"):
        column = "id" if table == "people" else "user_id"
        db.execute(f"delete from {table} where {column} = ?", (user_id,))
    db.commit()
