# Department of Finance Monthly Financial Statements

#' @noRd
MFS_SLUG <- "australian-government-general-government-sector-monthly-financial-statements-tables-and-data"

#' @noRd
ab_mfs_resources <- function() {
  list(
    aggregates = list(actual = c("^Aggregates - ", "aggregates\\.xlsx"),
                      profile = c("^Aggregates Monthly Profiles", "aggregates-mp")),
    operating = list(actual = c("^Income Statement", "operating-statement\\.xlsx"),
                     profile = c("^Operating Statement Monthly Profiles", "operating-statement-mp")),
    balance_sheet = list(actual = c("^Balance Sheet", "balance-sheet"),
                         profile = NULL),
    cash_flow = list(actual = c("^Cashflow Statement - ", "cashflow-statement\\.xlsx"),
                     profile = c("^Cashflow Statement Monthly Profiles", "cashflow-statement-mp")),
    taxation = list(actual = c("^Notes? 1 and 2 Taxation", "note-1-and-2\\.xlsx"),
                    profile = c("^Notes? 1 and 2 Monthly Profiles", "note-1-and-2-mp")),
    functions = list(actual = c("^Note 3 Function", "note-3-function"),
                     profile = NULL)
  )
}

#' Monthly Financial Statements of the Australian Government
#'
#' Returns the Department of Finance Monthly Financial Statements for
#' the general government sector as a tidy long data frame: one row
#' per line item and month. Figures are year-to-date unless `ytd` is
#' `FALSE`. Use them to track the budget during the year, against the
#' monthly profiles published with each budget update. The statements
#' are bundled with the package; [ab_data_info()] shows the latest
#' month held.
#'
#' @param statement Which statement: `"aggregates"` (default; receipts,
#'   payments, cash and fiscal balances, net debt), `"operating"`,
#'   `"balance_sheet"`, `"cash_flow"`, `"taxation"` (taxation revenue
#'   and receipts by head) or `"functions"` (expenses by function).
#' @param profile If `TRUE`, return the budget's monthly profiles
#'   (the path the budget expected) instead of actuals. Profiles are
#'   published for the aggregates, operating, cash flow and taxation
#'   statements. Months whose profile was not published carry the
#'   actual, as the source does; `status` says which is which.
#' @param years Financial years to return, e.g. `c("2024-25",
#'   "2025-26")` or `2025`. Default `NULL` returns every year (from
#'   2000-01 for the aggregates).
#'
#' @return An `ab_tbl` data frame with columns `year` (financial
#'   year), `month`, `period_end` (last day of the month), `ytd`
#'   (`TRUE` for year-to-date figures), `status` (`"actual"`, or the
#'   profile's name, e.g. `"budget profile"`, `"myefo profile"`),
#'   `section` (the heading the line sits under), `series` (snake-case
#'   name), `label` (published label) and `value` in AUD million.
#'   Workbooks reported in AUD billion are converted to million.
#'   Finance does not publish a June statement; the year's outcome is
#'   in the Final Budget Outcome.
#'
#' @family monthly
#' @export
#' @examples
#' m <- ab_monthly("aggregates", years = "2025-26")
#' subset(m, series == "underlying_cash_balance")
ab_monthly <- function(statement = "aggregates", profile = FALSE,
                       years = NULL) {
  pats <- ab_mfs_resources()
  statement <- match.arg(statement, names(pats))
  profile <- isTRUE(profile)
  if (profile && is.null(pats[[statement]]$profile)) {
    cli::cli_abort("Finance publishes no monthly profiles for the {.val {statement}} statement.")
  }
  m <- ab_bundle_get("mfs")
  d <- m[m$statement == statement & m$profile == profile, , drop = FALSE]
  have <- sort(unique(d$year))
  if (!is.null(years)) {
    want <- as.character(years)
    four <- grepl("^\\d{4}$", want)
    want[four] <- ab_fy_label(as.integer(want[four]))
    missing <- setdiff(want, have)
    if (length(missing)) {
      cli::cli_warn("No {statement} statement for {.val {missing}}; available from {have[1]} to {have[length(have)]}.")
    }
    d <- d[d$year %in% want, , drop = FALSE]
  }
  d <- d[, setdiff(names(d), c("statement", "profile")), drop = FALSE]
  rownames(d) <- NULL
  src <- ab_source_row("monthly", paste0(statement, if (profile) " (profile)" else ""))
  new_ab_tbl(
    d,
    title = paste0("Monthly Financial Statements: ", src$file),
    source = src$url, licence = src$licence, updated = src$updated
  )
}

