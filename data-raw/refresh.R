# Refresh the data bundled in ausbudget from data.gov.au and budget.gov.au.
#
# Run from the package root:
#
#   Rscript data-raw/refresh.R
#
# Downloads the Budget Paper No. 1 historical tables of every budget,
# the Monthly Financial Statements and the Portfolio Budget Statements
# line items from data.gov.au, and every Budget, MYEFO and Final Budget
# Outcome document from budget.gov.au (historical tables and economic
# forecasts), and rewrites R/sysdata.rda only when the data changed.
# New budgets, MYEFOs, Final Budget Outcomes and Additional Estimates
# releases are found automatically. Published documents are cached
# for good, so a nightly run downloads only what is new. Prints one line per change, or "no
# change".
#
# If data.gov.au cannot be reached, the parts that come from it are
# kept as bundled (with a warning) and the rest is refreshed. The
# refresh refuses to write a bundle that has lost data that the current
# one holds (a budget, edition, statement or release); it then exits
# with status 1 and leaves R/sysdata.rda untouched.
#
# Needs pkgload, httr2, jsonlite, readxl, xml2 and pdftools.

pkgload::load_all(".", quiet = TRUE)
ns <- asNamespace("ausbudget")
old <- get0("ab_bundle", envir = ns, inherits = FALSE)
new <- ns$ab_build_data(cache = TRUE, old = old)
changes <- ns$ab_bundle_diff(old, new)

# A table skipped because its caption or layout changed
gaps <- ns$ab_bundle_gaps(new)
if (length(gaps)) {
  cat("ausbudget data: tables an edition should have, but not held:\n",
      paste0("- ", gaps, "\n"), sep = "")
}

if (length(changes) == 0L) {
  cat("ausbudget data: no change\n")
  quit(save = "no", status = 0L)
}
lost <- grep(": removed$", changes, value = TRUE)
if (length(lost)) {
  cat("ausbudget data: refresh refused, data would be lost:\n",
      paste0("- ", lost, "\n"), sep = "")
  quit(save = "no", status = 1L)
}

ab_bundle <- new
save(ab_bundle, file = file.path("R", "sysdata.rda"), compress = "xz",
     version = 3)
cat("ausbudget data refreshed (", format(new$built), "):\n",
    paste0("- ", changes, "\n"), sep = "")
