# ============================================================
#  ElderShield — Configuration & API Keys
#  Replace every "YOUR_..." value with your actual keys
# ============================================================

# ----------------------------------------------------------
# 1. GOOGLE SAFE BROWSING API KEY
#    Get it at: https://console.cloud.google.com
#    Steps: Create project > Enable Safe Browsing API > Create API Key
# ----------------------------------------------------------
GOOGLE_SAFE_BROWSING_API_KEY = "AIzaSyAttIipAf73TfDQ8rjTkOBuLfSkzgghOsk"

# ----------------------------------------------------------
# 2. VIRUSTOTAL API KEY
#    Get it at: https://www.virustotal.com/gui/join-us
#    Steps: Sign up > Profile icon > API Key
# ----------------------------------------------------------
VIRUSTOTAL_API_KEY = "0a7fb30d28854538d2154e9a7c2a6e38c79ca64930bec6ca7ba8924fd9e4ccef"

# ----------------------------------------------------------
# 3. FIREBASE CONFIG
#    Get it at: https://console.firebase.google.com
#    Steps: Project Settings > Service Accounts > Generate new private key
#    Download the JSON file and put its path below
# ----------------------------------------------------------
FIREBASE_CREDENTIALS_PATH = "firebase-credentials.json"  # path to downloaded JSON file
FIREBASE_DATABASE_URL      = "https://elder-f9289-default-rtdb.asia-southeast1.firebasedatabase.app"

# ----------------------------------------------------------
# 4. APP SECRET KEY (make this a long random string yourself)
#    Used to sign login tokens. Example: "eldershield-super-secret-2026"
# ----------------------------------------------------------
SECRET_KEY = "elderShield@2026_secure_key_!92"

# ----------------------------------------------------------
# API endpoint URLs (do not change these)
# ----------------------------------------------------------
GOOGLE_SAFE_BROWSING_URL = "https://safebrowsing.googleapis.com/v4/threatMatches:find"
VIRUSTOTAL_URL           = "https://www.virustotal.com/api/v3/urls"
