# What the package holds, and when it was refreshed

ausbudget ships the historical tables, economic forecasts and budget
statements tables of every Budget, MYEFO and Final Budget Outcome, the
Consolidated Financial Statements, the monthly statements and the
Portfolio Budget Statements line items with the package, so it works
without an internet connection and gives the same answer on every
machine. The maintainer refreshes them from data.gov.au and
budget.gov.au with `data-raw/refresh.R`. This function lists every file
held, with its date, so you can cite exactly which release a number came
from.

## Usage

``` r
ab_data_info()
```

## Value

An `ab_tbl` data frame with columns `source` (`"historical"`,
`"economy"`, `"statements"`, `"cfs"`, `"monthly"` or `"pbs"`), `edition`
(the Budget, MYEFO, Final Budget Outcome, statement or release), `file`
(the resource or document name), `updated` (date the publisher last
updated the file, or the release date for a budget.gov.au document),
`latest` (the most recent year, or month for the monthly statements),
`licence` and `url`. The date of the last refresh is in the header.

## See also

Other budgets:
[`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md),
[`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)

## Examples

``` r
info <- ab_data_info()
info[info$source == "monthly", c("edition", "updated", "latest")]
#> # ausbudget: Data bundled in ausbudget, refreshed on 20 December 2026
#> # Source:    https://data.gov.au and 1 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International; Creative Commons Attribution 2.5 Australia
#> # Updated:   2026-12-20
#> # Rows: 10  Columns: 3
#>                  edition    updated       latest
#> 93            aggregates 2026-11-26 October 2026
#> 94  aggregates (profile) 2026-11-26      2026-27
#> 95             operating 2026-11-26 October 2026
#> 96   operating (profile) 2026-11-26      2026-27
#> 97         balance_sheet 2026-11-26 October 2026
#> 98             cash_flow 2026-11-26 October 2026
#> 99   cash_flow (profile) 2026-11-26      2026-27
#> 100             taxation 2026-11-26 October 2026
#> 101   taxation (profile) 2026-11-26      2026-27
#> 102            functions 2026-11-26 October 2026
```
