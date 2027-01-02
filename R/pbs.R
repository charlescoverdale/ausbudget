# Portfolio Budget Statements program expense line items

#' Program expenses from the Portfolio Budget Statements
#'
#' Returns the program expense line items that the Department of
#' Finance compiles from every entity's Portfolio Budget Statements
#' (or Portfolio Additional Estimates Statements), in long form: one
#' row per line item and year. This is the most granular public view
#' of where Commonwealth money goes, by portfolio, entity, outcome and
#' program. The line items are bundled with the package.
#'
#' @param budget For `stage = "budget"`, the budget: `"latest"`
#'   (default), an identifier from [ab_budgets()] such as `"2025-26"`,
#'   or its start year. For `stage = "additional"`, the financial year
#'   of the Additional Estimates. Line items are held from the 2014-15
#'   Budget and the 2019-20 Additional Estimates (none are held for
#'   2022-23, which had two Budgets).
#' @param stage `"budget"` (Portfolio Budget Statements, default) or
#'   `"additional"` (Portfolio Additional Estimates Statements, tabled
#'   around February).
#'
#' @return An `ab_tbl` data frame with columns `budget`, `stage`,
#'   `portfolio`, `entity`, `outcome`, `program`, `expense_type`,
#'   `component` (`TRUE` where the line breaks down other lines of the
#'   same program), `appropriation_type`, `description` (`NA` where the
#'   release has none), `year`, `basis` (what the figure is, e.g.
#'   `"actual_expenses"` or `"forward_estimate"`, where the release says;
#'   otherwise `NA`), `unit` (`"aud_thousand"`), `value`, `nfp`
#'   (`TRUE` where the release marks the figure "nfp", not for
#'   publication, which `value` holds as `NA`), `source_document` and
#'   `source_table`. A few cells are blank in the source (the 2015-16
#'   and 2016-17 Budgets and the 2023-24 and 2025-26 Additional
#'   Estimates); they are `NA` with `nfp` `FALSE`.
#'
#' @details Program names and outcome statements change between
#'   budgets as entities restructure, so matching programs across years
#'   needs care. The 2017-18 release numbers outcomes and programs
#'   ("Outcome 1", "Program 1") without naming them, and the 2016-17
#'   release does the same for about half its outcomes.
#'
#' @section Adding lines up:
#' The lines do not add up to total spending, and some repeat others:
#' \itemize{
#'   \item In the 2018-19 to 2024-25 Budgets and the 2019-20 to 2023-24
#'     Additional Estimates, some programs are also broken into
#'     components that restate the program's own lines. Leave them out
#'     with `!component`: in the 2024-25 Budget they come to AUD 270
#'     billion for the budget year.
#'   \item Administered expenses that pay another Commonwealth entity
#'     also appear as that entity's own spending, and credits to special
#'     accounts (Treasury's credit to the Medicare Guarantee Fund, for
#'     example) reappear as the spending entity's expenses.
#'   \item In the 2017-18, 2019-20, 2020-21 and 2021-22 Budgets, Treasury's
#'     payments to the states (the GST and others) are labelled
#'     "Departmental expenses". In the other Budgets they are
#'     "Administered expenses". They come to AUD 99 billion to 121 billion
#'     a year, so do not compare either type across those Budgets.
#'   \item Defence's lines mix income ("Revenues from other sources")
#'     with expenses and with totals ("Total Administered expenses").
#'   \item A few lines are printed twice in the source.
#' }
#' Lines whose program is "Totals for Outcome 1" and the like (2025-26
#' Budget) are not repeats: those entities published their running costs
#' by outcome only.
#'
#' @section Changes to the text:
#' Footnote markers such as "(a)" are removed, `expense_type` is put in
#' sentence case because releases differ ("Administered Expenses",
#' "Administered expenses"), the word "Portfolio" is dropped from the
#' end of portfolio names, and apostrophes, dashes and spaces that a
#' change of character set had garbled are repaired. Otherwise labels
#' are the departments' own, including "\[not published\]" for the
#' expense type of a few lines in the 2014-15 to 2016-17 Budgets.
#'
#' @family agency
#' @export
#' @examples
#' pbs <- ab_pbs("2026-27")
#' head(subset(pbs, portfolio == "Treasury" & year == "2026-27"))
#'
#' # Lines of one entity by program, without the component rows
#' ndia <- subset(ab_pbs("2024-25"), !component & year == "2024-25" &
#'   entity == "National Disability Insurance Agency")
#' aggregate(value ~ program + unit, data = ndia, FUN = sum)
ab_pbs <- function(budget = "latest", stage = c("budget", "additional")) {
  stage <- match.arg(stage)
  p <- ab_bundle_get("pbs")
  have <- sort(unique(p$budget[p$stage == stage]))
  if (stage == "budget") {
    id <- as.character(budget)
    if (length(id) == 1L && !is.na(id)) id <- ab_year_edition(id)
    if (length(id) != 1L || is.na(id) || identical(tolower(id), "latest")) {
      id <- ab_match_budget(budget)$budget
    }
    label <- paste("Portfolio Budget Statements", id)
  } else {
    id <- as.character(budget)
    if (length(id) != 1L || is.na(id)) {
      cli::cli_abort("{.arg budget} must be a single value.")
    }
    if (identical(tolower(id), "latest")) id <- have[length(have)]
    if (grepl("^\\d{4}$", id)) id <- ab_fy_label(as.integer(id))
    label <- paste("Portfolio Additional Estimates Statements", id)
  }
  d <- p[p$stage == stage & p$budget == id, , drop = FALSE]
  if (nrow(d) == 0L) {
    cli::cli_abort(c(
      "No program expense line items for {.val {id}} ({stage}).",
      "i" = "Available: {.val {have}}."
    ), class = "ab_not_published")
  }
  rownames(d) <- NULL
  # The Industry department in 2020-21 and CSIRO in 2021-22 say so in the program's name
  part <- d$expense_type == "Program component" | grepl("^Component (of )?Program", d$program)
  d <- ab_add_before(d, "component", part, "appropriation_type")
  d <- ab_add_before(d, "unit", "aud_thousand", "value")
  src <- ab_source_row("pbs", paste(id, stage))
  new_ab_tbl(
    d,
    title = paste0(label, ": program expense line items (AUD thousand)"),
    source = src$url, licence = src$licence, updated = src$updated
  )
}

