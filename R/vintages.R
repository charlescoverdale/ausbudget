# Forecast vintages and forecast errors across Budgets and MYEFOs

#' One series as published in every Budget and MYEFO
#'
#' Each Budget's and MYEFO's historical tables end with the estimates for
#' the current year and the forward years. Stacking the same series from
#' successive editions gives its forecast vintages: what each Budget and
#' each mid-year update expected, next to what later happened.
#'
#' @param series Series name, e.g. `"underlying_cash_balance"`. See
#'   [ab_tables()] for the series in each table.
#' @param unit Unit, e.g. `"pct_gdp"` (default) or `"aud_m"`.
#' @param table Table key holding the series. Default `NULL` finds it:
#'   the cash table (table 1) if it holds the series in that unit,
#'   otherwise the one table that does.
#' @param sector Institutional sector. Default `"general_government"`.
#' @param type Which kinds of edition: `"budget"`, `"myefo"` or both
#'   (default). Final Budget Outcomes report outcomes only; see
#'   [ab_forecast_errors()].
#' @param editions Editions to include: identifiers from
#'   [ab_editions()], a year (`2024` for the 2024-25 Budget) or
#'   `"budget"`, `"myefo"` or `"latest"` for the most recent of that
#'   kind. Default `NULL` uses every edition of the chosen types that
#'   holds the table.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `type`,
#'   `released` (publication date), `year`, `horizon`, `unit`, `value`
#'   and `estimate` (and `prices` for the per-person series: the year
#'   whose dollars each edition uses). `horizon` counts years from the edition's own
#'   financial year: in a Budget, -1 is the year under way, 0 the budget
#'   year and 1 to 3 the forward estimates; in a MYEFO, 0 is the year
#'   under way (about half elapsed) and 1 to 3 the years after. Negative
#'   values below the first estimate are history. The October 2020 and
#'   October 2022 Budgets were delivered after the previous year's
#'   outcome, so their first estimate is the budget year itself.
#'
#' @family historical
#' @export
#' @examples
#' ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
#' subset(ucb, horizon == 0 & type == "budget")
ab_vintages <- function(series = "underlying_cash_balance",
                        unit = "pct_gdp", table = NULL,
                        sector = "general_government",
                        type = c("budget", "myefo"), editions = NULL) {
  spec <- ab_match_series(series, unit, table, sector)
  type <- match.arg(type, c("budget", "myefo"), several.ok = TRUE)
  ed <- ab_bundle_get("editions")
  pool <- ed[ed$type %in% type, , drop = FALSE]
  if (!is.null(editions)) {
    keep <- ab_resolve_editions(editions, pool, "historical tables")
    pool <- pool[pool$edition %in% keep, , drop = FALSE]
  }
  d <- ab_series_rows(spec, series, unit, sector)
  d <- d[d$edition %in% pool$edition, , drop = FALSE]
  skipped <- setdiff(pool$edition, d$edition)
  if (length(skipped) && !is.null(editions)) {
    cli::cli_inform("Skipped {length(skipped)} edition{?s} without table {.val {spec$key}}: {.val {skipped}}.")
  }
  if (nrow(d) == 0L) {
    cli::cli_abort("No edition holds table {.val {spec$key}}.",
      class = "ab_not_published"
    )
  }
  m <- match(d$edition, ed$edition)
  d$type <- ed$type[m]
  d$released <- ed$released[m]
  d$horizon <- ab_fy_start(d$year) - ab_fy_start(ed$year[m])
  d <- d[
    order(d$released, d$year),
    c("edition", "type", "released", "year", "horizon", "unit", "value", "estimate")
  ]
  if (unit == "aud_real_per_capita") {
    d <- ab_add_before(d, "prices", ed$prices[match(d$edition, ed$edition)], "estimate")
  }
  rownames(d) <- NULL
  src <- ab_sources_for("historical", unique(d$edition))
  out <- new_ab_tbl(
    d,
    title = paste0(
      "Forecast vintages: ", series, " (", unit, "), ",
      length(unique(d$edition)), " editions"
    ),
    source = paste(unique(src$url), collapse = " ; "),
    licence = paste(unique(src$licence), collapse = "; "),
    updated = max(src$updated)
  )
  attr(out, "ab_series") <- list(
    series = series, unit = unit,
    table = spec$key, sector = sector
  )
  out
}

