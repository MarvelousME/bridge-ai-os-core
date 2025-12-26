from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uuid, json, os, asyncio, time
from typing import Dict

app = FastAPI(title="Compute Engine", version="1.0")

BASE = os.path.dirname(__file__)
TASKS_FILE = os.path.join(BASE, "tasks.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

# ---------------------------
# Unified logging
# ---------------------------
def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# ---------------------------
# Load tasks DB
# ---------------------------
if os.path.exists(TASKS_FILE):
    try:
        TASKS = json.load(open(TASKS_FILE, "r", encoding="utf-8"))
    except:
        TASKS = {}
else:
    TASKS = {}

def save():
    json.dump(TASKS, open(TASKS_FILE, "w", encoding="utf-8"), indent=2)

# ---------------------------
# Task schema
# ---------------------------
class TaskCreate(BaseModel):
    name: str
    payload: dict = {}

@app.get("/")
def root():
    return {"status": "Compute running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/tasks")
def list_tasks():
    return list(TASKS.values())

@app.post("/run")
def run_task(t: TaskCreate):
    tid = str(uuid.uuid4())
    TASKS[tid] = {
        "id": tid,
        "name": t.name,
        "payload": t.payload,
        "status": "queued",
        "created": time.time()
    }
    save()
    log(f"[compute] queued {t.name} ({tid})")
    return TASKS[tid]

# ---------------------------
# Background worker
# ---------------------------
async def worker_loop():
    while True:
        for tid, t in TASKS.items():
            if t["status"] == "queued":
                t["status"] = "running"
                save()
                log(f"[compute] running {t['name']} ({tid})")

                # simulate processing
                await asyncio.sleep(2)

                t["status"] = "done"
                save()
                log(f"[compute] done {t['name']} ({tid})")
        await asyncio.sleep(1)

@app.on_event("startup")
async def startup_event():
    asyncio.create_task(worker_loop())
    log("[compute] worker started")