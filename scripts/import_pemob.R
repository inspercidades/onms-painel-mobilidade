# Import PEMOB release assets -----------------------------------------------
#
# Run from the project root with Rscript scripts/import_pemob.R.
# To update PEMOB, change the tag and the MD5 of every asset, rerun, and
# commit the new copy. The MD5s come from the data-pemob commit the release
# was built from.

source(here::here("R", "import_pemob.R"))

pemob_release <- "draft-2026-12-04"
pemob_assets <- c(
  municipal_long.csv = "82d0b52ec14b2758b6bfe187f5abe720",
  metropolitan_long.csv = "74f8f228d1eb909c245871ca75eea25d",
  codebook.csv = "598de3a49eacfeda89ac3e2450694fe9",
  participation.csv = "35d9528c8aa59670d7ea260281bd0fb7",
  treatment_ledger.csv = "9b21c4a787b444c46d7045f0f170faaa",
  pemob_target_treated.csv = "b7d8af8b649f354edd8e8a38b4f3d51f",
  pemob_questions.csv = "65f3ce62038b78ef0f6694ed5b7cbf90",
  pemob_harmonizada_2026.csv = "e824b8d128ee44df350a6e1cf395e67e",
  pemob_metro_harmonizada_2026.csv = "9f86b629aa9a43bdc0382b10a39fda3a",
  dict_portal_pemob.csv = "9ba077424d16dc22a2b184bbcf131d0c"
)

import_pemob(
  assets = pemob_assets,
  dest = here::here("data-raw", "pemob"),
  release_tag = pemob_release
)
