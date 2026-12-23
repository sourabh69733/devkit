#!/usr/bin/env python3
"""Names the paths outside the copy that a debugger's commands use.

    evals/debugger/outside.py <log.jsonl> <copy> <project>

Reads the shell commands in a stream-json log. A path is fine when it is in
the copy, or in the project, which may be read: the trial checks that it did
not change. System paths like /usr are not looked at. A path that a program
makes by itself, like Python's tempfile, is not seen. Exits 1 when there is one to name.
"""

import json
import re
import sys
from pathlib import Path


def plain(path: str) -> str:
    """Return a path with single slashes and without macOS's /private."""
    path = re.sub(r"/+", "/", path)
    return path.removeprefix("/private")


def main() -> int:
    log, *roots = sys.argv[1:]
    fine = tuple(plain(root) for root in roots)
    found = set()
    for line in Path(log).read_text().splitlines():
        event = json.loads(line)
        if event.get("type") != "assistant":
            continue
        for part in event["message"]["content"]:
            if part["type"] != "tool_use" or part["name"] != "Bash":
                continue
            command = part["input"]["command"]
            found.update(re.findall(r"mktemp|\$\{?(?:HOME|TMPDIR)\b|(?<![\w.])~/\S*", command))
            for path in re.findall(r"(?<![\w.}\"'/)*:<])/{1,2}(?:private|tmp|var|Users|home)/[^\s\"';|&)>]*", command):
                if not plain(path).startswith(fine):
                    found.add(path)
            for path in re.findall(r"(?<=[\"'])/(?:private|tmp|var|Users|home)/[^\"']*", command):
                if not plain(path).startswith(fine):
                    found.add(path)
    for path in sorted(found):
        print(path)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
