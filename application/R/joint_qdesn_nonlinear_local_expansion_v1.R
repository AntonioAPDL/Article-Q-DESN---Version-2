# One deterministic local expansion after the complete nonlinear reservoir-friendly broad screen.

app_joint_nonlinear_local_contract_path <- function(control_root = app_path()) file.path(
  control_root, "application", "config",
  "joint_qdesn_nonlinear_local_expansion_v1_execution.csv")

app_joint_nonlinear_local_read_contract <- function(control_root = app_path()) {
  table <- app_read_csv(app_joint_nonlinear_local_contract_path(control_root))
  app_check_required_columns(table, c("section", "name", "value", "type", "description"),
    "nonlinear reservoir-friendly local-expansion contract")
  if (anyDuplicated(table$name)) stop("Local-expansion contract fields are duplicated.",
    call. = FALSE)
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) stop(sprintf("Local-expansion field '%s' is not unique.", name),
      call. = FALSE)
    as.character(row$value[[1L]])
  }
  numeric_vector <- function(name) as.numeric(strsplit(value(name), ";", fixed = TRUE)[[1L]])
  integer_vector <- function(name) as.integer(numeric_vector(name))
  out <- list(table = table, version = value("control_version"),
    scenario_id = value("scenario_id"), scientific_head = value("required_scientific_head"),
    scientific_branch = value("required_scientific_branch"),
    control_branch = value("required_control_branch"),
    r1b_plan_sha256 = value("required_r1b_plan_sha256"),
    r1b_final_manifest_sha256 = value("required_r1b_final_manifest_sha256"),
    r1b_decision_sha256 = value("required_r1b_decision_sha256"),
    r1b_postscreen_sha256 = value("required_r1b_postscreen_sha256"),
    r1ab_scores_sha256 = value("required_r1ab_scores_sha256"),
    r1ab_aggregate_sha256 = value("required_r1ab_aggregate_sha256"),
    r1b_terminal_workers = as.integer(value("required_r1b_terminal_workers")),
    anchor_count = as.integer(value("source_anchor_count")),
    candidates_per_anchor = as.integer(value("candidates_per_anchor")),
    proposal_multiplier = as.integer(value("proposal_multiplier")),
    candidate_count = as.integer(value("local_candidate_count")),
    fixture_count = as.integer(value("fixture_count")),
    worker_count = as.integer(value("local_worker_count")),
    input_scale = numeric_vector("expanded_input_scale"),
    response_lags = integer_vector("local_response_lags"),
    state_budgets = integer_vector("local_state_budgets"),
    alpha_grid = numeric_vector("alpha_grid"),
    alpha_lower = as.numeric(value("alpha_lower")),
    alpha_upper = as.numeric(value("alpha_upper")),
    rho_grid = numeric_vector("rho_grid"),
    rho_lower = as.numeric(value("rho_lower")), rho_upper = as.numeric(value("rho_upper")),
    pi_lower = as.numeric(value("pi_lower")), pi_upper = as.numeric(value("pi_upper")),
    r2_candidate_ceiling = as.integer(value("r2_candidate_ceiling")),
    local_expansion_maximum = as.integer(value("local_expansion_maximum")),
    maximum_workers = as.integer(value("maximum_physical_workers")),
    minimum_reserved_cores = as.integer(value("minimum_reserved_physical_cores")),
    minimum_data_free_gib = as.numeric(value("minimum_data_free_gib")),
    minimum_memory_gib = as.numeric(value("minimum_available_memory_gib")),
    pinned_r_version = value("pinned_r_version"))
  hashes <- unlist(out[c("r1b_plan_sha256", "r1b_final_manifest_sha256",
    "r1b_decision_sha256", "r1b_postscreen_sha256", "r1ab_scores_sha256",
    "r1ab_aggregate_sha256")], use.names = FALSE)
  valid <- identical(out$version,
      "joint_qdesn_nonlinear_local_expansion_v1") &&
    identical(out$scenario_id, "nonlinear_reservoir_friendly") &&
    out$anchor_count == 32L && out$candidates_per_anchor == 32L &&
    out$candidate_count == out$anchor_count * out$candidates_per_anchor &&
    out$fixture_count == 3L &&
    out$worker_count == out$candidate_count * out$fixture_count &&
    out$proposal_multiplier >= 4L && out$local_expansion_maximum == 1L &&
    min(out$input_scale) == 0.0005 && max(out$input_scale) == 3 &&
    all(out$input_scale > 0) &&
    out$alpha_lower > 0 && out$alpha_upper == 0.9999 &&
    any(abs(out$alpha_grid - out$alpha_upper) < 1e-12) &&
    all(out$alpha_grid >= out$alpha_lower & out$alpha_grid <= out$alpha_upper) &&
    out$rho_lower > 0 && out$rho_upper == 1.20 &&
    all(out$rho_grid >= out$rho_lower & out$rho_grid <= out$rho_upper) &&
    out$pi_lower > 0 && out$pi_upper == 1 &&
    out$maximum_workers >= 1L && out$minimum_reserved_cores >= 8L &&
    identical(out$pinned_r_version, "4.6.0") &&
    all(grepl("^[a-f0-9]{64}$", hashes))
  if (!valid) stop("Nonlinear reservoir-friendly local-expansion contract is malformed.",
    call. = FALSE)
  out
}

