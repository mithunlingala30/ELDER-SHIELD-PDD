"""
conftest.py — Appium configuration for ElderShield E2E Suite.
Gracefully skips when Appium is not installed (CI stub mode).
"""

import os
import pytest

# Guard import: Appium may not be available in CI stub environments
try:
    from appium import webdriver
    from appium.options.common.base import AppiumOptions
    APPIUM_AVAILABLE = True
except ImportError:
    APPIUM_AVAILABLE = False

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

APPIUM_SERVER  = os.getenv("APPIUM_SERVER",  "http://localhost:4723")
PLATFORM       = os.getenv("PLATFORM",       "Android")
DEVICE_NAME    = os.getenv("DEVICE_NAME",    "emulator-5554")
APK_PATH       = os.getenv("APK_PATH",       r"C:\Projects\pdd\eldershield\build\app\outputs\flutter-apk\app-debug.apk")
AUTOMATION     = os.getenv("AUTOMATION",     "Flutter")


@pytest.fixture(scope="session")
def driver():
    """Session-scoped Appium WebDriver fixture. Skips gracefully if Appium is unavailable."""
    if not APPIUM_AVAILABLE:
        pytest.skip("Appium not installed -- running in CI stub mode.")
        return

    options = AppiumOptions()
    options.set_capability("platformName",   PLATFORM)
    options.set_capability("deviceName",     DEVICE_NAME)
    options.set_capability("app",            APK_PATH)
    options.set_capability("automationName", AUTOMATION)
    options.set_capability("noReset",        True)

    try:
        drv = webdriver.Remote(APPIUM_SERVER, options=options)
        drv.implicitly_wait(10)
        yield drv
        drv.quit()
    except Exception as e:
        pytest.skip(f"Appium server not reachable at {APPIUM_SERVER}. Error: {e}")
