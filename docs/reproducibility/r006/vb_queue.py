"""V58 VB-only controller. No approvals, observation generator or automatic retries."""
import csv
import fcntl
import hashlib
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import time
from zoneinfo import ZoneInfo
from datetime import datetime

HERE = Path(__file__).resolve().parent


def sha(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def require(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def safe(sample):
    return (sample["ram"] >= 192 and sample["disk"] >= 150
            and sample["inodes"] > 100000 and sample["iowait"] < .05)


def slots(a, b, active):
    require(a["host"] == b["host"] and a["boot"] == b["boot"], "host changed")
    if not (safe(a) and safe(b) and 120 <= b["time"] - a["time"] <= 360):
        return []
    free = sorted((set(a["free"]) & set(b["free"])) - set(active))
    return free[8:8 + max(0, 8-len(active))]


def read_release(run, digest):
    path = run / "release.csv"
    require(sha(path) == digest, "unverified release")
    with path.open() as f:
        rows = list(csv.DictReader(f))
    with (HERE / "data/training_match.csv").open() as f:
        allowed = {i: r["key"] for i, r in enumerate(csv.DictReader(f), 1)}
    require(rows and len(rows) == len({int(r["id"]) for r in rows}), "duplicate or empty")
    require(len({r["last"] for r in rows}) == 1, "mixed release")
    if rows[0]["last"] == "1":
        require(len(rows) == 1, "one block before expansion")
    else:
        require(len({r["observer"] for r in rows}) == 1 and rows[0]["observer"],
                "missing observer")
        review = json.loads((run / "first_review.json").read_text())
        require(review["decision"] == "ACCEPT" and review["release"] == digest
                and review["id"] in {int(r["id"]) for r in rows}, "missing first review")
        block = run / str(review["id"]) / "block01.rds"
        require(sha(block) == review["block_sha"] == Path(str(block)+".sha").read_text().strip(),
                "first block mismatch")
    for r in rows:
        require(r["key"] == allowed[int(r["id"])] and r["scope"] == "VB_ISSUE_ONLY"
                and r["last"] in ("1", "33") and r["host"] == socket.gethostname()
                and time.time() < int(r["expires"]) <= time.time() + 72*3600,
                "invalid authorization")
    return sorted(rows, key=lambda r: -int(r["key"].split("/")[2]))


def verified_blocks(dest, last):
    paths = [dest / f"block{i:02d}.rds" for i in range(1, last + 1)]
    seals = [p.with_suffix(".rds.sha") for p in paths]
    if set(dest.glob("block*.rds*")) != set(paths + seals):
        return False
    return all(0 < p.stat().st_size < 2**24 and sha(p).encode() == s.read_bytes().strip()
               for p, s in zip(paths, seals))


def run_queue(root, run, digest):
    os.umask(0o077)
    lock = (run / "owner").open("a")
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    require(not list(run.glob("*/claim")), "check stale or active claims")
    require(socket.gethostname() in ("muscat.be.ucsc.edu", "jerez.be.ucsc.edu"), "host")
    require(sha(root / "capacity.py") ==
            "bc93f629064976895034c15a26dfa45fa2e5ed42fd65d626042876bfa2a1b20a", "capacity")
    sys.path.insert(0, str(root))
    from capacity import capacity
    os.chdir(run)
    pending = read_release(run, digest)
    last_block = int(pending[0]["last"])
    expiry = min(int(r["expires"]) for r in pending)
    active, done, held = {}, [], {}
    last = None
    guard = run / "DRAIN"
    heartbeat = run / "heartbeat"
    env = dict(PATH=os.environ["PATH"], HOME=os.environ["HOME"], TZ="America/New_York",
               R_LIBS_USER=str(root / "lib"), OPENBLAS_NUM_THREADS="1", MKL_NUM_THREADS="1",
               OMP_NUM_THREADS="1", RCPP_PARALLEL_NUM_THREADS="1", LANG="C.UTF-8")
    try:
        while True:
            if time.time() >= expiry or sha(run / "release.csv") != digest:
                guard.touch()
            if not guard.exists():
                heartbeat.touch()
            for cpu, (i, proc, claim) in list(active.items()):
                code = proc.poll()
                if code is not None:
                    if code or not verified_blocks(claim.parent, last_block):
                        held[i] = code or "invalid block receipts"
                        (claim.parent / "REVIEW").touch()
                    else:
                        done.append(i)
                    claim.unlink()
                    del active[cpu]
            if (pending or active) and not guard.exists() and (last is None or time.time()-last["time"] >= 120):
                sample = capacity()
                if not safe(sample):
                    guard.touch()
                available = slots(last, sample, active) if last else []
                last = sample
                for cpu in available:
                    if not pending or guard.exists():
                        break
                    read_release(run, digest)
                    subprocess.run(["sha256sum","--quiet","-c","inputs.sha256","vb.sha256"],
                                   cwd=HERE, check=True)
                    row = pending.pop(0)
                    i = int(row["id"])
                    dest = run / str(i)
                    dest.mkdir(exist_ok=True)
                    require(not (dest / "REVIEW").exists(), "unresolved failure")
                    claim = dest / "claim"
                    claim.touch(exist_ok=False)
                    with (dest / "worker.log").open("ab") as log:
                        proc = subprocess.Popen(["taskset","-c",str(cpu),"nice","-n","19",
                            "Rscript","--vanilla","vb_worker.R",str(root),str(dest),str(i),digest],
                            cwd=HERE, env=env, stdout=log, stderr=subprocess.STDOUT)
                    active[cpu] = (i, proc, claim)
            status = dict(boston=datetime.now(ZoneInfo("America/New_York")).isoformat(),
                          pending=[r["id"] for r in pending], active={i:p.pid for i,p,_ in active.values()},
                          done=done, held=held, drain=guard.exists(), capacity=last,
                          sealed=sum(len(list((run/str(i)).glob("block*.rds.sha")))
                                     for i in range(1,85)))
            temp = run / "status.tmp"
            temp.write_text(json.dumps(status, indent=2))
            temp.replace(run / "status.json")
            if not active and (guard.exists() or not pending):
                return int(bool(held or pending or guard.exists()))
            time.sleep(30)
    except BaseException:
        guard.touch()
        raise
    finally:
        heartbeat.unlink(missing_ok=True)
        lock.close()


if __name__ == "__main__":
    root, run, digest = sys.argv[1:]
    sys.exit(run_queue(Path(root).resolve(), Path(run).resolve(), digest))
