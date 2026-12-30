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
  profile was not published carry the actual; `status` says which is
  which.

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
changed; `label` holds the wording of the day. Some lines that read
alike measure different things, and have different names:
`underlying_cash_receipts` and `underlying_cash_payments` (2011-12 and
2012-13) are not `receipts` and `payments`.

The statements to 2006-07 leave the GST out of revenue, and the grants
that pass it to the states out of expenses. The lines this affects end
in `_excl_gst` for those years: `revenue_excl_gst` and
`expenses_excl_gst` in the aggregates, the totals of the operating and
functions statements, indirect tax, and general purpose inter-government
transactions. Expenses to May were AUD 204 billion in 2006-07 without
the GST and AUD 253 billion in 2007-08 with it. Lines found only in
those years, such as `income`, leave it out too, and `gst` in the
operating statement is 0, as printed.

The accounting basis changed in the same year. The source puts revenue,
expenses and net assets on the basis of accounting standard AAS 31 to
2004-05 and of the Australian equivalents to international standards in
2005-06 and 2006-07, and the 2007-08 operating statement and balance
sheet on that of government finance statistics. Lines that keep their
name, such as `total_assets` and `depreciation_and_amortisation`, can
jump for that reason.

Two lines of the 2006-07 operating statement are printed twice in the
source and appear twice here.

In 2022-23, which had two Budgets, `status` says which one a profile
belongs to: `"march budget profile"` or `"october budget profile"`.

Four slips in Finance's profile workbooks are put right here. The
aggregates for July 2025, marked actual, are the month less the whole of
2024-25: receipts of minus AUD 658 billion. In the 2015-16 tax profile,
July to September, company, superannuation fund, resource rent and
fringe benefits tax stand under each other's names. The petroleum
resource rent tax for September 2013 includes the minerals one. Months
marked actual now hold the figure in the actual statement, and August
and September 2015 the profile that Finance printed in its statements of
the time. For July and August 2013 the petroleum line holds both
resource rent taxes, and is named `resource_rent_taxes` here as in the
actual statement. The budget profile for October 2013 seems to do the
same (AUD 1,552 million, against 1,152 million for November), and is
left as it is.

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
