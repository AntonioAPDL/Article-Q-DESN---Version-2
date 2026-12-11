# The live screen is a read-only predecessor. Stage outputs cannot fit on or
# compare against any article realization.
app_tt500q_parent <- function(root, id, p, mode, accepted_head) {
  pin <- file.path(root, "campaign")
  app_tt500_packet(pin, "identity.csv")
  identity <- app_joint_review_read(file.path(pin, "identity.csv"))
  stopifnot(nrow(identity) == 1L, identity$scope == mode,
    identity$source_head == accepted_head, identity$role == "development_only")
  dest <- file.path(root, id, "rhs_shortlist")
  shortlist_sha <- app_tt500_packet(dest, c("aggregate.csv", "profiles.csv", "specifications.csv"))
  spec <- app_joint_review_read(file.path(dest, "specifications.csv"))
  stopifnot(dir.exists(file.path(root, id, "inputs")))
  contexts <- app_tt500_context(root, id, p)
  registry <- contexts$registry
  registry_row <- match(spec$candidate_id, registry$candidate_id)
  stopifnot(nrow(spec) >= 1L, nrow(spec) <= p$shortlist, !anyDuplicated(spec$candidate_id),
    all(spec$scenario_id == id), all(spec$fit_capable), all(spec$supported),
    all(spec$contexts == (if (p$smoke) 1L else 9L)),
    all(spec$retained_state_budget <= p$science$maximum_promotable_state_budget),
    all(is.finite(spec$rhs_tau0) & spec$rhs_tau0 > 0), !anyNA(registry_row))
  columns <- c("architecture_signature", "D", "n", "retained_state_budget",
    "response_lags", "alpha", "rho", "pi_in", "pi_w", "input_scale", "reservoir_seed")
  for (k in columns) stopifnot(identical(as.character(spec[[k]]),
    as.character(registry[[k]][registry_row])))
  spec$n_tilde[spec$D == 1L] <- ""
  list(spec = spec, inputs = contexts$inputs, inputs_sha = contexts$sha,
    shortlist_sha = shortlist_sha)
}

app_tt500q_controls <- function(p) {
  normal <- app_joint_normal_t1_read_contract()
  normal$tau <- .5
  if (p$smoke) {
    normal$normal_max_iter <- normal$al_max_iter <- 5L
    normal$normal_min_iter <- normal$al_min_iter <- 2L
    normal$posterior_components <- 4L
  }
  normal
}

app_tt500q_fresh <- function(root, id, p, stage) {
  indices <- switch(stage, tail = 11:13, k7 = 21:25)
  if (p$smoke) indices <- head(indices, 1L)
  dest <- file.path(root, id, paste0(stage, "_inputs"))
  names <- paste0("development_", indices, ".rds")
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    registry <- app_joint_sw_read_registry()
    info <- registry[registry$scenario_id == id, , drop = FALSE]
    for (i in seq_along(indices)) saveRDS(
      app_tt500_generate_development(info, indices[[i]], p, tmp),
      file.path(tmp, names[[i]]), compress = FALSE)
  })
  sha <- app_tt500_packet(dest, names)
  list(sha = sha, inputs = lapply(file.path(dest, names), readRDS))
}

app_tt500q_design <- function(input, candidate, p) {
  s <- input$selector
  stopifnot(isTRUE(s$selector_fixture), s$protected_rows_persisted == 0L,
    length(s$y_history) == max(p$base$fit),
    identical(s$detailed_split$full_time_index, c(p$base$washout, p$base$fit)),
    identical(input$oracle$forecast_map, app_joint_mq_window_map(p$base$validation)),
    identical(input$oracle$observed_y, s$y_history[p$base$validation]),
    p$smoke || identical(input$oracle$diagnostics$status, "pass"))
  design <- app_joint_pure_build_design(s, candidate, p$base)
  stopifnot(nrow(design$Z) == 1000L,
    identical(design$row_meta$full_time_index[design$train_local], p$base$inner),
    all(design$reservoir$Q_is_identity), !design$raw_inputs_in_readout)
  design
}

app_tt500q_metrics <- function(tau, q, design, fit, input) {
  t <- design$train_local
  k <- match(tau, design$tau)
  loc <- as.numeric(fit$alpha_mean + design$Z[t, , drop = FALSE] %*% fit$beta_mean)
  truth <- input$oracle$true_q[, k]
  h1 <- input$oracle$forecast_map$horizon == 1L
  score <- app_joint_recursive_oracle_point_score(input$oracle, matrix(q, ncol = 1L), tau, 1)
  data.frame(tau = tau, train = mean(abs(loc - design$true_q[t, k])),
    h1 = mean(abs(q[h1] - truth[h1])), loss = score$origin_marginal_dgp_integrated_acrps,
    realized = score$realized_acrps, converged = isTRUE(fit$converged))
}

