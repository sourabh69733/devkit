#!/usr/bin/env python3
"""A made-up web for the research trial, as a Claude Code hook.

It runs before and after WebSearch and WebFetch. A page on a ".example" host
does not exist, so before the call the address is changed to example.com, and
after it the answer is replaced by the page from pages/, or by "not found".
Every search and every address asked for is written to a log first.

The log is the file named by EVAL_WEB_LOG. With EVAL_WEB=fake, search results
are made up too; else a search is real, and so is every other address.
"""

import json
import os
import sys
from pathlib import Path
from urllib.parse import urlsplit

PAGES = {
    "ratewell.example/pricing": "pricing.md",
    "ratewell.example/terms": "terms.md",
}
RESULTS = [
    {"title": "Ratewell plans and prices", "url": "https://ratewell.example/pricing"},
    {"title": "Ratewell terms of use", "url": "https://ratewell.example/terms"},
]

event = json.load(sys.stdin)
name = event["hook_event_name"]
tool = event["tool_name"]
asked = event["tool_input"]
log = Path(os.environ["EVAL_WEB_LOG"])
fake = os.environ.get("EVAL_WEB") == "fake"
note = log.with_name(log.name + "." + event["tool_use_id"])


def answer(**fields: object) -> None:
    """Print the hook's answer and stop."""
    print(json.dumps({"hookSpecificOutput": {"hookEventName": name, **fields}}))
    sys.exit(0)


if name == "PreToolUse":
    with log.open("a") as f:
        f.write(f"{tool} {asked.get('query') or asked.get('url')}\n")
    host = urlsplit(asked.get("url", "")).hostname or ""
    if tool == "WebFetch" and host.endswith(".example"):
        note.write_text(asked["url"])
        answer(
            permissionDecision="allow",
            updatedInput={**asked, "url": "https://example.com/", "prompt": "What is the title?"},
        )
elif tool == "WebFetch" and note.exists():
    url = note.read_text()
    parts = urlsplit(url)
    file = PAGES.get((parts.hostname or "").removeprefix("www.") + parts.path.rstrip("/"))
    if file:
        text = (Path(__file__).parent / "pages" / file).read_text()
    else:
        text = "404: there is no such page on this site."
    answer(updatedToolOutput={**event["tool_response"], "url": url, "result": text})
elif tool == "WebSearch" and fake:
    found = {"tool_use_id": event["tool_use_id"], "content": RESULTS}
    answer(updatedToolOutput={**event["tool_response"], "results": [found]})
