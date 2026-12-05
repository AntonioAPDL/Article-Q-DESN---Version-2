# Exact correction-surface guard for the RNNC spectral-radius support fix.

app_rnnc_rho_fix_source_constants <- function() {
  list(
    parent_head = "78729137231585fdfb3184e27e4ca76380b533f6",
    manifest = paste0("docs/reproducibility/",
      "joint_rnnc_all_scenario_rho_support_fix_v1_sources_20261205.csv"),
    manifest_sha256 =
      "adc250832d1957e782d5c55500f76b911dafbca621a667227d84571e8f1018e4",
    expected_paths = 4L,
    scopes = "application")
}

app_rnnc_rho_fix_source_require <- function(ok, message) {
  if (!isTRUE(ok)) stop(paste("RNNC_RHO_SUPPORT_SOURCE_GUARD:", message),
    call. = FALSE)
}

app_rnnc_rho_fix_source_structure <- function(manifest) {
  constants <- app_rnnc_rho_fix_source_constants()
  require <- app_rnnc_rho_fix_source_require
  require(identical(names(manifest), c("path", "role", "mode", "sha256", "blob")),
    "manifest schema is exact")
  require(nrow(manifest) == constants$expected_paths && !anyNA(manifest) &&
    !anyDuplicated(manifest$path) &&
    identical(manifest$path, sort(manifest$path, method = "radix")),
    "manifest contains four sorted unique application paths")
  require(all(manifest$role == "joint_rnnc_all_scenario_rho_support_fix_v1"),
    "roles cannot broaden authorization")
  require(all(manifest$mode %in% c("100644", "100755")) &&
    all(grepl("^[a-f0-9]{64}$", manifest$sha256)) &&
    all(grepl("^[a-f0-9]{40}$", manifest$blob)),
    "source modes and hashes are complete")
  invisible(TRUE)
}

app_check_rnnc_rho_fix_sources <- function(repo_root,
    manifest_sha256 = app_rnnc_rho_fix_source_constants()$manifest_sha256) {
  root <- normalizePath(repo_root, mustWork = TRUE)
  constants <- app_rnnc_rho_fix_source_constants()
  require <- app_rnnc_rho_fix_source_require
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
    "correction descends from the failed fixed-seed controller commit")
  manifest_file <- file.path(root, constants$manifest)
  check(regular(manifest_file) && identical(manifest_sha256,
    constants$manifest_sha256) && identical(
      unname(tools::sha256sum(manifest_file)[[1L]]), constants$manifest_sha256),
    "correction manifest matches internal and caller pins")
  manifest <- utils::read.csv(manifest_file, colClasses = "character",
    check.names = FALSE, stringsAsFactors = FALSE)
  app_rnnc_rho_fix_source_structure(manifest)
  files <- file.path(root, manifest$path)
  check(all(vapply(files, regular, logical(1L))),
    "authorized correction sources remain regular files")
  observed <- manifest
  observed$sha256 <- unname(tools::sha256sum(files))
  observed$blob <- vapply(manifest$path, function(path) git(c("hash-object",
    "--no-filters", "--", shQuote(path)))[[1L]], character(1L))
  observed$mode <- ifelse(bitwAnd(as.integer(file.info(files)$mode), 73L) == 0L,
    "100644", "100755")
  check(identical(observed, manifest),
    "every authorized correction source byte and mode matches")

  changes <- union(git(c("diff", "--no-ext-diff", "--no-renames", "--name-only",
    constants$parent_head, "--", constants$scopes)),
    git(c("diff", "--cached", "--no-ext-diff", "--no-renames", "--name-only",
      constants$parent_head, "--", constants$scopes)))
  check(setequal(changes, manifest$path) && length(changes) == nrow(manifest),
    "application delta is exactly the four authorized correction paths")
  untracked <- git(c("ls-files", "--others", "--exclude-standard", "--",
    constants$scopes))
  check(length(untracked) == 0L, "untracked application implementations are absent")
  indexed <- git(c("ls-files", "--stage", "--",
    vapply(manifest$path, shQuote, character(1L))))
  check(length(indexed) == nrow(manifest) &&
    all(grepl("^(100644|100755) [a-f0-9]{40} 0\\t", indexed)),
    "authorized correction sources are tracked without conflicts")
  indexed_paths <- sub("^[^\\t]+\\t", "", indexed)
  indexed_modes <- sub("^([0-9]{6}) .*$", "\\1", indexed)
  indexed_blobs <- sub("^[0-9]{6} ([a-f0-9]{40}) 0\\t.*$", "\\1", indexed)
  check(identical(unname(indexed_modes[match(manifest$path, indexed_paths)]),
      manifest$mode) &&
    identical(unname(indexed_blobs[match(manifest$path, indexed_paths)]),
      manifest$blob), "index matches the correction authorization")
  attr(checks, "authorized_paths") <- manifest$path
  invisible(checks)
}
