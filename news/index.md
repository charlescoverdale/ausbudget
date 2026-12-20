# Changelog

## ausbudget 0.0.0.9000

- The data ship with the package.
  [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md),
  [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md),
  [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
  [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md)
  and
  [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  read the bundled tables and make no network calls, so they work
  offline and behind a firewall and give the same answer on every
  machine. `data-raw/refresh.R` rebuilds the bundle from data.gov.au,
  finds new budgets and Additional Estimates on its own, and refuses to
  drop anything already bundled.
- [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
  lists every bundled file with its edition, publication date, latest
  period and licence. Printed results show the date data.gov.au last
  updated the file.
- [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
  covers the eleven tables of the Budget Paper No. 1 historical
  statement for the seven budgets from 2018-19 that published them,
  across the four file layouts used since 2018-19 and the move between
  Statements 10 and 11.
- [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
  and
  [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
  stack those tables across budgets and compare each estimate with the
  latest outcome.
- [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md)
  covers the Department of Finance Monthly Financial Statements from
  2000-01, and the monthly budget profiles. Months not yet published are
  dropped, balance-sheet items are flagged as stocks (`ytd = FALSE`),
  and the profile status is cleaned to “actual”, “budget profile” or
  “revised budget profile”.
- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  covers the Portfolio Budget Statements program expense line items from
  2017-18, and the Additional Estimates line items.
- [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md)
  and
  [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
  list what each budget published and the table names.
- Four articles: a showcase, forecast performance, in-year tracking and
  program spending.
