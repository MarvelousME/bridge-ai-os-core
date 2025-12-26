from fastapi import FastAPI, Request, HTTPException
from fastapi.responses import HTMLResponse, JSONResponse, FileResponse, PlainTextResponse
import os, json, httpx, glob, time, subprocess
try:
    import psutil
except Exception:
    psutil = None

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
MODULES_DIR = os.path.join(ROOT, "modules")
UNIFIED_LOG = os.path.join(ROOT, "bridge_os.log")
DASHBOARD = os.path.join(os.path.dirname(__file__), "dashboard.html")
STATE_FILE = os.path.join(os.path.dirname(__file__), "state.json")

app = FastAPI(title="Bridge Gateway v3")

def _ensure_state():
    s = {"auto_restart": True, "pro_metrics": True, "minimal_ui": False}
    try:
        if os.path.exists(STATE_FILE):
            s2 = json.load(open(STATE_FILE,"r",encoding="utf-8"))
            s.update(s2)
        else:
            json.dump(s, open(STATE_FILE,"w",encoding="utf-8"), indent=2)
    except:
        pass
    return s

def save_state(s):
    json.dump(s, open(STATE_FILE,"w",encoding="utf-8"), indent=2)

def load_manifests():
    out = {}
    for mfile in glob.glob(os.path.join(MODULES_DIR, "*", "module.json")):
        try:
            with open(mfile,"r",encoding="utf-8") as f:
                d = json.load(f)
            d["_dir"] = os.path.dirname(mfile)
            out[d["name"].lower()] = d
        except:
            pass
    return out

@app.get("/")
async def dashboard_root():
    return FileResponse(DASHBOARD)

@app.get("/_log")
async def get_log():
    if not os.path.exists(UNIFIED_LOG):
        return PlainTextResponse("", status_code=200)
    with open(UNIFIED_LOG,"r",encoding="utf-8") as f:
        return PlainTextResponse(f.read(), status_code=200)

@app.get("/module/logs/{module}")
async def module_logs(module: str, lines: int = 200):
    # Return last N lines from unified log that mention the module name
    if not os.path.exists(UNIFIED_LOG):
        return {"lines": []}
    out = []
    with open(UNIFIED_LOG,"r",encoding="utf-8") as f:
        for l in f:
            if module.lower() in l.lower():
                out.append(l.rstrip("\n"))
    return {"lines": out[-lines:]}

@app.get("/_modules/status")
async def module_status():
    out = []
    man = load_manifests()
    for name, m in man.items():
        port = m.get("port")
        url = f"http://127.0.0.1:{port}/"
        status = "offline"
        try:
            async with httpx.AsyncClient(timeout=1.0) as client:
                r = await client.get(url)
                if r.status_code == 200:
                    status = "online"
        except httpx.ConnectTimeout:
            status = "slow"
        except:
            status = "offline"
        out.append({"name":m["name"],"port":port,"status":status})
    return out

@app.get("/_modules/metrics")
async def modules_metrics():
    s = _ensure_state()
    pro = s.get("pro_metrics", True)
    man = load_manifests()
    results = []
    for name, m in man.items():
        info = {"name": m["name"], "port": m.get("port")}
        # base health
        try:
            async with httpx.AsyncClient(timeout=1.0) as client:
                r = await client.get(f"http://127.0.0.1:{m.get('port')}/health")
                info["health"] = r.json() if r.status_code==200 else {"ok":False}
        except:
            info["health"] = {"ok": False}
        # pro metrics using psutil if available
        if pro and psutil:
            # find processes that have the module path in cmdline
            patt = m.get("_dir","").lower()
            found = []
            for p in psutil.process_iter(["pid","name","cmdline","create_time","cpu_percent","memory_info"]):
                try:
                    cmd = " ".join(p.info.get("cmdline") or [])
                    if patt and patt in cmd.lower():
                        uptime = time.time() - (p.info.get("create_time") or time.time())
                        mem = p.info.get("memory_info").rss if p.info.get("memory_info") else 0
                        found.append({"pid": p.info.get("pid"), "name": p.info.get("name"), "uptime": int(uptime), "cpu": p.info.get("cpu_percent"), "mem_rss": mem})
                except Exception:
                    pass
            info["processes"] = found
        results.append(info)
    return results

@app.get("/_settings")
async def get_settings():
    return _ensure_state()

@app.post("/_settings")
async def post_settings(payload: dict):
    s = _ensure_state()
    s.update(payload)
    save_state(s)
    return {"ok": True, "state": s}

@app.post("/control/{module}/{action}")
async def control(module: str, action: str):
    m = load_manifests().get(module.lower())
    if not m:
        raise HTTPException(404,"module not found")
    folder = m["_dir"]
    ps = os.path.join(folder, "start-api.ps1") if os.path.exists(os.path.join(folder,"start-api.ps1")) else None

    # start
    if action == "start" and ps:
        # start via powershell detached
        subprocess.Popen(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ps], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, shell=False)
        return {"ok": True, "action": "started"}

    # stop: look for python/uvicorn processes that reference the module folder; otherwise taskkill on python
    if action == "stop":
        killed = []
        if psutil:
            patt = folder.lower()
            for p in psutil.process_iter(["pid","cmdline","name"]):
                try:
                    cmd = " ".join(p.info.get("cmdline") or [])
                    if patt in cmd.lower() or ("uvicorn" in (p.info.get("name") or "").lower()):
                        try:
                            p.kill()
                            killed.append(p.info.get("pid"))
                        except:
                            pass
                except:
                    pass
        else:
            # best-effort fallback: taskkill python
            subprocess.call(['taskkill','/F','/IM','python.exe'], shell=True)
        return {"ok": True, "killed": killed}

    if action == "restart":
        # stop then start
        await control(module, "stop")
        time.sleep(1)
        if ps:
            subprocess.Popen(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ps], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, shell=False)
        return {"ok": True, "action": "restarted"}

    return {"ok": False, "reason": "unknown action"}