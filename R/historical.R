# Historical Australian Government data (Budget Paper No. 1)

#' Historical Australian Government fiscal data
#'
#' Returns one of the eleven historical tables ("Historical Australian
#' Government Data") as a tidy long data frame, as published in any
#' Budget, Mid-Year Economic and Fiscal Outlook (MYEFO) or Final Budget
#' Outcome (FBO) since 2017-18. The same call works across editions:
#' the tables sit in Budget Paper No. 1 Statement 10 or 11, MYEFO
#' Appendix D or E and FBO Appendix B, and are chosen by what they
#' measure.
#' The tables are bundled with the package, so no internet connection
#' is needed; [ab_data_info()] shows where each came from.
#'
#' @param table Which table: a key from [ab_tables()] such as
#'   `"cash"`, `"net_debt"` or `"accrual"`, or its number (1 to 11).
#' @param edition Which edition: `"latest"` (default, the most recent
#'   release holding the table), `"budget"`, `"myefo"` or `"fbo"` for
#'   the most recent of that kind, an identifier from [ab_editions()]
#'   such as `"2025-26"`, `"myefo-2025-26"` or `"fbo-2024-25"`, or the
#'   year a budget's financial year starts (`2025`).
#'
#' @return An `ab_tbl` data frame, one row per year and series, with
#'   columns:
#'   \describe{
#'     \item{edition}{Edition the figures come from.}
#'     \item{table}{Table key.}
#'     \item{sector}{Institutional sector, `"general_government"`
#'       except in the sector tables.}
#'     \item{series}{Series name, e.g. `"underlying_cash_balance"`.}
#'     \item{unit}{`"aud_m"` (AUD million), `"pct_gdp"` (per cent of
#'       GDP), `"pct_real_growth"` (per cent real growth) or
#'       `"aud_real_per_capita"`.}
#'     \item{year}{Financial year, e.g. `"2024-25"`.}
#'     \item{value}{Numeric value; `NA` where the source marks the
#'       figure as not available, 0 where it marks it as nil.}
#'     \item{prices}{In the `"real_per_capita"` table only: the year
#'       whose dollars the figures are in.}
#'     \item{estimate}{`TRUE` for years the edition reports as
#'       estimates rather than outcomes. A Final Budget Outcome has
#'       none.}
#'   }
#'
#' @details The Final Budget Outcome reports the outcome for the year
#'   just ended, published each September; use it, or the latest
#'   edition, for past years.
#'
#'   The notes to the tables list breaks that affect comparisons over
#'   time. Classification changes have been carried back only to
#'   1998-99, and cash data up to 1997-98 come from a cash accounting
#'   framework, later data from an accrual one. Data before 1976-77 may
#'   not be fully consistent with later years. Debt is valued at
#'   historic cost before 1999-2000 and at market prices from then on,
#'   which affects net debt and net interest payments. The leases
#'   standard (AASB 16) changes net debt and net financial worth from
#'   2019-20. Accrual data start in 1996-97.
#'
#'   The per-person table is in the dollars of the consumer price
#'   index's reference year, which has moved: 2011-12 in most editions,
#'   2024-25 in the 2024-25 Final Budget Outcome, the 2025-26 MYEFO and
#'   the 2026-27 Budget, and 2025-26 since the 2025-26 Final Budget
#'   Outcome. `prices` says which, so check it before comparing editions.
#'
#'   The figures are as published, misprints included. The 2023-24
#'   Budget prints a headline cash balance of -98,904 for 2019-20 where
#'   other editions have -93,868. The data file of the 2021-22 Budget
#'   gives most figures unrounded: receipts for 2022-23 are 22.697056
#'   per cent of GDP there and 22.7 in the budget paper. Other editions
#'   give the rounded figures the papers print, so round a difference
#'   that involves the 2021-22 Budget.
#'
#'   In the cash table, the underlying cash balance excludes net Future
#'   Fund earnings up to 2019-20 and includes them from 2020-21, in
#'   every edition held: it equals receipts less payments less net
#'   Future Fund earnings before, and receipts less payments after.
#'
#'   Tables come from the data.gov.au CSV files where Treasury published
#'   them (2018-19 to 2026-27 Budgets, except the March and October
#'   2022-23 and 2024-25 Budgets) and otherwise from the documents on
#'   budget.gov.au. Where both exist they agree to the published
#'   rounding, and a cell the CSV leaves blank but the document prints
#'   (usually "-", nil) takes the document's figure. Tables 6, 9 and 10
#'   are printed on rotated pages in most PDF documents before 2022 and
#'   are not read from them, so those editions hold eight tables unless
#'   data.gov.au carries the rest ([ab_editions()] gives the count for
#'   each). There was no MYEFO in 2022-23, which had two Budgets.
#'
#' @family historical
#' @export
#' @examples
#' cash <- ab_historical("cash")
#' subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
#'
#' # The outcome for 2024-25, from that year's Final Budget Outcome
#' fbo <- ab_historical("cash", edition = "fbo-2024-25")
#' subset(fbo, year == "2024-25" & unit == "aud_m")
#'
#' # The same table as published in an earlier budget
#' ab_historical("net_debt", edition = "2019-20")
ab_historical <- function(table = "cash", edition = "latest") {
  spec <- ab_match_table(table)
  e <- ab_match_edition(edition, table = spec$key)
  h <- ab_bundle_get("hist")
  df <- h[h$edition == e$edition & h$table == spec$key, , drop = FALSE]
  if (nrow(df) == 0L) {
    tabs <- ab_tables()
    # nolint next: object_usage_linter. `have` is used in the cli message.
    have <- sort(tabs$number[tabs$table %in% unique(h$table[h$edition == e$edition])])
    cli::cli_abort(c(
      "{e$label} is not held with table {spec$number} ({.val {spec$key}}).",
      "i" = "Tables held for this edition: {.val {have}}."
    ), class = "ab_not_published")
  }
  rownames(df) <- NULL
  if (spec$key == "real_per_capita") {
    df <- ab_add_before(df, "prices", e$prices, "estimate")
  }
  src <- ab_sources_for("historical", e$edition)
  new_ab_tbl(
    df,
    title = paste0(e$label, ", historical table ", spec$number, ": ", spec$title),
    source = if (nrow(src)) paste(unique(src$url), collapse = " ; ") else "https://budget.gov.au",
    licence = if (nrow(src)) paste(unique(src$licence), collapse = "; ") else NULL,
    updated = if (nrow(src)) max(src$updated) else NULL
  )
}

