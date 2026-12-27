test_that("ab_budgets lists budgets in date order", {
  b <- ab_budgets()
  expect_s3_class(b, "data.frame")
  expect_true(all(c("budget", "released", "historical", "slug") %in% names(b)))
  expect_false(is.unsorted(b$released))
  expect_true(all(b$historical[b$released >= as.Date("2017-01-01")]))
  expect_equal(b$budget[!b$historical], c("2014-15", "2015-16", "2016-17"))
  expect_true(all(b$pbs))
  expect_setequal(b$budget[!is.na(b$hist_statement)],
                  c("2018-19", "2019-20", "2020-21", "2021-22", "2023-24",
                    "2025-26", "2026-27"))
})

test_that("ab_tables has eleven tables with consistent specs", {
  t <- ab_tables()
  expect_equal(nrow(t), 11L)
  expect_equal(t$number, 1:11)
  reg <- ab_table_registry()
  widths <- vapply(reg, function(x) nrow(x$cols), integer(1))
  expect_equal(unname(widths), c(8L, 6L, 6L, 4L, 6L, 10L, 4L, 6L, 9L, 9L, 7L))
  for (x in reg) {
    expect_false(anyDuplicated(paste(x$cols$sector, x$cols$series, x$cols$unit)) > 0)
  }
})

test_that("ab_match_table accepts keys and numbers", {
  expect_equal(ab_match_table("net_debt")$number, 4L)
  expect_equal(ab_match_table(6)$key, "accrual")
  expect_error(ab_match_table("debt"), "Unknown table")
  expect_error(ab_match_table(12), "Unknown table")
})

test_that("ab_match_budget resolves identifiers", {
  reg <- ab_budgets()
  hist <- reg[reg$historical, ]
  expect_equal(ab_match_budget("latest", historical = TRUE)$budget,
               hist$budget[which.max(hist$released)])
  expect_equal(ab_match_budget(2025)$budget, "2025-26")
  expect_equal(ab_match_budget("2019")$budget, "2019-20")
  expect_equal(ab_match_budget("2022-23-oct")$budget, "2022-23-oct")
  expect_error(ab_match_budget("1999-00"), "Unknown budget")
  expect_error(ab_match_budget(c("2025-26", "2026-27")), "single value")
})

test_that("first estimate year sits just before or on the budget year", {
  r <- ab_budget_registry()
  r <- r[!is.na(r$hist_statement), ]
  gap <- ab_fy_start(r$budget) - ab_fy_start(r$first_estimate)
  expect_true(all(gap %in% c(0L, 1L)))
  expect_equal(gap[r$budget == "2020-21"], 0L)
})

test_that("a bare year with two budgets is refused, and names both", {
  for (f in list(
    function() ab_historical("cash", 2022), function() ab_pbs("2022"),
    function() ab_economy(editions = 2022), function() ab_receipts(editions = 2022)
  )) {
    expect_error(f(), "2022-23-oct")
  }
  expect_equal(ab_match_budget("2022-23")$budget, "2022-23")
  expect_error(ab_historical(1.9), "Unknown table")
  expect_equal(unique(ab_historical(2)$table), "headline")
})

test_that("monthly arguments are checked", {
  expect_error(ab_monthly(profile = NA), "TRUE")
  expect_error(ab_monthly(profile = "yes"), "TRUE")
  expect_error(ab_monthly(years = character(0)), "financial years")
  expect_error(ab_monthly(years = "2025-6"), "financial years")
  expect_equal(unique(ab_monthly(years = 2025)$year), "2025-26")
})

test_that("every AUD table says its unit", {
  expect_equal(unique(ab_pbs("2025-26")$unit), "aud_thousand")
  for (x in list(
    ab_monthly(years = "2025-26"), ab_receipts("gst"), ab_expenses("health"),
    ab_reconciliation(editions = "budget"), ab_financial_statements()
  )) {
    expect_equal(unique(x$unit), "aud_m")
  }
})
