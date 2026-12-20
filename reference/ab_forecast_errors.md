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
  vintages = NULL,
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

- vintages:

  Optional output of
  [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md),
  to avoid downloading again.

- cache:

  Keep downloaded files in the cache. Default `TRUE`.

## Value

An `ab_tbl` data frame with columns `budget`, `released`, `year`,
`horizon`, `forecast`, `outcome` and `error`, for every estimate whose
outcome is now known.

## Details

Outcomes come from the most recent budget, which incorporates revisions
and any reclassification since the forecast was made. Some of the error
is therefore definitional rather than a forecasting miss; the Budget
Paper No. 1 notes describe the breaks.

## See also

Other historical:
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
# \donttest{
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
#> ℹ Downloading <https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18a…
#> ✔ Downloading <https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18a…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/2fe0ab1a-3161-477a-9175-5c829d8…
#> ✔ Downloading <https://data.gov.au/data/dataset/2fe0ab1a-3161-477a-9175-5c829d8…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/86d7d307-92e2-48d9-b375-4806850…
#> ✔ Downloading <https://data.gov.au/data/dataset/86d7d307-92e2-48d9-b375-4806850…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/98039365-ae78-4290-8d7c-eb0a4fc…
#> ✔ Downloading <https://data.gov.au/data/dataset/98039365-ae78-4290-8d7c-eb0a4fc…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/9dc4136b-8daa-44a9-af0e-ace9dba…
#> ✔ Downloading <https://data.gov.au/data/dataset/9dc4136b-8daa-44a9-af0e-ace9dba…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e…
#> ✔ Downloading <https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e…
#> 
#> ℹ Downloading <https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee…
#> ✔ Downloading <https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee…
#> 
aggregate(error ~ horizon, data = err, FUN = mean)
#>   horizon       error
#> 1      -1  0.68291521
#> 2       0  1.07922252
#> 3       1 -0.14783175
#> 4       2  0.02166815
#> 5       3  0.96926644
options(op)
# }
```
