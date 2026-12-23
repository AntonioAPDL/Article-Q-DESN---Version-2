#!/usr/bin/env python3.11
"""Execute the remaining frozen seasonal jobs on Muscat and Jerez."""

import argparse
import concurrent.futures as cf
import csv
import fcntl
import importlib.util
import json
import math
import os
from pathlib import Path
import shlex
import shutil
import signal
import socket
import subprocess
import tempfile
import threading
import time


HERE = Path(__file__).resolve().parents[2]
R_HOME = Path("/data/jaguir26/local/opt/R/4.6.0")
JEREZ = "jerez.be.ucsc.edu"
JROOT = Path("/data/jaguir26/local/src/glofas_seasonal_jerez_20261223")
SSH = ["ssh", "-o", "BatchMode=yes", "-o", "StrictHostKeyChecking=yes",
       "-o", "ConnectTimeout=8", "-o", "ServerAliveInterval=20", "-o", "ServerAliveCountMax=3"]
FIT_FILES = ("fit.csv", "forecast.csv", "trace.csv")
FIT_RECEIPT = "fit.sha256"
ANCHORS = {"input": "7b538744705b33e7e612e46dc15a43541e8d17a3",
           "readout": "cdd891b63d429100550d2603bcb2ff91121350a4"}
CONNECTION_LOCK = threading.Lock()
NEXT_CONNECTION = 0.0


def load(root):
    file = root / "application/scripts/454_glofas_seasonal_campaign.py"
    spec = importlib.util.spec_from_file_location("frozen", file)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def require(ok, why):
    if not ok:
        raise RuntimeError(why)


def pace_connection():
    global NEXT_CONNECTION
    with CONNECTION_LOCK:
        time.sleep(max(0, NEXT_CONNECTION - time.monotonic()))
        NEXT_CONNECTION = time.monotonic() + 0.55


def connect(run, retryable):
    # Pace authentication bursts. Never replay an ambiguous fit disconnect.
    for delay in (0, 2, 5):
        time.sleep(delay)
        pace_connection()
        try:
            return run()
        except subprocess.CalledProcessError as exc:
            if delay == 5 or not retryable(exc):
                if exc.stderr:
                    print(exc.stderr, flush=True)
                raise


def remote(command, **kwargs):
    if kwargs.pop("capture_output", False):
        kwargs["stdout"] = subprocess.PIPE
    kwargs.update(stderr=subprocess.PIPE, text=True)
    return connect(lambda: subprocess.run([*SSH, JEREZ, command], check=True, **kwargs),
                   lambda e: e.returncode == 255 and "kex_exchange_identification:" in (e.stderr or ""))


def sync(sources, destination):
    args = ["rsync", "-rt", "-e", shlex.join(SSH), *map(str, sources), str(destination)]
    connect(lambda: subprocess.run(args, check=True, text=True, stderr=subprocess.PIPE),
            lambda e: e.returncode in (10, 12, 30, 35, 255))


def packet_name(job):
    return job["model_packet_sha256"] + ".rds"


def prepare(module, plan, root):
    require(module.clean_head() == plan["head"] in ANCHORS.values(), "Frozen checkout changed.")
    require(plan["host"].split(".")[0] == "muscat", "Expected a Muscat authority root.")
    require(plan["r_version"] == module.r_version(), "Local R version changed.")
    q = shlex.quote
    # Check frozen sources and numerical libraries before sending any packets.
    checks = remote(
        f"hostname -f; git -C {q(str(module.ROOT))} rev-parse HEAD; "
        f"git -C {q(str(module.ROOT))} status --porcelain; "
        f"{q(str(R_HOME / 'bin/Rscript'))} --version; "
        f"sha256sum {q(str(R_HOME / 'lib64/R/lib/libRblas.so'))} "
        f"{q(str(R_HOME / 'lib64/R/lib/libRlapack.so'))}",
        capture_output=True, text=True,
    ).stdout.splitlines()
    libs = [R_HOME / "lib64/R/lib" / f"libR{n}.so" for n in ("blas", "lapack")]
    require(len(checks) == 5 and checks[0] == JEREZ and checks[1] == plan["head"] and
            checks[2] == plan["r_version"] and
            [x.split()[0] for x in checks[3:]] == [module.digest(x) for x in libs],
            f"Jerez host, revision, clean tree, R or math-library check failed: {checks}")
    with tempfile.TemporaryDirectory(prefix="glofas_packets_") as tmp:
        directory = Path(tmp)
        for job in plan["jobs"]:
            dest = directory / packet_name(job)
            if not dest.exists():
                src = Path(job["model_packet_path"])
                require(module.digest(src) == job["model_packet_sha256"], "Local model packet changed.")
                shutil.copyfile(src, dest)
        sync(sorted(directory.iterdir()), f"{JEREZ}:{JROOT}/packets/")
    print(f"READY {root.name} {module.now()}", flush=True)


