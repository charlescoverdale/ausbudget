parse_fixture <- function(file, table, budget) {
  spec <- ab_match_table(table)
  b <- ab_match_budget(budget, historical = TRUE)
  ab_hist_long(ab_parse_hist_csv(fixture(file)), spec, b$budget, b$first_estimate)
}

val <- function(d, series, unit, year, sector = "general_government") {
  d$value[d$series == series & d$unit == unit & d$year == year & d$sector == sector]
}

test_that("historical file names map to statement and table across eras", {
  paths <- c("bp1s11t1.csv", "bp1s5t10.csv", "s10_t4.csv", "s3_T6 UCB.csv",
             "x/S11-T2.csv", "x/S11-S2.csv", "x/S11-S10.csv",
             "Table 11.3 .csv", "CSV_Table 10.11.csv", "Table list.csv")
  expect_equal(ab_index_hist_files(paths, 11L),
               c(`1` = "bp1s11t1.csv", `2` = "x/S11-T2.csv",
                 `3` = "Table 11.3 .csv", `10` = "x/S11-S10.csv"))
  expect_equal(ab_index_hist_files(paths, 10L),
               c(`4` = "s10_t4.csv", `11` = "CSV_Table 10.11.csv"))
})

test_that("2026-27 layout (title and multi-row header) parses", {
  d <- parse_fixture("c_2026-27_t1.csv", "cash", "2026-27")
  expect_equal(nrow(d), 8L * 60L)
  expect_equal(val(d, "receipts", "aud_m", "1970-71"), 8290)
  expect_equal(val(d, "receipts", "pct_gdp", "1970-71"), 20.5)
  expect_equal(val(d, "underlying_cash_balance", "aud_m", "1970-71"), 901)
  expect_equal(val(d, "net_future_fund_earnings", "aud_m", "1970-71"), 0)
  expect_true(is.na(val(d, "payments", "pct_real_growth", "1970-71")))
  expect_equal(val(d, "underlying_cash_balance", "pct_gdp", "2029-30"), -0.7)
  expect_equal(range(d$year), c("1970-71", "2029-30"))
})

test_that("estimate flags match the (e) markers in the source", {
  for (f in c("c_2026-27_t1.csv", "b_2023-24_t1.csv")) {
    budget <- if (grepl("2026", f)) "2026-27" else "2023-24"
    m <- ab_read_csv_matrix(fixture(f))
    marked <- unique(sub("^(\\d{4}-\\d{2}).*$", "\\1",
                         trimws(m[grepl("^\\d{4}-\\d{2}\\s*\\(e\\)", m[, 1]), 1])))
    d <- parse_fixture(f, "cash", budget)
    expect_setequal(unique(d$year[d$estimate]), marked)
  }
})

test_that("2023-24 single-row header parses", {
  d <- parse_fixture("b_2023-24_t1.csv", "cash", "2023-24")
  expect_equal(length(unique(paste(d$series, d$unit))), 8L)
  expect_equal(max(d$year), "2026-27")
  s <- parse_fixture("b_2023-24_t9.csv", "sector_cash", "2023-24")
  expect_equal(val(s, "receipts", "aud_m", "1988-89"), 90748)
  expect_equal(val(s, "cash_surplus", "aud_m", "1988-89",
                   sector = "non_financial_public_sector"), 5678)
})

test_that("2025-26 spacer columns are dropped", {
  d <- parse_fixture("c_2025-26_t10.csv", "sector_accrual", "2025-26")
  expect_equal(length(unique(paste(d$sector, d$series))), 9L)
  expect_equal(val(d, "revenue", "aud_m", "1996-97"), 141688)
  expect_true(is.na(val(d, "revenue", "aud_m", "1996-97",
                        sector = "non_financial_public_sector")))
  expect_equal(val(d, "fiscal_balance", "aud_m", "1996-97",
                   sector = "non_financial_public_sector"), -4673)
  expect_true(is.na(val(d, "revenue", "aud_m", "2026-27",
                        sector = "public_non_financial_corporations")))
})

test_that("2018-19 to 2021-22 'series (unit)' headers parse", {
  d <- parse_fixture("a_2018-19_t1.csv", "cash", "2018-19")
  expect_equal(max(d$year), "2021-22")
  expect_equal(min(d$year[d$estimate]), "2017-18")
  s <- parse_fixture("a_2021-22_t9.csv", "sector_cash", "2021-22")
  expect_equal(val(s, "receipts", "aud_m", "1988-89"), 90748)
  r <- parse_fixture("a_2021-22_t11.csv", "real_per_capita", "2021-22")
  expect_equal(unique(r$unit), "aud_real_per_capita")
  expect_equal(round(val(r, "tax_receipts", "aud_real_per_capita", "1970-71"), 2), 5493.52)
})

test_that("AGS table reads nil as zero", {
  d <- parse_fixture("c_2026-27_t5.csv", "ags", "2026-27")
  expect_equal(val(d, "ags_on_issue", "aud_m", "1970-71"), 10887)
  expect_equal(val(d, "ags_treasurers_direction", "aud_m", "1970-71"), 0)
})

test_that("a changed layout is reported, not mislabelled", {
  expect_error(parse_fixture("c_2026-27_t1.csv", "net_worth", "2026-27"),
               class = "ab_layout_changed")
  expect_error(parse_fixture("c_2026-27_t9.csv", "sector_accrual", "2026-27"),
               class = "ab_layout_changed")
})

test_that("the CSV reader copes with a byte-order mark and ragged rows", {
  m <- ab_read_csv_matrix(fixture("c_2025-26_t10.csv"))
  expect_match(m[1, 1], "^Table 10\\.10")
  expect_true(all(nchar(m) >= 0))
  tmp <- tempfile(fileext = ".csv")
  writeBin(c(charToRaw("a,b\n1970-71,5,6,7\n"), as.raw(0x96), charToRaw(",1\n")), tmp)
  m2 <- ab_read_csv_matrix(tmp)
  expect_equal(ncol(m2), 4L)
  expect_equal(m2[3, 1], "\u2013")
})
