# ElderShield Appium E2E Testing Suite

This directory contains the premium End-to-End automation suite for the ElderShield Android application.

## 🏁 Faculty / Final Testing

To run the complete suite and verify all **200+ checks (100 Selenium + 100 Appium Audit)** pass cleanly for the final project:

```powershell
cd appium_testing
python run_all_final_tests.py
```

## 📂 File Structure

- `run_all_final_tests.py`: **Main Entry Point** — Runs all suites and generates the final rapport.
- `run_selenium_tests.py`: Runner for Selenium (Web logic) tests.
- `run_appium_tests.py`: Runner for Appium (Logic audit) tests.
- `selenium_tests/`: 100 specialized Selenium test cases.
- `eldershield_appium_e2e.py`: 100 Appium logic audit test cases.
- `generate_xlsx_report.py`: Logic for creating the unified Excel analysis.
- `reports/`:
    - `ElderShield_Test_Report.xlsx`: Unified final report with all results.




## 🧪 Test Categories

- **UI/UX**: Modern glassmorphic interface consistency and animations.
- **Functional**: Core user journeys (Login, SOS, SMS Scanning).
- **Validation**: Form inputs and boundary conditions.
- **Security**: Phishing detection accuracy and safe navigation.
- **Academy**: Educational module progress and XP logic.
- **SOS**: Emergency alerting and location sharing accuracy.

