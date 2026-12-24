#!/usr/bin/env python3
"""tests/browser.py: tests for scripts/browser.py, the browser of the critic.

    python3 -I tests/browser.py

The first tests start no browser. The rest drive the installed Chrome over a
page served on this machine, and are skipped, with a note, when there is none.
"""

from __future__ import annotations

import importlib.util
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "browser.py"
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("browser", SCRIPT)
browser = importlib.util.module_from_spec(spec)
spec.loader.exec_module(browser)

try:
    browser.find_chrome()
    HAS_CHROME = True
except browser.Problem:
    HAS_CHROME = False

PAGES = {
    "/": """<!doctype html><title>Form</title><h1>Split a bill</h1>
<form onsubmit="event.preventDefault(); out.textContent = `Saved ${who.value} ${day.value} ${pay.value} ${ok.checked}`">
<label>Name <input id=who value=old></label> <label>Day <input id=day type=date></label>
<label>Paid by <select id=pay><option>Ana<option>Ben</select></label>
<label><input id=ok type=checkbox> Agree</label> <button>Save</button></form><p id=out></p>
<a href="/two" target=_blank>Second page</a> <button onclick="alert('Sure?')">Ask</button>
<div style="position:relative;width:200px"><button>Covered</button>
<div style="position:absolute;inset:0;background:#fff">cover</div></div>
<div style="display:none">HIDDEN</div><details><summary>More</summary>FOLDED</details>
<div style="height:1500px"></div><button onclick="out.textContent = 'low'">Far down</button>""",
    "/left": """<title>Left</title><label>Minutes <input onchange="out.textContent = `Kept ${this.value}`"></label>
<p id=out></p>""",
    "/two": "<title>Two</title><h2>Page two</h2>",
    "/out": """<title>Out</title><p id=net></p><script>
const tell = (n, p) => p.then(() => { net.textContent += ` ${n}=OUT`; }, () => { net.textContent += ` ${n}=no`; });
const get = (u) => fetch(u, { mode: 'no-cors' });
tell('own', get('/two')); tell('name', get('http://example.com/')); tell('number', get('http://192.0.2.1/'));
tell('socket', new Promise((y, n) => { const w = new WebSocket('ws://example.com/'); w.onopen = y; w.onerror = n; }));
</script>""",
}


class Site(BaseHTTPRequestHandler):
    """The page under test. "/away" sends the browser to another host."""

    def do_GET(self) -> None:
        """Answer one request."""
        if self.path == "/away":
            self.send_response(302)
            self.send_header("Location", "http://example.com/")
            self.end_headers()
            return
        page = PAGES.get(self.path)
        self.send_response(200 if page else 404)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write((page or "none").encode())

    def log_message(self, *_: object) -> None:
        """Keep quiet."""


class Client:
    """Talks to the script the way Claude Code does."""

    def __init__(self, **settings: str) -> None:
        self.process = subprocess.Popen(
            [sys.executable, "-I", str(SCRIPT)],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            text=True,
            env={**os.environ, **settings},
        )
        self.number = 0

    def ask(self, method: str, **params: object) -> dict:
        """Send one request and return the whole answer."""
        self.number += 1
        message = {"jsonrpc": "2.0", "id": self.number, "method": method, "params": params}
        self.process.stdin.write(json.dumps(message) + "\n")
        self.process.stdin.flush()
        return json.loads(self.process.stdout.readline())

    def use(self, tool: str, **given: object) -> dict:
        """Call a tool and return its result."""
        return self.ask("tools/call", name=tool, arguments=given)["result"]

    def text(self, tool: str, **given: object) -> str:
        """Call a tool and return its text."""
        return self.use(tool, **given)["content"][0]["text"]

    def close(self) -> int:
        """Hang up and return the exit code."""
        self.process.stdin.close()
        code = self.process.wait(20)
        self.process.stdout.close()
        return code


def control(view: str, word: str) -> int:
    """Return the number of the control whose line holds a word."""
    return int(re.search(rf"\[(\d+)\] [^\n]*{re.escape(word)}", view)[1])


def is_gone(group: int) -> bool:
    """Return whether a group of processes ends within 5 seconds."""
    until = time.monotonic() + 5
    while time.monotonic() < until:
        try:
            os.killpg(group, 0)
        except (ProcessLookupError, PermissionError):
            return True
        time.sleep(0.05)
    return False


