# Tables from the budget statements (Budget Paper No. 1, MYEFO Part 3):
# the reconciliation of the underlying cash balance, receipts by head of
# revenue and expenses by function. Parsing is maintainer use; the
# exported functions read the bundle.

# Parsing (maintainer use) -------------------------------------------------

#' Split a PDF table into its year columns and rows
#'
#' @param lines Text lines of one table, as from `ab_doc_tables()`.
#' @return A list with `years` (the financial years heading the figure
#'   columns) and `rows`, a data frame with `label`, `indent` (leading
#'   spaces) and `figs` (a list of figure strings, empty for a heading).
#'   `NULL` when no year header is found.
#' @noRd
ab_doc_rows <- function(lines) {
  yr_re <- "\\b(\\d{4})-(\\d{2})\\b"
  nyr <- lengths(regmatches(lines, gregexpr(yr_re, lines)))
  yline <- which(nyr >= 2L)[1L]
  if (is.na(yline)) {
    return(NULL)
  }
  years <- regmatches(lines[yline], gregexpr(yr_re, lines[yline]))[[1L]]
  # A table that runs onto the next page repeats its year header there.
  same <- vapply(regmatches(lines, gregexpr(yr_re, lines)), identical, logical(1), years)
  heads <- which(same)
  # Each part ends at its first footnote, source or note line.
  end_re <- "^\\s*(\\(?[a-z]\\)\\s|\\*\\s*Data|Source|Note[s:]|Page \\d)"
  body <- character(0)
  for (h in seq_along(heads)) {
    last <- if (h < length(heads)) heads[h + 1L] - 1L else length(lines)
    if (last <= heads[h]) next
    part <- lines[seq.int(heads[h] + 1L, last)]
    stop_at <- grep(end_re, part)[1L]
    if (!is.na(stop_at)) part <- part[seq_len(stop_at - 1L)]
    body <- c(body, part)
  }
  body <- body[nzchar(trimws(body)) & !grepl("^\\s*(\\$m|%)(\\s+(\\$m|%))*\\s*$", body)]
  body <- gsub("\u2013|\u2212", "-", body)
  indent <- nchar(body) - nchar(sub("^\\s+", "", body))
  txt <- trimws(body)
  fig_re <- "(?<!\\S)(?:-?\\d[\\d,]*(?:\\.\\d+)?|\\*|na|\\.\\.|-)(?!\\S)"
  cut <- regexpr("\\s{2,}(?=(?:-?\\d|\\*|na\\b|\\.\\.|-(?:\\s|$)))", txt, perl = TRUE)
  # A line that is all figures (a label wrapped onto the line above)
  all_figs <- grepl(paste0("^(", fig_re, "\\s*)+$"), txt, perl = TRUE)
  label <- ifelse(cut > 0L, substr(txt, 1L, cut - 1L), ifelse(all_figs, "", txt))
  rest <- ifelse(cut > 0L, substr(txt, cut, nchar(txt)), ifelse(all_figs, txt, ""))
  figs <- regmatches(rest, gregexpr(fig_re, rest, perl = TRUE))
  left <- trimws(gsub(fig_re, "", rest, perl = TRUE))
  # Figures followed by text are not a row of this table.
  bad <- nzchar(left)
  figs[bad] <- list(character(0))
  label[bad] <- txt[bad]
  label <- trimws(gsub("\\s*(\\([a-z]\\))+\\s*$|(\\([a-z]\\))+(?=\\s|$)", "", label, perl = TRUE))
  list(
    years = years,
    rows = data.frame(
      label = label, indent = indent, figs = I(figs),
      stringsAsFactors = FALSE
    )
  )
}

#' Read table figures: "1,234", "-5.2", "-" (nil), "*", "na" or ".."
#' @noRd
ab_parse_figure <- function(x) {
  x <- trimws(x)
  out <- suppressWarnings(as.numeric(gsub(",", "", x)))
  out[x == "-"] <- 0
  out
}

