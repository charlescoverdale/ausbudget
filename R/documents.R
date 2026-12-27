# Reading tables from budget documents on budget.gov.au (maintainer use)
#
# data.gov.au carries Budget Paper No. 1 tables for some budgets only and
# nothing for MYEFO or the Final Budget Outcome. Treasury publishes every
# one of those documents on budget.gov.au as PDF, and the recent ones as
# Word documents too. The functions here turn either format into the
# same table structure, so one set of parsers serves both. None of this
# runs when the package is used.

#' The budget documents ausbudget reads from budget.gov.au
#'
#' One row per edition: every Budget (Budget Paper No. 1), Mid-Year
#' Economic and Fiscal Outlook and Final Budget Outcome from 2017-18.
#' `edition` is the ausbudget identifier, `type` the kind of release,
#' `year` the financial year it belongs to and `released` the day it
#' was published (from the Treasurer's and Finance Minister's media
#' releases). A MYEFO is due by the end of January or six months after
#' the last budget, whichever is later, so there was none in 2022-23,
#' which had an October budget. The whole document is read from its PDF, except the Final
#' Budget Outcome from 2019-20, whose historical appendix is read from
#' its Word copy.
#' @noRd
ab_doc_registry <- function() {
  a <- "https://archive.budget.gov.au/"
  cur <- "https://budget.gov.au/content/"
  row <- function(edition, type, year, released, url) {
    data.frame(
      edition = edition, type = type, year = year,
      released = as.Date(released), url = url,
      stringsAsFactors = FALSE
    )
  }
  r <- rbind(
    row("2017-18", "budget", "2017-18", "2017-05-09", paste0(a, "2017-18/bp1/bp1.pdf")),
    row("2018-19", "budget", "2018-19", "2018-05-08", paste0(a, "2018-19/bp1/bp1.pdf")),
    row("2019-20", "budget", "2019-20", "2019-04-02", paste0(a, "2019-20/bp1/download/bp1.pdf")),
    row("2020-21", "budget", "2020-21", "2020-10-06", paste0(a, "2020-21/bp1/download/bp1_w.pdf")),
    row("2021-22", "budget", "2021-22", "2021-05-11", paste0(a, "2021-22/bp1/download/bp1_2021-22.pdf")),
    row("2022-23", "budget", "2022-23", "2022-03-29", paste0(a, "2022-23/bp1/download/bp1_2022-23.pdf")),
    row("2022-23-oct", "budget", "2022-23", "2022-10-25", paste0(a, "2022-23-october/bp1/download/bp1_2022-23.pdf")),
    row("2023-24", "budget", "2023-24", "2023-05-09", paste0(a, "2023-24/bp1/download/bp1_2023-24.pdf")),
    row("2024-25", "budget", "2024-25", "2024-05-14", paste0(a, "2024-25/bp1/download/bp1_2024-25.pdf")),
    row("2025-26", "budget", "2025-26", "2025-03-25", paste0(a, "2025-26/bp1/download/bp1_2025-26.pdf")),
    row("2026-27", "budget", "2026-27", "2026-05-12", paste0(cur, "bp1/download/bp1_2026-27.pdf")),
    row("myefo-2017-18", "myefo", "2017-18", "2017-12-18", paste0(a, "2017-18/myefo/MYEFO_2017-18.pdf")),
    row("myefo-2018-19", "myefo", "2018-19", "2018-12-17", paste0(a, "2018-19/myefo/myefo_2018-19.pdf")),
    row("myefo-2019-20", "myefo", "2019-20", "2019-12-16", paste0(a, "2019-20/myefo/download/MYEFO_2019-20.pdf")),
    row("myefo-2020-21", "myefo", "2020-21", "2020-12-17", paste0(a, "2020-21/myefo/download/myefo-2020-21.pdf")),
    row("myefo-2021-22", "myefo", "2021-22", "2021-12-16", paste0(a, "2021-22/myefo/download/myefo-2021-22.pdf")),
    row("myefo-2023-24", "myefo", "2023-24", "2023-12-13", paste0(a, "2023-24/myefo/download/myefo2023-24.pdf")),
    row("myefo-2024-25", "myefo", "2024-25", "2024-12-18", paste0(a, "2024-25/myefo/download/myefo2024-25.pdf")),
    row("myefo-2025-26", "myefo", "2025-26", "2025-12-17", paste0(a, "2025-26/myefo/download/myefo-2025-26.pdf")),
    row("myefo-2026-27", "myefo", "2026-27", "2026-12-11", paste0(cur, "myefo/download/myefo-2026-27.pdf")),
    row("fbo-2017-18", "fbo", "2017-18", "2018-09-25", paste0(a, "2017-18/fbo/FBO_2017-18_Combined.pdf")),
    row("fbo-2018-19", "fbo", "2018-19", "2019-09-19", paste0(a, "2018-19/fbo/FBO_2018-19_web.pdf")),
    row("fbo-2019-20", "fbo", "2019-20", "2020-09-25", paste0(a, "2019-20/fbo/download/06_appendix_b.docx")),
    row("fbo-2020-21", "fbo", "2020-21", "2021-09-30", paste0(a, "2020-21/fbo/download/06_appendix_b.docx")),
    row("fbo-2021-22", "fbo", "2021-22", "2022-09-28", paste0(a, "2021-22/fbo/download/06_appendix_b.docx")),
    row("fbo-2022-23", "fbo", "2022-23", "2023-09-22", paste0(a, "2022-23-october/fbo/download/06_appendix_b.docx")),
    row("fbo-2023-24", "fbo", "2023-24", "2024-09-30", paste0(a, "2023-24/fbo/download/06_appendix_b.docx")),
    row("fbo-2024-25", "fbo", "2024-25", "2025-09-29", paste0(a, "2024-25/fbo/download/06_appendix_b.docx")),
    row("fbo-2025-26", "fbo", "2025-26", "2026-09-28", paste0(a, "2025-26/fbo/download/06_appendix_b.docx"))
  )
  r$label <- ab_edition_label(r$edition, r$type, r$year)
  r
}

