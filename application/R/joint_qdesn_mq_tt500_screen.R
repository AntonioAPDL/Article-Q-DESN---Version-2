# Development-only production screening. Nothing in this module opens the
# article realization, a protected forecast bank, or a final-fit packet.
app_tt500_policy <- function(smoke = FALSE) {
  science <- app_joint_aoa_read_contract()
  base <- modifyList(app_joint_sw_read_contract(), app_joint_mq_window("T500"))
  base$inner_calibration_rows <- 90L
  base$ordinary_promotion_dimension <- science$maximum_promotable_state_budget
  exec <- app_joint_aoa_read_execution_contract()
  list(smoke = smoke, science = science, base = base, execution = exec,
    seed_offset = if (smoke) 870000L else 860000L,
    width_limit = min(science$maximum_ridge_state_budget, base$max_readout_dimension),
    rhs = list(rhs_max_iter = if (smoke) 4L else 500L,
      rhs_min_iter = if (smoke) 2L else 50L, rhs_tolerance = 1e-3),
    tau0 = if (smoke) c(.01, 1) else 10^c(-20, -15, -10, -8, -6, -4, -2, 0, 2:5),
    slabs = if (smoke) 1 else c(.01, .10, .25, 1, 4, 16, 64),
    offsets = c(0L, 101L, 202L), r3 = 64L, f1 = 25L, f2 = 12L, f3 = 4L,
    shortlist = 3L)
}

app_tt500_publish <- function(dest, write_payload) {
  stopifnot(!file.exists(dest))
  app_ensure_dir(dirname(dest))
  temp <- tempfile(paste0(".", basename(dest), "-"), tmpdir = dirname(dest))
  dir.create(temp)
  on.exit(if (dir.exists(temp)) unlink(temp, recursive = TRUE), add = TRUE)
  write_payload(temp)
  app_write_csv(app_joint_fc_output_manifest(temp), file.path(temp, "manifest.csv"))
  app_joint_review_manifest(temp, "manifest.csv")
  writeLines("verified", file.path(temp, "DONE"))
  stopifnot(file.rename(temp, dest))
  invisible(dest)
}

app_tt500_packet <- function(dest, files) {
  stopifnot(identical(readLines(file.path(dest, "DONE"), warn = FALSE), "verified"))
  manifest <- app_joint_review_read(file.path(dest, "manifest.csv"))
  stopifnot(setequal(manifest$relative_path, files), nrow(manifest) == length(files))
  app_joint_review_manifest(dest, "manifest.csv")
  app_joint_fc_sha256(file.path(dest, "manifest.csv"))
}

app_tt500_registry <- function(id, p) {
  if (!p$smoke) return(app_joint_aoa_candidate_registry(id))
  data.frame(scenario_id = id, candidate_id = "generated_smoke", tranche = "A",
    source_candidate_role = "generated_smoke", joint_backend_eligible = TRUE,
    architecture_signature = "generated_D2_4x3", D = 2L, n = "4;3",
    n_tilde = "4", retained_state_budget = 7L, response_lags = 5L,
    exogenous_lags = 0L, alpha = "0.4;0.6", rho = "0.7;0.8", pi_w = "1;1",
    pi_in = "1;1", input_scale = 0.1, reservoir_seed = 86549L)
}