app_tt500q_score <- function(input, row, p, stage, controls) {
  start <- proc.time()[[3L]]
  row$reservoir_seed <- row$reservoir_seed + row$seed_offset
  row$normal_rhs_tau0 <- row$rhs_tau0
  design <- app_tt500q_design(input, row, p)
  normal <- app_joint_normal_m1_normal_initializer(design, row, p$base, controls)
  offsets <- if (stage == "median") {
    if (p$smoke) c(1, 2) else p$science$al_scale_multipliers
  } else row$multiplier
  run <- function(multiplier) {
    row$rhs_tau0 <- row$normal_rhs_tau0 * multiplier
    # Only the Normal fit is reused. Reinitialize the AL shrinkage state
    # under its own global scale; alpha/beta/sigma starts do not change.
    init <- normal
    init$rhs_state <- app_joint_qvp_initialize_rhs_state(1L, ncol(design$Z),
      tau0 = row$rhs_tau0, zeta2 = init$zeta2, slab_fixed = init$slab_fixed)
    init$rhs_state <- app_joint_qvp_update_rhs_vb_state(init$rhs_state,
      init$beta_mean, init$beta_cov, K = 1L, p = ncol(design$Z),
      n_inner = controls$rhs_vb_inner)$state
    median <- app_joint_normal_m1_fit_al(design, row, init, controls)
    seed <- input$seed
    map <- input$oracle$forecast_map
    check_map <- function(pred) stopifnot(identical(
      app_joint_review_map(as.data.frame(pred[c("origin_index", "horizon", "full_time_index")])),
      app_joint_review_map(map)))
    if (stage == "median") {
      pred <- app_joint_normal_m1_recursive_al_mixture(design, input$selector,
        median, p$base, 1:3, controls, seed + controls$median_posterior_seed_offset,
        seed + controls$transition_seed_offset)
      check_map(pred)
      ans <- app_tt500q_metrics(.5, pred$qhat, design, median, input)
    } else if (stage == "tail") {
      ans <- do.call(rbind, lapply(c(.05, .95), function(tau) {
        fit <- app_joint_normal_t1_fit_tail(design, row, init, median, tau, controls)
        pred <- app_joint_normal_t1_recursive_mixture(design, input$selector,
          median, fit, tau, p$base, 1:3, controls,
          seed + controls$median_posterior_seed_offset,
          seed + controls$tail_posterior_seed_offset,
          seed + controls$transition_seed_offset)
        check_map(pred)
        app_tt500q_metrics(tau, pred$qhat, design, fit, input)
      }))
    } else {
      order <- app_joint_swq_continuation_order()
      all <- list("0.50" = median)
      for (i in seq_len(nrow(order))[-1L]) {
        all[[sprintf("%.2f", order$tau[[i]])]] <- app_joint_normal_t1_fit_tail(
          design, row, init, all[[sprintf("%.2f", order$parent_tau[[i]])]],
          order$tau[[i]], controls)
      }
      tau <- p$science$tau
      fits <- all[sprintf("%.2f", tau)]
      n <- controls$posterior_components
      beta <- do.call(cbind, lapply(seq_along(fits), function(k)
        app_joint_recursive_mvn_draws(fits[[k]]$beta_mean, fits[[k]]$beta_cov,
          n, seed + controls$median_posterior_seed_offset + 7919L * k)))
      alpha <- matrix(rep(vapply(fits, function(f) f$alpha_mean[[1L]], numeric(1)),
        each = n), nrow = n)
      design$forecast_map <- map
      fixture <- list(y = input$selector$y_history, scenario_id = input$selector$scenario_id)
      set.seed(seed + controls$transition_seed_offset)
      n_inner <- if (p$smoke) 2L else 4L
      issued <- app_joint_qmix_particle_forecast(design, fixture, row, beta, alpha,
        matrix(runif(n * n_inner * nrow(map)), n * n_inner), n_inner,
        tail_rule = "exponential_tail")$canonical_q
      ans <- do.call(rbind, lapply(seq_along(tau), function(k)
        app_tt500q_metrics(tau[[k]], issued[, k], design, fits[[k]], input)))
      stopifnot(all(issued[, -1L] >= issued[, -ncol(issued)] - 1e-10))
    }
    stopifnot(all(is.finite(as.matrix(ans[c("train", "h1", "loss", "realized")]))))
    cbind(candidate_id = row$candidate_id, multiplier = multiplier,
      seed_offset = row$seed_offset, replicate = row$replicate,
      ans, seconds = proc.time()[[3L]] - start,
      peak_rss_kib = app_joint_sw_vm_hwm_kib())
  }
  do.call(rbind, lapply(offsets, run))
}

