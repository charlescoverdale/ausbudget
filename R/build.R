# Refreshing the bundled data from data.gov.au (maintainer use)
#
# None of this runs when the package is used: the exported functions
# read `ab_bundle` (R/sysdata.rda). data-raw/refresh.R calls
# ab_build_data() and writes a new bundle when anything has changed.

#' Stop unless the packages needed to refresh the data are installed
#' @noRd
ab_require_builder <- function() {
  need <- c("httr2", "jsonlite", "readxl")
  miss <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss)) {
    cli::cli_abort("Refreshing the data needs {.pkg {miss}}.")
  }
  invisible(TRUE)
}

#' One row of the sources table for a downloaded resource
#' @noRd
ab_source_record <- function(source, edition, res, pkg, latest = NA_character_) {
  stamp <- res$last_modified %||% res$created %||% NA_character_
  data.frame(
    source = source,
    edition = edition,
    file = trimws(res$name %||% basename(res$url)),
    updated = as.Date(substr(stamp, 1L, 10L)),
    latest = latest,
    licence = ab_licence(pkg),
    url = res$url,
    stringsAsFactors = FALSE
  )
}

#' Additional Estimates releases: the registry plus any newer year
#'
#' The Portfolio Additional Estimates Statements datasets follow one
#' naming pattern, so a release after this version is found by trying
#' the next years' names.
#' @noRd
ab_paes_pool <- function() {
  r <- ab_paes_registry()
  last <- max(ab_fy_start(r$year))
  now <- as.integer(format(Sys.Date(), "%Y"))
  for (y in seq.int(last + 1L, length.out = max(0L, now - last))) {
    slug <- sprintf("portfolio-additional-estimates-statements-paes-%s-tables-and-data",
                    ab_fy_label(y))
    found <- tryCatch({
      ab_ckan_package(slug)
      TRUE
    }, ab_not_published = function(e) FALSE, ab_unavailable = function(e) FALSE)
    if (found) {
      r <- rbind(r, data.frame(year = ab_fy_label(y), slug = slug,
                               stringsAsFactors = FALSE))
    }
  }
  r
}

#' Download and parse everything the package bundles
#'
#' @param cache Keep downloads in the cache between refreshes.
#' @return A list with `registry`, `hist`, `mfs`, `pbs`, `sources` and
#'   `built`, the shape of `ab_bundle`.
#' @noRd
ab_build_data <- function(cache = TRUE) {
  ab_require_builder()
  reg <- ab_budget_pool(discover = TRUE)
  reg$historical <- FALSE
  reg$pbs <- FALSE
  hist <- list()
  pbs <- list()
  src <- list()
  skip <- function(e) NULL

  for (i in seq_len(nrow(reg))) {
    b <- reg[i, , drop = FALSE]
    cli::cli_progress_step("Budget {b$budget}")
    files <- tryCatch(ab_bp1_files(b, cache = cache), ab_not_published = skip)
    if (length(files) > 0L) {
      b$hist_statement <- attr(files, "statement")
      if (is.na(b$first_estimate)) {
        b$first_estimate <- ab_fy_label(ab_fy_start(b$budget) - 1L)
      }
      got <- list()
      for (k in names(ab_table_registry())) {
        spec <- ab_match_table(k)
        path <- files[as.character(spec$number)]
        if (is.na(path)) next
        got[[k]] <- tryCatch(
          ab_hist_long(ab_parse_hist_csv(path), spec, b),
          ab_layout_changed = function(e) {
            cli::cli_warn(c("Skipped table {spec$number} of {b$label}.",
                            "x" = conditionMessage(e)))
            NULL
          }
        )
      }
      got <- got[!vapply(got, is.null, logical(1))]
      if (length(got)) {
        d <- do.call(rbind, got)
        rownames(d) <- NULL
        hist[[b$budget]] <- d
        reg$historical[i] <- TRUE
        reg$hist_statement[i] <- b$hist_statement
        reg$first_estimate[i] <- b$first_estimate
        rec <- attr(files, "record")
        rec$latest <- max(d$year[!d$estimate])
        src[[length(src) + 1L]] <- rec
      }
    }
    p <- tryCatch(ab_fetch_pbs(b$budget, b$slug, "budget", cache = cache),
                  ab_not_published = skip)
    if (!is.null(p) && nrow(p) > 0L) {
      rec <- attr(p, "source")
      rec$latest <- max(p$year)
      attr(p, "source") <- NULL
      pbs[[paste(b$budget, "budget")]] <- p
      reg$pbs[i] <- TRUE
      src[[length(src) + 1L]] <- rec
    }
  }

  paes <- ab_paes_pool()
  for (i in seq_len(nrow(paes))) {
    cli::cli_progress_step("Additional Estimates {paes$year[i]}")
    p <- tryCatch(ab_fetch_pbs(paes$year[i], paes$slug[i], "additional", cache = cache),
                  ab_not_published = skip)
    if (!is.null(p) && nrow(p) > 0L) {
      rec <- attr(p, "source")
      rec$latest <- max(p$year)
      attr(p, "source") <- NULL
      pbs[[paste(paes$year[i], "additional")]] <- p
      src[[length(src) + 1L]] <- rec
    }
  }

  mfs <- list()
  for (st in names(ab_mfs_resources())) {
    for (prof in c(FALSE, TRUE)) {
      cli::cli_progress_step("Monthly statements: {st}{if (prof) ' (profile)' else ''}")
      d <- ab_fetch_monthly(st, profile = prof, cache = cache)
      if (is.null(d) || nrow(d) == 0L) next
      rec <- attr(d, "source")
      attr(d, "source") <- NULL
      act <- d$status == "actual" & !is.na(d$value)
      rec$latest <- if (prof) max(d$year) else format(max(d$period_end[act]), "%B %Y")
      mfs[[length(mfs) + 1L]] <- d
      src[[length(src) + 1L]] <- rec
    }
  }

  bind <- function(x) {
    out <- do.call(rbind, unname(x))
    rownames(out) <- NULL
    out
  }
  list(
    registry = reg,
    hist = bind(hist),
    mfs = bind(mfs),
    pbs = bind(pbs),
    sources = bind(src),
    built = Sys.Date()
  )
}

