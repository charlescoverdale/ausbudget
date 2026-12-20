# Forecast bands and edition comparisons

#' How uncertain is the latest forecast? Bands from past errors
#'
#' Puts ranges around one edition's forecasts of a fiscal series, from
#' the errors of past forecasts at the same horizon: the approach
#' Treasury takes for its confidence intervals around the GDP and
#' inflation forecasts in the budget papers. For each horizon the root
#' mean squared error of past Budget (or MYEFO) forecasts gives a band
#' of plus or minus 1.04 errors for 70 per cent and 1.64 for 90 per
#' cent, assuming errors are normal and centred on zero.
#'
#' @inheritParams ab_forecast_errors
#' @param edition The edition whose forecasts to band: an identifier
#'   from [ab_editions()], a year, or `"latest"` (default), `"budget"`
#'   or `"myefo"` for the most recent of that kind. Its past errors come
#'   from editions of the same kind.
#' @param level Coverage of each band, between 0 and 1. Default
#'   `c(0.7, 0.9)`.
#' @param outcome `"first"` (default) scores past forecasts against the
#'   first published outcome, normally the Final Budget Outcome, which
#'   leaves out later reclassifications; `"latest"` against the latest.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `year`,
#'   `horizon`, `forecast`, `errors` (how many past forecasts at that
#'   horizon have an outcome), `rmse`, `bias` (mean past error; the
#'   bands do not adjust for it), `level`, `lower` and `upper`.
#'
#' @details The bundle holds Budgets and MYEFOs from 2017-18, so each
#'   horizon rests on fewer than ten past forecasts, and the longest
#'   horizons on the fewest. The 2020-21 pandemic years produced the
#'   largest misses and dominate the errors. Read the bands as a guide
#'   to the size of past misses, not as probabilities. Bands are `NA`
#'   where fewer than two past errors exist.
#'
#' @family historical
#' @export
#' @examples
#' b <- ab_forecast_bands("underlying_cash_balance", unit = "pct_gdp")
#' b
#'
#' # Net debt bands around the latest Budget
#' ab_forecast_bands("net_debt", unit = "pct_gdp", edition = "budget",
#'   level = 0.9)
ab_forecast_bands <- function(series = "underlying_cash_balance",
                              unit = "pct_gdp", table = NULL,
                              sector = "general_government",
                              edition = "latest", level = c(0.7, 0.9),
                              outcome = c("first", "latest")) {
  outcome <- match.arg(outcome)
  if (!is.numeric(level) || !length(level) || anyNA(level) || any(level <= 0 | level >= 1)) {
    cli::cli_abort("{.arg level} must be numbers between 0 and 1, e.g. {.code c(0.7, 0.9)}.")
  }
  if (length(edition) != 1L) cli::cli_abort("{.arg edition} must be a single edition.")
  v <- ab_vintages(series = series, unit = unit, table = table, sector = sector)
  ed <- ab_bundle_get("editions")
  pool <- ed[ed$edition %in% v$edition, , drop = FALSE]
  e <- ab_resolve_editions(edition, pool, "forecasts of this series")
  type <- ed$type[ed$edition == e]
  fc <- as.data.frame(v)[v$edition == e & v$estimate, c("edition", "year", "horizon", "value")]
  names(fc)[names(fc) == "value"] <- "forecast"
  err <- ab_forecast_errors(vintages = v[v$type == type, ], outcome = outcome)
  err <- err[err$released < ed$released[ed$edition == e], , drop = FALSE]
  stat <- lapply(fc$horizon, function(h) {
    x <- err$error[err$horizon == h & !is.na(err$error)]
    c(errors = length(x),
      rmse = if (length(x) >= 2L) sqrt(mean(x^2)) else NA_real_,
      bias = if (length(x) >= 2L) mean(x) else NA_real_)
  })
  stat <- as.data.frame(do.call(rbind, stat))
  fc <- cbind(fc, stat)
  fc$errors <- as.integer(fc$errors)
  out <- do.call(rbind, lapply(level, function(l) {
    z <- stats::qnorm(0.5 + l / 2)
    data.frame(fc, level = l, lower = fc$forecast - z * fc$rmse,
               upper = fc$forecast + z * fc$rmse)
  }))
  out <- out[order(out$horizon, out$level), , drop = FALSE]
  rownames(out) <- NULL
  new_ab_tbl(
    out,
    title = paste0("Forecast bands: ", series, " (", unit, "), ",
                   ed$label[ed$edition == e], ", from past ", type, " errors"),
    source = attr(v, "ab_source"),
    licence = attr(v, "ab_licence"),
    updated = attr(v, "ab_updated")
  )
}

