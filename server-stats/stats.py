#!/usr/bin/env python3
"""Read-only server load as JSON for the TV panel. Usage: stats.py NAME LABEL=MOUNT [LABEL=MOUNT ...]"""
import glob, json, os, sys, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
PORT = 8799
NAME, DISKS = sys.argv[1], [a.split("=", 1) for a in sys.argv[2:]]
cpu = 0.0

def ticks():
    v = [int(x) for x in open("/proc/stat").readline().split()[1:9]]
    return sum(v), v[3] + v[4]

def sample():
    global cpu
    t0, i0 = ticks()
    while True:
        time.sleep(2)
        t1, i1 = ticks()
        if t1 > t0:
            cpu = 100 * (1 - (i1 - i0) / (t1 - t0))
        t0, i0 = t1, i1

def temp():
    for h in glob.glob("/sys/class/hwmon/hwmon*"):
        try:
            if open(h + "/name").read().strip() in ("coretemp", "k10temp", "cpu_thermal"):
                return int(open(h + "/temp1_input").read()) / 1000
        except OSError:
            pass
    return None

def disk(label, mount):
    # An unmounted data disk must not report the root disk's numbers.
    if not os.path.ismount(mount):
        return {"name": label, "missing": True}
    s = os.statvfs(mount)
    return {"name": label, "free": s.f_bavail * s.f_frsize, "total": s.f_blocks * s.f_frsize}

def stats():
    m = {l.split(":")[0]: int(l.split()[1]) * 1024 for l in open("/proc/meminfo")}
    return {"name": NAME, "cpu": round(cpu, 1), "temp": temp(), "memFree": m["MemAvailable"],
            "memTotal": m["MemTotal"], "disks": [disk(*d) for d in DISKS]}

class H(BaseHTTPRequestHandler):
    timeout = 5
    def do_GET(self):
        if self.path != "/stats":
            return self.send_error(404)
        b = json.dumps(stats()).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)
    def log_message(self, *a):
        pass

threading.Thread(target=sample, daemon=True).start()
ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()
