app_rnnc_frontier_contract_path <- function(control_root) {
  file.path(control_root, "application", "config",
    "joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1.csv")
}

app_rnnc_frontier_contract <- function(control_root) {
  path <- app_rnnc_frontier_contract_path(control_root)
  table <- app_rnnc_read_csv(path)
  if (!identical(names(table), c("section", "name", "value", "type", "description")) ||
      anyDuplicated(table$name)) {
    app_rnnc_stop("RNNC fit-frontier continuation contract is malformed.")
  }
  value <- function(name) {
    row <- table[table$name == name, , drop = FALSE]
    if (nrow(row) != 1L) app_rnnc_stop("Missing fit-frontier contract value: ", name)
    as.character(row$value[[1L]])
  }
  integer_names <- c("required_broad_workers", "required_expansion_workers",
    "required_eligible_candidates", "required_fit_capable_candidates",
    "coarse_fit_capable_minimum", "downstream_fit_capable_minimum",
    "protected_rows_allowed_during_selection")
  numeric_names <- c("required_fit_limit", "required_fourth_fit_rmse")
  logical_names <- c("fit_threshold_changed", "additional_expansion_authorized",
    "source_worker_rerun_authorized", "automatic_article_promotion")
  out <- list(table = table, path = path)
  for (name in integer_names) out[[name]] <- as.integer(value(name))
  for (name in numeric_names) out[[name]] <- as.numeric(value(name))
  for (name in logical_names) out[[name]] <- app_rnnc_parse_bool(value(name), name)
  character_names <- setdiff(table$name,
    c(integer_names, numeric_names, logical_names))
  for (name in character_names) out[[name]] <- value(name)
  valid <- identical(out$continuation_version,
      "joint_qdesn_rnnc_all_scenario_fit_frontier_continuation_v1") &&
    out$required_broad_workers == 96L && out$required_expansion_workers == 32L &&
    out$required_eligible_candidates == 128L &&
    out$required_fit_capable_candidates == 3L &&
    out$coarse_fit_capable_minimum == 3L &&
    out$downstream_fit_capable_minimum == 4L &&
    out$protected_rows_allowed_during_selection == 0L &&
    !out$fit_threshold_changed && !out$additional_expansion_authorized &&
    !out$source_worker_rerun_authorized && !out$automatic_article_promotion
  if (!valid) app_rnnc_stop("RNNC fit-frontier continuation invariants failed.")
  out
}

app_rnnc_frontier_inventory <- function(root) {
  root <- normalizePath(root, mustWork = TRUE)
  relative <- sort(list.files(root, recursive = TRUE, all.files = TRUE,
    include.dirs = FALSE, no.. = TRUE), method = "radix")
  paths <- file.path(root, relative)
  data.frame(relative_path = relative,
    size_bytes = as.numeric(file.info(paths)$size),
    sha256 = unname(tools::sha256sum(paths)), stringsAsFactors = FALSE)
}

app_rnnc_frontier_source_paths <- function(source_campaign_root, policy) {
  campaign <- normalizePath(source_campaign_root, mustWork = TRUE)
  control <- normalizePath(file.path(campaign, "..", "..", ".."), mustWork = TRUE)
  runtime <- file.path(campaign, policy$required_source_scenario)
  if (!dir.exists(runtime)) app_rnnc_stop("Frozen RNNC source scenario is missing.")
  list(campaign = campaign, control = control, runtime = normalizePath(runtime))
}

