# Reading budget.gov.au documents (Word and PDF text), offline fixtures

excerpt <- function() {
  readLines(fixture("myefo_2023-24_excerpt.txt"), encoding = "UTF-8", warn = FALSE)
}

test_that("captions are found, contents entries skipped and continued parts merged", {
  tabs <- ab_lines_tables(excerpt())
  caps <- vapply(tabs, `[[`, character(1), "caption")
  expect_equal(sum(grepl("^Table E\\.1:", caps)), 1L)
  e1 <- tabs[[grep("^Table E\\.1:", caps)]]
  expect_match(e1$caption, "underlying cash balance")
  expect_false(grepl("continued", e1$caption))
  expect_equal(e1$key, "E")
  expect_true(any(grepl("^\\s*1970-71", e1$lines)))
  expect_true(any(grepl("^\\s*2026-27", e1$lines)))
})

test_that("caption keys handle prefixed and per-statement numbering", {
  expect_equal(ab_caption_keys(c("E", "E", "10"), c(1L, 2L, 1L), c(FALSE, FALSE, FALSE)),
               c("E", "E", "10"))
  # Unprefixed numbering restarts with each statement
  expect_equal(ab_caption_keys(rep("", 5), c(1L, 2L, 1L, 1L, 2L),
                               c(FALSE, FALSE, FALSE, TRUE, FALSE)),
               c("block1", "block1", "block2", "block2", "block2"))
})

test_that("a historical table in a PDF parses to the same shape as the CSVs", {
  tabs <- ab_lines_tables(excerpt())
  h <- ab_doc_hist(tabs, "excerpt")
  expect_named(h, "cash")
  d <- ab_hist_long(h$cash, ab_match_table("cash"), "myefo-2023-24", "2023-24")
  val <- function(s, u, y) d$value[d$series == s & d$unit == u & d$year == y]
  expect_equal(val("receipts", "aud_m", "1970-71"), 8290)
  expect_equal(val("net_future_fund_earnings", "aud_m", "1970-71"), 0)
  expect_true(is.na(val("payments", "pct_real_growth", "1970-71")))
  expect_equal(val("underlying_cash_balance", "aud_m", "2022-23"), 22064)
  expect_equal(val("underlying_cash_balance", "aud_m", "2026-27"), -19498)
  expect_setequal(unique(d$year[d$estimate]), c("2023-24", "2024-25", "2025-26", "2026-27"))
})

test_that("a Word table keeps minus signs, drops spacer columns and reads the caption", {
  skip_if_not_installed("xml2")
  tabs <- ab_doc_tables(fixture("fbo_mini.docx"))
  expect_length(tabs, 1L)
  expect_match(tabs[[1]]$caption, "^Table B\\.1:")
  h <- ab_doc_hist(tabs, "fbo_mini.docx")
  d <- ab_hist_long(h$cash, ab_match_table("cash"), "fbo-2024-25", "2025-26")
  expect_equal(d$value[d$series == "underlying_cash_balance" & d$unit == "aud_m" &
                         d$year == "1990-91"], -438)
  expect_equal(d$value[d$series == "underlying_cash_balance" & d$unit == "pct_gdp" &
                         d$year == "2024-25"], -0.4)
  expect_false(any(d$estimate))
})

test_that("misaligned merged cells are closed up when every row has the same count", {
  m <- rbind(c("", "Receipts", "", "Payments", ""),
             c("2020-21", "1", "", "2", ""),
             c("2021-22", "3", "4", "", ""))
  p <- ab_parse_hist_matrix(m, "x")
  expect_equal(unname(p$values), rbind(c("1", "2"), c("3", "4")))
})

test_that("forecast figures with fractions parse", {
  expect_equal(
    ab_parse_fraction(c("2 1/4", "- 1/2", "-13 1/4", "305,000", "na", "1/2",
                        "3.1", "0", "-0.2", "66 3/4", "")),
    c(2.25, -0.5, -13.25, 305000, NA, 0.5, 3.1, 0, -0.2, 66.75, NA)
  )
})

test_that("economic forecast tables parse, keeping only MYEFO columns", {
  tabs <- ab_lines_tables(excerpt())
  e <- ab_doc_econ(tabs, "myefo-2023-24", "myefo", "2023-24", "2023-24")
  dom <- e[e$table == "domestic", ]
  val <- function(s, y, t = dom) t$value[t$series == s & t$year == y]
  # Budget 1 1/2, MYEFO 1 3/4 for 2023-24 real GDP
  expect_equal(val("real_gdp", "2023-24"), 1.75)
  expect_equal(val("net_exports_contribution", "2023-24"), 1)
  expect_equal(val("inventories_contribution", "2023-24"), -0.5)
  expect_equal(val("net_overseas_migration", "2022-23"), 510000)
  expect_equal(dom$status[dom$series == "real_gdp"], c("outcome", "forecast", "forecast"))
  expect_equal(unique(dom$unit[dom$series == "unemployment_rate"]), "pct")
  par <- e[e$table == "parameters", ]
  expect_equal(length(unique(par$series)), 6L)
  expect_equal(val("nominal_gdp", "2026-27", par), 5)
})

test_that("series names are standardised across letter-spaced labels", {
  expect_equal(ab_econ_series(c("Real gross dom estic product", "Real GDP",
                                "Dw elling investment", "Something new")),
               c("real_gdp", "real_gdp", "dwelling_investment", "something_new"))
})

test_that("edition labels and first estimates follow the release type", {
  expect_equal(ab_edition_label(c("2026-27", "myefo-2025-26", "fbo-2024-25", "2022-23-oct"),
                                c("budget", "myefo", "fbo", "budget"),
                                c("2026-27", "2025-26", "2024-25", "2022-23")),
               c("Budget 2026-27", "MYEFO 2025-26", "Final Budget Outcome 2024-25",
                 "Budget 2022-23 (October)"))
  expect_equal(ab_edition_first_estimate(c("2026-27", "2020-21", "myefo-2025-26", "fbo-2024-25"),
                                         c("budget", "budget", "myefo", "fbo"),
                                         c("2026-27", "2020-21", "2025-26", "2024-25")),
               c("2025-26", "2020-21", "2025-26", "2025-26"))
})

test_that("a document's licence is read from its notice or its release date", {
  skip_if_not_installed("xml2")
  docx <- fixture("fbo_mini.docx")
  expect_equal(ab_doc_licence(docx, as.Date("2023-09-22")),
               "Creative Commons Attribution 3.0 Australia")
  expect_equal(ab_doc_licence(docx, as.Date("2024-09-30")),
               "Creative Commons Attribution 4.0 International")
})
