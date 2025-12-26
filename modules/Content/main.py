from fastapi import FastAPI, HTTPException, Query
from pydantic import BaseModel
import uuid, json, os
from typing import List, Optional

app = FastAPI(title="Content API", version="1.0")

BASE = os.path.dirname(__file__)
DB_FILE = os.path.join(BASE, "content.json")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# load DB
if os.path.exists(DB_FILE):
    try:
        CONTENT = json.load(open(DB_FILE, "r", encoding="utf-8"))
    except:
        CONTENT = {}
else:
    CONTENT = {}

def save_db():
    try:
        json.dump(CONTENT, open(DB_FILE, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
    except:
        pass

class ItemIn(BaseModel):
    title: str
    body: Optional[str] = ""
    tags: Optional[List[str]] = []
    author: Optional[str] = "anonymous"
    type: Optional[str] = "post"  # post, lesson, media

class ItemOut(ItemIn):
    id: str

@app.get("/")
def root():
    return {"status":"Content running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/items", response_model=List[ItemOut])
def list_items(tag: Optional[str] = Query(None), q: Optional[str] = Query(None), limit: int=100):
    items = list(CONTENT.values())
    if tag:
        items = [i for i in items if tag in (i.get("tags") or [])]
    if q:
        ql = q.lower()
        items = [i for i in items if ql in (i.get("title","").lower() + " " + i.get("body","").lower())]
    items = sorted(items, key=lambda x: x.get("id"), reverse=True)
    return items[:limit]

@app.post("/items", response_model=ItemOut)
def create_item(item: ItemIn):
    iid = str(uuid.uuid4())
    rec = item.dict()
    rec["id"] = iid
    CONTENT[iid] = rec
    save_db()
    log(f"[content] created {iid} author={rec.get('author')}")
    return rec

@app.get("/items/{iid}", response_model=ItemOut)
def get_item(iid: str):
    rec = CONTENT.get(iid)
    if not rec:
        raise HTTPException(404, "item not found")
    return rec

@app.put("/items/{iid}", response_model=ItemOut)
def update_item(iid: str, item: ItemIn):
    if iid not in CONTENT:
        raise HTTPException(404, "item not found")
    rec = item.dict()
    rec["id"] = iid
    CONTENT[iid] = rec
    save_db()
    log(f"[content] updated {iid}")
    return rec

@app.delete("/items/{iid}")
def delete_item(iid: str):
    if iid not in CONTENT:
        raise HTTPException(404, "item not found")
    del CONTENT[iid]
    save_db()
    log(f"[content] deleted {iid}")
    return {"ok": True}

@app.get("/search")
def search(q: str = Query(...), limit: int = 50):
    ql = q.lower()
    res = [i for i in CONTENT.values() if ql in (i.get("title","").lower() + " " + i.get("body","").lower())]
    return res[:limit]