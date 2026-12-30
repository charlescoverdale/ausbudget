# Refreshing the bundled data from data.gov.au (maintainer use)
#
# None of this runs when the package is used: the exported functions
# read `ab_bundle` (R/sysdata.rda). data-raw/refresh.R calls
# ab_build_data() and writes a new bundle when anything has changed.

#' Stop unless the packages needed to refresh the data are installed
#' @noRd
ab_require_builder <- function() {
  need <- c("httr2", "jsonlite", "readxl", "xml2", "pdftools")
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
    slug <- sprintf(
      "portfolio-additional-estimates-statements-paes-%s-tables-and-data",
      ab_fy_label(y)
    )
    found <- tryCatch(
      {
        ab_ckan_package(slug)
        TRUE
      },
      ab_not_published = function(e) FALSE,
      ab_unavailable = function(e) FALSE
    )
    if (found) {
      r <- rbind(r, data.frame(
        year = ab_fy_label(y), slug = slug,
        stringsAsFactors = FALSE
      ))
    }
  }
  r
}

#' Download and parse everything the package bundles
#'
#' @param cache Keep downloads in the cache between refreshes.
#' @return A list with `registry`, `editions`, `hist`, `economy`,
#'   `statements`, `cfs`, `mfs`, `pbs`, `sources` and `built`, the shape of
#'   `ab_bundle`.
#' @noRd
ab_build_data <- function(cache = TRUE, old = NULL) {
  ab_require_builder()
  reg <- ab_budget_pool(discover = TRUE)
  reg$historical <- FALSE
  reg$pbs <- FALSE
  hist <- list()
  pbs <- list()
  src <- list()
  skip <- function(e) NULL
  # When data.gov.au cannot be reached, keep what the current bundle
  # holds from it, so budget.gov.au can still be refreshed.
  carried <- new.env(parent = emptyenv())
  carried$down <- character(0)
  unavailable <- function(what) {
    function(e) {
      carried$down <- c(carried$down, what)
      structure(list(), class = "ab_carry")
    }
  }
  carry_src <- function(source, edition) {
    s <- old$sources
    if (is.null(s)) {
      return(NULL)
    }
    s[s$source == source & s$edition == edition & grepl("data\\.gov\\.au", s$url), , drop = FALSE]
  }

  for (i in seq_len(nrow(reg))) {
    b <- reg[i, , drop = FALSE]
    cli::cli_progress_step("Budget {b$budget}")
    files <- tryCatch(ab_bp1_files(b, cache = cache),
      ab_not_published = skip,
      ab_unavailable = unavailable(paste("Budget", b$budget, "tables"))
    )
    if (inherits(files, "ab_carry")) {
      h <- old$hist
      key <- if ("edition" %in% names(h)) "edition" else "budget"
      d <- h[h[[key]] == b$budget, , drop = FALSE]
      names(d)[names(d) == "budget"] <- "edition"
      if (nrow(d)) {
        hist[[b$budget]] <- d
        j <- match(b$budget, old$registry$budget)
        reg$historical[i] <- TRUE
        reg$hist_statement[i] <- old$registry$hist_statement[j]
        reg$first_estimate[i] <- old$registry$first_estimate[j]
        src[[length(src) + 1L]] <- carry_src("historical", b$budget)
      }
      files <- character(0)
    }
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
          ab_hist_long(ab_parse_hist_csv(path), spec, b$budget, b$first_estimate),
          ab_layout_changed = function(e) {
            cli::cli_warn(c("Skipped table {spec$number} of {b$label}.",
              "x" = conditionMessage(e)
            ))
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
      ab_not_published = skip,
      ab_unavailable = unavailable(paste("PBS", b$budget))
    )
    if (inherits(p, "ab_carry")) {
      p <- old$pbs[old$pbs$budget == b$budget & old$pbs$stage == "budget", , drop = FALSE]
      if (nrow(p)) {
        pbs[[paste(b$budget, "budget")]] <- p
        reg$pbs[i] <- TRUE
        src[[length(src) + 1L]] <- carry_src("pbs", paste(b$budget, "budget"))
      }
      p <- NULL
    }
    if (!is.null(p) && nrow(p) > 0L) {
      rec <- attr(p, "source")
      rec$latest <- max(p$year)
      attr(p, "source") <- NULL
      pbs[[paste(b$budget, "budget")]] <- p
      reg$pbs[i] <- TRUE
      src[[length(src) + 1L]] <- rec
    }
  }

  # Budgets, MYEFOs and Final Budget Outcomes from budget.gov.au: every
  # table of a MYEFO or Final Budget Outcome, and for a budget the
  # tables data.gov.au does not carry. The CSV figures are kept where
  # both exist, since they carry more decimal places.
  docs <- ab_doc_pool(discover = TRUE)
  docs$first_estimate <- ab_edition_first_estimate(docs$edition, docs$type, docs$year)
  docs$tables <- 0L
  docs$licence <- NA_character_
  docs$prices <- NA_character_
  parsed_docs <- list()
  for (i in seq_len(nrow(docs))) {
    d <- docs[i, , drop = FALSE]
    cli::cli_progress_step("{d$label} (budget.gov.au)")
    path <- tryCatch(ab_doc_fetch(d, cache = cache), ab_unavailable = function(e) {
      cli::cli_warn(c("Could not download {d$label}.", "x" = conditionMessage(e)))
      NULL
    })
    if (is.null(path)) next
    docs$licence[i] <- ab_doc_licence(path, d$released)
    docs$prices[i] <- ab_doc_price_year(path)
    tabs <- ab_doc_tables(path)
    parsed_docs[[d$edition]] <- tabs
    have <- unique(hist[[d$edition]]$table)
    fe <- if (d$edition %in% reg$budget && !is.na(reg$first_estimate[reg$budget == d$edition])) {
      reg$first_estimate[reg$budget == d$edition]
    } else {
      d$first_estimate
    }
    found <- ab_doc_hist(tabs, basename(d$url))
    got <- list()
    for (k in setdiff(names(found), have)) {
      got[[k]] <- tryCatch(
        ab_hist_long(found[[k]], ab_match_table(k), d$edition, fe),
        ab_layout_changed = function(e) {
          cli::cli_warn(c("Skipped table {k} of {d$label}.", "x" = conditionMessage(e)))
          NULL
        }
      )
    }
    got <- got[!vapply(got, is.null, logical(1))]
    # Where data.gov.au's CSV leaves a cell blank that the document
    # prints (usually "-", nil), take the document's figure.
    if (length(have)) {
      hist[[d$edition]] <- ab_fill_from_doc(hist[[d$edition]], found[intersect(names(found), have)],
                                            d$edition, fe)
    }
    docs$tables[i] <- length(unique(c(have, names(got))))
    if (!length(got)) next
    add <- do.call(rbind, got)
    rownames(add) <- NULL
    hist[[d$edition]] <- rbind(hist[[d$edition]], add)
    if (d$edition %in% reg$budget) {
      j <- match(d$edition, reg$budget)
      reg$historical[j] <- TRUE
      if (is.na(reg$first_estimate[j])) reg$first_estimate[j] <- fe
    }
    src[[length(src) + 1L]] <- data.frame(
      source = "historical", edition = d$edition, file = basename(d$url),
      updated = d$released, latest = max(add$year[!add$estimate]),
      licence = docs$licence[i], url = d$url,
      stringsAsFactors = FALSE
    )
  }
  # a document that could not be downloaded keeps its price year
  if (!is.null(old$editions$prices)) {
    k <- is.na(docs$prices)
    docs$prices[k] <- old$editions$prices[match(docs$edition[k], old$editions$edition)]
  }
  docs$released[match(reg$budget, docs$edition, nomatch = 0L)] <-
    reg$released[reg$budget %in% docs$edition]

  # Economic forecasts (Budget Statements 1 and 2, MYEFO Parts 1 and 2)
  econ <- list()
  for (i in which(docs$type != "fbo" & docs$edition %in% names(parsed_docs))) {
    d <- docs[i, , drop = FALSE]
    e <- ab_doc_econ(
      parsed_docs[[d$edition]], d$edition, d$type, d$year,
      d$first_estimate
    )
    if (is.null(e) || nrow(e) == 0L) next
    econ[[d$edition]] <- e
    src[[length(src) + 1L]] <- data.frame(
      source = "economy", edition = d$edition, file = basename(d$url),
      updated = d$released, latest = max(e$year),
      licence = docs$licence[i], url = d$url,
      stringsAsFactors = FALSE
    )
  }

  # Budget statements: the reconciliation of the underlying cash
  # balance, receipts by head of revenue and expenses by function
  stat <- list()
  for (i in which(docs$type != "fbo" & docs$edition %in% names(parsed_docs))) {
    d <- docs[i, , drop = FALSE]
    s <- ab_doc_statements(parsed_docs[[d$edition]], d$edition)
    if (is.null(s) || nrow(s) == 0L) next
    stat[[d$edition]] <- s
    src[[length(src) + 1L]] <- data.frame(
      source = "statements", edition = d$edition, file = basename(d$url),
      updated = d$released, latest = max(s$year),
      licence = docs$licence[i], url = d$url,
      stringsAsFactors = FALSE
    )
  }

  paes <- ab_paes_pool()
  for (i in seq_len(nrow(paes))) {
    cli::cli_progress_step("Additional Estimates {paes$year[i]}")
    p <- tryCatch(ab_fetch_pbs(paes$year[i], paes$slug[i], "additional", cache = cache),
      ab_not_published = skip,
      ab_unavailable = unavailable(paste("PAES", paes$year[i]))
    )
    if (inherits(p, "ab_carry")) {
      p <- old$pbs[old$pbs$budget == paes$year[i] & old$pbs$stage == "additional", , drop = FALSE]
      if (nrow(p)) {
        pbs[[paste(paes$year[i], "additional")]] <- p
        src[[length(src) + 1L]] <- carry_src("pbs", paste(paes$year[i], "additional"))
      }
      p <- NULL
    }
    if (!is.null(p) && nrow(p) > 0L) {
      rec <- attr(p, "source")
      rec$latest <- max(p$year)
      attr(p, "source") <- NULL
      pbs[[paste(paes$year[i], "additional")]] <- p
      src[[length(src) + 1L]] <- rec
    }
  }

  early <- ab_pbs_early_registry()
  for (i in seq_len(nrow(early))) {
    id <- early$budget[i]
    cli::cli_progress_step("PBS {id}")
    p <- tryCatch(ab_fetch_pbs(id, early$slug[i], "budget", cache = cache),
      ab_not_published = skip,
      ab_unavailable = unavailable(paste("PBS", id))
    )
    if (inherits(p, "ab_carry")) {
      p <- old$pbs[old$pbs$budget == id & old$pbs$stage == "budget", , drop = FALSE]
      if (nrow(p)) {
        pbs[[paste(id, "budget")]] <- p
        src[[length(src) + 1L]] <- carry_src("pbs", paste(id, "budget"))
      }
      p <- NULL
    }
    if (!is.null(p) && nrow(p) > 0L) {
      rec <- attr(p, "source")
      rec$latest <- max(p$year)
      attr(p, "source") <- NULL
      pbs[[paste(id, "budget")]] <- p
      src[[length(src) + 1L]] <- rec
    }
  }

  mfs <- list()
  for (st in names(ab_mfs_resources())) {
    for (prof in c(FALSE, TRUE)) {
      cli::cli_progress_step("Monthly statements: {st}{if (prof) ' (profile)' else ''}")
      d <- tryCatch(ab_fetch_monthly(st, profile = prof, cache = cache),
        ab_unavailable = unavailable(paste("Monthly statements", st))
      )
      if (inherits(d, "ab_carry")) {
        d <- old$mfs[old$mfs$statement == st & old$mfs$profile == prof, , drop = FALSE]
        if (nrow(d)) {
          mfs[[length(mfs) + 1L]] <- d
          src[[length(src) + 1L]] <- carry_src(
            "monthly", paste0(st, if (prof) " (profile)" else "")
          )
        }
        next
      }
      if (is.null(d) || nrow(d) == 0L) next
      rec <- attr(d, "source")
      attr(d, "source") <- NULL
      act <- d$status == "actual" & !is.na(d$value)
      rec$latest <- if (prof) max(d$year) else format(max(d$period_end[act]), "%B %Y")
      mfs[[length(mfs) + 1L]] <- d
      src[[length(src) + 1L]] <- rec
    }
  }

  cli::cli_progress_step("Consolidated Financial Statements")
  cfs <- tryCatch(ab_fetch_cfs(cache = cache),
    ab_not_published = skip,
    ab_unavailable = unavailable("Consolidated Financial Statements")
  )
  if (inherits(cfs, "ab_carry")) {
    cfs <- old$cfs
    if (!is.null(cfs)) {
      src[[length(src) + 1L]] <- carry_src("cfs", "Consolidated Financial Statements")
    }
  } else if (!is.null(cfs)) {
    src[[length(src) + 1L]] <- attr(cfs, "source")
    attr(cfs, "source") <- NULL
  }

  bind <- function(x) {
    out <- do.call(rbind, unname(x))
    rownames(out) <- NULL
    out
  }
  held <- docs$tables > 0L | docs$edition %in% names(econ)
  editions <- docs[held, c(
    "edition", "type", "year", "label", "released",
    "first_estimate", "tables", "prices"
  )]
  csv_only <- setdiff(names(hist), editions$edition)
  if (length(csv_only)) {
    b <- reg[match(csv_only, reg$budget), , drop = FALSE]
    editions <- rbind(editions, data.frame(
      edition = b$budget, type = "budget", year = substr(b$budget, 1L, 7L),
      label = b$label, released = b$released, first_estimate = b$first_estimate,
      tables = vapply(csv_only, function(e) length(unique(hist[[e]]$table)), integer(1)),
      prices = NA_character_,
      stringsAsFactors = FALSE
    ))
  }
  editions <- editions[order(editions$released), , drop = FALSE]
  rownames(editions) <- NULL
  down <- carried$down
  if (length(down)) {
    cli::cli_warn(c(
      "data.gov.au was unavailable; kept the bundled copy of {length(down)} part{?s}.",
      "i" = "{down}"
    ))
  }
  list(
    registry = reg,
    editions = editions,
    hist = bind(hist),
    economy = bind(econ),
    statements = bind(stat),
    cfs = cfs,
    mfs = ab_correct_profiles(bind(mfs)),
    pbs = bind(pbs),
    sources = bind(src),
    built = Sys.Date()
  )
}

