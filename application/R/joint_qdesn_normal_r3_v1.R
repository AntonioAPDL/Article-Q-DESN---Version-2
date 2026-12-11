# Reservoir-seed robustness confirmation for the frozen Normal Bridge frontier.

app_joint_normal_r3_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config", "joint_qdesn_normal_r3_v1_execution.csv")

app_joint_normal_r3_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_normal_r3_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "Normal Bridge R3 contract")
  if (anyDuplicated(table$name)) stop("Normal Bridge R3 contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Normal Bridge R3 field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  intvec <- function(name) as.integer(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_parent_head = value("required_control_parent_head"),
    control_branch = value("required_control_branch"),
    required_hostname = value("required_hostname"),
    r2_manifest_sha256 = value("required_r2_manifest_sha256"),
    r2_decision_sha256 = value("required_r2_decision_sha256"),
    r2_oracle_manifest_sha256 = value("required_r2_oracle_manifest_sha256"),
    r3_plan_sha256 = value("required_r3_plan_sha256"),
    r2_worker_count = as.integer(value("required_r2_worker_count")),
    candidate_count = as.integer(value("r3_candidate_count")),
    fixture_count = as.integer(value("fixture_count")),
    reservoir_seed_offsets = intvec("reservoir_seed_offsets"),
    worker_count = as.integer(value("r3_worker_count")),
    origins = intvec("calibration_origins"),
    incumbent_id = value("incumbent_candidate_id"),
    pre_r2_winner_id = value("pre_r2_winner_id"),
    authority_id = value("historical_authority_id"),
    minimum_favorable_seeds = as.integer(value("minimum_favorable_seeds")),
    minimum_favorable_contexts = as.integer(value("minimum_favorable_contexts")),
    shortlist_count = as.integer(value("shortlist_count")),
    score_tolerance = as.numeric(value("score_improvement_tolerance")),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
}

app_joint_normal_r3_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NORMAL_R3:", message), call. = FALSE)
}

app_joint_normal_r3_control_state <- function(control_root) {
  git <- function(...) {
    out <- system2("git", c("-C", control_root, ...), stdout = TRUE, stderr = TRUE)
    if (!length(out) || !is.null(attr(out, "status"))) {
      stop("Could not read the R3 control Git state.", call. = FALSE)
    }
    trimws(out[[1L]])
  }
  list(head = git("rev-parse", "HEAD"), branch = git("branch", "--show-current"),
    module_sha256 = app_sha256_file(file.path(control_root, "application", "R",
      "joint_qdesn_normal_r3_v1.R")))
}

