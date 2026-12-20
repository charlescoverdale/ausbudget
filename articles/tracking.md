# Tracking the budget during the year

The Department of Finance publishes the general government accounts
every month, about eight weeks after the month ends, together with the
monthly path the budget expected (the profile). Put side by side they
show whether the year is running ahead of or behind the budget long
before the Final Budget Outcome. This is the tracker that market
economists and Treasury’s own fiscal teams build every month.

``` r

library(ausbudget)

agg <- ab_monthly("aggregates")
years <- sort(unique(agg$year))
current <- years[length(years)]
# Early in a year there are too few months to say much: use last year.
if (sum(agg$year == current & agg$series == "receipts" & !is.na(agg$value)) < 3) {
  current <- years[length(years) - 1]
}
actual <- ab_monthly("aggregates", years = current)
profile <- ab_monthly("aggregates", profile = TRUE, years = current)
```

## 1. This year against the profile

![Line chart of the year-to-date underlying cash balance in 2026-27
against the budget profile. After October the balance was AUD 8.3
billion better than profiled.](figures/tracking-ucb-1.png)

The profile matters because the budget does not run evenly through the
year: a deficit of AUD 26.4 billion after October says little on its
own. Against the profile, the year is AUD 8.3 billion better than the
budget expected, with receipts AUD 6.0 billion ahead and payments AUD
2.3 billion under.

## 2. Which taxes are surprising

![Bar chart of the gap between taxation revenue and the profile, year to
date to October, by head of revenue. The largest gap is Superannuation
fund taxes at AUD 2.7 billion.](figures/tracking-tax-1.png)

The taxation notes report revenue on an accrual basis, so they do not
add exactly to the cash receipts in the first chart, but they show which
heads of revenue are behind the surprise.

## 3. How much of the year is usually in by now

![Line chart of receipts collected year to date as a share of the full
year, by month, for the previous 10 years and for 2026-27 against its
budget estimate. By October about 30 per cent of the year's receipts are
usually in; 2026-27 stands at 31 per
cent.](figures/tracking-share-1.png)

A rule of thumb for reading each new statement: after October, about 30
per cent of a year’s receipts have usually been collected. 2026-27
stands at 31 per cent of its budget estimate, so it is running ahead of
the usual pace.
