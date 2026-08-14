"""
=============================================================================
ElderShield — Machine Learning & Feature Extraction Utilities
=============================================================================
"""

import re
import math
from urllib.parse import urlparse
import pandas as pd

SUSPICIOUS_TLDS = {
    ".cc", ".tk", ".xyz", ".top", ".ml", ".ga", ".cf", ".work",
    ".icu", ".buzz", ".monster", ".click", ".link", ".fit", ".rest",
    ".gq", ".live", ".support", ".vip",
}

SHORTENED_DOMAINS = {
    "bit.ly", "tinyurl.com", "cutt.ly", "ow.ly", "rb.gy", "t.co",
    "goo.gl", "is.gd", "buff.ly", "adf.ly", "bit.do",
}

SECURITY_KEYWORDS = [
    "login", "verify", "update", "secure", "account", "banking", "kyc",
    "sbi", "hdfc", "icici", "axis", "aadhar", "pan", "otp", "signin",
    "password", "wallet", "paytm", "claim", "reward", "prize", "free",
    "gift", "refund", "bonus", "tax", "recover", "authenticate",
]

def calculate_entropy(text: str) -> float:
    """Calculates Shannon entropy of character distribution."""
    if not text:
        return 0.0
    entropy = 0.0
    length = len(text)
    counts = {}
    for c in text:
        counts[c] = counts.get(c, 0) + 1
    for count in counts.values():
        p = count / length
        entropy -= p * math.log2(p)
    return entropy

def extract_url_features(url: str) -> dict:
    """
    Extracts structural, lexical, and behavioral features from a raw URL.
    Returns a dictionary of numerical and binary features.
    """
    url_lower = url.lower().strip()
    if not url_lower.startswith(("http://", "https://")):
        url_lower = "http://" + url_lower

    try:
        parsed = urlparse(url_lower)
        domain = parsed.netloc or ""
        path = parsed.path or ""
    except Exception:
        domain = url_lower
        path = ""

    url_len = len(url_lower)
    domain_len = len(domain)
    path_len = len(path)
    count_dots = url_lower.count(".")
    count_hyphens = url_lower.count("-")
    count_at = url_lower.count("@")
    count_question = url_lower.count("?")
    count_percent = url_lower.count("%")
    count_slash = url_lower.count("/")
    count_digits = sum(1 for c in url_lower if c.isdigit())
    digit_ratio = count_digits / max(url_len, 1)

    ip_pattern = r"^(?:[0-9]{1,3}\.){3}[0-9]{1,3}(?::[0-9]+)?$"
    is_ip = 1 if re.match(ip_pattern, domain) else 0
    is_https = 1 if url_lower.startswith("https://") else 0

    domain_parts = domain.split(".")
    subdomain_count = max(0, len(domain_parts) - 2)

    tld_match = any(domain.endswith(tld) for tld in SUSPICIOUS_TLDS)
    suspicious_tld = 1 if tld_match else 0
    is_shortened = 1 if any(s in domain for s in SHORTENED_DOMAINS) else 0
    keyword_hits = sum(1 for kw in SECURITY_KEYWORDS if kw in url_lower)
    is_punycode = 1 if "xn--" in domain else 0
    entropy = calculate_entropy(url_lower)

    return {
        "url_len": url_len,
        "domain_len": domain_len,
        "path_len": path_len,
        "count_dots": count_dots,
        "count_hyphens": count_hyphens,
        "count_at": count_at,
        "count_question": count_question,
        "count_percent": count_percent,
        "count_slash": count_slash,
        "count_digits": count_digits,
        "digit_ratio": digit_ratio,
        "is_ip": is_ip,
        "is_https": is_https,
        "subdomain_count": subdomain_count,
        "suspicious_tld": suspicious_tld,
        "is_shortened": is_shortened,
        "keyword_hits": keyword_hits,
        "is_punycode": is_punycode,
        "entropy": entropy,
    }

class URLLexicalClassifier:
    """Wrapper class combining feature extraction and trained ML ensemble."""
    def __init__(self, model):
        self.model = model

    def predict_url(self, url: str) -> dict:
        features = extract_url_features(url)
        df_feat = pd.DataFrame([features])
        prob = float(self.model.predict_proba(df_feat)[0][1])
        risk_score = int(prob * 100)

        if risk_score >= 70 or features["is_ip"] == 1:
            risk_level = "DANGEROUS"
            message = "This link is dangerous and classified as phishing/malicious. Do NOT click!"
        elif risk_score >= 40 or features["is_shortened"] == 1 or features["suspicious_tld"] == 1:
            risk_level = "SUSPICIOUS"
            message = "This link has suspicious characteristics (e.g. shortened domain, unverified TLD). Proceed with caution."
        else:
            risk_level = "SAFE"
            message = "This link appears safe and verified."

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
