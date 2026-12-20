# Cache management

#' @noRd
ab_cache_dir <- function() {
  d <- getOption("ausbudget.cache_dir",
                 default = tools::R_user_dir("ausbudget", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

#' Clear the ausbudget cache
#'
#' Deletes every downloaded file. The next call to a data function
#' downloads again. The cache lives in
#' `tools::R_user_dir("ausbudget", "cache")` unless the
#' `ausbudget.cache_dir` option points elsewhere.
#'
#' @return Invisibly returns `NULL`.
#' @family cache
#' @export
#' @examples
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' ab_clear_cache()
#' options(op)
ab_clear_cache <- function() {
  d <- ab_cache_dir()
  files <- list.files(d, full.names = TRUE)
  n <- length(files)
  if (n > 0L) unlink(files, recursive = TRUE)
  rm(list = ls(.ab_env), envir = .ab_env)
  cli::cli_inform("Removed {n} cached file{?s} from {.path {d}}.")
  invisible(NULL)
}

#' Inspect the ausbudget cache
#'
#' @return A list with `dir`, `n_files`, `size_bytes`, `size_human`
#'   and `files` (a data frame of file names, sizes and modification
#'   times, largest first).
#' @family cache
#' @export
#' @examples
#' op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
#' ab_cache_info()
#' options(op)
ab_cache_info <- function() {
  d <- ab_cache_dir()
  paths <- list.files(d, full.names = TRUE)
  if (length(paths) == 0L) {
    files <- data.frame(name = character(0), size_bytes = numeric(0),
                        modified = as.POSIXct(character(0)))
    return(list(dir = d, n_files = 0L, size_bytes = 0,
                size_human = "0.0 B", files = files))
  }
  info <- file.info(paths)
  files <- data.frame(name = basename(paths), size_bytes = info$size,
                      modified = info$mtime)
  files <- files[order(-files$size_bytes), , drop = FALSE]
  rownames(files) <- NULL
  total <- sum(files$size_bytes)
  list(dir = d, n_files = nrow(files), size_bytes = total,
       size_human = ab_format_bytes(total), files = files)
}
