#' Report afex ANOVA models
#'
#' Create a report for models fitted with [afex::aov_ez()], [afex::aov_car()]
#' or [afex::aov_4()]. The report describes the ANOVA table from the
#' `anova()` method for these objects, see [report.aov()].
#'
#' @param x An object of class `afex_aov`.
#' @param ... Arguments passed to [report.aov()].
#' @return An object of class [report()].
#'
#' @examplesIf requireNamespace("afex", quietly = TRUE)
#' \donttest{
#' library(afex)
#' data(obk.long, package = "afex")
#' model <- aov_ez("id", "value", obk.long, between = "treatment", within = "phase")
#' report(model)
#' }
#' @export
report.afex_aov <- function(x, ...) {
  report(stats::anova(x), ...)
}
