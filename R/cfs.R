# Consolidated Financial Statements (Department of Finance)

#' @noRd
CFS_SLUG <- "australian-government-consolidated-financial-statements-tables-and-data"

#' Parse one sheet of the Consolidated Financial Statements workbook
#'
#' @param m Character matrix of the sheet, blanks as "".
#' @param statement `"income"`, `"balance"` or `"cash"`.
#' @return A data frame with `statement`, `sector`, `series`, `label`,
#'   `year` and `value`. A line whose label is used under two headings
#'   with different figures is named by its heading.
#' @noRd
ab_parse_cfs_sheet <- function(m, statement) {
  is_year <- matrix(grepl("^\\d{4}$", m), nrow(m))
  yrow <- which(rowSums(is_year) >= 2L)[1L]
  if (is.na(yrow)) {
    cli::cli_abort("No year row in the {statement} sheet.", class = "ab_layout_changed")
  }
  ycols <- which(is_year[yrow, ])
  # Sector names sit in the rows above the years, over the first column
  # of each block.
  head <- apply(m[seq_len(yrow - 1L), , drop = FALSE], 2L, function(x) {
    trimws(paste(x[nzchar(x)], collapse = " "))
  })
  sector_at <- character(ncol(m))
  cur <- NA_character_
  for (j in seq_len(ncol(m))) {
    if (nzchar(head[j])) cur <- head[j]
    sector_at[j] <- cur
  }
  sector <- ab_snake(sector_at[ycols])
  if (!all(sector %in% c("general_government", "australian_government"))) {
    cli::cli_abort("Unexpected sectors {.val {unique(sector)}} in the {statement} sheet.",
      class = "ab_layout_changed"
    )
  }
  year <- ab_fy_label(as.integer(m[yrow, ycols]) - 1L)
  lab <- trimws(m[, 1L])
  out <- list()
  section <- NA_character_
  pending <- ""
  i <- yrow + 1L
  while (i <= nrow(m)) {
    l <- trimws(paste(pending, lab[i]))
    vals <- m[i, ycols]
    has <- any(nzchar(vals) & vals != "$m")
    if (grepl("^\\([a-z]\\)", lab[i])) break
    if (!nzchar(l)) {
      i <- i + 1L
      next
    }
    if (!has) {
      nxt <- if (i < nrow(m)) lab[i + 1L] else ""
      if (grepl("^[a-z]", nxt) && !grepl("^(less|plus) ", nxt)) {
        pending <- l
      } else {
        section <- l
        pending <- ""
      }
      i <- i + 1L
      next
    }
    pending <- ""
    clean <- ab_strip_footnotes(gsub("\\(\\s*[a-z]\\s*\\)$", "", l))
    out[[length(out) + 1L]] <- data.frame(
      statement = statement, sector = sector, section = section,
      label = clean, year = year, occ = i,
      value = round(ab_parse_number(vals), 3),
      stringsAsFactors = FALSE
    )
    i <- i + 1L
  }
  d <- do.call(rbind, out)
  bare <- function(x) ab_snake(sub("^(less|plus) ", "", x))
  d$series <- bare(d$label)
  # A line printed twice with the same figures (the net operating
  # balance opens the fiscal balance calculation) is kept once; a label
  # used in two sections with different figures, or a bare "Other", is
  # named by its section.
  occ <- unique(d[, c("occ", "series")])
  for (s in unique(occ$series[duplicated(occ$series)])) {
    ids <- occ$occ[occ$series == s]
    vals <- lapply(ids, function(o) d$value[d$occ == o])
    if (all(vapply(vals[-1L], identical, logical(1), vals[[1L]]))) {
      d <- d[!(d$series == s & d$occ != ids[1L]), , drop = FALSE]
    } else {
      k <- d$series == s
      d$series[k] <- paste0(bare(d$section[k]), "_", s)
    }
  }
  k <- d$series == "other"
  d$series[k] <- paste0(bare(d$section[k]), "_other")
  d[, c("statement", "sector", "series", "label", "year", "value")]
}

