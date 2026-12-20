# The bundled data: offline, so these run everywhere, CRAN included.

test_that("historical tables are bundled for every budget that published them", {
  reg <- ab_budgets()
  expect_true(all(c("2018-19", "2021-22", "2026-27") %in% reg$budget[reg$historical]))
  cash <- ab_historical("cash", budget = "2026-27")
  expect_s3_class(cash, "ab_tbl")
  expect_equal(min(cash$year), "1970-71")
  expect_equal(cash$value[cash$series == "receipts" & cash$unit == "aud_m" &
                            cash$year == "1970-71"], 8290)
  expect_true(any(cash$estimate))
  expect_false(any(cash$estimate[cash$year <= "2024-25"]))
  expect_error(ab_historical("accrual", budget = "2019-20"), class = "ab_not_published")
  expect_error(ab_historical("cash", budget = "2024-25"), class = "ab_not_published")
})

test_that("every table is present in the latest budget with the expected shape", {
  for (k in ab_tables()$table) {
    d <- ab_historical(k)
    expect_gt(nrow(d), 20L)
    expect_false(anyDuplicated(d[, c("sector", "series", "unit", "year")]) > 0)
  }
})

test_that("vintages and forecast errors agree", {
  v <- ab_vintages("net_debt", unit = "pct_gdp", table = "net_debt")
  expect_gte(length(unique(v$budget)), 7L)
  e <- ab_forecast_errors(vintages = v)
  expect_equal(e$error, e$outcome - e$forecast)
  expect_true(all(e$horizon >= -1L & e$horizon <= 3L))
  expect_message(ab_vintages("net_worth", table = "net_worth"), "Skipped")
})

test_that("monthly statements are bundled with clean statuses", {
  m <- ab_monthly("aggregates", years = "2025-26")
  expect_true("underlying_cash_balance" %in% m$series)
  expect_setequal(unique(m$status), "actual")
  p <- ab_monthly("aggregates", profile = TRUE, years = "2025-26")
  expect_true(any(grepl("profile", p$status)))
  bs <- ab_monthly("balance_sheet", years = "2025-26")
  expect_false(any(bs$ytd))
  expect_error(ab_monthly("functions", profile = TRUE), "no monthly profiles")
  expect_warning(ab_monthly(years = "1990-91"), "No aggregates statement")
})

test_that("PBS line items are bundled for budgets and Additional Estimates", {
  p <- ab_pbs("2025-26")
  expect_gt(nrow(p), 1000L)
  expect_setequal(unique(p$stage), "budget")
  a <- ab_pbs("2025-26", stage = "additional")
  expect_setequal(unique(a$stage), "additional")
  expect_error(ab_pbs("2022-23", stage = "additional"), class = "ab_not_published")
})

test_that("data info lists every bundled file with its update date", {
  info <- ab_data_info()
  expect_setequal(unique(info$source), c("historical", "monthly", "pbs"))
  expect_false(anyNA(info$updated))
  expect_false(any(info$latest %in% c("-Inf", NA)))
})
