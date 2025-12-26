from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import os, json, httpx

app = FastAPI(title="Search / Indexer API", version="1.0")

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MODULES = {
    "users": 8101,
    "content": 8102,
    "payments": 8100,
    "storage": 8110,
    "ai": 8103,
}
UNIFIED_LOG = os.path.join(ROOT, "bridge_os.log")

def log(msg):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

@app.get("/")
def root():
    return {"status": "Search / Indexer running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/query/{q}")
async def search(q: str):
    q = q.lower()
    out = []

    async with httpx.AsyncClient() as client:
        # USERS
        try:
            u = await client.get("http://127.0.0.1:8101/verify/" + q)
            out.append({"module": "Users", "match": u.json()})
        except:
            pass

        # CONTENT
        try:
            c = await client.get("http://127.0.0.1:8102/search/" + q)
            out.append({"module": "Content", "match": c.json()})
        except:
            pass

        # STORAGE list
        try:
            s = await client.get("http://127.0.0.1:8110/list")
            files = s.json()
            matched = [f for f in files if q in f["id"].lower()]
            out.append({"module": "Storage", "match": matched})
        except:
            pass

    log(f"[search] '{q}' -> {len(out)} results")
    return out