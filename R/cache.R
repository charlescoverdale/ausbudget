# Download cache, used only when refreshing the bundled data

#' Directory for downloads made by the refresh
#'
#' `tools::R_user_dir("ausbudget", "cache")` unless the
#' `ausbudget.cache_dir` option points elsewhere. Only
#' `ab_build_data()` writes here; the exported functions never do.
#' @noRd
ab_cache_dir <- function() {
  d <- getOption("ausbudget.cache_dir",
                 default = tools::R_user_dir("ausbudget", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}
