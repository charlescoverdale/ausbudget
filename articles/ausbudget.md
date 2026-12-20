# Getting started with ausbudget

ausbudget ships the machine-readable tables published with the
Australian Government Budget on data.gov.au as tidy long data frames.
The data are bundled with the package, so everything below runs offline.

## What is available

``` r

library(ausbudget)

ab_budgets()[, c("budget", "label", "historical", "pbs")]
#>         budget                    label historical  pbs
#> 1      2017-18           Budget 2017-18      FALSE TRUE
#> 2      2018-19           Budget 2018-19       TRUE TRUE
#> 3      2019-20           Budget 2019-20       TRUE TRUE
#> 4      2020-21           Budget 2020-21       TRUE TRUE
#> 5      2021-22           Budget 2021-22       TRUE TRUE
#> 6      2022-23   Budget 2022-23 (March)      FALSE TRUE
#> 7  2022-23-oct Budget 2022-23 (October)      FALSE TRUE
#> 8      2023-24           Budget 2023-24       TRUE TRUE
#> 9      2024-25           Budget 2024-25      FALSE TRUE
#> 10     2025-26           Budget 2025-26       TRUE TRUE
#> 11     2026-27           Budget 2026-27       TRUE TRUE
ab_tables()[, c("table", "number", "start")]
#>              table number   start
#> 1             cash      1 1970-71
#> 2         headline      2 1970-71
#> 3         receipts      3 1970-71
#> 4         net_debt      4 1970-71
#> 5              ags      5 1970-71
#> 6          accrual      6 1996-97
#> 7        net_worth      7 1999-00
#> 8          revenue      8 1999-00
#> 9      sector_cash      9 1988-89
#> 10  sector_accrual     10 1996-97
#> 11 real_per_capita     11 1970-71
```

The historical statement of Budget Paper No. 1 (“Historical Australian
Government Data”) moved between Statement 10 and Statement 11 from one
budget to the next, and its files changed layout four times since
2018-19. ausbudget names each table by what it measures, so the same
call works for any budget.

## Long-run fiscal aggregates

``` r

cash <- ab_historical("cash")
ucb <- subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
tail(ucb[, c("year", "value", "estimate")], 8)
#> # ausbudget: Budget 2026-27, Budget Paper No. 1, Table 11.1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://data.gov.au/data/dataset/5400a217-82f4-425c-b713-b7ba2ee78e5a/resource/e8615266-48a4-4258-9c3b-9283f4c593cd/download/budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-14 (data.gov.au)
#> # Rows: 8  Columns: 3
#>        year value estimate
#> 473 2022-23   0.9    FALSE
#> 474 2023-24   0.6    FALSE
#> 475 2024-25  -0.4    FALSE
#> 476 2025-26  -1.0     TRUE
#> 477 2026-27  -1.0     TRUE
#> 478 2027-28  -1.0     TRUE
#> 479 2028-29  -1.0     TRUE
#> 480 2029-30  -0.7     TRUE
```

Every result has the columns `budget`, `table`, `sector`, `series`,
`label`, `unit`, `year`, `value` and `estimate`. Units are `"aud_m"`
(AUD million), `"pct_gdp"`, `"pct_real_growth"` and
`"aud_real_per_capita"`. `estimate` is `TRUE` for the years the budget
reports as estimates.

Any table can be read as an earlier budget published it:

``` r

nd <- ab_historical("net_debt", budget = "2021-22")
subset(nd, series == "net_debt" & unit == "pct_gdp" & year >= "2019-20")[
  , c("year", "value", "estimate")]
#> # ausbudget: Budget 2021-22, Budget Paper No. 1, Table 11.4: Net debt and net interest payments
#> # Source:    https://data.gov.au/data/dataset/98039365-ae78-4290-8d7c-eb0a4fcbd52b/resource/b2873ae2-13c6-4a27-b138-0eb64e1c87b6/download/2021-22-budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2021-05-13 (data.gov.au)
#> # Rows: 6  Columns: 3
#>        year    value estimate
#> 105 2019-20 24.73617    FALSE
#> 106 2020-21 29.98202     TRUE
#> 107 2021-22 34.16157     TRUE
#> 108 2022-23 38.36511     TRUE
#> 109 2023-24 40.36168     TRUE
#> 110 2024-25 40.91639     TRUE
```

## Forecast vintages

Each budget ends its historical tables with estimates for the year under
way and four more.
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
stacks one series across budgets;
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
compares each estimate with the outcome in the latest budget. The
horizon counts years after the budget year, so `-1` is the year under
way and `0` the budget year.

