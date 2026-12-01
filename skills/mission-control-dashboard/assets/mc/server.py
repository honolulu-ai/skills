#!/usr/bin/env python3
"""Mission control dashboard server for a multi-agent project.

Lives at <project>/ops/mc/server.py after init.sh copies it in.
  http://localhost:$MC_PORT/            dashboard
  http://localhost:$MC_PORT/api/state   JSON: beads issues, event log, phase, scores, built pages
  http://localhost:$MC_PREVIEW_PORT/    optional static preview of $MC_PREVIEW_DIR (built site/output)

Environment (all optional; init.sh writes them to ops/mc/env):
  MC_PORT          dashboard port (default 8766)
  MC_PREVIEW_PORT  preview port (default 8767)
  MC_PREVIEW_DIR   folder to preview, relative to the project root; unset = no page gallery
"""
import json, os, subprocess, time, threading
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from functools import partial

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OPS = os.path.join(ROOT, "ops")
PORT = int(os.environ.get("MC_PORT", "8766"))
PREVIEW_PORT = int(os.environ.get("MC_PREVIEW_PORT", "8767"))
PREVIEW_DIR = os.environ.get("MC_PREVIEW_DIR", "")
DIST = os.path.join(ROOT, PREVIEW_DIR) if PREVIEW_DIR else ""
_cache = {"t": 0, "beads": []}
_lock = threading.Lock()


def beads():
    with _lock:
        if time.time() - _cache["t"] > 2:
            try:
                out = subprocess.run(["bd", "list", "--all", "--json", "--limit", "0"], cwd=ROOT,
                                     capture_output=True, text=True, timeout=20).stdout
                _cache["beads"] = json.loads(out or "[]")
            except Exception:  # keep the last good snapshot
                pass
            _cache["t"] = time.time()
        return _cache["beads"]


def read_json(name, default):
    try:
        with open(os.path.join(OPS, name)) as f:
            return json.load(f)
    except Exception:
        return default


def events(n=300):
    try:
        with open(os.path.join(OPS, "events.jsonl")) as f:
            lines = f.readlines()[-n:]
        return [json.loads(l) for l in lines if l.strip()]
    except Exception:
        return []


def pages():
    if not DIST or not os.path.isdir(DIST):
        return []
    found = []
    for dirpath, _, files in os.walk(DIST):
        for fn in files:
            if fn.endswith(".html"):
                p = os.path.join(dirpath, fn)
                rel = os.path.relpath(p, DIST)
                found.append({"path": "/" + rel.replace("index.html", ""), "mtime": os.path.getmtime(p)})
    return sorted(found, key=lambda x: -x["mtime"])


class Handler(SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def do_GET(self):
        if self.path.startswith("/api/state"):
            body = json.dumps({"now": time.time(), "phase": read_json("phase.json", {}),
                               "scores": read_json("scores.json", {}), "beads": beads(),
                               "events": events(), "pages": pages(),
                               "preview_url": f"http://localhost:{PREVIEW_PORT}" if DIST else None}).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(body)
            return
        if self.path in ("/", ""):
            self.path = "/index.html"
        return super().do_GET()


class Preview(SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


if __name__ == "__main__":
    if DIST:
        os.makedirs(DIST, exist_ok=True)
        threading.Thread(target=ThreadingHTTPServer(("127.0.0.1", PREVIEW_PORT), partial(Preview, directory=DIST)).serve_forever,
                         daemon=True).start()
    print(f"mission control: http://localhost:{PORT}/" + (f"  preview: http://localhost:{PREVIEW_PORT}/" if DIST else ""), flush=True)
    ThreadingHTTPServer(("127.0.0.1", PORT), partial(Handler, directory=os.path.dirname(__file__))).serve_forever()
