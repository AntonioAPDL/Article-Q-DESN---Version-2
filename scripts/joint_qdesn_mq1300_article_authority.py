#!/usr/bin/env python3.11
"""Authenticate the complete MQ-1300 projection, without loading model objects."""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import itertools
import math
from pathlib import Path, PurePosixPath
import re
import subprocess

PREFIX = "tables/joint_qdesn_mq1300_"
MANIFEST = PREFIX + "article_asset_manifest.csv"
FORECAST = PREFIX + "forecast_figure.tex"
SCORES = PREFIX + "compact_scores.tex"
CROSSINGS = PREFIX + "compact_diagnostics.tex"
FORECAST_PDF = "figures/joint_qdesn_simulation/joint_qdesn_mq1300_forecast.pdf"
HELPER = "scripts/joint_qdesn_mq1300_article_authority.py"
BUILDER = "scripts/build_joint_qdesn_mq1300_article.R"
TEST = "application/tests/test_joint_qdesn_mq1300_article.py"
SOURCE_HEAD = "cbaef58c293e5ad0d8fc9af1377b9e8defc078ef"
BASE_HEAD = "ce54c280153723f97a2ad46dce33cedefbd8a505"
MANIFEST_SHA256 = "cedcdd08a8d78b9bf5b0ba15c71b4b1ecf4bf1065ad5a167ca0e0891c35121e9"
PINS = {
    "coverage": "996bab2607f4bd092153536a89d2f5099aa7263083d677a15eaaad0c8c1734df",
    "scores": "77eefc6995b12536524695ee7a2a41d38a16f5f45af358125d29febd88a871f1",
}
SCENARIOS = (
    "normal_bridge", "laplace_bridge", "gaussian_mixture_bridge",
    "asymmetric_laplace_tail", "student_t_location_scale", "persistent_heavy_tail",
    "regime_shift", "nonlinear_reservoir_friendly",
)
MODELS = ("independent_qdesn_rhs", "joint_qdesn_rhs",
          "independent_exqdesn_rhs", "joint_exqdesn_rhs")
TAU = (.05, .10, .25, .50, .75, .90, .95)
ROLES = {
    "mq_sensitivity": SCORES + "#tab:joint-qdesn-mixture-scores",
    "mq_crossings": CROSSINGS + "#tab:joint-qdesn-mixture-diagnostics",
}
INPUTS = {
    "scores": ("mq_score_summary.csv", "rnnc_score_summary.csv",
               "common_oracle_comparison.csv", "joint_independent_contrasts.csv"),
    "coverage": ("functional_coverage_summary.csv",),
}
COMPACT = {PREFIX + name for names in INPUTS.values() for name in names}
PROVENANCE = PREFIX + "source_bindings.csv"
SPEC = PREFIX + "protocol.csv"
ARTIFACTS = COMPACT | {PROVENANCE, SPEC, FORECAST, SCORES, CROSSINGS, FORECAST_PDF}
FIELDS = ("relative_path", "size_bytes", "sha256")


