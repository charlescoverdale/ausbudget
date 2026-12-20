# Real terms and per cent of GDP

#' Check that a data frame holds AUD figures by financial year
#' @noRd
ab_check_money <- function(x, fun) {
  if (!is.data.frame(x) || !all(c("year", "value") %in% names(x))) {
    cli::cli_abort(
      "{.arg x} must be a data frame with {.field year} and {.field value} columns, such as an ausbudget result."
    )
  }
  if (!is.null(x$unit)) {
    bad <- setdiff(unique(x$unit), "aud_m")
    if (length(bad)) {
      cli::cli_abort(c(
        "{.fn {fun}} converts figures in AUD million, but {.arg x} also holds {.val {bad}}.",
        "i" = "Keep the AUD rows first, for example {.code subset(x, unit == \"aud_m\")}."
      ))
    }
  }
  ok <- grepl("^\\d{4}-\\d{2}$", x$year)
  if (!all(ok)) {
    cli::cli_abort("{.field year} must hold financial years such as {.val 2025-26}.")
  }
  invisible(TRUE)
}

#' Whether a result is in AUD thousand (the Portfolio Budget Statements)
#' @noRd
ab_in_thousands <- function(x) {
  grepl("AUD thousand", attr(x, "ab_title") %||% "", fixed = TRUE)
}

#' One series of an edition's cash table, by year
#' @noRd
ab_cash_series <- function(edition, series, unit) {
  h <- ab_bundle_get("hist")
  k <- h$edition == edition & h$table == "cash" & h$series == series & h$unit == unit
  stats::setNames(h$value[k], h$year[k])
}

#' Nominal GDP by year, as implied by an edition's cash table
#'
#' Receipts and payments are published in AUD million and as a per cent
#' of GDP; their ratio gives the GDP the edition used, including its
#' forecasts. Both are summed so the rounding of the shares (to 0.1)
#' matters less.
#' @return Named numeric vector, AUD million, names are years.
#' @noRd
ab_gdp_by_year <- function(edition) {
  r <- ab_cash_series(edition, "receipts", "aud_m")
  p <- ab_cash_series(edition, "payments", "aud_m")
  rs <- ab_cash_series(edition, "receipts", "pct_gdp")
  ps <- ab_cash_series(edition, "payments", "pct_gdp")
  yrs <- Reduce(intersect, list(names(r), names(p), names(rs), names(ps)))
  g <- (r[yrs] + p[yrs]) / (rs[yrs] + ps[yrs]) * 100
  g[is.finite(g)]
}

#' The consumer price index Treasury uses for real payments growth
#'
#' Historical table 1 publishes payments in AUD million and their real
#' growth, "calculated using the Consumer Price Index as the deflator",
#' so the deflator's growth in each year is nominal growth over real
#' growth. Chained, it gives a price index for every year the table
#' covers, including the edition's forecasts.
#' @return Named numeric vector, 1 in the first year, names are years.
#' @noRd
ab_cpi_by_year <- function(edition) {
  p <- ab_cash_series(edition, "payments", "aud_m")
  g <- ab_cash_series(edition, "payments", "pct_real_growth")
  yrs <- sort(intersect(names(p), names(g)))
  yrs <- yrs[!is.na(p[yrs])]
  if (length(yrs) < 2L) {
    return(stats::setNames(numeric(0), character(0)))
  }
  idx <- stats::setNames(rep(NA_real_, length(yrs)), yrs)
  idx[1L] <- 1
  for (i in seq.int(2L, length(yrs))) {
    consecutive <- ab_fy_start(yrs[i]) == ab_fy_start(yrs[i - 1L]) + 1L
    if (!consecutive || is.na(g[yrs[i]]) || is.na(idx[i - 1L])) break
    idx[i] <- idx[i - 1L] * (p[yrs[i]] / p[yrs[i - 1L]]) / (1 + g[yrs[i]] / 100)
  }
  idx[!is.na(idx)]
}

#' The edition a conversion takes GDP or prices from
#' @noRd
ab_rebase_edition <- function(edition) {
  ed <- ab_bundle_get("editions")
  h <- ab_bundle_get("hist")
  pool <- ed[ed$edition %in% unique(h$edition[h$table == "cash"]), , drop = FALSE]
  ab_resolve_editions(edition, pool, "cash tables")
}

