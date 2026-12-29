# Historical Australian Government fiscal data

Returns one of the eleven historical tables ("Historical Australian
Government Data") as a tidy long data frame, as published in any Budget,
Mid-Year Economic and Fiscal Outlook (MYEFO) or Final Budget Outcome
(FBO) since 2017-18. The same call works across editions: the tables sit
in Budget Paper No. 1 Statement 10 or 11, MYEFO Appendix D or E and FBO
Appendix B, and are chosen by what they measure. The tables are bundled
with the package, so no internet connection is needed;
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
shows where each came from.

## Usage

``` r
ab_historical(table = "cash", edition = "latest")
```

## Arguments

- table:

  Which table: a key from
  [`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)
  such as `"cash"`, `"net_debt"` or `"accrual"`, or its number (1 to
  11).

- edition:

  Which edition: `"latest"` (default, the most recent release holding
  the table), `"budget"`, `"myefo"` or `"fbo"` for the most recent of
  that kind, an identifier from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)
  such as `"2025-26"`, `"myefo-2025-26"` or `"fbo-2024-25"`, or the year
  a budget's financial year starts (`2025`).

## Value

An `ab_tbl` data frame, one row per year and series, with columns:

- edition:

  Edition the figures come from.

- table:

  Table key.

- sector:

  Institutional sector, `"general_government"` except in the sector
  tables.

- series:

  Series name, e.g. `"underlying_cash_balance"`.

- unit:

  `"aud_m"` (AUD million), `"pct_gdp"` (per cent of GDP),
  `"pct_real_growth"` (per cent real growth) or `"aud_real_per_capita"`.

- year:

  Financial year, e.g. `"2024-25"`.

- value:

  Numeric value; `NA` where the source marks the figure as not
  available, 0 where it marks it as nil.

- prices:

  In the `"real_per_capita"` table only: the year whose dollars the
  figures are in.

- estimate:

  `TRUE` for years the edition reports as estimates rather than
  outcomes. A Final Budget Outcome has none.

## Details

The Final Budget Outcome reports the outcome for the year just ended,
published each September; use it, or the latest edition, for past years.

The notes to the tables list breaks that affect comparisons over time.
Classification changes have been carried back only to 1998-99, and cash
data up to 1997-98 come from a cash accounting framework, later data
from an accrual one. Data before 1976-77 may not be fully consistent
with later years. Debt is valued at historic cost before 1999-2000 and
at market prices from then on, which affects net debt and net interest
payments. The leases standard (AASB 16) changes net debt and net
financial worth from 2019-20. Accrual data start in 1996-97.

The per-person table is in the dollars of the consumer price index's
reference year, which has moved: 2011-12 in most editions, 2024-25 in
the 2024-25 Final Budget Outcome, the 2025-26 MYEFO and the 2026-27
Budget, and 2025-26 since the 2025-26 Final Budget Outcome. `prices`
says which, so check it before comparing editions.

The figures are as published, misprints included. The 2023-24 Budget
prints a headline cash balance of -98,904 for 2019-20 where other
editions have -93,868. The data file of the 2021-22 Budget gives most
figures unrounded: receipts for 2022-23 are 22.697056 per cent of GDP
there and 22.7 in the budget paper. Other editions give the rounded
figures the papers print, so round a difference that involves the
2021-22 Budget.

In the cash table, the underlying cash balance excludes net Future Fund
earnings up to 2019-20 and includes them from 2020-21, in every edition
held: it equals receipts less payments less net Future Fund earnings
before, and receipts less payments after.

Tables come from the data.gov.au CSV files where Treasury published them
(2018-19 to 2026-27 Budgets, except the March and October 2022-23 and
2024-25 Budgets) and otherwise from the documents on budget.gov.au.
Where both exist they agree to the published rounding, and a cell the
CSV leaves blank but the document prints (usually "-", nil) takes the
document's figure. Tables 6, 9 and 10 are printed on rotated pages in
most PDF documents before 2022 and are not read from them, so those
editions hold eight tables unless data.gov.au carries the rest
([`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)
gives the count for each). There was no MYEFO in 2022-23, which had two
Budgets.