#' Forecast errors for a fiscal series
#'
#' Compares each Budget's and MYEFO's estimates with the outcome later
#' published. The error is the outcome minus the forecast, so a positive
#' error on the underlying cash balance means the year turned out better
#' than forecast.
#'
#' @inheritParams ab_vintages
#' @param outcome Which outcome to compare with: `"latest"` (default),
#'   the figure in the most recent edition that reports the year as an
#'   outcome, revisions included; or `"first"`, the first published
#'   outcome, normally the Final Budget Outcome for that year, which is
#'   closest to the data the forecasters were aiming at.
#' @param vintages Optional output of [ab_vintages()], to compute errors
#'   for a subset of editions. Its series is used. Do not convert it
#'   with [ab_real()] or [ab_pct_gdp()] first: outcomes are in the unit
#'   and prices the series was published in.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `type`,
#'   `released`, `year`, `horizon`, `unit`, `forecast`, `outcome`,
#'   `outcome_edition` (where the outcome comes from) and `error`, for
#'   every estimate whose outcome is now known.
#'
#' @details Outcomes come from the bundled Budgets, MYEFOs and Final
#'   Budget Outcomes, so every year from 2016-17 has one. With
#'   `outcome = "latest"` some of the error is definitional (later
#'   reclassification or accounting changes) rather than a forecasting
#'   miss; `outcome = "first"` removes most of that. Shares of GDP also
#'   move with revisions to GDP itself.
#'
#'   The per-person series are in the dollars of a year that moves, so
#'   each forecast is scored only against an outcome in the same
#'   prices (`prices` says which). Outcomes from 2024-25 on are
#'   published only in later dollars, so forecasts in 2011-12 dollars
#'   for those years have no error.
#'
#'   Errors of the 2021-22 Budget have more decimals than the rest,
#'   because its data file is unrounded (see [ab_historical()]). They
#'   are no more exact.
#'
#' @family historical
#' @export
#' @examples
#' err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
#' aggregate(error ~ type + horizon, data = err, FUN = mean)
#'
#' # Against the first published outcome (the Final Budget Outcome)
#' first <- ab_forecast_errors("receipts", unit = "aud_m", outcome = "first")
ab_forecast_errors <- function(series = "underlying_cash_balance",
                               unit = "pct_gdp", table = NULL,
                               sector = "general_government",
                               type = c("budget", "myefo"),
                               outcome = c("latest", "first"),
                               vintages = NULL) {
  outcome <- match.arg(outcome)
  if (!is.null(vintages)) {
    a <- attr(vintages, "ab_series")
    if (is.null(a)) {
      cli::cli_abort("{.arg vintages} must come from {.fn ab_vintages}.")
    }
    series <- a$series
    unit <- a$unit
    table <- a$table
    sector <- a$sector
    v <- vintages
    # Outcomes are in the unit and prices the series was published in.
    if (!all(v$unit == unit) || (!is.null(v[["prices"]]) && unit != "aud_real_per_capita")) {
      cli::cli_abort(c(
        "{.arg vintages} must be in the unit and prices {.fn ab_vintages} gave them.",
        "i" = "Work out the errors first, or ask {.fn ab_vintages} for {.code unit = \"pct_gdp\"}."
      ))
    }
  } else {
    v <- ab_vintages(
      series = series, unit = unit, table = table,
      sector = sector, type = type
    )
  }
  df <- ab_score(v, list(series = series, unit = unit, table = table, sector = sector), outcome)
  new_ab_tbl(
    df,
    title = paste0(
      "Forecast errors: ", series, " (", unit, "), ",
      if (outcome == "latest") "latest outcomes" else "first published outcomes"
    ),
    source = attr(v, "ab_source"),
    licence = attr(v, "ab_licence"),
    updated = attr(v, "ab_updated")
  )
}

#' Match forecasts with the outcomes published by a given date
#'
#' @param v Output of `ab_vintages()`.
#' @param s Its series, unit, table and sector.
#' @param outcome `"latest"` or `"first"` published outcome.
#' @param as_of Use only outcomes released on or before this date.
#'
#' The per-person table is in the dollars of a year that moves from one
#' edition to the next, so a forecast is scored only against outcomes in
#' the prices of the same year.
#' @noRd
ab_score <- function(v, s, outcome, as_of = NULL) {
  spec <- ab_match_series(s$series, s$unit, s$table, s$sector)
  ed <- ab_bundle_get("editions")
  all <- ab_series_rows(spec, s$series, s$unit, s$sector)
  real <- s$unit == "aud_real_per_capita"
  act <- all[!all$estimate & !is.na(all$value), c("edition", "year", "value")]
  j <- match(act$edition, ed$edition)
  act$released <- ed$released[j]
  act$prices <- if (real) ed$prices[j] else rep("", nrow(act))
  if (!is.null(as_of)) act <- act[act$released <= as_of, , drop = FALSE]
  ord <- as.numeric(act$released) * if (outcome == "latest") -1 else 1
  act <- act[order(act$year, act$prices, ord), , drop = FALSE]
  act <- act[!duplicated(act[, c("year", "prices")]), c("year", "prices", "value", "edition")]
  names(act) <- c("year", "prices", "outcome", "outcome_edition")
  fc <- as.data.frame(v)[v$estimate, , drop = FALSE]
  if (!real) fc$prices <- rep("", nrow(fc))
  fc <- fc[, c("edition", "type", "released", "year", "horizon", "unit", "prices", "value")]
  names(fc)[names(fc) == "value"] <- "forecast"
  df <- merge(fc, act, by = c("year", "prices"))
  df$error <- df$outcome - df$forecast
  df <- df[
    order(df$released, df$year),
    c(
      "edition", "type", "released", "year", "horizon", "unit", if (real) "prices",
      "forecast", "outcome", "outcome_edition", "error"
    )
  ]
  rownames(df) <- NULL
  df
}

