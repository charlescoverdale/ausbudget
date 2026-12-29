# Getting started with ausbudget

ausbudget holds the Australian Government’s budget tables as tidy long
data frames. From every Budget, Mid-Year Economic and Fiscal Outlook
(MYEFO) and Final Budget Outcome (FBO) since 2017-18, it has the
historical fiscal tables. From each Budget and MYEFO it also has the
economic forecasts, the reconciliation of the budget balance and
receipts by head, and from each Budget expenses by function. It adds the
audited Consolidated Financial Statements; the Monthly Financial
Statements; and the Portfolio Budget Statements line items. The data are
bundled with the package, so everything below runs offline.

## What is available

``` r

library(ausbudget)

ed <- ab_editions()
ed[, c("edition", "type", "released", "tables")]
#>          edition   type   released tables
#> 1        2017-18 budget 2017-05-09      8
#> 2  myefo-2017-18  myefo 2017-12-18      8
#> 3        2018-19 budget 2018-05-08      8
#> 4    fbo-2017-18    fbo 2018-09-25      8
#> 5  myefo-2018-19  myefo 2018-12-17     11
#> 6        2019-20 budget 2019-04-02      8
#> 7    fbo-2018-19    fbo 2019-09-19      8
#> 8  myefo-2019-20  myefo 2019-12-16      8
#> 9    fbo-2019-20    fbo 2020-09-25     11
#> 10       2020-21 budget 2020-10-06      8
#> 11 myefo-2020-21  myefo 2020-12-17      8
#> 12       2021-22 budget 2021-05-11     11
#> 13   fbo-2020-21    fbo 2021-09-30     11
#> 14 myefo-2021-22  myefo 2021-12-16      8
#> 15       2022-23 budget 2022-03-29     11
#> 16   fbo-2021-22    fbo 2022-09-28     11
#> 17   2022-23-oct budget 2022-10-25     11
#> 18       2023-24 budget 2023-05-09     11
#> 19   fbo-2022-23    fbo 2023-09-22     11
#> 20 myefo-2023-24  myefo 2023-12-13     11
#> 21       2024-25 budget 2024-05-14     11
#> 22   fbo-2023-24    fbo 2024-09-30     11
#> 23 myefo-2024-25  myefo 2024-12-18     11
#> 24       2025-26 budget 2025-03-25     11
#> 25   fbo-2024-25    fbo 2025-09-29     11
#> 26 myefo-2025-26  myefo 2025-12-17     11
#> 27       2026-27 budget 2026-05-12     11
#> 28   fbo-2025-26    fbo 2026-09-28     11
#> 29 myefo-2026-27  myefo 2026-12-11     11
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

A Budget sets the forecasts; the MYEFO, each December, revises them; the
Final Budget Outcome, each September, reports the outcome for the year
just ended. All three publish the same eleven historical tables (Budget
Paper No. 1 Statement 10 or 11, MYEFO Appendix D or E, FBO Appendix B).
ausbudget names each table by what it measures, so the same call works
for any edition.

## Long-run fiscal aggregates

``` r

cash <- ab_historical("cash")
ucb <- subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
tail(ucb[, c("year", "value", "estimate")], 8)
#> # ausbudget: MYEFO 2026-27, historical table 1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://budget.gov.au/content/myefo/download/myefo-2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 8  Columns: 3
#>        year value estimate
#> 473 2022-23   0.9    FALSE
#> 474 2023-24   0.6    FALSE
#> 475 2024-25  -0.4    FALSE
#> 476 2025-26  -0.8    FALSE
#> 477 2026-27  -0.8     TRUE
#> 478 2027-28  -1.1     TRUE
#> 479 2028-29  -1.4     TRUE
#> 480 2029-30  -0.9     TRUE
```

[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
returns the columns `edition`, `table`, `sector`, `series`, `unit`,
`year`, `value` and `estimate`. Units are `"aud_m"` (AUD million),
`"pct_gdp"`, `"pct_real_growth"` and `"aud_real_per_capita"`. `estimate`
is `TRUE` for the years the edition reports as estimates. The per-person
table has one more column, `prices`: the year whose dollars it is in,
which moves from one edition to the next (2011-12 dollars for most,
2025-26 dollars in the latest), so do not compare those figures across
editions without checking it.

The Final Budget Outcome gives the result for the year just ended:

``` r