## See also

Other historical:
[`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md),
[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md),
[`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md),
[`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)

## Examples

``` r
cash <- ab_historical("cash")
subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
#> # ausbudget: MYEFO 2026-27, historical table 1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://budget.gov.au/content/myefo/download/myefo-2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 60  Columns: 8
#>           edition table             sector                  series    unit
#> 421 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 422 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 423 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 424 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 425 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 426 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 427 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 428 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 429 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#> 430 myefo-2026-27  cash general_government underlying_cash_balance pct_gdp
#>        year value estimate
#> 421 1970-71   2.2    FALSE
#> 422 1971-72   2.0    FALSE
#> 423 1972-73   0.7    FALSE
#> 424 1973-74   1.9    FALSE
#> 425 1974-75   0.3    FALSE
#> 426 1975-76  -1.8    FALSE
#> 427 1976-77  -1.3    FALSE
#> 428 1977-78  -1.9    FALSE
#> 429 1978-79  -1.8    FALSE
#> 430 1979-80  -1.0    FALSE
#> # ... with 50 more rows

# The outcome for 2024-25, from that year's Final Budget Outcome
fbo <- ab_historical("cash", edition = "fbo-2024-25")
subset(fbo, year == "2024-25" & unit == "aud_m")
#> # ausbudget: Final Budget Outcome 2024-25, historical table 1: Receipts, payments, net Future Fund earnings and underlying cash balance
#> # Source:    https://archive.budget.gov.au/2024-25/fbo/download/06_appendix_b.docx
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2025-09-29
#> # Rows: 4  Columns: 8
#>         edition table             sector                   series  unit    year
#> 55  fbo-2024-25  cash general_government                 receipts aud_m 2024-25
#> 165 fbo-2024-25  cash general_government                 payments aud_m 2024-25
#> 330 fbo-2024-25  cash general_government net_future_fund_earnings aud_m 2024-25
#> 385 fbo-2024-25  cash general_government  underlying_cash_balance aud_m 2024-25
#>      value estimate
#> 55  716951    FALSE
#> 165 726941    FALSE
#> 330   7321    FALSE
#> 385  -9990    FALSE

# The same table as published in an earlier budget
ab_historical("net_debt", edition = "2019-20")
#> # ausbudget: Budget 2019-20, historical table 4: Net debt and net interest payments
#> # Source:    https://data.gov.au/data/dataset/2fe0ab1a-3161-477a-9175-5c829d80afab/resource/f9da94df-f572-4ac1-abf4-e8d4b811b8a9/download/budget-paper-no.1-tables.zip and 1 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2019-04-02
#> # Rows: 212  Columns: 8
#>    edition    table             sector   series  unit    year value estimate
#> 1  2019-20 net_debt general_government net_debt aud_m 1970-71   344    FALSE
#> 2  2019-20 net_debt general_government net_debt aud_m 1971-72  -496    FALSE
#> 3  2019-20 net_debt general_government net_debt aud_m 1972-73  -790    FALSE
#> 4  2019-20 net_debt general_government net_debt aud_m 1973-74 -1851    FALSE
#> 5  2019-20 net_debt general_government net_debt aud_m 1974-75 -1901    FALSE
#> 6  2019-20 net_debt general_government net_debt aud_m 1975-76  -341    FALSE
#> 7  2019-20 net_debt general_government net_debt aud_m 1976-77   898    FALSE
#> 8  2019-20 net_debt general_government net_debt aud_m 1977-78  2896    FALSE
#> 9  2019-20 net_debt general_government net_debt aud_m 1978-79  4983    FALSE
#> 10 2019-20 net_debt general_government net_debt aud_m 1979-80  6244    FALSE
#> # ... with 202 more rows
```
