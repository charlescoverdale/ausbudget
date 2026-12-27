# Knit the pkgdown articles and the README from their sources.
#
# The articles use the Lato font and ragg, which the CI runners lack,
# so they are knitted here and the figures committed. Run from the
# package root after installing the current version (they read the
# bundled data, so no internet is needed):
#
#   Rscript -e 'devtools::install(quick = TRUE, upgrade = FALSE)'
#   Rscript data-raw/precompute_articles.R
#
# Needs ggplot2, ragg, htmltools and the Lato font.

origs <- list.files("vignettes/articles", pattern = "\\.Rmd\\.orig$",
                    full.names = TRUE)
for (orig in origs) {
  withr::with_dir(dirname(orig), {
    unlink(list.files("figures", pattern = paste0("^", sub("\\.Rmd\\.orig$", "", basename(orig)), "-"),
                      full.names = TRUE))
    knitr::knit(basename(orig), sub("\\.orig$", "", basename(orig)))
  })
}

# The README leads with the forecast-vintages chart from the showcase.
file.copy("vignettes/articles/figures/budget-vintages-1.png",
          "man/figures/README-hero.png", overwrite = TRUE)

# GitHub shows README.md as it is, so the knitted text is all it needs.
md <- tempfile(fileext = ".md")
knitr::knit("README.Rmd", md, quiet = TRUE, envir = new.env())
txt <- readLines(md, encoding = "UTF-8")
end <- which(txt == "---")[2L]
txt <- txt[-seq_len(end)]
while (!nzchar(txt[1L])) txt <- txt[-1L]
writeLines(txt, "README.md", useBytes = TRUE)
