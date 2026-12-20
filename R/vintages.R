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
#' @param cache Keep downloaded files in the cache. Default `TRUE`.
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
#' \donttest{
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
#' subset(ucb, horizon == 0)
#' options(op)
#' }
ab_vintages <- function(series = "underlying_cash_balance",
                        unit = "pct_gdp", table = "cash",
                        sector = "general_government", budgets = NULL,
                        cache = TRUE) {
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
  reg <- ab_budget_pool(discover = is.null(budgets) ||
                          !all(budgets %in% ab_budget_registry()$budget))
  pool <- reg[!is.na(reg$hist_statement) | reg$discovered, , drop = FALSE]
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

  out <- list()
  skipped <- character(0)
  sources <- character(0)
  licences <- character(0)
  for (i in seq_len(nrow(pool))) {
    b <- pool$budget[i]
    d <- tryCatch(ab_historical(spec$key, budget = b, cache = cache),
                  ab_not_published = function(e) NULL)
    if (is.null(d)) {
      skipped <- c(skipped, b)
      next
    }
    sources <- c(sources, attr(d, "ab_source"))
    licences <- c(licences, attr(d, "ab_licence"))
    d <- d[d$series == series & d$unit == unit & d$sector == sector, , drop = FALSE]
    d$released <- pool$released[i]
    d$horizon <- ab_fy_start(d$year) - ab_fy_start(b)
    out[[b]] <- d[, c("budget", "released", "year", "horizon", "value", "estimate")]
  }
  if (length(skipped)) {
    cli::cli_inform("Skipped {length(skipped)} budget{?s} without table {.val {spec$key}}: {.val {skipped}}.")
  }
  if (length(out) == 0L) {
    cli::cli_abort("No budget published table {.val {spec$key}}.",
                   class = "ab_not_published")
  }
  df <- do.call(rbind, out)
  rownames(df) <- NULL
  new_ab_tbl(
    df,
    title = paste0("Forecast vintages: ", series, " (", unit, "), ",
                   length(out), " budgets"),
    source = paste(unique(sources), collapse = " ; "),
    licence = paste(unique(licences), collapse = "; ")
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
#' @param vintages Optional output of [ab_vintages()], to avoid
#'   downloading again. Outcomes are taken from the most recent budget
#'   it contains, so do not drop the latest budget from it.
#'
#' @return An `ab_tbl` data frame with columns `budget`, `released`,
#'   `year`, `horizon`, `forecast`, `outcome` and `error`, for every
#'   estimate whose outcome is now known.
#'
#' @details Outcomes come from the most recent budget, which
#'   incorporates revisions and any reclassification since the forecast
#'   was made. Some of the error is therefore definitional rather than
#'   a forecasting miss; the Budget Paper No. 1 notes describe the
#'   breaks.
#'
#' @family historical
#' @export
#' @examples
#' \donttest{
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
#' aggregate(error ~ horizon, data = err, FUN = mean)
#' options(op)
#' }
ab_forecast_errors <- function(series = "underlying_cash_balance",
                               unit = "pct_gdp", table = "cash",
                               sector = "general_government",
                               vintages = NULL, cache = TRUE) {
  v <- vintages %||% ab_vintages(series = series, unit = unit, table = table,
                                 sector = sector, cache = cache)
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
    licence = attr(v, "ab_licence")
  )
}
