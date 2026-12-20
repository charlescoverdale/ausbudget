# Shared setup for the pkgdown articles (house chart style).
# Sourced by each .Rmd.orig; knitted by data-raw/precompute_articles.R.

library(ggplot2)

ink    <- "#1d2733"
muted  <- "#6b7684"
accent <- "#1f5c99"
warm   <- "#c4442f"
grid   <- "#e8ebef"
pale   <- "#c9d3de"

minus <- function(x) gsub("-", "\u2212", x)
wrap <- function(x, width = 92) paste(strwrap(x, width), collapse = "\n")
`%||%` <- function(x, y) if (is.null(x)) y else x
bn <- function(x, digits = 1) sprintf(paste0("%.", digits, "f"), x)
pct_lab <- function(x) minus(paste0(x, "%"))
aud_bn_lab <- function(x) minus(paste0(x, "bn"))
fy_axis <- function(every = 10) {
  function(x) ifelse(as.integer(substr(x, 1, 4)) %% every == 0, x, "")
}

theme_showcase <- function(base = 11) {
  theme_minimal(base_size = base, base_family = "Lato") +
    theme(
      plot.title = element_text(face = "bold", size = rel(1.35), colour = ink,
                                margin = margin(b = 4)),
      plot.subtitle = element_text(colour = muted, lineheight = 1.15,
                                   margin = margin(b = 14)),
      plot.caption = element_text(colour = muted, size = rel(0.75), hjust = 0,
                                  margin = margin(t = 12)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      axis.text = element_text(colour = muted),
      axis.title = element_text(colour = muted, size = rel(0.85)),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = grid, linewidth = 0.4),
      legend.position = "none",
      plot.background = element_rect(fill = "white", colour = NA),
      plot.margin = margin(18, 22, 14, 18)
    )
}

showcase_setup <- function(slug) {
  knitr::opts_chunk$set(
    collapse = TRUE, comment = "#>", fig.width = 8, fig.height = 4.6,
    fig.align = "center", fig.path = paste0("figures/", slug, "-"),
    dev = "ragg_png", dpi = 200, out.width = "100%",
    warning = FALSE, message = FALSE
  )
  knitr::knit_hooks$set(plot = function(x, options) {
    sprintf('\n<img src="%s" alt="%s" width="100%%" />\n', x,
            htmltools::htmlEscape(options$fig.alt %||% "", attribute = TRUE))
  })
  options(width = 80)
}
