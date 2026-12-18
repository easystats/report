#' Report rstatix test results
#'
#' Report the pairwise comparisons returned by [rstatix::t_test()],
#' [rstatix::wilcox_test()], [rstatix::pairwise_t_test()] and
#' [rstatix::pairwise_wilcox_test()] (classes `t_test` and `wilcox_test`). Each row of the result table becomes one
#' sentence. Other `rstatix_test` objects are reported as data frames.
#'
#' @param x An object of class `rstatix_test` from one of the functions above.
#' @param table A table from [report_table()] for the same test result.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examplesIf requireNamespace("rstatix", quietly = TRUE)
#' x <- rstatix::t_test(ToothGrowth, len ~ supp)
#' report(x)
#' @export
report.rstatix_test <- function(x, ...) {
  if (!.is_supported_rstatix(x)) {
    return(NextMethod())
  }
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.rstatix_test
#' @export
report_table.rstatix_test <- function(x, ...) {
  if (!.is_supported_rstatix(x)) {
    return(NextMethod())
  }
  as.report_table(as.data.frame(x))
}

#' @rdname report.rstatix_test
#' @export
report_text.rstatix_test <- function(x, table = NULL, ...) {
  if (!.is_supported_rstatix(x)) {
    return(NextMethod())
  }
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  table <- as.data.frame(table)
  has <- function(col) col %in% names(table)

  stat_name <- if (inherits(x, "t_test")) "t" else "W"
  adjust_method <- attr(x, "args")$p.adjust.method

  stats <- vapply(seq_len(nrow(table)), function(i) {
    row <- table[i, , drop = FALSE]
    out <- character(0)
    if (has("statistic")) {
      label <- if (has("df")) {
        paste0(stat_name, "(", insight::format_value(row$df), ")")
      } else {
        stat_name
      }
      out <- c(out, paste0(label, " = ", insight::format_value(row$statistic)))
    }
    out <- c(out, insight::format_p(row$p, stars = FALSE, digits = "apa"))
    if (has("p.adj")) {
      adj <- paste0(
        if (!is.null(adjust_method)) paste0(adjust_method, "-") else "",
        "adjusted ",
        insight::format_p(row$p.adj, stars = FALSE, digits = "apa")
      )
      out <- c(out, adj)
    }
    if (has("estimate")) {
      out <- c(out, paste0("difference = ", insight::format_value(row$estimate)))
      if (has("conf.low") && has("conf.high")) {
        out <- c(out, insight::format_ci(row$conf.low, row$conf.high, ci = 0.95))
      }
    }
    if (has("n1") && has("n2")) {
      out <- c(out, paste0("n1 = ", row$n1, ", n2 = ", row$n2))
    } else if (has("n")) {
      out <- c(out, paste0("n = ", row$n))
    }
    paste(out, collapse = ", ")
  }, character(1))

  y <- if (has(".y.")) paste0(table$.y., ": ") else ""
  sentences <- paste0(
    "  - ", y, table$group1, " vs. ", table$group2,
    " (", stats, ")"
  )
  method <- paste0(
    if (has("p.adj")) "pairwise " else "",
    if (inherits(x, "t_test")) "t-test" else "Wilcoxon test"
  )
  results_text <- paste0(
    "The ", method, " gave the following comparisons:\n\n",
    paste(sentences, collapse = "\n")
  )
  as.report_text(results_text)
}

.is_supported_rstatix <- function(x) {
  inherits(x, c("t_test", "wilcox_test")) &&
    all(c("group1", "group2", "p") %in% names(x))
}
