# Following the money: programs in the Portfolio Budget Statements

Every Commonwealth entity’s Portfolio Budget Statements set out its
spending by outcome and program, for the year under way, the budget year
and three forward years. The Department of Finance compiles the line
items into one table each budget, and
[`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
returns them in long form, so a line agency can compare its programs
with everyone else’s, and an analyst can follow one program across
budgets.

Three cautions before adding anything up. Administered payments to
another Commonwealth entity reappear as that entity’s own spending;
Treasury’s credit to the Medicare Guarantee Fund reappears as Health’s
spending on medical and pharmaceutical benefits; and in the 2018-19 to
2024-25 Budgets some programs are also broken into components that
restate the program’s own lines (`component` marks them). The analysis
below works with administered expenses at program level, which holds no
components, and leaves the Medicare Guarantee Fund credit out.

``` r

library(ausbudget)

pbs <- ab_pbs("latest")
budget <- pbs$budget[1]
admin <- subset(pbs, expense_type == "Administered expenses" &
                  !(entity == "Department of the Treasury" &
                      grepl("Medicare Guarantee Fund", appropriation_type)))
```

## 1. One program across budgets

![Line chart of each budget's estimates of Commonwealth payments to the
NDIS, AUD billion. The 2025-26 Budget expected AUD 45.0 billion for
2027-28; the 2026-27 Budget expects AUD 41.1
billion.](figures/programs-ndis-1.png)

Each line is what one budget expected the Commonwealth to pay into the
scheme. The states and territories pay in too: Budget Paper No. 1 for
2026-27, which counts their share, puts the whole program at AUD 56.1
billion that year (Table 6.9.2). Before 2026-27, 6 of 8 budgets raised
the estimates they inherited. The 2026-27 Budget puts 2027-28 at AUD
41.1 billion, AUD 3.9 billion below what the 2025-26 Budget expected.
From its own year to the last of its estimates it has the payments
change by −1 per cent, where the 2025-26 Budget had +24 per cent. The
2025-26 Budget lists the program under Social Services and the 2026-27
Budget under Health, Disability and Ageing, so matching on the program
name, not the entity, keeps the series whole.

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

Administered expenses are concentrated. The largest 5 programs, half the
total, are Commonwealth-State Financial Relations, Support for Seniors,
Aged Care Services, National Disability Insurance Scheme and Medical
Benefits. The long tail of 173 programs makes up the last 10 per cent,
and only 12 of the 54 entities that run administered programs have one
outside it.
