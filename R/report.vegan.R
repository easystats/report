#' Report permutation tests from vegan
#'
#' Report the results of a permutational multivariate analysis of variance
#' ([vegan::adonis2()]) or an analysis of similarities ([vegan::anosim()]).
#' `report()` uses the statistics, p-values, and number of permutations
#' stored in the object. A permutation p-value cannot be smaller than
#' `1 / (permutations + 1)`.
#'
#' @param x An object of class `adonis2` (class `anova.cca`) or `anosim`.
#' @param table A table from [report_table()] for the same test result.
#' @inheritParams report
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object. `report_text()` returns a [report_text()] object.
#'   `report_statistics()` returns a [report_statistics()] object.
#'
#' @examplesIf requireNamespace("vegan", quietly = TRUE)
#' library(vegan)
#' data(dune, dune.env)
#' set.seed(1)
#' report(adonis2(dune ~ Management, data = dune.env, permutations = 99))
#' report(anosim(dune, dune.env$Management, permutations = 99))
#' @export
report.anova.cca <- function(x, ...) {
  if (!.is_adonis2(x)) {
    return(NextMethod())
  }
  .report_vegan(x, ...)
}

#' @rdname report.anova.cca
#' @export
report.anosim <- function(x, ...) {
  .report_vegan(x, ...)
}

#' @rdname report.anova.cca
#' @export
report_table.anova.cca <- function(x, ...) {
  if (!.is_adonis2(x)) {
    return(NextMethod())
  }
  permutations <- .vegan_permutations(x)
  x <- as.data.frame(x)
  x$Term <- rownames(x)
  x <- x[!x$Term %in% c("Residual", "Total"), , drop = FALSE]
  out <- data.frame(
    Term = x$Term,
    df = x$Df,
    Sum_Squares = x$SumOfSqs,
    R2 = x$R2,
    `F` = x[["F"]],
    p = x[["Pr(>F)"]],
    check.names = FALSE
  )
  as.report_table(out, permutations = permutations)
}

#' @rdname report.anova.cca
#' @export
report_table.anosim <- function(x, ...) {
  out <- data.frame(R = x$statistic, p = x$signif)
  as.report_table(out, permutations = x$permutations)
}

#' @rdname report.anova.cca
#' @export
report_text.anova.cca <- function(x, table = NULL, ...) {
  if (!.is_adonis2(x)) {
    return(NextMethod())
  }
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  .report_text_vegan(x, table, report_statistics(x, table = table, ...))
}

#' @rdname report.anova.cca
#' @export
report_text.anosim <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  .report_text_vegan(x, table, report_statistics(x, table = table, ...))
}

#' @rdname report.anova.cca
#' @export
report_statistics.anova.cca <- function(x, table = NULL, ...) {
  if (!.is_adonis2(x)) {
    return(NextMethod())
  }
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  res_df <- x["Residual", "Df"]
  msg <- paste0(
    "R2 = ", insight::format_value(table$R2),
    ", F(", table$df, ", ", res_df, ") = ", insight::format_value(table$F),
    ", ", insight::format_p(table$p, stars = FALSE, digits = "apa")
  )
  as.report_statistics(msg, table = table)
}

#' @rdname report.anova.cca
#' @export
report_statistics.anosim <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  msg <- paste0(
    "R = ", insight::format_value(table$R), ", ",
    insight::format_p(table$p, stars = FALSE, digits = "apa")
  )
  as.report_statistics(msg, table = table)
}


# internals ---------------------------------------------------------------

.is_adonis2 <- function(x) {
  all(c("R2", "SumOfSqs") %in% names(x))
}

.vegan_permutations <- function(x) {
  heading <- paste(attr(x, "heading"), collapse = " ")
  as.integer(regmatches(heading, regexpr("(?<=Number of permutations: )[0-9]+", heading, perl = TRUE)))
}

.report_vegan <- function(x, ...) {
  tbl <- report_table(x, ...)
  txt <- report_text(x, table = tbl, ...)
  as.report(txt, table = tbl, ...)
}

.report_text_vegan <- function(x, table, stats) {
  perms <- attr(table, "permutations", exact = TRUE)
  perm_text <- if (is.null(perms) || is.na(perms)) {
    "permutations"
  } else {
    paste0(perms, " permutations")
  }

  if (inherits(x, "anosim")) {
    msg <- paste0(
      "The analysis of similarities (ANOSIM, ", perm_text, ") of the ",
      "dissimilarities between groups gave ", stats, "."
    )
  } else {
    terms_text <- paste0(
      "  - ", table$Term, " explained ",
      insight::format_value(table$R2 * 100), "% of the variance (", stats, ")."
    )
    msg <- paste0(
      "The permutational multivariate analysis of variance (PERMANOVA, ",
      perm_text, ") gave the following results:\n\n",
      paste(terms_text, collapse = "\n")
    )
  }
  as.report_text(msg)
}
