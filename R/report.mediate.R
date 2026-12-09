#' Report causal mediation analyses
#'
#' Create reports for causal mediation analyses from [mediation::mediate()].
#' The text names the treatment and the mediator and reports the average
#' causal mediation effect (ACME), the average direct effect (ADE), the total
#' effect, and the proportion mediated.
#'
#' @param x An object of class `mediate`.
#' @param table A table from [report_table()] for the same object.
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
report_table.mediate <- function(x, ...) {
  results <- parameters::model_parameters(x, ...)
  attr(results, "ci") <- x$conf.level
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

  stat <- function(parameter, label = "estimate") {
    par_row <- table[table$Parameter == parameter, ]
    paste0(
      label,
      " = ",
      insight::format_value(par_row$Estimate),
      ", ",
      insight::format_ci(par_row$CI_low, par_row$CI_high, ci = ci),
      ", ",
      insight::format_p(par_row$p, stars = FALSE, digits = "apa")
    )
  }
  significance <- function(parameter) {
    paste0(
      "statistically ",
      sub(
        "not significant",
        "non-significant",
        effectsize::interpret_p(table$p[table$Parameter == parameter]),
        fixed = TRUE
      )
    )
  }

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
    "). The average causal mediation effect (ACME) is ",
    significance("ACME"),
    " (",
    stat("ACME"),
    "). The average direct effect (ADE) is ",
    significance("ADE"),
    " (",
    stat("ADE"),
    "). The total effect is ",
    significance("Total Effect"),
    " (",
    stat("Total Effect"),
    "). The proportion mediated is ",
    insight::format_value(table$Estimate[table$Parameter == "Prop. Mediated"]),
    " (",
    insight::format_ci(
      table$CI_low[table$Parameter == "Prop. Mediated"],
      table$CI_high[table$Parameter == "Prop. Mediated"],
      ci = ci
    ),
    ", ",
    insight::format_p(
      table$p[table$Parameter == "Prop. Mediated"],
      stars = FALSE,
      digits = "apa"
    ),
    ")."
  )
  as.report_text(results_text)
}
