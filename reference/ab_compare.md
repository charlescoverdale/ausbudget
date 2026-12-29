# What changed between two editions

Lines up two ausbudget results for different editions, such as a Budget
and the MYEFO that follows it, and returns each figure before and after
with the change. Works on any result with one row for each combination
of its identifying columns, such as those of
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
[`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md),
[`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md)
and
[`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md).
Add up
[`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
line items first, since their wording changes from one release to the
next (see the last example).

## Usage

``` r
ab_compare(before, after)
```

## Arguments

- before, after:

  Results for one edition each, e.g. `ab_receipts(editions = "2026-27")`
  and `ab_receipts(editions = "myefo-2026-27")`.

## Value

An `ab_tbl` data frame with the identifying columns (such as `table`,
`series`, `unit` and `year`), then `before`, `after` and `change` (after
less before). A figure published in only one of the two has `NA` for the
other. It is an error if no row of one matches a row of the other, if
the two are in different prices (one from
[`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
and one not, say), or if only one has a `unit` column.

## See also

Other helpers:
[`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md),
[`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)

## Examples

``` r
# How the MYEFO revised the Budget's receipts
bud <- ab_receipts(c("company_tax", "gst"), editions = "2026-27")
myefo <- ab_receipts(c("company_tax", "gst"), editions = "myefo-2026-27")
ab_compare(bud, myefo)
#> # ausbudget: Changes from Budget 2026-27 to MYEFO 2026-27
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf and 1 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 12  Columns: 6
#>         series    year  unit before  after change
#> 1  company_tax 2024-25 aud_m 138762     NA     NA
#> 2  company_tax 2025-26 aud_m 148500 149222    722
#> 3  company_tax 2026-27 aud_m 154000 150700  -3300
#> 4  company_tax 2027-28 aud_m 151700 148200  -3500
#> 5  company_tax 2028-29 aud_m 148700 149500    800
#> 6  company_tax 2029-30 aud_m 151600 158500   6900
#> 7          gst 2024-25 aud_m  90322     NA     NA
#> 8          gst 2025-26 aud_m  96341  96105   -236
#> 9          gst 2026-27 aud_m 103249 101863  -1386
#> 10         gst 2027-28 aud_m 107868 106930   -938
#> # ... with 2 more rows

# Revisions to the cash table between the last two Budgets
ab_compare(ab_historical("cash", "2025-26"), ab_historical("cash", "2026-27"))
#> # ausbudget: Changes from Budget 2025-26 to Budget 2026-27
#> # Source:    https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e48637/resource/b9c368f4-f7de-4a44-9917-338f596a2b85/download/bp1.zip and 1 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-14
#> # Rows: 480  Columns: 8
#>    table             sector   series  unit    year before after change
#> 1   cash general_government receipts aud_m 1970-71   8290  8290      0
#> 2   cash general_government receipts aud_m 1971-72   9135  9135      0
#> 3   cash general_government receipts aud_m 1972-73   9735  9735      0
#> 4   cash general_government receipts aud_m 1973-74  12228 12228      0
#> 5   cash general_government receipts aud_m 1974-75  15643 15643      0
#> 6   cash general_government receipts aud_m 1975-76  18727 18727      0
#> 7   cash general_government receipts aud_m 1976-77  21890 21890      0
#> 8   cash general_government receipts aud_m 1977-78  24019 24019      0
#> 9   cash general_government receipts aud_m 1978-79  26129 26129      0
#> 10  cash general_government receipts aud_m 1979-80  30321 30321      0
#> # ... with 470 more rows

# Program expenses by department, added up from the line items
total <- function(budget) {
  p <- subset(ab_pbs(budget), !component & year == "2026-27")
  aggregate(value ~ entity + unit + year, data = p, FUN = sum)
}
ab_compare(total("2025-26"), total("2026-27"))
#> # ausbudget: Changes from before to after
#> # Rows: 168  Columns: 6
#>                                               entity         unit    year
#> 1                         Aboriginal Hostels Limited aud_thousand 2026-27
#> 2                     Administrative Review Tribunal aud_thousand 2026-27
#> 3            Aged Care Quality and Safety Commission aud_thousand 2026-27
#> 4                              AgriFutures Australia aud_thousand 2026-27
#> 5  Asbestos and Silica Safety and Eradication Agency aud_thousand 2026-27
#> 6                      Attorney-General's Department aud_thousand 2026-27
#> 7     Australia Naval Nucelar Power Safety Regulator aud_thousand 2026-27
#> 8                Australian Broadcasting Corporation aud_thousand 2026-27
#> 9                    Australian Bureau of Statistics aud_thousand 2026-27
#> 10             Australian Centre for Disease Control aud_thousand 2026-27
#>     before   after change
#> 1    76646   88596  11950
#> 2   277800  396327 118527
#> 3   211822  350692 138870
#> 4    59366      NA     NA
#> 5     6291    6014   -277
#> 6   915484  995033  79549
#> 7       NA   50690     NA
#> 8  1365152 1385569  20417
#> 9   800215  797904  -2311
#> 10      NA  242796     NA
#> # ... with 158 more rows
```
