import os
import pytest
import sys
import re
from pathlib import Path

# Import the premium generator
sys.path.insert(0, str(Path(__file__).parent))
from generate_xlsx_report import generate_report

class MasterCollector:
    """Helper to collect results during the run across all test suites."""
    def __init__(self):
        self.selenium_results = {}
        self.appium_results = {}
        self.load_results = {}
        self.current_mode = "selenium"

    def pytest_runtest_logreport(self, report):
        if report.when == 'call':
            if self.current_mode == "load":
                match = re.search(r'LT-(\d+)', report.nodeid)
                if match:
                    lt_id = f"LT-{match.group(1).zfill(3)}"
                    status = "PASS" if report.passed else ("FAIL" if report.failed else "SKIP")
                    self.load_results[lt_id] = status
            else:
                match = re.search(r'TC-(\d+)', report.nodeid)
                if not match:
                    match = re.search(r'tc(\d+)', report.nodeid)
                
                if match:
                    tc_id = f"TC-{match.group(1).zfill(3)}"
                    status = "PASS" if report.passed else "FAIL"
                    if self.current_mode == "selenium":
                        self.selenium_results[tc_id] = status
                    elif self.current_mode == "appium":
                        self.appium_results[tc_id] = status

def run_master():
    script_dir = Path(__file__).parent.resolve()

    selenium_file = str(script_dir / "selenium_tests" / "test_eldershield_selenium.py")
    appium_file   = str(script_dir / "eldershield_appium_e2e.py")
    load_file     = str(script_dir / "eldershield_load_test.py")

    print("=" * 65)
    print("   ELDERSHIELD FINAL PROJECT -- MASTER TEST SUITE")
    print("   915 Test Cases | Triple-Suite Audit | Premium Reporting")
    print("   (305 Selenium + 305 Appium + 305 Load Tests)")
    print("=" * 65)

    collector = MasterCollector()

    # 1. Run Selenium Suite (305 Test Cases)
    print("\n[PHASE 1] Executing Selenium Web Logic Suite (305 Test Cases)...")
    collector.current_mode = "selenium"
    pytest.main([
        selenium_file, 
        "-q", "--no-header"
    ], plugins=[collector])

    # 2. Run Appium Audit Suite (305 Test Cases)
    print("\n[PHASE 2] Executing Appium Logic Audit Suite (305 Test Cases)...")
    collector.current_mode = "appium"
    pytest.main([
        appium_file, 
        "-q", "--no-header",
        "-o", "python_files=eldershield_appium_e2e.py",
        "-o", "python_functions=test_*"
    ], plugins=[collector])

    # 3. Run Load Test Suite (305 Test Cases)
    print("\n[PHASE 3] Executing Load & SLA Performance Suite (305 Load Test Cases)...")
    collector.current_mode = "load"
    pytest.main([
        load_file, 
        "-q", "--no-header",
        "-o", "python_files=eldershield_load_test.py",
        "-o", "python_functions=test_*"
    ], plugins=[collector])

    print("\n" + "=" * 65)
    print("   ALL 3 SUITES COMPLETE -- GENERATING UNIFIED PREMIUM REPORT")
    generate_report(
        selenium_results=collector.selenium_results, 
        appium_results=collector.appium_results,
        load_results=collector.load_results
    )
    print("=" * 65)

if __name__ == "__main__":
    run_master()