app_rnnc_frontier_verify_source <- function(control_root, source_campaign_root,
                                             verify_manifests = TRUE) {
  policy <- app_rnnc_frontier_contract(control_root)
  base_contract <- app_rnnc_all_contract(control_root)
  paths <- app_rnnc_frontier_source_paths(source_campaign_root, policy)
  source_head <- app_rnnc_git_value(paths$control, c("rev-parse", "HEAD"))
  source_branch <- app_rnnc_git_value(paths$control, c("branch", "--show-current"))
  source_status <- app_rnnc_git_value(paths$control,
    c("status", "--porcelain", "--untracked-files=no"))
  if (source_head != policy$required_source_head ||
      source_branch != policy$required_source_branch || nzchar(source_status)) {
    app_rnnc_stop("Frozen RNNC source worktree identity changed.")
  }
  if (basename(paths$campaign) != policy$required_source_run_tag ||
      !file.exists(file.path(paths$campaign, ".orchestration", "CONTROLLER_FAILED"))) {
    app_rnnc_stop("Frozen RNNC source campaign is not the audited failed controller.")
  }
  metadata <- readRDS(file.path(paths$runtime, "runtime_metadata.rds"))
  state <- app_rnnc_read_csv(file.path(paths$runtime, "workflow_state.csv"))
  if (state$status[[1L]] != policy$required_source_state ||
      state$protected_rows_loaded[[1L]] != 0L ||
      !identical(metadata$protected_rows_loaded, 0L) ||
      isTRUE(metadata$protected_source_recorded) ||
      metadata$contract_sha256 != policy$required_source_contract_sha256 ||
      metadata$registry_sha256 != policy$required_source_registry_sha256) {
    app_rnnc_stop("Frozen RNNC source state or protected-data boundary changed.")
  }
  source_contract <- file.path(paths$control, "application", "config",
    "joint_qdesn_rnnc_all_scenario_fixed_seed_v1.csv")
  source_registry <- file.path(paths$control, "application", "config",
    "joint_qdesn_rnnc_all_scenario_fixed_seed_v1_registry.csv")
  aggregate_path <- file.path(paths$runtime, "broad_expansion_aggregate.csv")
  observed_hashes <- c(contract = app_rnnc_sha256(source_contract),
    registry = app_rnnc_sha256(source_registry),
    aggregate = app_rnnc_sha256(aggregate_path))
  expected_hashes <- c(contract = policy$required_source_contract_sha256,
    registry = policy$required_source_registry_sha256,
    aggregate = policy$required_source_aggregate_sha256)
  if (!identical(observed_hashes, expected_hashes) ||
      app_rnnc_sha256(base_contract$path) != policy$required_source_contract_sha256) {
    app_rnnc_stop("RNNC source contract, registry, or aggregate hash changed.")
  }
  broad_plan <- app_rnnc_read_csv(app_rnnc_verify_plan(paths$runtime, "broad_plan"))
  expansion_plan <- app_rnnc_read_csv(app_rnnc_verify_plan(paths$runtime,
    "expansion_plan"))
  if (nrow(broad_plan) != policy$required_broad_workers ||
      nrow(expansion_plan) != policy$required_expansion_workers) {
    app_rnnc_stop("RNNC source worker plans changed.")
  }
  broad_dirs <- file.path(paths$runtime, "broad_workers",
    sprintf("worker_%05d", broad_plan$worker_id))
  expansion_dirs <- file.path(paths$runtime, "expansion_workers",
    sprintf("worker_%05d", expansion_plan$worker_id))
  if (!all(file.exists(file.path(c(broad_dirs, expansion_dirs), "DONE"))) ||
      any(file.exists(file.path(c(broad_dirs, expansion_dirs), "FAILED")))) {
    app_rnnc_stop("RNNC source workers are incomplete or failed.")
  }
  stored <- app_rnnc_read_csv(aggregate_path)
  if (isTRUE(verify_manifests)) {
    scores <- rbind(app_rnnc_all_collect(paths$runtime, "broad"),
      app_rnnc_all_collect(paths$runtime, "expansion"))
    recomputed <- app_rnnc_all_aggregate(scores, base_contract)
    if (!isTRUE(all.equal(stored, recomputed, check.attributes = FALSE,
        tolerance = 1e-14))) {
      app_rnnc_stop("RNNC source aggregate does not reproduce from worker artifacts.")
    }
  }
  fit_capable <- sum(stored$fit_capable)
  eligible <- sum(stored$eligible)
  ordered_fit <- sort(stored$fit_rmse)
  fit_limit <- unique(stored$fit_limit)
  if (eligible != policy$required_eligible_candidates ||
      fit_capable != policy$required_fit_capable_candidates ||
      length(fit_limit) != 1L ||
      abs(fit_limit - policy$required_fit_limit) > 1e-14 ||
      abs(ordered_fit[[4L]] - policy$required_fourth_fit_rmse) > 1e-14) {
    app_rnnc_stop("RNNC source fit frontier no longer matches the audit.")
  }
  receipt <- data.frame(source_branch = source_branch, source_head = source_head,
    source_campaign = paths$campaign, source_scenario = policy$required_source_scenario,
    broad_workers = nrow(broad_plan), expansion_workers = nrow(expansion_plan),
    eligible_candidates = eligible, fit_capable_candidates = fit_capable,
    fit_limit = fit_limit, fourth_fit_rmse = ordered_fit[[4L]],
    fourth_fit_gap = ordered_fit[[4L]] - fit_limit,
    protected_rows_loaded = 0L, source_aggregate_sha256 = observed_hashes[["aggregate"]],
    stringsAsFactors = FALSE)
  list(paths = paths, metadata = metadata, aggregate = stored, receipt = receipt)
}

