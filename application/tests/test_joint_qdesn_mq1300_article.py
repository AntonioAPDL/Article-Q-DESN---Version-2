#!/usr/bin/env python3.11
"""Projection rebuild and negative admission tests on compact evidence only."""
from __future__ import annotations

import importlib.util
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("mq1300_authority", ROOT / "scripts/joint_qdesn_mq1300_article_authority.py")
A = importlib.util.module_from_spec(spec)
spec.loader.exec_module(A)


class ProjectionTests(unittest.TestCase):
    def fixture(self):
        temp = tempfile.TemporaryDirectory(prefix="mq1300_projection_")
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        for name in A.ARTIFACTS | {A.MANIFEST, "main.tex", "qdesn-supplement.tex",
                                   "overleaf/article_files.txt"}:
            path = root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / name, path)
        return root

    def test_compact_materialization_is_byte_deterministic(self):
        self.assertEqual(A.assets(ROOT), A.ARTIFACTS)
        with tempfile.TemporaryDirectory(prefix="mq1300_rebuild_") as temp:
            subprocess.run(["/data/jaguir26/local/opt/R/4.6.0/bin/Rscript", str(ROOT / A.BUILDER),
                            str(ROOT), temp], check=True)
            for name in A.ARTIFACTS - A.COMPACT - {A.PROVENANCE, A.SPEC}:
                self.assertEqual((ROOT / name).read_bytes(), (Path(temp) / name).read_bytes(), name)

    def mutate(self, filename, before, after, checker, expected):
        root = self.fixture()
        path = root / filename
        text = path.read_text()
        self.assertIn(before, text)
        path.write_text(text.replace(before, after, 1))
        with self.assertRaisesRegex(ValueError, expected):
            checker(root)

    def test_receipt_payload_is_pinned(self):
        self.mutate(A.MANIFEST, "relative_path,size_bytes,sha256", "name,size_bytes,sha256",
                    A.assets, "manifest pin changed")
        self.mutate(A.SCORES, "Oracle aCRPS", "Model aCRPS", A.assets, "size/hash mismatch")

    def test_stale_mixed_or_missing_routes_rejected(self):
        before = r"\input{" + A.FORECAST + "}"
        self.mutate("main.tex", before, "% " + before, A.assets, "missing or duplicate active route")
        self.mutate("main.tex", before, before + "\n" +
                    r"\input{tables/joint_qdesn_corrected_v3_forecast_figure.tex}",
                    A.assets, "old and new MQ routes both active")
        root = self.fixture()
        (root / A.MANIFEST).unlink()
        self.assertTrue(A.requested(root))
        with self.assertRaisesRegex(ValueError, "missing or unsafe asset"):
            A.assets(root)

    def test_semantic_contract_rejects_bad_cell_keys_or_operator(self):
        name = A.PREFIX + "mq_score_summary.csv"
        self.mutate(name, "posterior_predictive_mixture", "mean_features",
                    A.verify_tables, "crossing contract")
        root = self.fixture()
        path = root / name
        text = path.read_text().splitlines()
        path.write_text("\n".join([*text[:-1], text[1]]) + "\n")
        with self.assertRaisesRegex(ValueError, "incomplete or duplicate keys"):
            A.verify_tables(root)
        self.mutate(A.SPEC, ",1300,", ",500,", A.verify_tables, "design window")

    def test_unsafe_manifest_paths(self):
        for path in ("../runtime.rds", "tables/../runtime.rds", "/tmp/abc", "a//b"):
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "unsafe path"):
                A.relative(path)

    def test_upload_inventory_rejects_historical_or_missing_projection(self):
        self.mutate("overleaf/article_files.txt", A.FORECAST_PDF, "",
                    A.assets, "article inventory omits")
        self.mutate("overleaf/article_files.txt", A.FORECAST_PDF,
                    A.FORECAST_PDF + "\ntables/joint_qdesn_corrected_v3_compact_scores.tex",
                    A.assets, "includes superseded")


if __name__ == "__main__":
    unittest.main()
