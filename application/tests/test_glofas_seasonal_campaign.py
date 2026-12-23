#!/usr/bin/env python3.11
"""Small decision and manifest regression; no GloFAS fits."""

import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest


path = Path(__file__).resolve().parents[1] / "scripts/454_glofas_seasonal_campaign.py"
spec = importlib.util.spec_from_file_location("seasonal_campaign", path)
campaign = importlib.util.module_from_spec(spec)
spec.loader.exec_module(campaign)


def paired_rows(variant, changes, seeds=(1, 2), certified=True):
    return [
        {
            "target": "reference", "variant": variant, "primary": primary,
            "phase": phase, "wet_season": season, "seed": seed,
            "variant_crps": 1 + (changes[season] if primary == "TRUE" else 0),
            "control_crps": 1, "variant_q95_loss": 1, "control_q95_loss": 1,
            "variant_bias": 0, "control_bias": 0, "terminal_certified": certified,
        }
        for primary, phase in (("TRUE", "operational"), ("TRUE", "march"), ("FALSE", "guardrail"))
        for season in range(4)
        for seed in seeds
    ]


class SeasonalGateTests(unittest.TestCase):
    def test_prefer_simpler_eligible_variant(self):
        simple = paired_rows("annual", [-.03] * 4)
        rich = paired_rows("annual_semi", [-.034] * 4)
        self.assertEqual(campaign.select(campaign.summarize(simple + rich)), {"reference": "annual"})

    def test_reject_one_season_gain_nonconvergence_or_seed_reversal(self):
        cases = [
            paired_rows("annual", [-.3, .03, .03, .03]),
            paired_rows("annual", [-.04] * 4, certified=False),
            paired_rows("annual", [-.1] * 4, seeds=(1,)) +
            paired_rows("annual", [.02] * 4, seeds=(2,)),
        ]
        for pairs in cases:
            self.assertEqual(campaign.select(campaign.summarize(pairs)), {})

    def test_archived_match_matrix(self):
        if len(sys.argv) < 3:
            self.skipTest("pass archived Search III directory and manifest SHA256 to test prepare")
        with tempfile.TemporaryDirectory() as tmp:
            original = campaign.clean_head
            campaign.clean_head = lambda: "manifest_fixture"
            self.addCleanup(setattr, campaign, "clean_head", original)
            out = Path(tmp) / "runtime"
            campaign.prepare(out, Path(sys.argv[1]).resolve(), sys.argv[2])
            plan = campaign.json.loads((out / "plan.json").read_text())
            self.assertEqual(len(plan["controls"]), 108)
            self.assertEqual(len(plan["jobs"]), 324)
            self.assertEqual(sum(j["panel"] == "development" for j in plan["jobs"]), 108)
            self.assertTrue(all(j["prior_mode"] == "fixed_control_tau0" for j in plan["jobs"]))
            self.assertTrue(all("ridge_warm_start_path" not in j and "scoring_packet_path" not in j
                                for j in plan["jobs"]))

    def test_companion_matches_parent_and_has_no_confirmation(self):
        if len(sys.argv) < 4:
            self.skipTest("pass the seasonal parent plan after the archive arguments")
        parent = Path(sys.argv[3]).resolve()
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "companion"
            campaign.prepare_readout(root, parent, campaign.digest(parent))
            plan = campaign.json.loads((root / "plan.json").read_text())
            self.assertEqual(len(plan["jobs"]), 54)
            self.assertEqual(len(plan["controls"]), 18)
            self.assertEqual({j["target"] for j in plan["jobs"]}, {"reference"})
            self.assertEqual({j["panel"] for j in plan["jobs"]}, {"development"})
            self.assertEqual({j["variant"] for j in plan["jobs"]}, set(campaign.READOUT_VARIANTS))
            self.assertTrue(all("scoring_packet_path" not in j for j in plan["jobs"]))


if __name__ == "__main__":
    unittest.main(argv=[sys.argv[0]])
