# Forecast bands and edition comparisons

#' How uncertain is the latest forecast? Bands from past errors
#'
#' Puts ranges around one edition's forecasts of a fiscal series, from
#' the errors of past forecasts at the same horizon. For each horizon
#' the root mean squared error of past Budget (or MYEFO) forecasts gives
#' a band of plus or minus 1.04 errors for 70 per cent and 1.64 for 90
#' per cent, assuming errors are normal and centred on zero. Only
#' outcomes published by the day the edition came out are used, so the
#' bands of an old edition are the ones that could have been drawn then.
#'
#' @inheritParams ab_forecast_errors
#' @param edition The edition whose forecasts to band: an identifier
#'   from [ab_editions()], a year, or `"latest"` (default), `"budget"`
#'   or `"myefo"` for the most recent of that kind. Its past errors come
#'   from editions of the same kind.
#' @param level Nominal coverage of each band, between 0 and 1. Default
#'   `c(0.7, 0.9)`.
#' @param outcome `"first"` (default) scores past forecasts against the
#'   first published outcome, normally the Final Budget Outcome, which
#'   leaves out later reclassifications; `"latest"` against the latest.
#'
#' @return An `ab_tbl` data frame with columns `edition`, `year`,
#'   `horizon`, `unit`, `forecast`, `errors` (how many past forecasts at
#'   that horizon had an outcome by the edition's release), `rmse`, `bias` (mean past error; the
#'   bands do not adjust for it), `level`, `lower` and `upper`.
#'
#' @details Each Budget publishes Treasury's own 70 and 90 per cent
#'   confidence intervals for real and nominal GDP, receipts, payments
#'   and the underlying cash balance, in the statement on forecasting
#'   performance and sensitivity analysis (Statement 8 in 2026-27). They
#'   use the errors of Budgets back to the late 1990s. Cite those where
#'   they cover what you need. This function is for the series, horizons
#'   and MYEFOs they leave out.
#'
#'   It has far less to go on: the package holds Budgets and MYEFOs from
#'   2017-18, so each horizon rests on fewer than ten past forecasts,
#'   and the longest horizons on the fewest. The pandemic years produced
#'   the largest misses and dominate the errors. Read the bands as a
#'   guide to the size of past misses, not as probabilities. So few
#'   errors also make the bands too narrow: even if the errors were
#'   normal, a 90 per cent band would hold the outcome about 84 per cent
#'   of the time with five past errors, and 87 per cent with nine. Bands
#'   are `NA` where fewer than two past errors exist.
#'
#'   The per-person series are in the dollars of a year that moves, so
#'   past errors and the forecast are often in different prices; they
#'   are not accepted here.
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
  if (identical(unit, "aud_real_per_capita")) {
    cli::cli_abort("Bands are not available for {.val {unit}}: past errors are in the prices of other years.")
  }
  v <- ab_vintages(series = series, unit = unit, table = table, sector = sector)
  ed <- ab_bundle_get("editions")
  pool <- ed[ed$edition %in% v$edition, , drop = FALSE]
  e <- ab_resolve_editions(edition, pool, "forecasts of this series")
  type <- ed$type[ed$edition == e]
  fc <- as.data.frame(v)[v$edition == e & v$estimate, c("edition", "year", "horizon", "unit", "value")]
  names(fc)[names(fc) == "value"] <- "forecast"
  day <- ed$released[ed$edition == e]
  past <- v[v$type == type & v$released < day, ]
  err <- ab_score(past, attr(v, "ab_series"), outcome, as_of = day)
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
#' and after with the change. Works on any result with one row for each
#' combination of its identifying columns, such as those of
#' [ab_historical()], [ab_receipts()], [ab_expenses()] and
#' [ab_economy()]. Add up [ab_pbs()] line items first, since their
#' wording changes from one release to the next (see the last example).
#'
#' @param before,after Results for one edition each, e.g.
#'   `ab_receipts(editions = "2026-27")` and
#'   `ab_receipts(editions = "myefo-2026-27")`.
#'
#' @return An `ab_tbl` data frame with the identifying columns (such as
#'   `table`, `series`, `unit` and `year`), then `before`, `after` and
#'   `change` (after less before). A figure published in only one of
#'   the two has `NA` for the other. It is an error if no row of one
#'   matches a row of the other, if the two are in different prices (one
#'   from [ab_real()] and one not, say), or if only one has a `unit`
#'   column.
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
#'
#' # Program expenses by department, added up from the line items
#' total <- function(budget) {
#'   p <- subset(ab_pbs(budget), !component & year == "2026-27")
#'   aggregate(value ~ entity + unit + year, data = p, FUN = sum)
#' }
#' ab_compare(total("2025-26"), total("2026-27"))
ab_compare <- function(before, after) {
  if (!is.data.frame(before) || !is.data.frame(after)) {
    cli::cli_abort("{.arg before} and {.arg after} must be data frames, such as ausbudget results.")
  }
  if (!"value" %in% names(before) || !"value" %in% names(after)) {
    cli::cli_abort("{.arg before} and {.arg after} must have a {.field value} column.")
  }
  meta <- c(
    "edition", "type", "released", "horizon", "estimate", "value", "label",
    "from", "status", "outcome_edition", "source_document", "source_table",
    "budget", "stage", "basis", "nfp"
  )
  # A table with no `prices` column is in the prices of each year.
  pr <- lapply(list(before[["prices"]], after[["prices"]]), function(p) {
    if (is.null(p)) "each year's own" else unique(as.character(p))
  })
  if (!setequal(pr[[1L]], pr[[2L]])) {
    per_person <- "aud_real_per_capita" %in% c(before[["unit"]], after[["unit"]])
    cli::cli_abort(c(
      "{.arg before} is in {pr[[1L]]} prices and {.arg after} in {pr[[2L]]} prices.",
      "i" = if (per_person) {
        "The per-person table moves to the prices of a later year from time to time."
      } else {
        "Give both to {.fn ab_real} with the same {.arg base_year}, or neither."
      }
    ))
  }
  if (is.null(before[["unit"]]) != is.null(after[["unit"]])) {
    cli::cli_abort(c(
      "Only one of {.arg before} and {.arg after} says what unit its figures are in.",
      "i" = "Keep the {.field unit} column in both, for example when adding rows up."
    ))
  }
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
        "i" = if (isTRUE(n > 1L)) {
          "It holds {n} editions; keep one, e.g. with {.arg editions}."
        } else {
          "Add the rows up first, e.g. with {.fn aggregate}."
        }
      ))
    }
  }
  a <- as.data.frame(before)[, c(keys, "value")]
  b <- as.data.frame(after)[, c(keys, "value")]
  names(a)[names(a) == "value"] <- "before"
  names(b)[names(b) == "value"] <- "after"
  if (!any(do.call(paste, c(a[keys], sep = "\r")) %in% do.call(paste, c(b[keys], sep = "\r")))) {
    cli::cli_abort(c(
      "No row of {.arg before} matches a row of {.arg after}.",
      "i" = "Rows are matched on {.field {keys}}."
    ))
  }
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
  lab <- function(x, other) {
    e <- unique(x$edition)
    if (length(e) != 1L) {
      return(other)
    }
    ed <- ab_bundle_get("editions")
    l <- ed$label[ed$edition == e]
    if (length(l)) l else e
  }
  upd <- c(attr(before, "ab_updated"), attr(after, "ab_updated"))
  # rows added up with aggregate() no longer say where they came from
  both <- function(name, sep) {
    v <- c(attr(before, name), attr(after, name))
    if (length(v)) paste(unique(unlist(strsplit(v, sep, fixed = TRUE))), collapse = sep)
  }
  new_ab_tbl(
    out,
    title = paste0("Changes from ", lab(before, "before"), " to ", lab(after, "after")),
    source = both("ab_source", " ; "),
    licence = both("ab_licence", "; "),
    updated = if (length(upd)) max(upd) else NULL
  )
}