fbo <- ab_historical("cash", edition = "fbo")
subset(fbo, year == max(year) & unit == "aud_m")[, c("year", "series", "value")]
#> # ausbudget: Final Budget Outcome 2025-26, historical table 1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://archive.budget.gov.au/2025-26/fbo/download/06_appendix_b.docx
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-09-28
#> # Rows: 4  Columns: 3
#>        year                   series  value
#> 56  2025-26                 receipts 764358
#> 168 2025-26                 payments 786612
#> 336 2025-26 net_future_fund_earnings   7408
#> 392 2025-26  underlying_cash_balance -22254
```

Any table can be read as an earlier edition published it:

``` r

nd <- ab_historical("net_debt", edition = "2021-22")
subset(nd, series == "net_debt" & unit == "pct_gdp" & year >= "2019-20",
       select = c(year, value, estimate))
#> # ausbudget: Budget 2021-22, historical table 4: Net debt and net interest payments
#> # Source:    https://data.gov.au/data/dataset/98039365-ae78-4290-8d7c-eb0a4fcbd52b/resource/b2873ae2-13c6-4a27-b138-0eb64e1c87b6/download/2021-22-budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2021-05-13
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

Each Budget and MYEFO ends its historical tables with estimates for the
year under way and the years after.
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
stacks one series across editions;
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
compares each estimate with the outcome. The horizon counts years from
the edition’s own financial year: in a Budget, `-1` is the year under
way and `0` the budget year; in a MYEFO, `0` is the year under way.

``` r

err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp",
                          outcome = "first")
aggregate(error ~ type + horizon, data = err, FUN = function(x) round(mean(x), 2))
#>     type horizon error
#> 1 budget      -1  0.67
#> 2 budget       0  1.43
#> 3  myefo       0  0.58
#> 4 budget       1  0.71
#> 5  myefo       1  0.01
#> 6 budget       2 -0.08
#> 7  myefo       2 -0.60
#> 8 budget       3 -0.17
#> 9  myefo       3 -0.62
```

`outcome = "first"` compares with the first published outcome, normally
the Final Budget Outcome; the default, `"latest"`, uses the most recent
figure, revisions included.

## Economic forecasts

