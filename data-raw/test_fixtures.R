# Cut the test extracts out of the published files.
#
# Run from the package root:
#
#   Rscript data-raw/test_fixtures.R
#
# Each extract holds a few rows of a real file, exactly as published,
# picked because an earlier version of the package read them wrongly.
# Needs the files that data-raw/refresh.R leaves in the cache, and
# readxl and pdftools.

pkgload::load_all(".", quiet = TRUE)
ns <- asNamespace("ausbudget")
src <- ns$ab_bundle$sources
cache <- list.files(tools::R_user_dir("ausbudget", "cache"), full.names = TRUE)
cached <- function(url) {
  hit <- cache[startsWith(basename(cache), paste0(ns$ab_digest(url), "_"))]
  stopifnot(length(hit) > 0L)
  hit[which.max(file.mtime(hit))]
}
file_of <- function(source, edition) {
  cached(src$url[src$source == source & src$edition == edition])
}
out <- function(name) file.path("tests", "testthat", "fixtures", name)

# Line items, as bytes: an apostrophe saved as 0x90 (2015-16) and a
# footnote marker saved as the copyright sign (2025-26 Additional)
cut_bytes <- function(path, keep, name) {
  raw <- readBin(path, "raw", file.info(path)$size)
  ends <- which(raw == as.raw(0x0a))
  starts <- c(1L, ends[-length(ends)] + 1L)
  writeBin(unlist(Map(function(a, b) raw[a:b], starts[keep], ends[keep])), out(name))
}
lines_with <- function(path, byte, n) {
  raw <- readBin(path, "raw", file.info(path)$size)
  ends <- which(raw == as.raw(0x0a))
  head(unique(findInterval(which(raw == as.raw(byte)), ends, left.open = TRUE) + 1L), n)
}
p <- file_of("pbs", "2015-16 budget")
cut_bytes(p, c(1L, lines_with(p, 0x90, 2L), lines_with(p, 0x88, 1L)), "pbs_2015-16_bytes.csv")

# Line items kept in a workbook, which went through a Macintosh
# character set (2014-15): saved as UTF-8 text
m <- ns$ab_read_table_file(file_of("pbs", "2014-15 budget"))
head_row <- which(apply(m, 1L, function(r) any(tolower(trimws(r)) == "portfolio")))[1L]
odd <- vapply(c("\u00d5", "\u00d1", "\u00d0"), function(ch) {
  which(apply(m, 1L, function(r) any(grepl(ch, r, fixed = TRUE))))[1L]
}, integer(1))
save_matrix <- function(m, name) {
  con <- file(out(name), open = "wb")
  on.exit(close(con))
  utils::write.table(m, con,
    sep = ",", row.names = FALSE, col.names = FALSE,
    qmethod = "double", fileEncoding = "", eol = "\n"
  )
}
save_matrix(m[c(head_row, odd), ], "pbs_2014-15_mac.csv")

# Monthly statements: sheets as cells
sheet <- function(path, s, rows, cols) {
  x <- as.matrix(readxl::read_excel(path,
    sheet = s, col_names = FALSE,
    col_types = "text", .name_repair = "minimal"
  ))
  x[is.na(x)] <- ""
  x[seq_len(min(rows, nrow(x))), cols[cols <= ncol(x)], drop = FALSE]
}
save_matrix(
  sheet(file_of("monthly", "taxation"), "2011-12", 14L, 1:4),
  "mfs_taxation_2011-12.csv"
)
save_matrix(
  sheet(file_of("monthly", "aggregates (profile)"), "2022-23", 9L, 1:14),
  "mfs_profile_2022-23.csv"
)

# Forecast tables from the PDFs, as text
excerpt <- function(edition, caption, n, name) {
  d <- ns$ab_doc_registry()
  txt <- pdftools::pdf_text(cached(d$url[d$edition == edition]))
  ln <- unlist(strsplit(txt, "\n", fixed = TRUE))
  i <- which(grepl(caption, ln) & !grepl("\\.{5}", ln))[1L]
  writeLines(enc2utf8(ln[seq.int(i, length.out = n)]), out(name), useBytes = TRUE)
}
excerpt("myefo-2026-27", "^\\s*Table 1\\.1 Major economic parameters", 14L, "myefo_2026-27_excerpt.txt")
excerpt("myefo-2019-20", "^\\s*Table 1\\.2: Major economic parameters", 13L, "myefo_2019-20_excerpt.txt")
