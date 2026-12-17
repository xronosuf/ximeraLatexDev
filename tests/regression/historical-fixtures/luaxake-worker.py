#!/usr/bin/env python3
"""Instrumented local compiler; LuaXake itself schedules/postprocesses."""
import json
import os
from pathlib import Path
import sys
import time

source = Path(sys.argv[1])
stem = source.stem
counter = Path(stem + ".attempt")
attempt = int(counter.read_text()) + 1 if counter.exists() else 1
counter.write_text(str(attempt))


def event(kind, status=None):
    record = {"event": kind, "job": stem, "attempt": attempt,
              "time_ns": time.monotonic_ns(), "status": status}
    fd = os.open("events.jsonl", os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)
    try:
        os.write(fd, (json.dumps(record) + "\n").encode("utf-8"))
    finally:
        os.close(fd)


event("start")
# The scheduler must wait for the successful *post-processed* prerequisite,
# not just the first compiler invocation (which deliberately lacks a title).
dependency_ready = True
if stem == "dependent":
    target = Path("retry.html")
    dependency_ready = target.exists() and "Final retry title" in target.read_text()
time.sleep(1.0)
status = 7 if stem == "doomed" or not dependency_ready or stem == "blocked" else 0
title = ("Final retry title" if stem == "retry" else "Title " + stem)
title_html = "" if stem == "retry" and attempt == 1 else "<title>" + title + "</title>"
Path(stem + ".online.html").write_text(
    '<html><head>' + title_html + '</head><body><div class="preamble"></div>'
    '<p>Worker marker ' + stem + '</p></body></html>', encoding="utf-8")
Path(stem + ".online.lg").write_text("Disposable online log\n")
event("end", status)
sys.exit(status)
