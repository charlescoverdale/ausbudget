# Comparing two editions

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
