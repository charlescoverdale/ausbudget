# Figures checked against the published documents by eye or with a
# second program, for the parts that earlier versions got wrong.

cells <- function(name) {
  as.matrix(utils::read.csv(fixture(name),
    header = FALSE, colClasses = "character", check.names = FALSE,
    na.strings = character(0), encoding = "UTF-8"
  ))
}

# Forecast tables --------------------------------------------------------

test_that("a caption without a colon is read as a caption", {
  # MYEFO 2026-27 prints "Table 1.1 Major economic parameters"
  tabs <- ab_lines_tables(readLines(fixture("myefo_2026-27_excerpt.txt"), encoding = "UTF-8"))
  e <- ab_doc_econ(tabs, "myefo-2026-27", "myefo", "2026-27", "2026-27")
  expect_equal(unique(e$table), "parameters")
  val <- function(s) e$value[e$series == s]
  expect_equal(val("real_gdp"), c(2.3, 1.5, 1.75, 2.5, 2.5))
  expect_equal(val("unemployment_rate"), c(4.5, 5, 5.25, 5, 4.5))
  expect_equal(val("nominal_gdp"), c(5.4, 5, 2.75, 4.75, 5.25))
  b <- ab_economy(c("real_gdp", "unemployment_rate", "nominal_gdp"),
    table = "parameters", editions = "myefo-2026-27"
  )
  expect_equal(b$value[b$series == "nominal_gdp"], val("nominal_gdp"))
  # a sentence about a table is not a caption
  expect_equal(ab_caption_colon("Table 3.9 provides a reconciliation"),
    "Table 3.9 provides a reconciliation")
  expect_false(grepl(ab_caption_re, "Table 3.9 provides a reconciliation", perl = TRUE))
})

test_that("each forecast says what it measures", {
  tabs <- ab_lines_tables(readLines(fixture("myefo_2019-20_excerpt.txt"), encoding = "UTF-8"))
  e <- ab_doc_econ(tabs, "myefo-2019-20", "myefo", "2019-20", "2019-20")
  m <- function(s) e$measure[e$series == s]
  # "From 2018-19 to 2020-21, employment and the wage price index are
  # through-the-year growth": year averages after that
  tty <- c(rep("through_year", 3L), rep("year_average", 2L))
  expect_equal(m("wpi"), tty)
  expect_equal(m("employment"), tty)
  expect_equal(unique(m("cpi")), "through_year")
  expect_equal(unique(m("unemployment_rate")), "june_quarter")
  expect_equal(unique(m("real_gdp")), "year_average")
  expect_error(ab_econ_measure("cpi", "2025-26", "no notes"), class = "ab_layout_changed")

  b <- as.data.frame(ab_economy(table = "parameters"))
  sw <- unique(b$edition[b$series == "wpi" & b$measure == "year_average"])
  expect_setequal(sw, c(
    "2017-18", "myefo-2017-18", "2018-19", "myefo-2018-19", "2019-20", "myefo-2019-20"
  ))
  d <- as.data.frame(ab_economy())
  expect_false(anyNA(d$measure))
  expect_equal(unique(d$measure[d$series == "current_account"]), "full_year")
})

test_that("no table is missing from an edition that should have it", {
  expect_null(ab_bundle_gaps(ab_bundle))
  b <- ab_bundle
  b$economy <- b$economy[!(b$economy$edition == "2025-26" & b$economy$table == "domestic"), ]
  expect_equal(ab_bundle_gaps(b), "Forecast table domestic: not held for 2025-26")
})

# Per-person table -------------------------------------------------------

test_that("the per-person table says whose prices it is in", {
  # The notes: 2011-12 dollars to the 2023-24 Final Budget Outcome and
  # the 2025-26 Budget, 2024-25 dollars next, 2025-26 dollars from the
  # 2025-26 Final Budget Outcome
  ed <- ab_editions()
  expect_equal(
    ed$prices[match(c(
      "2017-18", "fbo-2020-21", "2025-26", "fbo-2024-25", "2026-27", "fbo-2025-26"
    ), ed$edition)],
    c("2011-12", "2011-12", "2011-12", "2024-25", "2024-25", "2025-26")
  )
  h <- ab_historical("real_per_capita", "fbo-2024-25")
  expect_equal(unique(h$prices), "2024-25")
  expect_null(ab_historical("cash", "fbo-2024-25")[["prices"]])
})

