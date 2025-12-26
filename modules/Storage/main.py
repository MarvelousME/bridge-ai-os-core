from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.responses import FileResponse
import os, uuid, json, time

app = FastAPI(title="Storage API", version="1.0")

BASE = os.path.dirname(__file__)
FILES_DIR = os.path.join(BASE, "files")
UNIFIED_LOG = os.path.abspath(os.path.join(BASE, "..", "..", "bridge_os.log"))

def log(msg: str):
    try:
        with open(UNIFIED_LOG, "a", encoding="utf-8") as f:
            f.write(msg + "\n")
    except:
        pass

@app.get("/")
def root():
    return {"status": "Storage running"}

@app.get("/health")
def health():
    return {"ok": True}

@app.post("/upload")
async def upload(file: UploadFile = File(...)):
    ext = os.path.splitext(file.filename)[1]
    fid = f"{uuid.uuid4()}{ext}"
    path = os.path.join(FILES_DIR, fid)

    with open(path, "wb") as f:
        f.write(await file.read())

    log(f"[storage] uploaded {fid}")
    return {"id": fid, "filename": file.filename, "url": f"/files/{fid}"}

@app.get("/files/{fid}")
def get_file(fid: str):
    path = os.path.join(FILES_DIR, fid)
    if not os.path.exists(path):
        raise HTTPException(404, "file not found")
    return FileResponse(path)

@app.delete("/files/{fid}")
def delete_file(fid: str):
    path = os.path.join(FILES_DIR, fid)
    if not os.path.exists(path):
        raise HTTPException(404, "file not found")
    os.remove(path)
    log(f"[storage] deleted {fid}")
    return {"deleted": fid}

@app.get("/list")
def list_files():
    return [{"id": f, "size": os.path.getsize(os.path.join(FILES_DIR, f))} for f in os.listdir(FILES_DIR)]