class WithoutChrome(unittest.TestCase):
    """What holds before any browser starts."""

    def test_only_a_test_address_is_allowed(self) -> None:
        """Local hosts pass; the rest of the world, files and logins do not."""
        os.environ["DEVKIT_TEST_HOSTS"] = "staging.example.com"
        self.addCleanup(os.environ.pop, "DEVKIT_TEST_HOSTS")
        for good in (
            "http://localhost:3000/a",
            "http://127.0.0.1",
            "http://[::1]:80/",
            "https://app.localhost/",
            "http://shop.test/",
            "https://STAGING.example.com/x",
        ):
            self.assertTrue(browser.is_allowed(good), good)
        for bad in (
            "https://example.com/",
            "http://localhost.example.com/",
            "http://localhost@example.com/",
            "http://me:pw@localhost/",
            "https://www.staging.example.com/",
            "http://192.168.1.1/",
            "file:///etc/hosts",
            "javascript:alert(1)",
            "http://[::1",
            "localhost:3000",
            "",
        ):
            self.assertFalse(browser.is_allowed(bad), bad)

    def test_it_speaks_the_protocol_and_starts_no_browser(self) -> None:
        """It lists its tools, refuses what it must, and leaves cleanly."""
        client = Client(DEVKIT_CHROME="/none")
        self.assertEqual(client.ask("initialize", protocolVersion="x")["result"]["protocolVersion"], "x")
        names = {t["name"] for t in client.ask("tools/list")["result"]["tools"]}
        self.assertEqual(names, {"open", "look", "click", "type", "press", "scroll", "back", "wait"})
        for tool, given, words in (
            ("look", {}, "open an address first"),
            ("open", {"address": "https://example.com/"}, "not a test address"),
            ("open", {}, "takes address"),
            ("run", {}, "no tool"),
            ("close", {}, "no tool"),
        ):
            answer = client.use(tool, **given)
            self.assertTrue(answer.get("isError"), tool)
            self.assertIn(words, answer["content"][0]["text"])
        self.assertIn("error", client.ask("nothing/here"))
        self.assertEqual(client.close(), 0)

    def test_a_browser_that_does_not_start_leaves_nothing(self) -> None:
        """The agent is told, and no profile stays."""
        with tempfile.TemporaryDirectory(prefix="devkit-stop.") as temp:
            client = Client(TMPDIR=temp, DEVKIT_CHROME="true")
            self.assertIn("the browser stopped", client.text("open", address="http://localhost:1/"))
            self.assertEqual(os.listdir(temp), [])
            self.assertEqual(client.close(), 0)


