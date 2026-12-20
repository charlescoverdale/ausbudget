# ausbudget

The Australian Government’s budget numbers, ready for analysis in R.

Fiscal analysts in Treasury, Finance, the RBA, the Parliamentary Budget
Office, line agencies and bank economics teams rebuild the same tables
every budget: the historical series at the back of Budget Paper No. 1,
each budget’s forecasts against what happened, the monthly accounts
against the budget profile, and program spending from the Portfolio
Budget Statements. The government publishes all of them on data.gov.au,
but every release changes file names, statement numbers and layouts.
ausbudget does that collation once and ships the result with the
package, so one line returns a tidy table with the same columns for
every budget.

![Each budget’s forecast of the underlying cash balance against the
outcome](reference/figures/README-hero.png)

Each budget’s forecast of the underlying cash balance against the
outcome

## Installation

``` r

# install.packages("pak")
pak::pak("charlescoverdale/ausbudget")
```

## One line per question

| You want | Call |
|----|----|
| The underlying cash balance since 1970-71, AUD m and % of GDP | `ab_historical("cash")` |
| Net debt and net interest; AGS on issue; net worth | `ab_historical("net_debt")`, `"ags"`, `"net_worth"` |
| Tax and non-tax receipts; accrual revenue and expenses | `ab_historical("receipts")`, `"accrual"` |
| The same table as published in an earlier budget | `ab_historical("cash", budget = "2021-22")` |
| Every budget’s forecast path for one series | `ab_vintages("net_debt", table = "net_debt")` |
| How far forecasts missed, by years ahead | `ab_forecast_errors("receipts", unit = "pct_gdp")` |
| This year’s result to date against the budget profile | [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md) and `ab_monthly(profile = TRUE)` |
| Taxation revenue by head, month by month | `ab_monthly("taxation")` |
| A program’s expenses over the forward estimates | `ab_pbs("2026-27")` |
| Budget against Additional Estimates | `ab_pbs("2025-26", stage = "additional")` |
| Which file and edition a number came from | [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md) |

[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
lists the eleven historical tables and their series;
[`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md)
lists the budgets and what each published.

## Example

``` r

library(ausbudget)

cash <- ab_historical("cash")
subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp" &
         year >= "2022-23")[, c("year", "value", "estimate")]
#> # ausbudget: Budget 2026-27, Budget Paper No. 1, Table 11.1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://data.gov.au/data/dataset/5400a217-.../budget-paper-no.1-tables.zip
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

Forecast errors by horizon, in percentage points of GDP (outcome minus
forecast, so positive means the balance came in better):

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

## Articles

- [The Commonwealth budget in five
  charts](https://charlescoverdale.github.io/ausbudget/articles/budget.html):
  deficits since 1970-71, forecast vintages, net debt, the year to date
  and the largest programs.
- [How good are budget
  forecasts?](https://charlescoverdale.github.io/ausbudget/articles/forecasts.html):
  receipts and net debt errors by horizon, and whether receipts or
  payments drove each miss.
- [Tracking the budget during the
  year](https://charlescoverdale.github.io/ausbudget/articles/tracking.html):
  the monthly result against profile, tax heads, and how much of a
  year’s receipts are usually in by each month.
- [Following the
  money](https://charlescoverdale.github.io/ausbudget/articles/programs.html):
  one program across budgets, growth over the forward estimates, and how
  concentrated administered spending is.
- [Getting
  started](https://charlescoverdale.github.io/ausbudget/articles/ausbudget.html):
  every function, with the conventions.

## Why a package

- **Same columns, every budget.** The historical statement has moved
  between Statements 10 and 11 and changed file layout four times since
  2018-19. Tables are matched by what they measure, so code written for
  this budget runs on the last one.
- **Works offline and behind a firewall.** The data ship with the
  package: no API keys, no proxies, no network calls, and the same
  answer on every machine. Pin a package version to pin the numbers.
- **Provenance on every result.** Each table carries its source file,
  licence and publication date, and
  [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
  lists every file in the bundle.
- **Vintages for free.** Stacking a decade of budgets to study forecast
  performance usually means collating PDFs; here it is one call.

## Coverage and freshness

| Source | Function | Coverage |
|----|----|----|
| Budget Paper No. 1, historical statement | [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md), [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md) | Seven budgets from 2018-19 (all eleven tables from 2021-22); years from 1970-71 |
| Department of Finance, Monthly Financial Statements | [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md) | 2000-01 to the latest month (receipts and payments from 2013-14), with budget profiles |
| Portfolio Budget Statements, program expense line items | [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md) | Budgets from 2017-18; Additional Estimates for six years |

The bundled data are a snapshot.
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
shows the edition and publication date of each source and the latest
period it covers. The script `data-raw/refresh.R` rebuilds the bundle
from data.gov.au, finds new budgets on its own, and refuses to drop
anything already bundled; the development version is refreshed when a
new monthly statement or budget appears.

## Conventions

- Results are long data frames. Money is AUD million in the historical
  and monthly tables (the monthly statements’ AUD billion are converted)
  and AUD thousand in the Portfolio Budget Statements, as published.
- `estimate` is `TRUE` for years a budget reports as estimates. In the
  historical tables “na” becomes `NA` and “-” (nil) becomes 0.
- Monthly flows are year to date; balance-sheet items are stocks at the
  end of the month (`ytd = FALSE`).
- Administered payments to another Commonwealth entity reappear as its
  revenue, and Treasury’s credit to the Medicare Guarantee Fund
  reappears as Health’s spending, so do not sum the Portfolio Budget
  Statements across expense types.

## Not here yet

- **Budgets without historical tables on data.gov.au.** 2017-18, both
  2022-23 budgets and 2024-25 published the historical statement only in
  the PDF; 2018-19 to 2020-21 published three of its eleven tables.
- **The rest of Budget Paper No. 1.** The reconciliation of policy
  decisions and parameter variations, tax receipts by head over the
  forward estimates, and expenses by function are in the same zip files
  and are next.
- **MYEFO and the Final Budget Outcome**, which data.gov.au does not
  carry in table form.
- **Parliamentary Budget Office and AOFM data.** Neither is on
  data.gov.au, and both sites refuse requests that do not come from a
  web browser.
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
International (some older editions under 2.5 or 3.0 Australia); the
Monthly Financial Statements under Creative Commons Attribution 3.0
Australia. Each result records the licence of the file it came from.
ausbudget is not affiliated with Treasury, Finance or data.gov.au.
