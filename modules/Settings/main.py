from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import os, json, hashlib, uuid, typing

app = FastAPI(title="Settings API", version="1.0")

BASE = os.path.dirname(__file__)
DATA_FILE = os.path.join(BASE, "settings.json")
ADMINS_FILE = os.path.join(BASE, "admins.json")

# default config
DEFAULT = {
    "site_name": "Bridge AI OS",
    "theme": "dark",
    "features": {
        "payments": True,
        "users": True,
        "content": True,
        "ai": True,
        "compute": True
    },
    "ui": {
        "theme_options": ["dark","light","midnight"],
        "logo": ""
    }
}

def load_data(path, default):
    if os.path.exists(path):
        try:
            with open(path, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            return default
    else:
        return default

def save_data(path, obj):
    try:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(obj, f, indent=2)
    except Exception:
        pass

# admin helpers (very simple - uses sha256)
def hash_pw(pw: str):
    return hashlib.sha256(pw.encode("utf-8")).hexdigest()

def ensure_admin_store():
    if not os.path.exists(ADMINS_FILE):
        save_data(ADMINS_FILE, {})

ensure_admin_store()

CONFIG = load_data(DATA_FILE, DEFAULT)
ADMINS = load_data(ADMINS_FILE, {})

class ConfigUpdate(BaseModel):
    site_name: typing.Optional[str]
    theme: typing.Optional[str]
    features: typing.Optional[dict]
    ui: typing.Optional[dict]

class AdminCreate(BaseModel):
    username: str
    password: str
    role: typing.Optional[str] = "admin"

@app.get("/")
async def root():
    return {"status": "Settings running"}

@app.get("/health")
async def health():
    return {"ok": True}

@app.get("/config")
async def get_config():
    return CONFIG

@app.post("/config")
async def set_config(c: ConfigUpdate):
    # shallow merge
    if c.site_name is not None:
        CONFIG["site_name"] = c.site_name
    if c.theme is not None:
        CONFIG["theme"] = c.theme
    if c.features is not None:
        CONFIG["features"].update(c.features)
    if c.ui is not None:
        CONFIG["ui"].update(c.ui)
    save_data(DATA_FILE, CONFIG)
    return {"ok": True, "config": CONFIG}

@app.get("/themes")
async def list_themes():
    return CONFIG.get("ui", {}).get("theme_options", [])

@app.post("/toggle/{feature}")
async def toggle_feature(feature: str):
    if feature not in CONFIG["features"]:
        raise HTTPException(status_code=404, detail="feature not found")
    CONFIG["features"][feature] = not CONFIG["features"][feature]
    save_data(DATA_FILE, CONFIG)
    return {"ok": True, "feature": feature, "enabled": CONFIG["features"][feature]}

@app.get("/admins")
async def list_admins():
    # return usernames and roles (not passwords)
    return {k: {"role": v.get("role")} for k, v in ADMINS.items()}

@app.post("/admin/create")
async def create_admin(a: AdminCreate):
    ensure_admin_store()
    if a.username in ADMINS:
        raise HTTPException(status_code=409, detail="username exists")
    uid = str(uuid.uuid4())
    ADMINS[a.username] = {"id": uid, "username": a.username, "password": hash_pw(a.password), "role": a.role}
    save_data(ADMINS_FILE, ADMINS)
    return {"ok": True, "user": {"id": uid, "username": a.username, "role": a.role}}

@app.post("/admin/auth")
async def auth_admin(payload: dict):
    # payload: {"username":"", "password":""}
    u = payload.get("username")
    p = payload.get("password")
    if not u or not p:
        raise HTTPException(status_code=400, detail="username+password required")
    if u not in ADMINS:
        raise HTTPException(status_code=401, detail="invalid")
    if ADMINS[u]["password"] != hash_pw(p):
        raise HTTPException(status_code=401, detail="invalid")
    return {"ok": True, "user": {"id": ADMINS[u]["id"], "username": u, "role": ADMINS[u]["role"]}}