app_rnnc_frontier_adopt_import <- function(control_root, source_campaign_root,
                                            destination_campaign_root) {
  verified <- app_rnnc_frontier_verify_source(control_root, source_campaign_root,
    verify_manifests = TRUE)
  policy <- app_rnnc_frontier_contract(control_root)
  destination_campaign <- normalizePath(destination_campaign_root, mustWork = TRUE)
  destination_runtime <- file.path(destination_campaign,
    policy$required_source_scenario)
  if (!dir.exists(destination_runtime) ||
      identical(destination_runtime, verified$paths$runtime)) {
    app_rnnc_stop("RNNC continuation import destination is missing or aliases the source.")
  }
  source_inventory <- app_rnnc_frontier_inventory(verified$paths$runtime)
  destination_inventory <- app_rnnc_frontier_inventory(destination_runtime)
  if (!identical(source_inventory, destination_inventory)) {
    app_rnnc_stop("Copied RNNC runtime differs from the frozen source before adoption.")
  }
  receipts <- file.path(destination_campaign, "import_receipts")
  dir.create(receipts, recursive = TRUE, showWarnings = FALSE)
  app_rnnc_write_csv(source_inventory,
    file.path(receipts, "source_runtime_transfer_inventory.csv"))
  app_rnnc_write_csv(verified$receipt,
    file.path(receipts, "source_runtime_verification.csv"))
  adapted <- c("runtime_metadata.rds", "selection_fixture_receipt.csv",
    "selection_oracle_receipt.csv")
  before <- vapply(adapted, function(name) {
    app_rnnc_sha256(file.path(destination_runtime, name))
  }, character(1L))
  file.copy(file.path(destination_runtime, adapted), file.path(receipts, adapted),
    overwrite = FALSE)
  metadata <- readRDS(file.path(destination_runtime, "runtime_metadata.rds"))
  metadata$source_control_root <- metadata$control_root
  metadata$source_runtime_root <- metadata$runtime_root
  metadata$control_root <- normalizePath(control_root)
  metadata$runtime_root <- normalizePath(destination_runtime)
  metadata$fixture_path <- file.path(metadata$runtime_root, "selection_fixture.rds")
  metadata$oracle_path <- file.path(metadata$runtime_root, "selection_oracle.rds")
  metadata$continuation_version <- policy$continuation_version
  metadata$continuation_parent_head <- policy$required_parent_head
  app_rnnc_save_rds(metadata, file.path(destination_runtime, "runtime_metadata.rds"))
  for (name in c("selection_fixture_receipt.csv", "selection_oracle_receipt.csv")) {
    table <- app_rnnc_read_csv(file.path(destination_runtime, name))
    table$path <- if (name == "selection_fixture_receipt.csv") {
      metadata$fixture_path
    } else metadata$oracle_path
    app_rnnc_write_csv(table, file.path(destination_runtime, name))
  }
  after <- vapply(adapted, function(name) {
    app_rnnc_sha256(file.path(destination_runtime, name))
  }, character(1L))
  app_rnnc_write_csv(data.frame(relative_path = adapted, source_sha256 = before,
    continuation_sha256 = after, adaptation = c("continuation path metadata",
      "continuation fixture path", "continuation oracle path"),
    stringsAsFactors = FALSE), file.path(receipts, "import_adaptation_manifest.csv"))
  unchanged <- setdiff(source_inventory$relative_path, adapted)
  current <- app_rnnc_frontier_inventory(destination_runtime)
  current <- current[match(unchanged, current$relative_path), , drop = FALSE]
  source_unchanged <- source_inventory[match(unchanged,
    source_inventory$relative_path), , drop = FALSE]
  if (!identical(current, source_unchanged)) {
    app_rnnc_stop("Immutable RNNC imported artifacts changed during adoption.")
  }
  app_rnnc_write_csv(data.frame(status = "PASS",
    imported_files = nrow(source_inventory), adapted_files = length(adapted),
    immutable_files_verified = length(unchanged), source_workers_rerun = 0L,
    protected_rows_loaded = 0L, stringsAsFactors = FALSE),
    file.path(receipts, "import_verification.csv"))
  verified$receipt
}

