# Quality evidence for candidate variables ------------------------------------
#
# Each candidate is one PEMOB question read as a number, or one option of a
# categorical question read as a 0/1 flag. The functions below turn the PEMOB
# long file into place-edition values with a status, then summarise the
# evidence a reviewer needs to judge precision.

# A change between consecutive editions above this ratio, or below its
# inverse, counts as a jump.
jump_ratio <- 3

# Robust z-score on the log scale above which a value counts as an outlier.
outlier_z <- 3.5

#' Read the PEMOB municipal long file with typed columns
read_pemob_long <- function(path) {
  readr::read_csv(
    path,
    col_types = readr::cols(
      .default = readr::col_character(),
      year = readr::col_integer(),
      participated = readr::col_logical(),
      value_num = readr::col_double()
    ),
    progress = FALSE
  )
}

#' Values of one candidate by place and edition
#'
#' @param long PEMOB long data.
#' @param code PEMOB question code.
#' @param extraction `"numeric"` reads `value_num`; `"flag"` reads whether any
#'   option of the answer matches `pattern`.
#' @param pattern Regular expression matched against each option of a
#'   semicolon-separated answer. Used only for flags.
#' @return One row per place and edition with `value` and `status`. Status is
#'   `valid`, `unparsed`, `pending` (review candidate), `missing` or
#'   `nonparticipating`. Only valid rows carry a value.
candidate_values <- function(long, code, extraction, pattern = NULL) {
  rows <- long[long$code_variable == code, , drop = FALSE]
  answered <- rows$participated & rows$parse_status != "missing"

  if (extraction == "numeric") {
    status <- dplyr::case_when(
      !rows$participated ~ "nonparticipating",
      !answered ~ "missing",
      rows$treatment_status %in% "pending" ~ "pending",
      rows$parse_status == "parsed" & !is.na(rows$value_num) ~ "valid",
      .default = "unparsed"
    )
    value <- ifelse(status == "valid", rows$value_num, NA_real_)
  } else if (extraction == "flag") {
    if (is.null(pattern)) {
      cli::cli_abort("A flag candidate needs a {.arg pattern}.")
    }
    status <- dplyr::case_when(
      !rows$participated ~ "nonparticipating",
      !answered | is.na(rows$value_raw) ~ "missing",
      .default = "valid"
    )
    has_option <- vapply(
      strsplit(rows$value_raw, ";", fixed = TRUE),
      \(options) any(grepl(pattern, trimws(options))),
      logical(1)
    )
    value <- ifelse(status == "valid", as.numeric(has_option), NA_real_)
  } else {
    cli::cli_abort("Unknown extraction {.val {extraction}}.")
  }

  tibble::tibble(
    code_muni = rows$code_muni,
    year = as.integer(rows$year),
    value = value,
    status = status,
    imputed = rows$treatment_status %in% c("interpolated", "reconstructed"),
    extraction = extraction
  )
}

#' Valid places by edition
coverage_by_edition <- function(values, editions) {
  counts <- values |>
    dplyr::filter(.data$status == "valid") |>
    dplyr::count(.data$year, name = "n_valid")
  tibble::tibble(year = as.integer(editions)) |>
    dplyr::left_join(counts, by = "year") |>
    dplyr::mutate(n_valid = dplyr::coalesce(.data$n_valid, 0L))
}

#' One-row summary of the quality evidence for a candidate
#'
#' @param values Output of [candidate_values()].
#' @param editions Editions in which the question was asked. The latest
#'   edition and the recent panel (last three) come from this vector.
#' @param survey_editions Every edition of the survey. Pairs join a value to
#'   the next survey edition, so a question absent from one edition has no
#'   pair across that gap.
summarise_candidate <- function(values, editions, survey_editions = editions) {
  editions <- sort(as.integer(editions))
  survey_editions <- sort(as.integer(survey_editions))
  valid <- values[values$status == "valid", , drop = FALSE]
  answered <- values$status %in% c("valid", "unparsed", "pending")
  is_flag <- identical(unique(values$extraction), "flag")
  latest <- max(editions)
  recent <- utils::tail(editions, 3)

  pairs <- consecutive_pairs(valid, survey_editions)
  positive_pairs <- pairs[pairs$from > 0 & pairs$to > 0, , drop = FALSE]
  ratio <- positive_pairs$to / positive_pairs$from

  recent_panel <- valid |>
    dplyr::filter(.data$year %in% recent) |>
    dplyr::count(.data$code_muni) |>
    dplyr::filter(.data$n == length(recent))

  tibble::tibble(
    n_places_ever = dplyr::n_distinct(valid$code_muni),
    n_latest = sum(valid$year == latest),
    n_latest_positive = sum(valid$year == latest & valid$value > 0),
    n_recent_panel = nrow(recent_panel),
    n_answers = sum(answered),
    parse_rate = safe_share(sum(values$status == "valid"), sum(answered)),
    n_pending = sum(values$status == "pending"),
    n_imputed = sum(values$imputed),
    zero_share = if (is_flag) {
      NA_real_
    } else {
      safe_share(sum(valid$value == 0), nrow(valid))
    },
    n_pairs = nrow(pairs),
    jump_share = if (is_flag) {
      NA_real_
    } else {
      safe_share(
        sum(ratio > jump_ratio | ratio < 1 / jump_ratio),
        nrow(positive_pairs)
      )
    },
    n_outliers = if (is_flag) NA_integer_ else count_outliers(valid),
    flip_share = if (is_flag) {
      safe_share(sum(pairs$from != pairs$to), nrow(pairs))
    } else {
      NA_real_
    },
    yes_share_latest = if (is_flag) {
      safe_share(
        sum(valid$value[valid$year == latest]),
        sum(valid$year == latest)
      )
    } else {
      NA_real_
    }
  )
}