app_tt500_inputs <- function(root, id, p) {
  dest <- file.path(root, id, "inputs")
  ids <- if (p$smoke) 1L else 1:3
  files <- c("registry.csv", paste0("development_", ids, ".rds"))
  if (dir.exists(dest)) return(app_tt500_packet(dest, files))
  registry <- app_joint_sw_read_registry()
  info <- registry[registry$scenario_id == id, , drop = FALSE]
  row <- app_joint_mq_tt500_dgp_row(app_joint_sw_derived_dgp_registry(registry = info))
  app_tt500_publish(dest, function(tmp) {
    x <- app_tt500_registry(id, p)
    stopifnot(all(x$retained_state_budget <= p$width_limit), !anyDuplicated(x$candidate_id))
    app_write_csv(x, file.path(tmp, "registry.csv"))
    for (i in ids) {
      row$seed <- as.integer(info$selector_seed_base + p$seed_offset + i)
      row$seed_role <- sprintf("tt500_development_%02d", i)
      fixture <- app_joint_qdesn_fixture_from_registry_row(row)
      fixture$registry_row <- row
      selector <- app_joint_mq_tt500_selector(fixture, info$article_seed)
      map <- app_joint_aoa_forecast_map(selector, p$base, 1:3)
      e <- p$execution
      n <- if (p$smoke) 2L else e$oracle_shards
      paths <- vapply(seq_len(n), function(j) {
        path <- file.path(tmp, paste0("shard_", j, ".rds"))
        saveRDS(app_joint_recursive_dgp_shard(fixture, map,
          if (p$smoke) 64L else e$oracle_paths_per_shard,
          row$seed + e$oracle_seed_offset + j), path, compress = FALSE)
        path
      }, character(1))
      oracle <- app_joint_recursive_combine_oracle_shards(paths, fixture,
        p$science$tau, p$science$weights, e$oracle_analytic_tolerance,
        e$oracle_split_tolerance)
      unlink(paths)
      if (!p$smoke && !identical(oracle$diagnostics$status, "pass")) {
        stop("Development oracle did not meet horizon-one/split-half tolerance: ", id, "/", i)
      }
      saveRDS(list(selector = selector, oracle = oracle, seed = row$seed),
        file.path(tmp, paste0("development_", i, ".rds")), compress = FALSE)
    }
  })
  app_tt500_packet(dest, files)
}

app_tt500_context <- function(root, id, p) {
  sha <- app_tt500_inputs(root, id, p)
  dest <- file.path(root, id, "inputs")
  registry <- app_joint_review_read(file.path(dest, "registry.csv"))
  registry$n_tilde[registry$D == 1L] <- ""
  inputs <- lapply(if (p$smoke) 1L else 1:3, function(i) {
    x <- readRDS(file.path(dest, paste0("development_", i, ".rds")))
    stopifnot(isTRUE(x$selector$selector_fixture), x$selector$protected_rows_persisted == 0L,
      identical(x$selector$detailed_split$full_time_index, c(p$base$washout, p$base$fit)),
      length(x$selector$y_history) == max(p$base$fit),
      x$selector$seed == x$seed,
      x$selector$seed_role == sprintf("tt500_development_%02d", i),
      x$selector$scenario_id == id, x$oracle$scenario_id == id,
      identical(x$oracle$forecast_map, app_joint_mq_window_map(p$base$validation)),
      identical(as.numeric(x$oracle$observed_y), x$selector$y_history[p$base$validation]),
      p$smoke || identical(x$oracle$diagnostics$status, "pass"))
    x
  })
  list(sha = sha, registry = registry, inputs = inputs)
}

app_tt500_grid <- function(x, offsets, replicates, scales = NA_real_, slabs = NA_real_) {
  merge(x, expand.grid(seed_offset = offsets, replicate_id = replicates,
    rhs_tau0 = scales, rhs_zeta2_fixed = slabs), by = NULL)
}

app_tt500_generate_development <- function(info, index, p, tmp) {
  row <- app_joint_mq_tt500_dgp_row(app_joint_sw_derived_dgp_registry(registry = info))
  row$seed <- as.integer(info$selector_seed_base + p$seed_offset + index)
  row$seed_role <- sprintf("tt500_development_%02d", index)
  fixture <- app_joint_qdesn_fixture_from_registry_row(row)
  fixture$registry_row <- row
  selector <- app_joint_mq_tt500_selector(fixture, info$article_seed)
  map <- app_joint_aoa_forecast_map(selector, p$base, 1:3)
  e <- p$execution
  n <- if (p$smoke) 2L else e$oracle_shards
  paths <- vapply(seq_len(n), function(j) {
    path <- tempfile("shard_", tmpdir = tmp)
    saveRDS(app_joint_recursive_dgp_shard(fixture, map,
      if (p$smoke) 64L else e$oracle_paths_per_shard,
      row$seed + e$oracle_seed_offset + j), path, compress = FALSE)
    path
  }, character(1))
  on.exit(unlink(paths))
  oracle <- app_joint_recursive_combine_oracle_shards(paths, fixture,
    p$science$tau, p$science$weights, e$oracle_analytic_tolerance,
    e$oracle_split_tolerance)
  if (!p$smoke && !identical(oracle$diagnostics$status, "pass")) {
    stop("Development oracle failed precision: ", info$scenario_id, "/", index)
  }
  list(selector = selector, oracle = oracle, seed = row$seed)
}

