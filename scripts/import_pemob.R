# Copy the pinned PEMOB inputs from data-pemob ------------------------------
#
# Run from the project root: Rscript scripts/import_pemob.R
# Set PEMOB_DIR when data-pemob is not cloned next to this repository.
# To update PEMOB, change `pemob_commit`, rerun, and commit the new copy.

source(here::here("R", "import_pemob.R"))

pemob_commit <- "95d630ceb44d943314d2b8dacc0c03ff48ecdbf4"

pemob_dir <- Sys.getenv(
  "PEMOB_DIR",
  unset = file.path(dirname(here::here()), "data-pemob")
)

pemob_paths <- c(
  "data/dataverse_draft/municipal_long.csv",
  "data/dataverse_draft/codebook.csv",
  "data/dataverse_draft/participation.csv",
  "data/dataverse_draft/treatment_ledger.csv",
  "data/treated/pemob_target_treated.csv",
  "data/registry/pemob_questions.csv",
  "review/dashboard/indicator_review.csv",
  "review/dashboard/indicator_diagnostics.csv"
)

import_pemob(
  source_dir = pemob_dir,
  commit = pemob_commit,
  paths = pemob_paths,
  dest = here::here("data-raw", "pemob")
)
