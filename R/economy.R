# Economic forecasts (Budget Paper No. 1 Statements 1 and 2, MYEFO Parts 1 and 2)

#' Treasury's economic forecasts, budget by budget
#'
#' Returns the economic forecasts behind every Budget and Mid-Year
#' Economic and Fiscal Outlook held: the detailed domestic economy
#' forecasts (Budget Paper No. 1 Statement 2, MYEFO Part 2) and the
#' major economic parameters over the forward estimates (Statement 1,
#' MYEFO Part 1). Each row is one figure as published, so successive
#' editions give the forecast vintages of real GDP, inflation, wages,
#' unemployment and the rest.
#'
#' @param series Series to keep, e.g. `"real_gdp"`, `"cpi"`,
#'   `"unemployment_rate"`. Default `NULL` keeps all. The series names
#'   are standardised across editions; `label` keeps the published
#'   wording.
#' @param table `"domestic"` (default) for the detailed domestic
#'   economy forecasts, or `"parameters"` for the major economic
#'   parameters, which run two years further.
#' @param editions Editions to keep: identifiers from [ab_editions()],
#'   a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
#'   `"latest"` for the most recent of that kind. Default `NULL` keeps
#'   every Budget and MYEFO.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `type`
#'   (`"budget"` or `"myefo"`), `released`, `table`, `series`, `label`,
#'   `unit`, `measure`, `year`, `horizon` (years after the edition's own
#'   financial year), `status` (`"outcome"`, `"forecast"` or
#'   `"projection"`) and `value`.
#'
#' @details Units: `"pct_change"` is a growth rate; `"pct"` is a rate
#'   (unemployment, participation); `"pct_gdp"` a share of GDP;
#'   `"ppt_contribution"` a percentage-point contribution to GDP growth
#'   (inventories, net exports); `"persons"` a count (net overseas
#'   migration). Treasury publishes most forecasts rounded to the
#'   nearest quarter point: "2 1/4" is returned as 2.25.
#'
#'   `measure` says what a figure compares, which matters when setting
#'   it against published statistics. `"year_average"` is the financial
#'   year as a whole on the year before (GDP and its components).
#'   `"through_year"` is the June quarter on the June quarter before:
#'   the consumer price index, the wage price index and employment.
#'   `"june_quarter"` is the rate in the June quarter (unemployment,
#'   participation), and `"full_year"` a total or share for the year. In
#'   the parameters table to the 2019-20 MYEFO, employment and wages
#'   switch from through the year to year average for the later years.
#'
#'   A MYEFO table shows the Budget (or Pre-Election Economic and
#'   Fiscal Outlook) forecast next to the MYEFO one; only the MYEFO
#'   column is kept, since the Budget's own forecasts come from the
#'   Budget. There was no MYEFO in 2022-23, which had two Budgets. The
#'   Pre-Election Economic and Fiscal Outlooks (2019, 2022 and 2025) and
#'   the July 2020 Economic and Fiscal Update are not held.
#'
#'   Net overseas migration is known late. The MYEFOs of 2025-26 and
#'   2026-27 print the year before under "Outcomes" and say in a note
#'   that it "remains a forecast": `status` is `"forecast"` for those
#'   two. In the MYEFOs of 2021-22 and 2023-24 and the October 2022
#'   Budget it is three quarters of preliminary figures and one of
#'   forecasts, and stays an `"outcome"`.
#'
#' @family economy
#' @export
#' @examples
#' gdp <- ab_economy("real_gdp")
#' subset(gdp, horizon == 1 & status != "outcome")
#'
#' # Unemployment forecasts over the forward estimates, latest edition
#' u <- ab_economy("unemployment_rate", table = "parameters")
#' subset(u, edition == max(edition[type == "budget"]))
ab_economy <- function(series = NULL, table = c("domestic", "parameters"),
                       editions = NULL) {
  table <- match.arg(table)
  e <- ab_bundle_get("economy")
  d <- e[e$table == table, , drop = FALSE]
  if (!is.null(series)) {
    bad <- setdiff(series, d$series)
    if (length(bad)) {
      cli::cli_abort(c(
        "Unknown series {.val {bad}} in the {table} table.",
        "i" = "Available: {.val {sort(unique(d$series))}}."
      ))
    }
    d <- d[d$series %in% series, , drop = FALSE]
  }
  ed <- ab_bundle_get("editions")
  if (!is.null(editions)) {
    pool <- ed[ed$edition %in% d$edition, , drop = FALSE]
    keep <- ab_resolve_editions(editions, pool, paste(table, "forecasts"))
    d <- d[d$edition %in% keep, , drop = FALSE]
  }
  d$type <- ed$type[match(d$edition, ed$edition)]
  d$released <- ed$released[match(d$edition, ed$edition)]
  d$horizon <- ab_fy_start(d$year) -
    ab_fy_start(ed$year[match(d$edition, ed$edition)])
  d <- d[
    order(d$released, d$series, d$year),
    c(
      "edition", "type", "released", "table", "series", "label", "unit",
      "measure", "year", "horizon", "status", "value"
    )
  ]
  rownames(d) <- NULL
  src <- ab_sources_for("economy", unique(d$edition))
  new_ab_tbl(
    d,
    title = paste0("Economic forecasts (", if (table == "domestic") {
      "domestic economy, detailed"
    } else {
      "major economic parameters"
    }, "), ", length(unique(d$edition)), " editions"),
    source = if (nrow(src)) paste(unique(src$url), collapse = " ; ") else "https://budget.gov.au",
    licence = if (nrow(src)) paste(sort(unique(src$licence)), collapse = "; ") else NULL,
    updated = if (nrow(src)) max(src$updated) else NULL
  )
}

