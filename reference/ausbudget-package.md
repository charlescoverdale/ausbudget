# ausbudget: Australian Commonwealth Budget Data

The tables behind the Australian Government Budget, bundled as tidy data
frames. Everything works offline: the data ship with the package and are
refreshed from data.gov.au and budget.gov.au by the maintainer.
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
shows what is held and how recent it is.

## Main functions

- [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md),
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md):
  what is available.

- [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md):
  the eleven historical fiscal tables, from 1970-71, as published in any
  Budget, MYEFO or Final Budget Outcome since 2017-18.

- [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md),
  [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
  [`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md):
  one series as forecast by successive editions, and how far off each
  forecast was.

- [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md):
  Treasury's economic forecasts.

- [`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md),
  [`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md),
  [`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md):
  what moved the balance, receipts by head of revenue and expenses by
  function.

- [`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md):
  the audited accounts.

- [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md):
  Department of Finance Monthly Financial Statements and the budget's
  monthly profiles.

- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md):
  program expense line items from the Portfolio Budget Statements and
  Additional Estimates.

- [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md),
  [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md),
  [`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md):
  figures as a share of GDP or in one year's prices, and the change
  between two editions.

- [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md):
  the files bundled, with the date each was last updated or released.

## Conventions

Financial years are labelled `"2025-26"` (1 July 2025 to 30 June 2026).
Money is in nominal Australian dollars and `unit` says in what multiple:
AUD million (`"aud_m"`) everywhere but the Portfolio Budget Statements,
which are in AUD thousand (`"aud_thousand"`). Editions are identified by
the financial year they cover. Two Budgets were delivered for 2022-23:
`"2022-23"` (March 2022) and `"2022-23-oct"` (October 2022).

## Data licence

The tables are published by the Australian Government (the Treasury and
the Department of Finance) on data.gov.au and budget.gov.au under
Creative Commons Attribution licences. Each result records the licence
of its file; print it to see it.

## See also

Useful links:

- <https://charlescoverdale.github.io/ausbudget/>

- <https://github.com/charlescoverdale/ausbudget>

- Report bugs at <https://github.com/charlescoverdale/ausbudget/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153)) \[copyright holder\]

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153)) \[copyright holder\]

Other contributors:

- Commonwealth of Australia (bundled budget data, see inst/COPYRIGHTS)
  \[copyright holder\]
