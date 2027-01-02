# Changelog

## ausbudget (development version)

### Wrong figures and labels

Every figure below was checked against the Department of Finance’s or
the Treasury’s own document.

- 21 values of the monthly profiles were wrong, because Finance’s
  workbook is. Nine totals for July 2025 were not that month’s (receipts
  were AUD -658 billion). Four taxes for July to September 2015 stood
  under each other’s names. Petroleum resource rent tax for September
  2013 held the minerals tax too. They now have the figures in Finance’s
  monthly statements. In July and August 2013 that line also held both
  taxes. The statements do not split them, so the line is now called
  `resource_rent_taxes`.
- `ab_monthly("operating")` had the fiscal balance for 2024-25 under a
  name of 441 characters, because a footnote was joined to it. It is
  `fiscal_balance` now, as in every other year.
- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  did not mark 71 lines as components, in the Industry department for
  2020-21 and in CSIRO for 2021-22. Leaving components out still counted
  them twice: AUD 1.0 billion for the department in 2020-21, and all of
  CSIRO’s AUD 1.4 billion in 2021-22.
- [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md)
  marked net overseas migration for the latest year in the last two
  MYEFOs as `"outcome"`: 2024-25 in MYEFO 2025-26 and 2025-26 in MYEFO
  2026-27. The notes under both tables say that it “remains a forecast”.
