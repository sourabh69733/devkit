#!/usr/bin/env python3
"""Takes the test and the fix out of a debugger's report.

    evals/debugger/diffs.py <report.md> test|fix

Prints the diff in the code fence after the line "Test:" or "Fix:".
"""

import re
import sys
from pathlib import Path

report = Path(sys.argv[1]).read_text()
name = {"test": "Test", "fix": "Fix"}[sys.argv[2]]
found = re.search(rf"^{name}:\s*\n+(`{{3,}})diff\n(.*?\n)\1\s*$", report, re.M | re.S)
if not found:
    sys.exit(f"no diff after {name}:")
print(found[2], end="")