#' Download and parse one Monthly Financial Statements workbook
#'
#' Used by `ab_build_data()` to refresh the bundled data.
#' @return Data frame with `statement` and `profile` columns added, and
#'   a `source` attribute (one row of the sources table).
#' @noRd
ab_fetch_monthly <- function(statement, profile = FALSE, cache = TRUE) {
  pats <- ab_mfs_resources()
  p <- if (isTRUE(profile)) pats[[statement]]$profile else pats[[statement]]$actual
  if (is.null(p)) return(NULL)
  pkg <- ab_ckan_package(MFS_SLUG)
  res <- ab_ckan_find(pkg, p, exclude = if (isTRUE(profile)) NULL else "monthly profiles|-mp\\.")
  if (is.null(res)) {
    cli::cli_abort("No {.val {statement}} workbook found in the Monthly Financial Statements dataset.",
                   class = "ab_not_published")
  }
  path <- ab_resource_file(res, cache = cache)
  sheets <- readxl::excel_sheets(path)
  sheets <- sort(sheets[grepl("^\\d{4}-\\d{2}$", sheets)])
  out <- lapply(sheets, function(s) {
    x <- readxl::read_excel(path, sheet = s, col_names = FALSE,
                            col_types = "text", .name_repair = "minimal")
    m <- as.matrix(x)
    m[is.na(m)] <- ""
    ab_parse_mfs_sheet(m, year = s)
  })
  df <- do.call(rbind, out)
  if (is.null(df)) df <- ab_parse_mfs_sheet(matrix("", 0, 2), year = character(0))
  df <- cbind(statement = rep(statement, nrow(df)),
              profile = rep(isTRUE(profile), nrow(df)), df,
              stringsAsFactors = FALSE)
  rownames(df) <- NULL
  attr(df, "source") <- ab_source_record(
    "monthly", paste0(statement, if (isTRUE(profile)) " (profile)" else ""),
    res, pkg)
  df
}

#' @noRd
MONTHS <- c("january", "february", "march", "april", "may", "june", "july",
            "august", "september", "october", "november", "december")

