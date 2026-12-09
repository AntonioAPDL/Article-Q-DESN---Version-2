#!/usr/bin/env python3
"""Launch the isolated Part 4 qmix-prior alternative dependency graph."""

import argparse
import csv
import os
import re
import shlex
import subprocess
import sys
import time
from pathlib import Path


THREAD_ENV = {
    "OMP_NUM_THREADS": "1",
    "OPENBLAS_NUM_THREADS": "1",
    "MKL_NUM_THREADS": "1",
    "VECLIB_MAXIMUM_THREADS": "1",
    "NUMEXPR_NUM_THREADS": "1",
}


def read_jobs(root):
    with (root / "configs/part4_model_manifest.csv").open(newline="") as handle:
        rows = list(csv.DictReader(handle))
    jobs = {row["run_id"]: row for row in rows}
    if len(jobs) != 16 or len(rows) != 16:
        raise RuntimeError("Expected exactly 16 unique Part 4 quantile jobs")
    return jobs


def dependencies(row):
    return [value for value in row.get("dependencies", "").split("|") if value]


def state(root, job_id):
    status = root / "status"
    for value in ("failed", "completed", "running"):
        if (status / f"{job_id}.{value}").exists():
            return value
    return "pending"


def session_name(job_id):
    clean = re.sub(r"[^A-Za-z0-9_]", "_", job_id)
    return f"g4qm_{clean[-60:]}"


def tmux_sessions():
    result = subprocess.run(
        ["tmux", "list-sessions", "-F", "#{session_name}"],
        universal_newlines=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        check=False,
    )
    return set(result.stdout.splitlines()) if result.returncode == 0 else set()


def launch_job(repo, root, row):
    job_id = row["run_id"]
    wrapper = root / "logs" / f"{job_id}.sh"
    log = root / "logs" / f"{job_id}.log"
    lines = ["#!/usr/bin/env bash", "set -euo pipefail"]
    lines.extend(f"export {key}={value}" for key, value in THREAD_ENV.items())
    lines.extend([
        f"cd {shlex.quote(str(repo))}",
        "exec Rscript application/scripts/386_run_glofas_part4_latent_family_job.R "
        f"--runtime_root {shlex.quote(str(root))} --job_id {shlex.quote(job_id)}",
    ])
    wrapper.write_text("\n".join(lines) + "\n")
    wrapper.chmod(0o750)
    command = f"bash {shlex.quote(str(wrapper))} >> {shlex.quote(str(log))} 2>&1"
    subprocess.run(["tmux", "new-session", "-d", "-s", session_name(job_id), command], check=True)


def controller(repo, root, workers, poll_seconds):
    jobs = read_jobs(root)
    scheduler_log = root / "logs/scheduler.log"
    while True:
        states = {job_id: state(root, job_id) for job_id in jobs}
        counts = {value: sum(status == value for status in states.values()) for value in ("completed", "running", "failed", "pending")}
        with scheduler_log.open("a") as handle:
            handle.write(f"{time.strftime('%Y-%m-%dT%H:%M:%S%z')} {counts}\n")
        if counts["failed"]:
            (root / "status/scheduler.failed").write_text("one_or_more_jobs_failed\n")
            return 2
        if counts["completed"] == len(jobs):
            (root / "status/scheduler.completed").write_text(time.strftime("%Y-%m-%dT%H:%M:%S%z") + "\n")
            return 0
        sessions = tmux_sessions()
        for job_id, job_state in states.items():
            if job_state == "running" and session_name(job_id) not in sessions:
                (root / "status/scheduler.failed").write_text(f"stale_running_marker={job_id}\n")
                return 3
        slots = max(0, workers - counts["running"])
        ready = []
        for job_id, row in jobs.items():
            if states[job_id] != "pending":
                continue
            if all((root / "status" / f"{parent}.completed").exists() for parent in dependencies(row)):
                ready.append(row)
        for row in ready[:slots]:
            launch_job(repo, root, row)
        time.sleep(poll_seconds)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--runtime-root", required=True)
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--poll-seconds", type=int, default=60)
    parser.add_argument("--controller", action="store_true")
    args = parser.parse_args()
    repo = Path(__file__).resolve().parents[2]
    root = Path(args.runtime_root).resolve()
    if not (1 <= args.workers <= 8):
        raise RuntimeError("Part 4 qmix worker count must be between 1 and 8")
    readiness = root / "configs/readiness.json"
    if not readiness.exists() or not (root / "objects/part4_normal_driver_prior.rds").exists():
        raise RuntimeError("Part 4 qmix runtime is not prepared")
    if args.controller:
        return controller(repo, root, args.workers, args.poll_seconds)
    name = "glofas_part4_qmix_alt_scheduler"
    if name in tmux_sessions():
        raise RuntimeError(f"tmux session already exists: {name}")
    command = [sys.executable, str(Path(__file__).resolve()), "--runtime-root", str(root),
               "--workers", str(args.workers), "--poll-seconds", str(args.poll_seconds), "--controller"]
    env_prefix = " ".join(f"{key}={value}" for key, value in THREAD_ENV.items())
    shell_command = env_prefix + " " + " ".join(shlex.quote(value) for value in command)
    subprocess.run(["tmux", "new-session", "-d", "-s", name, shell_command], check=True)
    print(f"PART4_QMIX_SCHEDULER_STARTED session={name} runtime_root={root} workers={args.workers}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