test_that("a per-person forecast is never scored in other prices", {
  for (o in c("latest", "first")) {
    e <- ab_forecast_errors("payments", unit = "aud_real_per_capita", outcome = o)
    ed <- ab_editions()
    price <- function(x) ed$prices[match(x, ed$edition)]
    expect_equal(price(e$edition), price(e$outcome_edition))
    # payments per person do not jump by half from one year to the next
    expect_lt(max(abs(e$error / e$outcome)), 0.35)
  }
  expect_error(
    ab_compare(
      ab_historical("real_per_capita", "fbo-2023-24"),
      ab_historical("real_per_capita", "fbo-2024-25")
    ),
    "prices"
  )
})

# Monthly statements -----------------------------------------------------

test_that("the month is the month of the figures, not of the budget", {
  # The 2022-23 profile columns read "October Budget Profile 2022-2023
  # YTD November"
  d <- ab_parse_mfs_sheet(cells("mfs_profile_2022-23.csv"), "2022-23")
  r <- d[d$series == "receipts", ]
  expect_equal(r$month, c(
    "July", "August", "September", "October", "November", "December",
    "January", "February", "March", "April", "May"
  ))
  expect_equal(r$status, rep(
    c("actual", "october budget profile", "revised budget profile"), c(4L, 6L, 1L)
  ))
  expect_equal(r$value[r$month == "December"], 289400)
  expect_equal(r$period_end[r$month == "February"], as.Date("2023-02-28"))

  b <- ab_monthly("aggregates", profile = TRUE, years = "2022-23")
  b <- b[b$series == "underlying_cash_balance", ]
  expect_equal(b$value[b$month == "December"], -26200)
  expect_equal(b$value[b$month == "March"], -34500)
})

test_that("every month appears once for each line and status", {
  for (st in c("aggregates", "cash_flow", "balance_sheet", "functions", "taxation")) {
    m <- as.data.frame(ab_monthly(st))
    key <- m[, c("year", "month", "ytd", "status", "section", "series")]
    expect_false(anyDuplicated(key) > 0L, label = st)
  }
})

test_that("income tax lines before 2012-13 and May 2017 are held", {
  d <- ab_parse_mfs_sheet(cells("mfs_taxation_2011-12.csv"), "2011-12")
  expect_equal(d$value[d$label == "Company tax"], c(11586.653, 12826.176, 13263.891))
  b <- ab_monthly("taxation", years = "2011-12")
  v <- b$value[b$label == "Company tax" & b$month == "September"]
  expect_equal(v, 13263.891, tolerance = 1e-6)
  cf <- ab_monthly("cash_flow", years = "2016-17")
  expect_true("May" %in% cf$month)
})

test_that("a line keeps one name from the first year to the last", {
  m <- as.data.frame(ab_monthly("aggregates"))
  ucb <- unique(m$year[m$series == "underlying_cash_balance"])
  expect_equal(length(ucb), length(unique(m$year[m$year >= min(ucb)])))
  expect_false(any(grepl("\\($|\\([a-z]$|[*^]$", unique(ab_bundle$mfs$label))))
})

test_that("lines that leave out the GST are not joined to those that count it", {
  expect_equal(
    ab_mfs_series(c("expenses", "expenses", "payments"), "aggregates",
                  c("2006-07", "2007-08", "2006-07")),
    c("expenses_excl_gst", "expenses", "payments")
  )
  m <- ab_bundle$mfs
  for (st in names(ab_mfs_no_gst())) {
    lines <- ab_mfs_no_gst()[[st]]
    with_gst <- m$year[m$statement == st & m$series %in% names(lines)]
    expect_equal(min(with_gst), "2007-08", label = st)
    without <- m$year[m$statement == st & m$series %in% lines]
    expect_equal(max(without), "2006-07", label = st)
  }

  # Eleven months hold about eleven twelfths of the year once the GST is in,
  # and about four fifths before
  a <- as.data.frame(ab_monthly("aggregates"))
  h <- as.data.frame(ab_historical("accrual"))
  h <- h[h$series == "expenses" & h$unit == "aud_m" & !h$estimate, ]
  share <- function(s) {
    d <- a[a$series == s & a$month == "May", ]
    x <- d$value / h$value[match(d$year, h$year)]
    range(x, na.rm = TRUE)
  }
  expect_gt(share("expenses")[1L], 0.85)
  expect_lt(share("expenses_excl_gst")[2L], 0.85)
})

