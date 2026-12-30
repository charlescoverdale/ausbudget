# Budget statements tables, the audited statements and the helpers

test_that("the reconciliation parser reads the last stage of the table", {
  lines <- c(
    "                                             Estimates",
    "                                     2025-26 2026-27 2027-28       Total",
    "                                         $m      $m      $m          $m",
    "2025 PEFO underlying cash",
    "  balance                            -42,165  -35,366  -37,087    -114,618",
    "Per cent of GDP                         -1.5     -1.2     -1.2",
    "Changes from 2025 PEFO to",
    "  2025-26 MYEFO",
    "Effect of policy decisions(a)         -1,909     -147    1,337          *",
    "Effect of parameter and other variations 7,310  1,210     -439          *",
    "2025-26 MYEFO underlying cash",
    "  balance(b)                         -36,764  -34,303  -36,189    -107,256",
    "Changes from 2025-26 MYEFO",
    "  to 2026-27 Budget",
    "Effect of policy decisions(a)(c)",
    "  Receipts                            -3,570    2,226      961       -383",
    "  Payments                             1,728    8,747    3,288     13,763",
    "Total policy decisions impact on",
    "  underlying cash balance             -5,298   -6,520   -2,327    -14,145",
    "Effect of parameter and other variations(c)",
    "  Receipts                            13,551   18,842   16,352     48,745",
    "  Payments                              -228    9,561    8,836     18,169",
    "Total parameter and other variations",
    "  impact on underlying cash balance   13,778    9,281    7,516     30,575",
    "2026-27 Budget underlying cash",
    "  balance                            -28,284  -31,542  -31,000    -90,826",
    "*Data are not available.",
    "a) Excludes secondary impacts."
  )
  d <- ab_parse_recon(list(caption = "Table 3.3: Reconciliation", lines = lines), "2026-27")
  expect_equal(unique(d$from), "2025-26 MYEFO")
  expect_setequal(unique(d$series), c(
    "start_balance", "policy_receipts", "policy_payments", "policy_total",
    "parameter_receipts", "parameter_payments", "parameter_total", "end_balance"
  ))
  v <- function(s) d$value[d$series == s]
  expect_equal(v("start_balance"), c(-36764, -34303, -36189))
  expect_equal(v("end_balance"), c(-28284, -31542, -31000))
  expect_equal(v("policy_receipts") - v("policy_payments"), v("policy_total"), tolerance = 1e-3)
  expect_equal(v("start_balance") + v("policy_total") + v("parameter_total"),
               v("end_balance"), tolerance = 1e-4)
})

test_that("the reconciliation parser skips the wrapped line of a heading", {
  lines <- c(
    "                                     2017-18 2018-19",
    "                                         $m      $m",
    "2017-18 MYEFO underlying cash balance   -23,608 -20,493",
    "Changes from 2017-18 MYEFO to",
    " 2018-19 Budget",
    "Effect of parameter and other",
    " variations(g)",
    "  Receipts                              8,042   9,757",
    "  Payments                                655   3,027",
    "  less Net Future Fund earnings(h)        427      55",
    "Total parameter and other variations",
    "  impact on underlying cash balance     6,960   6,674",
    "2018-19 Budget underlying cash balance  -16,648 -13,819"
  )
  d <- ab_parse_recon(list(caption = "Table 5", lines = lines), "2018-19")
  expect_equal(d$value[d$series == "parameter_receipts"], c(8042, 9757))
  expect_equal(d$value[d$series == "parameter_net_future_fund_earnings"], c(427, 55))
})

