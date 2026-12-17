#' Reporting comparisons of predictions from `ggeffects`
#'
#' Create reports for the output of [ggeffects::test_predictions()], which
#' contains contrasts, slopes or other comparisons of adjusted predictions.
#'
#' @param x An object of class `ggcomparisons`, from
#'   [ggeffects::test_predictions()].
#' @param table A table from `report_table()`. Computed when `NULL`.
#' @param ... Arguments passed by `report()` to `report_table()` and
#'   `report_text()`, and by `report_text()` to `report_table()` when needed.
#'
#' @examplesIf requireNamespace("ggeffects", quietly = TRUE)
#' \donttest{
#' library(ggeffects)
#' d <- mtcars
#' d$cyl <- factor(d$cyl)
#' model <- lm(mpg ~ cyl + wt, data = d)
#' report(test_predictions(model, "cyl"))
#' }
#' @return An object of class [report()].
#' @export
report.ggcomparisons <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.ggcomparisons
#' @export
report_table.ggcomparisons <- function(x, ...) {
  results <- as.data.frame(x)
  for (a in c("estName", "test", "p_adjust", "ci_level")) {
    attr(results, a) <- attr(x, a, exact = TRUE)
  }
  as.report_table(results)
}

#' @rdname report.ggcomparisons
#' @export
report_text.ggcomparisons <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  results <- as.data.frame(table)
  ci <- attr(table, "ci_level", exact = TRUE)
  if (is.null(ci)) {
    ci <- 0.95
  }
  columns <- names(results)
  ci_low <- match("conf.low", columns)
  if (is.na(ci_low) || ci_low < 2L || !all(c("conf.high", "p.value") %in% columns)) {
    insight::format_error(
      "`table` must contain an estimate column immediately before `conf.low`, plus `conf.high` and `p.value` columns."
    )
  }
  # Columns before the estimate hold the labels of the compared levels
  estimate <- columns[ci_low - 1L]
  label_columns <- columns[seq_len(ci_low - 2L)]

  label_text <- if (length(label_columns) > 0L) {
    do.call(
      paste,
      c(
        lapply(label_columns, function(l) paste0(l, " = ", results[[l]])),
        sep = ", "
      )
    )
  } else {
    rep("Overall", nrow(results))
  }

  comparison_lines <- paste0(
    "  - ",
    label_text,
    ": ",
    estimate,
    " = ",
    insight::format_value(results[[estimate]]),
    ", ",
    insight::format_ci(results$conf.low, results$conf.high, ci = ci),
    ", ",
    insight::format_p(results$p.value, stars = FALSE, digits = "apa")
  )

  test <- attr(table, "test", exact = TRUE)
  adjust <- attr(table, "p_adjust", exact = TRUE)
  intro <- paste0(
    "Comparisons of adjusted predictions",
    if (!is.null(test) && is.character(test)) {
      paste0(" (test: ", test, ")")
    },
    if (!is.null(adjust) && is.character(adjust)) {
      if (adjust == "none") {
        " without p-value adjustment"
      } else {
        paste0(" with ", adjust, " p-value adjustment")
      }
    },
    " gave the following results:\n\n"
  )
  as.report_text(paste0(intro, paste(comparison_lines, collapse = "\n")))
}
