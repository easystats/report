#' Report causal mediation analyses
#'
#' Create reports for causal mediation analyses from [mediation::mediate()].
#' The text names the treatment and the mediator and reports the average
#' causal mediation effect (ACME), the average direct effect (ADE), the total
#' effect, and the proportion mediated. When the effects differ between the
#' control and treated conditions (nonlinear outcome models or
#' treatment-mediator interactions), the text reports their averages.
#'
#' @param x An object of class `mediate`.
#' @param table A table from [report_table()] for the same object.
#' @param ci Confidence level of the intervals. Defaults to the `conf.level`
#'   used in [mediation::mediate()].
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examplesIf requireNamespace("mediation", quietly = TRUE)
#' \donttest{
#' library(mediation)
#' data(jobs)
#' b <- lm(job_seek ~ treat + econ_hard + sex + age, data = jobs)
#' c <- lm(depress2 ~ treat + job_seek + econ_hard + sex + age, data = jobs)
#' model <- mediate(b, c, sims = 50, treat = "treat", mediator = "job_seek")
#' report(model)
#' }
#' @export
report.mediate <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.mediate
#' @export
report_table.mediate <- function(x, ci = x$conf.level, ...) {
  results <- parameters::model_parameters(x, ci = ci, ...)
  attr(results, "ci") <- ci
  as.report_table(results)
}

#' @rdname report.mediate
#' @export
report_text.mediate <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  ci <- attr(table, "ci", exact = TRUE)
  if (is.null(ci)) {
    ci <- x$conf.level
  }

  # Nonlinear outcome models and treatment-mediator interactions yield
  # separate effects for the control and treated conditions. Report their
  # averages in that case.
  averaged <- !"ACME" %in% table$Parameter
  get_row <- function(parameter) {
    if (averaged && parameter != "Total Effect") {
      parameter <- paste0(parameter, " (average)")
    }
    table[table$Parameter == parameter, ]
  }

  ci_p <- function(par_row) {
    paste0(
      insight::format_ci(par_row$CI_low, par_row$CI_high, ci = ci),
      ", ",
      insight::format_p(par_row$p, stars = FALSE, digits = "apa")
    )
  }
  effect <- function(parameter) {
    par_row <- get_row(parameter)
    paste0(
      "statistically ",
      sub(
        "not significant",
        "non-significant",
        effectsize::interpret_p(par_row$p),
        fixed = TRUE
      ),
      " (estimate = ",
      insight::format_value(par_row$Estimate),
      ", ",
      ci_p(par_row),
      ")"
    )
  }
  prop_mediated <- get_row("Prop. Mediated")

  method <- if (isTRUE(x$boot)) {
    paste0("nonparametric bootstrap, ", x$sims, " simulations")
  } else {
    paste0("quasi-Bayesian approximation, ", x$sims, " simulations")
  }

  results_text <- paste0(
    "We conducted a causal mediation analysis of the effect of ",
    x$treat,
    " on ",
    insight::find_response(x$model.y),
    " through the mediator ",
    x$mediator,
    " (",
    method,
    "). ",
    if (averaged) {
      paste0(
        "The ACME, the ADE and the proportion mediated are averaged over ",
        "the control and treated conditions. "
      )
    },
    "The average causal mediation effect (ACME) is ",
    effect("ACME"),
    ". The average direct effect (ADE) is ",
    effect("ADE"),
    ". The total effect is ",
    effect("Total Effect"),
    ". The proportion mediated is ",
    insight::format_value(prop_mediated$Estimate),
    " (",
    ci_p(prop_mediated),
    ")."
  )
  as.report_text(results_text)
}
