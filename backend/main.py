from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routes import sms, links, guardian, sos, auth

app = FastAPI(
    title="ElderShield API",
    description="Backend for ElderShield - Cybersecurity app for senior citizens",
    version="1.0.0"
)

# Allow Flutter app to connect to this backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# All the feature routes
app.include_router(auth.router,     prefix="/auth",     tags=["Authentication"])
app.include_router(sms.router,      prefix="/sms",      tags=["SMS Scanner"])
app.include_router(links.router,    prefix="/links",    tags=["Link Scanner"])
app.include_router(guardian.router, prefix="/guardian", tags=["Guardian"])
app.include_router(sos.router,      prefix="/sos",      tags=["SOS"])

@app.get("/")
def root():
    return {"status": "ElderShield backend is running"}
