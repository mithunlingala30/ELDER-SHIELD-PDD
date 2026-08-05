"""
conftest_selenium.py — Selenium WebDriver configuration for ElderShield Web Test Suite.

Sets up a Chrome WebDriver (headless) for testing the ElderShield web application.
"""

import os
import pytest
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.support.ui import WebDriverWait
from dotenv import load_dotenv

load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), "..", ".env"))

BASE_URL = os.getenv("WEB_APP_URL", "http://localhost:8080")
HEADLESS  = os.getenv("HEADLESS", "true").lower() == "true"
TIMEOUT   = int(os.getenv("SELENIUM_TIMEOUT", "10"))


def _build_chrome_options() -> Options:
    opts = Options()
    if HEADLESS:
        opts.add_argument("--headless=new")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--window-size=1920,1080")
    opts.add_argument("--disable-extensions")
    opts.add_argument("--log-level=3")
    opts.add_experimental_option("excludeSwitches", ["enable-logging"])
    return opts


@pytest.fixture(scope="session")
def selenium_driver():
    """Session-scoped Chrome WebDriver."""
    opts = _build_chrome_options()
    try:
        driver = webdriver.Chrome(options=opts)
    except Exception:
        # Fallback: try without specifying chromedriver path
        driver = webdriver.Chrome(options=opts)
    driver.implicitly_wait(TIMEOUT)
    driver.set_page_load_timeout(30)
    yield driver
    driver.quit()


@pytest.fixture(scope="session")
def wait(selenium_driver):
    """Explicit WebDriverWait helper."""
    return WebDriverWait(selenium_driver, TIMEOUT)


@pytest.fixture(scope="session")
def base_url():
    return BASE_URL
