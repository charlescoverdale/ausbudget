# Read the cached source files again after a change to a parser.
#
# Run from the package root:
#
#   Rscript data-raw/reparse.R
#
# data-raw/refresh.R does this too, but it asks data.gov.au for each
# dataset first, and that site is sometimes down for days. This script
# needs only the files that earlier refreshes left in the cache
# (tools::R_user_dir("ausbudget", "cache")), found by the addresses in
# the bundle's own list of sources. It keeps the bundle's refresh date,
# since no publisher was asked for anything new, and stops if a file is
# missing. The Budget Paper No. 1 CSV files are not read again.
#
# Needs pkgload, readxl, xml2 and pdftools.

pkgload::load_all(".", quiet = TRUE)
ns <- asNamespace("ausbudget")
old <- ns$ab_bundle
cache <- list.files(tools::R_user_dir("ausbudget", "cache"), full.names = TRUE)
cached <- function(url) {
  hit <- cache[startsWith(basename(cache), paste0(ns$ab_digest(url), "_"))]
  if (!length(hit)) stop("Not in the cache: ", url)
  hit[which.max(file.mtime(hit))]
}
bind <- function(x) {
  out <- do.call(rbind, unname(x))
  rownames(out) <- NULL
  out
}
new <- old
src <- old$sources

# Portfolio Budget Statements line items
new$pbs <- bind(lapply(which(src$source == "pbs"), function(i) {
  id <- strsplit(src$edition[i], " ")[[1L]]
  ns$ab_parse_pbs(ns$ab_read_table_file(cached(src$url[i])), budget = id[1L], stage = id[2L])
}))

# Monthly Financial Statements
new$mfs <- ns$ab_correct_profiles(bind(lapply(which(src$source == "monthly"), function(i) {
  st <- sub(" \\(profile\\)$", "", src$edition[i])
  d <- ns$ab_read_monthly(cached(src$url[i]), st)
  cbind(statement = st, profile = grepl("profile", src$edition[i]), d, stringsAsFactors = FALSE)
})))

# Budget, MYEFO and Final Budget Outcome documents
docs <- ns$ab_doc_registry()
docs <- docs[match(old$editions$edition, docs$edition), ]
docs$first_estimate <- old$editions$first_estimate
new$editions$prices <- NA_character_
econ <- stat <- list()
for (i in seq_len(nrow(docs))) {
  d <- docs[i, ]
  message(d$label)
  path <- cached(d$url)
  new$editions$prices[i] <- ns$ab_doc_price_year(path)
  tabs <- ns$ab_doc_tables(path)
  held <- old$hist[old$hist$edition == d$edition, ]
  found <- ns$ab_doc_hist(tabs, basename(d$url))
  for (k in intersect(names(found), unique(held$table))) {
    x <- ns$ab_hist_long(found[[k]], ns$ab_match_table(k), d$edition, d$first_estimate)
    m <- match(
      paste(x$sector, x$series, x$unit, x$year),
      with(held[held$table == k, ], paste(sector, series, unit, year))
    )
    y <- held$value[held$table == k][m]
    # the CSV files carry more decimals than the documents
    if (any(abs(x$value - y) > 1, na.rm = TRUE) || any(is.na(x$value) != is.na(y))) {
      warning(d$label, ": table ", k, " differs from the bundle", call. = FALSE)
    }
  }
  if (d$type == "fbo") next
  econ[[i]] <- ns$ab_doc_econ(tabs, d$edition, d$type, d$year, d$first_estimate)
  stat[[i]] <- ns$ab_doc_statements(tabs, d$edition)
  j <- which(src$source == "economy" & src$edition == d$edition)
  new$sources$latest[j] <- max(econ[[i]]$year)
}
new$economy <- bind(econ)
new$statements <- bind(stat)

gaps <- ns$ab_bundle_gaps(new)
if (length(gaps)) cat("Not held:", paste0("- ", gaps), sep = "\n")

changes <- ns$ab_bundle_diff(old, new)
cat(if (length(changes)) paste0("- ", changes, "\n") else "no change\n", sep = "")
if (length(changes)) {
  ab_bundle <- new
  save(ab_bundle, file = file.path("R", "sysdata.rda"), compress = "xz", version = 3)
}
