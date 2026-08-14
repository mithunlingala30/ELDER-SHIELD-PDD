"""
Verification Test Script for ElderShield Machine Learning Endpoints
"""
import sys
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_sms_scan():
    print("\n--- Testing SMS Machine Learning Endpoint (/sms/scan) ---")
    
    # 1. Scam SMS
    payload_scam = {
        "sender": "VM-SBI",
        "message": "Dear customer, your SBI account is blocked. Share OTP immediately to verify KYC.",
        "elder_uid": "test_elder_123"
    }
    resp_scam = client.post("/sms/scan", json=payload_scam)
    print("Scam SMS Test Status:", resp_scam.status_code)
    print("Response:", resp_scam.json())
    assert resp_scam.status_code == 200
    assert resp_scam.json()["risk_level"] in ["HIGH", "SUSPICIOUS"]

    # 2. Legitimate SMS
    payload_safe = {
        "sender": "AD-AMAZON",
        "message": "Your package with tracking ID 48102948 is out for delivery today with courier Ramesh.",
        "elder_uid": "test_elder_123"
    }
    resp_safe = client.post("/sms/scan", json=payload_safe)
    print("\nSafe SMS Test Status:", resp_safe.status_code)
    print("Response:", resp_safe.json())
    assert resp_safe.status_code == 200
    assert resp_safe.json()["risk_level"] == "SAFE"

def test_url_scan():
    print("\n--- Testing URL Machine Learning Endpoint (/links/scan) ---")
    
    # 1. Phishing URL
    payload_phishing = {
        "url": "http://secure-sbi-login.verify-update-kyc.com/login.php",
        "elder_uid": "test_elder_123"
    }
    resp_phishing = client.post("/links/scan", json=payload_phishing)
    print("Phishing URL Test Status:", resp_phishing.status_code)
    print("Response:", resp_phishing.json())
    assert resp_phishing.status_code == 200
    assert resp_phishing.json()["risk_level"] in ["DANGEROUS", "SUSPICIOUS"]

    # 2. Safe URL
    payload_safe = {
        "url": "https://www.google.com",
        "elder_uid": "test_elder_123"
    }
    resp_safe = client.post("/links/scan", json=payload_safe)
    print("\nSafe URL Test Status:", resp_safe.status_code)
    print("Response:", resp_safe.json())
    assert resp_safe.status_code == 200
    assert resp_safe.json()["risk_level"] == "SAFE"

if __name__ == "__main__":
    test_sms_scan()
    test_url_scan()
    print("\n[SUCCESS] All ML endpoints passed automated verification with 0 external API keys!")