app_rnnc_frontier_select_architectures <- function(aggregate, registry,
                                                    base_contract, policy) {
  fit_capable <- aggregate[aggregate$fit_capable, , drop = FALSE]
  eligible <- aggregate[aggregate$eligible, , drop = FALSE]
  if (nrow(fit_capable) < policy$coarse_fit_capable_minimum ||
      nrow(eligible) < base_contract$architecture_advance) {
    app_rnnc_stop("Too few coarse RNNC candidates passed the continuation gates.")
  }
  baseline <- "rnnc_paper_anchor"
  near_fit <- eligible[!eligible$configuration_id %in%
    c(baseline, fit_capable$configuration_id), , drop = FALSE]
  near_fit <- near_fit[order(near_fit$fit_rmse, near_fit$dgp_integrated_acrps,
    near_fit$configuration_id), , drop = FALSE]
  leader_pool <- unique(c(baseline, fit_capable$configuration_id,
    near_fit$configuration_id))
  leaders <- utils::head(leader_pool, 8L)
  if (length(leaders) != 8L || !baseline %in% leaders) {
    app_rnnc_stop("RNNC continuation leader set is incomplete.")
  }
  diverse <- app_rnnc_v2_diverse_ids(registry, leaders, 4L)
  ids <- c(leaders, diverse)
  if (length(ids) != base_contract$architecture_advance || anyDuplicated(ids)) {
    app_rnnc_stop("RNNC continuation architecture advancement is incomplete.")
  }
  match_index <- match(ids, aggregate$configuration_id)
  fit_rank <- match(ids,
    aggregate$configuration_id[order(aggregate$fit_rmse,
      aggregate$dgp_integrated_acrps, aggregate$configuration_id)])
  data.frame(configuration_id = ids,
    advancement_role = ifelse(ids == baseline, "native_reference",
      ifelse(ids %in% fit_capable$configuration_id, "fit_capable_score_leader",
        ifelse(ids %in% leaders, "near_fit_review", "diversity"))),
    coarse_rank = match_index,
    coarse_fit_rank = fit_rank,
    coarse_fit_capable = ids %in% fit_capable$configuration_id,
    coarse_eligible = ids %in% eligible$configuration_id,
    coarse_dgp_integrated_acrps = aggregate$dgp_integrated_acrps[match_index],
    coarse_fit_rmse = aggregate$fit_rmse[match_index],
    coarse_fit_excess = pmax(aggregate$fit_rmse[match_index] -
      aggregate$fit_limit[match_index], 0),
    stringsAsFactors = FALSE)
}

