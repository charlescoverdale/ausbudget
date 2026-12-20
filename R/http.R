# HTTP and download helpers

#' @noRd
ab_user_agent <- function() {
  paste0("ausbudget R package/", utils::packageVersion("ausbudget"),
         " (+https://github.com/charlescoverdale/ausbudget)")
}

#' Build a request with the package's defaults
#'
#' HTTP-status errors are turned off so callers can tell a missing
#' resource (404) from an outage. Retry waits are capped so a degraded
#' data.gov.au cannot hold a call for long.
#' @noRd
ab_request <- function(url, timeout = 120) {
  httr2::request(url) |>
    httr2::req_user_agent(ab_user_agent()) |>
    httr2::req_timeout(timeout) |>
    httr2::req_options(connecttimeout = 20L) |>
    httr2::req_retry(max_tries = 3, max_seconds = 60) |>
    httr2::req_error(is_error = function(resp) FALSE)
}

#' Signal that a data source could not serve a request
#' @noRd
ab_abort_unavailable <- function(message, ..., .envir = parent.frame()) {
  cli::cli_abort(
    c(message,
      "i" = "data.gov.au may be temporarily unavailable; try again later."),
    class = "ab_unavailable", ..., .envir = .envir
  )
}

#' Perform a request, turning transport failures into `ab_unavailable`
#' @noRd
ab_perform <- function(req, path = NULL) {
  tryCatch(
    httr2::req_perform(req, path = path),
    httr2_failure = function(e) {
      ab_abort_unavailable("Could not reach {.url {req$url}}.", parent = e)
    }
  )
}

#' Download a file into the cache and return its local path
#'
#' The cache key combines the URL with a version string (the CKAN
#' resource's last-modified stamp), because data.gov.au re-uploads
#' some files, such as the Monthly Financial Statements, under an
#' unchanged URL.
#' @noRd
ab_download <- function(url, version = "", cache = TRUE) {
  ext <- tools::file_ext(sub("[?#].*$", "", url))
  ext <- if (nzchar(ext)) paste0(".", tolower(ext)) else ""
  dir <- if (isTRUE(cache)) ab_cache_dir() else tempdir()
  file <- file.path(dir, paste0(ab_digest(paste(url, version, sep = "|")), ext))

  if (isTRUE(cache) && file.exists(file) && file.info(file)$size > 0) {
    return(file)
  }

  cli::cli_progress_step("Downloading {.url {url}}")
  tmp <- paste0(file, ".part")
  on.exit(unlink(tmp), add = TRUE)
  resp <- ab_perform(ab_request(url), path = tmp)
  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    ab_abort_unavailable("HTTP {status} from {.url {url}}.")
  }
  file.rename(tmp, file)
  file
}

#' MD5 of a string, via a temporary file so no digest dependency is needed
#' @noRd
ab_digest <- function(x) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  con <- file(tmp, open = "wb")
  writeLines(enc2utf8(x), con = con, sep = "")
  close(con)
  unname(tools::md5sum(tmp))
}