# Parsing (maintainer use) -------------------------------------------------

#' Read a forecast figure: "2 1/4", "- 1/2", "-13 1/4", "305,000", "na"
#' @noRd
ab_parse_fraction <- function(x) {
  x <- trimws(gsub("\u2212|\u2013", "-", x))
  x <- gsub("\u00bc", " 1/4", gsub("\u00bd", " 1/2", gsub("\u00be", " 3/4", x)))
  out <- rep(NA_real_, length(x))
  m <- regmatches(x, regexec("^(-)?\\s*(\\d[\\d,]*(?:\\.\\d+)?)?\\s*(?:(\\d)/(\\d))?$", x, perl = TRUE))
  for (i in seq_along(m)) {
    p <- m[[i]]
    if (!length(p) || (!nzchar(p[3]) && !nzchar(p[4]))) next
    whole <- if (nzchar(p[3])) as.numeric(gsub(",", "", p[3])) else 0
    frac <- if (nzchar(p[4])) as.numeric(p[4]) / as.numeric(p[5]) else 0
    out[i] <- (whole + frac) * if (nzchar(p[2])) -1 else 1
  }
  out
}

#' Standard series names for the forecast tables
#'
#' Matched on the label with spaces removed, since older PDFs split
#' words ("Dw elling investment").
#' @noRd
ab_econ_series <- function(label) {
  key <- tolower(gsub("\\s+", "", label))
  map <- c(
    realgrossdomesticproduct = "real_gdp", realgdp = "real_gdp",
    householdconsumption = "household_consumption",
    dwellinginvestment = "dwelling_investment",
    totalbusinessinvestment = "business_investment",
    mininginvestment = "mining_investment",
    "non-mininginvestment" = "non_mining_investment",
    privatefinaldemand = "private_final_demand",
    publicfinaldemand = "public_final_demand",
    changeininventories = "inventories_contribution",
    grossnationalexpenditure = "gross_national_expenditure",
    exportsofgoodsandservices = "exports",
    importsofgoodsandservices = "imports",
    netexports = "net_exports_contribution",
    nominalgrossdomesticproduct = "nominal_gdp", nominalgdp = "nominal_gdp",
    consumerpriceindex = "cpi", wagepriceindex = "wpi",
    gdpdeflator = "gdp_deflator",
    "participationrate(percent)" = "participation_rate",
    participationrate = "participation_rate",
    employment = "employment",
    "unemploymentrate(percent)" = "unemployment_rate",
    unemploymentrate = "unemployment_rate",
    termsoftrade = "terms_of_trade",
    "currentaccountbalance(percentofgdp)" = "current_account",
    netoverseasmigration = "net_overseas_migration"
  )
  out <- unname(map[key])
  miss <- is.na(out)
  out[miss] <- ab_snake(label[miss])
  out
}

#' Published labels for the standard series, without the letter
#' spacing of some older PDFs
#' @noRd
ab_econ_label <- function(series, label, key) {
  std <- c(
    real_gdp = "Real gross domestic product",
    household_consumption = "Household consumption",
    dwelling_investment = "Dwelling investment",
    business_investment = "Total business investment",
    mining_investment = "Mining investment",
    non_mining_investment = "Non-mining investment",
    private_final_demand = "Private final demand",
    public_final_demand = "Public final demand",
    inventories_contribution = "Change in inventories",
    gross_national_expenditure = "Gross national expenditure",
    exports = "Exports of goods and services",
    imports = "Imports of goods and services",
    net_exports_contribution = "Net exports",
    nominal_gdp = "Nominal gross domestic product",
    cpi = "Consumer price index", wpi = "Wage price index",
    gdp_deflator = "GDP deflator",
    participation_rate = "Participation rate (per cent)",
    employment = "Employment",
    unemployment_rate = "Unemployment rate (per cent)",
    terms_of_trade = "Terms of trade",
    current_account = "Current account balance (per cent of GDP)",
    net_overseas_migration = "Net overseas migration"
  )
  if (key == "parameters") {
    std[c("real_gdp", "nominal_gdp", "unemployment_rate")] <-
      c("Real GDP", "Nominal GDP", "Unemployment rate")
  }
  out <- unname(std[series])
  ifelse(is.na(out), label, out)
}