app_joint_nonlinear_local_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_NONLINEAR_LOCAL1:", message),
    call. = FALSE)
}

app_joint_nonlinear_local_control_state <- function(control_root, contract) {
  require <- app_joint_nonlinear_local_require
  get <- function(args) {
    value <- suppressWarnings(system2("git", c("-C", control_root, args),
      stdout = TRUE, stderr = TRUE))
    status <- attr(value, "status")
    require(is.null(status) || status == 0L,
      paste("control Git query failed:", paste(args, collapse = " ")))
    trimws(as.character(value[[1L]]))
  }
  head <- get(c("rev-parse", "HEAD"))
  branch <- get(c("branch", "--show-current"))
  declared_head <- Sys.getenv("JOINT_AOA_CONTROL_HEAD", unset = head)
  declared_branch <- Sys.getenv("JOINT_AOA_CONTROL_BRANCH", unset = branch)
  require(grepl("^[a-f0-9]{40}$", head) && identical(branch,
    contract$control_branch), "control worktree identity is not authorized")
  require(identical(declared_head, head) && identical(declared_branch, branch),
    "declared control identity does not match the control worktree")
  list(head = head, branch = branch)
}

app_joint_nonlinear_local_worker_dir <- function(scenario_root, worker_id) file.path(
  scenario_root, "local1_workers", sprintf("worker_%05d", as.integer(worker_id)))

app_joint_nonlinear_local_plan_hash <- function(scenario_root) {
  path <- file.path(scenario_root, "local1_plan.sha256")
  if (!file.exists(path)) stop("Local-expansion plan hash is absent.", call. = FALSE)
  readLines(path, warn = FALSE)[[1L]]
}

app_joint_nonlinear_local_verify_r1b <- function(scenario_root, contract) {
  require <- app_joint_nonlinear_local_require
  pins <- c(r1b_final_manifest.csv = contract$r1b_final_manifest_sha256,
    r1b_decision.csv = contract$r1b_decision_sha256,
    r1b_postscreen_decision.csv = contract$r1b_postscreen_sha256,
    r1ab_scores.csv = contract$r1ab_scores_sha256,
    r1ab_aggregate.csv = contract$r1ab_aggregate_sha256)
  required <- c(names(pins), "r1b_final_manifest_verification.csv")
  require(all(file.exists(file.path(scenario_root, required))),
    "corrected R1B closeout artifacts are incomplete")
  require(identical(tolower(unname(tools::sha256sum(
    file.path(scenario_root, names(pins))))), tolower(unname(pins))),
    "one or more frozen R1B closeout identities changed")
  verified <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "r1b_final_manifest.csv"))
  require(nrow(verified) > 0L && all(verified$verified),
    "corrected R1B final manifest does not verify")
  decision <- app_read_csv(file.path(scenario_root, "r1b_decision.csv"))
  post <- app_read_csv(file.path(scenario_root, "r1b_postscreen_decision.csv"))
  require(nrow(decision) == 1L &&
    identical(decision$status[[1L]], "R1B_COMPLETE_LOCAL_EXPANSION_REQUIRED_NOT_PREPARED") &&
    as.integer(decision$terminal_workers[[1L]]) == contract$r1b_terminal_workers &&
    as.integer(decision$combined_terminal_workers[[1L]]) == 24576L &&
    identical(decision$scientific_head[[1L]], contract$scientific_head) &&
    !app_as_bool_vec(decision$protected_arm_b_opened)[[1L]],
    "corrected R1B decision does not authorize the one local expansion")
  require(nrow(post) == 1L && app_as_bool_vec(post$local_expansion_required)[[1L]] &&
    as.integer(post$local_expansion_count[[1L]]) == 0L &&
    as.numeric(post$boundary_fraction[[1L]]) >= as.numeric(post$boundary_fraction_trigger[[1L]]) &&
    app_as_bool_vec(post$coverage_pass)[[1L]],
    "R1B post-screen evidence does not justify the local expansion")
  invisible(TRUE)
}

app_joint_nonlinear_local_pick <- function(values, u) {
  values <- unique(values)
  values[[min(length(values), floor(u * length(values)) + 1L)]]
}