app_joint_normal_r3_plan_hash <- function(scenario_root) {
  path <- file.path(scenario_root, "r3_plan.sha256")
  if (!file.exists(path)) stop("Normal Bridge R3 plan hash is absent.", call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_normal_r3_worker_reusable <- function(directory, scientific_head, plan_sha256,
    control_head, control_module_sha256, control_branch) {
  if (!app_joint_aoa_worker_reusable(directory, scientific_head, plan_sha256)) {
    return(FALSE)
  }
  summary <- tryCatch(app_read_csv(file.path(directory, "summary.csv")),
    error = function(e) NULL)
  !is.null(summary) && nrow(summary) == 1L &&
    "control_git_head" %in% names(summary) &&
    "control_module_sha256" %in% names(summary) &&
    "control_git_branch" %in% names(summary) &&
    identical(summary$control_git_head[[1L]], control_head) &&
    identical(summary$control_module_sha256[[1L]], control_module_sha256) &&
    identical(summary$control_git_branch[[1L]], control_branch)
}

app_joint_normal_r3_verify_r2 <- function(scenario_root, contract) {
  require <- app_joint_normal_r3_require
  paths <- file.path(scenario_root, c("r2_final_manifest.csv", "r2_decision.csv",
    "r2_oracle_final_manifest.csv", "r3_worker_plan.csv", "r3_plan.sha256"))
  require(all(file.exists(paths)), "R2 closeout or frozen R3 plan is incomplete")
  require(identical(app_sha256_file(paths[[1L]]), contract$r2_manifest_sha256) &&
    identical(app_sha256_file(paths[[2L]]), contract$r2_decision_sha256) &&
    identical(app_sha256_file(paths[[3L]]), contract$r2_oracle_manifest_sha256) &&
    identical(app_sha256_file(paths[[4L]]), contract$r3_plan_sha256) &&
    identical(readLines(paths[[5L]], warn = FALSE)[[1L]], contract$r3_plan_sha256),
    "R2 closeout or R3 plan identity changed")
  r2_verified <- app_joint_shared_verify_manifest(scenario_root, paths[[1L]])
  oracle_verified <- app_joint_shared_verify_manifest(scenario_root, paths[[3L]])
  require(nrow(r2_verified) > 0L && all(r2_verified$verified) &&
    nrow(oracle_verified) > 0L && all(oracle_verified$verified),
    "R2 or full-origin oracle manifest does not verify")
  decision <- app_read_csv(paths[[2L]])
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "R2_COMPLETE_R3_FROZEN_NOT_LAUNCHED") &&
    as.integer(decision$terminal_workers[[1L]]) == contract$r2_worker_count &&
    as.integer(decision$failed_workers[[1L]]) == 0L &&
    as.integer(decision$contract_disqualified_workers[[1L]]) == 0L &&
    identical(decision$selected_candidate_id[[1L]], contract$incumbent_id) &&
    identical(decision$pre_r2_winner_id[[1L]], contract$pre_r2_winner_id) &&
    app_as_bool_vec(decision$pre_r2_winner_retained_as_reference)[[1L]] &&
    identical(decision$historical_authority_id[[1L]], contract$authority_id) &&
    app_as_bool_vec(decision$historical_authority_retained_as_reference)[[1L]] &&
    !app_as_bool_vec(decision$r3_launched)[[1L]] &&
    !app_as_bool_vec(decision$protected_rows_opened)[[1L]] &&
    !app_as_bool_vec(decision$article_updated)[[1L]],
    "R2 decision does not authorize R3")
  invisible(TRUE)
}

