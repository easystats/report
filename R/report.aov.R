#' Reporting ANOVAs
#'
#' Create reports for ANOVA models.
#'
#' @param x Object of class `aov`, `anova` or `aovlist`.
#' @param include_intercept	Set to `TRUE` to include the intercept (relevant for type-3 ANOVA tables).
#' @param es_type Effect size to report: `"eta"` (default), `"omega"` or
#'   `"epsilon"`. The effect sizes are obtained from
#'   [parameters::model_parameters()]. Further arguments of
#'   [parameters::model_parameters()] such as `partial`, `generalized` and `ci`
#'   are passed on. Effect sizes of `aovlist` objects are computed with
#'   [effectsize::effectsize()].
#' @inheritParams report
#' @inheritParams report.htest
#' @inherit report return seealso
#'
#' @examples
#' data <- iris
#' data$Cat1 <- rep(c("A", "B"), length.out = nrow(data))
#'
#' model <- aov(Sepal.Length ~ Species * Cat1, data = data)
#' r <- report(model)
#' r
#' summary(r)
#' as.data.frame(r)
#' summary(as.data.frame(r))
#'
#' # Omega squared instead of eta squared
#' report(model, es_type = "omega", partial = FALSE)
#' @return An object of class [report()].
#' @export
report.aov <- function(x, ...) {
  results_table <- report_table(x, ...)
  result_text <- report_text(x, table = results_table, ...)

  as.report(result_text, table = results_table, ...)
}

#' @export
report.anova <- report.aov

#' @export
report.aovlist <- report.aov


# report_effectsize -------------------------------------------------------

#' @rdname report.aov
#' @inheritParams report.lm
#' @export
report_effectsize.aov <- function(
  x,
  include_intercept = FALSE,
  es_type = NULL,
  ...
) {
  results_table <- .effectsize_table_aov(
    x,
    include_intercept = include_intercept,
    es_type = es_type,
    ...
  )
  estimate <- names(results_table)[effectsize::is_effectsize_name(names(
    results_table
  ))]

  interpret <- switch(
    estimate,
    Eta2_partial = effectsize::interpret_eta_squared(
      results_table[[estimate]],
      ...
    ),
    Eta2 = effectsize::interpret_eta_squared(results_table[[estimate]], ...),
    Omega2_partial = effectsize::interpret_omega_squared(
      results_table[[estimate]],
      ...
    ),
    Omega2 = effectsize::interpret_omega_squared(
      results_table[[estimate]],
      ...
    ),
    Epsilon2_partial = effectsize::interpret_epsilon_squared(
      results_table[[estimate]],
      ...
    ),
    Epsilon2 = effectsize::interpret_epsilon_squared(
      results_table[[estimate]],
      ...
    )
  )

  interpretation <- interpret

  main <- switch(
    estimate,
    Eta2_partial = paste0(
      "Eta2 (partial) = ",
      insight::format_value(results_table[[estimate]])
    ),
    Eta2 = paste0("Eta2 = ", insight::format_value(results_table[[estimate]])),
    Omega2_partial = paste0(
      "Omega2 (partial) = ",
      insight::format_value(results_table[[estimate]])
    ),
    Omega2 = paste0(
      "Omega2 = ",
      insight::format_value(results_table[[estimate]])
    ),
    Epsilon2_partial = paste0(
      "Epsilon2 (partial) = ",
      insight::format_value(results_table[[estimate]])
    ),
    Epsilon2 = paste0(
      "Epsilon2 = ",
      insight::format_value(results_table[[estimate]])
    )
  )

  ci <- results_table$CI
  statistics <- paste0(
    main,
    ", ",
    insight::format_ci(results_table$CI_low, results_table$CI_high, ci)
  )

  effsize_table <- as.data.frame(results_table)[c(
    "Parameter",
    estimate,
    "CI_low",
    "CI_high"
  )]
  names(effsize_table)[3:ncol(effsize_table)] <- c(
    paste0(estimate, "_CI_low"),
    paste0(estimate, "_CI_high")
  )

  rules <- .text_effectsize(attr(attr(interpret, "rules"), "rule_name"))
  parameters <- paste0(interpretation, " (", statistics, ")")

  as.report_effectsize(
    parameters,
    summary = parameters,
    table = effsize_table,
    interpretation = interpretation,
    statistics = statistics,
    rules = rules,
    ci = ci,
    main = main
  )
}

