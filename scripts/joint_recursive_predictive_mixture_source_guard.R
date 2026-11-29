# Compose the frozen persistent-tail V8 scientific surface with the
# recursive predictive-mixture extension.

app_joint_qmix_source_constants <- function() {
  list(
    parent_head = "cf20d51731f0013372b5ac17b7d59322cee24511",
    prior_guard = "scripts/joint_persistent_tail_v8_source_guard.R",
    prior_guard_sha256 =
      "caee31f63b211edaab28617c5a6b74268a896f2f80572d451a606ca446f6a5e2",
    prior_manifest = paste0("docs/reproducibility/",
      "joint_qdesn_persistent_tail_v8_sources_20261126.csv"),
    prior_manifest_sha256 =
      "4d007991d7fd8aaa3b0a21f2a51325ad34fc66aeebf25b6c3c7dc69550d5e48b",
    extension_manifest = paste0("docs/reproducibility/",
      "joint_qdesn_recursive_predictive_mixture_v1_sources_20261128.csv"),
    extension_manifest_sha256 =
      "1f2374f00f0115991c77f482bee6c8dcb97076a3527f2653dd2ee9e60cfb3b3e",
    expected_paths = 8L,
    scopes = c("application/R", "application/config", "application/scripts",
      "application/cpp", "validation")
  )
}

app_joint_qmix_source_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("JOINT_QMIX_SOURCE_GUARD:", message), call. = FALSE)
}

app_joint_qmix_source_structure <- function(manifest) {
  constants <- app_joint_qmix_source_constants()
  require <- app_joint_qmix_source_require
  require(identical(names(manifest), c("path", "role", "mode", "sha256", "blob")),
    "extension manifest schema is exact")
  require(nrow(manifest) == constants$expected_paths && !anyNA(manifest) &&
    !anyDuplicated(manifest$path) && identical(manifest$path,
      sort(manifest$path, method = "radix")),
    "extension manifest contains exactly eight sorted unique scientific paths")
  require(all(manifest$role == "joint_recursive_predictive_mixture_v1"),
    "extension roles cannot broaden authorization")
  require(all(manifest$mode %in% c("100644", "100755")) &&
    all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
    all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "extension source modes and hashes are complete")
  invisible(TRUE)
}

app_joint_qmix_source_bytes <- function(manifest, observed) {
  app_joint_qmix_source_structure(manifest)
  app_joint_qmix_source_require(identical(names(observed), names(manifest)) &&
    identical(observed, manifest), "every extension source byte and mode matches")
  invisible(TRUE)
}

app_check_joint_qmix_sources <- function(repo_root,
    manifest_sha256 = app_joint_qmix_source_constants()$extension_manifest_sha256) {
  root <- normalizePath(repo_root, mustWork = TRUE)
  constants <- app_joint_qmix_source_constants()
  require <- app_joint_qmix_source_require
  checks <- character()
  check <- function(ok, message) {
    require(ok, message)
    checks <<- c(checks, message)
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

  check(git_run(c("merge-base", "--is-ancestor", constants$parent_head, "HEAD"),
    TRUE)$status == 0L, "extension descends from the frozen V12 head")
  prior_guard <- file.path(root, constants$prior_guard)
  prior_manifest_file <- file.path(root, constants$prior_manifest)
  check(regular(prior_guard) && regular(prior_manifest_file) &&
    identical(unname(tools::sha256sum(prior_guard)[[1L]]),
      constants$prior_guard_sha256) &&
    identical(unname(tools::sha256sum(prior_manifest_file)[[1L]]),
      constants$prior_manifest_sha256),
    "frozen V8 guard and manifest retain exact pins")
  prior_env <- new.env(parent = baseenv())
  sys.source(prior_guard, envir = prior_env)
  prior <- utils::read.csv(prior_manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  prior_env$app_joint_pht8_source_structure(prior)
  prior_files <- file.path(root, prior$path)
  prior_observed <- prior
  prior_observed$sha256 <- unname(tools::sha256sum(prior_files))
  prior_observed$blob <- vapply(prior$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  prior_observed$mode <- ifelse(bitwAnd(as.integer(file.info(prior_files)$mode), 73L) == 0L,
    "100644", "100755")
  prior_env$app_joint_pht8_source_bytes(prior, prior_observed)

  manifest_file <- file.path(root, constants$extension_manifest)
  check(regular(manifest_file) && identical(manifest_sha256,
    constants$extension_manifest_sha256) && identical(
      unname(tools::sha256sum(manifest_file)[[1L]]),
      constants$extension_manifest_sha256),
    "extension manifest matches immutable internal and caller pins")
  manifest <- utils::read.csv(manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_joint_qmix_source_structure(manifest)
  files <- file.path(root, manifest$path)
  check(all(vapply(files, regular, logical(1L))),
    "extension sources remain regular files")
  observed <- manifest
  observed$sha256 <- unname(tools::sha256sum(files))
  observed$blob <- vapply(manifest$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  observed$mode <- ifelse(bitwAnd(as.integer(file.info(files)$mode), 73L) == 0L,
    "100644", "100755")
  app_joint_qmix_source_bytes(manifest, observed)

  changes <- union(git(c("diff", "--no-ext-diff", "--no-renames", "--name-only",
    constants$parent_head, "--", constants$scopes)),
    git(c("diff", "--cached", "--no-ext-diff", "--no-renames", "--name-only",
      constants$parent_head, "--", constants$scopes)))
  check(setequal(changes, manifest$path) && length(changes) == nrow(manifest),
    "scientific delta from frozen V12 is exactly eight scoped paths")
  untracked <- git(c("ls-files", "--others", "--", constants$scopes))
  untracked <- untracked[!grepl("(^|/)__pycache__/[^/]+[.]pyc$", untracked)]
  check(length(untracked) == 0L, "untracked scientific implementations are absent")
  indexed <- git(c("ls-files", "--stage", "--",
    vapply(manifest$path, shQuote, character(1L))))
  check(length(indexed) == nrow(manifest) &&
    all(grepl("^(100644|100755) [a-f0-9]{40} 0\\t", indexed)),
    "all extension sources are tracked without conflicts")
  indexed_paths <- sub("^[^\\t]+\\t", "", indexed)
  indexed_modes <- sub("^([0-9]{6}) .*$", "\\1", indexed)
  indexed_blobs <- sub("^[0-9]{6} ([a-f0-9]{40}) 0\\t.*$", "\\1", indexed)
  check(identical(unname(indexed_modes[match(manifest$path, indexed_paths)]),
    manifest$mode) && identical(
      unname(indexed_blobs[match(manifest$path, indexed_paths)]), manifest$blob),
    "index matches every extension authorization")
  attr(checks, "prior_authorized_paths") <- prior$path
  attr(checks, "extension_authorized_paths") <- manifest$path
  attr(checks, "authorized_paths") <- unique(c(prior$path, manifest$path))
  invisible(checks)
}
