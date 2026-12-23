#!/usr/bin/env python3.11
"""Prepare, run, or inspect the bounded Search III seasonal input ablation."""

import argparse
import concurrent.futures
import csv
from datetime import date, timedelta, datetime, timezone
import fcntl
import hashlib
import json
import math
import os
from pathlib import Path
import shutil
from statistics import mean
import subprocess


ROOT = Path(__file__).resolve().parents[2]
WORKER = ROOT / "application/scripts/453_run_glofas_seasonal_ablation.R"
VARIANTS = ("annual", "annual_semi", "annual_semi_slow")
READOUT_VARIANTS = ("direct_annual", "hydro", "hydro_annual")
TARGETS = {
    "reference": ("search3_ref_001", "search3_ref_m040_learned", 20260512),
    "discrepancy": ("search3_dis_007", "search3_dis_m060_fixed16", 20261521),
}
FIREWALL = date(2022, 12, 25)
THREADS = dict.fromkeys(("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS",
                        "VECLIB_MAXIMUM_THREADS", "NUMEXPR_NUM_THREADS", "BLIS_NUM_THREADS"), "1")


def require(value, reason):
    if not value:
        raise RuntimeError(reason)


def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def digest(path):
    with Path(path).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def read_csv(path):
    with Path(path).open(newline="") as stream:
        return list(csv.DictReader(stream))


def write_csv(path, rows):
    temp = path.with_suffix(".tmp")
    with temp.open("w", newline="") as stream:
        if rows:
            writer = csv.DictWriter(stream, fieldnames=list(rows[0]))
            writer.writeheader()
            writer.writerows(rows)
    temp.replace(path)


def write_json(path, value):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(value, indent=2, allow_nan=False) + "\n")
    temp.replace(path)


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True).strip()


def clean_head():
    require(not git("status", "--porcelain"), "Use a clean committed seasonal worktree.")
    return git("rev-parse", "HEAD")


def r_version():
    return subprocess.check_output(["Rscript", "--version"],
                                   text=True, stderr=subprocess.STDOUT).strip()