[`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md)
holds Treasury’s economic forecasts from every Budget and MYEFO: the
detailed domestic economy table and the major economic parameters over
the forward estimates. The `measure` column says what each figure
compares: consumer prices are through the year to the June quarter, GDP
is the year as a whole on the year before.

``` r

cpi <- ab_economy("cpi")
subset(cpi, year == "2025-26")[, c("edition", "measure", "horizon", "status", "value")]
#> # ausbudget: Economic forecasts (domestic economy, detailed), 20 editions
#> # Source:    https://archive.budget.gov.au/2017-18/bp1/bp1.pdf and 19 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 6  Columns: 5
#>          edition      measure horizon   status value
#> 52       2024-25 through_year       1 forecast  2.75
#> 55 myefo-2024-25 through_year       1 forecast  2.75
#> 58       2025-26 through_year       0 forecast  3.00
#> 61 myefo-2025-26 through_year       0 forecast  3.75
#> 64       2026-27 through_year      -1 forecast  5.00
#> 67 myefo-2026-27 through_year      -1  outcome  3.90
```

## Budget statements

Each Budget and MYEFO reconciles its underlying cash balance with the
previous update, splitting the change into policy decisions and
parameter and other variations (positive figures improve the balance):

``` r

r <- ab_reconciliation(editions = "latest")
subset(r, series %in% c("start_balance", "policy_total",
                        "parameter_total", "end_balance"),
       select = c(series, year, value))
#> # ausbudget: Reconciliation of underlying cash balance estimates, 1 edition
#> # Source:    https://budget.gov.au/content/myefo/download/myefo-2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 16  Columns: 3
#>             series    year  value
#> 1    start_balance 2026-27 -31542
#> 2    start_balance 2027-28 -31000
#> 3    start_balance 2028-29 -34445
#> 4    start_balance 2029-30 -25259
#> 13    policy_total 2026-27    300
#> 14    policy_total 2027-28   1777
#> 15    policy_total 2028-29   5512
#> 16    policy_total 2029-30   5631
#> 25 parameter_total 2026-27   6179
#> 26 parameter_total 2027-28  -4966
#> # ... with 6 more rows
```

[`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md)
gives every head of revenue and
[`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md)
the expenses by function, both in AUD million:

``` r

co <- ab_receipts("company_tax", editions = "budget")
co[, c("edition", "year", "estimate", "value")]
#> # ausbudget: Receipts by head of revenue (cash), 1 edition
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 6  Columns: 4
#>   edition    year estimate  value
#> 1 2026-27 2024-25    FALSE 138762
#> 2 2026-27 2025-26     TRUE 148500
#> 3 2026-27 2026-27     TRUE 154000
#> 4 2026-27 2027-28     TRUE 151700
#> 5 2026-27 2028-29     TRUE 148700
#> 6 2026-27 2029-30     TRUE 151600
```

[`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
divides any AUD result by the nominal GDP its edition used, and
[`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
expresses it in one year’s prices:

``` r

health <- ab_expenses("health", editions = "latest")
ab_pct_gdp(health)[, c("year", "value", "unit")]
#> # ausbudget: Expenses by function, 1 edition (per cent of GDP)
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 5  Columns: 3
#>      year    value    unit
#> 1 2025-26 4.283540 pct_gdp
#> 2 2026-27 4.424475 pct_gdp
#> 3 2027-28 4.413736 pct_gdp
#> 4 2028-29 4.336402 pct_gdp
#> 5 2029-30 4.242181 pct_gdp
ab_real(health)[, c("year", "value", "prices")]
#> # ausbudget: Expenses by function, 1 edition (2025-26 prices)
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 5  Columns: 3
#>      year    value  prices
#> 1 2025-26 127015.0 2025-26
#> 2 2026-27 131786.6 2025-26
#> 3 2027-28 131776.3 2025-26
#> 4 2028-29 132419.0 2025-26
#> 5 2029-30 133028.0 2025-26
```

[`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md)
shows what changed between two editions, and
[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md)
puts ranges around the latest forecasts from the size of past misses.
Treasury publishes its own ranges for the main aggregates in each
Budget, from a record going back to the late 1990s; prefer those where
they exist.

``` r

ab_forecast_bands("underlying_cash_balance", unit = "pct_gdp",
                  level = 0.9)[, c("year", "forecast", "errors", "lower", "upper")]
#> # ausbudget: Forecast bands: underlying_cash_balance (pct_gdp), MYEFO 2026-27, from past myefo errors
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip and 22 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 4  Columns: 5
#>      year forecast errors     lower    upper
#> 1 2026-27     -0.8      8 -4.652260 3.052260
#> 2 2027-28     -1.1      7 -7.671479 5.471479
#> 3 2028-29     -1.4      6 -8.541393 5.741393
#> 4 2029-30     -0.9      5 -7.113542 5.313542
```

## Audited outcomes

The Consolidated Financial Statements, audited by the Australian
National Audit Office, follow the Final Budget Outcome by a few months:

``` r

nob <- ab_financial_statements("income", series = "net_operating_balance")
tail(nob[, c("year", "value")])
#> # ausbudget: Consolidated Financial Statements, operating statement, general government
#> # Source:    https://data.gov.au/data/dataset/93881fc9-1b6b-42f6-a21a-3448673510c0/resource/faf794f6-b3c7-4c99-a826-f6a5ade44ee3/download/historical-dataset-2026-version-for-publication.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-12-11
#> # Rows: 6  Columns: 2
#>       year   value
#> 14 2020-21 -128500
#> 15 2021-22  -26683
#> 16 2022-23   31300
#> 17 2023-24   19072
#> 18 2024-25  -36293
#> 19 2025-26  -35140
```

## During the year

The Department of Finance publishes the general government accounts each
month, year to date, together with the monthly path the budget expected.

``` r

year <- max(ab_monthly("aggregates")$year)
actual <- ab_monthly("aggregates", years = year)
profile <- ab_monthly("aggregates", profile = TRUE, years = year)
subset(actual, series == "underlying_cash_balance",
       select = c(month, status, value))
#> # ausbudget: Monthly Financial Statements: Aggregates - Australian Government general government sector Monthly Financial Statements
#> # Source:    https://data.gov.au/data/dataset/2b690e28-8239-48c6-a71d-2658f37d51d7/resource/1e1e039e-c54d-4c59-973b-7b15cde2ed63/download/6.-aggregates.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-11-26
#> # Rows: 4  Columns: 3
#>        month status      value
#> 9       July actual -14373.936
#> 10    August actual  -7959.678
#> 11 September actual -14495.356
#> 12   October actual -26357.152
subset(profile, series == "underlying_cash_balance",
       select = c(month, status, value))
#> # ausbudget: Monthly Financial Statements: Aggregates Monthly Profiles - Australian Government general government sector Monthly Financial Statements
#> # Source:    https://data.gov.au/data/dataset/2b690e28-8239-48c6-a71d-2658f37d51d7/resource/67519e13-bc0e-4ccc-a09b-520bdf19f8ce/download/1.-aggregates-mp.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-11-26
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
tr <- aggregate(value ~ entity + program + unit, data = tr, FUN = sum)
head(tr[order(-tr$value), ], 5)
#>                                       entity
#> 23                Department of the Treasury
#> 5                 Department of the Treasury
#> 4  Australian Office of Financial Management
#> 26                Australian Taxation Office
#> 15                Australian Taxation Office
#>                                                program         unit     value
#> 23 Program 1.4: Commonwealth-State Financial Relations aud_thousand 171740358
#> 5                     Program 1.1: Economic Management aud_thousand  59515854
#> 4            Program 1.1: Commonwealth Debt Management aud_thousand  31888529
#> 26                 Program 1.7: Fuel Tax Credit Scheme aud_thousand  10760728
#> 15     Program 1.17: Bad & Doubtful Debts & Remissions aud_thousand   9631000
```

Values in the Portfolio Budget Statements are AUD thousand, as `unit`
says. Keep that column when you add rows up, so that
[`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
knows what it is given. In the 2018-19 to 2024-25 Budgets some programs
are also broken into components that repeat the program’s own lines:
`component` marks them, so drop those rows before adding up.
Administered payments to another Commonwealth entity also appear as that
entity’s revenue from government, and Treasury’s credit to the Medicare
Guarantee Fund reappears as Health’s spending on medical and
pharmaceutical benefits, so do not sum across expense types.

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

Every result prints its source file, licence and the date the publisher
last updated or released it.
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
lists every file in the bundle, with the latest period each covers.

``` r

info <- ab_data_info()
subset(info, source == "monthly")[, c("edition", "updated", "latest")]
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

The bundle is refreshed from data.gov.au and budget.gov.au with
`data-raw/refresh.R` in the package repository, which finds new Budgets,
MYEFOs, Final Budget Outcomes and monthly statements on its own. Install
the development version for the most recent data.
