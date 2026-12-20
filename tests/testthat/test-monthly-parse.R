mfs_new <- function() {
  m <- matrix("", nrow = 7, ncol = 4)
  m[1, 1] <- "2026-27 Australian Government general government sector - Aggregates"
  m[2, ] <- c("AGGREGATES(a)", "ACTUAL\r\n2026-2027\r\nYTD July\r\n$b",
              "ACTUAL\r\n2026-2027\r\nYTD August\r\n$b",
              "Budget Profile\r\n2026-2027\r\nYTD September\r\n$b")
  m[3, ] <- c("Receipts(b)", "62.4", "129.2", "180")
  m[4, ] <- c("Payments(c)", "76.7", "137.1", "190")
  m[5, ] <- c("Underlying cash balance", "-14.4", "-8.0", "-10")
  m[6, ] <- c("Net debt(e)", "600", "", "")
  m[7, 1] <- "(a) Discrepancies are due to rounding."
  m
}

test_that("one-cell headers are parsed, $b converted to $m", {
  d <- ab_parse_mfs_sheet(mfs_new(), year = "2026-27")
  expect_equal(nrow(d), 4L * 3L)
  expect_setequal(unique(d$series),
                  c("receipts", "payments", "underlying_cash_balance", "net_debt"))
  r <- d[d$series == "receipts", ]
  expect_equal(r$value, c(62400, 129200, 180000))
  expect_equal(r$period_end, as.Date(c("2026-07-31", "2026-08-31", "2026-09-30")))
  expect_true(all(r$ytd))
  expect_equal(r$status, c("actual", "actual", "budget profile"))
  expect_equal(r$month, c("July", "August", "September"))
  expect_false(any(grepl("^\\(a\\)", d$label)))
})

test_that("headers split across rows and section headings are handled", {
  m <- matrix("", nrow = 8, ncol = 3)
  m[1, 1] <- "2005-06 Australian Government general government sector - Income Statement"
  m[2, 2:3] <- "ACTUAL"
  m[3, 2:3] <- "2005-2006"
  m[4, 2:3] <- c("July", "YTD January")
  m[5, 2:3] <- "$m"
  m[6, 1] <- "Revenue"
  m[7, ] <- c("Taxation revenue", "15,000", "120000")
  m[8, ] <- c("Other", "100", "-")
  d <- ab_parse_mfs_sheet(m, year = "2005-06")
  expect_equal(unique(d$section), "Revenue")
  expect_equal(d$value[d$series == "taxation_revenue"], c(15000, 120000))
  expect_equal(d$period_end[d$series == "other"],
               as.Date(c("2005-07-31", "2006-01-31")))
  expect_true(is.na(d$value[d$series == "other"][2]))
})

test_that("a sheet with no recognisable header returns an empty frame", {
  d <- ab_parse_mfs_sheet(matrix(c("x", "1"), nrow = 1), year = "2020-21")
  expect_equal(nrow(d), 0L)
  expect_named(d, c("year", "month", "period_end", "ytd", "status", "section",
                    "series", "label", "value"))
})

test_that("months with no published values are dropped", {
  m <- rbind(
    c("", "ACTUAL\r\n2026-2027\r\nYTD July\r\n$b", "ACTUAL\r\n2026-2027\r\nYTD August\r\n$b"),
    c("Total receipts", "50.0", ""),
    c("Underlying cash balance", "-14.4", "")
  )
  out <- ab_parse_mfs_sheet(m, "2026-27")
  expect_equal(unique(out$month), "July")
  expect_equal(out$value, c(50000, -14400))
})

test_that("statuses are cleaned across header layouts", {
  h <- c("ACTUAL 2026-2027 YTD July $b", "Actual YTD July $m",
         "Actual as at 31 October 2026 $m", "MYEFO profile YTD December 2009 $m",
         "Revised monthly profile^ 2024-2025 YTD May $b", "Revised Budget 2016-17",
         "BUDGET PROFILE* 2026-2027 YTD August $b", "July $m")
  expect_equal(ab_mfs_status(h),
               c("actual", "actual", "actual", "myefo profile",
                 "revised monthly profile", "revised budget profile",
                 "budget profile", "actual"))
})

test_that("balance sheet columns are stocks at the stated date", {
  m <- rbind(
    c("", "Actual as at 30 June 2026 $m", "Actual as at 31 October 2026 $m"),
    c("Total assets", "1,000", "1,100")
  )
  out <- ab_parse_mfs_sheet(m, "2026-27")
  expect_false(any(out$ytd))
  expect_equal(out$period_end, as.Date(c("2026-06-30", "2026-10-31")))
  expect_equal(out$status, c("actual", "actual"))
})