# Legacy usage: `type = "eta"/"omega"/"epsilon"` selects the effect size. For
# `parameters::model_parameters()`, `type` refers to the type of sums of
# squares, so the legacy values are removed from the arguments.
.remove_legacy_es_type <- function(dots) {
  if (isTRUE(dots$type %in% c("eta", "omega", "epsilon"))) {
    dots$type <- NULL
  }
  dots
}

# Effect sizes are obtained from `parameters::model_parameters()`, which
# computes them with the effectsize package. Returns a table with the columns
# Parameter, the effect size, CI, CI_low and CI_high.
.effectsize_table_aov <- function(
  x,
  include_intercept = FALSE,
  es_type = NULL,
  ...
) {
  dots <- list(...)
  # `type` selects the effect size in effectsize::effectsize()
  if (is.null(es_type) && isTRUE(dots$type %in% c("eta", "omega", "epsilon"))) {
    es_type <- dots$type
  }
  es_type <- if (is.null(es_type)) "eta" else match.arg(
    es_type,
    c("eta", "omega", "epsilon")
  )
  # `type` was consumed above and must not be passed twice
  dots <- .remove_legacy_es_type(dots)
  # parameters does not support effect sizes for the strata of aovlist objects
  if (inherits(x, "aovlist")) {
    return(suppressMessages(do.call(
      effectsize::effectsize,
      c(
        list(x, include_intercept = include_intercept, type = es_type),
        dots
      )
    )))
  }

  mp_args <- c(
    list(
      x,
      es_type = es_type,
      ci = if (is.null(dots$ci)) 0.95 else dots$ci,
      include_intercept = include_intercept,
      verbose = FALSE
    ),
    dots[intersect(names(dots), c("partial", "generalized", "alternative"))]
  )
  params <- suppressMessages(do.call(parameters::model_parameters, mp_args))
  estimate <- names(params)[effectsize::is_effectsize_name(names(params))]
  ci_low <- grep("_CI_low$", names(params), value = TRUE)
  ci_high <- grep("_CI_high$", names(params), value = TRUE)
  out <- data.frame(
    Parameter = params$Parameter,
    params[[estimate]],
    CI = attr(params, "ci"),
    CI_low = params[[ci_low]],
    CI_high = params[[ci_high]]
  )
  names(out)[2] <- estimate
  out[!is.na(out[[estimate]]), , drop = FALSE]
}

#' @export
report_effectsize.anova <- report_effectsize.aov

#' @export
report_effectsize.aovlist <- report_effectsize.aov

# report_table ------------------------------------------------------------

