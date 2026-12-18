#' Reporting tidymodels objects
#'
#' Create reports for models fitted with the *tidymodels* framework. Objects of
#' class `model_fit` (from *parsnip*) and trained `workflow` objects (from
#' *workflows*) are reported by extracting the underlying engine fit
#' (`x$fit` for a `model_fit`, the fitted model of the workflow for a
#' `workflow`) and calling the corresponding function on it. All
#' `report_*()` functions and their arguments therefore behave as for the
#' underlying model class, for instance `lm` or `glm`. Engines whose fit class
#' is not supported by *report* raise the usual error for that class. Workflows
#' that use a formula preprocessor rename the outcome to `..y` in the engine
#' fit, so the report shows `..y` as the outcome name.
#'
#' @param x Object of class `model_fit` or a trained `workflow`.
#' @inheritParams report
#' @param ... Arguments passed to the method of the underlying model.
#'
#' @inherit report return seealso
#'
#' @examplesIf requireNamespace("parsnip", quietly = TRUE)
#' \donttest{
#' library(parsnip)
#' model <- fit(
#'   set_engine(linear_reg(), "lm"),
#'   mpg ~ wt + hp,
#'   data = mtcars
#' )
#' report(model)
#' }
#' @return An object of class [report()].
#' @name report.model_fit
NULL

# Extract the engine fit of a parsnip `model_fit` or a trained workflow.
.tidymodels_fit <- function(x) {
  if (inherits(x, "workflow")) {
    x <- x$fit$fit
    if (is.null(x)) {
      insight::format_error(
        "The workflow is not trained. Fit it with `parsnip::fit()` first."
      )
    }
  }
  x$fit
}

# model_fit ---------------------------------------------------

#' @rdname report.model_fit
#' @export
report.model_fit <- function(x, ..., audience = getOption("report_audience", "humans")) {
  report(.tidymodels_fit(x), ..., audience = audience)
}

#' @rdname report.model_fit
#' @export
report_effectsize.model_fit <- function(x, ...) {
  report_effectsize(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_table.model_fit <- function(x, ...) {
  report_table(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_statistics.model_fit <- function(x, ...) {
  report_statistics(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_parameters.model_fit <- function(x, ...) {
  report_parameters(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_intercept.model_fit <- function(x, ...) {
  report_intercept(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_model.model_fit <- function(x, ...) {
  report_model(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_info.model_fit <- function(x, ...) {
  report_info(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_performance.model_fit <- function(x, ...) {
  report_performance(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_random.model_fit <- function(x, ...) {
  report_random(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_priors.model_fit <- function(x, ...) {
  report_priors(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_text.model_fit <- function(x, ...) {
  report_text(.tidymodels_fit(x), ...)
}

# workflow ----------------------------------------------------

#' @rdname report.model_fit
#' @export
report.workflow <- function(x, ..., audience = getOption("report_audience", "humans")) {
  report(.tidymodels_fit(x), ..., audience = audience)
}

#' @rdname report.model_fit
#' @export
report_effectsize.workflow <- function(x, ...) {
  report_effectsize(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_table.workflow <- function(x, ...) {
  report_table(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_statistics.workflow <- function(x, ...) {
  report_statistics(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_parameters.workflow <- function(x, ...) {
  report_parameters(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_intercept.workflow <- function(x, ...) {
  report_intercept(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_model.workflow <- function(x, ...) {
  report_model(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_info.workflow <- function(x, ...) {
  report_info(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_performance.workflow <- function(x, ...) {
  report_performance(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_random.workflow <- function(x, ...) {
  report_random(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_priors.workflow <- function(x, ...) {
  report_priors(.tidymodels_fit(x), ...)
}

#' @rdname report.model_fit
#' @export
report_text.workflow <- function(x, ...) {
  report_text(.tidymodels_fit(x), ...)
}
