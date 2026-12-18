#' Sample Description
#'
#' Create sample description table (also referred to as "Table 1").
#'
#' @param data A data frame for which descriptive statistics should be created.
#' @param by Character vector, indicating the column(s) for possible grouping
#'   of the descriptive table. Note that weighting (see `weights`) does not work
#'   with more than one grouping column.
#' @param centrality Character, indicates the statistics that should be
#'   calculated for numeric variables. May be `"mean"` (for mean and
#'   standard deviation) or `"median"` (for median and median absolute
#'   deviation) as summary.
#' @param ci Level of confidence interval for relative frequencies (proportions).
#'   If not `NULL`, confidence intervals are shown for proportions of factor
#'   levels.
#' @param ci_method Character, indicating the method how to calculate confidence
#'   intervals for proportions. Currently implemented methods are `"wald"` and
#'   `"wilson"`. Note that `"wald"` can produce intervals outside the plausible
#'   range of \[0, 1\], and thus it is recommended to prefer the `"wilson"` method.
#'   The formulae for the confidence intervals are:
#' - `"wald"`:
#'
#'   \deqn{p \pm z \sqrt{\frac{p (1 - p)}{n}}}
#'
#' - `"wilson"`:
#'
#'   \deqn{\frac{2np + z^2 \pm z \sqrt{z^2 + 4npq}}{2(n + z^2)}}
#'
#'   where `p` is the proportion (of a factor level), `q` is `1-p`, `z` is the
#'   critical z-score based on the interval level and `n` is the length of the
#'   vector (cf. *Newcombe 1998*, *Wilson 1927*).
#' @param ci_correct Logical, it `TRUE`, applies continuity correction. See
#'   *Newcombe 1998* for different correction-methods based on the chosen
#'   `ci_method`.
#' @param select Character vector, with column names that should be included in
#'   the descriptive table.
#' @param exclude Character vector, with column names that should be excluded
#'   from the descriptive table.
#' @param weights Character vector, indicating the name of a potential
#'   weight-variable. Reported descriptive statistics will be weighted by
#'   `weight`.
#' @param total Add a `Total` column.
#' @param digits Number of decimals.
#' @param n Logical, actual sample size used in the calculation of the
#' reported descriptive statistics (i.e., without the missing values).
#' @param detail_indices Logical. If `TRUE` (default), the row labels name the
#' statistic, e.g. `Mean x (SD)` or `Species [setosa], %`. If `FALSE`, the
#' row labels contain only the variable names and levels, and the printed
#' caption names the statistics instead, e.g. "Mean (SD) for numeric variables,
#' % for levels of categorical variables". The caption note is stored in the
#' `"indices"` attribute of the returned object and is only set when at least
#' one label was recognized.
#' @param test Logical, if `TRUE` and `by` is set, adds a column `p` with the
#'   p-value of a test of the groups for each variable. The tests are
#'   chosen by variable type and `centrality`:
#'   - numeric variables, `centrality = "mean"`: Welch t-test
#'     ([`t.test()`][stats::t.test]) for two groups, Welch one-way ANOVA
#'     ([`oneway.test()`][stats::oneway.test]) for more than two groups.
#'   - numeric variables, `centrality = "median"`: Wilcoxon rank-sum test
#'     ([`wilcox.test()`][stats::wilcox.test]) for two groups, Kruskal-Wallis
#'     test ([`kruskal.test()`][stats::kruskal.test]) for more than two groups.
#'   - categorical variables: chi-squared test of independence
#'     ([`chisq.test()`][stats::chisq.test], with Yates' continuity correction
#'     for 2x2 tables). For 2x2 tables with any expected count below 5,
#'     Fisher's exact test ([`fisher.test()`][stats::fisher.test]) is used.
#'     Larger tables always use the chi-squared test.
#'
#'   Tests use the complete cases of each variable and the groups. Logical and
#'   character variables are tested as factors. If a test fails, the p-value
#'   is empty and a warning names the variable. For categorical variables with
#'   more than two levels, the p-value is shown in the first level's row.
#'   P-values are formatted with
#'   [insight::format_p()]. Tests are not available with `weights`. The
#'   p-values are not adjusted for multiple testing. In randomized trials,
#'   the CONSORT statement advises against tests of baseline differences
#'   between the groups (Moher et al., 2010, item 15).
#' @param group_by Deprecated. Use `by` instead.
#' @inheritParams report.data.frame
#'
#' @return A data frame of class `report_sample` with variable names and
#'   their related summary statistics.
#'
#' @references
#' - Moher, D., Hopewell, S., Schulz, K. F., Montori, V., Gøtzsche, P. C.,
#'   Devereaux, P. J., Elbourne, D., Egger, M., & Altman, D. G. (2010).
#'   CONSORT 2010 explanation and elaboration: updated guidelines for
#'   reporting parallel group randomised trials. BMJ, 340, c869.
#'   \doi{10.1136/bmj.c869}
#'
#' - Newcombe, R. G. (1998). Two-sided confidence intervals for the single
#'   proportion: comparison of seven methods. Statistics in Medicine. 17 (8):
#'   857–872
#'
#' - Wilson, E. B. (1927). Probable inference, the law of succession, and statistical
#'   inference. Journal of the American Statistical Association. 22 (158): 209–212
#'
#' @examples
#' library(report)
#'
#' report_sample(iris[, 1:4])
#' report_sample(iris, select = c("Sepal.Length", "Petal.Length", "Species"))
#' report_sample(iris, by = "Species")
#' report_sample(airquality, by = "Month", n = TRUE, total = FALSE)
#'
#' # confidence intervals for proportions
#' set.seed(123)
#' d <- data.frame(x = factor(sample(letters[1:3], 100, TRUE, c(0.01, 0.39, 0.6))))
#' report_sample(d, ci = 0.95, ci_method = "wald") # ups, negative CI
#' report_sample(d, ci = 0.95, ci_method = "wilson") # negative CI fixed
#' report_sample(d, ci = 0.95, ci_correct = TRUE) # continuity correction
#' @export
report_sample <- function(
  data,
  by = NULL,
  centrality = "mean",
  ci = NULL,
  ci_method = "wilson",
  ci_correct = FALSE,
  select = NULL,
  exclude = NULL,
  weights = NULL,
  total = TRUE,
  digits = 2,
  n = FALSE,
  detail_indices = TRUE,
  test = FALSE,
  group_by = NULL,
  ...
) {
  ## TODO: deprecate later
  if (!is.null(group_by)) {
    insight::format_warning(
      "Argument `group_by` is deprecated and will be removed in a future release. Please use `by` instead."
    ) # nolint
    by <- group_by
  }

  # check for correct input type
  if (!is.data.frame(data)) {
    data <- tryCatch(
      as.data.frame(data, stringsAsFactors = FALSE),
      error = function(e) {
        insight::format_error(
          "`data` must be a data frame, or an object that can be coerced to a data frame."
        )
      }
    )
  }

  variables <- colnames(data)

  # select all?
  if (is.null(select)) {
    select <- colnames(data)
  }

  # for numeric indices, select related column names
  if (is.numeric(select)) {
    select <- colnames(data)[select]
  }

  # sanity check for existing columns
  .check_spelling(data, select)
  .check_spelling(data, exclude)
  .check_spelling(data, by)
  .check_spelling(data, weights)

  # variables to keep
  if (!is.null(weights)) {
    select <- unique(c(select, weights))
  }

  # variables to keep
  variables <- intersect(select, variables)

  # variables to exclude
  if (!is.null(exclude)) {
    variables <- setdiff(variables, exclude)
  }

  # for grouped data frames, use groups as by argument
  if (inherits(data, "grouped_df") && is.null(by)) {
    by <- setdiff(colnames(attributes(data)$groups), ".rows")
  }

  # grouped by?
  do_grouping <- !is.null(by) && all(by %in% colnames(data))

  # sanity check - weights and grouping
  if (!is.null(by) && length(by) > 1 && !is.null(weights)) {
    insight::format_error(
      "Cannot apply `weights` when grouping is done by more than one variable."
    )
  }

  # sanity check - tests
  if (isTRUE(test)) {
    if (!is.null(weights)) {
      insight::format_error(
        "Tests (`test = TRUE`) are not available for weighted data."
      )
    }
    if (!isTRUE(do_grouping)) {
      insight::format_error("`test = TRUE` requires the argument `by`.")
    }
  }

  # make clean data frame
  class(data) <- "data.frame"

  # character to factor, logical to factor with both levels, so that the
  # proportion of `TRUE` is reported
  data[] <- stats::setNames(
    lapply(names(data), function(cn) {
      i <- data[[cn]]
      if (is.character(i)) {
        i <- as.factor(i)
      } else if (is.logical(i) && !cn %in% c(by, weights)) {
        i <- factor(i, levels = c(FALSE, TRUE))
      }
      i
    }),
    names(data)
  )

  # coerce by columns to factor
  groups <- as.data.frame(lapply(data[by], factor))

  out <- if (isTRUE(do_grouping)) {
    result <- lapply(split(data[variables], groups), function(x) {
      x[by] <- NULL
      .generate_descriptive_table(
        x,
        centrality,
        weights,
        digits,
        n,
        ci,
        ci_method,
        ci_correct
      )
    })
    # for more than one group, fix column names. we don't want "a.b (n=10)",
    # but rather ""a, b (n=10)""
    if (length(by) > 1) {
      old_names <- datawizard::data_unite(
        unique(groups),
        new_column = ".old_names",
        separator = "."
      )[".old_names"]

      new_names <- datawizard::data_unite(
        unique(groups),
        new_column = ".new_names",
        separator = ", "
      )[".new_names"]

      name_map <- stats::setNames(new_names[[1]], old_names[[1]])
      names(result) <- name_map[names(result)]
    }
    # remember values of first columns
    variable <- result[[1]]["Variable"]
    # number of observation, based on weights
    if (is.null(weights)) {
      n_obs <- as.vector(table(data[by]))
    } else {
      n_obs <- round(as.vector(stats::xtabs(data[[weights]] ~ data[[by]])))
    }
    # column names for groups
    cn <- sprintf("%s (n=%g)", names(result), n_obs)
    # just extract summary columns
    summaries <- do.call(cbind, lapply(result, function(i) i["Summary"]))
    colnames(summaries) <- cn
    # generate data for total column, but make sure to remove missings
    total_data <- data[
      stats::complete.cases(data[by]),
      unique(c(variables, by))
    ]
    # bind all together, including total column
    final <- cbind(
      variable,
      summaries,
      Total = .generate_descriptive_table(
        total_data[setdiff(variables, by)],
        centrality,
        weights,
        digits,
        n,
        ci,
        ci_method,
        ci_correct
      )[["Summary"]]
    )
    # Remove Total column if need be
    if (isFALSE(total)) {
      final$Total <- NULL
    }
    # define total N, based on weights
    if (is.null(weights)) {
      total_n <- sum(as.vector(table(data[by])))
    } else {
      total_n <- round(
        sum(as.vector(table(data[by]))) * mean(data[[weights]], na.rm = TRUE)
      )
    }
    # add N to column name
    colnames(final)[ncol(final)] <- sprintf(
      "%s (n=%g)",
      colnames(final)[ncol(final)],
      total_n
    )
    # p-values of group differences, one per row of the table
    if (isTRUE(test)) {
      final$p <- .report_sample_pvalues(
        data,
        setdiff(variables, by),
        groups,
        centrality
      )
    }
    final
  } else {
    .generate_descriptive_table(
      data[variables],
      centrality,
      weights,
      digits,
      n,
      ci,
      ci_method,
      ci_correct
    )
  }

  if (isFALSE(detail_indices)) {
    out <- .remove_sample_indices(out, centrality, n)
  }

  attr(out, "weighted") <- !is.null(weights)
  class(out) <- c("report_sample", class(out))
  out
}