#' @rdname report.aov
#' @export
report_table.aov <- function(
  x,
  include_intercept = FALSE,
  es_type = NULL,
  ...
) {
  # ARTool::anova.art() stores the term names in `Term` (row names are
  # numbers for models with Error() terms) and the residual degrees of
  # freedom in `Df.res`. A term is listed more than once when it is tested
  # in several error strata or, with `all.rows = TRUE`, on the responses
  # aligned for each term. Duplicated terms get the stratum and the
  # aligned term in their name.
  if (inherits(x, "anova.art")) {
    term_names <- as.character(x[["Term"]])
    is_duplicated <- term_names %in% term_names[duplicated(term_names)]
    context <- Filter(Negate(is.null), list(
      if ("Aligned By" %in% names(x)) paste("aligned for", x[["Aligned By"]]),
      if ("Error" %in% names(x)) paste(x[["Error"]], "stratum")
    ))
    if (any(is_duplicated) && length(context) > 0) {
      # strata and aligned terms can be interactions such as "S:X", and a
      # ":" would make the report text describe the label as an interaction
      context <- do.call(paste, c(context, sep = ", "))
      context <- gsub(":", " by ", context, fixed = TRUE)
      term_names[is_duplicated] <- paste0(
        term_names[is_duplicated],
        " (",
        context[is_duplicated],
        ")"
      )
    }
    rownames(x) <- make.unique(term_names)
  }

  effsize <- report_effectsize(
    x,
    include_intercept = include_intercept,
    es_type = es_type,
    ...
  )
  effsize_table <- attributes(effsize)$table
  params <- do.call(
    parameters::model_parameters,
    c(list(x), .remove_legacy_es_type(list(...)))
  )

  if (inherits(x, "anova.art") && !"df_error" %in% names(params)) {
    params$df_error <- x[["Df.res"]][match(params$Parameter, rownames(x))]
  }

  if (!include_intercept) {
    params <- params[params$Parameter != "(Intercept)", ]
  }

  if ("Group" %in% names(params)) {
    effsize_table$Group <- "Within"
    params <- params[params$Group == "Within", ]
    table_full <- merge(params, effsize_table, all = TRUE)
    table_full <- table_full[
      order(
        match(
          paste(table_full$Group, table_full$Parameter),
          paste(params$Group, params$Parameter)
        )
      ),
    ]
  } else {
    table_full <- merge(params, effsize_table, all = TRUE)
    table_full <- table_full[
      order(
        match(table_full$Parameter, params$Parameter)
      ),
    ]
  }

  row.names(table_full) <- NULL

  results_table <- datawizard::data_remove(
    table_full,
    select = "(_CI_low|_CI_high)$",
    regex = TRUE
  )

  as.report_table(
    table_full,
    summary = results_table,
    ci = attributes(effsize)$ci,
    effsize = effsize
  )
}

#' @export
report_table.anova <- report_table.aov

#' @export
report_table.aovlist <- report_table.aov


# report_statistics ------------------------------------------------------------

#' @rdname report.aov
#' @export
report_statistics.aov <- function(x, table = NULL, ...) {
  if (is.null(table) || is.null(attributes(table)$effsize)) {
    table <- report_table(x, ...)
  }
  effsize <- attributes(table)$effsize

  parameters <- table[table$Parameter != "Residuals", ]
  if ("Group" %in% names(parameters)) {
    parameters <- parameters[parameters$Group == "Within", ]
  }

  # Get residuals' DoFs
  if ("Residuals" %in% table$Parameter) {
    DoF_residual <- table[table$Parameter == "Residuals", "df"]
  } else {
    DoF_residual <- NULL
  }

  # DoFs
  result_text <- paste0(
    "F(",
    insight::format_value(parameters$df, protect_integers = TRUE)
  )

  if (!is.null(DoF_residual)) {
    result_text <- paste0(
      result_text,
      ", ",
      insight::format_value(DoF_residual, protect_integers = TRUE)
    )
  } else if ("df_error" %in% names(parameters)) {
    result_text <- paste0(
      result_text,
      ", ",
      insight::format_value(parameters$df_error, protect_integers = TRUE)
    )
  } else if ("DoF_Residuals" %in% names(parameters)) {
    result_text <- paste0(
      result_text,
      ", ",
      insight::format_value(parameters$DoF_Residuals, protect_integers = TRUE)
    )
  }

  # Indices
  result_text <- paste0(
    result_text,
    ") = ",
    insight::format_value(parameters[["F"]]),
    ", ",
    insight::format_p(parameters$p)
  )

  # Effect size
  text_full <- paste0(result_text, "; ", attributes(effsize)$statistics)
  result_text <- paste0(result_text, ", ", attributes(effsize)$main)

  as.report_statistics(
    text_full,
    summary = result_text,
    table = table,
    effsize = effsize
  )
}

#' @export
report_statistics.anova <- report_statistics.aov

#' @export
report_statistics.aovlist <- report_statistics.aov


# report_parameters ------------------------------------------------------------

