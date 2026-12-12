#' Reporting `htest` objects (Correlation, t-test...)
#'
#' Create reports for `htest` objects (`t.test()`, `cor.test()`,
#' etc.).
#'
#' @details
#' `report_table()` adds an `n_Obs` column with the number of observations
#' the test used (missing values excluded). For one-sample t-tests, t-tests
#' with equal variances, Pearson correlation tests and chi-squared tests, it
#' follows from the test object. For the other tests, it is counted in the
#' data that `insight::get_data()` retrieves or in the `data` argument. The
#' column is omitted when no data is found. Paired tests count pairs and
#' Friedman tests count blocks.
#'
#' For chi-squared and Fisher's exact tests, `report_table()` stores the
#' observed counts in the `"observed"` attribute and, for chi-squared tests,
#' the expected counts in the `"expected"` attribute. The printed table is
#' unchanged.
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
    } else {
      out <- .report_effectsize_chi2(x, dot_args)
    }
  }

  # TODO: Chi-squared test -------------

  if (
    model_info$is_proptest ||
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
    main = out$main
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
  } else if (model_info$is_correlation) {
    # correlation test
    out <- .report_table_correlation(table_full)
  } else {
    out <- list(table_full = table_full, table = NULL)
  }

  n_obs <- .htest_n_obs(x, data = dot_args$data)
  if (!is.na(n_obs)) {
    out$table_full$n_Obs <- n_obs
    if (!is.null(out$table)) {
      out$table$n_Obs <- n_obs
    }
  }

  # observed and expected counts of contingency table tests
  counts <- .htest_counts(x)

  do.call(
    as.report_table,
    c(
      list(out$table_full, summary = out$table, effsize = effsize),
      counts
    )
  )
}

# Observed and expected counts of chi-squared and Fisher tests. Fisher's exact
# test stores no counts, so they are retrieved with `insight::get_data()`.
.htest_counts <- function(x) {
  observed <- x$observed
  if (is.null(observed) && grepl("Fisher", x$method, fixed = TRUE)) {
    observed <- insight::get_data(x, verbose = FALSE)
  }
  if (is.null(observed) || !is.numeric(observed)) {
    return(NULL)
  }
  list(observed = observed, expected = x$expected)
}

# Number of observations. Tests that store the sample size, or the counts it
# is the sum of, are handled without data. For the other tests, the data is
# retrieved with `insight::get_data()` (as `report_effectsize()` does), or
# from the `data` argument for formula tests. Returns NA when no data can be
# found. Paired tests count pairs, Friedman tests count blocks.
.htest_n_obs <- function(x, data = NULL) {
  method <- trimws(x$method)
  dof <- if ("df" %in% names(x$parameter)) {
    unname(x$parameter[["df"]])
  } else {
    NA_real_
  }
  if (!is.null(x$observed)) {
    # chi-squared tests: total count of the observed table or vector
    n_obs <- sum(x$observed)
  } else if (
    !is.na(dof) &&
      method %in%
        c("Pearson's product-moment correlation", "Two Sample t-test")
  ) {
    # Pearson correlation and t-test with equal variances: total sample size
    n_obs <- dof + 2
  } else if (!is.na(dof) && identical(names(x$null.value), "mean")) {
    # one-sample t-test
    n_obs <- dof + 1
  } else if (!is.na(dof) && identical(names(x$null.value), "mean difference")) {
    # paired t-test: number of pairs
    n_obs <- dof + 1
  } else {
    n_obs <- .htest_n_obs_data(x, data)
  }
  as.numeric(n_obs)
}

.htest_n_obs_data <- function(x, data = NULL) {
  paired <- grepl("Paired|signed rank", x$method)
  d <- insight::get_data(x, verbose = FALSE)

  # formula tests: variables are named in `data.name`, e.g., "mpg by am"
  if (is.null(d) && is.data.frame(data)) {
    vars <- trimws(strsplit(x$data.name, " (by|and) ")[[1]])
    if (length(vars) > 1L && all(vars %in% names(data))) {
      d <- data[vars]
    }
  }
  if (is.null(d)) {
    return(NA_real_)
  }
  if (grepl("Friedman", x$method, fixed = TRUE) && is.data.frame(d)) {
    # long format with the blocks in the last column
    d <- d[stats::complete.cases(d), , drop = FALSE]
    return(insight::n_unique(d[[ncol(d)]]))
  }

  if (is.list(d) && !is.data.frame(d)) {
    # Kruskal-Wallis test of a list of samples
    return(sum(vapply(d, function(i) sum(!is.na(i)), numeric(1))))
  }
  if (is.matrix(d)) {
    # contingency tables (Fisher) count cases, Friedman matrices count blocks
    return(if (grepl("Fisher", x$method, fixed = TRUE)) {
      sum(d)
    } else {
      sum(stats::complete.cases(d))
    })
  }
  if (!is.data.frame(d)) {
    return(NA_real_)
  }
  if (ncol(d) == 2L && is.factor(d[[2]]) && is.numeric(d[[1]])) {
    # long format of two samples
    if (paired) {
      by_sample <- split(d[[1]], d[[2]])
      if (length(by_sample) == 2L && lengths(by_sample)[1] == lengths(by_sample)[2]) {
        return(sum(stats::complete.cases(by_sample[[1]], by_sample[[2]])))
      }
      return(NA_real_)
    }
    return(sum(!is.na(d[[1]])))
  }
  sum(stats::complete.cases(d))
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
    text_full <- paste0(txt, "; ", attributes(effsize)$statistics)
    txt <- paste0(txt, ", ", attributes(effsize)$main)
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


.format_htest_ci <- function(low, high, ci, alternative) {
  ci_text <- insight::format_ci(low, high, ci)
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
