#' Report a textual description of an object
#'
#' Creates text containing a description of the parameters of R objects (see
#' list of supported objects in [report()]).
#'
#' @inheritParams report
#' @inheritParams report_table
#' @param table A table obtained via `report_table()`. If not provided,
#'   will run it.
#'
#' @return An object of class [report_text()].
#'
#' @examples
#' library(report)
#'
#' # Miscellaneous
#' r <- report_text(sessionInfo())
#' r
#' summary(r)
#'
#' # Data
#' report_text(iris$Sepal.Length)
#' report_text(as.character(round(iris$Sepal.Length, 1)))
#' report_text(iris$Species)
#' report_text(iris)
#'
#' # h-tests
#' report_text(t.test(iris$Sepal.Width, iris$Sepal.Length))
#'
#' # ANOVA
#' r <- report_text(aov(Sepal.Length ~ Species, data = iris))
#' r
#' summary(r)
#'
#' # GLMs
#' r <- report_text(lm(Sepal.Length ~ Petal.Length * Species, data = iris))
#' r
#' summary(r)
#'
#' @examplesIf requireNamespace("lme4", quietly = TRUE)
#' \donttest{
#' library(lme4)
#' model <- lme4::lmer(Sepal.Length ~ Petal.Length + (1 | Species), data = iris)
#' r <- report_text(model)
#' r
#' summary(r)
#' }
#'
#' @examplesIf requireNamespace("rstanarm", quietly = TRUE)
#' \donttest{
#' # Bayesian models
#' library(rstanarm)
#' model <- suppressWarnings(stan_glm(mpg ~ cyl + wt, data = mtcars, refresh = 0, iter = 600))
#' r <- report_text(model)
#' r
#' summary(r)
#' }
#' @export
report_text <- function(x, table = NULL, ...) {
  UseMethod("report_text")
}


# METHODS -----------------------------------------------------------------

#' @rdname as.report
#' @export
as.report_text <- function(x, ...) {
  UseMethod("as.report_text")
}

#' @export
as.report_text.default <- function(x, summary = NULL, ...) {
  class(x) <- unique(c("report_text", class(x)))
  attributes(x) <- c(attributes(x), list(...))
  if (!is.null(summary)) {
    class(summary) <- unique(c("report_text", class(summary)))
    attr(x, "summary") <- summary
  }
  x
}

#' @export
as.report_text.report <- function(x, summary = NULL, ...) {
  class(x) <- class(x)[class(x) != "report"]

  if (is.null(summary) || isFALSE(summary)) {
    x
  } else if (isTRUE(summary)) {
    summary(x)
  }
}


#' @export
summary.report_text <- function(object, ...) {
  if (is.null(attributes(object)$summary)) {
    object
  } else {
    attributes(object)$summary
  }
}

#' @rdname report_text
#' @param width Width of the printed text, passed to
#'   [datawizard::text_format()].
#' @param highlight Logical or character. If `TRUE`, the parenthesized
#'   statistics in the console output, such as `(beta = 0.50, 95% CI [0.2, 0.8],
#'   p < .001)`, are printed in color. A character value sets the color, for
#'   example `"red"` (see [insight::print_color()] for supported colors).
#'   `TRUE` uses `"cyan"`. Defaults to `getOption("report_highlight", FALSE)`.
#'   The text is printed without color if the console does not support ANSI
#'   colors. The color does not change the text, the line breaks or the
#'   result of `as.character()`.
#'
#' @section Highlighting statistics:
#' `print()` marks the statistics of a report in color when `highlight = TRUE`
#' or `options(report_highlight = TRUE)` is set. Bold, italic and other
#' formatting is not supported. Use [as.character()] to get the plain text.
#'
#' @export
print.report_text <- function(x, width = NULL, ..., highlight = getOption("report_highlight", FALSE)) {
  x <- datawizard::text_format(as.character(x), width = width, ...)
  color <- .highlight_color(highlight)
  if (!is.null(color)) {
    x <- .highlight_statistics(x, color)
  }
  cat(x)
}


.highlight_color <- function(highlight) {
  if (is.null(highlight) || isFALSE(highlight) || (length(highlight) == 1L && is.na(highlight))) {
    return(NULL)
  }
  if (isTRUE(highlight)) {
    return("cyan")
  }
  if (!is.character(highlight) || length(highlight) != 1L) {
    insight::format_error("`highlight` must be `TRUE`, `FALSE` or a single color name.")
  }
  highlight
}


