import httpx
from fastapi import APIRouter
from pydantic import BaseModel
from app.config import (
    GOOGLE_SAFE_BROWSING_API_KEY,
    GOOGLE_SAFE_BROWSING_URL,
    VIRUSTOTAL_API_KEY,
    VIRUSTOTAL_URL,
)
import base64

router = APIRouter()

class LinkRequest(BaseModel):
    url: str        # the link to check
    elder_uid: str  # Firebase user ID

# ── Google Safe Browsing check ───────────────────────────────
async def check_google_safe_browsing(url: str) -> dict:
    """
    Asks Google if this URL is a known phishing/malware site.
    Returns True if the link is dangerous.
    """
    payload = {
        "client": {
            "clientId": "eldershield",
            "clientVersion": "1.0.0"
        },
        "threatInfo": {
            "threatTypes": [
                "MALWARE",
                "SOCIAL_ENGINEERING",   # phishing
                "UNWANTED_SOFTWARE",
                "POTENTIALLY_HARMFUL_APPLICATION"
            ],
            "platformTypes": ["ANY_PLATFORM"],
            "threatEntryTypes": ["URL"],
            "threatEntries": [{"url": url}]
        }
    }

    async with httpx.AsyncClient() as client:
        response = await client.post(
            f"{GOOGLE_SAFE_BROWSING_URL}?key={GOOGLE_SAFE_BROWSING_API_KEY}",
            json=payload
        )
        data = response.json()

    # If Google found a threat, "matches" key will be present
    is_dangerous = "matches" in data and len(data["matches"]) > 0
    threats_found = [m["threatType"] for m in data.get("matches", [])]

    return {
        "is_dangerous": is_dangerous,
        "threats": threats_found,
        "source": "Google Safe Browsing"
    }

# ── VirusTotal check ─────────────────────────────────────────
async def check_virustotal(url: str) -> dict:
    """
    Submits URL to VirusTotal for scanning by 70+ antivirus engines.
    Free tier allows 4 requests/minute.
    """
    # VirusTotal needs the URL encoded in base64
    url_id = base64.urlsafe_b64encode(url.encode()).decode().strip("=")

    headers = {"x-apikey": VIRUSTOTAL_API_KEY}

    async with httpx.AsyncClient() as client:
        response = await client.get(
            f"{VIRUSTOTAL_URL}/{url_id}",
            headers=headers
        )

    if response.status_code == 200:
        data = response.json()
        stats = data["data"]["attributes"]["last_analysis_stats"]
        malicious_count = stats.get("malicious", 0)
        suspicious_count = stats.get("suspicious", 0)

        return {
            "malicious_engines": malicious_count,
            "suspicious_engines": suspicious_count,
            "is_dangerous": malicious_count > 2,  # flagged by more than 2 engines
            "source": "VirusTotal"
        }
    else:
        return {
            "malicious_engines": 0,
            "suspicious_engines": 0,
            "is_dangerous": False,
            "source": "VirusTotal (scan not available)"
        }

# ── API Endpoint ─────────────────────────────────────────────
@router.post("/scan")
async def scan_link(request: LinkRequest):
    """
    Scans a URL using both Google Safe Browsing and VirusTotal.
    Called by Flutter app when elder taps a link or a link is found in an SMS.
    """
    gsb_result = await check_google_safe_browsing(request.url)
    vt_result  = await check_virustotal(request.url)

    # Combine both results — if either flags it, it's dangerous
    is_dangerous = gsb_result["is_dangerous"] or vt_result["is_dangerous"]

    if is_dangerous:
        risk_level = "DANGEROUS"
        message    = "This link is dangerous! Do NOT click or open it."
    elif vt_result["suspicious_engines"] > 0:
        risk_level = "SUSPICIOUS"
        message    = "This link looks suspicious. Avoid clicking it."
    else:
        risk_level = "SAFE"
        message    = "This link appears safe."

    return {
        "url":              request.url,
        "risk_level":       risk_level,
        "message":          message,
        "google_result":    gsb_result,
        "virustotal_result": vt_result,
    }
