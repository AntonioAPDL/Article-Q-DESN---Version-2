script_arg <- commandArgs(FALSE)[grep("^--file=", commandArgs(FALSE))]
script_path <- sub("^--file=", "", script_arg[[1L]])
control_root <- normalizePath(file.path(dirname(script_path), "..", ".."),
  mustWork = TRUE)
sys.source(file.path(control_root, "application", "scripts",
  "_joint_qdesn_regime_rnnc_calibration_v2_bootstrap.R"),
  envir = environment())
sys.source(file.path(control_root, "application", "R",
  "joint_qdesn_regime_rnnc_winner_final_comparison_v1.R"),
  envir = environment())

contract <- app_rnnc_fc_contract()
stopifnot(contract$selected_id == "rnnc_sf_13__cal_07")
stopifnot(contract$final_members == 100L, contract$final_shards == 10L)
stopifnot(contract$members_per_shard == 10L,
  contract$paths_per_member == 20L)
stopifnot(contract$fit_rows == 1300L, contract$evaluation_rows == 990L)
stopifnot(identical(contract$tau, c(.05, .10, .25, .50, .75, .90, .95)))
stopifnot(abs(sum(contract$weights) - .9) < 1e-14)

temporary <- tempfile("rnnc_fc_status_")
dir.create(temporary)
plan <- data.frame(worker_id = 1:10)
app_rnnc_write_csv(plan, file.path(temporary, "final_plan.csv"))
app_rnnc_write_csv(data.frame(status = "PREPARED_NOT_LAUNCHED"),
  file.path(temporary, "workflow_state.csv"))
status <- app_rnnc_fc_status(temporary)
stopifnot(status$expected == 10L, status$completed == 0L,
  status$failed == 0L, status$remaining == 10L)
unlink(temporary, recursive = TRUE)
cat("RNNC winner final comparison focused test: PASS\n")