app_tt500_task_key <- function(plan) {
  paste(plan$candidate_id, plan$replicate_id, plan$seed_offset,
    formatC(as.numeric(plan$rhs_tau0), digits = 13, format = "e"),
    formatC(as.numeric(plan$rhs_zeta2_fixed), digits = 13, format = "e"), sep = ":")
}

app_tt500_score_task <- function(row, input, p) {
  row$dgp_seed <- input$seed
  row$reservoir_seed <- as.integer(row$reservoir_seed + row$seed_offset)
  if (!is.na(row$rhs_tau0)) {
    stopifnot(row$retained_state_budget <= p$science$maximum_promotable_state_budget,
      is.finite(row$rhs_tau0), row$rhs_tau0 > 0)
  }
  # Only explicit numerical failures are disqualifications; unknown errors
  # abort the queue rather than silently marking a whole broken tranche done.
  capture <- app_joint_sw_capture_warnings(function() tryCatch(
    if (is.na(row$rhs_tau0)) app_joint_aoa_score_ridge_mixture(input$selector,
      row, p$base, 1:3, p$execution, input$oracle) else
      app_joint_normal_rhsf_score(input$selector, row, p$base, 1:3,
        p$execution, input$oracle, p$rhs), error = identity))
  fit <- capture$value
  score <- data.frame(candidate_id = row$candidate_id, replicate_id = row$replicate_id,
    seed_offset = row$seed_offset, rhs_tau0 = row$rhs_tau0,
    rhs_zeta2_fixed = row$rhs_zeta2_fixed, status = "disqualified",
    train = NA_real_, h1 = NA_real_, loss = NA_real_, realized = NA_real_,
    seconds = NA_real_, rss_kib = NA_real_, condition = NA_real_,
    saturation = NA_real_, stability = NA_real_, vb_converged = NA,
    vb_iterations = NA_integer_, vb_final_delta = NA_real_, reason = "",
    warnings = paste(unique(capture$warnings), collapse = " | "))
  if (inherits(fit, "error")) {
    message <- conditionMessage(fit)
    if (!grepl("nonfinite|non-finite|not positive definite|computationally singular|overflow",
        message, ignore.case = TRUE)) stop(fit)
    score$reason <- message
    return(score)
  }
  d <- fit$design
  stopifnot(identical(d$row_meta$full_time_index[d$train_local], p$base$inner),
    identical(app_joint_review_map(fit$detail), app_joint_review_map(input$oracle$forecast_map)),
    ncol(d$X) == 1L + row$retained_state_budget, all(d$reservoir$Q_is_identity),
    !d$raw_inputs_in_readout, d$diagnostic$protected_rows_loaded == 0L)
  loc <- app_joint_pht4_location_metrics(fit)
  s <- fit$summary
  score$train <- loc$training_location_mae
  score$h1 <- loc$horizon1_location_mae
  score$loss <- s$origin_marginal_dgp_integrated_acrps
  score$realized <- s$realized_acrps
  score$seconds <- s$runtime_seconds
  score$rss_kib <- s$peak_rss_kib
  score$condition <- s$condition_number
  score$saturation <- s$recursive_state_saturation_fraction
  score$stability <- s$particle_half_relative_shift
  if (!is.na(row$rhs_tau0)) {
    score$vb_converged <- s$converged
    score$vb_iterations <- s$iterations
    score$vb_final_delta <- s$final_delta
  }
  if (isTRUE(s$recursive_state_finite) &&
      all(is.finite(unlist(score[c("train", "h1", "loss", "realized")])))) {
    score$status <- "pass"
  } else score$reason <- "nonfinite_functional_or_design"
  score
}

