# The Commonwealth budget in five charts

Five questions about the Australian Government’s finances, each answered
from the tables behind the Budget. Every figure here comes from one
ausbudget call on the data bundled with the package; the chart styling
is hidden, and the full source is in the package repository.

``` r

library(ausbudget)

cash  <- ab_historical("cash")       # latest edition, historical table 1
debt  <- ab_historical("net_debt")   # historical table 4
ucb   <- ab_vintages("underlying_cash_balance", unit = "pct_gdp", type = "budget")
fbo   <- ab_historical("cash", edition = "fbo")  # the latest outcomes
```

## 1. Deficits are the rule

``` r

bal <- subset(cash, series == "underlying_cash_balance" & unit == "pct_gdp")
actual <- subset(bal, !estimate)
```

![Bar chart of the underlying cash balance as a share of GDP from
1970-71 to 2029-30. The budget was in deficit in 34 of 56 years, with
the deepest deficit of -6.4 per cent of GDP in
2020-21.](figures/budget-hero-1.png)

The underlying cash balance is the measure the budget’s bottom line is
usually quoted on. Of the 56 years from 1970-71 to 2025-26, 20 were in
surplus and 34 in deficit; the other 2 round to zero. The deepest
deficit was 6.4 per cent of GDP in 2020-21, the first full financial
year of the pandemic.

## 2. The pandemic budgets were too gloomy

``` r

outcome <- subset(fbo, series == "underlying_cash_balance" &
                    unit == "pct_gdp" & year >= "2015-16")
paths <- subset(ucb, estimate)
err <- ab_forecast_errors(vintages = ucb, outcome = "first")
```

![Line chart of each budget's forecast for the underlying cash balance
against the outcome. The 2020-21 and 2021-22 Budgets forecast deficits
up to 5.5 percentage points of GDP larger than the
outcome.](figures/budget-vintages-1.png)

Each budget publishes estimates for the year under way and the four
years after it, and the Final Budget Outcome reports what happened.
Stacking them shows how the outlook moved. The 2021-22 Budget expected a
deficit of 4.6 per cent of GDP in 2022-23; the outcome was a surplus of
0.9 per cent, a miss of 5.5 points. The 2023-24 Budget put the stronger
receipts down to a strong labour market, a pick-up in wage growth and
high commodity prices.

## 3. Net debt: from net assets to a fifth of GDP

``` r

nd <- subset(debt, series == "net_debt" & unit == "pct_gdp")
```

![Line chart of general government net debt as a share of GDP from
1970-71 to 2029-30. It fell to -3.4 per cent in 2007-08, peaked at 28.2
per cent in 2020-21 and is estimated at 21.9 per cent in
2029-30.](figures/budget-debt-1.png)

Net debt is interest-bearing liabilities less cash, advances and
investments. It reached its low point, below zero, in 2007-08, then rose
through the global financial crisis and the pandemic to 28.2 per cent of
GDP in 2020-21, and stood at 18.7 per cent in 2025-26.

## 4. Tracking the budget during the year

``` r

actual_m <- ab_monthly("aggregates", years = "2025-26")
profile_m <- ab_monthly("aggregates", profile = TRUE, years = "2025-26")
ytd <- merge(
  subset(actual_m, series == "underlying_cash_balance",
         c(month, period_end, value)),
  subset(profile_m, series == "underlying_cash_balance" & status != "actual",
         c(month, status, value)),
  by = "month", suffixes = c("_actual", "_profile")
)
```

![Line chart of the year-to-date underlying cash balance in 2025-26,
actual against the budget's monthly profile. The actual deficit was
smaller than the profile in 9 of 9 months with a published profile; by
May it was AUD 10.9 billion against a profile of AUD 18.5
billion.](figures/budget-monthly-1.png)

The Department of Finance publishes the general government accounts each
month, alongside the path the budget expected. The two together show
whether the year is running ahead of or behind the forecast long before
the Final Budget Outcome.

## 5. Where the money goes

``` r

pbs <- ab_pbs("2026-27")
admin <- subset(pbs, year == "2026-27" & expense_type == "Administered expenses")
# Treasury credits the Medicare Guarantee Fund, which Health then spends:
# leave the credit out so the money is not counted twice.
mgf <- with(admin, entity == "Department of the Treasury" &
              grepl("Medicare Guarantee Fund", appropriation_type))
admin <- admin[!mgf, ]
by_program <- aggregate(value ~ entity + program, data = admin, FUN = sum)
top <- head(by_program[order(-by_program$value), ], 10)
```

![Bar chart of the ten largest administered programs in the 2026-27
Budget. The largest, Commonwealth-State Financial Relations, is AUD 172
billion. Together the ten account for 68 per cent of administered
expenses.](figures/budget-pbs-1.png)

The Portfolio Budget Statements break every entity’s spending into
outcomes and programs. Administered expenses are the money departments
pay out on the government’s behalf (grants, benefits, payments to the
states); departmental expenses are what it costs to run them. The
largest program is the general revenue assistance and payments for
specific purposes that the Treasury passes to the states and
territories.
