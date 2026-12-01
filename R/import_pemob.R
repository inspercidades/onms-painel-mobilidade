# Import PEMOB files from data-pemob --------------------------------------

#' Copy files from a data-pemob checkout as they were at one commit
#'
#' Reads each file with `git show <commit>:<path>`, so the copy ignores later
#' commits and uncommitted edits in the source checkout, and keeps the bytes
#' unchanged. Writes the files and a `manifest.csv` with the source path,
#' commit, row count and md5 of each copy. Nothing is written when a file or
#' the commit is missing.
#'
#' @param source_dir Path to a local clone of data-pemob.
#' @param commit Commit SHA or ref to copy from. The manifest records the
#'   full SHA.
#' @param paths Character vector of CSV paths relative to the source root.
#' @param dest Destination directory.
#' @return The manifest, invisibly.
import_pemob <- function(source_dir, commit, paths, dest) {
  commit <- resolve_commit(source_dir, commit)
  for (path in paths) {
    check_exists_at_commit(source_dir, commit, path)
  }

  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  files <- basename(paths)
  targets <- file.path(dest, files)
  for (i in seq_along(paths)) {
    system2(
      "git",
      c("-C", shQuote(source_dir), "show", paste0(commit, ":", paths[[i]])),
      stdout = targets[[i]]
    )
  }

  manifest <- data.frame(
    file = files,
    source_path = paths,
    source_commit = commit,
    rows = vapply(targets, count_csv_rows, integer(1), USE.NAMES = FALSE),
    md5 = unname(tools::md5sum(targets))
  )
  utils::write.csv(manifest, file.path(dest, "manifest.csv"), row.names = FALSE)
  cli::cli_alert_success(
    "Copied {length(paths)} file{?s} from {.val {substr(commit, 1, 7)}}."
  )
  invisible(manifest)
}

resolve_commit <- function(source_dir, commit) {
  out <- run_git(
    source_dir,
    c("rev-parse", "--verify", "--quiet", paste0(commit, "^{commit}"))
  )
  if (!is.null(attr(out, "status")) || length(out) == 0) {
    cli::cli_abort("Commit {.val {commit}} not found in {.path {source_dir}}.")
  }
  out
}

check_exists_at_commit <- function(source_dir, commit, path) {
  out <- run_git(source_dir, c("cat-file", "-e", paste0(commit, ":", path)))
  if (!is.null(attr(out, "status"))) {
    cli::cli_abort(
      "{.file {path}} does not exist at commit {.val {substr(commit, 1, 7)}}."
    )
  }
  invisible(TRUE)
}

count_csv_rows <- function(path) {
  data <- readr::read_csv(
    path,
    col_types = readr::cols(.default = readr::col_character()),
    progress = FALSE
  )
  nrow(data)
}

run_git <- function(dir, args) {
  suppressWarnings(
    system2("git", c("-C", shQuote(dir), args), stdout = TRUE, stderr = FALSE)
  )
}
