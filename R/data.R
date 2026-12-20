# The bundled data: accessors and provenance
#
# All exported data functions read `ab_bundle`, a list stored in
# R/sysdata.rda by data-raw/refresh.R. Nothing is downloaded when the
# package is used.

#' One part of the bundled data
#' @noRd
ab_bundle_get <- function(part) {
  b <- get0("ab_bundle", envir = asNamespace("ausbudget"), inherits = FALSE)
  if (is.null(b) || is.null(b[[part]])) {
    cli::cli_abort("The bundled {part} data are missing; reinstall ausbudget.")
  }
  b[[part]]
}

#' The budget registry as bundled (with what each budget published)
#'
#' Falls back to the built-in registry before the first refresh, so the
#' refresh script and the parser tests can run without a bundle.
#' @noRd
ab_runtime_registry <- function() {
  b <- get0("ab_bundle", envir = asNamespace("ausbudget"), inherits = FALSE)
  if (!is.null(b$registry)) {
    return(b$registry)
  }
  r <- ab_budget_registry()
  r$discovered <- FALSE
  r$historical <- !is.na(r$hist_statement)
  r$pbs <- TRUE
  r
}

#' The sources row for one bundled file
#' @noRd
ab_source_row <- function(source, edition) {
  s <- ab_bundle_get("sources")
  hit <- s[s$source == source & s$edition == edition, , drop = FALSE]
  if (nrow(hit) == 0L) {
    return(list(
      url = "https://data.gov.au", licence = NULL, updated = NULL,
      file = edition
    ))
  }
  as.list(hit[1L, , drop = FALSE])
}

#' The sources rows for several editions of one source
#' @noRd
ab_sources_for <- function(source, editions) {
  s <- ab_bundle_get("sources")
  s[s$source == source & s$edition %in% editions, , drop = FALSE]
}

#' What the package holds, and when it was refreshed
#'
#' ausbudget ships the historical tables, economic forecasts and budget
#' statements tables of every Budget, MYEFO and Final Budget Outcome,
#' the Consolidated Financial Statements, the monthly statements and
#' the Portfolio Budget Statements line items with the package, so it
#' works without an internet connection and gives the same answer on
#' every machine. The maintainer refreshes them from data.gov.au and
#' budget.gov.au with `data-raw/refresh.R`. This function lists every
#' file held, with its date, so you can cite exactly which release a
#' number came from.
#'
#' @return An `ab_tbl` data frame with columns `source`
#'   (`"historical"`, `"economy"`, `"statements"`, `"cfs"`, `"monthly"` or
#'   `"pbs"`),
#'   `edition`
#'   (the Budget, MYEFO, Final Budget Outcome, statement or release),
#'   `file` (the resource or document name), `updated` (date the
#'   publisher last updated the file, or the release date for a
#'   budget.gov.au document), `latest` (the most recent year, or month
#'   for the monthly statements), `licence` and `url`. The date of the
#'   last refresh is in the header.
#' @family budgets
#' @export
#' @examples
#' info <- ab_data_info()
#' info[info$source == "monthly", c("edition", "updated", "latest")]
ab_data_info <- function() {
  s <- ab_bundle_get("sources")
  s <- s[, c("source", "edition", "file", "updated", "latest", "licence", "url")]
  rownames(s) <- NULL
  built <- ab_bundle_get("built")
  new_ab_tbl(
    s,
    title = paste0(
      "Data bundled in ausbudget, refreshed on ",
      format(built, "%d %B %Y")
    ),
    source = "https://data.gov.au ; https://budget.gov.au",
    licence = paste(unique(s$licence), collapse = "; "),
    updated = built
  )
}
