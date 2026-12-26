#' Reporting `htest` objects (Correlation, t-test...)
#'
#' Create reports for `htest` objects (`t.test()`, `cor.test()`,
#' etc.).
#'
#' @param x Object of class `htest`.
#' @param table Provide the output of  `report_table()` to avoid its
#'   re-computation.
#' @param effectsize Provide the output of `report_effectsize()` to avoid
#'   its re-computation.
#' @inheritParams report
#'
#' @inherit report return seealso
#'
#' @section Effect sizes of tests with a formula:
#' Effect sizes of t-tests are computed from the data of the test. If the data
#' cannot be retrieved, for example for a test with a formula that is called
#' inside a function, *effectsize* returns an approximate effect size that is
#' computed from the test statistic. *report* then adds `(approximate)` to the
#' label of the effect size, for example `Cohen's d (approximate) = 2.03`.
#' To obtain the exact effect size, pass the values instead of a formula, e.g.
#' `t.test(x, y)`, or provide the data with `report(x, data = data)`.
#'
#' @examples
#' # t-tests
#' report(t.test(iris$Sepal.Width, iris$Sepal.Length))
#' report(t.test(iris$Sepal.Width, iris$Sepal.Length, var.equal = TRUE))
#' report(t.test(mtcars$mpg ~ mtcars$vs))
#' report(t.test(mtcars$mpg, mtcars$vs, paired = TRUE), verbose = FALSE)
#' report(t.test(iris$Sepal.Width, mu = 1))
#'
#' # Correlations
#' report(cor.test(iris$Sepal.Width, iris$Sepal.Length))
#'
#' # Assumption tests
#' report(shapiro.test(iris$Sepal.Length))
#' report(bartlett.test(Sepal.Length ~ Species, data = iris))
#' @return An object of class [report()].
#' @export
report.htest <- function(x, ...) {
  model_info <- insight::model_info(x, verbose = FALSE)
  tbl <- report_table(x, model_info = model_info, ...)
  txt <- report_text(x, table = tbl, model_info = model_info, ...)

  as.report(txt, table = tbl, ...)
}

.use_htest_statistics_only <- function(model_info) {
  model_info$family %in% c("shapiro", "bartlett") || isTRUE(model_info$is_ftest)
}


.stop_unsupported_htest <- function(x) {
  insight::format_error(
    paste0(
      "The test `",
      x$method,
      "` is not yet supported. Please open an issue at ",
      "{.url https://github.com/easystats/report/issues}."
    )
  )
}


# report_effectsize -------------------------------------------------------

#' @rdname report.htest
#' @param table Provide the output of `report_table()` to avoid its re-computation.
#' @export
report_effectsize.htest <- function(x, table = NULL, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  if (.use_htest_statistics_only(model_info)) {
    return(as.report_effectsize("", rules = ""))
  }

  model_data <- insight::get_data(x)
  if (is.null(model_data) && is.null(dot_args$data)) {
    insight::format_alert(
      paste0(
        "In the report() function, for htest objects, you can try providing ",
        "the data argument manually, e.g., report(x, data = data)."
      )
    )
  }

  # remove arg, so dots can be passed to effectsize
  dot_args[["model_info"]] <- NULL

  # Get table if not provided
  if (is.null(table)) {
    call_args <- c(list(x), dot_args)
    table <- do.call(parameters::model_parameters, call_args)
  }

  # For t-tests ----------------

  if (model_info$is_ttest) {
    out <- .report_effectsize_ttest(x, dot_args)
  }

  if (model_info$is_ranktest && !model_info$is_correlation) {
    # For friedman test ---------------

    if (grepl("Friedman", attributes(x$statistic)$names, fixed = TRUE)) {
      out <- .report_effectsize_friedman(x, dot_args)
    } else if (
      !is.null(x$statistic) &&
        grepl(
          "Kruskal",
          attributes(x$statistic)$names,
          fixed = TRUE
        )
    ) {
      # For Kruskal-Wallis test ---------------

      out <- .report_effectsize_kruskal(x, dot_args)
    } else {
      # For wilcox test ---------------

      out <- .report_effectsize_wilcox(x, dot_args)
    }
  }

  ## For correlations ---------------

  if (model_info$is_correlation) {
    out <- .report_effectsize_correlation(x, dot_args)
  }

  ## For Chi2 ---------------

  if (model_info$is_chi2test) {
    if (chi2_type(x) == "fisher") {
      out <- .report_effectsize_fisher(x, dot_args)
    } else if (chi2_type(x) == "mcnemar") {
      # Cohen's g has rules of Cohen (1988) only. It needs the table, which is
      # not stored in the test object. Report without it if it is not found.
      out <- tryCatch(
        .report_effectsize_chi2(x, dot_args, rules = "cohen1988"),
        error = function(e) .empty_effectsize()
      )
    } else {
      out <- .report_effectsize_chi2(x, dot_args)
    }
  }

  ## For tests of proportions ---------------

  if (model_info$is_proptest) {
    out <- .report_effectsize_prop(x, dot_args)
  }

  # TODO: Chi-squared test -------------

  if (
    isTRUE(model_info$is_binomtest) ||
      (model_info$is_xtab && !model_info$is_chi2test) ||
      model_info$is_onewaytest
  ) {
    .stop_unsupported_htest(x)
  }

  parameters <- paste0(out$interpretation, " (", out$statistics, ")")

  as.report_effectsize(
    parameters,
    summary = parameters,
    table = out$table,
    interpretation = out$interpretation,
    statistics = out$statistics,
    rules = out$rules,
    ci = out$ci,
    main = out$main,
    approximate = isTRUE(out$approximate)
  )
}