#' @rdname report.aov
#' @export
report_parameters.aov <- function(x, ...) {
  stats <- report_statistics(x, ...)
  stats_table <- attributes(stats)$table
  effsize <- attributes(stats)$effsize

  params <- stats_table[stats_table$Parameter != "Residuals", ]

  # Text parameters
  parameter_text <- vapply(
    params$Parameter,
    .format_parameters_aov,
    USE.NAMES = FALSE,
    "string"
  )

  # Significance
  parameter_text <- paste0(
    parameter_text,
    " is statistically ",
    effectsize::interpret_p(params$p),
    " and ",
    attributes(effsize)$interpretation,
    " ("
  )

  text_full <- paste0(parameter_text, stats, ")")
  parameter_text <- paste0(parameter_text, summary(stats), ")")

  as.report_parameters(
    text_full,
    summary = parameter_text,
    table = stats_table,
    effectsize = effsize,
    ...
  )
}

#' @export
report_parameters.anova <- report_parameters.aov

#' @export
report_parameters.aovlist <- report_parameters.aov


# report_model ------------------------------------------------------------

#' @rdname report.aov
#' @export
report_model.aov <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }

  if ("Group" %in% names(table)) {
    model_text <- "repeated-measures ANOVA"
  } else {
    model_text <- "ANOVA"
  }

  # anova() tables from afex store the sphericity correction
  correction <- attr(x, "correction", exact = TRUE)
  if (identical(correction, "GG")) {
    model_text <- paste0(model_text, " with Greenhouse-Geisser correction")
  } else if (identical(correction, "HF")) {
    model_text <- paste0(model_text, " with Huynh-Feldt correction")
  }

  if (inherits(x, "anova.art")) {
    model_text <- paste(model_text, "of aligned rank transformed data")
  } else {
    # sums of squares type, e.g. "Type III ANOVA"
    ss_type <- .anova_ss_type(x)
    if (!is.null(ss_type)) {
      model_text <- paste("Type", ss_type, model_text)
    }
  }

  if (inherits(x, "anova")) {
    text_full <- model_text # Because anova() does not save the formula.
  } else {
    text_full <- paste0(
      model_text,
      " (",
      format_formula(x),
      ")"
    )
  }

  as.report_model(text_full, summary = model_text)
}

#' @export
report_model.anova <- report_model.aov

#' @export
report_model.aovlist <- report_model.aov

# Sums of squares type from parameters, as "I", "II" or "III"; NULL if unknown
.anova_ss_type <- function(x) {
  type <- tryCatch(
    attr(
      parameters::model_parameters(x, verbose = FALSE),
      "anova_type",
      exact = TRUE
    ),
    error = function(e) NULL
  )
  if (length(type) == 1L && type %in% 1:3) {
    c("I", "II", "III")[type]
  }
}


# report_info ------------------------------------------------------------

#' @rdname report.aov
#' @include report.htest.R
#' @export
report_info.aov <- function(x, effectsize = NULL, ...) {
  if (is.null(effectsize)) {
    effectsize <- report_effectsize(x, ...)
  }
  as.report_info(attributes(effectsize)$rules)
}

#' @export
report_info.anova <- report_info.aov

#' @export
report_info.aovlist <- report_info.aov


# report_text ------------------------------------------------------------

#' @rdname report.aov
#' @export
report_text.aov <- function(x, table = NULL, ...) {
  params <- report_parameters(x, table = table, ...)
  table <- attributes(params)$table
  model <- report_model(x, table = table, ...)
  info <- report_info(x, effectsize = attributes(params)$effectsize, ...)

  text_full <- paste0(
    "The ",
    model,
    " suggests that:\n\n",
    as.character(params, ...),
    "\n\n",
    info
  )

  result_text <- paste0(
    "The ",
    summary(model),
    " suggests that:\n\n",
    as.character(summary(params), ...)
  )

  as.report_text(text_full, summary = result_text)
}

#' @export
report_text.anova <- report_text.aov

#' @export
report_text.aovlist <- report_text.aov