#' Name a row label: lower case, letters only, so "Incom e taxation"
#' and "Income taxation" match
#' @noRd
ab_label_key <- function(x) {
  tolower(gsub("[^A-Za-z]", "", x))
}

#' Parse the reconciliation of underlying cash balance estimates
#'
#' Reads the last stage of the table: from the previous edition's
#' estimate of the underlying cash balance, through the effect of policy
#' decisions and of parameter and other variations, to this edition's.
#' Budgets that follow a PEFO and a MYEFO show both stages; the earlier
#' one is the MYEFO's own reconciliation.
#' @return A data frame, or `NULL` with a warning.
#' @noRd
ab_parse_recon <- function(tab, edition) {
  p <- ab_doc_rows(tab$lines)
  if (is.null(p)) {
    return(NULL)
  }
  r <- p$rows
  ny <- length(p$years)
  out <- list()
  pending <- ""
  context <- NA_character_
  from <- NA_character_
  start <- NULL
  stage <- 0L
  row <- function(series, figs) {
    v <- ab_parse_figure(figs[seq_len(min(ny, length(figs)))])
    v <- c(v, rep(NA_real_, ny - length(v)))
    data.frame(
      stage = stage, from = from, series = series, year = p$years, value = v,
      stringsAsFactors = FALSE
    )
  }
  for (i in seq_len(nrow(r))) {
    lab <- trimws(paste(pending, r$label[i]))
    figs <- r$figs[[i]]
    if (!length(figs)) {
      if (grepl("^Memorandum", lab)) break
      # the second line of a wrapped heading ("Effect of parameter and other
      # / variations"): the heading has already set the context
      if (!nzchar(pending) && !is.na(context) && grepl("^[a-z]", r$label[i])) next
      if (grepl("^Changes from .+ to \\S", lab)) {
        stage <- stage + 1L
        from <- trimws(sub("^Changes from (.+?) to .*$", "\\1", lab))
        if (!is.null(start)) {
          out[[length(out) + 1L]] <- row("start_balance", start)
        }
        pending <- ""
        context <- NA_character_
      } else if (grepl("^Effect of policy decisions", lab)) {
        context <- "policy"
        pending <- ""
      } else if (grepl("^Effect of parameter", lab)) {
        context <- "parameter"
        pending <- ""
      } else {
        pending <- lab
      }
      next
    }
    pending <- ""
    key <- ab_label_key(lab)
    if (grepl("^Per cent of GDP", lab)) next
    series <- NULL
    if (grepl("underlyingcash(cash)?balance$", key) && !grepl("^total|impact", key)) {
      if (stage > 0L) series <- "end_balance"
      start <- figs
    } else if (grepl("^(effectof|total)policy", key)) {
      series <- "policy_total"
    } else if (grepl("^(effectof|total)parameter", key)) {
      series <- "parameter_total"
    } else if (grepl("^totalvariations", key)) {
      series <- "total_variations"
    } else if (!is.na(context) && key %in% c("receipts", "payments")) {
      series <- paste0(context, "_", key)
    } else if (!is.na(context) && grepl("futurefund", key)) {
      series <- paste0(context, "_net_future_fund_earnings")
    }
    if (!is.null(series)) out[[length(out) + 1L]] <- row(series, figs)
  }
  if (!length(out) || stage == 0L) {
    cli::cli_warn("Could not read {.val {tab$caption}} in {edition}.")
    return(NULL)
  }
  d <- do.call(rbind, out)
  d <- d[d$stage == stage, , drop = FALSE]
  d$stage <- NULL
  d$edition <- edition
  d
}