#' Download and parse one release of program expense line items
#'
#' Used by `ab_build_data()` to refresh the bundled data.
#' @noRd
ab_fetch_pbs <- function(id, slug, stage, cache = TRUE) {
  pkg <- ab_ckan_package(slug)
  res <- ab_ckan_find(pkg, c("line.?items?", "program.?expense"),
    exclude = "\\.zip$"
  )
  if (is.null(res)) {
    cli::cli_abort("No program expense line items in {.val {slug}}.",
      class = "ab_not_published"
    )
  }
  path <- ab_resource_file(res, cache = cache)
  df <- ab_parse_pbs(ab_read_table_file(path), budget = id, stage = stage)
  attr(df, "source") <- ab_source_record("pbs", paste(id, stage), res, pkg)
  df
}

#' Read a CSV or Excel file into a character matrix
#'
#' Some data.gov.au resources are labelled CSV but are Excel files, so
#' the file's own signature decides how it is read. For Excel, the
#' first sheet with a "Portfolio" header cell is used.
#' @noRd
ab_read_table_file <- function(path) {
  sig <- readBin(path, "raw", n = 4L)
  is_zip <- identical(sig[1:2], as.raw(c(0x50, 0x4b)))
  if (!is_zip) {
    return(ab_read_csv_matrix(path))
  }
  for (s in readxl::excel_sheets(path)) {
    x <- readxl::read_excel(path,
      sheet = s, col_names = FALSE,
      col_types = "text", .name_repair = "minimal"
    )
    m <- as.matrix(x)
    m[is.na(m)] <- ""
    dimnames(m) <- NULL
    if (any(tolower(trimws(m[seq_len(min(nrow(m), 20L)), ])) == "portfolio")) {
      return(m)
    }
  }
  cli::cli_abort("No sheet with a {.val Portfolio} header in {.file {basename(path)}}.")
}