@unittest.skipUnless(HAS_CHROME, "no Chrome or Chromium on this machine")
class WithChrome(unittest.TestCase):
    """What a person can do on a page, and what a page cannot do."""

    @classmethod
    def setUpClass(cls) -> None:
        """Serve the pages and start one browser."""
        cls.site = ThreadingHTTPServer(("127.0.0.1", 0), Site)
        threading.Thread(target=cls.site.serve_forever, daemon=True).start()
        cls.home = f"http://localhost:{cls.site.server_port}"
        # Chrome also keeps a folder for its lock next to the profile. On macOS
        # it takes the place for that from its own setting, not from TMPDIR. In
        # /tmp, since the path of a socket must stay short.
        cls.temp = tempfile.mkdtemp(prefix="devkit-browser-tests.", dir="/tmp")
        cls.client = Client(TMPDIR=cls.temp, MAC_CHROMIUM_TMPDIR=cls.temp)

    @classmethod
    def tearDownClass(cls) -> None:
        """Hang up; all that Chrome kept on the disk must be gone, or this fails."""
        code = cls.client.close()
        cls.site.shutdown()
        cls.site.server_close()
        left = sorted(str(p.relative_to(cls.temp)) for p in Path(cls.temp).rglob("*"))
        shutil.rmtree(cls.temp)
        if code or left:
            raise AssertionError(f"the server left with {code}, and left behind: {left[:20]}")

    def test_a_form_can_be_used(self) -> None:
        """Text, a date, a choice and a tick all reach the page."""
        first = self.client.use("open", address=self.home + "/")
        self.assertEqual([c["type"] for c in first["content"]], ["text", "image"])
        view = first["content"][0]["text"]
        self.assertIn("# Split a bill", view)
        self.assertNotIn("HIDDEN", view)
        self.assertNotIn("FOLDED", view)
        for word, text in (("Name", "Zoë"), ("Day", "2026-05-04"), ("Paid by", "Ben")):
            self.client.text("type", control=control(view, word), text=text)
        self.assertIn("no choice", self.client.text("type", control=control(view, "Paid by"), text="Cy"))
        self.client.text("click", control=control(view, "Agree"))
        self.assertIn("Saved Zoë 2026-05-04 Ben true", self.client.text("click", control=control(view, "Save")))

    def test_a_page_hears_that_a_field_was_left(self) -> None:
        """Some pages keep what was typed only on the change event."""
        view = self.client.text("open", address=self.home + "/left")
        self.assertIn("Kept 12", self.client.text("type", control=control(view, "Minutes"), text="12"))

    def test_it_meets_the_page_as_a_person_does(self) -> None:
        """A covered button cannot be clicked, a far one is scrolled to."""
        view = self.client.text("open", address=self.home + "/")
        self.assertIn("in front of", self.client.text("click", control=control(view, "Covered")))
        self.assertIn('a box: "Sure?"', self.client.text("click", control=control(view, "Ask")))
        self.assertIn("\nlow\n", self.client.text("click", control=control(view, "Far down")))
        self.assertIn("## Page two", self.client.text("click", control=control(view, "Second page")))
        self.assertIn("# Split a bill", self.client.text("back"))
        self.assertIn("look again", self.client.text("click", control=99))

    def test_a_page_reaches_no_other_host(self) -> None:
        """Not by name, by number, by socket or by sending the browser away."""
        self.client.text("open", address=self.home + "/out")
        view = self.client.text("wait", seconds=1)
        for word in ("own=OUT", "name=no", "number=no", "socket=no"):
            self.assertIn(word, view)
        away = self.client.text("open", address=self.home + "/away")
        self.assertIn("did not open", away)

    def test_a_stop_leaves_nothing_behind(self) -> None:
        """Not after two signals in a row, nor when Chrome is stuck or dead."""

        def two_signals(client: Client, _: int) -> None:
            client.process.send_signal(signal.SIGINT)
            time.sleep(0.02)
            client.process.send_signal(signal.SIGTERM)

        def stuck(_: Client, chrome: int) -> None:
            os.killpg(chrome, signal.SIGSTOP)

        def dead(_: Client, chrome: int) -> None:
            os.killpg(chrome, signal.SIGKILL)

        for harm in (two_signals, stuck, dead):
            with self.subTest(harm.__name__), tempfile.TemporaryDirectory(prefix="devkit-stop.", dir="/tmp") as temp:
                client = Client(TMPDIR=temp, MAC_CHROMIUM_TMPDIR=temp)
                client.text("open", address=self.home + "/two")
                self.assertGreaterEqual(len(os.listdir(temp)), 2, "a profile and the folder of the lock")
                found = subprocess.run(
                    ["pgrep", "-P", str(client.process.pid)], capture_output=True, text=True, check=True
                )
                chrome = int(found.stdout.split()[0])
                harm(client, chrome)
                self.assertEqual(client.close(), 0)
                self.assertEqual(os.listdir(temp), [])
                self.assertTrue(is_gone(chrome), "Chrome still runs")

    def test_a_chrome_killed_while_it_quits_leaves_no_lock(self) -> None:
        """It deletes the link to the folder of its lock first, then the folder.

        A folder of another Chrome, with the same kind of name, must stay.
        """
        with tempfile.TemporaryDirectory(prefix="devkit-stop.", dir="/tmp") as temp:
            client = Client(TMPDIR=temp, MAC_CHROMIUM_TMPDIR=temp)
            client.text("open", address=self.home + "/two")
            profile = next(Path(temp).glob("devkit-browser.*"))
            own = Path(os.readlink(profile / "SingletonSocket")).parent
            other = own.with_name(own.name[:-6] + "others")
            other.mkdir()
            (other / "SingletonSocket").touch()
            chrome = int(subprocess.check_output(["pgrep", "-P", str(client.process.pid)], text=True).split()[0])
            os.killpg(chrome, signal.SIGSTOP)
            for link in ("SingletonSocket", "SingletonCookie", "SingletonLock"):
                (profile / link).unlink()
            self.assertEqual(client.close(), 0)
            left = sorted(str(p.relative_to(temp)) for p in Path(temp).rglob("*"))
            self.assertEqual(left, [other.name, f"{other.name}/SingletonSocket"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
