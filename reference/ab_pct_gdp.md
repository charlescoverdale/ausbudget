# Express AUD figures as a per cent of GDP

Divides AUD figures by nominal GDP for the same financial year, as the
budget papers do. GDP is the one each edition used: by default each row
of an ausbudget result is divided by the GDP of the edition it came from
(its outcome for past years, its forecast for later ones), so a forecast
is expressed against the economy expected at the time.

## Usage

``` r
ab_pct_gdp(x, edition = NULL, unit = NULL)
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
  (its `aud_m` rows). The `unit` column of ausbudget results says
  whether they are in AUD million or AUD thousand; keep it when you add
  rows up.

- edition:

  The edition whose GDP to use for every row: an identifier from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year or `"latest"`. Default `NULL` uses each row's own `edition`, or
  the latest edition when `x` has no `edition` column.

- unit:

  The unit of `value` when `x` has no `unit` column: `"aud_m"` (AUD
  million) or `"aud_thousand"`.

## Value

`x` with `value` as a per cent of GDP and `unit` set to `"pct_gdp"`
(added if `x` had no `unit` column). Rows whose year the edition does
not cover are `NA`, with a warning.

## Details

Nominal GDP is not published as a level in the budget papers. It is
recovered from historical table 1, which gives receipts and payments
both in AUD million and as a per cent of GDP; the shares are rounded to
0.1, so the GDP recovered is accurate to about 0.2 per cent.

Each row is divided by GDP for the whole financial year. The
year-to-date figures of
[`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md)
cover part of the year, so their shares grow as the year goes on; a
warning says so.

## See also

Other helpers:
[`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md),
[`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)

## Examples

``` r
# Health and defence spending as a share of the economy
ex <- ab_expenses(c("health", "defence"), editions = "latest")
ab_pct_gdp(ex)
#> # ausbudget: Expenses by function, 1 edition (per cent of GDP)
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 10  Columns: 9
#>    edition   released  series   label    year horizon estimate    unit    value
#> 1  2026-27 2026-05-12 defence Defence 2025-26      -1     TRUE pct_gdp 1.782484
#> 2  2026-27 2026-05-12 defence Defence 2026-27       0     TRUE pct_gdp 1.682146
#> 3  2026-27 2026-05-12 defence Defence 2027-28       1     TRUE pct_gdp 1.692199
#> 4  2026-27 2026-05-12 defence Defence 2028-29       2     TRUE pct_gdp 1.762465
#> 5  2026-27 2026-05-12 defence Defence 2029-30       3     TRUE pct_gdp 1.762222
#> 6  2026-27 2026-05-12  health  Health 2025-26      -1     TRUE pct_gdp 4.283540
#> 7  2026-27 2026-05-12  health  Health 2026-27       0     TRUE pct_gdp 4.424475
#> 8  2026-27 2026-05-12  health  Health 2027-28       1     TRUE pct_gdp 4.413736
#> 9  2026-27 2026-05-12  health  Health 2028-29       2     TRUE pct_gdp 4.336402
#> 10 2026-27 2026-05-12  health  Health 2029-30       3     TRUE pct_gdp 4.242181

# Company tax receipts against the GDP the latest MYEFO expects
co <- ab_receipts("company_tax", editions = "latest")
ab_pct_gdp(co)
#> # ausbudget: Receipts by head of revenue (cash), 1 edition (per cent of GDP)
#> # Source:    https://budget.gov.au/content/myefo/download/myefo-2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 5  Columns: 10
#>         edition  type   released      series       label    year horizon
#> 1 myefo-2026-27 myefo 2026-12-11 company_tax Company tax 2025-26      -1
#> 2 myefo-2026-27 myefo 2026-12-11 company_tax Company tax 2026-27       0
#> 3 myefo-2026-27 myefo 2026-12-11 company_tax Company tax 2027-28       1
#> 4 myefo-2026-27 myefo 2026-12-11 company_tax Company tax 2028-29       2
#> 5 myefo-2026-27 myefo 2026-12-11 company_tax Company tax 2029-30       3
#>   estimate    unit    value
#> 1    FALSE pct_gdp 5.079996
#> 2     TRUE pct_gdp 4.873630
#> 3     TRUE pct_gdp 4.669000
#> 4     TRUE pct_gdp 4.500577
#> 5     TRUE pct_gdp 4.526971

# Line items added up by portfolio: keep `unit` in the formula
p <- subset(ab_pbs("2026-27"), !component & year == "2026-27")
p <- aggregate(value ~ portfolio + unit + year, data = p, FUN = sum)
head(ab_pct_gdp(p))
#>                                           portfolio    unit    year      value
#> 1               Agriculture, Fisheries and Forestry pct_gdp 2026-27 0.12896573
#> 2                                Attorney-General's pct_gdp 2026-27 0.07811275
#> 3 Climate Change, Energy, the Environment and Water pct_gdp 2026-27 0.27552623
#> 4                                           Defence pct_gdp 2026-27 3.20630775
#> 5                                         Education pct_gdp 2026-27 2.28682413
#> 6                Employment and Workplace Relations pct_gdp 2026-27 0.20900661
```
