# report_parameters -----------------

.report_parameters_correlation <- function(table, stats, ...) {
  text_full <- paste0(
    effectsize::interpret_direction(attributes(stats)$estimate),
    ", statistically ",
    effectsize::interpret_p(table$p, rules = "default"),
    ", and ",
    effectsize::interpret_r(attributes(stats)$estimate, ...),
    " (",
    stats,
    ")"
  )

  text_short <- text_full
  list(text_short = text_short, text_full = text_full)
}

# report_table -----------------

.report_table_correlation <- function(table_full) {
  cor_table <- datawizard::data_remove(table_full, c("t", "df_error"))
  list(table = cor_table, table_full = table_full)
}


# report_effectsize ---------------------

.report_effectsize_correlation <- function(x, dot_args) {
  param_args <- c(list(x), dot_args)
  cor_table <- do.call(parameters::parameters, param_args)
  ci <- attributes(cor_table)$ci
  estimate <- names(cor_table)[3]

  # Pearson
  interpret_args <- c(list(cor_table[[estimate]]), dot_args)
  interpretation <- do.call(effectsize::interpret_r, interpret_args)
  rules <- .text_effectsize(attr(attr(interpretation, "rules"), "rule_name"))
  main <- paste0(estimate, " = ", insight::format_value(cor_table[[estimate]]))

  if ("CI_low" %in% names(cor_table)) {
    statistics <- paste0(
      main,
      ", ",
      .format_htest_ci(
        cor_table$CI_low,
        cor_table$CI_high,
        ci,
        alternative = attr(cor_table, "alternative", exact = TRUE)
      )
    )

    result_table <- cor_table[c(estimate, "CI_low", "CI_high")]

    # For Spearman and co.
  } else {
    statistics <- main
    result_table <- cor_table[estimate]
  }

  list(
    table = result_table,
    statistics = statistics,
    interpretation = interpretation,
    rules = rules,
    ci = ci,
    main = main
  )
}


# correlation::cor_test() and correlation::correlation() -----------------

#' Reporting correlation tables of the correlation package
#'
#' Create reports for the output of [correlation::cor_test()] and
#' [correlation::correlation()]. Each row of the table is reported in the
#' style of `report()` for [stats::cor.test()]: the direction, significance and
#' size of the coefficient, with confidence interval, test statistic, degrees
#' of freedom, p-value and number of observations. The p-values are those of
#' the table. [correlation::correlation()] adjusts p-values (`p_adjust`,
#' `"holm"` by default) when the table has more than one row, which the text
#' states. Bayesian correlations are not supported.
#'
#' @param x Object of class `easycorrelation`, as returned by
#'   [correlation::cor_test()] or [correlation::correlation()].
#' @inheritParams report.htest
#' @inherit report return seealso
#'
#' @examplesIf requireNamespace("correlation", quietly = TRUE)
#' r <- report(correlation::correlation(mtcars[1:3]))
#' r
#' @return An object of class [report()].
#' @export
report.easycorrelation <- function(x, ...) {
  result_text <- report_text(x, ...)
  as.report(result_text, table = report_table(x, ...), ...)
}

#' @rdname report.easycorrelation
#' @export
report_table.easycorrelation <- function(x, ...) {
  tab <- as.data.frame(x)
  as.report_table(tab, summary = tab)
}

#' @rdname report.easycorrelation
#' @export
report_text.easycorrelation <- function(x, ...) {
  tab <- as.data.frame(x)
  if (!"p" %in% names(tab)) {
    insight::format_error(
      "Only frequentist correlations with p-values are supported."
    )
  }
  # the coefficient follows the two variable names; grouped data add a first column
  estimate <- names(tab)[match("Parameter2", names(tab)) + 1L]
  statistic <- intersect(c("t", "S", "z"), names(tab))[1L]
  # coefficients are in the order of Pearson, Spearman, Kendall
  interpretation <- effectsize::interpret_r(tab[[estimate]], ...)
  rules <- .text_effectsize(attr(attr(interpretation, "rules"), "rule_name"))

  stats_text <- vapply(
    seq_len(nrow(tab)),
    function(i) {
      parts <- paste0(estimate, " = ", insight::format_value(tab[[estimate]][i]))
      if ("CI_low" %in% names(tab)) {
        parts <- c(
          parts,
          insight::format_ci(tab$CI_low[i], tab$CI_high[i], tab$CI[i])
        )
      }
      if (!is.na(statistic)) {
        label <- statistic
        if (statistic == "t" && "df_error" %in% names(tab)) {
          label <- paste0(
            "t(",
            insight::format_value(tab$df_error[i], protect_integers = TRUE),
            ")"
          )
        }
        parts <- c(
          parts,
          paste0(label, " = ", insight::format_value(tab[[statistic]][i]))
        )
      }
      parts <- c(parts, insight::format_p(tab$p[i], stars = FALSE))
      if ("n_Obs" %in% names(tab)) {
        parts <- c(parts, paste0("n = ", insight::format_value(tab$n_Obs[i], protect_integers = TRUE)))
      }
      toString(parts)
    },
    character(1L)
  )

  method_text <- vapply(
    tab$Method,
    function(m) {
      if (grepl("pearson", m, ignore.case = TRUE)) {
        "Pearson's product-moment correlation"
      } else if (grepl("spearman", m, ignore.case = TRUE)) {
        "Spearman's rank correlation rho"
      } else if (grepl("kendall", m, ignore.case = TRUE)) {
        "Kendall's rank correlation tau"
      } else {
        m
      }
    },
    character(1L),
    USE.NAMES = FALSE
  )

  sentences <- paste0(
    "The ",
    method_text,
    " between ",
    tab$Parameter1,
    " and ",
    tab$Parameter2,
    if ("Group" %in% names(tab)) paste0(" in group ", tab$Group),
    " is ",
    effectsize::interpret_direction(tab[[estimate]]),
    ", statistically ",
    effectsize::interpret_p(tab$p, rules = "default"),
    ", and ",
    interpretation,
    " (",
    stats_text,
    ")."
  )

  adjust <- attr(x, "p_adjust", exact = TRUE)
  note <- ""
  if (nrow(tab) > 1L && !is.null(adjust) && adjust != "none") {
    note <- paste0("The p-values are adjusted using the ", adjust, " method.")
  }

  text_full <- paste(c(sentences, note, rules), collapse = "\n")
  text_full <- sub("\n+$", "", text_full)
  text_short <- paste(c(sentences, note), collapse = "\n")
  text_short <- sub("\n+$", "", text_short)
  as.report_text(text_full, summary = text_short)
}
