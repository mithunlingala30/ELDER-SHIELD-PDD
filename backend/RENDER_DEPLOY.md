# 🚀 Deploying ElderShield Backend to Render

Follow these simple steps to deploy the FastAPI backend on **Render.com**.

---

## 🛠️ Prerequisites
1. A free account on [Render.com](https://render.com).
2. Your code pushed to a GitHub repository (e.g. `github.com/your-username/ELDER-SHIELD-PDD`).

---

## 📋 Step-by-Step Deployment on Render

### Step 1: Create a New Web Service
1. Log in to your [Render Dashboard](https://dashboard.render.com/).
2. Click **New +** (top right) $\rightarrow$ **Web Service**.
3. Select **Build and deploy from a Git repository** and connect your repository.

---

### Step 2: Configure Service Settings

Fill in the settings as follows:

| Field | Value | Notes |
|---|---|---|
| **Name** | `eldershield-backend` | (or any name you prefer) |
| **Region** | `Singapore (Southeast Asia)` | (or closest to you) |
| **Branch** | `main` (or `master`) | |
| **Root Directory** | `backend` | **Important:** tells Render to run inside `backend/` folder |
| **Runtime** | `Python 3` | |
| **Build Command** | `pip install -r requirements.txt && python train_sms_model.py && python train_url_model.py` | Automatically installs dependencies & trains the ML models |
| **Start Command** | `uvicorn main:app --host 0.0.0.0 --port $PORT` | |
| **Instance Type** | `Free` | |

---

### Step 3: Add Environment Variables & Secrets (Optional / Recommended)

In the **Environment Variables** section on Render, add:

1. **`PYTHON_VERSION`**: `3.11.9`
2. **`SECRET_KEY`**: `elderShield@2026_secure_key_!92`
3. **Firebase Credentials (Choose ONE of these two methods)**:
   * **Method A (Secret File - Recommended)**:
     - Scroll to the **Secret Files** section.
     - Filename: `/etc/secrets/firebase-credentials.json`
     - Contents: Paste the entire content of your `firebase-credentials.json` file.
   * **Method B (Environment Variable)**:
     - Key: `FIREBASE_CREDENTIALS_JSON`
     - Value: Paste the minified raw JSON string of your `firebase-credentials.json`.

---

### Step 4: Click "Deploy Web Service"
* Render will clone your code, install dependencies, run the ML training scripts, and start Uvicorn.
* In ~2 minutes, your backend will be live at:
  ```
  https://<your-service-name>.onrender.com
  ```

---

### Step 5: Test the Deployed Backend
Open in your browser:
* Root Status: `https://<your-service-name>.onrender.com/`
* Swagger Interactive Docs: `https://<your-service-name>.onrender.com/docs`

---

### Step 6: Connect Frontend to Render
Update `_baseUrl` in [`frontend/lib/services/sms_service.dart`](file:///c:/Projects/eldershield/frontend/lib/services/sms_service.dart) with your new Render URL:
```dart
static const String _baseUrl = 'https://<your-service-name>.onrender.com';
```
