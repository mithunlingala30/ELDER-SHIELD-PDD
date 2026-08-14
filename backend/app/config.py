# ============================================================
#  ElderShield — Configuration & Local Machine Learning Models
# ============================================================
import os
try:
    from dotenv import load_dotenv
    load_dotenv(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".env"))
except ImportError:
    pass

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ----------------------------------------------------------
# 1. LOCAL MACHINE LEARNING MODEL ARTIFACTS
# ----------------------------------------------------------
SMS_MODEL_PATH = os.path.join(BASE_DIR, "app", "models", "sms_classifier.joblib")
URL_MODEL_PATH = os.path.join(BASE_DIR, "app", "models", "url_classifier.joblib")

# ----------------------------------------------------------
# 2. FIREBASE CONFIG & RENDER SECRETS SUPPORT
# ----------------------------------------------------------
# Supports:
# a) Local file: backend/firebase-credentials.json
# b) Render Secret File: /etc/secrets/firebase-credentials.json
# c) Environment Variable FIREBASE_CREDENTIALS_PATH
# d) Environment Variable FIREBASE_CREDENTIALS_JSON (raw json string)
RENDER_SECRET_PATH = "/etc/secrets/firebase-credentials.json"
DEFAULT_LOCAL_PATH = os.path.join(BASE_DIR, "firebase-credentials.json")

if os.path.exists(RENDER_SECRET_PATH):
    FIREBASE_CREDENTIALS_PATH = RENDER_SECRET_PATH
else:
    FIREBASE_CREDENTIALS_PATH = os.environ.get("FIREBASE_CREDENTIALS_PATH", DEFAULT_LOCAL_PATH)

FIREBASE_CREDENTIALS_JSON = os.environ.get("FIREBASE_CREDENTIALS_JSON", "")
FIREBASE_DATABASE_URL = os.environ.get(
    "FIREBASE_DATABASE_URL",
    "https://elder-f9289-default-rtdb.asia-southeast1.firebasedatabase.app"
)

# ----------------------------------------------------------
# 3. APP SECRET KEY
# ----------------------------------------------------------
SECRET_KEY = os.environ.get("SECRET_KEY", "elderShield@2026_secure_key_!92")