#' @noRd
ab_econ_unit <- function(series) {
  ifelse(series %in% c("unemployment_rate", "participation_rate"), "pct",
    ifelse(series == "current_account", "pct_gdp",
      ifelse(series %in% c("inventories_contribution", "net_exports_contribution"),
        "ppt_contribution",
        ifelse(series == "net_overseas_migration", "persons", "pct_change")
      )
    )
  )
}

#' What each forecast measures: the year on the year before, or the
#' June quarter
#'
#' Prices, wages and employment are through the year to the June
#' quarter, as the notes to both tables say, with one exception: to the
#' 2019-20 MYEFO, the parameters table gives employment and wages
#' through the year only for the years named in its note ("From 2016-17
#' to 2018-19, employment and the wage price index are through the year
#' growth") and as year averages after that.
#' @param notes The text under the table.
#' @noRd
ab_econ_measure <- function(series, year, notes) {
  notes <- gsub("\u2011|\u2013", "-", gsub("\\s+", " ", paste(notes, collapse = " ")))
  if (!grepl("through.the.year growth", notes, ignore.case = TRUE)) {
    cli::cli_abort("The notes no longer say which growth rates are through the year.",
      class = "ab_layout_changed"
    )
  }
  june <- series %in% c("cpi", "wpi", "employment")
  m <- regmatches(notes, regexec(
    "From \\d{4}-\\d{2} to (\\d{4})-\\d{2}, employment and the wage price index are through", notes
  ))[[1L]]
  if (length(m)) {
    june[series != "cpi" & ab_fy_start(year) > as.integer(m[2L])] <- FALSE
  }
  out <- ifelse(june, "through_year", "year_average")
  out[series %in% c("unemployment_rate", "participation_rate")] <- "june_quarter"
  out[series %in% c("current_account", "net_overseas_migration")] <- "full_year"
  out
}

#' The year of net overseas migration that the notes call a forecast
#'
#' The statistics come out late, so the last year in the "Outcomes"
#' column can still be a forecast: "Net overseas migration (NOM) in
#' 2025-26 remains a forecast."
#' @param notes The text under the table.
#' @noRd
ab_nom_forecast_year <- function(notes) {
  notes <- gsub("\u2011|\u2013", "-", gsub("\\s+", " ", paste(notes, collapse = " ")))
  m <- regmatches(notes, regexec(
    "Net overseas migration( \\(NOM\\))? in (\\d{4}-\\d{2}) remains a forecast", notes
  ))[[1L]]
  if (length(m)) m[3L] else character(0)
}