``` r

ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
err <- ab_forecast_errors(vintages = ucb)
aggregate(error ~ horizon, data = err, FUN = function(x) round(mean(x), 2))
#>   horizon error
#> 1      -1  0.68
#> 2       0  1.08
#> 3       1 -0.15
#> 4       2  0.02
#> 5       3  0.97
```

## During the year

The Department of Finance publishes the general government accounts each
month, year to date, together with the monthly path the budget expected.

``` r

year <- max(ab_monthly("aggregates")$year)
actual <- ab_monthly("aggregates", years = year)
profile <- ab_monthly("aggregates", profile = TRUE, years = year)
subset(actual, series == "underlying_cash_balance")[
  , c("month", "status", "value")]
#> # ausbudget: Monthly Financial Statements: Aggregates - Australian Government general government sector Monthly Financial Statements
#> # Source:    https://data.gov.au/data/dataset/2b690e28-8239-48c6-a71d-2658f37d51d7/resource/1e1e039e-c54d-4c59-973b-7b15cde2ed63/download/6.-aggregates.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-11-26 (data.gov.au)
#> # Rows: 4  Columns: 3
#>        month status      value
#> 9       July actual -14373.936
#> 10    August actual  -7959.678
#> 11 September actual -14495.356
#> 12   October actual -26357.152
subset(profile, series == "underlying_cash_balance")[
  , c("month", "status", "value")]
#> # ausbudget: Monthly Financial Statements: Aggregates Monthly Profiles - Australian Government general government sector Monthly Financial Statements
#> # Source:    https://data.gov.au/data/dataset/2b690e28-8239-48c6-a71d-2658f37d51d7/resource/67519e13-bc0e-4ccc-a09b-520bdf19f8ce/download/1.-aggregates-mp.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-11-26 (data.gov.au)
#> # Rows: 4  Columns: 3
#>        month         status     value
#> 9       July         actual -14373.94
#> 10    August budget profile -12546.78
#> 11 September budget profile -25059.18
#> 12   October budget profile -34611.51
```

Other statements: `"operating"`, `"balance_sheet"`, `"cash_flow"`,
`"functions"` and `"taxation"` (taxation revenue by head).

## Agencies and programs

``` r

pbs <- ab_pbs("latest")
tr <- subset(pbs, portfolio == "Treasury" & year == pbs$budget[1] &
               expense_type == "Administered expenses")
tr <- aggregate(value ~ entity + program, data = tr, FUN = sum)
head(tr[order(-tr$value), ], 5)
#>                                       entity
#> 23                Department of the Treasury
#> 5                 Department of the Treasury
#> 4  Australian Office of Financial Management
#> 26                Australian Taxation Office
#> 15                Australian Taxation Office
#>                                                program     value
#> 23 Program 1.4: Commonwealth-State Financial Relations 171740358
#> 5                     Program 1.1: Economic Management  59515854
#> 4            Program 1.1: Commonwealth Debt Management  31888529
#> 26                 Program 1.7: Fuel Tax Credit Scheme  10760728
#> 15     Program 1.17: Bad & Doubtful Debts & Remissions   9631000
```

Values in the Portfolio Budget Statements are AUD thousand. Administered
payments to another Commonwealth entity also appear as that entity’s
revenue from government, and Treasury’s credit to the Medicare Guarantee
Fund reappears as Health’s spending on medical and pharmaceutical
benefits, so do not sum across expense types.

The Additional Estimates, tabled around February, revise the budget
year. Total administered expenses for 2025-26, AUD billion, at the
Budget and at Additional Estimates:

``` r

admin_bn <- function(d) {
  round(sum(d$value[d$year == "2025-26" &
                      d$expense_type == "Administered expenses"], na.rm = TRUE) / 1e6, 1)
}
c(budget = admin_bn(ab_pbs("2025-26")),
  additional = admin_bn(ab_pbs("2025-26", stage = "additional")))
#>     budget additional 
#>      720.5      753.5
```

## Where the numbers came from

Every result prints its source file, licence and the date data.gov.au
last updated it.
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
lists every file in the bundle, with the latest period each covers.

``` r

info <- ab_data_info()
subset(info, source == "monthly")[, c("edition", "updated", "latest")]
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

The bundle is refreshed from data.gov.au with `data-raw/refresh.R` in
the package repository, which finds new budgets and monthly statements
on its own. Install the development version for the most recent data.