#' Download a budget's Budget Paper No. 1 tables and index the
#' historical statement's files by table number
#' @noRd
ab_bp1_files <- function(b, cache = TRUE) {
  key <- paste0("bp1_", b$budget)
  if (!is.null(.ab_env[[key]])) {
    return(.ab_env[[key]])
  }

  pkg <- ab_ckan_package(b$slug)
  res <- ab_ckan_find(pkg, c("paper.?no\\.?\\s*1\\b", "bp1"),
    exclude = "paper.?no\\.?\\s*4|bp4|pbs"
  )
  if (is.null(res)) {
    cli::cli_abort("No Budget Paper No. 1 tables found in {.val {b$slug}}.",
      class = "ab_not_published"
    )
  }
  zip <- ab_resource_file(res, cache = cache)
  exdir <- file.path(tempdir(), "ausbudget", ab_digest(zip))
  if (!dir.exists(exdir)) {
    dir.create(exdir, recursive = TRUE)
    utils::unzip(zip, exdir = exdir)
  }
  csvs <- list.files(exdir,
    pattern = "\\.csv$", recursive = TRUE,
    full.names = TRUE, ignore.case = TRUE
  )
  statement <- b$hist_statement
  if (is.na(statement)) statement <- ab_detect_hist_statement(csvs)
  files <- if (is.na(statement)) character(0) else ab_index_hist_files(csvs, statement)
  attr(files, "statement") <- statement
  attr(files, "record") <- ab_source_record("historical", b$budget, res, pkg)
  attr(files, "source") <- res$url
  attr(files, "licence") <- ab_licence(pkg)
  .ab_env[[key]] <- files
  files
}

