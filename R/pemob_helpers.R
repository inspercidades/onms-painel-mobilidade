parse_pemob_response <- function(response) {
  raw_response <- as.character(response)
  text <- trimws(raw_response)
  normalized_text <- toupper(text)
  missing_reason <- rep(NA_character_, length(text))
  missing_reason[is.na(text) | normalized_text == "NA"] <- "NA"
  missing_reason[
    normalized_text %in% c("NR", "NÃO RESPONDEU", "NAO RESPONDEU")
  ] <- "NR"
  missing_reason[normalized_text == "ND"] <- "ND"
  missing_reason[normalized_text == "N/D"] <- "N/D"
  missing_reason[normalized_text == "N/A"] <- "N/A"
  missing_reason[
    normalized_text %in% c("NÃO DISPONÍVEL", "NAO DISPONIVEL")
  ] <- "not_available"
  missing_reason[
    normalized_text %in% c("SEM INFORMAÇÃO", "SEM INFORMACAO")
  ] <- "no_information"
  missing_reason[
    normalized_text %in% c("NÃO SE APLICA", "NAO SE APLICA")
  ] <- "not_applicable"
  missing_reason[
    normalized_text %in% c("NÃO INFORMADO", "NAO INFORMADO")
  ] <- "not_reported"
  excel_errors <- normalized_text %in%
    c(
      "#N/A",
      "#VALUE!",
      "#DIV/0!",
      "#REF!",
      "#NAME?",
      "#NUM!",
      "#NULL!"
    )
  missing_reason[excel_errors] <- normalized_text[excel_errors]
  missing_reason[text == "-"] <- "-"
  missing_reason[!is.na(text) & text == ""] <- "blank"
  is_missing <- !is.na(missing_reason)

  has_currency <- grepl("^(R\\$|RS)[[:space:]]*", text, ignore.case = TRUE)
  number <- sub("^(R\\$|RS)[[:space:]]*", "", text, ignore.case = TRUE)
  has_km <- grepl(
    "[[:space:]]*(km|quil[oô]metros?)$",
    number,
    ignore.case = TRUE
  )
  has_m <- !has_km &
    grepl("[[:space:]]*(m|metros?)$", number, ignore.case = TRUE)
  # The 2019-2024 workbooks store percent cells as fractions; 2025 exports
  # them as text ("31.67%"), so these become fractions as well.
  has_percent <- grepl("^[^%]*[0-9][[:space:]]*%$", number)
  number[has_percent] <- sub("[[:space:]]*%$", "", number[has_percent])
  parsed_unit <- rep(NA_character_, length(number))
  parsed_unit[has_percent] <- "percent"
  parsed_unit[has_currency] <- "BRL"
  parsed_unit[has_km] <- "km"
  parsed_unit[has_m] <- "m"
  number <- sub(
    "[[:space:]]*(km|quil[oô]metros?|m|metros?)$",
    "",
    number,
    ignore.case = TRUE
  )

  ambiguous_separator <- grepl("^[+-]?[1-9][0-9]{0,2}[.,][0-9]{3}$", number)
  grouped_thousands <- grepl("^[0-9]{1,3}(\\.[0-9]{3}){2,}$", number) |
    grepl("^[0-9]{1,3}(,[0-9]{3}){2,}$", number)
  grouped_decimal <- grepl("^[0-9]{1,3}(\\.[0-9]{3})+,[0-9]+$", number)
  # The 2025 export writes "4,983,766.73": comma groups and a dot decimal.
  grouped_decimal_us <- grepl("^[0-9]{1,3}(,[0-9]{3})+\\.[0-9]+$", number)
  scientific_number <- grepl(
    "^[+-]?[0-9]+[.,]?[0-9]*[eE][+-]?[0-9]+$",
    number
  )
  simple_number <- grepl("^[+-]?[0-9]+$", number) |
    grepl("^[+-]?[0-9]+[.,][0-9]+$", number)
  logical_response <- !is.na(text) &
    toupper(text) %in% c("TRUE", "FALSE", "SIM", "NÃO", "NAO")
  parseable <- (!is.na(number) &
    !is_missing &
    !ambiguous_separator &
    !(has_currency & has_percent) &
    (grouped_thousands |
      grouped_decimal |
      grouped_decimal_us |
      scientific_number |
      simple_number)) |
    logical_response

  normalized_number <- number
  normalized_number[grouped_thousands] <- gsub(
    "[.,]",
    "",
    normalized_number[grouped_thousands]
  )
  normalized_number[grouped_decimal] <- gsub(
    "\\.",
    "",
    normalized_number[grouped_decimal]
  )
  normalized_number[grouped_decimal_us] <- gsub(
    ",",
    "",
    normalized_number[grouped_decimal_us]
  )
  normalized_number[grepl(",", normalized_number) & parseable] <- sub(
    ",",
    ".",
    normalized_number[grepl(",", normalized_number) & parseable],
    fixed = TRUE
  )

  parsed_value <- rep(NA_real_, length(number))
  numeric_values <- parseable & !logical_response
  parsed_value[numeric_values] <- as.numeric(normalized_number[numeric_values])
  percent_values <- numeric_values & has_percent
  parsed_value[percent_values] <- parsed_value[percent_values] / 100
  parsed_value[logical_response] <- as.numeric(
    toupper(text[logical_response]) %in% c("TRUE", "SIM")
  )
  parse_status <- rep("review", length(number))
  parse_status[is_missing] <- "missing"
  parse_status[parseable] <- "parsed"

  result <- data.frame(
    raw_response = raw_response,
    parsed_value = parsed_value,
    parsed_unit = parsed_unit,
    parse_status = parse_status,
    missing_reason = missing_reason,
    stringsAsFactors = FALSE
  )

  return(result)
}

# Scaling -------------------------------------------------------------------

scale_pemob_share <- function(value, total) {
  value_scaled <- rep(NA_real_, length(value))
  valid <- !is.na(value) & !is.na(total) & total != 0
  value_scaled[valid] <- value[valid] / total[valid] * 100

  return(value_scaled)
}

scale_pemob_max <- function(value) {
  value_scaled <- rep(NA_real_, length(value))
  observed <- !is.na(value)

  if (!any(observed)) {
    return(value_scaled)
  }

  maximum <- max(value[observed])
  if (maximum == 0) {
    value_scaled[observed] <- 0
  } else {
    value_scaled[observed] <- value[observed] / maximum * 100
  }

  return(value_scaled)
}