# Colors parenthesized segments that contain a statistic (`=`, `<` or `>`).
# Segments are colored line by line, so line breaks stay outside the codes.
.highlight_statistics <- function(x, color) {
  pattern <- "\\((?:[^()]|\\([^()]*\\))*[=<>](?:[^()]|\\([^()]*\\))*\\)"
  m <- gregexpr(pattern, x, perl = TRUE)
  regmatches(x, m) <- lapply(regmatches(x, m), function(segments) {
    vapply(segments, function(segment) {
      parts <- strsplit(segment, "\n", fixed = TRUE)[[1]]
      has_text <- nzchar(trimws(parts))
      parts[has_text] <- vapply(parts[has_text], insight::color_text, character(1), color = color, USE.NAMES = FALSE)
      paste(parts, collapse = "\n")
    }, character(1), USE.NAMES = FALSE)
  })
  x
}


#' @export
print_md.report_text <- function(x, ...) {
  .report_text_asis(.report_text_markdown(x))
}

#' @export
print_html.report_text <- function(x, ...) {
  .report_text_asis(.report_text_html(.report_text_markdown(x)))
}

#' @export
print_md.report_parameters <- print_md.report_text
#' @export
print_md.report_performance <- print_md.report_text
#' @export
print_md.report_model <- print_md.report_text
#' @export
print_md.report_intercept <- print_md.report_text
#' @export
print_md.report_info <- print_md.report_text
#' @export
print_md.report_statistics <- print_md.report_text
#' @export
print_md.report_effectsize <- print_md.report_text

#' @export
print_html.report_parameters <- print_html.report_text
#' @export
print_html.report_performance <- print_html.report_text
#' @export
print_html.report_model <- print_html.report_text
#' @export
print_html.report_intercept <- print_html.report_text
#' @export
print_html.report_info <- print_html.report_text
#' @export
print_html.report_statistics <- print_html.report_text
#' @export
print_html.report_effectsize <- print_html.report_text


# Markdown and HTML output -------------------------------------------------

# The text of a report uses Markdown syntax: paragraphs are separated by blank
# lines and parameters are list items starting with "- ". The elements of a
# character vector, e.g. one per parameter, are joined to one list if they are
# list items and to separate paragraphs otherwise.
.report_text_markdown <- function(x) {
  x <- trimws(as.character(x), which = "right")
  x <- x[nzchar(x)]
  if (length(x) == 0L) {
    return("")
  }
  is_item <- grepl("^\\s*- ", x)
  out <- x[1L]
  for (i in seq_along(x)[-1L]) {
    sep <- if (is_item[i] && is_item[i - 1L]) "\n" else "\n\n"
    out <- paste0(out, sep, x[i])
  }
  out
}

# Minimal conversion of the Markdown above to HTML: paragraphs and unordered
# lists.
.report_text_html <- function(x) {
  escape <- function(i) {
    i <- gsub("&", "&amp;", i, fixed = TRUE)
    i <- gsub("<", "&lt;", i, fixed = TRUE)
    gsub(">", "&gt;", i, fixed = TRUE)
  }
  blocks <- strsplit(x, "\n\n", fixed = TRUE)[[1L]]
  blocks <- vapply(
    blocks,
    function(b) {
      rows <- trimws(strsplit(b, "\n", fixed = TRUE)[[1L]])
      rows <- rows[nzchar(rows)]
      if (all(startsWith(rows, "- "))) {
        items <- paste0("<li>", escape(sub("^- ", "", rows)), "</li>")
        paste0("<ul>\n", paste(items, collapse = "\n"), "\n</ul>")
      } else {
        paste0("<p>", escape(paste(rows, collapse = " ")), "</p>")
      }
    },
    character(1L)
  )
  paste(blocks, collapse = "\n")
}

# Mark text as raw output of a knitr chunk, so that `results = "asis"` is not
# needed. The class "knit_asis" is the one of `knitr::asis_output()`.
.report_text_asis <- function(x) {
  structure(x, class = c("report_asis", "knit_asis"), knit_cacheable = NA)
}

#' @export
print.report_asis <- function(x, ...) {
  cat(x, "\n", sep = "")
  invisible(x)
}
