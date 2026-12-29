# List the budget editions ausbudget knows about

One row per budget, with the date it was delivered, the data.gov.au
dataset that carries its Portfolio Budget Statements tables, and which
parts of it are held. Budgets from 2017-18 have everything; for the
2014-15 to 2016-17 Budgets only the Portfolio Budget Statements line
items are held.
[`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)
lists the MYEFOs and Final Budget Outcomes as well.

## Usage

``` r
ab_budgets()
```

## Value

A data frame with columns `budget` (identifier used by the other
functions), `label`, `released` (date delivered), `historical` (whether
the historical tables are held), `hist_statement` (the Budget Paper No.
1 statement that holds them, where data.gov.au carries it), `pbs`
(whether Portfolio Budget Statements line items are held) and `slug`
(the data.gov.au dataset).

## Details

The data for every budget listed are bundled with the package. When a
new budget is released, the maintainer's refresh finds it and it appears
here in the next version.

## See also

Other budgets:
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md),
[`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)

## Examples

``` r
ab_budgets()
#>         budget                    label   released historical hist_statement
#> 1      2014-15           Budget 2014-15 2014-05-13      FALSE           <NA>
#> 2      2015-16           Budget 2015-16 2015-05-12      FALSE           <NA>
#> 3      2016-17           Budget 2016-17 2016-05-03      FALSE           <NA>
#> 4      2017-18           Budget 2017-18 2017-05-09       TRUE           <NA>
#> 5      2018-19           Budget 2018-19 2018-05-08       TRUE             11
#> 6      2019-20           Budget 2019-20 2019-04-02       TRUE             10
#> 7      2020-21           Budget 2020-21 2020-10-06       TRUE             11
#> 8      2021-22           Budget 2021-22 2021-05-11       TRUE             11
#> 9      2022-23   Budget 2022-23 (March) 2022-03-29       TRUE           <NA>
#> 10 2022-23-oct Budget 2022-23 (October) 2022-10-25       TRUE           <NA>
#> 11     2023-24           Budget 2023-24 2023-05-09       TRUE             11
#> 12     2024-25           Budget 2024-25 2024-05-14       TRUE           <NA>
#> 13     2025-26           Budget 2025-26 2025-03-25       TRUE             10
#> 14     2026-27           Budget 2026-27 2026-05-12       TRUE             11
#>     pbs
#> 1  TRUE
#> 2  TRUE
#> 3  TRUE
#> 4  TRUE
#> 5  TRUE
#> 6  TRUE
#> 7  TRUE
#> 8  TRUE
#> 9  TRUE
#> 10 TRUE
#> 11 TRUE
#> 12 TRUE
#> 13 TRUE
#> 14 TRUE
#>                                                                          slug
#> 1                                              budget-2014-15-tables-and-data
#> 2                                              budget-2015-16-tables-and-data
#> 3                                              budget-2016-17-tables-and-data
#> 4                                              budget-2017-18-tables-and-data
#> 5                                                              budget-2018-19
#> 6          budget-2019-20-and-portfolio-budget-statements-pbs-tables-and-data
#> 7          budget-2020-21-and-portfolio-budget-statements-pbs-tables-and-data
#> 8          budget-2021-22-and-portfolio-budget-statements-pbs-tables-and-data
#> 9          budget-2022-23-and-portfolio-budget-statements-pbs-tables-and-data
#> 10 budget-2022-23-and-portfolio-budget-statements-pbs-tables-and-data-october
#> 11         budget-2023-24-and-portfolio-budget-statements-pbs-tables-and-data
#> 12       budget-2024-2025-and-portfolio-budget-statements-pbs-tables-and-data
#> 13       budget-2025-2026-and-portfolio-budget-statements-pbs-tables-and-data
#> 14       budget-2026-2027-and-portfolio-budget-statements-pbs-tables-and-data
```
