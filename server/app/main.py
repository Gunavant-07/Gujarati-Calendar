from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.api.v1.endpoints import router as api_v1_router

app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="Gujarati Panchang & Calendar backend API powered by FastAPI, DivineAPI, and MongoDB.",
    docs_url="/docs",
    redoc_url="/redoc",
)

# Enable CORS for Flutter clients (Android, iOS, Web, Desktop)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include API v1 router
app.include_router(api_v1_router, prefix=settings.API_V1_PREFIX)

@app.get("/", tags=["Root"])
async def root():
    return {
        "message": "Welcome to Gujarati Panchang Calendar API",
        "docs": "/docs",
        "version": settings.APP_VERSION,
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
