test_that("as_latex() escapes special characters and converts symbols", {
  out <- as_latex("R2 = 0.5, 95% CI [-1.2, 3], p < .001, a_b & c, mpg ~ wt, beta = -2")
  expect_s3_class(out, "report_latex")
  expect_identical(
    unclass(out),
    "$R^2$ = 0.5, 95\\% CI [$-$1.2, 3], p $<$ .001, a\\_b \\& c, mpg $\\sim$ wt, $\\beta$ = $-$2"
  )
})

test_that("as_latex() converts blocks of list items to itemize", {
  out <- as_latex("Intro:\n\n  - one\n  - two\n\nMiddle\n\n  - three\n\nEnd")
  expect_identical(
    unclass(out),
    paste(
      "Intro:", "", "\\begin{itemize}", "\\item one", "\\item two",
      "\\end{itemize}", "", "Middle", "", "\\begin{itemize}", "\\item three",
      "\\end{itemize}", "", "End",
      sep = "\n"
    )
  )
})

test_that("as_latex() converts negative numbers at the start of a line", {
  out <- as_latex(c("-1.25", "\t-2", "range 1-3", "- item", "A\r\n-.5"))
  expect_identical(
    unclass(out),
    paste(
      "$-$1.25", "\t$-$2", "range 1-3", "\\begin{itemize}", "\\item item",
      "\\end{itemize}", "A", "$-$.5",
      sep = "\n"
    )
  )
})

test_that("as_latex() handles a list at the start and the end of the text", {
  out <- as_latex(c("- a", "- b"))
  expect_identical(
    unclass(out),
    "\\begin{itemize}\n\\item a\n\\item b\n\\end{itemize}"
  )
})

test_that("as_latex() works for report objects", {
  r <- report(lm(mpg ~ wt + cyl, data = mtcars))
  out <- as_latex(r)
  expect_match(out, "$R^2$ = 0.83", fixed = TRUE)
  expect_match(out, "\\item The effect of wt", fixed = TRUE)
  expect_match(out, "95\\% CI", fixed = TRUE)
  expect_match(out, "mpg $\\sim$ wt + cyl", fixed = TRUE)
  expect_false(grepl("R2", out, fixed = TRUE))
  expect_false(grepl("%", gsub("\\%", "", out, fixed = TRUE), fixed = TRUE))
})

test_that("print_latex() prints the code and returns it invisibly", {
  r <- report_text(lm(mpg ~ wt, data = mtcars))
  expect_output(print_latex(r), "\\begin{itemize}", fixed = TRUE)
  expect_invisible(print_latex(r))
  expect_identical(
    capture.output(print_latex(r)),
    strsplit(unclass(as_latex(r)), "\n", fixed = TRUE)[[1L]]
  )
})

test_that("converted report LaTeX can be passed to the converter and printer", {
  out <- as_latex("95% confidence interval")
  expect_identical(as_latex(out), out)
  expect_identical(capture.output(print_latex(out)), unclass(out))
})

test_that("as_latex() rejects other input", {
  expect_error(as_latex(1:3), "character")
})

test_that("knit_print() returns the LaTeX code", {
  skip_if_not_installed("knitr")
  out <- knitr::knit_print(as_latex("95% CI"))
  expect_s3_class(out, "knit_asis")
  expect_match(as.character(out), "95\\% CI", fixed = TRUE)
})
