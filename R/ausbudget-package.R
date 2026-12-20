#' ausbudget: Australian Commonwealth Budget Data
#'
#' The machine-readable tables behind the Australian Government
#' Budget, bundled as tidy data frames. Everything works offline: the
#' data ship with the package and are refreshed from data.gov.au by
#' the maintainer. [ab_data_info()] shows what is held and how recent
#' it is.
#'
#' @section Main functions:
#' - [ab_budgets()], [ab_tables()]: what is available.
#' - [ab_historical()]: the eleven historical fiscal tables in Budget
#'   Paper No. 1, from 1970-71, in any budget since 2018-19.
#' - [ab_vintages()], [ab_forecast_errors()]: one series as forecast
#'   by successive budgets, and how far off each forecast was.
#' - [ab_monthly()]: Department of Finance Monthly Financial
#'   Statements and the budget's monthly profiles.
#' - [ab_pbs()]: program expense line items from the Portfolio Budget
#'   Statements and Additional Estimates.
#' - [ab_data_info()]: the files bundled, with the date data.gov.au
#'   last updated each.
#'
#' @section Conventions:
#' Financial years are labelled `"2025-26"` (1 July 2025 to 30 June
#' 2026). Money is nominal Australian dollars: AUD million in the
#' historical tables and monthly statements, AUD thousand in the
#' Portfolio Budget Statements. Budgets are identified by the
#' financial year they cover; the October 2022 Budget is
#' `"2022-23-oct"`.
#'
#' @section Data licence:
#' The tables are published by the Australian Government (the
#' Treasury and the Department of Finance) on data.gov.au, mostly
#' under Creative Commons Attribution licences. Each result records
#' the licence of its dataset; print it to see it.
#'
#' @keywords internal
"_PACKAGE"
