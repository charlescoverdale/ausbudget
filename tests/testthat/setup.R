ab_test_cache <- tempfile("ausbudget_cache_")
dir.create(ab_test_cache, recursive = TRUE, showWarnings = FALSE)
op <- options(ausbudget.cache_dir = ab_test_cache)
withr::defer(options(op), teardown_env())

fixture <- function(name) testthat::test_path("fixtures", name)
