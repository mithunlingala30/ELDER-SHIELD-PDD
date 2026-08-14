import datetime
from firebase_admin import messaging, firestore
from fastapi import APIRouter
from pydantic import BaseModel
from app.firebase_app import db

router = APIRouter()

# ── Input models ─────────────────────────────────────────────
class GuardianInviteRequest(BaseModel):
    elder_uid:    str   # Firebase UID of elder
    guardian_email: str # Guardian's email to invite

class AlertRequest(BaseModel):
    elder_uid:    str   # who the alert is about
    alert_type:   str   # "HIGH_RISK_SMS" | "PHISHING_LINK" | "SOS"
    details:      str   # short description of the threat
    risk_score:   int   # 0-100

class UnlinkGuardianRequest(BaseModel):
    elder_uid: str
    guardian_uid: str

# ── Send push notification to guardian ──────────────────────
async def send_push_notification(guardian_fcm_token: str, title: str, body: str):
    """
    Sends a push notification to the guardian's phone.
    guardian_fcm_token is stored in Firestore when guardian logs in.
    """
    message = messaging.Message(
        notification=messaging.Notification(title=title, body=body),
        token=guardian_fcm_token,
        android=messaging.AndroidConfig(priority="high"),  # wake up phone immediately
    )
    try:
        messaging.send(message)
        return True
    except Exception as e:
        print(f"Push notification failed: {e}")
        return False

# ── API: Invite a guardian ────────────────────────────────────
@router.post("/invite")
async def invite_guardian(request: GuardianInviteRequest):
    """
    Elder invites a guardian by their email.
    Stores the invite in Firestore. Guardian accepts via app.
    """
    invite_data = {
        "elder_uid":      request.elder_uid,
        "guardian_email": request.guardian_email,
        "status":         "pending",   # becomes "accepted" when guardian approves
        "created_at":     datetime.datetime.utcnow().isoformat(),
    }

    db.collection("guardian_invites").add(invite_data)

    return {
        "success": True,
        "message": f"Invite sent to {request.guardian_email}. They need to accept it in the app."
    }

# ── API: Unlink a guardian ────────────────────────────────────
@router.post("/unlink")
async def unlink_guardian(request: UnlinkGuardianRequest):
    """
    Unlinks a guardian from an elder.
    Clears monitoredElderId on guardian and updates elder's guardians list.
    """
    guardian_ref = db.collection("users").doc(request.guardian_uid)
    guardian_doc = guardian_ref.get()

    if guardian_doc.exists:
        guardian_data = guardian_doc.to_dict()
        guardian_email = guardian_data.get("email")
        guardian_ref.update({
            "monitoredElderId": firestore.DELETE_FIELD,
            "monitoredElderName": firestore.DELETE_FIELD,
            "monitoredElderPhone": firestore.DELETE_FIELD,
        })

        if guardian_email:
            invites = db.collection("guardian_invites")\
                        .where("elder_uid", "==", request.elder_uid)\
                        .where("guardian_email", "==", guardian_email)\
                        .stream()
            for inv in invites:
                inv.reference.delete()

    elder_ref = db.collection("users").doc(request.elder_uid)
    elder_doc = elder_ref.get()
    if elder_doc.exists:
        elder_data = elder_doc.to_dict()
        guardians = elder_data.get("guardians", [])
        updated_guardians = [g for g in guardians if g.get("id") != request.guardian_uid]
        updates = {"guardians": updated_guardians}
        if not updated_guardians:
            updates["guardianName"] = firestore.DELETE_FIELD
        elder_ref.update(updates)

    return {"success": True, "message": "Guardian unlinked successfully."}

# ── API: Send alert to guardian ───────────────────────────────
@router.post("/alert")
async def send_guardian_alert(request: AlertRequest):
    """
    Called automatically when a HIGH risk SMS or link is detected.
    Looks up the guardian linked to this elder and notifies them.
    """
    # 1. Find the guardian linked to this elder (from guardian_invites & users collection)
    invites = db.collection("guardian_invites")\
                .where("elder_uid", "==", request.elder_uid)\
                .where("status", "==", "accepted")\
                .stream()

    guardian_emails = [inv.to_dict()["guardian_email"] for inv in invites]

    guardian_users = db.collection("users")\
                       .where("monitoredElderId", "==", request.elder_uid)\
                       .stream()
    for gu in guardian_users:
        email = gu.to_dict().get("email")
        if email and email not in guardian_emails:
            guardian_emails.append(email)

    if not guardian_emails:
        return {"success": False, "message": "No guardian linked to this elder"}


    # 2. Get guardian's FCM token from Firestore
    notified = []
    for email in guardian_emails:
        users = db.collection("users")\
                  .where("email", "==", email)\
                  .stream()

        for user in users:
            user_data = user.to_dict()
            fcm_token = user_data.get("fcm_token")

            if fcm_token:
                # 3. Build notification message
                if request.alert_type == "HIGH_RISK_SMS":
                    title = "⚠️ Scam SMS detected!"
                    body  = f"A high-risk SMS was flagged for your elder. Risk: {request.risk_score}/100"
                elif request.alert_type == "PHISHING_LINK":
                    title = "🔗 Dangerous link detected!"
                    body  = f"Your elder received a phishing link. {request.details}"
                elif request.alert_type == "SOS":
                    title = "🚨 SOS Alert!"
                    body  = "Your elder pressed the emergency SOS button. Please call them immediately."
                else:
                    title = "ElderShield Alert"
                    body  = request.details

                # 4. Send the notification
                await send_push_notification(fcm_token, title, body)

                # 5. Save alert to Firestore so guardian can see history
                db.collection("alerts").add({
                    "elder_uid":    request.elder_uid,
                    "guardian_email": email,
                    "alert_type":   request.alert_type,
                    "details":      request.details,
                    "risk_score":   request.risk_score,
                    "timestamp":    datetime.datetime.utcnow().isoformat(),
                    "read":         False,
                })

                notified.append(email)

    return {
        "success":   True,
        "notified":  notified,
        "message":   f"Alert sent to {len(notified)} guardian(s)"
    }

# ── API: Get alert history ────────────────────────────────────
@router.get("/alerts/{elder_uid}")
async def get_alerts(elder_uid: str):
    """
    Returns all alerts for an elder — shown on guardian's dashboard.
    """
    alerts_ref = db.collection("alerts")\
                   .where("elder_uid", "==", elder_uid)\
                   .stream()

    alerts = [{"id": a.id, **a.to_dict()} for a in alerts_ref]
    alerts.sort(key=lambda x: x["timestamp"], reverse=True)  # newest first

    return {"alerts": alerts, "total": len(alerts)}
