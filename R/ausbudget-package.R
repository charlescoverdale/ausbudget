#' ausbudget: Australian Commonwealth Budget Data
#'
#' The tables behind the Australian Government Budget, bundled as tidy
#' data frames. Everything works offline: the data ship with the package
#' and are refreshed from data.gov.au and budget.gov.au by the
#' maintainer. [ab_data_info()] shows what is held and how recent it is.
#'
#' @section Main functions:
#' - [ab_budgets()], [ab_editions()], [ab_tables()]: what is available.
#' - [ab_historical()]: the eleven historical fiscal tables, from
#'   1970-71, as published in any Budget, MYEFO or Final Budget Outcome
#'   since 2017-18.
#' - [ab_vintages()], [ab_forecast_errors()], [ab_forecast_bands()]: one
#'   series as forecast by successive editions, and how far off each
#'   forecast was.
#' - [ab_economy()]: Treasury's economic forecasts.
#' - [ab_reconciliation()], [ab_receipts()], [ab_expenses()]: what moved
#'   the balance, receipts by head of revenue and expenses by function.
#' - [ab_financial_statements()]: the audited accounts.
#' - [ab_monthly()]: Department of Finance Monthly Financial
#'   Statements and the budget's monthly profiles.
#' - [ab_pbs()]: program expense line items from the Portfolio Budget
#'   Statements and Additional Estimates.
#' - [ab_pct_gdp()], [ab_real()], [ab_compare()]: figures as a share of
#'   GDP or in one year's prices, and the change between two editions.
#' - [ab_data_info()]: the files bundled, with the date each was last
#'   updated or released.
#'
#' @section Conventions:
#' Financial years are labelled `"2025-26"` (1 July 2025 to 30 June
#' 2026). Money is in nominal Australian dollars and `unit` says in what
#' multiple: AUD million (`"aud_m"`) everywhere but the Portfolio Budget
#' Statements, which are in AUD thousand (`"aud_thousand"`). Editions
#' are identified by the financial year they cover. Two Budgets were
#' delivered for 2022-23: `"2022-23"` (March 2022) and `"2022-23-oct"`
#' (October 2022).
#'
#' @section Data licence:
#' The tables are published by the Australian Government (the
#' Treasury and the Department of Finance) on data.gov.au and
#' budget.gov.au under Creative Commons Attribution licences. Each result
#' records the licence of its file; print it to see it.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL
