# Program expenses from the Portfolio Budget Statements

Downloads the program expense line items that the Department of Finance
compiles from every entity's Portfolio Budget Statements (or Portfolio
Additional Estimates Statements) and returns them in long form: one row
per line item and year. This is the most granular public view of where
Commonwealth money goes, by portfolio, entity, outcome and program.

## Usage

``` r
ab_pbs(budget = "latest", stage = c("budget", "additional"), cache = TRUE)
```

## Arguments

- budget:

  For `stage = "budget"`, the budget: `"latest"` (default), an
  identifier from
  [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md)
  such as `"2025-26"`, or its start year. For `stage = "additional"`,
  the financial year of the Additional Estimates. Line items are on
  data.gov.au from the 2017-18 Budget and the 2019-20 Additional
  Estimates (none for the 2022-23 Additional Estimates).

- stage:

  `"budget"` (Portfolio Budget Statements, default) or `"additional"`
  (Portfolio Additional Estimates Statements, tabled around February).

- cache:

  Keep downloaded files in the cache. Default `TRUE`.

## Value

An `ab_tbl` data frame with columns `budget`, `stage`, `portfolio`,
`entity`, `outcome`, `program`, `expense_type`, `appropriation_type`,
`description` (`NA` where the release has none), `year`, `basis` (what
the figure is, e.g. `"actual_expenses"` or `"forward_estimate"`, where
the release says; otherwise `NA`), `value` (AUD thousand, as published),
`source_document` and `source_table`.

## Details

Program names and outcome statements change between budgets as entities
restructure, so matching programs across years needs care. Values are
AUD thousand (the tables' "\$'000"). Footnote markers such as "(a)" are
removed from the text columns, and `expense_type` is put in sentence
case, because releases differ ("Administered Expenses", "Administered
expenses"). Administered expenses that pay another Commonwealth entity
also appear as that entity's revenue from government, and credits to
special accounts (for example Treasury's credit to the Medicare
Guarantee Fund) reappear as the spending entity's expenses. Do not sum
the line items to get total spending.

## Examples

``` r
# \donttest{
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
pbs <- ab_pbs("2025-26")
#> ℹ Downloading <https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e…
#> ✔ Downloading <https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e…
#> 
head(subset(pbs, portfolio == "Treasury"))
#> # ausbudget: Portfolio Budget Statements 2025-26: program expense line items (AUD thousand)
#> # Source:    https://data.gov.au/data/dataset/4f025f38-0c70-45e2-8106-4c29a5e48637/resource/7cc8640f-b5d4-41de-a665-3197739b965f/download/2025-26-pbs-program-expense-line-items-final-2025-03-26.csv
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Retrieved: 2026-12-20 14:11 UTC
#> # Rows: 6  Columns: 14
#>       budget  stage portfolio                                         entity
#> 1126 2025-26 budget  Treasury                Australian Bureau of Statistics
#> 1127 2025-26 budget  Treasury                Australian Bureau of Statistics
#> 1128 2025-26 budget  Treasury                Australian Bureau of Statistics
#> 1129 2025-26 budget  Treasury Australian Competition and Consumer Commission
#> 1130 2025-26 budget  Treasury Australian Competition and Consumer Commission
#> 1131 2025-26 budget  Treasury Australian Competition and Consumer Commission
#>                                                                                                                                                                                                                                                                                                                                                                             outcome
#> 1126                                                                                      Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 1127                                                                                      Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 1128                                                                                      Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 1129 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competitionand protect consumers, as well as taking other regulatory and related actions includingmonitoring and market analysis, public education, determining the terms of access toinfrastructure services, and discharging regulatory responsibilities governing energy markets andnetworks
#> 1130 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competitionand protect consumers, as well as taking other regulatory and related actions includingmonitoring and market analysis, public education, determining the terms of access toinfrastructure services, and discharging regulatory responsibilities governing energy markets andnetworks
#> 1131 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competitionand protect consumers, as well as taking other regulatory and related actions includingmonitoring and market analysis, public education, determining the terms of access toinfrastructure services, and discharging regulatory responsibilities governing energy markets andnetworks
#>                                                          program
#> 1126                Program 1.1: Australian Bureau of Statistics
#> 1127                Program 1.1: Australian Bureau of Statistics
#> 1128                Program 1.1: Australian Bureau of Statistics
#> 1129 Program 1.1: Australian Competition and Consumer Commission
#> 1130 Program 1.1: Australian Competition and Consumer Commission
#> 1131 Program 1.1: Australian Competition and Consumer Commission
#>               expense_type
#> 1126 Departmental expenses
#> 1127 Departmental expenses
#> 1128 Departmental expenses
#> 1129 Departmental expenses
#> 1130 Departmental expenses
#> 1131 Departmental expenses
#>                                           appropriation_type description
#> 1126                              Departmental appropriation        <NA>
#> 1127 Expenses not requiring appropriation in the Budget year        <NA>
#> 1128                                    s74 External Revenue        <NA>
#> 1129                              Departmental appropriation        <NA>
#> 1130 Expenses not requiring appropriation in the Budget year        <NA>
#> 1131                                    s74 External Revenue        <NA>
#>         year basis  value                       source_document source_table
#> 1126 2024-25  <NA> 519679  2025-26 PB Statement Table 2.X.1 ABS  Table 2.1.1
#> 1127 2024-25  <NA>  26168  2025-26 PB Statement Table 2.X.1 ABS  Table 2.1.1
#> 1128 2024-25  <NA>  70028  2025-26 PB Statement Table 2.X.1 ABS  Table 2.1.1
#> 1129 2024-25  <NA> 304276 2025-26 PB Statement Table 2.X.1 ACCC  Table 2.1.1
#> 1130 2024-25  <NA>  26419 2025-26 PB Statement Table 2.X.1 ACCC  Table 2.1.1
#> 1131 2024-25  <NA>   5209 2025-26 PB Statement Table 2.X.1 ACCC  Table 2.1.1
options(op)
# }
```
