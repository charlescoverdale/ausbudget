# Small internal helpers

#' @noRd
`%||%` <- function(x, y) if (is.null(x)) y else x

#' Package-level environment for session state
#' @noRd
.ab_env <- new.env(parent = emptyenv())

#' Convert published cell text to numbers
#'
#' The budget papers write "na" for not applicable and a dash for
#' nil. "na", "n.a.", "..", "np", "nfp" (not for publication) and
#' empty cells become `NA`; a dash
#' becomes 0 unless `dash_as_zero = FALSE`. Thousands separators and
#' stray currency or per cent signs are removed. Anything else that
#' will not convert is reported rather than silently turned into `NA`.
#' @noRd
ab_parse_number <- function(x, dash_as_zero = TRUE) {
  x <- trimws(as.character(x))
  x[is.na(x)] <- ""
  dash <- x %in% c("-", "--", "\u2013", "\u2014") | tolower(x) == "nil"
  missing <- tolower(x) %in% c("", "na", "n.a.", "n/a", "..", "np", "nfp") |
    (dash & !dash_as_zero)
  clean <- gsub("[,$%\u00a0 ]", "", x)
  clean <- gsub("\u2212", "-", clean, fixed = TRUE)
  # Accounting negatives, e.g. "(123)"
  paren <- grepl("^\\(\\d[\\d.]*\\)$", clean, perl = TRUE)
  clean[paren] <- paste0("-", substr(clean[paren], 2L, nchar(clean[paren]) - 1L))
  out <- suppressWarnings(as.numeric(clean))
  out[missing] <- NA_real_
  if (dash_as_zero) out[dash] <- 0
  bad <- is.na(out) & !missing & !dash
  if (any(bad)) {
    cli::cli_warn(c(
      "{sum(bad)} cell{?s} could not be read as numbers and were set to {.val NA}.",
      "i" = "First: {.val {utils::head(unique(x[bad]), 3)}}"
    ))
  }
  out
}

#' Start year of an Australian financial year label ("2026-27" -> 2026)
#' @noRd
ab_fy_start <- function(x) {
  as.integer(substr(x, 1L, 4L))
}

#' Format a financial year label from its start year (2026 -> "2026-27")
#' @noRd
ab_fy_label <- function(start) {
  sprintf("%d-%02d", start, (start + 1L) %% 100L)
}

#' Lower-case snake case from a published row or column label
#' @noRd
ab_snake <- function(x) {
  x <- tolower(x)
  x <- gsub("&", " and ", x, fixed = TRUE)
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("^_+|_+$", "", x)
}

#' Strip trailing footnote markers such as "(a)" or "(b)(c)"
#' @noRd
ab_strip_footnotes <- function(x) {
  na <- is.na(x)
  x <- gsub("(\\s*\\([a-z]\\))+\\s*$", "", x)
  x <- trimws(gsub("\\s+", " ", x))
  x[na] <- NA_character_
  x
}

#' Format a byte count for humans
#' @noRd
ab_format_bytes <- function(x) {
  units <- c("B", "KB", "MB", "GB")
  i <- if (x <= 0) 1L else min(length(units), floor(log(x, 1024)) + 1L)
  sprintf("%.1f %s", x / 1024^(i - 1L), units[i])
}

#' Capitalise the first letter only ("may" -> "May", "Administered
#' Expenses" -> "Administered expenses")
#' @noRd
ab_sentence_case <- function(x) {
  na <- is.na(x)
  x <- tolower(x)
  x <- paste0(toupper(substr(x, 1L, 1L)), substr(x, 2L, nchar(x)))
  x[na] <- NA_character_
  x
}

#' Check a TRUE or FALSE argument
#' @noRd
ab_check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.")
  }
  invisible(x)
}

#' Put a column just before another
#' @noRd
ab_add_before <- function(df, name, value, before) {
  j <- match(before, names(df))
  df[[name]] <- rep_len(value, nrow(df))
  df[, c(names(df)[seq_len(j - 1L)], name, setdiff(names(df)[-seq_len(j - 1L)], name)), drop = FALSE]
}

#' Repair text from files saved in the wrong character set
#'
#' Several releases passed through a Macintosh or an old DOS character
#' set on the way to CSV, which turned apostrophes, dashes and
#' non-breaking spaces into other characters ("Australia\u00d5s").
#' Line breaks and runs of spaces inside a cell become one space.
#' @noRd
ab_clean_text <- function(x) {
  na <- is.na(x)
  x <- chartr("\u02c6\u00d5\u00d0\u00d1\u02dc\u00a0", "\u2019\u2019\u2013\u2014  ", x)
  x <- gsub("\u00c2( |$)", "\\1", x)
  # "(c)" turned into the copyright sign: a footnote marker
  x <- sub("\\s*\u00a9$", "", x)
  x <- trimws(gsub("\\s+", " ", x))
  x[na] <- NA_character_
  x
}
