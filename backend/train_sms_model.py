"""
=============================================================================
ElderShield — SMS Fraud & Phishing Detection Model Training Script
=============================================================================
This script trains an NLP classification model (TF-IDF Vectorizer + Ensemble/Classifier)
to detect SMS scams, OTP theft, fake KYC alerts, lottery fraud, and phishing messages.

Outputs:
    backend/app/models/sms_classifier.joblib
=============================================================================
"""

import os
import joblib
import numpy as np
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier, VotingClassifier
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline, FeatureUnion
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, accuracy_score, confusion_matrix

# Ensure target directory exists
os.makedirs("app/models", exist_ok=True)

# ---------------------------------------------------------------------------
# 1. Comprehensive Training Dataset (Fraud vs. Legitimate Messages)
# ---------------------------------------------------------------------------
DATASET = [
    # --- PHISHING / SCAM (Label: 1) ---
    ("Dear customer, your SBI account has been blocked. Share OTP to reactivate immediately.", 1),
    ("Your HDFC debit card is suspended. Please send OTP to restore access within 24 hours.", 1),
    ("URGENT: Your KYC is expired! Click http://bit.ly/sbi-kyc-update or your account will be closed.", 1),
    ("Congratulations! You have won a cash prize of ₹1,00,000 in the lucky draw. Claim your prize now.", 1),
    ("You are selected for a free gift worth ₹50,000. Call 080-4928192 immediately to receive reward.", 1),
    ("Action Required: Share your 6 digit OTP to unblock your net banking account now.", 1),
    ("Dear user, electric power will be disconnected at 9:30 PM tonight due to unpaid bill. Call 0987654321.", 1),
    ("Your PAN card is not linked to your bank. Click http://tinyurl.com/pan-link-fast to avoid ₹10,000 penalty.", 1),
    ("Final warning: Your ICICI account will be permanently blocked before midnight. Tap here to verify.", 1),
    ("Earn ₹5,000 daily working from home on YouTube video likes! Join telegram channel @easy_cash_india.", 1),
    ("Dear customer, ₹45,000 credited to your wallet. Click http://cutt.ly/claim-refund to accept payment.", 1),
    ("Your Netflix subscription will expire today. Update card details and enter CVV at http://ow.ly/net-pay.", 1),
    ("Provide your ATM PIN and date of birth to verify pension disbursal immediately.", 1),
    ("Axis Bank Alert: Unusual transaction of ₹85,000 detected. If not done by you, call helpline 1800-FAKE-NUM.", 1),
    ("Lottery Winner! Your mobile number won 25 Lakhs in KBC lucky draw. Send WhatsApp to 9876543210.", 1),
    ("Important: Your SIM card will be deactivated in 2 hours. Submit Aadhar number and OTP now.", 1),
    ("Income tax refund of ₹18,420 approved. Click http://rb.gy/tax-refund to enter account number.", 1),
    ("Dear User, your loan of ₹5,00,000 is approved at 1% interest. Pay processing fee of ₹1,500 immediately.", 1),
    ("Security Alert: Someone tried to access your SBI net banking. Verify OTP 948123 to block the request.", 1),
    ("Your Paytm KYC is pending. Your wallet will be blocked within 24 hrs. Call our officer at 0709182345.", 1),
    ("Claim your ₹2,000 Diwali cash bonus instantly by tapping http://bit.ly/free-bonus-now.", 1),
    ("Urgent: Your credit card reward points worth ₹9,850 are expiring today. Redeem at http://tinyurl.com/redeem-pts.", 1),
    ("Your bank account 5821 is under investigation for fraud. Transfer funds to safe account immediately.", 1),
    ("Courier delivery failed due to incorrect address. Pay ₹5 fee and update address: http://cutt.ly/india-post-track.", 1),
    ("Dear customer, submit OTP now to verify your biometric details for government ration subsidy.", 1),
    ("You have won 1st prize in Amazon Grand Sale! Click to claim iPhone 15: http://ow.ly/win-iphone.", 1),
    ("Urgent notice: Police e-challan of ₹2,000 pending against your vehicle. Pay now: http://bit.ly/echallan-pay.", 1),
    ("Verify your WhatsApp account immediately or your number will be banned. Enter code 59281.", 1),
    ("Dear pensioner, your life certificate is rejected. Call our officer 080-6819283 to avoid pension stoppage.", 1),
    ("Bank of Baroda: Your savings account is inactive. Submit debit card CVV and PIN to activate.", 1),
    ("Congratulations! ₹75,000 credited from PM Kisan Yojana. Click to withdraw: http://tinyurl.com/kisan-75k.", 1),
    ("Your Google Pay account requires re-verification. Send your UPI PIN to 9812345678 to continue.", 1),
    ("Limited time offer: Free 5G recharge for 1 year for Jio & Airtel users. Activate: http://bit.ly/free-5g-sim.", 1),
    ("Alert: Your electricity connection will be cut today at 8:00 PM. Contact electricity officer immediately.", 1),
    ("Dear customer, please provide OTP to cancel fraudulent transaction of ₹24,000.", 1),
    ("Notice: Your insurance policy has matured. Pay ₹3,200 release fee to receive ₹4,50,000 payout.", 1),
    ("Your SBI Yono account has been blocked due to suspicious activity. Log in at http://sbi-yono-verify.cc to unlock.", 1),
    ("Last chance! Claim your government subsidy ₹12,000 before midnight at http://cutt.ly/subsidy-claim.", 1),
    ("Customs department: A parcel in your name contains illegal items. Call investigator 0918273645 immediately.", 1),
    ("Share the OTP received to confirm your booking and get 50% discount on flight tickets.", 1),

    # --- LEGITIMATE / SAFE (Label: 0) ---
    ("Your SBI account XX3829 has been debited for Rs 1,250.00 on 14-Aug-26 via UPI. Ref No: 4829103.", 0),
    ("948210 is your OTP for login to your HDFC NetBanking. Valid for 10 minutes. Do NOT share with anyone.", 0),
    ("Dear Customer, your Swiggy order #93821 has been delivered. Enjoy your meal!", 0),
    ("Your electricity bill for consumer no. 938120 for the month of July is Rs 840. Due date is 25-Aug-2026.", 0),
    ("Your Amazon package with tracking ID 48102948 is out for delivery today with delivery agent Ramesh.", 0),
    ("Your salary of Rs 65,000 has been credited to your ICICI bank account XX9102 on 31-Jul-2026.", 0),
    ("Appointment confirmed with Dr. Sharma at Apollo Hospital on 18-Aug-2026 at 10:30 AM. Token #14.", 0),
    ("Dear customer, your mobile recharge of Rs 299 for Jio number 9876543210 is successful.", 0),
    ("Your Uber ride OTP is 4921. Share only with driver upon entering the cab.", 0),
    ("Indian Railways: PNR 4819203819 confirmed. Train 12626 Coach B2 Berth 34. Chart prepared.", 0),
    ("Your Zomato order has been placed successfully. Estimated delivery in 30 minutes.", 0),
    ("Dear Axis Bank customer, your monthly e-statement for account XX8291 is sent to your registered email.", 0),
    ("Your OTP for Aadhaar authentication is 382910. UIDAI never asks for OTP over call.", 0),
    ("Hi Dad, I will reach home by 7 PM today. See you soon!", 0),
    ("Reminder: Your dentist appointment is scheduled for tomorrow at 4 PM at Smile Dental Care.", 0),
    ("Your credit card payment of Rs 4,500 towards SBI Card ending in 4920 has been received. Thank you.", 0),
    ("Dear resident, society maintenance meeting will be held on Sunday at 10 AM in clubhouse.", 0),
    ("Your gas cylinder booking Ref #91823 is confirmed. Expected delivery within 2 working days.", 0),
    ("Your Flipkart order for Samsung TV has been shipped via Ekart logistics. Track in app.", 0),
    ("Dear customer, thank you for visiting D-Mart. Your bill amount is Rs 1,840. Total savings: Rs 260.", 0),
    ("Your EPFO passbook update: Contribution of Rs 3,600 received for month of June 2026.", 0),
    ("Good morning grandfather! Wishing you a very happy birthday. Have a wonderful day ahead!", 0),
    ("Your Google account verification code is G-482910. Do not share this code.", 0),
    ("Dear policyholder, LIC premium of Rs 5,200 for policy #84910293 is due on 30-Aug-2026.", 0),
    ("Your Airtel broadband bill of Rs 943 is generated. Pay via Airtel Thanks app before due date.", 0),
    ("Medicine order #94821 from Netmeds has been dispatched and will arrive by tomorrow.", 0),
    ("Security alert: New sign-in to your Microsoft account from Windows device in Bangalore.", 0),
    ("Bank alert: Rs 200 debited at Metro Station Automated Gate. Current balance Rs 14,320.", 0),
    ("Water supply maintenance notice: Water supply will be paused from 2 PM to 5 PM today.", 0),
    ("Dear student, your exam hall ticket is available for download on university portal.", 0),
    ("Your passport dispatch tracking number is IN482910482. Delivery via India Post Speed Post.", 0),
    ("Car service reminder: Your vehicle KA-03-MB-1234 is due for annual service at Hyundai Service.", 0),
    ("Your Swiggy Instamart order is packed and arriving in 12 mins.", 0),
    ("Dear customer, transaction of Rs 50.00 at Amul Milk Booth is approved via PhonePe.", 0),
    ("Your blood test reports from Dr. Lal PathLabs are ready. View them in Lal PathLabs app.", 0),
    ("Dear user, your daily data limit of 1.5 GB is 50% consumed. Jio.", 0),
    ("BookMyShow: Booking confirmed for 2 tickets at PVR Cinemas on Saturday 6:30 PM.", 0),
    ("Mutual Fund investment of Rs 2,000 executed successfully in HDFC Top 100 Fund.", 0),
    ("Your FASTag has been debited with Rs 75.00 at Electronic City Toll Plaza. Balance: Rs 420.", 0),
    ("Your grocery delivery from BigBasket has been scheduled for tomorrow morning between 7-9 AM.", 0),
    ("Dear customer, your request for cheque book dispatch has been accepted. Delivery in 3 working days.", 0),
    ("Your Airtel DTH account 3001829 has been recharged with Rs 450. Pack valid till 14-Sep-2026.", 0),
    ("Notification: Your Amazon Prime annual membership has renewed successfully.", 0),
    ("Dear citizen, income tax return ITR-1 for AY 2026-27 has been processed successfully with zero demand.", 0),
    ("Hi Grandma, sending you the photos from our family trip to Ooty. Love you!", 0),
]

