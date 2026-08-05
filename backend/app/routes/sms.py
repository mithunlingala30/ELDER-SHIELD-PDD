from fastapi import APIRouter
from pydantic import BaseModel

router = APIRouter()

class SMSRequest(BaseModel):
    sender: str
    message: str
    elder_uid: str

# ── Keyword lists ─────────────────────────────────────────────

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

# ── Trusted sender prefixes ───────────────────────────────────
TRUSTED_SENDERS = [
    "AD-", "BZ-", "JD-", "CP-", "AM-",
]

# ── These look trusted but are commonly spoofed ───────────────
SPOOFED_BANK_SENDERS = [
    "VM-SBI", "VM-HDFC", "VM-ICICI", "VM-AXIS",
    "TM-SBI", "TM-HDFC", "BK-SBI", "BK-HDFC",
]

# ── Score calculator ──────────────────────────────────────────
def calculate_risk_score(sender: str, message: str) -> dict:
    score = 0
    flags = []
    message_lower = message.lower()
    sender_upper = sender.upper()

    # OTP theft — very high risk (+45)
    for kw in OTP_THEFT_KEYWORDS:
        if kw in message_lower:
            score += 45
            flags.append("OTP theft attempt")
            break

    # Bank impersonation (+35)
    for kw in BANK_IMPERSONATION_KEYWORDS:
        if kw in message_lower:
            score += 35
            flags.append("Bank impersonation")
            break

    # Urgency pressure (+20)
    urgency_count = sum(1 for kw in URGENCY_KEYWORDS if kw in message_lower)
    if urgency_count >= 2:
        score += 20
        flags.append("Multiple urgency tactics")
    elif urgency_count == 1:
        score += 12
        flags.append("Urgency pressure tactic")

    # Fraud call number (+20)
    for kw in CALL_FRAUD_KEYWORDS:
        if kw in message_lower:
            score += 20
            flags.append("Suspicious phone number")
            break

    # Phishing link (+20)
    for kw in PHISHING_LINK_PATTERNS:
        if kw in message_lower:
            score += 20
            flags.append("Suspicious link detected")
            break

    # Prize scam (+25)
    for kw in PRIZE_SCAM_KEYWORDS:
        if kw in message_lower:
            score += 25
            flags.append("Prize scam pattern")
            break

    # Asking for personal info (+15)
    for kw in PERSONAL_INFO_KEYWORDS:
        if kw in message_lower:
            score += 15
            flags.append("Requesting personal information")
            break

    # Spoofed bank sender — looks official but commonly faked (+10)
    sender_spoofed = any(sender_upper.startswith(s) for s in SPOOFED_BANK_SENDERS)
    if sender_spoofed and score > 30:
        score += 10
        flags.append("Spoofed bank sender ID")

    # Unknown / numeric sender (+8)
    sender_trusted = any(sender_upper.startswith(p) for p in TRUSTED_SENDERS)
    sender_is_number = sender.replace("+", "").replace(" ", "").isdigit()
    if not sender_trusted and not sender_spoofed and sender_is_number:
        score += 8
        flags.append("Unknown numeric sender")

    score = min(score, 100)

    if score >= 70:
        risk_level = "HIGH"
    elif score >= 40:
        risk_level = "SUSPICIOUS"
    else:
        risk_level = "SAFE"

    return {
        "risk_score": score,
        "risk_level": risk_level,
        "flags": flags,
        "sender_verified": sender_trusted,
    }

def get_recommendation(risk_level: str) -> str:
    return {
        "HIGH":       "Do NOT share OTP or click any link. This is a scam. Your guardian has been alerted.",
        "SUSPICIOUS": "Be careful with this message. Do not click links or share personal info.",
        "SAFE":       "This message appears safe.",
    }[risk_level]

# ── Endpoint ──────────────────────────────────────────────────
@router.post("/scan")
async def scan_sms(request: SMSRequest):
    result = calculate_risk_score(request.sender, request.message)
    return {
        "sender":           request.sender,
        "risk_score":       result["risk_score"],
        "risk_level":       result["risk_level"],
        "flags":            result["flags"],
        "sender_verified":  result["sender_verified"],
        "recommendation":   get_recommendation(result["risk_level"]),
    }
