source(here::here("R", "import_pemob.R"))

local_release <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  draft <- file.path(dir, "municipal_long.csv")
  bytes <- charToRaw('key,label\n1,"line one\nline two"\n2,plain')
  writeBin(bytes, draft)
  writeLines(c("id;name", "1;Example"), file.path(dir, "extra.csv"))
  download <- function(url, destfile) {
    prefix <- paste0(
      "https://github.com/inspercidades/data-pemob/releases/download/",
      "draft-2026-12-04/"
    )
    expect_identical(url, paste0(prefix, basename(destfile)))
    return(file.copy(file.path(dir, basename(url)), destfile))
  }
  pinned <- tools::md5sum(file.path(dir, c("municipal_long.csv", "extra.csv")))
  names(pinned) <- basename(names(pinned))
  return(list(dir = dir, bytes = bytes, download = download, pinned = pinned))
}

snapshot_dir <- function(dir) {
  files <- sort(list.files(dir))
  bytes <- lapply(file.path(dir, files), function(path) {
    readBin(path, "raw", file.size(path))
  })
  return(stats::setNames(bytes, files))
}

test_that("the pinned release import preserves bytes and records provenance", {
  release <- local_release()
  dest <- withr::local_tempdir()
  import_pemob(release$pinned, dest, download = release$download)

  draft <- "municipal_long.csv"
  expect_identical(readBin(file.path(dest, draft), "raw", 100), release$bytes)
  manifest <- read.csv(file.path(dest, "manifest.csv"))
  assets <- names(release$pinned)
  expect_named(manifest, c("file", "release_tag", "asset", "rows", "md5"))
  expect_identical(manifest$file, assets)
  expect_identical(manifest$asset, assets)
  expect_identical(manifest$release_tag, rep("draft-2026-12-04", 2L))
  expect_identical(manifest$rows, c(2L, 1L))
  expect_identical(manifest$md5, unname(tools::md5sum(file.path(dest, assets))))
})

test_that("a checksum mismatch on any asset leaves the previous import intact", {
  release <- local_release()
  dest <- withr::local_tempdir()
  writeLines("previous copy", file.path(dest, "municipal_long.csv"))
  writeLines("swapped copy", file.path(release$dir, "extra.csv"))
  before <- snapshot_dir(dest)

  expect_error(
    import_pemob(release$pinned, dest, download = release$download),
    "MD5.*extra.csv"
  )
  expect_identical(snapshot_dir(dest), before)
})

test_that("every asset needs a pinned MD5", {
  release <- local_release()
  dest <- withr::local_tempdir()
  assets <- c(release$pinned[1], extra.csv = NA_character_)

  expect_error(
    import_pemob(assets, dest, download = release$download),
    "MD5.*extra.csv"
  )
  expect_length(list.files(dest), 0)
})

test_that("a missing asset leaves the destination untouched", {
  release <- local_release()
  dest <- withr::local_tempdir()
  assets <- c(release$pinned, missing.csv = strrep("0", 32))

  expect_error(
    import_pemob(assets, dest, download = release$download),
    "missing.csv"
  )
  expect_length(list.files(dest), 0)
})

test_that("a failed write restores every destination file", {
  skip_on_os("windows")
  release <- local_release()
  dest <- withr::local_tempdir()
  writeLines("old draft", file.path(dest, "municipal_long.csv"))
  writeLines("old extra", file.path(dest, "extra.csv"))
  writeLines("old manifest", file.path(dest, "manifest.csv"))
  Sys.chmod(file.path(dest, "extra.csv"), "0444")
  withr::defer(Sys.chmod(file.path(dest, "extra.csv"), "0644"))
  before <- snapshot_dir(dest)

  expect_error(
    import_pemob(release$pinned, dest, download = release$download),
    "gravar"
  )
  expect_identical(snapshot_dir(dest), before)
})
