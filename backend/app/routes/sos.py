from fastapi import APIRouter
from pydantic import BaseModel
from app.routes.guardian import send_guardian_alert, AlertRequest

router = APIRouter()

class SOSRequest(BaseModel):
    elder_uid: str
    latitude:  float = None   # optional GPS location
    longitude: float = None

@router.post("/trigger")
async def trigger_sos(request: SOSRequest):
    """
    Called when elder presses the big red SOS button.
    Immediately sends emergency push notification to all guardians.
    """
    location_text = ""
    if request.latitude and request.longitude:
        location_text = f" Location: https://maps.google.com/?q={request.latitude},{request.longitude}"

    alert = AlertRequest(
        elder_uid=request.elder_uid,
        alert_type="SOS",
        details=f"Elder pressed SOS emergency button.{location_text}",
        risk_score=100,
    )

    result = await send_guardian_alert(alert)

    return {
        "success": True,
        "message": "SOS sent to all guardians. Help is on the way.",
        "guardians_notified": result.get("notified", []),
    }
