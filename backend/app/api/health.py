from fastapi import APIRouter

router = APIRouter()


@router.get("/health")
def health() -> dict[str, str]:
    """Lightweight health check for local dev and monitoring."""
    return {"status": "ok"}