def require(ok, why):
    if not ok:
        raise ValueError("JOINT_MQ1300_AUTHORITY_INVALID: " + why)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def file_digest(path):
    with open(path, "rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def relative(name):
    path = PurePosixPath(name)
    require(re.fullmatch(r"[A-Za-z0-9_.-]+(?:/[A-Za-z0-9_.-]+)*", name) and
            not any(p in (".", "..") for p in name.split("/")), "unsafe path: " + name)
    return path


def raw(root, name):
    path = Path(root) / relative(name)
    require(path.is_file() and path.resolve() == Path(root).resolve() / name and
            0 < path.stat().st_size < 8 * 1024**2, "missing or unsafe asset: " + name)
    return path.read_bytes()


def rows(data):
    return list(csv.DictReader(io.StringIO(data.decode())))


def keyed(records, names, expected):
    keys = [tuple(r[n] for n in names) for r in records]
    require(len(keys) == len(expected) and set(keys) == expected,
            "incomplete or duplicate keys: " + "/".join(names))
    return dict(zip(keys, records))


def checked_manifest(root, name, expected_sha, exact=None):
    payload = raw(root, name)
    require(digest(payload) == expected_sha, "manifest pin changed: " + name)
    rdr = csv.DictReader(io.StringIO(payload.decode()))
    require(tuple(rdr.fieldnames or ()) == FIELDS, "manifest schema changed")
    result = dict()
    for row in rdr:
        path = row["relative_path"]
        require(path not in result, "duplicate asset: " + path)
        relative(path)
        result[path] = row
    require(result and (exact is None or set(result) == exact), "wrong asset set")
    return result


def verify_files(root, entries):
    for name, row in entries.items():
        path = Path(root) / name
        require(path.is_file() and path.resolve() == Path(root).resolve() / name and
                path.stat().st_size == int(row["size_bytes"]) and
                file_digest(path) == row["sha256"], "size/hash mismatch: " + name)


def same(a, b):
    return math.isclose(float(a), float(b), rel_tol=1e-10, abs_tol=1e-12)


def verify_tables(root):
    def read(name):
        return rows(raw(root, PREFIX + name + ".csv"))
    mq = keyed(read("mq_score_summary"), ("scenario_id", "model_id", "inference_method"),
               set(itertools.product(SCENARIOS, MODELS, ("vb", "mcmc"))))
    rn = keyed(read("rnnc_score_summary"), ("scenario_id",), {(s,) for s in SCENARIOS})
    cp = keyed(read("common_oracle_comparison"), ("scenario_id",), set(rn))
    jt = keyed(read("joint_independent_contrasts"),
               ("scenario_id", "inference_method", "likelihood_family"),
               set(itertools.product(SCENARIOS, ("vb", "mcmc"), ("AL", "exAL"))))
    for (scenario, model, inference), r in mq.items():
        require(r["policy"] == "posterior_predictive_mixture" and
                r["fit_structure"] == ("independent" if model.startswith("independent") else "joint") and
                r["likelihood_family"] == ("exAL" if "exqdesn" in model else "AL") and
                r["draw_coupling"] == ("frozen_product_posterior_per_tau" if model.startswith("independent")
                                       else "native_joint_rows") and
                all(math.isfinite(float(r[k])) and float(r[k]) >= 0 for k in (
                    "posterior_score_mean", "posterior_score_lower", "posterior_score_upper",
                    "posterior_fit_rmse_mean", "posterior_fit_mae_mean", "common_oracle_acrps",
                    "canonical_realized_acrps", "canonical_origin_marginal_oracle_quantile_rmse",
                    "fit_raw_crossing_pairs_mean")) and
                same(r["canonical_origin_marginal_dgp_integrated_acrps"], r["common_oracle_acrps"]) and
                same(float(r["posterior_score_upper"]) - float(r["posterior_score_lower"]),
                     r["posterior_score_interval_width"]) and
                float(r["posterior_score_lower"]) <= float(r["posterior_score_median"]) <= float(r["posterior_score_upper"]) and
                all(r[k] == "0" for k in ("canonical_contract_crossing_pairs",
                    "reconstructed_canonical_crossing_pairs", "fit_contract_crossing_pairs_max")) and
                r["raw_readout_forecast_crossings_available"] == "FALSE",
                "MQ cell violates action, score or crossing contract: " + "/".join((scenario, model, inference)))
    for (s,), r in rn.items():
        pair = cp[(s,)]
        best = min(MODELS, key=lambda m: (float(mq[s, m, "mcmc"]["common_oracle_acrps"]), m))
        require(r["canonical_operator"] == "plugin_type1" and pair["model_id"] == best and
                same(pair["common_oracle_acrps"], mq[s, best, "mcmc"]["common_oracle_acrps"]) and
                same(pair["rnnc_common_oracle_acrps"], r["common_oracle_acrps"]) and
                same(pair["mq_minus_rnnc"], float(pair["common_oracle_acrps"]) - float(r["common_oracle_acrps"])) and
                pair["descriptive_only"] == "TRUE", "RNNC common-bank pairing changed")
    for (s, method, family), r in jt.items():
        suffix = "exqdesn_rhs" if family == "exAL" else "qdesn_rhs"
        j, i = (mq[s, prefix + suffix, method] for prefix in ("joint_", "independent_"))
        overlap = (float(j["posterior_score_lower"]) <= float(i["posterior_score_upper"]) and
                   float(i["posterior_score_lower"]) <= float(j["posterior_score_upper"]))
        require(same(r["joint_minus_independent_mean"],
                     float(j["posterior_score_mean"]) - float(i["posterior_score_mean"])) and
                same(r["width_ratio"], float(j["posterior_score_interval_width"]) /
                     float(i["posterior_score_interval_width"])) and
                (r["marginal_intervals_overlap"] == "TRUE") == overlap and
                r["equivalence_test"] == r["paired_posterior_interval"] == "FALSE",
                "contrast changed or mislabelled")
    cov = read("functional_coverage_summary")
    cells = set(mq) | {(s, "rnnc", "rnnc_posterior") for s in SCENARIOS}
    expected = {(s, m, i, scope, kind, q) for (s, m, i), scope, (kind, q) in itertools.product(
        cells, ("fit", "forecast"), [("tau", str(t)) for t in TAU] +
        [("pooled_equal_tau", ""), ("pooled_acrps_weighted", "")])}
    keyed(cov, ("scenario_id", "model_id", "inference_method", "scope", "level_type", "tau"), expected)
    for r in cov:
        rate, lower, upper = map(float, (r["coverage_95"], r["lower_miss_rate"], r["upper_miss_rate"]))
        require(all(0 <= x <= 1 for x in (rate, lower, upper)) and same(rate + lower + upper, 1) and
                same(r["nominal_coverage"], .95) and float(r["mean_band_width"]) >= 0 and
                int(r["n_time"]) == (1300 if r["scope"] == "fit" else 990),
                "coverage dimensions or semantics changed")
    bindings = rows(raw(root, PROVENANCE))
    expected_bind = {(s, f) for s in SCENARIOS for f in ("mq", "rnnc")} | {("regime_shift", "rnnc_canonical")}
    keyed(bindings, ("scenario_id", "source_family"), expected_bind)
    for r in bindings:
        require(re.fullmatch(r"[a-f0-9]{40}", r["source_head"]) and
                re.fullmatch(r"[a-f0-9]{64}", r["score_sha256"]) and
                r["source_branch"].startswith("work/"), "scientific source identity missing")
    design = keyed(rows(raw(root, SPEC)), ("scenario_id",), set(rn))
    for r in design.values():
        require(all(r[k] == v for k, v in dict(train_first="9701", train_last="11000",
                n_fit="1300", origins="33", horizons="30", n_target="990",
                tau="0.05;0.10;0.25;0.50;0.75;0.90;0.95").items()),
                "design window or levels changed")


def uncomment(text):
    return re.sub(r"(?<!\\)%[^\n]*", "", text)


def requested(root):
    return (Path(root) / MANIFEST).exists() or any(
        "joint_qdesn_mq1300_" in uncomment(raw(root, p).decode())
        for p in ("main.tex", "qdesn-supplement.tex"))


def check_routes(root):
    main, supp = [uncomment(raw(root, p).decode()) for p in ("main.tex", "qdesn-supplement.tex")]
    for doc, pages in ((main, {FORECAST}), (supp, {SCORES, CROSSINGS})):
        seen = re.findall(r"\\input\{([^}]*joint_qdesn_mq1300_[^}]+)\}", doc)
        require(len(seen) == len(pages) and set(seen) == pages, "missing or duplicate active route")
        require("joint_qdesn_corrected_v3_" not in doc, "old and new MQ routes both active")
    require(raw(root, FORECAST).decode().count("{" + FORECAST_PDF + "}") == 1,
            "wrong active forecast figure")


def assets(root):
    entries = checked_manifest(root, MANIFEST, MANIFEST_SHA256, exact=ARTIFACTS)
    verify_files(root, entries)
    verify_tables(root)
    check_routes(root)
    allow = set(raw(root, "overleaf/article_files.txt").decode().splitlines())
    require({MANIFEST, *ARTIFACTS} <= allow and not
            any("joint_qdesn_corrected_v3_" in p for p in allow),
            "article inventory omits current assets or includes superseded MQ assets")
    return set(entries)


def admit(root):
    assets(root)
    return dict(schema="joint-mq1300-predictive-mixture-article-v1", source_head=SOURCE_HEAD,
                manifest=MANIFEST, manifest_sha256=MANIFEST_SHA256, roles=ROLES,
                scientific_authority_replaced=True, article_scores_replaced=True,
                historical_compression_flags_scope="original_20261106_compression_only_not_successor_numerical_equality",
                projection_only_no_new_fits=True)


def dependency_paths(root):
    return assets(root) | {MANIFEST, HELPER, TEST, BUILDER}


def write_csv(path, fields, records):
    with Path(path).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields, lineterminator="\n")
        writer.writeheader()
        writer.writerows(records)