#' Parse one financial year's sheet of a Monthly Financial Statements workbook
#'
#' Column headers read "ACTUAL / 2026-2027 / YTD July / $b", either in
#' one cell split by line breaks or (in older sheets) across rows. A
#' row counts as a header row when any cell to the right of the label
#' column mentions a status, a month or a unit. Value columns are the
#' columns whose header names a month.
#' @param m Character matrix of the sheet, `""` for empty cells.
#' @param year Financial year of the sheet, "2026-27".
#' @noRd
ab_parse_mfs_sheet <- function(m, year) {
  empty <- data.frame(year = character(0), month = character(0),
                      period_end = as.Date(character(0)), ytd = logical(0),
                      status = character(0), section = character(0),
                      series = character(0), label = character(0),
                      value = numeric(0), stringsAsFactors = FALSE)
  if (nrow(m) == 0L || ncol(m) < 2L) return(empty)
  hdr_pat <- paste0("(?i)actual|profile|budget|myefo|\\$[mb]\\b|\\b(",
                    paste(MONTHS, collapse = "|"), ")\\b")
  top <- seq_len(min(nrow(m), 15L))
  is_hdr <- vapply(top, function(i) any(grepl(hdr_pat, m[i, -1], perl = TRUE)),
                   logical(1))
  if (!any(is_hdr)) return(empty)
  hdr_rows <- top[is_hdr]
  last_hdr <- max(hdr_rows)
  hdr <- apply(m[hdr_rows, , drop = FALSE], 2, function(v) {
    paste(gsub("[\r\n]+", " ", v[nzchar(v)]), collapse = " ")
  })
  hdr <- gsub("\\s+", " ", trimws(hdr))
  has_month <- grepl(paste0("(?i)\\b(", paste(MONTHS, collapse = "|"), ")\\b"),
                     hdr, perl = TRUE)
  value_cols <- which(has_month)
  value_cols <- value_cols[value_cols > 1L]
  if (length(value_cols) == 0L) return(empty)
  label_cols <- seq_len(min(value_cols) - 1L)

  h <- hdr[value_cols]
  mon <- tolower(regmatches(h, regexpr(paste0("(?i)\\b(", paste(MONTHS, collapse = "|"), ")\\b"), h, perl = TRUE)))
  mnum <- match(mon, MONTHS)
  # Balance sheet columns are stocks "as at" a date, not year to date
  asat <- regmatches(h, regexec("(?i)as at\\s+\\d{1,2}\\s+[a-z]+\\s+(\\d{4})", h, perl = TRUE))
  stock <- lengths(asat) == 2L
  ytd <- !stock & (grepl("(?i)\\bytd\\b|year to date", h, perl = TRUE) | mnum == 7L)
  scale <- ifelse(grepl("\\$b\\b", h), 1000, 1)
  status <- ab_mfs_status(h)
  y0 <- ab_fy_start(year)
  cal_year <- ifelse(mnum >= 7L, y0, y0 + 1L)
  cal_year[stock] <- as.integer(vapply(asat[stock], `[`, character(1), 2L))
  period_end <- ab_month_end(cal_year, mnum)

  body <- seq.int(last_hdr + 1L, length.out = max(0L, nrow(m) - last_hdr))
  rows <- list()
  section <- ""
  for (i in body) {
    lab <- m[i, label_cols]
    lab <- lab[nzchar(trimws(lab))]
    if (length(lab) == 0L) next
    lab <- trimws(lab[length(lab)])
    if (grepl("^(\\([a-z]\\)|\\*|note|source)", lab, ignore.case = TRUE)) next
    v <- suppressWarnings(as.numeric(gsub(",", "", m[i, value_cols])))
    if (all(is.na(v))) {
      # Workbooks that stack two tables repeat a title row; keep the
      # part after "... general government sector - ".
      section <- sub("^.*general government sector\\s*-\\s*", "", lab, ignore.case = TRUE)
      section <- sub("^(tax\\s+)?note\\s+\\d+\\s*-\\s*", "", section, ignore.case = TRUE)
      section <- ab_strip_footnotes(section)
      next
    }
    clean <- ab_strip_footnotes(lab)
    rows[[length(rows) + 1L]] <- data.frame(
      year = year, month = ab_sentence_case(mon), period_end = period_end,
      ytd = ytd, status = status, section = section,
      series = ab_snake(clean), label = clean, value = v * scale,
      stringsAsFactors = FALSE
    )
  }
  if (length(rows) == 0L) return(empty)
  out <- do.call(rbind, rows)
  # The current year's sheet carries columns for months not yet
  # published; drop any month with no values at all.
  key <- paste(out$month, out$status)
  has <- tapply(!is.na(out$value), key, any)
  out <- out[as.logical(has[key]), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Status of a monthly column from its header text
#'
#' Headers carry the status with the year, month and unit, in layouts
#' that changed over time ("ACTUAL 2026-2027 YTD July $b", "Actual YTD
#' July $m", "Actual as at 31 October 2026 $m", "MYEFO profile YTD
#' December 2009 $m"). Everything but the status is removed; a bare
#' header means an actual.
#' @noRd
ab_mfs_status <- function(h) {
  st <- tolower(h)
  st <- sub("\\bas at\\b.*$", "", st)
  st <- gsub("\\$\\s*[mb]\\b", "", st)
  st <- gsub("\\b(ytd|year to date)\\b", "", st)
  st <- gsub(paste0("\\b(", paste(MONTHS, collapse = "|"), ")\\b"), "", st)
  st <- gsub("\\d{4}\\s*-\\s*\\d{2,4}", "", st)
  st <- gsub("\\b\\d{1,4}\\b", "", st)
  st <- gsub("[*^]", "", st)
  st <- gsub("\\s+", " ", trimws(st))
  st <- sub("^revised budget$", "revised budget profile", st)
  st[!nzchar(st)] <- "actual"
  st
}

#' Last day of a calendar month
#' @noRd
ab_month_end <- function(year, month) {
  ny <- ifelse(month == 12L, year + 1L, year)
  nm <- ifelse(month == 12L, 1L, month + 1L)
  as.Date(sprintf("%04d-%02d-01", ny, nm)) - 1L
}