#' Parse one forecast table from a PDF document's lines
#'
#' @param tab A table from `ab_doc_tables()` (with `lines`).
#' @param edition,type,year The edition it belongs to.
#' @param first_estimate First year the edition estimates.
#' @param key `"domestic"` or `"parameters"`.
#' @return A data frame, or `NULL` with a warning if the layout is not
#'   understood.
#' @noRd
ab_parse_econ <- function(tab, edition, type, year, first_estimate, key) {
  ln <- tab$lines
  yr_re <- "\\b(\\d{4})-(\\d{2})\\b"
  has_year <- grepl(yr_re, ln)
  if (!any(has_year)) {
    return(NULL)
  }
  yline <- which(has_year)[1L]
  # Rows start below the year line (and the vintage line, in a MYEFO)
  # and stop at the first footnote or source line.
  rest <- seq.int(yline + 1L, length(ln))
  stop_at <- rest[grepl("^\\s*\\(?[a-z]\\)\\s|^\\s*Source|^\\s*Note", ln[rest])][1L]
  if (is.na(stop_at)) {
    return(NULL)
  }
  body <- ln[seq.int(yline + 1L, stop_at - 1L)]
  header <- paste(ln[seq_len(yline)], collapse = " ")
  marker_line <- body[grepl("^\\s*((Budget|MYEFO|PEFO)\\s*)+$", body)]
  markers <- if (length(marker_line)) {
    regmatches(marker_line[1L], gregexpr("Budget|MYEFO|PEFO", marker_line[1L]))[[1L]]
  } else {
    character(0)
  }
  body <- body[!grepl("^\\s*((Budget|MYEFO|PEFO)\\s*)+$", body)]
  years <- regmatches(ln[yline], gregexpr(yr_re, ln[yline]))[[1L]]

  # The label runs to the first gap of two or more spaces before a
  # figure. Figures are read one by one, since a whole number and its
  # fraction ("2 1/4") are one figure but two figures can sit a single
  # space apart.
  body <- trimws(body)
  cut <- regexpr("\\s{2,}(?=-|\\d|na\\b)", body, perl = TRUE)
  lab <- ifelse(cut > 0L, substr(body, 1L, cut - 1L), body)
  rest <- ifelse(cut > 0L, substr(body, cut, nchar(body)), "")
  fig_re <- "(?:-\\s?)?(?:\\d/\\d|\\d[\\d,]*(?:\\.\\d+|\\s\\d/\\d)?)|\\bna\\b"
  vals <- regmatches(rest, gregexpr(fig_re, rest, perl = TRUE))
  leftover <- trimws(gsub(fig_re, "", rest, perl = TRUE))
  ok <- lengths(vals) > 0L & !nzchar(leftover) & grepl("[A-Za-z]", lab)
  if (!any(ok)) {
    return(NULL)
  }
  n <- as.integer(names(which.max(table(lengths(vals[ok])))))
  dropped <- sum(ok & lengths(vals) != n)
  ok <- ok & lengths(vals) == n

  # Assign columns to years and, in a MYEFO, to the vintage shown.
  if (n == length(years)) {
    col_year <- years
    col_keep <- rep(TRUE, n)
  } else {
    single <- n - length(markers)
    per <- length(markers) / max(1L, length(years) - single)
    unmatched <- !length(markers) || single < 0L || single >= length(years) ||
      per != round(per)
    if (unmatched) {
      cli::cli_warn("Could not match the columns of {.val {tab$caption}} in {edition}.")
      return(NULL)
    }
    paired <- years[-seq_len(single)]
    col_year <- c(years[seq_len(single)], rep(paired, each = per))
    col_keep <- c(rep(TRUE, single), markers == "MYEFO")
  }
  if (dropped > 0L) {
    cli::cli_warn(c(
      "Dropped {dropped} row{?s} of {.val {tab$caption}} in {edition}.",
      "i" = "Each had an unexpected number of figures."
    ))
  }
  label <- trimws(gsub("\\s*\\([a-z]\\)", "", lab[ok]))
  label <- gsub("\\s+", " ", label)
  series <- ab_econ_series(label)
  label <- ab_econ_label(series, label, key)
  m <- do.call(rbind, vals[ok])[, col_keep, drop = FALSE]
  yrs <- col_year[col_keep]
  ny <- length(yrs)
  y0 <- ab_fy_start(year)
  fy <- ab_fy_start(yrs)
  projected <- grepl("projection", header, ignore.case = TRUE) & fy >= y0 + 2L
  status <- ifelse(projected, "projection", "forecast")
  status[fy < ab_fy_start(first_estimate)] <- "outcome"
  out <- data.frame(
    edition = edition,
    table = key,
    series = rep(series, each = ny),
    label = rep(label, each = ny),
    unit = rep(ab_econ_unit(series), each = ny),
    year = rep(yrs, times = length(series)),
    status = rep(status, times = length(series)),
    value = ab_parse_fraction(as.vector(t(m))),
    stringsAsFactors = FALSE
  )
  out <- out[!duplicated(out[, c("series", "year")]), , drop = FALSE]
  notes <- ln[stop_at:length(ln)]
  out$measure <- ab_econ_measure(out$series, out$year, notes)
  out$status[out$series == "net_overseas_migration" &
    out$year %in% ab_nom_forecast_year(notes)] <- "forecast"
  rownames(out) <- NULL
  out
}

#' The two forecast tables of one edition
#' @noRd
ab_doc_econ <- function(tables, edition, type, year, first_estimate) {
  if (!length(tables)) {
    return(NULL)
  }
  caps <- vapply(tables, `[[`, character(1), "caption")
  want <- c(
    domestic = "domestic economy.*forecasts",
    parameters = "major economic parameters"
  )
  out <- list()
  for (k in names(want)) {
    i <- grep(want[[k]], caps, ignore.case = TRUE)
    if (!length(i) || is.null(tables[[i[1L]]]$lines)) next
    out[[k]] <- ab_parse_econ(
      tables[[i[1L]]], edition, type, year,
      first_estimate, k
    )
  }
  out <- out[!vapply(out, is.null, logical(1))]
  if (!length(out)) {
    return(NULL)
  }
  do.call(rbind, unname(out))
}
