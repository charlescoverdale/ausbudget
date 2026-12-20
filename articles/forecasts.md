# How good are budget forecasts?

Every budget publishes estimates for the year under way, the budget year
and three forward years, and every later budget reports what actually
happened.
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
lines those estimates up and
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
scores them, which is the starting point for a forecast-performance
review of the kind Treasury publishes after each large revision.

``` r

library(ausbudget)

receipts <- ab_forecast_errors("receipts", unit = "aud_m")
receipts_gdp <- ab_forecast_errors("receipts", unit = "pct_gdp")
payments_gdp <- ab_forecast_errors("payments", unit = "pct_gdp")
balance_gdp <- ab_forecast_errors("underlying_cash_balance", unit = "pct_gdp")
net_debt <- ab_vintages("net_debt", unit = "pct_gdp", table = "net_debt")
```

Machine-readable historical tables exist for 7 budgets, from 2018-19 on;
none were published on data.gov.au for 2022-23 (March), 2022-23
(October) and 2024-25. The sample is short and spans the pandemic, so
treat the averages below as a description of recent budgets, not a
settled bias.

## 1. Receipts have come in above forecast

![Dot plot of receipts forecast errors in AUD billion by forecast
horizon. The average error rises from AUD 31 billion in the budget year
to AUD 105 billion three years out; 19 of 23 estimates were too
low.](figures/forecasts-receipts-1.png)

On average the budget-year estimate of receipts was AUD 31 billion too
low, and the miss grows with the horizon to AUD 105 billion three years
out. Part of that is nominal: inflation and commodity prices ran well
above the budgets’ assumptions after 2021, lifting tax collections in
dollars. Measured as a share of GDP, which strips out most of the price
surprise, the average budget-year error is +0.3 percentage points.

## 2. Net debt has come in below forecast

![Line chart of each budget's net debt forecast, per cent of GDP,
against the outcome. 65 per cent of estimates with a known outcome were
too high; the largest miss was 25.5
points.](figures/forecasts-debt-1.png)

Net debt is a stock, so a run of better-than-expected deficits
accumulates. The pandemic budgets braced for net debt above 44 per cent
of GDP; it peaked at 28.3 per cent.

## 3. Where the budget-year miss came from

![Bar chart splitting each budget's error on the underlying cash balance
in the budget year into receipts and payments. Payments account for 65
per cent of the absolute error.](figures/forecasts-decomp-1.png)

The underlying cash balance error is the receipts error less the
payments error (and a small Future Fund term). The 2019-20 Budget,
delivered in April 2019, missed the 2019-20 balance by −4.7 points of
GDP, and 65 per cent of the miss was payments: the pandemic support came
after the forecasts were set. The October 2020 Budget then forecast more
spending than was needed, and the balance came in 4.6 points better than
it expected.

## Summary by horizon

| Horizon        | Estimates | Mean error | Mean absolute error |
|:---------------|----------:|-----------:|--------------------:|
| Year under way |         5 |       +0.7 |                 0.7 |
| Budget year    |         5 |       +1.1 |                 3.0 |
| Year 1         |         5 |       -0.1 |                 4.4 |
| Year 2         |         4 |       +0.0 |                 4.6 |
| Year 3         |         4 |       +1.0 |                 2.1 |

Underlying cash balance forecast errors, percentage points of GDP
(outcome minus forecast). {.table}

To repeat the analysis for any other series, swap the series and unit:
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
lists what each table holds.

``` r

ab_forecast_errors("tax_receipts", unit = "pct_gdp", table = "receipts")
ab_forecast_errors("net_interest_payments", unit = "aud_m", table = "net_debt")
```