#' Tables missing from an edition that should have them
#'
#' A table whose caption or layout changes is skipped, and a skipped
#' table looks the same as one that was never published. Every Budget
#' and MYEFO publishes both forecast tables, the reconciliation and the
#' receipts table, every Budget the expenses table, and every edition
#' the eleven historical tables and the price year of the per-person
#' one. Known gaps are the three historical tables that ten PDF
#' documents before 2022 print on rotated pages.
#' @return Character vector, one line per gap.
#' @noRd
ab_bundle_gaps <- function(b) {
  e <- b$editions
  main <- e$edition[e$type != "fbo"]
  rotated <- c(
    "2017-18", "myefo-2017-18", "2018-19", "fbo-2017-18", "2019-20",
    "fbo-2018-19", "myefo-2019-20", "2020-21", "myefo-2020-21", "myefo-2021-22"
  )
  gap <- function(what, key, d, ids) {
    miss <- setdiff(ids, d$edition[d$table == key])
    if (length(miss)) paste0(what, " ", key, ": not held for ", paste(miss, collapse = ", "))
  }
  sideways <- c("accrual", "sector_cash", "sector_accrual")
  p <- e$edition[is.na(e$prices)]
  c(
    unlist(lapply(names(ab_table_registry()), function(k) {
      gap("Historical table", k, b$hist, if (k %in% sideways) setdiff(e$edition, rotated) else e$edition)
    })),
    gap("Forecast table", "domestic", b$economy, main),
    gap("Forecast table", "parameters", b$economy, main),
    gap("Budget statement", "reconciliation", b$statements, main),
    gap("Budget statement", "receipts", b$statements, main),
    gap("Budget statement", "expenses", b$statements, e$edition[e$type == "budget"]),
    if (length(p)) paste("Price year of the per-person table: not found for", paste(p, collapse = ", "))
  )
}

