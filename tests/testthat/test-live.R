# These tests download from data.gov.au. They never run on CRAN.

test_that("latest historical cash table downloads and parses", {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  d <- ab_historical("cash")
  expect_s3_class(d, "ab_tbl")
  expect_equal(min(d$year), "1970-71")
  expect_true(any(d$estimate))
  expect_equal(d$value[d$series == "receipts" & d$unit == "aud_m" & d$year == "1970-71"], 8290)
})

test_that("vintages stack every budget with the table", {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  v <- ab_vintages("net_debt", unit = "pct_gdp", table = "net_debt")
  expect_gte(length(unique(v$budget)), 7L)
  e <- ab_forecast_errors(vintages = v)
  expect_true(all(c("forecast", "outcome", "error") %in% names(e)))
  expect_equal(e$error, e$outcome - e$forecast)
})

test_that("monthly statements and PBS line items download", {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  m <- ab_monthly("aggregates", years = "2025-26")
  expect_true("underlying_cash_balance" %in% m$series)
  p <- ab_pbs("2025-26")
  expect_gt(nrow(p), 1000L)
  expect_true(all(c("portfolio", "entity", "program") %in% names(p)))
})
