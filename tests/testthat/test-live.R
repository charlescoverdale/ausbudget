# These tests download from data.gov.au with the refresh code. They
# never run on CRAN; the nightly refresh exercises the same path.

test_that("the latest budget's cash table downloads and parses", {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  skip_if_not_installed("httr2")
  skip_if_not_installed("readxl")
  b <- ab_match_budget("2026-27", historical = TRUE)
  files <- ab_bp1_files(b)
  expect_equal(attr(files, "statement"), 11L)
  d <- ab_hist_long(ab_parse_hist_csv(files[["1"]]), ab_match_table("cash"), b)
  expect_equal(d$value[d$series == "receipts" & d$unit == "aud_m" & d$year == "1970-71"], 8290)
})

test_that("monthly statements and PBS line items download and parse", {
  skip_on_cran()
  skip_if_offline("data.gov.au")
  skip_if_not_installed("httr2")
  skip_if_not_installed("readxl")
  m <- ab_fetch_monthly("aggregates")
  expect_true("underlying_cash_balance" %in% m$series)
  expect_true(all(m$statement == "aggregates"))
  b <- ab_match_budget("2025-26")
  p <- ab_fetch_pbs(b$budget, b$slug, "budget")
  expect_gt(nrow(p), 1000L)
})