#' Download and parse the Consolidated Financial Statements
#' @noRd
ab_fetch_cfs <- function(cache = TRUE) {
  pkg <- ab_ckan_package(CFS_SLUG)
  res <- ab_ckan_find(pkg, c("historical", "\\.xlsx"))
  if (is.null(res)) {
    cli::cli_abort("No workbook found in the Consolidated Financial Statements dataset.",
      class = "ab_not_published"
    )
  }
  path <- ab_resource_file(res, cache = cache)
  sheets <- readxl::excel_sheets(path)
  want <- c(income = "income", balance = "balance", cash = "cash flow")
  out <- list()
  for (k in names(want)) {
    s <- sheets[grepl(want[[k]], sheets, ignore.case = TRUE)][1L]
    if (is.na(s)) {
      cli::cli_abort("No {k} sheet in the Consolidated Financial Statements workbook.",
        class = "ab_layout_changed"
      )
    }
    x <- readxl::read_excel(path,
      sheet = s, col_names = FALSE,
      col_types = "text", .name_repair = "minimal"
    )
    m <- as.matrix(x)
    m[is.na(m)] <- ""
    out[[k]] <- ab_parse_cfs_sheet(m, k)
  }
  d <- do.call(rbind, unname(out))
  rownames(d) <- NULL
  rec <- ab_source_record("cfs", "Consolidated Financial Statements", res, pkg)
  rec$latest <- max(d$year)
  attr(d, "source") <- rec
  d
}

#' Audited outcomes: the Consolidated Financial Statements
#'
#' Returns the Australian Government's Consolidated Financial
#' Statements, the audited accounts the Department of Finance publishes
#' each year after the Final Budget Outcome, as a series from 2007-08:
#' the operating statement (revenue, expenses, the net operating and
#' fiscal balances), the balance sheet (assets, liabilities, net worth)
#' and the cash flow statement, for the general government sector and
#' the whole of the Australian Government.
#'
#' @param statement `"income"` (default) for the operating statement,
#'   `"balance"` for the balance sheet or `"cash"` for the cash flow
#'   statement.
#' @param sector `"general_government"` (default) or
#'   `"australian_government"` (all sectors, consolidated).
#' @param series Series to keep, e.g. `"total_revenue"` or
#'   `"net_operating_balance"`. Default `NULL` keeps all.
#'
#' @return An `ab_tbl` data frame, in AUD million, with columns
#'   `statement`, `sector`, `series`, `label`, `year` (the financial
#'   year ended 30 June; for the balance sheet, the position at its
#'   end), `unit` (`"aud_m"`) and `value`. Series appear in the order of the statement. A
#'   label printed under two headings with different figures, such as
#'   "Other financing" in the cash flow statement, is named after its
#'   heading (`net_cash_received_other_financing`).
#'
#' @details The statements are prepared under the Australian
#'   Accounting Standards and the Government Finance Statistics
#'   framework, audited by the Australian National Audit Office. They
#'   are the final word on an outcome, a few months after the Final
#'   Budget Outcome. Their cash surplus is not the underlying cash
#'   balance of the budget papers (which excludes net Future Fund
#'   earnings up to 2019-20 and is defined slightly differently); the
#'   net operating balance and fiscal balance are comparable with the
#'   accrual table of [ab_historical()]. Line items have changed over
#'   time, as the workbook's notes record: for example leases replace
#'   other borrowings from 2019-20.
#'
#' @family historical
#' @export
#' @examples
#' fs <- ab_financial_statements("income", series = "net_operating_balance")
#' fs
#'
#' # Net worth of the whole of government
#' bs <- ab_financial_statements("balance", sector = "australian_government",
#'   series = "net_worth")
#' tail(bs)
ab_financial_statements <- function(statement = c("income", "balance", "cash"),
                                    sector = c("general_government", "australian_government"),
                                    series = NULL) {
  statement <- match.arg(statement)
  sector <- match.arg(sector)
  d <- ab_bundle_get("cfs")
  d <- d[d$statement == statement & d$sector == sector, , drop = FALSE]
  if (!is.null(series)) {
    if (!is.character(series) || anyNA(series) || !length(series)) {
      cli::cli_abort("{.arg series} must be a character vector of series names.")
    }
    bad <- setdiff(series, d$series)
    if (length(bad)) {
      cli::cli_abort(c(
        "Unknown series {.val {bad}} in the {statement} statement.",
        "i" = "Available: {.val {unique(d$series)}}."
      ))
    }
    d <- d[d$series %in% series, , drop = FALSE]
  }
  rownames(d) <- NULL
  d <- ab_add_before(d, "unit", "aud_m", "value")
  src <- ab_sources_for("cfs", "Consolidated Financial Statements")
  title <- c(
    income = "operating statement", balance = "balance sheet",
    cash = "cash flow statement"
  )[[statement]]
  new_ab_tbl(
    d,
    title = paste0(
      "Consolidated Financial Statements, ", title, ", ",
      if (sector == "general_government") "general government" else "Australian Government"
    ),
    source = if (nrow(src)) src$url[1L] else "https://data.gov.au",
    licence = if (nrow(src)) src$licence[1L] else NULL,
    updated = if (nrow(src)) src$updated[1L] else NULL
  )
}
