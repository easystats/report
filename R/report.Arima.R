#' Reporting ARIMA models
#'
#' Create reports for ARIMA models fitted with [stats::arima()] or
#' `forecast::Arima()`.
#'
#' @param x An object of class `Arima`.
#' @param table A table from `report_table()`. Only used by `report_text()`.
#'   Computed when `NULL`.
#' @param ... Arguments passed to [parameters::model_parameters()].
#'
#' @examples
#' model <- arima(lh, order = c(1, 0, 0))
#' report(model)
#' @return An object of class [report()].
#' @export
report.Arima <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.Arima
#' @export
report_table.Arima <- function(x, ...) {
  as.report_table(parameters::model_parameters(x, ...))
}

#' @rdname report.Arima
#' @export
report_text.Arima <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  params <- as.data.frame(table)
  ci <- attributes(table)$ci
  if (is.null(ci)) {
    ci <- 0.95
  }

  # arma = c(p, q, P, Q, period, d, D)
  arma <- x$arma
  order_text <- paste0("ARIMA(", arma[1], ",", arma[6], ",", arma[2], ")")
  if (any(arma[c(3, 4, 7)] > 0)) {
    order_text <- paste0(
      order_text,
      "(",
      arma[3],
      ",",
      arma[7],
      ",",
      arma[4],
      ")[",
      arma[5],
      "]"
    )
  }

  significance <- effectsize::interpret_p(
    params$p,
    rules = effectsize::rules(
      0.05,
      c("statistically significant", "not statistically significant")
    )
  )
  # stats::arima() gives z values, forecast::Arima() gives t values
  if ("z" %in% names(params)) {
    stat_text <- paste0("z = ", insight::format_value(params$z))
  } else {
    stat_text <- paste0(
      "t(",
      insight::format_value(params$df_error, protect_integers = TRUE),
      ") = ",
      insight::format_value(params$Statistic)
    )
  }
  ci_text <- if (!is.null(params$CI_low) && !is.null(params$CI_high)) {
    paste0(", ", insight::format_ci(params$CI_low, params$CI_high, ci = ci))
  } else {
    ""
  }
  coef_text <- paste0(
    "beta = ",
    insight::format_value(params$Coefficient),
    ci_text,
    ", ",
    stat_text,
    ", ",
    insight::format_p(params$p, stars = FALSE, digits = "apa")
  )
  param_text <- paste0(
    "  - The coefficient ",
    params$Parameter,
    " is ",
    significance,
    " and ",
    effectsize::interpret_direction(params$Coefficient),
    " (",
    coef_text,
    ")"
  )

  n_obs <- x$nobs
  method <- x$call$method
  if (is.null(method)) {
    method <- "CSS-ML"
  }
  # arima() switches from CSS-ML to ML when observations are missing.
  if (identical(method, "CSS-ML") && anyNA(x$residuals)) {
    method <- "ML"
  }
  method_text <- switch(if (is.character(method) && length(method) == 1L) method else "",
    "CSS-ML" = " (estimated using conditional sum of squares followed by maximum likelihood)",
    ML = " (estimated using maximum likelihood)",
    CSS = " (estimated using conditional sum of squares)",
    ""
  )
  results_text <- paste0(
    "We fitted an ",
    order_text,
    " model to a time series of ",
    n_obs,
    " observations",
    method_text,
    ". Within this model:\n\n",
    paste(param_text, collapse = "\n")
  )
  as.report_text(results_text)
}
