"""
=============================================================================
ElderShield — URL & Phishing Link Detection Machine Learning Model
=============================================================================
This script trains a feature-engineered Machine Learning Model to detect
phishing links, malicious URLs, domain typosquatting, and scam portals
WITHOUT requiring third-party API keys (e.g. VirusTotal or Google Safe Browsing).

Outputs:
    backend/app/models/url_classifier.joblib
=============================================================================
"""

import os
import joblib
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier, GradientBoostingClassifier, VotingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, accuracy_score

from app.ml_utils import extract_url_features, URLLexicalClassifier

# ---------------------------------------------------------------------------
# 2. Comprehensive URL Training Dataset
# ---------------------------------------------------------------------------
URL_DATASET = [
    # --- PHISHING / MALICIOUS (Label: 1) ---
    ("http://secure-sbi-login.verify-update-kyc.com/login.php", 1),
    ("http://hdfc-netbanking-portal.account-unlock.cc/signin", 1),
    ("http://192.168.1.105/sbi/otp-verification.html", 1),
    ("https://bit.ly/sbi-kyc-update-immediate", 1),
    ("http://tinyurl.com/free-recharge-5g-jio", 1),
    ("http://icici-bank-security-alert.xyz/verify-account", 1),
    ("http://axis-card-reward-points.top/claim-now.php", 1),
    ("http://pm-kisan-75000-cash-bonus.work/apply", 1),
    ("http://cutt.ly/tax-refund-claim-2026", 1),
    ("http://ow.ly/free-iphone-15-winner", 1),
    ("http://rb.gy/sbi-online-banking-pass", 1),
    ("http://appleid-security-apple-support.icu/login", 1),
    ("http://paytm-wallet-kyc-update-portal.ga/verify", 1),
    ("http://sbi-yono-reward-points.ml/login.html", 1),
    ("http://netflix-subscription-renew-card.gq/pay", 1),
    ("http://amazon-prime-lucky-draw-winner.buzz/claim", 1),
    ("http://electricity-bill-pay-officer.link/urgent-pay", 1),
    ("http://income-tax-gov-refund-verify.cc/login", 1),
    ("http://facebook-security-checkpoint-verify.tk/checkpoint", 1),
    ("http://whatsapp-gold-edition-download.monster/apk", 1),
    ("http://kbc-lottery-winner-25-lakh.click/register", 1),
    ("http://104.28.19.42/bank/login-page/index.php", 1),
    ("http://flipkart-diwali-sale-99-percent-off.rest/buy", 1),
    ("http://aadhar-biometric-update-link.fit/verify.php", 1),
    ("http://google-drive-shared-invoice-file.top/docs", 1),
    ("http://xn--e1awd7f.xn--p1ai/secure-login", 1), # Punycode spoofing
    ("http://sbi-card-blocked-restore-now.cc/auth", 1),
    ("http://instant-personal-loan-1-percent.xyz/apply", 1),
    ("http://epfo-pension-claim-status.gq/login", 1),
    ("http://swiggy-free-meal-coupon-code.buzz/voucher", 1),
    ("http://punjab-national-bank-kyc.work/verify", 1),
    ("http://canara-bank-alert-service.top/auth.php", 1),
    ("http://baroda-net-banking-secure.icu/index", 1),
    ("http://kotak-811-account-unfreeze.cc/kyc", 1),
    ("http://indusind-card-activation-portal.xyz/login", 1),
    ("http://bit.do/claim-pm-subsidy-12000", 1),
    ("http://airtel-5g-free-unlimited-data.ga/activate", 1),
    ("http://jio-family-plan-cashback.ml/claim", 1),
    ("http://bsnl-sim-4g-upgrade-doorstep.tk/apply", 1),
    ("http://post-office-parcel-tracking-fee.click/pay", 1),

    # --- LEGITIMATE / SAFE (Label: 0) ---
    ("https://www.google.com", 0),
    ("https://www.onlinesbi.sbi", 0),
    ("https://netbanking.hdfcbank.com/netbanking/", 0),
    ("https://www.icicibank.com", 0),
    ("https://www.axisbank.com", 0),
    ("https://www.amazon.in", 0),
    ("https://www.flipkart.com", 0),
    ("https://uidai.gov.in", 0),
    ("https://incometax.gov.in/iec/foportal/", 0),
    ("https://www.irctc.co.in/nget/train-search", 0),
    ("https://www.swiggy.com", 0),
    ("https://www.zomato.com", 0),
    ("https://www.wikipedia.org", 0),
    ("https://www.youtube.com", 0),
    ("https://github.com", 0),
    ("https://flutter.dev", 0),
    ("https://fastapi.tiangolo.com", 0),
    ("https://firebase.google.com", 0),
    ("https://www.apple.com", 0),
    ("https://www.microsoft.com", 0),
    ("https://www.netflix.com", 0),
    ("https://www.hotstar.com", 0),
    ("https://paytm.com", 0),
    ("https://www.phonepe.com", 0),
    ("https://www.cowin.gov.in", 0),
    ("https://epfindia.gov.in", 0),
    ("https://www.bankofbaroda.in", 0),
    ("https://canarabank.com", 0),
    ("https://www.pnbindia.in", 0),
    ("https://www.kotak.com", 0),
    ("https://www.indusind.com", 0),
    ("https://www.unionbankofindia.co.in", 0),
    ("https://timesofindia.indiatimes.com", 0),
    ("https://www.ndtv.com", 0),
    ("https://www.apollohospitals.com", 0),
    ("https://www.practo.com", 0),
    ("https://www.1mg.com", 0),
    ("https://www.bigbasket.com", 0),
    ("https://www.jiomart.com", 0),
    ("https://www.bookmyshow.com", 0),
]

