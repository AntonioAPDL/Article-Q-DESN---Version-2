# Exact additive source guard for persistent-tail operator-aligned finalization.

app_joint_ptoa_source_constants <- function() list(
  parent_head = "ca6d0b5384ad944f88b048fece4762cb6e0846d2",
  prior_guard = "scripts/joint_recursive_predictive_mixture_protected_source_guard.R",
  prior_guard_sha256 = "c6aa26ed926e4dda3d44d47bedd4755d28d9b6bd058663b74a253fb62daa9204",
  prior_manifest = paste0("docs/reproducibility/",
    "joint_qdesn_recursive_predictive_mixture_protected_v1_sources_20261129.csv"),
  prior_manifest_sha256 = "05baad446c67d35b3518f16c3666d326381fe4ca3e0c8b1d292a10c119370100",
  extension_manifest = paste0("docs/reproducibility/",
    "joint_qdesn_persistent_tail_operator_aligned_selection_v1_sources_20261129.csv"),
  extension_manifest_sha256 = "85d50a8c19281f52c068e6dc2b4d3dc738feb6b972ef53feb1ab2f17f4d28881",
  expected_paths = 9L,
  scopes = c("application/R", "application/config", "application/scripts",
    "application/cpp", "validation"))

app_joint_ptoa_source_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_PTOA_SOURCE_GUARD:", message), call. = FALSE)
}

app_joint_ptoa_source_structure <- function(manifest) {
  constants <- app_joint_ptoa_source_constants()
  app_joint_ptoa_source_require(
    identical(names(manifest), c("path", "role", "mode", "sha256", "blob")) &&
      nrow(manifest) == constants$expected_paths && !anyNA(manifest) &&
      !anyDuplicated(manifest$path) &&
      identical(manifest$path, sort(manifest$path, method = "radix")),
    "extension manifest schema and paths are exact")
  app_joint_ptoa_source_require(
    all(manifest$role == "joint_persistent_tail_operator_aligned_selection_v1") &&
      all(manifest$mode %in% c("100644", "100755")) &&
      all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
      all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "extension authorization cannot broaden")
  invisible(TRUE)
}

app_joint_ptoa_source_bytes <- function(manifest, observed) {
  app_joint_ptoa_source_structure(manifest)
  app_joint_ptoa_source_require(identical(observed, manifest),
    "every operator-aligned source byte and mode matches")
  invisible(TRUE)
}

app_check_joint_ptoa_sources <- function(repo_root,
    manifest_sha256 = app_joint_ptoa_source_constants()$extension_manifest_sha256) {
  root <- normalizePath(repo_root, mustWork = TRUE)
  constants <- app_joint_ptoa_source_constants()
  checks <- character()
  check <- function(ok, message) {
    app_joint_ptoa_source_require(ok, message)
    checks <<- c(checks, message)
  }
  git_run <- function(args, allow_failure = FALSE) {
    out <- suppressWarnings(system2("git", c("--no-replace-objects", "-C",
      shQuote(root), args), stdout = TRUE, stderr = TRUE))
    status <- attr(out, "status"); if (is.null(status)) status <- 0L
    if (!allow_failure) check(status == 0L,
      paste("Git check", paste(args, collapse = " ")))
    list(out = unname(as.character(out)), status = as.integer(status))
  }
  git <- function(args) git_run(args)$out
  regular <- function(path) file.exists(path) && !isTRUE(file.info(path)$isdir) &&
    identical(unname(Sys.readlink(path)), "")

  check(git_run(c("merge-base", "--is-ancestor", constants$parent_head, "HEAD"),
    TRUE)$status == 0L, "lane descends from the frozen protected operator closeout")
  prior_guard <- file.path(root, constants$prior_guard)
  prior_manifest_file <- file.path(root, constants$prior_manifest)
  check(regular(prior_guard) && regular(prior_manifest_file) &&
    unname(tools::sha256sum(prior_guard)[[1L]]) == constants$prior_guard_sha256 &&
    unname(tools::sha256sum(prior_manifest_file)[[1L]]) ==
      constants$prior_manifest_sha256,
    "protected-operator guard and manifest retain exact pins")
  prior_env <- new.env(parent = baseenv()); sys.source(prior_guard, envir = prior_env)
  prior <- utils::read.csv(prior_manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  prior_env$app_joint_qmixpc_source_structure(prior)
  prior_observed <- prior
  prior_observed$sha256 <- unname(tools::sha256sum(file.path(root, prior$path)))
  prior_observed$blob <- vapply(prior$path, function(path)
    git(c("hash-object", "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  prior_observed$mode <- ifelse(bitwAnd(as.integer(file.info(file.path(root,
    prior$path))$mode), 73L) == 0L, "100644", "100755")
  prior_env$app_joint_qmixpc_source_bytes(prior, prior_observed)

  manifest_file <- file.path(root, constants$extension_manifest)
  check(regular(manifest_file) && manifest_sha256 == constants$extension_manifest_sha256 &&
    unname(tools::sha256sum(manifest_file)[[1L]]) == constants$extension_manifest_sha256,
    "operator-aligned manifest matches internal and caller pins")
  manifest <- utils::read.csv(manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_joint_ptoa_source_structure(manifest)
  files <- file.path(root, manifest$path)
  check(all(vapply(files, regular, logical(1L))), "extension sources are regular files")
  observed <- manifest
  observed$sha256 <- unname(tools::sha256sum(files))
  observed$blob <- vapply(manifest$path, function(path)
    git(c("hash-object", "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  observed$mode <- ifelse(bitwAnd(as.integer(file.info(files)$mode), 73L) == 0L,
    "100644", "100755")
  app_joint_ptoa_source_bytes(manifest, observed)
  changes <- union(git(c("diff", "--no-ext-diff", "--no-renames", "--name-only",
    constants$parent_head, "--", constants$scopes)),
    git(c("diff", "--cached", "--no-ext-diff", "--no-renames", "--name-only",
      constants$parent_head, "--", constants$scopes)))
  check(setequal(changes, manifest$path) && length(changes) == nrow(manifest),
    "scientific delta is exactly the nine-file operator-aligned extension")
  untracked <- git(c("ls-files", "--others", "--", constants$scopes))
  check(length(untracked) == 0L, "untracked scientific implementations are absent")
  indexed <- git(c("ls-files", "--stage", "--",
    vapply(manifest$path, shQuote, character(1L))))
  check(length(indexed) == nrow(manifest), "all extension sources are tracked")
  indexed_paths <- sub("^[^\t]+\t", "", indexed)
  indexed_modes <- sub("^([0-9]{6}) .*$", "\\1", indexed)
  indexed_blobs <- sub("^[0-9]{6} ([a-f0-9]{40}) 0\t.*$", "\\1", indexed)
  check(identical(unname(indexed_modes[match(manifest$path, indexed_paths)]),
    manifest$mode) && identical(
      unname(indexed_blobs[match(manifest$path, indexed_paths)]), manifest$blob),
    "index matches every operator-aligned authorization")
  attr(checks, "prior_authorized_paths") <- prior$path
  attr(checks, "extension_authorized_paths") <- manifest$path
  attr(checks, "authorized_paths") <- unique(c(prior$path, manifest$path))
  invisible(checks)
}
