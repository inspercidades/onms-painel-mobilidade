source(here::here("R", "candidate_evidence.R"))

# One row per place, edition and question, with the columns of the PEMOB
# long file that the evidence functions read.
long_row <- function(
  code_muni,
  year,
  value_raw,
  value_num = NA_real_,
  parse_status = "parsed",
  treatment_status = "reported",
  missing_code = NA_character_,
  participated = TRUE,
  code_variable = "q"
) {
  tibble::tibble(
    code_muni = code_muni,
    year = year,
    code_variable = code_variable,
    participated = participated,
    value_raw = value_raw,
    value_num = value_num,
    parse_status = parse_status,
    missing_code = missing_code,
    treatment_status = treatment_status
  )
}

# Numeric values --------------------------------------------------------------

test_that("numeric values keep only parsed, unflagged answers as valid", {
  long <- dplyr::bind_rows(
    long_row(1, 2024, "10", 10),
    long_row(2, 2024, "1.320 Km", parse_status = "review"),
    long_row(3, 2024, "17600", 17600, treatment_status = "pending"),
    long_row(4, 2024, "NR", parse_status = "missing", missing_code = "NR"),
    long_row(5, 2024, NA, participated = FALSE, parse_status = "missing")
  )

  values <- candidate_values(long, "q", extraction = "numeric")

  expect_equal(
    values$status,
    c("valid", "unparsed", "pending", "missing", "nonparticipating")
  )
  expect_equal(values$value, c(10, NA, NA, NA, NA))
})

test_that("summary reports parse rate and zero share among answers", {
  long <- dplyr::bind_rows(
    long_row(1, 2024, "0", 0),
    long_row(2, 2024, "5", 5),
    long_row(3, 2024, "5", 5),
    long_row(4, 2024, "cinco", parse_status = "review")
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = 2024)

  expect_equal(summary$parse_rate, 3 / 4)
  expect_equal(summary$zero_share, 1 / 3)
  expect_equal(summary$n_latest, 3)
  expect_equal(summary$n_latest_positive, 2)
})

test_that("jumps count tenfold changes between consecutive editions only", {
  long <- dplyr::bind_rows(
    long_row(1, 2023, "10", 10),
    long_row(1, 2024, "100", 100),
    long_row(2, 2023, "10", 10),
    long_row(2, 2024, "12", 12),
    # City 3 skips 2025, so its 2024-2026 change is not a consecutive pair.
    long_row(3, 2024, "10", 10),
    long_row(3, 2026, "100", 100)
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = c(2023, 2024, 2025, 2026))

  expect_equal(summary$n_pairs, 2)
  expect_equal(summary$jump_share, 1 / 2)
})

test_that("outliers flag values far from the edition median on the log scale", {
  typical <- c(80, 90, 100, 110, 120, 95, 105)
  long <- dplyr::bind_rows(
    long_row(seq_along(typical), 2024, as.character(typical), typical),
    long_row(99, 2024, "100000", 100000)
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = 2024)

  expect_equal(summary$n_outliers, 1)
})

test_that("recent panel counts places valid in each of the last three editions", {
  long <- dplyr::bind_rows(
    long_row(1, c(2024, 2025, 2026), "1", 1),
    long_row(2, c(2024, 2026), "1", 1)
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = c(2024, 2025, 2026))

  expect_equal(summary$n_recent_panel, 1)
})

# Flags from categorical answers ------------------------------------------------

test_that("flags match one option in a semicolon-separated answer", {
  long <- dplyr::bind_rows(
    long_row(1, 2024, "Ondulação; Estabelecimento de limite (Zona 30)"),
    long_row(2, 2024, "Ondulação"),
    long_row(3, 2024, "NR", parse_status = "missing", missing_code = "NR")
  )

  values <- candidate_values(
    long,
    "q",
    extraction = "flag",
    pattern = "Zona 30"
  )

  expect_equal(values$value, c(1, 0, NA))
  expect_equal(values$status, c("valid", "valid", "missing"))
})

test_that("flags use the whole option, so 'Sim' does not match a 'Não' answer", {
  long <- dplyr::bind_rows(
    long_row(1, 2024, "Sim"),
    long_row(2, 2024, "Não, mas está em processo de elaboração")
  )

  values <- candidate_values(long, "q", extraction = "flag", pattern = "^Sim$")

  expect_equal(values$value, c(1, 0))
})

