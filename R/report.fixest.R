# Linear models fitted with `fixest::feols()`. Fixed effects are absorbed and
# have no coefficients, so the model has no intercept. Other estimators, e.g.
# `fixest::fepois()`, are not supported, because the pseudo R2 of
# `performance` is not checked for them. Standardized parameters are not reported,
# because the confidence intervals of the refitted model do not use the
# variance-covariance matrix of the original model (e.g. clustered standard
# errors).

#' @include report.lm.R
#' @export
report.fixest <- function(x, include_effectsize = FALSE, ...) {
  .check_fixest_linear(x)
  report.lm(x, include_effectsize = FALSE, ...)
}

#' @export
report_table.fixest <- function(x, include_effectsize = FALSE, ...) {
  .check_fixest_linear(x)
  report_table.lm(x, include_effectsize = FALSE, ...)
}

#' @export
report_effectsize.fixest <- function(x, ...) {
  NULL
}

#' @export
report_statistics.fixest <- function(
  x,
  table = NULL,
  include_effectsize = FALSE,
  ...
) {
  report_statistics.lm(x, table = table, include_effectsize = FALSE, ...)
}

#' @export
report_parameters.fixest <- function(
  x,
  table = NULL,
  include_effectsize = FALSE,
  ...
) {
  report_parameters.lm(x, table = table, include_effectsize = FALSE, ...)
}

#' @export
report_intercept.fixest <- report_intercept.lm

#' @export
report_model.fixest <- report_model.lm

#' @export
report_performance.fixest <- report_performance.lm

#' @export
report_info.fixest <- function(x, parameters = NULL, ...) {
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
  vcov_type <- attr(summary(x)$coeftable, "vcov_type")
  paste_info <- c(
    info_text,
    if (!is.null(vcov_type)) {
      paste0("The standard errors are of type \"", vcov_type, "\".")
    },
    "Standardized parameters are not reported for fixest models."
  )
  as.report_info(paste(paste_info, collapse = " "))
}

#' @export
report_text.fixest <- report_text.lm

.check_fixest_linear <- function(x) {
  if (!isTRUE(insight::model_info(x)$is_linear)) {
    insight::format_error(
      "`report()` supports only linear `fixest` models (`feols()`)."
    )
  }
}
