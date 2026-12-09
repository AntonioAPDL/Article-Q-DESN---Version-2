#!/usr/bin/env python3
"""Launch the bounded Part 1/2 qmix mechanism pilot without touching authority."""

import argparse
import concurrent.futures
import csv
import json
import os
import pathlib
import shlex
import subprocess
import sys
from datetime import datetime, timezone


FAMILIES = ("independent_al", "independent_exal", "joint_al", "joint_exal")


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source-root", required=True)
    parser.add_argument("--runtime-root", required=True)
    parser.add_argument("--posterior-draws", type=int, default=126)
    parser.add_argument("--inner-paths", type=int, default=4)
    parser.add_argument("--report-uniforms", type=int, default=32)
    parser.add_argument("--max-workers", type=int, default=4)
    parser.add_argument("--seed", type=int, default=20261208)
    parser.add_argument("--session-label", default="glofas_qmix_pilot_20261208")
    parser.add_argument("--background", action="store_true")
    parser.add_argument("--foreground", action="store_true")
    return parser.parse_args()


def main():
    args = parse_args()
    repo = pathlib.Path(__file__).resolve().parents[2]
    root = pathlib.Path(args.runtime_root).resolve()
    root.mkdir(parents=True, exist_ok=True)
    (root / "logs").mkdir(exist_ok=True)
    (root / "status").mkdir(exist_ok=True)
    if args.background and not args.foreground:
        command = [sys.executable, str(pathlib.Path(__file__).resolve())]
        for key, value in (
            ("--source-root", args.source_root), ("--runtime-root", str(root)),
            ("--posterior-draws", args.posterior_draws), ("--inner-paths", args.inner_paths),
            ("--report-uniforms", args.report_uniforms), ("--max-workers", args.max_workers),
            ("--seed", args.seed), ("--session-label", args.session_label),
        ):
            command.extend([key, str(value)])
        command.append("--foreground")
        log = root / "logs" / "scheduler.log"
        quoted_command = " ".join(shlex.quote(str(value)) for value in command)
        shell = f"cd {shlex.quote(str(repo))} && {quoted_command} >> {shlex.quote(str(log))} 2>&1"
        subprocess.run(["tmux", "new-session", "-d", "-s", args.session_label, "bash", "-lc", shell], check=True)
        print(f"launched_session={args.session_label}")
        print(f"scheduler_log={log}")
        return 0

    if args.posterior_draws < 2 or args.inner_paths < 2 or args.max_workers < 1:
        raise SystemExit("draw, path, and worker counts are invalid")
    jobs = []
    for part in (1, 2):
        for family in FAMILIES:
            job_id = f"part{part}_{family}_qmix_s{args.posterior_draws}_r{args.inner_paths}"
            jobs.append({"job_id": job_id, "part": part, "model_family": family})
    with (root / "job_manifest.csv").open("w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=jobs[0].keys())
        writer.writeheader(); writer.writerows(jobs)
    metadata = {
        "schema_version": "glofas_recursive_qmix_launcher_v1",
        "created_at": datetime.now(timezone.utc).isoformat(),
        "repo": str(repo), "source_root": str(pathlib.Path(args.source_root).resolve()),
        "runtime_root": str(root), "posterior_draws": args.posterior_draws,
        "inner_paths": args.inner_paths, "max_workers": args.max_workers,
        "qualification_tier": "tier_a_mechanism_replay_only",
        "selection_eligible": False, "article_authority_eligible": False,
    }
    (root / "launch_contract.json").write_text(json.dumps(metadata, indent=2) + "\n")
    env = os.environ.copy()
    for name in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS",
                 "VECLIB_MAXIMUM_THREADS", "NUMEXPR_NUM_THREADS"):
        env[name] = "1"

    def run(job):
        completed = root / "status" / f"{job['job_id']}.completed"
        contract = root / "tables" / f"{job['job_id']}_contract.csv"
        if completed.exists() and contract.exists():
            return str(job["job_id"]), 0
        command = [
            "Rscript", "application/scripts/457_run_glofas_recursive_qmix_pilot.R",
            "--source_root", str(pathlib.Path(args.source_root).resolve()),
            "--runtime_root", str(root), "--job_id", str(job["job_id"]),
            "--part", str(job["part"]), "--model_family", str(job["model_family"]),
            "--posterior_draws", str(args.posterior_draws), "--inner_paths", str(args.inner_paths),
            "--report_uniforms", str(args.report_uniforms), "--seed", str(args.seed),
            "--backend", "cpp",
        ]
        with (root / "logs" / f"{job['job_id']}.log").open("a") as handle:
            proc = subprocess.run(command, cwd=repo, env=env, stdout=handle, stderr=subprocess.STDOUT)
        return str(job["job_id"]), proc.returncode

    failures = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=min(args.max_workers, len(jobs))) as pool:
        for job_id, code in pool.map(run, jobs):
            print(f"job={job_id} exit={code}", flush=True)
            if code != 0: failures.append(job_id)
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