test_that("the receipts parser follows a table onto the next page", {
  lines <- c(
    "                                   Actual    Estimates",
    "                                  2024-25   2025-26   2026-27",
    "                                       $m        $m        $m",
    "Individuals and other withholding",
    "taxes",
    "  Gross income tax withholding    295,827   315,300   331,100",
    "  Gross other individuals          81,707    89,300    94,100",
    "  less: Refunds                    39,223    40,400    42,800",
    "Total individuals and other",
    "  withholding tax                 338,311   364,200   382,400",
    "Company tax                       138,762   148,500   154,000",
    "Excise and customs duty",
    "  Petrol                            7,306     6,400     7,600",
    "  Other customs duty",
    "     Textiles, clothing and footwear  279       190       190",
    "  less: Refunds and drawbacks         711     1,940       730",
    "Total excise and customs duty       6,874     4,650     7,060",
    "Taxation receipts                 483,947   517,350   543,460",
    "(a) A footnote.",
    "                                                  5-17",
    "                                   Actual    Estimates",
    "                                  2024-25   2025-26   2026-27",
    "                                       $m        $m        $m",
    "Non-taxation receipts              59,107    60,243    60,997",
    "Total receipts                    543,054   577,593   604,457",
    "Memorandum:",
    "  Capital gains tax(c)             30,400    33,600    34,200",
    "(c) Another footnote."
  )
  d <- ab_parse_receipts(list(caption = "Table 5.7: receipts", lines = lines), "2026-27")
  expect_true(all(c(
    "gross_income_tax_withholding", "individuals_refunds", "individuals_total",
    "company_tax", "excise_petrol", "customs_textiles_clothing_and_footwear",
    "excise_refunds", "taxation", "non_taxation", "total_receipts",
    "memo_capital_gains_tax"
  ) %in% d$series))
  v <- function(s) d$value[d$series == s]
  expect_equal(v("total_receipts"), v("taxation") + v("non_taxation"))
  expect_equal(v("individuals_total"),
               v("gross_income_tax_withholding") + v("gross_other_individuals") -
                 v("individuals_refunds"), tolerance = 1e-5)
})

test_that("the expenses parser reads functions and the total", {
  lines <- c(
    "                                        Estimates",
    "                               2025-26   2026-27",
    "                                    $m        $m",
    "General public services         34,959    32,499",
    "Defence                         52,854    52,055",
    "Total expenses                  87,813    84,554",
    "a) The functions are based on an international standard."
  )
  d <- ab_parse_expenses(list(caption = "Table 6.3", lines = lines), "2026-27")
  expect_equal(unique(d$series), c("general_public_services", "defence", "total_expenses"))
  expect_equal(d$value[d$series == "defence"], c(52854, 52055))
})

test_that("bundled statements tables satisfy their identities", {
  r <- as.data.frame(ab_reconciliation())
  expect_true(all(c("budget", "myefo") %in% r$type))
  w <- reshape(r[, c("edition", "series", "year", "value")],
               idvar = c("edition", "year"), timevar = "series", direction = "wide")
  gap <- w$value.start_balance + w$value.policy_total + w$value.parameter_total -
    w$value.end_balance
  expect_lt(max(abs(gap)), 3)
  parts <- c("policy_receipts", "policy_payments", "parameter_receipts", "parameter_payments")
  expect_false(anyNA(w[paste0("value.", parts)]))
  nffe <- w$value.parameter_net_future_fund_earnings
  nffe[is.na(nffe)] <- 0
  expect_lt(max(abs(w$value.parameter_receipts - w$value.parameter_payments - nffe -
                      w$value.parameter_total)), 3)

  rc <- as.data.frame(ab_receipts(c("total_receipts", "taxation", "non_taxation")))
  w <- reshape(rc[, c("edition", "series", "year", "value")],
               idvar = c("edition", "year"), timevar = "series", direction = "wide")
  expect_lt(max(abs(w$value.total_receipts - w$value.taxation - w$value.non_taxation)), 3)

  ex <- as.data.frame(ab_expenses())
  expect_equal(unique(ex$released), sort(unique(ex$released)))
  tot <- ex[ex$series == "total_expenses", ]
  parts <- aggregate(value ~ edition + year, ex[ex$series != "total_expenses", ], sum)
  m <- merge(parts, tot, by = c("edition", "year"))
  expect_lt(max(abs(m$value.x - m$value.y)), 5)
})

test_that("statements tables agree with the historical tables", {
  h <- ab_historical("cash", edition = "2026-27")
  r <- ab_receipts("total_receipts", editions = "2026-27")
  hv <- h$value[h$series == "receipts" & h$unit == "aud_m"]
  names(hv) <- h$year[h$series == "receipts" & h$unit == "aud_m"]
  expect_lt(max(abs(r$value - hv[r$year])), 2)
  e <- ab_reconciliation(editions = "2026-27")
  e <- e[e$series == "end_balance", ]
  u <- h[h$series == "underlying_cash_balance" & h$unit == "aud_m", ]
  expect_lt(max(abs(e$value - u$value[match(e$year, u$year)])), 1)
})

