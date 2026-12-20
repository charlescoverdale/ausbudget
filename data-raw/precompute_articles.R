# Knit the pkgdown showcase article from its .Rmd.orig source.
#
# The article downloads from data.gov.au, so it is precomputed here and
# never built on CRAN or in CI. Run from the package root after
# installing the current version:
#
#   Rscript -e 'devtools::install(quick = TRUE, upgrade = FALSE)'
#   Rscript data-raw/precompute_articles.R
#
# Needs ggplot2, ragg, htmltools and the Lato font.

options(ausbudget.cache_dir = file.path(tempdir(), "ausbudget-articles"))
origs <- list.files("vignettes/articles", pattern = "\\.Rmd\\.orig$",
                    full.names = TRUE)
for (orig in origs) {
  withr::with_dir(dirname(orig), {
    unlink(list.files("figures", pattern = paste0("^", sub("\\.Rmd\\.orig$", "", basename(orig)), "-"),
                      full.names = TRUE))
    knitr::knit(basename(orig), sub("\\.orig$", "", basename(orig)))
  })
}
