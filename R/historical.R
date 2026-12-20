# Historical Australian Government data (Budget Paper No. 1)

#' Historical Australian Government fiscal data
#'
#' Downloads one of the eleven historical tables from Budget Paper No.
#' 1 ("Historical Australian Government Data") and returns it as a
#' tidy long data frame. The same call works across budgets: the
#' statement moved between Statement 10 and Statement 11 and the
#' published files changed layout four times, but the table is chosen
#' by what it measures.
#'
#' @param table Which table: a key from [ab_tables()] such as
#'   `"cash"`, `"net_debt"` or `"accrual"`, or its number (1 to 11).
#' @param budget Which budget's edition of the table: `"latest"`
#'   (default), a budget identifier from [ab_budgets()] such as
#'   `"2025-26"`, or the year its financial year starts (`2025`).
#' @param cache Keep downloaded files in the cache (see
#'   [ab_cache_info()]). Default `TRUE`.
#'
#' @return An `ab_tbl` data frame, one row per year and series, with
#'   columns:
#'   \describe{
#'     \item{budget}{Budget edition the figures come from.}
#'     \item{table}{Table key.}
#'     \item{sector}{Institutional sector, `"general_government"`
#'       except in the sector tables.}
#'     \item{series}{Series name, e.g. `"underlying_cash_balance"`.}
#'     \item{unit}{`"aud_m"` (AUD million), `"pct_gdp"` (per cent of
#'       GDP), `"pct_real_growth"` (per cent real growth) or
#'       `"aud_real_per_capita"`.}
#'     \item{year}{Financial year, e.g. `"2024-25"`.}
#'     \item{value}{Numeric value; `NA` where the source marks the
#'       figure as not available.}
#'     \item{estimate}{`TRUE` for years the budget reports as estimates
#'       rather than outcomes.}
#'   }
#'
#' @details Budget Paper No. 1 notes that series are affected by
#'   changes in accounting standards and classification over time:
#'   cash data before 1999-00 are on a different basis, and accrual
#'   data start in 1996-97. Read the notes to the statement before
#'   comparing across those breaks. The October 2022-23 and March
#'   2022-23 Budgets and the 2024-25 Budget did not publish these
#'   tables on data.gov.au.
#'
#' @family historical
#' @export
#' @examples
#' \donttest{
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' cash <- ab_historical("cash")
#' subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
#' options(op)
#' }
ab_historical <- function(table = "cash", budget = "latest", cache = TRUE) {
  spec <- ab_match_table(table)
  b <- ab_match_budget(budget, historical = TRUE)
  out <- tryCatch(ab_historical_one(spec, b, cache), ab_not_published = function(e) e)
  if (!inherits(out, "condition")) return(out)
  # A budget found on data.gov.au after this version of ausbudget was
  # released may not carry the historical tables (2024-25 did not).
  # For "latest", fall back to the newest budget known to have them.
  if (identical(tolower(as.character(budget)), "latest") && isTRUE(b$discovered)) {
    prev <- ab_match_budget("latest", historical = TRUE, discover = FALSE)
    cli::cli_inform(c(
      "i" = "{b$label} has no machine-readable historical tables yet; using {prev$label}."
    ))
    return(ab_historical_one(spec, prev, cache))
  }
  stop(out)
}

#' @noRd
ab_historical_one <- function(spec, b, cache) {
  files <- ab_bp1_files(b, cache = cache)
  if (length(files) == 0L) {
    cli::cli_abort("{b$label} did not publish the historical tables in machine-readable form.",
                   class = "ab_not_published")
  }
  path <- files[as.character(spec$number)]
  if (is.na(path)) {
    cli::cli_abort(c(
      "{b$label} did not publish table {spec$number} ({.val {spec$key}}) in machine-readable form.",
      "i" = "Tables available for this budget: {.val {sort(as.integer(names(files)))}}."
    ), class = "ab_not_published")
  }
  parsed <- ab_parse_hist_csv(path)
  df <- ab_hist_long(parsed, spec, b)
  new_ab_tbl(
    df,
    title = paste0(b$label, ", Budget Paper No. 1, Table ",
                   attr(files, "statement"), ".", spec$number, ": ", spec$title),
    source = attr(files, "source"),
    licence = attr(files, "licence")
  )
}

