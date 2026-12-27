<!-- README.md is generated from README.Rmd by data-raw/precompute_articles.R. Please edit README.Rmd. -->



# ausbudget

<!-- badges: start -->
[![R-CMD-check](https://github.com/charlescoverdale/ausbudget/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/ausbudget/actions/workflows/R-CMD-check.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

The Australian Government's budget numbers, ready for analysis in R.

Working with the budget over time means collating the same tables from
every release: the historical series at the back of Budget Paper No. 1,
the MYEFO update and the Final Budget Outcome, each forecast against
what happened, Treasury's economic forecasts, the monthly accounts
against the budget profile, and program spending from the Portfolio
Budget Statements. The government publishes them across data.gov.au and
budget.gov.au, much of it only in PDF and Word, under file names,
statement numbers and layouts that change between releases. ausbudget
does that collation once and ships the result with the package, so one
line returns a tidy table with the same columns for every Budget, MYEFO
and Final Budget Outcome since 2017-18.

![Each budget's forecast of the underlying cash balance against the outcome](man/figures/README-hero.png)

## Installation

```r
# install.packages("pak")
pak::pak("charlescoverdale/ausbudget")
```

## One line per question

| You want | Call |
|---|---|
| The underlying cash balance since 1970-71, AUD m and % of GDP | `ab_historical("cash")` |
| Net debt and net interest; AGS on issue; net worth | `ab_historical("net_debt")`, `"ags"`, `"net_worth"` |
| Tax and non-tax receipts; accrual revenue and expenses | `ab_historical("receipts")`, `"accrual"` |
| The outcome for the year just ended, from the Final Budget Outcome | `ab_historical("cash", edition = "fbo")` |
| The same table as published in an earlier Budget or MYEFO | `ab_historical("cash", edition = "myefo-2023-24")` |
| Every Budget's and MYEFO's forecast path for one series | `ab_vintages("net_debt")` |
| How far forecasts missed, against the Final Budget Outcome | `ab_forecast_errors("receipts", unit = "pct_gdp", outcome = "first")` |
| Treasury's GDP, CPI, wages and unemployment forecasts, every vintage | `ab_economy("real_gdp")`, `ab_economy(table = "parameters")` |
| This year's result to date against the budget profile | `ab_monthly()` and `ab_monthly(profile = TRUE)` |
| Taxation revenue by head, month by month | `ab_monthly("taxation")` |
| A program's expenses over the forward estimates | `ab_pbs("2026-27")` |
| Budget against Additional Estimates | `ab_pbs("2025-26", stage = "additional")` |
| What moved the bottom line: policy decisions or parameters | `ab_reconciliation()` |
| Each head of revenue (company tax, GST, fuel excise) and its forecasts | `ab_receipts("company_tax")` |
| Expenses by function (health, defence, welfare) over the forward estimates | `ab_expenses()` |
| The audited accounts: operating statement, balance sheet, cash flow | `ab_financial_statements()` |
| Ranges around the latest forecasts, from past errors | `ab_forecast_bands("net_debt")` |
| What changed between a Budget and the MYEFO | `ab_compare(before, after)` |
| Any AUD series in real terms or as a share of GDP | `ab_real(x)`, `ab_pct_gdp(x)` |
| Which file and edition a number came from | `ab_data_info()` |

The functions from `ab_reconciliation()` down to `ab_pct_gdp()` are
new in the development version and reach CRAN with 0.2.0.

`ab_tables()` lists the eleven historical tables and their series;
`ab_editions()` lists every Budget, MYEFO and Final Budget Outcome
held; `ab_budgets()` lists the budgets and what each published.

## Example

The underlying cash balance as reported in the latest Final Budget
Outcome:


``` r
library(ausbudget)

fbo <- ab_historical("cash", edition = "fbo")
subset(fbo, series == "underlying_cash_balance" & year >= "2022-23",
       select = c(year, unit, value))
#> # ausbudget: Final Budget Outcome 2025-26, historical table 1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://archive.budget.gov.au/2025-26/fbo/download/06_appendix_b.docx
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-09-28
#> # Rows: 8  Columns: 3
#>        year    unit    value
#> 389 2022-23   aud_m  22064.0
#> 390 2023-24   aud_m  15779.0
#> 391 2024-25   aud_m  -9990.0
#> 392 2025-26   aud_m -22254.0
#> 445 2022-23 pct_gdp      0.9
#> 446 2023-24 pct_gdp      0.6
#> 447 2024-25 pct_gdp     -0.4
#> 448 2025-26 pct_gdp     -0.8
```

Forecast errors against the first published outcome, in percentage
points of GDP (outcome minus forecast, so positive means the balance
came in better). `horizon` counts years from the edition's own year.
With so few budgets a single year moves a mean a long way (the
pandemic took 4.7 points off the 2019-20 Budget's forecast for its own
year), so the medians are worth a look too:


``` r
err <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp",
                          outcome = "first")
aggregate(error ~ type + horizon, data = err,
          FUN = function(x) round(c(mean = mean(x), median = median(x), n = length(x)), 2))
#>     type horizon error.mean error.median error.n
#> 1 budget      -1       0.67         0.40    9.00
#> 2 budget       0       1.43         1.05   10.00
#> 3  myefo       0       0.58         0.60    8.00
#> 4 budget       1       0.71         1.10    9.00
#> 5  myefo       1       0.01         0.80    7.00
#> 6 budget       2      -0.08         1.00    8.00
#> 7  myefo       2      -0.60        -0.70    6.00
#> 8 budget       3      -0.17         0.80    7.00
#> 9  myefo       3      -0.62         0.70    5.00
```

What moved the bottom line between the Budget and the latest MYEFO, in
AUD million (positive improves the underlying cash balance). Over these
four years new policy added to the balance and parameter changes took
away more:


``` r
r <- ab_reconciliation(editions = "myefo")
r <- subset(r, series %in% c("policy_total", "parameter_total"))
tapply(r$value, list(r$series, r$year), sum)
#>                 2026-27 2027-28 2028-29 2029-30
#> parameter_total    6179   -4966  -17712  -10133
#> policy_total        300    1777    5512    5631
```

## Articles

- [The Commonwealth budget in five charts](https://charlescoverdale.github.io/ausbudget/articles/budget.html):
  deficits since 1970-71, forecast vintages, net debt, the year to date
  and the largest programs.
- [How good are budget forecasts?](https://charlescoverdale.github.io/ausbudget/articles/forecasts.html):
  receipts and net debt errors against the Final Budget Outcome, whether
  receipts or payments drove each miss, how much the MYEFO improves on
  the Budget, and the inflation and GDP forecasts behind them.
- [What moves the budget](https://charlescoverdale.github.io/ausbudget/articles/statements.html):
  how much policy decisions and parameter changes have moved the
  balance since 2017, where the extra revenue came from, which
  functions grow over the forward estimates, the audited balance sheet,
  and ranges around the latest forecasts. Uses the functions new in
  the development version.
- [Tracking the budget during the year](https://charlescoverdale.github.io/ausbudget/articles/tracking.html):
  the monthly result against profile, tax heads, and how much of a
  year's receipts are usually in by each month.
- [Following the money](https://charlescoverdale.github.io/ausbudget/articles/programs.html):
  one program across budgets, growth over the forward estimates, and
  how concentrated administered spending is.
- [Getting started](https://charlescoverdale.github.io/ausbudget/articles/ausbudget.html):
  every function, with the conventions. Also in the package:
  `vignette("ausbudget")`.

## Why a package

- **Same columns, every edition.** The historical tables sit in Budget
  Paper No. 1 Statement 10 or 11, MYEFO Appendix E and FBO Appendix B,
  in CSV, Word or PDF, in several layouts. Tables are matched by what
  they measure, so code written for this budget runs on the last one.
- **Forecasts scored against outcomes.** `ab_forecast_errors()` never
  compares a forecast with a later estimate: it uses the latest published
  outcome or, with `outcome = "first"`, the one published first, normally
  the Final Budget Outcome.
- **Works offline and behind a firewall.** The data ship with the
  package: no API keys, no proxies, no network calls, and the same
  answer on every machine. Pin a package version to pin the numbers.
- **Provenance on every result.** Each table carries its source file,
  licence and publication date, and `ab_data_info()` lists every file
  in the bundle.
- **Vintages in one call**, for the fiscal aggregates and the economic
  forecasts of every Budget and MYEFO since 2017-18.

## Coverage and freshness

| Source | Function | Coverage |
|---|---|---|
| Historical tables: Budget Paper No. 1, MYEFO Appendix E, FBO Appendix B | `ab_historical()`, `ab_vintages()`, `ab_forecast_errors()` | 11 Budgets, 9 MYEFOs and 9 Final Budget Outcomes from 2017-18 (all eleven tables in every edition from the March 2022 Budget, eight in most earlier ones); years from 1970-71 |
| Economic forecasts: Budget Statements 1 and 2, MYEFO Parts 1 and 2 | `ab_economy()` | 11 Budgets and 9 MYEFOs from 2017-18 |
| Budget statements: reconciliation of the underlying cash balance, receipts by head, expenses by function | `ab_reconciliation()`, `ab_receipts()`, `ab_expenses()` | 11 Budgets and 9 MYEFOs from 2017-18 (expenses by function: Budgets only) |
| Department of Finance, Consolidated Financial Statements (audited) | `ab_financial_statements()` | 2007-08 to 2025-26, general government and whole of government |
| Department of Finance, Monthly Financial Statements | `ab_monthly()` | 2000-01 to the latest month (receipts and payments from 2013-14), with budget profiles |
| Portfolio Budget Statements, program expense line items | `ab_pbs()` | Budgets from 2014-15; Additional Estimates for six years |

The bundled data are a snapshot. `ab_data_info()` shows the edition and
publication date of each source and the latest period it covers. The
script `data-raw/refresh.R` rebuilds the bundle from data.gov.au and
budget.gov.au, finds new Budgets, MYEFOs and Final Budget Outcomes on
its own, and refuses to drop anything already bundled; the development
version is refreshed when a new monthly statement or edition appears.
Where Treasury published both a CSV and a document, the two agree to
the published rounding. Figures are as published, the odd misprint
included (`?ab_historical` lists the one we know of).

## Conventions

- Results are long data frames, and `unit` says what each figure is in:
  AUD million (`aud_m`) everywhere except the Portfolio Budget
  Statements, which are in AUD thousand (`aud_thousand`). The monthly
  statements' AUD billion are converted.
- The per-person table is in the dollars of a year that moves from one
  edition to the next; `prices` says which.
- `measure` says what an economic forecast compares: consumer prices are
  through the year to the June quarter, GDP is the year on the year
  before, and the projections for wages and employment changed from one
  to the other after the 2019-20 MYEFO.
- `estimate` is `TRUE` for years an edition reports as estimates (a
  Final Budget Outcome has none). The underlying cash balance excludes
  net Future Fund earnings up to 2019-20 and includes them from
  2020-21. In the historical tables "na" becomes
  `NA` and "-" (nil) becomes 0. Economic forecasts published as
  fractions ("2 1/4") become decimals (2.25).
- Portfolio Budget Statements figures marked "nfp" (not for
  publication, for commercial or security reasons) are `NA` with
  `nfp = TRUE`.
- Monthly flows are year to date; balance-sheet items are stocks at the
  end of the month (`ytd = FALSE`).
- The Portfolio Budget Statements lines do not add up to total
  spending. In some budgets component lines repeat a program's own lines
  (leave them out with `!component`), administered payments to another
  Commonwealth entity reappear as its spending, and Treasury's credit to
  the Medicare Guarantee Fund reappears as Health's.

## Not here yet

- **The Pre-Election Economic and Fiscal Outlooks** (2019, 2022 and
  2025). There was no MYEFO in 2022-23, which had two Budgets.
- **Tables 6, 9 and 10 in ten editions before 2022**, which the PDFs
  print on rotated pages.
- **Parliamentary Budget Office and AOFM data.** Both sites refuse
  requests that do not come from a web browser.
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

The data are Commonwealth of Australia copyright, published under
Creative Commons Attribution licences: 4.0 International for the
data.gov.au budget tables and Portfolio Budget Statements (some older
editions 2.5 or 3.0 Australia) and for budget documents from the
2024-25 Budget on; 3.0 Australia for earlier budget documents and the
Monthly and Consolidated Financial Statements. Each result records the licence of the
file it came from, and `inst/COPYRIGHTS` sets out the detail.

The licences require attribution, so cite the publication when you use
a figure, for example "Source: Australian Government, Final Budget
Outcome 2025-26". The package code is MIT licensed. ausbudget is not
affiliated with Treasury, Finance, data.gov.au or budget.gov.au.
