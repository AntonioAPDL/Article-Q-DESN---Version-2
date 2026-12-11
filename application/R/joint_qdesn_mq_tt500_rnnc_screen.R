app_tt500_rnnc_rank <- function(scores, control) {
  stopifnot(!anyDuplicated(scores$configuration_id))
  ok <- is.finite(scores$expected_acrps) & is.finite(scores$fit_rmse)
  if (!any(ok)) stop("No numerically eligible RNNC configuration.")
  best <- min(scores$fit_rmse[ok])
  scores$fit_capable <- ok & scores$fit_rmse <= best +
    max(control$fit_absolute_margin, best * control$fit_relative_margin)
  scores[order(!scores$fit_capable, scores$expected_acrps, scores$fit_rmse,
    scores$configuration_id), , drop = FALSE]
}

app_tt500_rnnc_stage <- function(dest, config, input, budget, p, identity, cpus) {
  stopifnot(nrow(config) > 0L, !anyDuplicated(config$configuration_id))
  plan <- file.path(dest, "plan")
  pin <- list(config = config, budget = budget, identity = identity)
  if (!dir.exists(plan)) app_tt500_publish(plan, function(tmp) {
    saveRDS(pin, file.path(tmp, "plan.rds"))
    app_write_csv(config, file.path(tmp, "config.csv"))
  })
  sha <- app_tt500_packet(plan, c("plan.rds", "config.csv"))
  stopifnot(identical(readRDS(file.path(plan, "plan.rds")), pin))
  dirs <- file.path(dest, sprintf("worker_%04d", seq_len(nrow(config))))
  get <- function(i) {
    app_tt500_packet(dirs[[i]], c("score.csv", "receipt.rds"))
    r <- readRDS(file.path(dirs[[i]], "receipt.rds"))
    s <- app_joint_review_read(file.path(dirs[[i]], "score.csv"))
    stopifnot(identical(r, list(plan = sha, worker = i)),
      nrow(s) == 1L, identical(s$configuration_id, config$configuration_id[[i]]))
    s
  }
  done <- which(dir.exists(dirs))
  invisible(lapply(done, get))
  jobs <- setdiff(seq_along(dirs), done)
  if (length(jobs)) {
    n <- min(length(cpus), length(jobs))
    group <- split(jobs, rep_len(seq_len(n), length(jobs)))
    passed <- parallel::mclapply(seq_along(group), function(j) {
      parallel::mcaffinity(cpus[[j]] + 1L)
      stopifnot(identical(as.integer(parallel::mcaffinity()), cpus[[j]] + 1L))
      for (i in group[[j]]) {
        started <- proc.time()[[3L]]
        z <- app_tt500_rnnc_development(input, config[i, ], p, budget, identity$seed)
        app_tt500_publish(dirs[[i]], function(tmp) {
          app_write_csv(data.frame(configuration_id = config$configuration_id[[i]],
            fit_rmse = z$fit_rmse, expected_acrps = z$expected_acrps,
            realized_acrps = z$realized_acrps,
            on_search_boundary = config$on_search_boundary[[i]],
            seconds = proc.time()[[3L]] - started,
            peak_rss_kib = app_joint_sw_vm_hwm_kib()), file.path(tmp, "score.csv"))
          saveRDS(list(plan = sha, worker = i), file.path(tmp, "receipt.rds"))
        })
      }
      TRUE
    }, mc.cores = n, mc.preschedule = TRUE)
    stopifnot(all(vapply(passed, isTRUE, logical(1))))
  }
  message(basename(dest), ": ", nrow(config), "/", nrow(config), " verified")
  do.call(rbind, lapply(seq_along(dirs), get))
}