def prepare(root, source, seal):
    head = clean_head()
    artifact_manifest = source / "tables/artifact_manifest.csv"
    require(digest(artifact_manifest) == seal, "Wrong Search III artifact manifest hash.")
    manifest = {r["relative_path"]: r["sha256"] for r in read_csv(artifact_manifest)}

    def sealed(path):
        path = Path(path).resolve()
        relative = path.relative_to(source).as_posix()
        require(digest(path) == manifest.get(relative), f"Unsealed Search III artifact: {relative}")
        return path

    def table(relative):
        return read_csv(sealed(source / relative))

    packets = {(r["target"], r["fold_id"]): r for r in table("configs/packet_registry.csv")}
    controls = {}
    jobs = []
    source_runtime_seconds = {}
    for stage, panel in (("rhs_screen", "development"), ("confirmation", "confirmation")):
        folder = source / "stages" / stage
        job_table = table(f"stages/{stage}/configs/job_manifest.csv")
        reuse = {r["destination_job_id"]: r for r in
                 table(f"stages/{stage}/configs/reused_score_registry.csv")}
        fits = {r["job_id"]: r for r in table(f"stages/{stage}/tables/fit_summaries_latest.csv")}
        counts = dict.fromkeys(TARGETS, 0)
        for row in job_table:
            target = row["target"]
            anchor, prior, seed = TARGETS[target]
            seeds = {seed} if panel == "development" else {seed, 20260914}
            if ((row.get("base_candidate_id") or row["candidate_id"]) != anchor or
                    row["prior_id"] != prior or int(row["seed"]) not in seeds):
                continue
            counts[target] += 1
            old_id = row["job_id"]
            control_fit = fits[old_id]
            require(control_fit["fit_completed"] == "TRUE" and
                    control_fit["terminal_certificate_pass"] == "TRUE" and
                    control_fit["fit_iterations"] == "200" and
                    control_fit["forecast_backend"] == "cpp_d1_plugin_recursive",
                    f"Bad control fit: {old_id}")
            detail = (Path(reuse[old_id]["score_detail_path"]) if old_id in reuse
                      else folder / "scores" / f"{old_id}_detail.csv")
            detail = sealed(detail)
            packet = packets[target, row["fold_id"]]
            seen = {}
            for kind in ("model", "scoring"):
                path = sealed(packet[f"{kind}_packet_path"])
                h = packet[f"{kind}_packet_sha256"]
                require(manifest[path.relative_to(source).as_posix()] == h,
                        f"Packet hash disagrees with seal: {path}")
                seen[kind] = (str(path), h)
            require(row["model_packet_sha256"] == seen["model"][1], "Control model packet changed.")
            origin = date.fromisoformat(row["origin_date"])
            require(origin + timedelta(days=30) <= FIREWALL and
                    (row["primary_horizon"], row["secondary_horizon"]) == ("28", "30"),
                    f"Protected or mismatched fold: {old_id}")
            controls[old_id] = {
                "detail": str(detail), "sha256": manifest[detail.relative_to(source).as_posix()],
                "score_packet": seen["scoring"][0], "score_sha256": seen["scoring"][1],
            }
            source_runtime_seconds.setdefault(target, []).append(float(control_fit["runtime_seconds"]))
            tau0 = float(control_fit["rhs_tau0_effective"])
            require(math.isfinite(tau0) and tau0 > 0 and row["D"] == "1",
                    f"Invalid control dimensions or prior: {old_id}")
            base = {k: v for k, v in row.items() if k not in {
                "base_candidate_id", "panel", "ridge_warm_start_path", "ridge_warm_start_sha256"
            }}
            for i, variant in enumerate(VARIANTS, 1):
                jobs.append(dict(base, job_id=f"{old_id}__{variant}", control_id=old_id,
                                 panel=panel, variant=variant, prior_mode="fixed_control_tau0",
                                 fixed_control_tau0=tau0, control_n_train=control_fit["n_train"],
                                 control_p=control_fit["p"], model_packet_path=seen["model"][0],
                                 input_dimension=int(row["input_dimension"]) + 2 * i))
        require(all(n == (18 if panel == "development" else 36) for n in counts.values()),
                f"Incomplete matched fold/seed coverage: {panel}, {counts}")
    require(len({j["job_id"] for j in jobs}) == len(jobs), "Duplicate ablation job IDs.")
    version = r_version()
    root.mkdir(parents=True, exist_ok=False)
    (root / "jobs").mkdir()
    write_json(root / "plan.json", {
        "created": now(), "head": head, "host": os.uname().nodename, "search3_seal": seal,
        "r_version": version,
        "controls": controls, "jobs": jobs, "control_runtime_means": {
            k: mean(v) for k, v in source_runtime_seconds.items()
        },
    })


def prepare_readout(root, parent_plan, seal):
    head = clean_head()
    require(digest(parent_plan) == seal, "Wrong parent seasonal plan hash.")
    parent = json.loads(parent_plan.read_text())
    prefix = parent["head"]
    require(git("merge-base", head, prefix) == prefix, "Code is not based on the frozen seasonal worktree.")
    jobs = []
    controls = {}
    for row in parent["jobs"]:
        if not (row["panel"] == "development" and row["target"] == "reference"
                and row["variant"] == "annual"):
            continue
        control = parent["controls"][row["control_id"]]
        require(digest(row["model_packet_path"]) == row["model_packet_sha256"] and
                digest(control["score_packet"]) == control["score_sha256"] and
                digest(control["detail"]) == control["sha256"], "Sealed parent evidence changed.")
        controls[row["control_id"]] = control
        for variant in READOUT_VARIANTS:
            new = dict(row, variant=variant, job_id=f"{row['control_id']}__{variant}",
                       input_dimension=int(row["input_dimension"]) - 2)
            if variant != "direct_annual":
                new.update(method="ridge", prior_id="matched_normal_ridge", n_state_features=0)
            jobs.append(new)
    require(len(jobs) == 54 and len({j["job_id"] for j in jobs}) == 54 and len(controls) == 18,
            "Reference companion must use exactly the 18 paired development folds.")
    version = r_version()
    require(version == parent["r_version"], "R environment disagrees with parent.")
    root.mkdir(parents=True, exist_ok=False)
    (root / "jobs").mkdir()
    write_json(root / "plan.json", {
        "kind": "readout_companion", "created": now(), "head": head, "host": os.uname().nodename,
        "r_version": version, "parent_plan": str(parent_plan), "parent_plan_sha256": seal,
        "controls": controls, "jobs": jobs,
    })


