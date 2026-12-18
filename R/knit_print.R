#' Print report text in R Markdown and Quarto documents
#'
#' The text objects of the package have `knit_print()` methods. In a knitr
#' chunk, the text of `report()`, `report_text()`, `report_parameters()`,
#' `report_performance()`, `report_model()`, `report_intercept()`,
#' `report_info()`, `report_statistics()`, `report_effectsize()`,
#' `report_priors()` and `report_random()` is returned as Markdown with
#' [knitr::asis_output()]. Paragraphs are separated by blank lines and
#' parameters are list items, so the text renders as formatted text without
#' the chunk option `results = "asis"`. The console output of these objects is
#' unchanged. Native knitr formats such as `.Rnw` use their regular print path.
#'
#' @param x An object returned by `report()` or by one of the functions above.
#' @param ... Currently ignored.
#'
#' @return An object of class `knit_asis` (see [knitr::asis_output()]).
#'
#' @examplesIf requireNamespace("knitr", quietly = TRUE)
#' r <- report_text(lm(mpg ~ wt, data = mtcars))
#' knitr::knit_print(r)
#' @name knit_print.report
#' @usage
#' \method{knit_print}{report}(x, ...)
#' \method{knit_print}{report_effectsize}(x, ...)
#' \method{knit_print}{report_info}(x, ...)
#' \method{knit_print}{report_intercept}(x, ...)
#' \method{knit_print}{report_model}(x, ...)
#' \method{knit_print}{report_parameters}(x, ...)
#' \method{knit_print}{report_performance}(x, ...)
#' \method{knit_print}{report_priors}(x, ...)
#' \method{knit_print}{report_random}(x, ...)
#' \method{knit_print}{report_statistics}(x, ...)
#' \method{knit_print}{report_text}(x, ...)
#' @aliases knit_print.report_effectsize
#' @aliases knit_print.report_info
#' @aliases knit_print.report_intercept
#' @aliases knit_print.report_model
#' @aliases knit_print.report_parameters
#' @aliases knit_print.report_performance
#' @aliases knit_print.report_priors
#' @aliases knit_print.report_random
#' @aliases knit_print.report_statistics
#' @aliases knit_print.report_text
NULL


#' @rawNamespace S3method(knitr::knit_print, report)
#' @rawNamespace S3method(knitr::knit_print, report_text)
#' @rawNamespace S3method(knitr::knit_print, report_parameters)
#' @rawNamespace S3method(knitr::knit_print, report_performance)
#' @rawNamespace S3method(knitr::knit_print, report_model)
#' @rawNamespace S3method(knitr::knit_print, report_intercept)
#' @rawNamespace S3method(knitr::knit_print, report_info)
#' @rawNamespace S3method(knitr::knit_print, report_statistics)
#' @rawNamespace S3method(knitr::knit_print, report_effectsize)
#' @rawNamespace S3method(knitr::knit_print, report_priors)
#' @rawNamespace S3method(knitr::knit_print, report_random)
#' @noRd
knit_print.report_text <- function(x, ...) {
  output_format <- knitr::opts_knit$get("out.format")
  if (!is.null(output_format) && !identical(output_format, "markdown")) {
    return(NextMethod())
  }
  knitr::asis_output(.report_markdown(x))
}

knit_print.report <- knit_print.report_text
knit_print.report_parameters <- knit_print.report_text
knit_print.report_performance <- knit_print.report_text
knit_print.report_model <- knit_print.report_text
knit_print.report_intercept <- knit_print.report_text
knit_print.report_info <- knit_print.report_text
knit_print.report_statistics <- knit_print.report_text
knit_print.report_effectsize <- knit_print.report_text
knit_print.report_priors <- knit_print.report_text
knit_print.report_random <- knit_print.report_text


# The text of a report uses Markdown syntax: blocks are separated by blank
# lines and parameters are list items starting with "- ". The elements of a
# character vector are joined to one list if they are list items and to
# separate paragraphs otherwise.
.report_markdown <- function(x) {
  x <- trimws(as.character(x), which = "right")
  x <- x[nzchar(x)]
  if (length(x) == 0L) {
    return("")
  }
  x <- gsub("\n[ \t]+- ", "\n- ", x)
  x <- sub("^[ \t]+- ", "- ", x)
  is_item <- startsWith(x, "- ")
  out <- x[1L]
  for (i in seq_along(x)[-1L]) {
    sep <- if (is_item[i] && is_item[i - 1L]) "\n" else "\n\n"
    out <- paste0(out, sep, x[i])
  }
  out
}
