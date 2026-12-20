# Forecast errors for a fiscal series

Compares each budget's estimates with the outcome later published, taken
from the latest budget's historical tables. The error is the outcome
minus the forecast, so a positive error on the underlying cash balance
means the budget turned out better than forecast.

## Usage

``` r
ab_forecast_errors(
  series = "underlying_cash_balance",
  unit = "pct_gdp",
  table = "cash",
  sector = "general_government",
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

  Table key holding the series. Default `"cash"`.

- sector:

  Institutional sector. Default `"general_government"`.

- vintages:

  Optional output of
  [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md).
  Outcomes are taken from the most recent budget it contains, so do not
  drop the latest budget from it.

## Value

An `ab_tbl` data frame with columns `budget`, `released`, `year`,
`horizon`, `forecast`, `outcome` and `error`, for every estimate whose
outcome is now known.

## Details

Outcomes come from the most recent budget, which incorporates revisions
and any reclassification since the forecast was made. Some of the error
is therefore definitional rather than a forecasting miss; the Budget
Paper No. 1 notes describe the breaks. Shares of GDP also move with
revisions to GDP itself.

## See also

Other historical:
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
aggregate(error ~ horizon, data = err, FUN = mean)
#>   horizon       error
#> 1      -1  0.68291521
#> 2       0  1.07922252
#> 3       1 -0.14783175
#> 4       2  0.02166815
#> 5       3  0.96926644
```
