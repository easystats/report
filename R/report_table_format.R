#' Print report tables in different formats and layouts
#'
#' The tables of [report_table()] print as text in the console. The `format`
#' and `layout` arguments of the print method, the methods `print_md()` and
#' `print_html()` and the `knit_print()` method return the same table as
#' Markdown, HTML or LaTeX, in a horizontal or a vertical layout. In R Markdown
#' and Quarto documents, the table renders in the output format of the document
#' (HTML, LaTeX or Markdown).
#'
#' @param x An object returned by [report_table()].
#' @param format Output format of the print method. One of `"text"` (default,
#'   console table), `"markdown"`, `"html"` or `"latex"`. The formats `"html"`
#'   and `"latex"` print the code and require the package *tinytable*.
#' @param layout Layout of the table. `"horizontal"` (default) has one column
#'   per statistic. `"vertical"` has one row per statistic and one column per
#'   row of the table, which fits on a page when the table has many columns.
#' @param ... Arguments passed to [insight::format_table()] and
#'   [insight::export_table()], for example `digits`.
#'
#' @return The print method returns `x` invisibly. `print_md()` returns a
#'   Markdown table, `print_html()` a *tinytable* object (HTML in documents)
#'   and `knit_print()` the table in the format of the knitr output.
#'
#' @examplesIf requireNamespace("knitr", quietly = TRUE)
#' r <- report_table(lm(mpg ~ wt + cyl, data = mtcars))
#' print(r, format = "markdown")
#' print(r, layout = "vertical")
#' @usage
#' \method{print}{report_table}(x, format = "text", layout = "horizontal", ...)
#'
#' \method{print_md}{report_table}(x, layout = "horizontal", ...)
#'
#' \method{print_html}{report_table}(x, layout = "horizontal", ...)
#' @name print.report_table
#' @aliases print_md.report_table print_html.report_table
NULL


#' @export
print_md.report_table <- function(x, layout = "horizontal", ...) {
  .report_table_export(x, format = "markdown", layout = layout, ...)
}

#' @export
print_html.report_table <- function(x, layout = "horizontal", ...) {
  .report_table_export(x, format = "html", layout = layout, ...)
}

#' @rawNamespace S3method(knitr::knit_print, report_table)
#' @noRd
knit_print.report_table <- function(x, layout = "horizontal", ...) {
  if (requireNamespace("tinytable", quietly = TRUE)) {
    # LaTeX output needs special characters to be escaped
    output <- if (knitr::is_latex_output()) "latex" else "html"
    out <- .report_table_export(x, format = output, layout = layout, ...)
  } else {
    out <- .report_table_export(x, format = "markdown", layout = layout, ...)
  }
  knitr::knit_print(out)
}


# helpers ---------------------------------------------------------------

# Return the table as export object (`format = "markdown"`, `"html"`, `"latex"`)
# or as character (`format = "text"`).
.report_table_export <- function(x, format = "text", layout = "horizontal", caption = NULL, footer = NULL, ...) {
  format <- match.arg(format, c("text", "markdown", "html", "latex"))
  layout <- match.arg(layout, c("horizontal", "vertical"))
  # a caption or footer passed by the user overrides the guessed one
  if (is.null(caption)) {
    caption <- .report_table_caption(x)
  }
  if (is.null(footer)) {
    footer <- .report_table_footer(x)
  }

  x <- .report_table_layout(format(x, ...), layout)

  if (format == "text") {
    return(insight::export_table(x, caption = caption, footer = footer, ...))
  }

  # coloured footers of the text format are plain text elsewhere
  if (!is.null(footer)) {
    footer <- trimws(footer[1L])
  }
  if (format == "markdown") {
    return(insight::export_table(x, format = "markdown", caption = caption, footer = footer, ...))
  }

  if (!requireNamespace("tinytable", quietly = TRUE)) {
    insight::format_error(
      paste0("Package `tinytable` is required for `format = \"", format, "\"`. Please install it.")
    )
  }
  out <- insight::export_table(x, format = "tt", caption = caption, footer = footer, ...)
  if (format == "latex") {
    out <- tinytable::format_tt(out, escape = TRUE)
  }
  out
}

# One row per statistic and one column per row of the table.
.report_table_layout <- function(x, layout) {
  if (layout == "horizontal" || nrow(x) == 0L) {
    return(x)
  }
  row_names <- as.character(x[[1L]])
  row_names[is.na(row_names)] <- "Model"
  row_names <- make.unique(row_names)
  values <- x[-1L]
  out <- as.data.frame(t(as.matrix(values)), stringsAsFactors = FALSE)
  names(out) <- row_names
  out <- cbind(data.frame(Statistic = names(values), stringsAsFactors = FALSE), out)
  rownames(out) <- NULL
  out
}
