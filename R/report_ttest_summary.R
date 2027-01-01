#' Summary table of a t-test
#'
#' Creates a table that describes a t-test in the layout of Stata's `ttest`
#' output: one row per group with the number of observations, mean, standard
#' error, standard deviation and confidence interval, a row for the combined
#' sample and a row for the difference. The footer gives the null hypothesis,
#' the test statistic, the degrees of freedom and the p-values of the
#' left-sided, two-sided and right-sided alternative.
#'
#' @param x The result of [stats::t.test()]: a one-sample, two-sample (Welch or
#'   pooled) or paired test.
#' @param data Optional data frame. It is required for tests with a formula
#'   interface and the `data` argument, e.g. `t.test(mpg ~ am, data = mtcars)`,
#'   because the data cannot be retrieved from the test object.
#' @param digits Number of digits of means, standard errors, standard
#'   deviations, confidence limits, and the test statistic and degrees of
#'   freedom in the footer.
#' @param ... Currently ignored.
#'
#' @details The confidence intervals are always two-sided and use the
#' confidence level of `x`, also when `x` was computed with a one-sided
#' `alternative`. The footer shows the p-values of all three alternatives.
#'
#' @return A data frame of class `report_ttest_summary` with the columns
#'   `Group`, `Obs`, `Mean`, `SE`, `SD`, `CI_low` and `CI_high`. The test
#'   information is stored in attributes and shown by the print method.
#'
#' @seealso [report()] and [report_table()] for the text and the table of the
#'   test.
#'
#' @examples
#' x <- t.test(mpg ~ am, data = mtcars)
#' report_ttest_summary(x, data = mtcars)
#'
#' report_ttest_summary(t.test(mtcars$mpg, mu = 20))
#'
#' report_ttest_summary(t.test(sleep$extra[1:10], sleep$extra[11:20], paired = TRUE))
#' @export
report_ttest_summary <- function(x, data = NULL, digits = 2, ...) {
  if (!inherits(x, "htest") || !grepl("t-test", x$method, fixed = TRUE)) {
    insight::format_error("`x` must be the result of `t.test()`.")
  }
  paired <- grepl("Paired", x$method, fixed = TRUE)
  groups <- .ttest_groups(x, data, paired)
  conf <- attr(x$conf.int, "conf.level")
  if (is.null(conf)) {
    conf <- 0.95
  }

  rows <- lapply(names(groups), function(g) .ttest_row(groups[[g]], g, conf))
  tstat <- unname(x$statistic)
  dof <- unname(x$parameter)
  if (length(groups) == 2L && paired) {
    rows <- c(rows, list(.ttest_row(groups[[1L]] - groups[[2L]], "diff", conf)))
    label <- paste0("diff = mean(", names(groups)[1L], " - ", names(groups)[2L], ")")
  } else if (length(groups) == 2L) {
    rows <- c(rows, list(.ttest_row(unlist(groups), "combined", conf)))
    mean_diff <- unname(x$estimate[1L] - x$estimate[2L])
    margin <- stats::qt(1 - (1 - conf) / 2, dof) * unname(x$stderr)
    rows <- c(rows, list(data.frame(
      Group = "diff", Obs = NA_integer_, Mean = mean_diff, SE = unname(x$stderr),
      SD = NA_real_, CI_low = mean_diff - margin, CI_high = mean_diff + margin,
      stringsAsFactors = FALSE
    )))
    label <- paste0("diff = mean(", names(groups)[1L], ") - mean(", names(groups)[2L], ")")
  } else {
    label <- paste0("mean = mean(", names(groups)[1L], ")")
  }

  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  class(out) <- c("report_ttest_summary", "data.frame")
  attr(out, "method") <- trimws(x$method)
  attr(out, "label") <- label
  attr(out, "null") <- paste0(
    if (length(groups) == 2L) "diff" else "mean", " = ", unname(x$null.value)
  )
  attr(out, "statistic") <- tstat
  attr(out, "df") <- dof
  attr(out, "p") <- c(
    lower = stats::pt(tstat, dof),
    two_sided = 2 * stats::pt(-abs(tstat), dof),
    upper = stats::pt(tstat, dof, lower.tail = FALSE)
  )
  attr(out, "conf") <- conf
  attr(out, "digits") <- digits
  out
}