test_that("flip share counts flag changes between consecutive editions", {
  long <- dplyr::bind_rows(
    long_row(1, c(2024, 2025, 2026), c("Sim", "Não", "Sim")),
    long_row(2, c(2024, 2025, 2026), "Sim")
  )
  values <- candidate_values(long, "q", extraction = "flag", pattern = "^Sim$")

  summary <- summarise_candidate(values, editions = c(2024, 2025, 2026))

  expect_equal(summary$n_pairs, 4)
  expect_equal(summary$flip_share, 2 / 4)
  expect_equal(summary$yes_share_latest, 1)
  expect_true(is.na(summary$jump_share))
})

# Coverage -------------------------------------------------------------------------

test_that("coverage counts valid places by edition, including empty editions", {
  long <- long_row(c(1, 2), 2024, c("1", "2"), c(1, 2))
  values <- candidate_values(long, "q", extraction = "numeric")

  coverage <- coverage_by_edition(values, editions = c(2024, 2025))

  expect_equal(coverage$year, c(2024, 2025))
  expect_equal(coverage$n_valid, c(2, 0))
})

# Inventory ------------------------------------------------------------------------

test_that("inventory compares wording from 2021 on, ignoring years in the text", {
  long <- dplyr::bind_rows(
    long_row(1, c(2024, 2025), c("1", "2"), c(1, 2)),
    long_row(1, 2025, "Sim", code_variable = "f")
  )
  codebook <- tibble::tibble(
    level = "municipal",
    year = c(2019, 2020, 2024, 2025, 2026, 2025),
    code_variable = c("q", "q", "q", "q", "q", "f"),
    question_text = c(
      "Quantos (rótulo curto)",
      NA,
      "Quantos em 2023?",
      "Quantos  em 2024?",
      "Quantos ao todo em 2025?",
      "Existe?"
    )
  )
  candidates <- tibble::tibble(
    candidate_id = c("count", "flag"),
    source_code = c("q", "f"),
    extraction = c("numeric", "flag"),
    pattern = c(NA, "^Sim$")
  )

  inventory <- build_candidate_inventory(candidates, long, codebook)

  expect_equal(inventory$evidence$candidate_id, c("count", "flag"))
  expect_equal(
    inventory$evidence$editions,
    c("2019;2020;2024;2025;2026", "2025")
  )
  expect_equal(inventory$evidence$wording_versions, c(2, 1))
  expect_equal(nrow(inventory$coverage), 6)
})

# Boundaries -------------------------------------------------------------------------

test_that("pairs skip a survey edition in which the question was not asked", {
  long <- long_row(1, c(2019, 2021, 2022), c("10", "1", "1"), c(10, 1, 1))
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(
    values,
    editions = c(2019, 2021, 2022),
    survey_editions = 2019:2022
  )

  expect_equal(summary$n_pairs, 1)
  expect_equal(summary$jump_share, 0)
})

test_that("a jump needs a ratio strictly above 3 or below one third", {
  long <- dplyr::bind_rows(
    long_row(1, c(2023, 2024), c("10", "30"), c(10, 30)),
    long_row(2, c(2023, 2024), c("10", "31"), c(10, 31)),
    long_row(3, c(2023, 2024), c("30", "10"), c(30, 10)),
    long_row(4, c(2023, 2024), c("31", "10"), c(31, 10))
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = c(2023, 2024))

  expect_equal(summary$jump_share, 2 / 4)
})

test_that("outliers need a robust log z-score above 3.5", {
  # With the two extremes added, the logs still have median 0 and an absolute
  # deviation median of 1, so the scaled MAD is 1.4826 and z equals
  # |log value| / 1.4826.
  base <- exp(c(-1, -1, -1, 0, 0, 0, 1, 1, 1))
  just_below <- exp(3.4 * 1.4826)
  just_above <- exp(-3.6 * 1.4826)
  values_in <- c(base, just_below, just_above)
  long <- long_row(seq_along(values_in), 2024, "x", values_in)
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = 2024)

  expect_equal(summary$n_outliers, 1)
})

test_that("pending answers count in the parse-rate denominator", {
  long <- dplyr::bind_rows(
    long_row(1, 2024, "5", 5),
    long_row(2, 2024, "17600", 17600, treatment_status = "pending")
  )
  values <- candidate_values(long, "q", extraction = "numeric")

  summary <- summarise_candidate(values, editions = 2024)

  expect_equal(summary$parse_rate, 1 / 2)
  expect_equal(summary$n_pending, 1)
})
