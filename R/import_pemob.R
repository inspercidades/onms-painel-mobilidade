# Import PEMOB release assets -----------------------------------------------

#' Copy pinned assets from a data-pemob release
#'
#' Downloads every asset to a staging folder and checks each one against the
#' MD5 pinned in this repository before touching `dest`. If any write fails,
#' the previous files in `dest` are restored, so the folder never mixes
#' releases.
#'
#' @param assets Named character vector: asset file name -> expected MD5.
#' @param dest Destination directory.
#' @param release_tag data-pemob release tag.
#' @param download Function `(url, destfile)` returning `TRUE` on success.
#' @return The written manifest, invisibly.
import_pemob <- function(
  assets,
  dest,
  release_tag = "draft-2026-12-04",
  download = download_pemob_asset
) {
  files <- names(assets)
  if (
    length(assets) == 0L ||
      is.null(files) ||
      anyNA(files) ||
      anyDuplicated(files) ||
      any(!grepl("^[A-Za-z0-9_-]+[.]csv$", files)) ||
      "manifest.csv" %in% files
  ) {
    cli::cli_abort("Informe nomes distintos de arquivos CSV em {.arg assets}.")
  }
  if (length(release_tag) != 1L || !grepl("^[A-Za-z0-9._-]+$", release_tag)) {
    cli::cli_abort("Informe uma tag válida em {.arg release_tag}.")
  }
  unpinned <- files[is.na(assets) | !grepl("^[[:xdigit:]]{32}$", assets)]
  if (length(unpinned) > 0L) {
    cli::cli_abort("Falta um MD5 fixado para {.file {unpinned}}.")
  }

  # Download and verify everything before writing --------------------------
  base_url <- paste0(
    "https://github.com/inspercidades/data-pemob/releases/download/",
    release_tag,
    "/"
  )
  staging <- withr::local_tempdir()
  paths <- file.path(staging, files)
  for (i in seq_along(files)) {
    ok <- download(paste0(base_url, files[[i]]), paths[[i]])
    if (!isTRUE(ok) || !file.exists(paths[[i]])) {
      cli::cli_abort(
        "Falha ao baixar {.file {files[[i]]}} da release {.val {release_tag}}."
      )
    }
  }
  md5 <- unname(tools::md5sum(paths))
  mismatched <- files[md5 != tolower(unname(assets))]
  if (length(mismatched) > 0L) {
    cli::cli_abort(
      "MD5 divergente para {.file {mismatched}} na release {.val {release_tag}}."
    )
  }

  manifest <- data.frame(
    file = files,
    release_tag = release_tag,
    asset = files,
    rows = vapply(paths, count_csv_rows, integer(1), USE.NAMES = FALSE),
    md5 = md5
  )
  readr::write_csv(manifest, file.path(staging, "manifest.csv"))

  # Publish as a unit -------------------------------------------------------
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  replace_files(
    from = file.path(staging, c(files, "manifest.csv")),
    dest = dest
  )
  cli::cli_alert_success(
    "Importação da release {.val {release_tag}} concluída."
  )
  return(invisible(manifest))
}

#' Publish files into `dest` as a unit
#'
#' Copies every file to a hidden sibling in `dest`, then renames each one into
#' place in order, so the last file (the manifest) lands last and no target is
#' ever half-written. If a rename fails, the previous files come back from a
#' backup kept in `dest`. When the restore also fails, the backup stays and
#' the error names it.
replace_files <- function(from, dest, rename = file.rename) {
  targets <- file.path(dest, basename(from))
  staged <- file.path(dest, paste0(".import-", basename(from)))
  if (!all(suppressWarnings(file.copy(from, staged, overwrite = TRUE)))) {
    unlink(staged)
    cli::cli_abort("Falha ao gravar a importação em {.path {dest}}.")
  }

  backup <- file.path(
    dest,
    paste0(".import-backup-", format(Sys.time(), "%Y%m%d-%H%M%S"))
  )
  existed <- file.exists(targets)
  backups <- file.path(backup, basename(from))
  saved <- dir.create(backup) &&
    all(file.copy(targets[existed], backups[existed]))
  if (!saved) {
    unlink(c(staged, backup), recursive = TRUE)
    cli::cli_abort("Falha ao gravar a importação em {.path {dest}}.")
  }

  written <- logical(length(from))
  for (i in seq_along(from)) {
    written[[i]] <- isTRUE(rename(staged[[i]], targets[[i]]))
    if (!written[[i]]) {
      break
    }
  }
  unlink(staged)
  if (all(written)) {
    unlink(backup, recursive = TRUE)
    return(invisible(TRUE))
  }

  restore <- which(written & existed)
  restored <- vapply(
    restore,
    function(k) isTRUE(rename(backups[[k]], targets[[k]])),
    logical(1)
  )
  removed <- unlink(targets[written & !existed]) == 0L
  if (all(restored) && removed) {
    unlink(backup, recursive = TRUE)
    cli::cli_abort("Falha ao gravar a importação em {.path {dest}}.")
  }
  cli::cli_abort(c(
    "Falha ao gravar a importação em {.path {dest}}.",
    "x" = "Não foi possível restaurar a cópia anterior.",
    "i" = "O backup dos arquivos anteriores está em {.path {backup}}."
  ))
}

download_pemob_asset <- function(url, destfile) {
  status <- tryCatch(
    suppressWarnings(utils::download.file(
      url,
      destfile,
      method = "libcurl",
      mode = "wb",
      quiet = TRUE
    )),
    error = function(err) 1L
  )
  return(status == 0L)
}

count_csv_rows <- function(path) {
  header <- readLines(path, n = 1L, warn = FALSE)
  delim <- if (any(grepl(";", header, fixed = TRUE))) ";" else ","
  dat <- readr::read_delim(
    path,
    delim = delim,
    col_types = readr::cols(.default = readr::col_character()),
    progress = FALSE
  )
  return(nrow(dat))
}
