test_that("PBS line items reshape to long form", {
  m <- ab_read_csv_matrix(fixture("pbs_2025-26.csv"))
  d <- ab_parse_pbs(m, budget = "2025-26", stage = "budget")
  expect_equal(nrow(d), 5L * 5L)
  expect_equal(unique(d$year), c("2024-25", "2025-26", "2026-27", "2027-28", "2028-29"))
  expect_true(all(nzchar(d$entity)))
  expect_true(all(is.na(d$description)))
  expect_true(all(is.na(d$basis)))
  expect_type(d$value, "double")
  expect_named(d, c("budget", "stage", "portfolio", "entity", "outcome",
                    "program", "expense_type", "appropriation_type",
                    "description", "year", "basis", "value", "nfp",
                    "source_document", "source_table"))
  expect_false(any(d$nfp))
})

test_that("year headers with a basis suffix are split", {
  m <- rbind(
    c("", "", "", "", "", "", "", "", ""),
    c("Portfolio", "Agency Name", "Outcome", "Program", "Expense_type",
      "Appropriation_type", "2023-24_Actual_expenses",
      "2024-25 Revised_estimated_expenses", "Source_table"),
    c("Treasury", "ATO", "Outcome 1", "Program 1.1", "Departmental expenses",
      "Departmental appropriation (a)", "1,000", "nfp", "Table 2.1")
  )
  d <- ab_parse_pbs(m, budget = "2024-25", stage = "additional")
  expect_equal(d$year, c("2023-24", "2024-25"))
  expect_equal(d$basis, c("actual_expenses", "revised_estimated_expenses"))
  expect_equal(d$value, c(1000, NA))
  expect_equal(d$nfp, c(FALSE, TRUE))
  expect_equal(unique(d$appropriation_type), "Departmental appropriation")
  expect_equal(unique(d$entity), "ATO")
})

test_that("a file without a Portfolio header is rejected", {
  expect_error(ab_parse_pbs(matrix("x", 2, 2), "2025-26", "budget"),
               class = "ab_layout_changed")
})
