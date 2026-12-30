test_that("print shows provenance and truncates", {
  x <- new_ab_tbl(data.frame(year = sprintf("%d-%02d", 2000:2019, 1:20 %% 100),
                             value = 1:20),
                  title = "Demo", source = "https://data.gov.au",
                  licence = "CC BY 4.0", updated = as.Date("2026-05-14"))
  out <- capture.output(print(x))
  expect_true(any(grepl("Updated:   2026-05-14$", out)))
  expect_match(out[1], "ausbudget: Demo")
  expect_true(any(grepl("Licence:   CC BY 4.0", out)))
  expect_true(any(grepl("10 more rows", out)))
  attr(x, "ab_source") <- "https://a.example ; https://b.example ; https://c.example"
  out <- capture.output(print(x))
  expect_true(any(grepl("Source:    https://a.example and 2 more", out, fixed = TRUE)))
})

test_that("subsetting keeps the class and provenance", {
  x <- new_ab_tbl(data.frame(a = 1:3, b = letters[1:3]), title = "Demo")
  y <- x[x$a > 1, ]
  expect_s3_class(y, "ab_tbl")
  expect_equal(attr(y, "ab_title"), "Demo")
  expect_equal(nrow(y), 2L)
  expect_equal(x[["b"]], letters[1:3])
})

test_that("tables stacked with rbind() are headed by all of them", {
  one <- function(title, url, updated) {
    new_ab_tbl(data.frame(a = 1:2), title, url, "CC BY 4.0", as.Date(updated))
  }
  x <- one("Budget 2025-26", "https://a.example ; https://b.example", "2025-03-26")
  y <- one("Budget 2026-27", "https://b.example ; https://c.example", "2026-05-12")
  both <- rbind(x, y)
  out <- capture.output(print(both))
  expect_equal(out[1:4], c(
    "# ausbudget: Budget 2025-26 + Budget 2026-27",
    "# Source:    https://a.example and 2 more (see ab_data_info())",
    "# Licence:   CC BY 4.0", "# Rows: 4  Columns: 1"
  ))
  expect_output(print(rbind(x, y, one("Third", "u", "2026-05-12"))), "Budget 2025-26 and 2 other tables")
  expect_equal(attributes(rbind(x, x))[c("ab_title", "ab_source", "ab_updated")],
               attributes(x)[c("ab_title", "ab_source", "ab_updated")])
  expect_identical(rbind(x, data.frame(a = 9L)), data.frame(a = c(1L, 2L, 9L)))
  expect_equal(attr(rbind(NULL, x), "ab_title"), "Budget 2025-26")
})

test_that("errors are not worked out from two sets of vintages at once", {
  v <- function(s) ab_vintages(s, unit = "aud_m")
  expect_error(ab_forecast_errors(vintages = rbind(v("receipts"), v("payments"))), "must come from")
})
