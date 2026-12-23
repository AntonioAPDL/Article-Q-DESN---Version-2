#!/usr/bin/env python3
"""Launch the bounded GloFAS method-migration qualification in tmux."""

import argparse
import json
from pathlib import Path
import shlex
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[2]
DEFAULT_RUNTIME = ROOT / "local_trackers/runtime_configs/glofas_qdesn_method_migration_qualification_20261223"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--runtime_root", type=Path, default=DEFAULT_RUNTIME)
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--session", default="glofas_qdesn_migration_20261223")
    args = parser.parse_args()
    if not 1 <= args.workers <= 4:
        raise SystemExit("Qualification workers must be between 1 and 4.")
    runtime = args.runtime_root if args.runtime_root.is_absolute() else ROOT / args.runtime_root
    runtime = runtime.resolve()
    terminal = runtime / "status/qualification.completed.json"
    if terminal.exists():
        print(json.dumps(json.loads(terminal.read_text()), indent=2))
        return 0
    if subprocess.run(["tmux", "has-session", "-t", args.session],
                      stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
        raise SystemExit(f"tmux session already exists: {args.session}")
    runtime.mkdir(parents=True, exist_ok=True)
    command = [sys.executable,
               str(ROOT / "application/scripts/450_run_glofas_qdesn_method_migration_controller.py"),
               "--runtime_root", str(runtime), "--workers", str(args.workers)]
    shell = "cd {} && exec {}".format(shlex.quote(str(ROOT)),
                                      " ".join(shlex.quote(x) for x in command))
    subprocess.run(["tmux", "new-session", "-d", "-s", args.session, shell], check=True)
    print(f"session={args.session}")
    print(f"runtime_root={runtime}")
    print(f"workers={args.workers}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