# Line items -------------------------------------------------------------

test_that("text saved in other character sets is repaired", {
  # 2015-16: apostrophes as 0x90 and 0x88
  d <- ab_parse_pbs(ab_read_csv_matrix(fixture("pbs_2015-16_bytes.csv")), "2015-16", "budget")
  expect_true(all(grepl("Australia\u2019s", d$outcome)))
  expect_equal(unique(d$portfolio), c("Treasury", "Defence"))
  expect_equal(d$value[d$entity == "Department of Defence"], c(538, 0, 0, 0, 0))
  # 2014-15: a Macintosh file
  d <- ab_parse_pbs(cells("pbs_2014-15_mac.csv"), "2014-15", "budget")
  expect_match(d$outcome[1L], "in Australia\u2019s financial markets")
  expect_match(d$program, "Attorney-General\u2019s Department Operating Expenses\u2014 Civil",
    all = FALSE)
  expect_match(d$description, "Schoolkids Bonus \u2013 Communication Campaign", all = FALSE)

  text <- unlist(ab_bundle$pbs[c(
    "portfolio", "entity", "outcome", "program", "appropriation_type", "description"
  )], use.names = FALSE)
  text <- unique(text[!is.na(text)])
  expect_false(any(grepl("[^ -~\u2013\u2014\u2018\u2019\u201c\u201d]", text)))
  expect_false(any(grepl("  |^ | $", text)))
})

test_that("a portfolio has one name with or without the word", {
  expect_equal(
    ab_portfolio_name(c("Defence Portfolio", "Defence", "Agriculture Portfolio and Water Resources")),
    c("Defence", "Defence", "Agriculture and Water Resources")
  )
  p <- ab_bundle$pbs$portfolio
  expect_false(any(grepl(" Port?folio$", p)))
})

test_that("component lines are marked, and leaving them out avoids counting twice", {
  p <- ab_pbs("2024-25")
  expect_type(p$component, "logical")
  expect_equal(unique(p$expense_type[p$component]), "Program component")
  # Department of Veterans' Affairs, Program 1.1 in 2024-25: the
  # components restate the administered lines
  y <- p[p$year == "2024-25" & grepl("^Department of Veterans", p$entity), ]
  number <- sub("^\\D*(\\d+\\.\\d+).*$", "\\1", y$program)
  one <- tapply(y$value[number == "1.1"], y$component[number == "1.1"], sum, na.rm = TRUE)
  expect_equal(one[["TRUE"]], one[["FALSE"]], tolerance = 0.02)
})

test_that("component lines are marked where only the program's name says so", {
  # CSIRO has one program in the 2021-22 Budget, and four lines that break it down
  p <- subset(ab_pbs("2021-22"), grepl("Commonwealth Scientific", entity) & year == "2021-22")
  expect_equal(sum(p$component), 4L)
  expect_equal(sum(p$value[p$component]), sum(p$value[!p$component]), tolerance = 1e-3)
  # Program 1.1 of the Industry department in the 2020-21 Budget
  p <- subset(ab_pbs("2020-21"), grepl("^Department of Industry", entity) & grepl("Program 1.1", program, fixed = TRUE))
  parts <- tapply(p$value[p$component], p$year[p$component], sum)
  expect_equal(as.vector(parts), c(193543, 367117, 332345, 307871, 315407))
  administered <- !p$component & grepl("Administered", p$expense_type)
  expect_equal(tapply(p$value[administered], p$year[administered], sum), parts)
})