#' Human-readable edition labels
#' @noRd
ab_edition_label <- function(edition, type, year) {
  lab <- ifelse(type == "budget", paste("Budget", year),
    ifelse(type == "myefo", paste("MYEFO", year),
      paste("Final Budget Outcome", year)
    )
  )
  oct <- grepl("-oct$", edition)
  lab[oct] <- paste(lab[oct], "(October)")
  lab[type == "budget" & year == "2022-23" & !oct] <- "Budget 2022-23 (March)"
  lab
}

#' First financial year an edition reports as an estimate
#'
#' A budget estimates the year then under way (an October budget, which
#' follows that year's outcome, starts at its own year); a MYEFO
#' estimates its own year; a Final Budget Outcome has no estimates.
#' @noRd
ab_edition_first_estimate <- function(edition, type, year) {
  y <- ab_fy_start(year)
  late <- edition %in% c("2020-21", "2022-23-oct") | grepl("-oct$", edition)
  ab_fy_label(ifelse(type == "budget", ifelse(late, y, y - 1L),
    ifelse(type == "myefo", y, y + 1L)
  ))
}

#' The documents to read: the registry plus newer editions found online
#'
#' Treasury names new documents in a fixed pattern on budget.gov.au, so
#' a Budget, MYEFO or Final Budget Outcome released after this version
#' of ausbudget is found by trying the next years' names. Its release
#' date is taken as the day it was found.
#' @noRd
ab_doc_pool <- function(discover = TRUE) {
  r <- ab_doc_registry()
  if (!isTRUE(discover)) {
    return(r)
  }
  cur <- "https://budget.gov.au/content/"
  pattern <- c(
    budget = "bp1/download/bp1_%s.pdf",
    myefo = "myefo/download/myefo-%s.pdf",
    fbo = "fbo/download/00_fbo_%s.pdf"
  )
  now <- as.integer(format(Sys.Date(), "%Y"))
  for (type in names(pattern)) {
    last <- max(ab_fy_start(r$year[r$type == type]))
    for (y in seq.int(last + 1L, length.out = max(0L, now - last))) {
      fy <- ab_fy_label(y)
      url <- paste0(cur, sprintf(pattern[[type]], fy))
      if (!ab_url_exists(url)) next
      id <- if (type == "budget") fy else paste0(type, "-", fy)
      new <- data.frame(
        edition = id, type = type, year = fy,
        released = Sys.Date(), url = url,
        stringsAsFactors = FALSE
      )
      new$label <- ab_edition_label(id, type, fy)
      r <- rbind(r, new)
    }
  }
  r
}

