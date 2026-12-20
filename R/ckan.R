# data.gov.au CKAN API

#' @noRd
CKAN_BASE <- "https://data.gov.au/data/api/3/action"

#' Fetch a CKAN dataset by slug, memoised for the session
#' @noRd
ab_ckan_package <- function(slug) {
  key <- paste0("pkg_", slug)
  if (!is.null(.ab_env[[key]])) return(.ab_env[[key]])

  url <- sprintf("%s/package_show?id=%s", CKAN_BASE,
                 utils::URLencode(slug, reserved = TRUE))
  resp <- ab_perform(ab_request(url, timeout = 60))
  status <- httr2::resp_status(resp)
  if (status == 404L) {
    cli::cli_abort("data.gov.au has no dataset {.val {slug}}.",
                   class = "ab_not_published")
  }
  if (status != 200L) {
    ab_abort_unavailable("data.gov.au returned HTTP {status} for {.val {slug}}.")
  }
  parsed <- jsonlite::fromJSON(httr2::resp_body_string(resp),
                               simplifyVector = FALSE)
  if (!isTRUE(parsed$success)) {
    ab_abort_unavailable("data.gov.au did not return dataset {.val {slug}}.")
  }
  .ab_env[[key]] <- parsed$result
  parsed$result
}

#' Find a resource in a CKAN dataset by name or URL pattern
#'
#' Patterns are tried in order; the first that matches any eligible
#' resource wins. `exclude` removes resources before matching.
#' Returns `NULL` when nothing matches so callers can raise a
#' specific error.
#' @noRd
ab_ckan_find <- function(pkg, pattern, exclude = NULL) {
  res <- pkg$resources
  if (length(res) == 0L) return(NULL)
  urls <- vapply(res, function(r) r$url %||% "", character(1))
  nms <- vapply(res, function(r) r$name %||% "", character(1))
  hay <- paste(nms, basename(urls))
  ok <- rep(TRUE, length(res))
  if (!is.null(exclude)) ok <- !grepl(exclude, hay, ignore.case = TRUE)
  for (p in pattern) {
    hit <- ok & grepl(p, hay, ignore.case = TRUE)
    if (any(hit)) return(res[[which(hit)[1L]]])
  }
  NULL
}

#' Download a CKAN resource, keyed on its last-modified stamp
#' @noRd
ab_resource_file <- function(resource, cache = TRUE) {
  version <- resource$last_modified %||% resource$metadata_modified %||% ""
  ab_download(resource$url, version = version, cache = cache)
}

#' Licence text recorded against a CKAN dataset
#' @noRd
ab_licence <- function(pkg) {
  pkg$license_title %||% "See data.gov.au dataset page"
}
