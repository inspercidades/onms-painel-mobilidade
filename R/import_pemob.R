# Import PEMOB release assets -----------------------------------------------

pemob_draft_assets <- c(
  "municipal_long.csv",
  "metropolitan_long.csv",
  "codebook.csv",
  "participation.csv",
  "treatment_ledger.csv"
)

import_pemob <- function(
  assets,
  dest,
  release_tag = "draft-2026-12-04",
  download = download_pemob_asset
) {
  if (
    length(assets) == 0L ||
      anyNA(assets) ||
      anyDuplicated(assets) ||
      any(!grepl("^[A-Za-z0-9_-]+[.]csv$", assets)) ||
      "manifest.csv" %in% assets
  ) {
    cli::cli_abort("Informe nomes distintos de arquivos CSV em {.arg assets}.")
  }
  if (length(release_tag) != 1L || !grepl("^[A-Za-z0-9._-]+$", release_tag)) {
    cli::cli_abort("Informe uma tag válida em {.arg release_tag}.")
  }

  base_url <- paste0(
    "https://github.com/inspercidades/data-pemob/releases/download/",
    release_tag,
    "/"
  )
  staging <- withr::local_tempdir()
  fetch <- function(asset) {
    path <- file.path(staging, asset)
    ok <- download(paste0(base_url, asset), path)
    if (!isTRUE(ok) || !file.exists(path)) {
      cli::cli_abort(
        "Falha ao baixar {.file {asset}} da release {.val {release_tag}}."
      )
    }
    return(path)
  }

  release_manifest <- readr::read_csv(
    fetch("manifest.csv"),
    col_types = readr::cols(.default = readr::col_character())
  )
  if (
    !all(c("file", "md5") %in% names(release_manifest)) ||
      anyNA(release_manifest$file) ||
      anyDuplicated(release_manifest$file)
  ) {
    cli::cli_abort("O arquivo {.file manifest.csv} da release é inválido.")
  }

  draft <- intersect(assets, pemob_draft_assets)
  expected <- release_manifest$md5[match(draft, release_manifest$file)]
  missing <- draft[!grepl("^[[:xdigit:]]{32}$", expected)]
  if (length(missing) > 0L) {
    cli::cli_abort(
      "Falta um MD5 válido em {.file manifest.csv} para {.file {missing}}."
    )
  }

  paths <- vapply(assets, fetch, character(1), USE.NAMES = FALSE)
  md5 <- unname(tools::md5sum(paths))
  mismatched <- draft[md5[match(draft, assets)] != tolower(expected)]
  if (length(mismatched) > 0L) {
    cli::cli_abort(
      "MD5 divergente para {.file {mismatched}} na release {.val {release_tag}}."
    )
  }

  manifest <- data.frame(
    file = assets,
    release_tag = release_tag,
    asset = assets,
    rows = vapply(paths, count_csv_rows, integer(1), USE.NAMES = FALSE),
    md5 = md5
  )
  manifest_path <- file.path(staging, "manifest.csv")
  readr::write_csv(manifest, manifest_path)

  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  copied <- file.copy(paths, dest, overwrite = TRUE)
  if (!all(copied) || !file.copy(manifest_path, dest, overwrite = TRUE)) {
    cli::cli_abort("Falha ao gravar a importação em {.path {dest}}.")
  }
  cli::cli_alert_success(
    "Importação da release {.val {release_tag}} concluída."
  )
  return(invisible(manifest))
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
