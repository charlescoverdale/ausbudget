# Department of Finance Monthly Financial Statements

#' @noRd
MFS_SLUG <- "australian-government-general-government-sector-monthly-financial-statements-tables-and-data"

#' @noRd
ab_mfs_resources <- function() {
  list(
    aggregates = list(
      actual = c("^Aggregates - ", "aggregates\\.xlsx"),
      profile = c("^Aggregates Monthly Profiles", "aggregates-mp")
    ),
    operating = list(
      actual = c("^Income Statement", "operating-statement\\.xlsx"),
      profile = c("^Operating Statement Monthly Profiles", "operating-statement-mp")
    ),
    balance_sheet = list(
      actual = c("^Balance Sheet", "balance-sheet"),
      profile = NULL
    ),
    cash_flow = list(
      actual = c("^Cashflow Statement - ", "cashflow-statement\\.xlsx"),
      profile = c("^Cashflow Statement Monthly Profiles", "cashflow-statement-mp")
    ),
    taxation = list(
      actual = c("^Notes? 1 and 2 Taxation", "note-1-and-2\\.xlsx"),
      profile = c("^Notes? 1 and 2 Monthly Profiles", "note-1-and-2-mp")
    ),
    functions = list(
      actual = c("^Note 3 Function", "note-3-function"),
      profile = NULL
    )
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
#'   actual; `status` says which is which.
#' @param years Financial years to return, e.g. `c("2024-25",
#'   "2025-26")` or `2025`. Default `NULL` returns every year (from
#'   2000-01 for the aggregates).
#'
#' @return An `ab_tbl` data frame with columns `year` (financial
#'   year), `month`, `period_end` (last day of the month), `ytd`
#'   (`TRUE` for year-to-date figures), `status` (`"actual"`, or the
#'   profile's name, e.g. `"budget profile"`, `"myefo profile"`),
#'   `section` (the heading the line sits under), `series` (snake-case
#'   name), `label` (published label), `unit` (`"aud_m"`) and `value`.
#'   Workbooks reported in AUD billion are converted to million.
#'   Finance does not publish a June statement; the year's outcome is
#'   in the Final Budget Outcome.
#'
#' @details A line keeps one `series` name over the years where only its
#'   wording changed; `label` holds the wording of the day. Some lines
#'   that read alike measure different things, and have different names:
#'   `underlying_cash_receipts` and `underlying_cash_payments` (2011-12
#'   and 2012-13) are not `receipts` and `payments`.
#'
#'   The statements to 2006-07 leave the GST out of revenue, and the
#'   grants that pass it to the states out of expenses. The lines this
#'   affects end in `_excl_gst` for those years: `revenue_excl_gst` and
#'   `expenses_excl_gst` in the aggregates, the totals of the operating
#'   and functions statements, indirect tax, and general purpose
#'   inter-government transactions. Expenses to May were AUD 204 billion
#'   in 2006-07 without the GST and AUD 253 billion in 2007-08 with it.
#'   Lines found only in those years, such as `income`, leave it out
#'   too, and `gst` in the operating statement is 0, as printed.
#'
#'   The accounting basis changed in the same year. The source puts
#'   revenue, expenses and net assets on the basis of accounting
#'   standard AAS 31 to 2004-05 and of the Australian equivalents to
#'   international standards in 2005-06 and 2006-07, and the 2007-08
#'   operating statement and balance sheet on that of government finance
#'   statistics. Lines that keep their name, such as `total_assets` and
#'   `depreciation_and_amortisation`, can jump for that reason.
#'
#'   Two lines of the 2006-07 operating statement are printed twice in
#'   the source and appear twice here.
#'
#'   In 2022-23, which had two Budgets, `status` says which one a
#'   profile belongs to: `"march budget profile"` or `"october budget
#'   profile"`.
#'
#'   Four slips in Finance's profile workbooks are put right here. The
#'   aggregates for July 2025, marked actual, are the month less the
#'   whole of 2024-25: receipts of minus AUD 658 billion. In the 2015-16
#'   tax profile, July to September, company, superannuation fund,
#'   resource rent and fringe benefits tax stand under each other's
#'   names. The petroleum resource rent tax for September 2013 includes
#'   the minerals one. Months marked actual now hold the figure in the
#'   actual statement, and August and September 2015 the profile that
#'   Finance printed in its statements of the time. For July and August
#'   2013 the petroleum line holds both resource rent taxes, and is named
#'   `resource_rent_taxes` here as in the actual statement. The budget
#'   profile for October 2013 seems to do the same (AUD 1,552 million,
#'   against 1,152 million for November), and is left as it is.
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
  ab_check_flag(profile, "profile")
  if (profile && is.null(pats[[statement]]$profile)) {
    cli::cli_abort("Finance publishes no monthly profiles for the {.val {statement}} statement.")
  }
  m <- ab_bundle_get("mfs")
  d <- m[m$statement == statement & m$profile == profile, , drop = FALSE]
  have <- sort(unique(d$year))
  if (!is.null(years)) {
    want <- as.character(years)
    if (!length(want) || !all(grepl("^\\d{4}(-\\d{2})?$", want))) {
      cli::cli_abort("{.arg years} must be financial years such as {.val 2025-26}, or their first year.")
    }
    four <- grepl("^\\d{4}$", want)
    want[four] <- ab_fy_label(as.integer(want[four]))
    missing <- setdiff(want, have)
    if (length(missing)) {
      cli::cli_warn("No {statement} statement for {.val {missing}}; available from {have[1]} to {have[length(have)]}.")
    }
    d <- d[d$year %in% want, , drop = FALSE]
  }
  d <- d[, setdiff(names(d), c("statement", "profile")), drop = FALSE]
  d <- ab_add_before(d, "unit", "aud_m", "value")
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
  if (is.null(p)) {
    return(NULL)
  }
  pkg <- ab_ckan_package(MFS_SLUG)
  res <- ab_ckan_find(pkg, p, exclude = if (isTRUE(profile)) NULL else "monthly profiles|-mp\\.")
  if (is.null(res)) {
    cli::cli_abort("No {.val {statement}} workbook found in the Monthly Financial Statements dataset.",
      class = "ab_not_published"
    )
  }
  df <- ab_read_monthly(ab_resource_file(res, cache = cache), statement)
  df <- cbind(
    statement = rep(statement, nrow(df)),
    profile = rep(isTRUE(profile), nrow(df)), df,
    stringsAsFactors = FALSE
  )
  rownames(df) <- NULL
  attr(df, "source") <- ab_source_record(
    "monthly", paste0(statement, if (isTRUE(profile)) " (profile)" else ""),
    res, pkg
  )
  df
}

#' Put right the slips in Finance's profile workbooks
#'
#' In August and September 2015 four tax lines stand under each other's
#' names. The figures below are the "Budget profile" column of Note 1 in
#' the statements for July and August 2015 and for September 2015
#' (finance.gov.au). A month marked actual takes the figure in the actual
#' statement where the two differ by more than AUD 100 million, which is
#' more than rounding, or where the profile leaves it blank. In July and
#' August 2013 the petroleum line holds the minerals tax too, and the
#' actual statement has only the two together, so the line takes that name.
#' @param m The monthly statements, profiles and actuals together.
#' @noRd
ab_correct_profiles <- function(m) {
  if (is.null(m)) {
    return(m)
  }
  taxes <- c(
    "company_tax", "superannuation_fund_taxes", "resource_rent_taxes",
    "fringe_benefits_tax"
  )
  printed <- list(
    August = c(9979, 2127, 401, 1061), September = c(13516, 2113, 401, 1056)
  )
  for (month in names(printed)) {
    i <- which(m$statement == "taxation" & m$profile & m$year == "2015-16" &
      m$month == month & m$status != "actual" & m$series %in% taxes)
    m$value[i] <- printed[[month]][match(m$series[i], taxes)]
  }

  key <- paste(m$statement, m$period_end, m$ytd, m$section, m$series, sep = "|")
  actual <- which(!m$profile & m$status == "actual")
  # Two lines printed twice in 2006-07 cannot be told apart.
  actual <- actual[!key[actual] %in% key[actual][duplicated(key[actual])]]
  i <- which(m$profile & m$status == "actual" & key %in% key[actual])
  true <- m$value[actual][match(key[i], key[actual])]
  wrong <- !is.na(true) & (is.na(m$value[i]) | abs(m$value[i] - true) > 100)
  m$value[i[wrong]] <- true[wrong]
  if (any(wrong)) {
    cli::cli_inform(c(
      "i" = "Replaced {sum(wrong)} figure{?s} marked actual in the monthly profiles, for {unique(paste(m$month[i[wrong]], m$year[i[wrong]]))}.",
      "!" = "Check any month that is new: a profile whose heading lacks the word would be replaced too."
    ))
  }

  one <- "petroleum_resource_rent_tax"
  two <- "resource_rent_taxes"
  i <- which(m$profile & m$status == "actual" & m$series == one & !is.na(m$value))
  alone <- m$value[actual][match(key[i], key[actual])]
  total <- actual[match(sub(one, two, key[i], fixed = TRUE), key[actual])]
  both <- which(is.na(alone) & abs(m$value[i] - m$value[total]) <= 1)
  m$series[i[both]] <- two
  m$label[i[both]] <- m$label[total[both]]
  m
}

#' Read every sheet of a Monthly Financial Statements workbook
#' @noRd
ab_read_monthly <- function(path, statement) {
  sheets <- readxl::excel_sheets(path)
  # One sheet a year, except that Finance put May 2017's cash flow on a
  # sheet of its own ("2016-17 May").
  sheets <- sort(sheets[grepl("^\\d{4}-\\d{2}( [A-Za-z]+)?$", sheets)])
  out <- lapply(sheets, function(s) {
    x <- readxl::read_excel(path,
      sheet = s, col_names = FALSE,
      col_types = "text", .name_repair = "minimal"
    )
    m <- as.matrix(x)
    m[is.na(m)] <- ""
    ab_parse_mfs_sheet(m, year = substr(s, 1L, 7L))
  })
  df <- do.call(rbind, out)
  if (!is.null(df)) {
    df$series <- ab_mfs_series(df$series, statement, df$year)
    df <- df[order(df$year), , drop = FALSE]
  }
  if (is.null(df)) df <- ab_parse_mfs_sheet(matrix("", 0, 2), year = character(0))
  df
}

#' @noRd
MONTHS <- c(
  "january", "february", "march", "april", "may", "june", "july",
  "august", "september", "october", "november", "december"
)

#' Pattern for a month name, whole word
#' @noRd
ab_month_re <- function() paste0("\\b(", paste(MONTHS, collapse = "|"), ")\\b")

#' Parse one financial year's sheet of a Monthly Financial Statements workbook
#'
#' Column headers read "ACTUAL / 2026-2027 / YTD July / $b", either in
#' one cell split by line breaks or (in older sheets) across rows. A
#' row counts as a header row when any cell to the right of the label
#' column mentions a status, a month or a unit. The header ends at the
#' first row of figures: sheets that stack two tables repeat it further
#' down, and the repeat is skipped. Value columns are the columns whose
#' header names a month. In 2022-23, when there were two budgets, the
#' header also names the month of the budget ("October Budget Profile
#' YTD November"), so the month of the figures is the last one named.
#' @param m Character matrix of the sheet, `""` for empty cells.
#' @param year Financial year of the sheet, "2026-27".
#' @noRd
ab_parse_mfs_sheet <- function(m, year) {
  empty <- data.frame(
    year = character(0), month = character(0),
    period_end = as.Date(character(0)), ytd = logical(0),
    status = character(0), section = character(0),
    series = character(0), label = character(0),
    value = numeric(0), stringsAsFactors = FALSE
  )
  if (nrow(m) == 0L || ncol(m) < 2L) {
    return(empty)
  }
  hdr_pat <- paste0("actual|profile|budget|myefo|\\$[mb]\\b|", ab_month_re())
  is_hdr <- apply(m[, -1L, drop = FALSE], 1L, function(v) {
    any(grepl(hdr_pat, v, ignore.case = TRUE, perl = TRUE))
  })
  top <- which(is_hdr)
  top <- top[top <= 15L]
  if (!length(top)) {
    return(empty)
  }
  num <- suppressWarnings(matrix(as.numeric(gsub(",", "", m)), nrow(m)))
  figures <- rowSums(!is.na(num[, -1L, drop = FALSE])) > 0L & !is_hdr
  first <- which(figures & seq_len(nrow(m)) > top[1L])[1L]
  if (is.na(first)) {
    return(empty)
  }
  hdr_rows <- top[top < first]
  hdr <- apply(m[hdr_rows, , drop = FALSE], 2, function(v) {
    paste(gsub("[\r\n]+", " ", v[nzchar(v)]), collapse = " ")
  })
  hdr <- gsub("\\s+", " ", trimws(hdr))
  value_cols <- which(grepl(ab_month_re(), hdr, ignore.case = TRUE, perl = TRUE))
  value_cols <- value_cols[value_cols > 1L]
  if (length(value_cols) == 0L) {
    return(empty)
  }
  label_cols <- seq_len(min(value_cols) - 1L)

  h <- hdr[value_cols]
  mon <- vapply(
    regmatches(h, gregexpr(ab_month_re(), h, ignore.case = TRUE, perl = TRUE)),
    function(v) tolower(v[length(v)]), character(1)
  )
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

  body <- seq.int(max(hdr_rows) + 1L, length.out = max(0L, nrow(m) - max(hdr_rows)))
  rows <- list()
  section <- ""
  pending <- ""
  last_row <- 0L
  for (i in body) {
    v <- num[i, value_cols]
    if (is_hdr[i] && all(is.na(v))) next
    lab <- trimws(gsub("\\s+", " ", m[i, label_cols]))
    # A cell of digits alone is the note number, not the label
    lab <- lab[grepl("[A-Za-z]", lab)]
    if (length(lab) == 0L) {
      pending <- ""
      next
    }
    lab <- lab[length(lab)]
    # A footnote. One starts "a)", without the first bracket.
    if (grepl("^(\\(?[a-z]\\)|\\*|note\\b|source)", lab, ignore.case = TRUE) && all(is.na(v))) next
    # A long label wraps onto the row below, which then starts in lower
    # case, with a dash or with a bracket
    if (nzchar(pending) && ab_mfs_continues(lab)) lab <- paste(pending, lab)
    if (all(is.na(v))) {
      # or the figures sit on the first line and the label runs on below
      above <- length(rows)
      if (!nzchar(pending) && ab_mfs_continues(lab) && above > 0L && last_row == i - 1L) {
        lab <- ab_strip_footnotes(paste(rows[[above]]$label[1L], lab))
        rows[[above]]$label <- lab
        rows[[above]]$series <- ab_snake(lab)
        next
      }
      # a line with no figures that year, not a heading
      if (grepl("recognised for the first time$", lab)) next
      pending <- lab
      # Workbooks that stack two tables repeat a title row; keep the
      # part after "... general government sector - ".
      section <- sub("^.*general government sector\\s*-\\s*", "", lab, ignore.case = TRUE)
      section <- sub("^(tax\\s+)?note\\s+\\d+\\s*-\\s*", "", section, ignore.case = TRUE)
      section <- ab_strip_footnotes(section)
      next
    }
    # The heading above was the first line of this label after all
    if (nzchar(pending) && startsWith(lab, pending)) {
      section <- if (length(rows)) rows[[length(rows)]]$section[1L] else ""
    }
    pending <- ""
    last_row <- i
    clean <- trimws(sub("(\\^|\\*|\\([a-z])+$", "", ab_strip_footnotes(lab)))
    rows[[length(rows) + 1L]] <- data.frame(
      year = year, month = ab_sentence_case(mon), period_end = period_end,
      ytd = ytd, status = status, section = section,
      series = ab_snake(clean), label = clean, value = v * scale,
      stringsAsFactors = FALSE
    )
  }
  if (length(rows) == 0L) {
    return(empty)
  }
  out <- do.call(rbind, rows)
  # The current year's sheet carries columns for months not yet
  # published; drop any month with no values at all.
  key <- paste(out$month, out$status)
  has <- tapply(!is.na(out$value), key, any)
  out <- out[as.logical(has[key]), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Whether a label is the second line of the one above it
#'
#' "less", "plus" and "equals" start a line of their own.
#' @noRd
ab_mfs_continues <- function(lab) {
  grepl("^([a-z]|-|\\()", lab) & !grepl("^(less|plus|equals)\\b", lab)
}

#' Status of a monthly column from its header text
#'
#' Headers carry the status with the year, month and unit, in layouts
#' that changed over time ("ACTUAL 2026-2027 YTD July $b", "Actual YTD
#' July $m", "Actual as at 31 October 2026 $m", "MYEFO profile YTD
#' December 2009 $m"). Everything but the status is removed; a bare
#' header means an actual. The month of the figures goes with its "YTD";
#' the month of a budget ("October Budget Profile YTD November") stays,
#' since 2022-23 had two budgets.
#' @noRd
ab_mfs_status <- function(h) {
  st <- tolower(gsub("\\s+", " ", h))
  st <- sub("\\bas at\\b.*$", "", st)
  st <- gsub("\\$\\s*[mb]\\b", "", st)
  months <- paste(MONTHS, collapse = "|")
  st <- gsub(paste0("\\b(ytd|year to date) (", months, ")\\b"), "", st)
  st <- gsub("\\b(ytd|year to date)\\b", "", st)
  st <- gsub(paste0("\\b(", months, ")\\b(?! budget)"), "", st, perl = TRUE)
  st <- gsub("\\d{4}\\s*-\\s*\\d{2,4}", "", st)
  st <- gsub("\\b\\d{1,4}\\b", "", st)
  st <- gsub("[*^]|\\([a-z]\\)", "", st)
  st <- gsub("\\s+", " ", trimws(st))
  st <- sub("^revised budget$", "revised budget profile", st)
  st[!nzchar(st)] <- "actual"
  st
}

#' Lines Finance has renamed, statement by statement: later or earlier
#' wording, then the one name used here
#'
#' Only wording changes are joined. Lines whose meaning or sign changed
#' are left apart: "underlying cash receipts" (2011-12 and 2012-13),
#' finance leases, negative to 2016-17 and then "less finance leases",
#' and the lines of `ab_mfs_no_gst()`.
#' @noRd
ab_mfs_aliases <- function() {
  list(
    aggregates = c(
      less_payments = "payments",
      less_net_future_fund_earnings = "net_future_fund_earnings",
      assets = "total_assets", liabilities = "total_liabilities"
    ),
    operating = c(
      fiscal_balance_gfs_net_lending = "fiscal_balance",
      net_lending_fiscal_balance = "fiscal_balance",
      fiscal_balance_net_lending_borrowing = "fiscal_balance",
      gfs_net_operating_balance = "net_operating_balance",
      total_gfs_revenue = "total_revenue",
      total_gfs_expenses = "total_expenses",
      dividend_and_distribution_income = "dividend_income",
      salaries_and_wages = "wages_and_salaries",
      payment_for_supply_of_goods_and_services = "supply_of_goods_and_services",
      depreciation = "depreciation_and_amortisation",
      net_write_downs_of_assets_including_bad_and_doubtful_debts = "net_write_downs_of_assets"
    ),
    balance_sheet = c(
      total_gfs_assets = "total_assets", total_gfs_liabilities = "total_liabilities",
      suppliers_payable = "suppliers_payables",
      investment_properties = "investment_property",
      other_borrowings = "other_borrowing"
    ),
    cash_flow = c(
      equals_underlying_cash_balance = "underlying_cash_balance",
      equals_headline_cash_balance = "headline_cash_balance",
      dividends_distributions_and_income_tax_equivalents = "dividends_and_income_tax_equivalents",
      less_future_fund_earnings = "less_net_future_fund_earnings",
      plus_future_fund_earnings = "plus_net_future_fund_earnings"
    ),
    taxation = c(
      superannuation_funds = "superannuation_fund_taxes",
      petroleum_resource_rent_taxes = "petroleum_resource_rent_tax",
      total_income_tax = "total_income_taxation_revenue"
    ),
    functions = c(
      mining_and_mineral_resources_other_than_fuels_manufacturing_and_construction =
        "mining_manufacturing_and_construction"
    )
  )
}

#' Lines that leave out the GST to 2006-07 and count it from 2007-08,
#' under the same wording: their name now, then their name to 2006-07
#'
#' The change shows in the figures: to May, other indirect tax goes from
#' AUD 1.1 billion in 2006-07 to 44.9 in 2007-08, and general purpose
#' transactions from 2.5 to 42.9. The 2006-07 operating statement prints
#' a GST line of 0.
#' @noRd
ab_mfs_no_gst <- function() {
  list(
    aggregates = c(revenue = "revenue_excl_gst", expenses = "expenses_excl_gst"),
    operating = c(
      total_revenue = "total_revenue_excl_gst", total_expenses = "total_expenses_excl_gst",
      # a line of the 2006-07 reconciliation to the fiscal balance
      expenses = "expenses_excl_gst"
    ),
    taxation = c(
      other_indirect_tax_including_gst = "other_indirect_tax_excl_gst",
      total_indirect_taxation_revenue = "total_indirect_taxation_revenue_excl_gst"
    ),
    functions = c(
      general_purpose_inter_government_transactions =
        "general_purpose_inter_government_transactions_excl_gst",
      total_expenses = "total_expenses_excl_gst"
    )
  )
}

#' One name for a line whatever its wording that year
#'
#' Finance has reworded lines over the years ("Payments", then "less
#' Payments"), and a series that changes name breaks in two. `label`
#' keeps the published wording.
#' @noRd
ab_mfs_series <- function(series, statement, year) {
  swap <- function(x, map) {
    hit <- match(x, names(map))
    ifelse(is.na(hit), x, unname(map)[hit])
  }
  series <- swap(series, ab_mfs_aliases()[[statement]])
  ifelse(year <= "2006-07", swap(series, ab_mfs_no_gst()[[statement]]), series)
}

#' Last day of a calendar month
#' @noRd
ab_month_end <- function(year, month) {
  ny <- ifelse(month == 12L, year + 1L, year)
  nm <- ifelse(month == 12L, 1L, month + 1L)
  as.Date(sprintf("%04d-%02d-01", ny, nm)) - 1L
}