app_tt500_rnnc_screen <- function(root, info, p, control_root, cpus, head) {
  id <- info$scenario_id
  r <- app_tt500_rnnc_plan(control_root, id)
  ctl <- app_rnnc_all_contract(control_root)
  dest <- file.path(root, id)
  packet <- file.path(dest, "development")
  # One new fixed scientific seed. Equal random inputs across configurations,
  # rather than a separate search over favorable RNNC seeds.
  index <- 81L
  if (!dir.exists(packet)) app_tt500_publish(packet, function(tmp) {
    z <- app_tt500_generate_development(info, index, p, tmp)
    saveRDS(z, file.path(tmp, "context.rds"), compress = FALSE)
  })
  data_id <- app_tt500_packet(packet, "context.rds")
  z <- readRDS(file.path(packet, "context.rds"))
  stopifnot(z$seed == info$selector_seed_base + p$seed_offset + index)
  identity <- list(source = head, data = data_id, seed = z$seed + 71000000L,
    mode = if (p$smoke) "generated_only" else "development_only")
  budget <- function(phase) {
    if (p$smoke) return(list(members = 1L, paths = 16L, draws = 16L, warmup = 8L))
    list(members = ctl[[paste0(phase, "_reservoir_members")]],
      paths = ctl[[paste0(phase, "_paths_per_member")]],
      draws = ctl[[paste0(phase, "_lambda_draws")]],
      warmup = ctl[[paste0(phase, "_lambda_warmup")]])
  }
  run <- function(stage, x, phase = stage) app_tt500_rnnc_stage(file.path(dest, stage),
    x, z, budget(phase), p, identity, cpus)
  choose <- function(s, n) {
    a <- app_tt500_rnnc_rank(s, ctl)
    head(a$configuration_id[a$fit_capable], n)
  }
  lookup <- function(grid, ids) {
    take <- match(ids, grid$configuration_id)
    stopifnot(length(take) > 0L, !anyNA(take))
    grid[take, , drop = FALSE]
  }
  base <- r$broad[r$broad$configuration_id == "rnnc_paper_anchor", , drop = FALSE]
  stopifnot(nrow(base) == 1L)
  broad <- if (p$smoke) r$broad[which.min(r$broad$n_units), , drop = FALSE] else r$broad
  s <- run("broad", broad)
  lead <- choose(s, 12L)
  boundary <- !p$smoke && mean(s$on_search_boundary[match(lead, s$configuration_id)]) >=
    ctl$boundary_fraction_trigger
  if (boundary) {
    s <- rbind(s, run("expansion", r$boundary_expansion, "broad"))
    broad <- rbind(broad, r$boundary_expansion)
    lead <- choose(s, 12L)
  }
  next_grid <- lookup(broad, lead)
  a <- run("architecture", next_grid)
  tops <- lookup(next_grid, choose(a, if (p$smoke) 1L else 4L))
  settings <- r$calibration
  if (p$smoke) settings <- head(settings, 1L)
  strip <- c("bandwidth_multiplier", "prior_shape", "prior_scale", "description")
  grid <- merge(tops[, setdiff(names(tops), strip), drop = FALSE], settings, by = NULL)
  grid$configuration_id <- paste(grid$architecture_id, grid$setting_id, sep = "__")
  c <- run("calibration", grid)
  finalist <- lookup(grid, choose(c, if (p$smoke) 1L else 5L))
  if (!p$smoke) {
    base$setting_id <- "cal_01"
    base$configuration_id <- "rnnc_paper_anchor__cal_01"
    if (!base$configuration_id %in% finalist$configuration_id)
      finalist <- app_bind_rows_fill(list(finalist, base))
  }
  confirmed <- run("qualification", finalist)
  winner <- lookup(finalist, choose(confirmed, 1L))
  out <- file.path(dest, "selected")
  if (!dir.exists(out)) app_tt500_publish(out, function(tmp) {
    app_write_csv(winner, file.path(tmp, "spec.csv"))
    app_write_csv(app_tt500_rnnc_rank(confirmed, ctl), file.path(tmp, "scores.csv"))
    saveRDS(c(identity, list(boundary_triggered = boundary)), file.path(tmp, "receipt.rds"))
  })
  app_tt500_packet(out, c("spec.csv", "scores.csv", "receipt.rds"))
  message(id, " RNNC selection sealed; no final refit or protected score")
}
