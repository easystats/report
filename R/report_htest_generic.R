# Hypothesis tests that are reported with their test statistic, parameters,
# p-value, and estimate with its confidence interval, without effect size.

.htest_generic_methods <- c(
  "^One-way analysis of means",
  "Mantel-Haenszel",
  "2 x 2 x k tables",
  "Poisson",
  "^Exact binomial test",
  "^Ansari-Bradley",
  "^Mood two-sample",
  "^Fligner-Killeen",
  "^Box-(Pierce|Ljung)",
  "^Phillips-Perron",
  "Kolmogorov-Smirnov",
  "^Quade",
  "^Mauchly"
)

# Is `x` an htest object that is reported without effect size?
.is_generic_htest <- function(x) {
  is.character(x$method) &&
    length(x$method) == 1L &&
    any(vapply(
      .htest_generic_methods,
      grepl,
      logical(1L),
      x = x$method,
      ignore.case = TRUE
    ))
}


# Label of the test statistic, e.g. "chi2" for "X-squared".
.htest_generic_statistic_label <- function(x) {
  label <- names(x$statistic)[1L]
  if (is.null(label) || is.na(label) || !nzchar(label)) {
    return("statistic")
  }
  if (grepl("chi-squared|X-squared|M[\\^]2", label, ignore.case = TRUE)) {
    label <- "chi2"
  }
  label
}


# Split `x$parameter` into degrees of freedom and other parameters.
.htest_generic_parameters <- function(x) {
  parameter <- x$parameter
  if (is.null(parameter)) {
    return(list(df = NULL, other = NULL))
  }
  parameter_names <- names(parameter)
  if (is.null(parameter_names)) {
    parameter_names <- rep("", length(parameter))
  }
  # unnamed parameters get stable, unique names
  missing_name <- is.na(parameter_names) | !nzchar(parameter_names)
  parameter_names[missing_name] <- paste0("parameter_", which(missing_name))
  parameter_names <- make.unique(parameter_names, sep = "_")
  names(parameter) <- parameter_names
  is_df <- parameter_names %in% c("df", "num df", "denom df")
  list(df = unname(parameter[is_df]), other = parameter[!is_df])
}


# report_table -----------------------------------------------------------

.report_table_htest_generic <- function(x) {
  statistics <- data.frame(row.names = 1L)
  ci <- NULL

  if (length(x$estimate) == 1L) {
    statistics$Estimate <- unname(x$estimate)
    if (length(x$conf.int) == 2L) {
      statistics$CI_low <- x$conf.int[[1L]]
      statistics$CI_high <- x$conf.int[[2L]]
      ci <- attr(x$conf.int, "conf.level")
    }
  }

  if (!is.null(x$statistic)) {
    statistics$Statistic <- unname(x$statistic)[1L]
  }

  parameters <- .htest_generic_parameters(x)
  if (length(parameters$df) >= 1L) {
    statistics$df <- parameters$df[1L]
  }
  if (length(parameters$df) >= 2L) {
    statistics$df_error <- parameters$df[2L]
  }
  for (i in seq_along(parameters$other)) {
    statistics[[names(parameters$other)[i]]] <- unname(parameters$other[i])
  }
  statistics$p <- x$p.value

  as.report_table(statistics, ci = ci)
}


# report_statistics ------------------------------------------------------

.report_statistics_htest_generic <- function(x, table = NULL) {
  if (is.null(table)) {
    table <- .report_table_htest_generic(x)
  }
  format_number <- function(value) {
    insight::format_value(value, protect_integers = TRUE, missing = "NA")
  }

  txt <- NULL
  if ("Statistic" %in% names(table)) {
    label <- .htest_generic_statistic_label(x)
    degrees <- unlist(
      table[intersect(c("df", "df_error"), names(table))],
      use.names = FALSE
    )
    if (length(degrees) > 0L) {
      label <- paste0(
        label,
        "(",
        toString(vapply(degrees, format_number, character(1L))),
        ")"
      )
    }
    txt <- paste0(label, " = ", format_number(table$Statistic))
  }

  # parameters that are not degrees of freedom, e.g. the number of trials
  parameters <- .htest_generic_parameters(x)$other
  for (i in seq_along(parameters)) {
    txt <- c(
      txt,
      paste0(names(parameters)[i], " = ", format_number(parameters[[i]]))
    )
  }

  if ("Estimate" %in% names(table)) {
    estimate <- paste0(
      names(x$estimate)[1L],
      " = ",
      format_number(table$Estimate)
    )
    if ("CI_low" %in% names(table)) {
      estimate <- paste0(
        estimate,
        ", ",
        insight::format_ci(table$CI_low, table$CI_high, ci = attr(table, "ci"))
      )
    }
    txt <- c(txt, estimate)
  }

  p_value <- insight::format_p(
    table$p,
    stars = FALSE,
    digits = "apa",
    missing = "p = NA"
  )
  txt <- toString(c(txt, p_value))

  as.report_statistics(txt, table = table)
}
