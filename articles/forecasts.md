# How good are budget forecasts?

Every Budget publishes estimates for the year under way, the budget year
and three forward years; every MYEFO revises them in December; and every
September the Final Budget Outcome reports what actually happened.
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
lines the estimates up and
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
scores them against the outcome. Treasury reviews its own record in each
Budget (Statement 8 in 2026-27), with errors going back to the late
1990s; the tables here start in 2017-18 but cover every series and the
MYEFOs as well.

``` r

library(ausbudget)

# Budgets only, scored against the first published outcome (the FBO)
score <- function(series, unit, type = "budget") {
  ab_forecast_errors(series, unit = unit, type = type, outcome = "first")
}
receipts <- score("receipts", "aud_m")
receipts_gdp <- score("receipts", "pct_gdp")
payments_gdp <- score("payments", "pct_gdp")
balance_gdp <- score("underlying_cash_balance", "pct_gdp")
balance_myefo <- score("underlying_cash_balance", "pct_gdp", type = "myefo")
net_debt <- ab_vintages("net_debt", unit = "pct_gdp", table = "net_debt",
                        type = "budget")
```

The package holds 11 Budgets, 9 MYEFOs and 9 Final Budget Outcomes, from
2017-18 on. Each estimate is compared with the first published outcome
for its year, normally that year’s Final Budget Outcome (2017-18 to
2025-26), so later reclassifications do not count as forecast errors.
Sections 1 to 3 score the Budgets, section 4 asks how much the MYEFO
improves on them, and section 5 looks at the economic forecasts
underneath. The sample is short and spans the pandemic, so treat the
averages as a description of recent budgets, not a settled bias.

## 1. Receipts have come in above forecast

![Dot plot of receipts forecast errors in AUD billion by forecast
horizon. The average error rises from AUD 36 billion in the budget year
to AUD 89 billion three years out; 36 of 43 estimates were too
low.](figures/forecasts-receipts-1.png)

On average the budget-year estimate of receipts was AUD 36 billion too
low, and the miss grows with the horizon to AUD 89 billion three years
out. Part of that is the size of the economy: nominal GDP grew faster
than the Budget expected in 9 of the 10 budget years with an outcome, so
there was more income to tax. Measured as a share of GDP, the average
budget-year error is +0.7 percentage points.

## 2. Net debt has come in below forecast

![Line chart of each budget's net debt forecast, per cent of GDP,
against the outcome. 70 per cent of estimates with a known outcome were
too high; the largest miss was 25.4
points.](figures/forecasts-debt-1.png)

Net debt is a stock, so a run of better-than-expected deficits
accumulates. The pandemic budgets braced for net debt as high as 43.8
per cent of GDP; it peaked at 28.3 per cent, as the latest Final Budget
Outcome measures it.

## 3. Where the budget-year miss came from

![Bar chart splitting each budget's error on the underlying cash balance
in the budget year into receipts and payments. Payments account for 56
per cent of the absolute error.](figures/forecasts-decomp-1.png)

The underlying cash balance error is the receipts error less the
payments error (and a small Future Fund term). The 2019-20 Budget,
delivered in April 2019, missed the 2019-20 balance by −4.7 points of
GDP, and 67 per cent of the miss was payments: the pandemic support came
after the forecasts were set. The October 2020 Budget then put payments
3.2 points of GDP higher than they turned out, and the balance came in
4.5 points better than it expected.

## 4. The mid-year update narrows the miss

![Dumbbell chart of the error on each year's underlying cash balance at
the Budget and at the MYEFO that December. The mean absolute error falls
from 2.1 to 1.7 points of GDP; the MYEFO was at least as close in 8 of 8
years.](figures/forecasts-myefo-1.png)

By December the year is almost half gone, so the MYEFO has less left to
guess and misses by less. It still leans the same way as the Budget: in
7 of the 8 years both expected a worse balance than the outcome.

## 5. The economic forecasts behind the fiscal ones

![Two panels comparing each Budget's forecast for the budget year with
the outcome, for real GDP growth and consumer price inflation. Inflation
outran the forecast in each of 2020-21 to 2022-23, by up to 4.3
points.](figures/forecasts-econ-1.png)

The 2021-22 Budget expected inflation of 1.75 per cent for the year
ahead; it came in at 6.1 per cent. Real GDP growth came within a point
of the forecast in 8 of 10 Budgets; the misses were the pandemic years.

## Summary by horizon

| Edition | Horizon        | Estimates | Mean error | Mean absolute error |
|:--------|:---------------|----------:|-----------:|--------------------:|
| Budget  | Year under way |         9 |       +0.7 |                 0.7 |
| Budget  | Budget year    |        10 |       +1.4 |                 2.4 |
| Budget  | Year 1         |         9 |       +0.7 |                 3.2 |
| Budget  | Year 2         |         8 |       -0.1 |                 3.3 |
| Budget  | Year 3         |         7 |       -0.2 |                 2.4 |
| MYEFO   | Year under way |         8 |       +0.6 |                 1.7 |
| MYEFO   | Year 1         |         7 |       +0.0 |                 3.2 |
| MYEFO   | Year 2         |         6 |       -0.6 |                 3.8 |
| MYEFO   | Year 3         |         5 |       -0.6 |                 3.1 |

Underlying cash balance forecast errors against the first published
outcome, percentage points of GDP (outcome minus forecast). {.table}

To repeat the analysis for any other series, swap the series and unit:
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
lists what each table holds.

``` r

ab_forecast_errors("tax_receipts", unit = "pct_gdp", table = "receipts")
ab_forecast_errors("net_interest_payments", unit = "aud_m", table = "net_debt",
                   outcome = "first")
ab_economy("unemployment_rate")
```