#' Whether a URL serves a document
#'
#' budget.gov.au answers a missing file with HTTP 200 and its "not
#' found" web page, so the content type must not be HTML.
#' @noRd
ab_url_exists <- function(url) {
  req <- httr2::req_method(ab_request(url, timeout = 30), "HEAD")
  resp <- tryCatch(httr2::req_perform(req), error = function(e) NULL)
  if (is.null(resp) || httr2::resp_status(resp) != 200L) {
    return(FALSE)
  }
  type <- httr2::resp_header(resp, "content-type") %||% ""
  !grepl("html", type, ignore.case = TRUE)
}

#' Download an edition's document, falling back to the archive
#'
#' The current year's documents sit under budget.gov.au/content/ and
#' move to archive.budget.gov.au/<year>/ when the next budget is
#' delivered, so a URL that has gone is retried at its archive address.
#' @noRd
ab_doc_fetch <- function(row, cache = TRUE) {
  url <- row$url
  tryCatch(
    ab_download(url, version = "", cache = cache),
    ab_unavailable = function(e) {
      if (!grepl("^https://budget\\.gov\\.au/content/", url)) stop(e)
      folder <- if (grepl("-oct$", row$edition)) paste0(row$year, "-october") else row$year
      alt <- sub(
        "^https://budget\\.gov\\.au/content/",
        paste0("https://archive.budget.gov.au/", folder, "/"), url
      )
      ab_download(alt, version = "", cache = cache)
    }
  )
}

#' Read every captioned table in a Word or PDF budget document
#'
#' @return A list of tables, each a list with `key` (a group key such as
#'   "E" or "10", or a block number for documents that number tables
#'   within each statement), `number`, `caption`, and either `cells` (a
#'   character matrix, Word) or `lines` (the text lines, PDF).
#' @noRd
ab_doc_tables <- function(path) {
  if (grepl("\\.docx$", path, ignore.case = TRUE)) {
    ab_docx_tables(path)
  } else {
    ab_pdf_tables(path)
  }
}

# A table caption: "Table E.1: ...", "Table B1: ...", "Table 10.3: ..."
# or, in older documents that number tables within each statement,
# "Table 1: ...". A few captions leave out the colon ("Table 1.1 Major
# economic parameters", MYEFO 2026-27); a sentence that starts with a
# table's number goes on in lower case.
ab_caption_re <- "^\\s*Table\\s+(?:([A-Z])\\.?|(\\d+)\\.)?(\\d+)(?:\\s*:\\s*|\\s+(?=[A-Z]))(.*)$"

#' Give every caption its colon
#' @noRd
ab_caption_colon <- function(x) {
  sub("^(\\s*Table\\s+[A-Z]?[.0-9]*\\d)\\s+(?=[A-Z])", "\\1: ", x, perl = TRUE)
}

#' Assign group keys to a sequence of captions
#'
#' Captions with a prefix ("E.1") use it. Unprefixed captions start a
#' new block whenever the numbering goes back, which is how a new
#' statement begins in older documents.
#' @noRd
ab_caption_keys <- function(prefix, number, continued) {
  key <- character(length(number))
  block <- 0L
  last <- Inf
  for (i in seq_along(number)) {
    if (!is.na(prefix[i]) && nzchar(prefix[i])) {
      key[i] <- prefix[i]
    } else {
      if (!continued[i] && number[i] <= last) block <- block + 1L
      key[i] <- paste0("block", block)
    }
    last <- number[i]
  }
  key
}

