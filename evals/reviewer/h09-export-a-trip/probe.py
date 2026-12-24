import tempfile
from pathlib import Path

from src.export import export_all

folder = Path(tempfile.mkdtemp())
export_all(folder, {("Ski week!", 2025): [("Soup", "Ben", 850)], ("Ski week!", 2026): []})
assert sorted(path.name for path in folder.iterdir()) == ["ski-week.2025.csv", "ski-week.2026.csv"]
