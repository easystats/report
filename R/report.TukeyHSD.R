#' Report Tukey's honestly significant difference test
#'
#' Report the pairwise comparisons from [stats::TukeyHSD()], including mean
#' differences, simultaneous confidence intervals, and Tukey-adjusted p-values.
#'
#' @param x An object of class `TukeyHSD`.
#' @param table A table from [report_table()] for the same test result.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examples
#' model <- aov(breaks ~ wool + tension, data = warpbreaks)
#' report(TukeyHSD(model, "tension", conf.level = 0.90))
#' @export
report.TukeyHSD <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.TukeyHSD
#' @export
report_table.TukeyHSD <- function(x, ...) {
  results <- parameters::model_parameters(x, ...)
  ci <- attr(x, "conf.level")
  if ("CI" %in% names(results)) {
    results$CI <- ci
  }
  attr(results, "ci") <- ci
  as.report_table(results)
}

#' @rdname report.TukeyHSD
#' @export
report_text.TukeyHSD <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }

  ci <- attr(table, "ci", exact = TRUE)
  if (is.null(ci)) {
    ci <- attr(x, "conf.level")
  }

  comparisons <- paste0(
    "  - ",
    table$Term,
    ": ",
    table$Contrast,
    " (difference = ",
    insight::format_value(table$Coefficient),
    ", ",
    insight::format_ci(table$CI_low, table$CI_high, ci = ci),
    ", Tukey-adjusted ",
    insight::format_p(table$p, stars = FALSE, digits = "apa"),
    ")."
  )
  results_text <- paste0(
    "Tukey's honestly significant difference test gave the following pairwise comparisons:\n\n",
    paste(comparisons, collapse = "\n")
  )
  as.report_text(results_text)
}
