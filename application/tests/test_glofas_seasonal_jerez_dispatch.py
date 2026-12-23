#!/usr/bin/env python3.11
"""Operational checks without starting model workers or contacting Jerez."""

import importlib.util
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import Mock, patch


root = Path(__file__).resolve().parents[2]
path = root / "application/scripts/455_dispatch_glofas_seasonal_jerez.py"
spec = importlib.util.spec_from_file_location("dispatch", path)
d = importlib.util.module_from_spec(spec)
spec.loader.exec_module(d)
m = d.load(root)


class DispatchTests(unittest.TestCase):
    def test_preauth_is_retried_but_ambiguous_disconnect_is_held(self):
        ok = Mock()
        exchange = subprocess.CalledProcessError(
            255, "ssh", stderr="kex_exchange_identification: Connection closed by remote host")
        ambiguous = subprocess.CalledProcessError(255, "ssh", stderr="Connection lost")
        with patch.object(d.subprocess, "run", side_effect=[exchange, ok]) as run, \
                patch.object(d, "pace_connection") as pace, patch.object(d.time, "sleep"):
            self.assertIs(d.remote("fit", capture_output=True, text=True), ok)
            self.assertEqual(run.call_count, 2)
            self.assertEqual(pace.call_count, 2)
        with patch.object(d.subprocess, "run", side_effect=ambiguous) as run, \
                patch.object(d, "pace_connection"), patch.object(d.time, "sleep"), patch("builtins.print"):
            with self.assertRaises(subprocess.CalledProcessError):
                d.remote("fit")
            self.assertEqual(run.call_count, 1)

    def test_partition_exactly_once_and_preserve_receipts(self):
        with tempfile.TemporaryDirectory() as directory:
            base = Path(directory)
            jobs = [{"job_id": str(i), "target": "reference" if i < 8 else "discrepancy"}
                    for i in range(20)]
            for job in jobs:
                (base / "jobs" / job["job_id"]).mkdir(parents=True)
            done = base / "jobs/0"
            for fn in (*d.FIT_FILES, "score.csv"):
                (done / fn).write_text(fn)
            m.write_json(done / "done.json", {"fit_hashes": m.artifact_hashes(done),
                         "score_hash": m.digest(done / "score.csv")})
            (base / "jobs/1/fit_done.json").write_text("{}")
            m.write_json(base / "jobs/2/failed.json", {"host": d.JEREZ})
            partition, reused = d.partition(m, base, jobs, [0, 1], [3, 4])
            self.assertEqual(reused, ["0"])
            self.assertCountEqual([j["job_id"] for js in partition.values() for j in js],
                                  [str(i) for i in range(1, 20)])
            self.assertIn("1", [j["job_id"] for s, js in partition.items() if s[0] == "muscat" for j in js])
            self.assertIn("2", [j["job_id"] for s, js in partition.items() if s[0] == "jerez" for j in js])
            (done / "score.csv").write_text("modified")
            with self.assertRaises(RuntimeError):
                d.partition(m, base, jobs, [0, 1], [3, 4])

    def test_controller_interrupt_joins_started_workers(self):
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory)
            code = """
import concurrent.futures as c, pathlib, subprocess, sys
o = pathlib.Path(sys.argv[1])
def work(i):
    (o / f'start{i}').touch()
    subprocess.run([sys.executable, '-c', 'import time; time.sleep(.75)'], check=True)
    (o / f'done{i}').touch()
with c.ThreadPoolExecutor(max_workers=2) as pool:
    active = [pool.submit(work, i) for i in range(2)]
    c.wait(active, return_when=c.FIRST_COMPLETED)
    pool.submit(work, 2).result()
"""
            with subprocess.Popen([sys.executable, "-c", code, directory], stderr=subprocess.PIPE) as p:
                for _ in range(200):
                    if len(list(target.glob("start*"))) == 2:
                        break
                    time.sleep(.005)
                self.assertEqual(len(list(target.glob("start*"))), 2)
                p.send_signal(signal.SIGINT)
                p.communicate(timeout=5)
                self.assertNotEqual(p.returncode, 0)
                self.assertEqual(sorted(x.name for x in target.glob("done*")), ["done0", "done1"])
                self.assertFalse((target / "start2").exists())


if __name__ == "__main__":
    unittest.main()
