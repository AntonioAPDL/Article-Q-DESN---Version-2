#!/usr/bin/env python3
"""Report and verify GloFAS method-migration qualification health."""

import argparse
import csv
import hashlib
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
DEFAULT_RUNTIME = ROOT / "local_trackers/runtime_configs/glofas_qdesn_method_migration_qualification_20261223"
EXPECTED_TESTS = 10


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--runtime_root", type=Path, default=DEFAULT_RUNTIME)
    args = parser.parse_args()
    root = args.runtime_root if args.runtime_root.is_absolute() else ROOT / args.runtime_root
    root = root.resolve()
    statuses = {}
    if (root / "status").exists():
        statuses = {path.name.split(".")[1]: path
                    for path in (root / "status").glob("qualification.*.json")}
    state = next((candidate for candidate in ("completed", "failed", "running")
                  if candidate in statuses), "not_started")
    rows = []
    results = root / "test_results.csv"
    if results.exists():
        with results.open(newline="") as stream:
            rows = list(csv.DictReader(stream))
    passed = sum(row.get("status") == "passed" for row in rows)
    failed = sum(row.get("status") == "failed" for row in rows)
    print("| Phase | Total | Passed | Failed | Left | State |")
    print("|---|---:|---:|---:|---:|---|")
    left = max(0, EXPECTED_TESTS - len(rows))
    print(f"| Focused qualification tests | {EXPECTED_TESTS} | {passed} | {failed} | "
          f"{left} | {state} |")
    decision_path = root / "qualification/qualification_decision.json"
    if decision_path.exists():
        decision = json.loads(decision_path.read_text())
        print(f"decision={decision.get('decision')}")
        print(f"decision_sha256={sha256(decision_path)}")
    print(f"runtime_root={root}")
    if state == "failed":
        return 2
    if state != "completed":
        return 1
    terminal = json.loads(statuses["completed"].read_text())
    if terminal.get("decision") != "REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT":
        return 3
    if terminal.get("model_fits_run") != 0 or terminal.get("production_refit_launched") is not False:
        return 4
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