#' A portfolio's name without the word "Portfolio"
#'
#' Releases to 2017-18 write "Defence Portfolio" and later ones
#' "Defence"; three misspell the word or put it in the middle.
#' @noRd
ab_portfolio_name <- function(x) {
  x <- sub("\\s+Por?t?folio$", "", x)
  sub("^Agriculture Portfolio and", "Agriculture and", x)
}

#' Normalise a line-items matrix to long form
#' @noRd
ab_parse_pbs <- function(m, budget, stage) {
  top <- seq_len(min(nrow(m), 20L))
  hr <- which(vapply(
    top, function(i) any(tolower(trimws(m[i, ])) == "portfolio"),
    logical(1)
  ))
  if (length(hr) == 0L) {
    cli::cli_abort("No {.val Portfolio} header row in the line-items file.",
      class = "ab_layout_changed"
    )
  }
  hr <- hr[1L]
  raw_names <- trimws(m[hr, ])
  nm <- ab_snake(raw_names)
  alias <- c(
    department_agency = "entity", agency_name = "entity",
    agency = "entity", entity_name = "entity"
  )
  nm[nm %in% names(alias)] <- alias[nm[nm %in% names(alias)]]
  # Year headers are "2025-26", or carry the basis of the figure, e.g.
  # "2023-24_Actual_expenses" or "2024-25 Revised_estimated_expenses".
  year_cols <- which(grepl("^\\d{4}-\\d{2}($|[ _])", raw_names))
  if (length(year_cols) == 0L) {
    cli::cli_abort("No year columns in the line-items file.",
      class = "ab_layout_changed"
    )
  }
  body <- m[-seq_len(hr), , drop = FALSE]
  raw_col <- function(col) {
    j <- match(col, nm)
    if (is.na(j)) rep(NA_character_, nrow(body)) else trimws(body[, j])
  }
  get <- function(col) ab_clean_text(raw_col(col))
  keep <- nzchar(get("portfolio")) | nzchar(get("entity"))
  keep[is.na(keep)] <- FALSE
  body <- body[keep, , drop = FALSE]
  ids <- data.frame(
    budget = budget, stage = stage,
    portfolio = ab_portfolio_name(get("portfolio")), entity = get("entity"),
    outcome = ab_strip_footnotes(get("outcome")),
    program = ab_strip_footnotes(get("program")),
    expense_type = ab_sentence_case(ab_strip_footnotes(get("expense_type"))),
    appropriation_type = ab_strip_footnotes(get("appropriation_type")),
    description = get("description"),
    source_document = raw_col("source_document"),
    source_table = raw_col("source_table"),
    stringsAsFactors = FALSE
  )
  ny <- length(year_cols)
  long <- ids[rep(seq_len(nrow(ids)), times = ny), , drop = FALSE]
  yr <- raw_names[year_cols]
  basis <- ab_snake(sub("^\\d{4}-\\d{2}[ _]*", "", yr))
  basis[!nzchar(basis)] <- NA_character_
  long$year <- rep(substr(yr, 1L, 7L), each = nrow(ids))
  long$basis <- rep(basis, each = nrow(ids))
  raw <- trimws(as.vector(body[, year_cols, drop = FALSE]))
  long$value <- ab_parse_number(raw)
  # "nfp": not for publication (commercial-in-confidence or national
  # security), as distinct from a blank cell
  long$nfp <- !is.na(raw) & tolower(raw) == "nfp"
  long <- long[, c(
    "budget", "stage", "portfolio", "entity", "outcome",
    "program", "expense_type", "appropriation_type",
    "description", "year", "basis", "value", "nfp", "source_document",
    "source_table"
  )]
  rownames(long) <- NULL
  long
}