#' Standard names for the heads of revenue
#' @noRd
ab_receipt_series <- function(label, group) {
  key <- ab_label_key(label)
  map <- c(
    grossincometaxwithholding = "gross_income_tax_withholding",
    grossotherindividuals = "gross_other_individuals",
    grossotherindividualsandtrusts = "gross_other_individuals",
    lessrefunds = "individuals_refunds",
    totalindividualsandotherwithholdingtax = "individuals_total",
    totalindividualsandotherwithholdingtaxes = "individuals_total",
    fringebenefitstax = "fringe_benefits_tax",
    companytax = "company_tax",
    superannuationfundtaxes = "superannuation_fund_taxes",
    petroleumresourcerenttax = "petroleum_resource_rent_tax",
    incometaxationreceipts = "income_taxation",
    goodsandservicestax = "gst",
    wineequalisationtax = "wine_equalisation_tax",
    luxurycartax = "luxury_car_tax",
    petrol = "excise_petrol", diesel = "excise_diesel",
    otherfuelproducts = "excise_other_fuel",
    tobacco = "excise_tobacco", beer = "excise_beer",
    spirits = "excise_spirits",
    otheralcoholicbeverages = "excise_other_alcohol",
    othercustomsduty = "other_customs_duty",
    textilesclothingandfootwear = "textiles_clothing_and_footwear",
    passengermotorvehicles = "passenger_motor_vehicles",
    otherimports = "other_imports",
    medicarelevy = "medicare_levy",
    lessrefundsanddrawbacks = "excise_refunds",
    totalexciseandcustomsduty = "excise_customs_total",
    majorbanklevy = "major_bank_levy",
    agriculturallevies = "agricultural_levies",
    visaapplicationcharges = "visa_application_charges",
    othertaxes = "other_taxes",
    indirecttaxationreceipts = "indirect_taxation",
    taxationreceipts = "taxation",
    salesofgoodsandservices = "sales_of_goods_and_services",
    interestreceived = "interest_received", interest = "interest_received",
    dividends = "dividends", dividendsanddistributions = "dividends",
    othernontaxationreceipts = "other_non_taxation",
    nontaxationreceipts = "non_taxation",
    totalreceipts = "total_receipts",
    totalexcise = "memo_total_excise",
    totalcustomsduty = "memo_total_customs_duty",
    capitalgainstax = "memo_capital_gains_tax"
  )
  out <- unname(map[key])
  # "less: Refunds" sits under both groups in some editions
  out[key == "lessrefunds" & group == "excise"] <- "excise_refunds"
  miss <- is.na(out)
  out[miss] <- ab_snake(label[miss])
  out
}

#' A label without the letter spacing some PDFs put inside words
#' ("w ithholding", "footw ear")
#'
#' Looked up by its letters alone, so only the spacing and the capitals
#' are mended; wording that differs between editions stays.
#' @noRd
ab_receipt_label <- function(label) {
  std <- c(
    "Gross income tax withholding", "Gross other individuals",
    "Total individuals and other withholding tax", "Fringe benefits tax",
    "Company tax", "Superannuation fund taxes", "Petroleum resource rent tax",
    "Income taxation receipts", "Goods and services tax", "Wine equalisation tax",
    "Luxury car tax", "Petrol", "Diesel", "Other fuel products", "Tobacco",
    "Beer", "Spirits", "Other alcoholic beverages", "Other customs duty",
    "Textiles, clothing and footwear", "Passenger motor vehicles",
    "Other imports", "Less: Refunds and drawbacks",
    "Total excise and customs duty", "Major bank levy", "Agricultural levies",
    "Visa application charges", "Other taxes", "Indirect taxation receipts",
    "Taxation receipts", "Sales of goods and services", "Interest received",
    "Dividends and distributions", "Other non-taxation receipts",
    "Non-taxation receipts", "Total receipts", "Total excise",
    "Total customs duty", "Capital gains tax"
  )
  hit <- match(ab_label_key(label), ab_label_key(std))
  ifelse(is.na(hit), label, std[hit])
}

