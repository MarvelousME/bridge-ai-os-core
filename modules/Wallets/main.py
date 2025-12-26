from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uuid, json, os
from typing import Dict
import time

app = FastAPI(title="Wallets API", version="1.0")

BASE = os.path.dirname(__file__)
DB_FILE = os.path.join(BASE, "wallets.json")
TX_FILE = os.path.join(BASE, "transactions.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# ---------------------------
# Load databases
# ---------------------------
def load_json(path):
    if os.path.exists(path):
        try:
            return json.load(open(path, "r", encoding="utf-8"))
        except:
            return {}
    return {}

WALLETS = load_json(DB_FILE)
TX = load_json(TX_FILE)

def save():
    json.dump(WALLETS, open(DB_FILE, "w", encoding="utf-8"), indent=2)
    json.dump(TX, open(TX_FILE, "w", encoding="utf-8"), indent=2)

# ---------------------------
# Schemas
# ---------------------------
class WalletCreate(BaseModel):
    owner: str

class Transfer(BaseModel):
    from_wallet: str
    to_wallet: str
    amount: float
    description: str = ""

@app.get("/")
def root():
    return {"status": "Wallets running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/wallets")
def list_wallets():
    return list(WALLETS.values())

@app.post("/wallets")
def create_wallet(w: WalletCreate):
    wid = str(uuid.uuid4())
    WALLETS[wid] = {
        "id": wid,
        "owner": w.owner,
        "balance": 0
    }
    save()
    log(f"[wallets] created {wid} owner={w.owner}")
    return WALLETS[wid]

# ---------------------------
# Transfer between wallets
# ---------------------------
@app.post("/transfer")
def transfer(t: Transfer):
    if t.from_wallet not in WALLETS:
        raise HTTPException(404, "source wallet not found")
    if t.to_wallet not in WALLETS:
        raise HTTPException(404, "destination wallet not found")
    if WALLETS[t.from_wallet]["balance"] < t.amount:
        raise HTTPException(400, "insufficient funds")

    WALLETS[t.from_wallet]["balance"] -= t.amount
    WALLETS[t.to_wallet]["balance"] += t.amount

    tid = str(uuid.uuid4())
    TX[tid] = {
        "id": tid,
        "from": t.from_wallet,
        "to": t.to_wallet,
        "amount": t.amount,
        "description": t.description,
        "timestamp": time.time()
    }

    save()
    log(f"[transfer] {t.from_wallet} → {t.to_wallet} : {t.amount} :: {t.description}")

    return {"ok": True, "tx": TX[tid]}

@app.get("/transactions")
def transactions():
    return list(TX.values())