#' Express AUD figures as a per cent of GDP
#'
#' Divides AUD figures by nominal GDP for the same financial year, as
#' the budget papers do. GDP is the one each edition used: by default
#' each row of an ausbudget result is divided by the GDP of the edition
#' it came from (its outcome for past years, its forecast for later
#' ones), so a forecast is expressed against the economy expected at
#' the time.
#'
#' @param x A data frame with `year` (financial years) and `value` in
#'   AUD million, such as the result of [ab_receipts()],
#'   [ab_expenses()], [ab_reconciliation()] or [ab_historical()] (its
#'   `aud_m` rows). [ab_pbs()] results, in AUD thousand, are recognised.
#' @param edition The edition whose GDP to use for every row: an
#'   identifier from [ab_editions()], a year or `"latest"`. Default
#'   `NULL` uses each row's own `edition`, or the latest edition when
#'   `x` has no `edition` column.
#'
#' @return `x` with `value` as a per cent of GDP and `unit` set to
#'   `"pct_gdp"` (added if `x` had no `unit` column). Rows whose year
#'   the edition does not cover are `NA`, with a warning.
#'
#' @details Nominal GDP is not published as a level in the budget
#'   papers. It is recovered from historical table 1, which gives
#'   receipts and payments both in AUD million and as a per cent of
#'   GDP; the shares are rounded to 0.1, so the GDP recovered is
#'   accurate to about 0.2 per cent.
#'
#' @family helpers
#' @export
#' @examples
#' # Health and defence spending as a share of the economy
#' ex <- ab_expenses(c("health", "defence"), editions = "latest")
#' ab_pct_gdp(ex)
#'
#' # Company tax receipts against the GDP the latest MYEFO expects
#' co <- ab_receipts("company_tax", editions = "latest")
#' ab_pct_gdp(co)
ab_pct_gdp <- function(x, edition = NULL) {
  ab_check_money(x, "ab_pct_gdp")
  if (!is.null(edition)) {
    if (length(edition) != 1L) cli::cli_abort("{.arg edition} must be a single edition.")
    eds <- rep(ab_rebase_edition(edition), nrow(x))
  } else if (!is.null(x$edition)) {
    eds <- x$edition
  } else {
    eds <- rep(ab_rebase_edition("latest"), nrow(x))
  }
  gdp <- rep(NA_real_, nrow(x))
  for (e in unique(eds)) {
    k <- eds == e
    g <- tryCatch(ab_gdp_by_year(e), error = function(err) numeric(0))
    gdp[k] <- g[x$year[k]]
  }
  scale <- if (ab_in_thousands(x)) 1000 else 1
  value <- x$value / scale / gdp * 100
  miss <- is.na(gdp) & !is.na(x$value)
  if (any(miss)) {
    cli::cli_warn(c(
      "No GDP held for {sum(miss)} row{?s}; set to {.val NA}.",
      "i" = "Years: {.val {sort(unique(x$year[miss]))}}."
    ))
  }
  x$value <- value
  x$unit <- "pct_gdp"
  attr(x, "ab_title") <- paste0(attr(x, "ab_title") %||% "table", " (per cent of GDP)")
  x
}

#' Express AUD figures in real terms
#'
#' Converts AUD figures to the prices of one financial year with the
#' consumer price index deflator Treasury uses for real growth in the
#' budget papers. The price index comes from one edition, by default
#' the latest, so figures from every edition are deflated alike: actual
#' inflation for years now past, the edition's forecasts beyond.
#'
#' @inheritParams ab_pct_gdp
#' @param base_year Financial year whose prices to express values in,
#'   e.g. `"2025-26"`. Default `NULL` is the latest year the edition
#'   reports as an outcome.
#' @param edition The edition whose price index to use: an identifier
#'   from [ab_editions()], a year or `"latest"` (default).
#'
#' @return `x` with `value` in `base_year` prices and a `prices` column
#'   naming that year. Rows whose year the price index does not cover
#'   are `NA`, with a warning.
#'
#' @details Historical table 1 publishes payments in AUD million and
#'   their real growth, calculated "using the Consumer Price Index as
#'   the deflator". The deflator's growth in each year is nominal
#'   growth over real growth, and chaining it gives a price index from
#'   1971-72 to the end of the forward estimates. Real growth is
#'   rounded to 0.1, so the index carries a rounding error of up to
#'   about 0.05 percentage points for each year between a figure and
#'   the base year.
#'
#' @family helpers
#' @export
#' @examples
#' # Every Budget's estimate of total receipts for its budget year, in
#' # today's prices
#' tr <- ab_receipts("total_receipts", editions = NULL)
#' tr <- subset(tr, type == "budget" & horizon == 0)
#' ab_real(tr)[, c("edition", "year", "value", "prices")]
ab_real <- function(x, base_year = NULL, edition = "latest") {
  ab_check_money(x, "ab_real")
  if (length(edition) != 1L) cli::cli_abort("{.arg edition} must be a single edition.")
  e <- ab_rebase_edition(edition)
  idx <- ab_cpi_by_year(e)
  if (is.null(base_year)) {
    ed <- ab_bundle_get("editions")
    base_year <- ab_fy_label(ab_fy_start(ed$first_estimate[ed$edition == e]) - 1L)
  }
  if (length(base_year) != 1L || !base_year %in% names(idx)) {
    cli::cli_abort(c(
      "{.arg base_year} must be one financial year the price index covers.",
      "i" = "The {e} index runs from {.val {names(idx)[1]}} to {.val {names(idx)[length(idx)]}}."
    ))
  }
  f <- unname(idx[base_year] / idx[x$year])
  miss <- is.na(f) & !is.na(x$value)
  if (any(miss)) {
    cli::cli_warn(c(
      "No price index for {sum(miss)} row{?s}; set to {.val NA}.",
      "i" = "Years: {.val {sort(unique(x$year[miss]))}}."
    ))
  }
  x$value <- x$value * f
  x$prices <- base_year
  attr(x, "ab_title") <- paste0(attr(x, "ab_title") %||% "table", " (", base_year, " prices)")
  x
}