test_that("statements functions validate their arguments", {
  expect_error(ab_receipts("nope"), "Unknown series")
  expect_error(ab_receipts(NA_character_), "character vector")
  expect_error(ab_expenses(editions = "myefo"), "No expenses")
  expect_equal(unique(ab_expenses("health", editions = 2026)$edition), "2026-27")
  expect_equal(unique(ab_reconciliation(editions = "myefo")$type), "myefo")
})

test_that("ab_pct_gdp and ab_real convert AUD figures", {
  ex <- ab_expenses("health", editions = "2026-27")
  g <- ab_pct_gdp(ex)
  expect_equal(unique(g$unit), "pct_gdp")
  expect_true(all(g$value > 3 & g$value < 6))
  h <- ab_historical("cash", edition = "myefo-2026-27")
  a <- h[h$series == "payments" & h$unit == "aud_m" & h$year == "2024-25", ]
  s <- h$value[h$series == "payments" & h$unit == "pct_gdp" & h$year == "2024-25"]
  expect_equal(ab_pct_gdp(a)$value, s, tolerance = 0.01)
  expect_error(ab_pct_gdp(h), "Keep the AUD rows")

  r <- ab_real(a, base_year = "2024-25")
  expect_equal(r$value, a$value)
  expect_equal(r$prices, "2024-25")
  idx <- ab_cpi_by_year("myefo-2026-27")
  infl <- unname(idx["2022-23"] / idx["2021-22"] - 1)
  expect_gt(infl, 0.06)
  expect_lt(infl, 0.08)
  expect_error(ab_real(a, base_year = "1900-01"), "base_year")
  expect_warning(ab_real(data.frame(year = "2040-41", value = 1)), "No price index")
})

test_that("ab_compare lines up two editions", {
  b <- ab_receipts("gst", editions = "2026-27")
  m <- ab_receipts("gst", editions = "myefo-2026-27")
  x <- ab_compare(b, m)
  expect_equal(names(x), c("series", "year", "unit", "before", "after", "change"))
  expect_equal(x$change, x$after - x$before)
  expect_true(anyNA(x$after))
  expect_match(attr(x, "ab_title"), "Budget 2026-27 to MYEFO 2026-27")
  expect_error(ab_compare(ab_receipts("gst"), m), "more than one row")
})

test_that("the Consolidated Financial Statements are bundled", {
  fs <- ab_financial_statements("income", series = "net_operating_balance")
  expect_equal(min(fs$year), "2007-08")
  expect_false(anyDuplicated(fs$year) > 0)
  bs <- ab_financial_statements("balance", sector = "australian_government")
  expect_true("net_worth" %in% bs$series)
  cf <- ab_financial_statements("cash")
  expect_true(all(c("net_cash_received_other_financing", "net_cash_used_other_financing") %in%
                    cf$series))
  expect_error(ab_financial_statements(series = "nope"), "Unknown series")
})

test_that("the CFS parser names repeated lines by heading", {
  m <- matrix("", 12, 4)
  m[3, 2] <- "General"
  m[4, 2] <- "Government"
  m[5, 2:3] <- c("2024", "2025")
  m[6, 2:3] <- "$m"
  m[7, 1] <- "Net cash received"
  m[8, ] <- c("Borrowings", "10", "20", "")
  m[9, ] <- c("Other financing", "1", "2", "")
  m[10, 1] <- "Net cash used"
  m[11, ] <- c("Other financing", "3", "4", "")
  m[12, 1] <- "(a) A note."
  d <- ab_parse_cfs_sheet(m, "cash")
  expect_equal(unique(d$year), c("2023-24", "2024-25"))
  expect_setequal(unique(d$series), c(
    "borrowings", "net_cash_received_other_financing", "net_cash_used_other_financing"
  ))
})

test_that("Portfolio Budget Statements line items reach back to 2014-15", {
  p <- ab_pbs(2014)
  expect_equal(unique(p$budget), "2014-15")
  expect_gt(nrow(p), 1000)
  expect_error(ab_pbs("2013-14"), "2014-15", class = "ab_not_published")
})