def jerez_fit(module, job, cpu, remote_dir, local_dir):
    q = shlex.quote
    job = dict(job, model_packet_path=str(JROOT / "packets" / packet_name(job)))
    require(not any("scoring_packet" in k for k in job), "Never send scoring outcomes to Jerez.")
    local_dir.mkdir(parents=True, exist_ok=True)
    inputs = local_dir / "jerez_inputs.csv"
    module.write_csv(inputs, [job])
    remote(f"mkdir -p {q(str(remote_dir))}")
    sync([inputs], f"{JEREZ}:{remote_dir}/")
    args = ["nice", "-n", "10", "taskset", "-c", str(cpu), str(R_HOME / "bin/Rscript"),
            "--vanilla", str(module.WORKER), "--mode", "fit", "--job", "jerez_inputs.csv",
            "--output", str(remote_dir)]
    thread_env = [f"{key}={value}" for key, value in module.THREADS.items()]
    input_hash = module.digest(inputs)
    work = (f"test \"$(git -C {q(str(module.ROOT))} rev-parse HEAD)\" = {q(module.clean_head())} && "
            f"test -z \"$(git -C {q(str(module.ROOT))} status --porcelain)\" && "
            f"test \"$(sha256sum jerez_inputs.csv | cut -d ' ' -f 1)\" = {input_hash} && "
            f"( ( test -f {FIT_RECEIPT} && sha256sum -c {FIT_RECEIPT} ) || "
            f"( env {shlex.join(thread_env)} {shlex.join(args)} >> fit.log 2>&1 && "
            f"sha256sum {' '.join(FIT_FILES)} jerez_inputs.csv > fit.sha256.tmp && mv fit.sha256.tmp {FIT_RECEIPT} ) )")
    remote(f"cd {q(str(remote_dir))} && flock -n .fit.lock bash -c {q(work)}")
    # Import only complete receipts; no half-written fit is scored.
    with tempfile.TemporaryDirectory(prefix=".jerez_pull_", dir=local_dir) as tmp:
        temp = Path(tmp)
        sync([f"{JEREZ}:{remote_dir}/{n}" for n in (*FIT_FILES, FIT_RECEIPT, "fit.log")], f"{tmp}/")
        hashes = {n: h for h, n in (line.split() for line in (temp / FIT_RECEIPT).read_text().splitlines())}
        if "jerez_inputs.csv" in hashes:
            require(hashes.pop("jerez_inputs.csv") == input_hash, "Jerez receipt belongs to different inputs.")
        else:
            require(remote_dir.parent.name == "parity", "Remote job is missing its input receipt.")
        require(hashes == module.artifact_hashes(temp), "Jerez result hash mismatch.")
        for n in (*FIT_FILES, FIT_RECEIPT, "fit.log"):
            (temp / n).replace(local_dir / ("jerez_fit.log" if n == "fit.log" else n))
    module.write_json(local_dir / "fit_origin.json", {
        "host": JEREZ, "path": str(remote_dir), "cpu": cpu, "at": module.now(),
        "revision": module.clean_head(), "input_sha256": input_hash, "hashes": hashes,
    })
    module.write_json(local_dir / "fit_done.json", hashes)


def validate_parity(module, reference, candidate):
    left, = module.read_csv(reference / "fit.csv")
    right, = module.read_csv(candidate / "fit.csv")
    for k in ("fold_id", "target", "fit_iterations", "terminal_certificate_pass",
              "rhs_tau0_effective", "n_train", "p"):
        require(left[k] == right[k], f"Parity mismatch in {k}")
    a = module.read_csv(reference / "forecast.csv")
    b = module.read_csv(candidate / "forecast.csv")
    require(len(a) == len(b) == 30, "Forecast parity needs 30 rows.")
    for x, y in zip(a, b):
        require(x["date"] == y["date"] and x["horizon"] == y["horizon"], "Parity dates differ.")
    gaps = {key: max(abs(float(x[key]) - float(y[key])) for x, y in zip(a, b))
            for key in ("pred_mean", "pred_sd")}
    require(all(math.isfinite(x) and x <= 1e-7 for x in gaps.values()), f"Parity gaps: {gaps}")
    return gaps


