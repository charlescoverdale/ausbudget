# Offline tests of the download layer used by data-raw/refresh.R:
# responses are mocked, nothing is downloaded.

skip_if_not_installed("httr2")
skip_if_not_installed("jsonlite")

mock_json <- function(status, body) {
  function(req) {
    httr2::response(status_code = status,
                    headers = list(`Content-Type` = "application/json"),
                    body = charToRaw(body))
  }
}

test_that("CKAN failures are classified", {
  url <- "https://data.gov.au/data/api/3/action/package_show?id=x"
  httr2::local_mocked_responses(mock_json(302, "<!DOCTYPE html><html></html>"))
  expect_error(ab_ckan_json(url), class = "ab_not_published")
  httr2::local_mocked_responses(mock_json(404, "{}"))
  expect_error(ab_ckan_json(url), class = "ab_not_published")
  httr2::local_mocked_responses(mock_json(500, "{}"))
  expect_error(ab_ckan_json(url), class = "ab_unavailable")
  httr2::local_mocked_responses(mock_json(200, "<html>maintenance</html>"))
  expect_error(ab_ckan_json(url), class = "ab_unavailable")
  httr2::local_mocked_responses(mock_json(200, '{"success": false}'))
  expect_error(ab_ckan_json(url), class = "ab_unavailable")
  httr2::local_mocked_responses(mock_json(200, '{"success": true, "result": {"name": "x"}}'))
  expect_equal(ab_ckan_json(url)$name, "x")
})

test_that("downloads that are web pages or truncated are refused", {
  f <- withr::local_tempfile(fileext = ".zip")
  writeLines("<!DOCTYPE html><html><body>Down for maintenance</body></html>", f)
  expect_error(ab_check_download(f, "https://x/a.zip", ".zip"), class = "ab_unavailable")
  writeLines("not a zip", f)
  expect_error(ab_check_download(f, "https://x/a.zip", ".zip"), class = "ab_unavailable")
  g <- withr::local_tempfile(fileext = ".csv")
  writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("<html>")), g)
  expect_error(ab_check_download(g, "https://x/a.csv", ".csv"), class = "ab_unavailable")
  writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("Table 11.1,,\n1970-71,1\n")), g)
  expect_invisible(ab_check_download(g, "https://x/a.csv", ".csv"))
  e <- withr::local_tempfile()
  file.create(e)
  expect_error(ab_check_download(e, "https://x/a.csv", ".csv"), class = "ab_unavailable")
})

test_that("a new version replaces the cached copy of the same file", {
  dir <- withr::local_tempdir()
  withr::local_options(ausbudget.cache_dir = dir)
  local_mocked_bindings(ab_perform = function(req, path = NULL) {
    writeLines("a,b\n1,2", path)
    httr2::response(status_code = 200)
  })
  url <- "https://data.gov.au/x/aggregates.csv"
  f1 <- suppressMessages(ab_download(url, version = "2026-11-01"))
  f2 <- suppressMessages(ab_download(url, version = "2026-12-01"))
  expect_false(identical(f1, f2))
  expect_equal(list.files(dir), basename(f2))
  # Same version: served from the cache without a request
  local_mocked_bindings(ab_perform = function(req, path = NULL) stop("no request expected"))
  expect_equal(ab_download(url, version = "2026-12-01"), f2)
})

test_that("budgets newer than the registry are found in a CKAN search", {
  res <- list(
    list(name = "budget-2027-2028-and-portfolio-budget-statements-pbs-tables-and-data",
         title = "Budget 2027-2028 and Portfolio Budget Statements (PBS) - Tables and Data",
         metadata_created = "2027-05-11T06:00:00"),
    list(name = "budget-2026-2027-and-portfolio-budget-statements-pbs-tables-and-data",
         title = "Budget 2026-2027 and Portfolio Budget Statements (PBS) - Tables and Data",
         metadata_created = "2026-05-12T06:03:49"),
    list(name = "townsville-city-council-2027-28-budget-tables",
         title = "Townsville City Council 2027/28 Budget Tables",
         metadata_created = "2027-06-18T00:00:00")
  )
  d <- ab_budgets_from_search(res, after = 2026L)
  expect_equal(d$budget, "2027-28")
  expect_equal(d$released, as.Date("2027-05-11"))
  expect_equal(d$first_estimate, "2026-27")
  expect_true(d$discovered)
  expect_identical(names(d), c(names(ab_budget_registry()), "discovered"))

  oct <- list(list(name = "x", metadata_created = "2028-10-03T00:00:00",
                   title = "Budget 2028-29 and Portfolio Budget Statements (PBS) - Tables and Data - October"))
  d2 <- ab_budgets_from_search(oct, after = 2026L)
  expect_equal(d2$budget, "2028-29-oct")
  expect_equal(d2$first_estimate, "2028-29")
  expect_equal(nrow(ab_budgets_from_search(list(), after = 2026L)), 0L)
})

test_that("the refresh finds newer budgets, and keeps the registry when search fails", {
  withr::defer(rm(list = ls(.ab_env), envir = .ab_env))
  rm(list = ls(.ab_env), envir = .ab_env)
  body <- jsonlite::toJSON(list(success = TRUE, result = list(results = list(list(
    name = "budget-2027-2028-and-portfolio-budget-statements-pbs-tables-and-data",
    title = "Budget 2027-2028 and Portfolio Budget Statements (PBS) - Tables and Data",
    metadata_created = "2027-05-11T06:00:00")))), auto_unbox = TRUE)
  httr2::local_mocked_responses(mock_json(200, body))
  pool <- ab_budget_pool(discover = TRUE)
  expect_true("2027-28" %in% pool$budget)
  pool$historical <- !is.na(pool$hist_statement) | pool$discovered
  expect_equal(ab_match_budget("latest", historical = TRUE, reg = pool)$budget, "2027-28")
  expect_equal(ab_match_budget(2027, reg = pool)$budget, "2027-28")

  rm(list = ls(.ab_env), envir = .ab_env)
  httr2::local_mocked_responses(mock_json(500, "{}"))
  expect_equal(ab_budget_pool(discover = TRUE)$budget, ab_budget_registry()$budget)
})

test_that("the historical statement is found when its number is unknown", {
  p <- c("CSV_Table 3.3.csv", "CSV_Table 5.1.csv", "CSV_Table 5.7.csv",
         sprintf("CSV_Table 12.%d.csv", 1:11))
  expect_equal(ab_detect_hist_statement(p), 12L)
  expect_true(is.na(ab_detect_hist_statement(c("CSV_Table 3.3.csv", "notes.csv"))))
  expect_equal(names(ab_index_hist_files(p, 12L)), as.character(1:11))
})

test_that("a long wait asked for by the server is not sat out", {
  transient <- ab_request("https://data.gov.au/x")$policies$retry_is_transient
  busy <- function(status, wait = NULL) {
    httr2::response(status, headers = if (is.null(wait)) list() else list(`Retry-After` = wait))
  }
  expect_true(transient(busy(503)))
  expect_true(transient(busy(429, "5")))
  expect_false(transient(busy(429, "3600")))
  expect_false(transient(busy(404)))
})
