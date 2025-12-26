from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import json, os, time, uuid

app = FastAPI(title="Notification Service", version="1.0")

BASE = os.path.dirname(__file__)
STORE = os.path.join(BASE, "notifications.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

# Load DB
if os.path.exists(STORE):
    try:
        NOTIFY = json.load(open(STORE, "r", encoding="utf-8"))
    except:
        NOTIFY = []
else:
    NOTIFY = []

def save():
    json.dump(NOTIFY, open(STORE, "w", encoding="utf-8"), indent=2)

def log(msg):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write("[notify] " + msg + "\n")
    except:
        pass

class Alert(BaseModel):
    type: str
    message: str
    module: str = "system"
    level: str = "info" # info, warning, error

@app.get("/")
def root():
    return {"status": "Notifications running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/list")
def list_notifications():
    return NOTIFY[-50:]  # last 50

@app.post("/send")
def send(alert: Alert):
    entry = {
        "id": str(uuid.uuid4()),
        "timestamp": int(time.time()),
        "type": alert.type,
        "message": alert.message,
        "module": alert.module,
        "level": alert.level,
    }
    NOTIFY.append(entry)
    save()
    log(f"{alert.level.upper()} {alert.module}: {alert.message}")
    return entry

# INTERNAL: module offline ping
@app.post("/module-offline/{module}")
def module_offline(module: str):
    msg = f"Module '{module}' is offline."
    entry = {
        "id": str(uuid.uuid4()),
        "timestamp": int(time.time()),
        "type": "health",
        "module": module,
        "level": "error",
        "message": msg,
    }
    NOTIFY.append(entry)
    save()
    log(msg)
    return entry