app_joint_nonlinear_local_perturb <- function(anchor, H, contract, proposal_index) {
  row <- anchor[1L, , drop = FALSE]
  D <- as.integer(row$D[[1L]])
  budgets <- contract$state_budgets[contract$state_budgets >= 2L * D]
  current_budget <- as.integer(row$retained_state_budget[[1L]])
  local_budget <- current_budget * c(0.75, 0.875, 1, 1.125, 1.25)
  nearest_budgets <- unique(vapply(local_budget, function(target) {
    budgets[[which.min(abs(budgets - target))]]
  }, integer(1L)))
  budget_pool <- sort(unique(c(current_budget, nearest_budgets)))
  budget <- as.integer(app_joint_nonlinear_local_pick(budget_pool, H[[1L]]))
  widths <- app_joint_pht4_widths(D, budget, as.character(row$width_shape[[1L]]),
    minimum = 2L, u = H[[2L]])

  anchor_lag <- as.integer(row$response_lags[[1L]])
  lag_pool <- sort(unique(c(contract$response_lags,
    contract$response_lags[order(abs(contract$response_lags - anchor_lag))[seq_len(3L)]])))
  response_lags <- as.integer(app_joint_nonlinear_local_pick(lag_pool, H[[3L]]))

  alpha_base <- app_joint_shared_parse_num_vec(row$alpha[[1L]])
  alpha_mode <- ((as.integer(proposal_index) - 1L) %% 6L) + 1L
  if (alpha_mode == 1L) {
    alpha <- rep(contract$alpha_upper, D)
  } else if (alpha_mode == 2L) {
    alpha <- rep(contract$alpha_lower, D)
  } else if (alpha_mode == 3L) {
    alpha <- rep(app_joint_nonlinear_local_pick(contract$alpha_grid, H[[4L]]), D)
  } else {
    safe_base <- pmin(1 - 1e-10, pmax(contract$alpha_lower, alpha_base))
    alpha_shift <- -2.5 + 4 * H[[4L]]
    alpha_tilt <- if (D > 1L) {
      seq(-1, 1, length.out = D) * 1.5 * (H[[5L]] - 0.5)
    } else 0
    alpha <- stats::plogis(stats::qlogis(safe_base) + alpha_shift + alpha_tilt)
    if (alpha_mode == 5L) {
      alpha <- vapply(alpha, function(value) {
        contract$alpha_grid[[which.min(abs(contract$alpha_grid - value))]]
      }, numeric(1L))
    } else if (alpha_mode == 6L) {
      alpha[[which.max(alpha)]] <- contract$alpha_upper
    }
  }
  alpha <- pmin(contract$alpha_upper, pmax(contract$alpha_lower, alpha))

  rho_base <- app_joint_shared_parse_num_vec(row$rho[[1L]])
  if (proposal_index %% 4L == 0L || any(rho_base >= 1)) {
    rho <- rep(app_joint_nonlinear_local_pick(contract$rho_grid, H[[6L]]), D)
  } else {
    rho_shift <- 0.5 * (H[[6L]] - 0.5)
    rho_tilt <- if (D > 1L) seq(-1, 1, length.out = D) * 0.2 *
      (H[[7L]] - 0.5) else 0
    rho <- pmin(contract$rho_upper,
      pmax(contract$rho_lower, rho_base + rho_shift + rho_tilt))
  }

  anchor_scale <- as.numeric(row$input_scale[[1L]])
  scale_pool <- sort(unique(c(contract$input_scale,
    pmin(max(contract$input_scale), pmax(min(contract$input_scale),
      anchor_scale * c(0.25, 0.5, 1, 2, 4))))))
  input_scale <- as.numeric(app_joint_nonlinear_local_pick(scale_pool, H[[8L]]))
  pi_w_base <- app_joint_shared_parse_num_vec(row$pi_w[[1L]])
  pi_in_base <- app_joint_shared_parse_num_vec(row$pi_in[[1L]])
  pi_w_factor <- exp(log(0.25) + H[[9L]] * log(16))
  pi_in_factor <- exp(log(0.25) + H[[10L]] * log(16))
  pi_w <- pmin(contract$pi_upper, pmax(contract$pi_lower, pi_w_base * pi_w_factor))
  pi_in <- pmin(contract$pi_upper, pmax(contract$pi_lower, pi_in_base * pi_in_factor))

  row$n <- app_joint_sw_fmt(widths)
  row$n_tilde <- if (D > 1L) app_joint_sw_fmt(widths[seq_len(D - 1L)]) else ""
  row$retained_state_budget <- sum(widths)
  row$response_lags <- response_lags
  row$alpha <- app_joint_sw_fmt(alpha); row$rho <- app_joint_sw_fmt(rho)
  row$pi_w <- app_joint_sw_fmt(pi_w); row$pi_in <- app_joint_sw_fmt(pi_in)
  row$input_scale <- input_scale
  row$recurrent_sparsity_mode <- "local_expansion_scaled_probability"
  row$source_candidate_id <- anchor$candidate_id[[1L]]
  row$source_candidate_role <- anchor$candidate_role[[1L]]
  row$candidate_role <- "local_expansion_top32"
  row$diagnostic_only <- FALSE; row$prior_signature_exception <- FALSE
  row$rho_requested_max <- max(rho)
  row$rho_regime <- if (any(rho >= 1)) "supercritical_opt_in" else "standard_subcritical"
  row$allow_supercritical_rho <- any(rho >= 1)
  row$rho_upper_bound <- contract$rho_upper
  row$enforce_leaky_radius <- !row$allow_supercritical_rho
  row$joint_dense_dimension <- 7L * as.integer(row$retained_state_budget)
  row$joint_backend_eligible <- TRUE
  row$structural_signature <- app_joint_sw_structural_signature(row)
  row$architecture_signature <- app_joint_pure_architecture_signature(row)
  row$execution_signature <- app_joint_qvp_sha256_text(paste(
    row$structural_signature[[1L]], row$reservoir_seed[[1L]],
    row$rho_regime[[1L]], sep = "|"))
  row
}

