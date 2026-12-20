# Refresh the data bundled in ausbudget from data.gov.au.
#
# Run from the package root:
#
#   Rscript data-raw/refresh.R
#
# Downloads the Budget Paper No. 1 historical tables of every budget,
# the Monthly Financial Statements and the Portfolio Budget Statements
# line items, and rewrites R/sysdata.rda only when the data changed.
# New budgets and Additional Estimates releases are found on
# data.gov.au automatically. Prints one line per change, or "no
# change".
#
# The refresh refuses to write a bundle that has lost data that the
# current one holds (a budget, statement or release), since that
# usually means data.gov.au was only partly available. It then exits
# with status 1 and leaves R/sysdata.rda untouched.
#
# Needs pkgload, httr2, jsonlite and readxl.

pkgload::load_all(".", quiet = TRUE)
ns <- asNamespace("ausbudget")
old <- get0("ab_bundle", envir = ns, inherits = FALSE)
new <- ns$ab_build_data(cache = TRUE)
changes <- ns$ab_bundle_diff(old, new)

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
