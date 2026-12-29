# ausbudget

**ausbudget** has the Australian Government’s budget figures in tidy
tables: what each budget forecast, and what happened.

## A budget is three documents a year, and they don’t line up

The Australian Government reports on its finances again and again. The
Budget sets out its plans, normally in May. The Mid-Year Economic and
Fiscal Outlook (MYEFO) updates them around December. The Final Budget
Outcome says how the year turned out. The Budget and the MYEFO both
forecast the years ahead, so the same year is forecast many times before
the result is known.

That makes some simple questions hard to answer. Was the last deficit
bigger than expected? How good are Treasury’s forecasts? How much of a
change came from new policy, and how much from the economy? The tables
are spread over data.gov.au and budget.gov.au, many of them only as PDF
or Word files, and their names, numbers and layouts change from one
edition to the next.

`ausbudget` puts the main tables from every Budget, MYEFO and Final
Budget Outcome since 2017-18 in one place, with the same columns for
every edition:

![Each budget’s forecast of the underlying cash balance against the
outcome](reference/figures/README-hero.png)

Each budget’s forecast of the underlying cash balance against the
outcome

## How is this different from what already exists?

[readabs](https://CRAN.R-project.org/package=readabs) downloads
statistics from the Australian Bureau of Statistics, and
[readrba](https://CRAN.R-project.org/package=readrba) from the Reserve
Bank. Neither covers the budget papers.

`ausbudget` downloads nothing. The figures come with the package, so it
works offline and gives the same answer on every computer. Each result
says which file it came from.

## Installation

``` r

# install.packages("devtools")
devtools::install_github("charlescoverdale/ausbudget")
```

## Examples

### 1. Was the budget in surplus or deficit?

The underlying cash balance is the figure most often quoted. Here it is
from the latest Final Budget Outcome:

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

`aud_m` is AUD million, and `pct_gdp` is per cent of GDP. A minus sign
is a deficit.

### 2. How good are the forecasts?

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

An error is the outcome minus the forecast, in percentage points of GDP,
so a positive number means the budget did better than expected.
`horizon` counts the years ahead: 0 is the year the document covers, and
-1 the year before it. With so few budgets, one year can move a mean a
long way: the 2019-20 Budget, written before the pandemic, missed its
own year by 4.7 points. The median is worth reading too.

### 3. What moved the budget: new policy, or the economy?

``` r

r <- ab_reconciliation(editions = "myefo")
r <- subset(r, series %in% c("policy_total", "parameter_total"))
tapply(r$value, list(r$series, r$year), sum)
#>                 2026-27 2027-28 2028-29 2029-30
#> parameter_total    6179   -4966  -17712  -10133
#> policy_total        300    1777    5512    5631
```

These are the changes between the Budget and the latest MYEFO, in AUD
million. A positive number improves the balance. “Policy” is what the
government decided. “Parameter” is everything else, such as a stronger
or weaker economy. Over these four years, new policy added to the
balance and other changes took away more.

## Functions

### Forecasts and outcomes

| Function | What it gives |
|----|----|
| [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md) | The historical tables, the longest from 1970-71: the cash balance, receipts, payments, net debt, net worth |
| [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md) | Every edition’s forecast of one series, side by side |
| [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md) | How far each forecast missed |
| [`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md) | A range around the latest forecasts, from past errors |
| [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md) | Treasury’s forecasts of GDP, prices, wages and unemployment |

### Inside the budget

| Function | What it gives |
|----|----|
| [`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md) | Each tax and other source of income, and its forecasts |
| [`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md) | Spending by purpose, such as health, defence and welfare |
| [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md) | Spending on each program, from the Portfolio Budget Statements |
| [`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md) | What changed since the last edition: policy decisions, or everything else |
| [`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md) | Any two tables compared, such as a Budget and the MYEFO after it |

### The accounts

| Function | What it gives |
|----|----|
| [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md) | The year so far, against the budget’s monthly profile |
| [`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md) | The audited accounts since 2007-08 |

### Helpers

| Function | What it gives |
|----|----|
| [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md), [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md) | Any amount in constant prices, or as a share of GDP |
| [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md), [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md), [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md) | What is in the package |
| [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md) | The file, date and licence behind each table |

### Good to know

- **What is covered?** Eleven Budgets, nine MYEFOs and nine Final Budget
  Outcomes since 2017-18, the monthly totals since 2000-01 (the full
  monthly statements since 2005-06), and program spending since 2014-15.
- **The figures are a snapshot.**
  [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
  gives the date of each source. Update the package for newer ones.
- **What is missing?** The outlooks published before the 2019, 2022 and
  2025 elections, the July 2020 Economic and Fiscal Update, three of the
  historical tables in ten editions before 2022, and state budgets.
- **Units.** Amounts are in AUD million, except program spending
  ([`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)),
  which is in AUD thousand. The `unit` column says which.
- **The cash balance changed meaning.** It leaves out the Future Fund’s
  net earnings up to 2019-20, and includes them from 2020-21.
- **Monthly revenue and expenses leave out the GST up to 2006-07.**
  Those lines have names ending in `_excl_gst`, so that they are not
  joined to the later ones.
- **Treasury publishes its own ranges** around the main forecasts, in
  the budget statement on forecasting performance. Use those where they
  cover what you need.
  [`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md)
  is for the rest, and rests on fewer than ten past forecasts.
- **Program spending does not add up to total spending.** Some payments
  appear twice, for example when one department pays another.
- **More reading:** [the budget in five
  charts](https://charlescoverdale.github.io/ausbudget/articles/budget.html),
  [how good are budget
  forecasts?](https://charlescoverdale.github.io/ausbudget/articles/forecasts.html),
  [what moves the
  budget](https://charlescoverdale.github.io/ausbudget/articles/statements.html),
  and [getting
  started](https://charlescoverdale.github.io/ausbudget/articles/ausbudget.html).

## Academic references

- Clark, J., Gibbons, C., Morrissey, S., Pooley, J., Pye, E., Wilcox, R.
  and Willard, L. (2014). Estimates of uncertainty around Australian
  budget forecasts. *OECD Journal on Budgeting*, 13(3), 1-19.
  [doi:10.1787/budget-13-5jxvd4xlns7j](https://doi.org/10.1787/budget-13-5jxvd4xlns7j).
  Uses past forecast errors to put a range around budget forecasts, as
  [`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md)
  does. The same authors’ [Treasury working
  paper](https://treasury.gov.au/publication/estimates-of-uncertainty-around-budget-forecasts)
  is free to read.
- Ericsson, N. R. and Martinez, A. B. (2019). Evaluating government
  budget forecasts. In *The Palgrave Handbook of Government Budget
  Forecasting*, 37-69.
  [doi:10.1007/978-3-030-18195-6_3](https://doi.org/10.1007/978-3-030-18195-6_3).
  How to judge budget forecasts, with examples from the United States.
- Australian Government. [Budget
  archive](https://archive.budget.gov.au/). The budget papers
  themselves.

## Related packages

| Package | What it does |
|----|----|
| [readabs](https://CRAN.R-project.org/package=readabs) | Australian Bureau of Statistics data |
| [readrba](https://CRAN.R-project.org/package=readrba) | Reserve Bank of Australia data |
| [ato](https://github.com/charlescoverdale/ato) | Australian tax statistics |
| [debtkit](https://github.com/charlescoverdale/debtkit) | Whether a government’s debt is sustainable |
| [obr](https://github.com/charlescoverdale/obr) | The same questions for the UK, from the Office for Budget Responsibility |

## Licence

The package is under the MIT licence. The figures are Commonwealth of
Australia copyright, under Creative Commons Attribution licences. Each
result records the licence of its file, and `inst/COPYRIGHTS` has the
detail. Credit the publication when you use a figure, for example
“Source: Australian Government, Final Budget Outcome 2025-26”. The
package is not connected with the Australian Government.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/ausbudget/issues).

## Keywords

Australia, federal budget, MYEFO, Final Budget Outcome, underlying cash
balance, net debt, budget forecasts, fiscal policy, Treasury, government
spending, tax receipts