#' What changed between two editions
#'
#' Lines up two ausbudget results for different editions, such as a
#' Budget and the MYEFO that follows it, and returns each figure before
#' and after with the change. Works on any result whose rows are
#' identified by columns other than the edition, such as those of
#' [ab_historical()], [ab_receipts()], [ab_expenses()] and
#' [ab_economy()].
#'
#' @param before,after Results for one edition each, e.g.
#'   `ab_receipts(editions = "2026-27")` and
#'   `ab_receipts(editions = "myefo-2026-27")`.
#'
#' @return An `ab_tbl` data frame with the identifying columns (such as
#'   `table`, `series`, `unit` and `year`), then `before`, `after` and
#'   `change` (after less before). A figure published in only one of
#'   the two has `NA` for the other.
#'
#' @family helpers
#' @export
#' @examples
#' # How the MYEFO revised the Budget's receipts
#' bud <- ab_receipts(c("company_tax", "gst"), editions = "2026-27")
#' myefo <- ab_receipts(c("company_tax", "gst"), editions = "myefo-2026-27")
#' ab_compare(bud, myefo)
#'
#' # Revisions to the cash table between the last two Budgets
#' ab_compare(ab_historical("cash", "2025-26"), ab_historical("cash", "2026-27"))
ab_compare <- function(before, after) {
  if (!is.data.frame(before) || !is.data.frame(after)) {
    cli::cli_abort("{.arg before} and {.arg after} must be data frames, such as ausbudget results.")
  }
  if (!"value" %in% names(before) || !"value" %in% names(after)) {
    cli::cli_abort("{.arg before} and {.arg after} must have a {.field value} column.")
  }
  meta <- c(
    "edition", "type", "released", "horizon", "estimate", "value", "label",
    "from", "status", "outcome_edition", "source_document", "source_table"
  )
  keys <- setdiff(intersect(names(before), names(after)), meta)
  if (!length(keys)) {
    cli::cli_abort("{.arg before} and {.arg after} share no columns to match rows on.")
  }
  for (nm in c("before", "after")) {
    x <- get(nm)
    if (anyDuplicated(x[, keys, drop = FALSE])) {
      n <- if (!is.null(x$edition)) length(unique(x$edition)) else NA
      cli::cli_abort(c(
        "{.arg {nm}} has more than one row for some {.field {keys}}.",
        "i" = if (isTRUE(n > 1L)) "It holds {n} editions; keep one, e.g. with {.arg editions}." else NULL
      ))
    }
  }
  a <- as.data.frame(before)[, c(keys, "value")]
  b <- as.data.frame(after)[, c(keys, "value")]
  names(a)[names(a) == "value"] <- "before"
  names(b)[names(b) == "value"] <- "after"
  out <- merge(a, b, by = keys, all = TRUE, sort = FALSE)
  out$change <- out$after - out$before
  # Series in the order published, then the other keys, then year
  by <- list()
  if ("series" %in% keys) {
    by$series <- match(out$series, unique(c(before$series, after$series)))
  }
  for (k in setdiff(keys, c("series", "year"))) by[[k]] <- out[[k]]
  if ("year" %in% keys) by$year <- out$year
  out <- out[do.call(order, unname(by)), , drop = FALSE]
  rownames(out) <- NULL
  lab <- function(x) {
    e <- unique(x$edition)
    if (length(e) != 1L) {
      return("before")
    }
    ed <- ab_bundle_get("editions")
    l <- ed$label[ed$edition == e]
    if (length(l)) l else e
  }
  new_ab_tbl(
    out,
    title = paste0("Changes from ", lab(before), " to ", lab(after)),
    source = paste(unique(c(attr(before, "ab_source"), attr(after, "ab_source"))), collapse = " ; "),
    licence = paste(unique(unlist(strsplit(
      c(attr(before, "ab_licence"), attr(after, "ab_licence")), "; ", fixed = TRUE
    ))), collapse = "; "),
    updated = max(c(attr(before, "ab_updated"), attr(after, "ab_updated")))
  )
}
