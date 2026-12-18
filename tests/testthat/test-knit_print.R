skip_if_not_installed("knitr")

test_that("knit_print() returns Markdown as asis output", {
  r <- report_text(lm(mpg ~ wt + cyl, data = mtcars))
  out <- knitr::knit_print(r)
  expect_s3_class(out, "knit_asis")
  expect_match(as.character(out), "\n\n- The effect of wt", fixed = TRUE)
  expect_match(as.character(out), "\n- The effect of cyl", fixed = TRUE)
  expect_false(grepl("\n  - ", as.character(out), fixed = TRUE))
})

test_that("knit_print() covers the text classes of report()", {
  model <- lm(mpg ~ wt, data = mtcars)
  objects <- list(
    report(model),
    report_parameters(model),
    report_performance(model),
    report_model(model),
    report_intercept(model),
    report_statistics(model)
  )
  for (obj in objects) {
    expect_s3_class(knitr::knit_print(obj), "knit_asis")
  }
})

test_that("knit_print() registers every report text class", {
  for (class in c("report_info", "report_effectsize", "report_priors", "report_random")) {
    x <- structure("A report", class = c(class, "character"))
    expect_s3_class(knitr::knit_print(x), "knit_asis")
  }
})

test_that("knit_print() joins list items of a character vector", {
  x <- as.report_text(c("Text:", "  - one", "  - two"))
  expect_identical(
    as.character(knitr::knit_print(x)),
    "Text:\n\n- one\n- two"
  )
})

test_that("the console output is unchanged", {
  r <- report_text(lm(mpg ~ wt, data = mtcars))
  expect_output(print(r), "We fitted a linear model")
})

test_that("a knitted document contains the text without printed brackets", {
  r <- report_text(lm(mpg ~ wt, data = mtcars))
  md <- knitr::knit(
    text = c("```{r}", "r", "```"),
    quiet = TRUE,
    envir = list2env(list(r = r))
  )
  expect_match(md, "We fitted a linear model", fixed = TRUE)
  expect_false(grepl("## [1]", md, fixed = TRUE))
})

test_that("a native LaTeX document uses the regular print path", {
  r <- as.report_text("95% confidence interval")
  tex <- knitr::knit(
    text = c("\\documentclass{article}", "\\begin{document}", "<<echo=FALSE>>=", "r", "@", "\\end{document}"),
    quiet = TRUE,
    envir = list2env(list(r = r))
  )
  expect_match(tex, "\\begin{verbatim}", fixed = TRUE)
  expect_match(tex, "## 95% confidence interval", fixed = TRUE)
})