#' Map file names to (statement, table) and keep the historical statement
#'
#' File names seen so far: "bp1s11t1.csv" (2018-19), "s10_t1.csv"
#' (2019-20), "S11-T1.csv" and "S11-S10.csv" (2020-21, 2021-22),
#' "Table 11.1.csv" (2023-24) and "CSV_Table 10.1.csv" (2025-26 on).
#' 2021-22 shipped tables 2 to 4 twice ("S11-T2" and "S11-S2"); the
#' "T" copy is preferred.
#' @return Named character vector of paths, names are table numbers.
#' @noRd
ab_index_hist_files <- function(paths, statement) {
  id <- ab_table_ids(paths)
  keep <- !is.na(id$statement) & id$statement == statement
  paths <- paths[keep]
  id <- id[keep, , drop = FALSE]
  o <- order(id$table, id$pref)
  paths <- paths[o]
  tb <- id$table[o]
  dup <- duplicated(tb)
  out <- paths[!dup]
  names(out) <- tb[!dup]
  out
}

#' Statement and table number from Budget Paper No. 1 file names
#' @return Data frame with integer `statement`, `table` and `pref`
#'   (1 for the preferred "T" copy, 2 for an "S" duplicate).
#' @noRd
ab_table_ids <- function(paths) {
  b <- basename(paths)
  m1 <- regmatches(b, regexec("[Tt]able[ _]?(\\d+)\\.(\\d+)", b))
  m2 <- regmatches(b, regexec("[sS](\\d+)[-_ ]?([tTsS])(\\d+)\\b", b))
  st <- rep(NA_integer_, length(b))
  tb <- rep(NA_integer_, length(b))
  pref <- rep(1L, length(b))
  for (i in seq_along(b)) {
    if (length(m1[[i]]) == 3L) {
      st[i] <- as.integer(m1[[i]][2])
      tb[i] <- as.integer(m1[[i]][3])
    } else if (length(m2[[i]]) == 4L) {
      st[i] <- as.integer(m2[[i]][2])
      tb[i] <- as.integer(m2[[i]][4])
      pref[i] <- if (toupper(m2[[i]][3]) == "T") 1L else 2L
    }
  }
  data.frame(statement = st, table = tb, pref = pref)
}

#' Find the historical statement in a budget whose number is unknown
#'
#' "Historical Australian Government Data" is the last statement of
#' Budget Paper No. 1 and the only one with eight or more tables in the
#' data.gov.au files. The header checks in `ab_hist_long()` catch a
#' wrong guess.
#' @noRd
ab_detect_hist_statement <- function(paths) {
  id <- ab_table_ids(paths)
  id <- id[!is.na(id$statement), , drop = FALSE]
  if (nrow(id) == 0L) {
    return(NA_integer_)
  }
  n <- tapply(id$table, id$statement, function(t) length(unique(t)))
  cand <- as.integer(names(n)[n >= 8L])
  if (length(cand) == 0L) NA_integer_ else max(cand)
}

#' Read a published CSV into a character matrix
#'
#' Handles a UTF-8 byte-order mark, Windows-1252 files, ragged rows
#' and quoted titles.
#' @noRd
ab_read_csv_matrix <- function(path) {
  bytes <- readBin(path, "raw", n = file.info(path)$size)
  has_bom <- length(bytes) >= 3L && identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))
  if (has_bom) {
    bytes <- bytes[-(1:3)]
  }
  bytes <- bytes[bytes != as.raw(0)]
  txt <- rawToChar(bytes)
  if (!validUTF8(txt)) {
    # 0x90 is undefined in Windows-1252; the 2015-16 line items use it
    # for an apostrophe
    bytes[bytes == as.raw(0x90)] <- as.raw(0x92)
    txt <- rawToChar(bytes)
    txt <- iconv(txt, from = "windows-1252", to = "UTF-8", sub = "")
  }
  Encoding(txt) <- "UTF-8"
  con <- textConnection(txt)
  on.exit(close(con), add = TRUE)
  fields <- utils::count.fields(con, sep = ",", quote = "\"", blank.lines.skip = TRUE)
  n <- max(fields, na.rm = TRUE)
  x <- utils::read.csv(
    text = txt, header = FALSE, colClasses = "character",
    col.names = paste0("V", seq_len(n)), fill = TRUE,
    na.strings = character(0), quote = "\"",
    comment.char = "", blank.lines.skip = TRUE,
    check.names = FALSE, encoding = "UTF-8"
  )
  m <- as.matrix(x)
  m[is.na(m)] <- ""
  dimnames(m) <- NULL
  m
}

