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
  the financial year of the Additional Estimates. Line items are held
  from the 2014-15 Budget and the 2019-20 Additional Estimates (none are
  held for 2022-23, which had two Budgets).

- stage:

  `"budget"` (Portfolio Budget Statements, default) or `"additional"`
  (Portfolio Additional Estimates Statements, tabled around February).

## Value

An `ab_tbl` data frame with columns `budget`, `stage`, `portfolio`,
`entity`, `outcome`, `program`, `expense_type`, `component` (`TRUE`
where the line breaks down other lines of the same program),
`appropriation_type`, `description` (`NA` where the release has none),
`year`, `basis` (what the figure is, e.g. `"actual_expenses"` or
`"forward_estimate"`, where the release says; otherwise `NA`), `unit`
(`"aud_thousand"`), `value`, `nfp` (`TRUE` where the release marks the
figure "nfp", not for publication, which `value` holds as `NA`),
`source_document` and `source_table`. A few cells are blank in the
source (the 2015-16 and 2016-17 Budgets and the 2023-24 and 2025-26
Additional Estimates); they are `NA` with `nfp` `FALSE`.

## Details

Program names and outcome statements change between budgets as entities
restructure, so matching programs across years needs care. The 2017-18
release numbers outcomes and programs ("Outcome 1", "Program 1") without
naming them, and the 2016-17 release does the same for about half its
outcomes.

## Adding lines up

The lines do not add up to total spending, and some repeat others:

- In the 2018-19 to 2024-25 Budgets and the 2019-20 to 2023-24
  Additional Estimates, some programs are also broken into components
  that restate the program's own lines. Leave them out with
  `!component`: in the 2024-25 Budget they come to AUD 270 billion for
  the budget year.

- Administered expenses that pay another Commonwealth entity also appear
  as that entity's own spending, and credits to special accounts
  (Treasury's credit to the Medicare Guarantee Fund, for example)
  reappear as the spending entity's expenses.

- In the 2017-18, 2019-20, 2020-21 and 2021-22 Budgets, Treasury's
  payments to the states (the GST and others) are labelled "Departmental
  expenses". In the other Budgets they are "Administered expenses". They
  come to AUD 99 billion to 121 billion a year, so do not compare either
  type across those Budgets.

- Defence's lines mix income ("Revenues from other sources") with
  expenses and with totals ("Total Administered expenses").

- A few lines are printed twice in the source.

Lines whose program is "Totals for Outcome 1" and the like (2025-26
Budget) are not repeats: those entities published their running costs by
outcome only.

## Changes to the text

Footnote markers such as "(a)" are removed, `expense_type` is put in
sentence case because releases differ ("Administered Expenses",
"Administered expenses"), the word "Portfolio" is dropped from the end
of portfolio names, and apostrophes, dashes and spaces that a change of
character set had garbled are repaired. Otherwise labels are the
departments' own, including "\[not published\]" for the expense type of
a few lines in the 2014-15 to 2016-17 Budgets.

## Examples

``` r
pbs <- ab_pbs("2026-27")
head(subset(pbs, portfolio == "Treasury" & year == "2026-27"))
#> # ausbudget: Portfolio Budget Statements 2026-27: program expense line items (AUD thousand)
#> # Source:    https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/689b0a92-3c46-4f8f-b9cf-a86dd7e384f0/download/2026-27-pbs-4.updated-2026-06-18-w.-corrigenda.xlsx
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-06-22
#> # Rows: 6  Columns: 17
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
#>               expense_type component
#> 2540 Departmental expenses     FALSE
#> 2541 Departmental expenses     FALSE
#> 2542 Departmental expenses     FALSE
#> 2543 Departmental expenses     FALSE
#> 2544 Departmental expenses     FALSE
#> 2545 Departmental expenses     FALSE
#>                                           appropriation_type description
#> 2540                              Departmental appropriation        <NA>
#> 2541                                    s74 External Revenue        <NA>
#> 2542 Expenses not requiring appropriation in the Budget year        <NA>
#> 2543                              Departmental appropriation        <NA>
#> 2544                                    s74 External Revenue        <NA>
#> 2545 Expenses not requiring appropriation in the Budget year        <NA>
#>         year basis         unit  value   nfp  source_document source_table
#> 2540 2026-27  <NA> aud_thousand 729581 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2541 2026-27  <NA> aud_thousand  50731 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2542 2026-27  <NA> aud_thousand  17592 FALSE  2026-27 PBS ABS  Table 2.1.1
#> 2543 2026-27  <NA> aud_thousand 332563 FALSE 2026-27 PBS ACCC  Table 2.1.1
#> 2544 2026-27  <NA> aud_thousand  14757 FALSE 2026-27 PBS ACCC  Table 2.1.1
#> 2545 2026-27  <NA> aud_thousand  24491 FALSE 2026-27 PBS ACCC  Table 2.1.1

# Lines of one entity by program, without the component rows
ndia <- subset(ab_pbs("2024-25"), !component & year == "2024-25" &
  entity == "National Disability Insurance Agency")
aggregate(value ~ program + unit, data = ndia, FUN = sum)
#>                                                                   program
#> 1         Program 1.1 – Reasonable and Necessary Support for Participants
#> 2 Program 1.2 – National Disability Insurance Agency and General Supports
#>           unit    value
#> 1 aud_thousand 46381067
#> 2 aud_thousand  2663163
```
