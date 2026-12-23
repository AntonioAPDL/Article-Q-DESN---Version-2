#!/usr/bin/env python3
"""Bounded, no-fit qualification controller for the GloFAS Q-DESN migration."""

import argparse
import concurrent.futures
import csv
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from datetime import datetime, timezone


ROOT = Path(__file__).resolve().parents[2]
DEFAULT_RUNTIME = ROOT / "local_trackers/runtime_configs/glofas_qdesn_method_migration_qualification_20261223"
THREAD_ENV = {
    "OMP_NUM_THREADS": "1", "OPENBLAS_NUM_THREADS": "1", "MKL_NUM_THREADS": "1",
    "VECLIB_MAXIMUM_THREADS": "1", "NUMEXPR_NUM_THREADS": "1",
}
TESTS = [
    ("rhs_global_reference", [
        "Rscript", "-e",
        "source('application/R/00_packages.R'); app_set_repo_root(getwd()); "
        "source(app_path('application/R/rhs_global_scale_reference.R')); "
        "g <- app_rhs_reference_tau0(5,100,400,sigma_ref=2); "
        "a <- app_rhs_reference_tau0_al(5,100,400,p0=.25,sigma_ref=2); "
        "e <- app_rhs_reference_tau0_exal(5,100,400,j_ref=.25*.75,sigma_ref=2); "
        "stopifnot(abs(g-(5/95)*(2/20))<1e-15, abs(a-e)<1e-15)",
    ]),
    ("joint_rhs_global_shape", ["Rscript", "application/tests/test_joint_qvp_rhs_global_shape.R"]),
    ("joint_precision_repair", ["Rscript", "application/tests/test_joint_qvp_precision_draw_repair.R"]),
    ("structured_exal", ["Rscript", "application/tests/test_joint_exqdesn_exact_structured_inference.R"]),
    ("exal_dispatch", ["Rscript", "application/tests/test_joint_exqdesn_inference_dispatch.R"]),
    ("unit_member_math", ["Rscript", "application/tests/test_glofas_unit_member_math_reference.R"]),
    ("unit_member_policy", ["Rscript", "application/tests/test_glofas_unit_member_policy.R"]),
    ("unit_member_engine_guard", ["Rscript", "application/tests/test_glofas_unit_member_engine_guard.R"]),
    ("article_authority", [sys.executable, "application/tests/test_glofas_current_article_authority.py"]),
    ("migration_contract", ["Rscript", "application/tests/test_glofas_qdesn_method_migration.R"]),
]