#' Parse an Australian Government general government (cash) receipts
#' table: receipts by head of revenue
#' @noRd
ab_parse_receipts <- function(tab, edition) {
  p <- ab_doc_rows(tab$lines)
  if (is.null(p)) {
    return(NULL)
  }
  r <- p$rows
  ny <- length(p$years)
  group <- NA_character_
  customs <- FALSE
  pending <- ""
  memo <- FALSE
  header <- FALSE
  out <- list()
  for (i in seq_len(nrow(r))) {
    lab <- trimws(paste(pending, r$label[i]))
    figs <- r$figs[[i]]
    if (!length(figs)) {
      # A heading that wraps leaves its last word on the next line.
      if (header && grepl("^(taxes|duty)$", r$label[i])) next
      header <- TRUE
      pending <- ""
      if (grepl("^Memorandum", lab)) {
        memo <- TRUE
      } else if (grepl("^Individuals and other", lab)) {
        group <- "individuals"
      } else if (grepl("^Excise and customs", lab)) {
        group <- "excise"
      } else if (grepl("^Other customs duty$", lab) && identical(group, "excise")) {
        customs <- TRUE
      } else {
        header <- FALSE
        pending <- lab
      }
      next
    }
    header <- FALSE
    pending <- ""
    if (length(figs) != ny) next
    lab <- gsub("\\s+", " ", sub("^less:?\\s*", "less: ", lab))
    key <- ab_label_key(lab)
    if (grepl("^less", lab)) customs <- FALSE
    if (grepl("^Total", lab)) {
      g <- group
      group <- NA_character_
    } else {
      inside <- r$indent[i] > min(r$indent) || grepl("^less", lab) || customs
      g <- if (inside) group else NA_character_
      if (is.na(g)) group <- NA_character_
    }
    series <- ab_receipt_series(lab, g)
    if (customs && key %in% c("textilesclothingandfootwear", "passengermotorvehicles", "otherimports")) {
      series <- paste0("customs_", series)
    }
    if (memo && !grepl("^memo_", series)) series <- paste0("memo_", series)
    out[[length(out) + 1L]] <- data.frame(
      series = series, label = ab_receipt_label(sub("^less: ", "Less: ", lab)), year = p$years,
      value = ab_parse_figure(figs), stringsAsFactors = FALSE
    )
  }
  if (!length(out)) {
    cli::cli_warn("Could not read {.val {tab$caption}} in {edition}.")
    return(NULL)
  }
  d <- do.call(rbind, out)
  d <- d[!duplicated(d[, c("series", "year")]), , drop = FALSE]
  d$edition <- edition
  d
}

#' Standard names for the functions of government
#' @noRd
ab_function_series <- function(label) {
  key <- ab_label_key(label)
  map <- c(
    generalpublicservices = "general_public_services", defence = "defence",
    publicorderandsafety = "public_order_and_safety", education = "education",
    health = "health", socialsecurityandwelfare = "social_security_and_welfare",
    housingandcommunityamenities = "housing_and_community_amenities",
    recreationandculture = "recreation_and_culture",
    fuelandenergy = "fuel_and_energy",
    agricultureforestryandfishing = "agriculture_forestry_and_fishing",
    miningmanufacturingandconstruction = "mining_manufacturing_and_construction",
    transportandcommunication = "transport_and_communication",
    othereconomicaffairs = "other_economic_affairs",
    otherpurposes = "other_purposes", totalexpenses = "total_expenses"
  )
  out <- unname(map[key])
  miss <- is.na(out)
  out[miss] <- ab_snake(label[miss])
  out
}

#' Parse a Budget's "Estimates of expenses by function" table
#' @noRd
ab_parse_expenses <- function(tab, edition) {
  p <- ab_doc_rows(tab$lines)
  if (is.null(p)) {
    return(NULL)
  }
  r <- p$rows
  ny <- length(p$years)
  pending <- ""
  out <- list()
  for (i in seq_len(nrow(r))) {
    lab <- trimws(paste(pending, r$label[i]))
    figs <- r$figs[[i]]
    if (!length(figs)) {
      pending <- lab
      next
    }
    pending <- ""
    if (length(figs) != ny) next
    lab <- gsub("\\s+", " ", lab)
    out[[length(out) + 1L]] <- data.frame(
      series = ab_function_series(lab), label = lab, year = p$years,
      value = ab_parse_figure(figs), stringsAsFactors = FALSE
    )
    if (grepl("^Total expenses", lab)) break
  }
  if (!length(out)) {
    cli::cli_warn("Could not read {.val {tab$caption}} in {edition}.")
    return(NULL)
  }
  d <- do.call(rbind, out)
  d$edition <- edition
  d
}

