<div align="center">

# 🛡️ ElderShield
### *Next-Gen AI & Real-Time Cybersecurity Companion for Senior Citizens*

[![Flutter](https://img.shields.io/badge/Frontend-Flutter%20%7C%20Dart-02569B?logo=flutter)](https://flutter.dev)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI%20%7C%20Python-009688?logo=fastapi)](https://fastapi.tiangolo.com)
[![Firebase](https://img.shields.io/badge/Database-Firebase%20Firestore-FFCA28?logo=firebase)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

*Empowering senior citizens against cyber fraud, phishing SMS scams, and malicious URLs through real-time threat detection, dual-mode guardian monitoring, and gamified cybersecurity education.*

---

</div>

## 🌟 Executive Summary & Problem Statement

Senior citizens are currently the **primary target** for digital fraud, phishing SMS scams, fake banking alerts, and malicious link exploitation. Millions of elderly internet users fall victim to financial fraud each year due to:
- Overly complex security tools filled with overwhelming technical jargon.
- Lack of immediate, visual threat feedback tailored for senior readability.
- Absence of real-time communication bridges between seniors and their trusted family caregivers.

**ElderShield** bridges this gap by creating an intuitive, dual-layered digital safety ecosystem that proactively shields seniors while giving family caregivers full peace of mind.

---

## 🎯 Core Solution & Dual-Mode Ecosystem

ElderShield operates on a **two-sided application architecture**:

```
                                 +-------------------------+
                                 |   Elder Mobile App      |
                                 |   (Senior Mode UI)      |
                                 +------------+------------+
                                              |
                     +------------------------+------------------------+
                     |                                                 |
                     v                                                 v
        +--------------------------+                      +--------------------------+
        |   FastAPI REST Backend   |                      |    Firebase Firestore    |
        |   - SMS Threat Engine    |                      |   - User Profiles        |
        |   - Link & WHOIS Scanner |                      |   - Real-Time Alerts     |
        |   - Security Services    |                      |   - SOS Nonce Store      |
        +------------+-------------+                      +------------+-------------+
                     |                                                 |
                     +------------------------+------------------------+
                                              |
                                              v
                                 +-------------------------+
                                 |  Guardian Mobile App    |
                                 |   (Command Center UI)   |
                                 +-------------------------+
```

---

## 👴 Senior Mode: Accessible Proactive Defense

### 1. 🔍 Real-Time SMS Threat Scanner
- Automatically inspects incoming messages and classifies them into clear risk tiers: `SAFE` (Green), `SUSPICIOUS` (Amber), or `HIGH RISK` (Red).
- Identifies and highlights dangerous scam keywords (`OTP`, `Bank`, `Prize`, `Claim`, `Verify`) in high-contrast red callouts.
- Provides plain-language explanations of *why* a message is dangerous, building digital literacy.

### 2. 🔗 Wireshark-Style Live Link Inspector
- Deep URL analyzer that verifies links against domain age databases, WHOIS records, and threat lists.
- Detects sophisticated attack vectors like **Punycode homograph domain spoofing** (e.g., `xn--e1awd7f.xn--p1ai`), open redirects, and IP-based URLs.
- Renders full-screen visual alert states (Red Alert for dangerous URLs, Green Shield for safe sites).

### 3. 🆘 One-Tap Emergency SOS System
- Prominently featured SOS trigger designed for high-stress emergency situations.
- Plays an audible alarm siren, automatically launches the native phone dialer to call the guardian, and transmits real-time GPS coordinates via push alert.

### 4. 🎓 Gamified Cyber Academy
- Bite-sized interactive lessons covering phishing identification, password safety, online shopping security, and 2FA.
- Interactive quizzes with instant visual feedback, XP points, daily login streak counters, and shareable graduation badges.

### 5. 📊 Safety Score & Health Metrics
- A real-time radial gauge summarizing the device's overall security status.
- Displays a 7-day historical trend graph and provides actionable safety improvement tips (e.g., "Enable 2FA", "Complete pending lesson").

---

## 🛡️ Guardian Command Center: Unified Oversight

### 1. 📡 Multi-Elder Real-Time Dashboard
- Allows family caregivers to link and monitor multiple elder accounts from a single command dashboard.
- Displays live device connectivity status (`Fully Protected`, `Attention Required`, `Offline`).

### 2. 🔔 Real-Time Threat & SOS Push Alerts
- Instant Firebase Cloud Messaging (FCM) push notifications delivered to the guardian's phone when an elder receives a high-risk message or triggers SOS.

### 3. 🔒 Remote Safeguards & Controls
- Guardians can remotely toggle settings, lock URL scanning on the elder's device during active phishing attempts, or override false positives.

### 4. 📄 Automated PDF Security Audits
- Generates downloadable weekly/monthly security audit reports detailing blocked threats, scan logs, and safety score progression.

---

## 🎨 Cyberpunk & Accessible Design System

ElderShield combines high-end modern aesthetics with strict accessibility guidelines tailored for elderly eyes:

- **Typography**: 
  - `Orbitron`: Futuristic, high-visibility headings.
  - `Share Tech Mono`: Clear technical data and scanner logs.
  - `Segoe UI / Roboto`: Legible body copy with scaled font support.
- **Color Palette**:
  - `Primary`: `#00D4FF` Deep Space Cyan
  - `High Risk / SOS`: `#FF3D71` Pulse Red
  - `Safe / Protected`: `#00E676` Matrix Green
  - `Background`: `#060B18` Void Dark Glassmorphism
- **Accessibility Features**:
  - Minimum 48dp touch targets on all interactive elements.
  - High contrast ratio ratios exceeding WCAG AA standards.
  - Built-in screen reader semantics and dynamic font scaling without text clipping.

---

## 🛠️ Technology Stack

| Layer | Technology | Description |
|---|---|---|
| **Mobile Frontend** | Flutter (Dart 3.x) | Cross-platform UI, Provider state management, Glassmorphic UI design system |
| **Backend API** | Python 3.9 / FastAPI | High-performance asynchronous REST API, Pydantic schemas, CORS middleware |
| **Database & Cloud** | Firebase Cloud Firestore | NoSQL real-time database for sync, alert queues, and user profile management |
| **Authentication** | Firebase Auth | Role-based token authentication (`elder` vs `guardian`) |
| **Notifications** | FCM (Firebase Cloud Messaging) | Instant push notification delivery for high-priority security alerts |
| **PDF Reporting** | Dart `pdf` & `printing` | Dynamic vector-rendered PDF document engine |

---

## 📂 Project Directory Structure

```text
c:\Projects\eldershield\
├── backend/
│   ├── app/
│   │   ├── config.py           # Environment & Firebase Credentials Config
│   │   └── routes/             # REST Endpoints
│   │       ├── auth.py         # Registration & Role Verification
│   │       ├── sms.py          # SMS Threat Analysis Engine
│   │       ├── links.py        # URL & WHOIS Inspection Engine
│   │       ├── guardian.py     # Guardian Dashboard & Alert Streams
│   │       └── sos.py          # Emergency SOS Dispatch Logic
│   ├── firebase-credentials.json
│   ├── main.py                 # FastAPI Application Entrypoint
│   └── requirements.txt
│
└── frontend/
    ├── assets/                 # App Icons & Graphic Assets
    ├── lib/
    │   ├── main.dart           # App Entrypoint & Theme Config
    │   ├── screens/
    │   │   ├── auth/           # Role Selection, Elder Login, Guardian Register
    │   │   ├── elder/          # Elder Home, SMS Inbox, Link Scanner, Academy
    │   │   └── guardian/       # Guardian Dashboard, Message Hub, Reports
    │   ├── services/           # Firebase, SMS Scan, & Report Engines
    │   └── theme/              # Cyberpunk Design System Tokens
    └── pubspec.yaml            # Flutter Package Dependencies
```

---

## 🚀 Installation & Setup

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.19+)
- [Python 3.9+](https://www.python.org/downloads/)
- [Git](https://git-scm.com/)

### 1. Clone the Repository
```bash
git clone https://github.com/mithunlingala30/ELDER-SHIELD-PDD.git
cd ELDER-SHIELD-PDD
```

### 2. Backend Setup & Launch
```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```
- API Interactive Documentation: `http://localhost:8000/docs`

### 3. Mobile Frontend Setup & Launch
```bash
cd ../frontend
flutter pub get
flutter run
```

---

## 🏆 Innovation & Impact Summary

- 💡 **Elder-First Usability**: Eliminates security jargon with color-coded visual feedback.
- 👨‍👩‍👧 **Caregiver Peace of Mind**: Connects family members in real-time to protect vulnerable elders.
- ⚡ **Asynchronous Microservice Architecture**: FastAPI backend delivers rapid threat classifications in milliseconds.
- 🔐 **End-to-End Security Protocol**: Data encrypted at rest and in transit with SSL pinning and sanitized error responses.

---

<div align="center">
  <b>ElderShield — Built for Senior Empowerment & Family Protection.</b>
</div>