# List the Budgets, MYEFOs and Final Budget Outcomes held

Every release whose historical tables or economic forecasts ausbudget
holds. A Budget sets the forecasts; the Mid-Year Economic and Fiscal
Outlook (MYEFO, each December) revises them; the Final Budget Outcome
(FBO, each September) reports the outcome for the year just ended.

## Usage

``` r
ab_editions(type = NULL)
```

## Arguments

- type:

  Optional filter: any of `"budget"`, `"myefo"`, `"fbo"`.

## Value

A data frame, in release order, with columns `edition` (the identifier
passed to
[`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
and friends), `type`, `year` (the financial year the release belongs
to), `label`, `released` (publication date), `first_estimate` (first
year the edition reports as an estimate; for a Final Budget Outcome, the
year after its own) and `tables` (number of historical tables held).

## See also

Other budgets:
[`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md),
[`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md),
[`ab_tables()`](https://charlescoverdale.github.io/ausbudget/reference/ab_tables.md)

## Examples

``` r
ab_editions()
#>          edition   type    year                        label   released
#> 1        2017-18 budget 2017-18               Budget 2017-18 2017-05-09
#> 2  myefo-2017-18  myefo 2017-18                MYEFO 2017-18 2017-12-18
#> 3        2018-19 budget 2018-19               Budget 2018-19 2018-05-08
#> 4    fbo-2017-18    fbo 2017-18 Final Budget Outcome 2017-18 2018-09-25
#> 5  myefo-2018-19  myefo 2018-19                MYEFO 2018-19 2018-12-17
#> 6        2019-20 budget 2019-20               Budget 2019-20 2019-04-02
#> 7    fbo-2018-19    fbo 2018-19 Final Budget Outcome 2018-19 2019-09-19
#> 8  myefo-2019-20  myefo 2019-20                MYEFO 2019-20 2019-12-16
#> 9    fbo-2019-20    fbo 2019-20 Final Budget Outcome 2019-20 2020-09-25
#> 10       2020-21 budget 2020-21               Budget 2020-21 2020-10-06
#> 11 myefo-2020-21  myefo 2020-21                MYEFO 2020-21 2020-12-17
#> 12       2021-22 budget 2021-22               Budget 2021-22 2021-05-11
#> 13   fbo-2020-21    fbo 2020-21 Final Budget Outcome 2020-21 2021-09-30
#> 14 myefo-2021-22  myefo 2021-22                MYEFO 2021-22 2021-12-16
#> 15       2022-23 budget 2022-23       Budget 2022-23 (March) 2022-03-29
#> 16   fbo-2021-22    fbo 2021-22 Final Budget Outcome 2021-22 2022-09-28
#> 17   2022-23-oct budget 2022-23     Budget 2022-23 (October) 2022-10-25
#> 18       2023-24 budget 2023-24               Budget 2023-24 2023-05-09
#> 19   fbo-2022-23    fbo 2022-23 Final Budget Outcome 2022-23 2023-09-22
#> 20 myefo-2023-24  myefo 2023-24                MYEFO 2023-24 2023-12-13
#> 21       2024-25 budget 2024-25               Budget 2024-25 2024-05-14
#> 22   fbo-2023-24    fbo 2023-24 Final Budget Outcome 2023-24 2024-09-30
#> 23 myefo-2024-25  myefo 2024-25                MYEFO 2024-25 2024-12-18
#> 24       2025-26 budget 2025-26               Budget 2025-26 2025-03-25
#> 25   fbo-2024-25    fbo 2024-25 Final Budget Outcome 2024-25 2025-09-29
#> 26 myefo-2025-26  myefo 2025-26                MYEFO 2025-26 2025-12-17
#> 27       2026-27 budget 2026-27               Budget 2026-27 2026-05-12
#> 28   fbo-2025-26    fbo 2025-26 Final Budget Outcome 2025-26 2026-09-28
#> 29 myefo-2026-27  myefo 2026-27                MYEFO 2026-27 2026-12-11
#>    first_estimate tables  prices
#> 1         2016-17      8 2011-12
#> 2         2017-18      8 2011-12
#> 3         2017-18      8 2011-12
#> 4         2018-19      8 2011-12
#> 5         2018-19     11 2011-12
#> 6         2018-19      8 2011-12
#> 7         2019-20      8 2011-12
#> 8         2019-20      8 2011-12
#> 9         2020-21     11 2011-12
#> 10        2020-21      8 2011-12
#> 11        2020-21      8 2011-12
#> 12        2020-21     11 2011-12
#> 13        2021-22     11 2011-12
#> 14        2021-22      8 2011-12
#> 15        2021-22     11 2011-12
#> 16        2022-23     11 2011-12
#> 17        2022-23     11 2011-12
#> 18        2022-23     11 2011-12
#> 19        2023-24     11 2011-12
#> 20        2023-24     11 2011-12
#> 21        2023-24     11 2011-12
#> 22        2024-25     11 2011-12
#> 23        2024-25     11 2011-12
#> 24        2024-25     11 2011-12
#> 25        2025-26     11 2024-25
#> 26        2025-26     11 2024-25
#> 27        2025-26     11 2024-25
#> 28        2026-27     11 2025-26
#> 29        2026-27     11 2025-26
ab_editions("fbo")
#>       edition type    year                        label   released
#> 1 fbo-2017-18  fbo 2017-18 Final Budget Outcome 2017-18 2018-09-25
#> 2 fbo-2018-19  fbo 2018-19 Final Budget Outcome 2018-19 2019-09-19
#> 3 fbo-2019-20  fbo 2019-20 Final Budget Outcome 2019-20 2020-09-25
#> 4 fbo-2020-21  fbo 2020-21 Final Budget Outcome 2020-21 2021-09-30
#> 5 fbo-2021-22  fbo 2021-22 Final Budget Outcome 2021-22 2022-09-28
#> 6 fbo-2022-23  fbo 2022-23 Final Budget Outcome 2022-23 2023-09-22
#> 7 fbo-2023-24  fbo 2023-24 Final Budget Outcome 2023-24 2024-09-30
#> 8 fbo-2024-25  fbo 2024-25 Final Budget Outcome 2024-25 2025-09-29
#> 9 fbo-2025-26  fbo 2025-26 Final Budget Outcome 2025-26 2026-09-28
#>   first_estimate tables  prices
#> 1        2018-19      8 2011-12
#> 2        2019-20      8 2011-12
#> 3        2020-21     11 2011-12
#> 4        2021-22     11 2011-12
#> 5        2022-23     11 2011-12
#> 6        2023-24     11 2011-12
#> 7        2024-25     11 2011-12
#> 8        2025-26     11 2024-25
#> 9        2026-27     11 2025-26
```