#' The statement tables of one edition
#' @return A data frame with `edition`, `table`, `series`, `label`,
#'   `from`, `year` and `value`, or `NULL`.
#' @noRd
ab_doc_statements <- function(tables, edition) {
  if (!length(tables)) {
    return(NULL)
  }
  caps <- vapply(tables, `[[`, character(1), "caption")
  want <- list(
    reconciliation = list(
      re = paste0(
        "^Table [^:]*:\\s*Reconciliation of (the )?(general government (sector )?)?",
        "underlying cash balance estimates"
      ),
      fun = ab_parse_recon
    ),
    receipts = list(
      re = "^Table [^:]*:\\s*Australian Government general government (sector )?\\(cash\\) receipts",
      fun = ab_parse_receipts
    ),
    expenses = list(
      re = "^Table [^:]*:\\s*Estimates of expenses by function(\\([a-z]\\))*\\s*$",
      fun = ab_parse_expenses
    )
  )
  out <- list()
  for (k in names(want)) {
    i <- grep(want[[k]]$re, caps, ignore.case = TRUE, perl = TRUE)
    if (!length(i) || is.null(tables[[i[1L]]]$lines)) next
    d <- tryCatch(want[[k]]$fun(tables[[i[1L]]], edition), error = function(e) {
      cli::cli_warn(c("Could not read {.val {caps[i[1L]]}} in {edition}.", "x" = conditionMessage(e)))
      NULL
    })
    if (is.null(d) || !nrow(d)) next
    d$table <- k
    if (is.null(d$label)) d$label <- NA_character_
    if (is.null(d$from)) d$from <- NA_character_
    out[[k]] <- d[, c("edition", "table", "series", "label", "from", "year", "value")]
  }
  if (!length(out)) {
    return(NULL)
  }
  d <- do.call(rbind, unname(out))
  rownames(d) <- NULL
  d
}

# Exported ------------------------------------------------------------------

#' One statements table from the bundle, with edition details
#' @noRd
ab_statements_get <- function(table, series, editions, what) {
  st <- ab_bundle_get("statements")
  d <- st[st$table == table, , drop = FALSE]
  if (!is.null(series)) {
    if (!is.character(series) || anyNA(series) || !length(series)) {
      cli::cli_abort("{.arg series} must be a character vector of series names.")
    }
    bad <- setdiff(series, d$series)
    if (length(bad)) {
      cli::cli_abort(c(
        "Unknown series {.val {bad}} in the {what}.",
        "i" = "Available: {.val {unique(d$series)}}."
      ))
    }
    d <- d[d$series %in% series, , drop = FALSE]
  }
  ed <- ab_bundle_get("editions")
  if (!is.null(editions)) {
    pool <- ed[ed$edition %in% d$edition, , drop = FALSE]
    keep <- ab_resolve_editions(editions, pool, what)
    d <- d[d$edition %in% keep, , drop = FALSE]
  }
  j <- match(d$edition, ed$edition)
  d$type <- ed$type[j]
  d$released <- ed$released[j]
  d$horizon <- ab_fy_start(d$year) - ab_fy_start(ed$year[j])
  d$estimate <- ab_fy_start(d$year) >= ab_fy_start(ed$first_estimate[j])
  d$order <- match(d$series, unique(st$series[st$table == table]))
  d <- d[order(d$released, d$order, d$year), , drop = FALSE]
  rownames(d) <- NULL
  d
}

#' Wrap a statements table with its provenance
#' @noRd
ab_statements_tbl <- function(d, cols, title) {
  src <- ab_sources_for("statements", unique(d$edition))
  new_ab_tbl(
    ab_add_before(d[, cols], "unit", "aud_m", "value"),
    title = paste0(title, ", ", length(unique(d$edition)), " edition",
                   if (length(unique(d$edition)) != 1L) "s" else ""),
    source = if (nrow(src)) paste(unique(src$url), collapse = " ; ") else "https://budget.gov.au",
    licence = if (nrow(src)) paste(sort(unique(src$licence)), collapse = "; ") else NULL,
    updated = if (nrow(src)) max(src$updated) else NULL
  )
}