- [`rbind()`](https://rdrr.io/r/base/cbind.html) of two tables kept only
  the first one’s heading, so figures from two documents were labelled
  with one. The heading now names both, or the first and how many
  others.

### New functions

- [`ab_reconciliation()`](https://charlescoverdale.github.io/ausbudget/reference/ab_reconciliation.md)
  returns the reconciliation of underlying cash balance estimates from
  every Budget and MYEFO since 2017-18: the previous update’s balance,
  the effect of policy decisions and of parameter and other variations
  (each on receipts and payments), and the new balance. The pieces add
  up in every edition-year held.
- [`ab_receipts()`](https://charlescoverdale.github.io/ausbudget/reference/ab_receipts.md)
  returns receipts by head of revenue (income tax withheld, company tax,
  GST, fuel excise and the rest) from the same editions, with totals
  that agree with the historical cash table.
- [`ab_expenses()`](https://charlescoverdale.github.io/ausbudget/reference/ab_expenses.md)
  returns expenses by function of government from every Budget since
  2017-18.
- [`ab_financial_statements()`](https://charlescoverdale.github.io/ausbudget/reference/ab_financial_statements.md)
  returns the audited Consolidated Financial Statements from 2007-08:
  operating statement, balance sheet and cash flow statement, for the
  general government sector and the whole of government.
- [`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md)
  lines up two editions’ results and returns each change.
- [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
  converts AUD figures to one year’s prices with the CPI deflator
  Treasury uses for real growth;
  [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
  divides them by the nominal GDP each edition used.
- New article, “What moves the budget”, on the reconciliation, receipts
  by head, expenses by function and the audited balance sheet.

### Corrections to the data

These change results from 0.1.0.

- [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
  and
  [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md)
  gave wrong figures when `year` was a factor, as it is after
  [`xtabs()`](https://rdrr.io/r/stats/xtabs.html) or
  `read.csv(stringsAsFactors = TRUE)`: company tax came out at 367 per
  cent of GDP in place of 5. They now read the years as text,
  `base_year` too.

- The help for
  [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  says that four Budgets between 2017-18 and 2021-22 label the payments
  to the states “Departmental expenses”, where the others say
  “Administered”.

- `ab_monthly(profile = TRUE)`: the 2022-23 profiles gave every month as
  October or March, taken from the name of the budget (“October Budget
  Profile, year to date November”). They now carry the right month, and
  `status` tells the two budgets’ profiles apart.

- [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md):
  income tax by head for 2011-12 and the cash flow statement for May
  2017 were missing. Lines whose wording changed over the years now keep
  one `series` name throughout; `label` holds the published wording.

- [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md):
  the statements to 2006-07 leave the GST out of revenue and expenses,
  and later ones count it. The two were joined under one name, so
  `expenses` leapt 24 per cent in 2007-08. The earlier lines now end in
  `_excl_gst` (`revenue_excl_gst`, `expenses_excl_gst`, and the matching
  lines of the operating, taxation and functions statements), and
  `revenue` and `expenses` start in 2007-08. The figures are the same.
  The help page also gives the change of accounting basis in that year.

- [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md):
  the major economic parameters of the 2026-27 MYEFO were missing,
  because their caption has no colon.

- [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md):
  the per-person series compared forecasts in 2011-12 dollars with
  outcomes in 2025-26 dollars, which made the 2025-26 Budget’s estimate
  of payments look AUD 9,000 a head too low. Only figures in the same
  prices are compared now.

- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md):
  garbled spaces in the 2025-26 Budget’s outcome statements, and
  doubled, trailing and non-breaking spaces and line breaks in most
  releases, are cleaned up, so that a program or outcome matches when
  typed. The 2017-18 portfolio names no longer end in “Portfolio” when
  other years’ do not.

- The figures in every other table are unchanged.

### New columns and checks

- `rlang` is now installed with the package. On a computer without it,
  every error message was replaced by “there is no package called
  ‘rlang’”.

- `unit` in every table of AUD figures, so that line items (AUD
  thousand) cannot be mistaken for AUD million.

- `prices` in the per-person table,
  [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)
  and the vintages of a per-person series: the year whose dollars the
  figures are in.

- `measure` in
  [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md):
  whether a growth rate is through the year to the June quarter or the
  year on the year before.

- `component` in
  [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md):
  lines that restate other lines of the same program (AUD 270 billion in
  the 2024-25 Budget).

- [`ab_compare()`](https://charlescoverdale.github.io/ausbudget/reference/ab_compare.md)
  stops when one table is in real terms and the other is not, or when
  only one has a `unit` column. It used to compare them: the 2025-26
  Budget’s GST in 2020-21 prices against the 2026-27 Budget’s in current
  prices came out as a AUD 20.2 billion upgrade, where the real change
  is AUD 2.1 billion.

- [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
  stops when the `vintages` it is given have been through
  [`ab_real()`](https://charlescoverdale.github.io/ausbudget/reference/ab_real.md)
  or
  [`ab_pct_gdp()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pct_gdp.md),
  which it used to score against outcomes in AUD of the day.

- 2022 on its own is an error, naming the March and October 2022
  Budgets, where it used to mean March. Table numbers must be whole, and
  [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md)
  checks `profile` and `years`.

- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  now holds the Portfolio Budget Statements line items from the 2014-15
  Budget, three more years, and
  [`ab_budgets()`](https://charlescoverdale.github.io/ausbudget/reference/ab_budgets.md)
  lists those Budgets, as does the error for a budget that is not held.

- The README and help name one more update that is not held, the July
  2020 Economic and Fiscal Update, and say that the data file of the
  2021-22 Budget is unrounded.

- The help pages list the breaks in the historical series as the budget
  papers give them (0.1.0 put the change of basis in the cash data a
  year late), and which line items repeat others.

## ausbudget 0.1.0

- First release.
- The data ship with the package. Every exported function reads the
  bundled tables and makes no network calls, so results work offline and
  behind a firewall and give the same answer on every machine.
  `data-raw/refresh.R` in the GitHub repository rebuilds the bundle from
  data.gov.au and budget.gov.au, finds new releases on its own, and
  refuses to drop anything already bundled.
- [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
  covers the eleven historical fiscal tables of every Budget (Budget
  Paper No. 1 Statement 10 or 11), Mid-Year Economic and Fiscal Outlook
  (Appendix D or E) and Final Budget Outcome (Appendix B) since 2017-18:
  29 editions, years from 1970-71. Tables come from the data.gov.au CSVs
  where Treasury published them and from the Word or PDF documents
  otherwise; where both exist they agree to the published rounding, and
  a cell the CSV leaves blank takes the document’s figure. Every cash
  table satisfies the underlying cash balance identity.
- [`ab_editions()`](https://charlescoverdale.github.io/ausbudget/reference/ab_editions.md)
  lists every edition held, with its release date. `edition = "fbo"`,
  `"myefo"`, `"budget"` or `"latest"` picks the most recent of each
  kind.
- [`ab_vintages()`](https://charlescoverdale.github.io/ausbudget/reference/ab_vintages.md)
  stacks one series across Budgets and MYEFOs, finding the table that
  holds it;
  [`ab_forecast_errors()`](https://charlescoverdale.github.io/ausbudget/reference/ab_forecast_errors.md)
  scores each estimate against the latest outcome or the first published
  one (normally the Final Budget Outcome). Their `editions` argument,
  like
  [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md)’s,
  takes identifiers, years or `"budget"`, `"myefo"` and `"latest"`.
- [`ab_economy()`](https://charlescoverdale.github.io/ausbudget/reference/ab_economy.md)
  holds Treasury’s economic forecasts from every Budget and MYEFO since
  2017-18: the detailed domestic economy table and the major economic
  parameters, with outcomes, forecasts and projections flagged.
- [`ab_monthly()`](https://charlescoverdale.github.io/ausbudget/reference/ab_monthly.md)
  covers the Department of Finance Monthly Financial Statements from
  2000-01, and the monthly budget profiles.
- [`ab_pbs()`](https://charlescoverdale.github.io/ausbudget/reference/ab_pbs.md)
  covers the Portfolio Budget Statements program expense line items from
  2017-18, and the Additional Estimates line items. Figures marked “nfp”
  (not for publication) are flagged.
- [`ab_data_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_data_info.md)
  lists every bundled file with its edition, release date, latest period
  and licence.
- Five articles: getting started, a showcase, forecast performance,
  in-year tracking and program spending.
