# Getting started with ausbudget

ausbudget reads the machine-readable tables published with the
Australian Government Budget on data.gov.au and returns tidy long data
frames. The code below downloads data, so it is not run when this
vignette is built.

## What is available

``` r

library(ausbudget)

ab_budgets()   # budget editions and what each published
ab_tables()    # the eleven historical tables, by name
```

The historical statement of Budget Paper No. 1 (“Historical Australian
Government Data”) moved between Statement 10 and Statement 11 from one
budget to the next, and the files changed layout four times since
2018-19. ausbudget names each table by what it measures, so the same
call works for any budget.

## Long-run fiscal aggregates

``` r

cash <- ab_historical("cash")
subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")

# The same table as published in the 2021-22 Budget
ab_historical("cash", budget = "2021-22")

# Net debt, accrual aggregates, sector tables
ab_historical("net_debt")
ab_historical("accrual")
ab_historical("sector_cash")
```

Every result has the columns `budget`, `table`, `sector`, `series`,
`unit`, `year`, `value` and `estimate`. Units are `"aud_m"` (AUD
million), `"pct_gdp"`, `"pct_real_growth"` and `"aud_real_per_capita"`.
`estimate` is `TRUE` for the years the budget reports as estimates.

## Forecast vintages

Each budget ends its historical tables with estimates for the current
year and four more.
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
stacks one series across budgets;
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
compares each estimate with the outcome reported in the latest budget.

``` r

ucb <- ab_vintages("underlying_cash_balance", unit = "pct_gdp")
err <- ab_forecast_errors(vintages = ucb)
aggregate(error ~ horizon, data = err, FUN = mean)
```

## During the year

The Department of Finance publishes the general government accounts
monthly, year to date, with the profile the budget expected.

``` r

actual  <- ab_monthly("aggregates", years = "2025-26")
profile <- ab_monthly("aggregates", profile = TRUE, years = "2025-26")
ab_monthly("taxation", years = "2025-26")   # tax by head
```

## Agencies and programs

``` r

pbs <- ab_pbs("2026-27")
subset(pbs, portfolio == "Treasury" & year == "2026-27")

# Additional Estimates, tabled around February
ab_pbs("2025-26", stage = "additional")
```

Values in the Portfolio Budget Statements are AUD thousand. Administered
payments to another Commonwealth entity also appear as that entity’s
revenue from government, so do not sum across expense types.

## Caching

Downloads are cached in `tools::R_user_dir("ausbudget", "cache")`. Files
that data.gov.au re-uploads under the same address, such as the monthly
statements, are downloaded again when their last-modified stamp changes.

``` r

ab_cache_info()
ab_clear_cache()
```
