source(here::here("R", "import_pemob.R"))

# Builds a small git repository with one file committed twice, so tests can
# tell the committed content apart from later commits and the working tree.
local_source_repo <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  git <- function(...) {
    system2("git", c("-C", dir, ...), stdout = TRUE, stderr = TRUE)
  }
  git("init", "-q")
  git("config", "user.email", "test@example.com")
  git("config", "user.name", "test")
  dir.create(file.path(dir, "data"))
  writeLines(c("a,b", "1,2"), file.path(dir, "data", "x.csv"))
  git("add", ".")
  git("commit", "-q", "-m", "first")
  first <- git("rev-parse", "HEAD")
  writeLines(c("a,b", "9,9", "8,8"), file.path(dir, "data", "x.csv"))
  git("commit", "-q", "-am", "second")
  writeLines("uncommitted", file.path(dir, "data", "x.csv"))
  list(dir = dir, first = first)
}

test_that("import_pemob() copies files as they were at the pinned commit", {
  src <- local_source_repo()
  dest <- withr::local_tempdir()

  import_pemob(src$dir, src$first, c("data/x.csv"), dest)

  expect_equal(readLines(file.path(dest, "x.csv")), c("a,b", "1,2"))
})

test_that("import_pemob() writes a manifest with commit, rows and md5", {
  src <- local_source_repo()
  dest <- withr::local_tempdir()

  import_pemob(src$dir, src$first, c("data/x.csv"), dest)
  manifest <- read.csv(file.path(dest, "manifest.csv"))

  expect_equal(manifest$file, "x.csv")
  expect_equal(manifest$source_path, "data/x.csv")
  expect_equal(manifest$source_commit, src$first)
  expect_equal(manifest$rows, 1)
  expect_equal(
    manifest$md5,
    unname(tools::md5sum(file.path(dest, "x.csv")))
  )
})

test_that("import_pemob() keeps bytes and counts rows with multiline fields", {
  src <- local_source_repo()
  dest <- withr::local_tempdir()
  text <- "q,label\n1,\"line one\nline two\"\n2,plain"
  writeBin(charToRaw(text), file.path(src$dir, "data", "y.csv"))
  system2("git", c("-C", src$dir, "add", "data/y.csv"), stdout = FALSE)
  system2("git", c("-C", src$dir, "commit", "-q", "-m", "y"), stdout = FALSE)

  import_pemob(src$dir, "HEAD", c("data/y.csv"), dest)
  manifest <- read.csv(file.path(dest, "manifest.csv"))

  expect_equal(readBin(file.path(dest, "y.csv"), "raw", 100), charToRaw(text))
  expect_equal(manifest$rows, 2)
})

test_that("import_pemob() stops when a file is absent at the commit", {
  src <- local_source_repo()
  dest <- withr::local_tempdir()

  expect_error(
    import_pemob(src$dir, src$first, c("data/missing.csv"), dest),
    "data/missing.csv"
  )
  expect_false(file.exists(file.path(dest, "manifest.csv")))
})

test_that("import_pemob() stops when the commit does not exist", {
  src <- local_source_repo()
  dest <- withr::local_tempdir()

  expect_error(
    import_pemob(src$dir, "0000000", c("data/x.csv"), dest),
    "0000000"
  )
})
