#' Reports of Structural Equation Models (SEM)
#'
#' Create a report for `lavaan` objects.
#'
#' @param x Object of class `lavaan`.
#' @param table A table from [report_table()] for the same model.
#' @param table A table from [report_table()] for the same model.
#' @inheritParams report
#' @inheritParams report.htest
#' @inheritParams report.lm
#'
#' @inherit report return seealso
#'
#' @examplesIf requireNamespace("lavaan", quietly = TRUE)
#' \donttest{
#' # Structural Equation Models (SEM)
#' library(lavaan)
#' structure <- "ind60 =~ x1 + x2 + x3
#'               dem60 =~ y1 + y2 + y3
#'               dem60 ~ ind60"
#' model <- lavaan::sem(structure, data = PoliticalDemocracy)
#' r <- report(model)
#' r
#' summary(r)
#' as.data.frame(r)
#' summary(as.data.frame(r))
#'
#' # Specific reports
#' suppressWarnings(report_table(model))
#' suppressWarnings(report_performance(model))
#' }
#' @return An object of class [report()].
#' @export
report.lavaan <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}


#' @export
report_table.lavaan <- function(x, ...) {
  parameters <- parameters::model_parameters(x, ci_random = FALSE, ...)
  lavaan_table <- as.data.frame(parameters)
  lavaan_table$Parameter <- paste(
    lavaan_table$To,
    lavaan_table$Operator,
    lavaan_table$From
  )
  lavaan_table <- datawizard::data_remove(
    lavaan_table,
    c("To", "Operator", "From")
  )
  lavaan_table <- datawizard::data_reorder(lavaan_table, "Parameter")

  # Combine -----
  # Add performance
  performance <- performance::model_performance(x, ...)
  lavaan_table <- .combine_tables_performance(lavaan_table, performance)
  lavaan_table <- lavaan_table[
    !tolower(lavaan_table$Parameter) %in%
      c("baseline", "baseline_df", "baseline_p"),
  ]

  # Clean -----
  # Rename some columns

  # Shorten ----
  table_full <- datawizard::data_remove(lavaan_table, "SE")
  lavaan_table <- datawizard::data_remove(
    table_full,
    select = "(_CI_low|_CI_high)$",
    regex = TRUE
  )
  lavaan_table <- lavaan_table[
    !lavaan_table$Parameter %in%
      c(
        "AIC",
        "BIC",
        "RMSEA"
      ),
  ]

  # Prepare -----
  out <- as.report_table(
    table_full,
    summary = lavaan_table,
    performance = performance,
    parameters = parameters,
    ...
  )
  # Add attributes from params table
  for (att in "ci") {
    attr(out, att) <- attributes(parameters)[[att]]
  }

  out
}


#' @rdname report.lavaan
#' @export
report_model.lavaan <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  components <- table$Component[!is.na(table$Component)]
  latent <- lavaan::lavNames(x, "lv")
  observed <- lavaan::lavNames(x, "ov")
  n_obs <- sum(lavaan::lavInspect(x, "nobs"))
  estimator <- x@Options$estimator

  text_full <- paste0(
    "We fitted a structural equation model (estimator = ",
    estimator,
    ") to ",
    n_obs,
    " observations. The model includes ",
    length(observed),
    " observed variables (",
    toString(observed),
    ")"
  )
  if (length(latent) > 0) {
    text_full <- paste0(
      text_full,
      ", ",
      length(latent),
      " latent variables (",
      toString(latent),
      ")"
    )
  }
  count <- function(component, singular, plural) {
    n <- sum(components == component)
    if (n == 0) {
      return(NULL)
    }
    paste0(n, " ", if (n == 1) singular else plural)
  }
  elements <- c(
    count("Loading", "factor loading", "factor loadings"),
    count("Regression", "regression path", "regression paths"),
    count("Correlation", "covariance", "covariances")
  )
  if (length(elements) > 0) {
    text_full <- paste0(
      text_full,
      " and estimates ",
      datawizard::text_concatenate(elements)
    )
  }
  text_full <- paste0(text_full, ".")
  text_short <- paste0(
    "We fitted a structural equation model (",
    estimator,
    ", N = ",
    n_obs,
    ")."
  )
  as.report_model(text_full, summary = text_short, ...)
}


