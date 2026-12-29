# List the historical tables

The historical Australian Government data published with every Budget
(Budget Paper No. 1 Statement 10 or 11), MYEFO (Appendix D or E) and
Final Budget Outcome (Appendix B) has carried the same eleven tables, in
the same order, since 2017-18. ausbudget names each table by what it
measures.

## Usage

``` r
ab_tables()
```

## Value

A data frame with columns `table` (key passed to
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)),
`number` (position in the statement), `title`, `start` (first year
covered), `series` (comma-separated series names) and `units`.

## See also

Other budgets:
[`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md),
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md),
[`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)

## Examples

``` r
ab_tables()
#>              table number
#> 1             cash      1
#> 2         headline      2
#> 3         receipts      3
#> 4         net_debt      4
#> 5              ags      5
#> 6          accrual      6
#> 7        net_worth      7
#> 8          revenue      8
#> 9      sector_cash      9
#> 10  sector_accrual     10
#> 11 real_per_capita     11
#>                                                                                                       title
#> 1                                  Receipts, payments, net Future Fund earnings and underlying cash balance
#> 2         Net cash flows from investments in financial assets for policy purposes and headline cash balance
#> 3                                               Taxation receipts, non-taxation receipts and total receipts
#> 4                                                                        Net debt and net interest payments
#> 5                           Face value of Australian Government Securities (AGS) on issue and interest paid
#> 6                       Revenue, expenses, net operating balance, net capital investment and fiscal balance
#> 7                                                                         Net worth and net financial worth
#> 8                                          Accrual taxation revenue, non-taxation revenue and total revenue
#> 9                                               Cash receipts, payments and surplus by institutional sector
#> 10                                     Accrual revenue, expenses and fiscal balance by institutional sector
#> 11 Receipts, payments, underlying cash balance, net debt and net interest payments in real per capita terms
#>      start
#> 1  1970-71
#> 2  1970-71
#> 3  1970-71
#> 4  1970-71
#> 5  1970-71
#> 6  1996-97
#> 7  1999-00
#> 8  1999-00
#> 9  1988-89
#> 10 1996-97
#> 11 1970-71
#>                                                                                                                series
#> 1                                               receipts, payments, net_future_fund_earnings, underlying_cash_balance
#> 2                                                   receipts, payments, net_policy_investments, headline_cash_balance
#> 3                                                                      tax_receipts, non_tax_receipts, total_receipts
#> 4                                                                                     net_debt, net_interest_payments
#> 5                                                               ags_on_issue, ags_treasurers_direction, interest_paid
#> 6                                    revenue, expenses, net_operating_balance, net_capital_investment, fiscal_balance
#> 7                                                                                      net_worth, net_financial_worth
#> 8                                                                         tax_revenue, non_tax_revenue, total_revenue
#> 9                                                           receipts, payments, underlying_cash_balance, cash_surplus
#> 10                                                                                  revenue, expenses, fiscal_balance
#> 11 tax_receipts, non_tax_receipts, total_receipts, payments, underlying_cash_balance, net_debt, net_interest_payments
#>                              units
#> 1  aud_m, pct_gdp, pct_real_growth
#> 2                   aud_m, pct_gdp
#> 3                   aud_m, pct_gdp
#> 4                   aud_m, pct_gdp
#> 5                   aud_m, pct_gdp
#> 6                   aud_m, pct_gdp
#> 7                   aud_m, pct_gdp
#> 8                   aud_m, pct_gdp
#> 9                            aud_m
#> 10                           aud_m
#> 11             aud_real_per_capita
```
