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
#' Downloads the Department of Finance Monthly Financial Statements
#' for the general government sector and returns them as a tidy long
#' data frame: one row per line item and month. Figures are
#' year-to-date unless `ytd` is `FALSE`. Use them to track the budget
#' during the year, against the monthly profiles published with each
#' budget update.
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
#' @param cache Keep downloaded files in the cache. Default `TRUE`.
#'
#' @return An `ab_tbl` data frame with columns `year` (financial
#'   year), `month`, `period_end` (last day of the month), `ytd`
#'   (`TRUE` for year-to-date figures), `status` (`"actual"`, or the
#'   profile's name, e.g. `"budget profile"`, `"myefo profile"`),
#'   `section` (the heading the line sits under), `series` (snake-case
#'   name), `label` (published label) and `value` in AUD million.
#'   Workbooks reported in AUD billion are converted to million.
#'
#' @family monthly
#' @export
#' @examples
#' \donttest{
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' m <- ab_monthly("aggregates", years = "2025-26")
#' subset(m, series == "underlying_cash_balance")
#' options(op)
#' }
ab_monthly <- function(statement = "aggregates", profile = FALSE,
                       years = NULL, cache = TRUE) {
  pats <- ab_mfs_resources()
  statement <- match.arg(statement, names(pats))
  p <- if (isTRUE(profile)) pats[[statement]]$profile else pats[[statement]]$actual
  if (is.null(p)) {
    cli::cli_abort("Finance publishes no monthly profiles for the {.val {statement}} statement.")
  }
  pkg <- ab_ckan_package(MFS_SLUG)
  res <- ab_ckan_find(pkg, p, exclude = if (isTRUE(profile)) NULL else "monthly profiles|-mp\\.")
  if (is.null(res)) {
    cli::cli_abort("No {.val {statement}} workbook found in the Monthly Financial Statements dataset.",
                   class = "ab_not_published")
  }
  path <- ab_resource_file(res, cache = cache)
  sheets <- readxl::excel_sheets(path)
  fy <- grepl("^\\d{4}-\\d{2}$", sheets)
  sheets <- sort(sheets[fy])
  if (!is.null(years)) {
    want <- as.character(years)
    want[grepl("^\\d{4}$", want)] <- ab_fy_label(as.integer(want[grepl("^\\d{4}$", want)]))
    missing <- setdiff(want, sheets)
    if (length(missing)) {
      cli::cli_warn("No sheet for {.val {missing}}; available from {sheets[1]} to {sheets[length(sheets)]}.")
    }
    sheets <- intersect(sheets, want)
  }
  out <- lapply(sheets, function(s) {
    x <- readxl::read_excel(path, sheet = s, col_names = FALSE,
                            col_types = "text", .name_repair = "minimal")
    m <- as.matrix(x)
    m[is.na(m)] <- ""
    ab_parse_mfs_sheet(m, year = s)
  })
  df <- do.call(rbind, out)
  if (is.null(df)) df <- ab_parse_mfs_sheet(matrix("", 0, 2), year = character(0))
  rownames(df) <- NULL
  new_ab_tbl(
    df,
    title = paste0("Monthly Financial Statements: ", res$name %||% statement),
    source = res$url,
    licence = ab_licence(pkg)
  )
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
  ytd <- grepl("(?i)\\bytd\\b|year to date", h, perl = TRUE) | mnum == 7L
  scale <- ifelse(grepl("\\$b\\b", h), 1000, 1)
  status <- tolower(trimws(sub(paste0("(?i)\\s*\\d{4}\\s*-\\s*\\d{2,4}.*$"), "", h, perl = TRUE)))
  status <- gsub("[*]", "", status)
  status <- gsub("\\s+", " ", trimws(status))
  status[!nzchar(status)] <- "actual"
  y0 <- ab_fy_start(year)
  cal_year <- ifelse(mnum >= 7L, y0, y0 + 1L)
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
      section <- ab_strip_footnotes(
        sub("^.*general government sector\\s*-\\s*", "", lab, ignore.case = TRUE))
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

#' Last day of a calendar month
#' @noRd
ab_month_end <- function(year, month) {
  ny <- ifelse(month == 12L, year + 1L, year)
  nm <- ifelse(month == 12L, 1L, month + 1L)
  as.Date(sprintf("%04d-%02d-01", ny, nm)) - 1L
}
