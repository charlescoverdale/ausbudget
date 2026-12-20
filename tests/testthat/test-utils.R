test_that("ab_parse_number reads budget-paper notation", {
  expect_equal(
    ab_parse_number(c("1,234", "-56.7", "na", "-", "", "(12)", "nfp", "..")),
    c(1234, -56.7, NA, 0, NA, -12, NA, NA)
  )
  expect_equal(ab_parse_number("-", dash_as_zero = FALSE), NA_real_)
  expect_equal(ab_parse_number("\u2013"), 0)
})

test_that("ab_parse_number warns on text it cannot read", {
  expect_warning(out <- ab_parse_number(c("12", "abc")), "could not be read")
  expect_equal(out, c(12, NA))
})

test_that("financial-year helpers round-trip", {
  expect_equal(ab_fy_start(c("1970-71", "2026-27 (e)")), c(1970L, 2026L))
  expect_equal(ab_fy_label(c(1999L, 2026L)), c("1999-00", "2026-27"))
})

test_that("labels are cleaned and snake-cased", {
  expect_equal(ab_strip_footnotes(c("Receipts(b)", "Payments (c)(d)", NA)),
               c("Receipts", "Payments", NA))
  expect_equal(ab_snake("Net worth & net financial worth"),
               "net_worth_and_net_financial_worth")
})

test_that("ab_month_end handles December and leap years", {
  expect_equal(ab_month_end(c(2025L, 2024L, 2026L), c(12L, 2L, 6L)),
               as.Date(c("2025-12-31", "2024-02-29", "2026-06-30")))
})

test_that("ab_digest is stable", {
  expect_equal(ab_digest("abc"), "900150983cd24fb0d6963f7d28e17f72")
})

test_that("footnote markers separated by spaces are removed", {
  expect_equal(ab_strip_footnotes("Program 3.2: Aged Care Services (b) (c)"),
               "Program 3.2: Aged Care Services")
  expect_equal(ab_sentence_case(c("may", "Administered Expenses", NA)),
               c("May", "Administered expenses", NA))
})

test_that("Unicode minus signs parse as negatives", {
  expect_equal(ab_parse_number(c("\u22121.5", "(2.0)", "\u2212 3")), c(-1.5, -2, -3))
})
