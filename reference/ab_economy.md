# Treasury's economic forecasts, budget by budget

Returns the economic forecasts behind every Budget and Mid-Year Economic
and Fiscal Outlook held: the detailed domestic economy forecasts (Budget
Paper No. 1 Statement 2, MYEFO Part 2) and the major economic parameters
over the forward estimates (Statement 1, MYEFO Part 1). Each row is one
figure as published, so successive editions give the forecast vintages
of real GDP, inflation, wages, unemployment and the rest.

## Usage

``` r
ab_economy(series = NULL, table = c("domestic", "parameters"), editions = NULL)
```

## Arguments

- series:

  Series to keep, e.g. `"real_gdp"`, `"cpi"`, `"unemployment_rate"`.
  Default `NULL` keeps all. The series names are standardised across
  editions; `label` keeps the published wording.

- table:

  `"domestic"` (default) for the detailed domestic economy forecasts, or
  `"parameters"` for the major economic parameters, which run two years
  further.

- editions:

  Editions to keep: identifiers from
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md),
  a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
  `"latest"` for the most recent of that kind. Default `NULL` keeps
  every Budget and MYEFO.

## Value

An `ab_tbl` data frame with columns `edition`, `type` (`"budget"` or
`"myefo"`), `released`, `table`, `series`, `label`, `unit`, `measure`,
`year`, `horizon` (years after the edition's own financial year),
`status` (`"outcome"`, `"forecast"` or `"projection"`) and `value`.

## Details

Units: `"pct_change"` is a growth rate; `"pct"` is a rate (unemployment,
participation); `"pct_gdp"` a share of GDP; `"ppt_contribution"` a
percentage-point contribution to GDP growth (inventories, net exports);
`"persons"` a count (net overseas migration). Treasury publishes most
forecasts rounded to the nearest quarter point: "2 1/4" is returned as
2.25.

`measure` says what a figure compares, which matters when setting it
against published statistics. `"year_average"` is the financial year as
a whole on the year before (GDP and its components). `"through_year"` is
the June quarter on the June quarter before: the consumer price index,
the wage price index and employment. `"june_quarter"` is the rate in the
June quarter (unemployment, participation), and `"full_year"` a total or
share for the year. In the parameters table to the 2019-20 MYEFO,
employment and wages switch from through the year to year average for
the later years.

A MYEFO table shows the Budget (or Pre-Election Economic and Fiscal
Outlook) forecast next to the MYEFO one; only the MYEFO column is kept,
since the Budget's own forecasts come from the Budget. There was no
MYEFO in 2022-23, which had two Budgets. The Pre-Election Economic and
Fiscal Outlooks (2019, 2022 and 2025) and the July 2020 Economic and
Fiscal Update are not held.

Net overseas migration is known late. The MYEFOs of 2025-26 and 2026-27
print the year before under "Outcomes" and say in a note that it
"remains a forecast": `status` is `"forecast"` for those two. In the
MYEFOs of 2021-22 and 2023-24 and the October 2022 Budget it is three
quarters of preliminary figures and one of forecasts, and stays an
`"outcome"`.

## Examples

``` r
gdp <- ab_economy("real_gdp")
subset(gdp, horizon == 1 & status != "outcome")
#> # ausbudget: Economic forecasts (domestic economy, detailed), 20 editions
#> # Source:    https://archive.budget.gov.au/2017-18/bp1/bp1.pdf and 19 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 20  Columns: 12
#>          edition   type   released    table   series
#> 4        2017-18 budget 2017-05-09 domestic real_gdp
#> 7  myefo-2017-18  myefo 2017-12-18 domestic real_gdp
#> 11       2018-19 budget 2018-05-08 domestic real_gdp
#> 14 myefo-2018-19  myefo 2018-12-17 domestic real_gdp
#> 18       2019-20 budget 2019-04-02 domestic real_gdp
#> 21 myefo-2019-20  myefo 2019-12-16 domestic real_gdp
#> 24       2020-21 budget 2020-10-06 domestic real_gdp
#> 27 myefo-2020-21  myefo 2020-12-17 domestic real_gdp
#> 31       2021-22 budget 2021-05-11 domestic real_gdp
#> 34 myefo-2021-22  myefo 2021-12-16 domestic real_gdp
#>                          label       unit      measure    year horizon   status
#> 4  Real gross domestic product pct_change year_average 2018-19       1 forecast
#> 7  Real gross domestic product pct_change year_average 2018-19       1 forecast
#> 11 Real gross domestic product pct_change year_average 2019-20       1 forecast
#> 14 Real gross domestic product pct_change year_average 2019-20       1 forecast
#> 18 Real gross domestic product pct_change year_average 2020-21       1 forecast
#> 21 Real gross domestic product pct_change year_average 2020-21       1 forecast
#> 24 Real gross domestic product pct_change year_average 2021-22       1 forecast
#> 27 Real gross domestic product pct_change year_average 2021-22       1 forecast
#> 31 Real gross domestic product pct_change year_average 2022-23       1 forecast
#> 34 Real gross domestic product pct_change year_average 2022-23       1 forecast
#>    value
#> 4   3.00
#> 7   3.00
#> 11  3.00
#> 14  3.00
#> 18  2.75
#> 21  2.75
#> 24  4.75
#> 27  3.50
#> 31  2.50
#> 34  3.50
#> # ... with 10 more rows

# Unemployment forecasts over the forward estimates, latest edition
u <- ab_economy("unemployment_rate", table = "parameters")
subset(u, edition == max(edition[type == "budget"]))
#> # ausbudget: Economic forecasts (major economic parameters), 20 editions
#> # Source:    https://archive.budget.gov.au/2017-18/bp1/bp1.pdf and 19 more (see ab_data_info())
#> # Licence:   Creative Commons Attribution 3.0 Australia; Creative Commons Attribution 4.0 International
#> # Updated:   2026-12-11
#> # Rows: 6  Columns: 12
#>     edition   type   released      table            series             label
#> 99  2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#> 100 2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#> 101 2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#> 102 2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#> 103 2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#> 104 2026-27 budget 2026-05-12 parameters unemployment_rate Unemployment rate
#>     unit      measure    year horizon   status value
#> 99   pct june_quarter 2024-25      -2  outcome  4.20
#> 100  pct june_quarter 2025-26      -1 forecast  4.25
#> 101  pct june_quarter 2026-27       0 forecast  4.50
#> 102  pct june_quarter 2027-28       1 forecast  4.50
#> 103  pct june_quarter 2028-29       2 forecast  4.50
#> 104  pct june_quarter 2029-30       3 forecast  4.25
```