# helper ------------------------

# Remove the names of the statistics from the row labels and store them in an
# attribute that is used for the caption of the printed table
.remove_sample_indices <- function(out, centrality, n) {
  labels <- out[["Variable"]]
  numeric_pattern <- "^(Mean|Median) (.*) \\((SD|MAD)\\)(, n)?$"
  factor_pattern <- "^(.*) (\\[[^]]*\\]), %(, n)?$"
  is_numeric <- grepl(numeric_pattern, labels)
  is_factor <- grepl(factor_pattern, labels)
  labels <- sub(numeric_pattern, "\\2", labels)
  labels <- sub(factor_pattern, "\\1 \\2", labels)
  out[["Variable"]] <- labels

  indices <- c(
    if (any(is_numeric)) {
      paste0(
        if (centrality == "mean") "Mean (SD)" else "Median (MAD)",
        " for numeric variables"
      )
    },
    if (any(is_factor)) "% for levels of categorical variables"
  )
  note <- paste(indices, collapse = ", ")
  if (isTRUE(n) && nzchar(note)) {
    note <- paste0(note, ", each followed by n")
  }
  if (nzchar(note)) {
    attr(out, "indices") <- note
  }
  out
}

# Caption of the printed table
.sample_caption <- function(x) {
  caption <- "Descriptive Statistics"
  if (isTRUE(attributes(x)$weighted)) {
    caption <- paste0(caption, " (weighted)")
  }
  note <- attributes(x)$indices
  if (!is.null(note) && nzchar(note)) {
    caption <- paste0(caption, ": ", note)
  }
  caption
}

.generate_descriptive_table <- function(
  x,
  centrality,
  weights,
  digits,
  n = FALSE,
  ci = NULL,
  ci_method = "wilson",
  ci_correct = FALSE
) {
  if (is.null(weights)) {
    w <- NULL
    columns <- colnames(x)
  } else {
    w <- x[[weights]]
    columns <- setdiff(colnames(x), weights)
  }

  do.call(
    rbind,
    lapply(columns, function(cn) {
      .report_sample_row(
        x[[cn]],
        column = cn,
        centrality = centrality,
        weights = w,
        digits = digits,
        n = n,
        ci = ci,
        ci_method = ci_method,
        ci_correct = ci_correct
      )
    })
  )
}


# p-values of group differences -----------------------------------------

# Returns one string per row of the descriptive table. Variables with several
# rows (factors with more than two levels) have the p-value in the first row.
.report_sample_pvalues <- function(data, variables, groups, centrality) {
  g <- interaction(groups, drop = TRUE)
  unlist(
    lapply(variables, function(v) {
      x <- data[[v]]
      x <- .report_sample_test_input(x)
      p <- .report_sample_test(x, g, centrality, name = v)
      n_rows <- if (is.numeric(x) || nlevels(x) <= 2L) 1L else nlevels(x)
      p_text <- if (is.na(p)) "" else insight::format_p(p, name = NULL)
      c(p_text, rep("", n_rows - 1L))
    }),
    use.names = FALSE
  )
}

# Dates and date-times are tested as numeric. Other non-numeric variables
# (logical, character) are tested as factors.
.report_sample_test_input <- function(x) {
  if (inherits(x, c("Date", "POSIXct", "difftime"))) {
    as.numeric(x)
  } else if (is.numeric(x) || is.factor(x)) {
    x
  } else {
    factor(x)
  }
}

.report_sample_test <- function(x, g, centrality, name = "") {
  keep <- stats::complete.cases(x, g)
  x <- x[keep]
  g <- droplevels(g[keep])
  if (nlevels(g) < 2L) {
    return(NA_real_)
  }
  tryCatch(
    suppressWarnings({
      if (is.numeric(x)) {
        two <- nlevels(g) == 2L
        if (centrality == "mean") {
          res <- if (two) stats::t.test(x ~ g) else stats::oneway.test(x ~ g)
        } else if (two) {
          res <- stats::wilcox.test(x ~ g)
        } else {
          res <- stats::kruskal.test(x ~ g)
        }
      } else {
        x <- droplevels(x)
        if (nlevels(x) < 2L) {
          return(NA_real_)
        }
        tab <- table(x, g)
        res <- stats::chisq.test(tab)
        # Fisher's exact test is only feasible for 2x2 tables
        if (all(dim(tab) == 2L) && any(res$expected < 5)) {
          res <- stats::fisher.test(tab)
        }
      }
      res$p.value
    }),
    error = function(e) {
      insight::format_warning(
        sprintf("Could not compute the test for `%s`: %s", name, conditionMessage(e))
      )
      NA_real_
    }
  )
}


# create a "table row", i.e. a summary from a variable ------------------------

.report_sample_row <- function(x, ...) {
  UseMethod(".report_sample_row")
}

.report_sample_row.numeric <- function(
  x,
  column,
  centrality = "mean",
  weights = NULL,
  digits = 1,
  n = FALSE,
  ...
) {
  n_stat <- ifelse(n, paste0(", ", sum(!is.na(x))), "")

  .summary <- if (centrality == "mean") {
    sprintf(
      "%.*f (%.*f)%s",
      digits,
      .weighted_mean(x, weights),
      digits,
      .weighted_sd(x, weights),
      n_stat
    )
  } else {
    sprintf(
      "%.*f (%.*f)%s",
      digits,
      .weighted_median(x, weights),
      digits,
      .weighted_mad(x, weights),
      n_stat
    )
  }

  n_label <- ifelse(n, ", n", "")
  if (centrality == "mean") {
    column <- sprintf("Mean %s (SD)%s", column, n_label)
  } else {
    column <- sprintf("Median %s (MAD)%s", column, n_label)
  }

  data.frame(
    Variable = column,
    Summary = .summary,
    stringsAsFactors = FALSE
  )
}


.report_sample_row.factor <- function(
  x,
  column,
  weights = NULL,
  digits = 1,
  ci = NULL,
  ci_method = "wilson",
  ci_correct = FALSE,
  n = FALSE,
  ...
) {
  # we need a factor here, to determine number of levels. For binary variables,
  # only one category is shown. However, for grouped data, sometimes not all
  # levels are present in each group. A character would then have only two values
  # and recognized as binary, even if it actually would be a factor with more
  # than two levels...
  if (is.character(x)) {
    x <- as.factor(x)
  }

  if (is.null(weights)) {
    table_proportions <- prop.table(table(x))
  } else {
    x[is.na(weights)] <- NA
    weights[is.na(x)] <- NA
    weights <- stats::na.omit(weights)
    x <- stats::na.omit(x)
    table_proportions <- prop.table(stats::xtabs(weights ~ x))
  }

  # for binary factors, just need one level
  if (nlevels(x) == 2) {
    table_proportions <- table_proportions[2]
  }

  # CI for proportions?
  if (is.null(ci)) {
    .summary <- sprintf("%.1f", 100 * table_proportions)
  } else {
    ci_low_high <- .ci_proportion(
      x,
      table_proportions,
      weights,
      ci,
      ci_method,
      ci_correct
    )
    .summary <- sprintf(
      "%.1f [%.1f, %.1f]",
      100 * table_proportions,
      100 * ci_low_high$ci_low,
      100 * ci_low_high$ci_high
    )
  }

  if (isTRUE(n)) {
    .summary <- paste0(
      .summary,
      ", ",
      round(sum(!is.na(x)) * as.vector(table_proportions))
    )
  }

  n_label <- ifelse(n, ", n", "")
  data.frame(
    Variable = sprintf(
      "%s [%s], %%%s",
      column,
      names(table_proportions),
      n_label
    ),
    Summary = as.vector(.summary),
    stringsAsFactors = FALSE
  )
}


.report_sample_row.character <- .report_sample_row.factor

.report_sample_row.logical <- function(x, ...) {
  .report_sample_row.factor(factor(x, levels = c(FALSE, TRUE)), ...)
}


# Standard error for confidence interval of proportions ----

.ci_proportion <- function(
  x,
  table_proportions,
  weights,
  ci,
  ci_method,
  ci_correct
) {
  ci_method <- match.arg(tolower(ci_method), c("wald", "wilson"))

  # variables
  p <- as.vector(table_proportions)
  quant <- 1 - p
  n <- length(stats::na.omit(x))
  z <- stats::qnorm((1 + ci) / 2)

  ## FIXME: Once know how to do, calculate accurate SE for weighted data

  # There is a formula how to deal with SE for weighted data, see
  # https://en.wikipedia.org/wiki/Binomial_proportion_confidence_interval
  # but it seems "p" is unknown. For now, we give a warning instead of
  # estimating p for weighted data
  if (!is.null(weights)) {
    insight::format_warning(
      "Confidence intervals are not accurate for weighted data."
    )
  }

  if (ci_method == "wilson") {
    # Wilson CIs -------------------
    if (isTRUE(ci_correct)) {
      ci_low <- (2 *
        n *
        p +
        z^2 -
        1 -
        z * sqrt(z^2 - 2 - 1 / n + 4 * p * (n * quant + 1))) /
        (2 * (n + z^2))
      ci_high <- (2 *
        n *
        p +
        z^2 +
        1 +
        z * sqrt(z^2 + 2 - 1 / n + 4 * p * (n * quant - 1))) /
        (2 * (n + z^2))
      # Skip undefined intervals when clamping bounds near zero or one.
      ci_low[which(p < 0.00001 | ci_low < 0.00001)] <- 0
      ci_high[which(p > 0.99999 | ci_high > 0.99999)] <- 1
      out <- list(ci_low = ci_low, ci_high = ci_high)
    } else {
      prop <- (2 * n * p) + z^2
      moe <- z * sqrt(z^2 + 4 * n * p * quant)
      correction <- 2 * (n + z^2)
      out <- list(
        ci_low = (prop - moe) / correction,
        ci_high = (prop + moe) / correction
      )
    }
  } else {
    # Wald CIs -------------------
    moe <- z * suppressWarnings(sqrt(p * quant / n))
    if (isTRUE(ci_correct)) {
      moe <- moe + 1 / (2 * n)
    }
    out <- list(ci_low = p - moe, ci_high = p + moe)
  }
  out
}


# print-method --------------------------------------------

#' @export
print.report_sample <- function(x, layout = "horizontal", ...) {
  layout <- match.arg(layout, choices = c("horizontal", "vertical"))
  if (isTRUE(attributes(x)$weighted)) {
    header <- "# Descriptive Statistics (weighted)\n\n"
  } else {
    header <- "# Descriptive Statistics\n\n"
  }

  if (layout == "vertical") {
    x <- datawizard::data_transpose(x, colnames = TRUE, rownames = "Groups")
  }
  insight::print_colour(header, "blue")
  cat(insight::export_table(x))
}

#' @export
print_html.report_sample <- function(x, layout = "horizontal", ...) {
  layout <- match.arg(layout, choices = c("horizontal", "vertical"))
  caption <- .sample_caption(x)
  if (layout == "vertical") {
    x <- datawizard::data_transpose(x, colnames = TRUE, rownames = "Groups")
  }
  insight::export_table(x, format = "html", caption = caption, ...)
}

#' @export
print_md.report_sample <- function(x, layout = "horizontal", ...) {
  layout <- match.arg(layout, choices = c("horizontal", "vertical"))
  caption <- .sample_caption(x)
  if (layout == "vertical") {
    x <- datawizard::data_transpose(x, colnames = TRUE, rownames = "Groups")
  }
  insight::export_table(x, format = "markdown", caption = caption, ...)
}


# helper for weighted stuff --------------------------

.weighted_variance <- function(x, weights = NULL) {
  if (is.null(weights)) {
    return(stats::var(x, na.rm = TRUE))
  }
  x[is.na(weights)] <- NA
  weights[is.na(x)] <- NA
  weights <- stats::na.omit(weights)
  x <- stats::na.omit(x)
  xbar <- sum(weights * x) / sum(weights)
  sum(weights * ((x - xbar)^2)) / (sum(weights) - 1)
}


.weighted_sd <- function(x, weights = NULL) {
  if (is.null(weights)) {
    return(stats::sd(x, na.rm = TRUE))
  }
  sqrt(.weighted_variance(x, weights))
}


.weighted_median <- function(x, weights = NULL, p = 0.5) {
  if (is.null(weights)) {
    return(stats::median(x, na.rm = TRUE))
  }
  x[is.na(weights)] <- NA
  weights[is.na(x)] <- NA
  weights <- stats::na.omit(weights)
  x <- stats::na.omit(x)
  x_order <- order(x)
  x <- x[x_order]
  weights <- weights[x_order]
  rw <- cumsum(weights) / sum(weights)
  md_values <- min(which(rw >= p))
  if (rw[md_values] == p) {
    mean(x[md_values:(md_values + 1)])
  } else {
    x[md_values]
  }
}


.weighted_mean <- function(x, weights = NULL) {
  if (is.null(weights)) {
    return(mean(x, na.rm = TRUE))
  }
  x[is.na(weights)] <- NA
  weights[is.na(x)] <- NA
  weights <- stats::na.omit(weights)
  x <- stats::na.omit(x)
  stats::weighted.mean(x, w = weights, na.rm = TRUE)
}


.weighted_mad <- function(x, weights = NULL, constant = 1.4826) {
  center <- .weighted_median(x, weights = weights)
  x <- abs(x - center)
  constant * .weighted_median(x, weights = weights)
}
