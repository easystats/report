#' Report aligned rank transform models
#'
#' Create a report for models fitted with [ARTool::art()]. The report describes
#' the ANOVA of the aligned rank transformed data, see [report.aov()].
#'
#' @param x An object of class `art`.
#' @param ... Arguments passed to [report.aov()].
#' @return An object of class [report()].
#'
#' @examplesIf requireNamespace("ARTool", quietly = TRUE)
#' \donttest{
#' library(ARTool)
#' model <- art(Sepal.Length ~ Species, data = iris)
#' report(model)
#' }
#' @export
report.art <- function(x, ...) {
  report(stats::anova(x), ...)
}
