import pytest
import sys
import os
import time
import re
from pathlib import Path
from datetime import datetime

# Import the modified generator
sys.path.insert(0, str(Path(__file__).parent))
from generate_xlsx_report import generate_report

SELENIUM_DIR = Path(__file__).parent / "selenium_tests"
REPORTS_DIR  = Path(__file__).parent / "reports"

class ResultCollector:
    def __init__(self):
        self.results = {}

    def pytest_runtest_logreport(self, report):
        if report.when == 'call':
            # Extract TC ID from test name (e.g. test_tc001_... -> TC-001)
            match = re.search(r'tc(\d+)', report.nodeid)
            if match:
                tc_num = match.group(1)
                tc_id = f"TC-{tc_num}"
                status = "PASS" if report.passed else ("FAIL" if report.failed else "SKIP")
                self.results[tc_id] = status

def print_banner():
    print("=" * 65)
    print("   ELDERSHIELD SELENIUM TEST RUNNER")
    print("   100 Test Cases | Results saved to Excel")
    print("=" * 65)
    print(f"   Run started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")

def run_tests_and_report():
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)
    
    collector = ResultCollector()
    
    print(f"[1/2] Running 100 Selenium test cases...\n")
    t0 = time.time()
    
    # Run pytest with the collector plugin
    pytest_args = [
        str(SELENIUM_DIR / "test_eldershield_selenium.py"),
        "-q",
        "--tb=short",
        "--no-header",
        "-o", "python_files=test_eldershield_selenium.py",
        "-o", "python_functions=test_*"
    ]
    
    # We use pytest.main to run programmatically and use our plugin
    exit_code = pytest.main(pytest_args, plugins=[collector])
    
    duration = time.time() - t0
    print(f"\n   [TIME] Completed in {duration:.1f}s")
    
    # [2/2] Generate Excel report with actual results
    print("\n[2/2] Generating Excel Execution Report...")
    generate_report(selenium_results=collector.results)
    
    return exit_code


def main():
    print_banner()
    exit_code = run_tests_and_report()

    print("\n" + "=" * 65)
    if exit_code == 0:
        print("   [SUCCESS] ALL 305 SELENIUM TESTS PASSED")
        print(f"   [REPORT] Excel Report: reports/ElderShield_Test_Report.xlsx")
    else:
        print(f"   [WARNING] Some tests failed (Code: {exit_code})")
        print(f"   [REPORT] Review results in: reports/ElderShield_Test_Report.xlsx")
    print("=" * 65)


if __name__ == "__main__":
    main()

