# Exact additive scientific-source guard for RNNC regime calibration V2.

app_rnnc_v2_source_constants <- function() list(
  parent_head = "c4aaa426e674003b0ea738edcc43b49e43df4638",
  manifest = paste0("docs/reproducibility/",
    "joint_qdesn_regime_rnnc_calibration_v2_sources_20261203.csv"),
  manifest_sha256 = "a48b1ffb3690d039c5dfa1ff02fab5bc70ef807134ee3d72f064741f767c32b9",
  expected_paths = 6L,
  additive_manifest = paste0("docs/reproducibility/",
    "joint_qdesn_rnnc_post_v2_additive_sources_20261205.csv"),
  additive_manifest_sha256 = "2dd88b215e8a61fb4ef726a12dc5cc7f7a0395c459d0cb116d53973193b572ca",
  expected_additive_paths = 13L,
  scopes = c("application/R", "application/config", "application/scripts"))

app_rnnc_v2_source_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("RNNC_V2_SOURCE_GUARD:", message), call. = FALSE)
}

app_rnnc_v2_source_structure <- function(manifest) {
  constants <- app_rnnc_v2_source_constants()
  app_rnnc_v2_source_require(
    identical(names(manifest), c("path", "role", "mode", "sha256", "blob")) &&
      nrow(manifest) == constants$expected_paths && !anyNA(manifest) &&
      !anyDuplicated(manifest$path) &&
      identical(manifest$path, sort(manifest$path, method = "radix")),
    "manifest schema and six sorted paths are exact")
  app_rnnc_v2_source_require(
    all(manifest$role == "joint_regime_rnnc_calibration_v2") &&
      all(manifest$mode %in% c("100644", "100755")) &&
      all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
      all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "authorization cannot broaden")
  invisible(TRUE)
}

app_rnnc_v2_source_bytes <- function(manifest, observed) {
  app_rnnc_v2_source_structure(manifest)
  app_rnnc_v2_source_require(identical(observed, manifest),
    "every authorized source byte and mode matches")
  invisible(TRUE)
}

app_rnnc_v2_additive_structure <- function(manifest) {
  constants <- app_rnnc_v2_source_constants()
  roles <- c("joint_regime_rnnc_post_v2",
    "joint_rnnc_all_scenario_fixed_seed_v1")
  app_rnnc_v2_source_require(
    identical(names(manifest), c("path", "role", "mode", "sha256", "blob")) &&
      nrow(manifest) == constants$expected_additive_paths && !anyNA(manifest) &&
      !anyDuplicated(manifest$path) &&
      identical(manifest$path, sort(manifest$path, method = "radix")),
    "additive manifest schema and thirteen sorted paths are exact")
  app_rnnc_v2_source_require(
    setequal(unique(manifest$role), roles) &&
      sum(manifest$role == roles[[1L]]) == 6L &&
      sum(manifest$role == roles[[2L]]) == 7L &&
      all(manifest$mode %in% c("100644", "100755")) &&
      all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
      all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "post-V2 authorization cannot broaden")
  invisible(TRUE)
}

app_rnnc_v2_additive_bytes <- function(manifest, observed) {
  app_rnnc_v2_additive_structure(manifest)
  app_rnnc_v2_source_require(identical(observed, manifest),
    "every post-V2 additive source byte and mode matches")
  invisible(TRUE)
}

