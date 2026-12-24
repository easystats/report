#' Reports of Structural Equation Models (SEM)
#'
#' Create a report for `lavaan` objects.
#'
#' @param x Object of class `lavaan`.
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
  cat("Support for lavaan not fully implemented yet :(\n")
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
report_performance.lavaan <- function(x, table = NULL, ...) {
  if (!is.null(table) || is.null(attributes(table)$performance)) {
    table <- report_table(x, ...)
  }
  performance <- attributes(table)$performance

  # Chi2
  text_chi2 <- ""
  if (all(c("p_Chi2", "Chi2", "Chi2_df") %in% names(performance))) {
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


#' Report modification indices of SEM models
#'
#' Report the modification indices (MI) of a `lavaan` model that exceed a
#' threshold. Modification indices estimate the decrease of the model
#' chi-squared statistic when a fixed parameter is freed. Each index is
#' approximately chi-squared distributed with one degree of freedom, so the
#' default threshold of 10 corresponds to p < .002. Freeing parameters based
#' on modification indices is exploratory and requires a theoretical
#' justification and a validation in new data.
#'
#' @param x Object of class `lavaan`.
#' @param threshold Smallest modification index that is reported. Defaults to
#'   10.
#' @param n_max Maximum number of parameters named in the text. The largest
#'   indices are named first. Defaults to 5.
#' @param ... Arguments passed to [lavaan::modindices()].
#'
#' @return An object of class [as.report_text()]. The `table` attribute
#'   contains all reported modification indices.
#'
#' @examplesIf requireNamespace("lavaan", quietly = TRUE)
#' \donttest{
#' library(lavaan)
#' structure <- "ind60 =~ x1 + x2 + x3
#'               dem60 =~ y1 + y2 + y3 + y4
#'               dem60 ~ ind60"
#' model <- lavaan::sem(structure, data = PoliticalDemocracy)
#' report_modification_indices(model, threshold = 5)
#' }
#' @export
report_modification_indices <- function(x, threshold = 10, n_max = 5, ...) {
  UseMethod("report_modification_indices")
}

#' @export
report_modification_indices.lavaan <- function(
  x,
  threshold = 10,
  n_max = 5,
  ...
) {
  insight::check_if_installed("lavaan")
  if (!is.numeric(n_max) || length(n_max) != 1L || is.na(n_max) || n_max < 1) {
    insight::format_error("`n_max` must be a single number of at least 1.")
  }
  mi <- as.data.frame(lavaan::modindices(x, sort. = TRUE, ...))
  mi <- mi[!is.na(mi$mi) & mi$mi >= threshold, , drop = FALSE]
  mi <- mi[order(mi$mi, decreasing = TRUE), , drop = FALSE]
  thr <- insight::format_value(threshold, protect_integers = TRUE)

  if (nrow(mi) == 0L) {
    full_text <- paste0("No modification index is larger than ", thr, ".")
    return(as.report_text(full_text, summary = full_text, table = mi, threshold = threshold))
  }

  shown <- utils::head(mi, n_max)
  describe <- function(d, std = TRUE) {
    paste0(
      d$lhs,
      " ",
      d$op,
      " ",
      d$rhs,
      " (MI = ",
      insight::format_value(d$mi),
      ", expected parameter change = ",
      insight::format_value(d$epc),
      if (std && "sepc.all" %in% names(d)) {
        paste0(", std. = ", insight::format_value(d$sepc.all))
      },
      ")"
    )
  }
  items <- vapply(
    seq_len(nrow(shown)),
    function(i) describe(shown[i, , drop = FALSE]),
    character(1)
  )
  n_total <- nrow(mi)
  full_text <- paste0(
    n_total,
    ifelse(n_total == 1L, " modification index is", " modification indices are"),
    " larger than ",
    thr,
    ". The largest ",
    ifelse(nrow(shown) == 1L, "is ", paste0(nrow(shown), " are ")),
    datawizard::text_concatenate(items),
    "."
  )
  summary_text <- paste0(
    "The largest modification index is ",
    describe(shown[1L, , drop = FALSE], std = FALSE),
    "."
  )
  as.report_text(full_text, summary = summary_text, table = mi, threshold = threshold)
}
