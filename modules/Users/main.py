from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uuid, json, os
from typing import Dict

app = FastAPI(title="Users API", version="1.0")

BASE = os.path.dirname(__file__)
DB_FILE = os.path.join(BASE, "users.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# Load DB
if os.path.exists(DB_FILE):
    try:
        USERS = json.load(open(DB_FILE, "r", encoding="utf-8"))
    except:
        USERS = {}
else:
    USERS = {}

def save():
    json.dump(USERS, open(DB_FILE, "w", encoding="utf-8"), indent=2)

class Register(BaseModel):
    email: str
    name: str
    password: str

class Login(BaseModel):
    email: str
    password: str

@app.get("/")
def root():
    return {"status": "Users running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.post("/register")
def register(r: Register):
    uid = str(uuid.uuid4())
    USERS[uid] = {"id": uid, "email": r.email, "name": r.name, "password": r.password}
    save()
    log(f"[users] registered {uid} {r.email}")
    return USERS[uid]

@app.post("/login")
def login(l: Login):
    for u in USERS.values():
        if u["email"] == l.email and u["password"] == l.password:
            log(f"[users] login success {u['id']}")
            return {"ok": True, "user": u}
    raise HTTPException(401, "invalid credentials")

@app.get("/profile/{uid}")
def profile(uid: str):
    if uid not in USERS:
        raise HTTPException(404, "user not found")
    return USERS[uid]

@app.get("/verify/{email}")
def verify(email: str):
    for u in USERS.values():
        if u["email"] == email:
            return {"exists": True, "id": u["id"]}
    return {"exists": False}