# Following the money: programs in the Portfolio Budget Statements

Every Commonwealth entity’s Portfolio Budget Statements set out its
spending by outcome and program, for the budget year and three forward
years. The Department of Finance compiles the line items into one table
each budget, and
[`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
returns them in long form, so a line agency can compare its programs
with everyone else’s, and an analyst can follow one program across
budgets.

Two cautions before adding anything up. Administered payments to another
Commonwealth entity reappear as that entity’s revenue, and Treasury’s
credit to the Medicare Guarantee Fund reappears as Health’s spending on
medical and pharmaceutical benefits. The analysis below works with
administered expenses at program level and leaves the Medicare Guarantee
Fund credit out.

``` r

library(ausbudget)

pbs <- ab_pbs("latest")
budget <- pbs$budget[1]
admin <- subset(pbs, expense_type == "Administered expenses" &
                  !(entity == "Department of the Treasury" &
                      grepl("Medicare Guarantee Fund", appropriation_type)))
```

## 1. One program across budgets

![Line chart of each budget's estimates of NDIS program expenses, AUD
billion. The 2025-26 Budget expected AUD 45.0 billion for 2027-28; the
2026-27 Budget expects AUD 41.1 billion.](figures/programs-ndis-1.png)

Each line is one budget’s view of the scheme. Before 2026-27, 6 of 8
budgets raised the estimates they inherited. The 2026-27 Budget puts
2027-28 at AUD 41.1 billion, AUD 3.9 billion below what the 2025-26
Budget expected, and has the scheme growing by −1 per cent across its
estimates against 24 per cent a year earlier. The program moved from
Social Services to Health, Disability and Ageing in the 2026-27 Budget,
so matching on the program name, not the entity, keeps the series whole.

## 2. Growth across the forward estimates

![Dumbbell chart of the twelve largest administered programs, AUD
billion in 2026-27 and 2029-30. Commonwealth Debt Management grows
fastest, by 47 per cent.](figures/programs-grow-1.png)

Forward estimates are nominal and assume no new policy, so they show
where existing settings take each program. Commonwealth Debt Management,
which is mostly interest on Commonwealth borrowing, grows by 47 per cent
to 2029-30; National Disability Insurance Scheme changes by −1 per cent.

## 3. A few programs carry most of the money

![Cumulative share of administered expenses by program, programs ranked
by size. 5 of 204 programs account for half of the total and 31 for 90
per cent.](figures/programs-conc-1.png)

Administered expenses are concentrated: payments to the states, pensions
and family payments, the NDIS, Medicare, aged care and debt interest.
The long tail of 173 programs makes up the last 10 per cent, which is
where most of the entities, and most of the line items in these tables,
sit.