# report_table ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_table.htest <- function(x, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  if (.use_htest_statistics_only(model_info)) {
    if (isTRUE(model_info$is_ftest)) {
      degrees <- unname(c(x$parameter, NA_integer_, NA_integer_))[1:2]
      statistics <- data.frame(
        F = unname(x$statistic),
        df = degrees[1L],
        df_error = degrees[2L],
        p = x$p.value
      )
      if (
        identical(x$method, "F test to compare two variances") &&
          length(x$estimate) == 1L &&
          length(x$conf.int) == 2L
      ) {
        statistics <- cbind(
          data.frame(
            Estimate = unname(x$estimate),
            CI_low = x$conf.int[[1L]],
            CI_high = x$conf.int[[2L]]
          ),
          statistics
        )
        return(as.report_table(statistics, ci = attr(x$conf.int, "conf.level")))
      }
      return(as.report_table(statistics))
    }

    statistic <- unname(x$statistic)
    statistics <- if (model_info$family == "shapiro") {
      data.frame(W = statistic, p = x$p.value)
    } else {
      data.frame(K2 = statistic, df = unname(x$parameter), p = x$p.value)
    }
    return(as.report_table(statistics))
  }

  # remove arg, so dots can be passed to effectsize
  dot_args[["model_info"]] <- NULL

  call_args <- c(list(x), dot_args)
  table_full <- do.call(parameters::model_parameters, call_args)
  # The test's CI bounds are extracted from x, so its level must match them.
  ci <- attr(x$conf.int, "conf.level")
  if (!is.null(ci) && "CI" %in% names(table_full)) {
    table_full$CI <- ci
    attr(table_full, "ci") <- ci
  }
  call_args <- c(list(x, table = table_full, model_info = model_info), dot_args)
  effsize <- do.call(report_effectsize, call_args)

  if (model_info$is_ttest) {
    # If t-test, effect size
    out <- .report_table_ttest(table_full, effsize)
  } else if (model_info$is_ranktest && !model_info$is_correlation) {
    # wilcox test
    # but same function for Friedman
    out <- .report_table_wilcox(table_full, effsize)
  } else if (model_info$is_chi2test) {
    # chi2 test
    out <- .report_table_chi2(table_full, effsize)
    attr(out$table_full, "table_footer") <- attr(
      attr(effsize, "table"),
      "table_footer"
    )
  } else if (model_info$is_proptest) {
    # test of proportions
    if (.prop_groups(x) == 2L) {
      table_full$Difference <- unname(x$estimate[1L] - x$estimate[2L])
    }
    out <- .report_table_chi2(table_full, effsize)
  } else if (model_info$is_correlation) {
    # correlation test
    out <- .report_table_correlation(table_full)
  } else {
    out <- list(table_full = table_full, table = NULL)
  }

  as.report_table(out$table_full, summary = out$table, effsize = effsize)
}