test_that("a footnote is not taken for part of the line above it", {
  # Finance's sheet for 2024-25 has a footnote that starts "a)"
  m <- ab_monthly("operating")
  expect_lt(max(nchar(m$series)), 100)
  may <- subset(m, series == "fiscal_balance" & month == "May" & year >= "2021-22")
  expect_equal(may$year, c("2021-22", "2022-23", "2023-24", "2024-25", "2025-26"))
  expect_equal(may$value[may$year == "2024-25"], 4372.809)
  a <- subset(ab_monthly("aggregates"), series == "fiscal_balance" & month == "May" & year == "2024-25")
  expect_equal(a$value, 4372.809)
})

# Receipts ---------------------------------------------------------------

test_that("letter spacing inside words is undone", {
  expect_equal(
    ab_receipt_label(c(
      "Gross income tax w ithholding", "Textiles, clothing and footw ear",
      "Incom e taxation receipts", "Major Bank Levy", "Something new"
    )),
    c(
      "Gross income tax withholding", "Textiles, clothing and footwear",
      "Income taxation receipts", "Major bank levy", "Something new"
    )
  )
  l <- unique(ab_receipts()$label)
  expect_equal(anyDuplicated(ab_label_key(l)), 0L)
})

test_that("the monthly profiles have Finance's printed figures where its workbook slips", {
  # Commonwealth Monthly Financial Statements, July and August 2015 and September 2015,
  # Note 1, column "Budget profile"
  taxes <- c("company_tax", "superannuation_fund_taxes", "resource_rent_taxes", "fringe_benefits_tax")
  m <- ab_bundle$mfs[ab_bundle$mfs$statement == "taxation" & ab_bundle$mfs$year == "2015-16" &
    ab_bundle$mfs$profile, ]
  at <- function(month) m$value[m$month == month][match(taxes, m$series[m$month == month])]
  expect_equal(at("August"), c(9979, 2127, 401, 1061))
  expect_equal(at("September"), c(13516, 2113, 401, 1056))
})

test_that("a month marked actual in a profile agrees with the actual statement", {
  m <- ab_bundle$mfs
  key <- paste(m$statement, m$period_end, m$ytd, m$section, m$series)
  real <- !m$profile & m$status == "actual"
  real <- real & !key %in% key[real][duplicated(key[real])]
  i <- which(m$profile & m$status == "actual" & key %in% key[real])
  expect_gt(length(i), 1000)
  expect_lte(max(abs(m$value[i] - m$value[real][match(key[i], key[real])]), na.rm = TRUE), 100)
  july <- m$value[m$profile & m$statement == "aggregates" & m$period_end == as.Date("2025-07-31") &
    m$series == "receipts" & m$ytd]
  expect_equal(july, 58654.822, tolerance = 1e-6)
  rent <- m[m$profile & m$status == "actual" & m$year == "2013-14" & grepl("resource_rent", m$series) &
    !is.na(m$value), ]
  expect_identical(rent$series[order(rent$period_end, rent$series)], c(
    "resource_rent_taxes", "resource_rent_taxes", "minerals_resource_rent_tax", "petroleum_resource_rent_tax"
  ))
  expect_equal(rent$value[rent$series == "resource_rent_taxes"], c(198, 601))
  # Doing it again changes nothing
  expect_identical(ab_correct_profiles(m), m)
  expect_null(ab_correct_profiles(NULL))
})

test_that("net overseas migration that the notes call a forecast is one", {
  note <- "Net overseas migration (NOM) in\n 2025\u201126 remains a forecast."
  expect_identical(ab_nom_forecast_year(note), "2025-26")
  expect_identical(ab_nom_forecast_year("Net overseas migration is an outcome."), character(0))
  e <- ab_bundle$economy[ab_bundle$economy$series == "net_overseas_migration", ]
  of <- function(edition, year) e$status[e$edition == edition & e$year == year]
  expect_identical(of("myefo-2025-26", "2024-25"), "forecast")
  expect_identical(of("myefo-2026-27", "2025-26"), "forecast")
})