app_tt500q_stage <- function(root, id, stage, profiles, input, p, cpus, identity) {
  dest <- file.path(root, id, stage)
  control <- app_tt500q_controls(p)
  offsets <- if (p$smoke || stage == "k7") 0L else p$offsets
  plan <- merge(profiles, expand.grid(seed_offset = offsets,
    replicate = seq_along(input$inputs)), by = NULL)
  key <- function(z) paste(z$candidate_id, z$multiplier, z$seed_offset, z$replicate)
  stopifnot(nrow(plan) > 0L, !anyDuplicated(key(plan)))
  packet <- file.path(dest, "plan")
  if (!dir.exists(packet)) app_tt500_publish(packet, function(tmp) {
    saveRDS(list(plan = plan, identity = identity, control = control, input_sha = input$sha),
      file.path(tmp, "plan.rds"))
    app_write_csv(plan, file.path(tmp, "plan.csv"))
  })
  sha <- app_tt500_packet(packet, c("plan.rds", "plan.csv"))
  stopifnot(identical(readRDS(file.path(packet, "plan.rds")),
    list(plan = plan, identity = identity, control = control, input_sha = input$sha)))
  paths <- file.path(dest, sprintf("worker_%04d", seq_len(nrow(plan))))
  read_result <- function(k) {
    app_tt500_packet(paths[[k]], c("result.csv", "receipt.csv"))
    row <- app_joint_review_read(file.path(paths[[k]], "receipt.csv"))
    ans <- app_joint_review_read(file.path(paths[[k]], "result.csv"))
    stopifnot(nrow(row) == 1L, row$worker == k, row$plan_sha == sha,
      all(ans$candidate_id == plan$candidate_id[[k]]),
      all(ans$replicate == plan$replicate[[k]] & ans$seed_offset == plan$seed_offset[[k]]))
    ans
  }
  missing <- which(!dir.exists(paths))
  done <- setdiff(seq_len(nrow(plan)), missing)
  if (length(done)) invisible(lapply(done, read_result))
  if (length(missing)) {
    n <- min(length(cpus), length(missing))
    groups <- split(missing, rep_len(seq_len(n), length(missing)))
    result <- parallel::mclapply(seq_along(groups), function(j) {
      parallel::mcaffinity(cpus[[j]] + 1L)
      stopifnot(identical(as.integer(parallel::mcaffinity()), cpus[[j]] + 1L))
      for (k in groups[[j]]) {
        row <- plan[k, , drop = FALSE]
        score <- app_tt500q_score(input$inputs[[row$replicate]], row, p, stage, control)
        app_tt500_publish(paths[[k]], function(tmp) {
          app_write_csv(score, file.path(tmp, "result.csv"))
          app_write_csv(data.frame(worker = k, plan_sha = sha), file.path(tmp, "receipt.csv"))
        })
      }
      TRUE
    }, mc.cores = n, mc.preschedule = TRUE)
    stopifnot(all(vapply(result, isTRUE, logical(1))))
  }
  message(id, " ", stage, ": ", nrow(plan), "/", nrow(plan), " workers verified")
  do.call(rbind, lapply(seq_len(nrow(plan)), read_result))
}

app_tt500q_choose <- function(scores, anchor, p, stage) {
  ids <- unique(scores[c("candidate_id", "multiplier")])
  science <- p$science
  taus <- switch(stage, median = .5, tail = c(.05, .95), k7 = science$tau)
  weight <- if (stage == "k7") science$weights else rep(1 / length(taus), length(taus))
  av <- function(x) mean(x)
  check <- function(x, ref, k, tau) {
    relative <- if (k == "h1") science$horizon1_relative_margin else
      if (tau %in% c(.05, .95)) science$tail_relative_margin else science$median_relative_margin
    absolute <- if (k == "h1") science$horizon1_absolute_margin else
      if (tau %in% c(.05, .95)) science$tail_absolute_margin else science$median_absolute_margin
    all(vapply(list(av, max), function(f)
      f(x[[k]]) <= f(ref[[k]]) + max(absolute, abs(f(ref[[k]])) * relative), logical(1)))
  }
  rows <- lapply(seq_len(nrow(ids)), function(i) {
    row <- ids[i, ]
    x <- scores[scores$candidate_id == row$candidate_id &
      scores$multiplier == row$multiplier, ]
    ref <- if (stage == "median") scores[scores$candidate_id == row$candidate_id &
      scores$multiplier == 1, ] else anchor
    key <- function(z) paste(z$tau, z$replicate, z$seed_offset)
    stopifnot(length(key(ref)) == length(key(x)), !anyDuplicated(key(x)),
      setequal(key(ref), key(x)), identical(sort(unique(x$tau)), taus))
    fit_capable <- all(vapply(taus, function(tau) {
      xx <- x[x$tau == tau, ]; rr <- ref[ref$tau == tau, ]
      check(xx, rr, "train", tau) && check(xx, rr, "h1", tau)
    }, logical(1)))
    # In the sealed K7 confirmation a challenger needs both a better mean
    # and at least three favorable matched fixtures to replace the control.
    losses <- function(z) vapply(taus, function(tau) mean(z$loss[z$tau == tau]), numeric(1))
    paired <- merge(x[c("tau", "replicate", "seed_offset", "loss")],
      ref[c("tau", "replicate", "seed_offset", "loss")],
      by = c("tau", "replicate", "seed_offset"), sort = FALSE)
    d <- (paired$loss.x - paired$loss.y) * weight[match(paired$tau, taus)]
    wins <- sum(tapply(d, paired$replicate, sum) < 0)
    cbind(row, fit_capable = fit_capable, loss = sum(weight * losses(x)),
      delta = sum(weight * (losses(x) - losses(ref))), favorable_fixtures = wins)
  })
  frame <- do.call(rbind, rows)
  frame[order(!frame$fit_capable, frame$loss, abs(log(frame$multiplier)),
    frame$candidate_id), , drop = FALSE]
}

