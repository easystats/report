# report_table -----------------

.report_table_chi2 <- function(table_full, effsize) {
  table_full <- cbind(table_full, attributes(effsize)$table)
  list(table = NULL, table_full = table_full)
}


# report_effectsize ---------------------

.report_effectsize_chi2 <- function(x, dot_args, rules = "funder2019") {
  if (!chi2_type(x) %in% c("pearson", "probabilities")) {
    .stop_unsupported_htest(x)
  }
  es_args <- c(list(x), dot_args)
  es_table <- do.call(effectsize::effectsize, es_args)
  table_footer <- attributes(es_table)$table_footer
  ci <- attributes(es_table)$ci
  estimate <- names(es_table)[1]
  if (is.null(dot_args$rules)) {
    # there are no "funder2019" rules for these effect sizes
    dot_args$rules <- if (estimate %in% c("Cohens_h", "Odds_ratio")) "cohen1988" else rules
  }

  es_args <- c(list(es_table), dot_args)
  interpretation <- do.call(effectsize::interpret, es_args)$Interpretation
  rules <- .text_effectsize(attr(attr(interpretation, "rules"), "rule_name"))

  main <- .text_xtab_effectsize(es_table)

  statistics <- paste0(
    main,
    ", ",
    insight::format_ci(es_table$CI_low, es_table$CI_high, ci)
  )

  result_table <- datawizard::data_rename(
    as.data.frame(es_table),
    select = c("CI_low", "CI_high"),
    replacement = paste0(estimate, c("_CI_low", "_CI_high"))
  )

  result_table <- result_table[c(
    estimate,
    paste0(estimate, c("_CI_low", "_CI_high"))
  )]
  attributes(result_table)$table_footer <- table_footer

  list(
    table = result_table,
    statistics = statistics,
    interpretation = interpretation,
    rules = rules,
    ci = ci,
    main = main
  )
}

# The name and the value of an effect size for contingency tables
.text_xtab_effectsize <- function(es_table) {
  estimate <- names(es_table)[1]
  label <- switch(
    sub("_adjusted$", "", estimate),
    Cramers_v = "Cramer's v",
    Tschuprows_t = "Tschuprow's t",
    Pearsons_c = "Pearson's c",
    phi = "Phi",
    Fei = "Fei",
    Cohens_w = "Cohen's w",
    Cohens_h = "Cohen's h",
    Odds_ratio = "Odds ratio",
    Risk_ratio = "Risk ratio",
    estimate
  )
  if (endsWith(estimate, "_adjusted")) {
    label <- paste("Adjusted", label)
  }
  paste0(label, " = ", insight::format_value(es_table[[estimate]]))
}

# report_model ----------------------------

.report_model_chi2 <- function(x, table) {
  if (chi2_type(x) == "pearson") {
    type <- " of independence between"
    vars_full <- paste(
      names(attributes(x$observed)$dimnames),
      collapse = " and "
    )
  } else if (chi2_type(x) == "probabilities") {
    type <- " / goodness of fit of "
    distr <- ifelse(
      grepl("non", attr(table, "table_footer"), fixed = TRUE),
      "a uniform distribution",
      paste0(
        "a distribution of [",
        paste0(
          names(x$expected),
          ": n=",
          x$expected,
          collapse = ", "
        ),
        "]"
      )
    )

    vars_full <- paste(x$data.name, "to", distr)
  }

  paste0(
    trimws(x$method),
    type,
    paste0(" ", vars_full)
  )
}

chi2_type <- function(x) {
  if (grepl("probabilities", x$method, fixed = TRUE)) {
    out <- "probabilities"
  } else if (grepl("Pearson", x$method, fixed = TRUE)) {
    out <- "pearson"
  }
  out
}

# report_parameters ----------------------------

.report_parameters_chi2 <- function(table, stats, effsize, ...) {
  if (is.null(attributes(effsize)$interpretation)) {
    and <- ""
  } else {
    and <- paste0(", and ", attributes(effsize)$interpretation)
  }

  text_full <- paste0(
    "statistically ",
    effectsize::interpret_p(table$p, rules = "default"),
    and,
    " (",
    stats,
    ")"
  )

  text_short <- paste0(
    "statistically ",
    effectsize::interpret_p(table$p, rules = "default"),
    and,
    " (",
    summary(stats),
    ")"
  )

  list(text_short = text_short, text_full = text_full)
}
