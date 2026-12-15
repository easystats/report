#' Report survival curves
#'
#' Create reports for survival curves estimated with [survival::survfit()].
#' The text reports the number of observations, the number of events and the
#' median survival time with its confidence interval, for the whole sample or
#' for each stratum. Curves for multi-state data are not supported.
#'
#' @param x An object of class `survfit`.
#' @param table A table from [report_table()] for the same object.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'
#' @examplesIf requireNamespace("survival", quietly = TRUE)
#' library(survival)
#' model <- survfit(Surv(time, status) ~ sex, data = lung)
#' report(model)
#' @export
report.survfit <- function(x, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(x, table = results_table, ...)
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.survfit
#' @export
report_table.survfit <- function(x, ...) {
  if (inherits(x, "survfitms")) {
    insight::format_error("`report()` does not support multi-state survival curves.")
  }
  summary_table <- summary(x)$table
  if (is.null(dim(summary_table))) {
    summary_table <- t(summary_table)
    rownames(summary_table) <- "All"
  }
  ci_columns <- grep("(LCL|UCL)$", colnames(summary_table), value = TRUE)
  results <- data.frame(
    Group = rownames(summary_table),
    N = summary_table[, "records"],
    Events = summary_table[, "events"],
    Median = summary_table[, "median"],
    CI_low = summary_table[, ci_columns[1]],
    CI_high = summary_table[, ci_columns[2]],
    row.names = NULL,
    stringsAsFactors = FALSE
  )
  attr(results, "ci") <- x$conf.int
  as.report_table(results)
}

#' @rdname report.survfit
#' @export
report_text.survfit <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  ci <- attr(table, "ci", exact = TRUE)
  if (is.null(ci)) {
    ci <- x$conf.int
  }

  # integers stay integers, e.g., survival times in days
  fmt <- function(value) {
    vapply(
      value,
      function(i) {
        if (is.na(i)) {
          "NA"
        } else if (i == round(i)) {
          format(i)
        } else {
          insight::format_value(i)
        }
      },
      character(1)
    )
  }

  response <- tryCatch(
    paste(deparse(stats::formula(x)[[2]]), collapse = ""),
    error = function(e) NULL
  )
  curve_type <- if (inherits(x, "survfitcox")) {
    "We estimated the survival function from a Cox proportional hazards model"
  } else if (is.null(x$call$stype) && is.null(x$call$ctype)) {
    "We estimated the survival function with the Kaplan-Meier method"
  } else {
    "We estimated the survival function with a non-parametric estimator"
  }
  if (!is.null(response)) {
    curve_type <- paste0(curve_type, " for ", response)
  }

  describe <- function(i) {
    par_row <- table[i, ]
    median_text <- if (is.na(par_row$Median)) {
      "was not reached"
    } else {
      paste0("was ", fmt(par_row$Median))
    }
    ci_text <- if (is.na(par_row$CI_low) && is.na(par_row$CI_high)) {
      ""
    } else {
      paste0(
        " (",
        insight::format_value(ci * 100, digits = 0),
        "% CI [",
        fmt(par_row$CI_low),
        ", ",
        fmt(par_row$CI_high),
        "])"
      )
    }
    paste0(
      par_row$N,
      " observations",
      " with ",
      par_row$Events,
      " events (",
      insight::format_value(par_row$Events / par_row$N * 100, digits = 1),
      "%), median survival time ",
      median_text,
      ci_text
    )
  }

  if (nrow(table) == 1 && table$Group == "All") {
    results_text <- paste0(
      curve_type,
      ". The sample included ",
      describe(1),
      "."
    )
  } else {
    groups <- vapply(
      seq_len(nrow(table)),
      function(i) paste0(table$Group[i], ": ", describe(i)),
      character(1)
    )
    results_text <- paste0(
      curve_type,
      " in ",
      nrow(table),
      " groups. ",
      paste0(groups, collapse = "; "),
      "."
    )
  }
  as.report_text(results_text)
}