def artifact_hashes(directory):
    return {name: digest(directory / name) for name in ("fit.csv", "forecast.csv", "trace.csv")}


def run_job(root, job, control, cpu, retry):
    directory = root / "jobs" / job["job_id"]
    directory.mkdir(exist_ok=True)
    done, failed, running = (directory / f"{s}.json" for s in ("done", "failed", "running"))
    with (directory / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if done.exists():
            receipt = json.loads(done.read_text())
            require(receipt["fit_hashes"] == artifact_hashes(directory) and
                    receipt["score_hash"] == digest(directory / "score.csv"),
                    f"Completed job evidence changed: {job['job_id']}")
            return
        if failed.exists() and not retry:
            raise RuntimeError(f"{job['job_id']} needs reviewed --retry-failed.")
        failed.unlink(missing_ok=True)
        write_json(running, {"time": now(), "cpu": cpu})
        try:
            def execute(mode, row):
                inputs = directory / f"{mode}_inputs.csv"
                write_csv(inputs, [row])
                with (directory / f"{mode}.log").open("a") as log:
                    log.write(f"{now()} starting {mode} on CPU {cpu}\n")
                    log.flush()
                    subprocess.run(
                        ["nice", "-n", "10", "taskset", "-c", str(cpu), "Rscript", "--vanilla", str(WORKER),
                         "--mode", mode, "--job", str(inputs), "--output", str(directory)],
                        cwd=ROOT, env=dict(os.environ, **THREADS), stdout=log,
                        stderr=subprocess.STDOUT, check=True,
                    )
            fit_done = directory / "fit_done.json"
            if fit_done.exists():
                hashes = json.loads(fit_done.read_text())
                require(hashes == artifact_hashes(directory), "Fit evidence changed before rescore.")
            else:
                execute("fit", job)
                hashes = artifact_hashes(directory)
                write_json(fit_done, hashes)
            execute("score", {"scoring_packet_path": control["score_packet"],
                              "scoring_packet_sha256": control["score_sha256"]})
            write_json(done, {"time": now(), "cpu": cpu, "fit_hashes": hashes,
                              "score_hash": digest(directory / "score.csv")})
        except Exception as exc:
            write_json(failed, {"time": now(), "error": str(exc)})
            raise
        finally:
            running.unlink(missing_ok=True)


def phase_rows(root, jobs, controls):
    rows = []
    for job in jobs:
        directory = root / "jobs" / job["job_id"]
        control = controls[job["control_id"]]
        require(digest(control["detail"]) == control["sha256"], "Control forecast score hash drift.")
        fit, = read_csv(directory / "fit.csv")
        a = read_csv(directory / "score.csv")
        b = read_csv(control["detail"])
        require(len(a) == len(b) == 30, "Expected one value for each of 30 horizons.")
        for h, (candidate, baseline) in enumerate(zip(a, b), 1):
            require(all(candidate[k] == baseline[k] for k in
                        ("target", "origin_date", "date", "fold_id", "horizon", "primary_28"))
                    and int(candidate["horizon"]) == h
                    and abs(float(candidate["observed"]) - float(baseline["observed"])) < 1e-12,
                    "Outcome/date mismatch in paired forecast rows.")
        row = {k: job[k] for k in ("job_id", "target", "variant", "fold_id", "seed",
                                   "wet_season", "phase", "primary")}
        for prefix, data in (("variant", a[:28]), ("control", b[:28])):
            errors = [float(x["pred_mean"]) - float(x["observed"]) for x in data]
            e95 = [-e - 1.64485362695147 * float(x["pred_sd"]) for e, x in zip(errors, data)]
            row[f"{prefix}_crps"] = mean(float(x["crps"]) for x in data)
            row[f"{prefix}_bias"] = mean(errors)
            row[f"{prefix}_q95_loss"] = mean(max(.95 * e, -.05 * e) for e in e95)
            if job.get("variant") in READOUT_VARIANTS:
                # expm1 of the predicted log median, not the predictive mean.
                observed = [math.expm1(float(x["observed"])) for x in data]
                median = [math.expm1(float(x["pred_mean"])) for x in data]
                lower = [math.expm1(float(x["pred_mean"]) - 1.28155156554460 *
                                    float(x["pred_sd"])) for x in data]
                upper = [math.expm1(float(x["pred_mean"]) + 1.28155156554460 *
                                    float(x["pred_sd"])) for x in data]
                error = [y - x for x, y in zip(observed, median)]
                row[f"{prefix}_median_flow_bias"] = mean(error)
                row[f"{prefix}_median_flow_mae"] = mean(map(abs, error))
                row[f"{prefix}_peak_flow_error"] = max(median) - max(observed)
                row[f"{prefix}_peak_timing_days"] = median.index(max(median)) - observed.index(max(observed))
                row[f"{prefix}_80_hit"] = mean(l <= o <= u for l, o, u in zip(lower, observed, upper))
                row[f"{prefix}_80_width"] = mean(u - l for l, u in zip(lower, upper))
        row["delta_crps"] = row["variant_crps"] - row["control_crps"]
        row["terminal_certified"] = (fit["terminal_certificate_pass"] == "TRUE" if job["method"] == "rhs"
                                     else fit["fit_completed"] == "TRUE")
        row["runtime_seconds"] = fit["runtime_seconds"]
        rows.append(row)
    return rows


def summarize(rows, variants=VARIANTS):
    output = []
    for target in TARGETS:
        for variant in variants:
            group = [r for r in rows if r["target"] == target and r["variant"] == variant]
            if not group:
                continue
            main = [r for r in group if r["primary"] == "TRUE"]
            guard = [r for r in group if r["primary"] == "FALSE"]

            def relative(challenger, control):
                require(math.isfinite(challenger) and math.isfinite(control) and control >= 0,
                        "Invalid metric in comparison.")
                if control == 0:
                    return 0.0 if challenger == 0 else math.inf
                return 100 * (challenger / control - 1)

            def change(items, metric="crps"):
                return relative(mean(x[f"variant_{metric}"] for x in items),
                                mean(x[f"control_{metric}"] for x in items))

            by_season = [change([x for x in main if x["wet_season"] == season])
                         for season in sorted({x["wet_season"] for x in main})]
            by_seed = [change([x for x in main if x["seed"] == seed])
                       for seed in sorted({x["seed"] for x in main})]
            phases = sorted({x["phase"] for x in main})
            balanced = {
                key: mean(mean(x[f"{key}_crps"] for x in main if x["phase"] == phase)
                          for phase in phases)
                for key in ("variant", "control")
            }
            overall = relative(balanced["variant"], balanced["control"])
            worst_season, guard_change = max(by_season), change(guard)
            tail = change(main, "q95_loss")
            certified = sum(x["terminal_certified"] for x in group)
            output.append({
                "target": target, "variant": variant, "paired_jobs": len(group),
                "control_phase_balanced_crps": balanced["control"],
                "variant_phase_balanced_crps": balanced["variant"],
                "crps_change_pct": overall,
                "pooled_crps_change_pct": change(main),
                "wet_seasons_improved": sum(x < 0 for x in by_season),
                "worst_wet_season_change_pct": worst_season, "guard_change_pct": guard_change,
                "worst_seed_change_pct": max(by_seed), "q95_loss_change_pct": tail,
                "control_bias": mean(x["control_bias"] for x in main),
                "variant_bias": mean(x["variant_bias"] for x in main),
                "terminal_certified": certified,
                "gate_pass": (overall <= -1 and sum(x < 0 for x in by_season) >= 3
                              and worst_season <= 10 and guard_change <= 10
                              and max(by_seed) < 0 and change(main) < 0 and tail <= 10
                              and certified == len(group)),
            })
    return output


def report_readout(root, rows, plan, plan_hash):
    by_arm = {arm: {r["fold_id"]: r for r in rows if r["variant"] == arm}
              for arm in READOUT_VARIANTS}
    calendar_toggle = []
    for fold, baseline in sorted(by_arm["hydro"].items()):
        variant = by_arm["hydro_annual"][fold]
        calendar_toggle.append({
            "fold_id": fold, "wet_season": baseline["wet_season"], "phase": baseline["phase"],
            "primary": baseline["primary"], "hydro_crps": baseline["variant_crps"],
            "hydro_annual_crps": variant["variant_crps"],
            "annual_minus_no_calendar_crps": variant["variant_crps"] - baseline["variant_crps"],
        })
    write_csv(root / "hydrology_calendar_toggle.csv", calendar_toggle)
    write_json(root / "decision.json", {
        "finished": now(), "head": plan["head"], "plan_sha256": plan_hash,
        "next": "review_with_reservoir_input_ablation", "auto_confirmation": False,
        "parts_3_4_launched": False, "authority_changed": False,
    })


def select(rows):
    selected = {}
    for target in TARGETS:
        eligible = [r for r in rows if r["target"] == target and r["gate_pass"]]
        if eligible:
            best = min(r["crps_change_pct"] for r in eligible)
            selected[target] = next(r["variant"] for r in eligible if r["crps_change_pct"] <= best + .5)
    return selected


def run_phase(root, jobs, plan, cpus, retry):
    # Start both components, then prioritize the longer reference jobs.
    jobs = sorted(jobs, key=lambda j: int(j["n_state_features"]) *
                  (1 if plan.get("kind") == "readout_companion" else -1))
    if len(cpus) > 1 and len({j["target"] for j in jobs}) > 1:
        first_discrepancy = next(i for i, j in enumerate(jobs) if j["target"] == "discrepancy")
        jobs.insert(1, jobs.pop(first_discrepancy))
    with concurrent.futures.ThreadPoolExecutor(max_workers=len(cpus)) as pool:
        queue = iter(jobs)
        active = {}
        broken = []

        def submit(cpu):
            job = next(queue, None)
            if job:
                future = pool.submit(run_job, root, job, plan["controls"][job["control_id"]], cpu, retry)
                active[future] = cpu

        for cpu in cpus:
            submit(cpu)
        while active:
            finished, _ = concurrent.futures.wait(active, return_when=concurrent.futures.FIRST_COMPLETED)
            for future in finished:
                cpu = active.pop(future)
                if future.exception():
                    broken.append(str(future.exception()))
            if not broken:
                for cpu in (c for c in cpus if c not in active.values()):
                    submit(cpu)
        require(not broken, "Stage stopped after outstanding workers drained: " + "; ".join(broken))
    return phase_rows(root, jobs, plan["controls"])


def run(root, cpus, retry):
    plan_path = root / "plan.json"
    plan = json.loads(plan_path.read_text())
    require(clean_head() == plan["head"], "HEAD differs from frozen experiment.")
    require(plan["host"] == os.uname().nodename, "Runtime belongs to another host.")
    require(plan["r_version"] == r_version(), "R version differs from frozen experiment.")
    require(1 <= len(cpus) <= 20 and len(set(cpus)) == len(cpus) and
            set(cpus) <= os.sched_getaffinity(0), "Invalid CPU list, maximum 20 workers.")
    physical = [(
        Path(f"/sys/devices/system/cpu/cpu{cpu}/topology/physical_package_id").read_text().strip(),
        Path(f"/sys/devices/system/cpu/cpu{cpu}/topology/core_id").read_text().strip(),
    ) for cpu in cpus]
    require(len(set(physical)) == len(cpus), "Use at most one worker per physical core.")
    with (root / "controller.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if (root / "decision.json").exists():
            return
        init_hash = digest(plan_path)
        companion = plan.get("kind") == "readout_companion"
        if companion:
            require(digest(plan["parent_plan"]) == plan["parent_plan_sha256"], "Parent plan changed.")
        panels = ("development",) if companion else ("development", "confirmation")
        for panel in panels:
            jobs = [j for j in plan["jobs"] if j["panel"] == panel and
                    (panel == "development" or shortlisted.get(j["target"]) == j["variant"])]
            write_json(root / "progress.json", {"panel": panel, "jobs": len(jobs),
                                               "cpus": cpus, "time": now(), "state": "running",
                                               "controller_pid": os.getpid()})
            try:
                rows = run_phase(root, jobs, plan, cpus, retry)
                summary = summarize(rows, READOUT_VARIANTS if companion else VARIANTS)
                require(digest(plan_path) == init_hash and clean_head() == plan["head"],
                        "Code or manifest drift detected before aggregation.")
                write_csv(root / f"{panel}_pairs.csv", rows)
                write_csv(root / f"{panel}_summary.csv", summary)
                if companion:
                    report_readout(root, rows, plan, init_hash)
                elif panel == "development":
                    shortlisted = select(summary)
                    write_json(root / "shortlist.json", shortlisted)
            except Exception as exc:
                write_json(root / "progress.json", {"panel": panel, "state": "blocked",
                                                   "time": now(), "error": str(exc)})
                raise
        if not companion:
            confirmed = select(summary)
            write_json(root / "decision.json", {
                "finished": now(), "head": plan["head"], "plan_sha256": init_hash,
                "shortlisted": shortlisted, "confirmed": confirmed,
                "next": "review_before_part3" if confirmed else "retain_both_accepted_inputs",
                "parts_3_4_launched": False, "authority_changed": False,
            })
        write_json(root / "progress.json", {"time": now(), "state": "complete"})


def status(root):
    plan = json.loads((root / "plan.json").read_text())
    running_controller = False
    with (root / "controller.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            running_controller = True
    if (root / "progress.json").exists():
        print((root / "progress.json").read_text().strip())
    shortlist = root / "shortlist.json"
    selected = json.loads(shortlist.read_text()) if shortlist.exists() else None
    if (root / "decision.json").exists():
        print((root / "decision.json").read_text().strip())
    print("panel,target,total,done,running,failed,pending")
    for panel in (("development",) if plan.get("kind") == "readout_companion"
                  else ("development", "confirmation")):
        for target in ({j["target"] for j in plan["jobs"]} if plan.get("kind") == "readout_companion" else TARGETS):
            if panel == "confirmation" and selected is None:
                print(f"{panel},{target},gated")
                continue
            dirs = [root / "jobs" / j["job_id"] for j in plan["jobs"]
                    if j["panel"] == panel and j["target"] == target and
                    (panel == "development" or selected.get(target) == j["variant"])]
            states = [next((s for s in ("done", "failed", "running")
                            if (d / f"{s}.json").exists() and (s != "running" or running_controller)),
                           "pending") for d in dirs]
            print(",".join(map(str, [panel, target, len(dirs),
                                    *[states.count(s) for s in ("done", "running", "failed", "pending")]])))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("prepare", "prepare-readout", "run", "status"))
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("--search3", type=Path)
    parser.add_argument("--parent-plan", type=Path)
    parser.add_argument("--seal-sha256")
    parser.add_argument("--cpus")
    parser.add_argument("--retry-failed", action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    if args.action == "prepare":
        require(args.search3 and args.seal_sha256, "Prepare requires the Search III source and seal.")
        prepare(root, args.search3.resolve(strict=True), args.seal_sha256)
    elif args.action == "prepare-readout":
        require(args.parent_plan and args.seal_sha256, "Readout prepare requires parent plan and SHA256.")
        prepare_readout(root, args.parent_plan.resolve(strict=True), args.seal_sha256)
    elif args.action == "run":
        require(args.cpus and all(shutil.which(cmd) for cmd in ("taskset", "nice", "Rscript")),
                "Run requires an explicit CPU list, taskset, nice and Rscript.")
        run(root, list(map(int, args.cpus.split(","))), args.retry_failed)
    else:
        status(root)


if __name__ == "__main__":
    main()