app_joint_nonlinear_local_candidates <- function(scenario_root, control_root) {
  contract <- app_joint_nonlinear_local_read_contract(control_root)
  aggregate <- app_read_csv(file.path(scenario_root, "r1ab_aggregate.csv"))
  registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  eligible <- aggregate[app_as_bool_vec(aggregate$fit_capable) &
    app_as_bool_vec(aggregate$joint_backend_eligible), , drop = FALSE]
  eligible <- eligible[order(eligible$rank), , drop = FALSE]
  top <- head(eligible, contract$anchor_count)
  app_joint_nonlinear_local_require(nrow(top) == contract$anchor_count &&
    all(app_as_bool_vec(top$fixture_rank_stable)),
    "top local-expansion anchors are incomplete or unstable")
  anchors <- registry[match(top$candidate_id, registry$candidate_id), , drop = FALSE]
  app_joint_nonlinear_local_require(!anyNA(anchors$candidate_id),
    "local-expansion anchors are absent from the frozen registry")
  used <- registry$structural_signature
  rows <- vector("list", contract$anchor_count)
  provenance <- vector("list", contract$anchor_count)
  for (i in seq_len(contract$anchor_count)) {
    H <- app_joint_sw_halton(contract$candidates_per_anchor * contract$proposal_multiplier,
      10L, skip = 7000000L + 1000L * i)
    proposals <- app_bind_rows_fill(lapply(seq_len(nrow(H)), function(j)
      app_joint_nonlinear_local_perturb(anchors[i, , drop = FALSE], H[j, ], contract, j)))
    keep <- !proposals$structural_signature %in% used &
      !duplicated(proposals$structural_signature)
    proposals <- proposals[keep, , drop = FALSE]
    app_joint_nonlinear_local_require(nrow(proposals) >= contract$candidates_per_anchor,
      paste("insufficient unique proposals for anchor", top$candidate_id[[i]]))
    proposals <- proposals[seq_len(contract$candidates_per_anchor), , drop = FALSE]
    used <- c(used, proposals$structural_signature)
    rows[[i]] <- proposals
    provenance[[i]] <- data.frame(source_anchor_rank = i,
      source_candidate_id = top$candidate_id[[i]],
      source_candidate_score = top$origin_marginal_dgp_integrated_acrps_mean[[i]],
      source_on_search_boundary = app_as_bool_vec(top$on_search_boundary)[[i]],
      local_index_within_anchor = seq_len(nrow(proposals)), stringsAsFactors = FALSE)
  }
  candidates <- app_bind_rows_fill(rows)
  candidate_provenance <- app_bind_rows_fill(provenance)
  candidates$candidate_id <- sprintf("nonlinear_reservoir_friendly__aoa_local1_v1_%04d",
    seq_len(nrow(candidates)))
  candidates$tranche <- "LOCAL1"; candidates$tranche_index <- seq_len(nrow(candidates))
  candidate_provenance$candidate_id <- candidates$candidate_id
  candidate_provenance <- candidate_provenance[, c("candidate_id",
    setdiff(names(candidate_provenance), "candidate_id")), drop = FALSE]
  candidates <- candidates[, names(registry), drop = FALSE]
  app_joint_nonlinear_local_require(nrow(candidates) == contract$candidate_count &&
    !anyDuplicated(candidates$candidate_id) &&
    !anyDuplicated(candidates$structural_signature) &&
    !any(candidates$structural_signature %in% registry$structural_signature) &&
    all(app_as_bool_vec(candidates$joint_backend_eligible)) &&
    all(!app_as_bool_vec(candidates$diagnostic_only)) &&
    all(candidates$retained_state_budget <= 84L) &&
    all(vapply(candidates$alpha, function(value)
      all(app_joint_shared_parse_num_vec(value) < 1), logical(1L))) &&
    all(candidates$input_scale >= min(contract$input_scale) &
      candidates$input_scale <= max(contract$input_scale)) &&
    sum(vapply(candidates$alpha, function(value)
      any(abs(app_joint_shared_parse_num_vec(value) - contract$alpha_upper) < 1e-12),
      logical(1L))) >=
      contract$anchor_count &&
    sum(vapply(candidates$alpha, function(value)
      any(abs(app_joint_shared_parse_num_vec(value) - contract$alpha_lower) < 1e-12),
      logical(1L))) >= contract$anchor_count,
    "local-expansion candidate registry is malformed")
  list(candidates = candidates, provenance = candidate_provenance, anchors = top)
}

