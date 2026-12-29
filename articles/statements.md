# What moves the budget: revisions, revenue, spending and the balance sheet

The historical tables say where the budget balance is. The budget
statements say why it moved and what is in it: each Budget and MYEFO
reconciles its balance with the previous update, sets out receipts by
head of revenue and, in a Budget, expenses by function. Each year the
Department of Finance then publishes the audited accounts for the year
just ended. This article uses all four, and ends with ranges around the
latest forecasts.

``` r

library(ausbudget)

recon <- ab_reconciliation()
latest_budget <- ab_expenses(editions = "budget")
balance <- ab_financial_statements("balance", sector = "general_government")
bands <- ab_forecast_bands("underlying_cash_balance", unit = "pct_gdp")
```

## 1. Parameter changes give, policy decisions take

![Step chart of the cumulative effect on the underlying cash balance of
parameter and other variations and of policy decisions, summed over
every Budget and MYEFO from 2017-18 Budget to 2026-27 MYEFO. Parameter
changes add up to +448 billion AUD and policy decisions to −565 billion
AUD.](figures/statements-recon-1.png)

Each update splits the change in the balance since the previous one into
policy decisions (new spending, savings and tax changes) and parameter
and other variations (the economy, prices, commodity markets and the
take-up of existing programs). The October 2020 Budget dominates the
early years: parameter changes cut AUD 281 billion from the balance over
its forward estimates and policy decisions a further AUD 233 billion.

From the 2021-22 Budget on, parameter changes improved the balance by
AUD 599 billion: receipts upgrades of AUD 824 billion less AUD 225
billion of higher payments. Policy decisions used AUD 269 billion of it,
or 45 per cent: they added AUD 292 billion to payments and AUD 23
billion to receipts.

``` r

r <- ab_reconciliation(editions = "latest")
r <- subset(r, series %in% c("start_balance", "policy_total",
                             "parameter_total", "end_balance"))
tapply(r$value, list(r$series, r$year), sum)
#>                 2026-27 2027-28 2028-29 2029-30
#> end_balance      -25062  -34189  -46646  -29760
#> parameter_total    6179   -4966  -17712  -10133
#> policy_total        300    1777    5512    5631
#> start_balance    -31542  -31000  -34445  -25259
```

## 2. Where the extra revenue came from

![Waterfall chart from the 2021-22 Budget's forecast of 2024-25
receipts, 572 billion AUD, to the outcome, 717 billion AUD, by head of
revenue. Individuals' income tax accounts for 77 billion AUD of the 145
billion AUD gap and company tax for 38 billion
AUD.](figures/statements-receipts-1.png)

The 2021-22 Budget expected inflation of 1.75 per cent and assumed the
iron ore price would fall to USD 55 a tonne by March 2022. Later Budgets
put the higher receipts down to a strong labour market, wage growth and
commodity prices that stayed high for longer than assumed. Capital gains
tax (a memorandum item, inside the individuals, companies and
superannuation funds heads) came in AUD 10.4 billion higher.