consecutive_pairs <- function(valid, editions) {
  following <- tibble::tibble(
    year = utils::head(editions, -1),
    next_year = utils::tail(editions, -1)
  )
  valid |>
    dplyr::select("code_muni", "year", from = "value") |>
    dplyr::inner_join(following, by = "year") |>
    dplyr::inner_join(
      valid |> dplyr::select("code_muni", next_year = "year", to = "value"),
      by = c("code_muni", "next_year")
    )
}

count_outliers <- function(valid) {
  positive <- valid[valid$value > 0, , drop = FALSE]
  flagged <- positive |>
    dplyr::group_by(.data$year) |>
    dplyr::filter(dplyr::n() >= 5) |>
    dplyr::mutate(
      log_value = log(.data$value),
      scale = stats::mad(.data$log_value),
      z = abs(.data$log_value - stats::median(.data$log_value)) / .data$scale
    ) |>
    dplyr::ungroup() |>
    dplyr::filter(.data$scale > 0, .data$z > outlier_z)
  nrow(flagged)
}

safe_share <- function(numerator, denominator) {
  if (denominator == 0) {
    return(NA_real_)
  }
  numerator / denominator
}

#' Evidence and coverage for every candidate
#'
#' @param candidates Candidate table with `candidate_id`, `source_code`,
#'   `extraction` and `pattern`.
#' @param long PEMOB long data.
#' @param codebook PEMOB codebook. Editions and wording versions come from the
#'   municipal rows for each code. Wording versions count distinct question
#'   texts from 2021 on, ignoring years in the text.
#' @return A list with `evidence` (one row per candidate) and `coverage` (one
#'   row per candidate and edition).
build_candidate_inventory <- function(candidates, long, codebook) {
  codebook <- codebook[codebook$level == "municipal", , drop = FALSE]
  survey_editions <- sort(unique(as.integer(codebook$year)))
  results <- purrr::pmap(
    candidates[c("candidate_id", "source_code", "extraction", "pattern")],
    \(candidate_id, source_code, extraction, pattern) {
      asked <- codebook[codebook$code_variable == source_code, , drop = FALSE]
      if (nrow(asked) == 0) {
        cli::cli_abort("Code {.val {source_code}} is not in the codebook.")
      }
      editions <- sort(unique(as.integer(asked$year)))
      # 2019 stores short labels and 2020 has no text, so only editions from
      # 2021 on, which store the full question, can show a wording change.
      wording <- asked$question_text[as.integer(asked$year) >= 2021] |>
        stats::na.omit() |>
        stringr::str_replace_all("\\b(19|20)[0-9]{2}\\b", "AAAA") |>
        stringr::str_squish() |>
        unique()
      values <- candidate_values(
        long,
        source_code,
        extraction,
        if (is.na(pattern)) NULL else pattern
      )
      evidence <- summarise_candidate(values, editions, survey_editions) |>
        dplyr::mutate(
          candidate_id = candidate_id,
          editions = paste(editions, collapse = ";"),
          wording_versions = length(wording),
          .before = 1
        )
      coverage <- coverage_by_edition(values, editions) |>
        dplyr::mutate(candidate_id = candidate_id, .before = 1)
      list(evidence = evidence, coverage = coverage)
    }
  )
  list(
    evidence = purrr::list_rbind(purrr::map(results, "evidence")),
    coverage = purrr::list_rbind(purrr::map(results, "coverage"))
  )
}
