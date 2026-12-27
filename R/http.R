# HTTP and download helpers

#' @noRd
ab_user_agent <- function() {
  paste0(
    "ausbudget R package/", utils::packageVersion("ausbudget"),
    " (+https://github.com/charlescoverdale/ausbudget)"
  )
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
    httr2::req_retry(
      max_tries = 3, max_seconds = 60,
      # httr2 sleeps for as long as the server asks, whatever
      # `max_seconds` says, so a long wait counts as unavailable
      is_transient = function(resp) {
        wait <- httr2::resp_retry_after(resp)
        httr2::resp_status(resp) %in% c(429L, 503L) && (is.na(wait) || wait <= 20)
      }
    ) |>
    httr2::req_error(is_error = function(resp) FALSE)
}

#' Signal that a data source could not serve a request
#' @noRd
ab_abort_unavailable <- function(message, ..., .envir = parent.frame()) {
  cli::cli_abort(
    c(message,
      "i" = "The source may be temporarily unavailable; try again later."
    ),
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
#' Cached files are named `<md5 of url>_<md5 of version><ext>`. The
#' version is the CKAN resource's last-modified stamp, because
#' data.gov.au re-uploads some files, such as the Monthly Financial
#' Statements, under an unchanged URL. When a newer version arrives
#' the older copies of the same URL are deleted, so the cache does not
#' grow with every monthly re-upload.
#' @noRd
ab_download <- function(url, version = "", cache = TRUE) {
  ext <- tools::file_ext(sub("[?#].*$", "", url))
  ext <- if (nzchar(ext)) paste0(".", tolower(ext)) else ""
  dir <- if (isTRUE(cache)) ab_cache_dir() else tempdir()
  stem <- ab_digest(url)
  file <- file.path(dir, paste0(stem, "_", substr(ab_digest(version), 1L, 12L), ext))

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
  ab_check_download(tmp, url, ext)
  if (isTRUE(cache)) {
    old <- list.files(dir, pattern = paste0("^", stem, "_"), full.names = TRUE)
    unlink(setdiff(old, c(file, tmp)))
  }
  if (!file.rename(tmp, file)) {
    ab_abort_unavailable("Could not save the download from {.url {url}}.")
  }
  file
}

#' Refuse a download that is not the file it claims to be
#'
#' A maintenance or error page served with HTTP 200 would otherwise be
#' cached and fail on every later call. Zip, Excel and Word files must
#' start with the zip signature and PDFs with "%PDF"; nothing may be an
#' HTML page.
#' @noRd
ab_check_download <- function(path, url, ext = "") {
  size <- file.info(path)$size
  if (is.na(size) || size == 0) {
    ab_abort_unavailable("Empty download from {.url {url}}.")
  }
  head <- readBin(path, "raw", n = 512L)
  is_zip <- length(head) >= 2L && identical(head[1:2], as.raw(c(0x50, 0x4b)))
  if (length(head) >= 3L && identical(head[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) {
    head <- head[-(1:3)]
  }
  is_html <- !is_zip && grepl("^\\s*<(!doctype html|html)",
    rawToChar(head[head != as.raw(0)]),
    ignore.case = TRUE, useBytes = TRUE
  )
  is_pdf <- length(head) >= 4L && identical(head[1:4], charToRaw("%PDF"))
  not_data <- is_html || (ext %in% c(".zip", ".xlsx", ".docx") && !is_zip) ||
    (ext == ".pdf" && !is_pdf)
  if (not_data) {
    ab_abort_unavailable("{.url {url}} returned a web page, not a data file.")
  }
  invisible(path)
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
