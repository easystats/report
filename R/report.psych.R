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

  sentence <- paste0(
    "Cronbach's alpha was ",
    insight::format_value(total$raw_alpha, digits = 2),
    " (standardized alpha = ",
    insight::format_value(total$std.alpha, digits = 2),
    ", average inter-item correlation = ",
    insight::format_value(total$average_r, digits = 2)
  )
  if (!is.null(feldt)) {
    sentence <- paste0(
      sentence,
      ", ",
      insight::format_ci(feldt[["lower"]], feldt[["upper"]], ci = 0.95, digits = 2),
      " (Feldt)"
    )
  }
  sentence <- paste0(sentence, ")")
  if (!is.null(n_items)) {
    sentence <- paste0(sentence, " for ", n_items, " items")
  }
  as.report_text(paste0(sentence, "."))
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
  # psych stores the pairs of variables column by column. For one set of
  # variables, these are the cells below the diagonal.
  symmetric <- isTRUE(x$sym)
  cells <- which(if (symmetric) lower.tri(x$r) else !is.na(row(x$r)), arr.ind = TRUE)
  row_names <- rownames(x$r)[cells[, 1L]]
  col_names <- colnames(x$r)[cells[, 2L]]
  results <- data.frame(
    Parameter1 = if (symmetric) col_names else row_names,
    Parameter2 = if (symmetric) row_names else col_names,
    r = x$r[cells],
    stringsAsFactors = FALSE
  )
  # `x$ci` is missing for `corr.test(ci = FALSE)`
  if (!is.null(x$ci)) {
    results$CI <- NA_real_
    results$CI_low <- x$ci$lower
    results$CI_high <- x$ci$upper
  }
  results$p <- x$p[cells]
  # p-values adjusted for multiple comparisons are above the diagonal, or in
  # `x$p.adj` for two sets of variables
  results$p_adjusted <- if (symmetric) x$p[cells[, 2:1, drop = FALSE]] else as.vector(x$p.adj)
  results$n <- if (length(x$n) == 1L) as.vector(x$n) else x$n[cells]
  if ("CI" %in% names(results)) {
    results$CI <- .corr_test_ci_level(results)
  }
  as.report_table(results, adjust = x$adjust, method = .corr_test_method(x))
}

# The object stores no confidence level. The intervals are symmetric on the
# scale of Fisher's z, so the level follows from their width.
.corr_test_ci_level <- function(results) {
  z <- (atanh(results$CI_high) - atanh(results$r)) * sqrt(results$n - 3)
  z <- z[is.finite(z)]
  if (length(z) == 0L) {
    return(NA_real_)
  }
  round(2 * stats::pnorm(z[1L]) - 1, 3)
}

# The method is stored in the call only. Returns `NA` if it is not a string.
.corr_test_method <- function(x) {
  method <- x$Call$method
  if (is.null(method)) {
    return("pearson")
  }
  if (!is.character(method)) {
    return(NA_character_)
  }
  match.arg(method, c("pearson", "kendall", "spearman"))
}

#' @rdname report.alpha
#' @export
report_text.corr.test <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  adjust <- attr(table, "adjust", exact = TRUE)
  method <- attr(table, "method", exact = TRUE)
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
  coefficient <- switch(method, spearman = "rho", kendall = "tau", "r")
  items <- paste0(
    "  - ",
    table$Parameter1,
    " and ",
    table$Parameter2,
    ": ",
    coefficient,
    " = ",
    insight::format_value(table$r),
    if ("CI_low" %in% names(table)) {
      paste0(", ", insight::format_ci(table$CI_low, table$CI_high, ci = table$CI[1L]))
    },
    ", ",
    p_text,
    ", n = ",
    table$n
  )
  label <- switch(method,
    pearson = "Pearson correlations",
    spearman = "Spearman correlations",
    kendall = "Kendall correlations",
    "The correlations"
  )
  as.report_text(paste0(
    label,
    " gave the following results:\n\n",
    paste(items, collapse = "\n")
  ))
}
