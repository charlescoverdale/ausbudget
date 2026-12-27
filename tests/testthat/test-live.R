# These tests download from data.gov.au and budget.gov.au with the
# refresh code. They never run on CRAN; the nightly refresh exercises
# the same path. data.gov.au times out on most GitHub Actions runners
# (3 of 5 on 2026-12-20, while it answers a home connection in under a
# second), so the two tests that reach it run locally but not on CI.

skip_if_down <- function(expr) {
  tryCatch(expr, ab_unavailable = function(e) skip("the publisher's site is not answering"))
}

test_that("the latest budget's cash table downloads and parses", {
  skip_on_cran()
  skip_on_ci()
  skip_if_offline("data.gov.au")
  skip_if_not_installed("httr2")
  skip_if_not_installed("readxl")
  b <- ab_match_budget("2026-27", historical = TRUE)
  files <- skip_if_down(ab_bp1_files(b))
  expect_equal(attr(files, "statement"), 11L)
  d <- ab_hist_long(ab_parse_hist_csv(files[["1"]]), ab_match_table("cash"),
                    b$budget, b$first_estimate)
  expect_equal(d$value[d$series == "receipts" & d$unit == "aud_m" & d$year == "1970-71"], 8290)
})

test_that("monthly statements and PBS line items download and parse", {
  skip_on_cran()
  skip_on_ci()
  skip_if_offline("data.gov.au")
  skip_if_not_installed("httr2")
  skip_if_not_installed("readxl")
  m <- skip_if_down(ab_fetch_monthly("aggregates"))
  expect_true("underlying_cash_balance" %in% m$series)
  expect_true(all(m$statement == "aggregates"))
  b <- ab_match_budget("2025-26")
  p <- skip_if_down(ab_fetch_pbs(b$budget, b$slug, "budget"))
  expect_gt(nrow(p), 1000L)
})

test_that("the latest Final Budget Outcome downloads and parses", {
  skip_on_cran()
  skip_if_offline("budget.gov.au")
  skip_if_not_installed("httr2")
  skip_if_not_installed("xml2")
  r <- ab_doc_registry()
  f <- r[r$edition == "fbo-2024-25", ]
  h <- ab_doc_hist(ab_doc_tables(skip_if_down(ab_doc_fetch(f))), "fbo")
  expect_length(h, 11L)
  d <- ab_hist_long(h$cash, ab_match_table("cash"), f$edition, "2025-26")
  expect_equal(d$value[d$series == "underlying_cash_balance" & d$unit == "aud_m" &
                         d$year == "2024-25"], -9990)
  expect_false(ab_url_exists("https://budget.gov.au/content/fbo/download/00_fbo_1999-00.pdf"))
})