#' @export
print.report_ttest_summary <- function(x, digits = NULL, ...) {
  if (is.null(digits)) {
    digits <- attr(x, "digits")
  }
  p <- attr(x, "p")
  fmt <- function(value) {
    ifelse(is.na(value), "", insight::format_value(value, digits = digits))
  }
  ci_label <- paste0(format(100 * attr(x, "conf")), "% CI")
  tab <- data.frame(
    Group = x$Group,
    Obs = ifelse(is.na(x$Obs), "", as.character(x$Obs)),
    Mean = fmt(x$Mean),
    `Std. Err.` = fmt(x$SE),
    `Std. Dev.` = fmt(x$SD),
    CI = insight::format_ci(x$CI_low, x$CI_high, ci = NULL, digits = digits),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  names(tab)[names(tab) == "CI"] <- ci_label

  footer <- paste0(
    "\n",
    attr(x, "label"), "    t = ", insight::format_value(attr(x, "statistic"), digits = digits), "\n",
    "Ho: ", attr(x, "null"), "    df = ", insight::format_value(attr(x, "df"), digits = digits), "\n",
    "Ha: lower: ", insight::format_p(p[["lower"]], name = "Pr"),
    " | two-sided: ", insight::format_p(p[["two_sided"]], name = "Pr"),
    " | upper: ", insight::format_p(p[["upper"]], name = "Pr"), "\n"
  )
  cat(insight::export_table(tab, caption = attr(x, "method"), footer = footer))
  invisible(x)
}


# helpers ---------------------------------------------------------------

.ttest_row <- function(values, label, conf) {
  n <- length(values)
  m <- mean(values)
  s <- stats::sd(values)
  se <- s / sqrt(n)
  margin <- stats::qt(1 - (1 - conf) / 2, n - 1) * se
  data.frame(
    Group = label, Obs = n, Mean = m, SE = se, SD = s,
    CI_low = m - margin, CI_high = m + margin, stringsAsFactors = FALSE
  )
}

# Evaluates a term of the formula in the data. Returns NULL on failure.
.ttest_eval <- function(term, data) {
  if (is.null(data)) {
    return(NULL)
  }
  tryCatch(
    eval(str2lang(term), data, globalenv()),
    error = function(e) NULL
  )
}

# Named list with the numeric vectors of the groups.
.ttest_groups <- function(x, data, paired) {
  dn <- x$data.name
  if (grepl(" by ", dn, fixed = TRUE)) {
    vars <- strsplit(dn, " by ", fixed = TRUE)[[1L]]
    if (is.null(data)) {
      data <- insight::get_data(x)
      if (!is.null(data)) {
        names(data) <- c("x", "y")[seq_along(data)]
        vars <- names(data)
      }
    }
    # Evaluate the terms in the data so that transformations such as
    # `log(mpg)` or `I(x / 2)` and backticked names work.
    values <- .ttest_eval(vars[1L], data)
    group_values <- .ttest_eval(vars[2L], data)
    if (is.null(values) || is.null(group_values)) {
      insight::format_error(
        "The data of the test cannot be retrieved. Please provide it with the `data` argument."
      )
    }
    keep <- !is.na(values) & !is.na(group_values)
    return(split(values[keep], droplevels(as.factor(group_values[keep]))))
  }

  parts <- strsplit(dn, " and ", fixed = TRUE)[[1L]]
  data <- insight::get_data(x)
  if (is.null(data)) {
    insight::format_error(
      "The data of the test cannot be retrieved. Please provide it with the `data` argument."
    )
  }
  if (ncol(data) == 1L) {
    return(stats::setNames(list(stats::na.omit(data[[1L]])), parts[1L]))
  }
  groups <- split(data[[1L]], data[[2L]])
  if (length(parts) == 2L) {
    names(groups) <- parts
  }
  if (paired) {
    complete <- stats::complete.cases(groups[[1L]], groups[[2L]])
    groups <- lapply(groups, function(g) g[complete])
  } else {
    groups <- lapply(groups, stats::na.omit)
  }
  groups
}
