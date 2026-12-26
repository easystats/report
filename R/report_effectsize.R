#' Report the effect size(s) of a model or a test
#'
#' Computes, interpret and formats the effect sizes of a variety of models and
#' statistical tests (see list of supported objects in [report()]).
#'
#' @inheritParams report
#' @inheritParams report_table
#' @inheritParams report_text
#' @inheritParams as.report
#'
#' @details
#' For regression models (except logistic models), standardized slopes of
#' single continuous predictors are labelled with the benchmarks for *r*
#' ([effectsize::interpret_r()], Funder's 2019 rules by default). Standardized
#' slopes of the levels of a single factor, character or logical predictor are
#' labelled with the benchmarks for Cohen's *d*
#' ([effectsize::interpret_cohens_d()], Cohen's 1988 rules by default). The
#' intercept, interaction terms and transformed terms are not labelled.
#' These benchmarks describe zero-order effects. A standardized slope is a
#' partial effect and depends on the correlations among the predictors, so the
#' labels are rough guides.
#'
#' @return An object of class [report_effectsize()].
#'
#' @examples
#' library(report)
#'
#' # h-tests
#' report_effectsize(t.test(iris$Sepal.Width, iris$Sepal.Length))
#'
#' # ANOVAs
#' report_effectsize(aov(Sepal.Length ~ Species, data = iris))
#'
#' # GLMs
#' report_effectsize(lm(Sepal.Length ~ Petal.Length * Species, data = iris))
#' report_effectsize(glm(vs ~ disp, data = mtcars, family = "binomial"))
#'
#' @examplesIf requireNamespace("lme4", quietly = TRUE)
#' \donttest{
#' # Mixed models
#' library(lme4)
#' model <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), data = iris)
#' report_effectsize(model)
#' }
#'
#' @examplesIf requireNamespace("rstanarm", quietly = TRUE)
#' \donttest{
#' # Bayesian models
#' library(rstanarm)
#' model <- suppressWarnings(stan_glm(Sepal.Length ~ Species, data = iris, refresh = 0, iter = 600))
#' report_effectsize(model, effectsize_method = "basic")
#' }
#' @export
report_effectsize <- function(x, ...) {
  UseMethod("report_effectsize")
}


# METHODS -----------------------------------------------------------------

#' @rdname as.report
#' @export
as.report_effectsize <- function(x, summary = NULL, prefix = "  - ", ...) {
  class(x) <- unique(c("report_effectsize", class(x)))
  attributes(x) <- c(attributes(x), list(...))
  attr(x, "prefix") <- prefix

  if (!is.null(summary)) {
    class(summary) <- unique(c("report_effectsize", class(summary)))
    attr(summary, "prefix") <- prefix
    attr(x, "summary") <- summary
  }

  x
}


#' @export
summary.report_effectsize <- function(object, ...) {
  if (is.null(attributes(object)$summary)) {
    object
  } else {
    attributes(object)$summary
  }
}

#' @export
print.report_effectsize <- function(x, ...) {
  if (!is.null(attributes(x)$rules)) {
    cat(attributes(x)$rules, "\n\n")
  }

  cat(paste(x, collapse = "\n"))
}


# Utilities ---------------------------------------------------------------

#' @keywords internal
.text_effectsize <- function(interpretation) {
  # Effect size
  if (is.null(interpretation)) {
    effect_text <- ""
  } else if (is.character(interpretation)) {
    effsize_name <- switch(
      interpretation,
      cohen1988 = "Cohen's (1988)",
      sawilowsky2009 = "Savilowsky's (2009)",
      gignac2016 = "Gignac's (2016)",
      funder2019 = "Funder's (2019)",
      lovakov2021 = "Lovakov's (2021)",
      evans1996 = "Evans's (1996)",
      chen2010 = "Chen's (2010)",
      field2013 = "Field's (2013)",
      landis1977 = "Landis' (1977)"
    )
    effect_text <- paste0(
      "Effect sizes were labelled following ",
      effsize_name,
      " recommendations."
    )
  } else {
    effect_text <- paste0(
      "Effect sizes were labelled following a custom set of rules."
    )
  }
  effect_text
}


