source(here::here("R", "import_pemob.R"))

local_release <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  draft <- file.path(dir, "municipal_long.csv")
  bytes <- charToRaw('key,label\n1,"line one\nline two"\n2,plain')
  writeBin(bytes, draft)
  writeLines(c("id;name", "1;Example"), file.path(dir, "extra.csv"))
  write.csv(
    data.frame(
      file = basename(draft),
      rows = 2L,
      md5 = unname(tools::md5sum(draft))
    ),
    file.path(dir, "manifest.csv"),
    row.names = FALSE
  )
  download <- function(url, destfile) {
    prefix <- paste0(
      "https://github.com/inspercidades/data-pemob/releases/download/",
      "draft-2026-12-04/"
    )
    expect_identical(url, paste0(prefix, basename(destfile)))
    return(file.copy(file.path(dir, basename(url)), destfile))
  }
  return(list(dir = dir, bytes = bytes, download = download))
}

test_that("the pinned release import preserves bytes and records provenance", {
  release <- local_release()
  dest <- withr::local_tempdir()
  draft <- "municipal_long.csv"
  assets <- c(draft, "extra.csv")
  import_pemob(assets, dest, download = release$download)

  expect_identical(readBin(file.path(dest, draft), "raw", 100), release$bytes)
  manifest <- read.csv(file.path(dest, "manifest.csv"))
  expect_named(manifest, c("file", "release_tag", "asset", "rows", "md5"))
  expect_identical(manifest$file, assets)
  expect_identical(manifest$asset, assets)
  expect_identical(manifest$release_tag, rep("draft-2026-12-04", 2L))
  expect_identical(manifest$rows, c(2L, 1L))
  expect_identical(manifest$md5, unname(tools::md5sum(file.path(dest, assets))))
})

test_that("a checksum mismatch leaves the previous import intact", {
  release <- local_release()
  dest <- withr::local_tempdir()
  draft <- "municipal_long.csv"
  writeLines("previous copy", file.path(dest, draft))
  writeLines("corrupt copy", file.path(release$dir, draft))

  expect_error(
    import_pemob(c("extra.csv", draft), dest, download = release$download),
    "MD5.*municipal_long.csv"
  )
  expect_identical(list.files(dest), draft)
  expect_identical(readLines(file.path(dest, draft)), "previous copy")
})

test_that("a missing asset leaves the destination untouched", {
  release <- local_release()
  dest <- withr::local_tempdir()
  expect_error(
    import_pemob(
      c("municipal_long.csv", "missing.csv"),
      dest,
      download = release$download
    ),
    "missing.csv"
  )
  expect_length(list.files(dest), 0)
})

test_that("the release manifest must cover every requested draft asset", {
  release <- local_release()
  dest <- withr::local_tempdir()
  file.copy(
    file.path(release$dir, "extra.csv"),
    file.path(release$dir, "metropolitan_long.csv")
  )
  expect_error(
    import_pemob("metropolitan_long.csv", dest, download = release$download),
    "manifest.csv.*metropolitan_long.csv"
  )
  expect_length(list.files(dest), 0)
})