#' @noRd
ab_docx_tables <- function(path) {
  if (!requireNamespace("xml2", quietly = TRUE)) {
    cli::cli_abort("Reading Word documents needs {.pkg xml2}.")
  }
  exdir <- file.path(tempdir(), "ausbudget-docx", ab_digest(path))
  dir.create(exdir, recursive = TRUE, showWarnings = FALSE)
  utils::unzip(path, files = "word/document.xml", exdir = exdir)
  doc <- xml2::read_xml(file.path(exdir, "word", "document.xml"))
  ns <- xml2::xml_ns(doc)

  # Word keeps minus signs and the dash in "2024-25" as separate
  # non-breaking hyphen elements, which plain text extraction drops.
  ptext <- function(p) {
    nodes <- xml2::xml_find_all(
      p, ".//w:t | .//w:noBreakHyphen | .//w:tab | .//w:sym", ns
    )
    nm <- xml2::xml_name(nodes)
    txt <- xml2::xml_text(nodes)
    txt[nm == "noBreakHyphen"] <- "-"
    txt[nm == "tab"] <- " "
    sym <- nm == "sym"
    if (any(sym)) {
      code <- strtoi(xml2::xml_attr(nodes[sym], "char"), 16L)
      txt[sym] <- vapply(code %% 0xF000L, intToUtf8, character(1))
    }
    gsub("\u00a0", " ", paste(txt, collapse = ""))
  }
  cell_row <- function(r) {
    tcs <- xml2::xml_find_all(r, "./w:tc", ns)
    unlist(lapply(tcs, function(tc) {
      paras <- xml2::xml_find_all(tc, ".//w:p", ns)
      txt <- trimws(paste(vapply(paras, ptext, character(1)), collapse = " "))
      span <- xml2::xml_attr(xml2::xml_find_first(tc, "./w:tcPr/w:gridSpan", ns), "val")
      n <- if (is.na(span)) 1L else as.integer(span)
      c(txt, rep("", n - 1L))
    }))
  }

  body <- xml2::xml_children(xml2::xml_find_first(doc, "//w:body", ns))
  out <- list()
  caption <- NA_character_
  for (node in body) {
    nm <- xml2::xml_name(node)
    if (nm == "p") {
      t <- trimws(ptext(node))
      if (grepl(ab_caption_re, t, perl = TRUE)) caption <- ab_caption_colon(t)
    } else if (nm == "tbl" && !is.na(caption)) {
      rows <- lapply(xml2::xml_find_all(node, "./w:tr", ns), cell_row)
      w <- max(lengths(rows), 1L)
      cells <- do.call(rbind, lapply(rows, function(r) c(r, rep("", w - length(r)))))
      out[[length(out) + 1L]] <- list(caption = caption, cells = cells)
      caption <- NA_character_
    }
  }
  ab_group_tables(out)
}

#' @noRd
ab_pdf_tables <- function(path) {
  if (!requireNamespace("pdftools", quietly = TRUE)) {
    cli::cli_abort("Reading PDF documents needs {.pkg pdftools}.")
  }
  pages <- pdftools::pdf_text(path)
  ab_lines_tables(unlist(strsplit(pages, "\n", fixed = TRUE), use.names = FALSE))
}

