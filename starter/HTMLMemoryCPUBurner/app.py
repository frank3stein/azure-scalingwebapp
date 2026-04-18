from fastapi import FastAPI
from fastapi.responses import HTMLResponse, RedirectResponse, PlainTextResponse
import threading, multiprocessing as mp, gc, os, signal, atexit
from datetime import datetime

# ------- Config -------
LEAK_MB = int(os.getenv("LEAK_MB", "500"))
EVENT_LIMIT = 200

# ------- State -------
app = FastAPI(title="Leak-on-Click + CPU Burn + Events")
_lock = threading.Lock()
_leaks: list[bytearray] = []
_allocated_mb = 0
_cpu_procs: list[mp.Process] = []
_events: list[str] = []  # page-visible event log

# ------- Helpers -------
def _is_main() -> bool:
    return mp.current_process().name == "MainProcess"

def ts() -> str:
    return datetime.now().strftime("%Y-%m-%d %H:%M:%S")

def log_event(msg: str):
    line = f"[{ts()}] {msg}"
    with _lock:
        _events.append(line)
        if len(_events) > EVENT_LIMIT:
            del _events[: len(_events) - EVENT_LIMIT]
    print(line, flush=True)  # goes to Docker/ACI logs

def _commit_pages(b: bytearray):
    step = 4096
    for i in range(0, len(b), step):
        b[i] = 1

def _cpu_burn():
    # Child process: keep signal handling simple (don't run parent cleanup)
    try:
        signal.signal(signal.SIGTERM, signal.SIG_DFL)
    except Exception:
        pass
    x = 0.0
    while True:
        x = (x + 1.000001) * 0.999999
        if x > 1e9:
            x = 0.0

def _stop_all_cpu():
    if not _is_main():
        return
    global _cpu_procs
    for p in _cpu_procs:
        try:
            if p.is_alive():
                p.terminate()
                p.join(timeout=1)
        except AssertionError:
            # Happens if called from non-parent context; ignore defensively
            pass
    _cpu_procs = []

def _status_html():
    burners = sum(1 for p in _cpu_procs if p.is_alive()) if _is_main() else 0
    with _lock:
        ev_html = "\n".join(_events[-EVENT_LIMIT:])
    return f"""
<!doctype html>
<html>
<head>
  <meta charset="utf-8"/>
  <title>Leak + CPU + Events</title>
  <style>
    body {{ font-family: system-ui, sans-serif; margin: 2rem; }}
    .card {{ max-width: 760px; padding: 1rem 1.25rem; border: 1px solid #ddd; border-radius: 12px; }}
    .row {{ margin: .6rem 0; }}
    button {{ padding: .6rem 1rem; border-radius: 10px; border: 1px solid #999; cursor: pointer; }}
    .leak {{ background: #fff; }}
    .reset {{ background: #fbeaea; margin-left: .5rem; }}
    .cpu {{ background: #eef5ff; margin-left: .5rem; }}
    .stat {{ font-weight: 600; }}
    pre.log {{ background:#0b1020; color:#e6e6e6; padding:12px; border-radius:10px; height:240px; overflow:auto; }}
    small, a {{ color: #555; }}
  </style>
</head>
<body>
  <div class="card">
    <h2>Leak-on-Click + CPU Burn</h2>

    <h3>Memory controls</h3>
    <div class="row">Each click leaks <span class="stat">{LEAK_MB} MB</span>.</div>
    <div class="row">Currently allocated: <span class="stat">{_allocated_mb} MB</span></div>
    <form class="row" action="/leak" method="post" style="display:inline;">
      <button class="leak" type="submit">Leak {LEAK_MB} MB</button>
    </form>
    <form class="row" action="/reset" method="post" style="display:inline;">
      <button class="reset" type="submit">Reset memory</button>
    </form>

    <h3 style="margin-top:1.25rem;">CPU controls</h3>
    <div class="row">Active CPU burners: <span class="stat">{burners}</span></div>
    <form class="row" action="/cpu/add" method="post" style="display:inline;">
      <button class="cpu" type="submit">Add 1 CPU burner</button>
    </form>
    <form class="row" action="/cpu/reset" method="post" style="display:inline;">
      <button class="reset" type="submit">Reset CPU</button>
    </form>

    <h3 style="margin-top:1.25rem;">Events</h3>
    <pre class="log" id="log">{ev_html}</pre>
    <div class="row"><small>Health: <a href="/healthz">/healthz</a></small></div>
  </div>
  <script>
    const log = document.getElementById('log');
    if (log) log.scrollTop = log.scrollHeight;
  </script>
</body>
</html>
"""

# ------- Routes -------
@app.get("/", response_class=HTMLResponse)
def index():
    return _status_html()

@app.get("/healthz", response_class=PlainTextResponse)
def health():
    return "ok"

@app.post("/leak")
def leak():
    global _allocated_mb
    chunk_bytes = LEAK_MB * 1024 * 1024
    with _lock:
        block = bytearray(chunk_bytes)
        _commit_pages(block)
        _leaks.append(block)
        _allocated_mb += LEAK_MB
        cur = _allocated_mb
    log_event(f"Leak button pressed: +{LEAK_MB} MB (total={cur} MB)")
    return RedirectResponse(url="/", status_code=303)

@app.post("/reset")
def reset():
    global _allocated_mb
    with _lock:
        _leaks.clear()
        _allocated_mb = 0
    gc.collect()
    log_event("Reset memory: freed all allocations (total=0 MB)")
    return RedirectResponse(url="/", status_code=303)

@app.post("/cpu/add")
def cpu_add():
    # Spawn a new burner (child won't run parent cleanup)
    p = mp.Process(target=_cpu_burn, daemon=True)
    p.start()
    _cpu_procs.append(p)
    alive = sum(1 for pr in _cpu_procs if pr.is_alive())
    log_event(f"CPU button pressed: added 1 burner (active={alive})")
    return RedirectResponse(url="/", status_code=303)

@app.post("/cpu/reset")
def cpu_reset():
    _stop_all_cpu()
    log_event("CPU reset: stopped all burners (active=0)")
    return RedirectResponse(url="/", status_code=303)

# ------- Cleanup on exit (main process only) -------
def _graceful_shutdown(*_):
    if not _is_main():
        return
    log_event("Shutting down: stopping CPU burners and freeing memory")
    _stop_all_cpu()
    _leaks.clear()
    gc.collect()

if _is_main():
    atexit.register(_graceful_shutdown)
    try:
        signal.signal(signal.SIGTERM, _graceful_shutdown)
    except Exception:
        pass