def stage(root, runtime):
    """Stage exact sealed summaries after rechecking source inventories."""
    review = runtime.parents[1]
    head = subprocess.check_output(["git", "-C", str(review), "rev-parse", "HEAD"],
                                   text=True).strip()
    require(head == SOURCE_HEAD, "review checkout moved")
    verified = set()
    for kind, pin in PINS.items():
        directory = runtime / kind
        expected_done = ("CANDIDATE_FUNCTIONAL_COVERAGE_COMPLETE_8_OF_8" if kind == "coverage"
                         else "MQ1300_SCORES_COMPLETE_REVIEW_ONLY")
        require((directory / "DONE").read_text().strip() == expected_done, "wrong or absent DONE")
        entries = checked_manifest(directory, "output_manifest.csv", pin)
        verify_files(directory, entries)
        for row in rows(raw(directory, "source_inventory.csv")):
            key = tuple(row[k] for k in ("source_path", "size_bytes", "sha256"))
            if key not in verified:
                p = Path(key[0])
                require(p.is_file() and p.stat().st_size == int(key[1]) and
                        file_digest(p) == key[2], "upstream evidence changed: " + str(p))
                verified.add(key)
        for name in INPUTS[kind]:
            (root / (PREFIX + name)).write_bytes(raw(directory, name))
    registry = rows(raw(runtime / "scores", "source_registry.csv"))
    inventory = rows(raw(runtime / "scores", "source_inventory.csv"))
    descriptors = []
    for r in registry:
        scenario = r["scenario_id"]
        for family in ("mq", "rnnc"):
            base = Path(r[family + "_root"])
            branch, commit = r[family + "_source_branch"], r[family + "_source_head"]
            actual = subprocess.check_output(["git", "-C", str(base), "rev-parse", "HEAD"],
                                             text=True).strip()
            require(actual == commit, "upstream source checkout moved")
            artifact = "final_score_summary.csv" if family == "mq" else "posterior_score_summary.csv"
            path = (base / artifact).resolve()
            require(any(Path(row["source_path"]) == path and row["sha256"] == file_digest(path)
                        for row in inventory), "source score is not bound")
            descriptors.append(dict(scenario_id=scenario, source_family=family, source_branch=branch,
                source_head=commit, relative_score=r[family + "_runtime_relative"] + "/" + artifact,
                score_sha256=file_digest(path)))
    regime = next(r for r in inventory if r["scenario_id"] == "regime_shift" and
                  r["source_family"] == "rnnc" and Path(r["source_path"]).name == "final_score_summary.csv")
    regime_base = Path(regime["source_path"]).parent
    regime_commit = subprocess.check_output(["git", "-C", str(regime_base), "rev-parse", "HEAD"],
                                            text=True).strip()
    require(regime_commit == "50d9f2eae0304b28780102061e4db780e47f93c5", "RNNC canonical source moved")
    descriptors.append(dict(scenario_id="regime_shift", source_family="rnnc_canonical",
        source_branch="work/joint-qdesn-regime-rnnc-winner-final-comparison-v1-20261204",
        source_head=regime_commit, relative_score="application/cache/" + regime_base.name +
        "/final_score_summary.csv", score_sha256=regime["sha256"]))
    write_csv(root / PROVENANCE, tuple(descriptors[0]), descriptors)
    prot = []
    for r in registry:
        base = Path(r["mq_root"])
        kind = r["mq_packet_kind"]
        context = base / ("context.rds" if kind == "persistent_replay" else "design.rds")
        require(any(k[0] == str(context) for k in verified), "unbound design")
        prot.append(dict(scenario_id=r["scenario_id"], train_first="9701", train_last="11000",
                         n_fit="1300", origins="33", horizons="30", n_target="990",
                         tau="0.05;0.10;0.25;0.50;0.75;0.90;0.95", design_sha256=file_digest(context)))
    write_csv(root / SPEC, tuple(prot[0]), prot)
    verify_tables(root)
    print(f"Verified {len(verified)} unique source receipts and staged {len(COMPACT)} exact compact inputs.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--stage", type=Path)
    mode.add_argument("--seal", action="store_true")
    args = parser.parse_args()
    if args.stage:
        stage(args.root, args.stage.resolve())
    elif args.seal:
        verify_tables(args.root)
        check_routes(args.root)
        entries = [dict(relative_path=p, size_bytes=len(b), sha256=digest(b))
                   for p in sorted(ARTIFACTS) for b in (raw(args.root, p),)]
        write_csv(args.root / MANIFEST, FIELDS, entries)
        print(file_digest(args.root / MANIFEST))
    else:
        admit(args.root)
        print("JOINT_MQ1300_ARTICLE_CHECK=PASS mq_cells=64 rnnc_cells=8 coverage_cells=72 runtime_reads=0")
