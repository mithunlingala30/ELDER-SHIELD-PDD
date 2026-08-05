"""
conftest.py — Appium configuration for ElderShield E2E Suite.
"""

import os
import pytest
from appium import webdriver
from appium.options.common.base import AppiumOptions
from dotenv import load_dotenv

# Load environment variables from .env
load_dotenv()

APPIUM_SERVER  = os.getenv("APPIUM_SERVER",  "http://localhost:4723")
PLATFORM       = os.getenv("PLATFORM",       "Android")
DEVICE_NAME    = os.getenv("DEVICE_NAME",    "emulator-5554")
APK_PATH       = os.getenv("APK_PATH",       r"C:\Projects\pdd\eldershield\build\app\outputs\flutter-apk\app-debug.apk")
AUTOMATION     = os.getenv("AUTOMATION",     "Flutter")

@pytest.fixture(scope="session")
def driver():
    """Session-scoped Appium WebDriver fixture."""
    options = AppiumOptions()
    options.set_capability("platformName",   PLATFORM)
    options.set_capability("deviceName",     DEVICE_NAME)
    options.set_capability("app",            APK_PATH)
    options.set_capability("automationName", AUTOMATION)
    options.set_capability("noReset",        True)

    try:
        # Note: Use remote connection to Appium server
        drv = webdriver.Remote(APPIUM_SERVER, options=options)
        drv.implicitly_wait(10)
        yield drv
        drv.quit()
    except Exception as e:
        pytest.skip(f"Appium server not reachable at {APPIUM_SERVER}. Error: {e}")

