# Monthly Financial Statements of the Australian Government

Returns the Department of Finance Monthly Financial Statements for the
general government sector as a tidy long data frame: one row per line
item and month. Figures are year-to-date unless `ytd` is `FALSE`. Use
them to track the budget during the year, against the monthly profiles
published with each budget update. The statements are bundled with the
package;
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
shows the latest month held.

## Usage

``` r
ab_monthly(statement = "aggregates", profile = FALSE, years = NULL)
```

## Arguments

- statement:

  Which statement: `"aggregates"` (default; receipts, payments, cash and
  fiscal balances, net debt), `"operating"`, `"balance_sheet"`,
  `"cash_flow"`, `"taxation"` (taxation revenue and receipts by head) or
  `"functions"` (expenses by function).

- profile:

  If `TRUE`, return the budget's monthly profiles (the path the budget
  expected) instead of actuals. Profiles are published for the
  aggregates, operating, cash flow and taxation statements. Months whose
  profile was not published carry the actual, as the source does;
  `status` says which is which.

- years:

  Financial years to return, e.g. `c("2024-25", "2025-26")` or `2025`.
  Default `NULL` returns every year (from 2000-01 for the aggregates).

## Value

An `ab_tbl` data frame with columns `year` (financial year), `month`,
`period_end` (last day of the month), `ytd` (`TRUE` for year-to-date
figures), `status` (`"actual"`, or the profile's name, e.g.
`"budget profile"`, `"myefo profile"`), `section` (the heading the line
sits under), `series` (snake-case name), `label` (published label),
`unit` (`"aud_m"`) and `value`. Workbooks reported in AUD billion are
converted to million. Finance does not publish a June statement; the
year's outcome is in the Final Budget Outcome.

## Details

A line keeps one `series` name over the years where only its wording
changed; `label` holds the wording of the day. Where the sign or the
definition changed too, the names differ: `underlying_cash_receipts` and
`underlying_cash_payments` (2011-12 and 2012-13) are not `receipts` and
`payments`. Two lines of the 2006-07 operating statement are printed
twice in the source and appear twice here.

In 2022-23, which had two Budgets, `status` says which one a profile
belongs to: `"march budget profile"` or `"october budget profile"`.

## Examples

``` r
m <- ab_monthly("aggregates", years = "2025-26")
subset(m, series == "underlying_cash_balance")
#> # ausbudget: Monthly Financial Statements: Aggregates - Australian Government general government sector Monthly Financial Statements
#> # Source:    https://data.gov.au/data/dataset/2b690e28-8239-48c6-a71d-2658f37d51d7/resource/1e1e039e-c54d-4c59-973b-7b15cde2ed63/download/6.-aggregates.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-11-26
#> # Rows: 11  Columns: 10
#>       year     month period_end  ytd status section                  series
#> 23 2025-26      July 2025-07-31 TRUE actual         underlying_cash_balance
#> 24 2025-26    August 2025-08-31 TRUE actual         underlying_cash_balance
#> 25 2025-26 September 2025-09-30 TRUE actual         underlying_cash_balance
#> 26 2025-26   October 2025-10-31 TRUE actual         underlying_cash_balance
#> 27 2025-26  November 2025-11-30 TRUE actual         underlying_cash_balance
#> 28 2025-26  December 2025-12-31 TRUE actual         underlying_cash_balance
#> 29 2025-26   January 2026-01-31 TRUE actual         underlying_cash_balance
#> 30 2025-26  February 2026-02-28 TRUE actual         underlying_cash_balance
#> 31 2025-26     March 2026-03-31 TRUE actual         underlying_cash_balance
#> 32 2025-26     April 2026-04-30 TRUE actual         underlying_cash_balance
#>                      label  unit     value
#> 23 Underlying cash balance aud_m -13705.75
#> 24 Underlying cash balance aud_m -11589.08
#> 25 Underlying cash balance aud_m -21487.74
#> 26 Underlying cash balance aud_m -32874.92
#> 27 Underlying cash balance aud_m -24748.39
#> 28 Underlying cash balance aud_m -33818.21
#> 29 Underlying cash balance aud_m -48589.38
#> 30 Underlying cash balance aud_m -46653.42
#> 31 Underlying cash balance aud_m -30398.06
#> 32 Underlying cash balance aud_m -22942.80
#> # ... with 1 more rows
```