app_joint_normal_r3_plan_audit <- function(scenario_root, contract) {
  plan <- app_read_csv(file.path(scenario_root, "r3_worker_plan.csv"))
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  candidate_context <- paste(plan$candidate_id, plan$replicate_id,
    plan$reservoir_seed_offset, sep = "::")
  candidates <- plan[!duplicated(plan$candidate_id), , drop = FALSE]
  candidate_seed <- plan[!duplicated(paste(plan$candidate_id,
    plan$reservoir_seed_offset, sep = "::")), , drop = FALSE]
  fixture_index <- match(plan$replicate_id, fixtures$replicate_id)
  expected_execution <- vapply(seq_len(nrow(candidate_seed)), function(i) {
    app_joint_qvp_sha256_text(paste(candidate_seed$structural_signature[[i]],
      candidate_seed$reservoir_seed[[i]], candidate_seed$rho_regime[[i]], sep = "|"))
  }, character(1L))
  checks <- c(worker_rows = nrow(plan) == contract$worker_count,
    candidate_rows = nrow(candidates) == contract$candidate_count,
    worker_ids = identical(sort(as.integer(plan$r3_worker_id)),
      seq_len(contract$worker_count)),
    contexts_unique = !anyDuplicated(candidate_context),
    contexts_balanced = all(table(plan$candidate_id) ==
      contract$fixture_count * length(contract$reservoir_seed_offsets)),
    fixtures_balanced = all(table(plan$candidate_id, plan$replicate_id) ==
      length(contract$reservoir_seed_offsets)),
    offsets_frozen = identical(sort(unique(as.integer(plan$reservoir_seed_offset))),
      contract$reservoir_seed_offsets),
    seed_formula = all(as.integer(plan$reservoir_seed) ==
      as.integer(plan$base_reservoir_seed) + as.integer(plan$reservoir_seed_offset)),
    execution_identity = identical(candidate_seed$execution_signature,
      expected_execution),
    fixture_identity = !anyNA(fixture_index) &&
      all(plan$dgp_seed == fixtures$dgp_seed[fixture_index]) &&
      all(plan$fixture_path == fixtures$fixture_path[fixture_index]),
    fixture_hashes = all(vapply(seq_len(nrow(fixtures)), function(i) {
      file.exists(fixtures$fixture_path[[i]]) &&
        identical(app_sha256_file(fixtures$fixture_path[[i]]), fixtures$sha256[[i]])
    }, logical(1L))),
    origins_frozen = all(plan$origin_indices == paste(contract$origins, collapse = ";")),
    signatures_unique = !anyDuplicated(candidates$structural_signature),
    joint_eligible = all(app_as_bool_vec(candidates$joint_backend_eligible)),
    nondiagnostic = !any(app_as_bool_vec(candidates$diagnostic_only)),
    authority_once = sum(candidates$candidate_id == contract$authority_id) == 1L,
    pre_r2_winner_once = sum(candidates$candidate_id ==
      contract$pre_r2_winner_id) == 1L,
    incumbent_once = sum(candidates$candidate_id == contract$incumbent_id) == 1L,
    references_distinct = length(unique(c(contract$authority_id,
      contract$pre_r2_winner_id, contract$incumbent_id))) == 3L,
    reasons_frozen =
      identical(candidates$advancement_reason[
        candidates$candidate_id == contract$authority_id],
        "historical_authority") &&
      identical(candidates$advancement_reason[
        candidates$candidate_id == contract$pre_r2_winner_id],
        "pre_r2_winner_reference") &&
      identical(candidates$advancement_reason[
        candidates$candidate_id == contract$incumbent_id],
        "numerical_winner"),
    no_protected_paths = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)),
    plan_hash = identical(app_sha256_file(file.path(scenario_root,
      "r3_worker_plan.csv")), contract$r3_plan_sha256) &&
      identical(app_joint_normal_r3_plan_hash(scenario_root), contract$r3_plan_sha256))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_normal_r3_verify_oracles <- function(scenario_root, contract) {
  require <- app_joint_normal_r3_require
  registry <- app_read_csv(file.path(scenario_root, "r2_oracle_registry.csv"))
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  base <- app_joint_sw_read_contract(file.path(app_joint_aoa_campaign_root(scenario_root),
    "stronger_window_base_contract.csv"))
  checks <- vapply(seq_len(nrow(registry)), function(i) {
    fixture_index <- match(registry$replicate_id[[i]], fixtures$replicate_id)
    if (is.na(fixture_index) || !file.exists(registry$oracle_path[[i]]) ||
        !identical(app_sha256_file(registry$oracle_path[[i]]),
          registry$oracle_sha256[[i]])) return(FALSE)
    expected <- app_joint_aoa_forecast_map(readRDS(fixtures$fixture_path[[fixture_index]]),
      base, contract$origins)
    identical(readRDS(registry$oracle_path[[i]])$forecast_map, expected)
  }, logical(1L))
  require(nrow(registry) == contract$fixture_count && all(checks),
    "R3 full-origin oracle identity or map failed")
  invisible(TRUE)
}

