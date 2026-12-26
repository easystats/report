#' Convert report text to LaTeX
#'
#' `as_latex()` converts the text of a report to LaTeX code and `print_latex()`
#' prints it. The conversion
#'
#' - escapes the LaTeX special characters `%`, `&`, `#`, `_`, `$`, `{`, `}`
#'   and `\` (and `^`),
#' - writes `~` as `$\sim$`, `<` as `$<$` and `>` as `$>$`,
#' - writes the symbols `R2`, `Eta2`, `Omega2`, `Epsilon2`, `chi2` and `beta`
#'   as math (e.g. `$R^2$`) and negative numbers with a minus sign (`$-$`), and
#' - converts the list items of the text (lines starting with `-`) to an
#'   `itemize` environment.
#'
#' The result can be pasted into a LaTeX document or printed in a knitr chunk
#' of a PDF document.
#'
#' @param x An object returned by `report()`, `report_text()` or the other text
#'   functions of the package, a character vector with text of this form, or a
#'   converted `report_latex` object.
#' @param ... Currently ignored.
#'
#' @return `as_latex()` returns a single character string of class
#'   `report_latex`. `print_latex()` prints the LaTeX code and returns the
#'   `report_latex` object invisibly.
#'
#' @examples
#' r <- report(lm(mpg ~ wt + cyl, data = mtcars))
#' as_latex(r)
#' print_latex(r)
#'
#' print_latex(report_text(lm(mpg ~ wt, data = mtcars)))
#' @export
as_latex <- function(x, ...) {
  UseMethod("as_latex")
}

#' @export
as_latex.default <- function(x, ...) {
  if (!is.character(x)) {
    insight::format_error("`x` must be a character vector or a report text object.")
  }
  out <- .latexify(paste(as.character(x), collapse = "\n"))
  class(out) <- c("report_latex", "character")
  out
}

#' @export
as_latex.report_latex <- function(x, ...) {
  x
}

#' @rdname as_latex
#' @export
print_latex <- function(x, ...) {
  UseMethod("print_latex")
}

#' @export
print_latex.default <- function(x, ...) {
  out <- as_latex(x, ...)
  print(out)
  invisible(out)
}

#' @export
print.report_latex <- function(x, ...) {
  cat(unclass(x), "\n", sep = "")
  invisible(x)
}


#' @rawNamespace S3method(knitr::knit_print, report_latex)
#' @noRd
knit_print.report_latex <- function(x, ...) {
  knitr::asis_output(paste0("\n", unclass(x), "\n"))
}


# helpers ---------------------------------------------------------------

.latexify <- function(x) {
  x <- gsub("\r\n", "\n", x, fixed = TRUE)

  # escape special characters, with `~`, `<` and `>` as math symbols
  specials <- c(
    "\\" = "\\textbackslash{}",
    "%" = "\\%",
    "&" = "\\&",
    "#" = "\\#",
    "_" = "\\_",
    "$" = "\\$",
    "{" = "\\{",
    "}" = "\\}",
    "^" = "\\^{}",
    "~" = "$\\sim$",
    "<" = "$<$",
    ">" = "$>$"
  )
  chars <- strsplit(x, "", fixed = TRUE)[[1L]]
  hit <- chars %in% names(specials)
  chars[hit] <- specials[chars[hit]]
  x <- paste(chars, collapse = "")

  # symbols as math
  math_symbols <- c(
    "\\bR2\\b" = "$R^2$",
    "\\bEta2\\b" = "$\\\\eta^2$",
    "\\bOmega2\\b" = "$\\\\omega^2$",
    "\\bEpsilon2\\b" = "$\\\\varepsilon^2$",
    "\\bchi2\\b" = "$\\\\chi^2$",
    "\\bbeta\\b" = "$\\\\beta$"
  )
  for (i in seq_along(math_symbols)) {
    x <- gsub(names(math_symbols)[i], math_symbols[[i]], x, perl = TRUE)
  }

  # minus signs of negative numbers
  x <- gsub("(?:^|(?<=[=\\[(\\s]))-(?=[0-9]|\\.[0-9])", "$-$", x, perl = TRUE)

  .latex_itemize(strsplit(x, "\n", fixed = TRUE)[[1L]])
}

# Wrap each block of consecutive list items in an itemize environment.
.latex_itemize <- function(lines) {
  is_item <- grepl("^\\s*-\\s+", lines)
  lines[is_item] <- sub("^\\s*-\\s+", "\\\\item ", lines[is_item])
  out <- character(0L)
  runs <- rle(is_item)
  last <- cumsum(runs$lengths)
  first <- last - runs$lengths + 1L
  for (i in seq_along(runs$lengths)) {
    block <- lines[first[i]:last[i]]
    if (runs$values[i]) {
      block <- c("\\begin{itemize}", block, "\\end{itemize}")
    }
    out <- c(out, block)
  }
  paste(out, collapse = "\n")
}