# report_statistics ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_statistics.htest <- function(x, table = NULL, ...) {
  model_info <- list(...)$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }
  if (.use_htest_statistics_only(model_info)) {
    if (is.null(table)) {
      table <- report_table(x, model_info = model_info)
    }
    statistic <- if (isTRUE(model_info$is_ftest)) {
      statistic_label <- "F"
      degrees <- c(table$df, table$df_error)
      if (length(degrees) == 2L && !anyNA(degrees)) {
        statistic_label <- paste0(
          "F(",
          insight::format_value(table$df, protect_integers = TRUE),
          ", ",
          insight::format_value(table$df_error, protect_integers = TRUE),
          ")"
        )
      }
      f_statistic <- paste0(
        statistic_label,
        " = ",
        insight::format_value(table$F, missing = "NA")
      )
      if ("Estimate" %in% names(table)) {
        f_statistic <- paste0(
          f_statistic,
          ", variance ratio = ",
          insight::format_value(table$Estimate, missing = "NA"),
          ", ",
          insight::format_ci(
            table$CI_low,
            table$CI_high,
            ci = attr(table, "ci")
          )
        )
      }
      f_statistic
    } else if (model_info$family == "shapiro") {
      paste0("W = ", insight::format_value(table$W, missing = "NA"))
    } else {
      paste0(
        "K-squared(",
        insight::format_value(table$df, protect_integers = TRUE),
        ") = ",
        insight::format_value(table$K2, missing = "NA")
      )
    }
    txt <- paste0(
      statistic,
      ", ",
      insight::format_p(
        table$p,
        stars = FALSE,
        digits = "apa",
        missing = "p = NA"
      )
    )
    return(as.report_statistics(txt, table = table))
  }

  if (is.null(table) || is.null(attributes(table)$effsize)) {
    table <- report_table(x, model_info = model_info)
  }

  effsize <- attributes(table)$effsize
  if (isTRUE(model_info$is_proptest)) {
    return(.report_statistics_prop(x, table, effsize))
  }
  txt <- NULL

  # Estimate
  candidates <- c(
    "rho",
    "r",
    "tau",
    "Difference",
    "r_rank_biserial",
    "Chi2",
    "Odds Ratio"
  )
  estimate <- candidates[candidates %in% names(table)][1]
  if (!is.null(estimate) && !is.na(estimate)) {
    txt <- paste0(
      tolower(estimate),
      " = ",
      insight::format_value(table[[estimate]])
    )
  }

  # CI
  if (!is.null(attributes(x$conf.int)$conf.level)) {
    txt <- paste0(
      txt,
      ", ",
      .format_htest_ci(
        table$CI_low,
        table$CI_high,
        ci = attributes(x$conf.int)$conf.level,
        alternative = x$alternative
      )
    )
  }

  # Statistic
  if ("t" %in% names(table)) {
    txt <- paste0(
      txt,
      ", t(",
      insight::format_value(table$df, protect_integers = TRUE),
      ") = ",
      insight::format_value(table$t)
    )
  } else if ("S" %in% names(table)) {
    txt <- paste0(txt, ", S = ", insight::format_value(table$S))
  } else if ("z" %in% names(table)) {
    txt <- paste0(txt, ", z = ", insight::format_value(table$z))
  } else if ("W" %in% names(table)) {
    txt <- paste0("W = ", insight::format_value(table$W))
  }

  # p-value
  txt <- paste0(
    txt,
    ", ",
    insight::format_p(table$p, stars = FALSE, digits = "apa")
  )

  # Effect size
  if (
    model_info$is_ttest ||
      (model_info$is_ranktest && !model_info$is_correlation) ||
      model_info$is_chi2test
  ) {
    if (!is.null(attributes(effsize)$statistics) &&
      nzchar(attributes(effsize)$statistics)) {
      text_full <- paste0(txt, "; ", attributes(effsize)$statistics)
      txt <- paste0(txt, ", ", attributes(effsize)$main)
    } else {
      text_full <- txt
    }
  } else {
    text_full <- txt
  }

  as.report_statistics(
    text_full,
    summary = txt,
    estimate = table[[estimate]],
    table = table,
    effsize = effsize
  )
}


.format_htest_ci <- function(low, high, ci, alternative, digits = 2) {
  ci_text <- insight::format_ci(low, high, ci, digits = digits)
  if (
    any(grepl(
      "^(less|greater)$|\\b(less|greater) than\\b",
      alternative,
      ignore.case = TRUE
    ))
  ) {
    ci_text <- paste0("one-sided ", ci_text)
  }
  ci_text
}


# report_parameters ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_parameters.htest <- function(x, table = NULL, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  # remove arg, so dots can be passed to other methods
  dot_args[["model_info"]] <- NULL

  call_args <- c(list(x, table = table, model_info = model_info), dot_args)
  stats <- do.call(report_statistics, call_args)
  table <- attributes(stats)$table
  effsize <- attributes(stats)$effsize

  if (.use_htest_statistics_only(model_info)) {
    return(as.report_parameters(
      as.character(stats),
      table = table,
      prefix = ""
    ))
  }

  # Correlations
  if (model_info$is_correlation) {
    out <- .report_parameters_correlation(table, stats, ...)
    # t-tests
  } else if (model_info$is_ttest) {
    out <- .report_parameters_ttest(table, stats, effsize, ...)
    # Friedman
  } else if (
    model_info$is_ranktest &&
      grepl("Friedman", attributes(x$statistic)$names, fixed = TRUE)
  ) {
    out <- .report_parameters_friedman(table, stats, effsize, ...)
  } else if (
    !is.null(x$statistic) &&
      grepl(
        "Kruskal",
        attributes(x$statistic)$names,
        fixed = TRUE
      )
  ) {
    # Kruskal
    out <- .report_parameters_kruskal(table, stats, effsize, ...)
    # chi2
  } else if (model_info$is_chi2test) {
    if (chi2_type(x) == "fisher") {
      out <- .report_parameters_fisher(table, stats, effsize, ...)
    } else {
      out <- .report_parameters_chi2(table, stats, effsize, ...)
    }
  } else if (model_info$is_proptest) {
    out <- .report_parameters_chi2(table, stats, effsize, ...)
  } else {
    # TODO: default, same as t-test?
    out <- .report_parameters_htest_default(table, stats, effsize, ...)
  }

  as.report_parameters(
    out$text_full,
    summary = out$text_short,
    table = table,
    effectsize = effsize,
    ...
  )
}