# A batch is a restart unit, not a scientific replicate. Only an atomic,
# hash-verified result with the same immutable plan may be reused.
app_tt500_run_stage <- function(root, id, stage, plan, ctx, p, cpus,
    source_head, cap = Inf) {
  stopifnot(nrow(plan) > 0L, !anyDuplicated(app_tt500_task_key(plan)))
  stage_root <- file.path(root, id, stage)
  frozen <- file.path(stage_root, "plan")
  identity <- data.frame(stage = stage, scenario = id, input_sha256 = ctx$sha,
    source_head = source_head, scope = if (p$smoke) "generated" else "production",
    tasks = nrow(plan), batch_size = 8L)
  if (!dir.exists(frozen)) app_tt500_publish(frozen, function(tmp) {
    app_write_csv(plan, file.path(tmp, "plan.csv"))
    saveRDS(plan, file.path(tmp, "plan.rds"), compress = FALSE)
    app_write_csv(identity, file.path(tmp, "identity.csv"))
  })
  plan_sha <- app_tt500_packet(frozen, c("identity.csv", "plan.csv", "plan.rds"))
  saved <- readRDS(file.path(frozen, "plan.rds"))
  checked <- app_joint_review_read(file.path(frozen, "identity.csv"))
  stopifnot(identical(saved, plan), identical(checked, identity))
  batch <- split(seq_len(nrow(plan)), ceiling(seq_len(nrow(plan)) / identity$batch_size))
  dirs <- file.path(stage_root, sprintf("batch_%05d", seq_along(batch)))
  read_batch <- function(k) {
    app_tt500_packet(dirs[[k]], c("receipt.csv", "scores.csv"))
    receipt <- app_joint_review_read(file.path(dirs[[k]], "receipt.csv"))
    score <- app_joint_review_read(file.path(dirs[[k]], "scores.csv"))
    stopifnot(nrow(receipt) == 1L, receipt$plan_sha256 == plan_sha,
      receipt$batch == k, identical(app_tt500_task_key(score),
        app_tt500_task_key(saved[batch[[k]], , drop = FALSE])),
      all(score$status %in% c("pass", "disqualified")))
    score
  }
  existing <- which(dir.exists(dirs))
  scores <- vector("list", length(batch))
  if (length(existing)) scores[existing] <- lapply(existing, read_batch)
  missing <- setdiff(seq_along(batch), existing)
  if (is.finite(cap)) missing <- head(missing, max(0L, cap - length(existing)))
  if (length(missing)) {
    workers <- min(length(cpus), length(missing))
    pool <- split(missing, rep_len(seq_len(workers), length(missing)))
    result <- parallel::mclapply(seq_along(pool), function(j) {
      parallel::mcaffinity(cpus[[j]] + 1L)
      stopifnot(identical(as.integer(parallel::mcaffinity()), cpus[[j]] + 1L))
      for (k in pool[[j]]) {
        at <- batch[[k]]
        payload <- do.call(rbind, lapply(at, function(i) {
          row <- saved[i, , drop = FALSE]
          if (row$D == 1L) row$n_tilde <- ""
          app_tt500_score_task(row, ctx$inputs[[row$replicate_id]], p)
        }))
        app_tt500_publish(dirs[[k]], function(tmp) {
          app_write_csv(payload, file.path(tmp, "scores.csv"))
          app_write_csv(data.frame(plan_sha256 = plan_sha, batch = k),
            file.path(tmp, "receipt.csv"))
        })
      }
      TRUE
    }, mc.cores = workers, mc.preschedule = TRUE)
    stopifnot(all(vapply(result, isTRUE, logical(1))))
    scores[missing] <- lapply(missing, read_batch)
  }
  done <- sum(lengths(scores) > 0L)
  message(sprintf("%s %s: %d/%d batches verified", id, stage, done, length(batch)))
  if (done != length(batch)) return(invisible(NULL))
  do.call(rbind, scores)
}

