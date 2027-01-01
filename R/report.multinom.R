# Multinomial logistic regression (`nnet::multinom()`). The coefficients are
# log odds of each response level versus the first level. Standardized
# parameters are not reported, because `effectsize` returns one row per
# parameter and not one per parameter and response level.

#' @include report.lm.R
#' @export
report.multinom <- function(x, include_effectsize = FALSE, ...) {
  report.lm(x, include_effectsize = FALSE, ...)
}

#' @export
report_table.multinom <- function(x, include_effectsize = FALSE, ...) {
  report_table.lm(x, include_effectsize = FALSE, ...)
}

#' @export
report_effectsize.multinom <- function(x, ...) {
  NULL
}

#' @export
report_statistics.multinom <- function(
  x,
  table = NULL,
  include_effectsize = FALSE,
  ...
) {
  report_statistics.lm(x, table = table, include_effectsize = FALSE, ...)
}

#' @export
report_parameters.multinom <- function(
  x,
  table = NULL,
  include_effectsize = FALSE,
  ...
) {
  report_parameters.lm(x, table = table, include_effectsize = FALSE, ...)
}

# The intercepts are one per response level and are described in the table.
#' @export
report_intercept.multinom <- function(x, table = NULL, ...) {
  NULL
}

#' @export
report_model.multinom <- report_model.lm

#' @export
report_performance.multinom <- report_performance.lm

#' @export
report_info.multinom <- function(x, parameters = NULL, ...) {
  if (is.null(parameters)) {
    parameters <- report_parameters(x, ...)
  }
  att <- attributes(attributes(parameters)$table)
  info_text <- .info_df(
    ci = att$ci,
    ci_method = att$ci_method,
    test_statistic = att$test_statistic,
    bootstrap = att$bootstrap
  )
  info_text <- paste(
    info_text,
    "Standardized parameters are not reported for multinomial models."
  )
  as.report_info(trimws(info_text))
}

#' @export
report_text.multinom <- report_text.lm
