import firebase_admin
from firebase_admin import auth, firestore, credentials
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from app.config import FIREBASE_CREDENTIALS_PATH

router = APIRouter()

if not firebase_admin._apps:
    cred = credentials.Certificate(FIREBASE_CREDENTIALS_PATH)
    firebase_admin.initialize_app(cred)

db = firestore.client()

class RegisterRequest(BaseModel):
    firebase_token: str   # token from Flutter after Firebase login
    role:           str   # "elder" or "guardian"
    name:           str
    phone:          str
    fcm_token:      str   # device token for push notifications

class LoginRequest(BaseModel):
    firebase_token: str
    fcm_token:      str   # update device token on each login

@router.post("/register")
async def register(request: RegisterRequest):
    """
    After the user signs up via Firebase Auth in Flutter,
    call this to save their profile in Firestore.
    """
    try:
        # Verify the Firebase token is real
        decoded = auth.verify_id_token(request.firebase_token)
        uid   = decoded["uid"]
        email = decoded.get("email", "")
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid Firebase token")

    # Save user profile in Firestore
    db.collection("users").document(uid).set({
        "uid":       uid,
        "email":     email,
        "name":      request.name,
        "phone":     request.phone,
        "role":      request.role,   # "elder" or "guardian"
        "fcm_token": request.fcm_token,
        "created_at": firestore.SERVER_TIMESTAMP,
    })

    return {
        "success": True,
        "uid":     uid,
        "role":    request.role,
        "message": f"Registered as {request.role} successfully"
    }

@router.post("/login")
async def login(request: LoginRequest):
    """
    On each login, update the FCM token so notifications go to
    the user's current device.
    """
    try:
        decoded = auth.verify_id_token(request.firebase_token)
        uid = decoded["uid"]
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid Firebase token")

    # Update FCM token in Firestore
    db.collection("users").document(uid).update({
        "fcm_token": request.fcm_token
    })

    user_doc = db.collection("users").document(uid).get()
    user_data = user_doc.to_dict()

    return {
        "success": True,
        "uid":     uid,
        "name":    user_data.get("name"),
        "role":    user_data.get("role"),
    }
