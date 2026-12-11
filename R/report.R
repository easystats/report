#' Automatic reporting of R objects
#'
#' Create reports of different objects. See the documentation for your object's
#' class:
#'
#'  - [System and packages][report.sessionInfo] (`sessionInfo`)
#'  - [Dataframes and vectors][report.data.frame]
#'  - [Correlations and t-tests][report.htest] (`htest`)
#'  - [ANOVAs][report.aov] (`aov, anova, aovlist, ...`)
#'  - [Tukey post-hoc comparisons][report.TukeyHSD] (`TukeyHSD`)
#'  - [Regression models][report.lm] (`glm, lm, ...`)
#'  - [Mixed models][report.lm] (`glmer, lmer, glmmTMB, ...`)
#'  - [Bayesian models][report.stanreg] (`stanreg, brms...`)
#'  - [Bayes factors][report.bayesfactor_models] (from `bayestestR`)
#'  - [Structural Equation Models (SEM)][report.lavaan] (from `lavaan`)
#'  - [Model comparison][report.compare_performance] (from [`performance()`][performance::compare_performance])
#'
#' Most of the time, the object created by the `report()` function can be
#' further transformed, for instance summarized (using `summary()`), or
#' converted to a table (using `as.data.frame()`).
#'
#' @param x The R object that you want to report (see list of of supported
#'   objects above).
#' @param audience The intended audience for the report. `"humans"` (default)
#'   produces the standard narrative text report. `"ai"` produces a compact,
#'   structured Markdown output designed for consumption by a Large Language
#'   Model (LLM) or AI agent. It strikes a careful balance between
#'   comprehensiveness, specificity, and compactness, giving the model the
#'   clearest and most relevant analytical information at the lowest possible
#'   token cost. The output is a single character vector of class `report_ai`
#'   that can be pasted directly into a chat window or fed to an LLM API.
#'   The default can be changed globally with `options(report_audience = "ai")`.
#'   See `vignette("report_ai", package = "report")` for details and examples.
#' @param ... Arguments passed to or from other methods.
#'
#' @details
#'
#' \subsection{Organization}{
#' `report_table` and `report_text` are the two distal representations
#' of a report, and are the two provided in `report()`. However,
#' intermediate steps are accessible (depending on the object) via specific
#' functions (e.g., `report_parameters`).
#' }
#'
#' \subsection{Output}{
#'
#' The `report()` function generates a report-object that contain in itself
#' different representations (e.g., text, tables, plots). These different
#' representations can be accessed via several functions, such as:
#'
#' - **`as.report_text(r)`**: Detailed text.
#'
#' - **`as.report_text(r, summary=TRUE)`**: Minimal text giving
#' the minimal information.
#'
#' - **`as.report_table(r)`**: Comprehensive table including most
#' available indices.
#'
#' - **`as.report_table(r, summary=TRUE)`**: Minimal table.
#'
#' Note that for some report objects, some of these representations might be
#' identical.
#' }
#'
#' @return A list-object of class `report`, which contains further
#'   list-objects with a short and long description of the model summary, as
#'   well as a short and long table of parameters and fit indices.
#'
#' @seealso Specific components of reports (especially for stats models):
#'   - [report_table()]
#'   - [report_parameters()]
#'   - [report_statistics()]
#'   - [report_effectsize()]
#'   - [report_model()]
#'   - [report_priors()]
#'   - [report_random()]
#'   - [report_performance()]
#'   - [report_info()]
#'   - [report_text()]
#'
#' Other types of reports:
#'   - [report_system()]
#'   - [report_packages()]
#'   - [report_participants()]
#'   - [report_sample()]
#'   - [report_date()]
#'
#' Methods:
#'   - [as.report()]
#'
#' Template file for supporting new models:
#'
#'   - [report.default()]
#'
#' @examples
#'
#' library(report)
#'
#' model <- t.test(mtcars$mpg ~ mtcars$am)
#' r <- report(model)
#'
#' # Text
#' r
#' summary(r)
#'
#' # Tables
#' as.data.frame(r)
#' summary(as.data.frame(r))
#'
#' @export
report <- function(x, ..., audience = getOption("report_audience", "humans")) {
  audience <- match.arg(audience, c("humans", "ai"))
  if (audience == "ai") {
    return(report_ai(x, ...))
  }
  UseMethod("report")
}


# Generic Methods --------------------------------------------------

#' @export
print.report <- print.report_text

#' Plot the diagnostic checks of a model report
#'
#' Plot the model behind a report created by [report()] for linear models and
#' their extensions (e.g., `lm`, `glm` and mixed models). The plot shows the
#' diagnostic checks of [performance::check_model()]. It requires the
#' \pkg{see} package.
#'
#' @param x An object of class `report`, created by [report()] for a model.
#' @param ... Arguments passed to [performance::check_model()].
#'
#' @return A plot, as returned by [performance::check_model()].
#'
#' @examplesIf requireNamespace("see", quietly = TRUE) && requireNamespace("patchwork", quietly = TRUE)
#' \donttest{
#' model <- lm(Sepal.Length ~ Petal.Length * Species, data = iris)
#' r <- report(model)
#' plot(r)
#' }
#' @export
plot.report <- function(x, ...) {
  model <- attr(x, "model", exact = TRUE)
  if (is.null(model)) {
    insight::format_error(
      "`plot()` requires a report that stores its model. Reports of linear models, generalized linear models and mixed models do."
    )
  }
  insight::check_if_installed("see")
  plot(performance::check_model(model, ...))
}


#' @include report_text.R
#' @export
as.data.frame.report <- function(x, ...) {
  as.report_table(x, ...)
}

#' Create or test objects of class [report].
#'
#' Allows to create or test whether an object is of the `report` class.
#'
#' @param x An arbitrary R object.
#' @param text Text obtained via `report_text()`
#' @param table Table obtained via `report_table()`
#' @param plot Plot obtained via `report_plot()`. Not yet implemented.
#' @param summary Add a summary as attribute (to be extracted via `summary()`).
#' @param prefix The prefix to be displayed in front of each parameter.
#' @param ... Args to be saved as attributes.
#'
#' @return A report object or a `TRUE/FALSE` value.
#'
#' @export
as.report <- function(text, table = NULL, plot = NULL, ...) {
  class(text) <- unique(c("report", class(text)))
  attributes(text) <- c(attributes(text), list(...))

  if (!is.null(table)) {
    attr(text, "table") <- table
  }

  text
}


#' @rdname as.report
#' @export
is.report <- function(x) inherits(x, "report")
