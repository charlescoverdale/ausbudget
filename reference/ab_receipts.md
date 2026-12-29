# Receipts by head of revenue

Returns the Australian Government general government (cash) receipts
table from every Budget and Mid-Year Economic and Fiscal Outlook held:
each tax (income tax withheld, company tax, GST, fuel excise and the
rest) and non-tax receipts, for the latest actual year and over the
forward estimates. Successive editions give the forecast vintages of
every head of revenue.

## Usage

``` r
ab_receipts(series = NULL, editions = NULL)
```

## Arguments

- series:

  Series to keep, e.g. `"company_tax"`, `"gst"` or `"total_receipts"`.
  Default `NULL` keeps all. Names are standardised across editions;
  `label` keeps the published wording, less stray spaces inside words
  that some PDFs carry.

- editions:

  Editions to keep: identifiers from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
  `"latest"` for the most recent of that kind. Default `NULL` keeps
  every Budget and MYEFO.

## Value

An `ab_tbl` data frame, in AUD million, with columns `edition`, `type`,
`released`, `series`, `label`, `year`, `horizon` (years after the
edition's own financial year), `estimate` (`FALSE` for the actual year),
`unit` (`"aud_m"`) and `value`.

## Details

Totals are kept alongside their parts: `individuals_total` (gross income
tax withholding plus gross other individuals less refunds),
`excise_customs_total`, `income_taxation`, `indirect_taxation`,
`taxation`, `non_taxation` and `total_receipts`, which agree with their
parts in every edition to the published rounding. Refunds are positive
figures that are subtracted. Series starting `memo_` are memorandum
items, already counted above (capital gains tax, for instance, is part
of individuals, company and superannuation fund taxes). Editions before
the 2026-27 Budget split other customs duty into
`customs_textiles_clothing_and_footwear`,
`customs_passenger_motor_vehicles` and `customs_other_imports`; later
ones publish `other_customs_duty` alone.

## See also

Other statements:
[`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md),
[`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md)

## Examples

``` r
gst <- ab_receipts("gst")
subset(gst, horizon == 1)
#> # ausbudget: Receipts by head of revenue (cash), 20 editions
#> # Source:    https://archive.budget.gov.au/2017-18/bp1/bp1.pdf and 19 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 20  Columns: 10
#>          edition   type   released series                  label    year
#> 4        2017-18 budget 2017-05-09    gst Goods and services tax 2018-19
#> 9  myefo-2017-18  myefo 2017-12-18    gst Goods and services tax 2018-19
#> 15       2018-19 budget 2018-05-08    gst Goods and services tax 2019-20
#> 20 myefo-2018-19  myefo 2018-12-17    gst Goods and services tax 2019-20
#> 26       2019-20 budget 2019-04-02    gst Goods and services tax 2020-21
#> 31 myefo-2019-20  myefo 2019-12-16    gst Goods and services tax 2020-21
#> 36       2020-21 budget 2020-10-06    gst Goods and services tax 2021-22
#> 40 myefo-2020-21  myefo 2020-12-17    gst Goods and services tax 2021-22
#> 46       2021-22 budget 2021-05-11    gst Goods and services tax 2022-23
#> 50 myefo-2021-22  myefo 2021-12-16    gst Goods and services tax 2022-23
#>    horizon estimate  unit value
#> 4        1     TRUE aud_m 65831
#> 9        1     TRUE aud_m 66039
#> 15       1     TRUE aud_m 69995
#> 20       1     TRUE aud_m 69195
#> 26       1     TRUE aud_m 70153
#> 31       1     TRUE aud_m 67734
#> 36       1     TRUE aud_m 65602
#> 40       1     TRUE aud_m 66641
#> 46       1     TRUE aud_m 75231
#> 50       1     TRUE aud_m 76861
#> # ... with 10 more rows

# Company tax: what each Budget expected for the year ahead
co <- ab_receipts("company_tax", editions = "budget")
co
#> # ausbudget: Receipts by head of revenue (cash), 1 edition
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 6  Columns: 10
#>   edition   type   released      series       label    year horizon estimate
#> 1 2026-27 budget 2026-05-12 company_tax Company tax 2024-25      -2    FALSE
#> 2 2026-27 budget 2026-05-12 company_tax Company tax 2025-26      -1     TRUE
#> 3 2026-27 budget 2026-05-12 company_tax Company tax 2026-27       0     TRUE
#> 4 2026-27 budget 2026-05-12 company_tax Company tax 2027-28       1     TRUE
#> 5 2026-27 budget 2026-05-12 company_tax Company tax 2028-29       2     TRUE
#> 6 2026-27 budget 2026-05-12 company_tax Company tax 2029-30       3     TRUE
#>    unit  value
#> 1 aud_m 138762
#> 2 aud_m 148500
#> 3 aud_m 154000
#> 4 aud_m 151700
#> 5 aud_m 148700
#> 6 aud_m 151600
```