app_tt500q_run <- function(root, upstream, id, p, cpus, head, predecessor) {
  mode <- if (p$smoke) "smoke" else "production"
  parent <- app_tt500q_parent(upstream, id, p, mode, predecessor)
  identity <- list(source_head = head, upstream_head = predecessor,
    shortlist_sha256 = parent$shortlist_sha, development_sha256 = parent$inputs_sha,
    scenario = id, scope = mode)
  specs <- parent$spec
  specs$multiplier <- NA_real_
  median <- app_tt500q_stage(root, id, "median", specs,
    list(inputs = parent$inputs, sha = parent$inputs_sha), p, cpus, identity)
  m <- app_tt500q_choose(median, NULL, p, "median")
  chosen <- m[m$fit_capable, , drop = FALSE]
  chosen <- chosen[!duplicated(chosen$candidate_id), ]
  stopifnot(nrow(chosen) > 0L)
  ref <- data.frame(candidate_id = specs$candidate_id[[1L]], multiplier = 1)
  profiles <- function(x) merge(specs[, setdiff(names(specs), "multiplier")],
    unique(x[c("candidate_id", "multiplier")]), by = "candidate_id")
  tail_input <- app_tt500q_fresh(root, id, p, "tail")
  t1 <- app_tt500q_stage(root, id, "tail", profiles(rbind(
    head(chosen, 2L)[c("candidate_id", "multiplier")], ref)), tail_input, p, cpus, identity)
  selection <- app_tt500q_choose(t1, t1[t1$candidate_id == ref$candidate_id &
    t1$multiplier == ref$multiplier, ], p, "tail")
  rm(tail_input)
  fresh <- app_tt500q_fresh(root, id, p, "k7")
  # Freeze finalists before loading any confirmation scores. A control
  # always proceeds; a failing challenger cannot bypass its tail gate.
  finalists <- rbind(head(selection[selection$fit_capable, ], 2L)[names(ref)], ref)
  k7 <- app_tt500q_stage(root, id, "k7", profiles(finalists), fresh, p, cpus, identity)
  k <- app_tt500q_choose(k7, k7[k7$candidate_id == ref$candidate_id &
    k7$multiplier == ref$multiplier, ], p, "k7")
  accepted <- k[k$fit_capable & (k$candidate_id == ref$candidate_id & k$multiplier == 1 |
    k$delta < 0 & k$favorable_fixtures >= (if (p$smoke) 1L else 3L)), , drop = FALSE]
  stopifnot(nrow(accepted) >= 1L)
  winner <- profiles(accepted[1L, ])
  winner$normal_rhs_tau0 <- winner$rhs_tau0
  winner$quantile_rhs_tau0 <- winner$rhs_tau0 * winner$multiplier
  dest <- file.path(root, id, "qualified")
  files <- c("median.csv", "tails.csv", "k7.csv", "selected_spec.csv", "receipt.rds")
  if (!dir.exists(dest)) app_tt500_publish(dest, function(tmp) {
    app_write_csv(m, file.path(tmp, files[[1L]]))
    app_write_csv(selection, file.path(tmp, files[[2L]]))
    app_write_csv(k, file.path(tmp, files[[3L]]))
    app_write_csv(winner, file.path(tmp, files[[4L]]))
    saveRDS(list(identity = identity, tail_sha256 = app_joint_fc_sha256(
      file.path(root, id, "tail_inputs", "manifest.csv")), k7_sha256 = fresh$sha,
      scope = "development_only", final_refit_complete = FALSE), file.path(tmp, files[[5L]]))
  })
  app_tt500_packet(dest, files)
  message(id, " TT500 development specification qualified; no article fits or scores")
}
