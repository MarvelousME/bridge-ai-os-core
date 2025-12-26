from fastapi import APIRouter
router = APIRouter()

@router.get("/")
def root():
    return {"module": "Payments", "status": "online"}

@router.get("/health")
def health():
    return {"module": "Payments", "health": "ok"}