#' What moved the budget balance: policy decisions or parameters
#'
#' Returns the reconciliation of underlying cash balance estimates from
#' every Budget and Mid-Year Economic and Fiscal Outlook held. Each one
#' starts from the previous update's estimate of the balance, adds the
#' effect of the Government's policy decisions and of parameter and
#' other variations (the economy, prices, take-up), and ends at its own
#' estimate. Stacked across editions, it splits every revision to the
#' budget bottom line into what the Government chose and what happened
#' to it.
#'
#' @param editions Editions to keep: identifiers from [ab_editions()],
#'   a year (`2024` for the 2024-25 Budget) or `"budget"`, `"myefo"` or
#'   `"latest"` for the most recent of that kind. Default `NULL` keeps
#'   every Budget and MYEFO.
#'
#' @return An `ab_tbl` data frame, in AUD million, with columns
#'   `edition`, `type` (`"budget"` or `"myefo"`), `released`, `from`
#'   (the update the edition reconciles from, as published, e.g.
#'   `"2025-26 MYEFO"` or `"2025 PEFO"`), `series`, `year`, `horizon`
#'   (years after the edition's own financial year), `unit` (`"aud_m"`)
#'   and `value`. The series are:
#'   \describe{
#'     \item{start_balance}{The underlying cash balance as estimated in
#'       the previous update.}
#'     \item{policy_receipts, policy_payments}{The effect of policy
#'       decisions on receipts and on payments.}
#'     \item{policy_total}{Their effect on the underlying cash balance.}
#'     \item{parameter_receipts, parameter_payments}{The effect of
#'       parameter and other variations on receipts and on payments.}
#'     \item{parameter_net_future_fund_earnings}{The effect on net
#'       Future Fund earnings, which the balance excluded until
#'       2020-21 (editions to the 2019-20 Budget only).}
#'     \item{parameter_total}{Their effect on the underlying cash
#'       balance.}
#'     \item{end_balance}{The edition's own estimate of the underlying
#'       cash balance.}
#'   }
#'
#' @details Signs follow the published tables: a positive figure for
#'   receipts raises the balance, a positive figure for payments lowers
#'   it, so each total is receipts less payments (less net Future Fund
#'   earnings where shown). `start_balance` plus the two totals equals
#'   `end_balance` in every edition-year held, to the published
#'   rounding. Policy decisions exclude their secondary impact on
#'   public debt interest, and offsets from the Contingency Reserve for
#'   decisions taken; both are in the parameter and other variations.
#'
#'   Where a Budget follows both a PEFO and a MYEFO, its table also
#'   reconciles the PEFO to the MYEFO; only the last stage, into the
#'   edition itself, is kept, since the earlier one is the MYEFO's own.
#'   The tables' total column (the sum over the forward estimates) is
#'   not kept. There was no MYEFO in 2022-23, so the
#'   2023-24 Budget reconciles from the October 2022-23 Budget.
#'
#' @family statements
#' @export
#' @examples
#' r <- ab_reconciliation(editions = "latest")
#' r
#'
#' # Policy against parameters, in the budget year of each Budget
#' x <- subset(ab_reconciliation(), type == "budget" & horizon == 0 &
#'   series %in% c("policy_total", "parameter_total"))
#' tapply(x$value, list(x$edition, x$series), sum)
ab_reconciliation <- function(editions = NULL) {
  d <- ab_statements_get("reconciliation", NULL, editions, "budget balance reconciliations")
  ab_statements_tbl(
    d, c("edition", "type", "released", "from", "series", "year", "horizon", "value"),
    "Reconciliation of underlying cash balance estimates"
  )
}

