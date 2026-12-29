# Express AUD figures in real terms

Converts AUD figures to the prices of one financial year with the
consumer price index deflator Treasury uses for real growth in the
budget papers. The price index comes from one edition, by default the
latest, so figures from every edition are deflated alike: actual
inflation for years now past, the edition's forecasts beyond.

## Usage

``` r
ab_real(x, base_year = NULL, edition = "latest")
```

## Arguments

- x:

  A data frame with `year` (financial years) and `value` in AUD, such as
  the result of
  [`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md),
  [`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md),
  [`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md),
  [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  or
  [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
  (its `aud_m` rows).

- base_year:

  Financial year whose prices to express values in, e.g. `"2025-26"`.
  Default `NULL` is the latest year the edition reports as an outcome.

- edition:

  The edition whose price index to use: an identifier from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year or `"latest"` (default).

## Value

`x` with `value` in `base_year` prices and a `prices` column naming that
year. Rows whose year the price index does not cover are `NA`, with a
warning.

## Details

Historical table 1 publishes payments in AUD million and their real
growth, calculated "using the Consumer Price Index as the deflator". The
deflator's growth in each year is nominal growth over real growth, and
chaining it gives a price index from 1971-72 to the end of the forward
estimates. Real growth is rounded to 0.1, so the index carries a
rounding error of up to about 0.05 percentage points for each year
between a figure and the base year.

## See also

Other helpers:
[`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md),
[`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)

## Examples

``` r
# Every Budget's estimate of total receipts for its budget year, in
# today's prices
tr <- ab_receipts("total_receipts", editions = NULL)
tr <- subset(tr, type == "budget" & horizon == 0)
ab_real(tr)[, c("edition", "year", "value", "prices")]
#> # ausbudget: Receipts by head of revenue (cash), 20 editions (2025-26 prices)
#> # Source:    https://archive.budget.gov.au/2017-18/bp1/bp1.pdf and 19 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 11  Columns: 4
#>        edition    year    value  prices
#> 3      2017-18 2017-18 562041.2 2025-26
#> 14     2018-19 2018-19 604336.9 2025-26
#> 25     2019-20 2019-20 636106.9 2025-26
#> 35     2020-21 2020-21 574228.7 2025-26
#> 45     2021-22 2021-22 571368.7 2025-26
#> 55     2022-23 2022-23 606378.4 2025-26
#> 60 2022-23-oct 2022-23 672368.6 2025-26
#> 66     2023-24 2023-24 709909.1 2025-26
#> 76     2024-25 2024-25 724619.4 2025-26
#> 87     2025-26 2025-26 735353.0 2025-26
#> # ... with 1 more rows
```