app_joint_nonlinear_local_prepare <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_local_read_contract(control_root)
  control_state <- app_joint_nonlinear_local_control_state(control_root, contract)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  app_joint_nonlinear_local_require(identical(app_joint_shared_git_state()$head[[1L]],
    contract$scientific_head), "scientific scorer HEAD is not frozen")
  app_joint_nonlinear_local_require(identical(app_sha256_file(file.path(scenario_root,
    "r1b_worker_plan.csv")), contract$r1b_plan_sha256),
    "frozen R1B worker-plan identity changed")
  app_joint_nonlinear_local_verify_r1b(scenario_root, contract)
  targets <- file.path(scenario_root, c("local1_candidate_registry.csv",
    "local1_worker_plan.csv", "local1_plan.sha256", "local1_freeze_manifest.csv"))
  app_joint_nonlinear_local_require(!any(file.exists(targets)),
    "local-expansion freeze already exists")
  generated <- app_joint_nonlinear_local_candidates(scenario_root, control_root)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  app_joint_nonlinear_local_require(nrow(fixtures) == contract$fixture_count,
    "selector fixture count changed")
  plan <- merge(generated$candidates,
    fixtures[, c("replicate_id", "dgp_seed", "fixture_path")], by = NULL)
  plan <- plan[order(plan$replicate_id, plan$candidate_id), , drop = FALSE]
  plan$local1_worker_id <- seq_len(nrow(plan))
  scientific_contract <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  plan$origin_indices <- paste(scientific_contract$broad_origins, collapse = ";")
  app_joint_nonlinear_local_require(nrow(plan) == contract$worker_count &&
    all(table(plan$candidate_id) == contract$fixture_count) &&
    !any(grepl("final|evaluation|arm_b", plan$fixture_path, ignore.case = TRUE)),
    "local-expansion worker plan is malformed or opens protected paths")
  r1b_manifest_sha <- app_sha256_file(file.path(scenario_root, "r1b_final_manifest.csv"))
  freeze <- data.frame(control_version = contract$version,
    scientific_head = contract$scientific_head, control_head = control_state$head,
    r1b_final_manifest_sha256 = r1b_manifest_sha,
    r1b_decision_sha256 = app_sha256_file(file.path(scenario_root, "r1b_decision.csv")),
    candidates = nrow(generated$candidates), workers = nrow(plan),
    protected_rows_opened = FALSE, local_expansion_number = 1L,
    local_expansion_maximum = contract$local_expansion_maximum,
    stringsAsFactors = FALSE)
  decision <- data.frame(status = "LOCAL1_FROZEN_NOT_LAUNCHED",
    candidates = nrow(generated$candidates), workers = nrow(plan),
    source_anchors = nrow(generated$anchors), launched = FALSE,
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
  files <- c(candidate_registry = app_write_csv(generated$candidates,
      file.path(scenario_root, "local1_candidate_registry.csv")),
    candidate_provenance = app_write_csv(generated$provenance,
      file.path(scenario_root, "local1_candidate_provenance.csv")),
    source_anchors = app_write_csv(generated$anchors,
      file.path(scenario_root, "local1_source_anchors.csv")),
    worker_plan = app_write_csv(plan, file.path(scenario_root, "local1_worker_plan.csv")),
    freeze = app_write_csv(freeze, file.path(scenario_root, "local1_freeze_contract.csv")),
    decision = app_write_csv(decision, file.path(scenario_root, "local1_decision.csv")))
  plan_hash <- app_sha256_file(files[["worker_plan"]])
  writeLines(plan_hash, file.path(scenario_root, "local1_plan.sha256"))
  files <- c(files, plan_hash = file.path(scenario_root, "local1_plan.sha256"))
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "local1_freeze_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  app_joint_nonlinear_local_require(nrow(verified) == length(files) && all(verified$verified),
    "local-expansion freeze manifest failed")
  app_ensure_dir(file.path(scenario_root, "local1_workers"))
  decision
}

app_joint_nonlinear_local_plan_audit <- function(scenario_root, contract) {
  registry <- app_read_csv(file.path(scenario_root, "local1_candidate_registry.csv"))
  provenance <- app_read_csv(file.path(scenario_root, "local1_candidate_provenance.csv"))
  plan <- app_read_csv(file.path(scenario_root, "local1_worker_plan.csv"))
  base <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  checks <- c(candidate_rows = nrow(registry) == contract$candidate_count,
    worker_rows = nrow(plan) == contract$worker_count,
    candidates_unique = !anyDuplicated(registry$candidate_id),
    signatures_unique = !anyDuplicated(registry$structural_signature),
    signatures_unseen = !any(registry$structural_signature %in% base$structural_signature),
    anchors_balanced = all(table(provenance$source_candidate_id) ==
      contract$candidates_per_anchor),
    three_contexts = all(table(plan$candidate_id) == contract$fixture_count),
    joint_eligible = all(app_as_bool_vec(registry$joint_backend_eligible)),
    budget_cap = all(registry$retained_state_budget <= 84L),
    upper_alpha_endpoint = sum(vapply(registry$alpha, function(value)
      any(abs(app_joint_shared_parse_num_vec(value) - contract$alpha_upper) < 1e-12),
      logical(1L))) >= contract$anchor_count,
    lower_alpha_endpoint = sum(vapply(registry$alpha, function(value)
      any(abs(app_joint_shared_parse_num_vec(value) - contract$alpha_lower) < 1e-12),
      logical(1L))) >= contract$anchor_count,
    alpha_support = all(vapply(registry$alpha, function(value) {
      alpha <- app_joint_shared_parse_num_vec(value)
      all(alpha >= contract$alpha_lower - 1e-12 &
        alpha <= contract$alpha_upper + 1e-12)
    }, logical(1L))),
    rho_support = all(vapply(registry$rho, function(value) {
      rho <- app_joint_shared_parse_num_vec(value)
      all(rho >= contract$rho_lower - 1e-12 &
        rho <= contract$rho_upper + 1e-12)
    }, logical(1L))),
    input_scale_support = all(registry$input_scale >= min(contract$input_scale) - 1e-12 &
      registry$input_scale <= max(contract$input_scale) + 1e-12),
    protected_paths_absent = !any(grepl("final|evaluation|arm_b", plan$fixture_path,
      ignore.case = TRUE)), plan_hash = identical(app_sha256_file(file.path(scenario_root,
      "local1_worker_plan.csv")), app_joint_nonlinear_local_plan_hash(scenario_root)))
  data.frame(check = names(checks), passed = unname(checks), stringsAsFactors = FALSE)
}

