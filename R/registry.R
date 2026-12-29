# Registries of budget editions and historical tables

#' @noRd
ab_budget_registry <- function() {
  data.frame(
    budget = c(
      "2017-18", "2018-19", "2019-20", "2020-21", "2021-22",
      "2022-23", "2022-23-oct", "2023-24", "2024-25", "2025-26",
      "2026-27"
    ),
    label = c(
      "Budget 2017-18", "Budget 2018-19", "Budget 2019-20",
      "Budget 2020-21", "Budget 2021-22",
      "Budget 2022-23 (March)", "Budget 2022-23 (October)",
      "Budget 2023-24", "Budget 2024-25", "Budget 2025-26",
      "Budget 2026-27"
    ),
    released = as.Date(c(
      "2017-05-09", "2018-05-08", "2019-04-02",
      "2020-10-06", "2021-05-11", "2022-03-29",
      "2022-10-25", "2023-05-09", "2024-05-14",
      "2025-03-25", "2026-05-12"
    )),
    slug = c(
      "budget-2017-18-tables-and-data",
      "budget-2018-19",
      "budget-2019-20-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2020-21-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2021-22-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2022-23-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2022-23-and-portfolio-budget-statements-pbs-tables-and-data-october",
      "budget-2023-24-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2024-2025-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2025-2026-and-portfolio-budget-statements-pbs-tables-and-data",
      "budget-2026-2027-and-portfolio-budget-statements-pbs-tables-and-data"
    ),
    # Statement of Budget Paper No. 1 that holds the historical tables
    # ("Historical Australian Government Data"). NA where data.gov.au
    # carries no machine-readable copy of that statement.
    hist_statement = c(NA, 11L, 10L, 11L, 11L, NA, NA, 11L, NA, 10L, 11L),
    # First financial year the historical tables report as an estimate.
    # A March, April or May budget estimates the year then under way; the
    # October 2020 budget came after the 2019-20 outcome was published.
    first_estimate = c(
      NA, "2017-18", "2018-19", "2020-21", "2020-21", NA,
      NA, "2022-23", NA, "2024-25", "2025-26"
    ),
    stringsAsFactors = FALSE
  )
}

#' The built-in registry plus any newer budgets found on data.gov.au
#' @noRd
ab_budget_pool <- function(discover = TRUE) {
  r <- ab_budget_registry()
  r$discovered <- FALSE
  if (isTRUE(discover)) {
    d <- ab_discover_budgets()
    if (nrow(d) > 0L) r <- rbind(r, d)
  }
  r
}

#' Budgets on data.gov.au newer than the built-in registry
#'
#' One CKAN search per session, so a budget released after this
#' version of ausbudget (the 2027-28 Budget, say) is picked up by
#' `budget = "latest"` on the night. If data.gov.au cannot be searched
#' the registry is used as it stands.
#' @noRd
ab_discover_budgets <- function() {
  if (!is.null(.ab_env$discovered)) {
    return(.ab_env$discovered)
  }
  q <- utils::URLencode('title:budget AND title:"portfolio budget statements"',
    reserved = TRUE
  )
  url <- paste0(CKAN_BASE, "/package_search?rows=100&q=", q)
  found <- tryCatch(ab_ckan_json(url, what = "budget datasets"),
    ab_unavailable = function(e) NULL,
    ab_not_published = function(e) NULL
  )
  after <- max(ab_fy_start(ab_budget_registry()$budget))
  out <- ab_budgets_from_search(found$results, after)
  if (!is.null(found)) .ab_env$discovered <- out
  out
}