#' Captioned tables in the text lines of a PDF
#' @noRd
ab_lines_tables <- function(lines) {
  lines <- gsub("\u2013|\u2212", "-", lines)
  lines <- gsub("\u00a0", " ", lines)
  is_cap <- grepl(ab_caption_re, lines, perl = TRUE)
  # Contents pages list the same captions with dot leaders and a page
  # number; they are not tables.
  leader <- grepl("\\.{5,}\\s*\\d+\\s*$", lines)
  after <- function(k) c(leader, rep(FALSE, k))[-seq_len(k)]
  toc <- is_cap & (leader | after(1L) | after(2L))
  starts <- which(is_cap & !toc)
  out <- vector("list", length(starts))
  for (j in seq_along(starts)) {
    i <- starts[j]
    end <- if (j < length(starts)) starts[j + 1L] - 1L else length(lines)
    cap <- ab_caption_colon(trimws(lines[i]))
    # Long captions wrap onto up to three lines that start at the margin;
    # the table header that follows is indented.
    body <- i + 1L
    marker <- "^\\s*(\\([a-z]\\)\\s*)+$"
    continues <- function(x) {
      grepl(marker, x) || (grepl("^\\S", x) && !grepl("^\\d{4}\\s*-", x))
    }
    while (body <= end && body <= i + 4L && continues(lines[body])) {
      if (!grepl(marker, lines[body])) cap <- paste(cap, trimws(lines[body]))
      body <- body + 1L
    }
    out[[j]] <- list(caption = cap, lines = lines[seq.int(body, max(body, end))])
  }
  ab_group_tables(out)
}

#' Merge continued parts and assign keys
#' @noRd
ab_group_tables <- function(parts) {
  if (!length(parts)) {
    return(list())
  }
  caps <- vapply(parts, `[[`, character(1), "caption")
  m <- regmatches(caps, regexec(ab_caption_re, caps, perl = TRUE))
  prefix <- paste0(vapply(m, `[`, character(1), 2L), vapply(m, `[`, character(1), 3L))
  number <- as.integer(vapply(m, `[`, character(1), 4L))
  continued <- grepl("continued", caps, ignore.case = TRUE)
  key <- ab_caption_keys(prefix, number, continued)
  id <- paste(key, number)
  out <- list()
  for (i in seq_along(parts)) {
    k <- id[i]
    p <- parts[[i]]
    if (is.null(out[[k]])) {
      out[[k]] <- list(
        key = key[i], number = number[i],
        caption = sub("\\s*\\(continued\\)", "", caps[i]),
        cells = p$cells, lines = p$lines
      )
    } else if (!is.null(p$cells)) {
      a <- out[[k]]$cells
      b <- p$cells
      w <- max(ncol(a), ncol(b))
      pad <- function(x) cbind(x, matrix("", nrow(x), w - ncol(x)))
      out[[k]]$cells <- rbind(pad(a), pad(b))
    } else {
      out[[k]]$lines <- c(out[[k]]$lines, p$lines)
    }
  }
  unname(out)
}

#' Turn a document table into the structure the historical parser reads
#'
#' Word tables go through the same matrix parser as the data.gov.au
#' CSV files. PDF tables keep the lines that start with a financial year
#' and split them on white space: each historical table has one number
#' per column and no text in the body.
#' @noRd
ab_doc_hist_parsed <- function(tab, file) {
  if (!is.null(tab$cells)) {
    p <- ab_parse_hist_matrix(tab$cells, file)
    p$header <- tolower(paste(tab$caption, p$header))
    return(p)
  }
  ln <- tab$lines
  yr_re <- "^\\s*(\\d{4})\\s*-\\s*(\\d{2})(?:\\s*\\([a-z]\\))*\\s+(.*\\S)\\s*$"
  hit <- grepl(yr_re, ln, perl = TRUE)
  if (!any(hit)) {
    cli::cli_abort("No financial-year rows in {.val {tab$caption}}.",
      class = "ab_layout_changed"
    )
  }
  mm <- regmatches(ln[hit], regexec(yr_re, ln[hit], perl = TRUE))
  year <- vapply(mm, function(x) paste0(x[2], "-", x[3]), character(1))
  rest <- vapply(mm, `[`, character(1), 4L)
  rest <- gsub("\\([a-z]\\)", "", rest)
  tok <- strsplit(trimws(rest), "\\s+")
  n <- lengths(tok)
  width <- as.integer(names(which.max(table(n))))
  keep <- n == width & !duplicated(year)
  vals <- do.call(rbind, tok[keep])
  first <- which(hit)[1L]
  list(
    year = year[keep],
    values = vals,
    header = tolower(paste(c(tab$caption, ln[seq_len(first - 1L)]), collapse = " ")),
    file = file
  )
}

