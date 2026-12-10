# Tests of proportions (`prop.test()`) with one or two groups.

# Counts of successes and trials, parsed from the data name of the test, e.g.
# "c(15, 25) out of c(50, 50)". Returns `NULL` if the data name does not
# consist of numbers, e.g. if `prop.test()` was called on a table.
.prop_counts <- function(x) {
  parts <- strsplit(x$data.name, " out of ", fixed = TRUE)[[1L]]
  if (length(parts) != 2L) {
    return(NULL)
  }
  values <- lapply(parts, function(part) {
    if (!grepl("^(c\\()?[0-9., ]+\\)?$", part)) {
      return(NULL)
    }
    tryCatch(eval(parse(text = part)), error = function(e) NULL)
  })
  if (any(vapply(values, is.null, logical(1L)))) {
    return(NULL)
  }
  list(successes = values[[1L]], trials = values[[2L]])
}

.prop_groups <- function(x) {
  length(x$estimate)
}

# Cohen's h is computed for two groups, because its CI needs the sample
# sizes, which are not stored in the test.
.report_effectsize_prop <- function(x, dot_args) {
  if (!.prop_groups(x) %in% 1:2) {
    insight::format_error(
      "This test is not yet supported. Please open an issue at {.url https://github.com/easystats/report/issues}."
    )
  }
  counts <- .prop_counts(x)
  if (.prop_groups(x) != 2L || is.null(counts)) {
    return(.empty_effectsize())
  }

  ci <- attr(x$conf.int, "conf.level")
  if (is.null(ci)) {
    ci <- 0.95
  }
  # groups are the columns of the table, successes are the first row
  es_table <- effectsize::cohens_h(
    rbind(counts$successes, counts$trials - counts$successes),
    ci = ci
  )
  interpretation <- effectsize::interpret_cohens_d(
    es_table$Cohens_h,
    rules = "cohen1988"
  )
  rules <- .text_effectsize(attr(attr(interpretation, "rules"), "rule_name"))
  main <- paste0("Cohen's h = ", insight::format_value(es_table$Cohens_h))
  statistics <- paste0(
    main,
    ", ",
    insight::format_ci(es_table$CI_low, es_table$CI_high, ci)
  )
  result_table <- data.frame(
    Cohens_h = es_table$Cohens_h,
    Cohens_h_CI_low = es_table$CI_low,
    Cohens_h_CI_high = es_table$CI_high
  )

  list(
    table = result_table,
    statistics = statistics,
    interpretation = interpretation,
    rules = rules,
    ci = ci,
    main = main
  )
}

.report_model_prop <- function(x) {
  paste0(trimws(x$method), " of ", x$data.name)
}

# Estimates, test statistic and p-value from the test object. Proportions, the
# difference and its CI have three decimals, so that a CI near 0 or 1 is not
# rounded to its limit. The table of
# `parameters::model_parameters()` has the opposite sign of the difference.
.report_statistics_prop <- function(x, table, effsize) {
  ci_level <- attr(x$conf.int, "conf.level")
  if (.prop_groups(x) == 2L) {
    estimate <- paste0(
      "proportions = ",
      paste(
        insight::format_value(unname(x$estimate), digits = 3),
        collapse = " and "
      ),
      ", difference = ",
      insight::format_value(unname(x$estimate[1L] - x$estimate[2L]), digits = 3)
    )
  } else {
    estimate <- paste0(
      "proportion = ",
      insight::format_value(unname(x$estimate), digits = 3)
    )
  }
  txt <- paste0(
    estimate,
    ", ",
    .format_htest_ci(
      x$conf.int[1L],
      x$conf.int[2L],
      ci = ci_level,
      alternative = x$alternative,
      digits = 3
    ),
    ", chi2(",
    insight::format_value(unname(x$parameter), protect_integers = TRUE),
    ") = ",
    insight::format_value(unname(x$statistic)),
    ", ",
    insight::format_p(x$p.value, stars = FALSE, digits = "apa")
  )
  effsize_statistics <- attributes(effsize)$statistics
  if (is.null(effsize_statistics) || !nzchar(effsize_statistics)) {
    text_full <- txt
    text_short <- txt
  } else {
    text_full <- paste0(txt, "; ", effsize_statistics)
    text_short <- paste0(txt, ", ", attributes(effsize)$main)
  }
  as.report_statistics(
    text_full,
    summary = text_short,
    table = table,
    effsize = effsize
  )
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
