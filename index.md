# ausbudget

Tidy access to the Australian Government’s budget data from R.

The Budget papers end with a statement of historical fiscal data: the
underlying cash balance back to 1970-71, net debt, receipts, the accrual
aggregates and the sector tables. Treasury and Finance publish those
tables, the Monthly Financial Statements and the Portfolio Budget
Statements line items on data.gov.au each year, but every release has
its own file names, statement numbers and header layout. ausbudget finds
the right file for any budget, parses it, and returns one long data
frame with the same columns every time.

## Installation

``` r

# install.packages("pak")
pak::pak("charlescoverdale/ausbudget")
```

## What it covers

| Function | Source | Coverage |
|----|----|----|
| [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md) | Budget Paper No. 1, historical statement (eleven tables) | Budgets 2018-19 to 2026-27; years from 1970-71 |
| [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md) | The same tables, stacked across budgets | Forecast paths from each budget |
| [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md) | Vintages against the latest outcomes | Error by forecast horizon |
| [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md) | Department of Finance, Monthly Financial Statements | 2000-01 to the current month, with budget profiles |
| [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md) | Portfolio Budget Statements program expense line items | Budgets 2017-18 to 2026-27; Additional Estimates for six years |
| [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md), [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md) | Registries | What each budget published, and the table names |

## Examples

The underlying cash balance, as published in the 2026-27 Budget:

``` r

library(ausbudget)

cash <- ab_historical("cash")
ucb <- subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp" &
                year >= "2022-23")
ucb[, c("year", "value", "estimate")]
#> # ausbudget: Budget 2026-27, Budget Paper No. 1, Table 11.1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://data.gov.au/data/dataset/5400a217-.../budget-paper-no.1-tables.zip
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Retrieved: 2026-12-20 14:07 GMT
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

The same table from an earlier budget, whatever its statement number or
file layout:

``` r

ab_historical("net_debt", budget = "2019-20")
```

How far each budget’s estimates were from the outcome, by horizon (years
after the budget year; positive means the outcome was better):

``` r

err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
aggregate(error ~ horizon, data = err, FUN = mean)
#>   horizon error
#> 1      -1  0.68
#> 2       0  1.08
#> 3       1 -0.15
#> 4       2  0.02
#> 5       3  0.97
```

The year to date, against the profile published with the budget:

``` r

ab_monthly("aggregates", years = "2026-27")
ab_monthly("aggregates", profile = TRUE, years = "2026-27")
```

Program expenses from the Portfolio Budget Statements (AUD thousand):

``` r

pbs <- ab_pbs("2026-27")
subset(pbs, portfolio == "Treasury" & year == "2026-27")
```

The showcase article, [The Commonwealth budget in five
charts](https://charlescoverdale.github.io/ausbudget/articles/budget.html),
walks through all four sources.

## Conventions

- Results are long data frames with a source, licence and retrieval time
  attached; [`print()`](https://rdrr.io/r/base/print.html) shows them.
- Money is AUD million in the historical and monthly tables (the monthly
  statements’ AUD billion are converted) and AUD thousand in the
  Portfolio Budget Statements, as published.
- In the historical tables “na” becomes `NA` and “-” (nil) becomes 0.
  `estimate` is `TRUE` for years the budget reports as estimates.
- Files are cached in `tools::R_user_dir("ausbudget", "cache")` and
  downloaded again when data.gov.au reports a newer version.
  [`ab_clear_cache()`](https://charlescoverdale.github.io/ausbudget/reference/ab_clear_cache.md)
  empties it.

## Not here yet

- **Budgets without historical tables on data.gov.au.** 2017-18, 2022-23
  (both the March and October budgets) and 2024-25 published the
  historical statement only in the PDF. 2018-19 to 2020-21 published
  three of the eleven tables.
- **Parliamentary Budget Office and AOFM data.** The PBO’s historical
  fiscal series (cash from 1953-54, debt from 1900-01, budget measures)
  and the AOFM’s securities data are not on data.gov.au, and both sites
  refuse requests that do not come from a web browser.
- **MYEFO and the Final Budget Outcome**, which data.gov.au does not
  carry in table form.
- **State and territory budgets.**

## Related packages

- [readabs](https://github.com/MattCowgill/readabs) and
  [readrba](https://github.com/MattCowgill/readrba) for ABS and RBA
  data.
- [ato](https://github.com/charlescoverdale/ato) for ATO taxation
  statistics.
- [debtkit](https://github.com/charlescoverdale/debtkit) for debt
  sustainability analysis.
- [grattan](https://github.com/HughParsonage/grattan) for personal
  income tax modelling.

## Data licence

The budget tables and Portfolio Budget Statements are published by the
Australian Government under Creative Commons Attribution 4.0
International; the Monthly Financial Statements under Creative Commons
Attribution 3.0 Australia. Each result records the licence of the file
it came from. ausbudget is not affiliated with Treasury, Finance or
data.gov.au.
