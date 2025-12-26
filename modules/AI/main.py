from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import json, os, uuid
from typing import List
import openai

app = FastAPI(title="AI Engine", version="1.0")

BASE = os.path.dirname(__file__)
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))
KB_FILE = os.path.join(BASE, "knowledge.json")

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

# Load Knowledge Base
if os.path.exists(KB_FILE):
    KB = json.load(open(KB_FILE, "r", encoding="utf-8"))
else:
    KB = []

def save_kb():
    json.dump(KB, open(KB_FILE, "w", encoding="utf-8"), indent=2)

class Prompt(BaseModel):
    prompt: str

class Knowledge(BaseModel):
    title: str
    text: str

@app.get("/")
def root():
    return {"status": "AI running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.post("/generate")
def generate(p: Prompt):
    log(f"[ai] generate request: {p.prompt[:40]}")
    try:
        result = openai.chat.completions.create(
            model="gpt-4o-mini",
            messages=[{"role":"user","content":p.prompt}]
        )
        text = result.choices[0].message["content"]
        return {"response": text}
    except Exception as e:
        return {"error": str(e)}

@app.post("/kb/add")
def kb_add(k: Knowledge):
    item = {"id": str(uuid.uuid4()), "title": k.title, "text": k.text}
    KB.append(item)
    save_kb()
    log(f"[ai] KB add {k.title}")
    return item

@app.get("/kb/search")
def kb_search(q: str):
    ql = q.lower()
    res = [i for i in KB if ql in i["text"].lower() or ql in i["title"].lower()]
    return res[:20]