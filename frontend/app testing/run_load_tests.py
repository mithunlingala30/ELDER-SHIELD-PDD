import pytest
import sys
import os
import time
import re
from pathlib import Path
from datetime import datetime

# Import the unified generator
sys.path.insert(0, str(Path(__file__).parent))
from generate_xlsx_report import generate_report

LOAD_TEST_FILE = Path(__file__).parent / "eldershield_load_test.py"
REPORTS_DIR    = Path(__file__).parent / "reports"


class ResultCollector:
    def __init__(self):
        self.results = {}

    def pytest_runtest_logreport(self, report):
        if report.when == 'call':
            # Extract LT ID from test name (e.g. test_lt_eldershield_load_suite[LT-001-...])
            match = re.search(r'LT-(\d+)', report.nodeid)
            if match:
                lt_num = match.group(1)
                lt_id = f"LT-{lt_num}"
                status = "PASS" if report.passed else ("FAIL" if report.failed else "SKIP")
                self.results[lt_id] = status


def print_banner():
    print("=" * 65)
    print("   ELDERSHIELD LOAD TEST RUNNER")
    print("   305 Load Test Cases | SLA Threshold Validation")
    print("=" * 65)
    print(f"   Run started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    print("   Categories:")
    print("     Auth | SMS-Scan | Link-Scan | SafetyScore | Guardian")
    print("     SOS  | PushNotif | Academy  | Database    | Cache")
    print("     WebSocket | API-Gateway | Infra | Security")
    print("     E2E-Journey | Stress | Regression\n")


def run_tests_and_report():
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)
    collector = ResultCollector()

    print(f"[1/2] Running 305 Load Test cases...\n")
    t0 = time.time()

    pytest_args = [
        str(LOAD_TEST_FILE),
        "-q",
        "--tb=short",
        "--no-header",
        "-o", "python_files=eldershield_load_test.py",
        "-o", "python_functions=test_*"
    ]

    exit_code = pytest.main(pytest_args, plugins=[collector])

    duration = time.time() - t0
    print(f"\n   [TIME] Completed in {duration:.1f}s")

    # Generate unified Excel report
    print("\n[2/2] Updating Unified Excel Report with Load Test results...")
    generate_report(load_results=collector.results)

    return exit_code


def main():
    print_banner()
    exit_code = run_tests_and_report()

    print("\n" + "=" * 65)
    if exit_code == 0:
        print("   [SUCCESS] ALL 305 LOAD TESTS PASSED")
        print(f"   [REPORT] Excel Report: reports/ElderShield_Test_Report.xlsx")
    else:
        print(f"   [WARNING] Some load tests failed (Code: {exit_code})")
        print(f"   [REPORT] Review results in: reports/ElderShield_Test_Report.xlsx")
    print("=" * 65)


if __name__ == "__main__":
    main()