app_rnnc_frontier_finalize_expansion <- function(runtime_root, control_root) {
  policy <- app_rnnc_frontier_contract(control_root)
  contract <- app_rnnc_all_contract(control_root)
  state <- app_rnnc_read_csv(file.path(runtime_root, "workflow_state.csv"))
  metadata <- readRDS(file.path(runtime_root, "runtime_metadata.rds"))
  if (state$status[[1L]] != "EXPANSION_READY" ||
      state$protected_rows_loaded[[1L]] != 0L ||
      !identical(metadata$protected_rows_loaded, 0L)) {
    app_rnnc_stop("RNNC fit-frontier finalization requires a protected-row-free expansion.")
  }
  broad <- app_rnnc_all_collect(runtime_root, "broad")
  expansion <- app_rnnc_all_collect(runtime_root, "expansion")
  scores <- rbind(broad, expansion)
  aggregate <- app_rnnc_all_aggregate(scores, contract)
  app_rnnc_write_csv(expansion, file.path(runtime_root, "expansion_scores.csv"))
  app_rnnc_write_csv(aggregate,
    file.path(runtime_root, "broad_expansion_aggregate.csv"))
  all_registry <- rbind(
    app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "broad_registry")),
    app_rnnc_read_csv(app_rnnc_verify_plan(runtime_root, "optional_registry")))
  advancement <- app_rnnc_frontier_select_architectures(aggregate, all_registry,
    contract, policy)
  configurations <- app_rnnc_all_registry_rows(runtime_root,
    advancement$configuration_id)
  plan <- app_rnnc_all_plan(configurations, "architecture", contract,
    metadata$master_seed, contract$architecture_reservoir_members,
    contract$architecture_paths_per_member, contract$architecture_lambda_draws,
    contract$architecture_lambda_warmup)
  app_rnnc_freeze_plan(runtime_root, "architecture_plan", plan)
  advancement$source_stage <- "broad_plus_optional_expansion"
  app_rnnc_write_csv(advancement,
    file.path(runtime_root, "broad_advancement.csv"))
  ordered_fit <- sort(aggregate$fit_rmse)
  app_rnnc_write_csv(data.frame(
    continuation_version = policy$continuation_version,
    eligible_candidates = sum(aggregate$eligible),
    fit_capable_candidates = sum(aggregate$fit_capable),
    coarse_fit_capable_minimum = policy$coarse_fit_capable_minimum,
    downstream_fit_capable_minimum = policy$downstream_fit_capable_minimum,
    fit_limit = unique(aggregate$fit_limit),
    fourth_fit_rmse = ordered_fit[[4L]],
    fourth_fit_gap = ordered_fit[[4L]] - unique(aggregate$fit_limit),
    fit_threshold_changed = FALSE, additional_expansion_authorized = FALSE,
    source_workers_rerun = 0L, protected_rows_loaded = 0L,
    stringsAsFactors = FALSE), file.path(runtime_root,
      "fit_frontier_continuation_audit.csv"))
  app_rnnc_all_state(runtime_root, "ARCHITECTURE_READY", 0L,
    paste("Three or more coarse fit-capable candidates entered higher-fidelity",
      "architecture refinement; the fit threshold and downstream four-architecture",
      "gate remain unchanged."))
  data.frame(status = "ARCHITECTURE_READY", workers = nrow(plan),
    seed_replicates = 1L, fit_threshold_changed = FALSE,
    protected_rows_loaded = 0L, stringsAsFactors = FALSE)
}
