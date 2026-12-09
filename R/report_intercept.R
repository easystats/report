#' Report intercept
#'
#' Reports intercept of regression models (see list of supported objects in
#' [report()]).
#'
#' @inheritParams report
#' @inheritParams report_table
#' @inheritParams report_text
#' @inheritParams as.report
#'
#' @return An object of class [report_intercept()].
#'
#' @examples
#' \donttest{
#' library(report)
#'
#' # GLMs
#' report_intercept(lm(Sepal.Length ~ Species, data = iris))
#' report_intercept(glm(vs ~ disp, data = mtcars, family = "binomial"))
#' }
#'
#' @examplesIf requireNamespace("lme4", quietly = TRUE)
#' \donttest{
#' # Mixed models
#' library(lme4)
#' model <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), data = iris)
#' report_intercept(model)
#' }
#'
#' @examplesIf requireNamespace("rstanarm", quietly = TRUE)
#' \donttest{
#' # Bayesian models
#' library(rstanarm)
#' model <- suppressWarnings(stan_glm(Sepal.Length ~ Species, data = iris, refresh = 0, iter = 600))
#' report_intercept(model)
#' }
#' @export

report_intercept <- function(x, ...) {
  UseMethod("report_intercept")
}


# METHODS -----------------------------------------------------------------

#' @rdname as.report
#' @export
as.report_intercept <- function(x, summary = NULL, ...) {
  class(x) <- unique(c("report_intercept", class(x)))
  attributes(x) <- c(attributes(x), list(...))

  if (!is.null(summary)) {
    attr(x, "summary") <- summary
  }
  x
}


#' @export
summary.report_intercept <- function(object, ...) {
  if (is.null(attributes(object)$summary)) {
    object
  } else {
    attributes(object)$summary
  }
}

#' @export
print.report_intercept <- function(x, ...) {
  cat(paste(x, collapse = "\n"))
}


# Utils -------------------------------------------------------------------

#' @keywords internal
.find_intercept <- function(model) {
  # Intercept-only
  if (suppressWarnings(insight::is_nullmodel(model))) {
    return("")
  }

  model_terms <- insight::find_variables(model)$conditional
  model_data <- insight::get_data(model)
  intercept_data <- model_data[model_terms[model_terms %in% names(model_data)]]
  fitted_contrasts <- if (inherits(model, "lm")) model$contrasts
  # variables converted to factors in the formula, e.g. `as.factor(cyl)`
  factor_vars <- .find_formula_factors(model)
  intercept_text <- NULL
  for (col in names(intercept_data)) {
    values <- intercept_data[[col]]
    if (is.numeric(values) && !col %in% factor_vars) {
      intercept_text <- c(intercept_text, paste0(col, " = 0"))
    } else if (
      is.factor(values) ||
        is.logical(values) ||
        is.character(values) ||
        col %in% factor_vars
    ) {
      factor_values <- as.factor(values)
      ref_level <- .find_reference_level(
        factor_values,
        .find_fitted_contrast(fitted_contrasts, col)
      )
      if (length(ref_level) != 1L) {
        next
      }
      intercept_text <- c(
        intercept_text,
        paste0(col, " = ", levels(factor_values)[ref_level])
      )
    } else {
      intercept_text <- c(intercept_text, paste0(col, " = [?]"))
    }
  }
  if (is.null(intercept_text)) {
    return("")
  }
  paste0(
    ", corresponding to ",
    datawizard::text_concatenate(intercept_text),
    ","
  )
}


.find_formula_factors <- function(model) {
  mf <- tryCatch(
    insight::get_data(model, source = "mf", verbose = FALSE),
    error = function(e) NULL
  )
  as.character(attr(mf, "factors"))
}


# contrasts are stored under the term label, e.g. `as.factor(cyl)`
.find_fitted_contrast <- function(fitted_contrasts, col) {
  if (is.null(fitted_contrasts) || col %in% names(fitted_contrasts)) {
    return(fitted_contrasts[[col]])
  }
  matched <- vapply(
    names(fitted_contrasts),
    function(nm) {
      col %in% all.vars(tryCatch(str2lang(nm), error = function(e) NULL))
    },
    logical(1)
  )
  if (any(matched)) fitted_contrasts[[which(matched)[1L]]]
}


.find_reference_level <- function(f, fitted_contrast = NULL) {
  tryCatch(
    {
      if (!is.null(fitted_contrast)) {
        stats::contrasts(f) <- fitted_contrast
      }
      con <- stats::contrasts(f)
      unname(which(rowSums(con != 0) == 0))
    },
    error = function(e) {
      integer(0)
    }
  )
}
