# ab_tbl: data frame with a provenance header

#' @noRd
new_ab_tbl <- function(df, title = NULL, source = NULL, licence = NULL,
                       updated = NULL) {
  stopifnot(is.data.frame(df))
  attr(df, "ab_title") <- title
  attr(df, "ab_source") <- source
  attr(df, "ab_licence") <- licence
  attr(df, "ab_updated") <- updated
  class(df) <- unique(c("ab_tbl", class(df)))
  df
}

#' Print an ausbudget table
#'
#' Prints a short provenance header (title, source, licence, the date
#' the publisher last updated or released the file, and size), then the
#' data frame.
#'
#' @param x An `ab_tbl` data frame returned by an ausbudget function.
#' @param n Maximum number of rows to print. Default 10.
#' @param ... Passed to [print()].
#' @return Invisibly returns `x`.
#' @seealso [ab_historical()], [ab_monthly()], [ab_pbs()]
#' @export
#' @examples
#' x <- data.frame(year = c("2024-25", "2025-26"), value = c(-1.0, -1.5))
#' class(x) <- c("ab_tbl", class(x))
#' attr(x, "ab_title") <- "Example"
#' print(x)
print.ab_tbl <- function(x, n = 10L, ...) {
  updated <- attr(x, "ab_updated")
  cat("# ausbudget: ", attr(x, "ab_title") %||% "table", "\n", sep = "")
  src <- attr(x, "ab_source")
  if (!is.null(src) && nzchar(src)) {
    urls <- strsplit(src, " ; ", fixed = TRUE)[[1L]]
    if (length(urls) > 1L) {
      src <- paste0(
        urls[1L], " and ", length(urls) - 1L,
        " more (see ab_data_info())"
      )
    }
    cat("# Source:    ", src, "\n", sep = "")
  }
  lic <- attr(x, "ab_licence")
  if (!is.null(lic) && nzchar(lic)) cat("# Licence:   ", lic, "\n", sep = "")
  if (!is.null(updated) && !all(is.na(updated))) {
    cat("# Updated:   ", format(updated), "\n", sep = "")
  }
  cat("# Rows: ", formatC(nrow(x), big.mark = ",", format = "d"),
    "  Columns: ", ncol(x), "\n",
    sep = ""
  )
  y <- x
  class(y) <- setdiff(class(y), "ab_tbl")
  attributes(y)[c("ab_title", "ab_source", "ab_licence", "ab_updated", "ab_series")] <- NULL
  if (nrow(y) > n) {
    print(utils::head(y, n), ...)
    cat("# ... with ", formatC(nrow(y) - n, big.mark = ",", format = "d"),
      " more rows\n",
      sep = ""
    )
  } else {
    print(y, ...)
  }
  invisible(x)
}

#' @export
`[.ab_tbl` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) {
    for (a in c("ab_title", "ab_source", "ab_licence", "ab_updated", "ab_series")) {
      attr(out, a) <- attr(x, a)
    }
    class(out) <- unique(c("ab_tbl", class(out)))
  }
  out
}

# rbind() would leave the first table's title and source on top of all the
# rows. The header of a stack names every table and has all the sources.
#' @export
rbind.ab_tbl <- function(..., deparse.level = 1, make.row.names = TRUE,
                         stringsAsFactors = FALSE, factor.exclude = TRUE) {
  out <- rbind.data.frame(..., make.row.names = make.row.names,
                          stringsAsFactors = stringsAsFactors,
                          factor.exclude = factor.exclude)
  tables <- Filter(length, list(...))
  of <- function(a) lapply(tables, attr, a)
  titles <- of("ab_title")
  marks <- c("ab_title", "ab_source", "ab_licence", "ab_updated", "ab_series")
  if (any(vapply(titles, is.null, NA))) {
    # Rows that did not come from this package
    attributes(out)[marks] <- NULL
    class(out) <- setdiff(class(out), "ab_tbl")
    return(out)
  }
  titles <- unique(unlist(titles))
  attr(out, "ab_title") <- if (length(titles) > 2L) {
    paste0(titles[1L], " and ", length(titles) - 1L, " other tables")
  } else {
    paste(titles, collapse = " + ")
  }
  join <- function(a, sep) {
    v <- unlist(of(a))
    if (length(v)) paste(unique(unlist(strsplit(v, sep, fixed = TRUE))), collapse = sep)
  }
  attr(out, "ab_source") <- join("ab_source", " ; ")
  attr(out, "ab_licence") <- join("ab_licence", "; ")
  for (a in c("ab_updated", "ab_series")) {
    if (length(unique(of(a))) > 1L) attr(out, a) <- NULL
  }
  out
}