# report_model ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_model.htest <- function(x, table = NULL, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  if (.use_htest_statistics_only(model_info)) {
    txt <- paste0(x$method, " for ", x$data.name)
    return(as.report_model(txt, summary = txt))
  }

  # remove arg, so dots can be passed to other methods
  dot_args[["model_info"]] <- NULL

  if (is.null(table)) {
    call_args <- c(list(x, model_info = model_info), dot_args)
    table <- do.call(report_table, call_args)
  }

  if (model_info$is_correlation) {
    txt <- paste0(x$method, " between ", x$data.name)
  }

  if (model_info$is_ttest) {
    txt <- .report_model_ttest(x, table)
  }

  if (model_info$is_ranktest && !model_info$is_correlation) {
    # For friedman test ---------------

    if (grepl("Friedman", attributes(x$statistic)$names, fixed = TRUE)) {
      txt <- .report_model_friedman(x, table)
    } else if (grepl("Kruskal", attributes(x$statistic)$names, fixed = TRUE)) {
      txt <- .report_model_kruskal(x, table)
    } else {
      # For wilcox test ---------------

      txt <- .report_model_wilcox(x, table)
    }
  }

  if (model_info$is_chi2test) {
    if (chi2_type(x) == "fisher") {
      txt <- .report_model_fisher(x, table)
    } else {
      txt <- .report_model_chi2(x, table)
    }
  }

  if (model_info$is_proptest) {
    txt <- .report_model_prop(x)
  }

  as.report_model(txt, summary = txt)
}


# report_info ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_info.htest <- function(x, effectsize = NULL, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  # remove arg, so dots can be passed to other methods
  dot_args[["model_info"]] <- NULL

  if (is.null(effectsize)) {
    call_args <- c(list(x, model_info = model_info), dot_args)
    effectsize <- do.call(report_effectsize, call_args)
  }

  as.report_info(attributes(effectsize)$rules)
}


# report_text ------------------------------------------------------------

#' @rdname report.htest
#' @export
report_text.htest <- function(x, table = NULL, ...) {
  dot_args <- list(...)
  model_info <- dot_args$model_info
  if (is.null(model_info)) {
    model_info <- suppressWarnings(insight::model_info(x, verbose = FALSE))
  }

  # remove arg, so dots can be passed to other methods
  dot_args[["model_info"]] <- NULL

  call_args <- c(list(x, table = table, model_info = model_info), dot_args)
  params <- do.call(report_parameters, call_args)

  table <- attributes(params)$table
  call_args <- c(list(x, table = table, model_info = model_info), dot_args)
  model <- do.call(report_model, call_args)

  if (.use_htest_statistics_only(model_info)) {
    txt <- paste0("The ", model, " returned ", params, ".")
    return(as.report_text(txt, summary = txt))
  }

  call_args <- c(
    list(
      x,
      effectsize = attributes(params)$effectsize,
      model_info = model_info
    ),
    dot_args
  )
  info <- do.call(report_info, call_args)

  if (model_info$is_correlation) {
    txt <- paste0(
      "The ",
      model,
      " is ",
      params
    )

    text_full <- paste0(
      info,
      "\n\n",
      txt
    )
  } else {
    text_full <- paste0(
      info,
      "\n\nThe ",
      model,
      " suggests that the effect is ",
      params
    )

    txt <- paste0(
      "The ",
      model,
      " suggests that the effect is ",
      summary(params)
    )
  }

  as.report_text(text_full, summary = txt)
}

# Effect size result for tests where the effect size cannot be computed, e.g.
# because the data are not available.
.empty_effectsize <- function() {
  list(
    table = NULL,
    statistics = "",
    interpretation = NULL,
    rules = "",
    ci = NULL,
    main = ""
  )
}
