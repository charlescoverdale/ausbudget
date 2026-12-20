# Forecast vintages across budgets

#' One series as published in every budget
#'
#' Each budget's historical tables end with the estimates for the
#' current year, the budget year and three forward years. Stacking the
#' same series from successive budgets gives its forecast vintages:
#' what each budget expected, next to what later happened.
#'
#' @param series Series name, e.g. `"underlying_cash_balance"`. See
#'   [ab_tables()] for the series in each table.
#' @param unit Unit, e.g. `"pct_gdp"` (default) or `"aud_m"`.
#' @param table Table key holding the series. Default `"cash"`.
#' @param sector Institutional sector. Default `"general_government"`.
#' @param budgets Budget identifiers to include. Default `NULL` uses
#'   every budget that published the table.
#'
#' @return An `ab_tbl` data frame with columns `budget`, `released`
#'   (date the budget was delivered), `year`, `horizon` (years after
#'   the budget year: -1 is the year under way, 0 the budget year, 1
#'   to 3 the forward estimates; negative values below -1 are
#'   history), `value` and `estimate`. The October 2020 Budget was
#'   delivered after the 2019-20 outcome, so its first estimate is the
#'   budget year itself (horizon 0) and it has no horizon -1.
#'
#' @details Tables 2 and 5 to 11 are on data.gov.au from the 2021-22
#'   Budget only; tables 1, 3 and 4 go back to 2018-19. Budgets
#'   without the table are skipped with a message.
#'
#' @family historical
#' @export
#' @examples
#' ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
#' subset(ucb, horizon == 0)
ab_vintages <- function(series = "underlying_cash_balance",
                        unit = "pct_gdp", table = "cash",
                        sector = "general_government", budgets = NULL) {
  spec <- ab_match_table(table)
  ok <- spec$cols$series == series & spec$cols$unit == unit &
    spec$cols$sector == sector
  if (!any(ok)) {
    avail <- unique(paste(spec$cols$sector, spec$cols$series,
                          spec$cols$unit, sep = " / "))
    cli::cli_abort(c(
      "Table {.val {spec$key}} has no series {.val {series}} in {.val {unit}} for sector {.val {sector}}.",
      "i" = "Available (sector / series / unit): {.val {avail}}."
    ))
  }
  reg <- ab_runtime_registry()
  pool <- reg[reg$historical, , drop = FALSE]
  if (!is.null(budgets)) {
    bad <- setdiff(budgets, pool$budget)
    if (length(bad)) {
      cli::cli_abort(c(
        "No historical tables for budget{?s} {.val {bad}}.",
        "i" = "Budgets with historical tables: {.val {pool$budget}}."
      ))
    }
    pool <- pool[pool$budget %in% budgets, , drop = FALSE]
  }
  h <- ab_bundle_get("hist")
  d <- h[h$table == spec$key & h$series == series & h$unit == unit &
           h$sector == sector & h$budget %in% pool$budget, , drop = FALSE]
  skipped <- setdiff(pool$budget, d$budget)
  if (length(skipped)) {
    cli::cli_inform("Skipped {length(skipped)} budget{?s} without table {.val {spec$key}}: {.val {skipped}}.")
  }
  if (nrow(d) == 0L) {
    cli::cli_abort("No budget published table {.val {spec$key}}.",
                   class = "ab_not_published")
  }
  d$released <- pool$released[match(d$budget, pool$budget)]
  d$horizon <- ab_fy_start(d$year) - ab_fy_start(d$budget)
  d <- d[order(d$released, d$year),
         c("budget", "released", "year", "horizon", "value", "estimate")]
  rownames(d) <- NULL
  src <- ab_sources_for("historical", unique(d$budget))
  new_ab_tbl(
    d,
    title = paste0("Forecast vintages: ", series, " (", unit, "), ",
                   length(unique(d$budget)), " budgets"),
    source = paste(unique(src$url), collapse = " ; "),
    licence = paste(unique(src$licence), collapse = "; "),
    updated = max(src$updated)
  )
}

#' Forecast errors for a fiscal series
#'
#' Compares each budget's estimates with the outcome later published,
#' taken from the latest budget's historical tables. The error is the
#' outcome minus the forecast, so a positive error on the underlying
#' cash balance means the budget turned out better than forecast.
#'
#' @inheritParams ab_vintages
#' @param vintages Optional output of [ab_vintages()]. Outcomes are
#'   taken from the most recent budget it contains, so do not drop the
#'   latest budget from it.
#'
#' @return An `ab_tbl` data frame with columns `budget`, `released`,
#'   `year`, `horizon`, `forecast`, `outcome` and `error`, for every
#'   estimate whose outcome is now known.
#'
#' @details Outcomes come from the most recent budget, which
#'   incorporates revisions and any reclassification since the forecast
#'   was made. Some of the error is therefore definitional rather than
#'   a forecasting miss; the Budget Paper No. 1 notes describe the
#'   breaks. Shares of GDP also move with revisions to GDP itself.
#'
#' @family historical
#' @export
#' @examples
#' err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
#' aggregate(error ~ horizon, data = err, FUN = mean)
ab_forecast_errors <- function(series = "underlying_cash_balance",
                               unit = "pct_gdp", table = "cash",
                               sector = "general_government",
                               vintages = NULL) {
  v <- vintages %||% ab_vintages(series = series, unit = unit, table = table,
                                 sector = sector)
  latest <- v$budget[which.max(v$released)]
  actual <- v[v$budget == latest & !v$estimate, c("year", "value")]
  names(actual)[2] <- "outcome"
  fc <- v[v$estimate, c("budget", "released", "year", "horizon", "value")]
  names(fc)[5] <- "forecast"
  df <- merge(fc, actual, by = "year")
  df$error <- df$outcome - df$forecast
  df <- df[order(df$released, df$year),
           c("budget", "released", "year", "horizon", "forecast", "outcome", "error")]
  rownames(df) <- NULL
  new_ab_tbl(
    df,
    title = paste0("Forecast errors: ", series, " (", unit, "), outcomes from Budget ", latest),
    source = attr(v, "ab_source"),
    licence = attr(v, "ab_licence"),
    updated = attr(v, "ab_updated")
  )
}