#' Describe what changed between two bundles
#' @return Character vector, one line per change; empty when the data
#'   are identical (the build date is ignored).
#' @noRd
ab_bundle_diff <- function(old, new) {
  if (is.null(old)) {
    return("Initial build of the bundled data.")
  }
  out <- character(0)
  added <- setdiff(new$registry$budget, old$registry$budget)
  if (length(added)) out <- c(out, paste("New budget:", added))
  added <- setdiff(new$editions$edition, old$editions$edition)
  if (length(added) && !is.null(old$editions)) {
    out <- c(out, paste("New edition:", added))
  }
  editions_changed <- !is.null(old$editions) &&
    !isTRUE(all.equal(old$editions, new$editions, check.attributes = FALSE))
  if (editions_changed) {
    out <- c(out, "Editions list: changed")
  }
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
          lines <- c(lines, sprintf(
            "%s %s: changed (%d rows, was %d)", what, k,
            nrow(b), nrow(a)
          ))
        }
      }
    }
    lines
  }
  hkey <- function(x) by_key(x, if ("edition" %in% names(x)) "edition" else "budget")
  out <- c(out, cmp(hkey(old$hist), hkey(new$hist), "Historical tables, edition"))
  if (!is.null(old$economy)) {
    out <- c(out, cmp(
      by_key(old$economy, "edition"), by_key(new$economy, "edition"),
      "Economic forecasts, edition"
    ))
  } else if (!is.null(new$economy)) {
    out <- c(out, sprintf("Economic forecasts: added (%d rows)", nrow(new$economy)))
  }
  skey <- function(x) {
    if (is.null(x)) {
      return(list())
    }
    x$key <- paste0(x$edition, " (", x$table, ")")
    by_key(x, "key")
  }
  out <- c(out, cmp(skey(old$statements), skey(new$statements), "Budget statements, edition"))
  ckey <- function(x) {
    if (is.null(x)) {
      return(list())
    }
    by_key(x, "statement")
  }
  out <- c(out, cmp(ckey(old$cfs), ckey(new$cfs), "Consolidated Financial Statements,"))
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
  # Provenance alone (a corrected licence or a moved file)
  prov <- function(s) {
    s <- s[, intersect(c("source", "edition", "file", "licence", "url"), names(s))]
    s <- s[do.call(order, unname(as.list(s))), ]
    rownames(s) <- NULL
    s
  }
  if (!identical(prov(old$sources), prov(new$sources))) {
    out <- c(out, "Source details: changed")
  }
  out
}

#' Fill blank CSV cells from the same edition's document
#' @noRd
ab_fill_from_doc <- function(csv, found, edition, first_estimate) {
  if (!length(found)) {
    return(csv)
  }
  key <- c("table", "sector", "series", "unit", "year")
  for (k in names(found)) {
    doc <- tryCatch(ab_hist_long(found[[k]], ab_match_table(k), edition, first_estimate),
      ab_layout_changed = function(e) NULL
    )
    if (is.null(doc)) next
    blank <- which(csv$table == k & is.na(csv$value))
    if (!length(blank)) next
    m <- match(do.call(paste, csv[blank, key]), do.call(paste, doc[, key]))
    ok <- !is.na(m) & !is.na(doc$value[m])
    csv$value[blank[ok]] <- doc$value[m[ok]]
  }
  csv
}
