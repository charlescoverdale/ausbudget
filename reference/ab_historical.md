# Historical Australian Government fiscal data

Returns one of the eleven historical tables from Budget Paper No. 1
("Historical Australian Government Data") as a tidy long data frame. The
same call works across budgets: the statement moved between Statement 10
and Statement 11 and the published files changed layout four times, but
the table is chosen by what it measures. The tables are bundled with the
package, so no internet connection is needed;
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
shows when they were last refreshed from data.gov.au.

## Usage

``` r
ab_historical(table = "cash", budget = "latest")
```

## Arguments

- table:

  Which table: a key from
  [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
  such as `"cash"`, `"net_debt"` or `"accrual"`, or its number (1 to
  11).

- budget:

  Which budget's edition of the table: `"latest"` (default), a budget
  identifier from
  [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md)
  such as `"2025-26"`, or the year its financial year starts (`2025`).

## Value

An `ab_tbl` data frame, one row per year and series, with columns:

- budget:

  Budget edition the figures come from.

- table:

  Table key.

- sector:

  Institutional sector, `"general_government"` except in the sector
  tables.

- series:

  Series name, e.g. `"underlying_cash_balance"`.

- unit:

  `"aud_m"` (AUD million), `"pct_gdp"` (per cent of GDP),
  `"pct_real_growth"` (per cent real growth) or `"aud_real_per_capita"`.

- year:

  Financial year, e.g. `"2024-25"`.

- value:

  Numeric value; `NA` where the source marks the figure as not
  available, 0 where it marks it as nil.

- estimate:

  `TRUE` for years the budget reports as estimates rather than outcomes.

## Details

Budget Paper No. 1 notes that series are affected by changes in
accounting standards and classification over time: cash data before
1999-00 are on a different basis, and accrual data start in 1996-97.
Read the notes to the statement before comparing across those breaks.
The 2017-18, March and October 2022-23, and 2024-25 Budgets did not
publish these tables on data.gov.au, and the 2018-19 to 2020-21 Budgets
published tables 1, 3 and 4 only.

## See also

Other historical:
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
cash <- ab_historical("cash")
subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
#> # ausbudget: Budget 2026-27, Budget Paper No. 1, Table 11.1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/e8615266-48a4-4258-9c3b-9283f4c593cd/download/budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-14 (data.gov.au)
#> # Rows: 60  Columns: 8
#>      budget table             sector                  series    unit    year
#> 421 2026-27  cash general_government underlying_cash_balance pct_gdp 1970-71
#> 422 2026-27  cash general_government underlying_cash_balance pct_gdp 1971-72
#> 423 2026-27  cash general_government underlying_cash_balance pct_gdp 1972-73
#> 424 2026-27  cash general_government underlying_cash_balance pct_gdp 1973-74
#> 425 2026-27  cash general_government underlying_cash_balance pct_gdp 1974-75
#> 426 2026-27  cash general_government underlying_cash_balance pct_gdp 1975-76
#> 427 2026-27  cash general_government underlying_cash_balance pct_gdp 1976-77
#> 428 2026-27  cash general_government underlying_cash_balance pct_gdp 1977-78
#> 429 2026-27  cash general_government underlying_cash_balance pct_gdp 1978-79
#> 430 2026-27  cash general_government underlying_cash_balance pct_gdp 1979-80
#>     value estimate
#> 421   2.2    FALSE
#> 422   2.0    FALSE
#> 423   0.7    FALSE
#> 424   1.9    FALSE
#> 425   0.3    FALSE
#> 426  -1.8    FALSE
#> 427  -1.3    FALSE
#> 428  -1.9    FALSE
#> 429  -1.8    FALSE
#> 430  -1.0    FALSE
#> # ... with 50 more rows

# The same table as published in an earlier budget
ab_historical("net_debt", budget = "2019-20")
#> # ausbudget: Budget 2019-20, Budget Paper No. 1, Table 10.4: Net debt and net interest payments
#> # Source:    https://data.gov.au/data/dataset/2fe0ab1a-3161-477a-9175-5c829d80afab/resource/f9da94df-f572-4ac1-abf4-e8d4b811b8a9/download/budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2019-04-02 (data.gov.au)
#> # Rows: 212  Columns: 8
#>     budget    table             sector   series  unit    year value estimate
#> 1  2019-20 net_debt general_government net_debt aud_m 1970-71   344    FALSE
#> 2  2019-20 net_debt general_government net_debt aud_m 1971-72  -496    FALSE
#> 3  2019-20 net_debt general_government net_debt aud_m 1972-73  -790    FALSE
#> 4  2019-20 net_debt general_government net_debt aud_m 1973-74 -1851    FALSE
#> 5  2019-20 net_debt general_government net_debt aud_m 1974-75 -1901    FALSE
#> 6  2019-20 net_debt general_government net_debt aud_m 1975-76  -341    FALSE
#> 7  2019-20 net_debt general_government net_debt aud_m 1976-77   898    FALSE
#> 8  2019-20 net_debt general_government net_debt aud_m 1977-78  2896    FALSE
#> 9  2019-20 net_debt general_government net_debt aud_m 1978-79  4983    FALSE
#> 10 2019-20 net_debt general_government net_debt aud_m 1979-80  6244    FALSE
#> # ... with 202 more rows
```
