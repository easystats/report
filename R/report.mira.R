#' Reporting models fitted to multiply imputed data
#'
#' Create reports for pooled models fitted to multiply imputed data, as
#' returned by [mice::with.mids()]. The estimates are pooled across the
#' imputed datasets with Rubin's rules by [parameters::model_parameters()].
#'
#' @param x An object of class `mira`, from [mice::with.mids()].
#' @param table Table of pooled parameters. Computed by `report_table()` when
#'   `NULL`.
#' @param ... Arguments passed to [parameters::model_parameters()].
#'
#' @examplesIf requireNamespace("mice", quietly = TRUE)
#' \donttest{
#' library(mice)
#' imp <- mice(nhanes, m = 5, printFlag = FALSE, seed = 1)
#' fit <- with(imp, lm(chl ~ age + bmi))
#' report(fit)
#' }
#' @return An object of class [report()].
#' @export
report.mira <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.mira
#' @export
report_table.mira <- function(x, ...) {
  results <- parameters::model_parameters(x, ...)
  as.report_table(results)
}

#' @rdname report.mira
#' @export
report_text.mira <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  params <- as.data.frame(table)
  analyses <- x$analyses
  first <- analyses[[1]]
  info <- insight::model_info(first, verbose = FALSE)
  model_name <- if (isTRUE(info$is_linear)) {
    "linear model"
  } else if (isTRUE(info$is_logit)) {
    "logistic model"
  } else {
    paste(class(first)[1], "model")
  }
  model_formula <- format_formula(first)
  ci <- attributes(table)$ci
  if (is.null(ci)) {
    ci <- 0.95
  }

  statistic <- intersect(c("t", "z", "Statistic"), names(params))[1]
  df_error <- if ("df_error" %in% names(params)) params$df_error else NULL
  stat_label <- if (is.na(statistic) || statistic == "Statistic") "t" else statistic
  stat_text <- if (is.na(statistic)) {
    rep("", nrow(params))
  } else {
    paste0(
      ", ",
      stat_label,
      if (!is.null(df_error)) paste0("(", insight::format_value(df_error), ")"),
      " = ",
      insight::format_value(params[[statistic]])
    )
  }

  is_intercept <- params$Parameter == "(Intercept)"
  direction <- effectsize::interpret_direction(params$Coefficient)
  significance <- effectsize::interpret_p(
    params$p,
    rules = effectsize::rules(
      0.05,
      c("statistically significant", "not statistically significant")
    )
  )
  coef_text <- paste0(
    "beta = ",
    insight::format_value(params$Coefficient),
    ", ",
    insight::format_ci(params$CI_low, params$CI_high, ci = ci),
    stat_text,
    ", ",
    insight::format_p(params$p, stars = FALSE, digits = "apa")
  )
  param_text <- paste0(
    "  - The effect of ",
    params$Parameter,
    " is ",
    significance,
    " and ",
    direction,
    " (",
    coef_text,
    ")"
  )
  param_text[is_intercept] <- paste0(
    "  - The intercept is at ",
    insight::format_value(params$Coefficient[is_intercept]),
    " (",
    sub("^beta = [^,]*, ", "", coef_text[is_intercept]),
    ")"
  )

  results_text <- paste0(
    "We fitted a ",
    model_name,
    " to each of ",
    length(analyses),
    " imputed datasets and pooled the estimates with Rubin's rules (",
    model_formula,
    "). Within the pooled model:\n\n",
    paste(param_text, collapse = "\n")
  )
  as.report_text(results_text)
}