app_joint_nonlinear_local_preflight <- function(root, control_root,
    scientific_root = getwd(), observed_scientific_head = NULL) {
  contract <- app_joint_nonlinear_local_read_contract(control_root)
  app_joint_nonlinear_local_control_state(control_root, contract)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  if (is.null(observed_scientific_head)) {
    observed_scientific_head <- app_joint_shared_git_state()$head[[1L]]
  }
  app_joint_nonlinear_local_require(identical(observed_scientific_head,
    contract$scientific_head), "scientific scorer HEAD is not frozen")
  app_joint_nonlinear_local_require(identical(app_sha256_file(file.path(scenario_root,
    "r1b_worker_plan.csv")), contract$r1b_plan_sha256),
    "frozen R1B worker-plan identity changed")
  app_joint_nonlinear_local_verify_r1b(scenario_root, contract)
  verified <- app_joint_shared_verify_manifest(scenario_root,
    file.path(scenario_root, "local1_freeze_manifest.csv"))
  app_joint_nonlinear_local_require(nrow(verified) > 0L && all(verified$verified),
    "local-expansion freeze does not verify")
  audit <- app_joint_nonlinear_local_plan_audit(scenario_root, contract)
  app_joint_nonlinear_local_require(all(audit$passed), "local-expansion plan audit failed")
  data.frame(status = "LOCAL1_PREFLIGHT_PASS", scenario_id = contract$scenario_id,
    workers = contract$worker_count, candidates = contract$candidate_count,
    protected_rows_opened = FALSE, scientific_head = contract$scientific_head,
    plan_sha256 = app_joint_nonlinear_local_plan_hash(scenario_root), stringsAsFactors = FALSE)
}

app_joint_nonlinear_local_health <- function(scenario_root) {
  plan_path <- file.path(scenario_root, "local1_worker_plan.csv")
  if (!file.exists(plan_path)) return(data.frame(stage = "local1", expected = 0L,
    completed = 0L, failed = 0L, remaining = 0L, status = "not_prepared"))
  plan <- app_read_csv(plan_path)
  dirs <- vapply(plan$local1_worker_id,
    function(id) app_joint_nonlinear_local_worker_dir(scenario_root, id), character(1L))
  completed <- file.exists(file.path(dirs, "DONE")) &
    file.exists(file.path(dirs, "artifact_manifest.csv"))
  failed <- file.exists(file.path(dirs, "FAILED")) | file.exists(file.path(dirs, "failure.csv"))
  data.frame(stage = "local1", expected = nrow(plan), completed = sum(completed),
    failed = sum(failed), remaining = sum(!completed & !failed),
    status = if (any(failed)) "failed" else if (all(completed)) "complete" else
      if (any(completed)) "running" else "ready", stringsAsFactors = FALSE)
}

app_joint_nonlinear_local_run_worker <- function(root, control_root, worker_id) {
  contract <- app_joint_nonlinear_local_read_contract(control_root)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  git_state <- app_joint_shared_git_state()
  app_joint_nonlinear_local_require(identical(git_state$head[[1L]], contract$scientific_head) &&
    identical(git_state$branch[[1L]], contract$scientific_branch),
    "local worker is not running from the frozen scientific source")
  plan <- app_read_csv(file.path(scenario_root, "local1_worker_plan.csv"))
  row <- plan[plan$local1_worker_id == as.integer(worker_id), , drop = FALSE]
  app_joint_nonlinear_local_require(nrow(row) == 1L, "local worker ID is not unique")
  out <- app_joint_nonlinear_local_worker_dir(scenario_root, worker_id)
  expected_plan <- app_joint_nonlinear_local_plan_hash(scenario_root)
  if (app_joint_aoa_worker_reusable(out, contract$scientific_head, expected_plan)) {
    return(invisible(out))
  }
  tmp <- paste0(out, ".tmp_", Sys.getpid())
  unlink(tmp, recursive = TRUE, force = TRUE); app_ensure_dir(tmp)
  campaign_root <- app_joint_aoa_campaign_root(scenario_root)
  base <- app_joint_sw_read_contract(file.path(campaign_root,
    "stronger_window_base_contract.csv"))
  execution <- app_joint_aoa_read_execution_contract(file.path(scenario_root,
    "frozen_execution_contract.csv"))
  oracle_registry <- app_read_csv(file.path(scenario_root, "oracle_registry.csv"))
  oracle_row <- oracle_registry[oracle_registry$replicate_id == row$replicate_id[[1L]],
    , drop = FALSE]
  app_joint_nonlinear_local_require(nrow(oracle_row) == 1L &&
    file.exists(oracle_row$oracle_path[[1L]]) &&
    identical(app_sha256_file(oracle_row$oracle_path[[1L]]),
      oracle_row$oracle_sha256[[1L]]), "local worker oracle identity failed")
  oracle <- readRDS(oracle_row$oracle_path[[1L]])
  fixture <- readRDS(row$fixture_path[[1L]])
  origins <- as.integer(strsplit(as.character(row$origin_indices[[1L]]), ";",
    fixed = TRUE)[[1L]])
  started <- Sys.time()
  captured <- app_joint_sw_capture_warnings(function() {
    tryCatch(app_joint_aoa_score_ridge_mixture(fixture, row, base, origins,
      execution, oracle), error = identity)
  })
  warnings <- captured$warnings
  if (inherits(captured$value, "error")) {
    summary <- cbind(row, data.frame(status = "contract_disqualified",
      disqualification_reason = conditionMessage(captured$value), protected_rows_loaded = 0L,
      recursive_state_finite = FALSE, training_location_mae = NA_real_,
      training_location_rmse = NA_real_, horizon1_location_mae = NA_real_,
      recursive_location_mae = NA_real_, calibration_acrps_mean = NA_real_,
      calibration_acrps_sd = NA_real_, origin_marginal_dgp_integrated_acrps = NA_real_,
      realized_acrps = NA_real_, forecast_operator = "gaussian_posterior_predictive_mixture",
      location_functionals_finite = FALSE, hard_functional_pass = FALSE,
      warning_count = length(warnings), warning_messages = paste(warnings, collapse = " | "),
      runtime_seconds_total = as.numeric(difftime(Sys.time(), started, units = "secs")),
      aoa_stage = "local1", scientific_eligibility = TRUE, stringsAsFactors = FALSE))
  } else {
    summary <- app_joint_aoa_ridge_stage_summary(captured$value, row, "local1",
      warnings, started)
    summary$scientific_eligibility <- TRUE
    summary$disqualification_reason <- ""
  }
  summary$source_git_head <- contract$scientific_head
  summary$source_git_branch <- git_state$branch[[1L]]
  summary$worker_plan_sha256 <- expected_plan
  summary$fixture_sha256 <- app_sha256_file(row$fixture_path[[1L]])
  summary$oracle_sha256 <- oracle_row$oracle_sha256[[1L]]
  files <- c(summary = app_write_csv(summary, file.path(tmp, "summary.csv")),
    warnings = app_write_csv(data.frame(warning_index = seq_along(warnings),
      warning_message = as.character(warnings), stringsAsFactors = FALSE),
      file.path(tmp, "warnings.csv")))
  app_joint_shared_write_manifest(tmp, files)
  verified <- app_joint_shared_verify_manifest(tmp, file.path(tmp, "artifact_manifest.csv"))
  app_joint_nonlinear_local_require(nrow(verified) > 0L && all(verified$verified),
    "local worker artifact manifest failed")
  writeLines("completed", file.path(tmp, "DONE"))
  if (dir.exists(out)) unlink(out, recursive = TRUE, force = TRUE)
  app_ensure_dir(dirname(out))
  if (!file.rename(tmp, out)) stop("Could not publish local worker.", call. = FALSE)
  invisible(out)
}

