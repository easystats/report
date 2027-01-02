#' Report exponential smoothing state space models
#'
#' Create reports for models fitted by [forecast::ets()], including the
#' fitted models returned by [forecast::ses()], [forecast::holt()] and
#' [forecast::hw()]. The report describes the model structure, smoothing
#' parameters (including fixed values), reconstructed initial states, and available
#' information criteria and innovation variance (Sigma2). It does not treat the
#' smoothing parameters as regression coefficients or forecast intervals as
#' parameter confidence intervals.
#'
#' @param x An object of class `ets`, or an object of class `forecast` whose
#'   fitted model is an `ets` object.
#' @param table A table from [report_table()] for the same fitted model.
#' @param include_diagnostic Logical, whether to compute an unadjusted
#'   Ljung-Box test on the model's innovation residuals. The default lag is
#'   the smaller of 10 (twice the series frequency for seasonal series) and
#'   one fifth of the number of residuals, rounded to the nearest integer.
#'   The test is omitted if this lag is less than one or if the residuals
#'   are nonfinite or constant. No model degrees-of-freedom correction is
#'   applied, as in `forecast::checkresiduals()` for ETS models. This is a
#'   descriptive in-sample diagnostic, not a validation of forecast accuracy.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examplesIf requireNamespace("forecast", quietly = TRUE)
#' model <- forecast::ets(AirPassengers, model = "AAA")
#' report(model)
#' report_table(model)
#' report(forecast::ses(Nile, h = 5))
#' @export
report.ets <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.ets
#' @export
report_table.ets <- function(x, include_diagnostic = TRUE, ...) {
  # These are fitted quantities on the model scale, not regression effects.
  smoothing <- x$par[names(x$par) %in% c("alpha", "beta", "gamma", "phi")]
  # The optimizer stores only independent seasonal states in x$par.
  # The reconstructed initial state is complete and consistently named.
  results <- data.frame(
    Parameter = c(names(smoothing), names(x$initstate)),
    Value = unname(c(smoothing, x$initstate)),
    Component = c(
      rep("Smoothing parameter", length(smoothing)),
      rep("Initial state", length(x$initstate))
    ),
    stringsAsFactors = FALSE
  )

  fit <- c(AIC = x$aic, AICc = x$aicc, BIC = x$bic, Sigma2 = x$sigma2)
  fit <- fit[is.finite(fit)]
  if (length(fit)) {
    results <- rbind(
      results,
      data.frame(Parameter = names(fit), Value = unname(fit), Component = "Model fit")
    )
  }
  if (isTRUE(include_diagnostic)) {
    residuals <- as.numeric(x$residuals)
    n <- length(residuals)
    period <- stats::frequency(x$x)
    variance <- stats::var(residuals)
    lag <- min(if (period > 1) 2 * period else 10, round(n / 5))
    if (
      lag >= 1 && n > lag && all(is.finite(residuals)) &&
        is.finite(variance) && variance > 0
    ) {
      test <- stats::Box.test(residuals, lag = lag, type = "Ljung-Box", fitdf = 0)
      values <- c(
        Ljung_Box_Q = unname(test$statistic),
        Ljung_Box_df = unname(test$parameter),
        Ljung_Box_p = test$p.value
      )
      if (all(is.finite(values))) {
        results <- rbind(
          results,
          data.frame(
            Parameter = names(values), Value = unname(values), Component = "Residual diagnostic"
          )
        )
      }
    }
  }
  as.report_table(results)
}

#' @rdname report.ets
#' @export
report_text.ets <- function(x, table = NULL, include_diagnostic = TRUE, ...) {
  if (is.null(table)) {
    table <- report_table(x, include_diagnostic = include_diagnostic, ...)
  }
  describe <- function(component) {
    rows <- table[table$Component == component, , drop = FALSE]
    paste0(rows$Parameter, " = ", insight::format_value(rows$Value), collapse = ", ")
  }

  results_text <- paste0(
    "We fitted an exponential smoothing model (", x$method, ")",
    " to a time series with ", sum(!is.na(x$x)), " observed values"
  )
  if (anyNA(x$x)) {
    results_text <- paste0(results_text, " (", sum(is.na(x$x)), " missing)")
  }
  results_text <- paste0(results_text, ".")
  components <- x$components
  labels <- c(A = "additive", M = "multiplicative", N = "no")
  trend <- paste0(
    if (identical(components[4], "TRUE")) "damped " else "",
    labels[components[2]], " trend"
  )
  seasonality <- paste0(labels[components[3]], " seasonality")
  if (components[3] != "N") {
    seasonality <- paste0(seasonality, " (period = ", x$m, ")")
  }
  results_text <- paste0(
    results_text, " The model used ", labels[components[1]], " errors, ",
    trend, " and ", seasonality, "."
  )
  if (!is.null(x$lambda) && is.finite(x$lambda)) {
    results_text <- paste0(
      results_text, " A Box-Cox transformation was applied (lambda = ",
      insight::format_value(x$lambda), ")."
    )
  }
  if (any(table$Component == "Smoothing parameter")) {
    results_text <- paste0(
      results_text, " The smoothing parameters were ", describe("Smoothing parameter"), "."
    )
  }
  if (any(table$Component == "Initial state")) {
    results_text <- paste0(
      results_text, " The initial states were ", describe("Initial state"), "."
    )
  }
  if (any(table$Component == "Model fit")) {
    results_text <- paste0(
      results_text, " Available fit measures on the model scale were ", describe("Model fit"), "."
    )
  }
  if (identical(x$components[1], "M")) {
    results_text <- paste0(
      results_text, " Multiplicative-error innovations are relative errors."
    )
  }
  if (any(table$Component == "Residual diagnostic")) {
    diagnostic <- stats::setNames(table$Value, table$Parameter)
    results_text <- paste0(
      results_text,
      " An unadjusted Ljung-Box test of the model-scale innovation residuals gave Q(",
      diagnostic[["Ljung_Box_df"]],
      ") = ", insight::format_value(diagnostic[["Ljung_Box_Q"]]), ", ",
      insight::format_p(diagnostic[["Ljung_Box_p"]], stars = FALSE, digits = "apa"), "."
    )
  }
  as.report_text(results_text)
}

#' @rdname report.ets
#' @export
report.forecast <- function(x, ...) {
  if (!inherits(x$model, "ets")) {
    return(NextMethod())
  }
  report(x$model, ...)
}

#' @rdname report.ets
#' @export
report_table.forecast <- function(x, ...) {
  if (!inherits(x$model, "ets")) {
    return(NextMethod())
  }
  report_table(x$model, ...)
}

#' @rdname report.ets
#' @export
report_text.forecast <- function(x, ...) {
  if (!inherits(x$model, "ets")) {
    return(NextMethod())
  }
  report_text(x$model, ...)
}