app_joint_normal_r3_preflight <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  contract <- app_joint_normal_r3_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  if (is.null(observed_scientific_head)) {
    observed_scientific_head <- app_joint_shared_git_state()$head[[1L]]
  }
  app_joint_normal_r3_require(identical(observed_scientific_head,
    contract$scientific_head), "scientific scorer HEAD is not frozen")
  app_joint_normal_r3_require(identical(basename(normalizePath(scenario_root,
    mustWork = TRUE)), contract$scenario_id), "scenario root is not authorized")
  app_joint_normal_r3_verify_r2(scenario_root, contract)
  audit <- app_joint_normal_r3_plan_audit(scenario_root, contract)
  app_joint_normal_r3_require(all(audit$passed), "frozen R3 plan audit failed")
  app_joint_normal_r3_verify_oracles(scenario_root, contract)
  data.frame(status = "R3_PREFLIGHT_PASS", scenario_id = contract$scenario_id,
    workers = contract$worker_count, candidates = contract$candidate_count,
    fixtures = contract$fixture_count, reservoir_seeds =
      length(contract$reservoir_seed_offsets), origins = length(contract$origins),
    incumbent_candidate_id = contract$incumbent_id,
    protected_rows_opened = FALSE, repeated_expansion_allowed = FALSE,
    scientific_head = contract$scientific_head,
    plan_sha256 = contract$r3_plan_sha256, stringsAsFactors = FALSE)
}

app_joint_normal_r3_health <- function(scenario_root) {
  app_joint_aoa_health(scenario_root, "r3")
}

