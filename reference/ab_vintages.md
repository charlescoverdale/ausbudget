# One series as published in every budget

Each budget's historical tables end with the estimates for the current
year, the budget year and three forward years. Stacking the same series
from successive budgets gives its forecast vintages: what each budget
expected, next to what later happened.

## Usage

``` r
ab_vintages(
  series = "underlying_cash_balance",
  unit = "pct_gdp",
  table = "cash",
  sector = "general_government",
  budgets = NULL,
  cache = TRUE
)
```

## Arguments

- series:

  Series name, e.g. `"underlying_cash_balance"`. See
  [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
  for the series in each table.

- unit:

  Unit, e.g. `"pct_gdp"` (default) or `"aud_m"`.

- table:

  Table key holding the series. Default `"cash"`.

- sector:

  Institutional sector. Default `"general_government"`.

- budgets:

  Budget identifiers to include. Default `NULL` uses every budget that
  published the table.

- cache:

  Keep downloaded files in the cache. Default `TRUE`.

## Value

An `ab_tbl` data frame with columns `budget`, `released` (date the
budget was delivered), `year`, `horizon` (years after the budget year:
-1 is the year under way, 0 the budget year, 1 to 3 the forward
estimates; negative values below -1 are history), `value` and
`estimate`.

## Details

Tables 2 and 5 to 11 are on data.gov.au from the 2021-22 Budget only;
tables 1, 3 and 4 go back to 2018-19. Budgets without the table are
skipped with a message.

## See also

Other historical:
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)

## Examples

``` r
# \donttest{
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
subset(ucb, horizon == 0)
#> # ausbudget: Forecast vintages: underlying_cash_balance (pct_gdp), 7 budgets
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip ; https://data.gov.au/data/dataset/2fe0ab1a-3161-477a-9175-5c829d80afab/resource/f9da94df-f572-4ac1-abf4-e8d4b811b8a9/download/budget-paper-no.1-tables.zip ; https://data.gov.au/data/dataset/86d7d307-92e2-48d9-b375-480685056673/resource/37cd2538-9103-4fc3-9bbb-a9fb06b94174/download/budget-paper-no.1-tables.zip ; https://data.gov.au/data/dataset/98039365-ae78-4290-8d7c-eb0a4fcbd52b/resource/b2873ae2-13c6-4a27-b138-0eb64e1c87b6/download/2021-22-budget-paper-no.1-tables.zip ; https://data.gov.au/data/dataset/9dc4136b-8daa-44a9-af0e-ace9dba41905/resource/a959daa6-102d-4691-9e09-4a3673b32ffe/download/2023-24-budget-paper-no.1-tables.zip ; https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e48637/resource/b9c368f4-f7de-4a44-9917-338f596a2b85/download/bp1.zip ; https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/e8615266-48a4-4258-9c3b-9283f4c593cd/download/budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Retrieved: 2026-12-20 14:11 UTC
#> # Rows: 7  Columns: 6
#>      budget   released    year horizon      value estimate
#> 49  2018-19 2018-05-08 2018-19       0  -0.800000     TRUE
#> 102 2019-20 2019-04-02 2019-20       0   0.400000     TRUE
#> 156 2020-21 2020-10-06 2020-21       0 -11.000000     TRUE
#> 211 2021-22 2021-05-11 2021-22       0  -4.996113     TRUE
#> 268 2023-24 2023-05-09 2023-24       0  -0.500000     TRUE
#> 327 2025-26 2025-03-25 2025-26       0  -1.500000     TRUE
#> 387 2026-27 2026-05-12 2026-27       0  -1.000000     TRUE
options(op)
# }
```
