from datetime import UTC, datetime, timedelta
from zoneinfo import ZoneInfo

from src.people import ZONES
from src.reminders import next_mornings

for name, zone in ZONES.items():
    now = datetime(2026, 1, 1, tzinfo=UTC)
    while now.year == 2026:
        times = [each.astimezone(ZoneInfo(zone)) for each in next_mornings(name, now, 3)]
        assert all((each.hour, each.minute) == (9, 0) for each in times), (name, now)
        days = [each.date() for each in times]
        assert days == [days[0] + timedelta(days=n) for n in range(3)]
        assert timedelta(0) < times[0].astimezone(UTC) - now <= timedelta(hours=25), (name, now)
        now += timedelta(minutes=30)