#' Receipts by head of revenue
#'
#' Returns the Australian Government general government (cash) receipts
#' table from every Budget and Mid-Year Economic and Fiscal Outlook held:
#' each tax (income tax withheld, company tax, GST, fuel excise and the
#' rest) and non-tax receipts, for the latest actual year and over the
#' forward estimates. Successive editions give the forecast vintages of
#' every head of revenue.
#'
#' @param series Series to keep, e.g. `"company_tax"`, `"gst"` or
#'   `"total_receipts"`. Default `NULL` keeps all. Names are
#'   standardised across editions; `label` keeps the published wording,
#'   less stray spaces inside words that some PDFs carry.
#' @inheritParams ab_reconciliation
#'
#' @return An `ab_tbl` data frame, in AUD million, with columns
#'   `edition`, `type`, `released`, `series`, `label`, `year`, `horizon`
#'   (years after the edition's own financial year), `estimate`
#'   (`FALSE` for the actual year), `unit` (`"aud_m"`) and `value`.
#'
#' @details Totals are kept alongside their parts: `individuals_total`
#'   (gross income tax withholding plus gross other individuals less
#'   refunds), `excise_customs_total`, `income_taxation`,
#'   `indirect_taxation`, `taxation`, `non_taxation` and
#'   `total_receipts`, which agree with their parts in every edition to
#'   the published rounding. Refunds are positive figures that are
#'   subtracted. Series starting `memo_` are memorandum items, already
#'   counted above (capital gains tax, for instance, is part of
#'   individuals, company and superannuation fund taxes). Editions
#'   before the 2026-27 Budget split other customs duty into
#'   `customs_textiles_clothing_and_footwear`,
#'   `customs_passenger_motor_vehicles` and `customs_other_imports`;
#'   later ones publish `other_customs_duty` alone.
#'
#' @family statements
#' @export
#' @examples
#' gst <- ab_receipts("gst")
#' subset(gst, horizon == 1)
#'
#' # Company tax: what each Budget expected for the year ahead
#' co <- ab_receipts("company_tax", editions = "budget")
#' co
ab_receipts <- function(series = NULL, editions = NULL) {
  d <- ab_statements_get("receipts", series, editions, "receipts tables")
  ab_statements_tbl(
    d, c("edition", "type", "released", "series", "label", "year", "horizon", "estimate", "value"),
    "Receipts by head of revenue (cash)"
  )
}

#' Expenses by function of government
#'
#' Returns the estimates of expenses by function (defence, health,
#' social security and welfare and the rest) from every Budget held, for
#' the year then under way and over the forward estimates.
#'
#' @param series Functions to keep, e.g. `"health"` or `"defence"`.
#'   Default `NULL` keeps all, including `"total_expenses"`.
#' @param editions Budgets to keep: identifiers from [ab_editions()], a
#'   year (`2024` for the 2024-25 Budget) or `"latest"`. Default `NULL`
#'   keeps every Budget.
#'
#' @return An `ab_tbl` data frame, in AUD million, with columns
#'   `edition`, `released`, `series`, `label`, `year`, `horizon` (years
#'   after the Budget's own financial year), `estimate`, `unit`
#'   (`"aud_m"`) and `value`.
#'
#' @details These are accrual expenses, not cash payments, classified
#'   by the functions of government of the Government Finance
#'   Statistics framework. The functions add up to `total_expenses` in
#'   every Budget to the published rounding. "Other purposes" includes
#'   public debt interest, general assistance to state, territory and
#'   local governments, natural disaster relief and the contingency
#'   reserve. A MYEFO publishes expenses
#'   by function only in a wide supplementary table, which is not read.
#'
#' @family statements
#' @export
#' @examples
#' ex <- ab_expenses(c("health", "defence"), editions = "latest")
#' ex
ab_expenses <- function(series = NULL, editions = NULL) {
  d <- ab_statements_get("expenses", series, editions, "expenses by function tables")
  ab_statements_tbl(
    d, c("edition", "released", "series", "label", "year", "horizon", "estimate", "value"),
    "Expenses by function"
  )
}
