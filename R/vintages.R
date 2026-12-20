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
#' @param table Table key holding the series. Default `"cash"`.
#' @param sector Institutional sector. Default `"general_government"`.
#' @param type Which kinds of edition: `"budget"`, `"myefo"` or both
#'   (default). Final Budget Outcomes report outcomes only; see
#'   [ab_forecast_errors()].
#' @param editions Edition identifiers from [ab_editions()] to include.
#'   Default `NULL` uses every edition of the chosen types that holds
#'   the table.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `type`,
#'   `released` (publication date), `year`, `horizon`, `value` and
#'   `estimate`. `horizon` counts years from the edition's own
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
                        unit = "pct_gdp", table = "cash",
                        sector = "general_government",
                        type = c("budget", "myefo"), editions = NULL) {
  spec <- ab_match_series(series, unit, table, sector)
  type <- match.arg(type, c("budget", "myefo"), several.ok = TRUE)
  ed <- ab_bundle_get("editions")
  pool <- ed[ed$type %in% type, , drop = FALSE]
  if (!is.null(editions)) {
    bad <- setdiff(editions, pool$edition)
    if (length(bad)) {
      cli::cli_abort(c(
        "Unknown or excluded edition{?s} {.val {bad}}.",
        "i" = "Editions of type {.val {type}}: {.val {pool$edition}}."
      ))
    }
    pool <- pool[pool$edition %in% editions, , drop = FALSE]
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
    c("edition", "type", "released", "year", "horizon", "value", "estimate")
  ]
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
#'   for a subset of editions. Its series is used.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `type`,
#'   `released`, `year`, `horizon`, `forecast`, `outcome`,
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
#' @family historical
#' @export
#' @examples
#' err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
#' aggregate(error ~ type + horizon, data = err, FUN = mean)
#'
#' # Against the first published outcome (the Final Budget Outcome)
#' first <- ab_forecast_errors("receipts", unit = "aud_m", outcome = "first")
ab_forecast_errors <- function(series = "underlying_cash_balance",
                               unit = "pct_gdp", table = "cash",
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
  } else {
    v <- ab_vintages(
      series = series, unit = unit, table = table,
      sector = sector, type = type
    )
  }
  spec <- ab_match_series(series, unit, table, sector)
  ed <- ab_bundle_get("editions")
  all <- ab_series_rows(spec, series, unit, sector)
  act <- all[!all$estimate & !is.na(all$value), c("edition", "year", "value")]
  act$released <- ed$released[match(act$edition, ed$edition)]
  ord <- if (outcome == "latest") -as.numeric(act$released) else as.numeric(act$released)
  act <- act[order(act$year, ord), , drop = FALSE]
  act <- act[!duplicated(act$year), c("year", "value", "edition")]
  names(act) <- c("year", "outcome", "outcome_edition")
  fc <- as.data.frame(v)[
    v$estimate,
    c("edition", "type", "released", "year", "horizon", "value")
  ]
  names(fc)[names(fc) == "value"] <- "forecast"
  df <- merge(fc, act, by = "year")
  df$error <- df$outcome - df$forecast
  df <- df[
    order(df$released, df$year),
    c(
      "edition", "type", "released", "year", "horizon", "forecast",
      "outcome", "outcome_edition", "error"
    )
  ]
  rownames(df) <- NULL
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

#' Check that a table carries a series, and return the table spec
#' @noRd
ab_match_series <- function(series, unit, table, sector) {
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

#' Rows of one series from every edition
#' @noRd
ab_series_rows <- function(spec, series, unit, sector) {
  h <- ab_bundle_get("hist")
  keep <- h$table == spec$key & h$series == series & h$unit == unit & h$sector == sector
  h[keep, , drop = FALSE]
}
