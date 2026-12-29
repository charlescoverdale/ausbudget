# Expenses by function of government

Returns the estimates of expenses by function (defence, health, social
security and welfare and the rest) from every Budget held, for the year
then under way and over the forward estimates.

## Usage

``` r
ab_expenses(series = NULL, editions = NULL)
```

## Arguments

- series:

  Functions to keep, e.g. `"health"` or `"defence"`. Default `NULL`
  keeps all, including `"total_expenses"`.

- editions:

  Budgets to keep: identifiers from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year (`2024` for the 2024-25 Budget) or `"latest"`. Default `NULL`
  keeps every Budget.

## Value

An `ab_tbl` data frame, in AUD million, with columns `edition`,
`released`, `series`, `label`, `year`, `horizon` (years after the
Budget's own financial year), `estimate`, `unit` (`"aud_m"`) and
`value`.

## Details

These are accrual expenses, not cash payments, classified by the
functions of government of the Government Finance Statistics framework.
The functions add up to `total_expenses` in every Budget to the
published rounding. "Other purposes" includes public debt interest,
general assistance to state, territory and local governments, natural
disaster relief and the contingency reserve. A MYEFO publishes expenses
by function only in a wide supplementary table, which is not read.

## See also

Other statements:
[`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md),
[`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md)

## Examples

``` r
ex <- ab_expenses(c("health", "defence"), editions = "latest")
ex
#> # ausbudget: Expenses by function, 1 edition
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 10  Columns: 9
#>    edition   released  series   label    year horizon estimate  unit  value
#> 1  2026-27 2026-05-12 defence Defence 2025-26      -1     TRUE aud_m  52854
#> 2  2026-27 2026-05-12 defence Defence 2026-27       0     TRUE aud_m  52055
#> 3  2026-27 2026-05-12 defence Defence 2027-28       1     TRUE aud_m  53840
#> 4  2026-27 2026-05-12 defence Defence 2028-29       2     TRUE aud_m  58790
#> 5  2026-27 2026-05-12 defence Defence 2029-30       3     TRUE aud_m  61860
#> 6  2026-27 2026-05-12  health  Health 2025-26      -1     TRUE aud_m 127015
#> 7  2026-27 2026-05-12  health  Health 2026-27       0     TRUE aud_m 136918
#> 8  2026-27 2026-05-12  health  Health 2027-28       1     TRUE aud_m 140430
#> 9  2026-27 2026-05-12  health  Health 2028-29       2     TRUE aud_m 144648
#> 10 2026-27 2026-05-12  health  Health 2029-30       3     TRUE aud_m 148915
```
