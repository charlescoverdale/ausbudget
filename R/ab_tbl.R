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
#' data.gov.au last updated the file, and size), then the data frame.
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
  if (!is.null(src) && nzchar(src)) cat("# Source:    ", src, "\n", sep = "")
  lic <- attr(x, "ab_licence")
  if (!is.null(lic) && nzchar(lic)) cat("# Licence:   ", lic, "\n", sep = "")
  if (!is.null(updated) && !all(is.na(updated))) {
    cat("# Updated:   ", format(updated), " (data.gov.au)\n", sep = "")
  }
  cat("# Rows: ", formatC(nrow(x), big.mark = ",", format = "d"),
      "  Columns: ", ncol(x), "\n", sep = "")
  y <- x
  class(y) <- setdiff(class(y), "ab_tbl")
  attributes(y)[c("ab_title", "ab_source", "ab_licence", "ab_updated")] <- NULL
  if (nrow(y) > n) {
    print(utils::head(y, n), ...)
    cat("# ... with ", formatC(nrow(y) - n, big.mark = ",", format = "d"),
        " more rows\n", sep = "")
  } else {
    print(y, ...)
  }
  invisible(x)
}

#' @export
`[.ab_tbl` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) {
    for (a in c("ab_title", "ab_source", "ab_licence", "ab_updated")) {
      attr(out, a) <- attr(x, a)
    }
    class(out) <- unique(c("ab_tbl", class(out)))
  }
  out
}