app_tt500_aggregate <- function(scores, p, reference = NULL) {
  keys <- c("candidate_id", "rhs_tau0", "rhs_zeta2_fixed")
  group <- app_tt500_task_key(transform(scores, replicate_id = 0L, seed_offset = 0L))
  fields <- c("train", "h1", "loss")
  limit <- function(value, field) {
    x <- p$science
    value + if (field == "train") max(x$median_absolute_margin,
      abs(value) * x$median_relative_margin) else
      max(x$horizon1_absolute_margin, abs(value) * x$horizon1_relative_margin)
  }
  row_key <- function(x) paste(x$candidate_id, x$replicate_id, x$seed_offset)
  if (!is.null(reference)) stopifnot(!anyDuplicated(row_key(reference)))
  rows <- lapply(split(scores, group), function(x) {
    good <- all(x$status == "pass")
    avg <- vapply(x[fields], mean, numeric(1))
    worst <- vapply(x[fields], max, numeric(1))
    if (!is.null(reference) && good) {
      exact <- match(row_key(x), row_key(reference))
      stopifnot(!anyNA(exact))
      ref <- reference[exact, , drop = FALSE]
      good <- all(ref$status == "pass") && all(vapply(c("train", "h1"), function(k)
        mean(x[[k]]) <= limit(mean(ref[[k]]), k) &&
          max(x[[k]]) <= limit(max(ref[[k]]), k), logical(1)))
    }
    cbind(x[1L, keys], data.frame(contexts = nrow(x), fit_capable = good,
      train = avg[["train"]], h1 = avg[["h1"]], loss = avg[["loss"]],
      loss_worst = worst[["loss"]]))
  })
  do.call(rbind, rows)
}

app_tt500_rank <- function(x, registry, p) {
  x <- x[x$fit_capable, , drop = FALSE]
  if (!nrow(x)) return(x)
  width <- registry$retained_state_budget[match(x$candidate_id, registry$candidate_id)]
  stopifnot(!anyNA(width))
  # Apply the frozen near-tie band to the best member of each tier, not
  # transitively across overlapping pairs.
  order_loss <- order(x$loss, x$loss_worst, x$train, x$candidate_id, x$rhs_tau0)
  loss <- x$loss[order_loss]
  tier <- integer(length(loss))
  first <- 1L
  for (i in seq_along(loss)) {
    if (loss[[i]] - loss[[first]] > max(p$science$near_tie_absolute_margin,
        abs(loss[[first]]) * p$science$near_tie_relative_margin)) first <- i
    tier[[i]] <- first
  }
  x[order_loss[order(tier, width[order_loss], x$loss_worst[order_loss],
    loss, x$train[order_loss], x$candidate_id[order_loss], x$rhs_tau0[order_loss])], , drop = FALSE]
}

