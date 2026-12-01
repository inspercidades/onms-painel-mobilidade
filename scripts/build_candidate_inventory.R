# Build the quality evidence for PEMOB candidate variables -------------------
#
# Run from the project root: Rscript scripts/build_candidate_inventory.R
# Reads registry/candidates_pemob.csv and the pinned PEMOB files, and writes
# the evidence and the coverage by edition next to the candidate list.

source(here::here("R", "candidate_evidence.R"))

candidates <- readr::read_csv(
  here::here("registry", "candidates_pemob.csv"),
  col_types = readr::cols(.default = readr::col_character()),
  progress = FALSE
)
long <- read_pemob_long(here::here("data-raw", "pemob", "municipal_long.csv"))
codebook <- readr::read_csv(
  here::here("data-raw", "pemob", "codebook.csv"),
  col_types = readr::cols(.default = readr::col_character()),
  progress = FALSE
)

inventory <- build_candidate_inventory(candidates, long, codebook)

evidence <- candidates |>
  dplyr::select("candidate_id", "theme", "label", "source_code", "unit") |>
  dplyr::left_join(inventory$evidence, by = "candidate_id")

readr::write_csv(
  evidence,
  here::here("registry", "candidates_pemob_evidence.csv"),
  na = ""
)
readr::write_csv(
  inventory$coverage,
  here::here("registry", "candidates_pemob_coverage.csv"),
  na = ""
)
cli::cli_alert_success("Wrote evidence for {nrow(evidence)} candidates.")