def train_and_export_model():
    print("=" * 65)
    print("[+] Training ElderShield SMS Phishing Detection ML Model")
    print("=" * 65)

    df = pd.DataFrame(DATASET, columns=["message", "label"])
    print(f"Dataset Size: {len(df)} samples ({sum(df['label'] == 1)} Phishing, {sum(df['label'] == 0)} Safe)")

    X_train, X_test, y_train, y_test = train_test_split(
        df["message"], df["label"], test_size=0.25, random_state=42, stratify=df["label"]
    )

    # NLP Feature Extraction: Word n-grams + Character n-grams
    vectorizer = TfidfVectorizer(
        ngram_range=(1, 2),
        sublinear_tf=True,
        lowercase=True,
        min_df=1,
        token_pattern=r"(?u)\b\w+\b|[₹$@/%]",
    )

    clf_nb = MultinomialNB(alpha=0.1)
    clf_lr = LogisticRegression(C=10.0, max_iter=2000, random_state=42)
    clf_rf = RandomForestClassifier(n_estimators=150, max_depth=15, random_state=42)

    ensemble = VotingClassifier(
        estimators=[("nb", clf_nb), ("lr", clf_lr), ("rf", clf_rf)],
        voting="soft",
    )

    pipeline = Pipeline([
        ("tfidf", vectorizer),
        ("classifier", ensemble),
    ])

    pipeline.fit(X_train, y_train)

    # Evaluation
    y_pred = pipeline.predict(X_test)
    y_proba = pipeline.predict_proba(X_test)[:, 1]

    acc = accuracy_score(y_test, y_pred)
    print("\n[OK] Training Complete!")
    print(f"[*] Accuracy on Test Set: {acc * 100:.2f}%")
    print("\nDetailed Classification Report:")
    print(classification_report(y_test, y_pred, target_names=["Safe (0)", "Phishing (1)"]))

    # Save model artifact
    output_path = "app/models/sms_classifier.joblib"
    joblib.dump(pipeline, output_path)
    print(f"[+] Model saved to: {output_path}")

    # Test sample predictions
    test_samples = [
        "Your SBI account is blocked! Send OTP immediately to verify.",
        "Your Amazon delivery of books is arriving today at 4 PM.",
        "Winner! You won 1,00,000 cash prize. Click http://bit.ly/win-prize now.",
    ]
    print("\n[*] Sample Inference Test:")
    for sample in test_samples:
        prob = pipeline.predict_proba([sample])[0][1]
        risk_tier = "HIGH RISK" if prob >= 0.7 else ("SUSPICIOUS" if prob >= 0.4 else "SAFE")
        print(f" - [{risk_tier}] (Score: {int(prob * 100)}/100) -> \"{sample}\"")

    return pipeline

if __name__ == "__main__":
    train_and_export_model()
