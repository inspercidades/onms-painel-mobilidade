# Write the evidence tables of the phase 1 inventory ---------------------------
#
# Run from the project root after scripts/build_candidate_inventory.R:
# Rscript scripts/write_inventory_tables.R

evidence <- readr::read_csv(
  here::here("registry", "candidates_pemob_evidence.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

theme_titles <- c(
  transporte_coletivo = "Transporte coletivo",
  a_pe = "A pé",
  bicicleta = "Bicicleta",
  logistica = "Logística urbana",
  seguranca_viaria = "Segurança viária",
  transversal = "Transversal"
)

percent <- function(x) {
  ifelse(is.na(x), "", paste0(round(100 * x), "%"))
}

numeric_table <- function(rows) {
  c(
    "| Candidata | Código | Cidades 2026 | Com valor > 0 | Painel 2024–26 | Parse | Zeros | Saltos | Outliers |",
    "|---|---|---|---|---|---|---|---|---|",
    sprintf(
      "| %s | %s | %d | %d | %d | %s | %s | %s | %d |",
      rows$label,
      rows$source_code,
      rows$n_latest,
      rows$n_latest_positive,
      rows$n_recent_panel,
      percent(rows$parse_rate),
      percent(rows$zero_share),
      percent(rows$jump_share),
      rows$n_outliers
    )
  )
}

flag_table <- function(rows) {
  c(
    "| Candidata | Código | Cidades 2026 | Painel 2024–26 | Sim em 2026 | Trocas entre edições |",
    "|---|---|---|---|---|---|",
    sprintf(
      "| %s | %s | %d | %d | %s | %s |",
      rows$label,
      rows$source_code,
      rows$n_latest,
      rows$n_recent_panel,
      percent(rows$yes_share_latest),
      percent(rows$flip_share)
    )
  )
}

sections <- purrr::imap(theme_titles, \(title, theme) {
  rows <- evidence[evidence$theme == theme, ]
  numeric_rows <- rows[is.na(rows$flip_share), ]
  flag_rows <- rows[!is.na(rows$flip_share), ]
  c(
    paste("##", title),
    "",
    if (nrow(numeric_rows) > 0) c(numeric_table(numeric_rows), ""),
    if (nrow(flag_rows) > 0) c(flag_table(flag_rows), "")
  )
})

lines <- c(
  "# Fase 1. Evidência por tema",
  "",
  "Gerado por `scripts/write_inventory_tables.R` a partir de",
  "`registry/candidates_pemob_evidence.csv`. As medidas estão definidas em",
  "`docs/fase-1-inventario.md`.",
  "",
  unlist(sections, use.names = FALSE)
)
writeLines(lines, here::here("docs", "fase-1-evidencia.md"))
cli::cli_alert_success("Wrote {.file docs/fase-1-evidencia.md}.")