def parity(module, root, plan, cpu, evidence):
    require(evidence.parent.is_dir(), "Prepare the evidence directory first.")
    # One fixed, already completed discrepancy job: about four minutes.
    event = [j for j in plan["jobs"] if j["panel"] == "development" and
             j["target"] == "discrepancy" and j["fold_id"] == "dev14_oct" and j["variant"] == "annual"]
    job, = event
    directory = root / "jobs" / job["job_id"]
    terminal = json.loads((directory / "done.json").read_text())
    require(terminal["fit_hashes"] == module.artifact_hashes(directory), "Parity reference changed.")
    trial = evidence.parent / "parity_fit"
    jerez_fit(module, job, cpu, JROOT / "parity" / job["job_id"], trial)
    gaps = validate_parity(module, directory, trial)
    module.write_json(evidence, {"host": JEREZ, "at": module.now(), "job": job["job_id"],
                                 "gaps": gaps, "host_probe_only": True,
                                 "plan_head": plan["head"], "fit_hashes": module.artifact_hashes(trial)})
    print(gaps, flush=True)


def partition(module, root, jobs, muscat, jerez):
    # Longest jobs first, balancing predicted worker-minutes across both hosts.
    slots = [("muscat", c) for c in muscat] + [("jerez", c) for c in jerez]
    require(slots and muscat, "Keep at least one local slot for pending scores.")
    pending, completed = [], []
    for j in jobs:
        d = root / "jobs" / j["job_id"]
        require(not (d / "running.json").exists(), "Original queue is not drained.")
        if (d / "done.json").exists():
            receipt = json.loads((d / "done.json").read_text())
            require(receipt["fit_hashes"] == module.artifact_hashes(d) and
                    receipt["score_hash"] == module.digest(d / "score.csv"), "Completed job changed.")
            completed.append(j["job_id"])
        else:
            pending.append(j)
    def cost(j):
        return 850 if j["target"] == "reference" else 245
    assigned = {s: [] for s in slots}
    weight = dict.fromkeys(slots, 0)
    for j in sorted(pending, key=lambda j: -cost(j)):
        d = root / "jobs" / j["job_id"]
        failed = d / "failed.json"
        if failed.exists() and json.loads(failed.read_text()).get("host") == JEREZ:
            eligible = [s for s in slots if s[0] == "jerez"]
            require(eligible, "Reconcile the remote receipt in Jerez before changing ownership.")
        elif (d / "fit_done.json").exists() or failed.exists():
            eligible = [s for s in slots if s[0] == "muscat"]
        else:
            eligible = slots
        s = min(eligible, key=lambda s: (weight[s], s))
        assigned[s].append(j)
        weight[s] += cost(j)
    return assigned, completed


def phase(module, root, jobs, plan, evidence, muscat, jerez, retry, panel, workspace):
    assigned, completed = partition(module, root, jobs, muscat, jerez)
    rows = [{"job_id": j["job_id"], "host": host, "cpu": cpu}
            for (host, cpu), queue in assigned.items() for j in queue]
    module.write_json(workspace / f"{panel}_assignment.json", {
        "panel": panel, "at": module.now(), "completed_reused": completed, "pending": rows,
        "parity_sha256": module.digest(evidence),
    })
    original = module.run_job

    def run(slot, job):
        host, cpu = slot
        control = plan["controls"][job["control_id"]]
        directory = root / "jobs" / job["job_id"]
        directory.mkdir(exist_ok=True)
        if host == "jerez" and not (directory / "fit_done.json").exists():
            failed = directory / "failed.json"
            require(retry or not failed.exists(), "Remote failure requires review before retry.")
            running = directory / "running.json"
            module.write_json(running, {"time": module.now(), "host": JEREZ, "cpu": cpu})
            try:
                jerez_fit(module, job, cpu, JROOT / root.name / "jobs" / job["job_id"], directory)
            except Exception as exc:
                module.write_json(directory / "failed.json", {
                    "time": module.now(), "host": JEREZ, "error": str(exc), "review_before_retry": True,
                })
                raise
            finally:
                running.unlink(missing_ok=True)
        original(root, job, control, cpu if host == "muscat" else muscat[0], retry)

    # Submission stops at first failure; in-flight workers finish and retain receipts.
    queues = {s: iter(q) for s, q in assigned.items() if q}
    with cf.ThreadPoolExecutor(max_workers=max(1, len(queues))) as pool:
        active = {pool.submit(run, s, next(q)): s for s, q in queues.items()}
        errors = []
        while active:
            done, _ = cf.wait(active, return_when=cf.FIRST_COMPLETED)
            freed = []
            for future in done:
                freed.append(active.pop(future))
                if future.exception():
                    errors.append(str(future.exception()))
            if not errors:
                for s in freed:
                    if (j := next(queues[s], None)) is not None:
                        active[pool.submit(run, s, j)] = s
    require(not errors, "Dispatch held after worker failure: " + "; ".join(errors))
    return module.phase_rows(root, jobs, plan["controls"])


