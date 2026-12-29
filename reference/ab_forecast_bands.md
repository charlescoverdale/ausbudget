# How uncertain is the latest forecast? Bands from past errors

Puts ranges around one edition's forecasts of a fiscal series, from the
errors of past forecasts at the same horizon. For each horizon the root
mean squared error of past Budget (or MYEFO) forecasts gives a band of
plus or minus 1.04 errors for 70 per cent and 1.64 for 90 per cent,
assuming errors are normal and centred on zero. Only outcomes published
by the day the edition came out are used, so the bands of an old edition
are the ones that could have been drawn then.

## Usage

``` r
ab_forecast_bands(
  series = "underlying_cash_balance",
  unit = "pct_gdp",
  table = NULL,
  sector = "general_government",
  edition = "latest",
  level = c(0.7, 0.9),
  outcome = c("first", "latest")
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

- edition:

  The edition whose forecasts to band: an identifier from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year, or `"latest"` (default), `"budget"` or `"myefo"` for the most
  recent of that kind. Its past errors come from editions of the same
  kind.

- level:

  Nominal coverage of each band, between 0 and 1. Default `c(0.7, 0.9)`.

- outcome:

  `"first"` (default) scores past forecasts against the first published
  outcome, normally the Final Budget Outcome, which leaves out later
  reclassifications; `"latest"` against the latest.

## Value

An `ab_tbl` data frame with columns `edition`, `year`, `horizon`,
`unit`, `forecast`, `errors` (how many past forecasts at that horizon
had an outcome by the edition's release), `rmse`, `bias` (mean past
error; the bands do not adjust for it), `level`, `lower` and `upper`.

## Details

Each Budget publishes Treasury's own 70 and 90 per cent confidence
intervals for real and nominal GDP, receipts, payments and the
underlying cash balance, in the statement on forecasting performance and
sensitivity analysis (Statement 8 in 2026-27). They use the errors of
Budgets back to the late 1990s. Cite those where they cover what you
need. This function is for the series, horizons and MYEFOs they leave
out.

It has far less to go on: the package holds Budgets and MYEFOs from
2017-18, so each horizon rests on fewer than ten past forecasts, and the
longest horizons on the fewest. The pandemic years produced the largest
misses and dominate the errors. Read the bands as a guide to the size of
past misses, not as probabilities. So few errors also make the bands too
narrow: even if the errors were normal, a 90 per cent band would hold
the outcome about 84 per cent of the time with five past errors, and 87
per cent with nine. Bands are `NA` where fewer than two past errors
exist.

The per-person series are in the dollars of a year that moves, so past
errors and the forecast are often in different prices; they are not
accepted here.

## See also

Other historical:
[`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md),
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
b <- ab_forecast_bands("underlying_cash_balance", unit = "pct_gdp")
b
#> # ausbudget: Forecast bands: underlying_cash_balance (pct_gdp), MYEFO 2026-27, from past myefo errors
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip and 22 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 8  Columns: 11
#>         edition    year horizon    unit forecast errors     rmse        bias
#> 1 myefo-2026-27 2026-27       0 pct_gdp     -0.8      8 2.342008  0.57500000
#> 2 myefo-2026-27 2026-27       0 pct_gdp     -0.8      8 2.342008  0.57500000
#> 3 myefo-2026-27 2027-28       1 pct_gdp     -1.1      7 3.995176  0.01428571
#> 4 myefo-2026-27 2027-28       1 pct_gdp     -1.1      7 3.995176  0.01428571
#> 5 myefo-2026-27 2028-29       2 pct_gdp     -1.4      6 4.341659 -0.60000000
#> 6 myefo-2026-27 2028-29       2 pct_gdp     -1.4      6 4.341659 -0.60000000
#> 7 myefo-2026-27 2029-30       3 pct_gdp     -0.9      5 3.777565 -0.62000000
#> 8 myefo-2026-27 2029-30       3 pct_gdp     -0.9      5 3.777565 -0.62000000
#>   level     lower    upper
#> 1   0.7 -3.227335 1.627335
#> 2   0.9 -4.652260 3.052260
#> 3   0.7 -5.240733 3.040733
#> 4   0.9 -7.671479 5.471479
#> 5   0.7 -5.899840 3.099840
#> 6   0.9 -8.541393 5.741393
#> 7   0.7 -4.815195 3.015195
#> 8   0.9 -7.113542 5.313542

# Net debt bands around the latest Budget
ab_forecast_bands("net_debt", unit = "pct_gdp", edition = "budget",
  level = 0.9)
#> # ausbudget: Forecast bands: net_debt (pct_gdp), Budget 2026-27, from past budget errors
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip and 22 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 5  Columns: 11
#>   edition    year horizon    unit forecast errors      rmse      bias level
#> 1 2026-27 2025-26      -1 pct_gdp     18.8      8  2.041139 -1.222753   0.9
#> 2 2026-27 2026-27       0 pct_gdp     19.9      9  6.713437 -3.606841   0.9
#> 3 2026-27 2027-28       1 pct_gdp     21.0      8 11.993880 -5.508139   0.9
#> 4 2026-27 2028-29       2 pct_gdp     21.8      7 14.799736 -5.980240   0.9
#> 5 2026-27 2029-30       3 pct_gdp     21.9      5 16.270228 -4.663278   0.9
#>       lower    upper
#> 1 15.442625 22.15737
#> 2  8.857379 30.94262
#> 3  1.271822 40.72818
#> 4 -2.543400 46.14340
#> 5 -4.862143 48.66214
```