app_tt500_screen <- function(root, id, ctx, p, cpus, head, initial_batch = FALSE) {
  r <- ctx$registry
  ix <- if (p$smoke) 1L else 1:3
  run <- function(stage, plan, cap = Inf)
    app_tt500_run_stage(root, id, stage, plan, ctx, p, cpus, head, cap)
  # Costly batches first, with a cheap separate baseline establishing all
  # data and scoring identities before the first broad production batch.
  ordered <- function(x) x[order(-x$retained_state_budget, x$candidate_id), , drop = FALSE]
  reference <- r[r$source_candidate_role %in%
    if (p$smoke) "generated_smoke" else "anchor_authoritative_v2", , drop = FALSE]
  stopifnot(nrow(reference) == 1L)
  base <- run("reference", app_tt500_grid(reference, 0L, ix))
  stopifnot(all(base$status == "pass"))
  # Named reference tasks are identical to their counterpart in A or B;
  # consume the verified baseline once instead of refitting it.
  a <- r[r$tranche == "A" & r$candidate_id != reference$candidate_id, , drop = FALSE]
  if (p$smoke) {
    ridge <- base
  } else {
    plan <- app_tt500_grid(ordered(a), 0L, ix)
    high_first <- order(-plan$retained_state_budget, plan$candidate_id, plan$replicate_id)
    first <- head(order(plan$retained_state_budget, plan$candidate_id, plan$replicate_id), 8L)
    plan <- plan[c(first, setdiff(high_first, first)), ]
    ridge <- run("ridge_a", plan, if (initial_batch) 1L else Inf)
    if (initial_batch) return(invisible(NULL))
    if (reference$tranche == "A") ridge <- rbind(ridge, base)
  }
  ridge_gate <- function(x, diagnostics) {
    admissible <- r$candidate_id[app_as_bool_vec(r$joint_backend_eligible)]
    if (!p$smoke) {
      reviewed <- tapply(is.finite(diagnostics$condition) &
        diagnostics$saturation <= p$base$max_state_saturation &
        diagnostics$condition <= p$base$max_condition_number,
        diagnostics$candidate_id, function(z) all(z %in% TRUE))
      admissible <- intersect(admissible, names(reviewed)[reviewed])
    }
    x$fit_capable <- x$fit_capable &
      x$candidate_id %in% admissible &
      x$train <= mean(base$train) + max(p$science$median_absolute_margin,
        abs(mean(base$train)) * p$science$median_relative_margin) &
      x$h1 <= mean(base$h1) + max(p$science$horizon1_absolute_margin,
        abs(mean(base$h1)) * p$science$horizon1_relative_margin)
    x$fit_capable[is.na(x$fit_capable)] <- FALSE
    x
  }
  agg <- ridge_gate(app_tt500_aggregate(ridge, p), ridge)
  if (!p$smoke) {
    meta <- r[match(agg$candidate_id, r$candidate_id), , drop = FALSE]
    decision <- data.frame(agg, meta[, setdiff(names(meta), names(agg)), drop = FALSE])
    decision$rank <- rank(ifelse(decision$fit_capable, decision$loss, Inf), ties.method = "first")
    decision$improves_baseline <- decision$fit_capable & decision$loss < mean(base$loss)
    decision$on_search_boundary <- app_joint_aoa_boundary_flag(decision)
    stability <- ridge
    stability$hard_functional_pass <- stability$status == "pass"
    stability$status[stability$status == "pass"] <- "completed"
    stability$origin_marginal_dgp_integrated_acrps <- stability$loss
    decision$fixture_rank_stable <- app_joint_aoa_fixture_stability(stability, decision)
    coverage <- app_joint_aoa_coverage(decision, r)
    trigger <- app_joint_aoa_tranche_b_decision(decision, coverage, p$science)
    dest <- file.path(root, id, "ridge_a_decision")
    if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
      app_write_csv(decision, file.path(tmp, "aggregate.csv"))
      app_write_csv(trigger, file.path(tmp, "trigger.csv"))
    })
    app_tt500_packet(dest, c("aggregate.csv", "trigger.csv"))
    stopifnot(identical(app_joint_review_read(file.path(dest, "trigger.csv")), trigger))
    if (any(trigger$fired)) {
      b <- r[r$tranche == "B" & r$candidate_id != reference$candidate_id, , drop = FALSE]
      ridge <- rbind(ridge, run("ridge_b", app_tt500_grid(ordered(b), 0L, ix)))
      if (reference$tranche == "B") ridge <- rbind(ridge, base)
      agg <- ridge_gate(app_tt500_aggregate(ridge, p), ridge)
    }
  }
  frontier <- app_tt500_rank(agg, r, p)
  limit <- if (p$smoke) 1L else p$r3
  selected <- r[match(head(frontier$candidate_id, limit), r$candidate_id), , drop = FALSE]
  stopifnot(nrow(selected) > 0L)
  # R2 on the same data, seeds and operator is already covered by A/B.
  # R3 runs only the two additional seed offsets, reusing the canonical rows.
  r3_base <- ridge[ridge$candidate_id %in% selected$candidate_id, , drop = FALSE]
  r3_new <- if (p$smoke) r3_base[FALSE, ] else
    run("ridge_seed_robustness", app_tt500_grid(selected, p$offsets[-1L], ix))
  r3 <- rbind(r3_base, r3_new)
  robust <- app_tt500_rank(ridge_gate(app_tt500_aggregate(r3, p), r3), r, p)
  stopifnot(nrow(robust) > 0L)
  selected <- r[match(head(robust$candidate_id, p$f1), r$candidate_id), , drop = FALSE]
  f1 <- run("rhs_tau0", app_tt500_grid(selected, 0L, ix, p$tau0))
  eligible <- app_tt500_rank(app_tt500_aggregate(f1, p, r3), r, p)
  eligible <- head(eligible[!duplicated(eligible$candidate_id), ], p$f2)
  if (!nrow(eligible)) stop("No fit-capable RHS profile; stop without changing thresholds: ", id)
  profiles <- function(x) merge(x[c("candidate_id", "rhs_tau0")], r, by = "candidate_id")
  extend <- function(x, offsets, slabs) merge(profiles(x),
    expand.grid(seed_offset = offsets, replicate_id = ix, rhs_zeta2_fixed = slabs), by = NULL)
  f2 <- if (p$smoke) f1[FALSE, ] else
    run("rhs_seed_robustness", extend(eligible, p$offsets[-1L], NA_real_))
  scale_keys <- function(x) paste(x$candidate_id, formatC(x$rhs_tau0, digits = 16, format = "e"))
  matched <- rbind(f1[scale_keys(f1) %in% scale_keys(eligible), ], f2)
  best <- head(app_tt500_rank(app_tt500_aggregate(matched, p, r3), r, p), p$f3)
  if (!nrow(best)) stop("No fit-capable RHS profile; seed-robustness gate: ", id)
  f3 <- run("rhs_slab", extend(best, if (p$smoke) 0L else p$offsets, p$slabs))
  learned <- matched[scale_keys(matched) %in% scale_keys(best), ]
  aggregate <- app_tt500_aggregate(rbind(learned, f3), p, r3)
  aggregate$supported <- is.na(aggregate$rhs_zeta2_fixed) | vapply(
    seq_len(nrow(aggregate)), function(i) {
      a <- aggregate[i, ]
      if (is.na(a$rhs_zeta2_fixed)) return(TRUE)
      x <- f3[scale_keys(f3) == scale_keys(a) & f3$rhs_zeta2_fixed == a$rhs_zeta2_fixed, ]
      y <- learned[match(paste(scale_keys(x), x$replicate_id, x$seed_offset),
        paste(scale_keys(learned), learned$replicate_id, learned$seed_offset)), ]
      stopifnot(nrow(x) == nrow(y), !anyNA(y$candidate_id))
      delta <- x$loss - y$loss
      all(is.finite(delta)) && mean(delta) < 0 &&
        sum(delta < 0) >= (if (p$smoke) 1L else 5L) &&
        sum(tapply(delta, x$seed_offset, mean) < 0) >= (if (p$smoke) 1L else 2L)
    }, logical(1))
  good <- app_tt500_rank(aggregate[aggregate$supported, ], r, p)
  shortlisted <- head(good[!duplicated(good$candidate_id), ], p$shortlist)
  if (!nrow(shortlisted)) stop("No fit-capable RHS profile; slab gate: ", id)
  dest <- file.path(root, id, "rhs_shortlist")
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    app_write_csv(aggregate, file.path(tmp, "aggregate.csv"))
    app_write_csv(shortlisted, file.path(tmp, "profiles.csv"))
    app_write_csv(merge(shortlisted, r, by = "candidate_id", sort = FALSE),
      file.path(tmp, "specifications.csv"))
  })
  app_tt500_packet(dest, c("aggregate.csv", "profiles.csv", "specifications.csv"))
  message(id, " development-only normal RHS shortlist verified.")
  invisible(shortlisted)
}
