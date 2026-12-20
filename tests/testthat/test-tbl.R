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
