#' Report the parameters of a model
#'
#' Creates a list containing a description of the parameters of R objects (see
#' list of supported objects in [report()]).
#'
#' @inheritParams report
#' @inheritParams report_table
#' @inheritParams report_text
#' @inheritParams as.report
#'
#' @return A `vector`.
#'
#' @examples
#' \donttest{
#' library(report)
#'
#' # Miscellaneous
#' r <- report_parameters(sessionInfo())
#' r
#' summary(r)
#'
#' # Data
#' report_parameters(iris$Sepal.Length)
#' report_parameters(as.character(round(iris$Sepal.Length, 1)))
#' report_parameters(iris$Species)
#' report_parameters(iris)
#'
#' # h-tests
#' report_parameters(t.test(iris$Sepal.Width, iris$Sepal.Length))
#'
#' # ANOVA
#' report_parameters(aov(Sepal.Length ~ Species, data = iris))
#'
#' # GLMs
#' report_parameters(lm(Sepal.Length ~ Petal.Length * Species, data = iris))
#' report_parameters(lm(Petal.Width ~ Species, data = iris), include_intercept = FALSE)
#' report_parameters(glm(vs ~ disp, data = mtcars, family = "binomial"))
#' }
#'
#' @examplesIf requireNamespace("lme4", quietly = TRUE)
#' \donttest{
#' # Mixed models
#' library(lme4)
#' model <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), data = iris)
#' report_parameters(model)
#' }
#'
#' @examplesIf requireNamespace("rstanarm", quietly = TRUE)
#' \donttest{
#' # Bayesian models
#' library(rstanarm)
#' model <- suppressWarnings(stan_glm(Sepal.Length ~ Species, data = iris, refresh = 0, iter = 600))
#' report_parameters(model)
#' }
#' @export
report_parameters <- function(x, ...) {
  UseMethod("report_parameters")
}


# METHODS -----------------------------------------------------------------

#' @rdname as.report
#' @export
as.report_parameters <- function(x, summary = NULL, prefix = "  - ", ...) {
  class(x) <- unique(c("report_parameters", class(x)))
  attributes(x) <- c(attributes(x), list(...))
  attr(x, "prefix") <- prefix

  if (!is.null(summary)) {
    class(summary) <- unique(c("report_parameters", class(summary)))
    attr(summary, "prefix") <- prefix
    attr(x, "summary") <- summary
  }
  x
}

#' @export
as.character.report_parameters <- function(x, prefix = NULL, ...) {
  # Find prefix
  if (is.null(prefix)) {
    prefix <- attributes(x)$prefix
  }
  if (is.null(prefix)) {
    prefix <- ""
  }

  # Concatenate
  text_output <- paste0(prefix, x)
  text_output <- paste(text_output, collapse = "\n")
  text_output
}

#' @export
summary.report_parameters <- function(object, ...) {
  if (is.null(attributes(object)$summary)) {
    object
  } else {
    attributes(object)$summary
  }
}


#' @export
print.report_parameters <- function(x, ...) {
  cat(as.character(x, ...))
}


# Utils -------------------------------------------------------------------

#' @keywords internal
.format_parameters_aov <- function(names) {
  for (i in seq_along(names)) {
    if (grepl(":", names[i], fixed = TRUE)) {
      interaction_terms <- unlist(strsplit(names[i], ":", fixed = TRUE))
      names[i] <- paste0(
        "The interaction between ",
        datawizard::text_concatenate(interaction_terms)
      )
    } else {
      names[i] <- paste0("The main effect of ", names[i])
    }
  }
  names
}

#' @keywords internal
.format_parameters_regression <- function(names) {
  for (i in seq_along(names)) {
    # Interaction
    if (grepl(" * ", names[i], fixed = TRUE)) {
      parts <- unlist(strsplit(names[i], " * ", fixed = TRUE))
      basis <- paste(utils::head(parts, -1), collapse = " * ")
      names[i] <- paste0(
        "The interaction effect of ",
        utils::tail(parts, 1),
        " on ",
        basis
      )

      # Intercept
    } else if (names[i] == "(Intercept)") {
      names[i] <- paste0("The intercept")

      # No interaction
    } else {
      names[i] <- paste0("The effect of ", names[i])
    }
  }
  names
}

