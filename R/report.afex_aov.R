#' Report afex ANOVA models
#'
#' Create a report for models fitted with [afex::aov_ez()], [afex::aov_car()]
#' or [afex::aov_4()]. The report describes the ANOVA table stored in the
#' object, which is the table that `print()` shows. It therefore uses the
#' sphericity correction set with the `anova_table` argument of the model. See
#' [report.aov()].
#'
#' @param x An object of class `afex_aov`.
#' @param ... Arguments passed to [report.aov()].
#' @return An object of class [report()].
#'
#' @examplesIf requireNamespace("afex", quietly = TRUE)
#' \donttest{
#' library(afex)
#' data(obk.long, package = "afex")
#' model <- aov_ez(
#'   "id", "value", obk.long,
#'   between = "treatment", within = "phase", fun_aggregate = mean
#' )
#' report(model)
#' }
#' @export
report.afex_aov <- function(x, ...) {
  anova_table <- x$anova_table
  if (is.null(anova_table)) {
    insight::format_error(
      "The `afex_aov` object has no `anova_table`, so its sphericity correction cannot be determined."
    )
  }
  report(anova_table, ...)
}
