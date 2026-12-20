# The bundled data: offline, so these run everywhere, CRAN included.

test_that("historical tables are bundled for every Budget, MYEFO and FBO", {
  ed <- ab_editions()
  expect_setequal(unique(ed$type), c("budget", "myefo", "fbo"))
  expect_false(is.unsorted(ed$released))
  expect_true(all(c("2017-18", "myefo-2025-26", "fbo-2024-25", "2026-27") %in% ed$edition))
  b <- ab_budgets()
  expect_true(all(b$historical[b$released >= as.Date("2017-01-01")]))
  cash <- ab_historical("cash", edition = "2026-27")
  expect_s3_class(cash, "ab_tbl")
  expect_equal(min(cash$year), "1970-71")
  expect_equal(cash$value[cash$series == "receipts" & cash$unit == "aud_m" &
                            cash$year == "1970-71"], 8290)
  expect_true(any(cash$estimate))
  expect_false(any(cash$estimate[cash$year <= "2024-25"]))
  expect_error(ab_historical("accrual", edition = "myefo-2019-20"), class = "ab_not_published")
  expect_error(ab_historical("cash", edition = "myefo-2022-23"), "Unknown edition")
})

test_that("a Final Budget Outcome has no estimates and matches the next MYEFO", {
  f <- ab_historical("cash", edition = "fbo-2024-25")
  expect_false(any(f$estimate))
  expect_equal(max(f$year), "2024-25")
  ucb <- f$value[f$series == "underlying_cash_balance" & f$unit == "aud_m" & f$year == "2024-25"]
  expect_equal(ucb, -9990)
  m <- ab_historical("cash", edition = "myefo-2025-26")
  expect_equal(m$value[m$series == "underlying_cash_balance" & m$unit == "aud_m" &
                         m$year == "2024-25"], ucb)
})

test_that("edition shortcuts resolve to the latest of each kind", {
  ed <- ab_editions()
  for (t in c("budget", "myefo", "fbo")) {
    x <- ed[ed$type == t, ]
    expect_equal(ab_match_edition(t)$edition, x$edition[which.max(x$released)])
  }
  expect_equal(ab_match_edition(2025)$edition, "2025-26")
  expect_equal(ab_match_edition("latest")$edition, ed$edition[which.max(ed$released)])
  expect_error(ab_match_edition(c("a", "b")), "single value")
})

test_that("every table is present in the latest edition with the expected shape", {
  for (k in ab_tables()$table) {
    d <- ab_historical(k)
    expect_gt(nrow(d), 20L)
    expect_false(anyDuplicated(d[, c("sector", "series", "unit", "year")]) > 0)
  }
})

test_that("vintages and forecast errors agree", {
  v <- ab_vintages("net_debt", unit = "pct_gdp", table = "net_debt")
  expect_setequal(unique(v$type), c("budget", "myefo"))
  expect_gte(length(unique(v$edition)), 18L)
  e <- ab_forecast_errors(vintages = v)
  expect_equal(e$error, e$outcome - e$forecast)
  expect_true(all(e$horizon >= -1L & e$horizon <= 3L))
  first <- ab_forecast_errors("net_debt", "pct_gdp", table = "net_debt", outcome = "first")
  expect_true(all(grepl("^fbo-", first$outcome_edition[first$year >= "2017-18"])))
  b <- ab_forecast_errors(vintages = subset(v, type == "budget"))
  expect_setequal(unique(b$type), "budget")
  expect_error(ab_forecast_errors(vintages = data.frame()), "must come from")
})

test_that("economic forecasts are bundled for every Budget and MYEFO", {
  g <- ab_economy("real_gdp")
  expect_s3_class(g, "ab_tbl")
  expect_setequal(unique(g$type), c("budget", "myefo"))
  expect_gte(length(unique(g$edition)), 19L)
  expect_false(anyDuplicated(g[, c("edition", "year")]) > 0)
  expect_true(all(g$status %in% c("outcome", "forecast", "projection")))
  p <- ab_economy(table = "parameters")
  expect_true(all(c("real_gdp", "cpi", "unemployment_rate") %in% p$series))
  expect_error(ab_economy("gdp"), "Unknown series")
  expect_error(ab_economy(editions = "fbo-2024-25"), "No domestic forecasts")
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
  expect_setequal(unique(info$source), c("historical", "economy", "statements", "cfs", "monthly", "pbs"))
  expect_false(anyNA(info$updated))
  expect_false(any(info$latest %in% c("-Inf", NA)))
})

test_that("the table holding a series is found when not given", {
  a <- ab_vintages("net_debt")
  b <- ab_vintages("net_debt", table = "net_debt")
  expect_equal(as.data.frame(a), as.data.frame(b))
  expect_equal(attr(a, "ab_series")$table, "net_debt")
  expect_equal(attr(ab_vintages("receipts"), "ab_series")$table, "cash")
  expect_error(ab_vintages("net_debt", unit = "pct"), "not published in")
  expect_error(ab_vintages("no_such_series"), "Unknown series")
  expect_error(ab_vintages(c("receipts", "payments")), "single string")
})

test_that("edition selectors accept identifiers, years and shortcuts everywhere", {
  ed <- ab_editions()
  last_myefo <- ed$edition[ed$type == "myefo"][which.max(ed$released[ed$type == "myefo"])]
  expect_equal(unique(ab_economy("cpi", editions = "myefo")$edition), last_myefo)
  expect_equal(unique(ab_economy("cpi", editions = 2024)$edition), "2024-25")
  expect_setequal(unique(ab_vintages("receipts", editions = c("budget", "myefo"))$edition),
                  c(ed$edition[ed$type == "budget"][which.max(ed$released[ed$type == "budget"])],
                    last_myefo))
  expect_error(ab_economy(editions = "fbo"), "No domestic forecasts")
  expect_error(ab_vintages("receipts", editions = character(0)), "at least one edition")
  expect_error(ab_historical(c("cash", "ags")), "single table name")
  expect_error(ab_historical(NULL), "single table name")
})