#' Describe what changed between two bundles
#' @return Character vector, one line per change; empty when the data
#'   are identical (the build date is ignored).
#' @noRd
ab_bundle_diff <- function(old, new) {
  if (is.null(old)) return("Initial build of the bundled data.")
  out <- character(0)
  added <- setdiff(new$registry$budget, old$registry$budget)
  if (length(added)) out <- c(out, paste("New budget:", added))
  by_key <- function(x, key) split(x, x[[key]], drop = TRUE)
  cmp <- function(o, n, what) {
    lines <- character(0)
    for (k in union(names(o), names(n))) {
      a <- o[[k]]
      b <- n[[k]]
      if (is.null(a)) {
        lines <- c(lines, sprintf("%s %s: added (%d rows)", what, k, nrow(b)))
      } else if (is.null(b)) {
        lines <- c(lines, sprintf("%s %s: removed", what, k))
      } else {
        rownames(a) <- NULL
        rownames(b) <- NULL
        if (!identical(a, b)) {
          lines <- c(lines, sprintf("%s %s: changed (%d rows, was %d)", what, k,
                                    nrow(b), nrow(a)))
        }
      }
    }
    lines
  }
  out <- c(out, cmp(by_key(old$hist, "budget"), by_key(new$hist, "budget"),
                    "Historical tables, budget"))
  mkey <- function(x) {
    x$key <- paste0(x$statement, ifelse(x$profile, " (profile)", ""))
    by_key(x, "key")
  }
  out <- c(out, cmp(mkey(old$mfs), mkey(new$mfs), "Monthly statements,"))
  pkey <- function(x) {
    x$key <- paste(x$budget, x$stage)
    by_key(x, "key")
  }
  out <- c(out, cmp(pkey(old$pbs), pkey(new$pbs), "PBS line items,"))
  latest <- function(s) {
    x <- s$latest
    names(x) <- paste(s$source, s$edition)
    x
  }
  lo <- latest(old$sources)
  ln <- latest(new$sources)
  moved <- intersect(names(lo), names(ln))
  moved <- moved[lo[moved] != ln[moved]]
  if (length(moved)) {
    out <- c(out, sprintf("Latest period, %s: %s -> %s", moved, lo[moved], ln[moved]))
  }
  out
}