#' Split a historical table into header text, years and value columns
#'
#' Data rows are those whose first cell starts with a financial year
#' ("1970-71", "2026-27 (e)"). Everything above the first data row is
#' header. Columns that are empty in every data row (spacers in the
#' 2025-26 files, trailing commas in 2021-22) are dropped.
#' @noRd
ab_parse_hist_csv <- function(path) {
  ab_parse_hist_matrix(ab_read_csv_matrix(path), basename(path))
}

#' Split a historical table's cells into header, years and values
#' @noRd
ab_parse_hist_matrix <- function(m, file) {
  m[] <- gsub("\u2013|\u2212", "-", m)
  m[] <- gsub("\u00a0", " ", m)
  first <- trimws(m[, 1])
  is_year <- grepl("^\\d{4}\\s*-\\s*\\d{2}", first)
  if (!any(is_year)) {
    cli::cli_abort("No financial-year rows found in {.file {file}}.",
      class = "ab_layout_changed"
    )
  }
  first_data <- which(is_year)[1L]
  header <- m[seq_len(first_data - 1L), , drop = FALSE]
  data <- m[is_year, , drop = FALSE]
  year <- sub("^(\\d{4})\\s*-\\s*(\\d{2}).*$", "\\1-\\2", trimws(data[, 1]))
  vals <- data[, -1, drop = FALSE]
  keep <- apply(vals, 2, function(v) any(nzchar(trimws(v))))
  vals <- vals[, keep, drop = FALSE]
  # Merged cells in some Word tables put a column's figure one cell to
  # the left or right from row to row. When every row has the same
  # number of figures, closing up the gaps realigns them.
  filled <- matrix(nzchar(trimws(vals)), nrow(vals))
  n <- rowSums(filled)
  if (length(n) && all(n == n[1L]) && n[1L] < ncol(vals)) {
    vals <- t(vapply(
      seq_len(nrow(vals)), function(i) vals[i, filled[i, ]],
      character(n[1L])
    ))
    if (n[1L] == 1L) vals <- t(vals)
  }
  list(
    year = year,
    values = vals,
    header = tolower(paste(header[nzchar(trimws(header))], collapse = " ")),
    file = file
  )
}

#' Turn a parsed historical table into the long data frame
#' @noRd
ab_hist_long <- function(parsed, spec, edition, first_estimate) {
  cols <- spec$cols
  nv <- ncol(parsed$values)
  if (nv != nrow(cols)) {
    cli::cli_abort(c(
      "Table {.val {spec$key}} in edition {edition} has {nv} value column{?s}; ausbudget expects {nrow(cols)}.",
      "i" = "The published layout may have changed.",
      "i" = "Please report it at {.url https://github.com/charlescoverdale/ausbudget/issues}."
    ), class = "ab_layout_changed")
  }
  ok <- vapply(spec$check, function(p) grepl(p, parsed$header, perl = TRUE), logical(1))
  if (nzchar(parsed$header) && !all(ok)) {
    cli::cli_abort(c(
      "File {.file {parsed$file}} does not look like table {.val {spec$key}}.",
      "i" = "Its header does not mention {.val {spec$check[!ok]}}."
    ), class = "ab_layout_changed")
  }
  if (anyDuplicated(parsed$year)) {
    cli::cli_abort("Table {.val {spec$key}} in edition {edition} repeats a year.",
      class = "ab_layout_changed"
    )
  }
  ny <- length(parsed$year)
  est_from <- ab_fy_start(first_estimate)
  df <- data.frame(
    edition = edition,
    table = spec$key,
    sector = rep(cols$sector, each = ny),
    series = rep(cols$series, each = ny),
    unit = rep(cols$unit, each = ny),
    year = rep(parsed$year, times = nv),
    value = ab_parse_number(as.vector(parsed$values)),
    estimate = rep(ab_fy_start(parsed$year) >= est_from, times = nv),
    stringsAsFactors = FALSE
  )
  rownames(df) <- NULL
  df
}
