# Import PEMOB release assets -----------------------------------------------
#
# Run from the project root with Rscript scripts/import_pemob.R.

source(here::here("R", "import_pemob.R"))

pemob_release <- "draft-2026-12-04"
pemob_dir <- here::here("data-raw", "pemob")

import_pemob(
  assets = c(
    pemob_draft_assets,
    "pemob_target_treated.csv",
    "pemob_questions.csv",
    "pemob_harmonizada_2026.csv",
    "pemob_metro_harmonizada_2026.csv",
    "dict_portal_pemob.csv"
  ),
  dest = pemob_dir,
  release_tag = pemob_release
)

# These outputs now come from review/dashboard/build_indicator_review.R.
unlink(file.path(
  pemob_dir,
  c("indicator_review.csv", "indicator_diagnostics.csv")
))
