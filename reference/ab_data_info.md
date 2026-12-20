# What the package holds, and when it was refreshed

ausbudget ships the budget tables, monthly statements and Portfolio
Budget Statements line items with the package, so it works without an
internet connection and gives the same answer on every machine. The
maintainer refreshes them from data.gov.au with `data-raw/refresh.R`.
This function lists every file held, with the date data.gov.au last
updated it, so you can cite exactly which release a number came from.

## Usage

``` r
ab_data_info()
```

## Value

An `ab_tbl` data frame with columns `source` (`"historical"`,
`"monthly"` or `"pbs"`), `edition` (the budget, statement or release),
`file` (the data.gov.au resource name), `updated` (date data.gov.au last
updated the file), `latest` (the most recent year, or month for the
monthly statements), `licence` and `url`. The date of the last refresh
is in the header.

## See also

Other budgets:
[`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md),
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)

## Examples

``` r
info <- ab_data_info()
info[info$source == "monthly", c("edition", "updated", "latest")]
#> # ausbudget: Data bundled in ausbudget, refreshed from data.gov.au on 20 December 2026
#> # Source:    https://data.gov.au
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International; Creative Commons Attribution 2.5 Australia
#> # Updated:   2026-12-20 (data.gov.au)
#> # Rows: 10  Columns: 3
#>                 edition    updated       latest
#> 25           aggregates 2026-11-26 October 2026
#> 26 aggregates (profile) 2026-11-26      2026-27
#> 27            operating 2026-11-26 October 2026
#> 28  operating (profile) 2026-11-26      2026-27
#> 29        balance_sheet 2026-11-26 October 2026
#> 30            cash_flow 2026-11-26 October 2026
#> 31  cash_flow (profile) 2026-11-26      2026-27
#> 32             taxation 2026-11-26 October 2026
#> 33   taxation (profile) 2026-11-26      2026-27
#> 34            functions 2026-11-26 October 2026
```