#' Download a budget's Budget Paper No. 1 tables and index the
#' historical statement's files by table number
#' @noRd
ab_bp1_files <- function(b, cache = TRUE) {
  key <- paste0("bp1_", b$budget)
  if (!is.null(.ab_env[[key]])) return(.ab_env[[key]])

  pkg <- ab_ckan_package(b$slug)
  res <- ab_ckan_find(pkg, c("paper.?no\\.?\\s*1\\b", "bp1"),
                      exclude = "paper.?no\\.?\\s*4|bp4|pbs")
  if (is.null(res)) {
    cli::cli_abort("No Budget Paper No. 1 tables found in {.val {b$slug}}.",
                   class = "ab_not_published")
  }
  zip <- ab_resource_file(res, cache = cache)
  exdir <- file.path(tempdir(), "ausbudget", ab_digest(zip))
  if (!dir.exists(exdir)) {
    dir.create(exdir, recursive = TRUE)
    utils::unzip(zip, exdir = exdir)
  }
  csvs <- list.files(exdir, pattern = "\\.csv$", recursive = TRUE,
                     full.names = TRUE, ignore.case = TRUE)
  statement <- b$hist_statement
  if (is.na(statement)) statement <- ab_detect_hist_statement(csvs)
  files <- if (is.na(statement)) character(0) else ab_index_hist_files(csvs, statement)
  attr(files, "statement") <- statement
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
  if (nrow(id) == 0L) return(NA_integer_)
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
  if (length(bytes) >= 3L &&
      identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) {
    bytes <- bytes[-(1:3)]
  }
  bytes <- bytes[bytes != as.raw(0)]
  txt <- rawToChar(bytes)
  if (!validUTF8(txt)) {
    txt <- iconv(txt, from = "windows-1252", to = "UTF-8", sub = "")
  }
  Encoding(txt) <- "UTF-8"
  con <- textConnection(txt)
  on.exit(close(con), add = TRUE)
  n <- max(utils::count.fields(con, sep = ",", quote = "\"",
                               blank.lines.skip = TRUE), na.rm = TRUE)
  x <- utils::read.csv(text = txt, header = FALSE, colClasses = "character",
                       col.names = paste0("V", seq_len(n)), fill = TRUE,
                       na.strings = character(0), quote = "\"",
                       comment.char = "", blank.lines.skip = TRUE,
                       check.names = FALSE, encoding = "UTF-8")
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
  m <- ab_read_csv_matrix(path)
  first <- trimws(m[, 1])
  is_year <- grepl("^\\d{4}\\s*-\\s*\\d{2}", first)
  if (!any(is_year)) {
    cli::cli_abort("No financial-year rows found in {.file {basename(path)}}.")
  }
  first_data <- which(is_year)[1L]
  header <- m[seq_len(first_data - 1L), , drop = FALSE]
  data <- m[is_year, , drop = FALSE]
  year <- sub("^(\\d{4})\\s*-\\s*(\\d{2}).*$", "\\1-\\2", trimws(data[, 1]))
  vals <- data[, -1, drop = FALSE]
  keep <- apply(vals, 2, function(v) any(nzchar(trimws(v))))
  list(
    year = year,
    values = vals[, keep, drop = FALSE],
    header = tolower(paste(header[nzchar(header)], collapse = " ")),
    file = basename(path)
  )
}

#' Turn a parsed historical table into the long data frame
#' @noRd
ab_hist_long <- function(parsed, spec, b) {
  cols <- spec$cols
  nv <- ncol(parsed$values)
  if (nv != nrow(cols)) {
    cli::cli_abort(c(
      "Table {.val {spec$key}} in Budget {b$budget} has {nv} value column{?s}; ausbudget expects {nrow(cols)}.",
      "i" = "The published layout may have changed. Please report it at {.url https://github.com/charlescoverdale/ausbudget/issues}."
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
    cli::cli_abort("Table {.val {spec$key}} in Budget {b$budget} repeats a year.",
                   class = "ab_layout_changed")
  }
  ny <- length(parsed$year)
  est_from <- ab_fy_start(b$first_estimate)
  df <- data.frame(
    budget = b$budget,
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