app_check_rnnc_v2_sources <- function(repo_root,
    manifest_sha256 = app_rnnc_v2_source_constants()$manifest_sha256) {
  root <- normalizePath(repo_root, mustWork = TRUE)
  constants <- app_rnnc_v2_source_constants()
  checks <- character()
  check <- function(ok, message) {
    app_rnnc_v2_source_require(ok, message)
    checks <<- c(checks, message)
  }
  git_run <- function(args, allow_failure = FALSE) {
    output <- suppressWarnings(system2("git", c("--no-replace-objects", "-C",
      shQuote(root), args), stdout = TRUE, stderr = TRUE))
    status <- attr(output, "status"); if (is.null(status)) status <- 0L
    if (!allow_failure) check(status == 0L,
      paste("Git check", paste(args, collapse = " ")))
    list(output = unname(as.character(output)), status = as.integer(status))
  }
  git <- function(args) git_run(args)$output
  regular <- function(path) file.exists(path) && !isTRUE(file.info(path)$isdir) &&
    identical(unname(Sys.readlink(path)), "")

  check(git_run(c("merge-base", "--is-ancestor", constants$parent_head, "HEAD"),
    TRUE)$status == 0L, "lane descends from the frozen RNNC V1 benchmark")
  manifest_file <- file.path(root, constants$manifest)
  check(regular(manifest_file) && identical(manifest_sha256,
    constants$manifest_sha256) && identical(
      unname(tools::sha256sum(manifest_file)[[1L]]), constants$manifest_sha256),
    "manifest matches immutable internal and caller pins")
  manifest <- utils::read.csv(manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_rnnc_v2_source_structure(manifest)
  additive_file <- file.path(root, constants$additive_manifest)
  check(regular(additive_file) && identical(unname(tools::sha256sum(
      additive_file)[[1L]]), constants$additive_manifest_sha256),
    "post-V2 additive manifest matches its immutable pin")
  additive <- utils::read.csv(additive_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_rnnc_v2_additive_structure(additive)
  files <- file.path(root, manifest$path)
  check(all(vapply(files, regular, logical(1L))),
    "authorized scientific sources are regular files")
  observed <- manifest
  observed$sha256 <- unname(tools::sha256sum(files))
  observed$blob <- vapply(manifest$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  observed$mode <- ifelse(bitwAnd(as.integer(file.info(files)$mode), 73L) == 0L,
    "100644", "100755")
  app_rnnc_v2_source_bytes(manifest, observed)
  additive_files <- file.path(root, additive$path)
  check(all(vapply(additive_files, regular, logical(1L))),
    "post-V2 additive scientific sources are regular files")
  additive_observed <- additive
  additive_observed$sha256 <- unname(tools::sha256sum(additive_files))
  additive_observed$blob <- vapply(additive$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  additive_observed$mode <- ifelse(bitwAnd(as.integer(file.info(
    additive_files)$mode), 73L) == 0L, "100644", "100755")
  app_rnnc_v2_additive_bytes(additive, additive_observed)
  authorized <- rbind(manifest, additive)
  changes <- union(git(c("diff", "--no-ext-diff", "--no-renames", "--name-only",
    constants$parent_head, "--", constants$scopes)),
    git(c("diff", "--cached", "--no-ext-diff", "--no-renames", "--name-only",
      constants$parent_head, "--", constants$scopes)))
  check(setequal(changes, authorized$path) && length(changes) == nrow(authorized),
    "scientific delta is exactly the V2 and post-V2 authorized paths")
  untracked <- git(c("ls-files", "--others", "--", constants$scopes))
  check(length(untracked) == 0L, "untracked scientific implementations are absent")
  indexed <- git(c("ls-files", "--stage", "--",
    vapply(authorized$path, shQuote, character(1L))))
  check(length(indexed) == nrow(authorized) &&
    all(grepl("^(100644|100755) [a-f0-9]{40} 0\\t", indexed)),
    "all authorized sources are tracked without conflicts")
  indexed_paths <- sub("^[^\\t]+\\t", "", indexed)
  indexed_modes <- sub("^([0-9]{6}) .*$", "\\1", indexed)
  indexed_blobs <- sub("^[0-9]{6} ([a-f0-9]{40}) 0\\t.*$", "\\1", indexed)
  check(identical(unname(indexed_modes[match(authorized$path, indexed_paths)]),
    authorized$mode) && identical(unname(indexed_blobs[match(authorized$path,
      indexed_paths)]), authorized$blob), "index matches every authorization")
  attr(checks, "extension_authorized_paths") <- manifest$path
  attr(checks, "additive_authorized_paths") <- additive$path
  invisible(checks)
}
