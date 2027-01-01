#' Reporting `gamm` models
#'
#' Models fitted with [mgcv::gamm()] are lists with the elements `gam` and
#' `lme`. The methods report the `gam` element. The `gam` element is
#' modified internally: it receives the `glm` and `lm` classes that the report
#' methods dispatch on, and a `mgcv::gam()` call with the model formula and
#' data. Standardized parameters refit the model from this call, so they are
#' based on a `mgcv::gam()` fit and can differ slightly from the original
#' `gamm()` fit. The input object is not changed.
#'
#' @param x A `gamm` object from [mgcv::gamm()].
#' @param ... Arguments passed to the methods for the `gam` element.
#'
#' @examplesIf requireNamespace("mgcv", quietly = TRUE)
#' \donttest{
#' model <- mgcv::gamm(mpg ~ s(hp) + wt, data = mtcars)
#' report(model)
#' }
#' @return The result of the corresponding method for the `gam` element.
#' @name report.gamm
NULL

#' @rdname report.gamm
#' @export
report.gamm <- function(x, ...) {
  report(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_table.gamm <- function(x, ...) {
  report_table(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_text.gamm <- function(x, ...) {
  report_text(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_statistics.gamm <- function(x, ...) {
  report_statistics(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_parameters.gamm <- function(x, ...) {
  report_parameters(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_intercept.gamm <- function(x, ...) {
  report_intercept(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_model.gamm <- function(x, ...) {
  report_model(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_info.gamm <- function(x, ...) {
  report_info(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_performance.gamm <- function(x, ...) {
  report_performance(.unwrap_gamm(x), ...)
}

#' @rdname report.gamm
#' @export
report_effectsize.gamm <- function(x, ...) {
  report_effectsize(.unwrap_gamm(x), ...)
}

# The `gam` element of `gamm` models lacks the `glm` and `lm` classes that
# `mgcv::gam()` models have, which the report methods dispatch on. It also
# stores no call, which refitting for standardized parameters requires.
.unwrap_gamm <- function(x) {
  model <- x$gam
  if (!inherits(model, "lm")) {
    class(model) <- c(class(model), "glm", "lm")
  }
  if (is.null(model$call)) {
    model$call <- as.call(list(
      quote(mgcv::gam),
      formula = model$formula,
      data = insight::get_data(model, verbose = FALSE)
    ))
  }
  model
}
