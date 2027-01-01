"""Admission for the exact R006 article projection; never rewrite legacy receipts."""
from collections import Counter
import csv
import io
from pathlib import Path
import subprocess

ARTICLE = "56c19de26e5b89be6d3ba41f0eba17d8bc547aba"
REPORT = "0cdb9b8f15f8e0e54af12d895404897647a03517"
BASE = "ce54c280153723f97a2ad46dce33cedefbd8a505"
MANIFEST = "overleaf/article_files.txt"
LEDGER = "docs/reproducibility/r006/data/ledger.csv"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def check_ledger(rows):
    keys = {(r["unit"], r["method"]) for r in rows}
    require(len(keys) == len(rows) == 296, "duplicate or missing study entry")
    require(Counter(r["lane"] for r in rows) == {"MQ":97, "MQ-hold":31, "standalone":168}, "wrong availability")
    pairs = {}
    for r in rows:
        if r["lane"] == "MQ-hold":
            require(r["reason"] and not any(r[k] for k in ("realized", "expected", "baseline", "targets")), "scored or unexplained exclusion")
            continue
        require(r["targets"] == "990", "wrong target count")
        if r["lane"] == "MQ":
            role, likelihood = r["model"].split("_", 1)
            pairs.setdefault((r["N"], r["scenario"], likelihood, r["method"]), {})[role] = float(r["expected"])
    complete = [p for p in pairs.values() if set(p) == {"joint","independent"}]
    require(len(complete) == 41 and sum(p["joint"] < p["independent"] for p in complete) == 11, "incorrect matched comparison")


def verify(root):
    root = Path(root).resolve()
    def git(*args):
        return subprocess.check_output(["git", "-C", str(root), *args])
    def blob(commit, path):
        return git("show", commit + ":" + path)
    for ancestor in (BASE, ARTICLE):
        git("merge-base", "--is-ancestor", ancestor, "HEAD")
    manifest = blob(ARTICLE, MANIFEST)
    require((root / MANIFEST).read_bytes() == manifest, "projection manifest changed")
    paths = [p for p in manifest.decode().splitlines() if p and not p.startswith("#")]
    require(len(set(paths)) == len(paths) == 101, "unexpected article projection")
    for p in paths:
        f = root / p
        require(f.resolve() == f and f.is_file() and f.read_bytes() == blob(ARTICLE,p), "reviewed projection changed: " + p)
    ledger = blob(REPORT, LEDGER)
    if (root / LEDGER).exists():
        require((root / LEDGER).read_bytes() == ledger, "integrated ledger differs from frozen report")
    check_ledger(list(csv.DictReader(io.StringIO(ledger.decode()))))