# Labels for standardized slopes (#97, #204). A standardized slope of a
# continuous predictor resembles a partial correlation and is labelled with
# the benchmarks for r. A standardized slope of a factor level resembles a
# partial standardized mean difference and is labelled with the benchmarks
# for Cohen's d. The intercept, interactions and transformed terms have no
# such counterpart and stay unlabelled.
#' @keywords internal
.interpret_std_slopes <- function(x, effect_table, values, ...) {
  type <- .std_slope_type(x, effect_table)
  interpretation <- rep("", length(values))
  rules <- list()
  if (any(type == "continuous")) {
    i <- type == "continuous"
    interpret <- effectsize::interpret_r(values[i], ...)
    interpretation[i] <- as.character(interpret)
    rules$continuous <- attr(attr(interpret, "rules"), "rule_name")
  }
  if (any(type == "factor")) {
    i <- type == "factor"
    interpret <- effectsize::interpret_cohens_d(values[i], ...)
    interpretation[i] <- as.character(interpret)
    rules$factor <- attr(attr(interpret, "rules"), "rule_name")
  }
  list(interpretation = interpretation, rules = .text_slope_rules(rules))
}

# Type of each parameter: "continuous" (single numeric predictor), "factor"
# (level of a single factor, character or logical predictor) or "" (all
# other parameters).
#' @keywords internal
.std_slope_type <- function(x, effect_table) {
  type <- rep("", nrow(effect_table))
  model_data <- insight::get_data(x, verbose = FALSE)
  predictors <- setdiff(
    names(model_data),
    unlist(insight::find_response(x, combine = FALSE), use.names = FALSE)
  )
  in_main <- if (is.null(effect_table$Component)) {
    rep(TRUE, nrow(effect_table))
  } else {
    tolower(effect_table$Component) %in% c("conditional", "fixed", NA)
  }
  parameter <- sub("^b_", "", as.character(effect_table$Parameter))
  for (p in predictors) {
    v <- model_data[[p]]
    if (is.numeric(v)) {
      type[in_main & parameter == p] <- "continuous"
    } else if (is.factor(v) || is.character(v) || is.logical(v)) {
      lev <- if (is.factor(v)) levels(v) else unique(as.character(v))
      type[in_main & parameter %in% paste0(p, lev)] <- "factor"
    }
  }
  type
}

#' @keywords internal
.text_slope_rules <- function(rules) {
  if (length(rules) == 0L) {
    return(NULL)
  }
  names_text <- function(rule) {
    sub(
      " recommendations\\.$",
      "",
      sub("^Effect sizes were labelled following ", "", .text_effectsize(rule))
    )
  }
  rule_text <- vapply(rules, names_text, character(1))
  both <- c(
    continuous = "standardized slopes of continuous predictors",
    factor = "standardized slopes of factor levels"
  )
  if (length(rules) == 2L && identical(rules$continuous, rules$factor)) {
    labelled <- paste0(rule_text[[1]], " recommendations for ", both[[1]], " and ", both[[2]])
  } else {
    labelled <- paste(
      paste0(rule_text, " recommendations for ", both[names(rules)]),
      collapse = " and "
    )
  }
  paste0(
    "Effect sizes were labelled following ",
    labelled,
    ". These recommendations describe zero-order effects. A standardized ",
    "slope is a partial effect, and its size also depends on the ",
    "correlations among the predictors, so the labels are rough guides."
  )
}


#' @keywords internal
.text_standardize <- function(x, model = NULL, ...) {
  method <- attributes(x)$std_method
  robust <- attributes(x)$robust
  two_sd <- attributes(x)$two_sd

  if (method == "refit") {
    if (robust) {
      standard_text <- "(using the median and the MAD, a robust equivalent of the SD) "
    } else {
      standard_text <- ""
    }
    standard_text <- paste0(
      "Standardized parameters were obtained by fitting the model on a standardized version ",
      standard_text,
      "of the dataset."
    )
  } else if (method == "2sd") {
    if (robust) {
      standard_text <- "MAD (a median-based equivalent of the SD) "
    } else {
      standard_text <- "SD "
    }
    standard_text <- paste0(
      "Standardized parameters were obtained by standardizing the data by 2 times the ",
      standard_text,
      " (see Gelman, 2008)."
    )
  } else if (
    method %in% c("smart", "basic", "posthoc") &&
      !is.null(model) &&
      isFALSE(insight::model_info(model)$is_linear)
  ) {
    # Standardization follows the model classification from insight.
    if (robust) {
      standard_text <- "median and the MAD (a median-based equivalent of the SD) of the predictors"
    } else {
      standard_text <- "mean and the SD of the predictors"
    }
    standard_text <- paste0(
      "Parameters were scaled by the ",
      standard_text,
      ". The response was not standardized."
    )
  } else if (method %in% c("smart", "basic", "posthoc")) {
    if (robust) {
      standard_text <- "median and the MAD (a median-based equivalent of the SD) of the response variable."
    } else {
      standard_text <- "mean and the SD of the response variable."
    }
    standard_text <- paste0("Parameters were scaled by the ", standard_text)
  } else {
    standard_text <- paste0(
      "Parameters were standardized using the ",
      method,
      " method."
    )
  }

  standard_text
}
