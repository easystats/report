#' Report geographically weighted regression models
#'
#' Report a geographically weighted regression fitted with [spgwr::gwr()].
#' The report describes the kernel, the bandwidth, the number of observations
#' and, if the model was fitted with `hatmatrix = TRUE`, the fit statistics.
#' It summarizes the local coefficient estimates of each predictor by their
#' minimum, quartiles and maximum, next to the global coefficient of the
#' corresponding linear model.
#'
#' @param x An object of class `gwr`, created by [spgwr::gwr()].
#' @param table A table from [report_table()] for the same model.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @details The effective number of parameters is the trace of the hat matrix.
#'   The quasi-global R2 is `1 - RSS / TSS` with the residual sum of squares of
#'   the local fits. The summary of the local coefficients uses the estimates
#'   at the data points, or at the fit points if they were supplied.
#'
#' @examplesIf requireNamespace("spgwr", quietly = TRUE)
#' data(georgia, package = "spgwr")
#' model <- spgwr::gwr(
#'   PctBach ~ PctEld + PctRural,
#'   data = gSRDF, bandwidth = 150000, hatmatrix = TRUE
#' )
#' report(model)
#' @export
report.gwr <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.gwr
#' @export
report_table.gwr <- function(x, ...) {
  m <- length(stats::coef(x$lm))
  coefs_local <- as.data.frame(x$SDF)[, 1 + seq_len(m), drop = FALSE]
  coefs_local <- stats::na.omit(coefs_local)
  qs <- t(apply(coefs_local, 2, stats::quantile, probs = c(0, 0.25, 0.5, 0.75, 1)))
  out <- data.frame(
    Parameter = names(stats::coef(x$lm)),
    Min = qs[, 1],
    Q1 = qs[, 2],
    Median = qs[, 3],
    Q3 = qs[, 4],
    Max = qs[, 5],
    Global = unname(stats::coef(x$lm)),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
  as.report_table(out)
}

#' @rdname report.gwr
#' @export
report_text.gwr <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }

  kernel_name <- switch(sub("^.*::", "", x$gweight),
    gwr.Gauss = "Gaussian",
    gwr.bisquare = "bisquare",
    gwr.tricube = "tricube",
    x$gweight
  )
  n <- length(x$lm$residuals)
  bandwidth <- if (is.null(x$adapt)) {
    paste0("a fixed bandwidth of ", format(signif(x$bandwidth, 6), scientific = FALSE))
  } else {
    paste0(
      "an adaptive bandwidth covering a quantile of ",
      insight::format_value(x$adapt), " of the observations (about ",
      floor(x$adapt * n), ")"
    )
  }
  description <- paste0(
    "We fitted a geographically weighted regression (",
    .format_formula_expression(x$this.call$formula),
    ") to ", n, " observations, using a ", kernel_name, " kernel with ", bandwidth, "."
  )
  if (isTRUE(x$hatmatrix)) {
    r <- x$results
    description <- paste0(
      description,
      " The model has ", insight::format_value(r$v1),
      " effective parameters, a residual sum of squares of ",
      insight::format_value(r$rss), ", a quasi-global R2 of ",
      insight::format_value(1 - r$rss / x$gTSS), ", and an AICc of ",
      insight::format_value(r$AICb), "."
    )
  }

  coefs <- paste0(
    "  - ", table$Parameter, ": min = ", insight::format_value(table$Min),
    ", median = ", insight::format_value(table$Median),
    ", max = ", insight::format_value(table$Max),
    " (global = ", insight::format_value(table$Global), ")"
  )
  results_text <- paste0(
    description,
    "\n\nThe local coefficients had the following distributions:\n\n",
    paste(coefs, collapse = "\n")
  )
  as.report_text(results_text)
}
