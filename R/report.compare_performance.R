#' Reporting models comparison
#'
#' Create reports for model comparison as obtained by the
#' [performance::compare_performance()]
#' function in the `performance` package.
#'
#' @param x Object of class `NEW OBJECT`.
#' @inheritParams report
#' @inheritParams report.lm
#'
#' @inherit report return seealso
#'
#' @examples
#' \donttest{
#' library(report)
#' library(performance)
#'
#' m1 <- lm(Sepal.Length ~ Petal.Length * Species, data = iris)
#' m2 <- lm(Sepal.Length ~ Petal.Length + Species, data = iris)
#' m3 <- lm(Sepal.Length ~ Petal.Length, data = iris)
#'
#' x <- performance::compare_performance(m1, m2, m3)
#' r <- report(x)
#' r
#' summary(r)
#' as.data.frame(r)
#' summary(as.data.frame(r))
#'
#' # Specific reports
#' report_table(x)
#' report_statistics(x)
#' report_parameters(x)
#' }
#' @return An object of class [report()].
#' @export

report.compare_performance <- function(x, ...) {
  result_table <- report_table(x, ...)
  result_text <- report_text(x, ...)
  as.report(text = result_text, table = result_table, ...)
}

# report_table ------------------------------------------------------------

#' @rdname report.compare_performance
#' @export
report_table.compare_performance <- function(x, ...) {
  result_table <- x
  table_short <- x[!names(x) %in% c("Type", "Sigma")]
  as.report_table(result_table, summary = table_short)
}


# report_statistics ------------------------------------------------------------

#' @rdname report.compare_performance
#' @export

report_statistics.compare_performance <- function(x, table = NULL, ...) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }

  result_text <- text_short <- ""

  if ("R2" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("R2 = ", insight::format_value(table$R2))
    )
    if ("R2_adjusted" %in% names(table)) {
      result_text <- datawizard::text_paste(
        result_text,
        paste0("adj. R2 = ", insight::format_value(table$R2_adjusted))
      )
      text_short <- datawizard::text_paste(
        text_short,
        paste0("adj. R2 = ", insight::format_value(table$R2_adjusted))
      )
    } else {
      text_short <- datawizard::text_paste(
        text_short,
        paste0("R2 = ", insight::format_value(table$R2))
      )
    }
  }

  if ("AIC" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("AIC = ", insight::format_value(table$AIC))
    )
  }

  if ("BIC" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("BIC = ", insight::format_value(table$BIC))
    )
    text_short <- datawizard::text_paste(
      text_short,
      paste0("BIC = ", insight::format_value(table$BIC))
    )
  }

  if ("WAIC" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("WAIC = ", insight::format_value(table$WAIC))
    )
    text_short <- datawizard::text_paste(
      text_short,
      paste0("WAIC = ", insight::format_value(table$WAIC))
    )
  }

  # Ranked tables (rank = TRUE) contain weights instead of information criteria
  if (.has_performance_score(table)) {
    for (col in intersect(.compare_weight_columns, names(table))) {
      weight_text <- paste0(
        .compare_labels[[col]],
        " = ",
        insight::format_value(table[[col]])
      )
      result_text <- datawizard::text_paste(result_text, weight_text)
      if (col %in% c("BIC_wt", "WAIC_wt")) {
        text_short <- datawizard::text_paste(text_short, weight_text)
      }
    }
  }

  if ("RMSE" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("RMSE = ", insight::format_value(table$RMSE))
    )
  }

  if ("Sigma" %in% names(table)) {
    result_text <- datawizard::text_paste(
      result_text,
      paste0("Sigma = ", insight::format_value(table$Sigma))
    )
  }

  as.report_statistics(result_text, summary = text_short, table = table)
}

# report_parameters ------------------------------------------------------------

#' @rdname report.compare_performance
#' @export
report_parameters.compare_performance <- function(x, table = NULL, ...) {
  stats <- report_statistics(x, table = table, ...)
  result_table <- attributes(stats)$table

  models <- .compare_model_names(result_table)
  result_text <- paste0(models, " (", stats, ")")
  text_short <- paste0(models, " (", summary(stats), ")")

  as.report_parameters(result_text, summary = text_short, table = result_table)
}


# report_text ------------------------------------------------------------

#' @rdname report.compare_performance
#' @export

