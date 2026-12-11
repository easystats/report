#' Report objects of the psych package
#'
#' Report Cronbach's alpha from [psych::alpha()] and the correlation matrices
#' from [psych::corr.test()]. The tables are data frames with the values stored
#' in the objects.
#'
#' @param x An object of class `alpha` or `corr.test` from the psych package.
#' @param table A table from [report_table()] for the same object.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examplesIf requireNamespace("psych", quietly = TRUE)
#' x <- psych::alpha(attitude, check.keys = FALSE)
#' report(x)
#'
#' report(psych::corr.test(mtcars[, 1:3]))
#' @export
report.alpha <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.alpha
#' @export
report_table.alpha <- function(x, ...) {
  results <- as.data.frame(x$total)
  if (!is.null(x$feldt)) {
    attr(results, "feldt") <- c(
      lower = x$feldt$lower.ci$raw_alpha,
      upper = x$feldt$upper.ci$raw_alpha
    )
  }
  attr(results, "n_items") <- x$nvar
  as.report_table(results)
}

#' @rdname report.alpha
#' @export
report_text.alpha <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  total <- as.data.frame(table)
  n_items <- attr(table, "n_items", exact = TRUE)
  feldt <- attr(table, "feldt", exact = TRUE)

  text <- paste0(
    "Cronbach's alpha was ",
    insight::format_value(total$raw_alpha, digits = 2),
    " (standardized alpha = ",
    insight::format_value(total$std.alpha, digits = 2),
    ", average inter-item correlation = ",
    insight::format_value(total$average_r, digits = 2)
  )
  if (!is.null(feldt)) {
    text <- paste0(
      text,
      ", ",
      insight::format_ci(feldt[["lower"]], feldt[["upper"]], ci = 0.95, digits = 2),
      " (Feldt)"
    )
  }
  text <- paste0(text, ")")
  if (!is.null(n_items)) {
    text <- paste0(text, " for ", n_items, " items")
  }
  as.report_text(paste0(text, "."))
}


# corr.test ---------------------------------------------------------------

#' @rdname report.alpha
#' @export
report.corr.test <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.alpha
#' @export
report_table.corr.test <- function(x, ...) {
  results <- as.data.frame(x$ci)
  names(results) <- c("CI_low", "r", "CI_high", "p")
  pairs <- strsplit(rownames(results), "-", fixed = TRUE)
  results <- cbind(
    Parameter1 = vapply(pairs, `[`, character(1), 1),
    Parameter2 = vapply(pairs, `[`, character(1), 2),
    results,
    row.names = NULL
  )
  n <- x$n
  results$n <- if (length(n) == 1) {
    n
  } else {
    n[cbind(match(results$Parameter1, rownames(n)), match(results$Parameter2, colnames(n)))]
  }
  # p-values adjusted for multiple comparisons are in the upper triangle
  idx <- cbind(match(results$Parameter1, rownames(x$p)), match(results$Parameter2, colnames(x$p)))
  results$p_adjusted <- pmax(x$p[idx], x$p[idx[, 2:1, drop = FALSE]])
  attr(results, "adjust") <- x$adjust
  as.report_table(results)
}

#' @rdname report.alpha
#' @export
report_text.corr.test <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  adjust <- attr(table, "adjust", exact = TRUE)
  table <- as.data.frame(table)

  p_text <- insight::format_p(table$p, stars = FALSE, digits = "apa")
  if (!is.null(adjust) && adjust != "none") {
    p_text <- paste0(
      p_text,
      ", ",
      adjust,
      "-adjusted ",
      insight::format_p(table$p_adjusted, stars = FALSE, digits = "apa")
    )
  }
  lines <- paste0(
    "  - ",
    table$Parameter1,
    " and ",
    table$Parameter2,
    ": r = ",
    insight::format_value(table$r),
    ", ",
    insight::format_ci(table$CI_low, table$CI_high, ci = 0.95),
    ", ",
    p_text,
    ", n = ",
    table$n
  )
  as.report_text(paste0(
    "Pearson correlations gave the following results:\n\n",
    paste(lines, collapse = "\n")
  ))
}