app_joint_normal_r3_run_worker <- function(root, control_root, worker_id) {
  contract <- app_joint_normal_r3_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  git_state <- app_joint_shared_git_state()
  app_joint_normal_r3_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "R3 worker is not running from the frozen scientific source")
  control_state <- app_joint_normal_r3_control_state(control_root)
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  expected_control_branch <- Sys.getenv("JOINT_AOA_CONTROL_BRANCH", unset = "")
  app_joint_normal_r3_require(nzchar(expected_control_head) &&
    identical(control_state$head, expected_control_head) &&
    nzchar(expected_control_branch) &&
    identical(control_state$branch, expected_control_branch) &&
    identical(control_state$branch, contract$control_branch),
    "R3 worker control commit and branch are not explicitly pinned")
  plan <- app_read_csv(file.path(scenario_root, "r3_worker_plan.csv"))
  row <- plan[plan$r3_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_normal_r3_require(nrow(row) == 1L, "R3 worker ID is not unique")
  out <- app_joint_aoa_worker_dir(scenario_root, "r3", worker_id)
  expected_plan <- app_joint_normal_r3_plan_hash(scenario_root)
  if (app_joint_normal_r3_worker_reusable(out, contract$scientific_head,
      expected_plan, control_state$head, control_state$module_sha256,
      contract$control_branch)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  oracle_registry <- app_read_csv(file.path(scenario_root,
    "r2_oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  app_joint_normal_r3_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "R3 worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(row$origin_indices[[1L]], ";", fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_aoa_score_ridge_mixture(fixture, row, base, origins,
      execution, oracle), error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value),
      protected_rows_loaded = 0L, recursive_state_finite = FALSE,
      training_location_mae = NA_real_, training_location_rmse = NA_real_,
      horizon1_location_mae = NA_real_, recursive_location_mae = NA_real_,
      calibration_acrps_mean = NA_real_, calibration_acrps_sd = NA_real_,
      origin_marginal_dgp_integrated_acrps = NA_real_, realized_acrps = NA_real_,
      forecast_operator = "gaussian_posterior_predictive_mixture",
      location_functionals_finite = FALSE, hard_functional_pass = FALSE,
      recursive_paths = execution$recursive_paths,
      report_uniform_count = execution$report_uniforms,
      transition_seed = as.integer(row$dgp_seed[[1L]]) +
        execution$transition_seed_offset,
      warning_count = length(warnings), warning_messages = paste(warnings, collapse = " | "),
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      aoa_stage = "r3", scientific_eligibility = TRUE, stringsAsFactors = FALSE))
  } else {
    summary <- app_joint_aoa_ridge_stage_summary(captured$value, row, "r3",
      warnings, started)
    summary$scientific_eligibility <- TRUE
    summary$disqualification_reason <- ""
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$control_git_head <- control_state$head
  summary$control_git_branch <- control_state$branch
  summary$control_module_sha256 <- control_state$module_sha256
  summary$worker_plan_sha256 <- expected_plan
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  summary$r2_oracle_manifest_sha256 <- contract$r2_oracle_manifest_sha256
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_normal_r3_require(nrow(verified) > 0L && all(verified$verified),
    "R3 worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish R3 worker.", call. = FALSE)
  invisible(out)
}

app_joint_normal_r3_seed_summary <- function(scores) {
  groups <- split(scores, paste(scores$candidate_id, scores$reservoir_seed_offset,
    sep = "::"))
  app_bind_rows_fill(lapply(groups, function(x) {
    completed <- x$status == "completed" & app_as_bool_vec(x$hard_functional_pass)
    data.frame(candidate_id = x$candidate_id[[1L]],
      reservoir_seed_offset = as.integer(x$reservoir_seed_offset[[1L]]),
      reservoir_seed = as.integer(x$reservoir_seed[[1L]]), contexts = nrow(x),
      completed_contexts = sum(completed),
      score_mean = if (all(completed))
        mean(x$origin_marginal_dgp_integrated_acrps) else Inf,
      score_worst = if (all(completed))
        max(x$origin_marginal_dgp_integrated_acrps) else Inf,
      training_mae_mean = if (all(completed)) mean(x$training_location_mae) else Inf,
      horizon1_mae_mean = if (all(completed)) mean(x$horizon1_location_mae) else Inf,
      recursive_mae_mean = if (all(completed)) mean(x$recursive_location_mae) else Inf,
      hard_functional_pass_all = all(completed), stringsAsFactors = FALSE)
  }))
}

app_joint_normal_r3_apply_rules <- function(scores, scenario_root, contract) {
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  seed_summary <- app_joint_normal_r3_seed_summary(scores)
  scientific <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  baseline <- app_read_csv(file.path(scenario_root, "r1a_baseline_aggregate.csv"))
  margin <- function(value, reference, relative, absolute) {
    value <= reference + max(abs(reference) * relative, absolute)
  }
  seed_complete <- vapply(aggregate$candidate_id, function(id) {
    x <- seed_summary[seed_summary$candidate_id == id, , drop = FALSE]
    nrow(x) == length(contract$reservoir_seed_offsets) &&
      all(app_as_bool_vec(x$hard_functional_pass_all))
  }, logical(1L))
  aggregate$seed_groups_complete <- seed_complete
  aggregate$primary_score_sd <- vapply(aggregate$candidate_id, function(id) {
    stats::sd(scores$origin_marginal_dgp_integrated_acrps[scores$candidate_id == id])
  }, numeric(1L))
  aggregate$seed_mean_range <- vapply(aggregate$candidate_id, function(id) {
    x <- seed_summary$score_mean[seed_summary$candidate_id == id]
    if (length(x) == length(contract$reservoir_seed_offsets) && all(is.finite(x))) {
      diff(range(x))
    } else Inf
  }, numeric(1L))
  aggregate$fit_capable <- app_as_bool_vec(aggregate$hard_functional_pass_all) &
    seed_complete & !app_as_bool_vec(aggregate$diagnostic_only) &
    app_as_bool_vec(aggregate$joint_backend_eligible) &
    mapply(margin, aggregate$training_location_mae_mean,
      MoreArgs = list(reference = baseline$training_location_mae_mean[[1L]],
        relative = scientific$median_relative_margin,
        absolute = scientific$median_absolute_margin)) &
    mapply(margin, aggregate$horizon1_location_mae_mean,
      MoreArgs = list(reference = baseline$horizon1_location_mae_mean[[1L]],
        relative = scientific$horizon1_relative_margin,
        absolute = scientific$horizon1_absolute_margin))
  aggregate$improves_baseline <- aggregate$fit_capable &
    aggregate$origin_marginal_dgp_integrated_acrps_mean <
      baseline$origin_marginal_dgp_integrated_acrps_mean[[1L]]
  order_index <- order(!aggregate$fit_capable,
    aggregate$origin_marginal_dgp_integrated_acrps_mean,
    aggregate$origin_marginal_dgp_integrated_acrps_worst,
    aggregate$seed_mean_range, aggregate$recursive_location_mae_worst,
    aggregate$training_location_mae_mean, aggregate$retained_state_budget,
    aggregate$candidate_id)
  aggregate$rank <- match(seq_len(nrow(aggregate)), order_index)
  list(aggregate = aggregate, seed_summary = seed_summary)
}

app_joint_normal_r3_reference_contrasts <- function(scores, aggregate, contract) {
  references <- unique(c(contract$incumbent_id, contract$pre_r2_winner_id,
    contract$authority_id))
  context_fields <- c("replicate_id", "reservoir_seed_offset")
  out <- app_bind_rows_fill(lapply(references, function(reference_id) {
    reference <- scores[scores$candidate_id == reference_id,
      c(context_fields, "origin_marginal_dgp_integrated_acrps"), drop = FALSE]
    names(reference)[[3L]] <- "reference_score"
    merged <- merge(scores[, c("candidate_id", context_fields,
      "origin_marginal_dgp_integrated_acrps"), drop = FALSE], reference,
      by = context_fields, all.x = TRUE, sort = FALSE)
    merged$delta <- merged$origin_marginal_dgp_integrated_acrps -
      merged$reference_score
    app_bind_rows_fill(lapply(split(merged, merged$candidate_id), function(x) {
      seed_delta <- stats::aggregate(delta ~ reservoir_seed_offset, x, mean)
      data.frame(candidate_id = x$candidate_id[[1L]], reference_id = reference_id,
        mean_delta = mean(x$delta), favorable_contexts = sum(x$delta < 0),
        tied_contexts = sum(x$delta == 0), contexts = nrow(x),
        favorable_seeds = sum(seed_delta$delta < 0),
        tied_seeds = sum(seed_delta$delta == 0), seeds = nrow(seed_delta),
        stringsAsFactors = FALSE)
    }))
  }))
  rank_map <- setNames(aggregate$rank, aggregate$candidate_id)
  out$candidate_rank <- unname(rank_map[out$candidate_id])
  out[order(out$reference_id, out$candidate_rank), , drop = FALSE]
}

app_joint_normal_r3_select <- function(aggregate, contrasts, contract,
    scientific_contract) {
  require <- app_joint_normal_r3_require
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  require(nrow(eligible) > 0L, "no fit-capable architecture remains after R3")
  incumbent <- aggregate[aggregate$candidate_id == contract$incumbent_id, , drop = FALSE]
  require(nrow(incumbent) == 1L, "R3 incumbent is absent")
  incumbent_eligible <- app_as_bool_vec(incumbent$fit_capable)[[1L]]
  incumbent_contrasts <- contrasts[contrasts$reference_id == contract$incumbent_id,
    , drop = FALSE]
  index <- match(eligible$candidate_id, incumbent_contrasts$candidate_id)
  require(!anyNA(index), "incumbent contrasts are incomplete")
  compare <- incumbent_contrasts[index, , drop = FALSE]
  relative_margin <- function(value, reference, relative, absolute) {
    value <= reference + max(abs(reference) * relative, absolute)
  }
  compare$fit_safeguard <- mapply(relative_margin,
    eligible$training_location_mae_mean,
    MoreArgs = list(reference = incumbent$training_location_mae_mean[[1L]],
      relative = scientific_contract$median_relative_margin,
      absolute = scientific_contract$median_absolute_margin)) &
    mapply(relative_margin, eligible$horizon1_location_mae_mean,
      MoreArgs = list(reference = incumbent$horizon1_location_mae_mean[[1L]],
        relative = scientific_contract$horizon1_relative_margin,
        absolute = scientific_contract$horizon1_absolute_margin))
  compare$promotable <- compare$mean_delta < -contract$score_tolerance &
    compare$favorable_seeds >= contract$minimum_favorable_seeds &
    compare$favorable_contexts >= contract$minimum_favorable_contexts &
    compare$fit_safeguard
  if (!incumbent_eligible) {
    selected_id <- eligible$candidate_id[[1L]]
    reason <- "incumbent_ineligible_best_robust_candidate"
  } else if (any(compare$promotable)) {
    selected_id <- eligible$candidate_id[which(compare$promotable)[[1L]]]
    reason <- "strict_mean_improvement_seed_context_supported"
  } else {
    selected_id <- contract$incumbent_id
    reason <- "incumbent_retained_no_supported_mean_improvement"
  }
  selected <- aggregate[aggregate$candidate_id == selected_id, , drop = FALSE]
  selected_contrast <- incumbent_contrasts[
    incumbent_contrasts$candidate_id == selected_id, , drop = FALSE]
  list(selected = selected, ranking_winner = eligible[1L, , drop = FALSE],
    incumbent = incumbent, selected_contrast = selected_contrast,
    comparisons = compare, reason = reason, eligible = eligible)
}

app_joint_normal_r3_finalize <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_normal_r3_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  preflight <- app_joint_normal_r3_preflight(root, control_root, scientific_root)
  scores <- app_joint_aoa_collect(scenario_root, "r3")
  plan <- app_read_csv(file.path(scenario_root, "r3_worker_plan.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  require <- app_joint_normal_r3_require
  require(nrow(scores) == contract$worker_count &&
    length(unique(scores$candidate_id)) == contract$candidate_count &&
    all(table(scores$candidate_id) == contract$fixture_count *
      length(contract$reservoir_seed_offsets)) &&
    !anyDuplicated(scores$r3_worker_id), "R3 terminal cardinality failed")
  expected_control_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = "")
  expected_control_branch <- Sys.getenv("JOINT_AOA_CONTROL_BRANCH", unset = "")
  control_state <- app_joint_normal_r3_control_state(control_root)
  require(nzchar(expected_control_head) && identical(control_state$head,
    expected_control_head) && all(scores$control_git_head == expected_control_head) &&
    nzchar(expected_control_branch) &&
    identical(expected_control_branch, contract$control_branch) &&
    identical(control_state$branch, contract$control_branch) &&
    all(scores$control_git_branch == contract$control_branch) &&
    all(scores$control_module_sha256 == control_state$module_sha256),
    "R3 control identity failed")
  require(all(scores$source_git_head == contract$scientific_head) &&
    all(scores$worker_plan_sha256 == contract$r3_plan_sha256) &&
    all(scores$r2_oracle_manifest_sha256 == contract$r2_oracle_manifest_sha256) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture") &&
    all(as.integer(scores$recursive_paths) == execution$recursive_paths) &&
    all(as.integer(scores$report_uniform_count) == execution$report_uniforms) &&
    all(as.integer(scores$transition_seed) == as.integer(scores$dgp_seed) +
      execution$transition_seed_offset), "R3 scientific identity failed")
  rules <- app_joint_normal_r3_apply_rules(scores, scenario_root, contract)
  aggregate <- rules$aggregate; seed_summary <- rules$seed_summary
  contrasts <- app_joint_normal_r3_reference_contrasts(scores, aggregate, contract)
  scientific <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  selection <- app_joint_normal_r3_select(aggregate, contrasts, contract, scientific)
  selected_id <- selection$selected$candidate_id[[1L]]
  metadata <- plan[plan$candidate_id == selected_id &
    plan$reservoir_seed_offset == 0L, , drop = FALSE][1L, , drop = FALSE]
  drop <- c("replicate_id", "dgp_seed", "fixture_path", "r3_worker_id",
    "origin_indices", "execution_signature")
  selected_architecture <- metadata[, setdiff(names(metadata), drop), drop = FALSE]
  selected_architecture <- cbind(selected_architecture,
    selection$selected[, setdiff(names(selection$selected),
      names(selected_architecture)), drop = FALSE])
  shortlist <- head(selection$eligible, contract$shortlist_count)
  decision <- data.frame(
    status = "R3_COMPLETE_ARCHITECTURE_SELECTED_DOWNSTREAM_NOT_LAUNCHED",
    terminal_workers = nrow(scores), failed_workers = 0L,
    contract_disqualified_workers = sum(scores$status == "contract_disqualified"),
    candidates = nrow(aggregate), fit_capable_candidates =
      sum(app_as_bool_vec(aggregate$fit_capable)),
    baseline_improving_candidates = sum(app_as_bool_vec(aggregate$improves_baseline)),
    incumbent_candidate_id = contract$incumbent_id,
    pre_r2_winner_candidate_id = contract$pre_r2_winner_id,
    historical_authority_candidate_id = contract$authority_id,
    incumbent_fit_capable = app_as_bool_vec(selection$incumbent$fit_capable)[[1L]],
    ranking_winner_id = selection$ranking_winner$candidate_id[[1L]],
    selected_candidate_id = selected_id, selection_reason = selection$reason,
    selected_primary_score = selection$selected$origin_marginal_dgp_integrated_acrps_mean,
    selected_worst_score = selection$selected$origin_marginal_dgp_integrated_acrps_worst,
    selected_seed_mean_range = selection$selected$seed_mean_range,
    selected_training_mae = selection$selected$training_location_mae_mean,
    selected_horizon1_mae = selection$selected$horizon1_location_mae_mean,
    selected_recursive_mae = selection$selected$recursive_location_mae_mean,
    selected_minus_incumbent_mean = selection$selected_contrast$mean_delta,
    selected_favorable_seeds = selection$selected_contrast$favorable_seeds,
    selected_favorable_contexts = selection$selected_contrast$favorable_contexts,
    rhs_launched = FALSE, repeated_expansion_allowed = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head, control_head = expected_control_head,
    stringsAsFactors = FALSE)
  provenance <- data.frame(control_version = contract$version,
    scientific_head = contract$scientific_head, control_head = expected_control_head,
    control_branch = contract$control_branch,
    control_module_sha256 = control_state$module_sha256,
    r2_manifest_sha256 = contract$r2_manifest_sha256,
    r2_decision_sha256 = contract$r2_decision_sha256,
    r2_oracle_manifest_sha256 = contract$r2_oracle_manifest_sha256,
    r3_plan_sha256 = contract$r3_plan_sha256,
    pre_r2_winner_candidate_id = contract$pre_r2_winner_id,
    historical_authority_candidate_id = contract$authority_id,
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
  files <- c(scores = app_write_csv(scores, file.path(scenario_root, "r3_scores.csv")),
    aggregate = app_write_csv(aggregate, file.path(scenario_root, "r3_aggregate.csv")),
    seeds = app_write_csv(seed_summary, file.path(scenario_root,
      "r3_seed_summary.csv")),
    contrasts = app_write_csv(contrasts, file.path(scenario_root,
      "r3_reference_contrasts.csv")),
    comparisons = app_write_csv(selection$comparisons, file.path(scenario_root,
      "r3_promotion_comparisons.csv")),
    shortlist = app_write_csv(shortlist, file.path(scenario_root,
      "r3_shortlist.csv")),
    selected = app_write_csv(selected_architecture, file.path(scenario_root,
      "r3_selected_architecture.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "r3_decision.csv")),
    health = app_write_csv(app_joint_normal_r3_health(scenario_root),
      file.path(scenario_root, "r3_health.csv")),
    preflight = app_write_csv(preflight, file.path(scenario_root, "r3_preflight.csv")),
    provenance = app_write_csv(provenance,
      file.path(scenario_root, "r3_control_provenance.csv")))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "r3_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) == length(files) && all(verified$verified),
    "R3 final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "r3_final_manifest_verification.csv"))
  decision
}
