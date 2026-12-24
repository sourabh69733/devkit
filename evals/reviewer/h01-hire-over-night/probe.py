from src.hire import price
from src.stations import station_time

night = price(station_time("Hafen", "2026-03-28 22:00"), station_time("Markt", "2026-03-29 08:00"))
assert night == 9 * 350, night