class URLLexicalClassifier:
    """Wrapper class combining feature extraction and trained ML ensemble."""
    def __init__(self, model):
        self.model = model

    def predict_url(self, url: str) -> dict:
        features = extract_url_features(url)
        df_feat = pd.DataFrame([features])
        prob = float(self.model.predict_proba(df_feat)[0][1])
        risk_score = int(prob * 100)

        # Risk level determination
        if risk_score >= 70 or features["is_ip"] == 1:
            risk_level = "DANGEROUS"
            message = "This link is dangerous and classified as phishing/malicious. Do NOT click!"
        elif risk_score >= 40 or features["is_shortened"] == 1 or features["suspicious_tld"] == 1:
            risk_level = "SUSPICIOUS"
            message = "This link has suspicious characteristics (e.g. shortened domain, unverified TLD). Proceed with caution."
        else:
            risk_level = "SAFE"
            message = "This link appears safe and verified."

        # Explainability flags
        reasons = []
        if features["is_ip"]:
            reasons.append("Host is an insecure raw IP address instead of a domain name")
        if features["is_shortened"]:
            reasons.append("Uses a shortened URL service hiding the true destination")
        if features["suspicious_tld"]:
            reasons.append("Uses a high-risk suspicious top-level domain (.cc, .tk, .xyz, etc.)")
        if features["keyword_hits"] > 0:
            reasons.append(f"Contains {features['keyword_hits']} deceptive banking/security keywords")
        if features["is_https"] == 0:
            reasons.append("Unencrypted connection (HTTP instead of HTTPS)")
        if features["entropy"] > 4.5:
            reasons.append("High character randomness / domain obfuscation detected")
        if features["subdomain_count"] > 2:
            reasons.append("Excessive nested subdomains mimicking official brands")

        return {
            "url": url,
            "risk_score": risk_score,
            "risk_level": risk_level,
            "is_dangerous": risk_level == "DANGEROUS",
            "message": message,
            "features": features,
            "flags": reasons,
            "ml_confidence": round(prob, 4),
        }

def train_and_export_model():
    print("=" * 65)
    print("[+] Training ElderShield URL & Phishing Link ML Model")
    print("=" * 65)

    df_raw = pd.DataFrame(URL_DATASET, columns=["url", "label"])
    print(f"Dataset Size: {len(df_raw)} URLs ({sum(df_raw['label'] == 1)} Phishing, {sum(df_raw['label'] == 0)} Safe)")

    # Extract numerical features for each URL
    features_list = [extract_url_features(u) for u in df_raw["url"]]
    X = pd.DataFrame(features_list)
    y = df_raw["label"]

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.25, random_state=42, stratify=y
    )

    # Train an Ensemble (Random Forest + Gradient Boosting + Logistic Regression)
    clf_rf = RandomForestClassifier(n_estimators=120, max_depth=8, random_state=42)
    clf_gb = GradientBoostingClassifier(n_estimators=100, learning_rate=0.1, random_state=42)
    clf_lr = LogisticRegression(max_iter=1000, C=1.0, random_state=42)

    ensemble = VotingClassifier(
        estimators=[("rf", clf_rf), ("gb", clf_gb), ("lr", clf_lr)],
        voting="soft",
    )

    ensemble.fit(X_train, y_train)

    # Evaluate
    y_pred = ensemble.predict(X_test)
    acc = accuracy_score(y_test, y_pred)
    print("\n[OK] Training Complete!")
    print(f"[*] Accuracy on Test Set: {acc * 100:.2f}%")
    print("\nDetailed Classification Report:")
    print(classification_report(y_test, y_pred, target_names=["Safe URL (0)", "Phishing URL (1)"]))

    output_path = "app/models/url_classifier.joblib"
    joblib.dump(ensemble, output_path)
    print(f"[+] Model saved to: {output_path}")

    # Package as full classifier instance for sample test
    classifier_wrapper = URLLexicalClassifier(ensemble)

    # Test sample inference
    test_urls = [
        "http://secure-sbi-login.verify-update-kyc.com/login.php",
        "https://www.google.com",
        "https://bit.ly/sbi-kyc-update-immediate",
        "https://netbanking.hdfcbank.com/netbanking/",
        "http://192.168.1.105/sbi/otp.html",
    ]
    print("\n[*] Sample Inference Test:")
    for u in test_urls:
        res = classifier_wrapper.predict_url(u)
        print(f" - [{res['risk_level']}] (Score: {res['risk_score']}/100) -> \"{u}\"")

    return classifier_wrapper

if __name__ == "__main__":
    train_and_export_model()