app_joint_nonlinear_local_collect <- function(scenario_root) {
  health <- app_joint_nonlinear_local_health(scenario_root)
  app_joint_nonlinear_local_require(health$failed[[1L]] == 0L &&
    health$completed[[1L]] == health$expected[[1L]],
    "local expansion is not complete and failure-free")
  plan <- app_read_csv(file.path(scenario_root, "local1_worker_plan.csv"))
  scores <- app_bind_rows_fill(lapply(plan$local1_worker_id, function(worker_id) {
    directory <- app_joint_nonlinear_local_worker_dir(scenario_root, worker_id)
    verified <- app_joint_shared_verify_manifest(directory,
      file.path(directory, "artifact_manifest.csv"))
    app_joint_nonlinear_local_require(nrow(verified) > 0L && all(verified$verified),
      "local worker artifact mismatch")
    app_read_csv(file.path(directory, "summary.csv"))
  }))
  expected_plan <- app_joint_nonlinear_local_plan_hash(scenario_root)
  app_joint_nonlinear_local_require(nrow(scores) == nrow(plan) &&
    !anyDuplicated(scores$local1_worker_id) &&
    setequal(as.integer(scores$local1_worker_id), as.integer(plan$local1_worker_id)) &&
    all(scores$worker_plan_sha256 == expected_plan),
    "local worker identities or plan hashes differ from the freeze")
  scores
}

app_joint_nonlinear_local_combine_scores <- function(prior, local) {
  require <- app_joint_nonlinear_local_require
  local <- app_joint_nonlinear_r1b_normalize_stage_id(local, "local1_worker_id")
  prior <- app_joint_nonlinear_r1b_normalize_serialized_types(prior)
  local <- app_joint_nonlinear_r1b_normalize_serialized_types(local)
  require(identical(names(prior), names(local)),
    "prior and local substantive schemas differ")
  classes_prior <- vapply(prior, function(x) paste(class(x), collapse = "/"), character(1L))
  classes_local <- vapply(local, function(x) paste(class(x), collapse = "/"), character(1L))
  require(identical(unname(classes_prior), unname(classes_local)),
    "prior and local column classes differ")
  rbind(prior, local)
}

