# Changelog

## ausbudget 0.1.0

- Initial CRAN release.
- The data ship with the package. Every exported function reads the
  bundled tables and makes no network calls, so results work offline and
  behind a firewall and give the same answer on every machine.
  `data-raw/refresh.R` in the GitHub repository rebuilds the bundle from
  data.gov.au and budget.gov.au, finds new releases on its own, and
  refuses to drop anything already bundled.
- [`ab_historical()`](https://charlescoverdale.github.io/ausbudget/reference/ab_historical.md)
  covers the eleven historical fiscal tables of every Budget (Budget
  Paper No. 1 Statement 10 or 11), Mid-Year Economic and Fiscal Outlook
  (Appendix E) and Final Budget Outcome (Appendix B) since 2017-18: 29
  editions, years from 1970-71. Tables come from the data.gov.au CSVs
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
