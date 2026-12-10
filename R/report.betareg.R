#' @include report.lm.R
#' @export
report.betareg <- report.lm

#' @export
report_effectsize.betareg <- report_effectsize.lm

#' @export
report_table.betareg <- report_table.lm

#' @export
report_statistics.betareg <- report_statistics.lm

#' @export
report_parameters.betareg <- report_parameters.lm

#' @export
report_intercept.betareg <- report_intercept.lm

#' @export
report_model.betareg <- report_model.lm

#' @export
report_performance.betareg <- report_performance.lm

#' @export
report_info.betareg <- function(x, ...) {
  info <- report_info.lm(x, ...)
  # the precision submodel (phi) is not part of the report
  if (!is.null(insight::find_formula(x, verbose = FALSE)$precision)) {
    info_text <- as.character(info)
    info <- as.report_info(paste(
      info_text,
      "The precision submodel (phi) is not reported."
    ))
  }
  info
}

#' @export
report_text.betareg <- report_text.lm