[`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md)
lines up any two editions in the same way:

``` r

gst <- ab_compare(ab_receipts("gst", editions = "2026-27"),
                  ab_receipts("gst", editions = "myefo-2026-27"))
gst
#> # ausbudget: Changes from Budget 2026-27 to MYEFO 2026-27
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf and 1 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 6  Columns: 6
#>   series    year  unit before  after change
#> 1    gst 2024-25 aud_m  90322     NA     NA
#> 2    gst 2025-26 aud_m  96341  96105   -236
#> 3    gst 2026-27 aud_m 103249 101863  -1386
#> 4    gst 2027-28 aud_m 107868 106930   -938
#> 5    gst 2028-29 aud_m 114263 113201  -1062
#> 6    gst 2029-30 aud_m 120191 120551    360
```

## 3. Where spending is set to grow

![Horizontal bar chart of real annual growth in expenses by function
from 2025-26 to 2029-30 in the 2026-27 Budget. Other purposes grows
fastest at 6.8 per cent a year; 10 of 14 functions fall in real
terms.](figures/statements-expenses-1.png)

Other purposes, which holds public debt interest, general assistance to
the states and the contingency reserve, grows 6.8 per cent a year in
real terms. Read the later years as current policy, not as a forecast of
what will be spent: a program funded for two years drops out in the
third, whether or not it is likely to be renewed.

[`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
puts the same figures on a share-of-GDP basis:

``` r

health <- ab_expenses(c("health", "defence"), editions = "latest")
ab_pct_gdp(health)[, c("series", "year", "value")]
#> # ausbudget: Expenses by function, 1 edition (per cent of GDP)
#> # Source:    https://budget.gov.au/content/bp1/download/bp1_2026-27.pdf
#> # Licence:   Creative Commons Attribution 4.0 International
#> # Updated:   2026-05-12
#> # Rows: 10  Columns: 3
#>     series    year    value
#> 1  defence 2025-26 1.782484
#> 2  defence 2026-27 1.682146
#> 3  defence 2027-28 1.692199
#> 4  defence 2028-29 1.762465
#> 5  defence 2029-30 1.762222
#> 6   health 2025-26 4.283540
#> 7   health 2026-27 4.424475
#> 8   health 2027-28 4.413736
#> 9   health 2028-29 4.336402
#> 10  health 2029-30 4.242181
```

## 4. The audited balance sheet

![Stacked area chart of general government liabilities from 2007-08 to
2025-26 (government securities, the superannuation liability and other
liabilities) with total assets as a line. Net worth falls from 68
billion AUD to -639 billion AUD.](figures/statements-balance-1.png)

Government securities in the balance sheet rose from AUD 58 billion to
AUD 906 billion. The superannuation liability for Commonwealth employees
moves with bond yields, which set the rate it is discounted at: it
peaked at AUD 430 billion in 2019-20 and has fallen AUD 120 billion
since.

The Consolidated Financial Statements are the audited accounts. They
come out after the Final Budget Outcome and also cover the whole of
government, including the public corporations:

``` r

nob <- ab_financial_statements("income", sector = "australian_government",
                               series = "net_operating_balance")
tail(nob[, c("year", "value")], 4)
#> # ausbudget: Consolidated Financial Statements, operating statement, Australian Government
#> # Source:    https://data.gov.au/data/dataset/93881fc9-1b6b-42f6-a21a-3448673510c0/resource/faf794f6-b3c7-4c99-a826-f6a5ade44ee3/download/historical-dataset-2026-version-for-publication.xlsx
#> # Licence:   Creative Commons Attribution 3.0 Australia
#> # Updated:   2026-12-11
#> # Rows: 4  Columns: 2
#>       year  value
#> 16 2022-23  24949
#> 17 2023-24  10076
#> 18 2024-25 -40924
#> 19 2025-26 -38492
```

## 5. How wide the forecasts are

![Fan chart of the underlying cash balance in per cent of GDP: outcomes
from 2006-07, then the 2026-27 MYEFO forecasts with 70 and 90 per cent
ranges from past MYEFO errors. For 2029-30 the 90 per cent range runs
from -7.1 to 5.3 per cent of GDP.](figures/statements-bands-1.png)

[`ab_forecast_bands()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_bands.md)
takes the root mean squared error of past forecasts of the same kind at
each horizon and assumes the errors are normal. Treasury publishes its
own ranges for the balance, receipts, payments and GDP in each Budget,
from the errors of Budgets back to the late 1990s; use those where you
can. This record is short and includes the pandemic: leaving out the
misses on 2019-20 and 2020-21, the root mean squared error 3 years out
shrinks from 3.8 to 2.4 points of GDP. Either way, a forecast deficit of
0.9 per cent of GDP is consistent with a wide range of outcomes.

``` r

bands[bands$level == 0.9, c("year", "horizon", "forecast", "errors", "rmse", "lower", "upper")]
#> # ausbudget: Forecast bands: underlying_cash_balance (pct_gdp), MYEFO 2026-27, from past myefo errors
#> # Source:    https://data.gov.au/data/dataset/863c394c-a26c-4340-896b-a26b18af476d/resource/d17e078c-8e89-4331-90ef-8f5d81b50559/download/budget-paper-no.1-tables.zip and 22 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 4  Columns: 7
#>      year horizon forecast errors     rmse     lower    upper
#> 2 2026-27       0     -0.8      8 2.342008 -4.652260 3.052260
#> 4 2027-28       1     -1.1      7 3.995176 -7.671479 5.471479
#> 6 2028-29       2     -1.4      6 4.341659 -8.541393 5.741393
#> 8 2029-30       3     -0.9      5 3.777565 -7.113542 5.313542
```
