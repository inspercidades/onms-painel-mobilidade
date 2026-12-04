library(testthat)

source(here::here("R", "pemob_portal_export.R"))

portal_dir <- here::here("data", "portal", "v1")

read_site_ts_file <- function(path) {
  ts <- readr::read_file(path)
  body <- sub("^.*?= \n", "", ts)
  return(list(
    text = ts,
    data = jsonlite::fromJSON(body, simplifyVector = FALSE)
  ))
}

item_keys <- function(city) {
  keys <- vapply(
    city$data,
    \(item) {
      paste(item$label, item$label_pergunta, item$is_dashboard, sep = "|")
    },
    ""
  )
  return(keys)
}

item_signature <- function(cities) {
  items <- unlist(lapply(cities, \(city) city$data), recursive = FALSE)
  fields <- vapply(items, \(item) paste(names(item), collapse = ","), "")
  return(unique(fields))
}

find_site_value <- function(site, code_muni, label_pergunta) {
  city <- Filter(\(x) x[["CÓDIGO"]] == code_muni, site$data)[[1]]
  item <- Filter(\(x) x$label_pergunta == label_pergunta, city$data)[[1]]
  return(item$value)
}

panel <- read_pemob_portal_panel()
table_dict <- read_pemob_table_dictionary()
dashboard_dict <- read_pemob_dashboard_dictionary()
dashboard_rows <- build_pemob_dashboard_export(
  panel,
  dashboard_dict,
  read_pemob_population()
)
json_new <- lapply(c(`2025` = 2025L, `2026` = 2026L), function(y) {
  outdir <- withr::local_tempdir()
  export_pemob(dashboard_rows, y, outdir = outdir)
  return(jsonlite::fromJSON(
    file.path(outdir, glue::glue("pemob_{y}.json")),
    simplifyVector = FALSE
  ))
})
table_rows <- build_pemob_table_export(panel, table_dict)
site_new <- lapply(c(`2025` = 2025L, `2026` = 2026L), function(y) {
  outdir <- withr::local_tempdir()
  return(read_site_ts_file(write_pemob_site_ts(table_rows, y, outdir)))
})


# Respondent counts -----------------------------------------------------

test_that("exports cover every municipal respondent in the brief", {
  expected <- c(`2025` = 82L, `2026` = 96L)

  for (y in names(expected)) {
    expect_length(json_new[[y]], expected[[y]])
    expect_length(site_new[[y]]$data, expected[[y]])
  }
})


# Schema -------------------------------------------------------------------

test_that("dashboard JSON keeps the 2024 schema", {
  city_keys_2024 <- c("CÓDIGO", "Município", "UF", "data")
  items_2024 <- "label,value,label_pergunta,is_dashboard,desc_scaled,value_scaled,year"

  for (y in names(json_new)) {
    city_keys <- unique(lapply(json_new[[y]], names))
    expect_identical(city_keys, list(city_keys_2024))
    expect_identical(item_signature(json_new[[y]]), items_2024)
  }
})

test_that("dashboard JSON only uses variables from the frozen dashboard dictionary", {
  dashboard_keys <- function(cities) {
    items <- unlist(lapply(cities, \(city) city$data), recursive = FALSE)
    keys <- vapply(
      items,
      \(item) {
        paste(item$label_pergunta, item$desc_scaled, sep = "|")
      },
      ""
    )
    return(unique(keys))
  }
  published <- paste(
    dashboard_dict$label_pergunta,
    dashboard_dict$desc_scaled,
    sep = "|"
  )

  for (y in names(json_new)) {
    expect_true(all(dashboard_keys(json_new[[y]]) %in% published))
  }
})

test_that("site files keep the website format", {
  for (y in names(site_new)) {
    site <- site_new[[y]]
    tracked <- file.path(portal_dir, "site", glue::glue("pemob-{y}.ts"))
    expect_identical(site$text, readr::read_file(tracked))
    expect_match(
      site$text,
      '^import type \\{ PEMOBCityData \\} from "../types"\n\nexport const variaveis: PEMOBCityData\\[\\] = \n\\['
    )
    expect_identical(
      unique(lapply(site$data, names)),
      list(c("CÓDIGO", "Município", "UF", "data"))
    )
    expect_identical(
      item_signature(site$data),
      "label,value,label_pergunta,is_dashboard"
    )
    names_ok <- vapply(
      site$data,
      \(city) endsWith(city[["Município"]], paste0(" (", city$UF, ")")),
      TRUE
    )
    expect_true(all(names_ok))
  }
})

test_that("site files keep the labels and flags published for 2024", {
  snapshot <- readr::read_csv(
    here::here("review", "dashboard", "site_live_by_year.csv"),
    na = character(),
    show_col_types = FALSE
  )
  published <- snapshot[snapshot$year == 2024L, ]
  published_keys <- paste(
    published$label,
    published$question,
    published$is_dashboard,
    sep = "|"
  )
  for (y in names(site_new)) {
    key_sets <- unique(lapply(site_new[[y]]$data, item_keys))
    expect_length(key_sets, 1L)
    expect_setequal(key_sets[[1]], published_keys)
  }
})

# Values -------------------------------------------------------------------

test_that("site and dashboard keep reference survey values", {
  cases <- tibble::tribble(
    ~year  , ~code_muni , ~code_variable , ~expected , ~dashboard ,
    "2025" ,    3304557 , "1.5.1.A"      , 3894      , FALSE      ,
    "2025" ,    3304557 , "2.3.1.A"      ,    6.7    , TRUE       ,
    "2026" ,    4106902 , "1.4.1.A"      ,   23      , TRUE       ,
    "2026" ,    4106902 , "1.5.1.A"      ,  793      , FALSE      ,
    "2026" ,    2611606 , "1.4.1.A"      ,   27      , TRUE       ,
  )

  for (i in seq_len(nrow(cases))) {
    case <- cases[i, ]
    question <- table_dict$label_pergunta[
      table_dict$code_variable == case$code_variable
    ]
    site_value <- find_site_value(
      site_new[[case$year]],
      case$code_muni,
      question
    )
    expect_equal(site_value, case$expected)

    # The dashboard keeps raw values for max-scaled items.
    if (case$dashboard) {
      dashboard_value <- find_site_value(
        list(data = json_new[[case$year]]),
        case$code_muni,
        question
      )
      expect_equal(dashboard_value, case$expected)
    }
  }
})

# Coverage -----------------------------------------------------------------

test_that("only 1.3.1.A is a new question without a portal variable", {
  unmapped <- list_pemob_unmapped_questions(
    panel,
    table_dict,
    c(2025L, 2026L)
  )

  expect_identical(unmapped, "1.3.1.A")
  expect_false("12.1.1" %in% panel$code_variable)
  expect_true(any(
    panel$code_variable == "12.2.1" & panel$year == 2026L & !is.na(panel$value)
  ))
})
