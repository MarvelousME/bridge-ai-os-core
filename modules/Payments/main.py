from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uuid, json, os
from typing import Dict

app = FastAPI(title="Payments API", version="1.1")

BASE = os.path.dirname(__file__)
WALLETS_FILE = os.path.join(BASE, "wallets.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# Load wallets
if os.path.exists(WALLETS_FILE):
    try:
        WALLETS = json.load(open(WALLETS_FILE, "r", encoding="utf-8"))
    except:
        WALLETS = {}
else:
    WALLETS = {}

def save_wallets():
    json.dump(WALLETS, open(WALLETS_FILE, "w", encoding="utf-8"), indent=2)

class CreateWallet(BaseModel):
    owner: str

@app.get("/")
def root():
    return {"status": "Payments running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/wallets")
def list_wallets():
    return list(WALLETS.values())

@app.post("/wallets")
def create_wallet(w: CreateWallet):
    wid = str(uuid.uuid4())
    WALLETS[wid] = {"id": wid, "owner": w.owner, "balance": 0}
    save_wallets()
    log(f"[wallet] created {wid} owner={w.owner}")
    return WALLETS[wid]

class ModifyBalance(BaseModel):
    amount: float
    description: str = ""

@app.post("/wallets/{wid}/credit")
def credit(wid: str, req: ModifyBalance):
    if wid not in WALLETS:
        raise HTTPException(404, "wallet not found")
    WALLETS[wid]["balance"] += req.amount
    save_wallets()
    log(f"[credit] {wid} +{req.amount} {req.description}")
    return WALLETS[wid]

@app.post("/wallets/{wid}/debit")
def debit(wid: str, req: ModifyBalance):
    if wid not in WALLETS:
        raise HTTPException(404, "wallet not found")
    WALLETS[wid]["balance"] -= req.amount
    save_wallets()
    log(f"[debit] {wid} -{req.amount} {req.description}")
    return WALLETS[wid]