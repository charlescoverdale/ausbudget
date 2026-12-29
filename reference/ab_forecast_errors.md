# Forecast errors for a fiscal series

Compares each Budget's and MYEFO's estimates with the outcome later
published. The error is the outcome minus the forecast, so a positive
error on the underlying cash balance means the year turned out better
than forecast.

## Usage

``` r
ab_forecast_errors(
  series = "underlying_cash_balance",
  unit = "pct_gdp",
  table = NULL,
  sector = "general_government",
  type = c("budget", "myefo"),
  outcome = c("latest", "first"),
  vintages = NULL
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
  Budget Outcomes report outcomes only; see `ab_forecast_errors()`.

- outcome:

  Which outcome to compare with: `"latest"` (default), the figure in the
  most recent edition that reports the year as an outcome, revisions
  included; or `"first"`, the first published outcome, normally the
  Final Budget Outcome for that year, which is closest to the data the
  forecasters were aiming at.

- vintages:

  Optional output of
  [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md),
  to compute errors for a subset of editions. Its series is used. Do not
  convert it with
  [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
  or
  [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
  first: outcomes are in the unit and prices the series was published
  in.

## Value

An `ab_tbl` data frame with columns `edition`, `type`, `released`,
`year`, `horizon`, `unit`, `forecast`, `outcome`, `outcome_edition`
(where the outcome comes from) and `error`, for every estimate whose
outcome is now known.

## Details

Outcomes come from the bundled Budgets, MYEFOs and Final Budget
Outcomes, so every year from 2016-17 has one. With `outcome = "latest"`
some of the error is definitional (later reclassification or accounting
changes) rather than a forecasting miss; `outcome = "first"` removes
most of that. Shares of GDP also move with revisions to GDP itself.

The per-person series are in the dollars of a year that moves, so each
forecast is scored only against an outcome in the same prices (`prices`
says which). Outcomes from 2024-25 on are published only in later
dollars, so forecasts in 2011-12 dollars for those years have no error.

Errors of the 2021-22 Budget have more decimals than the rest, because
its data file is unrounded (see
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)).
They are no more exact.

## See also

Other historical:
[`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md),
[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md),
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
aggregate(error ~ type + horizon, data = err, FUN = mean)
#>     type horizon       error
#> 1 budget      -1  0.69050845
#> 2 budget       0  1.44961126
#> 3  myefo       0  0.60000000
#> 4 budget       1  0.71787125
#> 5  myefo       1  0.02857143
#> 6 budget       2 -0.06416592
#> 7  myefo       2 -0.58333333
#> 8 budget       3 -0.16041918
#> 9  myefo       3 -0.60000000

# Against the first published outcome (the Final Budget Outcome)
first <- ab_forecast_errors("receipts", unit = "aud_m", outcome = "first")
```
