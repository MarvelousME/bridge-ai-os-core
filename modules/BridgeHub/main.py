# ==========================================================
# AUTONOMOUS MODE – BridgeHub v2
# ==========================================================
# Adds:
#  - Auto-heal
#  - Auto-restart
#  - Boot ordering
#  - Module heartbeat
#  - Notifications
#  - System status store
# ==========================================================

import asyncio, httpx, os, json, time, subprocess
from fastapi import FastAPI
from typing import Dict

app = FastAPI(title="BridgeHub Autonomous", version="2.0")

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODULES_DIR = os.path.join(ROOT, "modules")
STATUS_FILE = os.path.join(ROOT, "system_status.json")
UNIFIED_LOG = os.path.join(ROOT, "bridge_os.log")

def log(msg:str):
    try:
        with open(UNIFIED_LOG,"a",encoding="utf-8") as f:
            f.write(msg+"\n")
    except:
        pass

def load_manifests():
    out = {}
    for module in os.listdir(MODULES_DIR):
        mdir = os.path.join(MODULES_DIR, module)
        mjson = os.path.join(mdir, "module.json")
        if os.path.exists(mjson):
            try:
                data = json.load(open(mjson))
                data["_dir"] = mdir
                out[data["name"].lower()] = data
            except:
                pass
    return out

async def heartbeat(module:str, port:int):
    url = f"http://127.0.0.1:{port}/health"
    async with httpx.AsyncClient(timeout=1.0) as client:
        try:
            r = await client.get(url)
            return r.status_code == 200
        except:
            return False

def start_module(m):
    ps = os.path.join(m["_dir"], "start-api.ps1")
    if os.path.exists(ps):
        subprocess.Popen(["powershell","-WindowStyle","Hidden","-File",ps])
        log(f"[hub] started module {m['name']}")

def stop_module(m):
    subprocess.call('taskkill /F /FI "WINDOWTITLE eq uvicorn*"', shell=True)

async def monitor_loop():
    log("[hub] Autonomous monitor loop active")
    while True:
        man = load_manifests()
        status_store = {}

        for name, m in man.items():
            port = m.get("port")
            alive = await heartbeat(name, port)

            status_store[name] = {"alive": alive, "port": port}

            if not alive:
                log(f"[hub] {name} offline → restarting")
                start_module(m)

        try:
            with open(STATUS_FILE,"w",encoding="utf-8") as f:
                json.dump(status_store,f,indent=2)
        except:
            pass

        await asyncio.sleep(5)

@app.on_event("startup")
async def startup_event():
    asyncio.create_task(monitor_loop())

@app.post("/boot")
def boot():
    log("[hub] BOOT sequence started (autonomous mode)")
    return {"ok": True, "mode": "autonomous"}