def sha256(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")
    temporary.replace(path)


def run_test(test, logs):
    test_id, command = test
    log = logs / f"{test_id}.log"
    env = os.environ.copy()
    env.update(THREAD_ENV)
    started = datetime.now(timezone.utc)
    with log.open("wb") as stream:
        proc = subprocess.run(command, cwd=ROOT, env=env, stdout=stream,
                              stderr=subprocess.STDOUT, check=False)
    finished = datetime.now(timezone.utc)
    return {
        "test_id": test_id,
        "status": "passed" if proc.returncode == 0 else "failed",
        "exit_code": proc.returncode,
        "started_at": started.isoformat(),
        "finished_at": finished.isoformat(),
        "elapsed_seconds": round((finished - started).total_seconds(), 3),
        "command": " ".join(command),
        "log_path": str(log),
        "log_sha256": sha256(log),
    }


def unlink_if_exists(path):
    try:
        path.unlink()
    except FileNotFoundError:
        pass


def execute(runtime, workers):
    terminal = runtime / "status/qualification.completed.json"
    if terminal.exists():
        print(f"Terminal qualification already exists: {terminal}")
        return 0
    for subdir in ("logs", "status", "qualification", "manifests"):
        (runtime / subdir).mkdir(parents=True, exist_ok=True)
    unlink_if_exists(runtime / "status/qualification.failed.json")
    for stale in (
        runtime / "test_results.csv",
        runtime / "qualification/qualification_checks.csv",
        runtime / "qualification/component_decisions.csv",
        runtime / "qualification/rng_namespace_registry.csv",
        runtime / "qualification/target_contract.json",
        runtime / "qualification/qualification_decision.json",
        runtime / "qualification/QUALIFICATION_REPORT.md",
    ):
        unlink_if_exists(stale)
    started = datetime.now(timezone.utc)
    write_json(runtime / "status/qualification.running.json", {
        "status": "running", "started_at": started.isoformat(),
        "workers": workers, "model_fits_authorized": False,
        "production_promotion_authorized": False,
    })
    source_paths = [
        ROOT / "application/R/glofas_qdesn_method_migration.R",
        ROOT / "application/tests/test_glofas_qdesn_method_migration.R",
        ROOT / "application/scripts/449_run_glofas_qdesn_method_migration_qualification.R",
        ROOT / "application/scripts/450_run_glofas_qdesn_method_migration_controller.py",
        ROOT / "application/scripts/451_launch_glofas_qdesn_method_migration_qualification.py",
        ROOT / "application/scripts/452_check_glofas_qdesn_method_migration_qualification.py",
        ROOT / "docs/implementation_notes/glofas_qdesn_corrected_method_migration_plan_20261223.md",
        Path("/data/jaguir26/local/src/Article-Q-DESN/local_trackers/QDESN_APPLICATION_HANDOFF.md"),
        ROOT / "tables/glofas_hybrid_current_authority.json",
    ]
    with (runtime / "manifests/source_manifest.csv").open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=["path", "size_bytes", "sha256"])
        writer.writeheader()
        for path in source_paths:
            writer.writerow({"path": str(path), "size_bytes": path.stat().st_size,
                             "sha256": sha256(path)})
    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        rows = list(pool.map(lambda item: run_test(item, runtime / "logs"), TESTS))
    results = runtime / "test_results.csv"
    with results.open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    failed = [row for row in rows if row["status"] != "passed"]
    if failed:
        unlink_if_exists(runtime / "status/qualification.running.json")
        write_json(runtime / "status/qualification.failed.json", {
            "status": "failed", "failed_tests": [row["test_id"] for row in failed],
            "finished_at": datetime.now(timezone.utc).isoformat(),
            "production_refit_launched": False,
        })
        return 2
    command = ["Rscript", "application/scripts/449_run_glofas_qdesn_method_migration_qualification.R",
               "--runtime_root", str(runtime), "--test_results", str(results)]
    env = os.environ.copy()
    env.update(THREAD_ENV)
    aggregate_log = runtime / "logs/qualification_aggregate.log"
    with aggregate_log.open("wb") as stream:
        aggregate = subprocess.run(command, cwd=ROOT, env=env, stdout=stream,
                                   stderr=subprocess.STDOUT, check=False)
    if aggregate.returncode != 0:
        unlink_if_exists(runtime / "status/qualification.running.json")
        write_json(runtime / "status/qualification.failed.json", {
            "status": "failed", "failed_stage": "aggregate",
            "finished_at": datetime.now(timezone.utc).isoformat(),
            "aggregate_log_sha256": sha256(aggregate_log),
            "production_refit_launched": False,
        })
        return 3
    decision_path = runtime / "qualification/qualification_decision.json"
    decision = json.loads(decision_path.read_text())
    expected = "REUSE_ACCEPTED_GLOFAS_AUTHORITY_NO_PRODUCTION_REFIT"
    if decision.get("decision") != expected:
        unlink_if_exists(runtime / "status/qualification.running.json")
        write_json(runtime / "status/qualification.failed.json", {
            "status": "failed", "failed_stage": "scientific_decision",
            "decision": decision.get("decision"),
            "finished_at": datetime.now(timezone.utc).isoformat(),
            "production_refit_launched": False,
        })
        return 4
    unlink_if_exists(runtime / "status/qualification.running.json")
    write_json(terminal, {
        "status": "completed", "decision": expected,
        "started_at": started.isoformat(),
        "finished_at": datetime.now(timezone.utc).isoformat(),
        "tests_passed": len(rows), "tests_failed": 0,
        "model_fits_run": 0, "production_refit_launched": False,
        "promotion_launched": False, "decision_sha256": sha256(decision_path),
    })
    return 0


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--runtime_root", type=Path, default=DEFAULT_RUNTIME)
    parser.add_argument("--workers", type=int, default=4)
    args = parser.parse_args()
    if not 1 <= args.workers <= 4:
        raise SystemExit("Qualification workers must be between 1 and 4.")
    runtime = args.runtime_root if args.runtime_root.is_absolute() else ROOT / args.runtime_root
    return execute(runtime.resolve(), args.workers)


if __name__ == "__main__":
    raise SystemExit(main())