#' Registry rows for budgets in a CKAN search result
#' @param results The `results` list of a CKAN `package_search`.
#' @param after Keep budgets whose financial year starts after this year.
#' @noRd
ab_budgets_from_search <- function(results, after) {
  empty <- ab_budget_registry()[0, , drop = FALSE]
  empty$discovered <- logical(0)
  if (length(results) == 0L) {
    return(empty)
  }
  title <- vapply(results, function(x) x$title %||% "", character(1))
  pat <- "^Budget\\s+(\\d{4})\\s*-\\s*\\d{2,4}\\s+and\\s+Portfolio\\s+Budget\\s+Statements"
  start <- suppressWarnings(as.integer(
    sub(paste0(pat, ".*$"), "\\1", title, ignore.case = TRUE, perl = TRUE)
  ))
  ok <- grepl(pat, title, ignore.case = TRUE, perl = TRUE) & !is.na(start) & start > after
  if (!any(ok)) {
    return(empty)
  }
  results <- results[ok]
  title <- title[ok]
  start <- start[ok]
  oct <- grepl("october\\s*$", title, ignore.case = TRUE)
  created <- vapply(results, function(x) x$metadata_created %||% NA_character_, character(1))
  out <- data.frame(
    budget = paste0(ab_fy_label(start), ifelse(oct, "-oct", "")),
    label = paste0("Budget ", ab_fy_label(start), ifelse(oct, " (October)", "")),
    released = as.Date(substr(created, 1L, 10L)),
    slug = vapply(results, function(x) x$name %||% "", character(1)),
    hist_statement = NA_integer_,
    # A March to May budget estimates the year then under way; an
    # October budget's first estimate is its own year.
    first_estimate = ab_fy_label(ifelse(oct, start, start - 1L)),
    discovered = TRUE,
    stringsAsFactors = FALSE
  )
  out <- out[!duplicated(out$budget), , drop = FALSE]
  out <- out[order(out$released), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' @noRd
ab_paes_registry <- function() {
  # Line items start with the 2019-20 Additional Estimates; 2022-23
  # published entity tables only.
  data.frame(
    year = c("2019-20", "2020-21", "2021-22", "2023-24", "2024-25", "2025-26"),
    slug = c(
      "portfolio-additional-estimates-statements-paes-2019-20-tables-and-data",
      "portfolio-additional-estimates-statements-paes-2020-21-tables-and-data",
      "portfolio-additional-estimates-statements-paes-2021-22-tables-and-data",
      "portfolio-additional-estimates-statements-paes-2023-24-tables-and-data",
      "portfolio-additional-estimates-statements-paes-2024-25-tables-and-data",
      "portfolio-additional-estimates-statements-paes-2025-26-tables-and-data"
    ),
    stringsAsFactors = FALSE
  )
}

#' Budgets before 2017-18 whose Portfolio Budget Statements line items
#' are held (ausbudget holds no other data for them)
#' @noRd
ab_pbs_early_registry <- function() {
  data.frame(
    budget = c("2014-15", "2015-16", "2016-17"),
    released = as.Date(c("2014-05-13", "2015-05-12", "2016-05-03")),
    slug = c(
      "budget-2014-15-tables-and-data",
      "budget-2015-16-tables-and-data",
      "budget-2016-17-tables-and-data"
    ),
    stringsAsFactors = FALSE
  )
}

#' Column specification helper: "sector/series/unit" or "series/unit"
#' @noRd
ab_cols <- function(...) {
  parts <- strsplit(c(...), "/", fixed = TRUE)
  data.frame(
    sector = vapply(parts, function(p) if (length(p) == 3L) p[1] else "general_government", character(1)),
    series = vapply(parts, function(p) p[length(p) - 1L], character(1)),
    unit = vapply(parts, function(p) p[length(p)], character(1)),
    stringsAsFactors = FALSE
  )
}

#' @noRd
ab_sector3 <- function(gg, pnfc, nfps) {
  c(
    paste0("general_government/", gg, "/aud_m"),
    paste0("public_non_financial_corporations/", pnfc, "/aud_m"),
    paste0("non_financial_public_sector/", nfps, "/aud_m")
  )
}

#' The eleven historical tables, keyed by what they measure
#'
#' Table positions within the historical statement have been stable
#' since the 2018-19 Budget even though the statement itself moved
#' between Statement 10 and Statement 11.
#' @noRd
ab_table_registry <- function() {
  list(
    cash = list(
      number = 1L, start = "1970-71",
      title = "Receipts, payments, net Future Fund earnings and underlying cash balance",
      cols = ab_cols(
        "receipts/aud_m", "receipts/pct_gdp", "payments/aud_m",
        "payments/pct_real_growth", "payments/pct_gdp",
        "net_future_fund_earnings/aud_m",
        "underlying_cash_balance/aud_m",
        "underlying_cash_balance/pct_gdp"
      ),
      title_re = "net future fund earnings and underlying cash balance",
      check = "future fund"
    ),
    headline = list(
      number = 2L, start = "1970-71",
      title = "Net cash flows from investments in financial assets for policy purposes and headline cash balance",
      cols = ab_cols(
        "receipts/aud_m", "payments/aud_m",
        "net_policy_investments/aud_m",
        "net_policy_investments/pct_gdp",
        "headline_cash_balance/aud_m",
        "headline_cash_balance/pct_gdp"
      ),
      title_re = "headline cash balance",
      check = "headline"
    ),
    receipts = list(
      number = 3L, start = "1970-71",
      title = "Taxation receipts, non-taxation receipts and total receipts",
      cols = ab_cols(
        "tax_receipts/aud_m", "tax_receipts/pct_gdp",
        "non_tax_receipts/aud_m", "non_tax_receipts/pct_gdp",
        "total_receipts/aud_m", "total_receipts/pct_gdp"
      ),
      title_re = "taxation receipts, non.?taxation receipts and total receipts",
      check = "non.?tax\\w*\\s+receipts"
    ),
    net_debt = list(
      number = 4L, start = "1970-71",
      title = "Net debt and net interest payments",
      cols = ab_cols(
        "net_debt/aud_m", "net_debt/pct_gdp",
        "net_interest_payments/aud_m",
        "net_interest_payments/pct_gdp"
      ),
      title_re = "net debt and net interest payments(?!.*per capita)",
      check = "net debt"
    ),
    ags = list(
      number = 5L, start = "1970-71",
      title = "Face value of Australian Government Securities (AGS) on issue and interest paid",
      cols = ab_cols(
        "ags_on_issue/aud_m", "ags_on_issue/pct_gdp",
        "ags_treasurers_direction/aud_m",
        "ags_treasurers_direction/pct_gdp",
        "interest_paid/aud_m", "interest_paid/pct_gdp"
      ),
      title_re = "securities|\\(ags\\)",
      check = "ags|securities"
    ),
    accrual = list(
      number = 6L, start = "1996-97",
      title = "Revenue, expenses, net operating balance, net capital investment and fiscal balance",
      cols = ab_cols(
        "revenue/aud_m", "revenue/pct_gdp",
        "expenses/aud_m", "expenses/pct_gdp",
        "net_operating_balance/aud_m",
        "net_operating_balance/pct_gdp",
        "net_capital_investment/aud_m",
        "net_capital_investment/pct_gdp",
        "fiscal_balance/aud_m", "fiscal_balance/pct_gdp"
      ),
      title_re = "net operating balance",
      check = "operating balance"
    ),
    net_worth = list(
      number = 7L, start = "1999-00",
      title = "Net worth and net financial worth",
      cols = ab_cols(
        "net_worth/aud_m", "net_worth/pct_gdp",
        "net_financial_worth/aud_m",
        "net_financial_worth/pct_gdp"
      ),
      title_re = "net worth and net financial worth",
      check = "financial worth"
    ),
    revenue = list(
      number = 8L, start = "1999-00",
      title = "Accrual taxation revenue, non-taxation revenue and total revenue",
      cols = ab_cols(
        "tax_revenue/aud_m", "tax_revenue/pct_gdp",
        "non_tax_revenue/aud_m", "non_tax_revenue/pct_gdp",
        "total_revenue/aud_m", "total_revenue/pct_gdp"
      ),
      title_re = "taxation revenue, non.?taxation revenue and total revenue",
      check = "non.?tax\\w*\\s+revenue"
    ),
    sector_cash = list(
      number = 9L, start = "1988-89",
      title = "Cash receipts, payments and surplus by institutional sector",
      cols = ab_cols(ab_sector3(
        c("receipts", "payments", "underlying_cash_balance"),
        c("receipts", "payments", "cash_surplus"),
        c("receipts", "payments", "cash_surplus")
      )),
      title_re = "cash receipts, payments and surplus by institutional sector",
      check = c("corporations", "receipts")
    ),
    sector_accrual = list(
      number = 10L, start = "1996-97",
      title = "Accrual revenue, expenses and fiscal balance by institutional sector",
      cols = ab_cols(ab_sector3(
        c("revenue", "expenses", "fiscal_balance"),
        c("revenue", "expenses", "fiscal_balance"),
        c("revenue", "expenses", "fiscal_balance")
      )),
      title_re = "accrual revenue, expenses and fiscal balance by institutional sector",
      check = c("corporations", "revenue")
    ),
    real_per_capita = list(
      number = 11L, start = "1970-71",
      title = paste(
        "Receipts, payments, underlying cash balance, net debt and net interest",
        "payments in real per capita terms"
      ),
      cols = ab_cols(
        "tax_receipts/aud_real_per_capita",
        "non_tax_receipts/aud_real_per_capita",
        "total_receipts/aud_real_per_capita",
        "payments/aud_real_per_capita",
        "underlying_cash_balance/aud_real_per_capita",
        "net_debt/aud_real_per_capita",
        "net_interest_payments/aud_real_per_capita"
      ),
      title_re = "per capita",
      check = c("receipts", "net debt")
    )
  )
}

#' List the budget editions ausbudget knows about
#'
#' One row per budget, with the date it was delivered, the data.gov.au
#' dataset that carries its Portfolio Budget Statements tables, and
#' which parts of it are held. Budgets from 2017-18 have everything;
#' for the 2014-15 to 2016-17 Budgets only the Portfolio Budget
#' Statements line items are held. [ab_editions()] lists the MYEFOs and
#' Final Budget Outcomes as well.
#'
#' The data for every budget listed are bundled with the package.
#' When a new budget is released, the maintainer's refresh finds it and
#' it appears here in the next version.
#'
#' @return A data frame with columns `budget` (identifier used by the
#'   other functions), `label`, `released` (date delivered),
#'   `historical` (whether the historical tables are held),
#'   `hist_statement` (the Budget Paper No. 1 statement that holds them,
#'   where data.gov.au carries it), `pbs` (whether Portfolio Budget
#'   Statements line items are held) and `slug` (the data.gov.au
#'   dataset).
#' @family budgets
#' @export
#' @examples
#' ab_budgets()
ab_budgets <- function() {
  r <- ab_runtime_registry()
  out <- data.frame(
    budget = r$budget,
    label = r$label,
    released = r$released,
    historical = r$historical,
    hist_statement = r$hist_statement,
    pbs = r$pbs,
    slug = r$slug,
    stringsAsFactors = FALSE
  )
  p <- ab_bundle_get("pbs")
  early <- ab_pbs_early_registry()
  early <- early[early$budget %in% p$budget[p$stage == "budget"], , drop = FALSE]
  if (nrow(early)) {
    out <- rbind(data.frame(
      budget = early$budget,
      label = paste("Budget", early$budget),
      released = early$released,
      historical = FALSE,
      hist_statement = NA_character_,
      pbs = TRUE,
      slug = early$slug,
      stringsAsFactors = FALSE
    ), out)
  }
  out
}

#' List the Budgets, MYEFOs and Final Budget Outcomes held
#'
#' Every release whose historical tables or economic forecasts ausbudget
#' holds. A Budget sets the forecasts; the Mid-Year Economic and Fiscal
#' Outlook (MYEFO, each December) revises them; the Final Budget
#' Outcome (FBO, each September) reports the outcome for the year just
#' ended.
#'
#' @param type Optional filter: any of `"budget"`, `"myefo"`, `"fbo"`.
#'
#' @return A data frame, in release order, with columns `edition` (the
#'   identifier passed to [ab_historical()] and friends), `type`,
#'   `year` (the financial year the release belongs to), `label`,
#'   `released` (publication date), `first_estimate` (first year the
#'   edition reports as an estimate; for a Final Budget Outcome, the year
#'   after its own) and `tables` (number of historical tables held).
#' @family budgets
#' @export
#' @examples
#' ab_editions()
#' ab_editions("fbo")
ab_editions <- function(type = NULL) {
  e <- ab_bundle_get("editions")
  if (!is.null(type)) {
    bad <- setdiff(type, c("budget", "myefo", "fbo"))
    if (length(bad)) {
      cli::cli_abort("{.arg type} must be {.val budget}, {.val myefo} or {.val fbo}, not {.val {bad}}.")
    }
    e <- e[e$type %in% type, , drop = FALSE]
  }
  rownames(e) <- NULL
  e
}

#' The budget meant by a bare year: 2026 or "2026" is "2026-27"
#'
#' Two budgets were delivered for 2022-23, so 2022 alone names neither.
#' @noRd
ab_year_edition <- function(x) {
  if (!grepl("^\\d{4}$", x)) {
    return(x)
  }
  id <- ab_fy_label(as.integer(x))
  known <- ab_runtime_registry()$budget
  if (paste0(id, "-oct") %in% known && id %in% known) {
    cli::cli_abort(c(
      "There were two Budgets for {id}, so {.val {x}} is ambiguous.",
      "i" = "Use {.val {id}} for March 2022 or {.val {paste0(id, '-oct')}} for October 2022."
    ))
  }
  id
}

#' Resolve an edition argument to its row of the editions table
#'
#' Accepts "latest", a type ("budget", "myefo", "fbo") for the most
#' recent of that kind, an identifier ("2026-27", "myefo-2025-26",
#' "fbo-2024-25", "2022-23-oct") or the year a budget's financial year
#' starts (2026 or "2026"). With `table`, only editions holding that
#' historical table are considered.
#' @noRd
ab_match_edition <- function(edition, table = NULL) {
  if (length(edition) != 1L || is.na(edition)) {
    cli::cli_abort("{.arg edition} must be a single value.")
  }
  e <- ab_bundle_get("editions")
  pool <- e
  if (!is.null(table)) {
    h <- ab_bundle_get("hist")
    pool <- e[e$edition %in% unique(h$edition[h$table == table]), , drop = FALSE]
  }
  x <- tolower(as.character(edition))
  x <- ab_year_edition(x)
  if (x %in% c("latest", "budget", "myefo", "fbo")) {
    p <- if (x == "latest") pool else pool[pool$type == x, , drop = FALSE]
    if (nrow(p) == 0L) cli::cli_abort("No {x} edition holds table {.val {table}}.")
    return(p[which.max(p$released), , drop = FALSE])
  }
  hit <- pool[pool$edition == x, , drop = FALSE]
  if (nrow(hit) == 1L) {
    return(hit)
  }
  if (x %in% e$edition) {
    cli::cli_abort(c(
      "{e$label[e$edition == x]} is not held with table {.val {table}}.",
      "i" = "Editions with this table: {.val {pool$edition}}."
    ), class = "ab_not_published")
  }
  cli::cli_abort(c(
    "Unknown edition {.val {edition}}.",
    "i" = "Known editions: {.val {e$edition}}."
  ))
}

#' List the historical tables
#'
#' The historical Australian Government data published with every
#' Budget (Budget Paper No. 1 Statement 10 or 11), MYEFO (Appendix D or
#' E) and Final Budget Outcome (Appendix B) has carried the same eleven
#' tables, in the same order, since 2017-18. ausbudget names each table
#' by what it measures.
#'
#' @return A data frame with columns `table` (key passed to
#'   [ab_historical()]), `number` (position in the statement), `title`,
#'   `start` (first year covered), `series` (comma-separated series
#'   names) and `units`.
#' @family budgets
#' @export
#' @examples
#' ab_tables()
ab_tables <- function() {
  reg <- ab_table_registry()
  data.frame(
    table = names(reg),
    number = vapply(reg, function(t) t$number, integer(1)),
    title = vapply(reg, function(t) t$title, character(1)),
    start = vapply(reg, function(t) t$start, character(1)),
    series = vapply(reg, function(t) paste(unique(t$cols$series), collapse = ", "), character(1)),
    units = vapply(reg, function(t) paste(unique(t$cols$unit), collapse = ", "), character(1)),
    row.names = NULL,
    stringsAsFactors = FALSE
  )
}

#' Resolve a table argument (key or number) to its registry entry
#' @noRd
ab_match_table <- function(table) {
  reg <- ab_table_registry()
  if (length(table) != 1L || is.na(table)) {
    cli::cli_abort(c(
      "{.arg table} must be a single table name or number.",
      "i" = "Use one of {.val {names(reg)}}, or a number from 1 to 11."
    ))
  }
  if (is.numeric(table) && length(table) == 1L) {
    hit <- which(vapply(reg, function(t) t$number, integer(1)) == table)
    if (length(hit) == 1L) {
      return(c(list(key = names(reg)[hit]), reg[[hit]]))
    }
  }
  if (is.character(table) && length(table) == 1L && table %in% names(reg)) {
    return(c(list(key = table), reg[[table]]))
  }
  cli::cli_abort(c(
    "Unknown table {.val {table}}.",
    "i" = "Use one of {.val {names(reg)}}, or a number from 1 to 11."
  ))
}

#' Resolve a budget argument to its registry row
#'
#' Accepts "latest", a budget identifier ("2026-27", "2022-23-oct"),
#' or the year a budget's financial year starts (2026 or "2026").
#' `reg` defaults to the bundled registry; the refresh passes the
#' registry extended by `ab_discover_budgets()`.
#' @noRd
ab_match_budget <- function(budget, historical = FALSE, reg = ab_runtime_registry()) {
  if (length(budget) != 1L || is.na(budget)) {
    cli::cli_abort("{.arg budget} must be a single value.")
  }
  b <- as.character(budget)
  b <- ab_year_edition(b)
  r <- reg
  if (is.null(r$historical)) r$historical <- !is.na(r$hist_statement)
  pool <- if (historical) r[r$historical, , drop = FALSE] else r
  if (identical(tolower(b), "latest")) {
    return(pool[which.max(pool$released), , drop = FALSE])
  }
  hit <- pool[pool$budget == b, , drop = FALSE]
  if (nrow(hit) == 1L) {
    return(hit)
  }
  if (b %in% r$budget && historical) {
    cli::cli_abort(c(
      "data.gov.au has no machine-readable historical tables for Budget {b}.",
      "i" = "Budgets with historical tables: {.val {pool$budget}}."
    ), class = "ab_not_published")
  }
  cli::cli_abort(c(
    "Unknown budget {.val {budget}}.",
    "i" = "Known budgets: {.val {pool$budget}}."
  ))
}
