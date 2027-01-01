"""Exercise R006 checks without changing a frozen payload or opening outcomes."""
from copy import deepcopy
import csv
import importlib.util
import io
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("r006", ROOT / "scripts/r006_appendix_admission.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)


class AdmissionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        data = subprocess.check_output(["git", "show", guard.REPORT + ":" + guard.LEDGER], cwd=ROOT)
        cls.rows = list(csv.DictReader(io.StringIO(data.decode())))

    def test_frozen_ledger(self):
        guard.check_ledger(self.rows)

    def test_duplicate_entry(self):
        with self.assertRaisesRegex(ValueError, "duplicate"):
            guard.check_ledger(self.rows[:-1] + self.rows[:1])

    def test_held_score_rejected(self):
        rows = deepcopy(self.rows)
        next(r for r in rows if r["lane"] == "MQ-hold")["realized"] = "0"
        with self.assertRaisesRegex(ValueError, "exclusion"):
            guard.check_ledger(rows)

    def test_missing_target_rejected(self):
        rows = deepcopy(self.rows)
        next(r for r in rows if r["lane"] == "MQ")["targets"] = "989"
        with self.assertRaisesRegex(ValueError, "target"):
            guard.check_ledger(rows)

    def test_wrong_estimand_or_reference_in_article_rejected(self):
        # A shared local clone has its own working files; no source is edited.
        with tempfile.TemporaryDirectory() as tmp:
            subprocess.run(["git","clone","--quiet","--shared","--no-checkout",str(ROOT),tmp], check=True)
            subprocess.run(["git","-C",tmp,"checkout","--quiet",guard.ARTICLE], check=True)
            f = Path(tmp) / "main.tex"
            original = f.read_text()
            for old,new in [("sample quantile of the","mean of the"),("last 500 training observations","last 1,300 training observations")]:
                self.assertIn(old, original)
                f.write_text(original.replace(old,new,1))
                with self.assertRaisesRegex(ValueError, "projection changed: main.tex"):
                    guard.verify(tmp)


if __name__ == "__main__":
    unittest.main()
