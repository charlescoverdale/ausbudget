# Program expenses from the Portfolio Budget Statements

Returns the program expense line items that the Department of Finance
compiles from every entity's Portfolio Budget Statements (or Portfolio
Additional Estimates Statements), in long form: one row per line item
and year. This is the most granular public view of where Commonwealth
money goes, by portfolio, entity, outcome and program. The line items
are bundled with the package.

## Usage

``` r
ab_pbs(budget = "latest", stage = c("budget", "additional"))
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

## Value

An `ab_tbl` data frame with columns `budget`, `stage`, `portfolio`,
`entity`, `outcome`, `program`, `expense_type`, `appropriation_type`,
`description` (`NA` where the release has none), `year`, `basis` (what
the figure is, e.g. `"actual_expenses"` or `"forward_estimate"`, where
the release says; otherwise `NA`), `value` (AUD thousand, as published),
`nfp` (`TRUE` where the release marks the figure "nfp", not for
publication, which `value` holds as `NA`), `source_document` and
`source_table`.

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
pbs <- ab_pbs("2026-27")
head(subset(pbs, portfolio == "Treasury" & year == "2026-27"))
#> # ausbudget: Portfolio Budget Statements 2026-27: program expense line items (AUD thousand)
#> # Source:    https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/689b0a92-3c46-4f8f-b9cf-a86dd7e384f0/download/2026-27-pbs-4.updated-2026-06-18-w.-corrigenda.xlsx
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-06-22
#> # Rows: 6  Columns: 15
#>       budget  stage portfolio                                         entity
#> 2540 2026-27 budget  Treasury                Australian Bureau of Statistics
#> 2541 2026-27 budget  Treasury                Australian Bureau of Statistics
#> 2542 2026-27 budget  Treasury                Australian Bureau of Statistics
#> 2543 2026-27 budget  Treasury Australian Competition and Consumer Commission
#> 2544 2026-27 budget  Treasury Australian Competition and Consumer Commission
#> 2545 2026-27 budget  Treasury Australian Competition and Consumer Commission
#>                                                                                                                                                                                                                                                                                                  outcome
#> 2540           Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 2541           Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 2542           Outcome 1: Decisions on important matters made by governments, business and the broader community are informed by objective, relevant and trusted official statistics produced through the collection and integration of data, its analysis, and the provision of statistical information
#> 2543 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competition and protect consumers, as well as taking other regulatory and related actions including monitoring and market analysis, public education, and determining the terms of access to infrastructure services
#> 2544 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competition and protect consumers, as well as taking other regulatory and related actions including monitoring and market analysis, public education, and determining the terms of access to infrastructure services
#> 2545 Outcome 1: Enhanced welfare of Australians through enforcing laws that promote competition and protect consumers, as well as taking other regulatory and related actions including monitoring and market analysis, public education, and determining the terms of access to infrastructure services
#>                                                          program
#> 2540                Program 1.1: Australian Bureau of Statistics
#> 2541                Program 1.1: Australian Bureau of Statistics
#> 2542                Program 1.1: Australian Bureau of Statistics
#> 2543 Program 1.1: Australian Competition and Consumer Commission
#> 2544 Program 1.1: Australian Competition and Consumer Commission
#> 2545 Program 1.1: Australian Competition and Consumer Commission
#>               expense_type
#> 2540 Departmental expenses
#> 2541 Departmental expenses
#> 2542 Departmental expenses
#> 2543 Departmental expenses
#> 2544 Departmental expenses
#> 2545 Departmental expenses
#>                                           appropriation_type description
#> 2540                              Departmental appropriation        <NA>
#> 2541                                    s74 External Revenue        <NA>
#> 2542 Expenses not requiring appropriation in the Budget year        <NA>
#> 2543                              Departmental appropriation        <NA>
#> 2544                                    s74 External Revenue        <NA>
#> 2545 Expenses not requiring appropriation in the Budget year        <NA>
#>         year basis  value   nfp  source_document source_table
#> 2540 2026-27  <NA> 729581 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2541 2026-27  <NA>  50731 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2542 2026-27  <NA>  17592 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2543 2026-27  <NA> 332563 FALSE 2026-27 PBS ACCC  Table 2.1.1
#> 2544 2026-27  <NA>  14757 FALSE 2026-27 PBS ACCC  Table 2.1.1
#> 2545 2026-27  <NA>  24491 FALSE 2026-27 PBS ACCC  Table 2.1.1
```
