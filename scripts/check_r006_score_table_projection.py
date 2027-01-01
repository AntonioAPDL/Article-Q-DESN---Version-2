"""Check all detailed score tables against the frozen public reporting commit."""
import hashlib
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SOURCE = "0cdb9b8f15f8e0e54af12d895404897647a03517"


def verify():
    pins = subprocess.check_output(
        ["git", "show", SOURCE + ":docs/reproducibility/r006/tables.sha256"],
        cwd=ROOT, text=True
    )
    scores = {k + n + ".tex" for k in ("single", "realized", "expected")
              for n in ("500", "1300")}
    seen = set()
    appendix = (ROOT / "qdesn-supplement.tex").read_text()
    for line in pins.splitlines():
        digest, name = line.split()
        if name not in scores:
            continue
        rel = "tables/r006_" + name
        if hashlib.sha256((ROOT / rel).read_bytes()).hexdigest() != digest:
            raise ValueError("Score table differs from frozen report: " + rel)
        if appendix.count(r"\input{" + rel + "}") != 1 or name in seen:
            raise ValueError("Missing or duplicate score table: " + rel)
        seen.add(name)
    if seen != scores:
        raise ValueError("Incomplete frozen score-table inventory")


if __name__ == "__main__":
    verify()
    print("R006 detailed score tables: 6/6 authenticated and referenced")