def cpu_slots(ids, remote_host=False):
    script = "lscpu -p=CPU,CORE,SOCKET"
    raw = (remote(script, capture_output=True, text=True).stdout if remote_host else
           subprocess.check_output(script.split(), text=True))
    cores = {int(cpu): (core, socket) for cpu, core, socket in
             csv.reader(line for line in raw.splitlines() if not line.startswith("#"))}
    require(len(ids) == len(set(ids)) and set(ids) <= cores.keys() and
            len({cores[c] for c in ids}) == len(ids), "Use distinct physical cores on each host.")
    if not remote_host:
        require(set(ids) <= os.sched_getaffinity(0), "Invalid local CPU set.")


def execute(module, root, plan, evidence, muscat, jerez, workspace, retry):
    require(json.loads(evidence.read_text())["host"] == JEREZ and
            json.loads(evidence.read_text())["plan_head"] == ANCHORS["input"],
            "Cross-host parity must pass before dispatch.")
    require(plan["head"] == module.clean_head(), "Wrong source checkout.")
    cpu_slots(muscat)
    cpu_slots(jerez, remote_host=True)
    marker = root / "progress.json"
    plan_hash = module.digest(root / "plan.json")
    with (root / "controller.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if (root / "decision.json").exists():
            print(f"Already complete: {root}", flush=True)
            return
        require(not list((root / "jobs").glob("*/running.json")), "Drain original controller before handoff.")
        workspace.mkdir(parents=True, exist_ok=True)
        companion = plan.get("kind") == "readout_companion"
        shortlisted = {}
        for panel in (("development",) if companion else ("development", "confirmation")):
            jobs = [j for j in plan["jobs"] if j["panel"] == panel and
                    (panel == "development" or shortlisted.get(j["target"]) == j["variant"])]
            module.write_json(marker, {"panel": panel, "jobs": len(jobs), "state": "running",
                "mode": "muscat_jerez", "muscat_cpus": muscat, "jerez_cpus": jerez,
                "controller_pid": os.getpid(), "time": module.now()})
            try:
                rows = phase(module, root, jobs, plan, evidence, muscat, jerez, retry, panel, workspace)
                summary = (module.summarize(rows, module.READOUT_VARIANTS) if companion else module.summarize(rows))
                require(module.digest(root / "plan.json") == plan_hash and module.clean_head() == plan["head"],
                        "Plan or source drifted during execution.")
                module.write_csv(root / f"{panel}_pairs.csv", rows)
                module.write_csv(root / f"{panel}_summary.csv", summary)
                if companion:
                    module.report_readout(root, rows, plan, plan_hash)
                elif panel == "development":
                    shortlisted = module.select(summary)
                    module.write_json(root / "shortlist.json", shortlisted)
            except Exception as exc:
                module.write_json(marker, {"panel": panel, "state": "blocked",
                                          "time": module.now(), "error": str(exc)})
                raise
        if not companion:
            confirmed = module.select(summary)
            module.write_json(root / "decision.json", {
                "finished": module.now(), "head": plan["head"], "plan_sha256": plan_hash,
                "shortlisted": shortlisted, "confirmed": confirmed,
                "next": "review_before_part3" if confirmed else "retain_both_accepted_inputs",
                "parts_3_4_launched": False, "authority_changed": False,
            })
        module.write_json(marker, {"state": "complete", "time": module.now()})


def drain(module, root, workspace):
    """Interrupt the dispatcher only; its pool joins all admitted worker tasks."""
    if (root / "decision.json").exists():
        return
    progress = json.loads((root / "progress.json").read_text())
    require(progress.get("panel") == "development" and progress.get("state") == "running"
            and "mode" not in progress, "Expected a live, original development controller.")
    pid = int(progress["controller_pid"])
    proc = Path("/proc") / str(pid)
    args = (proc / "cmdline").read_bytes().decode().strip("\0").split("\0")
    require(proc.stat().st_uid == os.getuid() and
            "application/scripts/454_glofas_seasonal_campaign.py" in args and
            "run" in args and str(root) in args and (proc / "cwd").resolve() == module.ROOT,
            "Refusing to signal an unrelated process.")
    identity = (proc / "stat").read_text().split(") ", 1)[1].split()[19]
    workspace.mkdir(parents=True, exist_ok=True)
    record = workspace / "drain.json"
    module.write_json(record, {"pid": pid, "process_start_tick": identity,
                               "requested_at": module.now(), "state": "draining"})
    if hasattr(os, "pidfd_open"):
        sigfd = os.pidfd_open(pid)
        try:
            require((proc / "stat").read_text().split(") ", 1)[1].split()[19] == identity,
                    "Controller identity changed before signal.")
            signal.pidfd_send_signal(sigfd, signal.SIGINT)
        finally:
            os.close(sigfd)
    else:
        require((proc / "stat").read_text().split(") ", 1)[1].split()[19] == identity,
                "Controller identity changed before signal.")
        os.kill(pid, signal.SIGINT)
    deadline = time.monotonic() + 2400
    with (root / "controller.lock").open("a") as lock:
        while True:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                require(time.monotonic() < deadline, "Drain exceeded 40 minutes; no force-stop.")
                time.sleep(2)
        require(not list((root / "jobs").glob("*/running.json")), "Drain left unresolved workers.")
        require(not list((root / "jobs").glob("*/failed.json")), "Drain left a failed cell; review.")
        completed = sorted(d.parent.name for d in (root / "jobs").glob("*/done.json"))
        require(bool(completed), "Drain found no completed work.")
        module.write_json(record, {"pid": pid, "process_start_tick": identity,
                                   "at": module.now(), "state": "drained", "completed": completed})
        if (root / "decision.json").exists():
            return
        module.write_json(root / "progress.json", {
            "panel": "development", "time": module.now(), "state": "drained",
            "completed_preserved": len(completed),
        })
        print(f"DRAINED pid={pid}; preserved {len(completed)} completed jobs", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("stage", "parity", "drain", "run", "handoff"))
    parser.add_argument("--runtime", type=Path, required=True)
    parser.add_argument("--worktree", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--workspace", type=Path, required=True)
    parser.add_argument("--muscat", default="")
    parser.add_argument("--jerez", default="")
    parser.add_argument("--retry-failed", action="store_true")
    args = parser.parse_args()
    require(socket.gethostname().split(".")[0] == "muscat", "Coordinate from Muscat only.")
    os.environ["PATH"] = f"{R_HOME / 'bin'}:{os.environ['PATH']}"
    root = args.runtime.resolve(strict=True)
    module = load(args.worktree.resolve(strict=True))
    evidence = args.evidence.resolve()
    plan = json.loads((root / "plan.json").read_text())
    jerez = list(map(int, filter(None, args.jerez.split(","))))
    muscat = list(map(int, filter(None, args.muscat.split(","))))
    if args.action == "stage":
        prepare(module, plan, root)
    elif args.action == "parity":
        require(len(jerez) == 1, "Run only one parity cell.")
        cpu_slots(jerez, remote_host=True)
        parity(module, root, plan, jerez[0], evidence)
    elif args.action == "drain":
        drain(module, root, args.workspace.resolve())
    else:
        if args.action == "handoff":
            require(evidence.is_file() and json.loads(evidence.read_text())["plan_head"] == ANCHORS["input"],
                    "Do not interrupt the original queue until parity passes.")
            cpu_slots(muscat)
            cpu_slots(jerez, remote_host=True)
            drain(module, root, args.workspace.resolve())
        execute(module, root, plan, evidence, muscat, jerez, args.workspace.resolve(), args.retry_failed)


if __name__ == "__main__":
    main()
