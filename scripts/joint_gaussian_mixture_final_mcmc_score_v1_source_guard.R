# Exact additive source guard for the Gaussian-mixture final MCMC/score lane.

app_joint_gaussian_mixture_final_mcmc_score_source_constants <- function() {
  list(
    parent_head = "076e08a3260d22aca136b691b7a435421743a037",
    predecessor_manifest = paste0("docs/reproducibility/",
      "joint_qdesn_gaussian_mixture_final_vb_v1_sources_20261207.csv"),
    predecessor_manifest_sha256 =
      "bd1406744d14592047459a260b5486b02b865c7506bfa363924e0ee407576dd9",
    manifest = paste0("docs/reproducibility/",
      "joint_qdesn_gaussian_mixture_final_mcmc_score_v1_sources_20261207.csv"),
    manifest_sha256 =
      "5fbbe4ab3bcfe6884e3dd0a2e390206f98e6680229b79c5a761ead36f5cb95a9",
    expected_paths = 7L,
    scopes = "application"
  )
}

app_joint_gaussian_mixture_final_mcmc_score_source_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_GAUSSIAN_MIXTURE_FINAL_MCMC_SCORE_SOURCE_GUARD:",
    message), call. = FALSE)
}

app_joint_gaussian_mixture_final_mcmc_score_source_structure <- function(manifest) {
  constants <- app_joint_gaussian_mixture_final_mcmc_score_source_constants()
  require <- app_joint_gaussian_mixture_final_mcmc_score_source_require
  require(identical(names(manifest), c("path", "role", "mode", "sha256", "blob")),
    "manifest schema is exact")
  require(nrow(manifest) == constants$expected_paths && !anyNA(manifest) &&
    !anyDuplicated(manifest$path) &&
    identical(manifest$path, sort(manifest$path, method = "radix")),
    "manifest contains exactly seven sorted unique application paths")
  require(all(manifest$role == "joint_gaussian_mixture_final_mcmc_score_v1"),
    "roles cannot broaden authorization")
  require(all(manifest$mode %in% c("100644", "100755")) &&
    all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
    all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "source modes and hashes are complete")
  invisible(TRUE)
}

app_check_joint_gaussian_mixture_final_mcmc_score_sources <- function(repo_root,
    manifest_sha256 =
      app_joint_gaussian_mixture_final_mcmc_score_source_constants()$manifest_sha256) {
  root <- normalizePath(repo_root, mustWork = TRUE)
  constants <- app_joint_gaussian_mixture_final_mcmc_score_source_constants()
  require <- app_joint_gaussian_mixture_final_mcmc_score_source_require
  checks <- character()
  check <- function(ok, message) {
    require(ok, message); checks <<- c(checks, message)
  }
  git_run <- function(args, allow_failure = FALSE) {
    out <- suppressWarnings(system2("git", c("--no-replace-objects", "-C",
      shQuote(root), args), stdout = TRUE, stderr = TRUE))
    status <- attr(out, "status")
    status <- if (is.null(status)) 0L else as.integer(status)
    if (!allow_failure) check(status == 0L,
      paste("Git check", paste(args, collapse = " ")))
    list(out = unname(as.character(out)), status = status)
  }
  git <- function(args) git_run(args)$out
  regular <- function(path) file.exists(path) && !isTRUE(file.info(path)$isdir) &&
    identical(unname(Sys.readlink(path)), "")

  check(git_run(c("merge-base", "--is-ancestor", constants$parent_head,
    "HEAD"), TRUE)$status == 0L,
    "MCMC/score lane descends from the frozen final-VB closeout")

  predecessor_file <- file.path(root, constants$predecessor_manifest)
  check(regular(predecessor_file) && identical(
    unname(tools::sha256sum(predecessor_file)[[1L]]),
    constants$predecessor_manifest_sha256),
    "predecessor source manifest retains its immutable pin")
  predecessor <- utils::read.csv(predecessor_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  predecessor_files <- file.path(root, predecessor$path)
  check(all(vapply(predecessor_files, regular, logical(1L))) &&
    identical(unname(tools::sha256sum(predecessor_files)), predecessor$sha256),
    "every final-VB scientific source byte remains frozen")
  predecessor_parent_blobs <- vapply(predecessor$path, function(path) {
    git(c("rev-parse", shQuote(paste0(constants$parent_head, ":", path))))[[1L]]
  }, character(1L))
  check(identical(unname(predecessor_parent_blobs), predecessor$blob),
    "final-VB source blobs match the frozen parent tree")

  manifest_file <- file.path(root, constants$manifest)
  check(regular(manifest_file) && identical(manifest_sha256,
    constants$manifest_sha256) && identical(
      unname(tools::sha256sum(manifest_file)[[1L]]), constants$manifest_sha256),
    "MCMC/score source manifest matches internal and caller pins")
  manifest <- utils::read.csv(manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_joint_gaussian_mixture_final_mcmc_score_source_structure(manifest)
  files <- file.path(root, manifest$path)
  check(all(vapply(files, regular, logical(1L))),
    "authorized MCMC/score sources remain regular files")
  observed <- manifest
  observed$sha256 <- unname(tools::sha256sum(files))
  observed$blob <- vapply(manifest$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  observed$mode <- ifelse(bitwAnd(as.integer(file.info(files)$mode), 73L) == 0L,
    "100644", "100755")
  check(identical(observed, manifest),
    "every authorized MCMC/score source byte and mode matches")
  absent <- vapply(manifest$path, function(path) git_run(c("cat-file", "-e",
    shQuote(paste0(constants$parent_head, ":", path))), TRUE)$status != 0L,
    logical(1L))
  check(all(absent), "every MCMC/score application path is additive")

  changes <- union(git(c("diff", "--no-ext-diff", "--no-renames", "--name-only",
    constants$parent_head, "--", constants$scopes)),
    git(c("diff", "--cached", "--no-ext-diff", "--no-renames", "--name-only",
      constants$parent_head, "--", constants$scopes)))
  check(setequal(changes, manifest$path) && length(changes) == nrow(manifest),
    "application delta is exactly the seven authorized additive paths")
  untracked <- git(c("ls-files", "--others", "--exclude-standard", "--",
    constants$scopes))
  untracked <- untracked[!grepl("(^|/)__pycache__/[^/]+[.]pyc$", untracked)]
  check(length(untracked) == 0L,
    "untracked application implementations are absent")
  indexed <- git(c("ls-files", "--stage", "--",
    vapply(manifest$path, shQuote, character(1L))))
  check(length(indexed) == nrow(manifest) &&
    all(grepl("^(100644|100755) [a-f0-9]{40} 0\\t", indexed)),
    "all authorized MCMC/score sources are tracked without conflicts")
  indexed_paths <- sub("^[^\\t]+\\t", "", indexed)
  indexed_modes <- sub("^([0-9]{6}) .*$", "\\1", indexed)
  indexed_blobs <- sub("^[0-9]{6} ([a-f0-9]{40}) 0\\t.*$", "\\1", indexed)
  check(identical(unname(indexed_modes[match(manifest$path, indexed_paths)]),
      manifest$mode) &&
    identical(unname(indexed_blobs[match(manifest$path, indexed_paths)]),
      manifest$blob), "index matches every MCMC/score authorization")
  attr(checks, "authorized_paths") <- manifest$path
  invisible(checks)
}