#' Check that a table carries a series, and return the table spec
#' @noRd
ab_match_series <- function(series, unit, table, sector) {
  for (a in c("series", "unit", "sector")) {
    x <- get(a)
    if (!is.character(x) || length(x) != 1L || is.na(x)) {
      cli::cli_abort("{.arg {a}} must be a single string.")
    }
  }
  if (is.null(table)) table <- ab_find_table(series, unit, sector)
  spec <- ab_match_table(table)
  ok <- spec$cols$series == series & spec$cols$unit == unit &
    spec$cols$sector == sector
  if (!any(ok)) {
    # nolint next: object_usage_linter. `avail` is used in the cli message.
    avail <- unique(paste(spec$cols$sector, spec$cols$series,
      spec$cols$unit,
      sep = " / "
    ))
    cli::cli_abort(c(
      "Table {.val {spec$key}} has no series {.val {series}} in {.val {unit}} for sector {.val {sector}}.",
      "i" = "Available (sector / series / unit): {.val {avail}}."
    ))
  }
  spec
}

#' Find the table holding a series: cash first, else the only one
#' @noRd
ab_find_table <- function(series, unit, sector) {
  reg <- ab_table_registry()
  has <- vapply(reg, function(t) {
    any(t$cols$series == series & t$cols$unit == unit & t$cols$sector == sector)
  }, logical(1))
  if (has[["cash"]]) {
    return("cash")
  }
  hit <- names(reg)[has]
  if (length(hit) == 1L) {
    return(hit)
  }
  if (length(hit) > 1L) {
    cli::cli_abort(c(
      "Series {.val {series}} in {.val {unit}} is in several tables: {.val {hit}}.",
      "i" = "Choose one with {.arg table}."
    ))
  }
  other <- unique(unlist(lapply(reg, function(t) {
    t$cols$unit[t$cols$series == series & t$cols$sector == sector]
  })))
  if (length(other)) {
    cli::cli_abort(c(
      "Series {.val {series}} is not published in {.val {unit}}.",
      "i" = "Units available: {.val {other}}."
    ))
  }
  cli::cli_abort(c(
    "Unknown series {.val {series}} for sector {.val {sector}}.",
    "i" = "See {.fn ab_tables} for the series in each table."
  ))
}

#' Resolve edition selectors against a pool of editions
#'
#' Each element may be an identifier, a year, or "latest", "budget",
#' "myefo" or "fbo" for the most recent of that kind within the pool.
#' @noRd
ab_resolve_editions <- function(editions, pool, what) {
  if (!length(editions) || anyNA(editions)) {
    cli::cli_abort("{.arg editions} must name at least one edition, or be {.code NULL} for all.")
  }
  out <- vapply(editions, function(x) {
    y <- tolower(as.character(x))
    y <- ab_year_edition(y)
    if (y %in% c("latest", "budget", "myefo", "fbo")) {
      p <- if (y == "latest") pool else pool[pool$type == y, , drop = FALSE]
      return(if (nrow(p)) p$edition[which.max(p$released)] else NA_character_)
    }
    y
  }, character(1), USE.NAMES = FALSE)
  bad <- editions[is.na(out) | !out %in% pool$edition]
  if (length(bad)) {
    cli::cli_abort(c(
      "No {what} held for edition{?s} {.val {bad}}.",
      "i" = "Editions held: {.val {pool$edition}}."
    ))
  }
  unique(out)
}

#' Rows of one series from every edition
#' @noRd
ab_series_rows <- function(spec, series, unit, sector) {
  h <- ab_bundle_get("hist")
  keep <- h$table == spec$key & h$series == series & h$unit == unit & h$sector == sector
  h[keep, , drop = FALSE]
}
