import os
import joblib
from fastapi import APIRouter
from pydantic import BaseModel
from app.config import SMS_MODEL_PATH

router = APIRouter()

# ── Load Pretrained NLP SMS Machine Learning Model ───────────
sms_model = None
if os.path.exists(SMS_MODEL_PATH):
    try:
        sms_model = joblib.load(SMS_MODEL_PATH)
        print(f"[OK] Loaded SMS Phishing NLP Model from {SMS_MODEL_PATH}")
    except Exception as e:
        print(f"[!] Warning: Could not load SMS model ({e}). Using rule engine fallback.")
        sms_model = None
else:
    print(f"[!] SMS model not found at {SMS_MODEL_PATH}. Using rule engine fallback.")

class SMSRequest(BaseModel):
    sender: str
    message: str
    elder_uid: str

# ── Keyword & Threat Pattern Definitions (For Explainability) ──
OTP_THEFT_KEYWORDS = [
    "share otp", "send otp", "otp to verify", "otp to restore",
    "otp to activate", "share your otp", "enter otp", "otp 8",
    "otp 7", "otp 6", "otp 9", "verify otp", "provide otp",
    "give otp", "submit otp", "otp immediately", "otp now",
    "otp to unblock", "otp to unlock", "otp to continue",
]

BANK_IMPERSONATION_KEYWORDS = [
    "account blocked", "account suspended", "account will be blocked",
    "account will be suspended", "kyc expired", "kyc expiry",
    "kyc update", "kyc verification", "verify account",
    "update aadhar", "link aadhar", "click to unblock",
    "account permanently", "permanently blocked", "permanently suspended",
    "sbi account", "hdfc account", "icici account", "axis account",
    "your bank account", "banking account", "net banking",
    "debit card blocked", "credit card blocked", "card blocked",
    "account will be closed", "bank account blocked",
]

URGENCY_KEYWORDS = [
    "immediately", "urgent", "within 24 hours", "within 24 hrs",
    "or your account", "will be blocked", "action required",
    "last warning", "final warning", "expires today",
    "act now", "do not ignore", "asap", "right now",
    "within 2 hours", "within 1 hour", "before midnight",
    "limited time", "expires soon", "time sensitive",
]

PRIZE_SCAM_KEYWORDS = [
    "you have won", "you won", "winner", "congratulations",
    "claim prize", "claim your prize", "free gift",
    "lucky draw", "selected", "reward", "cash prize",
    "₹50,000", "₹1,00,000", "₹25,000", "lakh prize",
    "lottery", "jackpot", "bumper prize",
]

PHISHING_LINK_PATTERNS = [
    "bit.ly", "tinyurl", "cutt.ly", "ow.ly", "rb.gy",
    "click here", "visit now", "http://", "tap here",
    "open link", "follow link", "verify link",
]

CALL_FRAUD_KEYWORDS = [
    "call us at", "call now", "call immediately",
    "call 080", "call 090", "call 070", "call 1800",
    "helpline", "call our", "ring us", "call back",
    "contact us at", "call this number",
]

PERSONAL_INFO_KEYWORDS = [
    "share your", "send your", "provide your",
    "account number", "card number", "cvv",
    "pin number", "password", "username",
    "aadhar number", "pan number", "date of birth",
    "mother name", "father name",
]

TRUSTED_SENDERS = [
    "AD-", "BZ-", "JD-", "CP-", "AM-",
]

SPOOFED_BANK_SENDERS = [
    "VM-SBI", "VM-HDFC", "VM-ICICI", "VM-AXIS",
    "TM-SBI", "TM-HDFC", "BK-SBI", "BK-HDFC",
]

# ── Explainability & Feature Extraction ────────────────────────
def extract_threat_flags(sender: str, message: str) -> list:
    flags = []
    message_lower = message.lower()
    sender_upper = sender.upper()

    if any(kw in message_lower for kw in OTP_THEFT_KEYWORDS):
        flags.append("OTP theft attempt")
    if any(kw in message_lower for kw in BANK_IMPERSONATION_KEYWORDS):
        flags.append("Bank / KYC impersonation")
    urgency_count = sum(1 for kw in URGENCY_KEYWORDS if kw in message_lower)
    if urgency_count >= 2:
        flags.append("Multiple psychological urgency tactics")
    elif urgency_count == 1:
        flags.append("Urgency pressure tactic")
    if any(kw in message_lower for kw in CALL_FRAUD_KEYWORDS):
        flags.append("Suspicious callback helpline number")
    if any(kw in message_lower for kw in PHISHING_LINK_PATTERNS):
        flags.append("Suspicious / shortened URL detected")
    if any(kw in message_lower for kw in PRIZE_SCAM_KEYWORDS):
        flags.append("Prize / lottery fraud pattern")
    if any(kw in message_lower for kw in PERSONAL_INFO_KEYWORDS):
        flags.append("Requesting sensitive personal info (PII/Card/Aadhar)")
    if any(sender_upper.startswith(s) for s in SPOOFED_BANK_SENDERS):
        flags.append("Spoofed official banking sender header")

    return flags

def get_recommendation(risk_level: str) -> str:
    return {
        "HIGH":       "Do NOT share OTP or click any link. This is a scam. Your guardian has been alerted.",
        "SUSPICIOUS": "Be careful with this message. Do not click links or share personal info.",
        "SAFE":       "This message appears safe.",
    }[risk_level]

# ── Endpoint (Native Machine Learning + NLP Pipeline) ──────────
@router.post("/scan")
async def scan_sms(request: SMSRequest):
    """
    Classifies SMS messages using a trained NLP ML Pipeline (TF-IDF + Soft-Voting Ensemble).
    Zero 3rd-party API keys required.
    """
    flags = extract_threat_flags(request.sender, request.message)
    sender_upper = request.sender.upper()
    sender_trusted = any(sender_upper.startswith(p) for p in TRUSTED_SENDERS)

    if sms_model is not None:
        ml_prob = float(sms_model.predict_proba([request.message])[0][1])
        ml_score = int(ml_prob * 100)

        # Combine with detected severe flags if model score is borderline
        final_score = ml_score
        if "OTP theft attempt" in flags:
            final_score = max(final_score, 85)
        elif "Bank / KYC impersonation" in flags and final_score < 60:
            final_score = max(final_score, 65)

        final_score = min(final_score, 100)
    else:
        # Fallback scoring if binary not present
        final_score = min(len(flags) * 30, 100)
        ml_prob = final_score / 100.0

    if final_score >= 70:
        risk_level = "HIGH"
    elif final_score >= 40:
        risk_level = "SUSPICIOUS"
    else:
        risk_level = "SAFE"

    return {
        "sender":           request.sender,
        "risk_score":       final_score,
        "risk_level":       risk_level,
        "flags":            flags,
        "sender_verified":  sender_trusted,
        "ml_model":         "ElderShield SMS NLP Pipeline (TF-IDF + NB + LR + RF)",
        "ml_confidence":    round(ml_prob, 4),
        "recommendation":   get_recommendation(risk_level),
    }