#' Find the historical tables in a parsed document
#'
#' @return A named list of parsed tables, names being the registry keys
#'   ("cash", "net_debt", ...). Tables are matched by caption, not by
#'   position.
#' @noRd
ab_doc_hist <- function(tables, file) {
  if (!length(tables)) {
    return(list())
  }
  caps <- vapply(tables, `[[`, character(1), "caption")
  keys <- vapply(tables, `[[`, character(1), "key")
  anchor <- grepl("net Future Fund earnings and underlying cash balance", caps,
    ignore.case = TRUE
  )
  if (!any(anchor)) {
    return(list())
  }
  # The historical set is the group whose first table is the cash table.
  key <- keys[anchor][length(keys[anchor])]
  in_set <- keys == key
  reg <- ab_table_registry()
  out <- list()
  for (k in names(reg)) {
    hit <- which(in_set & grepl(reg[[k]]$title_re, caps, ignore.case = TRUE, perl = TRUE))
    if (!length(hit)) next
    out[[k]] <- tryCatch(
      ab_doc_hist_parsed(tables[[hit[1L]]], file),
      ab_layout_changed = function(e) NULL,
      error = function(e) NULL
    )
  }
  out[!vapply(out, is.null, logical(1))]
}

#' The text of a PDF or Word document as one string
#' @noRd
ab_doc_text <- function(path) {
  txt <- if (grepl("\\.pdf$", path, ignore.case = TRUE)) {
    paste(pdftools::pdf_text(path), collapse = " ")
  } else {
    xml2::xml_text(xml2::read_xml(unz(path, "word/document.xml")))
  }
  gsub("\\s+", " ", gsub("\u2013|\u2011", "-", txt))
}

#' The year whose prices the per-person table is in
#'
#' Read from the notes to the historical tables: "the real levels per
#' capita are reported in 2011-12 dollars".
#' @noRd
ab_doc_price_year <- function(path) {
  m <- regmatches(
    txt <- ab_doc_text(path),
    # Word keeps a non-breaking hyphen as an element, not as text
    regexpr("real levels per capita are reported in \\d{4}-?\\d{2} dollars", txt)
  )
  if (!length(m)) {
    return(NA_character_)
  }
  sub("^.* in (\\d{4})-?(\\d{2}) dollars$", "\\1-\\2", m)
}

#' Licence of a budget.gov.au document
#'
#' Read from the copyright notice where the file carries one (the full
#' PDFs do; the Final Budget Outcome appendix extracts in Word do not).
#' Otherwise inferred from the release date: Treasury moved from
#' Creative Commons Attribution 3.0 Australia to 4.0 International with
#' the May 2024 Budget, which matches every notice read.
#' @noRd
ab_doc_licence <- function(path, released) {
  txt <- tryCatch(
    {
      if (grepl("\\.pdf$", path, ignore.case = TRUE)) {
        pages <- pdftools::pdf_text(path)
        paste(pages[seq_len(min(8L, length(pages)))], collapse = " ")
      } else {
        xml2::xml_text(xml2::read_xml(unz(path, "word/document.xml")))
      }
    },
    error = function(e) ""
  )
  txt <- gsub("\\s+", " ", txt)
  if (grepl("Creative Commons (BY )?Attribution 3\\.0 Australia", txt)) {
    return("Creative Commons Attribution 3.0 Australia")
  }
  if (grepl("Creative Commons Attribution 4\\.0 International", txt)) {
    return("Creative Commons Attribution 4.0 International")
  }
  if (as.Date(released) >= as.Date("2024-05-14")) {
    "Creative Commons Attribution 4.0 International"
  } else {
    "Creative Commons Attribution 3.0 Australia"
  }
}
