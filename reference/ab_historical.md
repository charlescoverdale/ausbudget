# Historical Australian Government fiscal data

Downloads one of the eleven historical tables from Budget Paper No. 1
("Historical Australian Government Data") and returns it as a tidy long
data frame. The same call works across budgets: the statement moved
between Statement 10 and Statement 11 and the published files changed
layout four times, but the table is chosen by what it measures.

## Usage

``` r
ab_historical(table = "cash", budget = "latest", cache = TRUE)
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

- cache:

  Keep downloaded files in the cache (see
  [`ab_cache_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_cache_info.md)).
  Default `TRUE`.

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
  available.

- estimate:

  `TRUE` for years the budget reports as estimates rather than outcomes.

## Details

Budget Paper No. 1 notes that series are affected by changes in
accounting standards and classification over time: cash data before
1999-00 are on a different basis, and accrual data start in 1996-97.
Read the notes to the statement before comparing across those breaks.
The October 2022-23 and March 2022-23 Budgets and the 2024-25 Budget did
not publish these tables on data.gov.au.

## See also

Other historical:
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
# \donttest{
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
cash <- ab_historical("cash")
subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
#> # ausbudget: Budget 2026-27, Budget Paper No. 1, Table 11.1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/e8615266-48a4-4258-9c3b-9283f4c593cd/download/budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Retrieved: 2026-12-20 14:11 UTC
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
options(op)
# }
```