app_joint_nonlinear_local_finalize <- function(root, control_root,
    scientific_root = getwd()) {
  contract <- app_joint_nonlinear_local_read_contract(control_root)
  control_state <- app_joint_nonlinear_local_control_state(control_root, contract)
  scenario_root <- app_joint_aoa_scenario_root(root, contract$scenario_id)
  preflight <- app_joint_nonlinear_local_preflight(root, control_root, scientific_root)
  local <- app_joint_nonlinear_local_collect(scenario_root)
  prior <- app_read_csv(file.path(scenario_root, "r1ab_scores.csv"))
  scores <- app_joint_nonlinear_local_combine_scores(prior, local)
  require <- app_joint_nonlinear_local_require
  require(nrow(local) == contract$worker_count && nrow(scores) == 27648L &&
    length(unique(scores$candidate_id)) == 9216L &&
    all(table(scores$candidate_id) == contract$fixture_count),
    "combined local-expansion cardinality failed")
  require(all(scores$source_git_head == contract$scientific_head) &&
    all(as.integer(scores$protected_rows_loaded) == 0L) &&
    all(scores$forecast_operator == "gaussian_posterior_predictive_mixture") &&
    all(local$worker_plan_sha256 == app_joint_nonlinear_local_plan_hash(scenario_root)) &&
    !anyDuplicated(paste(local$candidate_id, local$replicate_id, sep = "::")),
    "combined local-expansion scientific identity failed")
  scientific_contract <- app_joint_aoa_read_contract(file.path(
    app_joint_aoa_campaign_root(scenario_root), "frozen_contract.csv"))
  axes <- app_joint_aoa_read_axes(file.path(app_joint_aoa_campaign_root(scenario_root),
    "frozen_axes.csv"))
  baseline <- app_read_csv(file.path(scenario_root, "r1a_baseline_aggregate.csv"))
  aggregate <- app_joint_aoa_ridge_aggregate(scores)
  aggregate <- app_joint_nonlinear_r1b_apply_screen_rules(aggregate, scores, baseline,
    scientific_contract, axes)
  base_registry <- app_read_csv(file.path(scenario_root, "candidate_registry.csv"))
  local_registry <- app_read_csv(file.path(scenario_root, "local1_candidate_registry.csv"))
  registry <- rbind(base_registry, local_registry)
  fixtures <- app_read_csv(file.path(scenario_root, "fixture_manifest.csv"))
  r2_control <- list(r2_candidate_ceiling = contract$r2_candidate_ceiling)
  r2 <- app_joint_nonlinear_r1b_r2_frontier(aggregate, registry, fixtures,
    scientific_contract, r2_control)
  next_files <- app_joint_aoa_freeze_plan(scenario_root, "r2", r2)
  best <- aggregate[order(aggregate$rank), , drop = FALSE][1L, , drop = FALSE]
  local_rows <- aggregate[aggregate$candidate_role == "local_expansion_top32", , drop = FALSE]
  decision <- data.frame(status = "LOCAL1_COMPLETE_R2_FROZEN_NOT_LAUNCHED",
    terminal_workers = nrow(local), combined_terminal_workers = nrow(scores),
    combined_candidates = nrow(aggregate), fit_capable_candidates = sum(aggregate$fit_capable),
    baseline_improving_candidates = sum(aggregate$improves_baseline),
    local_fit_capable_candidates = sum(local_rows$fit_capable),
    local_baseline_improving_candidates = sum(local_rows$improves_baseline),
    best_candidate_id = best$candidate_id, best_candidate_rank = best$rank,
    best_primary_score = best$origin_marginal_dgp_integrated_acrps_mean,
    local_candidate_wins = best$candidate_role == "local_expansion_top32",
    r2_candidates = length(unique(r2$candidate_id)), r2_workers = nrow(r2),
    r2_launched = FALSE, repeated_expansion_allowed = FALSE,
    protected_rows_opened = FALSE, article_updated = FALSE,
    scientific_head = contract$scientific_head,
    control_head = control_state$head,
    stringsAsFactors = FALSE)
  comparison <- data.frame(group = c("prior", "local", "combined"),
    candidates = c(8192L, nrow(local_rows), nrow(aggregate)),
    fit_capable = c(sum(aggregate$candidate_role != "local_expansion_top32" & aggregate$fit_capable),
      sum(local_rows$fit_capable), sum(aggregate$fit_capable)),
    baseline_improving = c(sum(aggregate$candidate_role != "local_expansion_top32" &
      aggregate$improves_baseline), sum(local_rows$improves_baseline),
      sum(aggregate$improves_baseline)), stringsAsFactors = FALSE)
  provenance <- data.frame(control_version = contract$version,
    scientific_head = contract$scientific_head,
    control_head = control_state$head,
    control_branch = control_state$branch,
    local_plan_sha256 = app_joint_nonlinear_local_plan_hash(scenario_root),
    protected_rows_opened = FALSE, stringsAsFactors = FALSE)
  files <- c(local_scores = app_write_csv(local,
      file.path(scenario_root, "local1_scores.csv")),
    combined_scores = app_write_csv(scores,
      file.path(scenario_root, "r1ab_local1_scores.csv")),
    combined_aggregate = app_write_csv(aggregate,
      file.path(scenario_root, "r1ab_local1_aggregate.csv")),
    comparison = app_write_csv(comparison,
      file.path(scenario_root, "local1_comparison.csv")),
    decision = app_write_csv(decision,
      file.path(scenario_root, "local1_final_decision.csv")),
    health = app_write_csv(app_joint_nonlinear_local_health(scenario_root),
      file.path(scenario_root, "local1_health.csv")),
    preflight = app_write_csv(preflight,
      file.path(scenario_root, "local1_preflight.csv")),
    provenance = app_write_csv(provenance,
      file.path(scenario_root, "local1_control_provenance.csv")), next_files)
  manifest <- app_joint_shared_write_manifest(scenario_root, files,
    filename = "local1_final_manifest.csv")
  verified <- app_joint_shared_verify_manifest(scenario_root, manifest)
  require(nrow(verified) == length(files) && all(verified$verified),
    "local-expansion final manifest failed")
  app_write_csv(verified, file.path(scenario_root,
    "local1_final_manifest_verification.csv"))
  decision
}
