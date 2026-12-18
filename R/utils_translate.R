#' Translate report text
#'
#' `report()` generates English text. These options replace English phrases in
#' the generated text with phrases of another language. The default output is
#' unchanged when no option is set.
#'
#' Translation replaces whole phrases (fixed strings, longest phrase first)
#' in the text created by `report()` and `report_text()`, including the
#' `summary()` text. It does not adapt grammar, word order, declension or
#' number formatting. Phrases that are not in the dictionary stay in English.
#' The dictionary has to match the English wording of the installed version.
#'
#' Two options control the translation. `report_translations` is a named
#' character vector whose names are English phrases and whose values are the
#' replacements. It takes precedence over `report_language`, a language code
#' that selects a built-in dictionary. Built-in dictionaries are available for
#' `"de"` (German) and cover the per-parameter sentences of linear models and a few fixed phrases.
#'
#' @param language Language code of a built-in dictionary. Currently `"de"`.
#'
#' @return `report_translations()` returns a named character vector (English
#'   phrase = replacement) that can be modified and passed to
#'   `options(report_translations = ...)`.
#'
#' @examples
#' library(report)
#' report_translations("de")
#'
#' model <- lm(Sepal.Length ~ Petal.Length, data = iris)
#'
#' # Built-in dictionary
#' op <- options(report_language = "de")
#' report_parameters(model)
#' options(op)
#'
#' # Custom phrases
#' op <- options(report_translations = c(
#'   "statistically significant" = "statistisch signifikant",
#'   "The effect of" = "Der Effekt von"
#' ))
#' report_parameters(model)
#' options(op)
#' @export
report_translations <- function(language = "de") {
  language <- match.arg(language, names(.report_dictionaries))
  .report_dictionaries[[language]]
}


.report_dictionaries <- list(
  de = c(
    " is statistically non-significant and negative (" = " ist statistisch nicht signifikant und negativ (",
    " is statistically non-significant and positive (" = " ist statistisch nicht signifikant und positiv (",
    " is statistically significant and negative (" = " ist statistisch signifikant und negativ (",
    " is statistically significant and positive (" = " ist statistisch signifikant und positiv (",
    "The effect of" = "Der Effekt von",
    "Within this model:" = "Innerhalb dieses Modells:"
  )
)


# Returns the active dictionary, or NULL when no option is set.
.get_translations <- function() {
  custom <- getOption("report_translations")
  if (!is.null(custom)) {
    nms <- names(custom)
    if (!is.character(custom) || is.null(nms) || anyNA(nms) || any(!nzchar(nms)) || anyDuplicated(nms)) {
      insight::format_error(
        "`options(report_translations)` must be a named character vector with non-empty, unique names."
      )
    }
    return(custom)
  }
  language <- getOption("report_language")
  if (is.null(language)) {
    return(NULL)
  }
  if (!language %in% names(.report_dictionaries)) {
    insight::format_error(
      paste0(
        "Unsupported `report_language`: `", language,
        "`. Supported languages: ",
        toString(paste0("`", names(.report_dictionaries), "`")), "."
      )
    )
  }
  .report_dictionaries[[language]]
}


# Replaces English phrases in a character vector. No-op when no option is set.
.translate_report_text <- function(x) {
  dictionary <- .get_translations()
  if (is.null(dictionary) || !is.character(x) || !length(x)) {
    return(x)
  }
  dictionary <- dictionary[order(-nchar(names(dictionary)))]
  for (i in seq_along(dictionary)) {
    x[] <- gsub(names(dictionary)[i], dictionary[[i]], x, fixed = TRUE)
  }
  x
}
