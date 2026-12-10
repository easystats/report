#' @include report.lm.R
#' @export
report.rq <- report.lm

#' @export
report_effectsize.rq <- report_effectsize.lm

#' @export
report_table.rq <- report_table.lm

#' @export
report_statistics.rq <- report_statistics.lm

#' @export
report_parameters.rq <- report_parameters.lm

#' @export
report_intercept.rq <- report_intercept.lm

#' @export
report_model.rq <- report_model.lm

#' @export
report_performance.rq <- report_performance.lm

#' @export
report_info.rq <- function(x, ...) {
  # `parameters::model_parameters()` uses the "nid" standard errors of
  # `quantreg::summary.rq()`, not the rank-based confidence bounds that
  # `summary()` returns by default.
  info <- report_info.lm(x, ...)
  as.report_info(paste(
    info,
    "Standard errors were estimated using the sandwich estimator of",
    "Hendricks and Koenker (1992) (se = \"nid\" in quantreg)."
  ))
}

#' @export
report_text.rq <- report_text.lm
