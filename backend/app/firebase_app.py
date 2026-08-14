"""
ElderShield — Firebase Initialization Helper
Handles local credential files, Render Secret Files, and Render JSON environment variables.
"""

import json
import os
import firebase_admin
from firebase_admin import credentials, firestore, auth, messaging
from app.config import (
    FIREBASE_CREDENTIALS_PATH,
    FIREBASE_CREDENTIALS_JSON,
    FIREBASE_DATABASE_URL,
)

db = None

def init_firebase():
    global db
    if firebase_admin._apps:
        db = firestore.client()
        return db

    cred = None
    # 1. Check if raw JSON string is passed via Environment Variable (Render)
    if FIREBASE_CREDENTIALS_JSON.strip():
        try:
            cert_dict = json.loads(FIREBASE_CREDENTIALS_JSON)
            cred = credentials.Certificate(cert_dict)
            print("[OK] Firebase initialized via FIREBASE_CREDENTIALS_JSON environment variable.")
        except Exception as e:
            print(f"[!] Error parsing FIREBASE_CREDENTIALS_JSON: {e}")

    # 2. Check if file path exists (Local or Render Secret File)
    if cred is None and os.path.exists(FIREBASE_CREDENTIALS_PATH):
        try:
            cred = credentials.Certificate(FIREBASE_CREDENTIALS_PATH)
            print(f"[OK] Firebase initialized via Certificate file: {FIREBASE_CREDENTIALS_PATH}")
        except Exception as e:
            print(f"[!] Error loading Firebase certificate from {FIREBASE_CREDENTIALS_PATH}: {e}")

    # 3. Initialize app or fallback
    if cred is not None:
        try:
            firebase_admin.initialize_app(cred, {
                "databaseURL": FIREBASE_DATABASE_URL
            })
            db = firestore.client()
        except Exception as e:
            print(f"[!] Error initializing Firebase App: {e}")
            db = None
    else:
        print("[!] Warning: Firebase credentials not found. Guardian alerts and auth sync will be disabled.")
        db = None

    return db

# Initialize on import
db = init_firebase()
