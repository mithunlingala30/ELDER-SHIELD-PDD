# ElderShield Backend — Setup Guide

## Step 1: Install Python
Download Python 3.11 from https://python.org and install it.
During install, check the box that says "Add Python to PATH".

## Step 2: Install the packages
Open Command Prompt in the eldershield-backend folder and run:

    pip install -r requirements.txt

## Step 3: Get your API keys (see below)

### Google Safe Browsing API Key
1. Go to https://console.cloud.google.com
2. Create a new project (name it "eldershield")
3. Search for "Safe Browsing API" and enable it
4. Go to APIs & Services > Credentials > Create Credentials > API Key
5. Copy the key and paste it in app/config.py

### VirusTotal API Key
1. Go to https://www.virustotal.com/gui/join-us and sign up
2. Click your profile icon (top right) > API Key
3. Copy and paste it in app/config.py

### Firebase Setup
1. Go to https://console.firebase.google.com
2. Create a new project (name it "eldershield")
3. Go to Project Settings (gear icon) > Service Accounts tab
4. Click "Generate new private key" — a JSON file will download
5. Rename that file to "firebase-credentials.json"
6. Put that file in the eldershield-backend folder

## Step 4: Run the backend
In Command Prompt inside the eldershield-backend folder:

    uvicorn main:app --reload

You should see:
    INFO: Uvicorn running on http://127.0.0.1:8000

## Step 5: Test it
Open your browser and go to:
    http://127.0.0.1:8000/docs

This shows all your API endpoints with a test interface.

## API Endpoints Summary

| Endpoint                        | What it does                              |
|---------------------------------|-------------------------------------------|
| POST /auth/register             | Register elder or guardian                |
| POST /auth/login                | Login and update device token             |
| POST /sms/scan                  | Scan an SMS for fraud                     |
| POST /links/scan                | Check a URL for phishing                  |
| POST /guardian/invite           | Elder invites a guardian                  |
| POST /guardian/alert            | Send alert to guardian (auto-triggered)   |
| GET  /guardian/alerts/{uid}     | Get all alerts for an elder               |
| POST /sos/trigger               | Elder presses SOS button                  |