#' @rdname report.lavaan
#' @export
report_parameters.lavaan <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  params <- attributes(table)$parameters
  params <- as.data.frame(params)
  ci <- attributes(table)$ci
  if (is.null(ci)) {
    ci <- 0.95
  }

  statistics <- function(par_row) {
    paste0(
      "b = ",
      insight::format_value(par_row$Coefficient),
      ", ",
      insight::format_ci(par_row$CI_low, par_row$CI_high, ci = ci),
      ", z = ",
      insight::format_value(par_row$z),
      ", ",
      insight::format_p(par_row$p)
    )
  }
  evaluation <- function(par_row) {
    paste0(
      "statistically ",
      sub(
        "not significant",
        "non-significant",
        effectsize::interpret_p(par_row$p),
        fixed = TRUE
      ),
      " and ",
      if (par_row$Coefficient < 0) "negative" else "positive"
    )
  }

  text_full <- character(0)
  for (i in seq_len(nrow(params))) {
    par_row <- params[i, ]
    component <- par_row$Component
    if (
      is.na(component) ||
        !component %in% c("Loading", "Regression", "Correlation")
    ) {
      next
    }
    # Parameters fixed by the model specification have no test statistic
    fixed <- is.na(par_row$z)
    if (component == "Loading") {
      subject <- paste0(
        "The loading of ",
        par_row$From,
        " on the latent variable ",
        par_row$To
      )
    } else if (component == "Regression") {
      subject <- paste0("The effect of ", par_row$From, " on ", par_row$To)
    } else {
      subject <- paste0(
        "The covariance between ",
        par_row$To,
        " and ",
        par_row$From
      )
    }
    if (fixed) {
      text_full <- c(
        text_full,
        paste0(
          subject,
          " is fixed to ",
          insight::format_value(par_row$Coefficient)
        )
      )
    } else {
      text_full <- c(
        text_full,
        paste0(
          subject,
          " is ",
          evaluation(par_row),
          " (",
          statistics(par_row),
          ")"
        )
      )
    }
  }
  as.report_parameters(
    text_full,
    summary = text_full,
    table = table,
    ...
  )
}


#' @rdname report.lavaan
#' @export
report_text.lavaan <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  model <- report_model(x, table = table, ...)
  params <- report_parameters(x, table = table, ...)
  perf <- report_performance(x, table = table, ...)

  text_full <- paste0(
    as.character(model),
    "\n\n",
    as.character(perf),
    "\n\nWithin this model:\n\n",
    as.character(params)
  )
  text_short <- paste0(
    as.character(summary(model)),
    " ",
    as.character(summary(perf)),
    "\n\nWithin this model:\n\n",
    as.character(params)
  )
  as.report_text(text_full, summary = text_short)
}


#' @rdname report.lavaan
#' @export
report_performance.lavaan <- function(x, table = NULL, ...) {
  if (is.null(table) || is.null(attributes(table)$performance)) {
    table <- report_table(x, ...)
  }
  performance <- attributes(table)$performance

  # Chi2
  text_chi2 <- ""
  # saturated models have no p-value for the chi-squared test
  if (
    all(c("p_Chi2", "Chi2", "Chi2_df") %in% names(performance)) &&
      !is.na(performance$p_Chi2)
  ) {
    sig <- "significantly"
    if (performance$p_Chi2 > 0.05) {
      sig <- "not significantly"
    }
    text_chi2 <- paste0(
      text_chi2,
      "The model is ",
      sig,
      " different from a baseline model (Chi2(",
      insight::format_value(performance$Chi2_df, protect_integers = TRUE),
      ") = ",
      insight::format_value(performance$Chi2),
      ", ",
      insight::format_p(performance$p_Chi2),
      ")."
    )
  }

  perf_table <- effectsize::interpret(performance)
  text_full <- datawizard::text_paste(
    text_chi2,
    .text_performance_lavaan(perf_table),
    sep = " "
  )
  summary_text <- datawizard::text_paste(
    text_chi2,
    .text_performance_lavaan(perf_table[
      perf_table$Name %in% c("RMSEA", "CFI", "SRMR"),
    ]),
    sep = " "
  )

  as.report_performance(text_full, summary = summary_text)
}