test_that("conversions take the unit from the data, never from a guess", {
  p <- subset(ab_pbs("2026-27"), !component & year == "2026-27")
  by_unit <- aggregate(value ~ portfolio + unit + year, data = p, FUN = sum)
  bare <- aggregate(value ~ portfolio + year, data = p, FUN = sum)
  g <- ab_pct_gdp(by_unit)
  expect_equal(unique(g$unit), "pct_gdp")
  # Defence spends a few per cent of GDP, not a few thousand
  expect_gt(g$value[g$portfolio == "Defence"], 1.5)
  expect_lt(g$value[g$portfolio == "Defence"], 4)
  expect_error(ab_pct_gdp(bare), "does not say what unit")
  expect_equal(ab_pct_gdp(bare, unit = "aud_thousand")$value, g$value)
  expect_error(ab_pct_gdp(bare, unit = "million"), "must be")
  mixed <- rbind(by_unit[1L, ], transform(by_unit[1L, ], unit = "aud_m", value = value / 1000))
  expect_equal(diff(ab_pct_gdp(mixed)$value), 0)

  expect_warning(ab_pct_gdp(ab_monthly("aggregates", years = "2025-26")), "whole financial year")
  r <- ab_real(ab_receipts("gst", editions = "2026-27"), base_year = "2025-26")
  expect_error(ab_real(r, base_year = "2024-25"), "already in the prices")
  expect_error(ab_pct_gdp(r), "already in the prices")
  expect_equal(nrow(ab_pct_gdp(by_unit[0L, ])), 0L)
  expect_equal(nrow(ab_real(by_unit[0L, ], base_year = "2025-26")), 0L)
})

test_that("ab_compare asks for one row a key, and for some match", {
  expect_error(ab_compare(ab_pbs("2025-26"), ab_pbs("2026-27")), "Add the rows up first")
  total <- function(b) {
    aggregate(value ~ entity + unit + year, subset(ab_pbs(b), !component & year == "2026-27"), sum)
  }
  x <- ab_compare(total("2025-26"), total("2026-27"))
  expect_equal(x$change, x$after - x$before)
  expect_output(print(x), "Changes from before to after")
  expect_error(
    ab_compare(ab_receipts("gst", editions = "2017-18"), ab_receipts("gst", editions = "2026-27")),
    "No row"
  )
})

test_that("ab_compare refuses real terms against current prices", {
  b <- ab_receipts("gst", editions = "2025-26")
  a <- ab_receipts("gst", editions = "2026-27")
  real <- function(x, y = "2020-21") ab_real(x, base_year = y)
  expect_error(ab_compare(real(b), a), "2020-21 prices and `after` in each year's own prices")
  expect_error(ab_compare(b, real(a)), "same `base_year`")
  expect_error(ab_compare(real(b), real(a, "2021-22")), "2021-22 prices")
  x <- ab_compare(real(b), real(a))
  expect_equal(unique(x$prices), "2020-21")
  x <- ab_compare(b, a)
  expect_equal(x$change[x$year == "2025-26"], 96341 - 94234)
})

test_that("ab_compare refuses a unit on one side only", {
  p <- subset(ab_pbs("2026-27"), !component & year == "2026-27")
  bare <- aggregate(value ~ entity + year, data = p, FUN = sum)
  full <- aggregate(value ~ entity + unit + year, data = p, FUN = sum)
  expect_error(ab_compare(bare, full), "unit")
  expect_equal(unique(ab_compare(bare, bare)$change), 0)
})

test_that("ab_forecast_errors refuses vintages that were converted", {
  v <- ab_vintages("receipts", unit = "aud_m")
  expect_error(ab_forecast_errors(vintages = ab_real(v)), "unit and prices")
  expect_error(ab_forecast_errors(vintages = ab_pct_gdp(v)), "unit and prices")
  expect_equal(nrow(ab_forecast_errors(vintages = v)), nrow(ab_forecast_errors("receipts", "aud_m")))
  p <- ab_vintages("payments", unit = "aud_real_per_capita")
  expect_gt(nrow(ab_forecast_errors(vintages = p)), 0L)
})

test_that("years held as a factor give the same figures as years held as text", {
  d <- data.frame(year = c("2024-25", "2025-26"), value = c(100, 100), unit = "aud_m")
  f <- transform(d, year = factor(year))
  expect_equal(ab_real(f, base_year = "2025-26")$value, ab_real(d, base_year = "2025-26")$value)
  expect_equal(ab_real(f, base_year = "2025-26")$value[2], 100)
  expect_equal(ab_real(f, base_year = f$year[2]), ab_real(f, base_year = "2025-26"))
  expect_equal(ab_pct_gdp(f)$value, ab_pct_gdp(d)$value)
})
