# Audited outcomes: the Consolidated Financial Statements

Returns the Australian Government's Consolidated Financial Statements,
the audited accounts the Department of Finance publishes each year after
the Final Budget Outcome, as a series from 2007-08: the operating
statement (revenue, expenses, the net operating and fiscal balances),
the balance sheet (assets, liabilities, net worth) and the cash flow
statement, for the general government sector and the whole of the
Australian Government.

## Usage

``` r
ab_financial_statements(
  statement = c("income", "balance", "cash"),
  sector = c("general_government", "australian_government"),
  series = NULL
)
```

## Arguments

- statement:

  `"income"` (default) for the operating statement, `"balance"` for the
  balance sheet or `"cash"` for the cash flow statement.

- sector:

  `"general_government"` (default) or `"australian_government"` (all
  sectors, consolidated).

- series:

  Series to keep, e.g. `"total_revenue"` or `"net_operating_balance"`.
  Default `NULL` keeps all.

## Value

An `ab_tbl` data frame, in AUD million, with columns `statement`,
`sector`, `series`, `label`, `year` (the financial year ended 30 June;
for the balance sheet, the position at its end), `unit` (`"aud_m"`) and
`value`. Series appear in the order of the statement. A label printed
under two headings with different figures, such as "Other financing" in
the cash flow statement, is named after its heading
(`net_cash_received_other_financing`).

## Details

The statements are prepared under the Australian Accounting Standards
and the Government Finance Statistics framework, audited by the
Australian National Audit Office. They are the final word on an outcome,
a few months after the Final Budget Outcome. Their cash surplus is not
the underlying cash balance of the budget papers (which excludes net
Future Fund earnings up to 2019-20 and is defined slightly differently);
the net operating balance and fiscal balance are comparable with the
accrual table of
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md).
Line items have changed over time, as the workbook's notes record: for
example leases replace other borrowings from 2019-20.

## See also

Other historical:
[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md),
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
fs <- ab_financial_statements("income", series = "net_operating_balance")
fs
#> # ausbudget: Consolidated Financial Statements, operating statement, general government
#> # Source:    https://data.gov.au/data/dataset/93881fc9-1b6b-42f6-a21a-3448673510c0/resource/faf794f6-b3c7-4c99-a826-f6a5ade44ee3/download/historical-dataset-2026-version-for-publication.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-12-11
#> # Rows: 19  Columns: 7
#>    statement             sector                series                 label
#> 1     income general_government net_operating_balance Net operating balance
#> 2     income general_government net_operating_balance Net operating balance
#> 3     income general_government net_operating_balance Net operating balance
#> 4     income general_government net_operating_balance Net operating balance
#> 5     income general_government net_operating_balance Net operating balance
#> 6     income general_government net_operating_balance Net operating balance
#> 7     income general_government net_operating_balance Net operating balance
#> 8     income general_government net_operating_balance Net operating balance
#> 9     income general_government net_operating_balance Net operating balance
#> 10    income general_government net_operating_balance Net operating balance
#>       year  unit     value
#> 1  2007-08 aud_m  23866.62
#> 2  2008-09 aud_m -25884.00
#> 3  2009-10 aud_m -47267.00
#> 4  2010-11 aud_m -46624.00
#> 5  2011-12 aud_m -39188.00
#> 6  2012-13 aud_m -23119.00
#> 7  2013-14 aud_m -40587.00
#> 8  2014-15 aud_m -37767.00
#> 9  2015-16 aud_m -34396.00
#> 10 2016-17 aud_m -32359.00
#> # ... with 9 more rows

# Net worth of the whole of government
bs <- ab_financial_statements("balance", sector = "australian_government",
  series = "net_worth")
tail(bs)
#> # ausbudget: Consolidated Financial Statements, balance sheet, Australian Government
#> # Source:    https://data.gov.au/data/dataset/93881fc9-1b6b-42f6-a21a-3448673510c0/resource/faf794f6-b3c7-4c99-a826-f6a5ade44ee3/download/historical-dataset-2026-version-for-publication.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-12-11
#> # Rows: 6  Columns: 7
#>    statement                sector    series     label    year  unit   value
#> 14   balance australian_government net_worth Net worth 2020-21 aud_m -743220
#> 15   balance australian_government net_worth Net worth 2021-22 aud_m -607174
#> 16   balance australian_government net_worth Net worth 2022-23 aud_m -570224
#> 17   balance australian_government net_worth Net worth 2023-24 aud_m -573662
#> 18   balance australian_government net_worth Net worth 2024-25 aud_m -641070
#> 19   balance australian_government net_worth Net worth 2025-26 aud_m -665749
```