report_text.compare_performance <- function(x, table = NULL, ...) {
  stats <- report_statistics(x, table = table)
  result_table <- attributes(stats)$table

  # Get indices
  models <- .compare_model_names(result_table)

  # Add intro sentence
  text_start <- paste0(
    "We compared ",
    insight::format_number(nrow(result_table)),
    " ",
    ifelse(
      length(unique(result_table$Type)) == 1,
      format_model(unique(result_table$Type)),
      "model"
    ),
    "s"
  )

  # Ranked comparison (rank = TRUE): name the best model and the differences
  if (.has_performance_score(result_table)) {
    ranking <- .compare_ranking(result_table)
    result_text <- paste0(
      text_start,
      ". ",
      .compare_ranking_text(result_table, models, stats, ranking, short = FALSE)
    )
    text_short <- paste0(
      text_start,
      ". ",
      .compare_ranking_text(result_table, models, stats, ranking, short = TRUE)
    )
    return(as.report_text(result_text, summary = text_short))
  }

  result_text <- datawizard::text_concatenate(paste0(models, " (", stats, ")"))
  text_short <- datawizard::text_concatenate(paste0(
    models,
    " (",
    summary(stats),
    ")"
  ))
  result_text <- paste0(text_start, "; ", result_text, ".")
  text_short <- paste0(text_start, "; ", text_short, ".")

  as.report_text(result_text, summary = text_short)
}


# helpers ------------------------------------------------------------------

.compare_labels <- c(
  R2 = "R2",
  R2_adjusted = "adj. R2",
  AIC = "AIC",
  BIC = "BIC",
  WAIC = "WAIC",
  AIC_wt = "AIC weight",
  AICc_wt = "AICc weight",
  BIC_wt = "BIC weight",
  WAIC_wt = "WAIC weight",
  LOOIC_wt = "LOOIC weight",
  RMSE = "RMSE",
  Sigma = "Sigma"
)

.compare_weight_columns <- c(
  "AIC_wt",
  "AICc_wt",
  "BIC_wt",
  "WAIC_wt",
  "LOOIC_wt"
)

# Error measures, smaller is better. Same convention as in
# performance::compare_performance(rank = TRUE). Information criteria are only
# in unranked tables, where they are smaller-is-better as well.
.compare_lower_better <- c(
  "RMSE",
  "Sigma",
  "Log_loss",
  "AIC",
  "AICc",
  "BIC",
  "WAIC",
  "LOOIC"
)

.has_performance_score <- function(x) {
  "Performance_Score" %in% names(x) && !all(is.na(x$Performance_Score))
}

# Model names: `Name` holds the object names, `Model` the model class
.compare_model_names <- function(x) {
  if ("Name" %in% names(x)) {
    as.character(x$Name)
  } else {
    as.character(x$Model)
  }
}

# Order of models by performance score and the number of indices on which the
# best model is best.
.compare_ranking <- function(x) {
  ordering <- order(x$Performance_Score, decreasing = TRUE, na.last = NA)
  best <- ordering[1]
  skip <- c("Name", "Model", "Type", "Performance_Score")
  indices <- names(x)[vapply(x, is.numeric, logical(1))]
  indices <- setdiff(indices, skip)
  indices <- indices[vapply(indices, function(i) !all(is.na(x[[i]])), logical(1))]
  is_best <- vapply(
    indices,
    function(i) {
      values <- x[[i]]
      optimum <- if (i %in% .compare_lower_better) {
        min(values, na.rm = TRUE)
      } else {
        max(values, na.rm = TRUE)
      }
      isTRUE(all.equal(values[best], optimum))
    },
    logical(1)
  )
  list(
    order = ordering,
    best = best,
    n_best = sum(is_best),
    n_indices = length(indices)
  )
}

.compare_ranking_text <- function(x, models, stats, ranking, short = FALSE) {
  best <- ranking$best
  stats_text <- if (short) summary(stats) else as.character(stats)
  # Indices shown in the statistics, differences to the best model
  shown <- intersect(names(.compare_labels), names(x))
  if (short) {
    shown <- intersect(
      shown,
      if ("R2_adjusted" %in% names(x)) {
        c("R2_adjusted", "BIC", "BIC_wt", "WAIC", "WAIC_wt")
      } else {
        c("R2", "BIC", "BIC_wt", "WAIC", "WAIC_wt")
      }
    )
  }
  score <- paste0(
    "performance score = ",
    insight::format_value(x$Performance_Score)
  )

  best_text <- paste0(
    models[best],
    " (",
    stats_text[best],
    ", ",
    score[best],
    ") presented the best performance (according to ",
    ranking$n_best,
    "/",
    ranking$n_indices,
    " indices)"
  )

  others <- setdiff(ranking$order, best)
  if (length(others) == 0) {
    return(paste0(best_text, "."))
  }

  differences <- vapply(
    others,
    function(i) {
      diffs <- vapply(
        shown,
        function(col) {
          paste0(
            "d_",
            .compare_labels[[col]],
            " = ",
            insight::format_value(x[[col]][i] - x[[col]][best])
          )
        },
        character(1)
      )
      toString(c(diffs, score[i]))
    },
    character(1)
  )
  others_text <- datawizard::text_concatenate(
    paste0(models[others], " (", differences, ")")
  )
  paste0(best_text, ", followed by ", others_text, ".")
}