#' @keywords internal
.parameters_starting_text <- function(x, params) {
  if ("pretty_names" %in% names(attributes(params))) {
    pretty_name <- attributes(params)$pretty_names[params$Parameter]
  } else if (
    inherits(x, "glmmTMB") &&
      "Component" %in% colnames(params) &&
      length(unique(params$Component[!is.na(params$Component)])) > 1
  ) {
    # For glmmTMB models with multiple components, need to handle component-specific naming
    # Create component-aware parameter names for glmmTMB models
    formatted_params <- parameters::format_parameters(x)
    # Map parameter names to include component information
    pretty_name <- character(nrow(params))
    for (i in seq_len(nrow(params))) {
      param_name <- params$Parameter[i]
      component <- params$Component[i]

      if (
        !is.na(param_name) &&
          !is.na(component) &&
          param_name %in% names(formatted_params)
      ) {
        if (component == "dispersion") {
          # For dispersion component, modify the name to indicate it affects variability
          if (param_name == "(Intercept)") {
            pretty_name[i] <- "(Intercept) (dispersion)"
          } else {
            pretty_name[i] <- paste0(
              formatted_params[param_name],
              " (on dispersion)"
            )
          }
        } else {
          # For conditional component, use standard name
          pretty_name[i] <- formatted_params[param_name]
        }
      } else {
        pretty_name[i] <- param_name
      }
    }
    names(pretty_name) <- params$Parameter
  } else {
    # Try to get formatted parameter names from the model
    # If this fails (e.g., with mock objects), fall back to using parameter names from table
    pretty_name <- tryCatch(
      {
        parameters::format_parameters(x)
      },
      warning = function(w) {
        # If we can't get parameters from the model, use the parameter names from the table
        param_names <- params$Parameter
        names(param_names) <- param_names
        param_names
      },
      error = function(e) {
        # If we can't get parameters from the model, use the parameter names from the table
        param_names <- params$Parameter
        names(param_names) <- param_names
        param_names
      }
    )
  }

  text_output <- vapply(
    pretty_name,
    .format_parameters_regression,
    USE.NAMES = TRUE,
    "character"
  )

  # multinomial models have one set of coefficients per response level, each
  # contrasted with the reference level (the first level of the response)
  if (inherits(x, "multinom") && "Response" %in% colnames(params)) {
    response <- insight::find_response(x)
    text_output <- paste0(
      text_output[params$Parameter],
      " (log odds of ",
      response,
      " = ",
      params$Response,
      " versus ",
      response,
      " = ",
      x$lev[1L],
      ")"
    )
    names(text_output) <- params$Parameter
  }

  text_output
}


#' @keywords internal
.ess_values <- function(x) {
  # recent versions of bayestestR and parameters name this column "ESS_tail"
  ess_column <- intersect(c("ESS", "ESS_tail", "ESS_bulk"), names(x))[1]
  if (is.na(ess_column)) NULL else x[[ess_column]]
}


#' @keywords internal
.parameters_diagnostic_bayesian <- function(
  diagnostic,
  only_when_insufficient = FALSE,
  ...
) {
  # init
  convergence <- stability <- NULL
  diagnostic$ESS <- .ess_values(diagnostic)
  # Convergence
  if ("Rhat" %in% names(diagnostic)) {
    convergence <- effectsize::interpret_rhat(diagnostic$Rhat, ...)
    text_output <- ifelse(
      convergence == "converged",
      paste0(
        "The estimation successfully converged (Rhat = ",
        insight::format_value(diagnostic$Rhat, digits = 3),
        ")"
      ),
      paste0(
        "However, the estimation might not have successfuly converged (Rhat = ",
        insight::format_value(diagnostic$Rhat, digits = 3),
        ")"
      )
    )

    if ("ESS" %in% names(diagnostic)) {
      stability <- effectsize::interpret_ess(diagnostic$ESS, ...)
      stability_text <- c(
        "TRUE TRUE" = " and the indices are reliable",
        "TRUE FALSE" = " even though the indices appear as reliable",
        "FALSE TRUE" = " but the indices are unreliable",
        "FALSE FALSE" = " and the indices are unreliable"
      )[paste(
        !is.na(stability) & stability == "sufficient",
        !is.na(convergence) & convergence == "converged"
      )]
      text_output <- paste0(
        text_output,
        stability_text,
        " (ESS = ",
        insight::format_value(diagnostic$ESS, digits = 0),
        ")"
      )
    }
  } else {
    text_output <- ""
  }

  if (only_when_insufficient) {
    sufficient <- !is.na(convergence) & convergence == "converged"
    if (!is.null(stability)) {
      sufficient <- sufficient & !is.na(stability) & stability == "sufficient"
    }
    text_output[sufficient] <- ""
    text_output
  } else {
    text_output
  }
}
