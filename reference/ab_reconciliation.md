# What moved the budget balance: policy decisions or parameters

Returns the reconciliation of underlying cash balance estimates from
every Budget and Mid-Year Economic and Fiscal Outlook held. Each one
starts from the previous update's estimate of the balance, adds the
effect of the Government's policy decisions and of parameter and other
variations (the economy, prices, take-up), and ends at its own estimate.
Stacked across editions, it splits every revision to the budget bottom
line into what the Government chose and what happened to it.

## Usage

``` r
ab_reconciliation(editions = NULL)
```

## Arguments

- editions:

  Editions to keep: identifiers from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
  `"latest"` for the most recent of that kind. Default `NULL` keeps
  every Budget and MYEFO.

## Value

An `ab_tbl` data frame, in AUD million, with columns `edition`, `type`
(`"budget"` or `"myefo"`), `released`, `from` (the update the edition
reconciles from, as published, e.g. `"2025-26 MYEFO"` or `"2025 PEFO"`),
`series`, `year`, `horizon` (years after the edition's own financial
year), `unit` (`"aud_m"`) and `value`. The series are:

- start_balance:

  The underlying cash balance as estimated in the previous update.

- policy_receipts, policy_payments:

  The effect of policy decisions on receipts and on payments.

- policy_total:

  Their effect on the underlying cash balance.

- parameter_receipts, parameter_payments:

  The effect of parameter and other variations on receipts and on
  payments.

- parameter_net_future_fund_earnings:

  The effect on net Future Fund earnings, which the balance excluded
  until 2020-21 (editions to the 2019-20 MYEFO only).

- parameter_total:

  Their effect on the underlying cash balance.

- end_balance:

  The edition's own estimate of the underlying cash balance.

## Details

Signs follow the published tables: a positive figure for receipts raises
the balance, a positive figure for payments lowers it, so each total is
receipts less payments (less net Future Fund earnings where shown).
`start_balance` plus the two totals equals `end_balance` in every
edition-year held, to the published rounding. Policy decisions exclude
their secondary impact on public debt interest, and offsets from the
Contingency Reserve for decisions taken; both are in the parameter and
other variations.

Where a Budget follows both a PEFO and a MYEFO, its table also
reconciles the PEFO to the MYEFO; only the last stage, into the edition
itself, is kept, since the earlier one is the MYEFO's own. The tables'
total column (the sum over the forward estimates) is not kept. There was
no MYEFO in 2022-23, so the 2023-24 Budget reconciles from the October
2022-23 Budget.

## See also

Other statements:
[`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md),
[`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md)

## Examples

``` r
r <- ab_reconciliation(editions = "latest")
r
#> # ausbudget: Reconciliation of underlying cash balance estimates, 1 edition
#> # Source:    https://budget.gov.au/content/myefo/download/myefo-2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 32  Columns: 9
#>          edition  type   released           from          series    year
#> 1  myefo-2026-27 myefo 2026-12-11 2026-27 Budget   start_balance 2026-27
#> 2  myefo-2026-27 myefo 2026-12-11 2026-27 Budget   start_balance 2027-28
#> 3  myefo-2026-27 myefo 2026-12-11 2026-27 Budget   start_balance 2028-29
#> 4  myefo-2026-27 myefo 2026-12-11 2026-27 Budget   start_balance 2029-30
#> 5  myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_receipts 2026-27
#> 6  myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_receipts 2027-28
#> 7  myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_receipts 2028-29
#> 8  myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_receipts 2029-30
#> 9  myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_payments 2026-27
#> 10 myefo-2026-27 myefo 2026-12-11 2026-27 Budget policy_payments 2027-28
#>    horizon  unit  value
#> 1        0 aud_m -31542
#> 2        1 aud_m -31000
#> 3        2 aud_m -34445
#> 4        3 aud_m -25259
#> 5        0 aud_m    311
#> 6        1 aud_m   4664
#> 7        2 aud_m   5277
#> 8        3 aud_m   5601
#> 9        0 aud_m     10
#> 10       1 aud_m   2888
#> # ... with 22 more rows

# Policy against parameters, in the budget year of each Budget
x <- subset(ab_reconciliation(), type == "budget" & horizon == 0 &
  series %in% c("policy_total", "parameter_total"))
tapply(x$value, list(x$edition, x$series), sum)
#>             parameter_total policy_total
#> 2017-18                1599        -2299
#> 2018-19                6674         -643
#> 2019-20                5689        -2745
#> 2020-21              -59926      -159782
#> 2021-22               20051       -18210
#> 2022-23               38070       -17173
#> 2022-23-oct           42181        -1096
#> 2023-24               42153       -12022
#> 2024-25                  51        -9509
#> 2025-26               12037        -7244
#> 2026-27                9281        -6520
```
