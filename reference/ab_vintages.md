# One series as published in every Budget and MYEFO

Each Budget's and MYEFO's historical tables end with the estimates for
the current year and the forward years. Stacking the same series from
successive editions gives its forecast vintages: what each Budget and
each mid-year update expected, next to what later happened.

## Usage

``` r
ab_vintages(
  series = "underlying_cash_balance",
  unit = "pct_gdp",
  table = NULL,
  sector = "general_government",
  type = c("budget", "myefo"),
  editions = NULL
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

  Table key holding the series. Default `NULL` finds it: the cash table
  (table 1) if it holds the series in that unit, otherwise the one table
  that does.

- sector:

  Institutional sector. Default `"general_government"`.

- type:

  Which kinds of edition: `"budget"`, `"myefo"` or both (default). Final
  Budget Outcomes report outcomes only; see
  [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md).

- editions:

  Editions to include: identifiers from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
  `"latest"` for the most recent of that kind. Default `NULL` uses every
  edition of the chosen types that holds the table.

## Value

An `ab_tbl` data frame with columns `edition`, `type`, `released`
(publication date), `year`, `horizon`, `unit`, `value` and `estimate`
(and `prices` for the per-person series: the year whose dollars each
edition uses). `horizon` counts years from the edition's own financial
year: in a Budget, -1 is the year under way, 0 the budget year and 1 to
3 the forward estimates; in a MYEFO, 0 is the year under way (about half
elapsed) and 1 to 3 the years after. Negative values below the first
estimate are history. The October 2020 and October 2022 Budgets were
delivered after the previous year's outcome, so their first estimate is
the budget year itself.

## See also

Other historical:
[`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md),
[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md),
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)

## Examples

``` r
ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
subset(ucb, horizon == 0 & type == "budget")
#> # ausbudget: Forecast vintages: underlying_cash_balance (pct_gdp), 20 editions
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip and 22 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 11  Columns: 8
#>         edition   type   released    year horizon    unit      value estimate
#> 48      2017-18 budget 2017-05-09 2017-18       0 pct_gdp  -1.600000     TRUE
#> 151     2018-19 budget 2018-05-08 2018-19       0 pct_gdp  -0.800000     TRUE
#> 256     2019-20 budget 2019-04-02 2019-20       0 pct_gdp   0.400000     TRUE
#> 363     2020-21 budget 2020-10-06 2020-21       0 pct_gdp -11.000000     TRUE
#> 472     2021-22 budget 2021-05-11 2021-22       0 pct_gdp  -4.996113     TRUE
#> 583     2022-23 budget 2022-03-29 2022-23       0 pct_gdp  -3.400000     TRUE
#> 639 2022-23-oct budget 2022-10-25 2022-23       0 pct_gdp  -1.500000     TRUE
#> 696     2023-24 budget 2023-05-09 2023-24       0 pct_gdp  -0.500000     TRUE
#> 811     2024-25 budget 2024-05-14 2024-25       0 pct_gdp  -1.000000     TRUE
#> 928     2025-26 budget 2025-03-25 2025-26       0 pct_gdp  -1.500000     TRUE
#> # ... with 1 more rows
```
